-- Procedure 2: pr_pharmacy_stock_maintenance
-- The pharmacy's nightly stock check. For every batch in medwarehouse it calls
-- fn_stock_forecast (Function 2) and then:
--   * Expired       -> writes the remaining stock off (stock_movement) and sets the quantity to 0,
--   * Critical / Reorder / Expired -> opens a purchase request (reorder_request),
--     or raises the quantity of the request that is already open,
--   * every batch   -> gets its new batchstatus and the check date.
-- At the end it deletes open requests that are no longer needed.
--
-- Programming elements: explicit cursor FOR UPDATE with UPDATE ... WHERE CURRENT OF,
-- %ROWTYPE and composite records, CASE statement, a BEGIN ... EXCEPTION block that
-- catches unique_violation, DML (INSERT, UPDATE, DELETE), INOUT parameters, loops.
--
-- Use from SQL (pgAdmin):
--   CALL pr_pharmacy_stock_maintenance(DATE '2026-12-01', 60, NULL, NULL, NULL, NULL);
CREATE OR REPLACE PROCEDURE pr_pharmacy_stock_maintenance(
    p_as_of        date    DEFAULT DATE '2026-12-01',
    p_horizon_days integer DEFAULT 60,
    INOUT p_checked     integer DEFAULT 0,
    INOUT p_flagged     integer DEFAULT 0,
    INOUT p_reorders    integer DEFAULT 0,
    INOUT p_written_off integer DEFAULT 0
)
LANGUAGE plpgsql
AS $$
DECLARE
    c_batches CURSOR FOR
        SELECT * FROM medwarehouse ORDER BY inventoryid FOR UPDATE;

    v_batch     medwarehouse%ROWTYPE;
    v_forecast  stock_forecast;
    v_runid     integer;
    v_updated   integer := 0;
    v_withdrawn integer := 0;
BEGIN
    IF p_as_of IS NULL OR p_horizon_days IS NULL OR p_horizon_days NOT BETWEEN 1 AND 365 THEN
        RAISE EXCEPTION 'p_as_of is required and p_horizon_days must be 1..365 (got %, %)', p_as_of, p_horizon_days
            USING ERRCODE = 'invalid_parameter_value';
    END IF;

    p_checked := 0; p_flagged := 0; p_reorders := 0; p_written_off := 0;

    INSERT INTO program_run_log (programname, asofdate)
    VALUES ('pr_pharmacy_stock_maintenance', p_as_of)
    RETURNING runid INTO v_runid;

    OPEN c_batches;
    LOOP
        FETCH c_batches INTO v_batch;
        EXIT WHEN NOT FOUND;
        p_checked := p_checked + 1;

        v_forecast := fn_stock_forecast(v_batch.inventoryid, p_as_of, p_horizon_days);

        CASE v_forecast.status
            WHEN 'Expired' THEN
                IF v_batch.quantityinstock > 0 THEN
                    INSERT INTO stock_movement (inventoryid, movementtype, quantity, movedon, note)
                    VALUES (v_batch.inventoryid, 'WriteOff', v_batch.quantityinstock, p_as_of,
                            format('Batch %s expired on %s', v_batch.batchnumber, v_batch.expirationdate));
                    p_written_off := p_written_off + v_batch.quantityinstock;
                END IF;
                UPDATE medwarehouse
                SET quantityinstock = 0, batchstatus = 'Expired', lastcheckedon = p_as_of
                WHERE CURRENT OF c_batches;
            WHEN 'Available' THEN
                UPDATE medwarehouse
                SET batchstatus = 'Available', lastcheckedon = p_as_of
                WHERE CURRENT OF c_batches;
            ELSE   -- Critical, Reorder, ExpiringSoon
                UPDATE medwarehouse
                SET batchstatus = v_forecast.status, lastcheckedon = p_as_of
                WHERE CURRENT OF c_batches;
        END CASE;
        v_updated := v_updated + 1;

        IF v_forecast.status <> 'Available' THEN
            p_flagged := p_flagged + 1;
        END IF;

        IF v_forecast.status IN ('Critical', 'Reorder', 'Expired') THEN
            BEGIN
                INSERT INTO reorder_request (inventoryid, requestedqty, reason, createdon, note)
                VALUES (v_batch.inventoryid, v_forecast.suggested_order_qty, v_forecast.status, p_as_of,
                        format('%s: %s in stock, %s per day, %s days of cover',
                               v_forecast.medications, v_batch.quantityinstock,
                               v_forecast.avg_daily_use, coalesce(v_forecast.days_of_cover::text, 'no use')));
                p_reorders := p_reorders + 1;
            EXCEPTION
                WHEN unique_violation THEN
                    -- uq_reorder_request_open allows one open request per batch.
                    UPDATE reorder_request
                    SET requestedqty = greatest(requestedqty, v_forecast.suggested_order_qty),
                        note = note || format(' | rechecked %s', p_as_of)
                    WHERE inventoryid = v_batch.inventoryid AND status = 'Open';
                    RAISE NOTICE 'Batch %: an open request already exists, quantity kept at the larger value',
                        v_batch.inventoryid;
            END;
        END IF;
    END LOOP;
    CLOSE c_batches;

    -- Requests for batches that recovered are withdrawn.
    DELETE FROM reorder_request r
    USING medwarehouse w
    WHERE r.inventoryid = w.inventoryid
      AND r.status = 'Open'
      AND w.batchstatus IN ('Available', 'ExpiringSoon');
    GET DIAGNOSTICS v_withdrawn = ROW_COUNT;

    UPDATE program_run_log
    SET finishedat   = clock_timestamp(),
        rowsaffected = v_updated + p_reorders + v_withdrawn,
        details      = format('horizon=%s checked=%s flagged=%s new_requests=%s withdrawn=%s written_off=%s',
                              p_horizon_days, p_checked, p_flagged, p_reorders, v_withdrawn, p_written_off)
    WHERE runid = v_runid;

    RAISE NOTICE 'pr_pharmacy_stock_maintenance: % batch(es) checked, % flagged, % new request(s), % withdrawn, % unit(s) written off',
        p_checked, p_flagged, p_reorders, v_withdrawn, p_written_off;
END;
$$;

COMMENT ON PROCEDURE pr_pharmacy_stock_maintenance(date, integer, integer, integer, integer, integer) IS
    'Stage D Procedure 2: nightly stock check: batch status, write-offs and purchase requests.';
