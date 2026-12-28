-- ====================================================================
-- [בונוס 4] Bonus4_ReceiveReorder.sql: קבלת משלוח
-- ====================================================================
-- מה זה
--   פרוצדורה שמפעילים כשהתרופות שהוזמנו הגיעו לבית המרקחת
-- למה זה טוב
--   פרוצדורה 2 פותחת בקשות רכש, אבל אף תוכנית לא סוגרת אותן
--   הבונוס הזה משלים את המעגל: הזמנו, קיבלנו, המלאי עלה
-- מה חדש כאן לעומת שלב ד
--   פרוצדורה קצרה בלי לולאה, שמטפלת בבקשה אחת מתחילתה ועד סופה
-- איך מריצים
--   F5: מריצים את כל הקובץ, וההדפסות מופיעות בלשונית Messages
-- ====================================================================

-- BEGIN ... COMMIT: יוצרים את הפרוצדורה ושומרים אותה
BEGIN;

-- p_requestid: מספר בקשת הרכש שהגיעה
CREATE OR REPLACE PROCEDURE pr_receive_reorder(p_requestid integer)
LANGUAGE plpgsql
AS $$
DECLARE
    -- %ROWTYPE: רשומה במבנה של שורה בטבלה
    v_request  reorder_request%ROWTYPE;
    v_batch    medwarehouse%ROWTYPE;
    -- stock_forecast: רשומה שתקבל את התוצאה של פונקציה 2
    v_forecast stock_forecast;
BEGIN
    -- צעד 1: מוצאים את הבקשה, ורק אם היא עדיין פתוחה
    -- FOR UPDATE: נועל את הבקשה, כדי ששני עובדים לא יקבלו אותה בו זמנית
    SELECT * INTO v_request
    FROM reorder_request
    WHERE requestid = p_requestid AND status = 'Open'
    FOR UPDATE;

    -- IF NOT FOUND: אין בקשה פתוחה כזו, ולכן עוצרים עם שגיאה
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Request % is not open', p_requestid;
    END IF;

    -- צעד 2: מוצאים את האצווה, ולא מוסיפים מלאי לאצווה שפג תוקפה
    SELECT * INTO v_batch
    FROM medwarehouse
    WHERE inventoryid = v_request.inventoryid;

    IF v_batch.batchstatus = 'Expired' THEN
        RAISE EXCEPTION 'Batch % is expired', v_batch.inventoryid;
    END IF;

    -- צעד 3: מוסיפים למלאי את הכמות שהגיעה
    UPDATE medwarehouse
    SET quantityinstock = quantityinstock + v_request.requestedqty
    WHERE inventoryid = v_request.inventoryid;

    -- צעד 4: מסמנים שהבקשה התקבלה
    UPDATE reorder_request
    SET status = 'Received'
    WHERE requestid = p_requestid;

    -- צעד 5: פונקציה 2 מחשבת את הסטטוס החדש, ושומרים אותו
    v_forecast := fn_stock_forecast(v_request.inventoryid);
    UPDATE medwarehouse
    SET batchstatus = v_forecast.status
    WHERE inventoryid = v_request.inventoryid;

    -- מדפיסים מה היה לפני ומה יש עכשיו
    RAISE NOTICE 'Request % received, batch %: stock % -> %, status % -> %',
        p_requestid, v_batch.inventoryid,
        v_batch.quantityinstock, v_forecast.quantityinstock,
        v_batch.batchstatus, v_forecast.status;
END;
$$;

COMMIT;

-- ====================================================================
-- הדגמה: מקבלים משלוח אחד, ואז מנסים לקבל אותו שוב
-- ====================================================================
-- BEGIN ... ROLLBACK: בסוף ההדגמה הכול מתבטל והנתונים נשארים כמו שהיו
BEGIN;

DO $$
DECLARE
    v_id integer;
BEGIN
    -- בוחרים את בקשת הרכש הפתוחה הראשונה
    SELECT min(requestid) INTO v_id FROM reorder_request WHERE status = 'Open';

    -- CALL: מפעיל את הפרוצדורה, והמלאי עולה
    CALL pr_receive_reorder(v_id);

    -- מנסים שוב את אותה בקשה, והפעם זה נחסם כי היא כבר לא פתוחה
    BEGIN
        CALL pr_receive_reorder(v_id);
    EXCEPTION WHEN raise_exception THEN
        RAISE NOTICE 'Blocked: %', SQLERRM;
    END;
END;
$$;

ROLLBACK;
