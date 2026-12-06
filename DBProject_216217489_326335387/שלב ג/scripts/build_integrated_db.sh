#!/bin/sh
# The caller must point PGHOST to a private Stage C PostgreSQL cluster.
set -eu

stage=${STAGE_DIR:-/stage}
lab=${LAB_DIR:-/lab}
build=${BUILD_DIR:-/build}
psql_run() { psql -X -v ON_ERROR_STOP=1 "$@"; }

sed '/^SET transaction_timeout = 0;[[:space:]]*$/d' "$build/pharmacy.raw.sql" > "$build/pharmacy.sql"

for db in hospital_integrated pharmacy_source stage_c_lab_baseline; do
    dropdb --if-exists "$db"
    createdb "$db"
done

pg_restore --no-owner --no-privileges --exit-on-error -d hospital_integrated "$lab/backup2.dump"
pg_restore --no-owner --no-privileges --exit-on-error -d stage_c_lab_baseline "$lab/backup2.dump"
psql_run -q -d pharmacy_source -f "$build/pharmacy.sql"
pg_dump -s -O -x -d pharmacy_source -f "$build/createTables_pharmacy_current.sql"
pg_dump -s -O -x -d stage_c_lab_baseline -f "$build/createTables_lab_current.sql"
psql_run -d pharmacy_source -c 'ALTER SCHEMA public RENAME TO pharmacy'
pg_dump -O -x -n pharmacy -d pharmacy_source -f "$build/pharmacy_staged.sql"
psql_run -q -d hospital_integrated -f "$build/pharmacy_staged.sql"
CDPATH='' cd "$stage"
psql_run -d hospital_integrated -f audit/SourceAudit.sql
psql_run -d hospital_integrated -f Integrate.sql
psql_run -d hospital_integrated -f IntegrationData.sql
psql_run -d hospital_integrated -f bonus/real_data/RealReferenceData.sql
psql_run -d hospital_integrated -v skip_examples=1 -f Views.sql
psql_run -d hospital_integrated -f Verify.sql
psql_run -q -d hospital_integrated -f fingerprint.sql
