-- ====================================================================
-- [2] Function2_StockForecast.sql: פונקציה שנייה
-- ====================================================================
-- מה היא עושה
--   מקבלת מספר של ארגז תרופות במלאי ומחשבת תחזית
--   כמה נצרך ביום, לכמה ימים המלאי יספיק, מה הסטטוס וכמה להזמין
-- מה היא מחזירה
--   stock_forecast: רשומה אחת עם כל תוצאות החישוב
-- מי מזמן אותה
--   Main2_PharmacyStockRun.sql: תוכנית ראשית 2
--   Procedure2_PharmacyStockMaintenance.sql: פרוצדורה 2
-- אילו דרישות יש כאן (אפשר לחפש את הסימון בקובץ)
--   [4a]: סמן מפורש וסמן מרומז
--   [4d]: הסתעפויות
--   [4e]: לולאה
--   [4f]: חריגות
--   [4g]: רשומות משלושה סוגים
-- ====================================================================

-- Function 2: fn_stock_forecast
-- Forecasts one stock batch of the pharmacy: how much is used per day (weighted
-- moving average of the last 12 weeks, recent weeks weigh more), how many days
-- the stock will last, what will be left at the end of the horizon, how much will
-- expire unused, the status of the batch and how much to order.
--
-- Programming elements: explicit cursor with parameters (OPEN / FETCH / CLOSE),
-- %ROWTYPE record, composite return type, SELECT INTO STRICT, loops, IF/ELSIF
-- branches, nested BEGIN ... EXCEPTION blocks (no_data_found, division_by_zero).
--
-- Use from SQL (pgAdmin):
--   SELECT * FROM fn_stock_forecast(17);
--   SELECT f.* FROM medwarehouse w CROSS JOIN LATERAL fn_stock_forecast(w.inventoryid) f
--   ORDER BY f.days_of_cover NULLS LAST LIMIT 10;

-- DROP TYPE: מוחק את הטיפוס אם הוא כבר קיים, כדי שאפשר יהיה להריץ את הקובץ שוב
-- CASCADE: מוחק גם את הפונקציה שתלויה בו, והיא נוצרת מחדש בהמשך הקובץ
DROP TYPE IF EXISTS stock_forecast CASCADE;
-- [4g] CREATE TYPE: רשומה שהגדרנו בעצמנו, עם כל השדות של התחזית
-- weeks_analysed: כמה שבועות נבדקו
-- avg_daily_use: צריכה ממוצעת ליום
-- peak_week_use: הצריכה בשבוע העמוס ביותר
-- days_of_cover: לכמה ימים המלאי יספיק
-- projected_stock: כמה יישאר בסוף התקופה
-- expected_waste: כמה צפוי להיזרק כי יפוג תוקפו
-- suggested_order_qty: כמה כדאי להזמין
CREATE TYPE stock_forecast AS (
    inventoryid         integer,
    medications         text,
    quantityinstock     integer,
    minimumthreshold    integer,
    expirationdate      date,
    weeks_analysed      integer,
    avg_daily_use       numeric(10,2),
    peak_week_use       integer,
    days_of_cover       numeric(10,1),
    projected_stock     integer,
    expected_waste      integer,
    status              varchar(20),
    suggested_order_qty integer
);

