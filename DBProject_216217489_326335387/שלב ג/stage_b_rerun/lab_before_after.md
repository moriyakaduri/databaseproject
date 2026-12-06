# הרצה חוזרת של שאילתות המעבדה

אותו קובץ SQL הורץ מול גיבוי שלב ב׳ ומול הבסיס המשולב. הנתונים שנוספו משפיעים על עומסים, הזמנות פתוחות ותוצאות חריגות. משכי הריצה הם מדידה יחידה בכל בסיס.

| שאילתה | שורות לפני | שורות אחרי | זמן לפני | זמן אחרי |
| --- | --- | --- | --- | --- |
| Q1A | 600 | 2207 | 54.034 ms | 45.923 ms |
| Q1B | 600 | 2207 | 5390.733 ms (00:05.391) | 22115.873 ms (00:22.116) |
| Q2A | 327 | 533 | 167.440 ms | 67.653 ms |
| Q2B | 327 | 533 | 12351.983 ms (00:12.352) | 18412.627 ms (00:18.413) |
| Q3A | 3000 | 3480 | 95.643 ms | 55.652 ms |
| Q3B | 3000 | 3480 | 49.213 ms | 65.193 ms |
| Q4A | 20 | 20 | 35.122 ms | 42.151 ms |
| Q4B | 20 | 20 | 31.601 ms | 39.458 ms |
| Q5 | 588 | 1040 | 11.618 ms | 17.787 ms |
| Q6 | 400 | 400 | 30.112 ms | 34.424 ms |
| Q7 | 1000 | 1083 | 14.390 ms | 19.116 ms |
| Q8 | 234 | 345 | 8.330 ms | 15.627 ms |

## Q1A

לפני

| doctorid | firstname | lastname | order_year | order_month | test_count | completed_count |
| --- | --- | --- | --- | --- | --- | --- |
| 2 | Roni | Harel | 2026 | 1 | 48 | 48 |
| 4 | Eitan | Shani | 2026 | 1 | 54 | 54 |
| 5 | Michal | Shamir | 2026 | 1 | 48 | 40 |
| 7 | Hila | Or | 2026 | 1 | 54 | 54 |
| 10 | Yuval | Peled | 2026 | 1 | 54 | 45 |

אחרי

| doctorid | firstname | lastname | order_year | order_month | test_count | completed_count |
| --- | --- | --- | --- | --- | --- | --- |
| 2 | Roni | Harel | 2026 | 1 | 48 | 48 |
| 4 | Eitan | Shani | 2026 | 1 | 54 | 54 |
| 5 | Michal | Shamir | 2026 | 1 | 48 | 40 |
| 7 | Hila | Or | 2026 | 1 | 54 | 54 |
| 10 | Yuval | Peled | 2026 | 1 | 54 | 45 |

## Q1B

לפני

| doctorid | firstname | lastname | order_year | order_month | test_count | completed_count |
| --- | --- | --- | --- | --- | --- | --- |
| 2 | Roni | Harel | 2026 | 1 | 48 | 48 |
| 4 | Eitan | Shani | 2026 | 1 | 54 | 54 |
| 5 | Michal | Shamir | 2026 | 1 | 48 | 40 |
| 7 | Hila | Or | 2026 | 1 | 54 | 54 |
| 10 | Yuval | Peled | 2026 | 1 | 54 | 45 |

אחרי

| doctorid | firstname | lastname | order_year | order_month | test_count | completed_count |
| --- | --- | --- | --- | --- | --- | --- |
| 2 | Roni | Harel | 2026 | 1 | 48 | 48 |
| 4 | Eitan | Shani | 2026 | 1 | 54 | 54 |
| 5 | Michal | Shamir | 2026 | 1 | 48 | 40 |
| 7 | Hila | Or | 2026 | 1 | 54 | 54 |
| 10 | Yuval | Peled | 2026 | 1 | 54 | 45 |

## Q2A

לפני

| patientid | firstname | lastname | open_alerts | high_alerts |
| --- | --- | --- | --- | --- |
| 213 | Daniel | Erez | 7 | 4 |
| 63 | Daniel | Erez | 6 | 4 |
| 138 | Shira | Barak | 6 | 4 |
| 513 | Daniel | Erez | 6 | 4 |
| 663 | Daniel | Erez | 6 | 4 |

