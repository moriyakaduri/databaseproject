-- =====================================================================
-- Screen: "Prescription management" - filter "controlled substances"
-- S1: Patients who got SPECIAL medications in 2026 (with ward + count)
-- Form A = JOIN        Form B = IN subquery
-- =====================================================================

-- S1 - Form A
SELECT p.IDNumber AS ID, p.FirstName, p.LastName, w.WardType, -- INTEGRATION CHANGE
       COUNT(*) AS prescriptions_count
FROM PATIENT p
JOIN WARD w          ON p.WardID = w.WardID
JOIN PRESCRIPTION pr ON pr.PatientID = p.PatientID -- INTEGRATION CHANGE
JOIN SPECIALMED s    ON s.MedicationCode = pr.MedicationCode
WHERE EXTRACT(YEAR FROM pr.DateIssued) = 2026
GROUP BY p.PatientID, p.FirstName, p.LastName, w.WardType -- INTEGRATION CHANGE
ORDER BY prescriptions_count DESC, p.LastName;

-- S1 - Form B
SELECT p.IDNumber AS ID, p.FirstName, p.LastName, w.WardType, -- INTEGRATION CHANGE
       COUNT(*) AS prescriptions_count
FROM PATIENT p
JOIN WARD w          ON p.WardID = w.WardID
JOIN PRESCRIPTION pr ON pr.PatientID = p.PatientID -- INTEGRATION CHANGE
WHERE EXTRACT(YEAR FROM pr.DateIssued) = 2026
  AND pr.MedicationCode IN (SELECT MedicationCode FROM SPECIALMED)
GROUP BY p.PatientID, p.FirstName, p.LastName, w.WardType -- INTEGRATION CHANGE
ORDER BY prescriptions_count DESC, p.LastName;


-- =====================================================================
-- S2: Medications that were NOT prescribed at all in October 2026
--     (no demand), with their location, stock and expiration date
-- Screen: "Medication & inventory management" - filter "no recent demand"
-- Form A = NOT IN      Form B = NOT EXISTS
-- =====================================================================

-- S2 - Form A
SELECT m.MedicationCode, m.MedName, m.Dosage, m.StorageLocation,
       w.QuantityInStock, w.ExpirationDate
FROM MEDICATION m
JOIN MEDWAREHOUSE w ON w.InventoryID = m.InventoryID
WHERE m.MedicationCode NOT IN (SELECT pr.MedicationCode
                               FROM PRESCRIPTION pr
                               WHERE EXTRACT(YEAR FROM pr.DateIssued) = 2026
                                 AND EXTRACT(MONTH FROM pr.DateIssued) = 10)
ORDER BY w.ExpirationDate, m.MedName;

-- S2 - Form B
SELECT m.MedicationCode, m.MedName, m.Dosage, m.StorageLocation,
       w.QuantityInStock, w.ExpirationDate
FROM MEDICATION m
JOIN MEDWAREHOUSE w ON w.InventoryID = m.InventoryID
WHERE NOT EXISTS (SELECT 1
                  FROM PRESCRIPTION pr
                  WHERE pr.MedicationCode = m.MedicationCode
                    AND EXTRACT(YEAR FROM pr.DateIssued) = 2026
                    AND EXTRACT(MONTH FROM pr.DateIssued) = 10)
ORDER BY w.ExpirationDate, m.MedName;


-- =====================================================================
-- S3: DIVISION - wards whose patients received prescriptions of EVERY
--     medication type (regular, refrigerated AND special) in the first
--     14 days of October 2026
-- Screen: "Dispensing & distribution to wards"
-- Form A = double NOT EXISTS ("there is no medication type the ward did not receive")
-- Form B = GROUP BY + HAVING COUNT(DISTINCT type) = number of types
-- med_types is a small helper table: every medication code with its type.
-- =====================================================================

