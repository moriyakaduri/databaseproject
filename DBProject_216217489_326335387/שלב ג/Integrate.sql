-- Run against the restored laboratory database with the pharmacy schema staged.
BEGIN;
SET LOCAL search_path = public, pg_catalog;

CREATE SCHEMA integration_audit;
CREATE TABLE integration_audit.conflict_log (
    source_id char(9) PRIMARY KEY,
    old_license varchar(20) NOT NULL,
    new_license varchar(20) NOT NULL,
    reason text NOT NULL
);
CREATE TABLE integration_audit.run_log (
    step text PRIMARY KEY,
    description text NOT NULL
);

-- Move the nine independent pharmacy tables and their indexes in place.
ALTER TABLE pharmacy.ward SET SCHEMA public;
ALTER TABLE pharmacy.medwarehouse SET SCHEMA public;
ALTER TABLE pharmacy.medication SET SCHEMA public;
ALTER TABLE pharmacy.regularmed SET SCHEMA public;
ALTER TABLE pharmacy.fridgemed SET SCHEMA public;
ALTER TABLE pharmacy.specialmed SET SCHEMA public;
ALTER TABLE pharmacy.dispensing SET SCHEMA public;
ALTER TABLE pharmacy.drawn_from SET SCHEMA public;
ALTER TABLE pharmacy.prescription SET SCHEMA public;

-- An assertion table turns a false check into a transaction failure.
CREATE TEMP TABLE integration_assertion (ok boolean NOT NULL CHECK (ok)) ON COMMIT DROP;

-- Match shared patients by national ID; retain the existing laboratory PK.
ALTER TABLE patient
    ADD COLUMN address varchar(150),
    ADD COLUMN wardid integer REFERENCES ward(wardid);

UPDATE patient p SET address = s.address, wardid = s.wardid
FROM pharmacy.patient s WHERE p.idnumber = btrim(s.id);

INSERT INTO patient (idnumber, firstname, lastname, dateofbirth, gender, phone, address, wardid)
SELECT btrim(s.id), s.firstname, s.lastname, s.dateofbirth,
       CASE s.gender WHEN 'Male' THEN 'M' WHEN 'Female' THEN 'F' END,
       s.phone, s.address, s.wardid
FROM pharmacy.patient s
WHERE NOT EXISTS (SELECT 1 FROM patient p WHERE p.idnumber = btrim(s.id))
ORDER BY s.id;

-- Distinct pharmacy national IDs remain distinct even if their license is duplicated.
ALTER TABLE doctor ADD COLUMN nationalid char(9) UNIQUE, ADD COLUMN email varchar(100);

CREATE TEMP TABLE doctor_mapping ON COMMIT DROP AS
WITH ranked AS (
    SELECT d.*, row_number() OVER (PARTITION BY licensenum ORDER BY doctorid) AS rank
    FROM pharmacy.doctor d
)
SELECT r.*,
       CASE WHEN r.rank = 1 AND NOT EXISTS (
                     SELECT 1 FROM doctor d WHERE d.licensenumber = r.licensenum)
            THEN r.licensenum
            ELSE left(r.licensenum, 20 - length('-D' || suffix.n)) || '-D' || suffix.n
       END AS integrated_license
FROM ranked r
CROSS JOIN LATERAL (
    SELECT r.rank + CASE WHEN EXISTS (
        SELECT 1 FROM doctor d WHERE d.licensenumber = r.licensenum
    ) THEN 1 ELSE 0 END AS n
) suffix;

INSERT INTO integration_audit.conflict_log (source_id, old_license, new_license, reason)
SELECT doctorid, licensenum, integrated_license, 'License collision; source national IDs remain distinct'
FROM doctor_mapping WHERE licensenum <> integrated_license;

INSERT INTO doctor (licensenumber, firstname, lastname, specialty, phone, email, nationalid)
SELECT integrated_license, firstname, lastname, specialty, phone, email, doctorid
FROM doctor_mapping ORDER BY doctorid;

