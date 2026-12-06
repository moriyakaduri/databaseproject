-- =====================================================================
-- Stage B - 3 new constraints (ALTER TABLE)
-- For every constraint: (1) add it, (2) try to insert a row that breaks
-- it and show the error. Run each statement separately (or as a script -
-- psql continues after an error) and take a screenshot of every error.
-- =====================================================================

-- Reset (so the script can be run again)
ALTER TABLE PRESCRIPTION DROP CONSTRAINT IF EXISTS chk_prescription_status;
ALTER TABLE MEDWAREHOUSE DROP CONSTRAINT IF EXISTS uq_medwarehouse_batch;
ALTER TABLE MEDWAREHOUSE DROP CONSTRAINT IF EXISTS chk_medwarehouse_threshold;


-- =====================================================================
-- C1: CHECK - a prescription status can only be one of 4 known values
-- (the screens and the queries filter by these exact words)
-- =====================================================================
ALTER TABLE PRESCRIPTION
ADD CONSTRAINT chk_prescription_status
CHECK (Status IN ('Pending', 'Active', 'Completed', 'Cancelled'));

-- Breaks C1: 'Approved' is not an allowed status
-- Expected: ERROR - new row for relation "prescription" violates
--           check constraint "chk_prescription_status"
INSERT INTO PRESCRIPTION
  (PrescriptionCode, DateIssued, DoseInstructions, QuantityRequested,
   UrgencyStatus, Status, PatientID, DoctorID, DispenseID, MedicationCode)
VALUES
  (99001, '2026-11-29', 'Take 1 tablet daily', 5,
   'Routine', 'Approved', '858096611', '276839085', NULL, 1035);


-- =====================================================================
-- C2: UNIQUE - a batch number identifies one warehouse record only
-- =====================================================================
ALTER TABLE MEDWAREHOUSE
ADD CONSTRAINT uq_medwarehouse_batch
UNIQUE (BatchNumber);

-- Breaks C2: 'BATCH-2026-B001' already belongs to InventoryID 1
-- Expected: ERROR - duplicate key value violates unique constraint
--           "uq_medwarehouse_batch"
INSERT INTO MEDWAREHOUSE
  (InventoryID, QuantityInStock, MinimumThreshold, BatchNumber, ExpirationDate)
VALUES
  (9001, 100, 20, 'BATCH-2026-B001', '2027-06-01');


-- =====================================================================
-- C3: CHECK - the minimum threshold must be a positive number
-- (a threshold of 0 or less means the low-stock alert never fires)
-- =====================================================================
ALTER TABLE MEDWAREHOUSE
ADD CONSTRAINT chk_medwarehouse_threshold
CHECK (MinimumThreshold > 0);

-- Breaks C3: threshold 0
-- Expected: ERROR - new row for relation "medwarehouse" violates
--           check constraint "chk_medwarehouse_threshold"
INSERT INTO MEDWAREHOUSE
  (InventoryID, QuantityInStock, MinimumThreshold, BatchNumber, ExpirationDate)
VALUES
  (9002, 100, 0, 'BATCH-2026-NEW1', '2027-06-01');


-- Optional: list the constraints that were added (for the report)
SELECT conrelid::regclass AS table_name, conname AS constraint_name,
       pg_get_constraintdef(oid) AS definition
FROM pg_constraint
WHERE conname IN ('chk_prescription_status', 'uq_medwarehouse_batch',
                  'chk_medwarehouse_threshold');