אחרי

| patientid | firstname | lastname | open_alerts | high_alerts |
| --- | --- | --- | --- | --- |
| 213 | Daniel | Erez | 7 | 4 |
| 63 | Daniel | Erez | 6 | 4 |
| 138 | Shira | Barak | 6 | 4 |
| 513 | Daniel | Erez | 6 | 4 |
| 663 | Daniel | Erez | 6 | 4 |

## Q2B

לפני

| patientid | firstname | lastname | open_alerts | high_alerts |
| --- | --- | --- | --- | --- |
| 213 | Daniel | Erez | 7 | 4 |
| 63 | Daniel | Erez | 6 | 4 |
| 138 | Shira | Barak | 6 | 4 |
| 513 | Daniel | Erez | 6 | 4 |
| 663 | Daniel | Erez | 6 | 4 |

אחרי

| patientid | firstname | lastname | open_alerts | high_alerts |
| --- | --- | --- | --- | --- |
| 213 | Daniel | Erez | 7 | 4 |
| 63 | Daniel | Erez | 6 | 4 |
| 138 | Shira | Barak | 6 | 4 |
| 513 | Daniel | Erez | 6 | 4 |
| 663 | Daniel | Erez | 6 | 4 |

## Q3A

לפני

| patientid | firstname | lastname | testname | resultid | resultedat | numericvalue | textvalue | isabnormal |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Noam | Mizrahi | Synthetic assay variant 133 | 22682 | 2026-02-24 10:37:00 | 85.200 |  | f |
| 2 | Maya | Alon | Triglycerides | 5929 | 2026-04-17 12:12:00 | 212.000 |  | f |
| 3 | Daniel | Erez | Synthetic assay variant 439 | 15247 | 2026-06-10 10:53:00 | 35.800 |  | f |
| 4 | Lia | Levi | Synthetic assay variant 312 | 15529 | 2026-08-02 09:36:00 | 71.100 |  | f |
| 5 | Amit | Shalev | Synthetic assay variant 185 | 15812 | 2026-09-24 10:49:00 | 26.400 |  | f |

אחרי

| patientid | firstname | lastname | testname | resultid | resultedat | numericvalue | textvalue | isabnormal |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Noam | Mizrahi | Synthetic assay variant 133 | 22682 | 2026-02-24 10:37:00 | 85.200 |  | f |
| 2 | Maya | Alon | Triglycerides | 5929 | 2026-04-17 12:12:00 | 212.000 |  | f |
| 3 | Daniel | Erez | Synthetic assay variant 439 | 15247 | 2026-06-10 10:53:00 | 35.800 |  | f |
| 4 | Lia | Levi | Synthetic assay variant 312 | 15529 | 2026-08-02 09:36:00 | 71.100 |  | f |
| 5 | Amit | Shalev | Synthetic assay variant 185 | 15812 | 2026-09-24 10:49:00 | 26.400 |  | f |

## Q3B

לפני

| patientid | firstname | lastname | testname | resultid | resultedat | numericvalue | textvalue | isabnormal |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Noam | Mizrahi | Synthetic assay variant 133 | 22682 | 2026-02-24 10:37:00 | 85.200 |  | f |
| 2 | Maya | Alon | Triglycerides | 5929 | 2026-04-17 12:12:00 | 212.000 |  | f |
| 3 | Daniel | Erez | Synthetic assay variant 439 | 15247 | 2026-06-10 10:53:00 | 35.800 |  | f |
| 4 | Lia | Levi | Synthetic assay variant 312 | 15529 | 2026-08-02 09:36:00 | 71.100 |  | f |
| 5 | Amit | Shalev | Synthetic assay variant 185 | 15812 | 2026-09-24 10:49:00 | 26.400 |  | f |

אחרי

