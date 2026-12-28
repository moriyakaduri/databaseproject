-- ====================================================================
-- Proof_ExpiredStock.sql: הוכחה לענף של מלאי שפג תוקפו
-- ====================================================================
-- מה הקובץ עושה
--   מריץ את פרוצדורה 2 כאילו היום תאריך מאוחר יותר
--   מראה שהמלאי שפג תוקפו נמחק, ואז מבטל את הכול
-- ====================================================================

-- Proof of the Expired branch of Procedure 2, without keeping the changes.
-- On 1.12.2026 no batch has expired yet, so the stock check runs "as of" 20.1.2027
-- inside a transaction, the write-offs are shown, and everything is rolled back.
-- BEGIN: פותח טרנזקציה, כדי שאפשר יהיה לבטל בסוף
BEGIN;

-- מפעיל את פרוצדורה 2 עם תאריך שבו חלק מהאצוות כבר פגות
CALL pr_pharmacy_stock_maintenance(DATE '2027-01-20', 60, NULL, NULL, NULL, NULL);

-- מציג אילו אצוות נמחקו וכמה יחידות
SELECT m.movementid, m.inventoryid, w.batchnumber, w.expirationdate, m.quantity AS written_off,
       w.quantityinstock AS now_in_stock, w.batchstatus, m.note
FROM stock_movement m
JOIN medwarehouse w ON w.inventoryid = m.inventoryid
ORDER BY m.inventoryid;

-- ROLLBACK: מבטל את כל השינויים, המסד חוזר למצב הקודם
ROLLBACK;

-- After the rollback nothing was written off.
-- מוודא שלא נשאר שום רישום של מחיקת מלאי
SELECT count(*) AS write_offs_kept FROM stock_movement;
