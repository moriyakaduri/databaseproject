-- ====================================================================
-- [3] Helper_MonitoringDue.sql: תוכנית עזר פשוטה
-- ====================================================================
-- מה זה
--   פונקציה נוספת, מעבר לשתי הפונקציות שנדרשו בסעיף 2
-- מה היא עושה
--   מחזירה טבלה של כל בדיקות המעבדה שמרשם פעיל צריך ועדיין אין להן תוצאה
-- מי משתמש בה
--   פונקציה 1, פרוצדורה 1 וקובץ הבדיקות
-- למה היא עוזרת
--   הכלל שקובע מהי בדיקה חסרה כתוב פעם אחת, ואם משנים אותו משנים במקום אחד
-- דוגמת הרצה
--   SELECT * FROM fn_monitoring_due(DATE '2026-12-01', 7) LIMIT 10;
-- ====================================================================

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
-- p_as_of: התאריך שלפיו בודקים
-- p_horizon_days: כמה ימים קדימה להסתכל, ברירת המחדל היא 7
CREATE OR REPLACE FUNCTION fn_monitoring_due(p_as_of date, p_horizon_days integer DEFAULT 7)
-- RETURNS TABLE: הפונקציה מחזירה טבלה שלמה ולא ערך אחד
-- אלה העמודות של הטבלה שחוזרת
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
    -- days_overdue: ימי איחור, ומספר שלילי אומר שהמועד עוד לא הגיע
    days_overdue     integer,
    -- order_state: האם כבר הוזמנה בדיקה כזו או לא
    order_state      text
)
-- LANGUAGE sql: שאילתה אחת רגילה, בלי משתנים ובלי לולאות
LANGUAGE sql
-- STABLE: הפונקציה רק קוראת נתונים ולא משנה אותם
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
       -- המועד האחרון לבדיקה: תאריך המרשם ועוד מספר הימים שהכלל מתיר
       pr.dateissued + r.maxdaysafterprescription,
       -- ימי האיחור: התאריך הנבדק פחות המועד האחרון
       p_as_of - (pr.dateissued + r.maxdaysafterprescription),
       -- בודק אם כבר קיימת בדיקה מתוזמנת או בתהליך למרשם הזה
       CASE WHEN EXISTS (
                SELECT 1
                FROM testorder o
                JOIN labtest l ON l.orderid = o.orderid
                WHERE o.prescriptioncode = pr.prescriptioncode
                  AND l.testtypeid = r.testtypeid
                  AND l.status IN ('Scheduled', 'InProgress'))
            THEN 'Ordered' ELSE 'NotOrdered' END
-- [4] החיבור לבסיס הנתונים המורחב משלב ג
-- מתחילים ממרשם ותרופה בבית המרקחת
-- ומגיעים דרך החומר הפעיל וכלל הניטור אל סוג הבדיקה במעבדה
FROM prescription pr
JOIN patient p ON p.patientid = pr.patientid
-- LEFT JOIN: גם מטופל בלי מחלקה נשאר ברשימה
LEFT JOIN ward w ON w.wardid = p.wardid
JOIN medication m ON m.medicationcode = pr.medicationcode
JOIN activeingredient a ON a.ingredientid = m.ingredientid
JOIN monitoringrule r ON r.ingredientid = a.ingredientid
JOIN testtype t ON t.testtypeid = r.testtypeid
-- רק מרשמים פעילים שכבר ניתנו, ושהמועד שלהם הגיע או קרוב
WHERE pr.status = 'Active'
  AND pr.dateissued <= p_as_of
  AND pr.dateissued + r.maxdaysafterprescription <= p_as_of + p_horizon_days
  -- NOT EXISTS: מוציא מהרשימה בדיקות שכבר הגיעה להן תוצאה בזמן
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

-- COMMENT ON: הסבר קצר שנשמר בתוך המסד ליד הפונקציה
COMMENT ON FUNCTION fn_monitoring_due(date, integer) IS
    'Stage D helper: monitoring tests due by p_as_of + p_horizon_days with no result yet.';
