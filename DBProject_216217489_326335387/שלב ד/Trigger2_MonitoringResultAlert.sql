-- ====================================================================
-- [2] Trigger2_MonitoringResultAlert.sql: טריגר שני
-- ====================================================================
-- AFTER INSERT OR UPDATE: רץ אחרי הוספה וגם אחרי עדכון של תוצאת בדיקה
-- מה הוא עושה
--   אם הגיעה תוצאה חריגה לבדיקה של מרשם
--   הוא פותח התראה ומסמן שהרוקח צריך לבדוק את המרשם
--   אם התוצאה תוקנה לתקינה, הוא סוגר את ההתראה ומוריד את הסימון
-- מבנה הקובץ
--   CREATE FUNCTION: פונקציית הטריגר, מה לעשות
--   CREATE TRIGGER: הטריגר עצמו, מתי לעשות (בסוף הקובץ)
-- אילו דרישות יש כאן (אפשר לחפש את הסימון בקובץ)
--   [4a]: סמן מרומז
--   [4c]: פקודות שמשנות נתונים
--   [4d]: הסתעפויות
--   [4g]: רשומות
-- ====================================================================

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
    -- [4g] record: רשומה שתחזיק את כל הפרטים על הבדיקה, המרשם והתרופה
    v_ctx      record;
    v_severity varchar(20);
    v_alertid  integer;
    v_resolved integer := 0;
BEGIN
    -- [4a] SELECT ... INTO: סמן מרומז שממלא את הרשומה
    -- [4] מחבר טבלאות משני האגפים, המעבדה ובית המרקחת
    SELECT o.prescriptioncode,
           pr.status AS rx_status,
           t.testcode,
           coalesce(NEW.unit, t.defaultunit) AS unit,
           a.ingredientname,
           m.medname,
           -- [4d] CASE: קובע את סוג התרופה, מיוחדת, בקירור או רגילה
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

    -- [4d] IF NOT FOUND: לא נמצאה שורה, כלומר הבדיקה לא קשורה למרשם
    -- במקרה כזה הטריגר לא עושה כלום
    IF NOT FOUND THEN
        RETURN NULL;                         -- not a monitoring test
    END IF;

    -- [4d] IF: התוצאה חריגה, והיא חדשה או שקודם היא הייתה תקינה
    -- TG_OP: משתנה שאומר איזו פעולה הפעילה את הטריגר
    IF NEW.isabnormal AND (TG_OP = 'INSERT' OR NOT OLD.isabnormal) THEN
        -- [4d] CASE: חומרת ההתראה לפי סוג התרופה
        v_severity := CASE v_ctx.medication_type
                          WHEN 'Special' THEN 'Critical'
                          WHEN 'Fridge'  THEN 'High'
                          ELSE 'Medium'
                      END;
        -- אם המטופל עדיין לוקח את התרופה, החומרה עולה
        IF v_ctx.rx_status = 'Active' AND v_severity = 'Medium' THEN
            v_severity := 'High';            -- the patient is still taking the drug
        END IF;

        -- בודק שאין כבר התראה פתוחה על אותה תוצאה
        IF EXISTS (SELECT 1 FROM labalert WHERE resultid = NEW.resultid AND status <> 'Resolved') THEN
            RAISE NOTICE 'Result % already has an open alert', NEW.resultid;
        ELSE
            -- [4c] INSERT: פותח התראה חדשה שמצביעה על התוצאה ועל המרשם
            -- RETURNING ... INTO: שומר את מספר ההתראה כדי להדפיס אותו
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
            -- [4c] UPDATE: מסמן שהרוקח צריך לבדוק את המרשם
            UPDATE prescription
            SET reviewrequired = true
            WHERE prescriptioncode = v_ctx.prescriptioncode
              AND NOT reviewrequired;
        END IF;

    -- [4d] ELSIF: התוצאה עודכנה מחריגה לתקינה
    ELSIF TG_OP = 'UPDATE' AND OLD.isabnormal AND NOT NEW.isabnormal THEN
        -- [4c] UPDATE: סוגר את ההתראות של התוצאה הזו
        UPDATE labalert
        SET status = 'Resolved',
            acknowledgedat = greatest(clock_timestamp()::timestamp, createdat)
        WHERE resultid = NEW.resultid
          AND status <> 'Resolved';
        -- GET DIAGNOSTICS: סופר כמה התראות נסגרו
        GET DIAGNOSTICS v_resolved = ROW_COUNT;

        -- [4c] UPDATE: מוריד את הסימון של הרוקח
        -- רק אם לא נשארה למרשם עוד התראה פתוחה
        UPDATE prescription pr
        SET reviewrequired = false
        WHERE pr.prescriptioncode = v_ctx.prescriptioncode
          AND pr.reviewrequired
          AND NOT EXISTS (SELECT 1 FROM labalert la
                          WHERE la.prescriptioncode = pr.prescriptioncode
                            AND la.status <> 'Resolved');

        RAISE NOTICE 'Result % corrected to normal: % alert(s) resolved', NEW.resultid, v_resolved;
    END IF;

    -- בטריגר שרץ אחרי השמירה אין משמעות לערך שחוזר
    RETURN NULL;                             -- AFTER trigger: the return value is ignored
END;
$$;

-- מוחק את הטריגר אם הוא קיים, כדי שאפשר יהיה להריץ את הקובץ שוב
DROP TRIGGER IF EXISTS trg_monitoring_result_alert ON testresult;
-- CREATE TRIGGER: כאן מגדירים מתי הטריגר רץ
-- AFTER INSERT: אחרי שנוספה תוצאה חדשה
-- OR UPDATE OF isabnormal: או אחרי עדכון של העמודה שאומרת אם התוצאה חריגה
-- למה אחרי ולא לפני: ההתראה מצביעה על התוצאה, ולכן היא חייבת להישמר קודם
-- FOR EACH ROW: פעם אחת לכל שורה
CREATE TRIGGER trg_monitoring_result_alert
    AFTER INSERT OR UPDATE OF isabnormal ON testresult
    FOR EACH ROW
    EXECUTE FUNCTION trg_fn_monitoring_result_alert();

COMMENT ON TRIGGER trg_monitoring_result_alert ON testresult IS
    'Stage D Trigger 2: abnormal monitoring result -> alert linked to the prescription and review flag.';
