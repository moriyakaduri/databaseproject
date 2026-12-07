# שלב ג׳ — אינטגרציה ומבטים

[![Stage C integration](https://github.com/moriyakaduri/databaseproject/actions/workflows/stage-c-integration.yml/badge.svg?branch=main)](https://github.com/moriyakaduri/databaseproject/actions/workflows/stage-c-integration.yml)

**שלב ג = Stage C** · Hospital Laboratory Information System × Hospital Pharmacy Management System  
**מגישות:** נועה מנוסה (216217489), מוריה כדורי (326335387)  
**ביצוע ותיעוד שלב ג׳ מטעם נועה מנוסה.** האינטגרציה והאימות המקומי בוצעו במחשב של נועה. אימות השחזור במחשב השני בוצע במחשב של מוריה כדורי. [ראיות השחזור](audit/partner/README.md).  
**אגף בית המרקחת שהתקבל:** הודיה אריאל ועטרה שחל, DBProject_214803868_325247682  
**מועד הבדיקה:** 6.12.2026 · **תג הגשה מיועד:** `stage-c-final`, לאחר אישור המרצה.

## תוכן עניינים

1. [תהליך ההקמה והשחזור](#תהליך-ההקמה-והשחזור)
2. [הינדוס לאחור ותרשימים](#הינדוס-לאחור-ותרשימים)
3. [אינטגרציה והחלטות תכנון](#אינטגרציה-והחלטות-תכנון)
4. [שאילתות שלב ב׳](#שאילתות-שלב-ב)
5. [מבטים ושאילתות עסקיות](#מבטים-ושאילתות-עסקיות)
6. [בונוסים והמשך הפרויקט](#בונוסים-והמשך-הפרויקט)
7. [גיבוי וסטטוס הגשה](#גיבוי-וסטטוס-הגשה)

## תהליך ההקמה והשחזור

בחרנו בשיטה ג׳. שחזרנו את שני המקורות, בנינו DSD של האגף שקיבלנו, גזרנו ממנו ERD, תכננו את הסכמה המשולבת ומימשנו את השינויים על טבלאות הגיבויים. המבטים משרתים את מסכי המעבדה ואת מסכי בית המרקחת. המבט השלישי מדגים בדיקה הקשורה למרשם.

```mermaid
flowchart LR
  A["גיבוי המעבדה"] --> D["מיזוג על עותק"]
  B["גיבוי בית המרקחת"] --> S["DSD מקור"]
  S --> E["ERD בהינדוס לאחור"]
  A --> J["ERD ו-DSD משולבים"]
  E --> J --> D
  D --> V["מבטים ובדיקות"] --> F["backup3"]
```

[מקורות וטביעות SHA-256](source_pharmacy/SOURCE.md) · [ספירות לפני ואחרי](audit/counts.md) · [מדידות מקור](audit/source_measurements.log).

הגיבוי של בית המרקחת נוצר ב־pg_dump 18.6 בפורמט 1.16. המרנו אותו ל־SQL עם pg_restore 18.7, הסרנו את הגדרת `transaction_timeout` שאינה קיימת ב־16, וטענו ל־PostgreSQL 16.16. `pg_dump -n pharmacy` העביר את הסכמה ששוחזרה לסכמת ביניים בתוך הבסיס המשולב. מכונת הבדיקה הריצה את סקריפט ה־shell מול PostgreSQL נייד של Windows. חבילת Docker מיועדת להרצה עצמאית במחשב עם Docker Desktop. [יומן הבנייה](audit/pipeline_rebuild.log) · [סכמה עדכנית של בית המרקחת](source_pharmacy/createTables_pharmacy_current.sql).

```powershell
Copy-Item .env.example .env
# Fill POSTGRES_PASSWORD and PGADMIN_DEFAULT_PASSWORD in .env.
.\stage-c.ps1 rebuild
.\stage-c.ps1 verify
.\stage-c.ps1 replay
.\stage-c.ps1 restore-test
.\stage-c.ps1 up
```

PostgreSQL משתמש כברירת מחדל בפורט 55433 ו־pgAdmin בפורט 18081, שניהם ב־localhost. ההקמה מחדש מחליפה רק בסיסי נתונים ייעודיים בפרויקט Compose של שלב ג׳. [הוראות לשותפה](PARTNER_COMPUTER.md).

## הינדוס לאחור ותרשימים

[אלגוריתם וכללי הסיווג](reverse_engineering/ALGORITHM.md) · [אימות DSD מול הקטלוג](audit/dsd_vs_catalog.txt) · [דוח הלוך־חזור](reverse_engineering/roundtrip_report.md).

| תרשים | קובץ ERDPlus | ייצוא ERDPlus | תמונה מקומית | Mermaid |
|---|---|---|---|---|
| DSD של בית המרקחת | [מקור](diagrams/pharmacy-DSD.erdplus) | [PNG](diagrams/erdplus-export/pharmacy-DSD.png) | [PNG](diagrams/pharmacy-DSD.png) · [SVG](diagrams/pharmacy-DSD.svg) | [קוד](diagrams/pharmacy-DSD.mmd) |
| ERD של בית המרקחת | [מקור](diagrams/pharmacy-ERD.erdplus) | [PNG](diagrams/erdplus-export/pharmacy-ERD.png) | [PNG](diagrams/pharmacy-ERD.png) · [SVG](diagrams/pharmacy-ERD.svg) | [קוד](diagrams/pharmacy-ERD.mmd) |
| ERD משולב | [מקור](diagrams/integrated-ERD.erdplus) | [PNG](diagrams/erdplus-export/integrated-ERD.png) | [PNG](diagrams/integrated-ERD.png) · [SVG](diagrams/integrated-ERD.svg) | [קוד](diagrams/integrated-ERD.mmd) |
| DSD משולב | [מקור](diagrams/integrated-DSD.erdplus) | [PNG](diagrams/erdplus-export/integrated-DSD.png) | [PNG](diagrams/integrated-DSD.png) · [SVG](diagrams/integrated-DSD.svg) | [קוד](diagrams/integrated-DSD.mmd) |

**ERD של בית המרקחת (ייצוא ERDPlus)**

![ERD של בית המרקחת בייצוא ERDPlus](diagrams/erdplus-export/pharmacy-ERD.png)

**ERD משולב (ייצוא ERDPlus)**

![ERD משולב בייצוא ERDPlus](diagrams/erdplus-export/integrated-ERD.png)

תרשימי המקור נבנו מקטלוג PostgreSQL. ארבעת קובצי המקור יובאו ל־ERDPlus ויוצאו ל־PNG בתיקייה [erdplus-export](diagrams/erdplus-export). בייבוא הוזזו כמה מעוינים כדי לבטל חפיפות בתצוגה (Requested by, Monitors, Prescribed to, Fulfilled by, monitoringrule ושלושת המאפיינים שלו, ובבית המרקחת Fulfilled by ו־drawn_from), בלי שינוי בישויות, במאפיינים או בקשרים. אישור המרצה ממתין. בית המרקחת כולל 11 טבלאות, 55 עמודות ו־11 מפתחות זרים. ההיררכיה של MEDICATION מלאה וזרה על פי הגיבוי, והקשר DRAWN_FROM הוא M:N. הפניות נשענות על אילוצי הסכמה. לדוגמה, headnumid נשאר מאפיין כי אין FK ואין התאמות בנתוני הרופאים.

## אינטגרציה והחלטות תכנון

1. **העברת טבלאות.** העברנו תשע טבלאות ייחודיות לבית המרקחת ב־`ALTER TABLE … SET SCHEMA`, כולל האינדקסים שלהן.
2. **מיזוג מטופלים.** שמרנו על patientid התחליפי והרחבנו את הטבלה עם כתובת ושיוך למחלקה. מיפינו Male ל־M ו־Female ל־F. נמצאו 0 התאמות בתעודות הזהות בין המקורות.
3. **מיזוג רופאים.** שמרנו את doctorid של המעבדה והוספנו nationalid. נמצאו שני מספרי רישיון כפולים אצל בית המרקחת. מספרי הרישיון המקוריים נשמרים בגיבוי וביומן, והרשומה השנייה בכל זוג קיבלה סיומת ‎-D2. לאימייל נמצאו 142 ערכים חוזרים ובהם 210 מופעים מעבר למופע הראשון.
4. **מיפוי מרשמים.** מילאנו שני מפתחות זמניים, בדקנו ששני שדות המיפוי מלאים והוספנו FK לטבלאות המשותפות. כל 20,000 המרשמים עברו את המיפוי.
5. **שכבת ניטור.** תרופה מקבלת חומר פעיל, חומר פעיל מקושר לסוגי בדיקה דרך monitoringrule, והזמנת בדיקה יכולה להפנות למרשם. הזמנות, תוצאות והתראות של שכבה זו נוצרו בדטרמיניזם עם תאריך ייחוס 1.12.2026. ההתראות והחלונות הם תרחישי הוראה. פריטי הייחוס של RxNorm ושל LOINC אומתו בנפרד.
6. **איכות נתונים.** 4,998 מתוך 9,895 מרשמים המקושרים לניפוק מתוארכים אחרי תאריך הניפוק. 1,675 מרשמים נוצרו אחרי תאריך הייחוס. מבט בית המרקחת מסמן חריגות תאריך, ומדדי הניפוק מוציאים אותן מממוצע משך הניפוק.

[החלטות וחלופות מלאות](audit/INTEGRATION_DECISIONS.md) · [Integrate.sql](Integrate.sql) · [IntegrationData.sql](IntegrationData.sql) · [טבלת ספירות מלאה](audit/counts.md).

```mermaid
erDiagram
    WARD o|--o{ PATIENT : houses
    PATIENT ||--o{ PRESCRIPTION : receives
    DOCTOR ||--o{ PRESCRIPTION : issues
    MEDICATION ||--o{ PRESCRIPTION : ordered
    DISPENSING o|--o{ PRESCRIPTION : fulfills
    PRESCRIPTION o|--o{ TESTORDER : motivates
    PATIENT ||--o{ TESTORDER : receives
    ACTIVEINGREDIENT ||--o{ MEDICATION : relates
    ACTIVEINGREDIENT ||--o{ MONITORINGRULE : defines
    TESTTYPE ||--o{ MONITORINGRULE : specifies
    TESTORDER ||--o{ LABTEST : includes
    LABTEST ||--o| TESTRESULT : produces
    TESTRESULT ||--o{ LABALERT : triggers
```

## שאילתות שלב ב׳

השאילתות המקוריות של המעבדה הורצו על הגיבוי המשוחזר ועל הבסיס המשולב ללא עריכה. הדוחות מציגים ספירות, זמנים ודוגמאות. בקובץ בית המרקחת הותאמו 19 שימושים ב־`p.ID`. עמודות תצוגה מציגות את תעודת הזהות המקורית, וחיבורים וצבירות משתמשים במפתח התחליפי. פעולות השינוי עטופות בטרנזקציה עם `ROLLBACK`. שאילתת S9 תלויה ביום ההרצה.

[מעבדה לפני ואחרי](stage_b_rerun/lab_before_after.md) · [השוואת קוד בית המרקחת](stage_b_rerun/pharmacy_queries.diff) · [תוצאות בית המרקחת](stage_b_rerun/pharmacy_output.md) · [עטיפת הרצה](stage_b_rerun/run_pharmacy_queries_safely.sql).

## מבטים ושאילתות עסקיות

| מבט | צורך עסקי ומסך | שאילתות |
|---|---|---|
| `v_lab_results_overview` | תוצאות והתראות. שורה לכל תוצאה, זמן מענה, רופא וסטטוס התראות | **1.1** בדיקות לפי חודש וקטגוריה, זמן תגובה ושיעור חריגות. **1.2** חמשת הרופאים עם הכי הרבה תוצאות חריגות עם התראות פתוחות ברבעון הנצפה האחרון |
| `v_pharmacy_prescriptions` | ניהול מרשמים וניפוק. מחלקה, מטופל, זמינות מלאי וסימון חריגות | **2.1** מרשמים והשלמת ניפוק לפי חודש, מחלקה וסוג תרופה. **2.2** מרשמים פעילים בסיכון למלאי נמוך או לפקיעת אצווה בתוך 90 יום |
| `v_medication_monitoring_compliance` | מסך ניטור משותף. שורה לכל בדיקה נדרשת למרשם זכאי | **3.1** שיעור השלמה מתוך הדרישות שהושלמו או שמועדן חלף. **3.2** מרשמים פעילים עם תוצאת ניטור חריגה והתראה פתוחה |

[קוד המבטים](Views.sql) · [קוד השאילתות](ViewQueries.sql) · [10 רשומות מכל מבט, תוצאות וזמני מדידה](audit/views_output.md) · [צילומי pgAdmin של כל המבטים והשאילתות](screenshots/README.md).

## בונוסים והמשך הפרויקט

| בונוס | מצב וראיה |
|---|---|
| B1 שחזור בשני מחשבים | הבנייה, `Verify`, `restore-test` והשוואת טביעות האצבע עברו בשני המחשבים. כל 19 הטבלאות זהות. [ראיות מהמחשב של מוריה](audit/partner/README.md) · [הוראות](PARTNER_COMPUTER.md) |
| B2 מנוע הינדוס לאחור | נבנו מודלים משלוש סכמות. [כללים, בדיקות ומגבלות](reverse_engineering/roundtrip_report.md) |
| B3 מקורות ייחוס | 28 RxCUI, 20 קודי LOINC ותשובות מתועדות מ־openFDA. [מקורות](bonus/real_data/README.md) |
| B4 ניטור חוצה אגפים | נוצרו הזמנות ניטור, תוצאות והתראות. [דוגמה מהבסיס](bonus/monitoring/README.md) |
| B5 הרשאות מבטים | נדחתה קריאה ישירה לטבלת מרשמים, ונבדק CHECK OPTION. [פלט](bonus/security/demo.log) |
| B6 מבט ממומש | הושוו שלוש הרצות לכל חלופה. [מדידות](bonus/mview/README.md) |
| B7 מעבדת שאילתות | ממשק Streamlit והרצת דוח במצב לא מקוון נבדקו. [הוראות ומצב בדיקה](bonus/query_lab/README.md) |
| B8 FDW | מדידה על שני שרתי PostgreSQL מקומיים נפרדים. [הדגמה](bonus/fdw/README.md) |
| B9 CI | קובץ workflow להרצת בנייה ושחזור. הסטטוס נקבע לפי GitHub Actions. [קובץ](../../.github/workflows/stage-c-integration.yml) |
| B10 תרשימים ב־GitHub | גרסאות Mermaid וקובצי מקור מופיעים בדוח. [אימות DSD](audit/dsd_vs_catalog.txt) |

שלב ד׳ יכול להוסיף הליך לתזמון ניטור וטריגרים לפי דרישות הקורס. בשלב ה׳ ניתן לחבר את המבטים למסכי התוצאות, המרשמים והניטור. אינדקסים על FK של המרשם ועל הזמנות משויכות כבר מוגדרים.

## גיבוי וסטטוס הגשה

שני הפורמטים נוצרו ב־pg_dump 16.16 ושוחזרו לבסיסים ריקים. גיבוי ה־Custom שוחזר גם דרך pgAdmin 4 9.19 לבסיס ריק ייעודי. כל 31 הבדיקות וטביעות כל 19 הטבלאות תאמו גם בשחזור זה. [צילום תהליך השחזור](screenshots/pgadmin/restore.jpg) · [צילום הספירות](screenshots/pgadmin/counts.jpg). `Verify.sql` עבר וטביעת נתוני כל טבלה עסקית זהה בין המקור לשחזורים. [backup3.dump](backup3.dump) · [backup3.sql](backup3.sql) · [SHA-256](audit/backup3_sha256.txt) · [פלט שחזור custom](audit/restore_test.log) · [פלט שחזור SQL](audit/restore_plain_verify.log) · [השוואת טביעות](audit/restore_fingerprint_comparison.txt).

| דרישה | מצב |
|---|---|
| DSD ו־ERD בית מרקחת, ERD משולב ו־DSD משולב | ✅ קבצים, רינדור מקומי וייצוא ERDPlus, ⏳ אישור המרצה |
| אינטגרציה על טבלאות משוחזרות והרצת שאילתות שלב ב׳ | ✅ |
| שני מבטים עסקיים ושתי שאילתות לכל מבט | ✅ מוצגות גם שאילתות למבט הניטור |
| גיבוי ושחזור | ✅ CLI בשני פורמטים ושחזור pgAdmin, ✅ מחשב שותפה ([ראיות](audit/partner/README.md)) |
| תג הגשה `stage-c-final` | ⏳ לאחר אישור המרצה |

[צילומים והשלמות](SCREENSHOTS_TODO.md) · [בעיות פתוחות](audit/ISSUES.md) · [העברה לזוג המקבל](ForReceivingPair/README.md).
