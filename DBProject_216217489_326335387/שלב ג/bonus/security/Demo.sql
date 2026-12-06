\set ON_ERROR_STOP on
SET ROLE lab_staff;
SELECT resultid, testcode FROM v_lab_results_overview ORDER BY resultid LIMIT 1;
SELECT has_table_privilege(current_user, 'prescription', 'SELECT') AS prescription_access,
       has_table_privilege(current_user, 'v_pharmacy_prescriptions', 'SELECT') AS pharmacy_view_access;
\set ON_ERROR_STOP off
SELECT prescriptioncode FROM prescription LIMIT 1;
\echo Denied SQLSTATE :SQLSTATE (expected 42501)
\set ON_ERROR_STOP on
RESET ROLE;

BEGIN;
\set ON_ERROR_STOP off
UPDATE v_open_lab_alerts SET status = 'Resolved'
WHERE alertid = (SELECT min(alertid) FROM v_open_lab_alerts);
\echo CHECK OPTION SQLSTATE :SQLSTATE (expected 44000)
ROLLBACK;
\set ON_ERROR_STOP on
