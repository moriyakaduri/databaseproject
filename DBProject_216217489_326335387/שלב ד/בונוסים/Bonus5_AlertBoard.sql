-- ====================================================================
-- [בונוס 5] Bonus5_AlertBoard.sql: לוח התראות שאפשר לעדכן
-- ====================================================================
-- מה זה
--   מבט שמציג את ההתראות הפתוחות, וטריגר שמאפשר לסגור התראה דרך המבט
-- למה זה טוב
--   עובד המעבדה עובד מול מסך אחד פשוט ולא צריך להכיר את הטבלאות
-- מה חדש כאן לעומת שלב ד
--   INSTEAD OF: הסוג השלישי של טריגר, נוסף על BEFORE ועל AFTER שכבר יש לנו
-- איך מריצים
--   F5: מריצים את כל הקובץ
--   Messages: בלשונית הזו רואים את ההדפסות
--   Data Output: בלשונית הזו רואים את הלוח עצמו
-- ====================================================================

-- BEGIN ... COMMIT: יוצרים את המבט ואת הטריגר ושומרים אותם
BEGIN;

-- CREATE VIEW: מבט הוא חלון לנתונים, הוא לא שומר נתונים בעצמו
-- שם המטופל ושם הבדיקה מגיעים מהמבט של המעבדה משלב ג
CREATE OR REPLACE VIEW v_alert_board AS
SELECT a.alertid, a.severity, v.patient_name, v.testcode, a.status
FROM labalert a
JOIN v_lab_results_overview v ON v.resultid = a.resultid
WHERE a.status = 'Open';

-- פונקציית הטריגר: מה לעשות כשמישהו מעדכן את המבט
CREATE OR REPLACE FUNCTION trg_fn_alert_board()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    -- מעדכנים את הטבלה האמיתית במקום את המבט
    -- NEW.status: הסטטוס החדש שביקשו
    -- OLD.alertid: ההתראה שעליה ביקשו לעבוד
    UPDATE labalert
    SET status = NEW.status,
        acknowledgedat = now()
    WHERE alertid = OLD.alertid;
    -- RETURN NEW: אומר למסד שהעדכון בוצע
    RETURN NEW;
END;
$$;

-- מוחק את הטריגר אם הוא קיים, כדי שאפשר יהיה להריץ את הקובץ שוב
DROP TRIGGER IF EXISTS trg_alert_board ON v_alert_board;
-- INSTEAD OF UPDATE: רץ במקום העדכון, ולא לפניו או אחריו
CREATE TRIGGER trg_alert_board
    INSTEAD OF UPDATE ON v_alert_board
    FOR EACH ROW
    EXECUTE FUNCTION trg_fn_alert_board();

COMMIT;

-- ====================================================================
-- הדגמה: סוגרים התראה אחת דרך המבט
-- ====================================================================
-- BEGIN ... ROLLBACK: בסוף ההדגמה הכול מתבטל והנתונים נשארים כמו שהיו
BEGIN;

DO $$
DECLARE
    v_id     integer;
    v_before integer;
    v_after  integer;
    v_status varchar;
BEGIN
    SELECT min(alertid), count(*) INTO v_id, v_before FROM v_alert_board;

    -- מעדכנים את המבט, והטריגר מעדכן את הטבלה
    UPDATE v_alert_board SET status = 'Resolved' WHERE alertid = v_id;

    -- בודקים שהטבלה האמיתית השתנתה ושההתראה ירדה מהלוח
    SELECT status INTO v_status FROM labalert WHERE alertid = v_id;
    SELECT count(*) INTO v_after FROM v_alert_board;
    RAISE NOTICE 'Alert % in the real table is now %', v_id, v_status;
    RAISE NOTICE 'Alerts on the board: % -> %', v_before, v_after;
END;
$$;

ROLLBACK;

-- כך נראה הלוח: 10 התראות קריטיות פתוחות
SELECT * FROM v_alert_board
WHERE severity = 'Critical'
ORDER BY alertid
LIMIT 10;
