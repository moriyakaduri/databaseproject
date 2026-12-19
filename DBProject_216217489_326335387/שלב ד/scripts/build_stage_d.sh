#!/bin/sh
# Builds hospital_stage4 from Stage C's backup3 and runs every Stage D file in order.
# Runs inside the Stage D db container (PGUSER is set there). Logs go to /build.
set -eu

stage=${STAGE_DIR:-/stage}
stage_c=${STAGE_C_DIR:-/stage_c}
build=${BUILD_DIR:-/build}
db=${STAGE_D_DB:-hospital_stage4}
run() { psql -X -v ON_ERROR_STOP=1 -d "$db" "$@"; }

dropdb --if-exists "$db"
createdb "$db"
pg_restore --no-owner --no-privileges --exit-on-error -d "$db" "$stage_c/backup3.dump"

cd "$stage"
for file in AlterTable.sql Helper_MonitoringDue.sql \
            Function1_MonitoringWorklist.sql Function2_StockForecast.sql \
            Procedure1_GenerateMonitoringOrders.sql Procedure2_PharmacyStockMaintenance.sql \
            Trigger1_PrescriptionStatusGuard.sql Trigger2_MonitoringResultAlert.sql; do
    echo "== $file"
    run -q -f "$file"
done

for file in Main1_LabMonitoringRun.sql Main2_PharmacyStockRun.sql \
            Proof_Trigger1_StatusGuard.sql Proof_Trigger2_MonitoringAlert.sql \
            Proof_Exceptions.sql Proof_ExpiredStock.sql; do
    echo "== $file"
    run -f "$file" > "$build/${file%.sql}.log" 2>&1 || { cat "$build/${file%.sql}.log"; exit 1; }
done

run -q -f TestPrograms.sql > "$build/TestPrograms.log" 2>&1 || { cat "$build/TestPrograms.log"; exit 1; }
tail -n 3 "$build/TestPrograms.log"