-- p_inventoryid: מספר האצווה
-- p_as_of: התאריך שלפיו מחשבים
-- p_horizon_days: לכמה ימים קדימה מחשבים, ברירת המחדל היא 60
CREATE OR REPLACE FUNCTION fn_stock_forecast(
    p_inventoryid  integer,
    p_as_of        date    DEFAULT DATE '2026-12-01',
    p_horizon_days integer DEFAULT 60
)
-- RETURNS: הפונקציה מחזירה רשומה אחת מהטיפוס שהוגדר למעלה
RETURNS stock_forecast
LANGUAGE plpgsql
-- STABLE: הפונקציה רק קוראת נתונים ולא משנה אותם
STABLE
AS $$
DECLARE
    -- Explicit cursor: dispensed quantity per week for one batch.
    -- Dispensing reaches a batch through prescription -> medication -> medwarehouse.
    -- [4a] CURSOR: סמן מפורש עם פרמטרים
    -- מפורש אומר שאנחנו מגדירים אותו, פותחים, קוראים וסוגרים בעצמנו
    -- כל שורה שלו היא שבוע אחד והכמות שנופקה בו
    c_weeks CURSOR (c_inventoryid integer, c_from date, c_to date) FOR
        SELECT wk.week_start::date AS week_start,
               coalesce(sum(ds.quantitydispensed), 0)::integer AS used
        -- generate_series: יוצר שורה לכל שבוע, גם לשבוע שלא נופק בו כלום
        FROM generate_series(c_from::timestamp, (c_to - 7)::timestamp, interval '7 days') AS wk(week_start)
        -- LEFT JOIN: שבוע בלי ניפוק נשאר ברשימה עם כמות אפס
        LEFT JOIN (prescription pr
                   JOIN medication m  ON m.medicationcode = pr.medicationcode
                   JOIN dispensing ds ON ds.dispenseid = pr.dispenseid)
               ON m.inventoryid = c_inventoryid
              -- רק ניפוקים שבאמת בוצעו, במלואם או בחלקם
              AND ds.dispensestatus IN ('Completed', 'Partially Dispensed')
              AND ds.dispensedate >= wk.week_start
              AND ds.dispensedate <  wk.week_start + interval '7 days'
        GROUP BY wk.week_start
        ORDER BY wk.week_start;

    -- CONSTANT: ערך קבוע שלא משתנה
    -- 12 שבועות אחורה, ופחות מ-14 ימי כיסוי נחשב מצב קריטי
    c_lookback_weeks CONSTANT integer := 12;
    c_critical_days  CONSTANT integer := 14;

    -- [4g] %ROWTYPE: רשומה שהמבנה שלה זהה לשורה בטבלת המלאי
    v_batch    medwarehouse%ROWTYPE;
    -- [4g] record: רשומה כללית, מחזיקה שבוע אחד מהסמן
    v_week     record;
    -- [4g] stock_forecast: הרשומה שתוחזר בסוף
    v_result   stock_forecast;
    v_weight   integer := 0;
    v_weighted numeric := 0;
    v_weights  numeric := 0;
    v_days_to_expiry integer;
    v_need     numeric;
