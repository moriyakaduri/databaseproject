-- =====================================================================
-- Stage B - 3 indexes, run time before and after
-- For each index: EXPLAIN ANALYZE before -> CREATE INDEX -> ANALYZE ->
-- EXPLAIN ANALYZE after. Run each EXPLAIN 3 times and write down the last
-- "Execution Time" (the first run may be slower because of a cold cache).
-- =====================================================================

-- Reset: make sure the indexes do not exist before the "before" tests
DROP INDEX IF EXISTS idx_prescription_issued_ym;
DROP INDEX IF EXISTS idx_prescription_medication;
DROP INDEX IF EXISTS idx_dispensing_status_date;
ANALYZE PRESCRIPTION;
ANALYZE DISPENSING;


-- =====================================================================
-- I1: expression index on year + month of DateIssued
-- Why: most of our queries filter with EXTRACT(YEAR ...) and
-- EXTRACT(MONTH ...). A regular index on DateIssued cannot be used for
-- that (the column is wrapped in a function), so the index has to be
-- built on the same expressions.
-- Test query: prescriptions per ward in October 2026 (query S6)
-- =====================================================================

-- I1 - BEFORE
EXPLAIN (ANALYZE, BUFFERS)
SELECT w.WardID, w.WardType, COUNT(*) AS prescriptions_count
FROM WARD w
JOIN PATIENT p       ON p.WardID = w.WardID
JOIN PRESCRIPTION pr ON pr.PatientID = p.ID
WHERE EXTRACT(YEAR  FROM pr.DateIssued) = 2026
  AND EXTRACT(MONTH FROM pr.DateIssued) = 10
GROUP BY w.WardID, w.WardType;

CREATE INDEX idx_prescription_issued_ym
ON PRESCRIPTION ((EXTRACT(YEAR FROM DateIssued)), (EXTRACT(MONTH FROM DateIssued)));
ANALYZE PRESCRIPTION;

-- I1 - AFTER
EXPLAIN (ANALYZE, BUFFERS)
SELECT w.WardID, w.WardType, COUNT(*) AS prescriptions_count
FROM WARD w
JOIN PATIENT p       ON p.WardID = w.WardID
JOIN PRESCRIPTION pr ON pr.PatientID = p.ID
WHERE EXTRACT(YEAR  FROM pr.DateIssued) = 2026
  AND EXTRACT(MONTH FROM pr.DateIssued) = 10
GROUP BY w.WardID, w.WardType;


-- =====================================================================
-- I2: index on PRESCRIPTION(MedicationCode)
-- Why: PostgreSQL does not create an index for a foreign key
-- automatically. Every screen that opens "all prescriptions of a
-- medication" and every join from MEDICATION to PRESCRIPTION (S2, S9)
-- needs it.
-- Test query: all prescriptions of one medication, with patient names
-- =====================================================================

-- I2 - BEFORE
EXPLAIN (ANALYZE, BUFFERS)
SELECT pr.PrescriptionCode, pr.DateIssued, pr.QuantityRequested, pr.Status,
       p.FirstName, p.LastName
FROM PRESCRIPTION pr
JOIN PATIENT p ON p.ID = pr.PatientID
WHERE pr.MedicationCode = 1395
ORDER BY pr.DateIssued;

CREATE INDEX idx_prescription_medication
ON PRESCRIPTION (MedicationCode);
ANALYZE PRESCRIPTION;

-- I2 - AFTER
EXPLAIN (ANALYZE, BUFFERS)
SELECT pr.PrescriptionCode, pr.DateIssued, pr.QuantityRequested, pr.Status,
       p.FirstName, p.LastName
FROM PRESCRIPTION pr
JOIN PATIENT p ON p.ID = pr.PatientID
WHERE pr.MedicationCode = 1395
ORDER BY pr.DateIssued;


-- =====================================================================
-- I3: composite index on DISPENSING(DispenseStatus, DispenseDate)
-- Why: the dispensing screen filters by status and then by a date range
-- (status chips + month), and D1 / D3 / U3 use the same two columns.
-- The equality column goes first, the range column second.
-- Test query: cancelled dispensings in Jan-Mar 2026.
-- Note: the range is written with >= and < (not EXTRACT) so the index
-- can be used.
-- =====================================================================

-- I3 - BEFORE
EXPLAIN (ANALYZE, BUFFERS)
SELECT DispenseID, PharmacistName, DispenseDate, QuantityDispensed
FROM DISPENSING
WHERE DispenseStatus = 'Cancelled'
  AND DispenseDate >= DATE '2026-01-01'
  AND DispenseDate <  DATE '2026-04-01'
ORDER BY DispenseDate;

CREATE INDEX idx_dispensing_status_date
ON DISPENSING (DispenseStatus, DispenseDate);
ANALYZE DISPENSING;

-- I3 - AFTER
EXPLAIN (ANALYZE, BUFFERS)
SELECT DispenseID, PharmacistName, DispenseDate, QuantityDispensed
FROM DISPENSING
WHERE DispenseStatus = 'Cancelled'
  AND DispenseDate >= DATE '2026-01-01'
  AND DispenseDate <  DATE '2026-04-01'
ORDER BY DispenseDate;
