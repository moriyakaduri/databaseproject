-- ====================================================================
-- [בונוס 2] Bonus2_PatientCard.sql: כרטיס מטופל
-- ====================================================================
-- מה זה
--   פונקציה שמקבלת מספר מטופל ומחזירה שורה אחת עם הסיכום שלו
-- למה זה טוב
--   רואים במקום אחד מידע משני האגפים, בית המרקחת והמעבדה
-- מה חדש כאן לעומת שלב ד
--   RETURN QUERY: הפונקציה מריצה שאילתה ומחזירה את התוצאה שלה כטבלה
-- איך מריצים
--   F5: מריצים את כל הקובץ, והתוצאה מופיעה בלשונית Data Output
-- ====================================================================

-- p_patientid: מספר המטופל שרוצים לראות
CREATE OR REPLACE FUNCTION fn_patient_card(p_patientid integer)
-- RETURNS TABLE: הפונקציה מחזירה טבלה, ואלה העמודות שלה
RETURNS TABLE (
    full_name            text,
    patient_age          integer,
    active_prescriptions bigint,
    lab_orders           bigint,
    open_alerts          bigint
)
LANGUAGE plpgsql
-- STABLE: הפונקציה רק קוראת נתונים ולא משנה אותם
STABLE
AS $$
BEGIN
    -- RETURN QUERY: מריץ את השאילתה ומחזיר את מה שיצא ממנה
    RETURN QUERY
    SELECT concat_ws(' ', p.firstname, p.lastname),
           -- age: מחשב כמה זמן עבר מתאריך הלידה, ולוקחים ממנו רק את השנים
           extract(year FROM age(p.dateofbirth))::integer,
           -- בית המרקחת: כמה מרשמים פעילים יש למטופל
           (SELECT count(*) FROM prescription pr
            WHERE pr.patientid = p.patientid AND pr.status = 'Active'),
           -- המעבדה: כמה הזמנות בדיקה יש למטופל
           (SELECT count(*) FROM testorder o
            WHERE o.patientid = p.patientid),
           -- המעבדה: כמה התראות פתוחות יש למטופל, דרך המבט משלב ג
           (SELECT count(*) FROM labalert a
            JOIN v_lab_results_overview v ON v.resultid = a.resultid
            WHERE v.patientid = p.patientid AND a.status = 'Open')
    FROM patient p
    WHERE p.patientid = p_patientid;

    -- IF NOT FOUND: השאילתה לא מצאה אף שורה, כלומר אין מטופל כזה
    -- RAISE EXCEPTION: זורק שגיאה עם הודעה ברורה
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Patient % does not exist', p_patientid;
    END IF;
END;
$$;

-- ====================================================================
-- הדגמה: הכרטיס של מטופל אחד
-- ====================================================================
-- אפשר להחליף את המספר ולהריץ שוב
-- כדי לראות את השגיאה מריצים עם מספר שלא קיים, למשל 999999
SELECT * FROM fn_patient_card(3235);
