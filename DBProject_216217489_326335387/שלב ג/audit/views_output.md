# פלט המדידות של שלושת המבטים

PostgreSQL 16.16, תאריך ייחוס של דוחות ההדגמה 1.12.2026.

## Lab view, 10 results

**10 שורות · 24.070 ms**

| resultid | labtestid | orderid | patientid | patient_idnumber | patient_name | doctorid | doctor_name | doctor_specialty | testcode | testname | category | priority | orderedat | completedat | resultedat | numericvalue | textvalue | unit | isabnormal | turnaround_hours | open_alerts |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 2 | 1 | 17 | 800000017 | Uri Cohen | 13 | Adi Katz | Endocrinology | TRIG | Triglycerides | Lipids | Routine | 2026-01-01 07:10:00 | 2026-01-02 10:40:00 | 2026-01-02 10:42:00 | 62.000 |  | mg/dL | f | 27.5 | 0 |
| 2 | 3 | 2 | 34 | 800000034 | Lia Levi | 26 | Tomer Golan | Pediatrics | HGB | Hemoglobin | Hematology | Routine | 2026-01-02 07:20:00 | 2026-01-03 11:50:00 | 2026-01-03 11:53:00 | 10.300 |  | g/dL | f | 28.6 | 0 |
| 3 | 4 | 2 | 34 | 800000034 | Lia Levi | 26 | Tomer Golan | Pediatrics | ALT | Alanine Transaminase | Liver | Routine | 2026-01-02 07:20:00 | 2026-01-03 12:50:00 | 2026-01-03 12:54:00 | 12.000 |  | U/L | f | 29.6 | 0 |
| 4 | 5 | 3 | 51 | 800000051 | Noam Mizrahi | 39 | Liron Levy | Nephrology | TSH | Thyroid Stimulating Hormone | Hormones | Routine | 2026-01-03 07:30:00 | 2026-01-04 09:00:00 | 2026-01-04 09:05:00 | 0.700 |  | mIU/L | f | 25.6 | 0 |
| 5 | 6 | 3 | 51 | 800000051 | Noam Mizrahi | 39 | Liron Levy | Nephrology | WBC | White Blood Cells | Hematology | Routine | 2026-01-03 07:30:00 | 2026-01-04 10:00:00 | 2026-01-04 10:06:00 | 3.600 |  | 10^3/uL | f | 26.6 | 0 |
| 6 | 7 | 4 | 68 | 800000068 | Shira Barak | 52 | Roni Harel | Emergency Medicine | AST | Aspartate Transaminase | Liver | Routine | 2026-01-04 07:40:00 | 2026-01-05 11:10:00 | 2026-01-05 11:17:00 | 17.000 |  | U/L | t | 27.6 | 1 |
| 7 | 8 | 4 | 68 | 800000068 | Shira Barak | 52 | Roni Harel | Emergency Medicine | VITD | Vitamin D | Vitamins | Routine | 2026-01-04 07:40:00 | 2026-01-05 12:10:00 | 2026-01-05 12:18:00 | 16.000 |  | ng/mL | f | 28.6 | 0 |
| 8 | 9 | 5 | 85 | 800000085 | Amit Shalev | 65 | Michal Shamir | Internal Medicine | PLT | Platelets | Hematology | Routine | 2026-01-05 07:50:00 | 2026-01-06 13:20:00 | 2026-01-06 13:29:00 | 109.000 |  | 10^3/uL | f | 29.7 | 0 |
| 9 | 12 | 6 | 102 | 800000102 | Maya Alon | 78 | Nir BenDavid | Hematology | CREA | Creatinine | Chemistry | Routine | 2026-01-06 08:00:00 | 2026-01-07 11:30:00 | 2026-01-07 11:42:00 | 1.700 |  | mg/dL | f | 27.7 | 0 |
| 10 | 13 | 7 | 119 | 800000119 | Neta Tal | 91 | Dana Koren | Cardiology | CHOL | Total Cholesterol | Lipids | Urgent | 2026-01-07 08:10:00 | 2026-01-08 12:40:00 | 2026-01-08 12:53:00 | 143.000 |  | mg/dL | t | 28.7 | 1 |

## 1.1 Monthly laboratory dashboard

**10 שורות · 46.417 ms**

