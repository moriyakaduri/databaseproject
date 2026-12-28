-- ====================================================================
-- [5] AlterTable.sql: כל השינויים בטבלאות, בקובץ אחד
-- ====================================================================
-- מה הקובץ עושה
--   מוסיף עמודות ואילוצים לארבע טבלאות קיימות משלב ג
--   ויוצר ארבע טבלאות חדשות וארבעה אינדקסים
-- למה צריך אותו
--   התוכניות של שלב ד צריכות מקום לשמור בו את מה שהן מחשבות
-- מתי מריצים
--   פעם אחת בלבד, לפני כל הקבצים האחרים של שלב ד
-- מילון קצר
--   ALTER TABLE: משנה טבלה קיימת
--   ADD COLUMN: מוסיף עמודה
--   ADD CONSTRAINT: מוסיף אילוץ, כלומר כלל שהנתונים חייבים לקיים
--   CHECK: אילוץ שמגביל אילו ערכים מותר לשמור
--   FOREIGN KEY: מפתח זר, כלומר הערך חייב להופיע בטבלה אחרת
-- ====================================================================

-- Stage D (שלב ד) — every schema change made for the PL/pgSQL programs.
-- Runs once on hospital_stage4, a copy of the Stage C database restored from backup3.
-- Nothing here touches the Stage C files or the Stage C database.
-- BEGIN: פתיחת טרנזקציה
-- או שכל השינויים בקובץ מצליחים, או שאף אחד מהם לא נשמר
-- ====================================================================
-- סיכום השינויים בקובץ: 4 טבלאות קיימות עודכנו ו-4 טבלאות חדשות נוצרו
-- ====================================================================
--
-- ALTER TABLE: טבלאות קיימות שהוספנו להן עמודות
--
-- 1. medwarehouse: טבלת המלאי
--    batchstatus: המצב של ארגז התרופות
--                 תקין, להזמין, קריטי, עומד לפוג או פג תוקף
--    lastcheckedon: מתי בדקו את הארגז לאחרונה
--    פרוצדורה 2 ממלאת את שתי העמודות
--
-- 2. prescription: טבלת המרשמים
--    statuschangedat: מתי הסטטוס השתנה, טריגר 1 ממלא אותה
--    reviewrequired: דגל שאומר לרוקח לבדוק את המרשם
--                    טריגר 2 מדליק אותו כשמגיעה תוצאה חריגה
--
-- 3. testorder: טבלת הזמנות הבדיקה
--    ordersource: מי הזמין את הבדיקה
--    Manual: אדם הזמין
--    AutoMonitoring: פרוצדורה 1 הזמינה לבד
--
-- 4. labalert: טבלת ההתראות
--    prescriptioncode: המרשם שההתראה קשורה אליו
--    העמודה הזו מחברת בין המעבדה לבית המרקחת
--    FOREIGN KEY: מפתח זר, אי אפשר לשמור התראה על מרשם שלא קיים
--
-- CREATE TABLE: טבלאות חדשות
--
-- 5. prescription_status_history: היסטוריית סטטוסים
--    יומן של כל שינוי במרשם: מה היה, מה עכשיו, מתי ומי שינה
--    טריגר 1 כותב בה
--
-- 6. reorder_request: בקשות רכש
--    רשימת הקניות של בית המרקחת
--    פרוצדורה 2 כותבת בה כשתרופה עומדת להיגמר
--    לכל ארגז מותרת רק בקשה פתוחה אחת, כדי שלא יזמינו פעמיים
--
-- 7. stock_movement: תנועות מלאי
--    תרופות שהוצאו מהמלאי כי פג תוקפן
--    פרוצדורה 2 כותבת בה
--    הטבלה ריקה כי ההדגמה של פג תוקף מתבטלת בסוף, וזה תקין
--
-- 8. program_run_log: יומן הרצות
--    כל הפעלה של פרוצדורה נרשמת כאן
--    מתי התחילה, מתי נגמרה וכמה שורות שינתה
--
-- עוד שני דברים בקובץ
--
-- CHECK: אילוץ, כלל שהמסד שומר עליו
--        למשל, הכמות בבקשת רכש חייבת להיות גדולה מאפס
-- CREATE INDEX: אינדקס, כמו תוכן עניינים בספר
--               עוזר למצוא נתונים מהר יותר
-- ====================================================================

