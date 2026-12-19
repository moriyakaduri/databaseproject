-- Main program 2: the pharmacy's nightly stock run.
-- Calls Function 2 (fn_stock_forecast) and Procedure 2 (pr_pharmacy_stock_maintenance):
--   step 1  forecasts every batch with the function and prints the 5 with the fewest days of cover,
--   step 2  the procedure updates every batch and opens purchase requests,
--   step 3  prints the result of the run by batch status.
-- In pgAdmin: run the whole file (F5). The printout is in the Messages tab,
-- and the SELECT at the end shows the purchase requests in Data Output.
DO $$
DECLARE
    c_as_of   CONSTANT date    := DATE '2026-12-01';
    c_horizon CONSTANT integer := 60;
    v_batch    record;
    v_forecast stock_forecast;
    v_status   record;
    v_rank     integer := 0;
    v_checked  integer;
    v_flagged  integer;
    v_reorders integer;
    v_written  integer;
BEGIN
    RAISE NOTICE '=== Main 2: pharmacy stock run as of %, horizon % days ===', c_as_of, c_horizon;

    -- Step 1: Function 2 for every batch, the 5 tightest batches are printed.
    FOR v_batch IN
        SELECT w.inventoryid
        FROM medwarehouse w
        CROSS JOIN LATERAL fn_stock_forecast(w.inventoryid, c_as_of, c_horizon) f
        ORDER BY f.days_of_cover NULLS LAST, w.inventoryid
        LIMIT 5
    LOOP
        v_forecast := fn_stock_forecast(v_batch.inventoryid, c_as_of, c_horizon);
        v_rank := v_rank + 1;
        RAISE NOTICE '%. batch % (%) | stock % / min % | % per day | % days of cover | in % days: % | % | order %',
            v_rank, v_forecast.inventoryid, v_forecast.medications, v_forecast.quantityinstock,
            v_forecast.minimumthreshold, v_forecast.avg_daily_use, v_forecast.days_of_cover,
            c_horizon, v_forecast.projected_stock, v_forecast.status, v_forecast.suggested_order_qty;
    END LOOP;

    -- Step 2: Procedure 2
    CALL pr_pharmacy_stock_maintenance(c_as_of, c_horizon, v_checked, v_flagged, v_reorders, v_written);

    -- Step 3: the stock after the run
    FOR v_status IN
        SELECT batchstatus, count(*) AS batches, sum(quantityinstock) AS units
        FROM medwarehouse
        GROUP BY batchstatus
        ORDER BY batches DESC
    LOOP
        RAISE NOTICE '  %: % batch(es), % unit(s)', rpad(v_status.batchstatus, 12), v_status.batches, v_status.units;
    END LOOP;

    RAISE NOTICE 'Checked %, flagged %, new purchase requests %, units written off %',
        v_checked, v_flagged, v_reorders, v_written;
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Main 2 stopped: % (SQLSTATE %)', SQLERRM, SQLSTATE;
        RAISE;
END;
$$;

-- What changed in the database: the open purchase requests.
SELECT r.requestid, r.inventoryid, w.batchnumber, w.batchstatus, w.quantityinstock,
       w.minimumthreshold, r.requestedqty, r.reason, r.createdon, r.note
FROM reorder_request r
JOIN medwarehouse w ON w.inventoryid = r.inventoryid
WHERE r.status = 'Open'
ORDER BY r.reason, r.inventoryid;
