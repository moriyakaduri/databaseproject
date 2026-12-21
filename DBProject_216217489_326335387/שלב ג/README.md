# שלב ג׳ — אינטגרציה ומבטים

[![Stage C integration](https://github.com/moriyakaduri/databaseproject/actions/workflows/stage-c-integration.yml/badge.svg?branch=main)](https://github.com/moriyakaduri/databaseproject/actions/workflows/stage-c-integration.yml)

**שלב ג׳ = Stage C.** התיקייה נקראת „שלב ג“, כמו התיקיות של שלבים א׳ וב׳.

| | |
|---|---|
| **מגישות** | נועה מנוסה (216217489), מוריה כדורי (326335387) |
| **המערכת שלנו** | Hospital Laboratory Information System — מחלקת בדיקות ומעבדה בבית חולים |
| **האגף שקיבלנו** | בית המרקחת של בית החולים, מאת הודיה אריאל ועטרה שחל (DBProject_214803868_325247682) |
| **שיטת האינטגרציה** | שיטה ג׳: הינדוס לאחור מהטבלאות, ERD משולב, ושינוי הטבלאות הקיימות בפקודות ALTER TABLE |
| **מסד הנתונים** | PostgreSQL 16.16, בתוך Docker, עם pgAdmin 4 |
| **מי ביצע מה** | ביצוע ותיעוד שלב ג׳ מטעם נועה מנוסה: האינטגרציה נבנתה ונבדקה במחשב שלה. השחזור והאימות חזרו במחשב של מוריה כדורי, וגם ייצוא התרשימים מ־ERDPlus בוצע אצלה ([ראיות השחזור](audit/partner/README.md)) |
| **מועדי בדיקה** | 6.12.2026 (בנייה ושחזור), 7.12.2026 (ייצוא ERDPlus) |
| **תג הגשה** | `stage-c-final` — ייווצר אחרי אישור המרצה על שני ה־ERD |

> הדוח כתוב כך שאפשר ללמוד ממנו להגנה: כל קובץ מוסבר, כל קטע קוד מופיע עם הערה על כל שורה, ובסוף יש פרק של שאלות קשות ותשובות. הקוד המוער כאן הוא עותק לקריאה. הקבצים שרצים בפועל הם קובצי ה־SQL שבתיקייה, ולא שונו.

---

## תוכן עניינים

1. [סיכום מנהלים](#1-סיכום-מנהלים)
2. [מפת הקבצים](#2-מפת-הקבצים)
3. [הקלט: שני האגפים](#3-הקלט-שני-האגפים)
4. [הינדוס לאחור: מטבלאות לתרשימים](#4-הינדוס-לאחור-מטבלאות-לתרשימים)
5. [החלטות האינטגרציה](#5-החלטות-האינטגרציה)
6. [Integrate.sql שורה אחר שורה](#6-integratesql-שורה-אחר-שורה)
7. [IntegrationData.sql שורה אחר שורה](#7-integrationdatasql-שורה-אחר-שורה)
8. [המבטים](#8-המבטים)
9. [השאילתות על המבטים](#9-השאילתות-על-המבטים)
10. [שאילתות שלב ב על הבסיס המשולב](#10-שאילתות-שלב-ב-על-הבסיס-המשולב)
11. [גיבוי, שחזור ואימות](#11-גיבוי-שחזור-ואימות)
12. [סביבת ההרצה: Docker וסקריפטים](#12-סביבת-ההרצה-docker-וסקריפטים)
13. [בונוסים](#13-בונוסים)
14. [שאלות קשות בהגנה](#14-שאלות-קשות-בהגנה)
15. [מצב ההגשה](#15-מצב-ההגשה)

---

## 1. סיכום מנהלים

קיבלנו גיבוי של אגף בית המרקחת, שחזרנו ממנו את התרשימים בהינדוס לאחור, תכננו ERD משולב, ומימשנו אותו על הטבלאות הקיימות בלי ליצור אותן מחדש. הבסיס המשולב כולל 19 טבלאות עסקיות, שלושה מבטים ראשיים ושש שאילתות עליהם. הכול נבנה מחדש בפקודה אחת ונותן תוצאה זהה בשני מחשבים.

**השלבים לפי הסדר:**

1. **קלט.** קיבלנו את `backup2` של בית המרקחת ואת סקריפט יצירת הטבלאות שלהם. שמרנו טביעת SHA-256 לכל קובץ כדי להוכיח שלא שינינו אותו.
2. **שחזור.** שחזרנו את גיבוי המעבדה שלנו מסוף שלב ב׳, וטענו את בית המרקחת לסכמת ביניים בשם `pharmacy` בתוך אותו בסיס.
3. **הינדוס לאחור.** מהטבלאות של בית המרקחת בנינו DSD, ומה־DSD גזרנו ERD. כתבנו אלגוריתם כללי לתהליך הזה.
4. **תכנון משולב.** תכננו ERD משולב ו־DSD משולב, ותיעדנו כל החלטה עם החלופות שנשקלו.
5. **מימוש.** `Integrate.sql` מעביר טבלאות, ממזג מטופלים ורופאים, ממפה מפתחות ומוסיף שכבת ניטור. הכול בפקודות ALTER, INSERT ו־UPDATE על הטבלאות הקיימות.
6. **נתונים.** `IntegrationData.sql` מאכלס את שכבת הניטור החדשה בנתונים דטרמיניסטיים.
7. **מבטים ושאילתות.** שלושה מבטים: אחד לכל אגף ואחד חוצה אגפים. לכל מבט שתי שאילתות.
8. **אימות.** שאילתות שלב ב׳ של שני האגפים רצו על הבסיס המשולב. `Verify.sql` בודק 31 תנאים, וטביעת אצבע של כל טבלה משווה בין מחשבים ובין גיבוי לשחזור.
9. **גיבוי.** `backup3` בשני פורמטים, ששוחזר בשורת פקודה וב־pgAdmin בשני המחשבים.

```mermaid
flowchart LR
  A["גיבוי המעבדה"] --> D["מיזוג על עותק"]
  B["גיבוי בית המרקחת"] --> S["DSD מקור"]
  S --> E["ERD בהינדוס לאחור"]
  A --> J["ERD ו-DSD משולבים"]
  E --> J --> D
  D --> V["מבטים ובדיקות"] --> F["backup3"]
```

**מספרים שכדאי לזכור:**

| מה | ערך |
|---|---|
| טבלאות עסקיות בבסיס המשולב | 19 (8 מהמעבדה + 11 מבית המרקחת − 2 שמוזגו + 2 חדשות) |
| מטופלים / רופאים / מרשמים | 3,500 / 1,000 / 20,000 |
| תוצאות מעבדה | 27,647 |
| בדיקות ב־Verify.sql | 31, כולן עוברות |
| חפיפה בתעודות זהות בין המטופלים של שני האגפים | 0 |
| מספרי רישיון כפולים אצל רופאי בית המרקחת | 2 |
| מרשמים שמופו למטופל ולרופא | 20,000 מתוך 20,000 |

---

## 2. מפת הקבצים

| קובץ או תיקייה | מה יש בו | דרישה של המרצה |
|---|---|---|
| [Integrate.sql](Integrate.sql) | כל פקודות השינוי והיצירה של האינטגרציה | "פקודות שינוי ויצירה של טבלאות בקובץ Integrate.sql" |
| [createTables_integrated.sql](createTables_integrated.sql) | הסכמה של הבסיס המשולב כ־CREATE TABLE לקריאה: 19 טבלאות, וכל עמודה שנוספה או שונתה באינטגרציה מסומנת. הופק מהקטלוג אחרי Integrate.sql, ולא שימש לבנייה | בקשת המרצה לראות את סקריפטי ה־CREATE TABLE |
| [IntegrationData.sql](IntegrationData.sql) | אכלוס שכבת הניטור החדשה | "לוודא שיש נתונים בכל אחת מהטבלאות" |
| [Views.sql](Views.sql) | המבטים, ובסופו 10 רשומות מכל מבט ושש השאילתות על המבטים. SQL רגיל, ולכן רץ גם ב־pgAdmin | "פקודות ליצירת המבטים והשאילתות על המבטים בשם Views.sql" |
| [ViewQueries.sql](ViewQueries.sql) | אותן שאילתות עם `\timing`, להרצה ב־psql שמודדת זמנים | "לכל מבט 2 שאילתות" |
| [Verify.sql](Verify.sql) | 31 בדיקות תקינות על הבסיס המשולב | אימות |
| [fingerprint.sql](fingerprint.sql) | טביעת אצבע לכל טבלה: מספר שורות ו־MD5 של התוכן | אימות בין מחשבים |
| [backup3.dump](backup3.dump), [backup3.sql](backup3.sql) | הגיבוי של הבסיס המשולב, בפורמט Custom ובפורמט SQL | "קובץ גיבוי מעודכן בשם backup3" |
| [diagrams/](diagrams/) | ארבעת התרשימים: קובצי ERDPlus, ייצוא PNG מ־ERDPlus, ורינדור מקומי. בנוסף [תרשים החיבורים בין האגפים](diagrams/integration-bridges.png) | "DSD ו־ERD של האגף החדש, ERD משותף, DSD לאחר אינטגרציה" |
| [reverse_engineering/](reverse_engineering/) | האלגוריתם, שאילתת הקטלוג, קוד Python ובדיקות | "אלגוריתם של הינדוס לאחור" |
| [source_pharmacy/](source_pharmacy/) | מה שקיבלנו מבית המרקחת, עם טביעות SHA-256, כולל [סקריפט ה־CREATE TABLE המקורי שלהן](source_pharmacy/createTables_pharmacy_original.sql) | הקלט |
| [stage_b_rerun/](stage_b_rerun/) | הרצת שאילתות שלב ב׳ של שני האגפים על הבסיס המשולב | "להריץ את השאילתות מהשלב הקודם" |
| [audit/](audit/) | יומנים, החלטות, ספירות, ראיות השחזור במחשב של מוריה ([audit/partner](audit/partner/README.md)) | תיעוד |
| [screenshots/](screenshots/README.md) | צילומי pgAdmin של המבטים, השאילתות והשחזור | צילומים לדוח |
| [docker/](docker/), [stage-c.ps1](stage-c.ps1), [scripts/](scripts/) | סביבת ההרצה והבנייה בפקודה אחת | בונוס B1 |
| [bonus/](bonus/) | שאר הבונוסים, ובהם [bonus/visual](bonus/visual/README.md): סרטון האינטגרציה, חוקר אינטראקטיבי ותרשימים | בונוסים |
| [ForReceivingPair/](ForReceivingPair/README.md) | הנחיות לזוג שמקבל את הגיבוי שלנו | שיתוף |
| [PARTNER_COMPUTER.md](PARTNER_COMPUTER.md) | הוראות השחזור במחשב השני | אימות |

---

## 3. הקלט: שני האגפים

**המעבדה (שלנו), 8 טבלאות:** `patient`, `doctor`, `labtechnician`, `testtype`, `testorder`, `labtest`, `testresult`, `labalert`. רופא מזמין בדיקות (`testorder`) למטופל. ההזמנה מתפרטת לבדיקות (`labtest`) מסוג מסוים (`testtype`), שעובד מעבדה מבצע. כל בדיקה מייצרת לכל היותר תוצאה אחת (`testresult`), ותוצאה חריגה יכולה להפעיל התראות (`labalert`).

**בית המרקחת (קיבלנו), 11 טבלאות:** `patient`, `doctor`, `ward`, `medication` ושלושה תתי־סוגים (`regularmed`, `fridgemed`, `specialmed`), `medwarehouse`, `drawn_from`, `prescription`, `dispensing`. רופא כותב מרשם (`prescription`) למטופל על תרופה. המרשם יכול להיות מנופק (`dispensing`), והניפוק נלקח מפריטי מלאי (`medwarehouse`) דרך הטבלה המקשרת `drawn_from`.

**חפיפה:** `patient` ו־`doctor` קיימים בשני האגפים, ולכן אוחדו לטבלה אחת כל אחד.

| טבלה | מעבדה במקור | בית מרקחת במקור | בסיס משולב |
|---|---:|---:|---:|
| patient | 3,000 | 500 | 3,500 |
| doctor | 500 | 500 | 1,000 |
| testtype | 500 | — | 500 |
| labtechnician | 500 | — | 500 |
| testorder | 5,000 | — | 6,857 |
| labtest | 30,000 | — | 34,177 |
| testresult | 24,000 | — | 27,647 |
| labalert | 3,157 | — | 3,882 |
| ward | — | 20 | 20 |
| medication | — | 500 | 500 |
| regularmed / fridgemed / specialmed | — | 200 / 150 / 150 | 200 / 150 / 150 |
| medwarehouse | — | 500 | 500 |
| drawn_from | — | 500 | 500 |
| prescription | — | 20,000 | 20,000 |
| dispensing | — | 20,000 | 20,000 |
| activeingredient (חדשה) | — | — | 28 |
| monitoringrule (חדשה) | — | — | 29 |

התוספת ב־`testorder` (1,857 הזמנות), `labtest` (4,177), `testresult` (3,647) ו־`labalert` (725) נוצרה בשכבת הניטור: הזמנות בדיקה שנולדו ממרשמים. [טבלת הספירות](audit/counts.md).

**איך טענו את בית המרקחת.** הגיבוי שלהם נוצר ב־pg_dump 18.6, בפורמט ארכיון 1.16, ו־pg_restore 16 לא יודע לקרוא אותו. לכן:

1. המרנו את הארכיון לקובץ SQL עם pg_restore 18.7 (שירות `converter` ב־Docker).
2. מחקנו את השורה `SET transaction_timeout = 0;`. ההגדרה הזו קיימת רק מגרסה 17, ובגרסה 16 היא נכשלת.
3. טענו את ה־SQL לבסיס זמני בשם `pharmacy_source` ב־PostgreSQL 16.16.
4. שינינו את שם הסכמה ל־`pharmacy`, ייצאנו רק אותה, וטענו אותה לתוך בסיס המעבדה. כך שני האגפים נמצאים באותו בסיס בשתי סכמות נפרדות.

[טביעות SHA-256 של כל קובץ שקיבלנו](source_pharmacy/SOURCE.md) · [הסכמה של בית המרקחת אחרי השחזור](source_pharmacy/createTables_pharmacy_current.sql).

---

## 4. הינדוס לאחור: מטבלאות לתרשימים

**המטרה:** לקבל ERD של בית המרקחת רק מהטבלאות שלהם, בלי להסתכל על ה־ERD שלהם. המרצה דרשה זאת במפורש.

**ההבדל בין DSD ל־ERD.** DSD הוא הסכמה הרלציונית: טבלאות, עמודות, מפתחות ראשיים וזרים. ERD הוא המודל הרעיוני: ישויות, מאפיינים, קשרים, עוצמות וירושה. בשלב א׳ הלכנו מ־ERD ל־DSD לפי כללי ההמרה. הינדוס לאחור הולך בכיוון ההפוך: מזהים בכל טבלה איזה כלל המרה יצר אותה, ומשחזרים את הרכיב שממנו היא נוצרה.

### 4.1 האלגוריתם

**קלט:** סקריפט `CREATE TABLE`, או קטלוג PostgreSQL אחרי שחזור הגיבוי. עבדנו מהקטלוג, כי הוא כולל גם אילוצים ואינדקסים שנוספו מאוחר יותר ב־ALTER TABLE בשלב ב׳ שלהם. **פלט:** ERD עם ישויות, מאפיינים, קשרים, עוצמות וירושה, ורשימת הנחות שדורשות בדיקה עסקית.

1. **חילוץ.** לכל טבלה: עמודות לפי הסדר, טיפוסים, NOT NULL, DEFAULT, CHECK, PK, UNIQUE ו־FK. במפתח מרובה עמודות שומרים את סדר העמודות בשני הצדדים. זה ה־DSD.
2. **סיווג כל טבלה** לפי המפתחות שלה, לפי הכללים R1–R5 בטבלה למטה.
3. **עוצמות והשתתפות.**
   - FK בלי UNIQUE נותן קשר N:1. FK עם UNIQUE נותן קשר 1:1.
   - FK שהוא NOT NULL פירושו השתתפות חובה של הצד שמכיל אותו.
   - בצד היעד בודקים בנתונים: עם `NOT EXISTS` סופרים כמה שורות יעד לא מוזכרות אף פעם. זו תצפית ולא אילוץ, ולכן מסמנים אותה כהנחה.
4. **מאפיינים.** עמודה רגילה הופכת למאפיין של הישות. FK לא הופך למאפיין, אלא לקשר. תת־ישות יורשת את מפתח האב ומקבלת רק את העמודות הייחודיות לה.
5. **שמות.** לכל קשר נותנים פועל לפי המשמעות העסקית (Issued by, Prescribed to, Drawn_from). כשאין משמעות ידועה, משתמשים בשם האילוץ.
6. **אימות הלוך־חזור.** ממירים את ה־ERD בחזרה לטבלאות לפי כללי ההמרה הרגילים, ובודקים שמתקבלת אותה סכמה. `check_diagrams.py` משווה שמות, טיפוסים, PK, FK ו־NULL לקטלוג.

| כלל | מה רואים בטבלה | מה משחזרים ב־ERD | הכלל ההפוך מהקורס |
|---|---|---|---|
| R1 | PK שאינו FK | ישות חזקה. כל FK אחר הוא קשר נפרד | ישות → טבלה |
| R2 | ה־PK כולו הוא FK ל־PK של טבלה אחרת | תת־סוג בירושה (ISA), או הרחבה 1:1 | ירושה → טבלה לכל תת־סוג עם PK=FK לאב |
| R3 | PK מורכב משני FK או יותר | קשר M:N או רב־משתתפים. שאר העמודות הן מאפייני הקשר | M:N → טבלה מקשרת |
| R4 | FK לבעלים + מפתח חלקי ב־PK | ישות חלשה וקשר מזהה | ישות חלשה → PK = מפתח הבעלים + מפתח חלקי |
| R5 | מפתח בעלים וערך אחד בלבד | מאפיין רב־ערכי | מאפיין רב־ערכי → טבלה נפרדת |

סיבוכיות החילוץ היא O(T + C + K): מספר הטבלאות, העמודות ואיברי המפתחות. [המסמך המלא](reverse_engineering/ALGORITHM.md) · [בדיקת הלוך־חזור](reverse_engineering/roundtrip_report.md).

### 4.2 שאילתת הקטלוג, שורה אחר שורה

[catalog.sql](reverse_engineering/catalog.sql) קורא את טבלאות המערכת של PostgreSQL ומחזיר JSON אחד עם כל העמודות והמפתחות של סכמה.

```sql
-- מחזירה אובייקט JSON אחד שמתאר סכמה שלמה
WITH relations AS (                                   -- שלב 1: כל הטבלאות בסכמה המבוקשת
    SELECT r.oid, r.relname FROM pg_class r          -- pg_class: קטלוג כל האובייקטים (טבלאות, אינדקסים...)
    JOIN pg_namespace n ON n.oid = r.relnamespace    -- מצרפים כדי לדעת לאיזו סכמה כל טבלה שייכת
    WHERE n.nspname = :'schema' AND r.relkind IN ('r','p')   -- רק הסכמה שהועברה כפרמטר, ורק טבלאות רגילות ('r') או מחולקות ('p')
), cols AS (                                          -- שלב 2: כל העמודות של הטבלאות האלה
    SELECT r.relname AS tablename, a.attname AS name,
           format_type(a.atttypid, a.atttypmod) AS type,  -- הטיפוס כטקסט, למשל character varying(50)
           a.attnotnull AS required,                  -- true אם העמודה NOT NULL
           nullif(a.attidentity, '') AS identity,     -- האם זו עמודת IDENTITY (מספור אוטומטי)
           pg_get_expr(d.adbin, d.adrelid) AS default,-- ערך ברירת המחדל כטקסט
           a.attnum AS position                       -- מיקום העמודה בטבלה
    FROM relations r JOIN pg_attribute a ON a.attrelid = r.oid   -- pg_attribute: עמודה לכל שורה
    LEFT JOIN pg_attrdef d ON d.adrelid = a.attrelid AND d.adnum = a.attnum  -- LEFT כי לרוב העמודות אין DEFAULT
    WHERE a.attnum > 0 AND NOT a.attisdropped         -- מדלגים על עמודות מערכת (מספר שלילי) ועל עמודות שנמחקו
), keys AS (                                          -- שלב 3: כל האילוצים (PK, FK, UNIQUE, CHECK)
    SELECT r.relname AS tablename, c.conname AS name,
           c.contype AS kind,                         -- p=PK, f=FK, u=UNIQUE, c=CHECK
           t.relname AS target,                       -- לטבלה שה־FK מפנה אליה
           c.convalidated AS validated,               -- האם האילוץ אומת על הנתונים הקיימים
           pg_get_constraintdef(c.oid) AS definition, -- הגדרת האילוץ כטקסט SQL
           ARRAY(SELECT a.attname FROM unnest(c.conkey) WITH ORDINALITY k(attnum, ordinality)   -- העמודות של האילוץ
                 JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = k.attnum
                 ORDER BY k.ordinality) AS columns,   -- בסדר המקורי, חשוב במפתח מרובה עמודות
           ARRAY(SELECT a.attname FROM unnest(c.confkey) WITH ORDINALITY k(attnum, ordinality)  -- העמודות בצד היעד של FK
                 JOIN pg_attribute a ON a.attrelid = c.confrelid AND a.attnum = k.attnum
                 ORDER BY k.ordinality) AS target_columns
    FROM relations r JOIN pg_constraint c ON c.conrelid = r.oid   -- pg_constraint: כל האילוצים
    LEFT JOIN pg_class t ON t.oid = c.confrelid       -- LEFT כי רק ל־FK יש טבלת יעד
)
SELECT jsonb_build_object(                            -- אורזים הכול ל־JSON אחד
    'columns', (SELECT jsonb_agg(to_jsonb(cols) ORDER BY tablename, position) FROM cols),
    'keys', (SELECT jsonb_agg(to_jsonb(keys) ORDER BY tablename, name) FROM keys),
    'schema', :'schema'
);
```

את ה־JSON קורא [reverse_engineer.py](reverse_engineering/reverse_engineer.py). הוא מפעיל את כללי R1–R5, מחשב עוצמות, ומייצר את קובצי ה־`.erdplus` ואת התרשימים. הכללים נבדקים ב־unittest: `python -m unittest discover -s reverse_engineering -v` ([פלט](audit/model_tests.log)).

### 4.3 ההפעלה על בית המרקחת

בית המרקחת כולל 11 טבלאות, 55 עמודות ו־11 מפתחות זרים.

| טבלה | כלל | רכיב ב־ERD | נימוק |
|---|---|---|---|
| ward | R1 | ישות מחלקה | PK `wardid` שאינו FK |
| patient | R1 | ישות מטופל | PK `id` (תעודת זהות). `wardid` הוא FK ולכן קשר Assigned to |
| doctor | R1 | ישות רופא | PK `doctorid` (תעודת זהות) |
| medwarehouse | R1 | ישות פריט מלאי | PK `inventoryid` |
| medication | R1 | ישות תרופה, האב בירושה | PK `medicationcode`. `inventoryid` הוא FK ולכן קשר Stocked in |
| regularmed | R2 | תת־סוג: תרופה רגילה | ה־PK הוא גם FK ל־medication |
| fridgemed | R2 | תת־סוג: תרופה בקירור (TempRange, FridgeID) | ה־PK הוא גם FK ל־medication |
| specialmed | R2 | תת־סוג: אחסון מיוחד (SafeCode) | ה־PK הוא גם FK ל־medication |
| dispensing | R1 | ישות ניפוק | PK `dispenseid` |
| prescription | R1 | ישות מרשם | ארבעה FK: מטופל, רופא, תרופה, ניפוק. כל אחד הוא קשר |
| drawn_from | R3 | קשר M:N בין ניפוק לפריט מלאי | ה־PK מורכב משני FK |

**ממצאים מהנתונים** ([פלט הפרופיל](audit/source_measurements.log)):

- **הירושה זרה ומלאה.** ספרנו לכל אחת מ־500 התרופות בכמה תתי־סוגים היא מופיעה: כל אחת בדיוק באחד. אף אחת לא באפס, ולכן הירושה מלאה (total). אף אחת לא בשניים, ולכן היא זרה (disjoint). ב־ERD זה מסומן בעיגול d. הסכמה עצמה אוכפת רק את הקשר לאב, לא את הזרות.
- **מרשם וניפוק.** לכל מרשם מטופל אחד, רופא אחד ותרופה אחת. ניפוק הוא אופציונלי במרשם, וניפוק אחד יכול לשרת עד חמישה מרשמים. 12,150 ניפוקים לא מקושרים לאף מרשם.
- **תרופה חייבת פריט מלאי** (FK שהוא NOT NULL). 298 מתוך 500 פריטי המלאי מוזכרים על ידי תרופה כלשהי.
- **headnumid במחלקה** נשאר מאפיין ולא קשר לרופא: אין עליו FK, ואף ערך שלו לא תואם רופא קיים.

**דוגמה לשחזור כלל:** `fridgemed(medicationcode PK, FK → medication, temprange, fridgeid)`. ה־PK כולו הוא FK לאב, ולכן לפי R2 זו תת־ישות FRIDGEMED של MEDICATION עם המאפיינים TempRange ו־FridgeID.

**התפקיד של תתי־הסוגים של MEDICATION.** לשלושת תתי־הסוגים אין קשרים משלהם. ל־REGULARMED יש רק מפתח, ל־FRIDGEMED יש TempRange ו־FridgeID, ול־SPECIALMED יש SafeCode. השארנו אותם ב־ERD כי ההינדוס לאחור משחזר את הטבלאות שקיימות בגיבוי: שלוש טבלאות שה־PK שלהן הוא FK לאותו אב הן ירושה לפי R2. הם גם משמשים בפועל, ולכן לא איחדנו אותם בבסיס המשולב:

| איפה | איך תתי־הסוגים משמשים |
|---|---|
| שאילתות שלב ב׳ של בית המרקחת ([הקובץ](source_pharmacy/Queries_pharmacy_stageB.sql)) | S1 (SPECIALMED), S3 (שלושתם), S4 (FRIDGEMED ו־SPECIALMED), D2 ו־U1 (REGULARMED), U2 (SPECIALMED). כולן רצו על הבסיס המשולב (פרק 10) |
| המבט `v_pharmacy_prescriptions` | העמודה `medication_type` נקבעת לפי הטבלה שבה התרופה מופיעה (פרק 8.2) |
| שאילתה 2.1 | השלמת הניפוק מסוכמת לפי סוג תרופה (פרק 9.3) |

### 4.4 התרשימים

ארבעת התרשימים נבנו מהקטלוג, יובאו ל־ERDPlus ויוצאו ל־PNG. בייבוא הוזזו כמה מעוינים כדי לבטל חפיפות בתצוגה (Requested by, Monitors, Prescribed to, Fulfilled by, monitoringrule ושלושת המאפיינים שלו, ובבית המרקחת Fulfilled by ו־drawn_from). הישויות, המאפיינים והקשרים לא השתנו.

| תרשים | קובץ ERDPlus | ייצוא ERDPlus | רינדור מקומי | Mermaid |
|---|---|---|---|---|
| DSD של בית המרקחת | [מקור](diagrams/pharmacy-DSD.erdplus) | [PNG](diagrams/erdplus-export/pharmacy-DSD.png) | [PNG](diagrams/pharmacy-DSD.png) · [SVG](diagrams/pharmacy-DSD.svg) | [קוד](diagrams/pharmacy-DSD.mmd) |
| ERD של בית המרקחת | [מקור](diagrams/pharmacy-ERD.erdplus) | [PNG](diagrams/erdplus-export/pharmacy-ERD.png) | [PNG](diagrams/pharmacy-ERD.png) · [SVG](diagrams/pharmacy-ERD.svg) | [קוד](diagrams/pharmacy-ERD.mmd) |
| ERD משולב | [מקור](diagrams/integrated-ERD.erdplus) | [PNG](diagrams/erdplus-export/integrated-ERD.png) | [PNG](diagrams/integrated-ERD.png) · [SVG](diagrams/integrated-ERD.svg) | [קוד](diagrams/integrated-ERD.mmd) |
| DSD משולב | [מקור](diagrams/integrated-DSD.erdplus) | [PNG](diagrams/erdplus-export/integrated-DSD.png) | [PNG](diagrams/integrated-DSD.png) · [SVG](diagrams/integrated-DSD.svg) | [קוד](diagrams/integrated-DSD.mmd) |

**ERD של בית המרקחת (ייצוא ERDPlus)**

![ERD של בית המרקחת בייצוא ERDPlus](diagrams/erdplus-export/pharmacy-ERD.png)

**DSD של בית המרקחת (ייצוא ERDPlus)**

![DSD של בית המרקחת בייצוא ERDPlus](diagrams/erdplus-export/pharmacy-DSD.png)

**ERD משולב (ייצוא ERDPlus)**

![ERD משולב בייצוא ERDPlus](diagrams/erdplus-export/integrated-ERD.png)

**DSD משולב (ייצוא ERDPlus)**

![DSD משולב בייצוא ERDPlus](diagrams/erdplus-export/integrated-DSD.png)

**איך בדקנו שהתרשימים נכונים:** `check_diagrams.py` קורא את קובצי ה־DSD ומשווה כל טבלה, עמודה, טיפוס, PK, FK ו־NULL לקטלוג של הבסיס האמיתי ([תוצאה](audit/dsd_vs_catalog.txt)). הבדיקה רצה גם ב־GitHub Actions.

| סכמה | טבלאות | עמודות | FK |
|---|---:|---:|---:|
| בית המרקחת | 11 | 55 | 11 |
| המעבדה | 8 | 53 | 7 |
| המשולבת | 19 | 112 | 22 |

---

## 5. החלטות האינטגרציה

**העיקרון:** שומרים את המפתחות של המעבדה, מזהים אנשים משותפים לפי תעודת זהות, ומחברים את האגפים דרך המרשם. מרשם של תרופה יכול להוליד הזמנת בדיקת מעבדה, וזה החיבור העסקי האמיתי בין בית המרקחת למעבדה.

| נושא | חלופות שנשקלו | ההחלטה | למה |
|---|---|---|---|
| שיטת האינטגרציה | טבלאות זרות (FDW), Migration לסכמה חדשה, שינוי הטבלאות הקיימות | שיטה ג׳: שחזור המעבדה, טעינת בית המרקחת לסכמת ביניים, והעברה ב־`ALTER TABLE … SET SCHEMA` | זו השיטה שהמרצה הגדירה לקבוצה. היא שומרת את האילוצים, האינדקסים והנתונים, ושאילתות שלב ב׳ ממשיכות לעבוד |
| מפתח המטופל | תעודת זהות כ־PK, או ה־`patientid` של המעבדה | שומרים `patientid` ומתאימים לפי `idnumber` | כל טבלאות המעבדה כבר מפנות ל־`patientid`. מפתח שלם קצר מהיר יותר בצירופים |
| מאפייני מטופל | טבלת הרחבה נפרדת, או עמודות חדשות ב־patient | מוסיפים ל־patient את `address` ו־`wardid` כאופציונליים | אותה ישות בשני האגפים. למטופלי המעבדה אין כתובת או מחלקה, ולכן NULL |
| ערכי מגדר | להשאיר שני סגנונות, או לאחד | Male ← M, Female ← F | המעבדה כבר משתמשת ב־M/F |
| זהות הרופא | רישיון כמזהה, או תעודת זהות | שומרים את `doctorid` של המעבדה ומוסיפים `nationalid` ייחודי | רופאי המעבדה מזוהים ברישיון ורופאי בית המרקחת בתעודת זהות. שומרים את שניהם |
| רישיון כפול | לאחד את שני האנשים, לדחות רשומה, או לתת מזהה תצוגה ייחודי | הרשומה השנייה מקבלת סיומת `-D2`, והמקור נשמר ביומן | לשניים תעודות זהות שונות, כלומר שני אנשים. איחוד או מחיקה היו פוגעים במרשמים שלהם |
| מפתחות המרשם | שכבת תרגום קבועה, או החלפת ה־FK | מחליפים את ה־FK למפתחות השלמים של patient ו־doctor | כך מרשם מצטרף ישירות לטבלאות המשותפות. מוחקים את העמודות הישנות רק אחרי שהוכחנו מיפוי מלא |
| מנהל מחלקה (headnumid) | FK לרופא, או מאפיין רגיל | נשאר מאפיין | אפס התאמות לרופאים בנתונים. FK היה נכשל |
| מיקום בדיקה | הפניה למחלקה, או טקסט | `performedlocation` נשאר טקסט | אין התאמה מוכחת בין שמות המיקומים לשמות המחלקות |
| סכמת הביניים | להשאיר עותקים, או למחוק אחרי המיזוג | מוחקים את `pharmacy.patient` ו־`pharmacy.doctor` ואת הסכמה | אחרי שהמיפוי הוכח אין בהם צורך. הגיבויים המקוריים נשמרו |
| חריגות תאריך | לתקן תאריכים, או לסמן | משאירים את המקור ומסמנים `date_anomaly` במבט | לא משנים נתוני מקור של זוג אחר. הממוצעים מחושבים רק על תאריכים תקינים |
| הרחבת המודל | ישות PERSON משותפת, טבלת רוקחים, שכבת ניטור | שכבת ניטור: `activeingredient` ו־`monitoringrule` | מממשת את הקשר העסקי בין האגפים. PERSON הייתה דורשת שינוי מבנה גדול ונשארה כרעיון להמשך |

[ההחלטות המלאות](audit/INTEGRATION_DECISIONS.md).

**מה השתנה ב־ERD המשולב לעומת שני ה־ERD המקוריים:**

- PATIENT ו־DOCTOR אוחדו לישות אחת כל אחת, עם המאפיינים משני הצדדים.
- נוסף קשר WARD–PATIENT (מחלקה מאכסנת מטופלים). הוא אופציונלי, כי למטופלי המעבדה אין מחלקה.
- נוסף קשר PRESCRIPTION–TESTORDER בשם Monitors: מרשם יכול להוליד הזמנות בדיקה. 1:N, ואופציונלי בצד ההזמנה.
- נוספה ישות ACTIVEINGREDIENT (חומר פעיל), וקשר N:1 מ־MEDICATION אליה.
- נוסף MONITORINGRULE: קשר M:N בין ACTIVEINGREDIENT ל־TESTTYPE עם המאפיינים `maxdaysafterprescription`, `rationale` ו־`evidenceurl`. ה־PK שלו הוא (ingredientid, testtypeid), כלומר בדיוק כלל R3.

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

**ממצאי איכות נתונים** (תועדו, לא תוקנו):

- 4,998 מתוך 9,895 מרשמים המקושרים לניפוק מתוארכים אחרי תאריך הניפוק. המבט מסמן אותם ב־`date_anomaly`.
- 1,675 מרשמים נוצרו אחרי תאריך הייחוס 1.12.2026. מבט הניטור מסמן אותם כ־Future.
- לאימייל של הרופאים יש 142 ערכים חוזרים, עם 210 מופעים מעבר לראשון. לכן `email` לא הוגדר UNIQUE.

### 5.1 איך שני האגפים מחוברים

החיבור בין האגפים אינו רק דרך הרופא והמטופל. יש שלושה סוגי חיבורים, והתרשים מראה רק אותם (מתוך ה־ERD המשולב):

![החיבורים בין אגף המעבדה לאגף בית המרקחת](diagrams/integration-bridges.png)

1. **ישויות משותפות.** PATIENT ו־DOCTOR אוחדו לישות אחת כל אחת. הקשרים של המעבדה (Requested for, Requested by) ושל בית המרקחת (Prescribed to, Issued by, Assigned to) מפנים עכשיו לאותן ישויות. בנתונים אין מטופל שמופיע בשני המקורות (0 התאמות בתעודת זהות), ולכן החיבור הזה לבדו מבני בלבד.
2. **קשר ישיר חדש: Monitors** בין PRESCRIPTION ל־TESTORDER, ‏1:N ואופציונלי משני הצדדים. הזמנת בדיקה במעבדה יכולה לנבוע ממרשם. בבסיס יש 1,857 הזמנות כאלה, עם 4,177 בדיקות ו־3,647 תוצאות. זה החיבור שקושר בפועל נתונים של שני האגפים.
3. **שכבת ניטור חדשה.** הישות ACTIVEINGREDIENT, הקשר Contains מ־MEDICATION (‏N:1), והקשר monitoringrule בין ACTIVEINGREDIENT ל־TESTTYPE של המעבדה (‏M:N, עם `maxdaysafterprescription`, `rationale`, `evidenceurl`). כך הבסיס יודע אילו בדיקות מעבדה תרופה מחייבת ותוך כמה ימים. המבט `v_medication_monitoring_compliance` הולך במעגל: מרשם ← תרופה ← חומר פעיל ← כלל ניטור ← סוג בדיקה, ובודק אם הגיעה תוצאה דרך Monitors בזמן.

**קשרים שבדקנו ולא הוספנו:** `ward.headnumid` לרופא (אין FK, ואף ערך לא תואם רופא), ו־`labtest.performedlocation` למחלקה (טקסט חופשי בלי התאמה מוכחת לשמות המחלקות).

---

## 6. Integrate.sql שורה אחר שורה

הקובץ רץ על בסיס המעבדה המשוחזר, אחרי שסכמת `pharmacy` נטענה לתוכו. כולו טרנזקציה אחת: אם בדיקה אחת נכשלת, אף שינוי לא נשמר. [הקובץ המקורי](Integrate.sql).

### 6.1 פתיחה ויומני ביקורת

```sql
BEGIN;                                              -- טרנזקציה אחת לכל הקובץ: הכול מצליח, או שהכול מתבטל
SET LOCAL search_path = public, pg_catalog;         -- רק בתוך הטרנזקציה: שם בלי סכמה מתפרש כ־public

CREATE SCHEMA integration_audit;                    -- סכמה נפרדת לתיעוד, כדי לא לערבב עם הטבלאות העסקיות
CREATE TABLE integration_audit.conflict_log (       -- יומן התנגשויות במספרי רישיון
    source_id char(9) PRIMARY KEY,                  -- תעודת הזהות של הרופא מבית המרקחת
    old_license varchar(20) NOT NULL,               -- מספר הרישיון המקורי
    new_license varchar(20) NOT NULL,               -- המספר אחרי הוספת הסיומת
    reason text NOT NULL                            -- הסבר מילולי להחלטה
);
CREATE TABLE integration_audit.run_log (            -- יומן שלבי ההרצה
    step text PRIMARY KEY,                          -- שם השלב
    description text NOT NULL                       -- מה בוצע בו
);
```

### 6.2 העברת תשע הטבלאות הייחודיות לבית המרקחת

```sql
-- SET SCHEMA מעביר טבלה מסכמה לסכמה. זו פעולת קטלוג בלבד: הנתונים לא מועתקים,
-- והאינדקסים, האילוצים וה־FK עוברים יחד עם הטבלה
ALTER TABLE pharmacy.ward SET SCHEMA public;           -- מחלקות
ALTER TABLE pharmacy.medwarehouse SET SCHEMA public;   -- פריטי מלאי
ALTER TABLE pharmacy.medication SET SCHEMA public;     -- תרופות (האב בירושה)
ALTER TABLE pharmacy.regularmed SET SCHEMA public;     -- תת־סוג
ALTER TABLE pharmacy.fridgemed SET SCHEMA public;      -- תת־סוג
ALTER TABLE pharmacy.specialmed SET SCHEMA public;     -- תת־סוג
ALTER TABLE pharmacy.dispensing SET SCHEMA public;     -- ניפוקים
ALTER TABLE pharmacy.drawn_from SET SCHEMA public;     -- הטבלה המקשרת M:N
ALTER TABLE pharmacy.prescription SET SCHEMA public;   -- מרשמים (המפתחות שלהם יוחלפו בהמשך)
-- patient ו־doctor לא עוברים: יש כבר טבלאות כאלה במעבדה, ולכן ממזגים אותם
```

### 6.3 טבלת ההצהרות

```sql
-- טבלה זמנית עם עמודה אחת שחייבת להיות true. כל בדיקה מכניסה אליה תוצאה.
-- אם תוצאה היא false, ה־CHECK נכשל, הפקודה נכשלת, וכל הטרנזקציה מתבטלת
CREATE TEMP TABLE integration_assertion (ok boolean NOT NULL CHECK (ok)) ON COMMIT DROP;  -- ON COMMIT DROP: נמחקת בסוף הטרנזקציה
```

### 6.4 מיזוג המטופלים

```sql
ALTER TABLE patient
    ADD COLUMN address varchar(150),                   -- כתובת: קיימת רק בבית המרקחת, ולכן אופציונלית
    ADD COLUMN wardid integer REFERENCES ward(wardid); -- שיוך למחלקה: FK לטבלה שהועברה הרגע. אופציונלי

-- מטופל שקיים בשני האגפים: משלימים לו כתובת ומחלקה (בפועל נמצאו 0 כאלה)
UPDATE patient p SET address = s.address, wardid = s.wardid
FROM pharmacy.patient s WHERE p.idnumber = btrim(s.id);    -- התאמה לפי תעודת זהות. btrim מסיר רווחים, כי id הוא char(9)

-- מטופל שקיים רק בבית המרקחת: מוסיפים אותו. patientid חדש נוצר אוטומטית
INSERT INTO patient (idnumber, firstname, lastname, dateofbirth, gender, phone, address, wardid)
SELECT btrim(s.id), s.firstname, s.lastname, s.dateofbirth,
       CASE s.gender WHEN 'Male' THEN 'M' WHEN 'Female' THEN 'F' END,   -- אחידות בערכי המגדר
       s.phone, s.address, s.wardid
FROM pharmacy.patient s
WHERE NOT EXISTS (SELECT 1 FROM patient p WHERE p.idnumber = btrim(s.id))   -- רק מי שלא קיים כבר
ORDER BY s.id;                                         -- סדר קבוע, כדי שהמפתחות החדשים יהיו זהים בכל הרצה
```

### 6.5 מיזוג הרופאים והטיפול ברישיונות כפולים

```sql
ALTER TABLE doctor ADD COLUMN nationalid char(9) UNIQUE,   -- תעודת הזהות של רופאי בית המרקחת. ייחודית
                   ADD COLUMN email varchar(100);          -- אימייל: לא UNIQUE, כי יש ערכים חוזרים

CREATE TEMP TABLE doctor_mapping ON COMMIT DROP AS         -- טבלה זמנית: לכל רופא מבית המרקחת, הרישיון שלו במערכת המשולבת
WITH ranked AS (                                           -- CTE: ממספרים את הרופאים בתוך כל מספר רישיון
    SELECT d.*, row_number() OVER (PARTITION BY licensenum ORDER BY doctorid) AS rank   -- 1 לראשון, 2 לשני עם אותו רישיון
    FROM pharmacy.doctor d
)
SELECT r.*,
       CASE WHEN r.rank = 1 AND NOT EXISTS (               -- הראשון ברישיון שלו, וגם אין רישיון כזה במעבדה
                     SELECT 1 FROM doctor d WHERE d.licensenumber = r.licensenum)
            THEN r.licensenum                              -- הרישיון נשאר כמו שהוא
            ELSE left(r.licensenum, 20 - length('-D' || suffix.n)) || '-D' || suffix.n   -- אחרת מוסיפים -D<n>, ומקצרים כדי לא לעבור 20 תווים
       END AS integrated_license
FROM ranked r
CROSS JOIN LATERAL (                                       -- LATERAL: תת־שאילתה שרואה את השורה הנוכחית r
    SELECT r.rank + CASE WHEN EXISTS (
        SELECT 1 FROM doctor d WHERE d.licensenumber = r.licensenum
    ) THEN 1 ELSE 0 END AS n                               -- n = המיקום ברישיון, ועוד 1 אם הרישיון כבר תפוס במעבדה
) suffix;

INSERT INTO integration_audit.conflict_log (source_id, old_license, new_license, reason)   -- מתעדים כל רישיון ששונה
SELECT doctorid, licensenum, integrated_license, 'License collision; source national IDs remain distinct'
FROM doctor_mapping WHERE licensenum <> integrated_license;   -- נמצאו 2 כאלה

INSERT INTO doctor (licensenumber, firstname, lastname, specialty, phone, email, nationalid)   -- מוסיפים את 500 רופאי בית המרקחת
SELECT integrated_license, firstname, lastname, specialty, phone, email, doctorid   -- doctorid שלהם = תעודת זהות → nationalid
FROM doctor_mapping ORDER BY doctorid;                     -- סדר קבוע להרצה חוזרת זהה
```

### 6.6 מיפוי מפתחות המרשם

```sql
-- במקור, prescription.patientid ו־doctorid הם תעודות זהות (טקסט).
-- בבסיס המשולב הם צריכים להצביע על המפתחות השלמים של patient ו־doctor
ALTER TABLE prescription ADD COLUMN patient_ref integer, ADD COLUMN doctor_ref integer;   -- עמודות זמניות למפתח החדש
UPDATE prescription pr SET patient_ref = p.patientid
FROM patient p WHERE p.idnumber = btrim(pr.patientid);     -- תעודת זהות → patientid
UPDATE prescription pr SET doctor_ref = d.doctorid
FROM doctor d WHERE d.nationalid = pr.doctorid::char(9);   -- תעודת זהות → doctorid. ההמרה ל־char(9) מתאימה את הטיפוס

SELECT count(*) FILTER (WHERE patient_ref IS NULL) AS unmapped_patient,   -- הדפסה לבדיקה: כמה לא מופו (צפוי 0)
       count(*) FILTER (WHERE doctor_ref IS NULL) AS unmapped_doctor FROM prescription;
INSERT INTO integration_assertion                          -- הצהרה: אין אף מרשם בלי מטופל או רופא
SELECT NOT EXISTS (SELECT 1 FROM prescription WHERE patient_ref IS NULL OR doctor_ref IS NULL);

SELECT (SELECT count(*) FROM pharmacy.patient s JOIN patient p ON p.idnumber = btrim(s.id)) AS patients_mapped,   -- הדפסה: 500
       (SELECT count(*) FROM pharmacy.doctor s JOIN doctor d ON d.nationalid = s.doctorid) AS doctors_mapped;       -- הדפסה: 500
INSERT INTO integration_assertion                          -- הצהרה: כל מטופל וכל רופא מבית המרקחת קיימים בטבלאות המשותפות
SELECT NOT EXISTS (SELECT 1 FROM pharmacy.patient s
                   WHERE NOT EXISTS (SELECT 1 FROM patient p WHERE p.idnumber = btrim(s.id)))
   AND NOT EXISTS (SELECT 1 FROM pharmacy.doctor s
                   WHERE NOT EXISTS (SELECT 1 FROM doctor d WHERE d.nationalid = s.doctorid));

-- רק אחרי שהוכחנו מיפוי מלא מוחקים את העמודות הישנות
ALTER TABLE prescription
    DROP CONSTRAINT prescription_patientid_fkey,          -- ה־FK הישן הצביע על pharmacy.patient
    DROP CONSTRAINT prescription_doctorid_fkey,           -- ה־FK הישן הצביע על pharmacy.doctor
    DROP COLUMN patientid,                                -- עמודת תעודת הזהות הישנה
    DROP COLUMN doctorid;
ALTER TABLE prescription RENAME COLUMN patient_ref TO patientid;   -- העמודה החדשה מקבלת את השם המקורי
ALTER TABLE prescription RENAME COLUMN doctor_ref TO doctorid;
ALTER TABLE prescription
    ALTER COLUMN patientid SET NOT NULL,                  -- לכל מרשם חייב להיות מטופל
    ALTER COLUMN doctorid SET NOT NULL,                   -- ורופא
    ADD CONSTRAINT fk_prescription_patient FOREIGN KEY (patientid) REFERENCES patient(patientid),   -- FK חדש לטבלה המשותפת
    ADD CONSTRAINT fk_prescription_doctor FOREIGN KEY (doctorid) REFERENCES doctor(doctorid);

DROP TABLE pharmacy.patient, pharmacy.doctor;             -- העותקים בסכמת הביניים כבר לא נחוצים
DROP SCHEMA pharmacy;                                     -- הסכמה ריקה, מוחקים אותה

CREATE INDEX idx_prescription_patient ON prescription(patientid);   -- PostgreSQL לא יוצר אינדקס על FK אוטומטית
CREATE INDEX idx_prescription_doctor ON prescription(doctorid);     -- האינדקסים מאיצים צירוף מרשמים למטופל ולרופא
```

### 6.7 שכבת הניטור

```sql
CREATE TABLE activeingredient (                            -- טבלה חדשה: חומר פעיל
    ingredientid integer GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,   -- מפתח אוטומטי
    ingredientname varchar(80) UNIQUE NOT NULL,            -- שם החומר, ייחודי
    rxcui varchar(20),                                     -- מזהה RxNorm אמיתי (בונוס B3), אופציונלי
    atccode varchar(10),                                   -- קוד סיווג ATC, אופציונלי
    atcclassname varchar(150),                             -- שם קבוצת ה־ATC
    datasource varchar(60) NOT NULL,                       -- מאיפה הגיע הנתון
    retrievedon date NOT NULL                              -- מתי נשלף
);
CREATE TABLE monitoringrule (                              -- טבלה חדשה: קשר M:N בין חומר פעיל לסוג בדיקה
    ingredientid integer REFERENCES activeingredient(ingredientid),   -- FK לחומר הפעיל
    testtypeid integer REFERENCES testtype(testtypeid),    -- FK לסוג הבדיקה במעבדה
    maxdaysafterprescription integer NOT NULL CHECK (maxdaysafterprescription > 0),   -- תוך כמה ימים מהמרשם צריך בדיקה. חייב להיות חיובי
    rationale varchar(250) NOT NULL,                       -- הסבר לכלל
    evidenceurl varchar(300),                              -- קישור לסימוכין, אופציונלי
    PRIMARY KEY (ingredientid, testtypeid)                 -- PK מורכב משני FK = טבלה מקשרת של M:N
);

ALTER TABLE medication ADD COLUMN ingredientid integer REFERENCES activeingredient(ingredientid);   -- כל תרופה → חומר פעיל
ALTER TABLE testtype ADD COLUMN loinccode varchar(10);    -- קוד LOINC אמיתי לסוג הבדיקה (בונוס B3)
ALTER TABLE testorder ADD COLUMN prescriptioncode integer REFERENCES prescription(prescriptioncode);   -- החיבור בין האגפים: הזמנה שנולדה ממרשם
CREATE INDEX idx_testorder_prescription ON testorder(prescriptioncode) WHERE prescriptioncode IS NOT NULL;
-- אינדקס חלקי: רק 1,857 מתוך 6,857 ההזמנות קשורות למרשם. אין טעם לאנדקס את 5,000 ערכי ה־NULL

INSERT INTO integration_audit.run_log VALUES               -- תיעוד שני השלבים שבוצעו
    ('01_source', 'Laboratory and pharmacy backups restored before integration'),
    ('02_merge', 'Moved pharmacy tables, merged shared records and re-keyed prescriptions');
COMMIT;                                                    -- רק כאן כל השינויים נשמרים
```

**למה זה עונה על דרישת "בשום אופן אסור לייצר מחדש את כל הטבלאות":** אף טבלה קיימת לא נמחקה ונוצרה מחדש. תשע טבלאות הועברו ב־`SET SCHEMA`, שתיים מוזגו לטבלאות הקיימות, והמבנה השתנה ב־`ADD COLUMN`, `DROP COLUMN`, `RENAME COLUMN` ו־`ADD CONSTRAINT`. נוצרו רק שתי טבלאות שלא היו באף אגף, ושתי טבלאות תיעוד.

---

## 7. IntegrationData.sql שורה אחר שורה

הקובץ מאכלס את שכבת הניטור. הכול **דטרמיניסטי**: אין שימוש ב־`random()`, ולכן כל בנייה בכל מחשב נותנת בדיוק אותם נתונים, וטביעות האצבע זהות. [הקובץ המקורי](IntegrationData.sql).

```sql
BEGIN;
SET LOCAL search_path = public, pg_catalog;

-- שלב 1: גזירת שם החומר הפעיל משם התרופה
CREATE TEMP TABLE ingredient_spelling ON COMMIT DROP AS
SELECT DISTINCT regexp_replace(lower(btrim(medname)), '\s+[0-9]+$', '') AS source_name,   -- "Amlodipine 36" → "amlodipine": מורידים מספר בסוף השם
       CASE regexp_replace(lower(btrim(medname)), '\s+[0-9]+$', '')
            WHEN 'humira' THEN 'adalimumab'             -- שם מסחרי → שם החומר הפעיל
            WHEN 'ozempic' THEN 'semaglutide'
            WHEN 'optalgin' THEN 'metamizole'
            WHEN 'ritalin' THEN 'methylphenidate'
            WHEN 'paracetamol' THEN 'acetaminophen'
            WHEN 'hepatitis' THEN 'hepatitis (unspecified)'
            ELSE regexp_replace(lower(btrim(medname)), '\s+[0-9]+$', '')   -- אחרת השם עצמו
       END AS ingredientname
FROM medication;

INSERT INTO activeingredient (ingredientname, datasource, retrievedon)   -- 28 חומרים פעילים
SELECT DISTINCT ingredientname, 'Pharmacy Stage B fixture', DATE '2026-12-01'
FROM ingredient_spelling ORDER BY ingredientname;

UPDATE medication m SET ingredientid = a.ingredientid      -- מחברים כל תרופה לחומר הפעיל שלה
FROM ingredient_spelling s JOIN activeingredient a USING (ingredientname)
WHERE s.source_name = regexp_replace(lower(btrim(m.medname)), '\s+[0-9]+$', '');
ALTER TABLE medication ALTER COLUMN ingredientid SET NOT NULL;   -- אחרי שכולן מחוברות: חובה

-- שלב 2: 29 כללי ניטור (חומר פעיל, קוד בדיקה, תוך כמה ימים)
CREATE TEMP TABLE rule_fixture (
    ingredient text,                                       -- שם החומר הפעיל, כמו ב־activeingredient
    testcode text,                                         -- קוד הבדיקה, כמו ב־testtype.testcode
    days integer,                                          -- חלון הניטור בימים
    PRIMARY KEY (ingredient, testcode)                     -- אותו זוג לא יופיע פעמיים
) ON COMMIT DROP;
INSERT INTO rule_fixture VALUES
    ('metformin','CREA',30), ('metformin','HBA1C',90),     -- מטפורמין: קריאטינין תוך 30 יום, HbA1c תוך 90
    ('insulin glargine','GLU',14), ('insulin glargine','HBA1C',90), ('insulin glargine','K',14),   -- אינסולין: גלוקוז, HbA1c, אשלגן
    ('semaglutide','HBA1C',90), ('semaglutide','GLU',30),
    ('simvastatin','ALT',30), ('simvastatin','AST',30), ('simvastatin','LDL',90), ('simvastatin','CHOL',90),   -- סטטין: תפקודי כבד ושומנים
    ('ibuprofen','CREA',30), ('ibuprofen','HGB',30),       -- נוגד דלקת: כליות והמוגלובין
    ('aspirin','HGB',30), ('aspirin','PLT',30),            -- אספירין: המוגלובין וטסיות
    ('acetaminophen','ALT',30), ('acetaminophen','AST',30),
    ('adalimumab','WBC',60), ('adalimumab','ALT',60), ('adalimumab','CRP',60),   -- תרופות ביולוגיות: ספירה לבנה, כבד, CRP
    ('infliximab','WBC',60), ('infliximab','ALT',60), ('infliximab','CRP',60),
    ('amoxicillin','WBC',14), ('amoxicillin','CRP',14),    -- אנטיביוטיקה: מדדי זיהום
    ('metamizole','WBC',14), ('calcitonin','CA',30),
    ('epinephrine','GLU',7), ('epinephrine','K',7);
INSERT INTO monitoringrule                                 -- ממירים שמות לקודים: שם חומר → ingredientid, קוד בדיקה → testtypeid
SELECT a.ingredientid, t.testtypeid, f.days, 'Internal educational fixture', NULL   -- evidenceurl נשאר NULL
FROM rule_fixture f JOIN activeingredient a ON a.ingredientname = f.ingredient
JOIN testtype t ON t.testcode = f.testcode;

-- שלב 3: ערך רגיל וערך גבוה לכל קוד בדיקה, כדי ליצור תוצאות תקינות וחריגות
CREATE TEMP TABLE quantities (testcode text PRIMARY KEY, typical numeric, simulated_high numeric) ON COMMIT DROP;
INSERT INTO quantities VALUES
    ('CREA',0.95,1.8), ('HBA1C',5.3,8.2), ('GLU',95,168), ('K',4.1,5.8),
    ('ALT',26,88), ('AST',23,74), ('LDL',95,168), ('CHOL',165,253),
    ('HGB',13.8,18.3), ('PLT',254,530), ('WBC',7.1,16.1), ('CRP',2.5,22), ('CA',9.4,11.3);

-- שלב 4: הזמנות בדיקה שנולדו ממרשמים
INSERT INTO testorder (orderedat, priority, notes, patientid, doctorid, prescriptioncode)
SELECT p.dateissued + 1 + mod(p.prescriptioncode, r.window) + TIME '08:00',   -- תאריך בתוך חלון הניטור, מחושב מהמספר ולא באקראי
       CASE p.urgencystatus WHEN 'Emergency' THEN 'STAT' WHEN 'Urgent' THEN 'Urgent' ELSE 'Routine' END,   -- דחיפות המרשם → דחיפות ההזמנה
       'Stage C simulated monitoring', p.patientid, p.doctorid, p.prescriptioncode   -- אותו מטופל ורופא כמו במרשם
FROM prescription p JOIN medication m USING (medicationcode)
CROSS JOIN LATERAL (                                       -- החלון הקצר ביותר מבין הכללים של החומר
    SELECT min(maxdaysafterprescription) AS window FROM monitoringrule WHERE ingredientid = m.ingredientid
) r
WHERE p.status IN ('Active', 'Completed')                  -- רק מרשמים פעילים או שהושלמו
  AND mod(p.prescriptioncode, 100) < 40                    -- כ־40% מהמרשמים הזכאים, בחירה קבועה לפי המספר ולא אקראית
  AND r.window IS NOT NULL                                 -- min() על קבוצה ריקה מחזיר NULL: כך נשארות רק תרופות שיש להן כלל
ORDER BY p.prescriptioncode;

-- שלב 5: בדיקה לכל כלל של כל הזמנה
INSERT INTO labtest (status, performedlocation, scheduledat, startedat, completedat, orderid, testtypeid)
SELECT CASE WHEN o.orderedat::date <= DATE '2026-12-01' THEN 'Completed' ELSE 'Scheduled' END,   -- עד תאריך הייחוס: הושלמה
       'Simulated monitoring', o.orderedat,
       CASE WHEN o.orderedat::date <= DATE '2026-12-01' THEN o.orderedat + interval '1 hour' END,  -- התחלה שעה אחרי ההזמנה
       CASE WHEN o.orderedat::date <= DATE '2026-12-01' THEN o.orderedat + interval '2 hours' END, -- סיום שעתיים אחרי
       o.orderid, r.testtypeid
FROM testorder o JOIN prescription p USING (prescriptioncode)
JOIN medication m USING (medicationcode) JOIN monitoringrule r USING (ingredientid)
ORDER BY o.orderid, r.testtypeid;

-- שלב 6: תוצאה לכל בדיקה שהושלמה. כל חמישית חריגה
INSERT INTO testresult (numericvalue, unit, resultedat, isabnormal, labtestid)
SELECT CASE WHEN mod(l.labtestid, 5) = 0 THEN q.simulated_high ELSE q.typical END,   -- כל labtestid שמתחלק ב־5 מקבל ערך גבוה
       t.defaultunit, l.completedat + interval '30 minutes', mod(l.labtestid, 5) = 0, l.labtestid
FROM labtest l JOIN testorder o USING (orderid) JOIN testtype t USING (testtypeid)
JOIN quantities q USING (testcode)
WHERE o.prescriptioncode IS NOT NULL AND l.status = 'Completed'
ORDER BY l.labtestid;

-- שלב 7: התראה לכל תוצאה חריגה. כל עשירית בחומרה High
INSERT INTO labalert (severity, message, createdat, status, resultid)
SELECT CASE WHEN mod(r.labtestid, 10) = 0 THEN 'High' ELSE 'Medium' END,
       'Stage C simulated abnormal result', r.resultedat, 'Open', r.resultid
FROM testresult r JOIN labtest l USING (labtestid) JOIN testorder o USING (orderid)
WHERE o.prescriptioncode IS NOT NULL AND r.isabnormal
ORDER BY r.resultid;

INSERT INTO integration_audit.run_log VALUES ('03_fixture', 'Deterministic educational monitoring populated');
COMMIT;
```

**חשוב לומר בהגנה:** כללי הניטור, חלונות הימים והתוצאות בשכבה הזו הם נתוני הוראה מדומים, ולא הנחיה רפואית. המזהים RxCUI ו־LOINC הם אמיתיים (בונוס B3).

---

## 8. המבטים

**הדרישה:** שני מבטים, אחד מנקודת המבט של כל אגף, לא שליפה פשוטה, ועדיף שמבט אחד ישלב כמה טבלאות. **מה עשינו:** שלושה מבטים ראשיים, וכל אחד מצרף שש טבלאות לפחות. יש גם שני מבטי עזר שמסכמים לפי חודש. [הקוד המקורי](Views.sql) · [10 רשומות מכל מבט](audit/views_output.md) · [צילומי pgAdmin](screenshots/README.md).

| מבט | נקודת מבט | צורך עסקי | מסך מתאים בשלב ה׳ |
|---|---|---|---|
| `v_lab_results_overview` | המעבדה (שלנו) | שורה לכל תוצאה, עם מטופל, רופא, סוג בדיקה, זמן מענה והתראות פתוחות | תוצאות והתראות |
| `v_pharmacy_prescriptions` | בית המרקחת (שקיבלנו) | שורה לכל מרשם, עם מחלקה, סוג תרופה, מלאי, תוקף אצווה, ניפוק וסימון חריגות | ניהול מרשמים וניפוק |
| `v_medication_monitoring_compliance` | חוצה אגפים | שורה לכל בדיקה שמרשם דורש, עם סטטוס עמידה בניטור | ניטור תרופתי |

### 8.1 v_lab_results_overview — מבט המעבדה

```sql
CREATE OR REPLACE VIEW v_lab_results_overview AS      -- OR REPLACE: אפשר להריץ את הקובץ שוב בלי שגיאה
SELECT r.resultid, l.labtestid, o.orderid,             -- מזהי התוצאה, הבדיקה וההזמנה
       p.patientid, p.idnumber AS patient_idnumber,
       concat_ws(' ', p.firstname, p.lastname) AS patient_name,   -- שם מלא. concat_ws מתעלם מ־NULL
       d.doctorid, concat_ws(' ', d.firstname, d.lastname) AS doctor_name, d.specialty AS doctor_specialty,
       tt.testcode, tt.testname, tt.category, o.priority, o.orderedat, l.completedat, r.resultedat,
       r.numericvalue, r.textvalue,
       coalesce(r.unit, tt.defaultunit) AS unit,       -- אם אין יחידה בתוצאה, לוקחים את ברירת המחדל של סוג הבדיקה
       r.isabnormal,
       round(extract(epoch FROM (r.resultedat - o.orderedat)) / 3600, 1) AS turnaround_hours,   -- זמן מענה: הפרש בשניות חלקי 3600 = שעות
       coalesce(a.open_alerts, 0) AS open_alerts       -- מספר התראות פתוחות. 0 אם אין
FROM testresult r JOIN labtest l USING (labtestid)     -- תוצאה → בדיקה
JOIN testorder o USING (orderid)                       -- בדיקה → הזמנה
JOIN patient p USING (patientid)                       -- הזמנה → מטופל
JOIN doctor d USING (doctorid)                         -- הזמנה → רופא
JOIN testtype tt USING (testtypeid)                    -- בדיקה → סוג בדיקה
LEFT JOIN (SELECT resultid, count(*) AS open_alerts FROM labalert WHERE status = 'Open' GROUP BY resultid) a
    USING (resultid);                                  -- סופרים קודם התראות פתוחות לכל תוצאה, ואז מצרפים.
                                                       -- LEFT, כדי לא לאבד תוצאות בלי התראה. ספירה מראש מונעת הכפלת שורות
COMMENT ON VIEW v_lab_results_overview IS 'תוצאות מעבדה, זמן תגובה והתראות פתוחות';   -- תיעוד בתוך הקטלוג
```

**`SELECT * FROM v_lab_results_overview ORDER BY resultid LIMIT 10;` ב־pgAdmin** ([כל 10 השורות כטבלה](audit/views_output.md#lab-view-10-results)):

![10 רשומות ממבט המעבדה](screenshots/views/view-1.jpg)

מבט העזר `v_lab_monthly_stats` מסכם את המבט הזה לפי חודש וקטגוריה:

```sql
CREATE OR REPLACE VIEW v_lab_monthly_stats AS
SELECT date_trunc('month', resultedat)::date AS month, category, count(*) AS results,   -- חותכים את התאריך לתחילת החודש
       round(avg(turnaround_hours), 2) AS avg_hours,   -- זמן מענה ממוצע
       round(100.0 * count(*) FILTER (WHERE isabnormal) / count(*), 2) AS abnormal_pct   -- אחוז חריגות. FILTER סופר רק שורות שעונות לתנאי
FROM v_lab_results_overview GROUP BY 1, 2;             -- 1, 2 = העמודה הראשונה והשנייה ב־SELECT
```

### 8.2 v_pharmacy_prescriptions — מבט בית המרקחת

```sql
CREATE OR REPLACE VIEW v_pharmacy_prescriptions AS
SELECT pr.prescriptioncode, pr.dateissued, pr.status AS prescription_status, pr.urgencystatus,
       pr.quantityrequested, pr.doseinstructions,
       p.patientid, p.idnumber AS patient_idnumber, concat_ws(' ',p.firstname,p.lastname) AS patient_name,
       w.wardid, w.wardtype, w.floor,                  -- פרטי המחלקה
       d.doctorid, concat_ws(' ',d.firstname,d.lastname) AS doctor_name, d.specialty,
       m.medicationcode, m.medname, m.dosage, m.form,
       CASE WHEN s.medicationcode IS NOT NULL THEN 'Special'     -- משחזרים את הירושה: באיזו טבלת תת־סוג התרופה מופיעה
            WHEN f.medicationcode IS NOT NULL THEN 'Fridge'
            WHEN g.medicationcode IS NOT NULL THEN 'Regular' ELSE 'Unclassified' END AS medication_type,
       mw.quantityinstock, mw.minimumthreshold, mw.expirationdate,   -- מצב המלאי ותוקף האצווה
       ds.dispenseid, ds.dispensedate, ds.dispensestatus, ds.quantitydispensed,
       ds.dispensedate - pr.dateissued AS days_to_dispense,   -- חיסור תאריכים ב־PostgreSQL נותן מספר ימים
       ds.dispensedate < pr.dateissued AS date_anomaly        -- true אם הניפוק לפני המרשם, כלומר נתון חריג
FROM prescription pr JOIN patient p USING (patientid)
LEFT JOIN ward w USING (wardid)                        -- LEFT: לא לכל מטופל יש מחלקה
JOIN doctor d USING (doctorid) JOIN medication m USING (medicationcode)
JOIN medwarehouse mw USING (inventoryid)               -- תרופה → פריט המלאי שלה
LEFT JOIN dispensing ds USING (dispenseid)             -- LEFT: לא כל מרשם נופק
LEFT JOIN specialmed s ON s.medicationcode = m.medicationcode   -- שלושה LEFT JOIN לתתי־הסוגים.
LEFT JOIN fridgemed f ON f.medicationcode = m.medicationcode    -- רק אחד מהם יחזיר שורה, כי הירושה זרה
LEFT JOIN regularmed g ON g.medicationcode = m.medicationcode;
COMMENT ON VIEW v_pharmacy_prescriptions IS 'מרשמים, מלאי, ניפוק וסימון תאריכים חריגים';
```

**`SELECT * FROM v_pharmacy_prescriptions ORDER BY prescriptioncode LIMIT 10;` ב־pgAdmin** ([כל 10 השורות כטבלה](audit/views_output.md#pharmacy-view-10-prescriptions)):

![10 רשומות ממבט בית המרקחת](screenshots/views/view-2.jpg)

מבט העזר `v_ward_month_pharmacy_stats`:

```sql
CREATE OR REPLACE VIEW v_ward_month_pharmacy_stats AS
SELECT date_trunc('month', dateissued)::date AS month, wardtype, medication_type, count(*) AS prescriptions,
       round(100.0 * count(*) FILTER (WHERE dispensestatus = 'Completed') / count(*), 2) AS completed_pct,   -- אחוז ניפוקים שהושלמו
       round(avg(days_to_dispense) FILTER (WHERE NOT date_anomaly), 2) AS avg_days   -- ממוצע ימים לניפוק, בלי השורות החריגות
FROM v_pharmacy_prescriptions GROUP BY 1, 2, 3;        -- מבט על מבט
```

### 8.3 v_medication_monitoring_compliance — מבט חוצה אגפים

```sql
-- שורה לכל בדיקה נדרשת לכל מרשם זכאי. התוצאה הראשונה בתוך החלון קובעת את העמידה
CREATE OR REPLACE VIEW v_medication_monitoring_compliance AS
SELECT pr.prescriptioncode, pr.patientid, concat_ws(' ',p.firstname,p.lastname) AS patient_name,
       w.wardtype, a.ingredientname, pr.status AS prescription_status, pr.dateissued,
       t.testcode,
       pr.dateissued + rule.maxdaysafterprescription AS due_date,   -- המועד האחרון לבדיקה: תאריך + מספר ימים
       res.resultid, res.resultedat,
       res.resultedat::date - pr.dateissued AS days_to_result,      -- כמה ימים עברו עד התוצאה
       res.isabnormal,
       CASE WHEN pr.dateissued > DATE '2026-12-01' THEN 'Future'    -- מרשם אחרי תאריך הייחוס
            WHEN res.resultid IS NOT NULL THEN 'Completed'          -- יש תוצאה בחלון
            WHEN pr.dateissued + rule.maxdaysafterprescription < DATE '2026-12-01' THEN 'Overdue'   -- אין תוצאה והמועד עבר
            ELSE 'Pending' END AS monitoring_status                 -- אין תוצאה, אבל המועד עוד לא עבר
FROM prescription pr JOIN patient p USING (patientid) LEFT JOIN ward w USING (wardid)
JOIN medication m USING (medicationcode)               -- מרשם → תרופה
JOIN activeingredient a USING (ingredientid)           -- תרופה → חומר פעיל
JOIN monitoringrule rule ON rule.ingredientid = a.ingredientid   -- חומר פעיל → כל כללי הניטור שלו (שורה לכל כלל)
JOIN testtype t USING (testtypeid)                     -- כלל → סוג הבדיקה הנדרש
LEFT JOIN LATERAL (                                    -- לכל שורה: מחפשים את התוצאה הראשונה שעונה על הכלל
    SELECT r.resultid, r.resultedat, r.isabnormal
    FROM testorder o JOIN labtest l USING (orderid) JOIN testresult r USING (labtestid)
    WHERE o.prescriptioncode = pr.prescriptioncode AND o.patientid = pr.patientid   -- הזמנה של אותו מרשם ואותו מטופל
      AND l.testtypeid = rule.testtypeid AND r.resultedat >= pr.dateissued          -- הבדיקה הנכונה, אחרי המרשם
      AND r.resultedat < pr.dateissued + rule.maxdaysafterprescription + 1         -- ובתוך החלון
      AND r.resultedat < DATE '2026-12-02'                                          -- ועד תאריך הייחוס
    ORDER BY r.resultedat, r.resultid LIMIT 1          -- רק הראשונה
) res ON true                                          -- LEFT ... ON true: שומרים את השורה גם אם אין תוצאה
WHERE pr.status IN ('Active', 'Completed');            -- רק מרשמים רלוונטיים לניטור
COMMENT ON VIEW v_medication_monitoring_compliance IS 'הדגמת לימוד של ניטור תרופתי חוצה אגפים';
```

**`SELECT * FROM v_medication_monitoring_compliance ORDER BY prescriptioncode, testcode LIMIT 10;` ב־pgAdmin** ([כל 10 השורות כטבלה](audit/views_output.md#monitoring-view-10-obligations)):

![10 רשומות ממבט הניטור](screenshots/views/view-3.jpg)

**למה LATERAL ולא JOIN רגיל:** תת־שאילתה רגילה ב־FROM לא יכולה להשתמש בעמודות של טבלאות אחרות באותו FROM. LATERAL מאפשר לה לראות את `pr` ו־`rule` של השורה הנוכחית, ולכן אפשר "לכל דרישה, התוצאה הראשונה". המחיר: תת־השאילתה רצה פעם לכל שורה. שליפת 10 רשומות מהמבט לוקחת 15 ms, כי PostgreSQL עוצר אחרי השורות הראשונות. שאילתות 3.1 ו־3.2 צריכות לעבור על כל הדרישות כדי לסכם או לסנן, ולכן לוקחות כשנייה. מבט ממומש (בונוס B6) הוא הדרך לקצר את זה.

**האם אפשר לעדכן דרך המבטים האלה?** לא. ב־PostgreSQL מבט ניתן לעדכון אוטומטי רק אם הוא מבוסס על טבלה אחת, בלי JOIN, GROUP BY, DISTINCT או פונקציות צבירה. המבטים שלנו מצרפים כמה טבלאות, ולכן הם לקריאה בלבד. בבונוס B5 יש מבט פשוט על טבלה אחת עם `WITH CHECK OPTION`, שכן מאפשר עדכון.

---

## 9. השאילתות על המבטים

[הקוד המקורי](ViewQueries.sql) · [הפלט המלא, 10 שורות לכל שאילתה וזמני ריצה](audit/views_output.md).

| שאילתה | צילום | שורות | זמן |
|---|---|---:|---:|
| מבט המעבדה, 10 רשומות | [view-1](screenshots/views/view-1.jpg) | 10 | 24 ms |
| 1.1 לוח חודשי של המעבדה | [query-1-1](screenshots/views/query-1-1.jpg) | 10 | 46 ms |
| 1.2 רופאים עם הכי הרבה חריגות | [query-1-2](screenshots/views/query-1-2.jpg) | 5 | 40 ms |
| מבט בית המרקחת, 10 רשומות | [view-2](screenshots/views/view-2.jpg) | 10 | 30 ms |
| 2.1 ניפוק לפי חודש, מחלקה וסוג תרופה | [query-2-1](screenshots/views/query-2-1.jpg) | 10 | 147 ms |
| 2.2 מרשמים בסיכון מלאי או תוקף | [query-2-2](screenshots/views/query-2-2.jpg) | 10 | 16 ms |
| מבט הניטור, 10 רשומות | [view-3](screenshots/views/view-3.jpg) | 10 | 15 ms |
| 3.1 עמידה בניטור | [query-3-1](screenshots/views/query-3-1.jpg) | 10 | 1.33 s |
| 3.2 תוצאות ניטור חריגות | [query-3-2](screenshots/views/query-3-2.jpg) | 10 | 1.08 s |

### 9.1 שאילתה 1.1 — לוח חודשי של המעבדה

**השאלה העסקית:** כמה תוצאות היו בכל חודש ובכל קטגוריה, מה זמן המענה הממוצע, ומה אחוז החריגות?

```sql
SELECT * FROM v_lab_monthly_stats        -- כל העבודה נעשית במבט העזר: date_trunc, avg, FILTER
ORDER BY month DESC, category            -- החודשים האחרונים קודם
LIMIT 10;
```

**הפלט ב־pgAdmin:**

![פלט שאילתה 1.1](screenshots/views/query-1-1.jpg)

### 9.2 שאילתה 1.2 — חמשת הרופאים עם הכי הרבה חריגות פתוחות ברבעון האחרון

**השאלה העסקית:** אילו רופאים צריכים לטפל בהכי הרבה תוצאות חריגות שעדיין יש עליהן התראה פתוחה, ובאיזו קטגוריה הבעיה העיקרית שלהם?

```sql
WITH period AS (                                       -- CTE 1: הרבעון האחרון שיש בו תוצאות
    SELECT date_trunc('quarter', max(resultedat)) AS quarter
    FROM v_lab_results_overview WHERE resultedat < DATE '2026-12-02'   -- עד תאריך הייחוס
), counts AS (                                         -- CTE 2: לכל רופא ולכל קטגוריה, כמה תוצאות חריגות עם התראה פתוחה
    SELECT doctorid, doctor_name, doctor_specialty, category, count(*) AS category_results
    FROM v_lab_results_overview CROSS JOIN period     -- CROSS JOIN לשורה אחת: מצרף את הרבעון לכל שורה
    WHERE isabnormal AND open_alerts > 0 AND resultedat >= quarter
      AND resultedat < least(quarter + interval '3 months', DATE '2026-12-02')   -- בתוך הרבעון ועד תאריך הייחוס
    GROUP BY 1, 2, 3, 4
), ranked AS (                                         -- CTE 3: פונקציות חלון
    SELECT *, sum(category_results) OVER (PARTITION BY doctorid) AS results,   -- סך החריגות של הרופא, בלי לצמצם שורות
           row_number() OVER (PARTITION BY doctorid ORDER BY category_results DESC, category) AS rank   -- דירוג הקטגוריות של כל רופא
    FROM counts
)
SELECT doctor_name, doctor_specialty, category AS leading_category, results
FROM ranked WHERE rank = 1                             -- שורה אחת לרופא: הקטגוריה המובילה
ORDER BY results DESC, doctorid LIMIT 5;               -- חמשת הרופאים עם הכי הרבה
```

**הפלט ב־pgAdmin:**

![פלט שאילתה 1.2](screenshots/views/query-1-2.jpg)

**למה פונקציית חלון ולא GROUP BY:** `GROUP BY doctorid` היה מאבד את הקטגוריה. `sum() OVER (PARTITION BY doctorid)` מחשב סכום לרופא אבל משאיר שורה לכל קטגוריה, ואז `row_number()` בוחר את המובילה.

### 9.3 שאילתה 2.1 — ניפוק לפי חודש, מחלקה וסוג תרופה ב־2026

**השאלה העסקית:** בכל חודש, בכל סוג מחלקה ובכל סוג תרופה: כמה מרשמים היו, איזה אחוז מהם נופק עד הסוף, ותוך כמה ימים בממוצע? השאילתה מצרפת ומקבצת את המרשמים של שנה שלמה, ולכן נמדדה ב־147 ms, יותר משליפת 10 שורות. זו מדידה יחידה, ולא השוואת ביצועים.

```sql
SELECT * FROM v_ward_month_pharmacy_stats              -- מבט על מבט: הסיכום נעשה ב־v_ward_month_pharmacy_stats
WHERE month >= DATE '2026-01-01' AND month < DATE '2027-01-01'   -- טווח חצי פתוח: מתאים לאינדקס יותר מ־extract(year)
ORDER BY month DESC, wardtype, medication_type LIMIT 10;
```

**הפלט ב־pgAdmin:**

![פלט שאילתה 2.1](screenshots/views/query-2-1.jpg)

### 9.4 שאילתה 2.2 — מרשמים פעילים בסיכון מלאי או תוקף

**השאלה העסקית:** אילו מרשמים פעילים עלולים לא להיות מנופקים, כי האצווה פגה תוך 90 יום או שהמלאי מתחת לסף?

```sql
SELECT prescriptioncode, patient_name, wardtype, medname, expirationdate, quantityinstock, minimumthreshold
FROM v_pharmacy_prescriptions WHERE prescription_status = 'Active'
  AND dateissued <= DATE '2026-12-01'                  -- לא מרשמים מהעתיד
  AND (expirationdate BETWEEN DATE '2026-12-01' AND DATE '2026-12-01' + 90   -- date + מספר = תאריך אחרי מספר ימים
       OR quantityinstock < minimumthreshold)          -- או מלאי מתחת לסף המינימום
ORDER BY expirationdate, prescriptioncode LIMIT 10;   -- הדחופים ביותר קודם
```

**הפלט ב־pgAdmin:**

![פלט שאילתה 2.2](screenshots/views/query-2-2.jpg)

### 9.5 שאילתה 3.1 — עמידה בניטור לפי מחלקה וחומר פעיל

```sql
SELECT wardtype, ingredientname, count(*) AS obligations,
       round(100.0 * count(*) FILTER (WHERE monitoring_status = 'Completed') / count(*), 2) AS compliance_pct   -- אחוז שהושלמו
FROM v_medication_monitoring_compliance
WHERE monitoring_status IN ('Completed','Overdue')     -- רק דרישות שהושלמו או שמועדן עבר. Pending ו־Future עוד לא נמדדות
GROUP BY 1, 2 ORDER BY obligations DESC, wardtype, ingredientname LIMIT 10;
```

**הפלט ב־pgAdmin:**

![פלט שאילתה 3.1](screenshots/views/query-3-1.jpg)

### 9.6 שאילתה 3.2 — מרשמים פעילים עם תוצאת ניטור חריגה והתראה פתוחה

```sql
SELECT v.prescriptioncode, v.patient_name, v.ingredientname, v.testcode, v.resultedat, a.severity
FROM v_medication_monitoring_compliance v
JOIN labalert a ON a.resultid = v.resultid AND a.status = 'Open'   -- צירוף מבט לטבלה: רק תוצאות עם התראה פתוחה
WHERE v.prescription_status = 'Active' AND v.isabnormal
ORDER BY v.resultedat DESC, v.prescriptioncode, v.testcode, a.alertid LIMIT 10;   -- החדשים קודם
```

**הפלט ב־pgAdmin:**

![פלט שאילתה 3.2](screenshots/views/query-3-2.jpg)

**שאילתות תרגול שנבדקו על הבסיס המשוחזר** (טובות לשאלה "תכתבי עכשיו שאילתה על המבט"):

```sql
-- מרשמים ב־2026 לפי מחלקה, עם ממוצע ימים לניפוק. תוצאה: Cardiology מובילה עם 1,453 מרשמים, ממוצע 132.4 ימים
SELECT wardtype, count(*) AS prescriptions,
       round(avg(days_to_dispense) FILTER (WHERE NOT date_anomaly), 1) AS avg_days
FROM v_pharmacy_prescriptions
WHERE extract(year FROM dateissued) = 2026 AND wardtype IS NOT NULL
GROUP BY wardtype ORDER BY prescriptions DESC LIMIT 5;

-- חמשת החומרים עם הכי הרבה בדיקות ניטור שמועדן עבר. תוצאה: simvastatin מוביל עם 732
SELECT ingredientname, count(*) AS overdue
FROM v_medication_monitoring_compliance
WHERE monitoring_status = 'Overdue'
GROUP BY ingredientname ORDER BY overdue DESC LIMIT 5;

-- שני המבטים יחד: מטופלים עם מרשמים וגם תוצאות מעבדה. מוכיח שהאינטגרציה עובדת.
-- תוצאה: Shira Yitzhaki מובילה עם 52 מרשמים ו־24 תוצאות
-- count(DISTINCT) חשוב כאן: הצירוף יוצר שורה לכל זוג מרשם־תוצאה, ובלי DISTINCT המספרים היו מוכפלים
SELECT pr.patient_name, count(DISTINCT pr.prescriptioncode) AS prescriptions,
       count(DISTINCT lr.resultid) AS lab_results
FROM v_pharmacy_prescriptions pr
JOIN v_lab_results_overview lr USING (patientid)
GROUP BY pr.patientid, pr.patient_name
ORDER BY lab_results DESC LIMIT 5;
```

---

## 10. שאילתות שלב ב על הבסיס המשולב

**הדרישה:** להריץ את השאילתות מהשלב הקודם על הבסיס המשולב ולוודא שהן עדיין עובדות.

- **המעבדה.** אותו `Queries.sql` משלב ב׳ רץ בלי אף שינוי, פעם על גיבוי שלב ב׳ ופעם על הבסיס המשולב (`.\stage-c.ps1 replay`). [השוואה לפני ואחרי](stage_b_rerun/lab_before_after.md).
- **בית המרקחת.** 19 שימושים ב־`p.ID` הוחלפו, כי המפתח של המטופל השתנה מתעודת זהות למפתח מספרי. כל שינוי מסומן `-- INTEGRATION CHANGE`. [ההשוואה המלאה](stage_b_rerun/pharmacy_queries.diff) · [התוצאות](stage_b_rerun/pharmacy_output.md).
- **UPDATE ו־DELETE.** קובץ בית המרקחת רץ בתוך `BEGIN … ROLLBACK` ([העטיפה](stage_b_rerun/run_pharmacy_queries_safely.sql)). פעולות השינוי נבדקות, אבל לא משנות את הבסיס, ולכן טביעות האצבע נשארות קבועות.
- **הסתייגות.** שאילתה S9 של בית המרקחת תלויה בתאריך ההרצה, ולכן התוצאה שלה משתנה מיום ליום.

**דוגמה לתיקון: שאילתה S1, צורה A** (מתוך [ההשוואה](stage_b_rerun/pharmacy_queries.diff); `-` השורה המקורית, `+` השורה אחרי האינטגרציה):

```diff
 -- S1 - Form A
-SELECT p.ID, p.FirstName, p.LastName, w.WardType,
+SELECT p.IDNumber AS ID, p.FirstName, p.LastName, w.WardType, -- INTEGRATION CHANGE
        COUNT(*) AS prescriptions_count
 FROM PATIENT p
 JOIN WARD w          ON p.WardID = w.WardID
-JOIN PRESCRIPTION pr ON pr.PatientID = p.ID
+JOIN PRESCRIPTION pr ON pr.PatientID = p.PatientID -- INTEGRATION CHANGE
 JOIN SPECIALMED s    ON s.MedicationCode = pr.MedicationCode
 WHERE EXTRACT(YEAR FROM pr.DateIssued) = 2026
-GROUP BY p.ID, p.FirstName, p.LastName, w.WardType
+GROUP BY p.PatientID, p.FirstName, p.LastName, w.WardType -- INTEGRATION CHANGE
 ORDER BY prescriptions_count DESC, p.LastName;
```

- **שורת ה־SELECT:** העמודה `ID` כבר לא קיימת ב־patient. מציגים את `IDNumber` בשם `ID`, כך שהפלט נראה בדיוק כמו בשלב ב׳.
- **שורת ה־JOIN:** `prescription.patientid` מצביע עכשיו על המפתח המספרי `patientid`, ולא על תעודת הזהות.
- **שורת ה־GROUP BY:** מקבצים לפי המפתח, כדי ששני מטופלים עם אותו שם לא יאוחדו לשורה אחת.

**תוצאות המעבדה לפני ואחרי:**

| שאילתה | שורות לפני | שורות אחרי | זמן לפני | זמן אחרי |
|---|---:|---:|---:|---:|
| Q1A | 600 | 2,207 | 54 ms | 46 ms |
| Q1B | 600 | 2,207 | 5.4 s | 22.1 s |
| Q2A | 327 | 533 | 167 ms | 68 ms |
| Q2B | 327 | 533 | 12.4 s | 18.4 s |
| Q3A | 3,000 | 3,480 | 96 ms | 56 ms |
| Q3B | 3,000 | 3,480 | 49 ms | 65 ms |
| Q4A / Q4B | 20 | 20 | 35 / 32 ms | 42 / 39 ms |
| Q5 | 588 | 1,040 | 12 ms | 18 ms |
| Q6 | 400 | 400 | 30 ms | 34 ms |
| Q7 | 1,000 | 1,083 | 14 ms | 19 ms |
| Q8 | 234 | 345 | 8 ms | 16 ms |

**איך מסבירים את השינויים:** מספר השורות גדל כי נוספו 500 מטופלים, 500 רופאים, והזמנות ובדיקות של שכבת הניטור. זו התוצאה הצפויה. צורה B של Q1 ושל Q2 היא הצורה הפחות יעילה משלב ב׳, עם תתי־שאילתות מתואמות שרצות פעם לכל שורה. לכן היא האטה עוד יותר כשהנתונים גדלו (מ־5.4 ל־22 שניות), בזמן שצורה A, עם JOIN ו־GROUP BY, נשארה סביב 50 ms. המדידות הן הרצה אחת, ולכן הבדלים של כמה מילישניות הם רעש.

---

## 11. גיבוי, שחזור ואימות

### 11.1 הגיבוי

```powershell
# בתוך קונטיינר ה־db (הפעולה backup ב־stage-c.ps1)
pg_dump -O -x -Fc -d hospital_integrated -f /build/backup3.dump   # Custom: דחוס, משוחזר ב־pg_restore או ב־pgAdmin
pg_dump -O -x -Fp -d hospital_integrated -f /build/backup3.sql    # Plain: קובץ SQL רגיל שאדם יכול לקרוא, משוחזר ב־psql
# -O: בלי פקודות בעלות (OWNER), כדי שהגיבוי ייטען אצל כל משתמש
# -x: בלי הרשאות (GRANT/REVOKE)
```

| קובץ | גודל | שחזור | מתי עדיף |
|---|---|---|---|
| `backup3.dump` | 1.4 MB | `pg_restore`, או Restore ב־pgAdmin | דחוס, מאפשר שחזור חלקי של טבלה אחת ושחזור מקבילי (`-j`) |
| `backup3.sql` | 9.1 MB | `psql -f` | קריא, אפשר לפתוח ולבדוק, עובד גם בלי pg_restore |

[טביעות SHA-256 של שני הקבצים](audit/backup3_sha256.txt).

### 11.2 איפה שוחזר ומה נבדק

| שחזור | איפה | תוצאה | ראיה |
|---|---|---|---|
| Custom בשורת פקודה | מחשב של נועה | 31/31, טביעות זהות | [יומן](audit/restore_test.log) |
| SQL בשורת פקודה | מחשב של נועה | 31/31, טביעות זהות | [יומן](audit/restore_plain_verify.log) |
| Custom ב־pgAdmin 9.19 | מחשב של נועה | 31/31, טביעות זהות | [צילום](screenshots/pgadmin/restore.jpg) · [ספירות](screenshots/pgadmin/counts.jpg) |
| בנייה מחדש מאפס, ו־Custom בשורת פקודה | מחשב של מוריה | 31/31, טביעות זהות לשל נועה | [ראיות](audit/partner/README.md) · [צילום](screenshots/partner/03-fingerprint.png) |
| Custom ב־pgAdmin 9.18 | מחשב של מוריה | Successfully completed, 20,000 מרשמים, 3,500 מטופלים | [צילום](screenshots/partner/04-pgadmin-restore.png) · [ספירות](screenshots/partner/05-pgadmin-counts.png) |

### 11.3 Verify.sql — 31 בדיקות

```sql
\echo 'Checking restored records, staged-schema cleanup and view coverage'
CREATE TEMP TABLE verification_assertion (check_name text PRIMARY KEY, ok boolean NOT NULL CHECK (ok));
-- כל בדיקה היא שורה: שם הבדיקה ותוצאה בוליאנית. אם תוצאה אחת היא false, ה־CHECK נכשל וכל הקובץ נכשל
INSERT INTO verification_assertion VALUES
 -- סכמת הביניים
 ('pharmacy schema removed', NOT EXISTS (SELECT 1 FROM pg_namespace WHERE nspname = 'pharmacy')),   -- נמחקה בסוף Integrate.sql
 -- טבלאות משותפות
 ('patients', (SELECT count(*) = 3500 FROM patient)),                                    -- 3,000 מהמעבדה + 500 מבית המרקחת
 ('doctors', (SELECT count(*) = 1000 FROM doctor)),                                      -- 500 + 500
 ('pharmacy patients', (SELECT count(*) = 500 FROM patient WHERE wardid IS NOT NULL)),   -- רק למטופלי בית המרקחת יש מחלקה
 ('pharmacy doctors', (SELECT count(*) = 500 FROM doctor WHERE nationalid IS NOT NULL)), -- רק לרופאי בית המרקחת יש nationalid
 ('prescriptions', (SELECT count(*) = 20000 FROM prescription WHERE patientid IS NOT NULL AND doctorid IS NOT NULL)),   -- כל המרשמים ממופים
 -- טבלאות בית המרקחת שהועברו: אף שורה לא אבדה
 ('dispensing', (SELECT count(*) = 20000 FROM dispensing)),
 ('drawn_from', (SELECT count(*) = 500 FROM drawn_from)),
 ('fridgemed', (SELECT count(*) = 150 FROM fridgemed)),
 ('specialmed', (SELECT count(*) = 150 FROM specialmed)),
 ('regularmed', (SELECT count(*) = 200 FROM regularmed)),                                -- 200 + 150 + 150 = 500 תרופות
 ('ward', (SELECT count(*) = 20 FROM ward)),
 ('medwarehouse', (SELECT count(*) = 500 FROM medwarehouse)),
 ('medication', (SELECT count(*) = 500 FROM medication WHERE ingredientid IS NOT NULL)), -- כל תרופה מחוברת לחומר פעיל
 -- טבלאות המעבדה
 ('testtype', (SELECT count(*) = 500 FROM testtype)),
 ('labtechnician', (SELECT count(*) = 500 FROM labtechnician)),
 ('testorder', (SELECT count(*) BETWEEN 1000 AND 2500 FROM testorder WHERE prescriptioncode IS NOT NULL)   -- הזמנות ניטור בטווח סביר
           AND (SELECT count(*) = 5000 FROM testorder WHERE prescriptioncode IS NULL)),                   -- 5,000 ההזמנות המקוריות לא נגעו
 ('labtest', (SELECT count(*) > 30000 FROM labtest)),                                    -- גדל מעבר למקור
 ('testresult', (SELECT count(*) > 24000 FROM testresult)),
 ('labalert', (SELECT count(*) > 3157 FROM labalert)),
 -- שכבת הניטור
 ('ingredient catalog', (SELECT count(*) = 28 FROM activeingredient)),
 ('monitoring rules', (SELECT count(*) = 29 FROM monitoringrule)),
 ('public RxNorm identifiers', (SELECT count(*) = 28 FROM activeingredient WHERE rxcui IS NOT NULL)),   -- בונוס B3
 ('public LOINC mappings', (SELECT count(*) = 20 FROM testtype WHERE loinccode IS NOT NULL)),
 -- שלמות
 ('foreign keys', (SELECT count(*) >= 21 AND bool_and(convalidated) FROM pg_constraint
                   WHERE contype = 'f' AND connamespace = 'public'::regnamespace)),     -- לפחות 21 FK, וכולם אומתו על הנתונים
 -- מבטים
 ('laboratory view', (SELECT count(*) FROM v_lab_results_overview) = (SELECT count(*) FROM testresult)),   -- המבט לא מאבד ולא מכפיל שורות
 ('pharmacy view', (SELECT count(*) = 20000 FROM v_pharmacy_prescriptions)),            -- שורה לכל מרשם
 ('monitoring view', (SELECT count(DISTINCT monitoring_status) >= 3 FROM v_medication_monitoring_compliance)),   -- יש לפחות 3 סטטוסים שונים
 -- כללים עסקיים
 ('license conflicts', (SELECT count(*) = 2 FROM integration_audit.conflict_log)),      -- בדיוק שתי התנגשויות רישיון
 ('monitoring subject', NOT EXISTS (                                                     -- הזמנת ניטור שייכת לאותו מטופל ורופא כמו המרשם
      SELECT 1 FROM testorder o JOIN prescription p USING (prescriptioncode)
      WHERE o.patientid <> p.patientid OR o.doctorid <> p.doctorid)),
 ('scheduled tests lack results', NOT EXISTS (                                           -- לבדיקה מתוכננת (עתידית) עוד אין תוצאה
      SELECT 1 FROM testorder o JOIN labtest l USING (orderid) JOIN testresult r USING (labtestid)
      WHERE o.prescriptioncode IS NOT NULL AND l.status = 'Scheduled'));
TABLE verification_assertion;   -- TABLE x זה קיצור של SELECT * FROM x: מציג את כל 31 הבדיקות
SELECT 'PASS' AS verification;  -- מגיעים לכאן רק אם כולן עברו
```

[הקובץ המקורי](Verify.sql) · [פלט ההרצה](audit/Verify.sql.log).

### 11.4 fingerprint.sql — טביעת אצבע לכל טבלה

```sql
\pset format unaligned                 -- פלט פשוט בלי מסגרות, כדי שאפשר יהיה להשוות טקסט
\pset tuples_only on                   -- בלי כותרות ובלי שורת סיכום
SET timezone = 'UTC';                  -- אותו אזור זמן בכל מחשב, כדי שתאריכים יודפסו זהה
SET datestyle = 'ISO, YMD';            -- אותו פורמט תאריך
SET intervalstyle = 'postgres';        -- אותו פורמט למשכי זמן
SELECT format(                         -- בונים שאילתת SQL כטקסט, אחת לכל טבלה
  'SELECT %L || ''|'' || count(*) || ''|'' || md5(coalesce(string_agg(row_to_json(t)::text, E''\n'' ORDER BY %s), '''')) FROM %I.%I AS t',
  -- הפלט לכל טבלה: שם|מספר שורות|MD5 של כל השורות כ־JSON, מחוברות בסדר ה־PK
  tbl.relname,                                                             -- %L: שם הטבלה כמחרוזת
  string_agg(format('t.%I', a.attname), ', ' ORDER BY k.ordinality),       -- %s: עמודות ה־PK, למיון קבוע
  ns.nspname, tbl.relname)                                                 -- %I.%I: סכמה וטבלה
FROM pg_constraint c JOIN pg_class tbl ON c.conrelid = tbl.oid            -- כל אילוצי ה־PK
JOIN pg_namespace ns ON ns.oid = tbl.relnamespace
CROSS JOIN LATERAL unnest(c.conkey) WITH ORDINALITY k(attnum, ordinality) -- העמודות של כל PK, בסדרן
JOIN pg_attribute a ON a.attrelid = tbl.oid AND a.attnum = k.attnum
WHERE ns.nspname = 'public' AND c.contype = 'p'                            -- רק טבלאות public עם PK
GROUP BY ns.nspname, tbl.relname ORDER BY tbl.relname
\gexec                                                                     -- \gexec: מריץ כל שאילתה שנבנתה
```

**למה זה הוכחה חזקה:** שינוי של ערך אחד בשורה אחת משנה את ה־MD5 של הטבלה. אם 19 הטביעות זהות בין שני מחשבים, או בין הבסיס לשחזור, הנתונים זהים עד רמת השדה. הסדר נקבע לפי ה־PK, כך שסדר פיזי שונה של השורות לא משנה את התוצאה.

---

## 12. סביבת ההרצה: Docker וסקריפטים

**הבעיה שזה פותר:** הבנייה ידנית כוללת הרבה שלבים, ושתי גרסאות של PostgreSQL (16 לבסיס, 18 לקריאת הגיבוי של בית המרקחת). ב־Docker כל אחד מריץ פקודה אחת ומקבל בדיוק אותה סביבה.

**הרצה מאפס** (מתוך תיקיית שלב ג׳, ב־PowerShell, עם Docker Desktop פתוח):

```powershell
Copy-Item .env.example .env      # יוצרים קובץ הגדרות מקומי מהתבנית
# ממלאים ב־.env את POSTGRES_PASSWORD ו־PGADMIN_DEFAULT_PASSWORD (הקובץ לא עולה ל־Git)
.\stage-c.ps1 rebuild            # בונה את הבסיס המשולב מאפס משני הגיבויים
.\stage-c.ps1 verify             # 31 בדיקות, בסוף PASS
.\stage-c.ps1 replay             # שאילתות שלב ב׳ של שני האגפים, לפני ואחרי
.\stage-c.ps1 restore-test       # גיבוי, שחזור לבסיס ריק והשוואת טביעות
.\stage-c.ps1 up                 # מעלה את PostgreSQL ואת pgAdmin
```

אחרי `up`: PostgreSQL בפורט 55433 ו־pgAdmin ב־`http://localhost:18081`, שניהם רק ב־localhost. הבנייה מחליפה רק בסיסי נתונים ייעודיים בתוך פרויקט ה־Compose של שלב ג׳, ולא נוגעת בשום בסיס אחר. [הוראות למחשב השני](PARTNER_COMPUTER.md) · [יומן הבנייה](audit/pipeline_rebuild.log).

**שתי דרכים שבהן הבנייה רצה בפועל:** במחשב של נועה אותו סקריפט shell רץ מול PostgreSQL 16 נייד של Windows. במחשב של מוריה הוא רץ דרך Docker. בשני המחשבים התקבלה אותה טביעת אצבע, ו־GitHub Actions בונה דרך Docker ומשווה אליה בכל push.

### 12.1 השירותים ב־docker-compose

| שירות | Image | תפקיד |
|---|---|---|
| `db` | postgres:16.16 | הבסיס המשולב. פורט 55433 ב־localhost בלבד. תיקיית שלב ג׳ מחוברת לקריאה בלבד ב־`/stage` |
| `pgadmin` | dpage/pgadmin4 | ממשק גרפי בפורט 18081. השרת "Stage C PostgreSQL" מוגדר מראש |
| `converter` | postgres:18.7 | ממיר את הגיבוי של בית המרקחת ל־SQL (רק pg_restore 18 קורא אותו). רץ רק בבנייה (profile `pipeline`) |
| `pipeline` | postgres:16.16 | מריץ את `build_integrated_db.sh`. מחובר לתיקיית שלב ב׳ כדי לקרוא את גיבוי המעבדה. רץ רק בבנייה |
| `query_lab` | נבנה מקומית | בונוס B7. עולה רק עם `--profile ai` |

הסיסמאות נשמרות בקובץ `.env`, שלא עולה ל־Git. [docker-compose.yml](docker/docker-compose.yml).

### 12.2 stage-c.ps1 — הפעולות

| פקודה | מה היא עושה |
|---|---|
| `.\stage-c.ps1 rebuild` | מעלה את db, מריץ converter ואת pipeline. בונה את הבסיס המשולב מאפס משני הגיבויים |
| `.\stage-c.ps1 verify` | מריץ `Verify.sql` על `hospital_integrated` |
| `.\stage-c.ps1 replay` | מריץ את שאילתות שלב ב׳ של שני האגפים, לפני ואחרי |
| `.\stage-c.ps1 backup` | יוצר את `backup3.dump` ו־`backup3.sql` ומחשב SHA-256 |
| `.\stage-c.ps1 restore-test` | משחזר את `backup3.dump` לבסיס ריק, מריץ Verify, ומשווה טביעות לבסיס המקורי |
| `.\stage-c.ps1 fingerprint -Machine <שם>` | שומר את טביעת האצבע ב־`build/fingerprint_<שם>.txt` |
| `.\stage-c.ps1 up` / `down` | מעלה או מוריד את db ו־pgAdmin |

### 12.3 build_integrated_db.sh שורה אחר שורה

```sh
#!/bin/sh
set -eu                                    # -e: עוצר בשגיאה הראשונה. -u: שגיאה על משתנה שלא הוגדר
stage=${STAGE_DIR:-/stage}                 # תיקיית שלב ג׳ בתוך הקונטיינר
lab=${LAB_DIR:-/lab}                       # תיקיית שלב ב׳ (גיבוי המעבדה)
build=${BUILD_DIR:-/build}                 # תיקיית הפלט
psql_run() { psql -X -v ON_ERROR_STOP=1 "$@"; }   # psql שעוצר בשגיאה הראשונה. -X: בלי קובץ הגדרות אישי

sed '/^SET transaction_timeout = 0;[[:space:]]*$/d' "$build/pharmacy.raw.sql" > "$build/pharmacy.sql"   # מוחק את ההגדרה שלא קיימת ב־16

for db in hospital_integrated pharmacy_source stage_c_lab_baseline; do   # שלושה בסיסים נקיים
    dropdb --if-exists "$db"
    createdb "$db"
done

pg_restore --no-owner --no-privileges --exit-on-error -d hospital_integrated "$lab/backup2.dump"   # המעבדה → הבסיס שיהפוך למשולב
pg_restore --no-owner --no-privileges --exit-on-error -d stage_c_lab_baseline "$lab/backup2.dump"  # עותק נוסף להשוואת שאילתות לפני/אחרי
psql_run -q -d pharmacy_source -f "$build/pharmacy.sql"                  # בית המרקחת → בסיס זמני
pg_dump -s -O -x -d pharmacy_source -f "$build/createTables_pharmacy_current.sql"   # סכמת בית המרקחת (קלט להינדוס לאחור)
pg_dump -s -O -x -d stage_c_lab_baseline -f "$build/createTables_lab_current.sql"   # סכמת המעבדה
psql_run -d pharmacy_source -c 'ALTER SCHEMA public RENAME TO pharmacy'  # בבסיס הזמני: public → pharmacy
pg_dump -O -x -n pharmacy -d pharmacy_source -f "$build/pharmacy_staged.sql"   # מייצאים רק את סכמת pharmacy
psql_run -q -d hospital_integrated -f "$build/pharmacy_staged.sql"       # ומכניסים אותה לבסיס המשולב, ליד public של המעבדה
CDPATH='' cd "$stage"
psql_run -d hospital_integrated -f audit/SourceAudit.sql                 # מדידות על נתוני המקור (פרופיל)
psql_run -d hospital_integrated -f Integrate.sql                         # האינטגרציה
psql_run -d hospital_integrated -f IntegrationData.sql                   # אכלוס שכבת הניטור
psql_run -d hospital_integrated -f bonus/real_data/RealReferenceData.sql # מזהי RxNorm ו־LOINC אמיתיים
psql_run -d hospital_integrated -f Views.sql                             # המבטים, ואחריהם השאילתות עליהם (קריאה בלבד)
psql_run -d hospital_integrated -f Verify.sql                            # 31 הבדיקות
psql_run -q -d hospital_integrated -f fingerprint.sql                    # טביעת האצבע
```

---

## 13. בונוסים

| בונוס | מה זה | למה זה מרשים | ראיה |
|---|---|---|---|
| **B1** שחזור בפקודה אחת בשני מחשבים | `.\stage-c.ps1 rebuild` בונה הכול מאפס ב־Docker | אותה תוצאה בדיוק בשני מחשבים, מוכח בטביעות אצבע | [נועה](audit/fingerprint_noa.txt) · [מוריה](audit/partner/README.md) |
| **B2** מנוע הינדוס לאחור | קוד Python שמפיק את התרשימים מהקטלוג ובודק אותם | האלגוריתם לא רק כתוב, הוא רץ ונבדק | [דוח](reverse_engineering/roundtrip_report.md) |
| **B3** נתוני ייחוס אמיתיים מהאינטרנט | 28 מזהי RxCUI וסיווגי ATC, ו־20 קודי LOINC | מזהים ציבוריים אמיתיים מ־NLM ומ־openFDA, עם תיעוד מקור לכל ערך | [מקורות](bonus/real_data/README.md) |
| **B4** ניטור חוצה אגפים | מרשם → הזמנת בדיקה → תוצאה → התראה | הופך שתי מערכות למערכת אחת | [דוגמה](bonus/monitoring/README.md) |
| **B5** הרשאות דרך מבטים | תפקידים שרואים רק את המבט שלהם, ו־CHECK OPTION | אבטחה ברמת בסיס הנתונים | [פלט](bonus/security/demo.log) |
| **B6** מבט ממומש | 13.7 ms → 0.03 ms | מראה הבנה של ביצועים | [מדידות](bonus/mview/README.md) |
| **B7** מעבדת שאילתות | שאלה בעברית → SQL → תוצאה ותוכנית EXPLAIN | ממשק Streamlit שמריץ רק SQL שנבדק מראש, עם משתמש לקריאה בלבד | [הוראות](bonus/query_lab/README.md) · [צילום](screenshots/query-lab/offline.jpg) |
| **B8** טבלאות זרות (FDW) | שיטה א׳ של המרצה, כהדגמה על שני שרתים | השוואה מעשית בין שיטות האינטגרציה | [הדגמה](bonus/fdw/README.md) |
| **B9** CI ב־GitHub Actions | בכל push שרת של GitHub בונה, בודק ומשחזר | בדיקה אוטומטית בכל שינוי | [workflow](../../.github/workflows/stage-c-integration.yml) |
| **B10** תרשימים ב־GitHub | גרסאות Mermaid שמוצגות ישירות בדוח | הדוח קריא בלי לפתוח קבצים | למעלה בדוח |
| **B11** סרטון האינטגרציה | שמונת השלבים של `Integrate.sql` כאנימציה של 27 שניות | רואים את האינטגרציה קורית, עם המספרים האמיתיים | [GIF](bonus/visual/images/integration-movie.gif) · [MP4](bonus/visual/images/integration-movie.mp4) |
| **B12** חוקר אינטראקטיבי | דף HTML אחד שעובד בלי אינטרנט: סרטון שאפשר לעצור, מפת סכמה לחיצה ותרשימים עם ריחוף | אפשר לפתוח בהגנה ולענות על שאלות מתוך הנתונים | [explorer/index.html](bonus/visual/explorer/index.html) |
| **B13** מסע דרישות הניטור | תרשים Sankey של 10,458 דרישות ניטור: תרופה → בדיקה → תוצאה → התראה | מראה בתמונה אחת למה צריך את שני האגפים יחד | [תמונה](bonus/visual/images/monitoring-sankey.png) |
| **B14** מטופלת אחת, שני אגפים | ציר זמן של מטופלת: מרשמים ותוצאות מעבדה על אותו ציר | הסיפור של מטופלת אחת, שלפני האינטגרציה היה מפוצל בין שני בסיסים | [תמונה](bonus/visual/images/patient-360.png) |
| **B15** מפות חום | מרשמים לפי מחלקה וחודש, ועמידה בניטור לפי מחלקה וחומר פעיל | מוצא איפה הניטור נכשל | [מחלקה × חודש](bonus/visual/images/heatmap-ward-month.png) · [עמידה](bonus/visual/images/heatmap-compliance.png) |
| **B16** גלקסיית האינטגרציה | כל הבסיס המשולב כגרף תלת־ממדי של 5,548 ישויות ו־69,447 קשרים: שתי גלקסיות נפרדות, והגשר שהאינטגרציה בונה ביניהן. Galaxy.sql מוכיח את זה ב־pgAdmin בחיפוש בגרף עם `WITH RECURSIVE` | הוכחה בגרף שלפני האינטגרציה אין אף מסלול בין האגפים ואחריה כל ישות מקושרת נגישה מכל ישות, ומסלול קצר ביותר בין כל שתי ישויות ב־SQL | [דף](bonus/galaxy/galaxy.html) · [SQL](bonus/galaxy/Galaxy.sql) · [GIF](bonus/galaxy/images/galaxy-movie.gif) |

### 13.1 B3 — נתונים אמיתיים

`fetch_reference_data.py` שולף מהממשקים הציבוריים של הספרייה הרפואית הלאומית של ארה״ב (RxNorm, RxClass, Clinical Tables) ומ־openFDA. הפלט נשמר ב־CSV וב־`manifest.json` עם כתובות, זמנים וטביעות SHA-256. הבנייה קוראת את `RealReferenceData.sql` מהמאגר, ולכן היא עובדת גם בלי אינטרנט.

```sql
-- מזהים ציבוריים מאומתים. קוד ATC נשמר רק כשהממשק החזיר סיווג אחד חד־משמעי
BEGIN;
UPDATE activeingredient SET rxcui='6809', atccode='A10BA', atcclassname='Biguanides' WHERE ingredientname='metformin';
--                          ↑ מזהה RxNorm   ↑ קוד ATC      ↑ קבוצת הסיווג              ↑ איזה חומר מעדכנים
UPDATE activeingredient SET rxcui='1191', atccode=NULL, atcclassname=NULL WHERE ingredientname='aspirin';
-- לאספירין יש כמה סיווגי ATC, ולכן הקוד נשאר NULL במקום לנחש
```

### 13.2 B5 — הרשאות דרך מבטים

```sql
-- יוצרים שלושה תפקידים בלי הרשאת התחברות (NOLOGIN), רק אם הם לא קיימים
SELECT format('CREATE ROLE %I NOLOGIN', role_name)
FROM (VALUES ('lab_staff'), ('pharmacy_staff'), ('integration_auditor')) AS wanted(role_name)
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = role_name)
\gexec

GRANT USAGE ON SCHEMA public TO lab_staff, pharmacy_staff, integration_auditor;   -- מותר "להיכנס" לסכמה
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM lab_staff, pharmacy_staff, integration_auditor;   -- אסור לגעת ישירות בטבלאות
GRANT SELECT ON v_lab_results_overview TO lab_staff;            -- צוות המעבדה רואה רק את מבט המעבדה
GRANT SELECT ON v_pharmacy_prescriptions TO pharmacy_staff;     -- צוות בית המרקחת רק את המבט שלו
GRANT SELECT ON v_lab_results_overview, v_pharmacy_prescriptions, v_medication_monitoring_compliance TO integration_auditor;   -- המבקר רואה הכול

CREATE OR REPLACE VIEW v_open_lab_alerts AS                     -- מבט פשוט על טבלה אחת, ולכן אפשר לעדכן דרכו
SELECT alertid, severity, createdat, status FROM labalert WHERE status = 'Open'
WITH LOCAL CHECK OPTION;                                        -- אסור לשנות שורה כך שתצא מתנאי המבט (status חייב להישאר Open)
GRANT SELECT ON v_open_lab_alerts TO lab_staff;                 -- צוות המעבדה רשאי רק לקרוא את המבט הזה
```

**מה ההדגמה ([Demo.sql](bonus/security/Demo.sql)) מראה:**

1. `SET ROLE lab_staff` ואז קריאה מ־`v_lab_results_overview`: מצליחה ומחזירה תוצאה.
2. `has_table_privilege` מחזיר false גם לטבלה `prescription` וגם למבט של בית המרקחת.
3. `SELECT` ישיר מ־`prescription` נכשל בשגיאה 42501 (permission denied).
4. אחרי `RESET ROLE`, בתוך טרנזקציה: עדכון התראה דרך `v_open_lab_alerts` ל־Resolved נכשל בשגיאה 44000 (new row violates check option), כי השורה הייתה יוצאת מתנאי המבט. ואז ROLLBACK.

[הפלט המלא](bonus/security/demo.log).

### 13.3 B6 — מבט ממומש

```sql
BEGIN;                                                          -- הכול בתוך טרנזקציה שמבוטלת בסוף, כדי לא לשנות את הגיבוי
CREATE MATERIALIZED VIEW mv_ward_month_pharmacy_stats AS SELECT * FROM v_ward_month_pharmacy_stats;   -- התוצאה נשמרת על הדיסק
CREATE INDEX ON mv_ward_month_pharmacy_stats(month, wardtype);  -- למבט ממומש אפשר להוסיף אינדקס, למבט רגיל לא
REFRESH MATERIALIZED VIEW mv_ward_month_pharmacy_stats;         -- מחשב מחדש. בלי זה הוא לא רואה שינויים בטבלאות
\echo 'Original view (3 runs)'
SELECT 'EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM v_ward_month_pharmacy_stats WHERE month = DATE ''2026-10-01'''
FROM generate_series(1, 3)                                      -- generate_series מייצר 3 שורות, כלומר 3 עותקים של הפקודה
\gexec                                                          -- \gexec מריץ כל שורה כפקודה: שלוש מדידות של המבט הרגיל
\echo 'Materialized view (3 runs)'
SELECT 'EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM mv_ward_month_pharmacy_stats WHERE month = DATE ''2026-10-01'''
FROM generate_series(1, 3)
\gexec                                                          -- ושלוש מדידות של המבט הממומש
ROLLBACK;                                                       -- המבט הממומש נמחק, הבסיס נשאר זהה לגיבוי
```

| דרך | הרצה 1 | הרצה 2 | הרצה 3 |
|---|---:|---:|---:|
| מבט רגיל | 30.587 ms | 13.831 ms | 13.701 ms |
| מבט ממומש | 0.093 ms | 0.036 ms | 0.027 ms |

**ההסבר:** מבט רגיל הוא שאילתה שמורה, ובכל קריאה הוא מצרף ומסכם 20,000 מרשמים מחדש. מבט ממומש שומר את התוצאה המסוכמת כטבלה עם אינדקס. המחיר: הנתונים בו לא מתעדכנים עד `REFRESH`. ההרצה הראשונה איטית יותר בשתי החלופות, כי הנתונים עוד לא בזיכרון המטמון.

### 13.4 B7 — מעבדת שאילתות

שואלים שאלה בעברית, למשל "אילו מרשמי מטפורמין לא קיבלו בדיקת HbA1c בזמן". היישום מתאים לה אחת מ־12 תבניות SQL שנבדקו מראש, לפי מילות מפתח או בעזרת Gemini (אופציונלי). אחר כך הוא מציג את ה־SQL, הסבר, תוצאה, זמן ריצה ותוכנית EXPLAIN.

**החלטת אבטחה מכוונת:** המודל לא כותב SQL חופשי. הוא רק בוחר מזהה תבנית מרשימה סגורה, ולכן רק SQL שנבדק מגיע לבסיס. היישום רואה רק שלושה מבטים מצומצמים בלי שמות ותעודות זהות, וכל תוצאה מוגבלת ל־200 שורות. מצב ברירת המחדל עובד בלי מודל, וחיבור Gemini ממתין למפתח.

```sql
ALTER ROLE query_lab_reader SET default_transaction_read_only = on;   -- המשתמש של היישום לא יכול לשנות נתונים
ALTER ROLE query_lab_reader SET statement_timeout = '5s';             -- שאילתה ארוכה מ־5 שניות נעצרת
ALTER ROLE query_lab_reader SET search_path = pg_catalog, query_lab;  -- רואה רק את הסכמה query_lab
CREATE OR REPLACE VIEW query_lab.pharmacy AS                          -- מבט מצומצם: בלי שמות ובלי תעודות זהות
SELECT dateissued, wardtype, medname, medication_type, prescription_status, dispensestatus,
       date_anomaly, quantityinstock, minimumthreshold, expirationdate
FROM public.v_pharmacy_prescriptions;
REVOKE ALL ON SCHEMA public FROM query_lab_reader;                    -- אין גישה לטבלאות המקור
```

ניסיון DELETE דרך המשתמש הזה נדחה בשרת. [בדיקות הניתוב](bonus/query_lab/routing_tests.txt) · [הדגמה](bonus/query_lab/DEMO.md).

### 13.5 B8 — טבלאות זרות (FDW)

```sql
CREATE EXTENSION IF NOT EXISTS postgres_fdw;                    -- הרחבה שמאפשרת לקרוא טבלאות משרת PostgreSQL אחר
CREATE SERVER IF NOT EXISTS pharmacy_peer FOREIGN DATA WRAPPER postgres_fdw
  OPTIONS (host :'peer_host', port :'peer_port', dbname 'pharmacy_peer');   -- הגדרת השרת המרוחק
CREATE USER MAPPING IF NOT EXISTS FOR CURRENT_USER SERVER pharmacy_peer
  OPTIONS (user :'peer_user', password :'peer_password');       -- עם איזה משתמש מתחברים אליו
IMPORT FOREIGN SCHEMA public LIMIT TO (patient) FROM SERVER pharmacy_peer INTO pharmacy_remote;   -- יוצר טבלה זרה מקומית שמצביעה על patient המרוחקת

SELECT count(*) AS national_id_overlap                          -- כמה מטופלים משותפים? התוצאה: 0
FROM public.patient l JOIN pharmacy_remote.patient p ON l.idnumber = btrim(p.id);
EXPLAIN (VERBOSE, ANALYZE)                                      -- התוכנית מראה Foreign Scan
SELECT id FROM pharmacy_remote.patient WHERE id = '000000000';  -- ו־Pushdown: ה־WHERE נשלח לשרת המרוחק
```

| שיטה | יתרון | שיקול |
|---|---|---|
| א׳ FDW | הנתונים נשארים במקום, וקוראים אותם ב־SQL משרת אחר | תלוי בזמינות השרת המרוחק ובעלות העברת הנתונים |
| ב׳ Migration | כל הנתונים מקומיים, ואפשר לתכנן מחדש | מעתיקים את כל הנתונים וממפים את כל המבנים |
| ג׳ שינוי טבלאות משוחזרות (שלנו) | שאילתות, אילוצים וגיבויים ממשיכים לעבוד | דורש מיפוי זהיר של ישויות משותפות |

### 13.6 B9 — CI

[ה־workflow](../../.github/workflows/stage-c-integration.yml) רץ בכל push שנוגע בתיקיית שלב ג׳. שרת Ubuntu של GitHub מריץ את בדיקות ה־unittest של ההינדוס לאחור ושל מעבדת השאילתות, ואת `check_diagrams.py`. אחר כך הוא מריץ `rebuild`, `verify`, `replay` ו־`restore-test`, ובסוף משווה את טביעת האצבע שלו ל־`fingerprint_noa.txt`. אם יש הבדל אחד, הבנייה נכשלת. היומנים נשמרים כקובץ מצורף להרצה. התג בראש הדוח מראה את תוצאת ההרצה האחרונה.

### 13.7 B11–B15 — בונוסים חזותיים

![סרטון האינטגרציה](bonus/visual/images/integration-movie.gif)

הסרטון מראה את `Integrate.sql` שלב אחרי שלב: שני בסיסים נפרדים, שחזור לבסיס אחד, העברת תשע טבלאות ב־`ALTER TABLE … SET SCHEMA`, מיזוג מטופלים ורופאים, מיפוי המפתחות של המרשם ושכבת הניטור. הוא נוצר מקוד, לא צולם: פונקציה אחת מציירת SVG לכל רגע, ו־Chrome בלי חלון מצלם 675 פריימים. מאותה פונקציה עובד הסרטון האינטראקטיבי בחוקר.

| | |
|---|---|
| ![Sankey](bonus/visual/images/monitoring-sankey.png) | ![מטופלת אחת](bonus/visual/images/patient-360.png) |
| **B13.** 34.9% מהבדיקות בוצעו בזמן ו־47.6% לא בוצעו. לכל אחת מ־725 התוצאות החריגות נפתחה התראה, ואף אחת לא טופלה | **B14.** Shira Yitzhaki ממחלקת דיאליזה: 19 מרשמים עם חובת ניטור, 24 תוצאות מעבדה, 6 חריגות |
| ![מחלקה × חודש](bonus/visual/images/heatmap-ward-month.png) | ![עמידה בניטור](bonus/visual/images/heatmap-compliance.png) |
| **B15.** קרדיולוגיה וגריאטריה הכי עמוסות | **B15.** עמידה בניטור לפי מחלקה וחומר פעיל, ממוצע 42.3% |

כל המספרים נשלפו מ־`hospital_integrated` בשאילתות SELECT בלבד ([VisualData.sql](bonus/visual/VisualData.sql)). שום קובץ הגשה לא שונה, וטביעות האצבע של הטבלאות זהות לגיבוי. [ההסבר המלא והוראות ההפקה](bonus/visual/README.md).

### 13.8 B16 — גלקסיית האינטגרציה

![גלקסיית האינטגרציה](bonus/galaxy/images/galaxy-movie.gif)

כל ישות בבסיס המשולב היא כוכב וכל קשר הוא קו: 3,500 מטופלים, 1,000 רופאים, 500 סוגי בדיקות, 500 תרופות, 20 מחלקות ו־28 חומרים פעילים. לפני האינטגרציה יש שתי גלקסיות, ואף קו לא עובר ביניהן. אחרי האינטגרציה 13 בדיקות־שער, 28 חומרים פעילים ו־3,464 קשרים חדשים בונים גשר. [galaxy.html](bonus/galaxy/galaxy.html) נפתח בלחיצה כפולה וגם בלי אינטרנט: מסובבים, מעבירים בין לפני לאחרי, ומקבלים מסלול קצר ביותר בין כל שתי ישויות.

[Galaxy.sql](bonus/galaxy/Galaxy.sql) מוכיח את אותו הדבר בשבע שאילתות SELECT להרצה ב־pgAdmin. חיפוש בגרף עם `WITH RECURSIVE` מראה שלפני האינטגרציה מ־Uri Cohen (מעבדה) אפשר להגיע ל־3,620 ישויות ולאף ישות של בית המרקחת, ואחריה לכל 5,168 הישויות המקושרות, בלי יותר מ־6 צעדים. המסלול Uri Cohen → CA Calcium → calcitonin → Calcitonin 2 שהדף מצייר יוצא בדיוק אותו דבר גם ב־SQL. הכול לקריאה בלבד, וטביעות האצבע של הבסיס לא השתנו. [ההסבר המלא](bonus/galaxy/README.md).

---

## 14. שאלות קשות בהגנה

### הינדוס לאחור ותרשימים

**ש: איך יודעים מטבלה בלבד שמדובר בירושה ולא בקשר 1:1 רגיל?**
ת: בשניהם ה־PK של הטבלה הוא גם FK. ירושה מסומנת כשכמה טבלאות מפנות כך לאותו אב, ולכל אחת יש עמודות ייחודיות. אצלנו regularmed, fridgemed ו־specialmed מפנות ל־medication. בדקנו גם בנתונים שכל תרופה נמצאת בדיוק בתת־סוג אחד.

**ש: איך קבעתם שהירושה זרה ומלאה?**
ת: ספרנו לכל תרופה בכמה טבלאות תת־סוג היא מופיעה. כל 500 הופיעו בדיוק באחת: אף אחת לא באפס (מלאה) ואף אחת לא בשתיים (זרה). זו תצפית על הנתונים. הסכמה עצמה לא אוכפת זרות, ולשם כך היה צריך טריגר.

**ש: מה ההבדל בין drawn_from לבין prescription? בשתיהן יש כמה FK.**
ת: ב־drawn_from ה־PK מורכב משני FK, ולכן זה קשר M:N (כלל R3). ב־prescription יש PK עצמאי (`prescriptioncode`), וה־FK הם עמודות רגילות, ולכן זו ישות חזקה עם ארבעה קשרי N:1 (כלל R1).

**ש: למה headnumid הוא מאפיין ולא קשר לרופא, הרי השם מרמז על "ראש מחלקה"?**
ת: בהינדוס לאחור מסיקים קשר רק מאילוץ FK או מראיה בנתונים. אין FK, ואף ערך לא תואם רופא קיים. הוספת FK הייתה נכשלת על הנתונים.

**ש: למה עבדתם מהקטלוג ולא מקובץ ה־createTables שלהם?**
ת: הקטלוג משקף את מה שבאמת קיים אחרי שחזור, כולל אילוצים ואינדקסים שנוספו ב־ALTER בשלב ב׳ שלהם. ה־createTables מתאר רק את המצב ההתחלתי.

**ש: איך ידעתם שהתרשים שלכם נכון?**
ת: הלוך־חזור. ממירים את ה־ERD בחזרה לטבלאות לפי כללי ההמרה, ו־`check_diagrams.py` משווה כל עמודה, טיפוס, PK, FK ו־NULL לקטלוג האמיתי.

**ש: לתתי־הסוגים של MEDICATION אין קשרים משלהם. למה הם ב־ERD?**
ת: כי הם טבלאות קיימות בגיבוי, וההינדוס לאחור משחזר את מה שקיים: PK שהוא FK לאב בשלוש טבלאות הוא ירושה. הם גם בשימוש: שש משאילתות שלב ב׳ של בית המרקחת נשענות עליהם, והמבט שלנו מסווג לפיהם כל מרשם. איחוד שלהם לעמודת סוג היה דורש למחוק טבלאות ולשנות את השאילתות שלהן.

### אינטגרציה

**ש: האם החיבור בין שני האגפים הוא רק דרך הרופא והמטופל?**
ת: לא. יש קשר ישיר חדש, Monitors, בין מרשם להזמנת בדיקה, ושכבת ניטור: ACTIVEINGREDIENT וקשר M:N בשם monitoringrule לסוג הבדיקה. בנתונים אין מטופל משותף לשני המקורות, ולכן Monitors הוא מה שמחבר בפועל נתונים של שני האגפים (פרק 5.1).

**ש: לא יצרתם טבלאות מחדש. אז מאיפה createTables_integrated.sql?**
ת: הוא הופק מהקטלוג של הבסיס המשולב אחרי Integrate.sql, כדי שאפשר יהיה לקרוא את הסכמה ולהשוות אותה ל־ERD. הבסיס עצמו נוצר רק ב־ALTER TABLE על הטבלאות ששוחזרו.


**ש: למה לא לקחתם תעודת זהות כ־PK של המטופל?**
ת: כל טבלאות המעבדה כבר מפנות ל־`patientid`, והחלפה הייתה שוברת עשרות אלפי שורות ואת כל השאילתות. מפתח שלם גם קטן ומהיר יותר בצירופים. תעודת הזהות נשמרה כעמודה עם התאמה.

**ש: מה קורה אם אותו אדם קיים בשני האגפים?**
ת: הקוד מוכן לזה: `UPDATE … FROM` משלים כתובת ומחלקה למי שקיים, ו־`INSERT … WHERE NOT EXISTS` מוסיף רק את מי שחסר. בנתונים בפועל נמצאו 0 חפיפות.

**ש: למה לא איחדתם את שני הרופאים עם אותו מספר רישיון?**
ת: לשניהם תעודות זהות שונות, כלומר אלה שני אנשים. איחוד היה מאבד את המרשמים של אחד מהם. במעבדה הרישיון ייחודי, ולכן השני קיבל סיומת `-D2`, והערך המקורי נשמר ביומן.

**ש: מה קורה אם המיפוי נכשל באמצע?**
ת: הכול רץ בטרנזקציה אחת. בדיקה שנכשלת מכניסה false לטבלה עם `CHECK (ok)`, הפקודה נכשלת, וכל הטרנזקציה מתבטלת. הבסיס נשאר כפי שהיה.

**ש: מה עושה `SET SCHEMA`? האם הנתונים מועתקים?**
ת: לא. זו פעולת קטלוג בלבד: משנים לאיזו סכמה הטבלה שייכת. הנתונים, האינדקסים, האילוצים וה־FK עוברים איתה, ולכן זה מהיר גם בטבלה גדולה.

**ש: למה מחקתם את העמודות הישנות במרשם רק בסוף?**
ת: קודם מילאנו עמודות חדשות, ובדקנו בשתי הצהרות שאין אף מרשם לא ממופה. רק אחרי ההוכחה מחקנו. כך אין מצב ביניים שבו מרשם מאבד את המטופל שלו.

**ש: למה צריך אינדקס על FK? הוא לא נוצר אוטומטית?**
ת: ב־PostgreSQL אינדקס נוצר אוטומטית רק ל־PK ול־UNIQUE, לא ל־FK. בלי אינדקס, צירוף מטופל למרשמים שלו סורק את כל 20,000 המרשמים.

**ש: למה האינדקס על testorder.prescriptioncode חלקי?**
ת: רק 1,857 מתוך 6,857 ההזמנות קשורות למרשם. לשאר יש NULL, ואף שאילתה לא מחפשת אותן לפי מרשם. אינדקס חלקי קטן יותר ומהיר יותר לעדכון.

**ש: למה לא תיקנתם את התאריכים החריגים?**
ת: אלה נתוני מקור של זוג אחר, ואין דרך לדעת מה הערך הנכון. סימנו אותם ב־`date_anomaly` והוצאנו אותם מהממוצעים, כך שהם לא מעוותים את התוצאות.

**ש: האם שכבת הניטור היא נתונים אמיתיים?**
ת: לא. כללי הניטור והתוצאות הם נתוני הוראה מדומים. המזהים RxCUI ו־LOINC אמיתיים. הנתונים דטרמיניסטיים, ולכן כל בנייה נותנת אותה תוצאה.

### מבטים ושאילתות

**ש: אפשר להכניס או לעדכן נתונים דרך המבטים שלכם?**
ת: לא. ב־PostgreSQL מבט ניתן לעדכון אוטומטי רק אם הוא על טבלה אחת, בלי JOIN, GROUP BY, DISTINCT או צבירה. בבונוס B5 יש מבט כזה עם `WITH CHECK OPTION`.

**ש: מה ההבדל בין מבט למבט ממומש?**
ת: מבט רגיל הוא שאילתה שמורה שרצה מחדש בכל קריאה, ולכן הוא תמיד עדכני. מבט ממומש שומר את התוצאה על הדיסק, אפשר לשים עליו אינדקס, והוא מהיר מאוד, אבל לא מתעדכן עד `REFRESH`.

**ש: מה זה LATERAL?**
ת: תת־שאילתה ב־FROM שמותר לה להשתמש בעמודות של טבלאות שלפניה. היא רצה פעם לכל שורה, ולכן היא מתאימה ל"התוצאה הראשונה לכל מרשם". זו גם הסיבה ששאילתות 3.1 ו־3.2 לוקחות כשנייה.

**ש: למה בספירת ההתראות במבט המעבדה יש תת־שאילתה עם GROUP BY, ולא JOIN ישיר ל־labalert?**
ת: JOIN ישיר היה מכפיל את שורת התוצאה לכל התראה. סופרים קודם לכל תוצאה, ואז מצרפים שורה אחת לכל תוצאה. LEFT JOIN שומר גם תוצאות בלי התראה, ו־`coalesce` הופך NULL ל־0.

**ש: מה ההבדל בין `count(*) FILTER (WHERE …)` לבין `WHERE`?**
ת: `WHERE` מסנן את כל השורות לפני הקיבוץ. `FILTER` משפיע רק על פונקציית הצבירה הספציפית. כך באותה שאילתה מקבלים גם סך הכול וגם כמה מתוכן חריגות, ומחשבים אחוז.

**ש: למה ב־2.1 כתבתם טווח תאריכים ולא `extract(year FROM month) = 2026`?**
ת: פונקציה על העמודה מונעת שימוש באינדקס על העמודה. טווח חצי פתוח (`>=` ו־`<`) מאפשר שימוש באינדקס ולא מפספס את היום האחרון.

**ש: למה Q1B נהייתה איטית כל כך אחרי האינטגרציה?**
ת: זו הצורה עם תתי־שאילתות מתואמות, שרצות פעם לכל שורה. העלות שלה גדלה מהר עם כמות הנתונים, ולכן הזמן עלה מ־5.4 ל־22 שניות. צורה A, עם JOIN ו־GROUP BY, נשארה סביב 50 ms.

### גיבוי ושחזור

**ש: מה ההבדל בין שני קובצי הגיבוי?**
ת: `.dump` הוא בפורמט Custom: דחוס, משוחזר ב־pg_restore או ב־pgAdmin, ומאפשר שחזור חלקי ומקבילי. `.sql` הוא טקסט רגיל שאפשר לקרוא, ומשוחזר ב־psql.

**ש: מה עושים `-O` ו־`-x`?**
ת: `-O` משמיט פקודות בעלות, ו־`-x` משמיט הרשאות. כך הגיבוי נטען אצל כל משתמש בלי שגיאות על תפקידים שלא קיימים במחשב אחר.

**ש: איך הוכחתם שהשחזור זהה למקור?**
ת: שתי דרכים. `Verify.sql` בודק 31 תנאים: ספירות, FK, מבטים וכללים עסקיים. טביעת האצבע משווה MD5 של כל התוכן בכל אחת מ־19 הטבלאות. שינוי של ערך אחד היה משנה את הטביעה.

**ש: למה הטביעות זהות גם בין שני מחשבים שונים?**
ת: הבנייה דטרמיניסטית: אין `random()`, הכנסות נעשות ב־`ORDER BY` קבוע, ותאריך הייחוס קבוע. הטביעה עצמה ממיינת לפי PK ומקבעת אזור זמן ופורמט תאריך.

---

## 15. מצב ההגשה

| דרישה של המרצה | איפה | מצב |
|---|---|---|
| DSD של האגף החדש | [diagrams/erdplus-export/pharmacy-DSD.png](diagrams/erdplus-export/pharmacy-DSD.png) | הושלם |
| ERD של האגף החדש בהינדוס לאחור | [diagrams/erdplus-export/pharmacy-ERD.png](diagrams/erdplus-export/pharmacy-ERD.png) | הושלם, ממתין לאישור המרצה |
| אלגוריתם הינדוס לאחור | [reverse_engineering/ALGORITHM.md](reverse_engineering/ALGORITHM.md) ופרק 4 | הושלם |
| ERD משולב והחלטות | [diagrams/erdplus-export/integrated-ERD.png](diagrams/erdplus-export/integrated-ERD.png) ופרק 5 | הושלם, ממתין לאישור המרצה |
| DSD לאחר אינטגרציה | [diagrams/erdplus-export/integrated-DSD.png](diagrams/erdplus-export/integrated-DSD.png) | הושלם |
| שינוי הטבלאות הקיימות ב־ALTER | [Integrate.sql](Integrate.sql) ופרק 6 | הושלם |
| נתונים בכל הטבלאות | [audit/counts.md](audit/counts.md) | הושלם |
| הרצת שאילתות שלב ב׳ | [stage_b_rerun/](stage_b_rerun/) ופרק 10 | הושלם |
| שני מבטים ושתי שאילתות לכל מבט | [Views.sql](Views.sql), [ViewQueries.sql](ViewQueries.sql), פרקים 8–9 | הושלם, עם מבט שלישי |
| backup3 | [backup3.dump](backup3.dump), [backup3.sql](backup3.sql) | הושלם, שוחזר בשני מחשבים |
| דוח | הקובץ הזה | הושלם |
| תשובה לשאלות המרצה על ה־ERD | [createTables_integrated.sql](createTables_integrated.sql), [הסקריפט של בית המרקחת](source_pharmacy/createTables_pharmacy_original.sql), פרקים 4.3 ו־5.1 | נשלח, ממתין לאישור המרצה |
| תג `stage-c-final` | GitHub | ממתין לאישור המרצה |

**מה נשאר:** אישור המרצה על שני ה־ERD, ואחריו יצירת התג:

```powershell
git pull --ff-only
git tag -a stage-c-final -m "Stage C submission: integration and views"
git push origin stage-c-final
```

**המשך הפרויקט.** בשלב ד׳ אפשר להוסיף פרוצדורה שמתזמנת ניטור וטריגר שיוצר התראה. בשלב ה׳ המבטים מתחברים למסכי התוצאות, המרשמים והניטור. [נקודות פתוחות](audit/ISSUES.md) · [צילומים והשלמות](SCREENSHOTS_TODO.md) · [העברה לזוג המקבל](ForReceivingPair/README.md).