-- אילוצים (CHECK): כללים שהמסד שומר עליהם. למשל, כמות בבקשת רכש חייבת להיות גדולה מאפס.
-- אינדקסים (CREATE INDEX, שורות 199 עד 201): כמו תוכן עניינים בספר, הם עוזרים למצוא נתונים מהר יותר.
BEGIN;
-- קובע באיזו סכמה עובדים, רק בתוך הטרנזקציה הזו
SET LOCAL search_path = public, pg_catalog;

-- 1. Pharmacy wing: a status and a check date for every stock batch.
--    Filled by Procedure2_PharmacyStockMaintenance.
-- [5] ALTER TABLE medwarehouse: טבלת המלאי של בית המרקחת
-- batchstatus: סטטוס האצווה, וברירת המחדל היא שהמלאי תקין
-- lastcheckedon: התאריך האחרון שבו נבדקה האצווה
ALTER TABLE medwarehouse
    ADD COLUMN batchstatus varchar(20) NOT NULL DEFAULT 'Available',
    ADD COLUMN lastcheckedon date;
-- אילוץ: מותר לשמור בסטטוס האצווה רק אחד מחמשת הערכים האלה
ALTER TABLE medwarehouse
    ADD CONSTRAINT chk_medwarehouse_batchstatus
    CHECK (batchstatus IN ('Available', 'Reorder', 'Critical', 'ExpiringSoon', 'Expired'));

-- 2. Pharmacy wing: when the status of a prescription last changed, and a flag
--    for the pharmacist when a monitoring test comes back abnormal.
--    Filled by Trigger1_PrescriptionStatusGuard and Trigger2_MonitoringResultAlert.
-- [5] ALTER TABLE prescription: טבלת המרשמים
-- statuschangedat: מתי הסטטוס של המרשם השתנה, מתמלא על ידי טריגר 1
-- reviewrequired: דגל שהרוקח צריך לבדוק את המרשם, מתמלא על ידי טריגר 2
ALTER TABLE prescription
    ADD COLUMN statuschangedat timestamp,
    ADD COLUMN reviewrequired boolean NOT NULL DEFAULT false;

-- 3. Lab wing: who created a test order. Orders created by
--    Procedure1_GenerateMonitoringOrders are marked AutoMonitoring.
-- [5] ALTER TABLE testorder: טבלת הזמנות הבדיקה במעבדה
-- ordersource: מי יצר את ההזמנה, אדם או פרוצדורה 1
ALTER TABLE testorder
    ADD COLUMN ordersource varchar(20) NOT NULL DEFAULT 'Manual';
-- אילוץ: מותרים רק שני מקורות להזמנה, ידני או אוטומטי
ALTER TABLE testorder
    ADD CONSTRAINT chk_testorder_source CHECK (ordersource IN ('Manual', 'AutoMonitoring'));

-- 4. Lab wing: an alert can point at the prescription it concerns (cross-wing alert).
-- [5] ALTER TABLE labalert: טבלת ההתראות של המעבדה
-- prescriptioncode: המרשם שההתראה קשורה אליו, מתמלא על ידי טריגר 2
ALTER TABLE labalert
    ADD COLUMN prescriptioncode integer;
-- מפתח זר: אי אפשר לשמור התראה על מרשם שלא קיים
ALTER TABLE labalert
    ADD CONSTRAINT fk_labalert_prescription
    FOREIGN KEY (prescriptioncode) REFERENCES prescription(prescriptioncode);

