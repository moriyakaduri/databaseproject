-- ====================================================================
-- Bonus6_SendTest.sql: שליחה אמיתית לטלגרם
-- ====================================================================
-- לפני שמריצים
--   מריצים פעם אחת את Bonus6_TelegramAlert.sql
--   מפעילים את התוכנית ששולחת, בקובץ start-telegram.cmd
-- מה הקובץ עושה
--   הופך תוצאה תקינה אחת לחריגה, והפעם שומר את השינוי
--   אחרי כמה שניות ההודעה מגיעה לטלגרם
-- שימו לב
--   כל הרצה פותחת התראה אחת חדשה במסד
-- ====================================================================

-- חלק 1: תוצאה תקינה של מרשם פעיל הופכת לחריגה, והערך שלה גדל פי 3
-- COMMIT: שומר את ההתראה, כדי שהתוכנית ששולחת תראה אותה
BEGIN;

UPDATE testresult
SET numericvalue = numericvalue * 3, isabnormal = true
WHERE resultid = (SELECT min(r.resultid)
                  FROM testresult r
                  JOIN labtest l       ON l.labtestid = r.labtestid
                  JOIN testorder o     ON o.orderid = l.orderid
                  JOIN prescription pr ON pr.prescriptioncode = o.prescriptioncode
                  WHERE NOT r.isabnormal AND pr.status = 'Active');

COMMIT;

-- חלק 2: מחכים קצת ומסתכלים בטבלת ההודעות
SELECT pg_sleep(6);
SELECT messageid, alertid, status, createdat, sentat, messagetext
FROM telegram_outbox
ORDER BY messageid DESC
LIMIT 5;
