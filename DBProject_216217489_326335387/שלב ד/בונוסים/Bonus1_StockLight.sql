-- ====================================================================
-- [בונוס 1] Bonus1_StockLight.sql: רמזור למלאי
-- ====================================================================
-- מה זה
--   פונקציה קטנה שהופכת סטטוס של אצווה לצבע של רמזור
-- למה זה טוב
--   הרוקח רואה צבע ומבין מיד, בלי לזכור מה אומר כל סטטוס באנגלית
-- מה חדש כאן לעומת שלב ד
--   פונקציה שמחזירה ערך אחד בלבד, ומשתמשים בה בתוך שאילתה רגילה
-- איך מריצים
--   F5: מריצים את כל הקובץ, והתוצאה מופיעה בלשונית Data Output
-- ====================================================================

-- CREATE OR REPLACE FUNCTION: יוצר את הפונקציה, או מחליף אותה אם היא קיימת
-- p_status: הסטטוס שנכנס לפונקציה
CREATE OR REPLACE FUNCTION fn_stock_light(p_status varchar)
-- RETURNS text: יוצא ממנה טקסט אחד
RETURNS text
LANGUAGE plpgsql
-- IMMUTABLE: אותו סטטוס ייתן תמיד אותו צבע
IMMUTABLE
AS $$
BEGIN
    -- IF / ELSIF / ELSE: בודק את הסטטוס ומחזיר צבע מתאים
    -- RETURN: מחזיר את התשובה ומסיים את הפונקציה
    IF p_status IN ('Critical', 'Expired') THEN
        RETURN '🔴 אדום';
    ELSIF p_status IN ('Reorder', 'ExpiringSoon') THEN
        RETURN '🟡 צהוב';
    ELSIF p_status = 'Available' THEN
        RETURN '🟢 ירוק';
    ELSE
        RETURN '⚪ לא ידוע';
    END IF;
END;
$$;

-- ====================================================================
-- הדגמה: כמה אצוות יש בכל צבע
-- ====================================================================
-- הפונקציה רצה על כל שורה בטבלת המלאי, ואז סופרים לפי צבע
SELECT fn_stock_light(batchstatus) AS light,
       count(*)                    AS batches,
       sum(quantityinstock)        AS units
FROM medwarehouse
GROUP BY fn_stock_light(batchstatus)
ORDER BY batches;