-- S3 - Form A
WITH med_types AS (
    SELECT MedicationCode, 'Regular' AS med_type FROM REGULARMED
    UNION ALL
    SELECT MedicationCode, 'Fridge'  AS med_type FROM FRIDGEMED
    UNION ALL
    SELECT MedicationCode, 'Special' AS med_type FROM SPECIALMED
)
SELECT w.WardID, w.WardType, w.Floor, w.Capacity
FROM WARD w
WHERE NOT EXISTS (
        SELECT 1
        FROM (SELECT DISTINCT med_type FROM med_types) t
        WHERE NOT EXISTS (
                SELECT 1
                FROM PRESCRIPTION pr
                JOIN PATIENT p    ON p.PatientID = pr.PatientID -- INTEGRATION CHANGE
                JOIN med_types mt ON mt.MedicationCode = pr.MedicationCode
                WHERE p.WardID = w.WardID
                  AND mt.med_type = t.med_type
                  AND EXTRACT(YEAR  FROM pr.DateIssued) = 2026
                  AND EXTRACT(MONTH FROM pr.DateIssued) = 10
                  AND EXTRACT(DAY   FROM pr.DateIssued) <= 14))
ORDER BY w.Floor, w.WardType;

-- S3 - Form B
WITH med_types AS (
    SELECT MedicationCode, 'Regular' AS med_type FROM REGULARMED
    UNION ALL
    SELECT MedicationCode, 'Fridge'  AS med_type FROM FRIDGEMED
    UNION ALL
    SELECT MedicationCode, 'Special' AS med_type FROM SPECIALMED
)
SELECT w.WardID, w.WardType, w.Floor, w.Capacity
FROM WARD w
JOIN PATIENT p       ON p.WardID = w.WardID
JOIN PRESCRIPTION pr ON pr.PatientID = p.PatientID -- INTEGRATION CHANGE
JOIN med_types mt    ON mt.MedicationCode = pr.MedicationCode
WHERE EXTRACT(YEAR  FROM pr.DateIssued) = 2026
  AND EXTRACT(MONTH FROM pr.DateIssued) = 10
  AND EXTRACT(DAY   FROM pr.DateIssued) <= 14
GROUP BY w.WardID, w.WardType, w.Floor, w.Capacity
HAVING COUNT(DISTINCT mt.med_type) = (SELECT COUNT(DISTINCT med_type) FROM med_types)
ORDER BY w.Floor, w.WardType;


-- =====================================================================
-- Screen: "Prescription management" - patients who need extra attention
-- S4: INTERSECT - patients who got BOTH a refrigerated medication AND a
--     special medication in the first half of 2026
-- Form A = INTERSECT        Form B = two IN subqueries
-- =====================================================================

-- S4 - Form A
SELECT p.IDNumber AS ID, p.FirstName, p.LastName, p.Phone -- INTEGRATION CHANGE
FROM PATIENT p
JOIN PRESCRIPTION pr ON pr.PatientID = p.PatientID -- INTEGRATION CHANGE
JOIN FRIDGEMED f     ON f.MedicationCode = pr.MedicationCode
WHERE EXTRACT(YEAR FROM pr.DateIssued) = 2026
  AND EXTRACT(MONTH FROM pr.DateIssued) <= 6
INTERSECT
SELECT p.IDNumber AS ID, p.FirstName, p.LastName, p.Phone -- INTEGRATION CHANGE
FROM PATIENT p
JOIN PRESCRIPTION pr ON pr.PatientID = p.PatientID -- INTEGRATION CHANGE
JOIN SPECIALMED s    ON s.MedicationCode = pr.MedicationCode
WHERE EXTRACT(YEAR FROM pr.DateIssued) = 2026
  AND EXTRACT(MONTH FROM pr.DateIssued) <= 6
ORDER BY LastName, FirstName;