| month | category | results | avg_hours | abnormal_pct |
| --- | --- | --- | --- | --- |
| 2026-12-01 | Chemistry | 9 | 2.50 | 44.44 |
| 2026-12-01 | Hematology | 1 | 2.50 | 0.00 |
| 2026-12-01 | Lipids | 2 | 2.50 | 50.00 |
| 2026-12-01 | Liver | 2 | 2.50 | 0.00 |
| 2026-11-01 | Chemistry | 141 | 2.50 | 19.15 |
| 2026-11-01 | Hematology | 81 | 2.50 | 23.46 |
| 2026-11-01 | Inflammation | 20 | 2.50 | 20.00 |
| 2026-11-01 | Lipids | 36 | 2.50 | 16.67 |
| 2026-11-01 | Liver | 76 | 2.50 | 21.05 |
| 2026-10-01 | Chemistry | 729 | 35.01 | 9.19 |

## 1.2 Doctors with the most abnormal results and open alerts in the last observed quarter

**5 שורות · 39.525 ms**

| doctor_name | doctor_specialty | leading_category | results |
| --- | --- | --- | --- |
| Hila Or | Endocrinology | Hematology | 12 |
| Dana Koren | Endocrinology | Hematology | 12 |
| Dana Koren | Internal Medicine | Hematology | 11 |
| Hila Or | Internal Medicine | Hematology | 10 |
| Tomer Golan | Family Medicine | Chemistry | 4 |

## Pharmacy view, 10 prescriptions

**10 שורות · 29.902 ms**

| prescriptioncode | dateissued | prescription_status | urgencystatus | quantityrequested | doseinstructions | patientid | patient_idnumber | patient_name | wardid | wardtype | floor | doctorid | doctor_name | specialty | medicationcode | medname | dosage | form | medication_type | quantityinstock | minimumthreshold | expirationdate | dispenseid | dispensedate | dispensestatus | quantitydispensed | days_to_dispense | date_anomaly |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 50001 | 2026-07-25 | Cancelled | Urgent | 22 | Inject 10 units subcutaneously before bedtime | 3417 | 858096611 | Nofar Klein | 5 | Pediatrics | 4 | 591 | David Dahan | Gynecology | 1035 | Amlodipine 36 | 1g | Injection | Regular | 296 | 48 | 2028-07-03 | 8360 | 2026-12-20 | Ready for Pickup | 10 | 148 | f |
| 50002 | 2026-07-27 | Cancelled | Urgent | 12 | Take 1 capsule every 8 hours | 3073 | 211814368 | Boaz Kadosh | 15 | Geriatrics | 8 | 506 | Shira Sela | Emergency Medicine | 1428 | Diazepam 79 | 20mg | Injection | Special | 427 | 42 | 2027-01-27 | 2092 | 2026-07-18 | Partially Dispensed | 13 | -9 | t |
| 50003 | 2026-11-24 | Active | Urgent | 10 | Take 1 tablet as needed for pain | 3076 | 224341690 | Gali Rubin | 4 | Surgery | 3 | 739 | Noa Dahan | Oncology | 1005 | Aspirin 6 | 100mg | Injection | Regular | 483 | 35 | 2027-11-17 |  |  |  |  |  |  |
| 50004 | 2026-05-25 | Completed | Emergency | 13 | Take 1 tablet twice a day with food | 3469 | 959417020 | Yossi Cohen | 4 | Surgery | 3 | 811 | Rachel Peretz | Radiology | 1188 | Simvastatin 189 | 20mg | Syrup | Regular | 371 | 48 | 2028-07-20 |  |  |  |  |  |  |
| 50005 | 2026-06-26 | Active | Routine | 18 | Inject 10 units subcutaneously before bedtime | 3303 | 642573794 | Kobi Hadad | 8 | Oncology | 5 | 609 | Yehonatan Dahan | Psychiatry | 1008 | Amlodipine 9 | 1g | Patch | Regular | 275 | 45 | 2027-10-15 |  |  |  |  |  |  |
| 50006 | 2026-01-24 | Pending | Routine | 11 | Take 1 capsule every 8 hours | 3042 | 173988629 | Nitzan Ohana | 1 | Emergency | 1 | 837 | Rachel Avraham | Psychiatry | 1083 | Aspirin 84 | 500mg | Syrup | Regular | 470 | 47 | 2027-09-18 | 15151 | 2026-03-28 | Completed | 6 | 63 | f |
| 50007 | 2026-10-17 | Cancelled | Routine | 26 | Take 1 capsule every 8 hours | 3013 | 119821096 | Yael Malka | 11 | Imaging and Radiology | -1 | 669 | Avi Katz | Internal Medicine | 1408 | Methadone 59 | 100mg | Syrup | Special | 252 | 48 | 2027-12-26 |  |  |  |  |  |  |
| 50008 | 2026-07-04 | Cancelled | Routine | 27 | Apply thin layer on affected area 3 times daily | 3388 | 794868506 | Roni Dahan | 8 | Oncology | 5 | 760 | Atara Azoulay | Neurology | 1483 | Ketamine 134 | 500mg | Patch | Special | 488 | 13 | 2028-07-24 | 12111 | 2026-05-18 | Pending Verification | 5 | -47 | t |
| 50009 | 2026-08-20 | Completed | Routine | 10 | Take 1 capsule every 8 hours | 3054 | 190098327 | Eli Segal | 9 | Orthopedics | 6 | 860 | Omer Azoulay | Orthopedics | 1492 | Morphine 143 | 10mg | Patch | Special | 226 | 44 | 2028-02-11 |  |  |  |  |  |  |
| 50010 | 2026-01-25 | Pending | Urgent | 4 | Apply thin layer on affected area 3 times daily | 3003 | 106236368 | Eyal Segal | 10 | Maternity | 6 | 677 | Tamar Shapiro | Neurology | 1275 | Epinephrine 76 | 1g | Capsule | Fridge | 54 | 31 | 2028-11-13 | 7693 | 2026-06-12 | Ready for Pickup | 19 | 138 | f |