-- Build and assert complete FK mappings before dropping any original keys.
ALTER TABLE prescription ADD COLUMN patient_ref integer, ADD COLUMN doctor_ref integer;
UPDATE prescription pr SET patient_ref = p.patientid
FROM patient p WHERE p.idnumber = btrim(pr.patientid);
UPDATE prescription pr SET doctor_ref = d.doctorid
FROM doctor d WHERE d.nationalid = pr.doctorid::char(9);

SELECT count(*) FILTER (WHERE patient_ref IS NULL) AS unmapped_patient,
       count(*) FILTER (WHERE doctor_ref IS NULL) AS unmapped_doctor FROM prescription;
INSERT INTO integration_assertion
SELECT NOT EXISTS (SELECT 1 FROM prescription WHERE patient_ref IS NULL OR doctor_ref IS NULL);

SELECT (SELECT count(*) FROM pharmacy.patient s JOIN patient p ON p.idnumber = btrim(s.id)) AS patients_mapped,
       (SELECT count(*) FROM pharmacy.doctor s JOIN doctor d ON d.nationalid = s.doctorid) AS doctors_mapped;
INSERT INTO integration_assertion
SELECT NOT EXISTS (SELECT 1 FROM pharmacy.patient s
                   WHERE NOT EXISTS (SELECT 1 FROM patient p WHERE p.idnumber = btrim(s.id)))
   AND NOT EXISTS (SELECT 1 FROM pharmacy.doctor s
                   WHERE NOT EXISTS (SELECT 1 FROM doctor d WHERE d.nationalid = s.doctorid));

ALTER TABLE prescription
    DROP CONSTRAINT prescription_patientid_fkey,
    DROP CONSTRAINT prescription_doctorid_fkey,
    DROP COLUMN patientid,
    DROP COLUMN doctorid;
ALTER TABLE prescription RENAME COLUMN patient_ref TO patientid;
ALTER TABLE prescription RENAME COLUMN doctor_ref TO doctorid;
ALTER TABLE prescription
    ALTER COLUMN patientid SET NOT NULL,
    ALTER COLUMN doctorid SET NOT NULL,
    ADD CONSTRAINT fk_prescription_patient FOREIGN KEY (patientid) REFERENCES patient(patientid),
    ADD CONSTRAINT fk_prescription_doctor FOREIGN KEY (doctorid) REFERENCES doctor(doctorid);

DROP TABLE pharmacy.patient, pharmacy.doctor;
DROP SCHEMA pharmacy;

CREATE INDEX idx_prescription_patient ON prescription(patientid);
CREATE INDEX idx_prescription_doctor ON prescription(doctorid);

-- Add the cross-department teaching model.
CREATE TABLE activeingredient (
    ingredientid integer GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    ingredientname varchar(80) UNIQUE NOT NULL,
    rxcui varchar(20),
    atccode varchar(10),
    atcclassname varchar(150),
    datasource varchar(60) NOT NULL,
    retrievedon date NOT NULL
);
CREATE TABLE monitoringrule (
    ingredientid integer REFERENCES activeingredient(ingredientid),
    testtypeid integer REFERENCES testtype(testtypeid),
    maxdaysafterprescription integer NOT NULL CHECK (maxdaysafterprescription > 0),
    rationale varchar(250) NOT NULL,
    evidenceurl varchar(300),
    PRIMARY KEY (ingredientid, testtypeid)
);

ALTER TABLE medication ADD COLUMN ingredientid integer REFERENCES activeingredient(ingredientid);
ALTER TABLE testtype ADD COLUMN loinccode varchar(10);
ALTER TABLE testorder ADD COLUMN prescriptioncode integer REFERENCES prescription(prescriptioncode);
CREATE INDEX idx_testorder_prescription ON testorder(prescriptioncode) WHERE prescriptioncode IS NOT NULL;

INSERT INTO integration_audit.run_log VALUES
    ('01_source', 'Laboratory and pharmacy backups restored before integration'),
    ('02_merge', 'Moved pharmacy tables, merged shared records and re-keyed prescriptions');
COMMIT;