-- S4 - Form B
SELECT p.IDNumber AS ID, p.FirstName, p.LastName, p.Phone -- INTEGRATION CHANGE
FROM PATIENT p
WHERE p.PatientID IN (SELECT pr.PatientID -- INTEGRATION CHANGE
               FROM PRESCRIPTION pr
               JOIN FRIDGEMED f ON f.MedicationCode = pr.MedicationCode
               WHERE EXTRACT(YEAR FROM pr.DateIssued) = 2026
                 AND EXTRACT(MONTH FROM pr.DateIssued) <= 6)
  AND p.PatientID IN (SELECT pr.PatientID -- INTEGRATION CHANGE
               FROM PRESCRIPTION pr
               JOIN SPECIALMED s ON s.MedicationCode = pr.MedicationCode
               WHERE EXTRACT(YEAR FROM pr.DateIssued) = 2026
                 AND EXTRACT(MONTH FROM pr.DateIssued) <= 6)
ORDER BY p.LastName, p.FirstName;


-- =====================================================================
-- Screen: "Main dashboard" (alerts) and "Medication & inventory management"
-- S5: UNION - one alert list for the warehouse: medications with LOW STOCK
--     together with medications EXPIRING in the first half of 2027
--     (alert_type says why the medication is in the list)
-- =====================================================================
SELECT 'Low stock' AS alert_type, m.MedName, m.Dosage,
       w.QuantityInStock, w.ExpirationDate
FROM MEDICATION m
JOIN MEDWAREHOUSE w ON w.InventoryID = m.InventoryID
WHERE w.QuantityInStock < w.MinimumThreshold
UNION
SELECT 'Expiring soon' AS alert_type, m.MedName, m.Dosage,
       w.QuantityInStock, w.ExpirationDate
FROM MEDICATION m
JOIN MEDWAREHOUSE w ON w.InventoryID = m.InventoryID
WHERE EXTRACT(YEAR FROM w.ExpirationDate) = 2027
  AND EXTRACT(MONTH FROM w.ExpirationDate) <= 6
ORDER BY alert_type, ExpirationDate, MedName;


-- =====================================================================
-- S6: WINDOW FUNCTION - prescription distribution by ward in October 2026:
--     number of prescriptions, share of all prescriptions (%) and rank
-- Screen: "Main dashboard" - chart "prescription distribution by ward"
-- =====================================================================
SELECT w.WardID, w.WardType,
       COUNT(*)                                          AS prescriptions_count,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS percent_of_all,
       RANK() OVER (ORDER BY COUNT(*) DESC)              AS ward_rank
FROM WARD w
JOIN PATIENT p       ON p.WardID = w.WardID
JOIN PRESCRIPTION pr ON pr.PatientID = p.PatientID -- INTEGRATION CHANGE
WHERE EXTRACT(YEAR  FROM pr.DateIssued) = 2026
  AND EXTRACT(MONTH FROM pr.DateIssued) = 10
GROUP BY w.WardID, w.WardType
ORDER BY ward_rank, w.WardType;


-- =====================================================================
-- Screen: "Main dashboard" - urgent (STAT) prescriptions card, per ward
-- S7: LEFT JOIN - every ward (even wards with no emergencies): number of
--     patients and number of Emergency prescriptions issued in days 1-15 of March 2026
-- =====================================================================
SELECT w.WardID, w.WardType, w.Floor,
       COUNT(DISTINCT p.PatientID)         AS patients_count, -- INTEGRATION CHANGE
       COUNT(pr.PrescriptionCode)   AS emergency_prescriptions
FROM WARD w
LEFT JOIN PATIENT p       ON p.WardID = w.WardID
LEFT JOIN PRESCRIPTION pr ON pr.PatientID = p.PatientID -- INTEGRATION CHANGE
                         AND pr.UrgencyStatus = 'Emergency'
                         AND EXTRACT(YEAR FROM pr.DateIssued) = 2026
                         AND EXTRACT(MONTH FROM pr.DateIssued) = 3
                         AND EXTRACT(DAY FROM pr.DateIssued) <= 15
