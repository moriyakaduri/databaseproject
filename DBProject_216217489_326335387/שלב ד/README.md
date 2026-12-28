<a name="stage-d"></a>

# שלב ד׳ — תוכניות PL/pgSQL

[דוח הפרויקט המלא](../../README.md#stage-d)

## מה כל תוכנית עושה

- **פונקציה 1** (`fn_monitoring_worklist`) מחזירה למעבדה רשימה של בדיקות שמטופלים צריכים ואף אחד עוד לא הזמין, מהמאחרת ביותר.
- **פונקציה 2** (`fn_stock_forecast`) מקבלת מספר של ארגז תרופות (אצווה) ומחשבת לכמה ימים הוא יספיק וכמה צריך להזמין.
- **פרוצדורה 1** (`pr_generate_monitoring_orders`) עוברת על המרשמים שחסרות להם בדיקות ומזמינה אותן, הדחופות קודם.
- **פרוצדורה 2** (`pr_pharmacy_stock_maintenance`) עוברת על כל מלאי התרופות, מעדכנת את המצב של כל ארגז ופותחת בקשת רכש למה שעומד להיגמר.
- **טריגר 1** (`trg_prescription_status_guard`) בודק כל שינוי סטטוס של מרשם. אם הוא מותר, הוא רושם אותו בהיסטוריה, ואם לא, הוא חוסם אותו.
- **טריגר 2** (`trg_monitoring_result_alert`) פותח התראה כשמגיעה תוצאה חריגה של מטופל שמקבל תרופה, וסוגר אותה כשהתוצאה מתוקנת.
- **תוכנית ראשית 1** (`Main1`) מציגה אילו בדיקות חסרות בקרדיולוגיה, מזמינה אותן, ובסוף מכניסה תוצאה חריגה אחת שמפעילה את טריגר 2.
- **תוכנית ראשית 2** (`Main2`) מציגה את 5 הארגזים שייגמרו ראשונים, בודקת את כל המלאי, ובסוף מפעילה מרשם שחיכה. זה מפעיל את טריגר 1.
- **תוכנית עזר** (`fn_monitoring_due`) קובעת מהי "בדיקה חסרה". פונקציה 1 ופרוצדורה 1 משתמשות בה.

<a name="contents"></a>

## תוכן עניינים

- [פונקציות, פרוצדורות, טריגרים ותוכניות PL/pgSQL](#programs)
  - [תוכניות לניטור ולניהול מלאי](#program-overview)
  - [קובצי PL/pgSQL](#program-files)
  - [תהליך הריצה והקשרים בין התוכניות](#program-flow)
  - [שינויי הסכמה לתוכניות](#program-schema)
  - [חישוב מועדי ניטור ב־fn_monitoring_due](#monitoring-due)
  - [פונקציית רשימת עבודת ניטור](#monitoring-worklist)
  - [פונקציית תחזית מלאי](#stock-forecast)
  - [פרוצדורת יצירת הזמנות ניטור](#monitoring-orders)
  - [פרוצדורת תחזוקת מלאי](#stock-maintenance)
  - [טריגר לשמירה על מעברי סטטוס של מרשמים](#status-trigger)
  - [טריגר ליצירת התראה מתוצאת ניטור](#result-trigger)
  - [תוכנית ראשית לניטור המעבדה](#monitoring-run)
  - [תוכנית ראשית למלאי בית המרקחת](#stock-run)
  - [אלמנטים של PL/pgSQL בתוכניות](#programming-elements)
- [הרצה, גיבוי ובדיקות](#restore-d)
  - [הרצה, גיבוי ושחזור של סביבת התוכניות](#backup4)
  - [בדיקות חריגות](#exceptions)
  - [בדיקות אוטומטיות לתוכניות](#program-tests)
- [הגשה והכנה להגנה](#delivery-d)
  - [דרישות ההגשה לתוכניות](#program-delivery)
  - [שאלות להגנה על תוכניות PL/pgSQL](#program-defense)

**מה עשינו:** על עותק של הבסיס המשולב (hospital_stage4) כתבנו ב־PL/pgSQL שתי פונקציות, שתי פרוצדורות, שני טריגרים ושתי תוכניות ראשיות. הן מזמינות בדיקות ניטור שחסרות למרשמים פעילים ומנהלות את מלאי בית המרקחת. כל שינויי הטבלאות נמצאים ב־AlterTable.sql, ו־12 בדיקות אוטומטיות מוודאות שהתוכניות עובדות. גיבוי: backup4.

[↑ לתוכן העניינים](#contents)

<a name="programs"></a>

## פונקציות, פרוצדורות, טריגרים ותוכניות PL/pgSQL

התוכניות רצות על hospital_stage4, בסיס שנבנה מגיבוי הבסיס המשולב ועליו שינויי AlterTable.sql. הבדיקות בסביבה זו נערכו ב־19.12.2026 במחשב של מוריה. ב־28.12.2026 נוסף שלב 4 לשתי התוכניות הראשיות, והכול נבנה ונבדק מחדש מ־`backup3`. סדרה ראשונה להצגה כוללת F1, P1, T1 ו־M1, והסדרה השנייה כוללת F2, P2, T2 ו־M2.

<a name="program-overview"></a>

### תוכניות לניטור ולניהול מלאי

הרעיון המרכזי: בשלב ג׳ חיברנו בין בית המרקחת למעבדה דרך כללי ניטור. תרופה כמו מטפורמין מחייבת בדיקת HbA1c תוך 90 יום, אבל המבט `v_medication_monitoring_compliance` הראה ש־4,976 בדיקות נדרשות לא בוצעו בזמן. התוכניות של שלב ד׳ **פועלות** על הפער הזה: מזמינות את הבדיקות החסרות, מתריעות כשתוצאה חריגה, שומרות על מחזור החיים של המרשם, ומנהלות את המלאי של בית המרקחת.

| # | תוכנית | סוג | אגף | מה היא עושה, במשפט אחד | קובץ |
|---|---|---|---|---|---|
| F1 | `fn_monitoring_worklist` | פונקציה | מעבדה | מחזירה REF CURSOR עם רשימת העבודה: בדיקות ניטור שמרשמים פעילים צריכים ואף אחד עוד לא הזמין, מהמאחרת ביותר | [Function1_MonitoringWorklist.sql](Function1_MonitoringWorklist.sql) |
| F2 | `fn_stock_forecast` | פונקציה | בית מרקחת | חזאי מלאי לאצווה: צריכה יומית (ממוצע משוקלל של 12 שבועות), ימי כיסוי, מלאי צפוי, פחת צפוי, סטטוס וכמות להזמנה | [Function2_StockForecast.sql](Function2_StockForecast.sql) |
| P1 | `pr_generate_monitoring_orders` | פרוצדורה | שני האגפים | פותחת הזמנות בדיקה למרשמים שצריכים ניטור, עם עדיפות לפי האיחור, ומבטלת בדיקות אוטומטיות שנתקעו | [Procedure1_GenerateMonitoringOrders.sql](Procedure1_GenerateMonitoringOrders.sql) |
| P2 | `pr_pharmacy_stock_maintenance` | פרוצדורה | בית מרקחת | בדיקת המלאי הלילית: מעדכנת סטטוס לכל אצווה, מוחקת מלאי שפג תוקפו ופותחת בקשות רכש | [Procedure2_PharmacyStockMaintenance.sql](Procedure2_PharmacyStockMaintenance.sql) |
| T1 | `trg_prescription_status_guard` | טריגר **BEFORE UPDATE** | בית מרקחת | שומר על מחזור החיים של מרשם, רושם היסטוריה, ומבטל בדיקות ניטור של מרשם שבוטל | [Trigger1_PrescriptionStatusGuard.sql](Trigger1_PrescriptionStatusGuard.sql) |
| T2 | `trg_monitoring_result_alert` | טריגר AFTER INSERT OR UPDATE | שני האגפים | תוצאת ניטור חריגה פותחת התראה שמצביעה על המרשם ומסמנת אותו לבדיקת רוקח. תיקון התוצאה סוגר את ההתראה | [Trigger2_MonitoringResultAlert.sql](Trigger2_MonitoringResultAlert.sql) |
| M1 | ריצת הניטור | תוכנית ראשית | מעבדה | קוראת ל־F1 ול־P1: מציגה את רשימת העבודה של קרדיולוגיה, מזמינה את הבדיקות ומראה שהרשימה התרוקנה. בסוף מכניסה תוצאה חריגה, וזה מפעיל את T2 | [Main1_LabMonitoringRun.sql](Main1_LabMonitoringRun.sql) |
| M2 | ריצת המלאי | תוכנית ראשית | בית מרקחת | קוראת ל־F2 ול־P2: מציגה את 5 האצוות הדחוקות, מריצה את בדיקת המלאי ומסכמת לפי סטטוס. בסוף הופכת מרשם ממתין לפעיל, וזה מפעיל את T1 | [Main2_PharmacyStockRun.sql](Main2_PharmacyStockRun.sql) |
| H | `fn_monitoring_due` | פונקציית עזר (SQL) | שני האגפים | הכלל "איזו בדיקה נדרשת ועוד לא בוצעה", כתוב פעם אחת. F1 ו־P1 קוראות ממנה | [Helper_MonitoringDue.sql](Helper_MonitoringDue.sql) |

**התוצאות בריצה:** Main 1 פתח 95 הזמנות עם 210 בדיקות (75 STAT, 18 Urgent, 2 Routine), ורשימת העבודה של קרדיולוגיה ירדה מ־210 ל־0. Main 2 בדק 500 אצוות, סימן 51 ופתח 22 בקשות רכש. בשלב 4 Main 1 הפעיל את Trigger 2, שפתח התראה 3883, ו־Main 2 הפעיל את Trigger 1, שרשם בהיסטוריה את המעבר של מרשם 50665 מ־Pending ל־Active.

[פונקציית רשימת עבודת ניטור](#monitoring-worklist) · [פונקציית תחזית מלאי](#stock-forecast) · [פרוצדורת יצירת הזמנות ניטור](#monitoring-orders) · [פרוצדורת תחזוקת מלאי](#stock-maintenance) · [טריגר לשמירה על מעברי סטטוס של מרשמים](#status-trigger) · [טריגר ליצירת התראה מתוצאת ניטור](#result-trigger) · [תוכנית ראשית לניטור המעבדה](#monitoring-run) · [תוכנית ראשית למלאי בית המרקחת](#stock-run)

<a name="program-files"></a>

### קובצי PL/pgSQL

| קובץ או תיקייה | מה יש בו | דרישה של המרצה |
|---|---|---|
| [AlterTable.sql](AlterTable.sql) | כל השינויים בטבלאות: 4 טבלאות קיימות קיבלו עמודות ואילוצים, 4 טבלאות חדשות ו־4 אינדקסים (אחד מהם ייחודי חלקי) | "את כל השינויים לאסוף לקובץ אחד שנקרא AlterTable.sql" |
| [Function1_MonitoringWorklist.sql](Function1_MonitoringWorklist.sql), [Function2_StockForecast.sql](Function2_StockForecast.sql) | שתי הפונקציות | "2 פונקציות", "קובץ נפרד לכל תוכנית" |
| [Procedure1_GenerateMonitoringOrders.sql](Procedure1_GenerateMonitoringOrders.sql), [Procedure2_PharmacyStockMaintenance.sql](Procedure2_PharmacyStockMaintenance.sql) | שתי הפרוצדורות | "2 פרוצדורות" |
| [Trigger1_PrescriptionStatusGuard.sql](Trigger1_PrescriptionStatusGuard.sql), [Trigger2_MonitoringResultAlert.sql](Trigger2_MonitoringResultAlert.sql) | שני הטריגרים ופונקציות הטריגר שלהם | "2 טריגרים, אחד לפחות בזמן UPDATE" |
| [Main1_LabMonitoringRun.sql](Main1_LabMonitoringRun.sql), [Main2_PharmacyStockRun.sql](Main2_PharmacyStockRun.sql) | שתי התוכניות הראשיות | "2 תוכניות ראשיות, כל אחת מזמנת פונקציה אחת ופרוצדורה אחת", ומשהו בתוכנית מפעיל את הטריגר |
| [Helper_MonitoringDue.sql](Helper_MonitoringDue.sql) | פונקציית עזר | "ניתן להוסיף תוכניות פשוטות נוספות" |
| `Proof_*.sql` | קבצי ההוכחה: טריגרים, חריגות, ענף התפוגה | "הוכחה שהתוכנית אכן עבדה" |
| [TestPrograms.sql](TestPrograms.sql) | 12 בדיקות אוטומטיות | אימות |
| [backup4.dump](backup4.dump), [backup4.sql](backup4.sql) | הגיבוי של `hospital_stage4` אחרי כל התוכניות, בפורמט Custom ובפורמט SQL | "קובץ גיבוי מעודכן בשם backup4" |
| [screenshots/](screenshots/) | 18 צילומי pgAdmin של ההרצות | "צילום מסך של הפעלתה + הדפסה" |
| [audit/](audit/) | הפלט המלא של כל הרצה, טביעות SHA-256 של הגיבוי | תיעוד |
| [stage-d.ps1](stage-d.ps1), [docker/](docker/), [scripts/build_stage_d.sh](scripts/build_stage_d.sh) | בנייה בפקודה אחת, גיבוי ושחזור | הרצה |

<a name="program-flow"></a>

### תהליך הריצה והקשרים בין התוכניות

![תהליך הריצה והקשרים בין התוכניות](diagrams/program-flow.png)

[קוד המקור של התרשים ב־Mermaid](diagrams/program-flow.mmd)

החצים שחוצים בין האגפים הם בדיוק החיבורים שבנינו בשלב ג׳: `testorder.prescriptioncode` (הקשר Monitors) ו־`labalert.prescriptioncode` (חדש בשלב ד׳).

<a name="program-schema"></a>

### שינויי הסכמה לתוכניות

**תיאור מילולי.** כדי שהתוכניות יהיו מעניינות הוספנו לבסיס מקום לשמור את מה שהן מחשבות. כל שינוי הוא פקודת `ALTER TABLE`, וכל הטבלאות החדשות נוצרות באותו קובץ. הקובץ רץ פעם אחת, בתוך טרנזקציה.

| טבלה | השינוי | מי משתמש בו |
|---|---|---|
| `medwarehouse` | `batchstatus` (Available / Reorder / Critical / ExpiringSoon / Expired) עם CHECK, ו־`lastcheckedon` | P2 |
| `prescription` | `statuschangedat`, ו־`reviewrequired` (דגל לרוקח) | T1, T2 |
| `testorder` | `ordersource` (Manual / AutoMonitoring) עם CHECK | P1 |
| `labalert` | `prescriptioncode` עם מפתח זר ל־`prescription` — התראה חוצת אגפים | T2 |
| `prescription_status_history` | טבלה חדשה: כל שינוי סטטוס של מרשם, עם CHECK שהסטטוס באמת השתנה | T1 |
| `reorder_request` | טבלה חדשה: בקשות רכש. אינדקס ייחודי חלקי מאפשר בקשה פתוחה אחת לכל אצווה | P2 |
| `stock_movement` | טבלה חדשה: מחיקת מלאי שפג תוקפו | P2 |
| `program_run_log` | טבלה חדשה: שורה לכל הרצה של פרוצדורה | P1, P2 |

```sql
-- Stage D (שלב ד) — every schema change made for the PL/pgSQL programs.
-- Runs once on hospital_stage4, a copy of the Stage C database restored from backup3.
-- Nothing here touches the Stage C files or the Stage C database.
BEGIN;
SET LOCAL search_path = public, pg_catalog;

-- 1. Pharmacy wing: a status and a check date for every stock batch.
--    Filled by Procedure2_PharmacyStockMaintenance.
ALTER TABLE medwarehouse
    ADD COLUMN batchstatus varchar(20) NOT NULL DEFAULT 'Available',
    ADD COLUMN lastcheckedon date;
ALTER TABLE medwarehouse
    ADD CONSTRAINT chk_medwarehouse_batchstatus
    CHECK (batchstatus IN ('Available', 'Reorder', 'Critical', 'ExpiringSoon', 'Expired'));

-- 2. Pharmacy wing: when the status of a prescription last changed, and a flag
--    for the pharmacist when a monitoring test comes back abnormal.
--    Filled by Trigger1_PrescriptionStatusGuard and Trigger2_MonitoringResultAlert.
ALTER TABLE prescription
    ADD COLUMN statuschangedat timestamp,
    ADD COLUMN reviewrequired boolean NOT NULL DEFAULT false;

-- 3. Lab wing: who created a test order. Orders created by
--    Procedure1_GenerateMonitoringOrders are marked AutoMonitoring.
ALTER TABLE testorder
    ADD COLUMN ordersource varchar(20) NOT NULL DEFAULT 'Manual';
ALTER TABLE testorder
    ADD CONSTRAINT chk_testorder_source CHECK (ordersource IN ('Manual', 'AutoMonitoring'));

-- 4. Lab wing: an alert can point at the prescription it concerns (cross-wing alert).
ALTER TABLE labalert
    ADD COLUMN prescriptioncode integer;
ALTER TABLE labalert
    ADD CONSTRAINT fk_labalert_prescription
    FOREIGN KEY (prescriptioncode) REFERENCES prescription(prescriptioncode);

-- 5. New table: history of every prescription status change (written by Trigger 1).
CREATE TABLE prescription_status_history (
    historyid        integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    prescriptioncode integer NOT NULL REFERENCES prescription(prescriptioncode),
    oldstatus        varchar(20) NOT NULL,
    newstatus        varchar(20) NOT NULL,
    changedat        timestamp NOT NULL DEFAULT now(),
    changedby        name NOT NULL DEFAULT current_user,
    note             text
);
ALTER TABLE prescription_status_history
    ADD CONSTRAINT chk_history_status_changed CHECK (oldstatus <> newstatus);

-- 6. New table: purchase requests the pharmacy opens (written by Procedure 2).
CREATE TABLE reorder_request (
    requestid    integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    inventoryid  integer NOT NULL REFERENCES medwarehouse(inventoryid),
    requestedqty integer NOT NULL,
    reason       varchar(30) NOT NULL,
    status       varchar(20) NOT NULL DEFAULT 'Open',
    createdon    date NOT NULL,
    note         text
);
ALTER TABLE reorder_request
    ADD CONSTRAINT chk_reorder_qty CHECK (requestedqty > 0),
    ADD CONSTRAINT chk_reorder_status CHECK (status IN ('Open', 'Ordered', 'Received', 'Withdrawn'));
-- At most one open request per batch. Procedure 2 relies on this to catch duplicates.
CREATE UNIQUE INDEX uq_reorder_request_open ON reorder_request (inventoryid) WHERE status = 'Open';

-- 7. New table: stock movements that are not dispensing (write-off of expired stock).
CREATE TABLE stock_movement (
    movementid   integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    inventoryid  integer NOT NULL REFERENCES medwarehouse(inventoryid),
    movementtype varchar(20) NOT NULL,
    quantity     integer NOT NULL,
    movedon      date NOT NULL,
    note         text
);
ALTER TABLE stock_movement
    ADD CONSTRAINT chk_movement_type CHECK (movementtype IN ('WriteOff', 'Correction')),
    ADD CONSTRAINT chk_movement_qty CHECK (quantity > 0);

-- 8. New table: one row per run of a procedure, so every run is traceable.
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
CREATE INDEX idx_medication_inventory ON medication (inventoryid);
CREATE INDEX idx_labtest_order ON labtest (orderid);
CREATE INDEX idx_history_prescription ON prescription_status_history (prescriptioncode);

COMMIT;
```

<a name="monitoring-due"></a>

### חישוב מועדי ניטור ב־fn_monitoring_due

**תיאור מילולי.** פונקציית SQL שמחזירה טבלה: כל בדיקת ניטור שמרשם **פעיל** צריך עד תאריך מסוים ועדיין אין לה תוצאה בחלון הזמן. העמודה `order_state` אומרת אם כבר יש בדיקה מתוזמנת. הכלל כתוב פעם אחת, ושתי התוכניות של המעבדה (F1 ו־P1) קוראות ממנו, כך שהן לא יכולות "לא להסכים" על מה נדרש.

```sql
-- Helper program (not one of the eight required programs).
-- fn_monitoring_due returns every monitoring test that an active prescription
-- needs by a given date and that has no result yet. Function 1 and Procedure 1
-- both read from it, so the rule "what is due" is written once.
--
-- A test is due when:
--   the prescription is Active and was issued on or before p_as_of,
--   its active ingredient has a monitoring rule (activeingredient -> monitoringrule -> testtype),
--   the due date (dateissued + maxdaysafterprescription) is no later than p_as_of + p_horizon_days,
--   and no result of that test type, linked to the prescription, arrived inside the window.
-- order_state tells whether a Scheduled or InProgress test of that type is already linked to the prescription.
CREATE OR REPLACE FUNCTION fn_monitoring_due(p_as_of date, p_horizon_days integer DEFAULT 7)
RETURNS TABLE (
    prescriptioncode integer,
    patientid        integer,
    doctorid         integer,
    patient_name     text,
    wardtype         varchar,
    ingredientname   varchar,
    testtypeid       integer,
    testcode         varchar,
    dateissued       date,
    due_date         date,
    days_overdue     integer,
    order_state      text
)
LANGUAGE sql
STABLE
AS $$
SELECT pr.prescriptioncode,
       pr.patientid,
       pr.doctorid,
       concat_ws(' ', p.firstname, p.lastname),
       w.wardtype,
       a.ingredientname,
       r.testtypeid,
       t.testcode,
       pr.dateissued,
       pr.dateissued + r.maxdaysafterprescription,
       p_as_of - (pr.dateissued + r.maxdaysafterprescription),
       CASE WHEN EXISTS (
                SELECT 1
                FROM testorder o
                JOIN labtest l ON l.orderid = o.orderid
                WHERE o.prescriptioncode = pr.prescriptioncode
                  AND l.testtypeid = r.testtypeid
                  AND l.status IN ('Scheduled', 'InProgress'))
            THEN 'Ordered' ELSE 'NotOrdered' END
FROM prescription pr
JOIN patient p ON p.patientid = pr.patientid
LEFT JOIN ward w ON w.wardid = p.wardid
JOIN medication m ON m.medicationcode = pr.medicationcode
JOIN activeingredient a ON a.ingredientid = m.ingredientid
JOIN monitoringrule r ON r.ingredientid = a.ingredientid
JOIN testtype t ON t.testtypeid = r.testtypeid
WHERE pr.status = 'Active'
  AND pr.dateissued <= p_as_of
  AND pr.dateissued + r.maxdaysafterprescription <= p_as_of + p_horizon_days
  AND NOT EXISTS (
        SELECT 1
        FROM testorder o
        JOIN labtest l ON l.orderid = o.orderid
        JOIN testresult res ON res.labtestid = l.labtestid
        WHERE o.prescriptioncode = pr.prescriptioncode
          AND o.patientid = pr.patientid
          AND l.testtypeid = r.testtypeid
          AND res.resultedat >= pr.dateissued
          AND res.resultedat < pr.dateissued + r.maxdaysafterprescription + 1
          AND res.resultedat < p_as_of + 1)
$$;

COMMENT ON FUNCTION fn_monitoring_due(date, integer) IS
    'Stage D helper: monitoring tests due by p_as_of + p_horizon_days with no result yet.';
```

<a name="monitoring-worklist"></a>

### פונקציית רשימת עבודת ניטור

**תיאור מילולי.** הפונקציה מקבלת תאריך ייחוס, מחלקה (לא חובה) ואופק בימים, ומחזירה **REF CURSOR** עם רשימת העבודה של המעבדה: כל בדיקה שמרשם פעיל צריך ואף אחד עוד לא הזמין, עם עדיפות מוצעת. לפני שהיא פותחת את הסמן היא בודקת את הפרמטרים ומדפיסה סיכום לפי מצב.

**איך היא עובדת:**

1. **בדיקת פרמטרים.** תאריך חסר או אופק מחוץ ל־0..90 זורקים חריגה. מחלקה שלא קיימת זורקת `invalid_parameter_value` עם HINT שמפרט את כל המחלקות הקיימות (הרשימה נשלפת ב־`SELECT … INTO`).
2. **סיכום.** לולאת `FOR … IN query` (סמן מרומז) עוברת על הספירות לפי "מאחרת" / "בתוך האופק" ולפי "הוזמנה" / "לא הוזמנה", ו־`CASE` צובר את הסכומים.
3. **SQL דינמי.** השאילתה נבנית כמחרוזת. תנאי המחלקה מתווסף רק אם נשלחה מחלקה.
4. **REF CURSOR.** `OPEN p_cursor FOR EXECUTE v_sql USING …` והפונקציה מחזירה את שם הסמן. מי שקרא לה קורא ממנו ב־`FETCH`.

```sql
-- Function 1: fn_monitoring_worklist
-- Returns a REF CURSOR with the lab's monitoring worklist: tests that active
-- prescriptions need and that nobody ordered yet, most overdue first.
--
-- Programming elements: REF CURSOR, dynamic SQL (OPEN ... FOR EXECUTE ... USING),
-- implicit cursors (SELECT INTO, FOR ... IN query LOOP), RECORD variables,
-- IF/ELSIF/CASE branches, RAISE EXCEPTION with ERRCODE and HINT.
--
-- Use from SQL (pgAdmin):
--   BEGIN;
--   SELECT fn_monitoring_worklist(DATE '2026-12-01', 'Cardiology');
--   FETCH 20 FROM monitoring_worklist;
--   COMMIT;
CREATE OR REPLACE FUNCTION fn_monitoring_worklist(
    p_as_of        date      DEFAULT DATE '2026-12-01',
    p_ward_type    varchar   DEFAULT NULL,
    p_horizon_days integer   DEFAULT 7,
    p_cursor       refcursor DEFAULT 'monitoring_worklist'
)
RETURNS refcursor
LANGUAGE plpgsql
AS $$
DECLARE
    v_ward_exists boolean;
    v_valid_wards text;
    v_bucket      record;
    v_to_order    integer := 0;
    v_ordered     integer := 0;
    v_sql         text;
BEGIN
    -- 1. Validate the parameters.
    IF p_as_of IS NULL THEN
        RAISE EXCEPTION 'p_as_of must not be NULL'
            USING ERRCODE = 'null_value_not_allowed';
    ELSIF p_horizon_days IS NULL OR p_horizon_days NOT BETWEEN 0 AND 90 THEN
        RAISE EXCEPTION 'p_horizon_days must be between 0 and 90, got %', p_horizon_days
            USING ERRCODE = 'invalid_parameter_value';
    END IF;

    IF p_ward_type IS NOT NULL THEN
        SELECT EXISTS (SELECT 1 FROM ward WHERE wardtype = p_ward_type)
        INTO v_ward_exists;                                   -- implicit cursor
        IF NOT v_ward_exists THEN
            SELECT string_agg(DISTINCT wardtype, ', ' ORDER BY wardtype)
            INTO v_valid_wards
            FROM ward;
            RAISE EXCEPTION 'Unknown ward type "%"', p_ward_type
                USING ERRCODE = 'invalid_parameter_value',
                      HINT = 'Valid ward types: ' || v_valid_wards;
        END IF;
    END IF;

    -- 2. Summary for the person running it (implicit cursor in a FOR loop).
    FOR v_bucket IN
        SELECT CASE WHEN d.days_overdue > 0 THEN 'Overdue' ELSE 'Due within horizon' END AS bucket,
               d.order_state,
               count(*) AS tests
        FROM fn_monitoring_due(p_as_of, p_horizon_days) d
        WHERE p_ward_type IS NULL OR d.wardtype = p_ward_type
        GROUP BY 1, 2
        ORDER BY 1, 2
    LOOP
        RAISE NOTICE '  % / %: % test(s)', v_bucket.bucket, v_bucket.order_state, v_bucket.tests;
        CASE v_bucket.order_state
            WHEN 'NotOrdered' THEN v_to_order := v_to_order + v_bucket.tests;
            ELSE v_ordered := v_ordered + v_bucket.tests;
        END CASE;
    END LOOP;

    RAISE NOTICE 'Monitoring worklist as of % (%): % test(s) to order, % already ordered',
        p_as_of, coalesce(p_ward_type, 'all wards'), v_to_order, v_ordered;

    -- 3. Build the query. The ward filter is added only when a ward was given.
    v_sql := $q$
        SELECT d.prescriptioncode,
               d.patientid,
               d.patient_name,
               coalesce(d.wardtype, '-') AS wardtype,
               d.ingredientname,
               d.testcode,
               d.dateissued,
               d.due_date,
               d.days_overdue,
               CASE WHEN d.days_overdue > 60 THEN 'STAT'
                    WHEN d.days_overdue > 0  THEN 'Urgent'
                    ELSE 'Routine' END AS suggested_priority
        FROM fn_monitoring_due($1, $2) d
        WHERE d.order_state = 'NotOrdered'
    $q$;
    IF p_ward_type IS NOT NULL THEN
        v_sql := v_sql || ' AND d.wardtype = $3';
    END IF;
    v_sql := v_sql || ' ORDER BY d.days_overdue DESC, d.prescriptioncode, d.testcode';

    -- 4. Open the REF CURSOR and hand it to the caller.
    OPEN p_cursor FOR EXECUTE v_sql USING p_as_of, p_horizon_days, p_ward_type;
    RETURN p_cursor;
END;
$$;

COMMENT ON FUNCTION fn_monitoring_worklist(date, varchar, integer, refcursor) IS
    'Stage D Function 1: REF CURSOR with monitoring tests to order, most overdue first.';
```

**הוכחה.** קריאה לפונקציה בתוך טרנזקציה וקריאת 15 שורות מהסמן שהיא החזירה, למחלקה גריאטרית:

![Function 1 ב־pgAdmin](screenshots/06-function1-refcursor.jpg)

ההדפסה של הפונקציה מופיעה גם בתחילת ההרצה של Main 1 ([תוכנית ראשית לניטור המעבדה](#monitoring-run)), ו[בדיקת החריגות](#exceptions) מדגימה פנייה למחלקה שאינה קיימת.

<a name="stock-forecast"></a>

### פונקציית תחזית מלאי

**תיאור מילולי.** הפונקציה מקבלת אצוות מלאי ומחזירה **רשומה** מטיפוס מורכב `stock_forecast`: אילו תרופות באצווה, צריכה יומית ממוצעת, השבוע עם הצריכה הגבוהה, כמה ימים המלאי יחזיק, כמה יישאר בעוד 60 יום, כמה יפוג בלי שימוש, הסטטוס, וכמה להזמין.

**איך היא עובדת:**

1. `SELECT * INTO STRICT` טוען את האצווה לרשומה מסוג `medwarehouse%ROWTYPE`. אם אין אצווה כזו, `STRICT` זורק `no_data_found`, והבלוק הפנימי תופס אותה וזורק הודעה ברורה עם HINT.
2. **סמן מפורש עם פרמטרים** `c_weeks(c_inventoryid, c_from, c_to)` מחזיר את הכמות שנופקה בכל אחד מ־12 השבועות האחרונים. הניפוק מגיע לאצווה דרך `prescription → medication → medwarehouse`.
3. לולאת `OPEN / FETCH / EXIT WHEN NOT FOUND / CLOSE` מחשבת **ממוצע משוקלל**: לשבוע הראשון משקל 1 ולאחרון משקל 12, כי צריכה של השבוע שעבר מנבאת יותר טוב מצריכה של לפני שלושה חודשים. באותה לולאה נמצא גם שבוע השיא.
4. ימי כיסוי = מלאי ÷ צריכה יומית. כשאין צריכה בכלל החלוקה זורקת `division_by_zero`, ובלוק `EXCEPTION` מחזיר NULL, כלומר "לא ייגמר".
5. שרשרת `IF / ELSIF` קובעת סטטוס מהדחוף לפחות דחוף: Expired, Critical (מתחת למינימום או פחות מ־14 ימי כיסוי), Reorder (בעוד 60 יום יהיה מתחת למינימום), ExpiringSoon (יישאר מלאי שיפוג), Available.
6. כמות להזמנה: צריכה ל־60 יום + מלאי מינימום − מה שיש, מעוגל כלפי מעלה לעשרות.

```sql
-- Function 2: fn_stock_forecast
-- Forecasts one stock batch of the pharmacy: how much is used per day (weighted
-- moving average of the last 12 weeks, recent weeks weigh more), how many days
-- the stock will last, what will be left at the end of the horizon, how much will
-- expire unused, the status of the batch and how much to order.
--
-- Programming elements: explicit cursor with parameters (OPEN / FETCH / CLOSE),
-- %ROWTYPE record, composite return type, SELECT INTO STRICT, loops, IF/ELSIF
-- branches, nested BEGIN ... EXCEPTION blocks (no_data_found, division_by_zero).
--
-- Use from SQL (pgAdmin):
--   SELECT * FROM fn_stock_forecast(17);
--   SELECT f.* FROM medwarehouse w CROSS JOIN LATERAL fn_stock_forecast(w.inventoryid) f
--   ORDER BY f.days_of_cover NULLS LAST LIMIT 10;

DROP TYPE IF EXISTS stock_forecast CASCADE;
CREATE TYPE stock_forecast AS (
    inventoryid         integer,
    medications         text,
    quantityinstock     integer,
    minimumthreshold    integer,
    expirationdate      date,
    weeks_analysed      integer,
    avg_daily_use       numeric(10,2),
    peak_week_use       integer,
    days_of_cover       numeric(10,1),
    projected_stock     integer,
    expected_waste      integer,
    status              varchar(20),
    suggested_order_qty integer
);

CREATE OR REPLACE FUNCTION fn_stock_forecast(
    p_inventoryid  integer,
    p_as_of        date    DEFAULT DATE '2026-12-01',
    p_horizon_days integer DEFAULT 60
)
RETURNS stock_forecast
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    -- Explicit cursor: dispensed quantity per week for one batch.
    -- Dispensing reaches a batch through prescription -> medication -> medwarehouse.
    c_weeks CURSOR (c_inventoryid integer, c_from date, c_to date) FOR
        SELECT wk.week_start::date AS week_start,
               coalesce(sum(ds.quantitydispensed), 0)::integer AS used
        FROM generate_series(c_from::timestamp, (c_to - 7)::timestamp, interval '7 days') AS wk(week_start)
        LEFT JOIN (prescription pr
                   JOIN medication m  ON m.medicationcode = pr.medicationcode
                   JOIN dispensing ds ON ds.dispenseid = pr.dispenseid)
               ON m.inventoryid = c_inventoryid
              AND ds.dispensestatus IN ('Completed', 'Partially Dispensed')
              AND ds.dispensedate >= wk.week_start
              AND ds.dispensedate <  wk.week_start + interval '7 days'
        GROUP BY wk.week_start
        ORDER BY wk.week_start;

    c_lookback_weeks CONSTANT integer := 12;
    c_critical_days  CONSTANT integer := 14;

    v_batch    medwarehouse%ROWTYPE;
    v_week     record;
    v_result   stock_forecast;
    v_weight   integer := 0;
    v_weighted numeric := 0;
    v_weights  numeric := 0;
    v_days_to_expiry integer;
    v_need     numeric;
BEGIN
    IF p_as_of IS NULL OR p_horizon_days IS NULL OR p_horizon_days <= 0 THEN
        RAISE EXCEPTION 'p_as_of is required and p_horizon_days must be positive (got %, %)', p_as_of, p_horizon_days
            USING ERRCODE = 'invalid_parameter_value';
    END IF;

    -- The batch must exist: STRICT turns "no row" into no_data_found.
    BEGIN
        SELECT * INTO STRICT v_batch
        FROM medwarehouse
        WHERE inventoryid = p_inventoryid;
    EXCEPTION
        WHEN no_data_found THEN
            RAISE EXCEPTION 'Stock batch % does not exist', p_inventoryid
                USING ERRCODE = 'no_data_found',
                      HINT = 'Pick an inventoryid from medwarehouse.';
    END;

    v_result.inventoryid      := v_batch.inventoryid;
    v_result.quantityinstock  := v_batch.quantityinstock;
    v_result.minimumthreshold := v_batch.minimumthreshold;
    v_result.expirationdate   := v_batch.expirationdate;
    v_result.weeks_analysed   := 0;
    v_result.peak_week_use    := 0;

    SELECT coalesce(string_agg(medname || ' ' || dosage, ', ' ORDER BY medname), '(no medication linked)')
    INTO v_result.medications
    FROM medication
    WHERE inventoryid = p_inventoryid;

    -- Weighted moving average: week 1 has weight 1, the latest week has weight 12.
    OPEN c_weeks(p_inventoryid, p_as_of - 7 * c_lookback_weeks, p_as_of);
    LOOP
        FETCH c_weeks INTO v_week;
        EXIT WHEN NOT FOUND;
        v_weight   := v_weight + 1;
        v_weighted := v_weighted + v_week.used * v_weight;
        v_weights  := v_weights + v_weight;
        v_result.weeks_analysed := v_result.weeks_analysed + 1;
        IF v_week.used > v_result.peak_week_use THEN
            v_result.peak_week_use := v_week.used;
        END IF;
    END LOOP;
    CLOSE c_weeks;

    v_result.avg_daily_use := round(v_weighted / v_weights / 7, 2);

    -- Days of cover. With no use at all the division fails and the stock never runs out.
    BEGIN
        v_result.days_of_cover := round(v_batch.quantityinstock / v_result.avg_daily_use, 1);
    EXCEPTION
        WHEN division_by_zero THEN
            v_result.days_of_cover := NULL;
    END;

    v_result.projected_stock :=
        greatest(v_batch.quantityinstock - ceil(v_result.avg_daily_use * p_horizon_days), 0)::integer;

    -- Stock that will still be on the shelf when the batch expires inside the horizon.
    v_days_to_expiry := v_batch.expirationdate - p_as_of;
    IF v_days_to_expiry <= p_horizon_days THEN
        v_result.expected_waste :=
            greatest(v_batch.quantityinstock - ceil(v_result.avg_daily_use * greatest(v_days_to_expiry, 0)), 0)::integer;
    ELSE
        v_result.expected_waste := 0;
    END IF;

    -- Status, from the most urgent to the least.
    IF v_days_to_expiry <= 0 THEN
        v_result.status := 'Expired';
    ELSIF v_batch.quantityinstock < v_batch.minimumthreshold
          OR v_result.days_of_cover < c_critical_days THEN
        v_result.status := 'Critical';
    ELSIF v_result.projected_stock < v_batch.minimumthreshold THEN
        v_result.status := 'Reorder';
    ELSIF v_result.expected_waste > 0 THEN
        v_result.status := 'ExpiringSoon';
    ELSE
        v_result.status := 'Available';
    END IF;

    -- Order quantity: enough for the horizon plus the safety threshold, rounded up to tens.
    IF v_result.status IN ('Critical', 'Reorder', 'Expired') THEN
        v_need := v_result.avg_daily_use * p_horizon_days + v_batch.minimumthreshold
                  - CASE WHEN v_result.status = 'Expired' THEN 0 ELSE v_batch.quantityinstock END;
        v_result.suggested_order_qty := greatest(ceil(v_need / 10.0) * 10, 10)::integer;
    ELSE
        v_result.suggested_order_qty := 0;
    END IF;

    RETURN v_result;
END;
$$;

COMMENT ON FUNCTION fn_stock_forecast(integer, date, integer) IS
    'Stage D Function 2: weighted consumption forecast, days of cover, waste and status of one stock batch.';
```

**הוכחה.** הפונקציה רצה על כל 500 האצוות (`CROSS JOIN LATERAL`), ו־12 האצוות שיחזיקו הכי פחות זמן:

![Function 2 ב־pgAdmin](screenshots/07-function2-forecast.jpg)

לדוגמה, באצווה 86 יש 21 יחידות, הצריכה היא 1.19 ליום, ולכן המלאי יחזיק 17.6 ימים. בעוד 60 יום לא יישאר כלום, ולכן הסטטוס Reorder וההמלצה היא להזמין 70.

<a name="monitoring-orders"></a>

### פרוצדורת יצירת הזמנות ניטור

**תיאור מילולי.** הפרוצדורה סוגרת את הפער שהמבט של שלב ג׳ מצא. לכל מרשם פעיל שצריך בדיקות שלא הוזמנו, היא פותחת הזמנת בדיקה (`testorder`) שמקושרת למרשם, ומתזמנת בדיקת מעבדה (`labtest`) לכל סוג בדיקה חסר. העדיפות נקבעת לפי האיחור: מעל 60 יום STAT, איחור כלשהו Urgent, אחרת Routine. לפני כן היא מבטלת בדיקות אוטומטיות שחיכו יותר מ־30 יום ולא התחילו. כל הרצה נרשמת ב־`program_run_log`.

**איך היא עובדת:**

1. בדיקת פרמטרים: `p_max_orders` חייב להיות חיובי, אחרת חריגה עם HINT שמראה קריאה נכונה.
2. `INSERT … RETURNING runid INTO` פותח שורת יומן.
3. `UPDATE … FROM` מבטל בדיקות אוטומטיות שנתקעו, ו־`GET DIAGNOSTICS v_stale = ROW_COUNT` סופר אותן.
4. **סמן מפורש עם פרמטרים** `c_due(c_as_of, c_ward)` מחזיר שורה אחת לכל מרשם, עם **מערך** של סוגי הבדיקות החסרים (`array_agg`).
5. לכל מרשם יש **בלוק `BEGIN … EXCEPTION` משלו**: `INSERT` להזמנה עם `RETURNING orderid`, ואז לולאת **`FOREACH`** על המערך עם `INSERT` לכל בדיקה. אם מרשם אחד נכשל (מפתח זר, CHECK, NOT NULL), רק הוא מתבטל, נרשם כ"דולג", והריצה ממשיכה.
6. הספירה לפי עדיפות נשמרת ב־JSONB, ובסוף מתעדכנת שורת היומן ונשלחת הודעת סיכום. הערכים חוזרים לקורא דרך פרמטרי `INOUT`.

```sql
-- Procedure 1: pr_generate_monitoring_orders
-- Closes the loop between the two wings: for every active prescription whose drug
-- needs a blood test that nobody ordered yet, it opens a lab test order linked to
-- the prescription and schedules one lab test per missing test type.
--   * Priority follows how late the test is: more than 60 days -> STAT, late -> Urgent, due soon -> Routine.
--   * Before that, it cancels automatic tests that waited more than 30 days and never started.
--   * Every run is written to program_run_log.
--
-- Programming elements: explicit cursor with parameters (OPEN / FETCH / CLOSE),
-- RECORD, FOREACH over an array, DML (INSERT, UPDATE, RETURNING, GET DIAGNOSTICS),
-- a BEGIN ... EXCEPTION block per prescription (one bad row does not stop the run),
-- INOUT parameters, branches.
--
-- Use from SQL (pgAdmin):
--   CALL pr_generate_monitoring_orders(DATE '2026-12-01', 20, 'Cardiology', NULL, NULL, NULL);
CREATE OR REPLACE PROCEDURE pr_generate_monitoring_orders(
    p_as_of          date    DEFAULT DATE '2026-12-01',
    p_max_orders     integer DEFAULT 150,
    p_ward_type      varchar DEFAULT NULL,
    INOUT p_orders_created integer DEFAULT 0,
    INOUT p_tests_created  integer DEFAULT 0,
    INOUT p_skipped        integer DEFAULT 0
)
LANGUAGE plpgsql
AS $$
DECLARE
    -- Explicit cursor: one row per prescription, with the missing test types as an array.
    c_due CURSOR (c_as_of date, c_ward varchar) FOR
        SELECT d.prescriptioncode,
               d.patientid,
               d.doctorid,
               max(d.days_overdue)                              AS worst_overdue,
               array_agg(d.testtypeid ORDER BY d.testcode)      AS testtypes,
               string_agg(d.testcode, ', ' ORDER BY d.testcode) AS testcodes,
               min(d.ingredientname)                            AS ingredientname
        FROM fn_monitoring_due(c_as_of, 7) d
        WHERE d.order_state = 'NotOrdered'
          AND (c_ward IS NULL OR d.wardtype = c_ward)
        GROUP BY d.prescriptioncode, d.patientid, d.doctorid
        ORDER BY worst_overdue DESC, d.prescriptioncode;

    v_rx         record;
    v_testtypeid integer;
    v_orderid    integer;
    v_priority   varchar(20);
    v_runid      integer;
    v_stale      integer;
    v_by_priority jsonb := '{"STAT": 0, "Urgent": 0, "Routine": 0}';
BEGIN
    IF p_as_of IS NULL THEN
        RAISE EXCEPTION 'p_as_of must not be NULL' USING ERRCODE = 'null_value_not_allowed';
    END IF;
    IF p_max_orders IS NULL OR p_max_orders <= 0 THEN
        RAISE EXCEPTION 'p_max_orders must be a positive number, got %', p_max_orders
            USING ERRCODE = 'invalid_parameter_value',
                  HINT = 'Example: CALL pr_generate_monitoring_orders(DATE ''2026-12-01'', 50, NULL, NULL, NULL, NULL);';
    END IF;

    p_orders_created := 0;
    p_tests_created  := 0;
    p_skipped        := 0;

    INSERT INTO program_run_log (programname, asofdate)
    VALUES ('pr_generate_monitoring_orders', p_as_of)
    RETURNING runid INTO v_runid;

    -- Housekeeping: automatic tests that waited more than 30 days and never started are cancelled.
    UPDATE labtest l
    SET status = 'Cancelled'
    FROM testorder o
    WHERE l.orderid = o.orderid
      AND o.ordersource = 'AutoMonitoring'
      AND l.status = 'Scheduled'
      AND l.scheduledat < p_as_of - 30;
    GET DIAGNOSTICS v_stale = ROW_COUNT;
    IF v_stale > 0 THEN
        RAISE NOTICE 'Cancelled % stale automatic test(s)', v_stale;
    END IF;

    OPEN c_due(p_as_of, p_ward_type);
    LOOP
        FETCH c_due INTO v_rx;
        EXIT WHEN NOT FOUND;
        EXIT WHEN p_orders_created >= p_max_orders;

        v_priority := CASE
                          WHEN v_rx.worst_overdue > 60 THEN 'STAT'
                          WHEN v_rx.worst_overdue > 0  THEN 'Urgent'
                          ELSE 'Routine'
                      END;

        BEGIN   -- one subtransaction per prescription
            INSERT INTO testorder (orderedat, priority, notes, patientid, doctorid, prescriptioncode, ordersource)
            VALUES (p_as_of + time '07:00',
                    v_priority,
                    format('Automatic monitoring of %s for prescription %s: %s (worst delay %s days)',
                           v_rx.ingredientname, v_rx.prescriptioncode, v_rx.testcodes, v_rx.worst_overdue),
                    v_rx.patientid,
                    v_rx.doctorid,
                    v_rx.prescriptioncode,
                    'AutoMonitoring')
            RETURNING orderid INTO v_orderid;

            FOREACH v_testtypeid IN ARRAY v_rx.testtypes LOOP
                INSERT INTO labtest (status, performedlocation, scheduledat, orderid, testtypeid)
                VALUES ('Scheduled',
                        'Central Laboratory',
                        (p_as_of + 1) + CASE v_priority WHEN 'STAT' THEN time '07:30'
                                                        WHEN 'Urgent' THEN time '09:00'
                                                        ELSE time '11:00' END,
                        v_orderid,
                        v_testtypeid);
                p_tests_created := p_tests_created + 1;
            END LOOP;

            p_orders_created := p_orders_created + 1;
            v_by_priority := jsonb_set(v_by_priority, ARRAY[v_priority],
                                       to_jsonb((v_by_priority ->> v_priority)::integer + 1));
        EXCEPTION
            WHEN foreign_key_violation OR check_violation OR not_null_violation THEN
                p_skipped := p_skipped + 1;
                RAISE NOTICE 'Skipped prescription %: % (%)', v_rx.prescriptioncode, SQLERRM, SQLSTATE;
        END;
    END LOOP;
    CLOSE c_due;

    UPDATE program_run_log
    SET finishedat   = clock_timestamp(),
        rowsaffected = p_orders_created + p_tests_created + v_stale,
        details      = format('ward=%s orders=%s tests=%s skipped=%s stale_cancelled=%s by_priority=%s',
                              coalesce(p_ward_type, 'all'), p_orders_created, p_tests_created,
                              p_skipped, v_stale, v_by_priority)
    WHERE runid = v_runid;

    RAISE NOTICE 'pr_generate_monitoring_orders: % order(s), % test(s), % skipped, priorities %',
        p_orders_created, p_tests_created, p_skipped, v_by_priority;
END;
$$;

COMMENT ON PROCEDURE pr_generate_monitoring_orders(date, integer, varchar, integer, integer, integer) IS
    'Stage D Procedure 1: opens lab orders for monitoring tests that active prescriptions still need.';
```

**הוכחה.** קריאה עצמאית לפרוצדורה למחלקה גריאטרית, בתוך טרנזקציה שבוטלה אחר כך. פרמטרי ה־INOUT חוזרים כשורה אחת: 25 הזמנות, 49 בדיקות, אף מרשם לא דולג.

![Procedure 1 ב־pgAdmin](screenshots/18-procedure1-call.jpg)

ההרצה המלאה, עם השינוי בבסיס, נמצאת ב־Main 1 ([תוכנית ראשית לניטור המעבדה](#monitoring-run)). יומן ההרצות:

![program_run_log](screenshots/15-program-run-log.jpg)

<a name="stock-maintenance"></a>

### פרוצדורת תחזוקת מלאי

**תיאור מילולי.** בדיקת המלאי הלילית של בית המרקחת. הפרוצדורה עוברת על כל אצווה, קוראת ל־Function 2, ולפי הסטטוס:

- **Expired:** רושמת ב־`stock_movement` מחיקה של כל המלאי שנשאר, ומאפסת את הכמות.
- **Critical / Reorder / Expired:** פותחת בקשת רכש ב־`reorder_request`. אם כבר יש בקשה פתוחה לאותה אצווה, האינדקס הייחודי החלקי זורק `unique_violation`. הפרוצדורה תופסת את החריגה ומעדכנת את הבקשה הקיימת לכמות הגדולה מבין השתיים.
- **כל אצווה:** מקבלת את הסטטוס החדש ואת תאריך הבדיקה.

בסוף היא **מוחקת** (`DELETE`) בקשות פתוחות של אצוות שכבר לא צריכות אותן.

**איך היא עובדת:** סמן מפורש `c_batches … FOR UPDATE` נועל את השורות, וכל עדכון נעשה ב־`UPDATE … WHERE CURRENT OF c_batches`, כלומר על השורה שהסמן עומד עליה. משפט `CASE` בוחר מה לעשות לפי הסטטוס. הרשומות הן `medwarehouse%ROWTYPE` ו־`stock_forecast`.

```sql
-- Procedure 2: pr_pharmacy_stock_maintenance
-- The pharmacy's nightly stock check. For every batch in medwarehouse it calls
-- fn_stock_forecast (Function 2) and then:
--   * Expired       -> writes the remaining stock off (stock_movement) and sets the quantity to 0,
--   * Critical / Reorder / Expired -> opens a purchase request (reorder_request),
--     or raises the quantity of the request that is already open,
--   * every batch   -> gets its new batchstatus and the check date.
-- At the end it deletes open requests that are no longer needed.
--
-- Programming elements: explicit cursor FOR UPDATE with UPDATE ... WHERE CURRENT OF,
-- %ROWTYPE and composite records, CASE statement, a BEGIN ... EXCEPTION block that
-- catches unique_violation, DML (INSERT, UPDATE, DELETE), INOUT parameters, loops.
--
-- Use from SQL (pgAdmin):
--   CALL pr_pharmacy_stock_maintenance(DATE '2026-12-01', 60, NULL, NULL, NULL, NULL);
CREATE OR REPLACE PROCEDURE pr_pharmacy_stock_maintenance(
    p_as_of        date    DEFAULT DATE '2026-12-01',
    p_horizon_days integer DEFAULT 60,
    INOUT p_checked     integer DEFAULT 0,
    INOUT p_flagged     integer DEFAULT 0,
    INOUT p_reorders    integer DEFAULT 0,
    INOUT p_written_off integer DEFAULT 0
)
LANGUAGE plpgsql
AS $$
DECLARE
    c_batches CURSOR FOR
        SELECT * FROM medwarehouse ORDER BY inventoryid FOR UPDATE;

    v_batch     medwarehouse%ROWTYPE;
    v_forecast  stock_forecast;
    v_runid     integer;
    v_updated   integer := 0;
    v_withdrawn integer := 0;
BEGIN
    IF p_as_of IS NULL OR p_horizon_days IS NULL OR p_horizon_days NOT BETWEEN 1 AND 365 THEN
        RAISE EXCEPTION 'p_as_of is required and p_horizon_days must be 1..365 (got %, %)', p_as_of, p_horizon_days
            USING ERRCODE = 'invalid_parameter_value';
    END IF;

    p_checked := 0; p_flagged := 0; p_reorders := 0; p_written_off := 0;

    INSERT INTO program_run_log (programname, asofdate)
    VALUES ('pr_pharmacy_stock_maintenance', p_as_of)
    RETURNING runid INTO v_runid;

    OPEN c_batches;
    LOOP
        FETCH c_batches INTO v_batch;
        EXIT WHEN NOT FOUND;
        p_checked := p_checked + 1;

        v_forecast := fn_stock_forecast(v_batch.inventoryid, p_as_of, p_horizon_days);

        CASE v_forecast.status
            WHEN 'Expired' THEN
                IF v_batch.quantityinstock > 0 THEN
                    INSERT INTO stock_movement (inventoryid, movementtype, quantity, movedon, note)
                    VALUES (v_batch.inventoryid, 'WriteOff', v_batch.quantityinstock, p_as_of,
                            format('Batch %s expired on %s', v_batch.batchnumber, v_batch.expirationdate));
                    p_written_off := p_written_off + v_batch.quantityinstock;
                END IF;
                UPDATE medwarehouse
                SET quantityinstock = 0, batchstatus = 'Expired', lastcheckedon = p_as_of
                WHERE CURRENT OF c_batches;
            WHEN 'Available' THEN
                UPDATE medwarehouse
                SET batchstatus = 'Available', lastcheckedon = p_as_of
                WHERE CURRENT OF c_batches;
            ELSE   -- Critical, Reorder, ExpiringSoon
                UPDATE medwarehouse
                SET batchstatus = v_forecast.status, lastcheckedon = p_as_of
                WHERE CURRENT OF c_batches;
        END CASE;
        v_updated := v_updated + 1;

        IF v_forecast.status <> 'Available' THEN
            p_flagged := p_flagged + 1;
        END IF;

        IF v_forecast.status IN ('Critical', 'Reorder', 'Expired') THEN
            BEGIN
                INSERT INTO reorder_request (inventoryid, requestedqty, reason, createdon, note)
                VALUES (v_batch.inventoryid, v_forecast.suggested_order_qty, v_forecast.status, p_as_of,
                        format('%s: %s in stock, %s per day, %s days of cover',
                               v_forecast.medications, v_batch.quantityinstock,
                               v_forecast.avg_daily_use, coalesce(v_forecast.days_of_cover::text, 'no use')));
                p_reorders := p_reorders + 1;
            EXCEPTION
                WHEN unique_violation THEN
                    -- uq_reorder_request_open allows one open request per batch.
                    UPDATE reorder_request
                    SET requestedqty = greatest(requestedqty, v_forecast.suggested_order_qty),
                        note = note || format(' | rechecked %s', p_as_of)
                    WHERE inventoryid = v_batch.inventoryid AND status = 'Open';
                    RAISE NOTICE 'Batch %: an open request already exists, quantity kept at the larger value',
                        v_batch.inventoryid;
            END;
        END IF;
    END LOOP;
    CLOSE c_batches;

    -- Requests for batches that recovered are withdrawn.
    DELETE FROM reorder_request r
    USING medwarehouse w
    WHERE r.inventoryid = w.inventoryid
      AND r.status = 'Open'
      AND w.batchstatus IN ('Available', 'ExpiringSoon');
    GET DIAGNOSTICS v_withdrawn = ROW_COUNT;

    UPDATE program_run_log
    SET finishedat   = clock_timestamp(),
        rowsaffected = v_updated + p_reorders + v_withdrawn,
        details      = format('horizon=%s checked=%s flagged=%s new_requests=%s withdrawn=%s written_off=%s',
                              p_horizon_days, p_checked, p_flagged, p_reorders, v_withdrawn, p_written_off)
    WHERE runid = v_runid;

    RAISE NOTICE 'pr_pharmacy_stock_maintenance: % batch(es) checked, % flagged, % new request(s), % withdrawn, % unit(s) written off',
        p_checked, p_flagged, p_reorders, v_withdrawn, p_written_off;
END;
$$;

COMMENT ON PROCEDURE pr_pharmacy_stock_maintenance(date, integer, integer, integer, integer, integer) IS
    'Stage D Procedure 2: nightly stock check: batch status, write-offs and purchase requests.';
```

**הוכחה.** ב־1.12.2026 עוד אין אצווה שפג תוקפה, ולכן את ענף ה־Expired הרצנו "כאילו" ב־20.1.2027, בתוך טרנזקציה שבוטלה. 20 אצוות פגו, המלאי שלהן נמחק (5,024 יחידות), הכמות התאפסה ונפתחה להן בקשת רכש:

![Procedure 2, ענף Expired](screenshots/16-procedure2-expired-branch.jpg)

הריצה הרגילה, עם השינוי בבסיס, נמצאת ב־Main 2 ([תוכנית ראשית למלאי בית המרקחת](#stock-run)), והטיפול ב־`unique_violation` מופיע ב[בדיקות החריגות](#exceptions).

<a name="status-trigger"></a>

### טריגר לשמירה על מעברי סטטוס של מרשמים

**תיאור מילולי.** טריגר **BEFORE UPDATE OF status** על `prescription`. למרשם יש מחזור חיים קבוע:

```
Pending ──► Active ──► Completed
   │           │
   └──► Cancelled ◄──┘        Completed ו־Cancelled הם סופיים
```

הטריגר:

1. **דוחה** כל שינוי אחר בחריגה עם קוד SQLSTATE משלנו, `HS001`, ו־HINT שאומר מה כן מותר.
2. **מחתים** את `statuschangedat` ו**רושם** שורה ב־`prescription_status_history`.
3. כשמרשם **מבוטל**, הוא **מבטל** את בדיקות הניטור שלו שעוד לא התחילו (UPDATE על `labtest`) ומוריד את דגל הבדיקה לרוקח.

הטריגר רץ רק כשהסטטוס באמת משתנה, בזכות `WHEN (OLD.status IS DISTINCT FROM NEW.status)`. המעברים המותרים נשמרים במערך, ולולאת `FOREACH` בודקת אם הסטטוס החדש נמצא בו.

```sql
-- Trigger 1 (BEFORE UPDATE): trg_prescription_status_guard on prescription
-- A prescription moves through a fixed life cycle:
--     Pending -> Active -> Completed
--     Pending -> Cancelled,  Active -> Cancelled
-- Completed and Cancelled are final. The trigger:
--   1. rejects any other change with an exception (custom SQLSTATE HS001),
--   2. stamps statuschangedat and writes a row to prescription_status_history,
--   3. when a prescription is cancelled, cancels its monitoring lab tests that
--      have not started yet, and clears the pharmacist review flag.
--
-- Programming elements: trigger function, OLD/NEW records, TG_OP, FOREACH over an
-- array, IF/CASE branches, RAISE EXCEPTION with custom ERRCODE and HINT,
-- DML on two other tables, GET DIAGNOSTICS.
CREATE OR REPLACE FUNCTION trg_fn_prescription_status_guard()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_allowed   text[];
    v_next      text;
    v_is_legal  boolean := false;
    v_cancelled integer := 0;
BEGIN
    v_allowed := CASE OLD.status
                     WHEN 'Pending' THEN ARRAY['Active', 'Cancelled']
                     WHEN 'Active'  THEN ARRAY['Completed', 'Cancelled']
                     ELSE ARRAY[]::text[]          -- Completed and Cancelled are final
                 END;

    FOREACH v_next IN ARRAY v_allowed LOOP
        IF v_next = NEW.status THEN
            v_is_legal := true;
            EXIT;
        END IF;
    END LOOP;

    IF NOT v_is_legal THEN
        RAISE EXCEPTION 'Illegal status change for prescription %: % -> %',
                        OLD.prescriptioncode, OLD.status, NEW.status
            USING ERRCODE = 'HS001',
                  HINT = CASE WHEN cardinality(v_allowed) = 0
                              THEN format('%s is a final status and cannot change.', OLD.status)
                              ELSE 'Allowed next status: ' || array_to_string(v_allowed, ' or ')
                         END;
    END IF;

    NEW.statuschangedat := clock_timestamp();

    INSERT INTO prescription_status_history (prescriptioncode, oldstatus, newstatus, note)
    VALUES (OLD.prescriptioncode, OLD.status, NEW.status,
            format('%s by %s', TG_OP, current_user));

    IF NEW.status = 'Cancelled' THEN
        UPDATE labtest l
        SET status = 'Cancelled'
        FROM testorder o
        WHERE l.orderid = o.orderid
          AND o.prescriptioncode = OLD.prescriptioncode
          AND l.status = 'Scheduled';
        GET DIAGNOSTICS v_cancelled = ROW_COUNT;

        NEW.reviewrequired := false;
        IF v_cancelled > 0 THEN
            RAISE NOTICE 'Prescription % cancelled: % scheduled monitoring test(s) cancelled too',
                OLD.prescriptioncode, v_cancelled;
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_prescription_status_guard ON prescription;
CREATE TRIGGER trg_prescription_status_guard
    BEFORE UPDATE OF status ON prescription
    FOR EACH ROW
    WHEN (OLD.status IS DISTINCT FROM NEW.status)
    EXECUTE FUNCTION trg_fn_prescription_status_guard();

COMMENT ON TRIGGER trg_prescription_status_guard ON prescription IS
    'Stage D Trigger 1: enforces the prescription life cycle, keeps history, cancels pending monitoring tests.';
```

**הוכחה.** [Proof_Trigger1_StatusGuard.sql](Proof_Trigger1_StatusGuard.sql) לוקח את המרשם הראשון שקיבל הזמנה אוטומטית (50472, פעיל, עם 3 בדיקות מתוזמנות) ומבטל אותו. אחר כך הוא מנסה להחזיר אותו ל־Active, ולהחזיר מרשם שהושלם ל־Pending:

![Trigger 1 — הודעות](screenshots/08-trigger1-proof-messages.jpg)

הבסיס התעדכן: שורת היסטוריה, זמן השינוי, הסטטוס החדש ו־3 בדיקות שבוטלו:

![Trigger 1 — מה השתנה](screenshots/09-trigger1-history.jpg)

והחריגה עצמה, כשמריצים את ה־UPDATE הלא חוקי לבד:

![Trigger 1 — חריגה](screenshots/10-trigger1-raw-error.jpg)

<a name="result-trigger"></a>

### טריגר ליצירת התראה מתוצאת ניטור

**תיאור מילולי.** טריגר **AFTER INSERT OR UPDATE OF isabnormal** על `testresult`, והוא חוצה אגפים. כשמגיעה תוצאה לבדיקה שמנטרת מרשם:

- **תוצאה חריגה** (INSERT, או UPDATE מתקין לחריג) פותחת `labalert` שמצביע על המרשם. החומרה תלויה בתרופה: תרופה מיוחדת Critical, תרופת קירור High, ואם המטופל עדיין לוקח את התרופה לפחות High. בנוסף המרשם מסומן `reviewrequired` לרוקח.
- **תיקון לתקין** (UPDATE מחריג לתקין) סוגר את ההתראות הפתוחות של התוצאה, ומוריד את הדגל אם לא נשארה התראה פתוחה אחרת למרשם.
- **בדיקה רגילה** שלא מנטרת מרשם: הטריגר מזהה ב־`IF NOT FOUND` ויוצא בלי לעשות כלום.

```sql
-- Trigger 2 (AFTER INSERT OR UPDATE): trg_monitoring_result_alert on testresult
-- A cross-wing trigger. When a lab result arrives for a test that monitors a
-- prescription (testorder.prescriptioncode is set):
--   * abnormal result  -> opens a lab alert that points at the prescription, with a
--     severity that depends on the drug (Special -> Critical, Fridge -> High,
--     still Active -> at least High), and flags the prescription for pharmacist review;
--   * result corrected from abnormal to normal (UPDATE) -> resolves the open alerts
--     and clears the review flag when no other open alert remains.
-- Ordinary lab tests that do not monitor a prescription are left alone.
--
-- Programming elements: trigger function, TG_OP, OLD/NEW, SELECT INTO a RECORD with
-- FOUND, IF/ELSIF/CASE, DML (INSERT, UPDATE) in two wings, RETURNING, GET DIAGNOSTICS.
CREATE OR REPLACE FUNCTION trg_fn_monitoring_result_alert()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_ctx      record;
    v_severity varchar(20);
    v_alertid  integer;
    v_resolved integer := 0;
BEGIN
    SELECT o.prescriptioncode,
           pr.status AS rx_status,
           t.testcode,
           coalesce(NEW.unit, t.defaultunit) AS unit,
           a.ingredientname,
           m.medname,
           CASE WHEN s.medicationcode IS NOT NULL THEN 'Special'
                WHEN f.medicationcode IS NOT NULL THEN 'Fridge'
                ELSE 'Regular' END AS medication_type
    INTO v_ctx
    FROM labtest l
    JOIN testorder o         ON o.orderid = l.orderid
    JOIN testtype t          ON t.testtypeid = l.testtypeid
    JOIN prescription pr     ON pr.prescriptioncode = o.prescriptioncode
    JOIN medication m        ON m.medicationcode = pr.medicationcode
    JOIN activeingredient a  ON a.ingredientid = m.ingredientid
    LEFT JOIN specialmed s   ON s.medicationcode = m.medicationcode
    LEFT JOIN fridgemed f    ON f.medicationcode = m.medicationcode
    WHERE l.labtestid = NEW.labtestid;

    IF NOT FOUND THEN
        RETURN NULL;                         -- not a monitoring test
    END IF;

    IF NEW.isabnormal AND (TG_OP = 'INSERT' OR NOT OLD.isabnormal) THEN
        v_severity := CASE v_ctx.medication_type
                          WHEN 'Special' THEN 'Critical'
                          WHEN 'Fridge'  THEN 'High'
                          ELSE 'Medium'
                      END;
        IF v_ctx.rx_status = 'Active' AND v_severity = 'Medium' THEN
            v_severity := 'High';            -- the patient is still taking the drug
        END IF;

        IF EXISTS (SELECT 1 FROM labalert WHERE resultid = NEW.resultid AND status <> 'Resolved') THEN
            RAISE NOTICE 'Result % already has an open alert', NEW.resultid;
        ELSE
            INSERT INTO labalert (severity, message, status, resultid, prescriptioncode)
            VALUES (v_severity,
                    format('Monitoring of %s (%s), prescription %s: %s = %s %s is abnormal. Review the dose.',
                           v_ctx.ingredientname, v_ctx.medname, v_ctx.prescriptioncode, v_ctx.testcode,
                           coalesce(NEW.numericvalue::text, NEW.textvalue), coalesce(v_ctx.unit, '')),
                    'Open', NEW.resultid, v_ctx.prescriptioncode)
            RETURNING alertid INTO v_alertid;
            RAISE NOTICE 'Alert % (%) opened for prescription %', v_alertid, v_severity, v_ctx.prescriptioncode;
        END IF;

        IF v_ctx.rx_status = 'Active' THEN
            UPDATE prescription
            SET reviewrequired = true
            WHERE prescriptioncode = v_ctx.prescriptioncode
              AND NOT reviewrequired;
        END IF;

    ELSIF TG_OP = 'UPDATE' AND OLD.isabnormal AND NOT NEW.isabnormal THEN
        UPDATE labalert
        SET status = 'Resolved',
            acknowledgedat = greatest(clock_timestamp()::timestamp, createdat)
        WHERE resultid = NEW.resultid
          AND status <> 'Resolved';
        GET DIAGNOSTICS v_resolved = ROW_COUNT;

        UPDATE prescription pr
        SET reviewrequired = false
        WHERE pr.prescriptioncode = v_ctx.prescriptioncode
          AND pr.reviewrequired
          AND NOT EXISTS (SELECT 1 FROM labalert la
                          WHERE la.prescriptioncode = pr.prescriptioncode
                            AND la.status <> 'Resolved');

        RAISE NOTICE 'Result % corrected to normal: % alert(s) resolved', NEW.resultid, v_resolved;
    END IF;

    RETURN NULL;                             -- AFTER trigger: the return value is ignored
END;
$$;

DROP TRIGGER IF EXISTS trg_monitoring_result_alert ON testresult;
CREATE TRIGGER trg_monitoring_result_alert
    AFTER INSERT OR UPDATE OF isabnormal ON testresult
    FOR EACH ROW
    EXECUTE FUNCTION trg_fn_monitoring_result_alert();

COMMENT ON TRIGGER trg_monitoring_result_alert ON testresult IS
    'Stage D Trigger 2: abnormal monitoring result -> alert linked to the prescription and review flag.';
```

**הוכחה.** [Proof_Trigger2_MonitoringAlert.sql](Proof_Trigger2_MonitoringAlert.sql) מבצע בדיקה מתוזמנת של מרשם 69888, מכניס תוצאה חריגה (INSERT), ואז מתקן אותה לתקינה (UPDATE):

![Trigger 2 — הודעות](screenshots/11-trigger2-proof-messages.jpg)

ובהרצה חיה, בתוך טרנזקציה שבוטלה: התוצאה מסומנת שוב כחריגה ב־UPDATE, ונפתחת התראה חדשה (3884) לצד ההתראה הסגורה (3883), והמרשם מסומן לרוקח:

![Trigger 2 — UPDATE](screenshots/12-trigger2-live-update.jpg)

<a name="monitoring-run"></a>

### תוכנית ראשית לניטור המעבדה

**תיאור מילולי.** תוכנית ראשית (בלוק `DO`) שקוראת ל־**Function 1** ול־**Procedure 1** עבור מחלקת קרדיולוגיה:

1. קוראת ל־`fn_monitoring_worklist`, מקבלת REF CURSOR, קוראת ממנו ב־`FETCH` בלולאה ומדפיסה את 10 הבדיקות המאחרות ביותר.
2. קוראת ל־`pr_generate_monitoring_orders`, ומקבלת בחזרה את מספר ההזמנות, הבדיקות והדילוגים דרך פרמטרי ה־INOUT.
3. קוראת שוב לפונקציה, סופרת מה נשאר, ובודקת שהרשימה קטנה בדיוק במספר הבדיקות שתוזמנו.
4. מסמנת שבדיקה אחת מהבדיקות שהוזמנו בוצעה, ומכניסה לה תוצאה חריגה להדגמה. ה־`INSERT` ל־`testresult` מפעיל את **Trigger 2**, והתוכנית קוראת מ־`labalert` את ההתראה שהוא פתח ומדפיסה אותה.

בלוק `EXCEPTION WHEN OTHERS` מדפיס את השגיאה ואת ה־SQLSTATE וזורק אותה הלאה, כדי שכישלון לא יעבור בשקט. אחרי הבלוק, `SELECT` מראה את ההזמנות החדשות.

```sql
-- Main program 1: the lab's monitoring run for one ward (Cardiology).
-- Calls Function 1 (fn_monitoring_worklist) and Procedure 1 (pr_generate_monitoring_orders):
--   step 1  the function returns a REF CURSOR; the program reads it and prints the 10 most overdue tests,
--   step 2  the procedure opens lab orders for up to 150 prescriptions of the ward,
--   step 3  the function is called again to show how much of the worklist is left,
--   step 4  the lab performs one of the ordered tests; its abnormal result fires Trigger 2.
-- In pgAdmin: run the whole file (F5). The printout is in the Messages tab,
-- and the SELECT at the end shows the new orders in Data Output.
DO $$
DECLARE
    c_as_of      CONSTANT date    := DATE '2026-12-01';
    c_ward       CONSTANT varchar := 'Cardiology';
    c_max_orders CONSTANT integer := 150;
    v_cursor  refcursor;
    v_item    record;
    v_before  integer := 0;
    v_after   integer := 0;
    v_orders  integer;
    v_tests   integer;
    v_skipped integer;
    v_test    record;
    v_alert   record;
BEGIN
    RAISE NOTICE '=== Main 1: lab monitoring run for % as of % ===', c_ward, c_as_of;

    -- Step 1: Function 1 -> REF CURSOR
    v_cursor := fn_monitoring_worklist(c_as_of, c_ward, 7, 'main1_before');
    LOOP
        FETCH v_cursor INTO v_item;
        EXIT WHEN NOT FOUND;
        v_before := v_before + 1;
        IF v_before <= 10 THEN
            RAISE NOTICE '%. prescription % | % | % -> % | due % | % days late | %',
                v_before, v_item.prescriptioncode, v_item.patient_name, v_item.ingredientname,
                v_item.testcode, v_item.due_date, v_item.days_overdue, v_item.suggested_priority;
        END IF;
    END LOOP;
    CLOSE v_cursor;
    RAISE NOTICE 'Tests waiting to be ordered: %', v_before;

    -- Step 2: Procedure 1
    CALL pr_generate_monitoring_orders(c_as_of, c_max_orders, c_ward, v_orders, v_tests, v_skipped);

    -- Step 3: Function 1 again
    v_cursor := fn_monitoring_worklist(c_as_of, c_ward, 7, 'main1_after');
    LOOP
        FETCH v_cursor INTO v_item;
        EXIT WHEN NOT FOUND;
        v_after := v_after + 1;
    END LOOP;
    CLOSE v_cursor;

    RAISE NOTICE 'Before: % | orders opened: % | tests scheduled: % | skipped: % | after: %',
        v_before, v_orders, v_tests, v_skipped, v_after;

    IF v_before - v_after <> v_tests THEN
        RAISE WARNING 'Expected the worklist to shrink by %, it shrank by %', v_tests, v_before - v_after;
    ELSE
        RAISE NOTICE 'Check passed: the worklist shrank by exactly the number of scheduled tests.';
    END IF;

    -- Step 4: an abnormal result arrives -> Trigger 2
    SELECT l.labtestid, l.testtypeid, o.prescriptioncode
    INTO v_test
    FROM labtest l
    JOIN testorder o ON o.orderid = l.orderid
    WHERE o.ordersource = 'AutoMonitoring' AND l.status = 'Scheduled'
    ORDER BY l.labtestid DESC
    LIMIT 1;

    IF NOT FOUND THEN
        RAISE NOTICE 'No scheduled test is waiting, so Trigger 2 was not fired.';
    ELSE
        UPDATE labtest
        SET status = 'Completed',
            scheduledat = c_as_of + time '12:00',
            startedat   = c_as_of + time '12:00',
            completedat = c_as_of + time '13:00',
            technicianid = (SELECT min(technicianid) FROM labtechnician)
        WHERE labtestid = v_test.labtestid;

        INSERT INTO testresult (numericvalue, resultedat, isabnormal, labtestid)
        SELECT 1.25 * max(r.numericvalue), c_as_of + time '14:00', true, v_test.labtestid
        FROM testresult r
        JOIN labtest l ON l.labtestid = r.labtestid
        WHERE l.testtypeid = v_test.testtypeid;

        SELECT a.alertid, a.severity, a.status, a.message
        INTO v_alert
        FROM labalert a
        WHERE a.prescriptioncode = v_test.prescriptioncode
        ORDER BY a.alertid DESC
        LIMIT 1;
        RAISE NOTICE 'Trigger 2 fired: alert % | % | % | %',
            v_alert.alertid, v_alert.severity, v_alert.status, v_alert.message;
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Main 1 stopped: % (SQLSTATE %)', SQLERRM, SQLSTATE;
        RAISE;
END;
$$;

-- What changed in the database: the automatic orders and their tests.
SELECT o.orderid, o.priority, o.prescriptioncode, o.patientid,
       string_agg(t.testcode, ', ' ORDER BY t.testcode) AS tests,
       min(l.scheduledat) AS scheduled_for, o.notes
FROM testorder o
JOIN labtest l  ON l.orderid = o.orderid
JOIN testtype t ON t.testtypeid = l.testtypeid
WHERE o.ordersource = 'AutoMonitoring'
GROUP BY o.orderid
ORDER BY o.orderid
LIMIT 20;
```

**הוכחה.** הפונקציה מצאה 210 בדיקות שחסרות בקרדיולוגיה. הפרוצדורה פתחה 95 הזמנות עם 210 בדיקות. אחר כך נשארו 0:

![Main 1 — הודעות](screenshots/02-main1-messages.jpg)

השינוי בבסיס: ההזמנות האוטומטיות החדשות, עם הבדיקות שלהן והמועד שנקבע:

![Main 1 — ההזמנות שנוצרו](screenshots/03-main1-data.jpg)

שלב 4: התוצאה החריגה הפעילה את Trigger 2, והוא פתח התראה. שני הצילומים למעלה הם מ־19.12, לפני שנוסף שלב 4, ולכן זה הפלט שלו מהבנייה של 28.12:

```text
Alert 3883 (High) opened for prescription 52760
Trigger 2 fired: alert 3883 | High | Open | Monitoring of semaglutide (Ozempic 109), prescription 52760: GLU = 210.000 mg/dL is abnormal. Review the dose.
```

[הפלט המלא](audit/Main1_LabMonitoringRun.log)

<a name="stock-run"></a>

### תוכנית ראשית למלאי בית המרקחת

**תיאור מילולי.** תוכנית ראשית שקוראת ל־**Function 2** ול־**Procedure 2**:

1. מריצה את `fn_stock_forecast` על כל האצוות, ממיינת לפי ימי כיסוי ומדפיסה את 5 האצוות שייגמרו ראשונות.
2. קוראת ל־`pr_pharmacy_stock_maintenance` לאופק של 60 יום.
3. מסכמת את המלאי לפי `batchstatus` בלולאת `FOR`.
4. בוחרת מרשם ממתין שהתרופה שלו במלאי תקין והופכת אותו לפעיל. ה־`UPDATE` ל־`prescription.status` מפעיל את **Trigger 1**, והתוכנית קוראת את השורה שהוא כתב ב־`prescription_status_history` ומדפיסה אותה.

```sql
-- Main program 2: the pharmacy's nightly stock run.
-- Calls Function 2 (fn_stock_forecast) and Procedure 2 (pr_pharmacy_stock_maintenance):
--   step 1  forecasts every batch with the function and prints the 5 with the fewest days of cover,
--   step 2  the procedure updates every batch and opens purchase requests,
--   step 3  prints the result of the run by batch status,
--   step 4  activates one waiting prescription whose medicine is in stock; this fires Trigger 1.
-- In pgAdmin: run the whole file (F5). The printout is in the Messages tab,
-- and the SELECT at the end shows the purchase requests in Data Output.
DO $$
DECLARE
    c_as_of   CONSTANT date    := DATE '2026-12-01';
    c_horizon CONSTANT integer := 60;
    v_batch    record;
    v_forecast stock_forecast;
    v_status   record;
    v_rank     integer := 0;
    v_checked  integer;
    v_flagged  integer;
    v_reorders integer;
    v_written  integer;
    v_rx       record;
    v_history  record;
BEGIN
    RAISE NOTICE '=== Main 2: pharmacy stock run as of %, horizon % days ===', c_as_of, c_horizon;

    -- Step 1: Function 2 for every batch, the 5 tightest batches are printed.
    FOR v_batch IN
        SELECT w.inventoryid
        FROM medwarehouse w
        CROSS JOIN LATERAL fn_stock_forecast(w.inventoryid, c_as_of, c_horizon) f
        ORDER BY f.days_of_cover NULLS LAST, w.inventoryid
        LIMIT 5
    LOOP
        v_forecast := fn_stock_forecast(v_batch.inventoryid, c_as_of, c_horizon);
        v_rank := v_rank + 1;
        RAISE NOTICE '%. batch % (%) | stock % / min % | % per day | % days of cover | in % days: % | % | order %',
            v_rank, v_forecast.inventoryid, v_forecast.medications, v_forecast.quantityinstock,
            v_forecast.minimumthreshold, v_forecast.avg_daily_use, v_forecast.days_of_cover,
            c_horizon, v_forecast.projected_stock, v_forecast.status, v_forecast.suggested_order_qty;
    END LOOP;

    -- Step 2: Procedure 2
    CALL pr_pharmacy_stock_maintenance(c_as_of, c_horizon, v_checked, v_flagged, v_reorders, v_written);

    -- Step 3: the stock after the run
    FOR v_status IN
        SELECT batchstatus, count(*) AS batches, sum(quantityinstock) AS units
        FROM medwarehouse
        GROUP BY batchstatus
        ORDER BY batches DESC
    LOOP
        RAISE NOTICE '  %: % batch(es), % unit(s)', rpad(v_status.batchstatus, 12), v_status.batches, v_status.units;
    END LOOP;

    RAISE NOTICE 'Checked %, flagged %, new purchase requests %, units written off %',
        v_checked, v_flagged, v_reorders, v_written;

    -- Step 4: a waiting prescription becomes active -> Trigger 1
    SELECT pr.prescriptioncode, m.medname
    INTO v_rx
    FROM prescription pr
    JOIN medication m   ON m.medicationcode = pr.medicationcode
    JOIN medwarehouse w ON w.inventoryid = m.inventoryid
    WHERE pr.status = 'Pending' AND pr.dateissued <= c_as_of AND w.batchstatus = 'Available'
    ORDER BY pr.dateissued DESC, pr.prescriptioncode
    LIMIT 1;

    IF NOT FOUND THEN
        RAISE NOTICE 'No waiting prescription was found, so Trigger 1 was not fired.';
    ELSE
        UPDATE prescription
        SET status = 'Active'
        WHERE prescriptioncode = v_rx.prescriptioncode;

        SELECT h.oldstatus, h.newstatus
        INTO v_history
        FROM prescription_status_history h
        WHERE h.prescriptioncode = v_rx.prescriptioncode
        ORDER BY h.historyid DESC
        LIMIT 1;
        RAISE NOTICE 'Trigger 1 fired: prescription % (%) changed from % to %, saved in the history table',
            v_rx.prescriptioncode, v_rx.medname, v_history.oldstatus, v_history.newstatus;
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Main 2 stopped: % (SQLSTATE %)', SQLERRM, SQLSTATE;
        RAISE;
END;
$$;

-- What changed in the database: the open purchase requests.
SELECT r.requestid, r.inventoryid, w.batchnumber, w.batchstatus, w.quantityinstock,
       w.minimumthreshold, r.requestedqty, r.reason, r.createdon, r.note
FROM reorder_request r
JOIN medwarehouse w ON w.inventoryid = r.inventoryid
WHERE r.status = 'Open'
ORDER BY r.reason, r.inventoryid;
```

**הוכחה.** 500 אצוות נבדקו: 449 תקינות, 29 עם מלאי שיפוג, 18 להזמנה, 4 קריטיות. נפתחו 22 בקשות רכש:

![Main 2 — הודעות](screenshots/04-main2-messages.jpg)

השינוי בבסיס: בקשות הרכש הפתוחות, עם הסטטוס החדש של כל אצווה:

![Main 2 — בקשות הרכש](screenshots/05-main2-data.jpg)

שלב 4: הפעלת המרשם הפעילה את Trigger 1, והוא רשם את השינוי בהיסטוריה. גם כאן הצילומים הם מ־19.12, וזה הפלט מהבנייה של 28.12:

```text
Trigger 1 fired: prescription 50665 (Morphine 26) changed from Pending to Active, saved in the history table
```

[הפלט המלא](audit/Main2_PharmacyStockRun.log)

<a name="programming-elements"></a>

### אלמנטים של PL/pgSQL בתוכניות

| אלמנט שהמרצה ביקשה | איפה בדיוק |
|---|---|
| **Cursor מרומז** | F1: `FOR v_bucket IN SELECT …` ו־`SELECT … INTO`. F2: `SELECT … INTO STRICT`. M2: `FOR v_batch IN SELECT …`. M1 ו־M2, שלב 4: `SELECT … INTO` עם `IF NOT FOUND`. T2: `SELECT … INTO` עם `IF NOT FOUND` |
| **Cursor מפורש** | F2: `c_weeks` עם פרמטרים, `OPEN / FETCH / CLOSE`. P1: `c_due` עם פרמטרים. P2: `c_batches … FOR UPDATE` עם `WHERE CURRENT OF` |
| **החזרת Ref Cursor** | F1 מחזירה `refcursor` שנפתח ב־`OPEN … FOR EXECUTE … USING`. M1 קוראת ממנו ב־`FETCH` |
| **פקודות DML** | P1: `INSERT` ×3, `UPDATE` ×2. P2: `INSERT` ×3, `UPDATE` ×5, `DELETE`. T1: `INSERT`, `UPDATE`. T2: `INSERT`, `UPDATE` ×3. M1: `INSERT`, `UPDATE`. M2: `UPDATE` |
| **הסתעפויות** | `IF / ELSIF` בכל התוכניות. משפט `CASE` ב־F1 וב־P2. ביטוי `CASE` ב־P1, T1 ו־T2 |
| **לולאות** | `LOOP … EXIT WHEN` (F2, P1, P2, M1), `FOR … IN query` (F1, M2), `FOREACH … IN ARRAY` (P1, T1) |
| **Exception** | ראו [בדיקות חריגות](#exceptions): תשעה מקרים, כולל קוד משלנו `HS001`, `GET STACKED DIAGNOSTICS` ובלוקים מקוננים |
| **רשומות** | `RECORD` (F1, F2, P1, T2, M1, M2), `medwarehouse%ROWTYPE` (F2, P2), טיפוס מורכב `stock_forecast` (F2, P2, M2), `OLD` ו־`NEW` (T1, T2) |
| **עוד** | SQL דינמי, פרמטרי `INOUT`, `RETURNING … INTO`, `GET DIAGNOSTICS`, JSONB, טריגר עם `WHEN`, אינדקס ייחודי חלקי |

[לתוכן העניינים](#contents)

<a name="restore-d"></a>

## הרצה, גיבוי ובדיקות

<a name="backup4"></a>

### הרצה, גיבוי ושחזור של סביבת התוכניות

**בנייה בפקודה אחת** (PowerShell, מתוך התיקייה, Docker Desktop פתוח):

```powershell
.\stage-d.ps1 up            # מעלה PostgreSQL (55434) ו־pgAdmin (18082)
.\stage-d.ps1 rebuild       # משחזר את backup3 של שלב ג׳ ל־hospital_stage4 ומריץ את כל הקבצים לפי הסדר
.\stage-d.ps1 backup        # יוצר backup4.dump ו־backup4.sql
.\stage-d.ps1 restore-test  # משחזר את backup4 לבסיס ריק ומריץ עליו את TestPrograms.sql
```

**סדר ההרצה ב־`rebuild`** ([build_stage_d.sh](scripts/build_stage_d.sh)): `AlterTable` → העזר → F1 → F2 → P1 → P2 → T1 → T2 → Main 1 → Main 2 → ארבעת קובצי ההוכחה → `TestPrograms`. הפלט של כל קובץ נשמר ב־[audit/](audit/).

**הרצה ב־pgAdmin.** כל הקבצים הם SQL רגיל, בלי פקודות psql, ולכן אפשר לפתוח אותם ב־Query Tool ולהריץ ב־F5. את ההדפסות רואים בלשונית Messages ואת השאילתה האחרונה בלשונית Data Output.

**הגיבוי.**

| קובץ | פורמט | גודל | SHA-256 |
|---|---|---|---|
| [backup4.dump](backup4.dump) | Custom (`pg_dump -Fc -O -x`) | 1.4 MB | `4a2f6906…4d36d849` |
| [backup4.sql](backup4.sql) | SQL רגיל (`pg_dump -Fp -O -x`) | 9.0 MB | `645efcfd…ddc4eca7` |

הגיבוי נוצר מחדש ב־28.12.2026, אחרי הוספת שלב 4, ושוחזר לבסיס ריק ב־PostgreSQL 16.16 (12 מתוך 12). ה־CI משחזר אותו שוב ב־Docker ‏(`restore-test`) בכל push. [הטביעות המלאות](audit/backup4_sha256.txt).

```powershell
# שחזור ידני במחשב אחר
createdb hospital_stage4
pg_restore --no-owner --no-privileges -d hospital_stage4 backup4.dump
psql -d hospital_stage4 -f TestPrograms.sql
```

**CI.** [ה־workflow](../../.github/workflows/stage-d-programs.yml) רץ בכל push לתיקייה הזו: שרת של GitHub משחזר את `backup3`, מריץ את כל התוכניות וההוכחות, ואז משחזר את `backup4` ומריץ עליו את הבדיקות.

<a name="exceptions"></a>

### בדיקות חריגות

| איפה | החריגה | איך מטפלים |
|---|---|---|
| F1 | מחלקה לא קיימת → `invalid_parameter_value` (22023) עם HINT של כל המחלקות | נזרקת לקורא |
| F1 | תאריך חסר → `null_value_not_allowed`, אופק לא חוקי → `invalid_parameter_value` | נזרקת לקורא |
| F2 | אצווה לא קיימת → `no_data_found` מ־`SELECT INTO STRICT` | נתפסת בבלוק פנימי ונזרקת מחדש עם הודעה ברורה |
| F2 | צריכה אפס → `division_by_zero` | נתפסת: ימי הכיסוי NULL |
| P1 | `p_max_orders` לא חיובי → `invalid_parameter_value` | נזרקת לקורא, עם HINT |
| P1 | מפתח זר / CHECK / NOT NULL במרשם אחד | נתפסת בבלוק של המרשם: רק הוא מתבטל, הריצה ממשיכה |
| P2 | בקשת רכש כפולה → `unique_violation` | נתפסת: הבקשה הקיימת מתעדכנת |
| T1 | מעבר סטטוס לא חוקי → `HS001`, קוד משלנו | נזרקת: ה־UPDATE נכשל |
| M1, M2 | כל שגיאה (`WHEN OTHERS`) | מודפסת עם SQLSTATE ונזרקת הלאה |

[Proof_Exceptions.sql](Proof_Exceptions.sql) קורא לכל תוכנית עם ערך שגוי, תופס את החריגה ומדפיס אותה עם `GET STACKED DIAGNOSTICS`. בסוף הוא מריץ את Procedure 2 פעם שנייה על אותו תאריך: כל 22 הבקשות כבר קיימות, `unique_violation` נתפס 22 פעמים, ונפתחו 0 בקשות חדשות:

![חריגות](screenshots/14-exceptions-proof.jpg)

והחריגה של Function 1 כשהיא לא נתפסת:

![Function 1 — חריגה](screenshots/13-function1-raw-error.jpg)

<a name="program-tests"></a>

### בדיקות אוטומטיות לתוכניות

[TestPrograms.sql](TestPrograms.sql) רץ בסוף הבנייה ובודק 12 תנאים. כל בדיקה נשמרת כשורה בטבלה זמנית, ואם אחת נכשלת הקובץ זורק חריגה.

| # | מה נבדק |
|---|---|
| 1–2 | 2 פונקציות, 2 פרוצדורות, 2 טריגרים, ואחד מהם על UPDATE (נבדק ב־`pg_trigger.tgtype`) |
| 3 | רשימת העבודה של קרדיולוגיה ריקה אחרי Main 1 |
| 4 | לכל הזמנה אוטומטית יש מרשם ולפחות בדיקה אחת |
| 5–6 | Trigger 1 רשם היסטוריה, גם למרשם ש־Main 2 הפעיל, ביטל את הבדיקות, ודוחה Active → Pending |
| 7 | Trigger 2 פתח התראה ב־Main 1, סגר את ההתראה של קובץ ההוכחה, והדגל `reviewrequired` דולק רק כשנשארה התראה פתוחה |
| 8 | הסטטוס של כל 500 האצוות זהה למה ש־Function 2 מחשבת |
| 9 | לכל אצווה Reorder או Critical יש בדיוק בקשה פתוחה אחת |
| 10 | הדגמת התפוגה בוטלה ולא השאירה שינוי |
| 11 | כל הרצה של פרוצדורה נרשמה ביומן עם זמן סיום |
| 12 | הנתונים והמבטים של שלב ג׳ עובדים: 3,500 מטופלים, 1,000 רופאים, 20,000 מרשמים, שלושת המבטים |

![12 מתוך 12](screenshots/17-test-programs.jpg)

אחרי הוספת שלב 4 הבדיקות עברו שוב בבנייה מלאה מ־`backup3`, על השחזור של `backup4`, ואחרי הרצה חוזרת של שתי התוכניות הראשיות. הצילומים נעשו ב־19.12 ב־pgAdmin, על `hospital_stage4_demo`, לפני שנוסף שלב 4. הפלט של הבנייה: [audit/TestPrograms.log](audit/TestPrograms.log).

[לתוכן העניינים](#contents)

<a name="delivery-d"></a>

## הגשה והכנה להגנה

<a name="program-delivery"></a>

### דרישות ההגשה לתוכניות

| דרישה של המרצה | איפה | מצב |
|---|---|---|
| 2 פונקציות | F1, F2 | הושלם |
| 2 פרוצדורות | P1, P2 | הושלם |
| 2 טריגרים, אחד לפחות על UPDATE | T1 (BEFORE UPDATE), T2 (AFTER INSERT OR UPDATE) | הושלם |
| 2 תוכניות ראשיות, כל אחת מזמנת פונקציה ופרוצדורה ומפעילה טריגר | M1 (F1 + P1, מפעילה את T2), M2 (F2 + P2, מפעילה את T1) | הושלם |
| מתייחסות לבסיס המורחב משלב ג׳ | כל התוכניות עובדות על הטבלאות של שני האגפים ועל הקשרים שנוצרו באינטגרציה | הושלם |
| Cursor מרומז ומפורש, Ref Cursor, DML, הסתעפויות, לולאות, Exception, רשומות | [אלמנטים של PL/pgSQL בתוכניות](#programming-elements) | הושלם |
| AlterTable.sql | [AlterTable.sql](AlterTable.sql) | הושלם |
| קובץ נפרד לכל תוכנית | [קובצי PL/pgSQL](#program-files) | הושלם |
| backup4 | [backup4.dump](backup4.dump), [backup4.sql](backup4.sql) | הושלם, שוחזר ונבדק |
| דוח: תיאור, קוד והוכחה לכל תוכנית | [פונקציות, פרוצדורות, טריגרים ותוכניות ראשיות](#programs) | הושלם |
| הצגה למרצה של תוכנית אחת מכל סוג | סדרה א׳: F1, P1, T1, M1 | ממתין לשיעור |
| בונוסים | [שישה בונוסים](בונוסים/README.md), [קובץ עם כל ההרצות של שלב ג׳ ושלב ד׳](בונוסים/בונוסים%20שלב%20ג%20ושלב%20ד.pdf) | הושלם |
| תג הגשה | [stage-d-bonuses](https://github.com/moriyakaduri/databaseproject/tree/stage-d-bonuses) | כולל את קובצי שלב ד׳, הדוח והבונוסים |


<a name="program-defense"></a>

### שאלות להגנה על תוכניות PL/pgSQL

**מה ההבדל בין פונקציה לפרוצדורה אצלכן?**
פונקציה מחזירה ערך ונקראת מתוך שאילתה (`SELECT fn_stock_forecast(17)`, או `CROSS JOIN LATERAL` על כל האצוות). פרוצדורה נקראת ב־`CALL`, לא מחזירה ערך, ומחזירה תוצאות דרך פרמטרי `INOUT`. לכן הפונקציות אצלנו לא משנות נתונים (F2 מוגדרת `STABLE`), וכל ה־DML נמצא בפרוצדורות ובטריגרים.

**למה F1 מחזירה REF CURSOR ולא טבלה?**
כי רשימת העבודה יכולה להיות ארוכה, והקורא לא תמיד צריך את כולה. עם סמן הוא קורא כמה שהוא צריך: Main 1 מדפיס 10 ראשונות וסופר את השאר. בנוסף, השאילתה נבנית דינמית (עם סינון מחלקה או בלעדיו), ו־`OPEN … FOR EXECUTE` מתאים לזה.

**למה P2 משתמשת ב־`FOR UPDATE` וב־`WHERE CURRENT OF`?**
`FOR UPDATE` נועל כל אצווה כשהסמן מגיע אליה, כדי שאף תהליך אחר לא ישנה אותה באמצע הבדיקה. `WHERE CURRENT OF` מעדכן בדיוק את השורה שהסמן עומד עליה, בלי לחפש אותה שוב לפי מפתח.

**למה בלוק `BEGIN … EXCEPTION` לכל מרשם ב־P1?**
כל בלוק כזה הוא נקודת שמירה (savepoint). אם מרשם אחד נכשל, רק ההזמנה שלו מתבטלת, והשאר נשמרים. בלי זה, שגיאה אחת הייתה מבטלת את כל ההרצה.

**איך התוכניות הראשיות מפעילות את הטריגרים?**
אף תוכנית לא קוראת לטריגר בשם. Main 1 מכניסה תוצאה חריגה ל־`testresult`, ו־Trigger 2 פועל לבד. Main 2 משנה סטטוס של מרשם ב־`prescription`, ו־Trigger 1 פועל לבד.

**למה Trigger 1 הוא BEFORE ו־Trigger 2 הוא AFTER?**
T1 צריך לעצור שינוי לא חוקי לפני שהוא נכתב, ולשנות את השורה עצמה (`NEW.statuschangedat`), ואת שני הדברים אפשר לעשות רק ב־BEFORE. T2 צריך שהתוצאה כבר תהיה שמורה, כי ההתראה מצביעה עליה במפתח זר (`labalert.resultid`), ולכן הוא AFTER.

**איך יודעים שטריגר אחד לא מפעיל את השני בלולאה?**
T2 מעדכן ב־`prescription` רק את `reviewrequired`, ו־T1 מוגדר `UPDATE OF status`, ולכן הוא לא נדלק. T1 מעדכן ב־`labtest` ולא ב־`testresult`, ולכן T2 לא נדלק.

**למה הקוד `HS001`?**
קוד SQLSTATE משלנו מאפשר לתפוס בדיוק את החריגה הזו (`WHEN SQLSTATE 'HS001'`) בלי לתפוס בטעות שגיאות אחרות. כך עושים ב־Proof_Trigger1 וב־TestPrograms.

**איך בדקתן ש־Procedure 2 ו־Function 2 מסכימות?**
בדיקה 8 ב־TestPrograms מריצה את הפונקציה על כל 500 האצוות ומשווה לסטטוס שהפרוצדורה כתבה. אפס אי־התאמות.

**למה שלב ד׳ בבסיס נפרד?**
כי שלב ג׳ עוד לא אושר. `AlterTable.sql` משנה טבלאות, ואם היינו מריצים אותו על הבסיס של שלב ג׳, הגיבוי `backup3` והבדיקות של שלב ג׳ היו מפסיקים להתאים.

[לתוכן העניינים](#contents)