BEGIN
    -- [4d] IF: בדיקת פרמטרים
    -- [4f] RAISE EXCEPTION: חריגה אם הפרמטרים לא תקינים
    IF p_as_of IS NULL OR p_horizon_days IS NULL OR p_horizon_days <= 0 THEN
        RAISE EXCEPTION 'p_as_of is required and p_horizon_days must be positive (got %, %)', p_as_of, p_horizon_days
            USING ERRCODE = 'invalid_parameter_value';
    END IF;

    -- The batch must exist: STRICT turns "no row" into no_data_found.
    -- [4f] BEGIN ... EXCEPTION: בלוק פנימי שתופס חריגות
    -- אם מתרחשת שגיאה בין ההתחלה לחלק של החריגות, הקוד קופץ לשם
    BEGIN
        -- [4a] SELECT ... INTO STRICT: סמן מרומז שדורש בדיוק שורה אחת
        -- אם האצווה לא קיימת נזרקת חריגה
        SELECT * INTO STRICT v_batch
        FROM medwarehouse
        WHERE inventoryid = p_inventoryid;
    EXCEPTION
        -- [4f] no_data_found: תופסים את החריגה וזורקים אותה שוב עם הודעה ברורה
        WHEN no_data_found THEN
            RAISE EXCEPTION 'Stock batch % does not exist', p_inventoryid
                USING ERRCODE = 'no_data_found',
                      HINT = 'Pick an inventoryid from medwarehouse.';
    END;

    -- [4g] ממלאים את שדות הרשומה, וניגשים לכל שדה עם נקודה
    v_result.inventoryid      := v_batch.inventoryid;
    v_result.quantityinstock  := v_batch.quantityinstock;
    v_result.minimumthreshold := v_batch.minimumthreshold;
    v_result.expirationdate   := v_batch.expirationdate;
    v_result.weeks_analysed   := 0;
    v_result.peak_week_use    := 0;

    -- [4a] SELECT ... INTO: סמן מרומז
    -- string_agg: מחבר את שמות כל התרופות של האצווה לטקסט אחד
    SELECT coalesce(string_agg(medname || ' ' || dosage, ', ' ORDER BY medname), '(no medication linked)')
    INTO v_result.medications
    FROM medication
    WHERE inventoryid = p_inventoryid;

    -- Weighted moving average: week 1 has weight 1, the latest week has weight 12.
    -- [4a] OPEN: פותחים את הסמן המפורש ושולחים לו את הפרמטרים
    OPEN c_weeks(p_inventoryid, p_as_of - 7 * c_lookback_weeks, p_as_of);
    -- [4e] LOOP: לולאה שרצה פעם אחת לכל שבוע
    LOOP
        -- [4a] FETCH: קורא את השורה הבאה מהסמן אל הרשומה
        FETCH c_weeks INTO v_week;
        -- [4e] EXIT WHEN NOT FOUND: יוצא מהלולאה כשנגמרו השורות
        EXIT WHEN NOT FOUND;
        -- ממוצע משוקלל: השבוע הישן ביותר מקבל משקל 1 והאחרון מקבל משקל 12
        -- כך צריכה מהזמן האחרון משפיעה יותר
        v_weight   := v_weight + 1;
        v_weighted := v_weighted + v_week.used * v_weight;
        v_weights  := v_weights + v_weight;
        v_result.weeks_analysed := v_result.weeks_analysed + 1;
        -- [4d] IF: שומר את השבוע עם הצריכה הגבוהה ביותר
        IF v_week.used > v_result.peak_week_use THEN
            v_result.peak_week_use := v_week.used;
        END IF;
    END LOOP;
    -- [4a] CLOSE: סוגרים את הסמן המפורש
    CLOSE c_weeks;

    -- צריכה יומית: הממוצע השבועי המשוקלל חלקי 7
    v_result.avg_daily_use := round(v_weighted / v_weights / 7, 2);

    -- Days of cover. With no use at all the division fails and the stock never runs out.
    -- [4f] BEGIN ... EXCEPTION: בלוק פנימי נוסף, סביב החילוק
    BEGIN
        -- ימי כיסוי: המלאי הקיים חלקי הצריכה היומית
        v_result.days_of_cover := round(v_batch.quantityinstock / v_result.avg_daily_use, 1);
    EXCEPTION
        -- [4f] division_by_zero: אם אין צריכה בכלל, יש חלוקה באפס
        -- במקום ליפול, מחזירים ערך ריק שאומר שהמלאי לא ייגמר
        WHEN division_by_zero THEN
            v_result.days_of_cover := NULL;
    END;

    -- המלאי הצפוי בסוף התקופה: המלאי היום פחות הצריכה הצפויה
    -- greatest: דואג שהתוצאה לא תרד מתחת לאפס
    v_result.projected_stock :=
        greatest(v_batch.quantityinstock - ceil(v_result.avg_daily_use * p_horizon_days), 0)::integer;

    -- Stock that will still be on the shelf when the batch expires inside the horizon.
    v_days_to_expiry := v_batch.expirationdate - p_as_of;
    -- [4d] IF / ELSE: אם התוקף פג בתוך התקופה, מחשבים כמה יישאר וייזרק
    IF v_days_to_expiry <= p_horizon_days THEN
        v_result.expected_waste :=
            greatest(v_batch.quantityinstock - ceil(v_result.avg_daily_use * greatest(v_days_to_expiry, 0)), 0)::integer;
    ELSE
        v_result.expected_waste := 0;
    END IF;

    -- Status, from the most urgent to the least.
    -- [4d] IF / ELSIF: קביעת הסטטוס, מהדחוף ביותר לפחות דחוף
    -- Expired: התוקף פג
    -- Critical: מתחת למינימום, או פחות מ-14 ימי כיסוי
    -- Reorder: בסוף התקופה המלאי יהיה מתחת למינימום
    -- ExpiringSoon: חלק מהמלאי יפוג לפני שישתמשו בו
    -- Available: הכול תקין
    IF v_days_to_expiry <= 0 THEN
        v_result.status := 'Expired';
    ELSIF v_batch.quantityinstock < v_batch.minimumthreshold
          OR v_result.days_of_cover < c_critical_days THEN
        v_result.status := 'Critical';
    ELSIF v_result.projected_stock < v_batch.minimumthreshold THEN
        v_result.status := 'Reorder';
    ELSIF v_result.expected_waste > 0 THEN
        v_result.status := 'ExpiringSoon';
    ELSE
        v_result.status := 'Available';
    END IF;

    -- Order quantity: enough for the horizon plus the safety threshold, rounded up to tens.
    -- [4d] IF: מחשבים כמות להזמנה רק לסטטוסים שדורשים הזמנה
    -- הכמות: הצריכה בתקופה ועוד המינימום, פחות מה שיש, מעוגל למעלה לעשרות
    IF v_result.status IN ('Critical', 'Reorder', 'Expired') THEN
        v_need := v_result.avg_daily_use * p_horizon_days + v_batch.minimumthreshold
                  - CASE WHEN v_result.status = 'Expired' THEN 0 ELSE v_batch.quantityinstock END;
        v_result.suggested_order_qty := greatest(ceil(v_need / 10.0) * 10, 10)::integer;
    ELSE
        v_result.suggested_order_qty := 0;
    END IF;

    -- RETURN: מחזיר את הרשומה עם כל התוצאות
    RETURN v_result;
END;
$$;

COMMENT ON FUNCTION fn_stock_forecast(integer, date, integer) IS
    'Stage D Function 2: weighted consumption forecast, days of cover, waste and status of one stock batch.';
