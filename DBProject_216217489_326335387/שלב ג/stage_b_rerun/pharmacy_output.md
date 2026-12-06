# הרצת שאילתות בית המרקחת

בוצעה בתוך טרנזקציה. בסופה הורץ ROLLBACK.

## S1A

500 שורות · 48.558 ms

| id | firstname | lastname | wardtype | prescriptions_count |
| --- | --- | --- | --- | --- |
| 982469352 | Yossi | Dayan | Surgery | 25 |
| 947101351 | Maya | Hadad | Cardiology | 24 |
| 860951487 | Tamar | Natan | Orthopedics | 24 |
| 211140738 | Tali | Carmel | Cardiology | 23 |
| 189144237 | Sarah | Gross | Maternity | 23 |

## S1B

500 שורות · 23.194 ms

| id | firstname | lastname | wardtype | prescriptions_count |
| --- | --- | --- | --- | --- |
| 982469352 | Yossi | Dayan | Surgery | 25 |
| 947101351 | Maya | Hadad | Cardiology | 24 |
| 860951487 | Tamar | Natan | Orthopedics | 24 |
| 211140738 | Tali | Carmel | Cardiology | 23 |
| 189144237 | Sarah | Gross | Maternity | 23 |

## S2A

18 שורות · 9.107 ms

| medicationcode | medname | dosage | storagelocation | quantityinstock | expirationdate |
| --- | --- | --- | --- | --- | --- |
| 1480 | Ritalin 131 | 250mg | Secure Vault Room | 274 | 2027-01-29 |
| 1182 | Pantoprazole 183 | 500mg | Cabinet B1 | 132 | 2027-02-24 |
| 1455 | Lorazepam 106 | 10mg | Secure Vault Room | 206 | 2027-03-28 |
| 1184 | Omeprazole 185 | 250mg | Cabinet A2 | 495 | 2027-05-08 |
| 1273 | Infliximab 74 | 50mg | Cold Room Main | 412 | 2027-06-01 |

## S2B

18 שורות · 1.869 ms

| medicationcode | medname | dosage | storagelocation | quantityinstock | expirationdate |
| --- | --- | --- | --- | --- | --- |
| 1480 | Ritalin 131 | 250mg | Secure Vault Room | 274 | 2027-01-29 |
| 1182 | Pantoprazole 183 | 500mg | Cabinet B1 | 132 | 2027-02-24 |
| 1455 | Lorazepam 106 | 10mg | Secure Vault Room | 206 | 2027-03-28 |
| 1184 | Omeprazole 185 | 250mg | Cabinet A2 | 495 | 2027-05-08 |
| 1273 | Infliximab 74 | 50mg | Cold Room Main | 412 | 2027-06-01 |

## S3A

20 שורות · 8.853 ms

| wardid | wardtype | floor | capacity |
| --- | --- | --- | --- |
| 17 | Laboratories | -2 | 10 |
| 11 | Imaging and Radiology | -1 | 15 |
| 1 | Emergency | 1 | 50 |
| 12 | ICU | 1 | 20 |
| 16 | Dialysis | 2 | 15 |

## S3B

20 שורות · 6.177 ms

| wardid | wardtype | floor | capacity |
| --- | --- | --- | --- |
| 17 | Laboratories | -2 | 10 |
| 11 | Imaging and Radiology | -1 | 15 |
| 1 | Emergency | 1 | 50 |
| 12 | ICU | 1 | 20 |
| 16 | Dialysis | 2 | 15 |

## S4A

498 שורות · 21.799 ms

| id | firstname | lastname | phone |
| --- | --- | --- | --- |
| 472357024 | Amit | Aharoni | 053-4293166 |
| 695573692 | Atara | Aharoni | 058-2393075 |
| 334979126 | Avraham | Aharoni | 053-4509454 |
| 619030972 | Chen | Aharoni | 055-2716959 |
| 486418228 | David | Aharoni | 054-1882191 |

## S4B

498 שורות · 20.698 ms

| id | firstname | lastname | phone |
| --- | --- | --- | --- |
| 472357024 | Amit | Aharoni | 053-4293166 |
| 695573692 | Atara | Aharoni | 058-2393075 |
| 334979126 | Avraham | Aharoni | 053-4509454 |
| 619030972 | Chen | Aharoni | 055-2716959 |
| 486418228 | David | Aharoni | 054-1882191 |

## S5

146 שורות · 2.510 ms

| alert_type | medname | dosage | quantityinstock | expirationdate |
| --- | --- | --- | --- | --- |
| Expiring soon | Fentanyl 76 | 50mg | 313 | 2027-01-01 |
| Expiring soon | Ibuprofen 111 | 10mg | 455 | 2027-01-04 |
| Expiring soon | Simvastatin 138 | 50mg | 79 | 2027-01-04 |
| Expiring soon | Ritalin 109 | 500mg | 359 | 2027-01-05 |
| Expiring soon | Metformin 197 | 20mg | 391 | 2027-01-07 |

## S6

20 שורות · 8.611 ms

| wardid | wardtype | prescriptions_count | percent_of_all | ward_rank |
| --- | --- | --- | --- | --- |
| 15 | Geriatrics | 118 | 7.0 | 1 |
| 7 | Cardiology | 113 | 6.7 | 2 |
| 16 | Dialysis | 95 | 5.6 | 3 |
| 17 | Laboratories | 95 | 5.6 | 3 |
| 8 | Oncology | 93 | 5.5 | 5 |

## S7

20 שורות · 6.671 ms

| wardid | wardtype | floor | patients_count | emergency_prescriptions |
| --- | --- | --- | --- | --- |
| 7 | Cardiology | 5 | 34 | 23 |
| 13 | Psychiatry | 7 | 27 | 22 |
| 16 | Dialysis | 2 | 23 | 19 |
| 5 | Pediatrics | 4 | 30 | 18 |
| 15 | Geriatrics | 8 | 33 | 17 |

## S8

20 שורות · 34.028 ms

| wardid | wardtype | dispensings_count | pending_verification | ready_for_pickup | partially_dispensed | completed | cancelled | completion_percent |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 15 | Geriatrics | 59 | 14 | 10 | 9 | 16 | 10 | 27.1 |
| 7 | Cardiology | 56 | 8 | 11 | 12 | 11 | 14 | 19.6 |
| 20 | Gastroenterology | 48 | 12 | 7 | 7 | 9 | 13 | 18.8 |
| 9 | Orthopedics | 48 | 11 | 11 | 6 | 14 | 6 | 29.2 |
| 5 | Pediatrics | 45 | 8 | 8 | 11 | 8 | 10 | 17.8 |

## S9

500 שורות · 36.907 ms

| medicationcode | medname | dosage | quantityinstock | three_months_ago | two_months_ago | last_month | total_last_3_months | recommended_order |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1119 | Loratadine 120 | 250mg | 492 | 84 | 86 | 182 | 352 | 118 |
| 1106 | Simvastatin 107 | 500mg | 463 | 131 | 118 | 64 | 313 | 105 |
| 1315 | Ozempic 116 | 500mg | 210 | 141 | 43 | 123 | 307 | 103 |
| 1033 | Optalgin 34 | 1g | 392 | 72 | 52 | 167 | 291 | 97 |
| 1262 | Epinephrine 63 | 20mg | 222 | 129 | 82 | 77 | 288 | 96 |

## פעולות שינוי

```text
DELETE 30
DELETE 157
DELETE 2424
UPDATE 664
UPDATE 70
UPDATE 73
ROLLBACK
```