| patientid | firstname | lastname | testname | resultid | resultedat | numericvalue | textvalue | isabnormal |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Noam | Mizrahi | Synthetic assay variant 133 | 22682 | 2026-02-24 10:37:00 | 85.200 |  | f |
| 2 | Maya | Alon | Triglycerides | 5929 | 2026-04-17 12:12:00 | 212.000 |  | f |
| 3 | Daniel | Erez | Synthetic assay variant 439 | 15247 | 2026-06-10 10:53:00 | 35.800 |  | f |
| 4 | Lia | Levi | Synthetic assay variant 312 | 15529 | 2026-08-02 09:36:00 | 71.100 |  | f |
| 5 | Amit | Shalev | Synthetic assay variant 185 | 15812 | 2026-09-24 10:49:00 | 26.400 |  | f |

## Q4A

לפני

| testtypeid | testname | category | test_count | patient_count |
| --- | --- | --- | --- | --- |
| 1 | Glucose | Chemistry | 500 | 300 |
| 2 | Hemoglobin | Hematology | 500 | 300 |
| 3 | White Blood Cells | Hematology | 500 | 300 |
| 4 | Platelets | Hematology | 500 | 300 |
| 5 | Creatinine | Chemistry | 500 | 300 |

אחרי

| testtypeid | testname | category | test_count | patient_count |
| --- | --- | --- | --- | --- |
| 9 | Alanine Transaminase | Liver | 1084 | 634 |
| 3 | White Blood Cells | Hematology | 1022 | 629 |
| 1 | Glucose | Chemistry | 978 | 611 |
| 18 | Hemoglobin A1c | Chemistry | 929 | 594 |
| 11 | C-Reactive Protein | Inflammation | 878 | 562 |

## Q4B

לפני

| testtypeid | testname | category | test_count | patient_count |
| --- | --- | --- | --- | --- |
| 1 | Glucose | Chemistry | 500 | 300 |
| 2 | Hemoglobin | Hematology | 500 | 300 |
| 3 | White Blood Cells | Hematology | 500 | 300 |
| 4 | Platelets | Hematology | 500 | 300 |
| 5 | Creatinine | Chemistry | 500 | 300 |

אחרי

| testtypeid | testname | category | test_count | patient_count |
| --- | --- | --- | --- | --- |
| 9 | Alanine Transaminase | Liver | 1084 | 634 |
| 3 | White Blood Cells | Hematology | 1022 | 629 |
| 1 | Glucose | Chemistry | 978 | 611 |
| 18 | Hemoglobin A1c | Chemistry | 929 | 594 |
| 11 | C-Reactive Protein | Inflammation | 878 | 562 |

## Q5

לפני

| order_year | order_month | order_day | priority | order_count | patient_count | doctor_count |
| --- | --- | --- | --- | --- | --- | --- |
| 2026 | 1 | 1 | Routine | 14 | 9 | 2 |
| 2026 | 1 | 1 | Urgent | 3 | 3 | 2 |
| 2026 | 1 | 2 | Routine | 14 | 9 | 2 |
| 2026 | 1 | 2 | Urgent | 3 | 3 | 2 |
| 2026 | 1 | 3 | Routine | 15 | 10 | 2 |

אחרי

| order_year | order_month | order_day | priority | order_count | patient_count | doctor_count |
| --- | --- | --- | --- | --- | --- | --- |
| 2026 | 1 | 1 | Routine | 14 | 9 | 2 |
| 2026 | 1 | 1 | Urgent | 3 | 3 | 2 |
| 2026 | 1 | 2 | Routine | 14 | 9 | 2 |
| 2026 | 1 | 2 | Urgent | 3 | 3 | 2 |
| 2026 | 1 | 3 | Routine | 15 | 10 | 2 |

## Q6

לפני

| technicianid | firstname | lastname | certificationexpireson | expiry_year | expiry_month | days_until_expiry | assigned_tests | patients |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Gal | Segal | 2027-01-02 | 2027 | 1 | 51 | 125 | 75 |
| 2 | Ruth | Dagan | 2027-01-03 | 2027 | 1 | 52 | 125 | 75 |
| 3 | Niv | Levin | 2027-01-04 | 2027 | 1 | 53 | 125 | 75 |
| 4 | Lital | Oren | 2027-01-05 | 2027 | 1 | 54 | 125 | 75 |
| 5 | Sivan | Raviv | 2027-01-06 | 2027 | 1 | 55 | 125 | 75 |