-- 5. New table: history of every prescription status change (written by Trigger 1).
-- [5] CREATE TABLE prescription_status_history: טבלה חדשה, היסטוריית סטטוסים
-- כל שינוי סטטוס של מרשם נשמר כאן כשורה, וטריגר 1 הוא שכותב אותה
-- IDENTITY: מספר רץ שהמסד נותן לבד לכל שורה
-- changedby: שם המשתמש שביצע את השינוי, נשמר לבד
CREATE TABLE prescription_status_history (
    historyid        integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    prescriptioncode integer NOT NULL REFERENCES prescription(prescriptioncode),
    oldstatus        varchar(20) NOT NULL,
    newstatus        varchar(20) NOT NULL,
    changedat        timestamp NOT NULL DEFAULT now(),
    changedby        name NOT NULL DEFAULT current_user,
    note             text
);
-- אילוץ: הסטטוס הישן והחדש חייבים להיות שונים
ALTER TABLE prescription_status_history
    ADD CONSTRAINT chk_history_status_changed CHECK (oldstatus <> newstatus);

-- 6. New table: purchase requests the pharmacy opens (written by Procedure 2).
-- [5] CREATE TABLE reorder_request: טבלה חדשה, בקשות רכש של בית המרקחת
-- פרוצדורה 2 כותבת לכאן כשהמלאי של אצווה עומד להיגמר
CREATE TABLE reorder_request (
    requestid    integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    inventoryid  integer NOT NULL REFERENCES medwarehouse(inventoryid),
    requestedqty integer NOT NULL,
    reason       varchar(30) NOT NULL,
    status       varchar(20) NOT NULL DEFAULT 'Open',
    createdon    date NOT NULL,
    note         text
);
-- אילוצים: הכמות חייבת להיות חיובית, והסטטוס אחד מארבעה ערכים
ALTER TABLE reorder_request
    ADD CONSTRAINT chk_reorder_qty CHECK (requestedqty > 0),
    ADD CONSTRAINT chk_reorder_status CHECK (status IN ('Open', 'Ordered', 'Received', 'Withdrawn'));
-- At most one open request per batch. Procedure 2 relies on this to catch duplicates.
-- UNIQUE INDEX: אינדקס ייחודי חלקי
-- לכל אצווה מותרת רק בקשה פתוחה אחת
-- אם מנסים להכניס בקשה שנייה נזרקת חריגה, ופרוצדורה 2 תופסת אותה
CREATE UNIQUE INDEX uq_reorder_request_open ON reorder_request (inventoryid) WHERE status = 'Open';

-- 7. New table: stock movements that are not dispensing (write-off of expired stock).
-- [5] CREATE TABLE stock_movement: טבלה חדשה, תנועות מלאי
-- פרוצדורה 2 רושמת כאן מלאי שנמחק כי פג תוקפו
CREATE TABLE stock_movement (
    movementid   integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    inventoryid  integer NOT NULL REFERENCES medwarehouse(inventoryid),
    movementtype varchar(20) NOT NULL,
    quantity     integer NOT NULL,
    movedon      date NOT NULL,
    note         text
);
-- אילוצים: סוג התנועה אחד משני ערכים, והכמות חיובית
ALTER TABLE stock_movement
    ADD CONSTRAINT chk_movement_type CHECK (movementtype IN ('WriteOff', 'Correction')),
    ADD CONSTRAINT chk_movement_qty CHECK (quantity > 0);

-- 8. New table: one row per run of a procedure, so every run is traceable.
-- [5] CREATE TABLE program_run_log: טבלה חדשה, יומן הרצות
-- כל הרצה של פרוצדורה נרשמת כאן: מתי התחילה, מתי נגמרה וכמה שורות שינתה
CREATE TABLE program_run_log (
    runid        integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    programname  varchar(60) NOT NULL,
    asofdate     date NOT NULL,
    startedat    timestamp NOT NULL DEFAULT clock_timestamp(),
    finishedat   timestamp,
    rowsaffected integer NOT NULL DEFAULT 0,
    details      text
);

-- Indexes used by the programs.
-- CREATE INDEX: אינדקסים שמזרזים את החיפושים של התוכניות
CREATE INDEX idx_medication_inventory ON medication (inventoryid);
CREATE INDEX idx_labtest_order ON labtest (orderid);
CREATE INDEX idx_history_prescription ON prescription_status_history (prescriptioncode);

-- COMMIT: סוף הטרנזקציה, כל השינויים נשמרים יחד
COMMIT;