GROUP BY w.WardID, w.WardType, w.Floor
ORDER BY emergency_prescriptions DESC, w.WardType;


-- =====================================================================
-- S8: CASE - dispensing status summary per ward in October 2026:
--     how many dispensings are in each status, and the completion percentage
-- Screen: "Dispensing & distribution to wards" - status filter chips
-- (a dispensing is linked to a ward through its prescription and patient)
-- =====================================================================
SELECT w.WardID, w.WardType,
       COUNT(*) AS dispensings_count,
       SUM(CASE WHEN d.DispenseStatus = 'Pending Verification' THEN 1 ELSE 0 END) AS pending_verification,
       SUM(CASE WHEN d.DispenseStatus = 'Ready for Pickup'     THEN 1 ELSE 0 END) AS ready_for_pickup,
       SUM(CASE WHEN d.DispenseStatus = 'Partially Dispensed'  THEN 1 ELSE 0 END) AS partially_dispensed,
       SUM(CASE WHEN d.DispenseStatus = 'Completed'            THEN 1 ELSE 0 END) AS completed,
       SUM(CASE WHEN d.DispenseStatus = 'Cancelled'            THEN 1 ELSE 0 END) AS cancelled,
       ROUND(100.0 * SUM(CASE WHEN d.DispenseStatus = 'Completed' THEN 1 ELSE 0 END)
             / COUNT(*), 1) AS completion_percent
FROM DISPENSING d
JOIN PRESCRIPTION pr ON pr.DispenseID = d.DispenseID
JOIN PATIENT p       ON p.PatientID = pr.PatientID -- INTEGRATION CHANGE
JOIN WARD w          ON w.WardID = p.WardID
WHERE EXTRACT(YEAR  FROM d.DispenseDate) = 2026
  AND EXTRACT(MONTH FROM d.DispenseDate) = 10
GROUP BY w.WardID, w.WardType
ORDER BY dispensings_count DESC, w.WardType;


-- =====================================================================
-- S9 (BONUS): ORDER RECOMMENDATION - how much of each medication to order.
--   For every medication in the warehouse: take the quantity requested in
--   each of the LAST 3 FULL MONTHS, add them up, divide by 3 (average) and
--   round up. That number is the recommended order quantity.
--   Example: 16 + 14 + 10 = 40  ->  40 / 3 = 13.3  ->  recommend 14
--   Medications with no requests in these months appear with 0.
-- Screen: "Main dashboard" (medications to restock) and "Medication & inventory management" (order button)
-- =====================================================================
SELECT m.MedicationCode, m.MedName, m.Dosage, w.QuantityInStock,
       SUM(CASE WHEN EXTRACT(MONTH FROM pr.DateIssued) =
                     EXTRACT(MONTH FROM CURRENT_DATE - INTERVAL '3 months')
                THEN pr.QuantityRequested ELSE 0 END) AS three_months_ago,
       SUM(CASE WHEN EXTRACT(MONTH FROM pr.DateIssued) =
                     EXTRACT(MONTH FROM CURRENT_DATE - INTERVAL '2 months')
                THEN pr.QuantityRequested ELSE 0 END) AS two_months_ago,
       SUM(CASE WHEN EXTRACT(MONTH FROM pr.DateIssued) =
                     EXTRACT(MONTH FROM CURRENT_DATE - INTERVAL '1 month')
                THEN pr.QuantityRequested ELSE 0 END) AS last_month,
       COALESCE(SUM(pr.QuantityRequested), 0)                  AS total_last_3_months,
       CEIL(COALESCE(SUM(pr.QuantityRequested), 0) / 3.0)      AS recommended_order
