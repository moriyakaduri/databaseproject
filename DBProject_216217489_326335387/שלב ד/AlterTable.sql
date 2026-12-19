-- Stage D (שלב ד) — every schema change made for the PL/pgSQL programs.
-- Runs once on hospital_stage4, a copy of the Stage C database restored from backup3.
-- Nothing here touches the Stage C files or the Stage C database.
BEGIN;
SET LOCAL search_path = public, pg_catalog;

-- 1. Pharmacy wing: a status and a check date for every stock batch.
--    Filled by Procedure2_PharmacyStockMaintenance.
ALTER TABLE medwarehouse
    ADD COLUMN batchstatus varchar(20) NOT NULL DEFAULT 'Available',
    ADD COLUMN lastcheckedon date;
ALTER TABLE medwarehouse
    ADD CONSTRAINT chk_medwarehouse_batchstatus
    CHECK (batchstatus IN ('Available', 'Reorder', 'Critical', 'ExpiringSoon', 'Expired'));

-- 2. Pharmacy wing: when the status of a prescription last changed, and a flag
--    for the pharmacist when a monitoring test comes back abnormal.
--    Filled by Trigger1_PrescriptionStatusGuard and Trigger2_MonitoringResultAlert.
ALTER TABLE prescription
    ADD COLUMN statuschangedat timestamp,
    ADD COLUMN reviewrequired boolean NOT NULL DEFAULT false;

-- 3. Lab wing: who created a test order. Orders created by
--    Procedure1_GenerateMonitoringOrders are marked AutoMonitoring.
ALTER TABLE testorder
    ADD COLUMN ordersource varchar(20) NOT NULL DEFAULT 'Manual';
ALTER TABLE testorder
    ADD CONSTRAINT chk_testorder_source CHECK (ordersource IN ('Manual', 'AutoMonitoring'));

-- 4. Lab wing: an alert can point at the prescription it concerns (cross-wing alert).
ALTER TABLE labalert
    ADD COLUMN prescriptioncode integer;
ALTER TABLE labalert
    ADD CONSTRAINT fk_labalert_prescription
    FOREIGN KEY (prescriptioncode) REFERENCES prescription(prescriptioncode);

-- 5. New table: history of every prescription status change (written by Trigger 1).
CREATE TABLE prescription_status_history (
    historyid        integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    prescriptioncode integer NOT NULL REFERENCES prescription(prescriptioncode),
    oldstatus        varchar(20) NOT NULL,
    newstatus        varchar(20) NOT NULL,
    changedat        timestamp NOT NULL DEFAULT now(),
    changedby        name NOT NULL DEFAULT current_user,
    note             text
);
ALTER TABLE prescription_status_history
    ADD CONSTRAINT chk_history_status_changed CHECK (oldstatus <> newstatus);

-- 6. New table: purchase requests the pharmacy opens (written by Procedure 2).
CREATE TABLE reorder_request (
    requestid    integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    inventoryid  integer NOT NULL REFERENCES medwarehouse(inventoryid),
    requestedqty integer NOT NULL,
    reason       varchar(30) NOT NULL,
    status       varchar(20) NOT NULL DEFAULT 'Open',
    createdon    date NOT NULL,
    note         text
);
ALTER TABLE reorder_request
    ADD CONSTRAINT chk_reorder_qty CHECK (requestedqty > 0),
    ADD CONSTRAINT chk_reorder_status CHECK (status IN ('Open', 'Ordered', 'Received', 'Withdrawn'));
-- At most one open request per batch. Procedure 2 relies on this to catch duplicates.
CREATE UNIQUE INDEX uq_reorder_request_open ON reorder_request (inventoryid) WHERE status = 'Open';

-- 7. New table: stock movements that are not dispensing (write-off of expired stock).
CREATE TABLE stock_movement (
    movementid   integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    inventoryid  integer NOT NULL REFERENCES medwarehouse(inventoryid),
    movementtype varchar(20) NOT NULL,
    quantity     integer NOT NULL,
    movedon      date NOT NULL,
    note         text
);
ALTER TABLE stock_movement
    ADD CONSTRAINT chk_movement_type CHECK (movementtype IN ('WriteOff', 'Correction')),
    ADD CONSTRAINT chk_movement_qty CHECK (quantity > 0);

-- 8. New table: one row per run of a procedure, so every run is traceable.
CREATE TABLE program_run_log (
    runid        integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    programname  varchar(60) NOT NULL,
    asofdate     date NOT NULL,
    startedat    timestamp NOT NULL DEFAULT clock_timestamp(),
    finishedat   timestamp,
    rowsaffected integer NOT NULL DEFAULT 0,
    details      text
);

-- Indexes used by the programs.
CREATE INDEX idx_medication_inventory ON medication (inventoryid);
CREATE INDEX idx_labtest_order ON labtest (orderid);
CREATE INDEX idx_history_prescription ON prescription_status_history (prescriptioncode);

COMMIT;