אחרי

| technicianid | firstname | lastname | certificationexpireson | expiry_year | expiry_month | days_until_expiry | assigned_tests | patients |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Gal | Segal | 2027-01-02 | 2027 | 1 | 51 | 125 | 75 |
| 2 | Ruth | Dagan | 2027-01-03 | 2027 | 1 | 52 | 125 | 75 |
| 3 | Niv | Levin | 2027-01-04 | 2027 | 1 | 53 | 125 | 75 |
| 4 | Lital | Oren | 2027-01-05 | 2027 | 1 | 54 | 125 | 75 |
| 5 | Sivan | Raviv | 2027-01-06 | 2027 | 1 | 55 | 125 | 75 |

## Q7

לפני

| orderid | firstname | lastname | doctor_firstname | doctor_lastname | priority | orderedat | pending_tests |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Uri | Cohen | Adi | Katz | Routine | 2026-01-01 07:10:00 | 5 |
| 301 | Uri | Cohen | Adi | Katz | Urgent | 2026-01-01 07:10:00 | 5 |
| 601 | Uri | Cohen | Adi | Katz | Routine | 2026-01-01 07:10:00 | 5 |
| 901 | Uri | Cohen | Adi | Katz | Routine | 2026-01-01 07:10:00 | 5 |
| 1201 | Uri | Cohen | Adi | Katz | Routine | 2026-01-01 07:10:00 | 5 |

אחרי

| orderid | firstname | lastname | doctor_firstname | doctor_lastname | priority | orderedat | pending_tests |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Uri | Cohen | Adi | Katz | Routine | 2026-01-01 07:10:00 | 5 |
| 301 | Uri | Cohen | Adi | Katz | Urgent | 2026-01-01 07:10:00 | 5 |
| 601 | Uri | Cohen | Adi | Katz | Routine | 2026-01-01 07:10:00 | 5 |
| 901 | Uri | Cohen | Adi | Katz | Routine | 2026-01-01 07:10:00 | 5 |
| 1201 | Uri | Cohen | Adi | Katz | Routine | 2026-01-01 07:10:00 | 5 |

## Q8

לפני

| doctorid | firstname | lastname | category | abnormal_results | patients | latest_abnormal |
| --- | --- | --- | --- | --- | --- | --- |
| 12 | Roni | Harel | Chemistry | 24 | 8 | 2026-09-23 10:18:00 |
| 56 | Tomer | Golan | Chemistry | 23 | 9 | 2026-06-03 09:16:00 |
| 116 | Tomer | Golan | Chemistry | 23 | 9 | 2026-09-30 13:54:00 |
| 41 | Dana | Koren | Hematology | 21 | 7 | 2026-05-18 13:24:00 |
| 72 | Roni | Harel | Chemistry | 20 | 9 | 2026-09-23 10:18:00 |

אחרי

| doctorid | firstname | lastname | category | abnormal_results | patients | latest_abnormal |
| --- | --- | --- | --- | --- | --- | --- |
| 12 | Roni | Harel | Chemistry | 24 | 8 | 2026-09-23 10:18:00 |
| 56 | Tomer | Golan | Chemistry | 23 | 9 | 2026-06-03 09:16:00 |
| 116 | Tomer | Golan | Chemistry | 23 | 9 | 2026-09-30 13:54:00 |
| 41 | Dana | Koren | Hematology | 21 | 7 | 2026-05-18 13:24:00 |
| 72 | Roni | Harel | Chemistry | 20 | 9 | 2026-09-23 10:18:00 |

תוצאות DML (before)

```text
DELETE 1152
ROLLBACK
DELETE 918
ROLLBACK
DELETE 76
ROLLBACK
UPDATE 582
ROLLBACK
UPDATE 914
ROLLBACK
UPDATE 602
ROLLBACK
```

תוצאות DML (after)

```text
DELETE 1152
ROLLBACK
DELETE 918
ROLLBACK
DELETE 76
ROLLBACK
UPDATE 825
ROLLBACK
UPDATE 914
ROLLBACK
UPDATE 958
ROLLBACK
```
