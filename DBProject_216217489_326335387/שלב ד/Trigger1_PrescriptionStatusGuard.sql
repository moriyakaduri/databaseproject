-- ====================================================================
-- [2] Trigger1_PrescriptionStatusGuard.sql: טריגר ראשון
-- ====================================================================
-- BEFORE UPDATE: זה הטריגר שעונה על הדרישה של טריגר בזמן עדכון
-- מה הוא עושה
--   רץ לבד כשמישהו משנה סטטוס של מרשם
--   בודק שהשינוי חוקי, ואם לא הוא חוסם אותו
--   אם כן, הוא שומר היסטוריה, ובביטול מרשם מבטל גם את הבדיקות שתוזמנו לו
-- מבנה הקובץ
--   CREATE FUNCTION: פונקציית הטריגר, מה לעשות
--   CREATE TRIGGER: הטריגר עצמו, מתי לעשות (בסוף הקובץ)
-- מילון קצר
--   OLD: השורה כמו שהייתה לפני העדכון
--   NEW: השורה כמו שתהיה אחרי העדכון
-- אילו דרישות יש כאן (אפשר לחפש את הסימון בקובץ)
--   [4c]: פקודות שמשנות נתונים
--   [4d]: הסתעפויות
--   [4e]: לולאה
--   [4f]: חריגה
--   [4g]: רשומות
-- ====================================================================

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
-- RETURNS trigger: פונקציה מיוחדת שרק טריגר יכול להפעיל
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
    -- [4d] CASE: לפי הסטטוס הישן, לאילו סטטוסים מותר לעבור
    -- [4g] OLD: רשומה עם הערכים הישנים של השורה
    -- Pending: מותר להפעיל או לבטל
    -- Active: מותר להשלים או לבטל
    -- Completed / Cancelled: סטטוס סופי, אסור לשנות
    v_allowed := CASE OLD.status
                     WHEN 'Pending' THEN ARRAY['Active', 'Cancelled']
                     WHEN 'Active'  THEN ARRAY['Completed', 'Cancelled']
                     ELSE ARRAY[]::text[]          -- Completed and Cancelled are final
                 END;

    -- [4e] FOREACH: לולאה שעוברת על הסטטוסים המותרים
    -- [4g] NEW: רשומה עם הערכים החדשים של השורה
    FOREACH v_next IN ARRAY v_allowed LOOP
        -- [4d] IF: אם הסטטוס החדש נמצא ברשימה, השינוי חוקי ויוצאים מהלולאה
        IF v_next = NEW.status THEN
            v_is_legal := true;
            EXIT;
        END IF;
    END LOOP;

    -- [4f] RAISE EXCEPTION: השינוי לא חוקי, זורקים חריגה והעדכון מתבטל
    -- HS001: קוד שגיאה שהמצאנו בעצמנו, כדי שיהיה אפשר לזהות דווקא אותה
    -- HINT: מסביר למשתמש מה כן מותר
    IF NOT v_is_legal THEN
        RAISE EXCEPTION 'Illegal status change for prescription %: % -> %',
                        OLD.prescriptioncode, OLD.status, NEW.status
            USING ERRCODE = 'HS001',
                  HINT = CASE WHEN cardinality(v_allowed) = 0
                              THEN format('%s is a final status and cannot change.', OLD.status)
                              ELSE 'Allowed next status: ' || array_to_string(v_allowed, ' or ')
                         END;
    END IF;

    -- שומר בשורה עצמה מתי הסטטוס השתנה
    -- אפשר לשנות את השורה החדשה רק בטריגר שרץ לפני השמירה
    NEW.statuschangedat := clock_timestamp();

    -- [4c] INSERT: רושם את השינוי בטבלת ההיסטוריה
    INSERT INTO prescription_status_history (prescriptioncode, oldstatus, newstatus, note)
    VALUES (OLD.prescriptioncode, OLD.status, NEW.status,
            format('%s by %s', TG_OP, current_user));

    -- [4d] IF: טיפול מיוחד במקרה שהמרשם בוטל
    IF NEW.status = 'Cancelled' THEN
        -- [4c] UPDATE: מבטל את בדיקות המעבדה שתוזמנו למרשם ועוד לא התחילו
        -- שימו לב: זו פעולה שהטריגר מבצע, ולא מה שמפעיל אותו
        UPDATE labtest l
        SET status = 'Cancelled'
        FROM testorder o
        WHERE l.orderid = o.orderid
          AND o.prescriptioncode = OLD.prescriptioncode
          AND l.status = 'Scheduled';
        -- GET DIAGNOSTICS: סופר כמה בדיקות בוטלו
        GET DIAGNOSTICS v_cancelled = ROW_COUNT;

        -- מרשם מבוטל כבר לא צריך בדיקת רוקח
        NEW.reviewrequired := false;
        IF v_cancelled > 0 THEN
            RAISE NOTICE 'Prescription % cancelled: % scheduled monitoring test(s) cancelled too',
                OLD.prescriptioncode, v_cancelled;
        END IF;
    END IF;

    -- RETURN NEW: מאשר את העדכון, והשורה החדשה נשמרת
    RETURN NEW;
END;
$$;

-- מוחק את הטריגר אם הוא קיים, כדי שאפשר יהיה להריץ את הקובץ שוב
DROP TRIGGER IF EXISTS trg_prescription_status_guard ON prescription;
-- CREATE TRIGGER: כאן מגדירים מתי הטריגר רץ
-- BEFORE UPDATE OF status: לפני עדכון של עמודת הסטטוס
-- FOR EACH ROW: פעם אחת לכל שורה שמתעדכנת
-- WHEN: רק אם הסטטוס באמת השתנה
-- EXECUTE FUNCTION: מפעיל את הפונקציה שכתובה למעלה
CREATE TRIGGER trg_prescription_status_guard
    BEFORE UPDATE OF status ON prescription
    FOR EACH ROW
    WHEN (OLD.status IS DISTINCT FROM NEW.status)
    EXECUTE FUNCTION trg_fn_prescription_status_guard();

COMMENT ON TRIGGER trg_prescription_status_guard ON prescription IS
    'Stage D Trigger 1: enforces the prescription life cycle, keeps history, cancels pending monitoring tests.';
