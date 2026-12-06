\set ON_ERROR_STOP on
\getenv reader_password QUERY_LAB_PASSWORD
SELECT 'CREATE ROLE query_lab_reader LOGIN' WHERE NOT EXISTS (
    SELECT 1 FROM pg_roles WHERE rolname = 'query_lab_reader'
)
\gexec
ALTER ROLE query_lab_reader PASSWORD :'reader_password';
ALTER ROLE query_lab_reader SET default_transaction_read_only = on;
ALTER ROLE query_lab_reader SET statement_timeout = '5s';
ALTER ROLE query_lab_reader SET search_path = pg_catalog, query_lab;
CREATE SCHEMA IF NOT EXISTS query_lab;
REVOKE ALL ON SCHEMA query_lab FROM PUBLIC;
GRANT USAGE ON SCHEMA query_lab TO query_lab_reader;
CREATE OR REPLACE VIEW query_lab.lab AS
SELECT testcode, category, priority, resultedat, isabnormal, turnaround_hours, open_alerts
FROM public.v_lab_results_overview;
CREATE OR REPLACE VIEW query_lab.pharmacy AS
SELECT dateissued, wardtype, medname, medication_type, prescription_status, dispensestatus,
       date_anomaly, quantityinstock, minimumthreshold, expirationdate
FROM public.v_pharmacy_prescriptions;
CREATE OR REPLACE VIEW query_lab.monitoring AS
SELECT wardtype, ingredientname, prescription_status, dateissued, testcode, due_date,
       monitoring_status, isabnormal
FROM public.v_medication_monitoring_compliance;
REVOKE ALL ON SCHEMA public FROM query_lab_reader;
GRANT SELECT ON query_lab.lab, query_lab.pharmacy, query_lab.monitoring TO query_lab_reader;
