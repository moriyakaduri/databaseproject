\set ON_ERROR_STOP on
-- Run against an isolated copy of the laboratory source database.
CREATE EXTENSION IF NOT EXISTS postgres_fdw;
CREATE SCHEMA IF NOT EXISTS pharmacy_remote;
CREATE SERVER IF NOT EXISTS pharmacy_peer FOREIGN DATA WRAPPER postgres_fdw
  OPTIONS (host :'peer_host', port :'peer_port', dbname 'pharmacy_peer');
CREATE USER MAPPING IF NOT EXISTS FOR CURRENT_USER SERVER pharmacy_peer
  OPTIONS (user :'peer_user', password :'peer_password');
DROP FOREIGN TABLE IF EXISTS pharmacy_remote.patient;
IMPORT FOREIGN SCHEMA public LIMIT TO (patient) FROM SERVER pharmacy_peer INTO pharmacy_remote;

SELECT count(*) AS national_id_overlap
FROM public.patient l JOIN pharmacy_remote.patient p ON l.idnumber = btrim(p.id);

EXPLAIN (VERBOSE, ANALYZE)
SELECT count(*) FROM public.patient l JOIN pharmacy_remote.patient p ON l.idnumber = btrim(p.id);

EXPLAIN (VERBOSE, ANALYZE)
SELECT id FROM pharmacy_remote.patient WHERE id = '000000000';
