-- Cluster-level roles on the dedicated Stage C server. Repeated runs are safe.
SELECT format('CREATE ROLE %I NOLOGIN', role_name)
FROM (VALUES ('lab_staff'), ('pharmacy_staff'), ('integration_auditor')) AS wanted(role_name)
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = role_name)
\gexec

GRANT USAGE ON SCHEMA public TO lab_staff, pharmacy_staff, integration_auditor;
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM lab_staff, pharmacy_staff, integration_auditor;
GRANT SELECT ON v_lab_results_overview TO lab_staff;
GRANT SELECT ON v_pharmacy_prescriptions TO pharmacy_staff;
GRANT SELECT ON v_lab_results_overview, v_pharmacy_prescriptions, v_medication_monitoring_compliance TO integration_auditor;

CREATE OR REPLACE VIEW v_open_lab_alerts AS
SELECT alertid, severity, createdat, status FROM labalert WHERE status = 'Open' WITH LOCAL CHECK OPTION;
GRANT SELECT ON v_open_lab_alerts TO lab_staff;