## 2.1 Monthly dispensing by ward and drug type

**10 שורות · 146.909 ms**

| month | wardtype | medication_type | prescriptions | completed_pct | avg_days |
| --- | --- | --- | --- | --- | --- |
| 2026-12-01 | Cardiology | Fridge | 47 | 6.38 |  |
| 2026-12-01 | Cardiology | Regular | 53 | 11.32 |  |
| 2026-12-01 | Cardiology | Special | 36 | 19.44 |  |
| 2026-12-01 | Dialysis | Fridge | 20 | 10.00 |  |
| 2026-12-01 | Dialysis | Regular | 37 | 5.41 |  |
| 2026-12-01 | Dialysis | Special | 25 | 0.00 | 10.00 |
| 2026-12-01 | Emergency | Fridge | 29 | 10.34 |  |
| 2026-12-01 | Emergency | Regular | 49 | 14.29 | 15.50 |
| 2026-12-01 | Emergency | Special | 31 | 0.00 |  |
| 2026-12-01 | Gastroenterology | Fridge | 25 | 4.00 | 1.00 |

## 2.2 Active prescriptions exposed to expiring batch or low stock

**10 שורות · 15.869 ms**

| prescriptioncode | patient_name | wardtype | medname | expirationdate | quantityinstock | minimumthreshold |
| --- | --- | --- | --- | --- | --- | --- |
| 53189 | Shir Yaari | Plastic Surgery | Fentanyl 76 | 2027-01-01 | 313 | 46 |
| 54118 | Avraham Ashkenazi | ICU | Fentanyl 76 | 2027-01-01 | 313 | 46 |
| 57806 | Boaz Azoulay | Orthopedics | Fentanyl 76 | 2027-01-01 | 313 | 46 |
| 58767 | Adi Ben-David | Emergency | Fentanyl 76 | 2027-01-01 | 313 | 46 |
| 60119 | Avi Rosen | Neurology | Fentanyl 76 | 2027-01-01 | 313 | 46 |
| 62055 | Nitzan Vered | Dialysis | Fentanyl 76 | 2027-01-01 | 313 | 46 |
| 62399 | Sarah Peleg | Rehabilitation | Fentanyl 76 | 2027-01-01 | 313 | 46 |
| 63394 | Yonatan Vered | Gastroenterology | Fentanyl 76 | 2027-01-01 | 313 | 46 |
| 64463 | Yarden Tal | Internal Medicine A | Fentanyl 76 | 2027-01-01 | 313 | 46 |
| 66826 | Chen Harari | Imaging and Radiology | Fentanyl 76 | 2027-01-01 | 313 | 46 |

## Monitoring view, 10 obligations

**10 שורות · 15.169 ms**