FROM MEDICATION m
JOIN MEDWAREHOUSE w ON w.InventoryID = m.InventoryID
LEFT JOIN PRESCRIPTION pr ON pr.MedicationCode = m.MedicationCode
                         AND pr.DateIssued >= DATE_TRUNC('month', CURRENT_DATE) - INTERVAL '3 months'
                         AND pr.DateIssued <  DATE_TRUNC('month', CURRENT_DATE)
GROUP BY m.MedicationCode, m.MedName, m.Dosage, w.QuantityInStock
ORDER BY recommended_order DESC, m.MedName;


-- =====================================================================
-- DELETE queries  (run D1 before D3)
-- =====================================================================

-- Screen: "Dispensing & distribution" (background cleanup)
-- D1: Delete DRAWN_FROM rows of cancelled dispensings from Jan-Mar 2026
DELETE FROM DRAWN_FROM
WHERE DispenseID IN (SELECT DispenseID
                     FROM DISPENSING
                     WHERE DispenseStatus = 'Cancelled'
                       AND EXTRACT(YEAR FROM DispenseDate) = 2026
                       AND EXTRACT(MONTH FROM DispenseDate) <= 3);

-- Screen: "Prescription management" (background cleanup)
-- D2: Delete cancelled prescriptions of regular medications that were never
--     dispensed, issued in Jan-Feb 2026
DELETE FROM PRESCRIPTION
WHERE Status = 'Cancelled'
  AND DispenseID IS NULL
  AND EXTRACT(YEAR FROM DateIssued) = 2026
  AND EXTRACT(MONTH FROM DateIssued) <= 2
  AND MedicationCode IN (SELECT MedicationCode FROM REGULARMED);

-- Screen: "Dispensing & distribution" (background cleanup)
-- D3: Delete cancelled 2026 dispensings that no prescription and no
--     DRAWN_FROM row refers to (so no foreign key error)
DELETE FROM DISPENSING
WHERE DispenseStatus = 'Cancelled'
  AND EXTRACT(YEAR FROM DispenseDate) = 2026
  AND DispenseID NOT IN (SELECT DispenseID FROM PRESCRIPTION
                         WHERE DispenseID IS NOT NULL)
  AND DispenseID NOT IN (SELECT DispenseID FROM DRAWN_FROM);


-- =====================================================================
-- UPDATE queries
-- =====================================================================

-- Screen: "Prescription management" - reject / cancel prescription
-- U1: Cancel 'Pending' prescriptions of regular medications issued Jan-Apr 2026
UPDATE PRESCRIPTION
SET Status = 'Cancelled'
WHERE Status = 'Pending'
  AND EXTRACT(YEAR FROM DateIssued) = 2026
  AND EXTRACT(MONTH FROM DateIssued) <= 4
  AND MedicationCode IN (SELECT MedicationCode FROM REGULARMED);

-- Screen: "Medication & inventory management"
-- U2: Raise the minimum threshold by 20% for warehouse batches of special
--     medications that expire in 2027
UPDATE MEDWAREHOUSE
SET MinimumThreshold = ROUND(MinimumThreshold * 1.2)
WHERE EXTRACT(YEAR FROM ExpirationDate) = 2027
  AND InventoryID IN (SELECT m.InventoryID
                      FROM MEDICATION m
                      JOIN SPECIALMED s ON s.MedicationCode = m.MedicationCode);

-- Screen: "Dispensing & distribution" - dispensing status
-- U3: Mark 'Completed' January 2026 dispensings as 'Partially Dispensed'
--     when less was dispensed than the prescriptions requested
UPDATE DISPENSING
SET DispenseStatus = 'Partially Dispensed'
WHERE DispenseStatus = 'Completed'
  AND EXTRACT(YEAR FROM DispenseDate) = 2026
  AND EXTRACT(MONTH FROM DispenseDate) = 1
  AND QuantityDispensed < (SELECT SUM(pr.QuantityRequested)
                           FROM PRESCRIPTION pr
                           WHERE pr.DispenseID = DISPENSING.DispenseID);
