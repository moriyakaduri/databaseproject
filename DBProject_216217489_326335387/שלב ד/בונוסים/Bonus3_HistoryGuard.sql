-- ====================================================================
-- [בונוס 3] Bonus3_HistoryGuard.sql: שומר ההיסטוריה
-- ====================================================================
-- מה זה
--   טריגר שלא נותן למחוק או לשנות שורות בטבלת היסטוריית המרשמים
-- למה זה טוב
--   טריגר 1 כותב היסטוריה, והבונוס הזה דואג שאף אחד לא יזייף אותה
-- מה חדש כאן לעומת שלב ד
--   טריגר אחד ששומר על שתי פעולות, עדכון ומחיקה, וחוסם את שתיהן
-- איך מריצים
--   F5: מריצים את כל הקובץ, וההדפסות מופיעות בלשונית Messages
-- ====================================================================

-- BEGIN ... COMMIT: יוצרים את הטריגר ושומרים אותו
BEGIN;

-- RETURNS trigger: פונקציה מיוחדת שרק טריגר יכול להפעיל
CREATE OR REPLACE FUNCTION trg_fn_history_guard()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    -- RAISE EXCEPTION: זורק שגיאה, ולכן הפעולה מתבטלת
    -- TG_OP: שם הפעולה שניסו לעשות, UPDATE או DELETE
    -- אין כאן RETURN כי הפונקציה תמיד נעצרת בשגיאה
    RAISE EXCEPTION '% is not allowed on the prescription history', TG_OP;
END;
$$;

-- מוחק את הטריגר אם הוא קיים, כדי שאפשר יהיה להריץ את הקובץ שוב
DROP TRIGGER IF EXISTS trg_history_guard ON prescription_status_history;
-- BEFORE UPDATE OR DELETE: רץ לפני עדכון ולפני מחיקה
-- FOR EACH ROW: פעם אחת לכל שורה
-- הוספה לא מופיעה כאן, ולכן טריגר 1 ממשיך לכתוב היסטוריה כרגיל
CREATE TRIGGER trg_history_guard
    BEFORE UPDATE OR DELETE ON prescription_status_history
    FOR EACH ROW
    EXECUTE FUNCTION trg_fn_history_guard();

COMMIT;

-- ====================================================================
-- הדגמה: מנסים למחוק ולשנות היסטוריה, ושני הניסיונות נחסמים
-- ====================================================================
-- BEGIN ... ROLLBACK: בסוף ההדגמה הכול מתבטל והנתונים נשארים כמו שהיו
BEGIN;

DO $$
DECLARE
    v_code integer;
BEGIN
    -- בוחרים מרשם פעיל אחד ומסיימים אותו
    -- טריגר 1 נדלק לבד וכותב שורה בהיסטוריה
    SELECT min(prescriptioncode) INTO v_code FROM prescription WHERE status = 'Active';
    UPDATE prescription SET status = 'Completed' WHERE prescriptioncode = v_code;
    RAISE NOTICE 'Prescription %: a history row was written', v_code;

    -- ניסיון ראשון: למחוק את השורה מההיסטוריה
    -- EXCEPTION: תופס את השגיאה של הטריגר ומדפיס אותה
    BEGIN
        DELETE FROM prescription_status_history WHERE prescriptioncode = v_code;
    EXCEPTION WHEN raise_exception THEN
        RAISE NOTICE 'Blocked: %', SQLERRM;
    END;

    -- ניסיון שני: לשנות את השורה בהיסטוריה
    BEGIN
        UPDATE prescription_status_history SET note = 'fake' WHERE prescriptioncode = v_code;
    EXCEPTION WHEN raise_exception THEN
        RAISE NOTICE 'Blocked: %', SQLERRM;
    END;
END;
$$;

ROLLBACK;
