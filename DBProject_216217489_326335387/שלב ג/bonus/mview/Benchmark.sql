\set ON_ERROR_STOP on
-- Isolate the benchmark so it can be rerun without changing the core backup.
BEGIN;
CREATE MATERIALIZED VIEW mv_ward_month_pharmacy_stats AS SELECT * FROM v_ward_month_pharmacy_stats;
CREATE INDEX ON mv_ward_month_pharmacy_stats(month, wardtype);
REFRESH MATERIALIZED VIEW mv_ward_month_pharmacy_stats;
\echo 'Original view (3 runs)'
SELECT 'EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM v_ward_month_pharmacy_stats WHERE month = DATE ''2026-10-01'''
FROM generate_series(1, 3)
\gexec
\echo 'Materialized view (3 runs)'
SELECT 'EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM mv_ward_month_pharmacy_stats WHERE month = DATE ''2026-10-01'''
FROM generate_series(1, 3)
\gexec
ROLLBACK;