| prescriptioncode | patientid | patient_name | wardtype | ingredientname | prescription_status | dateissued | testcode | due_date | resultid | resultedat | days_to_result | isabnormal | monitoring_status |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 50003 | 3076 | Gali Rubin | Surgery | aspirin | Active | 2026-11-24 | HGB | 2026-12-24 |  |  |  |  | Pending |
| 50003 | 3076 | Gali Rubin | Surgery | aspirin | Active | 2026-11-24 | PLT | 2026-12-24 |  |  |  |  | Pending |
| 50004 | 3469 | Yossi Cohen | Surgery | simvastatin | Completed | 2026-05-25 | ALT | 2026-06-24 | 24001 | 2026-06-19 10:30:00 | 25 | f | Completed |
| 50004 | 3469 | Yossi Cohen | Surgery | simvastatin | Completed | 2026-05-25 | AST | 2026-06-24 | 24002 | 2026-06-19 10:30:00 | 25 | f | Completed |
| 50004 | 3469 | Yossi Cohen | Surgery | simvastatin | Completed | 2026-05-25 | CHOL | 2026-08-23 | 24003 | 2026-06-19 10:30:00 | 25 | t | Completed |
| 50004 | 3469 | Yossi Cohen | Surgery | simvastatin | Completed | 2026-05-25 | LDL | 2026-08-23 | 24004 | 2026-06-19 10:30:00 | 25 | f | Completed |
| 50011 | 3387 | Avraham Gross | Cardiology | metamizole | Active | 2026-05-19 | WBC | 2026-06-02 | 24005 | 2026-05-23 10:30:00 | 4 | f | Completed |
| 50012 | 3345 | Ron Eliyahu | Neurology | calcitonin | Active | 2026-05-11 | CA | 2026-06-10 | 24006 | 2026-05-14 10:30:00 | 3 | f | Completed |
| 50013 | 3430 | Nofar Mizrahi | Laboratories | adalimumab | Active | 2026-06-28 | ALT | 2026-08-27 | 24008 | 2026-08-01 10:30:00 | 34 | t | Completed |
| 50013 | 3430 | Nofar Mizrahi | Laboratories | adalimumab | Active | 2026-06-28 | CRP | 2026-08-27 | 24009 | 2026-08-01 10:30:00 | 34 | f | Completed |

## 3.1 Compliance for completed or overdue obligations

**10 שורות · 1328.216 ms (00:01.328)**

| wardtype | ingredientname | obligations | compliance_pct |
| --- | --- | --- | --- |
| Cardiology | simvastatin | 110 | 40.00 |
| Cardiology | adalimumab | 84 | 42.86 |
| Psychiatry | simvastatin | 84 | 38.10 |
| Geriatrics | simvastatin | 82 | 39.02 |
| Plastic Surgery | simvastatin | 78 | 46.15 |
| Emergency | simvastatin | 76 | 42.11 |
| Geriatrics | adalimumab | 75 | 24.00 |
| Pediatrics | adalimumab | 75 | 32.00 |
| Cardiology | insulin glargine | 74 | 52.70 |
| Geriatrics | epinephrine | 72 | 33.33 |

## 3.2 Simulated abnormal results in active prescriptions

**10 שורות · 1076.805 ms (00:01.077)**

| prescriptioncode | patient_name | ingredientname | testcode | resultedat | severity |
| --- | --- | --- | --- | --- | --- |
| 53922 | David Aharoni | ibuprofen | CREA | 2026-12-01 10:30:00 | Medium |
| 57818 | Inbal Katz | insulin glargine | K | 2026-12-01 10:30:00 | High |
| 69411 | Yarden Yitzhaki | insulin glargine | K | 2026-12-01 10:30:00 | Medium |
| 53439 | Or Levin | epinephrine | K | 2026-11-29 10:30:00 | High |
| 53635 | Adi Levin | calcitonin | CA | 2026-11-29 10:30:00 | Medium |
| 60709 | Alon Yaari | ibuprofen | HGB | 2026-11-29 10:30:00 | Medium |
| 64916 | Maayan Friedman | simvastatin | AST | 2026-11-29 10:30:00 | Medium |
| 50430 | Gilad Dahan | epinephrine | GLU | 2026-11-28 10:30:00 | Medium |
| 60721 | Amit Biton | ibuprofen | HGB | 2026-11-28 10:30:00 | High |
| 57632 | Avi Tal | metformin | HBA1C | 2026-11-27 10:30:00 | High |
