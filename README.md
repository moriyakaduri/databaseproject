<a name="project"></a>

# מערכת לניהול מחלקת בדיקות ומעבדה בבית חולים

מערכת בסיסי נתונים למעבדת בית חולים, לניהול הזמנות בדיקה, תוצאות והתראות. הבסיס המשולב מחבר בין המעבדה לבית המרקחת ומאפשר לעקוב אחר בדיקות ניטור הנדרשות למרשמים פעילים ולנהל מלאי תרופות.

**ניווט מהיר** · [שלב א׳](#stage-a) · [שלב ב׳](#stage-b) · [שלב ג׳](#stage-c) · [שלב ד׳](#stage-d) · [סיכום ההגשה](#submission) · [תוכן העניינים](#contents)

**מיני פרויקט בבסיסי נתונים · Hospital Laboratory Information System**

| מגישה | תעודת זהות |
|---|---|
| נועה מנוסה | 216217489 |
| מוריה כדורי | 326335387 |

**סביבה** · PostgreSQL 16, pgAdmin 4 ו־Docker

[פתיחת האבטיפוס ב־Google AI Studio](https://ai.studio/apps/df3f878f-ea06-4229-aff1-0bdbfb6184f0)

[![Stage C integration](https://github.com/moriyakaduri/databaseproject/actions/workflows/stage-c-integration.yml/badge.svg?branch=main)](https://github.com/moriyakaduri/databaseproject/actions/workflows/stage-c-integration.yml) [![Stage D programs](https://github.com/moriyakaduri/databaseproject/actions/workflows/stage-d-programs.yml/badge.svg?branch=main)](https://github.com/moriyakaduri/databaseproject/actions/workflows/stage-d-programs.yml)

<!-- את תיעוד הפרויקט מוסיפים בקובץ הזה תחת הנושא המתאים. לסעיף חדש שנדרש בניווט מוסיפים עוגן וקישור בתוכן העניינים. -->

<a name="contents"></a>

## תוכן עניינים

- **[שלב א׳ — תכנון, הקמה ואכלוס בסיס המעבדה](#stage-a)**
  - [סקירת המערכת](#overview)
    - [מבוא](#scope)
    - [אפיון ארבעת המסכים](#application-screens)
  - [סכמה, תרשימים ומילון נתונים](#schema)
    - [תכנון בסיס הנתונים של המעבדה](#lab-schema)
    - [נרמול ותלויות פונקציונליות](#normalization)
    - [מילון נתונים](#data-dictionary)
    - [שדות ומפתחות בטבלאות המעבדה](#lab-fields)
  - [הקמה ואכלוס](#setup)
    - [יצירת בסיס הנתונים](#create-database)
    - [אכלוס בשלוש שיטות](#seed-data)
  - [הוראות הרצה](#run)
    - [הקמה והרצה של בסיס המעבדה](#run-lab)
    - [סביבת Docker לשחזור המעבדה](#run-lab-docker)
  - [בדיקות תקינות, גיבוי ושחזור](#restore)
    - [בדיקות תקינות](#lab-validation)
    - [גיבוי ושחזור בסיס המעבדה המקורי](#backup1)
  - [צילומי הרצה ותוצאות](#evidence)
    - [צילומי האכלוס והבדיקות](#lab-evidence)
    - [שחזור במחשב השני — צילומים](#backup1-screenshots)
    - [מפתח צילומי ההקמה והאכלוס](#lab-photo-index)
  - [הגשה והכנה להגנה](#delivery)
    - [מצב דרישות ההגשה](#lab-delivery)
- **[שלב ב׳ — שאילתות, טרנזקציות, אילוצים ואינדקסים](#stage-b)**
  - [עדכון הסכמה והתרשימים](#schema-b)
    - [תרשימי המעבדה המעודכנים](#updated-schema)
    - [תוקף הסמכת טכנאים ועדכון הסכמה](#lab-migration)
    - [מקורות התרשימים ואימותם](#lab-diagram-sources)
  - [שאילתות, טרנזקציות, אילוצים ואינדקסים](#queries)
    - [שאילתות וקובצי SQL](#query-files)
    - [שאילתות SELECT בשתי צורות (Q1–Q4)](#select-alternatives)
    - [שאילתות SELECT נוספות (Q5–Q8)](#select-additional)
    - [שאילתות DELETE](#delete-queries)
    - [שאילתות UPDATE](#update-queries)
    - [טרנזקציות, Rollback ו־Commit](#transactions)
    - [אילוצים](#constraints)
    - [אינדקסים ומדידות ביצועים](#indexes)
  - [הוראות הרצה](#run-b)
    - [סדר הרצת השאילתות והאילוצים](#run-queries)
  - [גיבוי ושחזור](#restore-b)
    - [גיבוי ושחזור בסיס המעבדה המעודכן](#backup2)
  - [צילומי הרצה ותוצאות](#evidence-b)
    - [גלריית צילומי השאילתות ובדיקות PostgreSQL](#query-photo-gallery)
- **[שלב ג׳ — אינטגרציה עם בית המרקחת ומבטים](#stage-c)**
  - [אינטגרציה בין המעבדה לבית המרקחת](#integration)
    - [מה השתנה בחיבור בין המעבדה לבית המרקחת](#integration-overview)
    - [קובצי האינטגרציה](#integration-files)
    - [בסיסי הנתונים של שני האגפים](#source-databases)
    - [הינדוס לאחור ותרשימי שני האגפים](#reverse-engineering)
    - [החלטות האינטגרציה](#integration-design)
    - [מימוש האינטגרציה ב־Integrate.sql](#integration-sql)
    - [אכלוס הבסיס המשולב](#integrated-data)
  - [מבטים ושאילתות על הבסיס המשולב](#reports-and-views)
    - [מבטים למעבדה, לבית המרקחת ולניטור](#views)
    - [שאילתות על המבטים](#view-queries)
    - [שאילתות המעבדה על הבסיס המשולב](#queries-on-integrated-db)
  - [הוראות הרצה](#run-c)
    - [הרצת האינטגרציה ב־Docker](#run-integration)
  - [גיבוי, שחזור ואימות](#restore-c)
    - [גיבוי ואימות הבסיס המשולב](#backup3)
    - [אימות הבסיס המשולב במחשב של מוריה](#integration-partner-restore)
  - [צילומי הרצה ותוצאות](#evidence-c)
    - [צילומי המבטים והשאילתות על הבסיס המשולב](#integration-photos)
  - [הרחבות והדגמות](#extensions)
    - [הרחבות והדגמות על הבסיס המשולב](#bonus-overview)
    - [הדגמת טבלאות זרות](#bonus-fdw)
    - [מימוש והפקת גלקסיית האינטגרציה](#bonus-galaxy)
    - [תרחיש ניטור בין האגפים](#bonus-monitoring)
    - [מדידות ביצוע של המבט הממומש](#bonus-mview)
    - [הפעלת מעבדת השאילתות](#bonus-query-lab)
    - [מקורות נתוני הייחוס](#bonus-real-data)
    - [שחזור סביבת האינטגרציה](#bonus-reproducibility)
    - [תפקידי משתמש והרשאות למבטים](#bonus-security)
    - [הפקת החוקר, התרשימים והסרטון](#bonus-visual)
  - [הגשה והכנה להגנה](#delivery-c)
    - [העברת גיבוי המעבדה לצוות המקבל](#receiving-team)
    - [דרישות ההגשה לאינטגרציה](#integration-delivery)
    - [שאלות להגנה על האינטגרציה](#integration-defense)
- **[שלב ד׳ — תוכניות PL/pgSQL](#stage-d)**
  - [פונקציות, פרוצדורות, טריגרים ותוכניות PL/pgSQL](#programs)
    - [תוכניות לניטור ולניהול מלאי](#program-overview)
    - [קובצי PL/pgSQL](#program-files)
    - [תהליך הריצה והקשרים בין התוכניות](#program-flow)
    - [שינויי הסכמה לתוכניות](#program-schema)
    - [חישוב מועדי ניטור ב־fn_monitoring_due](#monitoring-due)
    - [פונקציית רשימת עבודת ניטור](#monitoring-worklist)
    - [פונקציית תחזית מלאי](#stock-forecast)
    - [פרוצדורת יצירת הזמנות ניטור](#monitoring-orders)
    - [פרוצדורת תחזוקת מלאי](#stock-maintenance)
    - [טריגר לשמירה על מעברי סטטוס של מרשמים](#status-trigger)
    - [טריגר ליצירת התראה מתוצאת ניטור](#result-trigger)
    - [תוכנית ראשית לניטור המעבדה](#monitoring-run)
    - [תוכנית ראשית למלאי בית המרקחת](#stock-run)
    - [אלמנטים של PL/pgSQL בתוכניות](#programming-elements)
  - [הרצה, גיבוי ובדיקות](#restore-d)
    - [הרצה, גיבוי ושחזור של סביבת התוכניות](#backup4)
    - [בדיקות חריגות](#exceptions)
    - [בדיקות אוטומטיות לתוכניות](#program-tests)
  - [הגשה והכנה להגנה](#delivery-d)
    - [דרישות ההגשה לתוכניות](#program-delivery)
    - [שאלות להגנה על תוכניות PL/pgSQL](#program-defense)
- **[סיכום ההגשה](#submission)**
  - [סטטוס ההגשה](#submission-status)

<a name="stage-a"></a>

# שלב א׳ — תכנון, הקמה ואכלוס בסיס המעבדה

**מה עשינו:** תכננו את בסיס הנתונים של המעבדה: שמונה טבלאות, ERD ו־DSD, נרמול ל־3NF ומילון נתונים. יצרנו את הטבלאות ואכלסנו 66,657 רשומות בשלוש שיטות: SQL, Python ו־CSV. גיבינו ושחזרנו בשורת הפקודה וב־pgAdmin, ושחזרנו גם במחשב השני. תג ההגשה: `stage-a-2026-11-08`.

[↑ לתוכן העניינים](#contents)

<a name="overview"></a>

## סקירת המערכת

<a name="scope"></a>

### מבוא

המערכת מיועדת לתמוך בתהליך העבודה של מחלקת מעבדה בבית חולים: רופא מזמין בדיקות עבור מטופל, ההזמנה מתפרטת לבדיקות מעבדה מסוגים שונים, ועובדי המעבדה מבצעים את הבדיקות ומדווחים תוצאות. תוצאות שסומנו כחריגות עשויות להפיק התראות, שניתן לעקוב אחר חומרתן ומצב הטיפול בהן.

נשמרים פרטי זיהוי וקשר של מטופלים ורופאים, קטלוג סוגי בדיקות, פרטי עובדי מעבדה, הזמנות, בדיקות, תוצאות והתראות. ההפרדה בין הזמנה, מופע בדיקה וסוג בדיקה מאפשרת להזמין כמה בדיקות באותה הזמנה ולהשתמש באותו סוג בדיקה בהזמנות רבות. שמות המטופל והרופא נשלפים דרך הקשרים ואינם מועתקים לתוצאות ולהתראות.

נתוני המטופלים ודוגמאות התרחישים הם נתוני דמה לצורך לימודי. בבסיס המשולב שולבו גם נתוני ייחוס ציבוריים לקטלוג הבדיקות והתרופות. סימון החריגות נוצר באופן סינתטי לצורך בדיקת התהליכים; אין בסכמה טבלת טווחי ייחוס, ולכן המערכת אינה מחשבת כאן החלטות קליניות או טווחים רפואיים.

<a name="application-screens"></a>

### אפיון ארבעת המסכים

| מסך | מידע ופעולות | טבלאות מקור |
|---|---|---|
| ניהול מטופלים | רשימה וחיפוש לפי שם או מספר זיהוי, פרטי מטופל, צפייה בהזמנותיו ובבדיקותיהן | PATIENT, TESTORDER, LABTEST, TESTTYPE |
| הזמנת בדיקות | בחירת מטופל ורופא, מועד הזמנה, עדיפות והערות; הוספת בדיקות מתוך הקטלוג | TESTORDER, LABTEST, TESTTYPE, PATIENT, DOCTOR |
| ניהול בדיקות מעבדה | סינון לפי סטטוס וסוג, שיוך עובד, מקום ביצוע ומועדי תכנון/התחלה/סיום | LABTEST, LABTECHNICIAN, TESTTYPE, TESTORDER |
| תוצאות והתראות | ערך מספרי או מילולי, יחידה, מועד תוצאה וסימון חריגה; רשימת התראות עם חומרה, הודעה, מצב ומועד אישור | TESTRESULT, LABALERT, LABTEST, TESTTYPE |

האב־טיפוס בשלב א׳ רשאי לעבוד עם נתונים מקומיים. הממשק צריך לתמוך ברופא ובמטופל אחד לכל הזמנה, בעובד אופציונלי לבדיקה, בתוצאה אחת לכל היותר לבדיקה ובהתראות רבות לתוצאה. גיל המטופל יכול להיות מחושב מתאריך הלידה ואינו שדה נוסף. אין להוסיף כתובת, דוא״ל, מחלקת אשפוז, טווחי ייחוס או תכונות אחרות שאינן בתרשימים המאושרים.

לפי עדכון המגישות, יצירת מסכי AI Studio אינה דרישה שנותרה להשלמה. הקישור לאבטיפוס הקיים מצורף לעיון.

[לתוכן העניינים](#contents)

<a name="schema"></a>

## סכמה, תרשימים ומילון נתונים

<a name="lab-schema"></a>

### תכנון בסיס הנתונים של המעבדה

#### התרשימים המאושרים

![ERD מאושר](DBProject_216217489_326335387/שלב%20א/ERD/approved-erd.jpeg)

![DSD מאושר](DBProject_216217489_326335387/שלב%20א/DSD/approved-dsd.png)

**עדכון בשלב ב׳:** לטבלה LABTECHNICIAN נוספה העמודה CertificationExpiresOn מסוג DATE, ולכן התרשימים עודכנו. אלה התרשימים המעודכנים (השדות מסוג DATE מסומנים בירוק):

![ERD מעודכן](DBProject_216217489_326335387/שלב%20ב/diagrams/updated-erd.png)

![DSD מעודכן](DBProject_216217489_326335387/שלב%20ב/diagrams/updated-dsd.png)

אלה תמונות התרשימים שסופקו ואושרו על ידי המרצה. המבנה הלוגי, הישויות, התכונות והקשרים נשמרו. קובצי המקור [ERD.erdplus](DBProject_216217489_326335387/שלב%20א/ERD/ERD.erdplus) ו־[DSD.erdplus](DBProject_216217489_326335387/שלב%20א/DSD/DSD.erdplus) אותרו בארכיון הפרויקט המקורי ונשמרו ללא שינוי. בדיקת JSON מול הקטלוג החי אישרה שמונה ישויות, 52 שדות ושבעה קשרים, לרבות המפתחות והאופציונליות; ראו [תוצאות הבדיקה](DBProject_216217489_326335387/שלב%20א/audit/diagrams_verification.txt). במטא־דאטה של ה־DSD המקורי קיימים ערכי INT כברירת מחדל גם בשדות שאינם מספריים. הקובץ המאושר נשמר ללא שינוי; טיפוסי PostgreSQL בפועל מפורטים ב־SQL ובמילון הנתונים. קישור ERDPlus שנמצא בפרויקט הישן: [תרשים 685972](https://erdplus.com/diagrams/685972); יש לוודא שזה התרשים המאושר העדכני לפני ייצוא ממנו.

#### הישויות והקשרים

| ישות | תפקיד | מפתח ראשי | קשרים עיקריים |
|---|---|---|---|
| PATIENT | פרטי מטופל | PatientID | מטופל אחד להזמנות רבות |
| DOCTOR | הרופא המזמין | DoctorID | רופא אחד להזמנות רבות |
| TESTTYPE | קטלוג סוגי בדיקות | TestTypeID | סוג אחד למופעי בדיקה רבים |
| LABTECHNICIAN | עובד מעבדה והסמכה | TechnicianID | עובד אחד לבדיקות רבות; השיוך לבדיקה אופציונלי |
| TESTORDER | הזמנת בדיקות | OrderID | מטופל אחד, רופא אחד ובדיקות רבות |
| LABTEST | מופע בדיקה בהזמנה | LabTestID | הזמנה אחת, סוג אחד, עובד אופציונלי ותוצאה אופציונלית יחידה |
| TESTRESULT | תוצאת בדיקה | ResultID | בדיקה אחת בדיוק; התראות רבות אפשריות |
| LABALERT | התראה על תוצאה | AlertID | תוצאה אחת בדיוק לכל התראה |

מפתחות הזרים המחייבים מוגדרים NOT NULL. השדה TechnicianID ב־LABTEST נשאר nullable בהתאם לסימון האופציונלי ב־DSD. UNIQUE על TESTRESULT.LabTestID אוכף לכל היותר תוצאה אחת לבדיקה. אין UNIQUE על LABALERT.ResultID, ולכן ניתן לשמור כמה התראות לאותה תוצאה. כל מפתחות הזרים משתמשים ב־NO ACTION, ללא מחיקת ילדים אוטומטית.

הזמנה רשאית להכיל כמה בדיקות. LABTEST מקשרת בין הזמנה לבין סוג בדיקה באמצעות מזהה עצמאי ומחזיקה גם מידע על ביצוע. לכן אותו סוג בדיקה רשאי להופיע שוב באותה הזמנה; לא נוסף אילוץ UNIQUE על הזוג OrderID, TestTypeID שלא הופיע בתכנון.

בגרסה המקורית השדה DateOfBirth הוגדר כ־DATE. בעדכון הסכמה נוסף גם CertificationExpiresOn מסוג DATE. מועדי ההזמנה, הבדיקה, התוצאה וההתראה נשמרים כ־TIMESTAMP.

<a name="normalization"></a>

### נרמול ותלויות פונקציונליות

הניתוח מבוסס על התלויות העסקיות של התכנון המאושר, ולא על מקריות בנתוני הדמה. בכל טבלה המפתח הראשי קובע את כל שאר שדותיה. נוסף על כך, מפתחות המועמד הבאים קובעים את שאר שדות הטבלה:

| טבלה | מפתחות מועמד ותלויות |
|---|---|
| PATIENT | PatientID → שאר השדות; IDNumber → שאר השדות |
| DOCTOR | DoctorID → שאר השדות; LicenseNumber → שאר השדות |
| TESTTYPE | TestTypeID → שאר השדות; TestCode → שאר השדות |
| LABTECHNICIAN | TechnicianID → שאר השדות; CertificationNumber → שאר השדות |
| TESTORDER | OrderID → OrderedAt, Priority, Notes, PatientID, DoctorID |
| LABTEST | LabTestID → Status, PerformedLocation, ScheduledAt, StartedAt, CompletedAt, OrderID, TestTypeID, TechnicianID |
| TESTRESULT | ResultID → שאר השדות; LabTestID → שאר השדות בזכות UNIQUE NOT NULL |
| LABALERT | AlertID → Severity, Message, CreatedAt, Status, AcknowledgedAt, ResultID |

**1NF:** בכל שדה נשמר ערך יחיד, ואין רשימת בדיקות בתוך שדה של הזמנה. כל בדיקה נשמרת כרשומה נפרדת ב־LABTEST. הערות וטקסט תוצאה הם ערכים טקסטואליים יחידים מבחינת מודל המערכת.

**2NF:** כל מפתחות המועמד המתועדים הם חד־שדהיים, ולכן אין תלות של תכונה רק בחלק של מפתח מורכב.

**3NF:** לפי התלויות העסקיות של המודל אין תלות לא־טריוויאלית בין שדות שאינם מפתח באותה טבלה. פרטי מטופל ורופא נשמרים רק בישויות שלהם; קטלוג בדיקה נפרד ממופע בדיקה; פרטי עובד נפרדים מתהליך הביצוע. כך שינוי טלפון של רופא אינו דורש עדכון בכל הזמנה, ושינוי שם בדיקה אינו מחייב שינוי בכל תוצאה.

Unit בתוצאה היא היחידה שבה התוצאה דווחה בפועל, בעוד DefaultUnit היא ברירת מחדל בקטלוג. אין הנחה שיחידת כל תוצאה חייבת תמיד להשתוות לברירת המחדל, ולכן אין להסיק תלות TestTypeID → Unit בטבלת התוצאות. באופן דומה שם בדיקה אינו מוגדר ייחודי ואין להניח שהוא קובע קטגוריה; IsAbnormal אינו מחושב מ־NumericValue בלבד משום שהקשר הבדיקה קובע את המשמעות. בהנחות אלה הסכמה מקיימת 3NF. הוספת כללים עסקיים חדשים עשויה לדרוש בחינה מחודשת, ולא בוצעה במסגרת המבנה המאושר.

<a name="data-dictionary"></a>

### מילון נתונים

מילון הנתונים מפרט את טיפוסי העמודות, המפתחות והאילוצים. הוא מבוסס על [קטלוג העמודות המקורי](DBProject_216217489_326335387/שלב%20א/audit/columns.csv) ועל [בדיקות הסכמה](DBProject_216217489_326335387/שלב%20א/audit/final_validation.txt).

מחרוזות בעלות אורך מוגבל מוגדרות VARCHAR(n), מזהים INTEGER, ערכים מספריים NUMERIC(12,3), סימון חריגה BOOLEAN, תאריך לידה DATE ומועדי תהליך TIMESTAMP. שלושת שדות הטקסט החופשיים Notes, TextValue ו־Message הם TEXT בהתאם למימוש הקיים; לא שונו באופן שעלול לקצץ תוכן. מזהים עסקיים כגון מספר זהות וקוד בדיקה נשמרים כמחרוזות.

<a name="lab-fields"></a>

### שדות ומפתחות בטבלאות המעבדה

עדכון 12.11.2026: נוספה certificationexpireson מסוג DATE NOT NULL ונבדקה בבסיס בדיקה נפרד. הקטלוג ההיסטורי והתרשימים הישנים טרם שונו.

הופק מהקטלוג החי של PostgreSQL ונבדק מול createTables.sql וה־DSD המאושר בתאריך 08.11.2026. שמות ללא מרכאות נשמרים ב־PostgreSQL באותיות קטנות. PK כולל NOT NULL וייחודיות. אין DEFAULT מפורש כשכתוב ״—״. כל PK מוגדר GENERATED BY DEFAULT AS IDENTITY. כל FK משתמש בברירת המחדל NO ACTION למחיקה ולעדכון.

#### PATIENT — מטופלים

שמירת פרטי מטופל וזיהויו. למטופל אפס או יותר הזמנות; כל הזמנה משויכת למטופל אחד.

| שדה | משמעות | טיפוס | NULL מותר | PK | FK | UNIQUE | CHECK | DEFAULT |
|---|---|---|---|---|---|---|---|---|
| patientid | מזהה מטופל | INTEGER | לא | כן | — | כן | — | IDENTITY |
| idnumber | מספר זיהוי מטופל; נשמר כמחרוזת לשימור אפסים מובילים | VARCHAR(9) | לא | — | — | כן | — | — |
| firstname | שם פרטי | VARCHAR(50) | לא | — | — | — | — | — |
| lastname | שם משפחה | VARCHAR(50) | לא | — | — | — | — | — |
| dateofbirth | תאריך לידה | DATE | לא | — | — | — | — | — |
| gender | מגדר | VARCHAR(10) | כן | — | — | — | M / F / other (או NULL) | — |
| phone | מספר טלפון אופציונלי | VARCHAR(15) | כן | — | — | — | — | — |

#### DOCTOR — רופאים

שמירת פרטי הרופא המזמין. רופא יכול ליצור הזמנות רבות; כל הזמנה משויכת לרופא אחד.

| שדה | משמעות | טיפוס | NULL מותר | PK | FK | UNIQUE | CHECK | DEFAULT |
|---|---|---|---|---|---|---|---|---|
| doctorid | מזהה רופא | INTEGER | לא | כן | — | כן | — | IDENTITY |
| licensenumber | מספר רישיון רופא | VARCHAR(20) | לא | — | — | כן | — | — |
| firstname | שם פרטי | VARCHAR(50) | לא | — | — | — | — | — |
| lastname | שם משפחה | VARCHAR(50) | לא | — | — | — | — | — |
| specialty | התמחות הרופא | VARCHAR(60) | לא | — | — | — | — | — |
| phone | מספר טלפון אופציונלי | VARCHAR(15) | כן | — | — | — | — | — |

#### TESTTYPE — סוגי בדיקות

קטלוג הבדיקות, הקטגוריה ויחידת ברירת המחדל. סוג בדיקה יכול להופיע בבדיקות מעבדה רבות.

| שדה | משמעות | טיפוס | NULL מותר | PK | FK | UNIQUE | CHECK | DEFAULT |
|---|---|---|---|---|---|---|---|---|
| testtypeid | מזהה סוג בדיקה | INTEGER | לא | כן | — | כן | — | IDENTITY |
| testcode | קוד בדיקה עסקי ייחודי | VARCHAR(30) | לא | — | — | כן | — | — |
| testname | שם סוג הבדיקה | VARCHAR(100) | לא | — | — | — | — | — |
| category | קטגוריית בדיקה | VARCHAR(60) | כן | — | — | — | — | — |
| defaultunit | יחידת מידה מוצעת לסוג בדיקה | VARCHAR(30) | כן | — | — | — | — | — |

#### LABTECHNICIAN — עובדי מעבדה

פרטי עובד מעבדה והסמכתו. עובד יכול לבצע בדיקות רבות, ושיוכו לבדיקה אופציונלי.

| שדה | משמעות | טיפוס | NULL מותר | PK | FK | UNIQUE | CHECK | DEFAULT |
|---|---|---|---|---|---|---|---|---|
| technicianid | מזהה עובד מעבדה | INTEGER | לא | כן | — | כן | — | IDENTITY |
| firstname | שם פרטי | VARCHAR(50) | לא | — | — | — | — | — |
| lastname | שם משפחה | VARCHAR(50) | לא | — | — | — | — | — |
| certificationnumber | מספר הסמכה ייחודי | VARCHAR(30) | לא | — | — | כן | — | — |
| phone | מספר טלפון אופציונלי | VARCHAR(15) | כן | — | — | — | — | — |
| certificationexpireson | היום האחרון לתוקף הסמכת הטכנאי; נוסף בתיקון שלב א׳ 12.11.2026 | DATE | לא | — | — | — | — | — |

#### TESTORDER — הזמנות בדיקות

בקשת בדיקות עבור מטופל על ידי רופא. ההזמנה מחזיקה עדיפות והערות; בדיקותיה נמצאות ב־LABTEST.

| שדה | משמעות | טיפוס | NULL מותר | PK | FK | UNIQUE | CHECK | DEFAULT |
|---|---|---|---|---|---|---|---|---|
| orderid | מזהה הזמנה | INTEGER | לא | כן | — | כן | — | IDENTITY |
| orderedat | מועד יצירת הזמנת הבדיקות | TIMESTAMP | לא | — | — | — | — | CURRENT_TIMESTAMP |
| priority | עדיפות ההזמנה | VARCHAR(20) | לא | — | — | — | Routine / Urgent / STAT | 'Routine'::character varying |
| notes | הערות להזמנה | TEXT | כן | — | — | — | — | — |
| patientid | מזהה מטופל | INTEGER | לא | — | PATIENT.PatientID | — | — | — |
| doctorid | מזהה רופא | INTEGER | לא | — | DOCTOR.DoctorID | — | — | — |

#### LABTEST — בדיקות מעבדה

מופע בדיקה בהזמנה מסוימת, מסוג מסוים, עם סטטוס ומועדי עבודה. לכל בדיקה אפס או תוצאה אחת.

| שדה | משמעות | טיפוס | NULL מותר | PK | FK | UNIQUE | CHECK | DEFAULT |
|---|---|---|---|---|---|---|---|---|
| labtestid | מזהה בדיקת מעבדה | INTEGER | לא | כן | — | כן | — | IDENTITY |
| status | מצב הטיפול | VARCHAR(30) | לא | — | — | — | Scheduled / InProgress / Completed / Cancelled | 'Scheduled'::character varying |
| performedlocation | מקום ביצוע הבדיקה | VARCHAR(100) | כן | — | — | — | — | — |
| scheduledat | מועד מתוכנן | TIMESTAMP | כן | — | — | — | — | — |
| startedat | מועד תחילת ביצוע | TIMESTAMP | כן | — | — | — | — | — |
| completedat | מועד סיום ביצוע | TIMESTAMP | כן | — | — | — | — | — |
| orderid | מזהה הזמנה | INTEGER | לא | — | TESTORDER.OrderID | — | — | — |
| testtypeid | מזהה סוג בדיקה | INTEGER | לא | — | TESTTYPE.TestTypeID | — | — | — |
| technicianid | מזהה עובד מעבדה | INTEGER | כן | — | LABTECHNICIAN.TechnicianID | — | — | — |

#### TESTRESULT — תוצאות בדיקות

תוצאה מספרית או מילולית לבדיקה אחת. בדיקה ייחודית בטבלה זו; לתוצאה יכולות להיות התראות רבות.

| שדה | משמעות | טיפוס | NULL מותר | PK | FK | UNIQUE | CHECK | DEFAULT |
|---|---|---|---|---|---|---|---|---|
| resultid | מזהה תוצאה | INTEGER | לא | כן | — | כן | — | IDENTITY |
| numericvalue | ערך תוצאה מספרי | NUMERIC(12,3) | כן | — | — | — | NumericValue IS NOT NULL OR TextValue IS NOT NULL | — |
| textvalue | ערך תוצאה מילולי | TEXT | כן | — | — | — | אותו CHECK משותף עם NumericValue | — |
| unit | יחידת המידה שבה דווחה התוצאה בפועל | VARCHAR(30) | כן | — | — | — | — | — |
| resultedat | מועד דיווח תוצאה | TIMESTAMP | לא | — | — | — | — | CURRENT_TIMESTAMP |
| isabnormal | סימון תוצאת דמה כחריגה | BOOLEAN | לא | — | — | — | — | false |
| labtestid | מזהה בדיקת מעבדה | INTEGER | לא | — | LABTEST.LabTestID | כן | — | — |

#### LABALERT — התראות מעבדה

התראות הקשורות לתוצאה, עם חומרה, הודעה ומעקב אישור. אין ייחודיות על ResultID ולכן מותרות מספר התראות לתוצאה.

| שדה | משמעות | טיפוס | NULL מותר | PK | FK | UNIQUE | CHECK | DEFAULT |
|---|---|---|---|---|---|---|---|---|
| alertid | מזהה התראה | INTEGER | לא | כן | — | כן | — | IDENTITY |
| severity | חומרת התראה | VARCHAR(20) | לא | — | — | — | Low / Medium / High / Critical | — |
| message | תוכן ההתראה | TEXT | לא | — | — | — | — | — |
| createdat | מועד יצירת התראה | TIMESTAMP | לא | — | — | — | — | CURRENT_TIMESTAMP |
| status | מצב הטיפול | VARCHAR(30) | לא | — | — | — | Open / Acknowledged / Resolved | 'Open'::character varying |
| acknowledgedat | מועד אישור קבלת ההתראה | TIMESTAMP | כן | — | — | — | — | — |
| resultid | מזהה תוצאה | INTEGER | לא | — | TESTRESULT.ResultID | — | — | — |

[לתוכן העניינים](#contents)

<a name="setup"></a>

## הקמה ואכלוס

<a name="create-database"></a>

### יצירת בסיס הנתונים

סביבת הפרויקט הקיימת כוללת Docker Compose, PostgreSQL 16 ו־pgAdmin 4. שם מכולת PostgreSQL הוא `postgres_db`, ושם מכולת pgAdmin הוא `pgadmin_ui`. החיבור ב־pgAdmin נקרא `Hospital_Lab`.

**שם בסיס הנתונים בפועל הוא `Hospiatl_Lab_db`**, כולל שגיאת האיות הקיימת. השם אומת מול השרת; הוא לא שונה כדי לא לפגוע בחיבורים הקיימים. PostgreSQL שנבדק דיווח על גרסה 16.15.

ארבעת קובצי ההגשה המקוריים היו ריקים בדיסק אך כללו עריכות פתוחות ב־VS Code. התוכן שוחזר מגיבויי העריכה ונשמר בתיקיית ההגשה, בלי לדרוס את העריכות הפתוחות. קובצי הסכמה הישנים `01-schema.sql` ו־`seed-data.sql` השתייכו לתכנון מוקדם אחר ואינם קובצי ההרצה של ההגשה הנוכחית.

| קובץ | תפקיד |
|---|---|
| [createTables.sql](DBProject_216217489_326335387/שלב%20א/createTables.sql) | יצירת שמונה הטבלאות לפי סדר תלות, בתוך טרנזקציה |
| [dropTables.sql](DBProject_216217489_326335387/שלב%20א/dropTables.sql) | מחיקת הילדים לפני ההורים; ללא CASCADE. נבדק רק בבסיס זמני |
| [insertTables.sql](DBProject_216217489_326335387/שלב%20א/insertTables.sql) | סקריפט ראשי של psql לאכלוס בסיס ריק בשלוש השיטות |
| [selectAll.sql](DBProject_216217489_326335387/שלב%20א/selectAll.sql) | SELECT מלא לכל טבלה, ספירות ושאילתת JOIN לדוגמה |

`createTables.sql` רץ בהצלחה בבסיס ריק. סקריפט ההקמה והאכלוס המלא נבדק בבסיס נפרד `stage_a_replay_20261108`. סקריפט המחיקה נבדק בבסיס ייעודי `stage_a_drop_test_20261108`, ולאחר הרצתו מספר טבלאות public היה אפס. הוא לא הורץ בבסיס הראשי.

<a name="seed-data"></a>

### אכלוס בשלוש שיטות

לפני כל שינוי נוצר גיבוי התחלתי. ניסוי מקדים בוצע על עותק נפרד של בסיס הנתונים. לאחר שהניסוי עבר, הורצו התוספות בבסיס הראשי. לא נמחקו ולא עודכנו רשומות קיימות; מזהי התוספות מתחילים מעבר למזהים המקוריים. התנגשות מפתחות גורמת לשגיאה ולביטול טרנזקציית השיטה, ולא לדריסת נתון קיים.

#### שיטה 1 — פקודות SQL INSERT

הקובץ [extendCatalog.sql](DBProject_216217489_326335387/שלב%20א/SQLInsert/extendCatalog.sql) הוסיף **380 רופאים ו־480 סוגי בדיקות** באמצעות INSERT ... SELECT ו־generate_series. הרופאים והבדיקות החדשים מסומנים כנתוני דמה. קטלוג הבדיקות הורחב בגרסאות סינתטיות של בדיקות כדי לעמוד בדרישת 500 הרשומות, ואינו קטלוג רפואי מוסמך. [יומן הרצה בפועל](DBProject_216217489_326335387/שלב%20א/audit/method1_SQL.txt) כולל INSERT 0 380 ו־INSERT 0 480 ו־COMMIT.

הקובץ [baseSeed.sql](DBProject_216217489_326335387/שלב%20א/SQLInsert/baseSeed.sql) משמר את אכלוס הבסיס המקורי לצורך שחזור על בסיס ריק: 3,000 מטופלים, 120 רופאים, 20 סוגים, 80 עובדים, 5,000 הזמנות, 10,000 בדיקות, 8,000 תוצאות ו־1,557 התראות.

#### שיטה 2 — תוכנית Python

התוכנית [generate_data.py](DBProject_216217489_326335387/שלב%20א/Programing/generate_data.py) משתמשת בספרייה הסטנדרטית בלבד. קובץ הקלט [orders.csv](DBProject_216217489_326335387/שלב%20א/Programing/orders.csv) יוצא מההזמנות הקיימות וכולל רק מזהה ומועד הזמנה. התוכנית בונה מועדים ביחס להזמנה, מקצה מזהים שאינם מתנגשים בנתוני הבסיס ומפיקה [generated.sql](DBProject_216217489_326335387/שלב%20א/Programing/generated.sql).

הפלט מוסיף **20,000 בדיקות, 16,000 תוצאות ו־1,600 התראות**. 80% מהבדיקות החדשות הושלמו; יתר הבדיקות מתוכננות או בתהליך. תוצאות נוצרו רק לבדיקות שהושלמו, והתראות נוצרו רק לתוצאות שסומנו כחריגות. לכל תוצאה נשמר ערך מספרי או מילולי. זוהי יצירה דטרמיניסטית, כך שאותו קלט מפיק אותו פלט. התוכנית הורצה בפועל במכולת pgAdmin באמצעות Python 3.14.7; קובץ הפלט הורץ ב־PostgreSQL. [יומן INSERT/COMMIT](DBProject_216217489_326335387/שלב%20א/audit/method2_Python.txt).

#### שיטה 3 — ייבוא אמיתי מקובץ CSV

הקובץ [technicians.csv](DBProject_216217489_326335387/שלב%20א/DataImportFiles/technicians.csv) מכיל **420 עובדי מעבדה נוספים** עם מזהים 81–500 ומספרי הסמכה ייחודיים. הקובץ [import.sql](DBProject_216217489_326335387/שלב%20א/DataImportFiles/import.sql) הפעיל `\copy` של psql עם FORMAT csv ו־HEADER true. [יומן ההרצה](DBProject_216217489_326335387/שלב%20א/audit/method3_CSV.txt) מאשר COPY 420 ו־COMMIT. זוהי הרצת ייבוא אמיתית אל הטבלה, ולא רק יצירת קובץ CSV.

לא נעשה שימוש ב־Mockaroo, ולכן אין תיקיית Mockaroo ריקה או טענה לשימוש בו. שלוש השיטות בוצעו בנפרד על בסיס הנתונים הראשי וגם נכללות בתהליך השחזור.

#### מספרי הרשומות

| טבלה | לפני האכלוס | נוספו | לאחר האכלוס | יעד |
|---|---:|---:|---:|---:|
| PATIENT | 3,000 | 0 | 3,000 | 3,000 |
| DOCTOR | 120 | 380 | 500 | 500 |
| TESTTYPE | 20 | 480 | 500 | 500 |
| LABTECHNICIAN | 80 | 420 | 500 | 500 |
| TESTORDER | 5,000 | 0 | 5,000 | 5,000 |
| LABTEST | 10,000 | 20,000 | 30,000 | 30,000 |
| TESTRESULT | 8,000 | 16,000 | 24,000 | 24,000 |
| LABALERT | 1,557 | 1,600 | 3,157 | 1,500 לפחות |
| **סה״כ** | **27,777** | **38,880** | **66,657** | |

בכל טבלה לפחות 500 רשומות. שתי הטבלאות LABTEST ו־TESTRESULT עוברות כל אחת את רף 20,000 הרשומות. נשמרו צילומי מסך של יומני ההרצה האמיתיים לצד קובצי המקור והפלט. אלה צילומי תצוגת היומנים השמורים ב־VS Code, ולא צילום מסוף בזמן ההרצה המקורית.

[לתוכן העניינים](#contents)

<a name="run"></a>

## הוראות הרצה

<a name="run-lab"></a>

### הקמה והרצה של בסיס המעבדה

הקבצים מתאימים ל־PostgreSQL 16. אפשר להשתמש ב־psql מותקן או ב־psql שבתוך מכולת PostgreSQL. יש לעבוד על בסיס חדש וריק, ולא להריץ אכלוס מחדש בבסיס הראשי. הסקריפטים מכניסים מזהים קבועים בכוונה, והרצה כפולה נכשלת במקום לדרוס רשומות.

#### הקמה באמצעות psql

מתוך תיקיית `שלב א`, כאשר פרטי החיבור מוגדרים במחשב המקומי:

```powershell
createdb -U YOUR_LOCAL_USER stage_a_submission
psql -U YOUR_LOCAL_USER -d stage_a_submission -v ON_ERROR_STOP=1 -f createTables.sql
psql -U YOUR_LOCAL_USER -d stage_a_submission -v ON_ERROR_STOP=1 -f insertTables.sql
psql -U YOUR_LOCAL_USER -d stage_a_submission -v ON_ERROR_STOP=1 -f selectAll.sql
```

`insertTables.sql` הוא סקריפט psql, ומשתמש ב־`\ir`, ב־`\cd` וב־`\copy`. אין להדביק אותו בשלמותו לעורך השאילתות של pgAdmin, שאינו מפרש פקודות psql. קובצי createTables.sql, extendCatalog.sql, baseSeed.sql ו־generated.sql הם SQL רגיל. לצורך ייבוא CSV ב־pgAdmin ניתן לבחור Import/Export על LABTECHNICIAN, לציין CSV עם Header ולהתאים את חמש העמודות לפי סדרן; התהליך המתועד בפרויקט נעשה בפועל דרך psql.

#### יצירה חוזרת של פלט Python

```powershell
python Programing/generate_data.py
```

יש לשמור את `orders.csv` לצד התוכנית. הפקודה יוצרת מחדש את generated.sql בלבד; היא אינה מתחברת לבסיס הנתונים ואינה מכניסה נתונים עד שהפלט מורץ בנפרד. בסביבה שבה אין Python ב־Windows אפשר להשתמש ב־Python שכבר קיים במכולת pgAdmin, כפי שנעשה במהלך הפרויקט.

#### הרצה ב־Docker הקיים

יש להעתיק את תיקיית `שלב א` אל מכולת PostgreSQL, למשל ל־`/tmp/stage_a_submission`, ואז להריץ את psql משם. בתוך המכולה אפשר להשתמש ב־POSTGRES_USER המוגדר בסביבה, בלי להציג סיסמאות:

```sh
createdb -U "$POSTGRES_USER" stage_a_submission
cd /tmp/stage_a_submission
psql -U "$POSTGRES_USER" -d stage_a_submission -v ON_ERROR_STOP=1 -f createTables.sql
psql -U "$POSTGRES_USER" -d stage_a_submission -v ON_ERROR_STOP=1 -f insertTables.sql
```

לשחזור גיבוי Custom משתמשים ב־pg_restore, ולא בפתיחת קובץ הגיבוי בעורך SQL. אין צורך להריץ createTables.sql לפני שחזור גיבוי מלא, משום שהגיבוי כולל גם סכמה וגם נתונים.

<a name="run-lab-docker"></a>

### סביבת Docker לשחזור המעבדה

קובץ docker-compose.yml המצורף מפנה לשירות PostgreSQL 16 נפרד ומרכיב את תיקיית ההגשה לקריאה בלבד ב־/submission. ברירות המחדל הן פורטים מקומיים 55432 ו־18080, כדי לא להתנגש בסביבה המקורית. יש להעתיק את .env.example לקובץ .env ולבחור סיסמאות מקומיות; הקובץ המלא אינו מיועד ל־Git. סביבת הייצור הלימודית הקיימת לא הוחלפה ולא אופסה.

הפקודות מתוך תיקיית שלב א לאחר הגדרת .env הן:

```powershell
docker compose -p stage_a_review up -d
docker compose -p stage_a_review exec -w /submission db sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -v ON_ERROR_STOP=1 -f createTables.sql'
docker compose -p stage_a_review exec -w /submission db sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -v ON_ERROR_STOP=1 -f insertTables.sql'
```

אין להריץ את שלבי ההקמה פעמיים באותו בסיס. תהליך האכלוס המלא נבדק כבר בבסיס זמני באמצעות אותה גרסת PostgreSQL; תצורת Compose החדשה מיועדת להרצה עצמאית ואינה מפעילה SQL ישן אוטומטית.

<a name="restore"></a>

## בדיקות תקינות, גיבוי ושחזור

<a name="lab-validation"></a>

### בדיקות תקינות

הסקריפט [validate.sql](DBProject_216217489_326335387/שלב%20א/audit/validate.sql) סורק את כל הטבלאות, בודק את ספי הכמויות, PK ו־UNIQUE, את כל מפתחות הזרים, את שדות NOT NULL ואת אילוצי CHECK. בדיקות חריגה מחזירות שגיאה בסריקות המבניות; שאילתות בדיקת הסטטוסים והתאריכים מדווחות את מספר ההפרות.

| בדיקה | תוצאה שנצפתה |
|---|---|
| מספר טבלאות | 8 |
| מינימום 500 בכל טבלה | עבר |
| לפחות שתי טבלאות עם 20,000 | עבר |
| כפילויות במפתחות ראשיים/ייחודיים | 0 |
| מפתחות זרים שבורים | 0 |
| הפרות NOT NULL ו־CHECK | 0 |
| בדיקה שתוכננה לפני ההזמנה | 0 |
| תחילת ביצוע לפני תכנון / סיום לפני התחלה | 0 |
| תוצאה לבדיקה שלא הושלמה או לפני סיומה | 0 |
| בדיקה שהושלמה ללא תוצאה | 0 |
| התראה לפני התוצאה או על תוצאה שאינה חריגה | 0 |
| אישור התראה לפני יצירתה / אי־התאמת מצב למועד | 0 |
| אי־התאמה בין סטטוס בדיקה למועדיה | 0 |
| JOIN של תוצאות, בדיקות, הזמנות, מטופלים, רופאים, סוגים ועובדים | 24,000 תוצאות |

התוצאות המלאות נשמרו ב־[final_validation.txt](DBProject_216217489_326335387/שלב%20א/audit/final_validation.txt). אותה חבילת בדיקות הורצה לאחר שחזור מהסקריפטים ולאחר שחזור גיבויים. התאריכים והסטטוסים נבדקו כנתונים; לא נוספו אילוצים חדשים לסכמה המאושרת.

נשמרו טביעות MD5 של כל תוכן הרשומות המקוריות, ממוינות לפי המפתח הראשי, לפני האכלוס ואחריו. [לפני](DBProject_216217489_326335387/שלב%20א/audit/original_fingerprints_before.txt) ו־[אחרי](DBProject_216217489_326335387/שלב%20א/audit/original_fingerprints_after.txt) זהים. בדיקה זו תומכת בכך שכל 27,777 הרשומות המקוריות נשמרו ללא שינוי; היא אינה מבוססת על ספירת רשומות בלבד.

<a name="backup1"></a>

### גיבוי ושחזור בסיס המעבדה המקורי

#### גיבוי התחלתי

לפני התוספות נוצר [backup_initial_2026-11-08.dump](DBProject_216217489_326335387/שלב%20א/Backup/backup_initial_2026-11-08.dump) בפורמט Custom של pg_dump. הגיבוי שוחזר לבסיס הניסוי לפני בדיקת האכלוס.

#### גיבוי סופי בשורת הפקודה

נוצר [backup_cli_2026-11-08.dump](DBProject_216217489_326335387/שלב%20א/Backup/backup_cli_2026-11-08.dump) באמצעות pg_dump במכולת PostgreSQL, בפורמט Custom וללא בעלות והרשאות. הוא שוחזר אל `stage_a_restore_cli_20261108` באמצעות pg_restore עם עצירה בשגיאה. [יומן אימות השחזור](DBProject_216217489_326335387/שלב%20א/audit/restore_cli.txt) מוכיח את הכמויות ובדיקות התקינות. [טביעת SHA-256](DBProject_216217489_326335387/שלב%20א/audit/backup_cli_sha256.txt).

#### גיבוי סופי בממשק pgAdmin

נבחרה הפעולה Backup על בסיס הנתונים הקיים דרך תפריט pgAdmin, בפורמט Custom, ונוצר [backup_pgadmin_2026-11-08.dump](DBProject_216217489_326335387/שלב%20א/Backup/backup_pgadmin_2026-11-08.dump). הקובץ הועתק מאחסון pgAdmin לתיקיית ההגשה ושוחזר אל `stage_a_restore_ui_20261108`. [תוצאות השחזור](DBProject_216217489_326335387/שלב%20א/audit/restore_pgadmin.txt) ו־[SHA-256](DBProject_216217489_326335387/שלב%20א/audit/backup_pgadmin_sha256.txt) נשמרו. שתי שיטות הגיבוי משתמשות במנגנון PostgreSQL, אך דרך ההפעלה שונה בפועל: ממשק pgAdmin לעומת שורת פקודה. צילום הודעת ההצלחה נשמר ומוצג להלן.

<a name="partner-restore"></a>

#### שחזור במחשב אחר

**בוצע.** הגיבוי שוחזר במחשב השני (המחשב של מוריה) לבסיס `stage_a_partner_restore` לפי [RestoreOnPartnerComputer.md](DBProject_216217489_326335387/שלב%20א/RestoreOnPartnerComputer.md). תוצאת validate.sql נשמרה ב־[partner_restore_result.txt](DBProject_216217489_326335387/שלב%20א/audit/partner_restore_result.txt): ספירות זהות בכל שמונה הטבלאות ואפס הפרות. צילומי המסך מהמחשב השני מוצגים בסוף הדוח.

<a name="evidence"></a>

## צילומי הרצה ותוצאות

<a name="lab-evidence"></a>

### צילומי האכלוס והבדיקות

#### צילום הוכחת גיבוי pgAdmin

![גיבוי pgAdmin הסתיים בהצלחה](DBProject_216217489_326335387/שלב%20א/screenshots/pgadmin-backup-details.jpg)

#### תיעוד שלוש שיטות האכלוס והבדיקות

הצילומים הבאים מציגים את קובצי הפלט המקוריים ב־VS Code. לצדם נשמרו קוד Python, קובצי SQL ו־CSV והיומנים המלאים. פרטי כל צילום מתוארים ב־[מפתח הצילומים](#lab-photo-index).

![פלט INSERT של שיטת SQL](DBProject_216217489_326335387/שלב%20א/screenshots/method1-sql-log.jpg)

![יצירת נתונים ב־Python ופלט דטרמיניסטי זהה](DBProject_216217489_326335387/שלב%20א/screenshots/python-generation-log.jpg)

![סיום אכלוס ה־SQL שנוצר ב־Python](DBProject_216217489_326335387/שלב%20א/screenshots/method2-python-commit-log.jpg)

![ייבוא CSV אמיתי עם COPY 420](DBProject_216217489_326335387/שלב%20א/screenshots/method3-csv-log.jpg)

![ספירות ובדיקות התקינות](DBProject_216217489_326335387/שלב%20א/screenshots/validation-log.jpg)

![אימות שחזור גיבוי CLI](DBProject_216217489_326335387/שלב%20א/screenshots/restore-cli-log.jpg)

![אימות שחזור גיבוי pgAdmin](DBProject_216217489_326335387/שלב%20א/screenshots/restore-pgadmin-log.jpg)


![הרצת CREATE ו־DROP בבסיס ניסוי בלבד](DBProject_216217489_326335387/שלב%20א/screenshots/create-drop-temporary-log.jpg)

צילום זה מציג את יומן הבדיקה על בסיס זמני ייעודי, שבו נוצרו שמונה הטבלאות ונמחקו בסדר התלויות. בסיס הנתונים הראשי לא נמחק.

<a name="backup1-screenshots"></a>

### שחזור במחשב השני — צילומים

צילומי המסך וקובץ התוצאות ([partner_restore_result.txt](DBProject_216217489_326335387/שלב%20א/audit/partner_restore_result.txt)) מציגים שחזור מוצלח של גיבוי שלב א׳ במחשב השני. כל הרשומות הועברו במלואן, כולל 24,000 תוצאות, ובדיקת האילוצים החזירה PASS ואפס הפרות.

![שחזור במחשב השני, צילום 1](https://github.com/user-attachments/assets/4b8aa799-6a65-4da3-a2a9-1b17e88050d6)

![שחזור במחשב השני, צילום 2](https://github.com/user-attachments/assets/45e3fb2c-d687-4a23-861c-f31d8d36f8c3)

![שחזור במחשב השני, צילום 3](https://github.com/user-attachments/assets/a1987080-b9ec-423c-b7da-62df2bf618f3)

<a name="lab-photo-index"></a>

### מפתח צילומי ההקמה והאכלוס

הקבצים הם צילומי מסך אמיתיים שנשמרו לאחר צפייה בהם. אין כאן הדמיה של חלון מסוף או הודעת הצלחה.

- `pgadmin-backup-details.jpg`: הודעת Successfully completed בממשק pgAdmin ותוכן תהליך pg_dump.
- `pgadmin-backup-finished.jpg`: רשומת תהליך הגיבוי בממשק pgAdmin.
- `validation-log.jpg`: תצוגת יומן פלט בדיקות PostgreSQL שנשמר, כולל הספירות ותשע בדיקות תאריכים/סטטוסים.
- `method1-sql-log.jpg`: יומן הרצת SQL שמור, עם INSERT 0 380, INSERT 0 480 ו־COMMIT.
- `method3-csv-log.jpg`: יומן ייבוא CSV שמור, עם COPY 420 ו־COMMIT.
- `method2-python-insert-log.jpg`: פלט INSERT באצוות של SQL שנוצר ב־Python.
- `method2-python-commit-log.jpg`: סוף אותו יומן, כולל סנכרון המזהים ו־COMMIT.
- `python-generation-log.jpg`: פלט הרצה חוזרת של תוכנית Python, כמויות וטביעת SHA-256 המאשרת פלט זהה לקובץ האכלוס.
- `restore-cli-log.jpg`: יומן אימות שחזור גיבוי CLI לבסיס נתונים נפרד.
- `restore-pgadmin-log.jpg`: יומן אימות שחזור קובץ הגיבוי שהופק ב־pgAdmin לבסיס נתונים נפרד.

צילומי VS Code מציגים את יומני ההרצה המקוריים שנשמרו בקבצים, ולא צילום מסוף בזמן ההכנסה המקורית. קובצי הטקסט, קוד המקור ופלט SQL מצורפים בנפרד כדי לאפשר בדיקה ושחזור. צילום גיבוי pgAdmin הוא של הממשק שבו בוצעה הפעולה עצמה.

אין צילומי AI Studio, משום שהמשתמשת הורתה לדלג על שלב זה. אין צילומי מחשב השותפה, משום שהשחזור שם טרם בוצע.

- create-drop-temporary-log.jpg: יומן בדיקת CREATE ו־DROP בבסיס זמני בלבד; בסיום נותרו אפס טבלאות public.

<a name="delivery"></a>

## הגשה והכנה להגנה

<a name="lab-delivery"></a>

### מצב דרישות ההגשה

| דרישה | מצב והוכחה |
|---|---|
| 8 טבלאות ושדות לפי התרשימים המאושרים | נבדק מול הקטלוג וה־DSD; ללא שינוי מבנה |
| לפחות 6 ישויות | מתקיים; דרישת קבוצת יעקב אינה חלה |
| שני שדות DATE משמעותיים | מתקיים: PATIENT.DateOfBirth ו־LABTECHNICIAN.CertificationExpiresOn, שנוסף בתיקוני שלב ב׳ ([StageAChanges.md](#lab-migration)) |
| 500 בכל טבלה ו־20,000 בשתיים | עבר, ראו ספירות |
| שלוש שיטות אכלוס בפועל | SQL, Python ו־CSV; מקור, פלט ויומנים שמורים |
| מילון נתונים | [מילון הנתונים](#data-dictionary) |
| נרמול 3NF | ניתוח תלויות והנחות מפורט לעיל |
| ארבעת קובצי SQL | קיימים; הקמה/אכלוס/מחיקה זמנית נבדקו |
| שמירת נתונים קיימים | טביעות הרשומות המקוריות זהות לפני ואחרי |
| שתי שיטות גיבוי ושחזור מקומי | CLI ו־pgAdmin, עם בדיקת שחזור לכל קובץ |
| שחזור במחשב אחר | בוצע במחשב של מוריה; [partner_restore_result.txt](DBProject_216217489_326335387/שלב%20א/audit/partner_restore_result.txt) והצילומים בסוף הדוח |
| אפיון ב־AI Studio | קישור לאבטיפוס מצורף; יצירת מסכים אינה דרישה שנותרה לפי עדכון המגישות |
| ERD/DSD ותמונות | קובצי המקור נמצאו, אומתו מבנית ונשמרו ללא שינוי לצד התמונות |
| צילומי הוכחה | צילום ממשק גיבוי pgAdmin וצילומי יומני האכלוס, התקינות והשחזור נשמרו; ראו הגלריה וההסבר |
| Commit ו־TAG | [ענף ההגשה ב־GitHub](https://github.com/moriyakaduri/databaseproject/tree/stage-a-submission) ו־[TAG שלב א׳](https://github.com/moriyakaduri/databaseproject/tree/stage-a-2026-11-08) |

שלב א׳ הוגש בתג `stage-a-2026-11-08`. תיקוני המבנה שנעשו בשלב ב׳ מתועדים ב־[StageAChanges.md](#lab-migration).

<a name="stage-b"></a>

# שלב ב׳ — שאילתות, טרנזקציות, אילוצים ואינדקסים

**מה עשינו:** כתבנו שמונה שאילתות SELECT (ארבע מהן בשתי צורות), שלוש שאילתות DELETE ושלוש UPDATE, הדגמנו ROLLBACK ו־COMMIT, והוספנו שלושה אילוצים ושלושה אינדקסים עם מדידת זמנים. בנוסף הוספנו לטבלת עובדי המעבדה שדה DATE של תוקף ההסמכה ועדכנו את התרשימים. גיבוי: backup2. תג ההגשה: `stage-b-final`.

[↑ לתוכן העניינים](#contents)

<a name="schema-b"></a>

## עדכון הסכמה והתרשימים

<a name="updated-schema"></a>

### תרשימי המעבדה המעודכנים

בעקבות דרישת המרצה לשני מאפיינים משמעותיים מסוג DATE, הוספנו לטבלה LABTECHNICIAN את העמודה **CertificationExpiresOn** — תאריך תוקף ההסמכה של עובד המעבדה. השדה השני מסוג DATE הוא PATIENT.DateOfBirth. השינוי בוצע בפקודת ALTER TABLE:

```sql
BEGIN;
ALTER TABLE labtechnician ADD COLUMN certificationexpireson DATE;
UPDATE labtechnician
SET certificationexpireson = DATE '2026-01-01' + (365 + technicianid % 730);
ALTER TABLE labtechnician ALTER COLUMN certificationexpireson SET NOT NULL;
COMMIT;
```

העמודה החדשה משמשת בשאילתה Q6 ובעדכון U3. גם קובצי האכלוס של שלב א׳ עודכנו כך שיכניסו אותה; הפירוט נמצא ב־[StageAChanges.md](#lab-migration). השינוי שומר על 3NF, כי תאריך התוקף תלוי רק במפתח הטכנאי.

תרשימי ה־ERD וה־DSD עודכנו בהתאם (השדות מסוג DATE מסומנים בירוק). התמונות הופקו מקובצי המקור של ERDPlus שבתיקייה [diagrams](DBProject_216217489_326335387/שלב%20ב/diagrams/): [ERD-revised.erdplus](DBProject_216217489_326335387/שלב%20ב/diagrams/ERD-revised.erdplus) ו־[DSD-stage-b-verified.erdplus](DBProject_216217489_326335387/שלב%20ב/diagrams/DSD-stage-b-verified.erdplus).

#### ERD מעודכן

![ERD מעודכן](DBProject_216217489_326335387/שלב%20ב/diagrams/updated-erd.png)

#### DSD מעודכן

![DSD מעודכן](DBProject_216217489_326335387/שלב%20ב/diagrams/updated-dsd.png)

<a name="lab-migration"></a>

### תוקף הסמכת טכנאים ועדכון הסכמה

אין טבלת DAT/Date בסכמה. נשמרו שמונה הטבלאות וכל המפתחות והקשרים. `patient.dateofbirth` נשאר DATE. נוספה עמודה שנייה משמעותית מסוג DATE:

```sql
-- בתוך CREATE TABLE LABTECHNICIAN, אחרי CertificationNumber:
CertificationExpiresOn DATE NOT NULL,
```

בבסיס קיים משתמשים פעם אחת ב-[StageA_Migration.sql](DBProject_216217489_326335387/שלב%20ב/StageA_Migration.sql), אחרי גיבוי. הקובץ נבדק על עותק של הבסיס המקורי. בבסיס ריק משתמשים ב-createTables.sql המעודכן; אין להריץ את המיגרציה לאחריו, כי העמודה כבר קיימת. אין ערך DEFAULT קבוע לתוקף רישיון; האכלוס מספק תאריכים מפורשים.

#### התאמת האכלוס

1. `SQLInsert/baseSeed.sql`: נוספה CertificationExpiresOn לרשימת עמודות הכנסת הטכנאים, ונוסף הביטוי `DATE '2026-01-01' + (365 + i % 730)` ל-SELECT.
2. `DataImportFiles/technicians.csv`: נוספה עמודת certificationexpireson עם אותו חישוב לפי מזהה הטכנאי; 420 הרשומות והערכים הישנים נשמרו.
3. `DataImportFiles/import.sql`: נוספה certificationexpireson לרשימת עמודות COPY.
4. `Programing/generate_data.py` ו-generated.sql אינם מכניסים טכנאים, ולכן אין צורך לשנותם. ספירות הפלט נשמרו.

לא שונו TIMESTAMP ל-DATE, כדי לא לאבד שעות הזמנה, התחלה, סיום ותוצאות. TEXT ו-BOOLEAN הם טיפוסי PostgreSQL מתאימים להערות ארוכות ולדגלים; מספרי טלפון ומספרי זיהוי נשארים VARCHAR לשמירת אפסים מובילים. הערך המספרי של התוצאה נשאר NUMERIC(12,3).

#### ERD / DSD

בישות LabTechnician יש להוסיף מאפיין רגיל CertificationExpiresOn. בטבלת LABTECHNICIAN בתרשים DSD יש להוסיף עמודה באותו שם, טיפוס DATE, חובה, ללא PK/FK/UNIQUE. אין שינוי בקשרים או בריבוי. בקובצי DSD המקוריים יש טיפוסי INT כמצייני מקום גם לשדות אחרים; לפני ייצוא התרשים המעודכן יש להתאים את הטיפוסים ל-createTables.sql, לרבות DATE לתאריך לידה, VARCHAR למחרוזות ו-NUMERIC לערך תוצאה.

קובצי התרשימים והתמונות המקוריים נשמרו. עדיין נדרש עדכון וייצוא ב-ERDPlus, ובדיקה חזותית של approved-erd.jpeg ושל approved-dsd.png. אין לייחס לתמונות הישנות אישור לתוספת החדשה.

#### בדיקה שנערכה

הקמה מאפס ב-PostgreSQL 16.15: patient=3,000; doctor=500; testtype=500; labtechnician=500; testorder=5,000; labtest=30,000; testresult=24,000; labalert=3,157. סך הכול 66,657. נבדקו מפתחות, NULL, אילוצים, מועדים וקשרים. המיגרציה נבדקה על עותק נפרד ונמצאה משמרת כל ערך קודם. בסיס הנתונים המקורי לא שונה.

ניתוח 3NF וההנחות העסקיות מפורטים ב-[דוח שלב ב׳](#query-files). הגיבויים והראיות הישנים נשמרו כגרסה היסטורית; backup2 הוא גיבוי מעודכן של בסיס הבדיקה החדש.

<a name="lab-diagram-sources"></a>

### מקורות התרשימים ואימותם

#### התרשימים המלאים המעודכנים

קובצי המקור יובאו ונבדקו ב-ERDPlus. לאחר שגם המשתמשת דיווחה שהורדה ידנית באמצעות Download image נכשלת, נוצרו התמונות הבאות מקובצי המקור המאומתים באמצעות מחולל מקומי. **אלה תמונות מלאות של המודל המעודכן, ולא צילומי מסך או הורדות PNG מקוריות מהאתר.** פריסת הרכיבים הורחבה לשיפור הקריאות; הישויות, השדות, המפתחות והקשרים נשמרו. התמונות הישנות של שלב א׳ נשמרו ללא שינוי ואינן מייצגות את העמודה החדשה.

##### ERD מעודכן

התרשים כולל שמונה ישויות, 46 מאפיינים ושבעה קשרים. שני מאפייני DATE משמעותיים מודגשים בירוק. קו תוקף ההסמכה מחובר ישירות לטכנאי, ומיקומו שונה בתצוגה המקומית כדי שלא יחצה את מאפיין המפתח. ריבוי הקשרים נשמר מהמקור שנבדק באתר.

![ERD מלא מעודכן](DBProject_216217489_326335387/שלב%20ב/diagrams/updated-erd.png)

[PNG ברזולוציה מלאה](DBProject_216217489_326335387/שלב%20ב/diagrams/updated-erd.png) · [JPEG](DBProject_216217489_326335387/שלב%20ב/diagrams/updated-erd.jpeg) · [SVG וקטורי](DBProject_216217489_326335387/שלב%20ב/diagrams/updated-erd.svg) · [מקור ERDPlus](DBProject_216217489_326335387/שלב%20ב/diagrams/ERD-revised.erdplus)

##### DSD מעודכן

התרשים מציג את כל שמונה הטבלאות, 53 העמודות ושבעת המפתחות הזרים, לרבות טיפוסים, אורכי מחרוזות, אפשרות NULL, מפתחות ראשיים וייחודיות. TechnicianID בבדיקה הוא אופציונלי, ולכן מסומן 0..1 בצד הטכנאי; LabTestID בתוצאה ייחודי, ולכן נשמר הקשר 1 מול 0..1 בין בדיקה לתוצאה. UQ נבדק מול createTables.sql. התמונות נבדקו חזותית לאחר יצירתן.

![DSD מלא מעודכן](DBProject_216217489_326335387/שלב%20ב/diagrams/updated-dsd.png)

[PNG ברזולוציה מלאה](DBProject_216217489_326335387/שלב%20ב/diagrams/updated-dsd.png) · [SVG וקטורי](DBProject_216217489_326335387/שלב%20ב/diagrams/updated-dsd.svg) · [מקור ERDPlus סופי](DBProject_216217489_326335387/שלב%20ב/diagrams/DSD-stage-b-verified.erdplus)

יצירה חוזרת: `python audit/render_verified_diagrams.py`. רישום תכולה, ספירות ו-SHA-256 נמצא ב-[local_diagram_rendering.json](DBProject_216217489_326335387/שלב%20ב/audit/local_diagram_rendering.json). אין צורך להמשיך לנסות את כפתור ההורדה לצורך צפייה בתמונות האלה. אם תידרש דווקא הורדה מקורית מהאתר, התקלה בכפתור נותרה פתוחה ויש לבדוק אותה בדפדפן אחר או מול האתר.


פקודת Download image נכשלה דרך כלי השליטה וגם בלחיצה ידנית של המשתמשת. לכן נוצרו תמונות מלאות מקומית מקובצי המקור שאומתו באתר; הן מוצגות בסעיף התרשימים המלאים להלן, עם ציון אופן הפקתן. הצילומים הבאים נשמרו כראיות לבדיקה באתר בלבד.

<a name="queries"></a>

## שאילתות, טרנזקציות, אילוצים ואינדקסים

<a name="query-files"></a>

### שאילתות וקובצי SQL

בשלב זה תשאלנו את בסיס הנתונים שנבנה ואוכלס בשלב א׳: שמונה טבלאות ו־66,657 רשומות. כתבנו שאילתות SELECT, DELETE ו־UPDATE, הדגמנו ROLLBACK ו־COMMIT, הוספנו שלושה אילוצים ושלושה אינדקסים, ויצרנו גיבוי מעודכן.

| קובץ | תוכן |
|---|---|
| [Queries.sql](DBProject_216217489_326335387/שלב%20ב/Queries.sql) | 8 שאילתות SELECT (ארבע מהן בשתי צורות, ובסך הכול 12 מימושים), 3 שאילתות DELETE ו־3 שאילתות UPDATE |
| [Constraints.sql](DBProject_216217489_326335387/שלב%20ב/Constraints.sql) | שלושה אילוצים חדשים ב־ALTER TABLE, ושלוש הכנסות שסותרות אותם |
| [RollbackCommit.sql](DBProject_216217489_326335387/שלב%20ב/RollbackCommit.sql) | הדגמת ROLLBACK והדגמת COMMIT |
| [Index.sql](DBProject_216217489_326335387/שלב%20ב/Index.sql) | שלושה אינדקסים, עם מדידת זמן ריצה לפני ואחרי כל אחד |
| [backup2.dump](DBProject_216217489_326335387/שלב%20ב/backup2.dump) | גיבוי מעודכן של בסיס הנתונים |
| [StageA_Migration.sql](DBProject_216217489_326335387/שלב%20ב/StageA_Migration.sql) | שינוי מבנה הטבלה LABTECHNICIAN באמצעות ALTER TABLE ([תרשימי המעבדה המעודכנים](#updated-schema)) |
| [PartnerValidation.sql](DBProject_216217489_326335387/שלב%20ב/PartnerValidation.sql) | בדיקת תקינות אחרי שחזור הגיבוי |
| [screenshots](DBProject_216217489_326335387/שלב%20ב/screenshots/) | צילומי המסך מ־pgAdmin ([נספח כל הצילומים](#query-photo-gallery)) |
| [diagrams](DBProject_216217489_326335387/שלב%20ב/diagrams/) | ERD ו־DSD מעודכנים וקובצי המקור של ERDPlus |
| [audit](DBProject_216217489_326335387/שלב%20ב/audit/) | יומני הרצה, תוכניות ביצוע (EXPLAIN) ומדידות זמנים |

#### התאמת השאילתות למסכי המערכת

השאילתות נכתבו עבור ארבעת המסכים שהוגדרו בשלב א׳, כדי שאפשר יהיה לחבר אותן לממשק בשלב הסופי. כל שאילתה מחזירה יותר משתי עמודות, ובהן שמות ולא רק מזהים.

| מסך | שאילתות |
|---|---|
| ניהול מטופלים | Q3 — התוצאה האחרונה של כל מטופל |
| הזמנת בדיקות | Q1 — עומס חודשי לרופא · Q5 — פילוח הזמנות לפי תאריך ועדיפות · D3 · U1 |
| ניהול בדיקות מעבדה | Q4 — סוגי בדיקות עמוסים · Q6 — תוקף הסמכת טכנאים · Q7 — תור הזמנות ממתינות · D2 · U3 |
| תוצאות והתראות | Q2 — מטופלים עם התראות פתוחות · Q8 — חריגות לפי רופא וקטגוריה · D1 · U2 |

<a name="select-alternatives"></a>

### שאילתות SELECT בשתי צורות (Q1–Q4)

כל שאילתה נכתבה בשתי צורות שמחזירות בדיוק אותה תוצאה. השוויון נבדק ב־EXCEPT ALL בשני הכיוונים ([יומן הבדיקה](DBProject_216217489_326335387/שלב%20ב/audit/04_equivalence.txt)). זמני הריצה נמדדו ב־EXPLAIN ANALYZE על אותו בסיס נתונים, ותוכניות הביצוע המלאות שמורות בתיקייה [audit](DBProject_216217489_326335387/שלב%20ב/audit/) (Q1A_plan.txt וכן הלאה). בצילומי התוצאה מוצגות עד חמש שורות.

| זוג | צורה A (ms) | צורה B (ms) | היעילה יותר |
|---|---:|---:|---|
| Q1 | 23.784 | 5,024.153 | A — פי 200 בערך |
| Q2 | 11.944 | 19,496.062 | A — פי 1,600 בערך |
| Q3 | 37.841 | 40.125 | A — מעט |
| Q4 | 30.692 | 31.239 | שקולות בפועל |

#### Q1 — עומס בדיקות חודשי לכל רופא

**תיאור:** לכל רופא ולכל חודש (שנה וחודש מתוך מועד ההזמנה) מוצג מספר הבדיקות שהרופא הזמין, וכמה מהן הושלמו. השאילתה מצרפת את DOCTOR, ‏TESTORDER ו־LABTEST, מפרקת את התאריך לשנה ולחודש, מקבצת ב־GROUP BY וממיינת ב־ORDER BY. 600 שורות. המסך: הזמנת בדיקות.

**צורה A** — צירוף שלוש הטבלאות וקיבוץ אחד ב־GROUP BY.

```sql
SELECT d.doctorid, d.firstname, d.lastname,
       EXTRACT(YEAR FROM o.orderedat)::int AS order_year,
       EXTRACT(MONTH FROM o.orderedat)::int AS order_month,
       COUNT(*) AS test_count,
       COUNT(*) FILTER (WHERE l.status='Completed') AS completed_count
FROM doctor d JOIN testorder o USING(doctorid) JOIN labtest l USING(orderid)
GROUP BY d.doctorid, EXTRACT(YEAR FROM o.orderedat), EXTRACT(MONTH FROM o.orderedat)
ORDER BY order_year, order_month, d.doctorid;
```

| צילום הרצה | צילום תוצאה |
|---|---|
| ![צילום הרצה](DBProject_216217489_326335387/שלב%20ב/screenshots/Q1A-run.jpg) | ![צילום תוצאה](DBProject_216217489_326335387/שלב%20ב/screenshots/Q1A-result.jpg) |

**צורה B** — CTE שמחשב את צירופי רופא־חודש, ושתי תתי־שאילתות מתואמות שסופרות לכל שורה.

```sql
WITH months AS (
 SELECT DISTINCT d.doctorid, d.firstname, d.lastname,
        EXTRACT(YEAR FROM o.orderedat)::int AS order_year,
        EXTRACT(MONTH FROM o.orderedat)::int AS order_month
 FROM doctor d JOIN testorder o USING(doctorid) JOIN labtest l USING(orderid)
)
SELECT m.*,
 (SELECT COUNT(*) FROM testorder o JOIN labtest l USING(orderid)
  WHERE o.doctorid=m.doctorid AND EXTRACT(YEAR FROM o.orderedat)=m.order_year
    AND EXTRACT(MONTH FROM o.orderedat)=m.order_month) AS test_count,
 (SELECT COUNT(*) FROM testorder o JOIN labtest l USING(orderid)
  WHERE o.doctorid=m.doctorid AND EXTRACT(YEAR FROM o.orderedat)=m.order_year
    AND EXTRACT(MONTH FROM o.orderedat)=m.order_month
    AND l.status='Completed') AS completed_count
FROM months m ORDER BY order_year, order_month, doctorid;
```

| צילום הרצה | צילום תוצאה |
|---|---|
| ![צילום הרצה](DBProject_216217489_326335387/שלב%20ב/screenshots/Q1B-run.jpg) | ![צילום תוצאה](DBProject_216217489_326335387/שלב%20ב/screenshots/Q1B-result.jpg) |

**ההבדל ביעילות:** **צורה A יעילה יותר בהרבה** (23.8 ms לעומת 5,024 ms). צורה A עוברת פעם אחת על 30,000 הבדיקות ומקבצת אותן. בצורה B כל אחת משתי תתי־השאילתות רצה 600 פעמים, פעם לכל שורת רופא־חודש. בכל ריצה היא סורקת מחדש את LABTEST ואת TESTORDER ומחשבת EXTRACT על כל שורה, ולכן אי אפשר להיעזר באינדקס. בתוכנית הביצוע זה נראה כ־SubPlan עם ‎loops=600.

#### Q2 — מטופלים עם שתי התראות פתוחות או יותר

**תיאור:** לכל מטופל מוצג מספר ההתראות הפתוחות שלו, וכמה מהן בחומרה High או Critical. מוצגים רק מטופלים עם שתי התראות פתוחות לפחות, ממוינים מהרב אל המעט. השאילתה מצרפת חמש טבלאות: PATIENT, ‏TESTORDER, ‏LABTEST, ‏TESTRESULT ו־LABALERT. 327 שורות. המסך: תוצאות והתראות.

**צורה A** — סינון ההתראות הפתוחות, צירוף, GROUP BY ו־HAVING.

```sql
SELECT p.patientid, p.firstname, p.lastname, COUNT(*) AS open_alerts,
       COUNT(*) FILTER (WHERE a.severity IN ('High','Critical')) AS high_alerts
FROM patient p JOIN testorder o USING(patientid) JOIN labtest l USING(orderid)
JOIN testresult r USING(labtestid) JOIN labalert a USING(resultid)
WHERE a.status='Open'
GROUP BY p.patientid HAVING COUNT(*)>=2
ORDER BY open_alerts DESC, p.patientid;
```

| צילום הרצה | צילום תוצאה |
|---|---|
| ![צילום הרצה](DBProject_216217489_326335387/שלב%20ב/screenshots/Q2A-run.jpg) | ![צילום תוצאה](DBProject_216217489_326335387/שלב%20ב/screenshots/Q2A-result.jpg) |

**צורה B** — לכל מטופל תתי־שאילתות מתואמות שסופרות את ההתראות, וסינון בשאילתה החיצונית.

```sql
WITH totals AS (
 SELECT p.patientid, p.firstname, p.lastname,
 (SELECT COUNT(*) FROM testorder o JOIN labtest l USING(orderid)
  JOIN testresult r USING(labtestid) JOIN labalert a USING(resultid)
  WHERE o.patientid=p.patientid AND a.status='Open') AS open_alerts,
 (SELECT COUNT(*) FROM testorder o JOIN labtest l USING(orderid)
  JOIN testresult r USING(labtestid) JOIN labalert a USING(resultid)
  WHERE o.patientid=p.patientid AND a.status='Open'
    AND a.severity IN ('High','Critical')) AS high_alerts
 FROM patient p
)
SELECT * FROM totals WHERE open_alerts>=2 ORDER BY open_alerts DESC, patientid;
```

| צילום הרצה | צילום תוצאה |
|---|---|
| ![צילום הרצה](DBProject_216217489_326335387/שלב%20ב/screenshots/Q2B-run.jpg) | ![צילום תוצאה](DBProject_216217489_326335387/שלב%20ב/screenshots/Q2B-result.jpg) |

**ההבדל ביעילות:** **צורה A יעילה יותר בהרבה** (11.9 ms לעומת 19,496 ms). צורה A מסננת קודם את ההתראות הפתוחות, שהן קבוצה קטנה, ומקבצת פעם אחת. צורה B מריצה את תתי־השאילתות לכל אחד מ־3,000 המטופלים, גם למטופלים שאין להם התראות כלל, וכל הרצה מצרפת מחדש ארבע טבלאות (‎loops=3000 בתוכנית). תת־השאילתה הראשונה מחושבת פעם נוספת גם לצורך הסינון.

#### Q3 — התוצאה האחרונה של כל מטופל

**תיאור:** לכל מטופל מוצגת תוצאת הבדיקה האחרונה שלו: שם הבדיקה, הערך, המועד וסימון החריגה. אם יש שתי תוצאות באותו מועד, נבחרת זו עם ResultID הגבוה יותר. השאילתה מצרפת חמש טבלאות. 3,000 שורות. המסך: ניהול מטופלים (תיק מטופל).

**צורה A** — פונקציית חלון ROW_NUMBER לפי מטופל, ובחירת השורה הראשונה.

```sql
WITH ranked AS (
 SELECT p.patientid, p.firstname, p.lastname, tt.testname,
        r.resultid, r.resultedat, r.numericvalue, r.textvalue, r.isabnormal,
        ROW_NUMBER() OVER (PARTITION BY p.patientid
                          ORDER BY r.resultedat DESC, r.resultid DESC) AS rn
 FROM patient p JOIN testorder o USING(patientid) JOIN labtest l USING(orderid)
 JOIN testtype tt USING(testtypeid) JOIN testresult r USING(labtestid)
)
SELECT patientid, firstname, lastname, testname, resultid, resultedat,
       numericvalue, textvalue, isabnormal
FROM ranked WHERE rn=1 ORDER BY patientid;
```

| צילום הרצה | צילום תוצאה |
|---|---|
| ![צילום הרצה](DBProject_216217489_326335387/שלב%20ב/screenshots/Q3A-run.jpg) | ![צילום תוצאה](DBProject_216217489_326335387/שלב%20ב/screenshots/Q3A-result.jpg) |

**צורה B** — NOT EXISTS: נבחרת תוצאה רק אם לאותו מטופל אין תוצאה מאוחרת ממנה.

```sql
SELECT p.patientid, p.firstname, p.lastname, tt.testname,
       r.resultid, r.resultedat, r.numericvalue, r.textvalue, r.isabnormal
FROM patient p JOIN testorder o USING(patientid) JOIN labtest l USING(orderid)
JOIN testtype tt USING(testtypeid) JOIN testresult r USING(labtestid)
WHERE NOT EXISTS (
 SELECT 1 FROM testorder o2 JOIN labtest l2 USING(orderid)
 JOIN testresult r2 USING(labtestid)
 WHERE o2.patientid=p.patientid
   AND (r2.resultedat,r2.resultid)>(r.resultedat,r.resultid)
)
ORDER BY p.patientid;
```

| צילום הרצה | צילום תוצאה |
|---|---|
| ![צילום הרצה](DBProject_216217489_326335387/שלב%20ב/screenshots/Q3B-run.jpg) | ![צילום תוצאה](DBProject_216217489_326335387/שלב%20ב/screenshots/Q3B-result.jpg) |

**ההבדל ביעילות:** **צורה A יעילה מעט יותר** (37.8 ms לעומת 40.1 ms). צורה A ממיינת את התוצאות לפי מטופל ומועד, ועוברת עליהן פעם אחת (WindowAgg). בצורה B המתכנן הופך את NOT EXISTS ל־Hash Anti Join, ולכן ההפרש קטן. ובכל זאת, B משווה כל תוצאה לכל שאר התוצאות של אותו מטופל, כך שהעבודה גדלה בריבוע מספר התוצאות למטופל. לכן A עדיפה, וככל שיצטברו תוצאות היתרון שלה יגדל.

#### Q4 — סוגי בדיקות שעומסם מעל הממוצע

**תיאור:** לכל סוג בדיקה מוצג מספר הבדיקות שבוצעו ממנו ומספר המטופלים השונים. מוצגים רק סוגים שמספר הבדיקות שלהם גבוה מהממוצע בקטלוג. LEFT JOIN מבטיח שגם סוגים ללא בדיקות ייכללו בחישוב הממוצע. 20 שורות. המסך: ניהול בדיקות מעבדה (תכנון משאבים).

**צורה A** — CTE ותת־שאילתה שמחשבת את הממוצע.

```sql
WITH counts AS (
 SELECT tt.testtypeid, tt.testname, tt.category, COUNT(l.labtestid) AS test_count,
        COUNT(DISTINCT o.patientid) AS patient_count
 FROM testtype tt LEFT JOIN labtest l USING(testtypeid)
 LEFT JOIN testorder o USING(orderid)
 GROUP BY tt.testtypeid
)
SELECT * FROM counts WHERE test_count>(SELECT AVG(test_count) FROM counts)
ORDER BY test_count DESC, testtypeid;
```

| צילום הרצה | צילום תוצאה |
|---|---|
| ![צילום הרצה](DBProject_216217489_326335387/שלב%20ב/screenshots/Q4A-run.jpg) | ![צילום תוצאה](DBProject_216217489_326335387/שלב%20ב/screenshots/Q4A-result.jpg) |

**צורה B** — פונקציית חלון AVG(COUNT(...)) OVER ()‎ באותו מעבר.

```sql
WITH counts AS (
 SELECT tt.testtypeid, tt.testname, tt.category, COUNT(l.labtestid) AS test_count,
        COUNT(DISTINCT o.patientid) AS patient_count,
        AVG(COUNT(l.labtestid)) OVER () AS mean_count
 FROM testtype tt LEFT JOIN labtest l USING(testtypeid)
 LEFT JOIN testorder o USING(orderid)
 GROUP BY tt.testtypeid
)
SELECT testtypeid,testname,category,test_count,patient_count FROM counts
WHERE test_count>mean_count ORDER BY test_count DESC,testtypeid;
```

| צילום הרצה | צילום תוצאה |
|---|---|
| ![צילום הרצה](DBProject_216217489_326335387/שלב%20ב/screenshots/Q4B-run.jpg) | ![צילום תוצאה](DBProject_216217489_326335387/שלב%20ב/screenshots/Q4B-result.jpg) |

**ההבדל ביעילות:** **שתי הצורות שקולות בפועל** (30.7 ms לעומת 31.2 ms). בשתיהן אותן סריקות, אותו מיון ואותם 464 Buffers, והפרש של פחות מ־2% הוא בתחום רעש המדידה. מבחינה תאורטית B יעילה מעט יותר: היא מחשבת את הממוצע ב־WindowAgg באותו מעבר, בעוד A סורקת את ה־CTE פעמיים, פעם לחישוב הממוצע ופעם לסינון. לכן העלות המוערכת של B נמוכה במעט.

<a name="select-additional"></a>

### שאילתות SELECT נוספות (Q5–Q8)

#### Q5 — פילוח הזמנות לפי יום, חודש, שנה ועדיפות

**תיאור:** לכל יום (שנה, חודש ויום מתוך מועד ההזמנה) ולכל רמת עדיפות מוצגים מספר ההזמנות, מספר המטופלים השונים ומספר הרופאים השונים. השאילתה מפרקת את התאריך ליום, חודש ושנה. 588 שורות. המסך: הזמנת בדיקות (תמונת עומס).

```sql
SELECT EXTRACT(YEAR FROM o.orderedat)::int AS order_year,
       EXTRACT(MONTH FROM o.orderedat)::int AS order_month,
       EXTRACT(DAY FROM o.orderedat)::int AS order_day, o.priority,
       COUNT(DISTINCT o.orderid) AS order_count,
       COUNT(DISTINCT p.patientid) AS patient_count,
       COUNT(DISTINCT d.doctorid) AS doctor_count
FROM testorder o JOIN patient p USING(patientid) JOIN doctor d USING(doctorid)
GROUP BY 1,2,3,o.priority ORDER BY 1,2,3,o.priority;
```

| צילום הרצה | צילום תוצאה |
|---|---|
| ![צילום הרצה](DBProject_216217489_326335387/שלב%20ב/screenshots/Q5-run.jpg) | ![צילום תוצאה](DBProject_216217489_326335387/שלב%20ב/screenshots/Q5-result.jpg) |

#### Q6 — תוקף הסמכת טכנאים ועומס עבודה

**תיאור:** מוצגים הטכנאים שתוקף ההסמכה שלהם מסתיים עד 450 יום אחרי תאריך הייחוס 12.11.2026, כולל הסמכות שכבר פגו. לכל טכנאי מוצגים תאריך התוקף, השנה והחודש שלו, מספר הימים שנותרו, מספר הבדיקות שהוקצו לו ומספר המטופלים. השאילתה משתמשת בשדה ה־DATE החדש ובחשבון תאריכים. 400 שורות. המסך: ניהול בדיקות מעבדה (שיוך טכנאים).

```sql
SELECT t.technicianid,t.firstname,t.lastname,t.certificationexpireson,
       EXTRACT(YEAR FROM t.certificationexpireson)::int AS expiry_year,
       EXTRACT(MONTH FROM t.certificationexpireson)::int AS expiry_month,
       t.certificationexpireson-DATE '2026-11-12' AS days_until_expiry,
       COUNT(l.labtestid) AS assigned_tests,
       COUNT(DISTINCT o.patientid) AS patients
FROM labtechnician t LEFT JOIN labtest l USING(technicianid)
LEFT JOIN testorder o USING(orderid)
WHERE t.certificationexpireson<=DATE '2026-11-12'+450
GROUP BY t.technicianid ORDER BY t.certificationexpireson,t.technicianid;
```

| צילום הרצה | צילום תוצאה |
|---|---|
| ![צילום הרצה](DBProject_216217489_326335387/שלב%20ב/screenshots/Q6-run.jpg) | ![צילום תוצאה](DBProject_216217489_326335387/שלב%20ב/screenshots/Q6-result.jpg) |

#### Q7 — תור הזמנות עם בדיקות ממתינות

**תיאור:** מוצגות ההזמנות שיש בהן בדיקות במצב Scheduled או InProgress, ושמספר הבדיקות הממתינות בהן גבוה מהממוצע או שווה לו. לכל הזמנה מוצגים שם המטופל, שם הרופא, העדיפות ומועד ההזמנה. השאילתה משתמשת ב־CTE ובתת־שאילתה עם AVG. 1,000 שורות. המסך: ניהול בדיקות מעבדה (תור עבודה).

```sql
WITH pending AS (
 SELECT o.orderid,p.firstname,p.lastname,d.firstname AS doctor_firstname,
        d.lastname AS doctor_lastname,o.priority,o.orderedat,
        COUNT(*) AS pending_tests
 FROM testorder o JOIN patient p USING(patientid) JOIN doctor d USING(doctorid)
 JOIN labtest l USING(orderid)
 WHERE l.status IN ('Scheduled','InProgress')
 GROUP BY o.orderid,p.patientid,d.doctorid
)
SELECT * FROM pending WHERE pending_tests>=(SELECT AVG(pending_tests) FROM pending)
ORDER BY pending_tests DESC,orderedat,orderid;
```

| צילום הרצה | צילום תוצאה |
|---|---|
| ![צילום הרצה](DBProject_216217489_326335387/שלב%20ב/screenshots/Q7-run.jpg) | ![צילום תוצאה](DBProject_216217489_326335387/שלב%20ב/screenshots/Q7-result.jpg) |

#### Q8 — תוצאות חריגות לפי רופא וקטגוריית בדיקה

**תיאור:** לכל רופא ולכל קטגוריית בדיקה מוצגים מספר התוצאות החריגות שיש להן התראה פתוחה, מספר המטופלים השונים ומועד התוצאה החריגה האחרונה. מוצגים רק צירופים עם שתי תוצאות כאלה לפחות. EXISTS מונע ספירה כפולה של תוצאה שיש לה כמה התראות. 234 שורות. המסך: תוצאות והתראות.

```sql
SELECT d.doctorid,d.firstname,d.lastname,tt.category,
       COUNT(*) AS abnormal_results,
       COUNT(DISTINCT o.patientid) AS patients,
       MAX(r.resultedat) AS latest_abnormal
FROM doctor d JOIN testorder o USING(doctorid) JOIN labtest l USING(orderid)
JOIN testtype tt USING(testtypeid) JOIN testresult r USING(labtestid)
WHERE r.isabnormal AND EXISTS (
 SELECT 1 FROM labalert a WHERE a.resultid=r.resultid AND a.status='Open'
)
GROUP BY d.doctorid,tt.category HAVING COUNT(*)>=2
ORDER BY abnormal_results DESC,d.doctorid,tt.category;
```

| צילום הרצה | צילום תוצאה |
|---|---|
| ![צילום הרצה](DBProject_216217489_326335387/שלב%20ב/screenshots/Q8-run.jpg) | ![צילום תוצאה](DBProject_216217489_326335387/שלב%20ב/screenshots/Q8-result.jpg) |

<a name="delete-queries"></a>

### שאילתות DELETE

כל פקודת שינוי הורצה בתוך טרנזקציה (BEGIN, הפקודה ואז ROLLBACK), כדי שמספר הרשומות באכלוס לא ירד. כך גם מופיע בקובץ Queries.sql. עבור כל פקודה צולמו שלושה שלבים:

- **לפני** — הרשומות שעומדות להימחק או להתעדכן;
- **הרצה** — הפקודה עם RETURNING, שמציג את הרשומות שהושפעו;
- **אחרי** — אותן רשומות, עוד באותה טרנזקציה ולפני ה־ROLLBACK.

בצילומי ה"אחרי" של המחיקות, הערך NULL בעמודות מראה שהרשומה כבר אינה קיימת בטבלה.

#### D1 — מחיקת התראות ישנות שכבר טופלו

**תיאור:** נמחקות התראות במצב Acknowledged או Resolved שאושרו לפני 1.7.2026, ורק אם הבדיקה הושלמה ויש לה תוצאה. השאילתה מצרפת את LABALERT, ‏TESTRESULT ו־LABTEST. נמחקו 1,152 שורות. המסך: תוצאות והתראות.

```sql
DELETE FROM labalert a USING testresult r,labtest l
WHERE a.resultid=r.resultid AND r.labtestid=l.labtestid
  AND a.status IN ('Acknowledged','Resolved')
  AND a.acknowledgedat<TIMESTAMP '2026-07-01' AND l.status='Completed'
RETURNING a.alertid,a.resultid,a.status,a.acknowledgedat;
```

| לפני | הרצה | אחרי |
|---|---|---|
| ![לפני](DBProject_216217489_326335387/שלב%20ב/screenshots/D1-before-result.jpg) | ![הרצה](DBProject_216217489_326335387/שלב%20ב/screenshots/D1-after-run.jpg) | ![אחרי](DBProject_216217489_326335387/שלב%20ב/screenshots/D1-after-result.jpg) |

#### D2 — מחיקת בדיקות מתוכננות ישנות שאין להן תוצאה

**תיאור:** נמחקות בדיקות במצב Scheduled, מהזמנות שנפתחו לפני 1.4.2026, שאין להן תוצאה. נמחקת רק בדיקה שיש בהזמנה שלה בדיקה נוספת שאינה מתוכננת, כדי שההזמנה לא תישאר ריקה. השאילתה משתמשת ב־NOT EXISTS וב־EXISTS. נמחקו 918 שורות. המסך: ניהול בדיקות מעבדה.

```sql
DELETE FROM labtest l USING testorder o
WHERE l.orderid=o.orderid AND l.status='Scheduled'
  AND o.orderedat<TIMESTAMP '2026-04-01'
  AND NOT EXISTS (SELECT 1 FROM testresult r WHERE r.labtestid=l.labtestid)
  AND EXISTS (SELECT 1 FROM labtest other
              WHERE other.orderid=l.orderid AND other.labtestid<>l.labtestid
                AND other.status<>'Scheduled')
RETURNING l.labtestid,l.orderid,l.status,l.scheduledat;
```

| לפני | הרצה | אחרי |
|---|---|---|
| ![לפני](DBProject_216217489_326335387/שלב%20ב/screenshots/D2-before-result.jpg) | ![הרצה](DBProject_216217489_326335387/שלב%20ב/screenshots/D2-after-run.jpg) | ![אחרי](DBProject_216217489_326335387/שלב%20ב/screenshots/D2-after-result.jpg) |

#### D3 — מחיקת רופאי הדגמה שאין להם הזמנות

**תיאור:** נמחקים רופאים שמספר הרישיון שלהם מתחיל ב־DEMO-LIC-, שאין להם אף הזמנה, ורק אם ההתמחות שלהם ממשיכה להיות מיוצגת בידי רופא פעיל אחר. נמחקו 76 שורות. המסך: הזמנת בדיקות (רשימת רופאים).

```sql
DELETE FROM doctor d
WHERE d.licensenumber LIKE 'DEMO-LIC-%'
  AND NOT EXISTS (SELECT 1 FROM testorder o WHERE o.doctorid=d.doctorid)
  AND EXISTS (SELECT 1 FROM doctor active JOIN testorder o USING(doctorid)
              WHERE active.specialty=d.specialty AND active.doctorid<>d.doctorid)
RETURNING d.doctorid,d.firstname,d.lastname,d.specialty;
```

| לפני | הרצה | אחרי |
|---|---|---|
| ![לפני](DBProject_216217489_326335387/שלב%20ב/screenshots/D3-before-result.jpg) | ![הרצה](DBProject_216217489_326335387/שלב%20ב/screenshots/D3-after-run.jpg) | ![אחרי](DBProject_216217489_326335387/שלב%20ב/screenshots/D3-after-result.jpg) |

<a name="update-queries"></a>

### שאילתות UPDATE

השאילתות הורצו ותועדו באותה שיטה כמו המחיקות: לפני, הרצה ואחרי, ובסוף ROLLBACK. בצילומי ה"אחרי" רואים את אותן רשומות עם הערך החדש.

#### U1 — הסלמת עדיפות הזמנות ל־STAT

**תיאור:** עדיפות ההזמנה משתנה ל־STAT בהזמנות שיש בהן תוצאה חריגה עם התראה פתוחה בחומרה High או Critical. השאילתה משתמשת ב־EXISTS על צירוף של שלוש טבלאות. עודכנו 582 שורות. המסך: הזמנת בדיקות.

```sql
UPDATE testorder o SET priority='STAT'
WHERE o.priority<>'STAT' AND EXISTS (
 SELECT 1 FROM labtest l JOIN testresult r USING(labtestid)
 JOIN labalert a USING(resultid)
 WHERE l.orderid=o.orderid AND r.isabnormal AND a.status='Open'
   AND a.severity IN ('High','Critical')
)
RETURNING o.orderid,o.patientid,o.doctorid,o.priority;
```

| לפני | הרצה | אחרי |
|---|---|---|
| ![לפני](DBProject_216217489_326335387/שלב%20ב/screenshots/U1-before-result.jpg) | ![הרצה](DBProject_216217489_326335387/שלב%20ב/screenshots/U1-after-run.jpg) | ![אחרי](DBProject_216217489_326335387/שלב%20ב/screenshots/U1-after-result.jpg) |

#### U2 — סגירת התראות שאושרו

**תיאור:** התראות במצב Acknowledged שאושרו לפני 1.7.2026, בבדיקות שהושלמו, עוברות למצב Resolved. השאילתה מצרפת את LABALERT, ‏TESTRESULT, ‏LABTEST ו־TESTORDER. עודכנו 914 שורות. המסך: תוצאות והתראות.

```sql
UPDATE labalert a SET status='Resolved'
FROM testresult r JOIN labtest l USING(labtestid) JOIN testorder o USING(orderid)
WHERE a.resultid=r.resultid AND a.status='Acknowledged'
  AND a.acknowledgedat<TIMESTAMP '2026-07-01'
  AND l.status='Completed' AND o.orderedat<r.resultedat
RETURNING a.alertid,a.resultid,a.status,a.acknowledgedat;
```

| לפני | הרצה | אחרי |
|---|---|---|
| ![לפני](DBProject_216217489_326335387/שלב%20ב/screenshots/U2-before-result.jpg) | ![הרצה](DBProject_216217489_326335387/שלב%20ב/screenshots/U2-after-run.jpg) | ![אחרי](DBProject_216217489_326335387/שלב%20ב/screenshots/U2-after-result.jpg) |

#### U3 — שיוך טכנאי לבדיקות דחופות

**תיאור:** נבחר הטכנאי שההסמכה שלו בתוקף בתאריך 12.11.2026 ושיש לו הכי מעט בדיקות ממתינות. הוא משויך לכל הבדיקות המתוכננות שאין להן טכנאי, בהזמנות בעדיפות Urgent או STAT. השאילתה משתמשת ב־CTE, ב־GROUP BY ובשדה ה־DATE של תוקף ההסמכה. עודכנו 602 שורות. המסך: ניהול בדיקות מעבדה.

```sql
WITH candidate AS (
 SELECT t.technicianid FROM labtechnician t LEFT JOIN labtest l USING(technicianid)
 WHERE t.certificationexpireson>=DATE '2026-11-12'
 GROUP BY t.technicianid
 ORDER BY COUNT(l.labtestid) FILTER (WHERE l.status IN ('Scheduled','InProgress')),
          t.technicianid LIMIT 1
)
UPDATE labtest l SET technicianid=c.technicianid
FROM candidate c,testorder o
WHERE l.orderid=o.orderid AND l.status='Scheduled' AND l.technicianid IS NULL
  AND o.priority IN ('Urgent','STAT')
RETURNING l.labtestid,l.orderid,l.status,l.technicianid;
```

| לפני | הרצה | אחרי |
|---|---|---|
| ![לפני](DBProject_216217489_326335387/שלב%20ב/screenshots/U3-before-result.jpg) | ![הרצה](DBProject_216217489_326335387/שלב%20ב/screenshots/U3-after-run.jpg) | ![אחרי](DBProject_216217489_326335387/שלב%20ב/screenshots/U3-after-result.jpg) |

<a name="transactions"></a>

### טרנזקציות, Rollback ו־Commit

ההדגמה מתבצעת על הזמנה אחת, בעמודה Notes. טבלה זמנית שומרת את הערך המקורי, כדי שנוכל להוכיח את מצב הבסיס בכל שלב:

1. **ROLLBACK** — מוסיפים לשדה את הסימון [ROLLBACK DEMO] ומציגים אותו בתוך הטרנזקציה. אחרי ROLLBACK הערך חוזר למקורו, והעמודה restored מחזירה true.
2. **COMMIT** — מוסיפים לשדה את הסימון [COMMIT DEMO]. אחרי COMMIT השינוי נשמר, והעמודה persisted מחזירה true.

```sql
-- PostgreSQL / pgAdmin: הרצה על עותק ההדגמה בלבד.
-- נבחרת הזמנה קיימת; טבלה זמנית שומרת מצב קודם ומשמשת להוכחה מדויקת.
CREATE TEMP TABLE transaction_demo AS
SELECT orderid,notes AS old_notes FROM testorder ORDER BY orderid LIMIT 1;
SELECT 'before rollback' AS phase,o.orderid,o.notes FROM testorder o JOIN transaction_demo t USING(orderid);
BEGIN;
UPDATE testorder SET notes=COALESCE(notes,'')||' [ROLLBACK DEMO]'
WHERE orderid=(SELECT orderid FROM transaction_demo);
SELECT 'inside rollback' AS phase,o.orderid,o.notes FROM testorder o JOIN transaction_demo t USING(orderid);
ROLLBACK;
SELECT 'after rollback' AS phase,o.orderid,o.notes,
       o.notes IS NOT DISTINCT FROM t.old_notes AS restored
FROM testorder o JOIN transaction_demo t USING(orderid);

SELECT 'before commit' AS phase,o.orderid,o.notes FROM testorder o JOIN transaction_demo t USING(orderid);
BEGIN;
UPDATE testorder SET notes=COALESCE(notes,'')||' [COMMIT DEMO]'
WHERE orderid=(SELECT orderid FROM transaction_demo);
SELECT 'inside commit' AS phase,o.orderid,o.notes FROM testorder o JOIN transaction_demo t USING(orderid);
COMMIT;
SELECT 'after commit' AS phase,o.orderid,o.notes,
       o.notes IS NOT DISTINCT FROM COALESCE(t.old_notes,'')||' [COMMIT DEMO]' AS persisted
FROM testorder o JOIN transaction_demo t USING(orderid);
-- השינוי האחרון נשאר בכוונה לצורך הוכחת COMMIT.
DROP TABLE transaction_demo;
```

**הדגמת ROLLBACK:**

| לפני | בתוך הטרנזקציה | אחרי ROLLBACK |
|---|---|---|
| ![לפני](DBProject_216217489_326335387/שלב%20ב/screenshots/tx-rollback-before-result.jpg) | ![בתוך הטרנזקציה](DBProject_216217489_326335387/שלב%20ב/screenshots/tx-rollback-inside-result.jpg) | ![אחרי ROLLBACK](DBProject_216217489_326335387/שלב%20ב/screenshots/tx-rollback-after-result.jpg) |

**הדגמת COMMIT:**

| לפני | בתוך הטרנזקציה | אחרי COMMIT |
|---|---|---|
| ![לפני](DBProject_216217489_326335387/שלב%20ב/screenshots/tx-commit-before-result.jpg) | ![בתוך הטרנזקציה](DBProject_216217489_326335387/שלב%20ב/screenshots/tx-commit-inside-result.jpg) | ![אחרי COMMIT](DBProject_216217489_326335387/שלב%20ב/screenshots/tx-commit-after-result.jpg) |

<a name="constraints"></a>

### אילוצים

הוספנו שלושה אילוצי CHECK שלא היו בשלב א׳. אילוץ בבסיס הנתונים מגן על הנתונים מכל מקור, בין אם מהממשק, מסקריפט או מייבוא, ולא רק מבדיקות בצד האפליקציה. כל אילוץ נבדק בעת ההוספה גם מול הרשומות הקיימות, וכל הרשומות עמדו בו. לכל אילוץ ניסינו להכניס שורה שסותרת אותו, וקיבלנו שגיאה עם קוד 23514 (check_violation) ועם שם האילוץ.

הוספת האילוצים ב־ALTER TABLE, ורשימת האילוצים בקטלוג אחרי ההוספה:

| הרצת ALTER TABLE | האילוצים בקטלוג |
|---|---|
| ![הרצת ALTER TABLE](DBProject_216217489_326335387/שלב%20ב/screenshots/constraints-alter-run.jpg) | ![האילוצים בקטלוג](DBProject_216217489_326335387/שלב%20ב/screenshots/constraints-alter-result.jpg) |
#### 1. chk_doctor_firstname_nonblank — שם רופא לא ריק

**הטבלה:** DOCTOR. **המטרה והתועלת:** האילוץ NOT NULL מתיר שם שמכיל רווחים בלבד. רופא כזה יופיע ללא שם במסכים ובדוחות. האילוץ מחייב שאחרי הסרת הרווחים יישאר לפחות תו אחד.

**השינוי:**

```sql
ALTER TABLE doctor ADD CONSTRAINT chk_doctor_firstname_nonblank
 CHECK (length(btrim(firstname))>0);
```

**ניסיון הכנסה שסותר את האילוץ:**

```sql
INSERT INTO doctor(doctorid,licensenumber,firstname,lastname,specialty)
VALUES(-900001,'DEMO-BAD-NAME','   ','Demo','Demo');
```

**התוצאה:** שגיאת הרצה, `violates check constraint "chk_doctor_firstname_nonblank"` (SQL state 23514).

![שגיאת האילוץ](DBProject_216217489_326335387/שלב%20ב/screenshots/constraint-1-error.jpg)

#### 2. chk_labtest_time_order — סדר מועדי הבדיקה

**הטבלה:** LABTEST. **המטרה והתועלת:** מועדי הבדיקה חייבים להיות בסדר הגיוני: ההתחלה לא לפני התכנון, וסיום מחייב התחלה ולא יכול להקדים אותה. בלי האילוץ, חישובי משך הבדיקה יכולים להחזיר זמנים שליליים. ערכי NULL מותרים, כי בדיקה שעוד לא התחילה או לא הסתיימה עדיין אין לה מועדים.

**השינוי:**

```sql
ALTER TABLE labtest ADD CONSTRAINT chk_labtest_time_order
 CHECK ((startedat IS NULL OR scheduledat IS NULL OR startedat>=scheduledat)
    AND (completedat IS NULL OR (startedat IS NOT NULL AND completedat>=startedat)));
```

**ניסיון הכנסה שסותר את האילוץ:**

```sql
INSERT INTO labtest(labtestid,status,scheduledat,startedat,completedat,orderid,testtypeid)
SELECT -900001,'Completed',TIMESTAMP '2026-01-02',TIMESTAMP '2026-01-01',
       TIMESTAMP '2026-01-03',o.orderid,tt.testtypeid
FROM testorder o CROSS JOIN testtype tt ORDER BY o.orderid,tt.testtypeid LIMIT 1;
```

**התוצאה:** שגיאת הרצה, `violates check constraint "chk_labtest_time_order"` (SQL state 23514).

![שגיאת האילוץ](DBProject_216217489_326335387/שלב%20ב/screenshots/constraint-2-error.jpg)

#### 3. chk_labalert_ack_time — אישור התראה אחרי יצירתה

**הטבלה:** LABALERT. **המטרה והתועלת:** אי אפשר לאשר התראה לפני שנוצרה. האילוץ שומר על נכונות דוחות זמני התגובה להתראות. NULL מותר להתראה שעוד לא אושרה.

**השינוי:**

```sql
ALTER TABLE labalert ADD CONSTRAINT chk_labalert_ack_time
 CHECK (acknowledgedat IS NULL OR acknowledgedat>=createdat);
```

**ניסיון הכנסה שסותר את האילוץ:**

```sql
INSERT INTO labalert(alertid,severity,message,createdat,status,acknowledgedat,resultid)
SELECT -900001,'Low','Invalid demonstration',TIMESTAMP '2026-02-02',
       'Acknowledged',TIMESTAMP '2026-02-01',resultid
FROM testresult ORDER BY resultid LIMIT 1;
```

**התוצאה:** שגיאת הרצה, `violates check constraint "chk_labalert_ack_time"` (SQL state 23514).

![שגיאת האילוץ](DBProject_216217489_326335387/שלב%20ב/screenshots/constraint-3-error.jpg)

<a name="indexes"></a>

### אינדקסים ומדידות ביצועים

אינדקסים כבר קיימים אוטומטית על המפתחות הראשיים ועל עמודות UNIQUE. לכן בחרנו שלושה אינדקסים חדשים לדפוסי חיפוש שחוזרים במסכי המערכת. מנגד, כל אינדקס תופס מקום ומאט מעט INSERT, ‏UPDATE ו־DELETE. במעבדה רוב העבודה במסכים היא קריאה, ולכן המחיר הזה כדאי.

בכל אינדקס הרצנו את אותה שאילתה ב־EXPLAIN (ANALYZE, BUFFERS) לפני יצירת האינדקס ואחריה, ועדכנו סטטיסטיקות ב־ANALYZE. לא כפינו שימוש באינדקס: המתכנן בחר בו בעצמו.

#### 1. idx_testorder_patient_date

**השימוש:** היסטוריית ההזמנות של מטופל לפי טווח תאריכים (מסך ניהול מטופלים). **המוטיבציה:** אינדקס מורכב: קודם שוויון על PatientID, ואחר כך טווח ומיון לפי OrderedAt. כך מגיעים ישר להזמנות של המטופל, והן כבר ממוינות לפי תאריך.

```sql
CREATE INDEX idx_testorder_patient_date ON testorder(patientid,orderedat);
```

**השאילתה שנמדדה:**

```sql
SELECT o.orderid,o.orderedat,p.firstname,p.lastname,d.firstname AS doctor_firstname
FROM testorder o JOIN patient p USING(patientid) JOIN doctor d USING(doctorid)
WHERE o.patientid=17 AND o.orderedat>=TIMESTAMP '2026-01-01'
ORDER BY o.orderedat;
```

**לפני יצירת האינדקס:**

| תוכנית ביצוע | זמן ריצה |
|---|---|
| ![תוכנית ביצוע](DBProject_216217489_326335387/שלב%20ב/screenshots/index-1-before-plan.jpg) | ![זמן ריצה](DBProject_216217489_326335387/שלב%20ב/screenshots/index-1-before-time.jpg) |

**אחרי יצירת האינדקס:**

| תוכנית ביצוע | זמן ריצה |
|---|---|
| ![תוכנית ביצוע](DBProject_216217489_326335387/שלב%20ב/screenshots/index-1-after-plan.jpg) | ![זמן ריצה](DBProject_216217489_326335387/שלב%20ב/screenshots/index-1-after-time.jpg) |

**התוצאה:** Seq Scan על TESTORDER הוחלף ב־Bitmap Index Scan על האינדקס. בצילומים: 13.405 ms לפני, ו־51.333 ms אחרי. חציון של חמש הרצות: 0.637 ms לפני, ו־0.189 ms אחרי.

#### 2. idx_labtest_type_status

**השימוש:** סינון בדיקות לפי סוג ומצב (מסך ניהול בדיקות מעבדה). **המוטיבציה:** צירוף סוג הבדיקה והמצב סלקטיבי בהרבה מכל אחד מהם לבד. מתוך 30,000 בדיקות נשלפות כ־40 בלבד.

```sql
CREATE INDEX idx_labtest_type_status ON labtest(testtypeid,status);
```

**השאילתה שנמדדה:**

```sql
SELECT l.labtestid,tt.testname,l.status,o.orderid,o.orderedat
FROM labtest l JOIN testtype tt USING(testtypeid) JOIN testorder o USING(orderid)
WHERE l.testtypeid=25 AND l.status='Completed' ORDER BY l.labtestid;
```

**לפני יצירת האינדקס:**

| תוכנית ביצוע | זמן ריצה |
|---|---|
| ![תוכנית ביצוע](DBProject_216217489_326335387/שלב%20ב/screenshots/index-2-before-plan.jpg) | ![זמן ריצה](DBProject_216217489_326335387/שלב%20ב/screenshots/index-2-before-time.jpg) |

**אחרי יצירת האינדקס:**

| תוכנית ביצוע | זמן ריצה |
|---|---|
| ![תוכנית ביצוע](DBProject_216217489_326335387/שלב%20ב/screenshots/index-2-after-plan.jpg) | ![זמן ריצה](DBProject_216217489_326335387/שלב%20ב/screenshots/index-2-after-time.jpg) |

**התוצאה:** Seq Scan על LABTEST הוחלף ב־Index Scan על האינדקס. בצילומים: 82.255 ms לפני, ו־6.719 ms אחרי. חציון של חמש הרצות: 3.051 ms לפני, ו־0.983 ms אחרי.

#### 3. idx_labalert_open_created

**השימוש:** תור ההתראות הפתוחות לפי תאריך (מסך תוצאות והתראות). **המוטיבציה:** אינדקס חלקי (WHERE status='Open'): הוא מכיל רק התראות פתוחות, ולכן קטן ומהיר יותר מאינדקס על כל ההתראות.

```sql
CREATE INDEX idx_labalert_open_created ON labalert(createdat) WHERE status='Open';
```

**השאילתה שנמדדה:**

```sql
SELECT a.alertid,a.severity,a.createdat,r.isabnormal,l.labtestid
FROM labalert a JOIN testresult r USING(resultid) JOIN labtest l USING(labtestid)
WHERE a.status='Open' AND a.createdat>=TIMESTAMP '2026-06-01'
 AND a.createdat<TIMESTAMP '2026-06-08' ORDER BY a.createdat;
```

**לפני יצירת האינדקס:**

| תוכנית ביצוע | זמן ריצה |
|---|---|
| ![תוכנית ביצוע](DBProject_216217489_326335387/שלב%20ב/screenshots/index-3-before-plan.jpg) | ![זמן ריצה](DBProject_216217489_326335387/שלב%20ב/screenshots/index-3-before-time.jpg) |

**אחרי יצירת האינדקס:**

| תוכנית ביצוע | זמן ריצה |
|---|---|
| ![תוכנית ביצוע](DBProject_216217489_326335387/שלב%20ב/screenshots/index-3-after-plan.jpg) | ![זמן ריצה](DBProject_216217489_326335387/שלב%20ב/screenshots/index-3-after-time.jpg) |

**התוצאה:** Seq Scan על LABALERT הוחלף ב־Bitmap Index Scan על האינדקס החלקי. בצילומים: 249.162 ms לפני, ו־54.932 ms אחרי. חציון של חמש הרצות: 0.841 ms לפני, ו־0.522 ms אחרי.

#### סיכום והסבר התוצאות

| אינדקס | צילום לפני (ms) | צילום אחרי (ms) | חציון 5 הרצות לפני (ms) | חציון 5 הרצות אחרי (ms) | שיפור לפי החציון |
|---|---:|---:|---:|---:|---|
| idx_testorder_patient_date | 13.405 | 51.333 | 0.637 | 0.189 | פי 3.4 |
| idx_labtest_type_status | 82.255 | 6.719 | 3.051 | 0.983 | פי 3.1 |
| idx_labalert_open_created | 249.162 | 54.932 | 0.841 | 0.522 | פי 1.6 |

- **בכל שלושת האינדקסים המתכנן החליף סריקה מלאה של הטבלה (Seq Scan) בגישה דרך האינדקס.** לכן הוא קורא רק את השורות הרלוונטיות ולא את כל הטבלה.
- **השיפור הגדול ביותר נמדד באינדקס על LABTEST**, הטבלה הגדולה (30,000 שורות), שממנה נשלפות כ־40 שורות בלבד. ככל שהטבלה גדולה והסינון סלקטיבי יותר, התועלת גדולה יותר.
- **באינדקס הראשון הצילום מראה דווקא זמן גבוה יותר אחרי יצירת האינדקס.** בהרצה הראשונה אחרי היצירה, דפי האינדקס החדש נקראו מהדיסק ולא מהזיכרון (shared read בתוכנית). זמן הצילום כולל את הקריאה הזו. העלות המוערכת של התוכנית ירדה מ־160.74 ל־28.06, ובחמש הרצות חוזרות החציון ירד מ־0.637 ms ל־0.189 ms. לכן ההשוואה האמינה היא לפי החציון.
- **בצילומים הזמנים גבוהים מהחציון** בגלל עומס על המחשב ומטמון קר בזמן הצילום. ההשוואה בין לפני לאחרי נעשתה באותם תנאים. [המדידות המלאות](DBProject_216217489_326335387/שלב%20ב/audit/10_repeated_index_plans.txt).

[לתוכן העניינים](#contents)

<a name="run-b"></a>

## הוראות הרצה

<a name="run-queries"></a>

### סדר הרצת השאילתות והאילוצים

**בבסיס נתונים חדש וריק:**

1. `createTables.sql` ו־`insertTables.sql` מתיקיית שלב א׳. הקבצים כבר כוללים את העמודה החדשה, ולכן אין צורך להריץ את StageA_Migration.sql.
2. החלק הראשון של `Constraints.sql`: הטרנזקציה עם שלוש פקודות ALTER TABLE.
3. `Queries.sql`. כל שאילתת שינוי מסתיימת ב־ROLLBACK, ולכן הנתונים לא משתנים.
4. `RollbackCommit.sql` ואחריו `Index.sql`.
5. שלוש ההכנסות שבסוף `Constraints.sql`, כל אחת בנפרד. הן אמורות להיכשל, וזו המטרה. אחרי כל שגיאה מריצים ROLLBACK.

**בבסיס נתונים קיים משלב א׳:** מריצים קודם פעם אחת את `StageA_Migration.sql`, ואחר כך ממשיכים מהשלב השני.

**מגיבוי:** משחזרים את `backup2.dump` לבסיס חדש לפי [הוראות השחזור](#backup2). בגיבוי כבר יש את האילוצים ואת האינדקסים.

<a name="restore-b"></a>

## גיבוי ושחזור

<a name="backup2"></a>

### גיבוי ושחזור בסיס המעבדה המעודכן

הקובץ [backup2.dump](DBProject_216217489_326335387/שלב%20ב/backup2.dump) הוא גיבוי מעודכן בפורמט Custom, שנוצר ב־pg_dump. הוא כולל את כל הנתונים, את העמודה החדשה, את שלושת האילוצים, את שלושת האינדקסים ואת השינוי שנשמר בהדגמת COMMIT. טביעת SHA-256 של הקובץ:

```text
6fcacd9ef01f0bad38d48ff35348453af207af81723bd78855ac054150ff6a98
```

**שחזור באותו מחשב:** הגיבוי שוחזר לבסיס נתונים נפרד, וכל הרשומות, העמודות, האילוצים והאינדקסים הושוו לבסיס המקורי ונמצאו זהים ([השוואת השחזור](DBProject_216217489_326335387/שלב%20ב/audit/13_restore_comparison.txt)).

**שחזור במחשב אחר:** ב־15.11.2026 הגיבוי שוחזר במחשב של מוריה, שאינו המחשב שבו נוצר הגיבוי, לפי ההוראות ב־[PullAndRestore.md](DBProject_216217489_326335387/שלב%20ב/PullAndRestore.md):

1. נוצר בסיס נתונים חדש וריק בשם `stage_b_partner_restore_20261114`.
2. ב־pgAdmin נבחר Restore: פורמט Custom, הקובץ backup2.dump, וסומנו Do not save Owner ו־Privileges. השחזור הסתיים בהודעה Successfully completed.
3. ב־Query Tool הורצה בדיקת [PartnerValidation.sql](DBProject_216217489_326335387/שלב%20ב/PartnerValidation.sql). ספירות כל שמונה הטבלאות תאמו (patient‏ 3,000; ‏doctor, ‏testtype ו־labtechnician‏ 500 כל אחת; ‏testorder‏ 5,000; ‏labtest‏ 30,000; ‏testresult‏ 24,000; ‏labalert‏ 3,157), והתקבלה ההודעה PASS.

| סיום השחזור | ספירות הטבלאות | בדיקת PartnerValidation |
|---|---|---|
| ![שחזור backup2 הסתיים בהצלחה](DBProject_216217489_326335387/שלב%20ב/screenshots/partner-restore/partner-backup2-restore-success.jpg) | ![ספירות הטבלאות](DBProject_216217489_326335387/שלב%20ב/screenshots/partner-restore/partner-backup2-row-counts.jpg) | ![PASS](DBProject_216217489_326335387/שלב%20ב/screenshots/partner-restore/partner-backup2-validation-pass.jpg) |

<a name="evidence-b"></a>

## צילומי הרצה ותוצאות

<a name="query-photo-gallery"></a>

### גלריית צילומי השאילתות ובדיקות PostgreSQL

צילומי ממשק אמיתיים שנשמרו בזמן ההרצות על codex_stage_b_20261112. הם מוצגים כאן במלואם, לרבות צילומי ביניים; ההסברים לפי דרישות המרצה נמצאים ב־[דוח הראשי](#query-files). [מניפסט SHA-256](DBProject_216217489_326335387/שלב%20ב/audit/screenshot_manifest.json). רוחב הדפדפן מוגבל וחלק מהעמודות דורשות גלילה אופקית.

<details dir="rtl">
<summary><b>לחצו כדי לפתוח את 85 צילומי ה־pgAdmin של השאילתות והבדיקות</b></summary>

**00-test-database.jpg**

![00-test-database.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/00-test-database.jpg)

**D1-after-result.jpg**

![D1-after-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/D1-after-result.jpg)

**D1-after-run.jpg**

![D1-after-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/D1-after-run.jpg)

**D1-before-result.jpg**

![D1-before-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/D1-before-result.jpg)

**D1-before-run.jpg**

![D1-before-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/D1-before-run.jpg)

**D2-after-result.jpg**

![D2-after-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/D2-after-result.jpg)

**D2-after-run.jpg**

![D2-after-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/D2-after-run.jpg)

**D2-before-result.jpg**

![D2-before-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/D2-before-result.jpg)

**D2-before-run.jpg**

![D2-before-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/D2-before-run.jpg)

**D3-after-result.jpg**

![D3-after-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/D3-after-result.jpg)

**D3-after-run.jpg**

![D3-after-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/D3-after-run.jpg)

**D3-before-result.jpg**

![D3-before-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/D3-before-result.jpg)

**D3-before-run.jpg**

![D3-before-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/D3-before-run.jpg)

**Q1A-result.jpg**

![Q1A-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/Q1A-result.jpg)

**Q1A-run.jpg**

![Q1A-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/Q1A-run.jpg)

**Q1B-result.jpg**

![Q1B-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/Q1B-result.jpg)

**Q1B-run.jpg**

![Q1B-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/Q1B-run.jpg)

**Q2A-result.jpg**

![Q2A-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/Q2A-result.jpg)

**Q2A-run.jpg**

![Q2A-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/Q2A-run.jpg)

**Q2B-result.jpg**

![Q2B-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/Q2B-result.jpg)

**Q2B-run.jpg**

![Q2B-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/Q2B-run.jpg)

**Q3A-result.jpg**

![Q3A-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/Q3A-result.jpg)

**Q3A-run.jpg**

![Q3A-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/Q3A-run.jpg)

**Q3B-result.jpg**

![Q3B-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/Q3B-result.jpg)

**Q3B-run.jpg**

![Q3B-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/Q3B-run.jpg)

**Q4A-result.jpg**

![Q4A-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/Q4A-result.jpg)

**Q4A-run.jpg**

![Q4A-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/Q4A-run.jpg)

**Q4B-result.jpg**

![Q4B-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/Q4B-result.jpg)

**Q4B-run.jpg**

![Q4B-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/Q4B-run.jpg)

**Q5-result.jpg**

![Q5-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/Q5-result.jpg)

**Q5-run.jpg**

![Q5-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/Q5-run.jpg)

**Q6-result.jpg**

![Q6-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/Q6-result.jpg)

**Q6-run.jpg**

![Q6-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/Q6-run.jpg)

**Q7-result.jpg**

![Q7-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/Q7-result.jpg)

**Q7-run.jpg**

![Q7-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/Q7-run.jpg)

**Q8-result.jpg**

![Q8-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/Q8-result.jpg)

**Q8-run.jpg**

![Q8-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/Q8-run.jpg)

**U1-after-result.jpg**

![U1-after-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/U1-after-result.jpg)

**U1-after-run.jpg**

![U1-after-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/U1-after-run.jpg)

**U1-before-result.jpg**

![U1-before-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/U1-before-result.jpg)

**U1-before-run.jpg**

![U1-before-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/U1-before-run.jpg)

**U2-after-result.jpg**

![U2-after-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/U2-after-result.jpg)

**U2-after-run.jpg**

![U2-after-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/U2-after-run.jpg)

**U2-before-result.jpg**

![U2-before-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/U2-before-result.jpg)

**U2-before-run.jpg**

![U2-before-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/U2-before-run.jpg)

**U3-after-result.jpg**

![U3-after-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/U3-after-result.jpg)

**U3-after-run.jpg**

![U3-after-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/U3-after-run.jpg)

**U3-before-result.jpg**

![U3-before-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/U3-before-result.jpg)

**U3-before-run.jpg**

![U3-before-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/U3-before-run.jpg)

**constraint-1-error.jpg**

![constraint-1-error.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/constraint-1-error.jpg)

**constraint-2-error.jpg**

![constraint-2-error.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/constraint-2-error.jpg)

**constraint-3-error.jpg**

![constraint-3-error.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/constraint-3-error.jpg)

**constraints-alter-result.jpg**

![constraints-alter-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/constraints-alter-result.jpg)

**constraints-alter-run.jpg**

![constraints-alter-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/constraints-alter-run.jpg)

**final-database-check.jpg**

![final-database-check.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/final-database-check.jpg)

**index-1-after-plan.jpg**

![index-1-after-plan.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/index-1-after-plan.jpg)

**index-1-after-run.jpg**

![index-1-after-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/index-1-after-run.jpg)

**index-1-after-time.jpg**

![index-1-after-time.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/index-1-after-time.jpg)

**index-1-before-plan.jpg**

![index-1-before-plan.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/index-1-before-plan.jpg)

**index-1-before-run.jpg**

![index-1-before-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/index-1-before-run.jpg)

**index-1-before-time.jpg**

![index-1-before-time.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/index-1-before-time.jpg)

**index-2-after-plan.jpg**

![index-2-after-plan.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/index-2-after-plan.jpg)

**index-2-after-run.jpg**

![index-2-after-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/index-2-after-run.jpg)

**index-2-after-time.jpg**

![index-2-after-time.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/index-2-after-time.jpg)

**index-2-before-plan.jpg**

![index-2-before-plan.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/index-2-before-plan.jpg)

**index-2-before-run.jpg**

![index-2-before-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/index-2-before-run.jpg)

**index-2-before-time.jpg**

![index-2-before-time.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/index-2-before-time.jpg)

**index-3-after-plan.jpg**

![index-3-after-plan.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/index-3-after-plan.jpg)

**index-3-after-run.jpg**

![index-3-after-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/index-3-after-run.jpg)

**index-3-after-time.jpg**

![index-3-after-time.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/index-3-after-time.jpg)

**index-3-before-plan.jpg**

![index-3-before-plan.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/index-3-before-plan.jpg)

**index-3-before-run.jpg**

![index-3-before-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/index-3-before-run.jpg)

**index-3-before-time.jpg**

![index-3-before-time.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/index-3-before-time.jpg)

**tx-commit-after-result.jpg**

![tx-commit-after-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/tx-commit-after-result.jpg)

**tx-commit-after-run.jpg**

![tx-commit-after-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/tx-commit-after-run.jpg)

**tx-commit-before-result.jpg**

![tx-commit-before-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/tx-commit-before-result.jpg)

**tx-commit-before-run.jpg**

![tx-commit-before-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/tx-commit-before-run.jpg)

**tx-commit-inside-result.jpg**

![tx-commit-inside-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/tx-commit-inside-result.jpg)

**tx-commit-inside-run.jpg**

![tx-commit-inside-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/tx-commit-inside-run.jpg)

**tx-rollback-after-result.jpg**

![tx-rollback-after-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/tx-rollback-after-result.jpg)

**tx-rollback-after-run.jpg**

![tx-rollback-after-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/tx-rollback-after-run.jpg)

**tx-rollback-before-result.jpg**

![tx-rollback-before-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/tx-rollback-before-result.jpg)

**tx-rollback-before-run.jpg**

![tx-rollback-before-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/tx-rollback-before-run.jpg)

**tx-rollback-inside-result.jpg**

![tx-rollback-inside-result.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/tx-rollback-inside-result.jpg)

**tx-rollback-inside-run.jpg**

![tx-rollback-inside-run.jpg](DBProject_216217489_326335387/שלב%20ב/screenshots/tx-rollback-inside-run.jpg)

</details>

<a name="stage-c"></a>

# שלב ג׳ — אינטגרציה עם בית המרקחת ומבטים

**מה עשינו:** קיבלנו את בסיס בית המרקחת מהודיה אריאל ועטרה שחל ושחזרנו ממנו ERD ו־DSD בהינדוס לאחור. ב־Integrate.sql העברנו את טבלאות בית המרקחת לבסיס אחד עם המעבדה, מיזגנו מטופלים ורופאים, והוספנו שכבת ניטור שמחברת בין מרשמים לבדיקות. על הבסיס המשולב בנינו שלושה מבטים ראשיים עם שתי שאילתות לכל אחד, והרצנו מחדש את שאילתות שלב ב׳. גיבוי: backup3. תג ההגשה: `stage-c-final`. בסוף השלב מפורטים הבונוסים B1–B16.

[↑ לתוכן העניינים](#contents)

<a name="integration"></a>

## אינטגרציה בין המעבדה לבית המרקחת

[הינדוס לאחור ותרשימים](#reverse-engineering) · [מיזוג הטבלאות](#integration-sql) · [מבטים ושאילתות](#reports-and-views) · [גיבוי ושחזור](#backup3) · [שאלות להגנה על שלב ג׳](#integration-defense) · [לתוכן העניינים](#contents)

הבסיס של בית המרקחת התקבל מהודיה אריאל ועטרה שחל (DBProject_214803868_325247682). נועה בנתה ותיעדה את האינטגרציה. מוריה שחזרה ואימתה אותה במחשב שלה וייצאה את התרשימים מ־ERDPlus. בדיקות הבנייה והשחזור נערכו ב־6.12.2026, וייצוא התרשימים ב־7.12.2026.

<a name="integration-overview"></a>

### מה השתנה בחיבור בין המעבדה לבית המרקחת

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

![שלבי האינטגרציה](DBProject_216217489_326335387/שלב%20ג/diagrams/mermaid/integration-steps.png)

[קוד המקור של התרשים ב־Mermaid](DBProject_216217489_326335387/שלב%20ג/diagrams/mermaid/integration-steps.mmd)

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

<a name="integration-files"></a>

### קובצי האינטגרציה

| קובץ או תיקייה | מה יש בו | דרישה של המרצה |
|---|---|---|
| [Integrate.sql](DBProject_216217489_326335387/שלב%20ג/Integrate.sql) | כל פקודות השינוי והיצירה של האינטגרציה | "פקודות שינוי ויצירה של טבלאות בקובץ Integrate.sql" |
| [createTables_integrated.sql](DBProject_216217489_326335387/שלב%20ג/createTables_integrated.sql) | הסכמה של הבסיס המשולב כ־CREATE TABLE לקריאה: 19 טבלאות, וכל עמודה שנוספה או שונתה באינטגרציה מסומנת. הופק מהקטלוג אחרי Integrate.sql, ולא שימש לבנייה | בקשת המרצה לראות את סקריפטי ה־CREATE TABLE |
| [IntegrationData.sql](DBProject_216217489_326335387/שלב%20ג/IntegrationData.sql) | אכלוס שכבת הניטור החדשה | "לוודא שיש נתונים בכל אחת מהטבלאות" |
| [Views.sql](DBProject_216217489_326335387/שלב%20ג/Views.sql) | המבטים, ובסופו 10 רשומות מכל מבט ושש השאילתות על המבטים. SQL רגיל, ולכן רץ גם ב־pgAdmin | "פקודות ליצירת המבטים והשאילתות על המבטים בשם Views.sql" |
| [ViewQueries.sql](DBProject_216217489_326335387/שלב%20ג/ViewQueries.sql) | אותן שאילתות עם `\timing`, להרצה ב־psql שמודדת זמנים | "לכל מבט 2 שאילתות" |
| [Verify.sql](DBProject_216217489_326335387/שלב%20ג/Verify.sql) | 31 בדיקות תקינות על הבסיס המשולב | אימות |
| [fingerprint.sql](DBProject_216217489_326335387/שלב%20ג/fingerprint.sql) | טביעת אצבע לכל טבלה: מספר שורות ו־MD5 של התוכן | אימות בין מחשבים |
| [backup3.dump](DBProject_216217489_326335387/שלב%20ג/backup3.dump), [backup3.sql](DBProject_216217489_326335387/שלב%20ג/backup3.sql) | הגיבוי של הבסיס המשולב, בפורמט Custom ובפורמט SQL | "קובץ גיבוי מעודכן בשם backup3" |
| [diagrams/](DBProject_216217489_326335387/שלב%20ג/diagrams/) | ארבעת התרשימים: קובצי ERDPlus, ייצוא PNG מ־ERDPlus, ורינדור מקומי. בנוסף [תרשים החיבורים בין האגפים](DBProject_216217489_326335387/שלב%20ג/diagrams/integration-bridges.png) | "DSD ו־ERD של האגף החדש, ERD משותף, DSD לאחר אינטגרציה" |
| [reverse_engineering/](DBProject_216217489_326335387/שלב%20ג/reverse_engineering/) | האלגוריתם, שאילתת הקטלוג, קוד Python ובדיקות | "אלגוריתם של הינדוס לאחור" |
| [source_pharmacy/](DBProject_216217489_326335387/שלב%20ג/source_pharmacy/) | מה שקיבלנו מבית המרקחת, עם טביעות SHA-256, כולל [סקריפט ה־CREATE TABLE המקורי שלהן](DBProject_216217489_326335387/שלב%20ג/source_pharmacy/createTables_pharmacy_original.sql) | הקלט |
| [stage_b_rerun/](DBProject_216217489_326335387/שלב%20ג/stage_b_rerun/) | הרצת שאילתות שלב ב׳ של שני האגפים על הבסיס המשולב | "להריץ את השאילתות מהשלב הקודם" |
| [audit/](DBProject_216217489_326335387/שלב%20ג/audit/) | יומנים, החלטות, ספירות, ראיות השחזור במחשב של מוריה ([audit/partner](#integration-partner-restore)) | תיעוד |
| [screenshots/](#integration-photos) | צילומי pgAdmin של המבטים, השאילתות והשחזור | צילומים לדוח |
| [docker/](DBProject_216217489_326335387/שלב%20ג/docker/), [stage-c.ps1](DBProject_216217489_326335387/שלב%20ג/stage-c.ps1), [scripts/](DBProject_216217489_326335387/שלב%20ג/scripts/) | סביבת ההרצה והבנייה בפקודה אחת | בונוס B1 |
| [bonus/](DBProject_216217489_326335387/שלב%20ג/bonus/) | שאר הבונוסים, ובהם [bonus/visual](#bonus-visual): סרטון האינטגרציה, חוקר אינטראקטיבי ותרשימים | בונוסים |
| [ForReceivingPair/](#receiving-team) | הנחיות לזוג שמקבל את הגיבוי שלנו | שיתוף |
| [PARTNER_COMPUTER.md](DBProject_216217489_326335387/שלב%20ג/PARTNER_COMPUTER.md) | הוראות השחזור במחשב השני | אימות |

<a name="source-databases"></a>

### בסיסי הנתונים של שני האגפים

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

התוספת ב־`testorder` (1,857 הזמנות), `labtest` (4,177), `testresult` (3,647) ו־`labalert` (725) נוצרה בשכבת הניטור: הזמנות בדיקה שנולדו ממרשמים. [טבלת הספירות](DBProject_216217489_326335387/שלב%20ג/audit/counts.md).

**איך טענו את בית המרקחת.** הגיבוי שלהם נוצר ב־pg_dump 18.6, בפורמט ארכיון 1.16, ו־pg_restore 16 לא יודע לקרוא אותו. לכן:

1. המרנו את הארכיון לקובץ SQL עם pg_restore 18.7 (שירות `converter` ב־Docker).
2. מחקנו את השורה `SET transaction_timeout = 0;`. ההגדרה הזו קיימת רק מגרסה 17, ובגרסה 16 היא נכשלת.
3. טענו את ה־SQL לבסיס זמני בשם `pharmacy_source` ב־PostgreSQL 16.16.
4. שינינו את שם הסכמה ל־`pharmacy`, ייצאנו רק אותה, וטענו אותה לתוך בסיס המעבדה. כך שני האגפים נמצאים באותו בסיס בשתי סכמות נפרדות.

[טביעות SHA-256 של כל קובץ שקיבלנו](DBProject_216217489_326335387/שלב%20ג/source_pharmacy/SOURCE.md) · [הסכמה של בית המרקחת אחרי השחזור](DBProject_216217489_326335387/שלב%20ג/source_pharmacy/createTables_pharmacy_current.sql).

<a name="reverse-engineering"></a>

### הינדוס לאחור ותרשימי שני האגפים

**המטרה:** לקבל ERD של בית המרקחת רק מהטבלאות שלהם, בלי להסתכל על ה־ERD שלהם. המרצה דרשה זאת במפורש.

**ההבדל בין DSD ל־ERD.** DSD הוא הסכמה הרלציונית: טבלאות, עמודות, מפתחות ראשיים וזרים. ERD הוא המודל הרעיוני: ישויות, מאפיינים, קשרים, עוצמות וירושה. בשלב א׳ הלכנו מ־ERD ל־DSD לפי כללי ההמרה. הינדוס לאחור הולך בכיוון ההפוך: מזהים בכל טבלה איזה כלל המרה יצר אותה, ומשחזרים את הרכיב שממנו היא נוצרה.

#### האלגוריתם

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

סיבוכיות החילוץ היא O(T + C + K): מספר הטבלאות, העמודות ואיברי המפתחות. [המסמך המלא](DBProject_216217489_326335387/שלב%20ג/reverse_engineering/ALGORITHM.md) · [בדיקת הלוך־חזור](DBProject_216217489_326335387/שלב%20ג/reverse_engineering/roundtrip_report.md).

#### שאילתת הקטלוג, שורה אחר שורה

[catalog.sql](DBProject_216217489_326335387/שלב%20ג/reverse_engineering/catalog.sql) קורא את טבלאות המערכת של PostgreSQL ומחזיר JSON אחד עם כל העמודות והמפתחות של סכמה.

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

את ה־JSON קורא [reverse_engineer.py](DBProject_216217489_326335387/שלב%20ג/reverse_engineering/reverse_engineer.py). הוא מפעיל את כללי R1–R5, מחשב עוצמות, ומייצר את קובצי ה־`.erdplus` ואת התרשימים. הכללים נבדקים ב־unittest: `python -m unittest discover -s reverse_engineering -v` ([פלט](DBProject_216217489_326335387/שלב%20ג/audit/model_tests.log)).

#### ההפעלה על בית המרקחת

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

**ממצאים מהנתונים** ([פלט הפרופיל](DBProject_216217489_326335387/שלב%20ג/audit/source_measurements.log)):

- **הירושה זרה ומלאה.** ספרנו לכל אחת מ־500 התרופות בכמה תתי־סוגים היא מופיעה: כל אחת בדיוק באחד. אף אחת לא באפס, ולכן הירושה מלאה (total). אף אחת לא בשניים, ולכן היא זרה (disjoint). ב־ERD זה מסומן בעיגול d. הסכמה עצמה אוכפת רק את הקשר לאב, לא את הזרות.
- **מרשם וניפוק.** לכל מרשם מטופל אחד, רופא אחד ותרופה אחת. ניפוק הוא אופציונלי במרשם, וניפוק אחד יכול לשרת עד חמישה מרשמים. 12,150 ניפוקים לא מקושרים לאף מרשם.
- **תרופה חייבת פריט מלאי** (FK שהוא NOT NULL). 298 מתוך 500 פריטי המלאי מוזכרים על ידי תרופה כלשהי.
- **headnumid במחלקה** נשאר מאפיין ולא קשר לרופא: אין עליו FK, ואף ערך שלו לא תואם רופא קיים.

**דוגמה לשחזור כלל:** `fridgemed(medicationcode PK, FK → medication, temprange, fridgeid)`. ה־PK כולו הוא FK לאב, ולכן לפי R2 זו תת־ישות FRIDGEMED של MEDICATION עם המאפיינים TempRange ו־FridgeID.

**התפקיד של תתי־הסוגים של MEDICATION.** לשלושת תתי־הסוגים אין קשרים משלהם. ל־REGULARMED יש רק מפתח, ל־FRIDGEMED יש TempRange ו־FridgeID, ול־SPECIALMED יש SafeCode. השארנו אותם ב־ERD כי ההינדוס לאחור משחזר את הטבלאות שקיימות בגיבוי: שלוש טבלאות שה־PK שלהן הוא FK לאותו אב הן ירושה לפי R2. הם גם משמשים בפועל, ולכן לא איחדנו אותם בבסיס המשולב:

| איפה | איך תתי־הסוגים משמשים |
|---|---|
| שאילתות שלב ב׳ של בית המרקחת ([הקובץ](DBProject_216217489_326335387/שלב%20ג/source_pharmacy/Queries_pharmacy_stageB.sql)) | S1 (SPECIALMED), S3 (שלושתם), S4 (FRIDGEMED ו־SPECIALMED), D2 ו־U1 (REGULARMED), U2 (SPECIALMED). כולן רצו על הבסיס המשולב ([שאילתות המעבדה על הבסיס המשולב](#queries-on-integrated-db)) |
| המבט `v_pharmacy_prescriptions` | העמודה `medication_type` נקבעת לפי הטבלה שבה התרופה מופיעה ([מבטים למעבדה, לבית המרקחת ולניטור (8.2)](#views)) |
| שאילתה 2.1 | השלמת הניפוק מסוכמת לפי סוג תרופה ([שאילתות על המבטים (9.3)](#view-queries)) |

#### התרשימים

ארבעת התרשימים נבנו מהקטלוג, יובאו ל־ERDPlus ויוצאו ל־PNG. בייבוא הוזזו כמה מעוינים כדי לבטל חפיפות בתצוגה (Requested by, Monitors, Prescribed to, Fulfilled by, monitoringrule ושלושת המאפיינים שלו, ובבית המרקחת Fulfilled by ו־drawn_from). הישויות, המאפיינים והקשרים לא השתנו.

| תרשים | קובץ ERDPlus | ייצוא ERDPlus | רינדור מקומי | Mermaid |
|---|---|---|---|---|
| DSD של בית המרקחת | [מקור](DBProject_216217489_326335387/שלב%20ג/diagrams/pharmacy-DSD.erdplus) | [PNG](DBProject_216217489_326335387/שלב%20ג/diagrams/erdplus-export/pharmacy-DSD.png) | [PNG](DBProject_216217489_326335387/שלב%20ג/diagrams/pharmacy-DSD.png) · [SVG](DBProject_216217489_326335387/שלב%20ג/diagrams/pharmacy-DSD.svg) | [קוד](DBProject_216217489_326335387/שלב%20ג/diagrams/pharmacy-DSD.mmd) |
| ERD של בית המרקחת | [מקור](DBProject_216217489_326335387/שלב%20ג/diagrams/pharmacy-ERD.erdplus) | [PNG](DBProject_216217489_326335387/שלב%20ג/diagrams/erdplus-export/pharmacy-ERD.png) | [PNG](DBProject_216217489_326335387/שלב%20ג/diagrams/pharmacy-ERD.png) · [SVG](DBProject_216217489_326335387/שלב%20ג/diagrams/pharmacy-ERD.svg) | [קוד](DBProject_216217489_326335387/שלב%20ג/diagrams/pharmacy-ERD.mmd) |
| ERD משולב | [מקור](DBProject_216217489_326335387/שלב%20ג/diagrams/integrated-ERD.erdplus) | [PNG](DBProject_216217489_326335387/שלב%20ג/diagrams/erdplus-export/integrated-ERD.png) | [PNG](DBProject_216217489_326335387/שלב%20ג/diagrams/integrated-ERD.png) · [SVG](DBProject_216217489_326335387/שלב%20ג/diagrams/integrated-ERD.svg) | [קוד](DBProject_216217489_326335387/שלב%20ג/diagrams/integrated-ERD.mmd) |
| DSD משולב | [מקור](DBProject_216217489_326335387/שלב%20ג/diagrams/integrated-DSD.erdplus) | [PNG](DBProject_216217489_326335387/שלב%20ג/diagrams/erdplus-export/integrated-DSD.png) | [PNG](DBProject_216217489_326335387/שלב%20ג/diagrams/integrated-DSD.png) · [SVG](DBProject_216217489_326335387/שלב%20ג/diagrams/integrated-DSD.svg) | [קוד](DBProject_216217489_326335387/שלב%20ג/diagrams/integrated-DSD.mmd) |

**ERD של בית המרקחת (ייצוא ERDPlus)**

![ERD של בית המרקחת בייצוא ERDPlus](DBProject_216217489_326335387/שלב%20ג/diagrams/erdplus-export/pharmacy-ERD.png)

**DSD של בית המרקחת (ייצוא ERDPlus)**

![DSD של בית המרקחת בייצוא ERDPlus](DBProject_216217489_326335387/שלב%20ג/diagrams/erdplus-export/pharmacy-DSD.png)

**ERD משולב (ייצוא ERDPlus)**

![ERD משולב בייצוא ERDPlus](DBProject_216217489_326335387/שלב%20ג/diagrams/erdplus-export/integrated-ERD.png)

**DSD משולב (ייצוא ERDPlus)**

![DSD משולב בייצוא ERDPlus](DBProject_216217489_326335387/שלב%20ג/diagrams/erdplus-export/integrated-DSD.png)

**איך בדקנו שהתרשימים נכונים:** `check_diagrams.py` קורא את קובצי ה־DSD ומשווה כל טבלה, עמודה, טיפוס, PK, FK ו־NULL לקטלוג של הבסיס האמיתי ([תוצאה](DBProject_216217489_326335387/שלב%20ג/audit/dsd_vs_catalog.txt)). הבדיקה רצה גם ב־GitHub Actions.

| סכמה | טבלאות | עמודות | FK |
|---|---:|---:|---:|
| בית המרקחת | 11 | 55 | 11 |
| המעבדה | 8 | 53 | 7 |
| המשולבת | 19 | 112 | 22 |

<a name="integration-design"></a>

### החלטות האינטגרציה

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

[ההחלטות המלאות](DBProject_216217489_326335387/שלב%20ג/audit/INTEGRATION_DECISIONS.md).

**מה השתנה ב־ERD המשולב לעומת שני ה־ERD המקוריים:**

- PATIENT ו־DOCTOR אוחדו לישות אחת כל אחת, עם המאפיינים משני הצדדים.
- נוסף קשר WARD–PATIENT (מחלקה מאכסנת מטופלים). הוא אופציונלי, כי למטופלי המעבדה אין מחלקה.
- נוסף קשר PRESCRIPTION–TESTORDER בשם Monitors: מרשם יכול להוליד הזמנות בדיקה. 1:N, ואופציונלי בצד ההזמנה.
- נוספה ישות ACTIVEINGREDIENT (חומר פעיל), וקשר N:1 מ־MEDICATION אליה.
- נוסף MONITORINGRULE: קשר M:N בין ACTIVEINGREDIENT ל־TESTTYPE עם המאפיינים `maxdaysafterprescription`, `rationale` ו־`evidenceurl`. ה־PK שלו הוא (ingredientid, testtypeid), כלומר בדיוק כלל R3.

![ה־ERD המשולב בתרשים Mermaid](DBProject_216217489_326335387/שלב%20ג/diagrams/mermaid/integrated-erd.png)

[קוד המקור של התרשים ב־Mermaid](DBProject_216217489_326335387/שלב%20ג/diagrams/mermaid/integrated-erd.mmd)

**ממצאי איכות נתונים** (תועדו, לא תוקנו):

- 4,998 מתוך 9,895 מרשמים המקושרים לניפוק מתוארכים אחרי תאריך הניפוק. המבט מסמן אותם ב־`date_anomaly`.
- 1,675 מרשמים נוצרו אחרי תאריך הייחוס 1.12.2026. מבט הניטור מסמן אותם כ־Future.
- לאימייל של הרופאים יש 142 ערכים חוזרים, עם 210 מופעים מעבר לראשון. לכן `email` לא הוגדר UNIQUE.

#### איך שני האגפים מחוברים

החיבור בין האגפים אינו רק דרך הרופא והמטופל. יש שלושה סוגי חיבורים, והתרשים מראה רק אותם (מתוך ה־ERD המשולב):

![החיבורים בין אגף המעבדה לאגף בית המרקחת](DBProject_216217489_326335387/שלב%20ג/diagrams/integration-bridges.png)

1. **ישויות משותפות.** PATIENT ו־DOCTOR אוחדו לישות אחת כל אחת. הקשרים של המעבדה (Requested for, Requested by) ושל בית המרקחת (Prescribed to, Issued by, Assigned to) מפנים עכשיו לאותן ישויות. בנתונים אין מטופל שמופיע בשני המקורות (0 התאמות בתעודת זהות), ולכן החיבור הזה לבדו מבני בלבד.
2. **קשר ישיר חדש: Monitors** בין PRESCRIPTION ל־TESTORDER, ‏1:N ואופציונלי משני הצדדים. הזמנת בדיקה במעבדה יכולה לנבוע ממרשם. בבסיס יש 1,857 הזמנות כאלה, עם 4,177 בדיקות ו־3,647 תוצאות. זה החיבור שקושר בפועל נתונים של שני האגפים.
3. **שכבת ניטור חדשה.** הישות ACTIVEINGREDIENT, הקשר Contains מ־MEDICATION (‏N:1), והקשר monitoringrule בין ACTIVEINGREDIENT ל־TESTTYPE של המעבדה (‏M:N, עם `maxdaysafterprescription`, `rationale`, `evidenceurl`). כך הבסיס יודע אילו בדיקות מעבדה תרופה מחייבת ותוך כמה ימים. המבט `v_medication_monitoring_compliance` הולך במעגל: מרשם ← תרופה ← חומר פעיל ← כלל ניטור ← סוג בדיקה, ובודק אם הגיעה תוצאה דרך Monitors בזמן.

**קשרים שבדקנו ולא הוספנו:** `ward.headnumid` לרופא (אין FK, ואף ערך לא תואם רופא), ו־`labtest.performedlocation` למחלקה (טקסט חופשי בלי התאמה מוכחת לשמות המחלקות).

<a name="integration-sql"></a>

### מימוש האינטגרציה ב־Integrate.sql

הקובץ רץ על בסיס המעבדה המשוחזר, אחרי שסכמת `pharmacy` נטענה לתוכו. כולו טרנזקציה אחת: אם בדיקה אחת נכשלת, אף שינוי לא נשמר. [הקובץ המקורי](DBProject_216217489_326335387/שלב%20ג/Integrate.sql).

#### פתיחה ויומני ביקורת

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

#### העברת תשע הטבלאות הייחודיות לבית המרקחת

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

#### טבלת ההצהרות

```sql
-- טבלה זמנית עם עמודה אחת שחייבת להיות true. כל בדיקה מכניסה אליה תוצאה.
-- אם תוצאה היא false, ה־CHECK נכשל, הפקודה נכשלת, וכל הטרנזקציה מתבטלת
CREATE TEMP TABLE integration_assertion (ok boolean NOT NULL CHECK (ok)) ON COMMIT DROP;  -- ON COMMIT DROP: נמחקת בסוף הטרנזקציה
```

#### מיזוג המטופלים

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

#### מיזוג הרופאים והטיפול ברישיונות כפולים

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

#### מיפוי מפתחות המרשם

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

#### שכבת הניטור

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

<a name="integrated-data"></a>

### אכלוס הבסיס המשולב

הקובץ מאכלס את שכבת הניטור. הכול **דטרמיניסטי**: אין שימוש ב־`random()`, ולכן כל בנייה בכל מחשב נותנת בדיוק אותם נתונים, וטביעות האצבע זהות. [הקובץ המקורי](DBProject_216217489_326335387/שלב%20ג/IntegrationData.sql).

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

[לתוכן העניינים](#contents)

<a name="reports-and-views"></a>

## מבטים ושאילתות על הבסיס המשולב

<a name="views"></a>

### מבטים למעבדה, לבית המרקחת ולניטור

**הדרישה:** שני מבטים, אחד מנקודת המבט של כל אגף, לא שליפה פשוטה, ועדיף שמבט אחד ישלב כמה טבלאות. **מה עשינו:** שלושה מבטים ראשיים, וכל אחד מצרף שש טבלאות לפחות. יש גם שני מבטי עזר שמסכמים לפי חודש. [הקוד המקורי](DBProject_216217489_326335387/שלב%20ג/Views.sql) · [10 רשומות מכל מבט](DBProject_216217489_326335387/שלב%20ג/audit/views_output.md) · [צילומי pgAdmin](#integration-photos).

| מבט | נקודת מבט | צורך עסקי | מסך מתאים בשלב ה׳ |
|---|---|---|---|
| `v_lab_results_overview` | המעבדה (שלנו) | שורה לכל תוצאה, עם מטופל, רופא, סוג בדיקה, זמן מענה והתראות פתוחות | תוצאות והתראות |
| `v_pharmacy_prescriptions` | בית המרקחת (שקיבלנו) | שורה לכל מרשם, עם מחלקה, סוג תרופה, מלאי, תוקף אצווה, ניפוק וסימון חריגות | ניהול מרשמים וניפוק |
| `v_medication_monitoring_compliance` | חוצה אגפים | שורה לכל בדיקה שמרשם דורש, עם סטטוס עמידה בניטור | ניטור תרופתי |

#### v_lab_results_overview — מבט המעבדה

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

**`SELECT * FROM v_lab_results_overview ORDER BY resultid LIMIT 10;` ב־pgAdmin** ([כל 10 השורות כטבלה](DBProject_216217489_326335387/שלב%20ג/audit/views_output.md#lab-view-10-results)):

![10 רשומות ממבט המעבדה](DBProject_216217489_326335387/שלב%20ג/screenshots/views/view-1.jpg)

מבט העזר `v_lab_monthly_stats` מסכם את המבט הזה לפי חודש וקטגוריה:

```sql
CREATE OR REPLACE VIEW v_lab_monthly_stats AS
SELECT date_trunc('month', resultedat)::date AS month, category, count(*) AS results,   -- חותכים את התאריך לתחילת החודש
       round(avg(turnaround_hours), 2) AS avg_hours,   -- זמן מענה ממוצע
       round(100.0 * count(*) FILTER (WHERE isabnormal) / count(*), 2) AS abnormal_pct   -- אחוז חריגות. FILTER סופר רק שורות שעונות לתנאי
FROM v_lab_results_overview GROUP BY 1, 2;             -- 1, 2 = העמודה הראשונה והשנייה ב־SELECT
```

#### v_pharmacy_prescriptions — מבט בית המרקחת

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

**`SELECT * FROM v_pharmacy_prescriptions ORDER BY prescriptioncode LIMIT 10;` ב־pgAdmin** ([כל 10 השורות כטבלה](DBProject_216217489_326335387/שלב%20ג/audit/views_output.md#pharmacy-view-10-prescriptions)):

![10 רשומות ממבט בית המרקחת](DBProject_216217489_326335387/שלב%20ג/screenshots/views/view-2.jpg)

מבט העזר `v_ward_month_pharmacy_stats`:

```sql
CREATE OR REPLACE VIEW v_ward_month_pharmacy_stats AS
SELECT date_trunc('month', dateissued)::date AS month, wardtype, medication_type, count(*) AS prescriptions,
       round(100.0 * count(*) FILTER (WHERE dispensestatus = 'Completed') / count(*), 2) AS completed_pct,   -- אחוז ניפוקים שהושלמו
       round(avg(days_to_dispense) FILTER (WHERE NOT date_anomaly), 2) AS avg_days   -- ממוצע ימים לניפוק, בלי השורות החריגות
FROM v_pharmacy_prescriptions GROUP BY 1, 2, 3;        -- מבט על מבט
```

#### v_medication_monitoring_compliance — מבט חוצה אגפים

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

**`SELECT * FROM v_medication_monitoring_compliance ORDER BY prescriptioncode, testcode LIMIT 10;` ב־pgAdmin** ([כל 10 השורות כטבלה](DBProject_216217489_326335387/שלב%20ג/audit/views_output.md#monitoring-view-10-obligations)):

![10 רשומות ממבט הניטור](DBProject_216217489_326335387/שלב%20ג/screenshots/views/view-3.jpg)

**למה LATERAL ולא JOIN רגיל:** תת־שאילתה רגילה ב־FROM לא יכולה להשתמש בעמודות של טבלאות אחרות באותו FROM. LATERAL מאפשר לה לראות את `pr` ו־`rule` של השורה הנוכחית, ולכן אפשר "לכל דרישה, התוצאה הראשונה". המחיר: תת־השאילתה רצה פעם לכל שורה. שליפת 10 רשומות מהמבט לוקחת 15 ms, כי PostgreSQL עוצר אחרי השורות הראשונות. שאילתות 3.1 ו־3.2 צריכות לעבור על כל הדרישות כדי לסכם או לסנן, ולכן לוקחות כשנייה. מבט ממומש (בונוס B6) הוא הדרך לקצר את זה.

**האם אפשר לעדכן דרך המבטים האלה?** לא. ב־PostgreSQL מבט ניתן לעדכון אוטומטי רק אם הוא מבוסס על טבלה אחת, בלי JOIN, GROUP BY, DISTINCT או פונקציות צבירה. המבטים שלנו מצרפים כמה טבלאות, ולכן הם לקריאה בלבד. בבונוס B5 יש מבט פשוט על טבלה אחת עם `WITH CHECK OPTION`, שכן מאפשר עדכון.

<a name="view-queries"></a>

### שאילתות על המבטים

[הקוד המקורי](DBProject_216217489_326335387/שלב%20ג/ViewQueries.sql) · [הפלט המלא, 10 שורות לכל שאילתה וזמני ריצה](DBProject_216217489_326335387/שלב%20ג/audit/views_output.md).

| שאילתה | צילום | שורות | זמן |
|---|---|---:|---:|
| מבט המעבדה, 10 רשומות | [view-1](DBProject_216217489_326335387/שלב%20ג/screenshots/views/view-1.jpg) | 10 | 24 ms |
| 1.1 לוח חודשי של המעבדה | [query-1-1](DBProject_216217489_326335387/שלב%20ג/screenshots/views/query-1-1.jpg) | 10 | 46 ms |
| 1.2 רופאים עם הכי הרבה חריגות | [query-1-2](DBProject_216217489_326335387/שלב%20ג/screenshots/views/query-1-2.jpg) | 5 | 40 ms |
| מבט בית המרקחת, 10 רשומות | [view-2](DBProject_216217489_326335387/שלב%20ג/screenshots/views/view-2.jpg) | 10 | 30 ms |
| 2.1 ניפוק לפי חודש, מחלקה וסוג תרופה | [query-2-1](DBProject_216217489_326335387/שלב%20ג/screenshots/views/query-2-1.jpg) | 10 | 147 ms |
| 2.2 מרשמים בסיכון מלאי או תוקף | [query-2-2](DBProject_216217489_326335387/שלב%20ג/screenshots/views/query-2-2.jpg) | 10 | 16 ms |
| מבט הניטור, 10 רשומות | [view-3](DBProject_216217489_326335387/שלב%20ג/screenshots/views/view-3.jpg) | 10 | 15 ms |
| 3.1 עמידה בניטור | [query-3-1](DBProject_216217489_326335387/שלב%20ג/screenshots/views/query-3-1.jpg) | 10 | 1.33 s |
| 3.2 תוצאות ניטור חריגות | [query-3-2](DBProject_216217489_326335387/שלב%20ג/screenshots/views/query-3-2.jpg) | 10 | 1.08 s |

#### שאילתה 1.1 — לוח חודשי של המעבדה

**השאלה העסקית:** כמה תוצאות היו בכל חודש ובכל קטגוריה, מה זמן המענה הממוצע, ומה אחוז החריגות?

```sql
SELECT * FROM v_lab_monthly_stats        -- כל העבודה נעשית במבט העזר: date_trunc, avg, FILTER
ORDER BY month DESC, category            -- החודשים האחרונים קודם
LIMIT 10;
```

**הפלט ב־pgAdmin:**

![פלט שאילתה 1.1](DBProject_216217489_326335387/שלב%20ג/screenshots/views/query-1-1.jpg)

#### שאילתה 1.2 — חמשת הרופאים עם הכי הרבה חריגות פתוחות ברבעון האחרון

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

![פלט שאילתה 1.2](DBProject_216217489_326335387/שלב%20ג/screenshots/views/query-1-2.jpg)

**למה פונקציית חלון ולא GROUP BY:** `GROUP BY doctorid` היה מאבד את הקטגוריה. `sum() OVER (PARTITION BY doctorid)` מחשב סכום לרופא אבל משאיר שורה לכל קטגוריה, ואז `row_number()` בוחר את המובילה.

#### שאילתה 2.1 — ניפוק לפי חודש, מחלקה וסוג תרופה ב־2026

**השאלה העסקית:** בכל חודש, בכל סוג מחלקה ובכל סוג תרופה: כמה מרשמים היו, איזה אחוז מהם נופק עד הסוף, ותוך כמה ימים בממוצע? השאילתה מצרפת ומקבצת את המרשמים של שנה שלמה, ולכן נמדדה ב־147 ms, יותר משליפת 10 שורות. זו מדידה יחידה, ולא השוואת ביצועים.

```sql
SELECT * FROM v_ward_month_pharmacy_stats              -- מבט על מבט: הסיכום נעשה ב־v_ward_month_pharmacy_stats
WHERE month >= DATE '2026-01-01' AND month < DATE '2027-01-01'   -- טווח חצי פתוח: מתאים לאינדקס יותר מ־extract(year)
ORDER BY month DESC, wardtype, medication_type LIMIT 10;
```

**הפלט ב־pgAdmin:**

![פלט שאילתה 2.1](DBProject_216217489_326335387/שלב%20ג/screenshots/views/query-2-1.jpg)

#### שאילתה 2.2 — מרשמים פעילים בסיכון מלאי או תוקף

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

![פלט שאילתה 2.2](DBProject_216217489_326335387/שלב%20ג/screenshots/views/query-2-2.jpg)

#### שאילתה 3.1 — עמידה בניטור לפי מחלקה וחומר פעיל

```sql
SELECT wardtype, ingredientname, count(*) AS obligations,
       round(100.0 * count(*) FILTER (WHERE monitoring_status = 'Completed') / count(*), 2) AS compliance_pct   -- אחוז שהושלמו
FROM v_medication_monitoring_compliance
WHERE monitoring_status IN ('Completed','Overdue')     -- רק דרישות שהושלמו או שמועדן עבר. Pending ו־Future עוד לא נמדדות
GROUP BY 1, 2 ORDER BY obligations DESC, wardtype, ingredientname LIMIT 10;
```

**הפלט ב־pgAdmin:**

![פלט שאילתה 3.1](DBProject_216217489_326335387/שלב%20ג/screenshots/views/query-3-1.jpg)

#### שאילתה 3.2 — מרשמים פעילים עם תוצאת ניטור חריגה והתראה פתוחה

```sql
SELECT v.prescriptioncode, v.patient_name, v.ingredientname, v.testcode, v.resultedat, a.severity
FROM v_medication_monitoring_compliance v
JOIN labalert a ON a.resultid = v.resultid AND a.status = 'Open'   -- צירוף מבט לטבלה: רק תוצאות עם התראה פתוחה
WHERE v.prescription_status = 'Active' AND v.isabnormal
ORDER BY v.resultedat DESC, v.prescriptioncode, v.testcode, a.alertid LIMIT 10;   -- החדשים קודם
```

**הפלט ב־pgAdmin:**

![פלט שאילתה 3.2](DBProject_216217489_326335387/שלב%20ג/screenshots/views/query-3-2.jpg)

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

<a name="queries-on-integrated-db"></a>

### שאילתות המעבדה על הבסיס המשולב

**הדרישה:** להריץ את השאילתות מהשלב הקודם על הבסיס המשולב ולוודא שהן עדיין עובדות.

- **המעבדה.** אותו `Queries.sql` משלב ב׳ רץ בלי אף שינוי, פעם על גיבוי שלב ב׳ ופעם על הבסיס המשולב (`.\stage-c.ps1 replay`). [השוואה לפני ואחרי](DBProject_216217489_326335387/שלב%20ג/stage_b_rerun/lab_before_after.md).
- **בית המרקחת.** 19 שימושים ב־`p.ID` הוחלפו, כי המפתח של המטופל השתנה מתעודת זהות למפתח מספרי. כל שינוי מסומן `-- INTEGRATION CHANGE`. [ההשוואה המלאה](DBProject_216217489_326335387/שלב%20ג/stage_b_rerun/pharmacy_queries.diff) · [התוצאות](DBProject_216217489_326335387/שלב%20ג/stage_b_rerun/pharmacy_output.md).
- **UPDATE ו־DELETE.** קובץ בית המרקחת רץ בתוך `BEGIN … ROLLBACK` ([העטיפה](DBProject_216217489_326335387/שלב%20ג/stage_b_rerun/run_pharmacy_queries_safely.sql)). פעולות השינוי נבדקות, אבל לא משנות את הבסיס, ולכן טביעות האצבע נשארות קבועות.
- **הסתייגות.** שאילתה S9 של בית המרקחת תלויה בתאריך ההרצה, ולכן התוצאה שלה משתנה מיום ליום.

**דוגמה לתיקון: שאילתה S1, צורה A** (מתוך [ההשוואה](DBProject_216217489_326335387/שלב%20ג/stage_b_rerun/pharmacy_queries.diff); `-` השורה המקורית, `+` השורה אחרי האינטגרציה):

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

[לתוכן העניינים](#contents)

<a name="run-c"></a>

## הוראות הרצה

<a name="run-integration"></a>

### הרצת האינטגרציה ב־Docker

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

אחרי `up`: PostgreSQL בפורט 55433 ו־pgAdmin ב־`http://localhost:18081`, שניהם רק ב־localhost. הבנייה מחליפה רק בסיסי נתונים ייעודיים בתוך פרויקט ה־Compose של שלב ג׳, ולא נוגעת בשום בסיס אחר. [הוראות למחשב השני](DBProject_216217489_326335387/שלב%20ג/PARTNER_COMPUTER.md) · [יומן הבנייה](DBProject_216217489_326335387/שלב%20ג/audit/pipeline_rebuild.log).

**שתי דרכים שבהן הבנייה רצה בפועל:** במחשב של נועה אותו סקריפט shell רץ מול PostgreSQL 16 נייד של Windows. במחשב של מוריה הוא רץ דרך Docker. בשני המחשבים התקבלה אותה טביעת אצבע, ו־GitHub Actions בונה דרך Docker ומשווה אליה בכל push.

#### השירותים ב־docker-compose

| שירות | Image | תפקיד |
|---|---|---|
| `db` | postgres:16.16 | הבסיס המשולב. פורט 55433 ב־localhost בלבד. תיקיית שלב ג׳ מחוברת לקריאה בלבד ב־`/stage` |
| `pgadmin` | dpage/pgadmin4 | ממשק גרפי בפורט 18081. השרת "Stage C PostgreSQL" מוגדר מראש |
| `converter` | postgres:18.7 | ממיר את הגיבוי של בית המרקחת ל־SQL (רק pg_restore 18 קורא אותו). רץ רק בבנייה (profile `pipeline`) |
| `pipeline` | postgres:16.16 | מריץ את `build_integrated_db.sh`. מחובר לתיקיית שלב ב׳ כדי לקרוא את גיבוי המעבדה. רץ רק בבנייה |
| `query_lab` | נבנה מקומית | בונוס B7. עולה רק עם `--profile ai` |

הסיסמאות נשמרות בקובץ `.env`, שלא עולה ל־Git. [docker-compose.yml](DBProject_216217489_326335387/שלב%20ג/docker/docker-compose.yml).

#### stage-c.ps1 — הפעולות

| פקודה | מה היא עושה |
|---|---|
| `.\stage-c.ps1 rebuild` | מעלה את db, מריץ converter ואת pipeline. בונה את הבסיס המשולב מאפס משני הגיבויים |
| `.\stage-c.ps1 verify` | מריץ `Verify.sql` על `hospital_integrated` |
| `.\stage-c.ps1 replay` | מריץ את שאילתות שלב ב׳ של שני האגפים, לפני ואחרי |
| `.\stage-c.ps1 backup` | יוצר את `backup3.dump` ו־`backup3.sql` ומחשב SHA-256 |
| `.\stage-c.ps1 restore-test` | משחזר את `backup3.dump` לבסיס ריק, מריץ Verify, ומשווה טביעות לבסיס המקורי |
| `.\stage-c.ps1 fingerprint -Machine <שם>` | שומר את טביעת האצבע ב־`build/fingerprint_<שם>.txt` |
| `.\stage-c.ps1 up` / `down` | מעלה או מוריד את db ו־pgAdmin |

#### build_integrated_db.sh שורה אחר שורה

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

[לתוכן העניינים](#contents)

<a name="restore-c"></a>

## גיבוי, שחזור ואימות

<a name="backup3"></a>

### גיבוי ואימות הבסיס המשולב

#### הגיבוי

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

[טביעות SHA-256 של שני הקבצים](DBProject_216217489_326335387/שלב%20ג/audit/backup3_sha256.txt).

#### איפה שוחזר ומה נבדק

| שחזור | איפה | תוצאה | ראיה |
|---|---|---|---|
| Custom בשורת פקודה | מחשב של נועה | 31/31, טביעות זהות | [יומן](DBProject_216217489_326335387/שלב%20ג/audit/restore_test.log) |
| SQL בשורת פקודה | מחשב של נועה | 31/31, טביעות זהות | [יומן](DBProject_216217489_326335387/שלב%20ג/audit/restore_plain_verify.log) |
| Custom ב־pgAdmin 9.19 | מחשב של נועה | 31/31, טביעות זהות | [צילום](DBProject_216217489_326335387/שלב%20ג/screenshots/pgadmin/restore.jpg) · [ספירות](DBProject_216217489_326335387/שלב%20ג/screenshots/pgadmin/counts.jpg) |
| בנייה מחדש מאפס, ו־Custom בשורת פקודה | מחשב של מוריה | 31/31, טביעות זהות לשל נועה | [ראיות](#integration-partner-restore) · [צילום](DBProject_216217489_326335387/שלב%20ג/screenshots/partner/03-fingerprint.png) |
| Custom ב־pgAdmin 9.18 | מחשב של מוריה | Successfully completed, 20,000 מרשמים, 3,500 מטופלים | [צילום](DBProject_216217489_326335387/שלב%20ג/screenshots/partner/04-pgadmin-restore.png) · [ספירות](DBProject_216217489_326335387/שלב%20ג/screenshots/partner/05-pgadmin-counts.png) |

#### Verify.sql — 31 בדיקות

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

[הקובץ המקורי](DBProject_216217489_326335387/שלב%20ג/Verify.sql) · [פלט ההרצה](DBProject_216217489_326335387/שלב%20ג/audit/Verify.sql.log).

#### fingerprint.sql — טביעת אצבע לכל טבלה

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

<a name="integration-partner-restore"></a>

### אימות הבסיס המשולב במחשב של מוריה

הבנייה והבדיקות שוחזרו במחשב השני (של מוריה כדורי) ב־6.12.2026 לפי [הוראות השחזור](DBProject_216217489_326335387/שלב%20ג/PARTNER_COMPUTER.md). Docker Desktop 29.5.3, Docker Compose v5.1.4, PostgreSQL 16.16 ו־pgAdmin 4 9.18, בפורטים 55433 ו־18081 ב־localhost. הפקודות של `stage-c.ps1` הורצו דרך סקריפט עוטף מקומי ששמר את הפלטים בתיקייה הזו.

| בדיקה | תוצאה | ראיה |
|---|---|---|
| `.\stage-c.ps1 rebuild` | עבר. 19 הטבלאות נבנו מחדש מהגיבויים של שני האגפים | [rebuild.log](DBProject_216217489_326335387/שלב%20ג/audit/partner/rebuild.log) · [צילום הסביבה](DBProject_216217489_326335387/שלב%20ג/screenshots/partner/01-compose.png) · [פלט docker compose](DBProject_216217489_326335387/שלב%20ג/audit/partner/docker_compose.txt) |
| `.\stage-c.ps1 verify` | 31 מתוך 31 בדיקות עברו | [verify.log](DBProject_216217489_326335387/שלב%20ג/audit/partner/verify.log) · [צילום](DBProject_216217489_326335387/שלב%20ג/screenshots/partner/02-verify.png) |
| `.\stage-c.ps1 restore-test` | PASS. טביעות האצבע אחרי שחזור `backup3.dump` זהות | [restore_test.log](DBProject_216217489_326335387/שלב%20ג/audit/partner/restore_test.log) |
| `.\stage-c.ps1 fingerprint -Machine moriya` | זהה לטביעה מהמחשב של נועה בכל 19 הטבלאות (0 הבדלים ב־Compare-Object) | [fingerprint_moriya.txt](DBProject_216217489_326335387/שלב%20ג/audit/partner/fingerprint_moriya.txt) · [השוואה](DBProject_216217489_326335387/שלב%20ג/audit/partner/fingerprint_comparison.txt) · [צילום](DBProject_216217489_326335387/שלב%20ג/screenshots/partner/03-fingerprint.png) |
| שחזור ב־pgAdmin לבסיס `stage_c_restore_pgadmin` | Successfully completed, פורמט Custom עם No owner ו־No privileges | [צילום התהליך](DBProject_216217489_326335387/שלב%20ג/screenshots/partner/04-pgadmin-restore.png) |
| ספירות ב־Query Tool | 20,000 מרשמים, 3,500 מטופלים, 1,000 רופאים, 27,647 תוצאות במבט המעבדה | [צילום](DBProject_216217489_326335387/שלב%20ג/screenshots/partner/05-pgadmin-counts.png) |
| Verify וטביעות על הבסיס ששוחזר ב־pgAdmin | 31/31 עברו, 19 טבלאות זהות לבסיס המשולב | [pgadmin_restore_verify.log](DBProject_216217489_326335387/שלב%20ג/audit/partner/pgadmin_restore_verify.log) · [השוואה](DBProject_216217489_326335387/שלב%20ג/audit/partner/pgadmin_restore_fingerprint_comparison.txt) |

את `backup3.dump` הכנסנו לתיקיית האחסון של pgAdmin עם `docker compose cp`, ומשם בחרנו אותו ב־Storage Manager בחלון ה־Restore.

<a name="evidence-c"></a>

## צילומי הרצה ותוצאות

<a name="integration-photos"></a>

### צילומי המבטים והשאילתות על הבסיס המשולב

צילומי pgAdmin 4 9.19 הופקו מטעם נועה במחשב שלה ב־6.12.2026 על PostgreSQL 16.16 מקומי, בפורט 55433. המבטים ושש השאילתות הורצו ב־Query Tool על `hospital_integrated`. ביסוס המספרים וה־SQL המלא מופיעים ב־[דוח הפלטים](DBProject_216217489_326335387/שלב%20ג/audit/views_output.md) וב־[ViewQueries.sql](DBProject_216217489_326335387/שלב%20ג/ViewQueries.sql).

| רכיב | צילום המבט | שאילתה ראשונה | שאילתה שנייה |
|---|---|---|---|
| מעבדה | [10 תוצאות](DBProject_216217489_326335387/שלב%20ג/screenshots/views/view-1.jpg) | [לוח חודשי, 10 שורות](DBProject_216217489_326335387/שלב%20ג/screenshots/views/query-1-1.jpg) | [5 רופאים](DBProject_216217489_326335387/שלב%20ג/screenshots/views/query-1-2.jpg) |
| בית המרקחת | [10 מרשמים](DBProject_216217489_326335387/שלב%20ג/screenshots/views/view-2.jpg) | [פילוח חודשי, 10 שורות](DBProject_216217489_326335387/שלב%20ג/screenshots/views/query-2-1.jpg) | [מצב אצוות ומלאי, 10 שורות](DBProject_216217489_326335387/שלב%20ג/screenshots/views/query-2-2.jpg) |
| ניטור חוצה אגפים | [10 דרישות בדיקה](DBProject_216217489_326335387/שלב%20ג/screenshots/views/view-3.jpg) | [עמידה בניטור, 10 שורות](DBProject_216217489_326335387/שלב%20ג/screenshots/views/query-3-1.jpg) | [תוצאות חריגות, 10 שורות](DBProject_216217489_326335387/שלב%20ג/screenshots/views/query-3-2.jpg) |

#### שחזור ב־pgAdmin

שחזרנו את `backup3.dump` בפורמט Custom לבסיס ריק בשם `stage_c_restore_pgadmin`, עם אפשרויות No owner ו־No privileges. תהליך השחזור הסתיים ב־Finished. ב־Query Tool התקבלו 3,500 מטופלים, 1,000 רופאים, 20,000 מרשמים ו־27,647 תוצאות במבט המעבדה. כל 31 בדיקות Verify עברו, וטביעות האצבע של כל 19 הטבלאות העסקיות תאמו לבסיס המשולב. [צילום התהליך](DBProject_216217489_326335387/שלב%20ג/screenshots/pgadmin/restore.jpg) · [צילום הספירות](DBProject_216217489_326335387/שלב%20ג/screenshots/pgadmin/counts.jpg) · [פלט Verify](DBProject_216217489_326335387/שלב%20ג/audit/restore_pgadmin_verify.log) · [השוואת טביעות](DBProject_216217489_326335387/שלב%20ג/audit/restore_pgadmin_fingerprint_comparison.txt).

#### Query Lab

ממשק Streamlit הציג שאלה בעברית על מעקב HbA1c למרשמי מטפורמין, SQL, 20 שורות, זמן ריצה ותוכנית EXPLAIN. ההרצה התבצעה במצב לא מקוון דרך תצוגות ההדגמה. [צילום ההרצה](DBProject_216217489_326335387/שלב%20ג/screenshots/query-lab/offline.jpg).

[לתוכן העניינים](#contents)

<a name="extensions"></a>

## הרחבות והדגמות

<a name="bonus-overview"></a>

### הרחבות והדגמות על הבסיס המשולב

| בונוס | מה זה | למה זה מרשים | ראיה |
|---|---|---|---|
| **B1** שחזור בפקודה אחת בשני מחשבים | `.\stage-c.ps1 rebuild` בונה הכול מאפס ב־Docker | אותה תוצאה בדיוק בשני מחשבים, מוכח בטביעות אצבע | [נועה](DBProject_216217489_326335387/שלב%20ג/audit/fingerprint_noa.txt) · [מוריה](#integration-partner-restore) |
| **B2** מנוע הינדוס לאחור | קוד Python שמפיק את התרשימים מהקטלוג ובודק אותם | האלגוריתם לא רק כתוב, הוא רץ ונבדק | [דוח](DBProject_216217489_326335387/שלב%20ג/reverse_engineering/roundtrip_report.md) |
| **B3** נתוני ייחוס אמיתיים מהאינטרנט | 28 מזהי RxCUI וסיווגי ATC, ו־20 קודי LOINC | מזהים ציבוריים אמיתיים מ־NLM ומ־openFDA, עם תיעוד מקור לכל ערך | [מקורות](#bonus-real-data) |
| **B4** ניטור חוצה אגפים | מרשם → הזמנת בדיקה → תוצאה → התראה | הופך שתי מערכות למערכת אחת | [דוגמה](#bonus-monitoring) |
| **B5** הרשאות דרך מבטים | תפקידים שרואים רק את המבט שלהם, ו־CHECK OPTION | אבטחה ברמת בסיס הנתונים | [פלט](DBProject_216217489_326335387/שלב%20ג/bonus/security/demo.log) |
| **B6** מבט ממומש | 13.7 ms → 0.03 ms | מראה הבנה של ביצועים | [מדידות](#bonus-mview) |
| **B7** מעבדת שאילתות | שאלה בעברית → SQL → תוצאה ותוכנית EXPLAIN | ממשק Streamlit שמריץ רק SQL שנבדק מראש, עם משתמש לקריאה בלבד | [הוראות](#bonus-query-lab) · [צילום](DBProject_216217489_326335387/שלב%20ג/screenshots/query-lab/offline.jpg) |
| **B8** טבלאות זרות (FDW) | שיטה א׳ של המרצה, כהדגמה על שני שרתים | השוואה מעשית בין שיטות האינטגרציה | [הדגמה](#bonus-fdw) |
| **B9** CI ב־GitHub Actions | בכל push שרת של GitHub בונה, בודק ומשחזר | בדיקה אוטומטית בכל שינוי | [workflow](.github/workflows/stage-c-integration.yml) |
| **B10** תרשימים ב־GitHub | תרשימי Mermaid שמוצגים ישירות בדוח כתמונה, עם קובץ המקור | הדוח קריא בלי לפתוח קבצים | למעלה בדוח |
| **B11** סרטון האינטגרציה | שמונת השלבים של `Integrate.sql` כאנימציה של 27 שניות | רואים את האינטגרציה קורית, עם המספרים האמיתיים | [GIF](DBProject_216217489_326335387/שלב%20ג/bonus/visual/images/integration-movie.gif) · [MP4](DBProject_216217489_326335387/שלב%20ג/bonus/visual/images/integration-movie.mp4) |
| **B12** חוקר אינטראקטיבי | דף HTML אחד שעובד בלי אינטרנט: סרטון שאפשר לעצור, מפת סכמה לחיצה ותרשימים עם ריחוף | אפשר לפתוח בהגנה ולענות על שאלות מתוך הנתונים | [explorer/index.html](DBProject_216217489_326335387/שלב%20ג/bonus/visual/explorer/index.html) |
| **B13** מסע דרישות הניטור | תרשים Sankey של 10,458 דרישות ניטור: תרופה → בדיקה → תוצאה → התראה | מראה בתמונה אחת למה צריך את שני האגפים יחד | [תמונה](DBProject_216217489_326335387/שלב%20ג/bonus/visual/images/monitoring-sankey.png) |
| **B14** מטופלת אחת, שני אגפים | ציר זמן של מטופלת: מרשמים ותוצאות מעבדה על אותו ציר | הסיפור של מטופלת אחת, שלפני האינטגרציה היה מפוצל בין שני בסיסים | [תמונה](DBProject_216217489_326335387/שלב%20ג/bonus/visual/images/patient-360.png) |
| **B15** מפות חום | מרשמים לפי מחלקה וחודש, ועמידה בניטור לפי מחלקה וחומר פעיל | מוצא איפה הניטור נכשל | [מחלקה × חודש](DBProject_216217489_326335387/שלב%20ג/bonus/visual/images/heatmap-ward-month.png) · [עמידה](DBProject_216217489_326335387/שלב%20ג/bonus/visual/images/heatmap-compliance.png) |
| **B16** גלקסיית האינטגרציה | כל הבסיס המשולב כגרף תלת־ממדי של 5,548 ישויות ו־69,447 קשרים: שתי גלקסיות נפרדות, והגשר שהאינטגרציה בונה ביניהן. Galaxy.sql מוכיח את זה ב־pgAdmin בחיפוש בגרף עם `WITH RECURSIVE` | הוכחה בגרף שלפני האינטגרציה אין אף מסלול בין האגפים ואחריה כל ישות מקושרת נגישה מכל ישות, ומסלול קצר ביותר בין כל שתי ישויות ב־SQL | [דף](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/galaxy.html) · [SQL](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/Galaxy.sql) · [GIF](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/images/galaxy-movie.gif) |

#### B3 — נתונים אמיתיים

`fetch_reference_data.py` שולף מהממשקים הציבוריים של הספרייה הרפואית הלאומית של ארה״ב (RxNorm, RxClass, Clinical Tables) ומ־openFDA. הפלט נשמר ב־CSV וב־`manifest.json` עם כתובות, זמנים וטביעות SHA-256. הבנייה קוראת את `RealReferenceData.sql` מהמאגר, ולכן היא עובדת גם בלי אינטרנט.

```sql
-- מזהים ציבוריים מאומתים. קוד ATC נשמר רק כשהממשק החזיר סיווג אחד חד־משמעי
BEGIN;
UPDATE activeingredient SET rxcui='6809', atccode='A10BA', atcclassname='Biguanides' WHERE ingredientname='metformin';
--                          ↑ מזהה RxNorm   ↑ קוד ATC      ↑ קבוצת הסיווג              ↑ איזה חומר מעדכנים
UPDATE activeingredient SET rxcui='1191', atccode=NULL, atcclassname=NULL WHERE ingredientname='aspirin';
-- לאספירין יש כמה סיווגי ATC, ולכן הקוד נשאר NULL במקום לנחש
```

#### B5 — הרשאות דרך מבטים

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

**מה ההדגמה ([Demo.sql](DBProject_216217489_326335387/שלב%20ג/bonus/security/Demo.sql)) מראה:**

1. `SET ROLE lab_staff` ואז קריאה מ־`v_lab_results_overview`: מצליחה ומחזירה תוצאה.
2. `has_table_privilege` מחזיר false גם לטבלה `prescription` וגם למבט של בית המרקחת.
3. `SELECT` ישיר מ־`prescription` נכשל בשגיאה 42501 (permission denied).
4. אחרי `RESET ROLE`, בתוך טרנזקציה: עדכון התראה דרך `v_open_lab_alerts` ל־Resolved נכשל בשגיאה 44000 (new row violates check option), כי השורה הייתה יוצאת מתנאי המבט. ואז ROLLBACK.

[הפלט המלא](DBProject_216217489_326335387/שלב%20ג/bonus/security/demo.log).

#### B6 — מבט ממומש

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

#### B7 — מעבדת שאילתות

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

ניסיון DELETE דרך המשתמש הזה נדחה בשרת. [בדיקות הניתוב](DBProject_216217489_326335387/שלב%20ג/bonus/query_lab/routing_tests.txt) · [הדגמה](DBProject_216217489_326335387/שלב%20ג/bonus/query_lab/DEMO.md).

#### B8 — טבלאות זרות (FDW)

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

#### B9 — CI

[ה־workflow](.github/workflows/stage-c-integration.yml) רץ בכל push שנוגע בתיקיית שלב ג׳. שרת Ubuntu של GitHub מריץ את בדיקות ה־unittest של ההינדוס לאחור ושל מעבדת השאילתות, ואת `check_diagrams.py`. אחר כך הוא מריץ `rebuild`, `verify`, `replay` ו־`restore-test`, ובסוף משווה את טביעת האצבע שלו ל־`fingerprint_noa.txt`. אם יש הבדל אחד, הבנייה נכשלת. היומנים נשמרים כקובץ מצורף להרצה. התג בראש הדוח מראה את תוצאת ההרצה האחרונה.

#### B11–B15 — בונוסים חזותיים

![סרטון האינטגרציה](DBProject_216217489_326335387/שלב%20ג/bonus/visual/images/integration-movie.gif)

הסרטון מראה את `Integrate.sql` שלב אחרי שלב: שני בסיסים נפרדים, שחזור לבסיס אחד, העברת תשע טבלאות ב־`ALTER TABLE … SET SCHEMA`, מיזוג מטופלים ורופאים, מיפוי המפתחות של המרשם ושכבת הניטור. הוא נוצר מקוד, לא צולם: פונקציה אחת מציירת SVG לכל רגע, ו־Chrome בלי חלון מצלם 675 פריימים. מאותה פונקציה עובד הסרטון האינטראקטיבי בחוקר.

| | |
|---|---|
| ![Sankey](DBProject_216217489_326335387/שלב%20ג/bonus/visual/images/monitoring-sankey.png) | ![מטופלת אחת](DBProject_216217489_326335387/שלב%20ג/bonus/visual/images/patient-360.png) |
| **B13.** 34.9% מהבדיקות בוצעו בזמן ו־47.6% לא בוצעו. לכל אחת מ־725 התוצאות החריגות נפתחה התראה, ואף אחת לא טופלה | **B14.** Shira Yitzhaki ממחלקת דיאליזה: 19 מרשמים עם חובת ניטור, 24 תוצאות מעבדה, 6 חריגות |
| ![מחלקה × חודש](DBProject_216217489_326335387/שלב%20ג/bonus/visual/images/heatmap-ward-month.png) | ![עמידה בניטור](DBProject_216217489_326335387/שלב%20ג/bonus/visual/images/heatmap-compliance.png) |
| **B15.** קרדיולוגיה וגריאטריה הכי עמוסות | **B15.** עמידה בניטור לפי מחלקה וחומר פעיל, ממוצע 42.3% |

כל המספרים נשלפו מ־`hospital_integrated` בשאילתות SELECT בלבד ([VisualData.sql](DBProject_216217489_326335387/שלב%20ג/bonus/visual/VisualData.sql)). שום קובץ הגשה לא שונה, וטביעות האצבע של הטבלאות זהות לגיבוי. [ההסבר המלא והוראות ההפקה](#bonus-visual).

#### B16 — גלקסיית האינטגרציה

![גלקסיית האינטגרציה](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/images/galaxy-movie.gif)

כל ישות בבסיס המשולב היא כוכב וכל קשר הוא קו: 3,500 מטופלים, 1,000 רופאים, 500 סוגי בדיקות, 500 תרופות, 20 מחלקות ו־28 חומרים פעילים. לפני האינטגרציה יש שתי גלקסיות, ואף קו לא עובר ביניהן. אחרי האינטגרציה 13 בדיקות־שער, 28 חומרים פעילים ו־3,464 קשרים חדשים בונים גשר. [galaxy.html](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/galaxy.html) נפתח בלחיצה כפולה וגם בלי אינטרנט: מסובבים, מעבירים בין לפני לאחרי, ומקבלים מסלול קצר ביותר בין כל שתי ישויות.

[Galaxy.sql](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/Galaxy.sql) מוכיח את אותו הדבר בשבע שאילתות SELECT להרצה ב־pgAdmin. חיפוש בגרף עם `WITH RECURSIVE` מראה שלפני האינטגרציה מ־Uri Cohen (מעבדה) אפשר להגיע ל־3,620 ישויות ולאף ישות של בית המרקחת, ואחריה לכל 5,168 הישויות המקושרות, בלי יותר מ־6 צעדים. המסלול Uri Cohen → CA Calcium → calcitonin → Calcitonin 2 שהדף מצייר יוצא בדיוק אותו דבר גם ב־SQL. הכול לקריאה בלבד, וטביעות האצבע של הבסיס לא השתנו. [ההסבר המלא](#bonus-galaxy).

<a name="bonus-fdw"></a>

### הדגמת טבלאות זרות

בדיקת הצטלבות מזהי מטופלים בוצעה עם שני שרתי PostgreSQL נפרדים ב־localhost, בפורטים 55433 ו־55434. התקבלו אפס מזהים משותפים. EXPLAIN הציג Foreign Scan, ובשאילתת הסינון הודגם Pushdown באמצעות Remote SQL עם WHERE. [פלט](DBProject_216217489_326335387/שלב%20ג/bonus/fdw/demo.log).

ב־Docker הגדירו FDW_PASSWORD במשתנה סביבה והריצו מתיקייה זו:

```powershell
docker compose up -d
docker compose exec -T lab_server pg_restore -U peer -d lab_peer --no-owner --no-privileges --exit-on-error /inputs/lab.dump
docker compose exec -T pharmacy_server pg_restore -U peer -d pharmacy_peer --no-owner --no-privileges --exit-on-error /inputs/pharmacy.dump
docker compose exec -T lab_server psql -U peer -d lab_peer -v peer_host=pharmacy_server -v peer_port=5432 -v peer_user=peer -v "peer_password=$env:FDW_PASSWORD" -f /demo/Demo.sql
```

| שיטה | יתרון | שיקול |
|---|---|---|
| א׳ FDW | המקור נגיש ב־SQL משרת אחר | זמינות השרת המרוחק ועלות העברת מידע |
| ב׳ Migration | כל הנתונים מקומיים ואפשר לתכנן מחדש | העתקת נתונים ומיפוי של כל המבנים |
| ג׳ שינוי טבלאות משוחזרות | המשכיות השאילתות, האילוצים והגיבויים | נדרש מיפוי זהיר של ישויות משותפות |

בהרצה המקומית, צירוף המקורות באותו שרת לקח 7.643 ms לעומת 6.358 ms דרך FDW. אלו מדידות יחידות. [תוכנית ביצוע מקומית](DBProject_216217489_326335387/שלב%20ג/bonus/fdw/local_comparison.log).

<a name="bonus-galaxy"></a>

### מימוש והפקת גלקסיית האינטגרציה

כל הבסיס המשולב כגרף אחד בתלת־ממד: **5,548 ישויות** (מטופלים, רופאים, סוגי בדיקות, תרופות, מחלקות וחומרים פעילים) ו־**69,447 קשרים** ביניהן. לפני האינטגרציה רואים שתי גלקסיות נפרדות, בלי אף קשר ביניהן. לוחצים על "הפעל" ורואים את האינטגרציה בונה גשר: 13 בדיקות־שער ששני העולמות חולקים, 28 חומרים פעילים חדשים ו־3,464 קשרים חדשים.

לצד התמונה יש הוכחה. הקובץ [Galaxy.sql](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/Galaxy.sql) מוכיח את אותו הדבר בשבע שאילתות SELECT שרצות ב־pgAdmin. השאילתות מחפשות בגרף בעזרת `WITH RECURSIVE`, כלומר חיפוש לרוחב (BFS) שכתוב כולו ב־SQL: מה אפשר להשיג ממטופל אחד לפני האינטגרציה ומה אחריה, כמה צעדים מפרידים בין כל שתי ישויות, ומה המסלול הקצר ביותר ביניהן.

הכול נשלף מ־`hospital_integrated` (הבסיס של `backup3`) בשאילתות קריאה בלבד. שום קובץ אחר בפרויקט לא שונה, ושום אובייקט לא נוצר בבסיס.

![גלקסיית האינטגרציה](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/images/galaxy-movie.gif)

[הסרטון ב־MP4](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/images/galaxy-movie.mp4) (24 שניות, 960×540)

---

#### מה יש בתיקייה

| קובץ | מה הוא עושה |
|---|---|
| [galaxy.html](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/galaxy.html) | **הדף.** קובץ אחד (862 KB) שעובד בלי אינטרנט: הגרף, הגופן והתוצאות של Galaxy.sql מוטמעים בתוכו. פותחים בלחיצה כפולה |
| [Galaxy.sql](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/Galaxy.sql) | **ההוכחה ב־SQL.** שבעה סעיפים, כל אחד SELECT אחד, להרצה ב־pgAdmin על `hospital_integrated` |
| [GalaxyData.sql](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/GalaxyData.sql) | אותו גרף כ־JSON: הישויות, הקשרים וההתראות הפתוחות, בשביל הדף |
| [extract_data.py](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/extract_data.py) | מריץ את GalaxyData.sql ואת כל סעיפי Galaxy.sql בטרנזקציה לקריאה בלבד, ובודק שהגרף של הדף זהה לספירות של Galaxy.sql |
| [layout.c](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/layout.c), [layout.py](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/layout.py) | פריסה בתלת־ממד: אלגוריתם כוחות (Fruchterman–Reingold) בשפת C על הקשרים של כל עולם |
| [build.py](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/build.py), [src/galaxy.template.html](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/src/galaxy.template.html) | בניית הדף. הגופן Rubik נלקח מהבונוס החזותי ([../visual/src/vendor](DBProject_216217489_326335387/שלב%20ג/bonus/visual/src/vendor)) |
| [render.py](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/render.py) | הסרטון והתמונות: Chrome בלי חלון מצייר כל פריים, ו־ffmpeg מחבר אותם |
| [data/](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/data/) | מה שנשלף מהבסיס: `nodes.json`, `links.json`, `alerts.json`, `sql_results.json`, ו־`layout.json` |
| [images/](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/images/) | הסרטון (GIF ו־MP4), תמונות לפני, אחרי ומסלול, וצילום של הדף |

---

#### איך פותחים ובודקים

**את הדף:** לחיצה כפולה על `galaxy.html`. הוא נפתח במצב "לפני".

| פעולה | מה קורה |
|---|---|
| **▶ הפעל את האינטגרציה** | חמש שניות של מעבר: העולמות מתקרבים, 13 בדיקות־השער יוצאות מהמעבדה לעמודה באמצע, החומרים הפעילים מופיעים, והגשרים הסגולים נדלקים |
| המחוון לפני ↔ אחרי | כל מצב ביניים, ידנית |
| גרירה, גלגלת | סיבוב וזום |
| ריחוף על כוכב | שם, סוג, עולם, מפתח ומספר קשרים. על בדיקת־שער גם כמה מטופלי מעבדה וכמה מטופלי בית מרקחת משתמשים בה, וכמה התראות פתוחות יש עליה |
| לחיצה על כוכב, ואז על עוד אחד | מסלול קצר ביותר ביניהם. **במצב "לפני" אין מסלול בין העולמות**, ובמצב "אחרי" יש |
| **העתק SQL ל־pgAdmin** | מעתיק את סעיף G5 של Galaxy.sql עם שתי הישויות שנבחרו. מדביקים ב־Query Tool ומקבלים בדיוק את אותו מסלול |
| **📜 ההוכחות ב־SQL** | טבלאות התוצאה של כל שבעת הסעיפים |
| תיבות הסימון | הצגה והסתרה של קשרי המעבדה, קשרי בית המרקחת, גשרי האינטגרציה, 725 ההתראות הפתוחות והתוויות |

**את ה־SQL:** ב־pgAdmin פותחים Query Tool על `hospital_integrated` (Stage C PostgreSQL), טוענים את [Galaxy.sql](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/Galaxy.sql), מסמנים סעיף אחד, מהשורה `-- @g…` עד הנקודה־פסיק, ולוחצים Execute. כל סעיף לוקח בין עשירית שנייה לשלוש שניות.

---

#### הגרף

**ישויות (צמתים).** לכל ישות יש מפתח קצר ועולם מוצא:

| מפתח | ישות | עולם | איך יודעים מאיזה עולם היא | כמה |
|---|---|---|---|---|
| `P:<patientid>` | מטופל | מעבדה / בית מרקחת | הגיע עם מחלקה (`wardid`) מבית המרקחת ב־Integrate.sql, אחרת מעבדה | 3,000 + 500 |
| `D:<doctorid>` | רופא | מעבדה / בית מרקחת | הגיע עם תעודת זהות (`nationalid`) מבית המרקחת, אחרת מעבדה | 500 + 500 |
| `T:<testtypeid>` | סוג בדיקה | מעבדה | | 500 |
| `M:<medicationcode>` | תרופה | בית מרקחת | | 500 |
| `W:<wardid>` | מחלקה | בית מרקחת | | 20 |
| `I:<ingredientid>` | חומר פעיל | נוצר באינטגרציה | `activeingredient` נוספה ב־Integrate.sql | 28 |

**קשרים (קשתות).** כל קשר שייך לעולם שיצר אותו:

| עולם | קשר | מאיפה | כמה |
|---|---|---|---|
| מעבדה | מטופל–סוג בדיקה, מטופל–רופא | ההזמנות של המעבדה עצמה (`testorder` בלי `prescriptioncode`) ו־`labtest` | 27,000 |
| בית מרקחת | מטופל–רופא, מטופל–תרופה, מטופל–מחלקה | `prescription`, `patient.wardid` | 38,983 |
| **אינטגרציה** | תרופה–חומר פעיל, חומר פעיל–סוג בדיקה, מטופל בית מרקחת–סוג בדיקה | `medication.ingredientid`, `monitoringrule`, הזמנות עם `prescriptioncode` | **3,464** |

---

#### מה Galaxy.sql מוכיח

התוצאות כאן הן הפלט האמיתי על `hospital_integrated` (הן נשמרות גם ב־[data/sql_results.json](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/data/sql_results.json)).

##### G1 — לפני האינטגרציה: שני עולמות בלי שום דבר משותף

| ישות | מהמעבדה | מבית המרקחת | בשני העולמות | נוצרו באינטגרציה |
|---|---:|---:|---:|---:|
| מטופלים | 3,000 | 500 | **0** | 0 |
| רופאים | 500 | 500 | **0** | 0 |
| סוגי בדיקות | 500 | 0 | 0 | 0 |
| תרופות | 0 | 500 | 0 | 0 |
| מחלקות | 0 | 20 | 0 | 0 |
| חומרים פעילים | 0 | 0 | 0 | 28 |

"בשני העולמות" הוא מטופל שיש לו גם הזמנת מעבדה מקורית וגם מרשם, או רופא שגם הזמין בדיקה וגם רשם מרשם. אין אף אחד כזה. זה מתאים ל־[audit/counts.md](DBProject_216217489_326335387/שלב%20ג/audit/counts.md): 3,000 + 500 = 3,500 מטופלים, כי אף תעודת זהות של בית המרקחת לא נמצאה במעבדה.

##### G2 — הגשר שהאינטגרציה בנתה

| גשר | כמה | נבנה ב־ |
|---|---:|---|
| תרופה → חומר פעיל | 500 | IntegrationData.sql |
| חומר פעיל → סוג בדיקה (כלל ניטור) | 29 | IntegrationData.sql |
| מרשם → הזמנת בדיקה | 1,857 | `testorder.prescriptioncode` |
| בדיקות מעבדה למטופלי בית מרקחת | 4,177 | `labtest` |
| זוגות שונים של מטופל בית מרקחת → סוג בדיקה | 2,935 | קשתות הגרף |
| בדיקות־שער ששני העולמות משתמשים בהן | 13 | |
| התראות פתוחות על תוצאות ניטור חריגות | 725 | `v_medication_monitoring_compliance` + `labalert` |

##### G3 — ההוכחה בחיפוש בגרף (`WITH RECURSIVE`)

מתחילים ממטופל אחד ומתפשטים לאורך הקשרים עד שאין יותר ישויות חדשות. "לפני" משתמש רק בקשרי המעבדה ובית המרקחת. "אחרי" משתמש בכל הקשרים.

| תרחיש | מעבדה | בית מרקחת | אינטגרציה | הושגו | מתוך המקושרות |
|---|---:|---:|---:|---:|---:|
| לפני, מ־Uri Cohen (מטופל מעבדה, `P:17`) | 3,620 | **0** | 0 | 3,620 | 70.0% |
| לפני, מ־Shira Kadosh (מטופלת בית מרקחת, `P:3001`) | **0** | 1,520 | 0 | 1,520 | 29.4% |
| אחרי, מ־Uri Cohen | 3,620 | 1,520 | 28 | 5,168 | **100%** |
| אחרי, מ־Shira Kadosh | 3,620 | 1,520 | 28 | 5,168 | **100%** |
| אף פעם לא מקושרות | 380 | 0 | 0 | 380 | |

כלומר לפני האינטגרציה הגרף מתפרק לשני רכיבי קשירות, ואחריה יש רכיב אחד שמכיל את כל 5,168 הישויות המקושרות. 380 הישויות שנשארו בחוץ הן רופאי מעבדה שלא הזמינו אף בדיקה. בדף הם "אבק" בשולי גלקסיית המעבדה.

##### G4 — דרגות הפרדה אחרי האינטגרציה

מ־Uri Cohen אפשר להגיע לכל ישות מקושרת **ב־6 צעדים לכל היותר**. לכל תרופה ולכל מחלקה של בית המרקחת בדיוק ב־3 צעדים: Uri → סוג בדיקה → מטופל בית מרקחת שעשה אותה בדיקה → התרופה או המחלקה שלו.

##### G5 — המסלול הקצר ביותר בין שתי ישויות

```
 step | entity            | key    | kind              | world       | link_from_previous
------+-------------------+--------+-------------------+-------------+--------------------
    0 | 👤 Uri Cohen       | P:17   | patient           | lab         |
    1 | 🧪 CA - Calcium    | T:8    | test type         | lab         | lab
    2 | ⚗️ calcitonin      | I:6    | active ingredient | integration | integration
    3 | 💊 Calcitonin 2    | M:1201 | medication        | pharmacy    | integration
```

מטופל מעבדה שעשה בדיקת סידן מחובר לתרופה של בית המרקחת דרך כלל הניטור "calcitonin מחייב בדיקת סידן". את שני המפתחות בשורה `params` אפשר להחליף בכל שתי ישויות. כשאין מסלול, התוצאה ריקה.

##### G6 — בדיקות־השער

13 סוגי הבדיקות שבהם שני העולמות נפגשים. כל אחד משמש 300 מטופלי מעבדה, ובנוסף בין 114 ל־334 מטופלי בית מרקחת. בראש הרשימה ALT (334 מטופלי בית מרקחת, 4 חומרים פעילים מנוטרים, 102 התראות פתוחות), WBC ו־GLU. העמודה האחרונה היא פס `█` שמצויר ב־SQL עצמו עם `repeat()`.

##### G7 — הגרף שהדף מצייר

27,000 קשרי מעבדה, 38,983 קשרי בית מרקחת ו־3,464 קשרי אינטגרציה. `extract_data.py` בודק שהגרף שבדף זהה לספירות האלה בדיוק.

---

#### איך החיפוש ב־SQL עובד

הגרף לא נשמר בשום טבלה. בכל סעיף הוא נבנה מחדש ב־CTE:

1. `nodes` מאחד את שש טבלאות הישויות עם מפתח כמו `'P:' || patientid`.
2. `links` מאחד שמונה שאילתות קשרים, כל אחת עם העולם שלה. `UNION` מסיר כפילויות.
3. `edges` מכפיל כל קשר לשני הכיוונים.
4. **הישג (G3):** CTE רקורסיבי שמתחיל מצומת אחד ומוסיף בכל סיבוב את השכנים. `UNION` (ולא `UNION ALL`) זורק צמתים שכבר נמצאו, ולכן הרקורסיה נעצרת לבד כשאין חדשים.
5. **מרחקים (G4, G5):** `walk(node, hops)` מתקדם צעד אחד בכל סיבוב, עד 8 צעדים. `min(hops)` לכל צומת הוא המרחק הקצר ביותר.
6. **המסלול (G5):** הקשתות שמתקרבות צעד אחד אל המקור נשמרות ב־CTE בשם `back` (עם `MATERIALIZED`, כדי שיחושב פעם אחת). מהיעד הולכים אחורה, ובכל צעד בוחרים את השכן הקטן ביותר לפי `COLLATE "C"`. הכלל הזה דטרמיניסטי, והדף משתמש בדיוק באותו כלל, ולכן הדף ו־SQL מחזירים את אותו מסלול.

```sql
lab_before(node) AS (
    SELECT 'P:17'
    UNION SELECT e.dst FROM lab_before r JOIN edges e ON e.src = r.node WHERE e.world <> 'integration'
),
```

---

#### התמונה

| | |
|---|---|
| ![לפני](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/images/galaxy-before.png) | ![אחרי](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/images/galaxy-after.png) |
| **לפני.** משמאל המעבדה: אשכולות של מטופלים שחולקים סוגי בדיקות, והקווים הבהירים הם רופאי המעבדה. מימין בית המרקחת: כדור צפוף, כי לכל מטופל יש כ־40 מרשמים | **אחרי.** בדיקות־השער (כתום) בעמודה באמצע, החומרים הפעילים (סגול) לידן, והגשרים הסגולים מגיעים אליהן מכל מטופלי בית המרקחת. הנקודות האדומות הן 725 ההתראות הפתוחות |
| ![מסלול](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/images/galaxy-path.png) | ![הדף](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/images/galaxy-page.png) |
| **המסלול של G5** בין Uri Cohen ל־Calcitonin 2, כפי שהדף מצייר אותו | **הדף** במצב "לפני": המספרים בצד נלקחים מתוצאות Galaxy.sql |

**מה המיקום אומר ומה לא.** כל עולם נפרס לבד באלגוריתם כוחות ([layout.c](DBProject_216217489_326335387/שלב%20ג/bonus/galaxy/layout.c)): קשר מושך את שני הקצוות זה לזה, וכל שתי ישויות דוחות זו את זו, ולכן ישויות עם הרבה שכנים משותפים מתקבצות. הנפח של כל עולם יחסי למספר הישויות בו. במצב "אחרי" בדיקות־השער והחומרים הפעילים מסודרים בעמודה במרווח בין העולמות, כדי שהגשר ייראה. **המיקום הוא תמונה של הגרף, לא נתון.** למרחק במרחב אין משמעות קלינית, וכל המספרים באים מ־SQL.

---

#### בדיקות שנעשו

| בדיקה | תוצאה |
|---|---|
| Galaxy.sql רץ בטרנזקציה לקריאה בלבד (`BEGIN READ ONLY`) | עובר. אף סעיף לא כותב |
| טביעת האצבע של הבסיס אחרי כל ההרצות מול [audit/fingerprint_noa.txt](DBProject_216217489_326335387/שלב%20ג/audit/fingerprint_noa.txt) | זהה |
| הגרף של הדף מול ספירות G7 ו־G2 (`extract_data.py`) | זהה: 27,000 / 38,983 / 3,464 קשרים ו־725 התראות |
| המסלול של הדף מול G5, על 12 זוגות (5 קבועים ו־7 אקראיים) | 12 מתוך 12 זהים, כולל שני זוגות בלי מסלול |
| הדף בלי שגיאות JavaScript (`render.py` נכשל אם יש) | עובר |

---

#### הפקה מחדש

צריך Python 3, `psql`, `gcc`, Playwright עם Chrome ו־ffmpeg. פרטי ההתחברות בשמות `PGHOST`, `PGPORT`, `PGUSER`, `PGPASSWORD` הרגילים.

```bash
python3 extract_data.py hospital_integrated   # data/*.json מהבסיס, לקריאה בלבד
python3 layout.py                             # data/layout.json (מקמפל את layout.c)
python3 build.py                              # galaxy.html
python3 render.py                             # images/: סרטון ותמונות
```

אותו בסיס נותן אותו גרף ואותם מספרים. הפריסה מתחילה מזרע קבוע, ו־`layout.json` שמור בתיקייה, כך שהדף והסרטון לא תלויים במחשב שבו בונים.

---

#### שאלות שהמרצה עשויה לשאול

**למה אין אף מטופל משותף לפני האינטגרציה?** כי Integrate.sql ממזג מטופלים לפי תעודת זהות, ואף אחת מ־500 התעודות של בית המרקחת לא קיימת במעבדה. לכן 3,000 + 500 = 3,500. הגרף מראה שהחיבור בין האגפים לא בא ממטופלים משותפים, אלא משכבת הניטור שהאינטגרציה הוסיפה.

**מה בדיוק מחבר את שני העולמות?** שלושה סוגי קשרים חדשים: כל תרופה מקבלת חומר פעיל, 29 כללי ניטור מחברים חומר פעיל לסוג בדיקה, ו־1,857 הזמנות בדיקה למטופלי בית מרקחת נושאות `prescriptioncode`. בלי הקשרים האלה (תיבת הסימון "גשרי האינטגרציה") הגרף חוזר להיות שני רכיבים.

**הנתונים של שכבת הניטור אמיתיים?** לא. כמו שכתוב ב־IntegrationData.sql, זה אכלוס לימודי דטרמיניסטי. הגרף מציג אותו כמו שהוא, ומסמן אותו כ"נוצר באינטגרציה".

**למה 380 רופאים לא מקושרים?** אלה רופאי מעבדה שלא הזמינו אף בדיקה בנתונים של שלב ב׳. הם קיימים בטבלה ואין להם אף קשר.

**למה לא פשוט COUNT?** ספירה מראה כמה שורות יש בכל טבלה. היא לא מראה אם אפשר לעבור מטבלה של אגף אחד לטבלה של האגף השני דרך הנתונים עצמם. חיפוש בגרף מוכיח את זה ישירות, ממטופל ספציפי ועד תרופה ספציפית.

<a name="bonus-monitoring"></a>

### תרחיש ניטור בין האגפים

מרשם מבית המרקחת, הזמנה של המעבדה ותוצאת בדיקה מוצגים דרך אותו מזהה מרשם. השורה הראשונה בדוח 3.2 מציגה מרשם פעיל עם תוצאה חריגה והתראה פתוחה. זהו תרחיש סינתטי מתוך בסיס הפרויקט.

הריצו את שתיים משאילתות הניטור ב־[ViewQueries.sql](DBProject_216217489_326335387/שלב%20ג/ViewQueries.sql) ועיינו ב־[נתוני הפלט](DBProject_216217489_326335387/שלב%20ג/audit/views_output.md#32-simulated-abnormal-results-in-active-prescriptions).

<a name="bonus-mview"></a>

### מדידות ביצוע של המבט הממומש

`Benchmark.sql` מרענן מבט ממומש, מוסיף אינדקס ומשווה שלוש הרצות לשאילתת אוקטובר 2026. הריצו עם psql באמצעות `-f Benchmark.sql`.

| דרך | הרצה 1 | הרצה 2 | הרצה 3 |
|---|---:|---:|---:|
| מבט רגיל | 30.587 ms | 13.831 ms | 13.701 ms |
| מבט ממומש | 0.093 ms | 0.036 ms | 0.027 ms |

הפרש הזמנים נמדד במחשב זה בלבד. המבט הממומש שומר את תוצאת הצבירה, וצריך להריץ REFRESH כדי לכלול שינויים חדשים. ההדגמה מסתיימת ב־ROLLBACK. [EXPLAIN ANALYZE](DBProject_216217489_326335387/שלב%20ג/bonus/mview/benchmark.log).

<a name="bonus-query-lab"></a>

### הפעלת מעבדת השאילתות

היישום ממפה שאלה בעברית לאחת מ־12 תבניות מצרפיות, מציג SQL, הסבר, תוצאה וזמן, ומפיק EXPLAIN. במצב אופציונלי Gemini בוחר מזהה תבנית מרשימה סגורה. כך רק SQL שנבדק מראש מגיע למסד. תצוגות ייעודיות משמיטות שמות ומספרי זיהוי. לכל תוצאה LIMIT 200, והתפקיד מוגבל לשלוש תצוגות ו־statement_timeout של חמש שניות.

אחרי בניית הבסיס המשולב, הגדירו QUERY_LAB_PASSWORD ב־.env ובמשתנה הסביבה של PowerShell. מתוך תיקיית שלב ג׳ הריצו:

```powershell
docker compose --env-file .env -f docker/docker-compose.yml exec -T -e QUERY_LAB_PASSWORD db psql -X -d hospital_integrated -f /stage/bonus/query_lab/Setup.sql
docker compose --env-file .env -f docker/docker-compose.yml --profile ai up -d query_lab
```

פתחו את הפורט 8501 ב־localhost. מצב ברירת המחדל אינו דורש חיבור מודל. להפעלת Gemini הגדירו GEMINI_API_KEY ו־GEMINI_MODEL ב־.env והריצו שוב את פקודת ה־Compose. היישום שולח את השאלה ורשימת תבניות. [תיעוד מודלים רשמי](https://ai.google.dev/gemini-api/docs/models).

[הרצת התבניות ובדיקת הרשאות](DBProject_216217489_326335387/שלב%20ג/bonus/query_lab/DEMO.md). ממשק Streamlit נבדק במצב מקומי והריץ בהצלחה שאלה בעברית מול PostgreSQL. [צילום תוצאה](DBProject_216217489_326335387/שלב%20ג/screenshots/query-lab/offline.jpg). החיבור האופציונלי ל־Gemini ממתין למפתח ולמודל.

<a name="bonus-real-data"></a>

### מקורות נתוני הייחוס

נמשכו ואומתו 28 מזהי RxCUI ו־20 קודי LOINC מול ממשקי NLM. תוויות openFDA סיפקו קטעים הקשריים לתשע מתוך 13 תרופות שנבדקו. ריבוי סיווגי ATC נשמר בטבלה. כשהממשק החזיר כמה סיווגים, הקוד ב־activeingredient נשאר ריק.

[28 החומרים וסיווגי ATC](DBProject_216217489_326335387/שלב%20ג/bonus/real_data/drugs.csv) · [20 בדיקות LOINC](DBProject_216217489_326335387/שלב%20ג/bonus/real_data/tests.csv) · [קטעי תוויות](DBProject_216217489_326335387/שלב%20ג/bonus/real_data/labels.csv) · [כתובות, זמנים וטביעות SHA-256](DBProject_216217489_326335387/שלב%20ג/bonus/real_data/manifest.json).

`fetch_reference_data.py` מרענן את התיעוד ממקורות פתוחים. צינור השחזור קורא את [RealReferenceData.sql](DBProject_216217489_326335387/שלב%20ג/bonus/real_data/RealReferenceData.sql) מהמאגר ועובד גם ללא רשת. ערכי הניטור ומרווחי הזמן הוגדרו לצורך ההדגמה. הקוד אינו מסיק חלונות קליניים מתוויות.

מקורות: [NLM RxNorm](https://rxnav.nlm.nih.gov/RxNormAPIs.html) · [NLM RxClass](https://rxnav.nlm.nih.gov/RxClassAPIs.html) · [NLM Clinical Tables](https://clinicaltables.nlm.nih.gov/) · [openFDA Drug Label](https://open.fda.gov/apis/drug/label/).

<a name="bonus-reproducibility"></a>

### שחזור סביבת האינטגרציה

סקריפט הבנייה הופעל מטעם נועה במחשב שלה מול PostgreSQL 16.16 נייד עם שני הגיבויים המקוריים. בדיקת Verify וטביעות הטבלאות עברו. [יומן בנייה](DBProject_216217489_326335387/שלב%20ג/audit/pipeline_rebuild.log) · [טביעות](DBProject_216217489_326335387/שלב%20ג/audit/fingerprint_noa.txt) · [השוואת שחזור](DBProject_216217489_326335387/שלב%20ג/audit/restore_fingerprint_comparison.txt).

מוריה הריצה במחשב שלה ב־6.12.2026 את `.\stage-c.ps1 rebuild`, את `verify` ואת `restore-test`, ושחזרה את `backup3.dump` גם ב־pgAdmin. טביעות כל 19 הטבלאות זהות לטביעת ההגשה. [ראיות](#integration-partner-restore). [הוראות למחשב של מוריה](DBProject_216217489_326335387/שלב%20ג/PARTNER_COMPUTER.md).

<a name="bonus-security"></a>

### תפקידי משתמש והרשאות למבטים

`Roles.sql` יוצר שלושה תפקידים ללא LOGIN ומעניק לכל אחד הרשאות קריאה מתאימות. `Demo.sql` קורא תוצאה דרך תפקיד המעבדה, מוכיח שהרשאה לטבלת המרשמים חסרה ומדגים CHECK OPTION במבט התראות פתוחות.

בשרת שבשליטתכם, הריצו דרך psql על עותק משוחזר `-f Roles.sql -f Demo.sql`. ההרצה המקומית החזירה 42501 בקריאה חסומה ו־44000 בעדכון שסותר את תנאי המבט. התפקידים שייכים לשרת, וההדגמה בוצעה בעותק נפרד. [פלט](DBProject_216217489_326335387/שלב%20ג/bonus/security/demo.log).

<a name="bonus-visual"></a>

### הפקת החוקר, התרשימים והסרטון

חמישה בונוסים שאפשר **לראות**: סרטון של האינטגרציה, דף אינטראקטיבי אחד שעובד בלי אינטרנט, וארבעה תרשימים שמספרים את הסיפור של הבסיס המשולב. כל מספר בהם נשלף מ־`hospital_integrated`, כלומר מהבסיס של `backup3`, בשאילתות קריאה בלבד. שום קובץ של ההגשה לא שונה בשבילם.

| בונוס | מה רואים | קובץ |
|---|---|---|
| **B11** סרטון האינטגרציה | שמונת השלבים של `Integrate.sql` כאנימציה של 27 שניות: שני בסיסים נפרדים מתאחדים לאחד | [GIF](DBProject_216217489_326335387/שלב%20ג/bonus/visual/images/integration-movie.gif) · [MP4](DBProject_216217489_326335387/שלב%20ג/bonus/visual/images/integration-movie.mp4) |
| **B12** חוקר אינטראקטיבי | דף HTML אחד (497 KB) עם כל התרשימים, סרטון שאפשר לעצור ולגלול, ומפת סכמה שלוחצים בה על טבלה ורואים עמודות, מפתחות ומקור | [explorer/index.html](DBProject_216217489_326335387/שלב%20ג/bonus/visual/explorer/index.html) |
| **B13** מסע דרישות הניטור | תרשים Sankey: 10,458 דרישות ניטור זורמות מהתרופה, דרך מצב הבדיקה ותוצאת המעבדה, עד להתראה | [PNG](DBProject_216217489_326335387/שלב%20ג/bonus/visual/images/monitoring-sankey.png) |
| **B14** מטופלת אחת, שני אגפים | ציר זמן של מטופלת אמיתית מהנתונים: מרשמים מבית המרקחת ותוצאות מהמעבדה על אותו ציר | [PNG](DBProject_216217489_326335387/שלב%20ג/bonus/visual/images/patient-360.png) |
| **B15** מפות חום | מרשמים לפי מחלקה וחודש, ואחוז העמידה בניטור לפי מחלקה וחומר פעיל | [מחלקה × חודש](DBProject_216217489_326335387/שלב%20ג/bonus/visual/images/heatmap-ward-month.png) · [עמידה בניטור](DBProject_216217489_326335387/שלב%20ג/bonus/visual/images/heatmap-compliance.png) |

---

#### B11 — סרטון האינטגרציה

![סרטון האינטגרציה](DBProject_216217489_326335387/שלב%20ג/bonus/visual/images/integration-movie.gif)

**מה רואים, שלב אחרי שלב:**

| זמן | שלב | מה זז על המסך | הפקודה האמיתית ב־Integrate.sql |
|---|---|---|---|
| 0–3 ש׳ | שני בסיסים | המעבדה (כחול) ובית המרקחת (ירוק), כל אחד במסגרת משלו, עם מספר השורות האמיתי | — |
| 3–6 | שחזור | שתי המסגרות נכנסות לבסיס אחד, `hospital_integrated`. בית המרקחת בסכמה זמנית `pharmacy` | `pg_restore` ו־`ALTER SCHEMA public RENAME TO pharmacy` בסקריפט הבנייה |
| 6–9.5 | העברת טבלאות | תשע הטבלאות של בית המרקחת זזות פנימה, והמסגרת של `pharmacy` נעלמת | `ALTER TABLE pharmacy.ward SET SCHEMA public;` ועוד שמונה |
| 9.5–12.5 | מיזוג מטופלים | הקופסה הירוקה של `patient` טסה לתוך הכחולה, המונה עולה מ־3,000 ל־3,500, והצבע הופך לכתום (משותפת) | `INSERT INTO patient … SELECT … FROM pharmacy.patient` |
| 12.5–15.5 | מיזוג רופאים | אותו דבר ל־`doctor`, 500 + 500, עם תג על שני הרישיונות הכפולים | `INSERT INTO doctor … SELECT integrated_license … FROM doctor_mapping`, כשברישיון כפול `integrated_license` מקבל סיומת `-D2` |
| 15.5–18.5 | מיפוי מפתחות | שני חצים כתומים נמתחים מ־`prescription` ל־`patient` ול־`doctor` | `ALTER TABLE prescription ADD COLUMN patient_ref integer`, `UPDATE … SET patient_ref = p.patientid`, ואז `DROP COLUMN patientid` ו־`RENAME COLUMN patient_ref TO patientid` |
| 18.5–22 | שכבת הניטור | שתי טבלאות סגולות חדשות מופיעות, והחץ `Monitors` מחבר את הזמנת הבדיקה למרשם. המונים של המעבדה עולים | `CREATE TABLE activeingredient`, `CREATE TABLE monitoringrule`, `ALTER TABLE testorder ADD COLUMN prescriptioncode` |
| 22–27 | התוצאה | נקודה סגולה עוברת במסלול: כלל ניטור → חומר פעיל → תרופה → מרשם → הזמנה → בדיקה → תוצאה → התראה | — |

**איך זה בנוי:** הסרטון הוא לא וידאו שצולם. זו פונקציית JavaScript אחת, `renderMovie(svg, t)`, שמציירת SVG לכל רגע `t`. מיקום, צבע ושקיפות של כל קופסה מחושבים מ־`t` בעזרת פונקציית האטה (easing). הסקריפט `render.py` פותח את הדף ב־Chrome בלי חלון, מקדם את השעון ב־1/25 שנייה, מצלם 675 פריימים ומחבר אותם ב־ffmpeg ל־MP4 ול־GIF. מאותה פונקציה בדיוק עובד גם הסרטון האינטראקטיבי ב־B12, עם כפתור עצירה וסרגל גלילה.

**מה זה מוכיח בהגנה:** שכל שלב של האינטגרציה מתועד ומובן, ושהמספרים על המסך הם המספרים של `audit/counts.md`.

---

#### B12 — החוקר האינטראקטיבי

קובץ אחד: [explorer/index.html](DBProject_216217489_326335387/שלב%20ג/bonus/visual/explorer/index.html). פותחים אותו בדפדפן בלחיצה כפולה, גם בלי אינטרנט. הספרייה d3, הגופן Rubik והנתונים מוטמעים בתוכו.

| לשונית | מה אפשר לעשות |
|---|---|
| סרטון האינטגרציה | לנגן, לעצור, לגרור את הסרגל לכל שלב |
| מפת הסכמה | ללחוץ על כל אחת מ־19 הטבלאות: בצד מופיעים העמודות והטיפוסים, מפתח ראשי (🔑), מפתחות זרים (↗), מספר השורות, מאיזה אגף הטבלה הגיעה ומה האינטגרציה שינתה בה. החיצים של הטבלה נדלקים והשאר מתעמעמים |
| מסע דרישות הניטור | ריחוף על זרם מראה כמה דרישות עוברות בו ואיזה אחוז מהכול |
| מטופלת אחת, שני אגפים | ריחוף על נקודה מראה את הבדיקה, התאריך והיעד |
| מפות החום | ריחוף על תא מראה את המספרים שמאחורי הצבע |

![מפת הסכמה](DBProject_216217489_326335387/שלב%20ג/bonus/visual/images/schema-map.png)

---

#### B13 — המסע של 10,458 דרישות ניטור

![Sankey](DBProject_216217489_326335387/שלב%20ג/bonus/visual/images/monitoring-sankey.png)

**איך קוראים:** כל יחידה היא דרישת ניטור אחת, כלומר זוג של מרשם ובדיקת דם שהחומר הפעיל שלו מחייב. הנתונים הם מהמבט `v_medication_monitoring_compliance`, שהוא המבט חוצה האגפים של שלב ג׳. העמודה הראשונה היא בית המרקחת, העמודות שאחריה הן המעבדה.

**מה רואים בנתונים:**

- 3,647 בדיקות בוצעו בזמן (34.9%), ו־4,976 לא בוצעו עד היעד (47.6%).
- מתוך הבדיקות שבוצעו, 725 חזרו חריגות, ולכל אחת מהן נפתחה התראה. אף התראה עוד לא טופלה, ולכן העמודה האחרונה כולה "התראה פתוחה".
- זה בדיוק הפער ששלב ד׳ סוגר: הפרוצדורה מזמינה את הבדיקות החסרות, והטריגר סוגר התראה כשהתוצאה מתוקנת.

השאילתה (קריאה בלבד) נמצאת ב־[VisualData.sql](DBProject_216217489_326335387/שלב%20ג/bonus/visual/VisualData.sql) תחת `-- @sankey`.

---

#### B14 — מטופלת אחת, שני אגפים

![ציר זמן של מטופלת](DBProject_216217489_326335387/שלב%20ג/bonus/visual/images/patient-360.png)

Shira Yitzhaki, מחלקת דיאליזה, מטופלת שהגיעה מבית המרקחת. ל־19 מהמרשמים שלה יש חובת ניטור. כל שורה היא מרשם:

- הנקודה הירוקה הכהה היא יום ההנפקה בבית המרקחת.
- הפס הוא החלון שבו הבדיקה צריכה להתבצע, לפי `monitoringrule.maxdaysafterprescription`.
- עיגול ירוק או אדום הוא תוצאה אמיתית מהמעבדה, מהמבט `v_lab_results_overview`.
- X אדום הוא בדיקה שלא בוצעה עד היעד.

**למה זה מרשים:** לפני האינטגרציה, המידע הזה היה מפוצל בין שני בסיסי נתונים שלא הכירו זה את זה. עכשיו שאילתה אחת מציגה את כל הסיפור של המטופלת.

---

#### B15 — מפות חום

![מרשמים לפי מחלקה וחודש](DBProject_216217489_326335387/שלב%20ג/bonus/visual/images/heatmap-ward-month.png)

מהמבט `v_ward_month_pharmacy_stats`: מספר המרשמים בכל מחלקה בכל חודש. קרדיולוגיה וגריאטריה הכי עמוסות, פנימית ב׳ הכי שקטה.

![עמידה בניטור](DBProject_216217489_326335387/שלב%20ג/bonus/visual/images/heatmap-compliance.png)

מהמבט `v_medication_monitoring_compliance`: באיזה אחוז מהמקרים הבדיקה הנדרשת בוצעה בזמן, לכל מחלקה ולכל חומר פעיל. הממוצע הכללי 42.3%. כל תא אדום הוא מקום שבו הפרוצדורה של שלב ד׳ תיצור הכי הרבה הזמנות.

---

#### איך מפיקים מחדש

```bash
# 1. שליפת הנתונים (קריאה בלבד) מהבסיס המשולב. פרטי החיבור במשתני PG* הרגילים
python3 extract_data.py hospital_integrated

# 2. בניית הדף האינטראקטיבי: מטמיע את הקוד, d3, הגופן והנתונים בקובץ אחד
python3 build.py

# 3. צילום התמונות והסרטון ב־Chrome בלי חלון (דורש playwright ו־ffmpeg)
python3 render.py
```

| קובץ | תפקיד |
|---|---|
| [VisualData.sql](DBProject_216217489_326335387/שלב%20ג/bonus/visual/VisualData.sql) | שבע שאילתות SELECT שמחזירות JSON. אין בהן אף פקודת שינוי |
| [extract_data.py](DBProject_216217489_326335387/שלב%20ג/bonus/visual/extract_data.py) | מריץ את השאילתות ב־psql ושומר את התוצאה ב־[data/](DBProject_216217489_326335387/שלב%20ג/bonus/visual/data/) |
| [src/explorer.template.html](DBProject_216217489_326335387/שלב%20ג/bonus/visual/src/explorer.template.html) | הקוד של כל התרשימים והסרטון (SVG ו־d3) |
| [build.py](DBProject_216217489_326335387/שלב%20ג/bonus/visual/build.py) | יוצר את [explorer/index.html](DBProject_216217489_326335387/שלב%20ג/bonus/visual/explorer/index.html) |
| [render.py](DBProject_216217489_326335387/שלב%20ג/bonus/visual/render.py) | מצלם את [images/](DBProject_216217489_326335387/שלב%20ג/bonus/visual/images/) |
| [src/vendor/](DBProject_216217489_326335387/שלב%20ג/bonus/visual/src/vendor/) | d3 7.9 ו־d3-sankey 0.12 (רישיון ISC), גופן Rubik (רישיון OFL) |

**מה לא השתנה:** הבונוסים האלה רק קוראים מהבסיס. `Integrate.sql`, `Views.sql`, `backup3` ושאר קובצי ההגשה לא נגעו, וטביעות האצבע של הטבלאות זהות לאלה שב־[audit/fingerprint_noa.txt](DBProject_216217489_326335387/שלב%20ג/audit/fingerprint_noa.txt).

[לתוכן העניינים](#contents)

<a name="delivery-c"></a>

## הגשה והכנה להגנה

<a name="receiving-team"></a>

### העברת גיבוי המעבדה לצוות המקבל

1. קחו את [backup2.dump](DBProject_216217489_326335387/שלב%20ב/backup2.dump) משלב ב׳ של המעבדה. SHA-256 הוא `6fcacd9ef01f0bad38d48ff35348453af207af81723bd78855ac054150ff6a98`.
2. שחזרו ל־PostgreSQL 16 או לגרסה חדשה תואמת. בדקו שהשחזור נעשה לבסיס ריק בסביבה נפרדת.
3. השתמשו ב־[createTables_lab_current.sql](DBProject_216217489_326335387/שלב%20ג/ForReceivingPair/createTables_lab_current.sql) כקלט ההגדרות להינדוס לאחור. הוא הופק מהגיבוי המשוחזר והוא כולל CREATE TABLE, אילוצים ואינדקסים. פקודת ההפקה היא `pg_dump -s -O -x -d lab_source`.

<a name="integration-delivery"></a>

### דרישות ההגשה לאינטגרציה

| דרישה של המרצה | איפה | מצב |
|---|---|---|
| DSD של האגף החדש | [diagrams/erdplus-export/pharmacy-DSD.png](DBProject_216217489_326335387/שלב%20ג/diagrams/erdplus-export/pharmacy-DSD.png) | הושלם |
| ERD של האגף החדש בהינדוס לאחור | [diagrams/erdplus-export/pharmacy-ERD.png](DBProject_216217489_326335387/שלב%20ג/diagrams/erdplus-export/pharmacy-ERD.png) | הושלם, ממתין לאישור המרצה |
| אלגוריתם הינדוס לאחור | [reverse_engineering/ALGORITHM.md](DBProject_216217489_326335387/שלב%20ג/reverse_engineering/ALGORITHM.md) ו[הינדוס לאחור ותרשימי שני האגפים](#reverse-engineering) | הושלם |
| ERD משולב והחלטות | [diagrams/erdplus-export/integrated-ERD.png](DBProject_216217489_326335387/שלב%20ג/diagrams/erdplus-export/integrated-ERD.png) ו[החלטות האינטגרציה](#integration-design) | הושלם, ממתין לאישור המרצה |
| DSD לאחר אינטגרציה | [diagrams/erdplus-export/integrated-DSD.png](DBProject_216217489_326335387/שלב%20ג/diagrams/erdplus-export/integrated-DSD.png) | הושלם |
| שינוי הטבלאות הקיימות ב־ALTER | [Integrate.sql](DBProject_216217489_326335387/שלב%20ג/Integrate.sql) ו[מימוש האינטגרציה ב־Integrate.sql](#integration-sql) | הושלם |
| נתונים בכל הטבלאות | [audit/counts.md](DBProject_216217489_326335387/שלב%20ג/audit/counts.md) | הושלם |
| הרצת שאילתות שלב ב׳ | [stage_b_rerun/](DBProject_216217489_326335387/שלב%20ג/stage_b_rerun/) ו[שאילתות המעבדה על הבסיס המשולב](#queries-on-integrated-db) | הושלם |
| שני מבטים ושתי שאילתות לכל מבט | [Views.sql](DBProject_216217489_326335387/שלב%20ג/Views.sql), [ViewQueries.sql](DBProject_216217489_326335387/שלב%20ג/ViewQueries.sql), [המבטים](#views) ו[השאילתות עליהם](#view-queries) | הושלם, עם מבט שלישי |
| backup3 | [backup3.dump](DBProject_216217489_326335387/שלב%20ג/backup3.dump), [backup3.sql](DBProject_216217489_326335387/שלב%20ג/backup3.sql) | הושלם, שוחזר בשני מחשבים |
| דוח | הקובץ הזה | הושלם |
| תשובה לשאלות המרצה על ה־ERD | [createTables_integrated.sql](DBProject_216217489_326335387/שלב%20ג/createTables_integrated.sql), [הסקריפט של בית המרקחת](DBProject_216217489_326335387/שלב%20ג/source_pharmacy/createTables_pharmacy_original.sql), [הינדוס לאחור](#reverse-engineering) ו[החלטות האינטגרציה](#integration-design) | נשלח, ממתין לאישור המרצה |
| תג `stage-c-final` | [גרסה מתויגת](https://github.com/moriyakaduri/databaseproject/tree/stage-c-final) | תג קיים במאגר |

מצב אישור המרצה לגבי שני תרשימי ה־ERD מתועד בפריטי ההגשה שלעיל.

**המשך הפרויקט.** התוכניות לתזמון ניטור וליצירת התראות מתוארות ב[תוכניות PL/pgSQL](#programs). בשלב ה׳ המבטים מתחברים למסכי התוצאות, המרשמים והניטור. [נקודות פתוחות](DBProject_216217489_326335387/שלב%20ג/audit/ISSUES.md) · [צילומים והשלמות](DBProject_216217489_326335387/שלב%20ג/SCREENSHOTS_TODO.md) · [העברה לזוג המקבל](#receiving-team).

<a name="integration-defense"></a>

### שאלות להגנה על האינטגרציה

#### הינדוס לאחור ותרשימים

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

#### אינטגרציה

**ש: האם החיבור בין שני האגפים הוא רק דרך הרופא והמטופל?**
ת: לא. יש קשר ישיר חדש, Monitors, בין מרשם להזמנת בדיקה, ושכבת ניטור: ACTIVEINGREDIENT וקשר M:N בשם monitoringrule לסוג הבדיקה. בנתונים אין מטופל משותף לשני המקורות, ולכן Monitors הוא מה שמחבר בפועל נתונים של שני האגפים ([החלטות האינטגרציה (5.1)](#integration-design)).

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

#### מבטים ושאילתות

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

#### גיבוי ושחזור

**ש: מה ההבדל בין שני קובצי הגיבוי?**
ת: `.dump` הוא בפורמט Custom: דחוס, משוחזר ב־pg_restore או ב־pgAdmin, ומאפשר שחזור חלקי ומקבילי. `.sql` הוא טקסט רגיל שאפשר לקרוא, ומשוחזר ב־psql.

**ש: מה עושים `-O` ו־`-x`?**
ת: `-O` משמיט פקודות בעלות, ו־`-x` משמיט הרשאות. כך הגיבוי נטען אצל כל משתמש בלי שגיאות על תפקידים שלא קיימים במחשב אחר.

**ש: איך הוכחתם שהשחזור זהה למקור?**
ת: שתי דרכים. `Verify.sql` בודק 31 תנאים: ספירות, FK, מבטים וכללים עסקיים. טביעת האצבע משווה MD5 של כל התוכן בכל אחת מ־19 הטבלאות. שינוי של ערך אחד היה משנה את הטביעה.

**ש: למה הטביעות זהות גם בין שני מחשבים שונים?**
ת: הבנייה דטרמיניסטית: אין `random()`, הכנסות נעשות ב־`ORDER BY` קבוע, ותאריך הייחוס קבוע. הטביעה עצמה ממיינת לפי PK ומקבעת אזור זמן ופורמט תאריך.

<a name="stage-d"></a>

# שלב ד׳ — תוכניות PL/pgSQL

[עותק דוח שלב ד׳ בתיקיית ההגשה](DBProject_216217489_326335387/שלב%20ד/README.md)

## מה כל תוכנית עושה

- **פונקציה 1** (`fn_monitoring_worklist`) מחזירה למעבדה רשימה של בדיקות שמטופלים צריכים ואף אחד עוד לא הזמין, מהמאחרת ביותר.
- **פונקציה 2** (`fn_stock_forecast`) מקבלת מספר של ארגז תרופות (אצווה) ומחשבת לכמה ימים הוא יספיק וכמה צריך להזמין.
- **פרוצדורה 1** (`pr_generate_monitoring_orders`) עוברת על המרשמים שחסרות להם בדיקות ומזמינה אותן, הדחופות קודם.
- **פרוצדורה 2** (`pr_pharmacy_stock_maintenance`) עוברת על כל מלאי התרופות, מעדכנת את המצב של כל ארגז ופותחת בקשת רכש למה שעומד להיגמר.
- **טריגר 1** (`trg_prescription_status_guard`) בודק כל שינוי סטטוס של מרשם. אם הוא מותר, הוא רושם אותו בהיסטוריה, ואם לא, הוא חוסם אותו.
- **טריגר 2** (`trg_monitoring_result_alert`) פותח התראה כשמגיעה תוצאה חריגה של מטופל שמקבל תרופה, וסוגר אותה כשהתוצאה מתוקנת.
- **תוכנית ראשית 1** (`Main1`) מציגה אילו בדיקות חסרות בקרדיולוגיה, מזמינה אותן, ובסוף מכניסה תוצאה חריגה אחת שמפעילה את טריגר 2.
- **תוכנית ראשית 2** (`Main2`) מציגה את 5 הארגזים שייגמרו ראשונים, בודקת את כל המלאי, ובסוף מפעילה מרשם שחיכה. זה מפעיל את טריגר 1.
- **תוכנית עזר** (`fn_monitoring_due`) קובעת מהי "בדיקה חסרה". פונקציה 1 ופרוצדורה 1 משתמשות בה.

**מה עשינו:** על עותק של הבסיס המשולב (hospital_stage4) כתבנו ב־PL/pgSQL שתי פונקציות, שתי פרוצדורות, שני טריגרים ושתי תוכניות ראשיות. הן מזמינות בדיקות ניטור שחסרות למרשמים פעילים ומנהלות את מלאי בית המרקחת. כל שינויי הטבלאות נמצאים ב־AlterTable.sql, ו־12 בדיקות אוטומטיות מוודאות שהתוכניות עובדות. גיבוי: backup4.

[↑ לתוכן העניינים](#contents)

<a name="programs"></a>

## פונקציות, פרוצדורות, טריגרים ותוכניות PL/pgSQL

התוכניות רצות על hospital_stage4, בסיס שנבנה מגיבוי הבסיס המשולב ועליו שינויי AlterTable.sql. הבדיקות בסביבה זו נערכו ב־19.12.2026 במחשב של מוריה. ב־28.12.2026 נוסף שלב 4 לשתי התוכניות הראשיות, והכול נבנה ונבדק מחדש מ־`backup3`. סדרה ראשונה להצגה כוללת F1, P1, T1 ו־M1, והסדרה השנייה כוללת F2, P2, T2 ו־M2.

<a name="program-overview"></a>

### תוכניות לניטור ולניהול מלאי

הרעיון המרכזי: בשלב ג׳ חיברנו בין בית המרקחת למעבדה דרך כללי ניטור. תרופה כמו מטפורמין מחייבת בדיקת HbA1c תוך 90 יום, אבל המבט `v_medication_monitoring_compliance` הראה ש־4,976 בדיקות נדרשות לא בוצעו בזמן. התוכניות של שלב ד׳ **פועלות** על הפער הזה: מזמינות את הבדיקות החסרות, מתריעות כשתוצאה חריגה, שומרות על מחזור החיים של המרשם, ומנהלות את המלאי של בית המרקחת.

| # | תוכנית | סוג | אגף | מה היא עושה, במשפט אחד | קובץ |
|---|---|---|---|---|---|
| F1 | `fn_monitoring_worklist` | פונקציה | מעבדה | מחזירה REF CURSOR עם רשימת העבודה: בדיקות ניטור שמרשמים פעילים צריכים ואף אחד עוד לא הזמין, מהמאחרת ביותר | [Function1_MonitoringWorklist.sql](DBProject_216217489_326335387/שלב%20ד/Function1_MonitoringWorklist.sql) |
| F2 | `fn_stock_forecast` | פונקציה | בית מרקחת | חזאי מלאי לאצווה: צריכה יומית (ממוצע משוקלל של 12 שבועות), ימי כיסוי, מלאי צפוי, פחת צפוי, סטטוס וכמות להזמנה | [Function2_StockForecast.sql](DBProject_216217489_326335387/שלב%20ד/Function2_StockForecast.sql) |
| P1 | `pr_generate_monitoring_orders` | פרוצדורה | שני האגפים | פותחת הזמנות בדיקה למרשמים שצריכים ניטור, עם עדיפות לפי האיחור, ומבטלת בדיקות אוטומטיות שנתקעו | [Procedure1_GenerateMonitoringOrders.sql](DBProject_216217489_326335387/שלב%20ד/Procedure1_GenerateMonitoringOrders.sql) |
| P2 | `pr_pharmacy_stock_maintenance` | פרוצדורה | בית מרקחת | בדיקת המלאי הלילית: מעדכנת סטטוס לכל אצווה, מוחקת מלאי שפג תוקפו ופותחת בקשות רכש | [Procedure2_PharmacyStockMaintenance.sql](DBProject_216217489_326335387/שלב%20ד/Procedure2_PharmacyStockMaintenance.sql) |
| T1 | `trg_prescription_status_guard` | טריגר **BEFORE UPDATE** | בית מרקחת | שומר על מחזור החיים של מרשם, רושם היסטוריה, ומבטל בדיקות ניטור של מרשם שבוטל | [Trigger1_PrescriptionStatusGuard.sql](DBProject_216217489_326335387/שלב%20ד/Trigger1_PrescriptionStatusGuard.sql) |
| T2 | `trg_monitoring_result_alert` | טריגר AFTER INSERT OR UPDATE | שני האגפים | תוצאת ניטור חריגה פותחת התראה שמצביעה על המרשם ומסמנת אותו לבדיקת רוקח. תיקון התוצאה סוגר את ההתראה | [Trigger2_MonitoringResultAlert.sql](DBProject_216217489_326335387/שלב%20ד/Trigger2_MonitoringResultAlert.sql) |
| M1 | ריצת הניטור | תוכנית ראשית | מעבדה | קוראת ל־F1 ול־P1: מציגה את רשימת העבודה של קרדיולוגיה, מזמינה את הבדיקות ומראה שהרשימה התרוקנה. בסוף מכניסה תוצאה חריגה, וזה מפעיל את T2 | [Main1_LabMonitoringRun.sql](DBProject_216217489_326335387/שלב%20ד/Main1_LabMonitoringRun.sql) |
| M2 | ריצת המלאי | תוכנית ראשית | בית מרקחת | קוראת ל־F2 ול־P2: מציגה את 5 האצוות הדחוקות, מריצה את בדיקת המלאי ומסכמת לפי סטטוס. בסוף הופכת מרשם ממתין לפעיל, וזה מפעיל את T1 | [Main2_PharmacyStockRun.sql](DBProject_216217489_326335387/שלב%20ד/Main2_PharmacyStockRun.sql) |
| H | `fn_monitoring_due` | פונקציית עזר (SQL) | שני האגפים | הכלל "איזו בדיקה נדרשת ועוד לא בוצעה", כתוב פעם אחת. F1 ו־P1 קוראות ממנה | [Helper_MonitoringDue.sql](DBProject_216217489_326335387/שלב%20ד/Helper_MonitoringDue.sql) |

**התוצאות בריצה:** Main 1 פתח 95 הזמנות עם 210 בדיקות (75 STAT, 18 Urgent, 2 Routine), ורשימת העבודה של קרדיולוגיה ירדה מ־210 ל־0. Main 2 בדק 500 אצוות, סימן 51 ופתח 22 בקשות רכש. בשלב 4 Main 1 הפעיל את Trigger 2, שפתח התראה 3883, ו־Main 2 הפעיל את Trigger 1, שרשם בהיסטוריה את המעבר של מרשם 50665 מ־Pending ל־Active.

[פונקציית רשימת עבודת ניטור](#monitoring-worklist) · [פונקציית תחזית מלאי](#stock-forecast) · [פרוצדורת יצירת הזמנות ניטור](#monitoring-orders) · [פרוצדורת תחזוקת מלאי](#stock-maintenance) · [טריגר לשמירה על מעברי סטטוס של מרשמים](#status-trigger) · [טריגר ליצירת התראה מתוצאת ניטור](#result-trigger) · [תוכנית ראשית לניטור המעבדה](#monitoring-run) · [תוכנית ראשית למלאי בית המרקחת](#stock-run)

<a name="program-files"></a>

### קובצי PL/pgSQL

| קובץ או תיקייה | מה יש בו | דרישה של המרצה |
|---|---|---|
| [AlterTable.sql](DBProject_216217489_326335387/שלב%20ד/AlterTable.sql) | כל השינויים בטבלאות: 4 טבלאות קיימות קיבלו עמודות ואילוצים, 4 טבלאות חדשות ו־4 אינדקסים (אחד מהם ייחודי חלקי) | "את כל השינויים לאסוף לקובץ אחד שנקרא AlterTable.sql" |
| [Function1_MonitoringWorklist.sql](DBProject_216217489_326335387/שלב%20ד/Function1_MonitoringWorklist.sql), [Function2_StockForecast.sql](DBProject_216217489_326335387/שלב%20ד/Function2_StockForecast.sql) | שתי הפונקציות | "2 פונקציות", "קובץ נפרד לכל תוכנית" |
| [Procedure1_GenerateMonitoringOrders.sql](DBProject_216217489_326335387/שלב%20ד/Procedure1_GenerateMonitoringOrders.sql), [Procedure2_PharmacyStockMaintenance.sql](DBProject_216217489_326335387/שלב%20ד/Procedure2_PharmacyStockMaintenance.sql) | שתי הפרוצדורות | "2 פרוצדורות" |
| [Trigger1_PrescriptionStatusGuard.sql](DBProject_216217489_326335387/שלב%20ד/Trigger1_PrescriptionStatusGuard.sql), [Trigger2_MonitoringResultAlert.sql](DBProject_216217489_326335387/שלב%20ד/Trigger2_MonitoringResultAlert.sql) | שני הטריגרים ופונקציות הטריגר שלהם | "2 טריגרים, אחד לפחות בזמן UPDATE" |
| [Main1_LabMonitoringRun.sql](DBProject_216217489_326335387/שלב%20ד/Main1_LabMonitoringRun.sql), [Main2_PharmacyStockRun.sql](DBProject_216217489_326335387/שלב%20ד/Main2_PharmacyStockRun.sql) | שתי התוכניות הראשיות | "2 תוכניות ראשיות, כל אחת מזמנת פונקציה אחת ופרוצדורה אחת", ומשהו בתוכנית מפעיל את הטריגר |
| [Helper_MonitoringDue.sql](DBProject_216217489_326335387/שלב%20ד/Helper_MonitoringDue.sql) | פונקציית עזר | "ניתן להוסיף תוכניות פשוטות נוספות" |
| `Proof_*.sql` | קבצי ההוכחה: טריגרים, חריגות, ענף התפוגה | "הוכחה שהתוכנית אכן עבדה" |
| [TestPrograms.sql](DBProject_216217489_326335387/שלב%20ד/TestPrograms.sql) | 12 בדיקות אוטומטיות | אימות |
| [backup4.dump](DBProject_216217489_326335387/שלב%20ד/backup4.dump), [backup4.sql](DBProject_216217489_326335387/שלב%20ד/backup4.sql) | הגיבוי של `hospital_stage4` אחרי כל התוכניות, בפורמט Custom ובפורמט SQL | "קובץ גיבוי מעודכן בשם backup4" |
| [screenshots/](DBProject_216217489_326335387/שלב%20ד/screenshots/) | 18 צילומי pgAdmin של ההרצות | "צילום מסך של הפעלתה + הדפסה" |
| [audit/](DBProject_216217489_326335387/שלב%20ד/audit/) | הפלט המלא של כל הרצה, טביעות SHA-256 של הגיבוי | תיעוד |
| [stage-d.ps1](DBProject_216217489_326335387/שלב%20ד/stage-d.ps1), [docker/](DBProject_216217489_326335387/שלב%20ד/docker/), [scripts/build_stage_d.sh](DBProject_216217489_326335387/שלב%20ד/scripts/build_stage_d.sh) | בנייה בפקודה אחת, גיבוי ושחזור | הרצה |

<a name="program-flow"></a>

### תהליך הריצה והקשרים בין התוכניות

![תהליך הריצה והקשרים בין התוכניות](DBProject_216217489_326335387/שלב%20ד/diagrams/program-flow.png)

[קוד המקור של התרשים ב־Mermaid](DBProject_216217489_326335387/שלב%20ד/diagrams/program-flow.mmd)

החצים שחוצים בין האגפים הם בדיוק החיבורים שבנינו בשלב ג׳: `testorder.prescriptioncode` (הקשר Monitors) ו־`labalert.prescriptioncode` (חדש בשלב ד׳).

<a name="program-schema"></a>

### שינויי הסכמה לתוכניות

**תיאור מילולי.** כדי שהתוכניות יהיו מעניינות הוספנו לבסיס מקום לשמור את מה שהן מחשבות. כל שינוי הוא פקודת `ALTER TABLE`, וכל הטבלאות החדשות נוצרות באותו קובץ. הקובץ רץ פעם אחת, בתוך טרנזקציה.

| טבלה | השינוי | מי משתמש בו |
|---|---|---|
| `medwarehouse` | `batchstatus` (Available / Reorder / Critical / ExpiringSoon / Expired) עם CHECK, ו־`lastcheckedon` | P2 |
| `prescription` | `statuschangedat`, ו־`reviewrequired` (דגל לרוקח) | T1, T2 |
| `testorder` | `ordersource` (Manual / AutoMonitoring) עם CHECK | P1 |
| `labalert` | `prescriptioncode` עם מפתח זר ל־`prescription` — התראה חוצת אגפים | T2 |
| `prescription_status_history` | טבלה חדשה: כל שינוי סטטוס של מרשם, עם CHECK שהסטטוס באמת השתנה | T1 |
| `reorder_request` | טבלה חדשה: בקשות רכש. אינדקס ייחודי חלקי מאפשר בקשה פתוחה אחת לכל אצווה | P2 |
| `stock_movement` | טבלה חדשה: מחיקת מלאי שפג תוקפו | P2 |
| `program_run_log` | טבלה חדשה: שורה לכל הרצה של פרוצדורה | P1, P2 |

```sql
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
```

<a name="monitoring-due"></a>

### חישוב מועדי ניטור ב־fn_monitoring_due

**תיאור מילולי.** פונקציית SQL שמחזירה טבלה: כל בדיקת ניטור שמרשם **פעיל** צריך עד תאריך מסוים ועדיין אין לה תוצאה בחלון הזמן. העמודה `order_state` אומרת אם כבר יש בדיקה מתוזמנת. הכלל כתוב פעם אחת, ושתי התוכניות של המעבדה (F1 ו־P1) קוראות ממנו, כך שהן לא יכולות "לא להסכים" על מה נדרש.

```sql
-- Helper program (not one of the eight required programs).
-- fn_monitoring_due returns every monitoring test that an active prescription
-- needs by a given date and that has no result yet. Function 1 and Procedure 1
-- both read from it, so the rule "what is due" is written once.
--
-- A test is due when:
--   the prescription is Active and was issued on or before p_as_of,
--   its active ingredient has a monitoring rule (activeingredient -> monitoringrule -> testtype),
--   the due date (dateissued + maxdaysafterprescription) is no later than p_as_of + p_horizon_days,
--   and no result of that test type, linked to the prescription, arrived inside the window.
-- order_state tells whether a Scheduled or InProgress test of that type is already linked to the prescription.
CREATE OR REPLACE FUNCTION fn_monitoring_due(p_as_of date, p_horizon_days integer DEFAULT 7)
RETURNS TABLE (
    prescriptioncode integer,
    patientid        integer,
    doctorid         integer,
    patient_name     text,
    wardtype         varchar,
    ingredientname   varchar,
    testtypeid       integer,
    testcode         varchar,
    dateissued       date,
    due_date         date,
    days_overdue     integer,
    order_state      text
)
LANGUAGE sql
STABLE
AS $$
SELECT pr.prescriptioncode,
       pr.patientid,
       pr.doctorid,
       concat_ws(' ', p.firstname, p.lastname),
       w.wardtype,
       a.ingredientname,
       r.testtypeid,
       t.testcode,
       pr.dateissued,
       pr.dateissued + r.maxdaysafterprescription,
       p_as_of - (pr.dateissued + r.maxdaysafterprescription),
       CASE WHEN EXISTS (
                SELECT 1
                FROM testorder o
                JOIN labtest l ON l.orderid = o.orderid
                WHERE o.prescriptioncode = pr.prescriptioncode
                  AND l.testtypeid = r.testtypeid
                  AND l.status IN ('Scheduled', 'InProgress'))
            THEN 'Ordered' ELSE 'NotOrdered' END
FROM prescription pr
JOIN patient p ON p.patientid = pr.patientid
LEFT JOIN ward w ON w.wardid = p.wardid
JOIN medication m ON m.medicationcode = pr.medicationcode
JOIN activeingredient a ON a.ingredientid = m.ingredientid
JOIN monitoringrule r ON r.ingredientid = a.ingredientid
JOIN testtype t ON t.testtypeid = r.testtypeid
WHERE pr.status = 'Active'
  AND pr.dateissued <= p_as_of
  AND pr.dateissued + r.maxdaysafterprescription <= p_as_of + p_horizon_days
  AND NOT EXISTS (
        SELECT 1
        FROM testorder o
        JOIN labtest l ON l.orderid = o.orderid
        JOIN testresult res ON res.labtestid = l.labtestid
        WHERE o.prescriptioncode = pr.prescriptioncode
          AND o.patientid = pr.patientid
          AND l.testtypeid = r.testtypeid
          AND res.resultedat >= pr.dateissued
          AND res.resultedat < pr.dateissued + r.maxdaysafterprescription + 1
          AND res.resultedat < p_as_of + 1)
$$;

COMMENT ON FUNCTION fn_monitoring_due(date, integer) IS
    'Stage D helper: monitoring tests due by p_as_of + p_horizon_days with no result yet.';
```

<a name="monitoring-worklist"></a>

### פונקציית רשימת עבודת ניטור

**תיאור מילולי.** הפונקציה מקבלת תאריך ייחוס, מחלקה (לא חובה) ואופק בימים, ומחזירה **REF CURSOR** עם רשימת העבודה של המעבדה: כל בדיקה שמרשם פעיל צריך ואף אחד עוד לא הזמין, עם עדיפות מוצעת. לפני שהיא פותחת את הסמן היא בודקת את הפרמטרים ומדפיסה סיכום לפי מצב.

**איך היא עובדת:**

1. **בדיקת פרמטרים.** תאריך חסר או אופק מחוץ ל־0..90 זורקים חריגה. מחלקה שלא קיימת זורקת `invalid_parameter_value` עם HINT שמפרט את כל המחלקות הקיימות (הרשימה נשלפת ב־`SELECT … INTO`).
2. **סיכום.** לולאת `FOR … IN query` (סמן מרומז) עוברת על הספירות לפי "מאחרת" / "בתוך האופק" ולפי "הוזמנה" / "לא הוזמנה", ו־`CASE` צובר את הסכומים.
3. **SQL דינמי.** השאילתה נבנית כמחרוזת. תנאי המחלקה מתווסף רק אם נשלחה מחלקה.
4. **REF CURSOR.** `OPEN p_cursor FOR EXECUTE v_sql USING …` והפונקציה מחזירה את שם הסמן. מי שקרא לה קורא ממנו ב־`FETCH`.

```sql
-- Function 1: fn_monitoring_worklist
-- Returns a REF CURSOR with the lab's monitoring worklist: tests that active
-- prescriptions need and that nobody ordered yet, most overdue first.
--
-- Programming elements: REF CURSOR, dynamic SQL (OPEN ... FOR EXECUTE ... USING),
-- implicit cursors (SELECT INTO, FOR ... IN query LOOP), RECORD variables,
-- IF/ELSIF/CASE branches, RAISE EXCEPTION with ERRCODE and HINT.
--
-- Use from SQL (pgAdmin):
--   BEGIN;
--   SELECT fn_monitoring_worklist(DATE '2026-12-01', 'Cardiology');
--   FETCH 20 FROM monitoring_worklist;
--   COMMIT;
CREATE OR REPLACE FUNCTION fn_monitoring_worklist(
    p_as_of        date      DEFAULT DATE '2026-12-01',
    p_ward_type    varchar   DEFAULT NULL,
    p_horizon_days integer   DEFAULT 7,
    p_cursor       refcursor DEFAULT 'monitoring_worklist'
)
RETURNS refcursor
LANGUAGE plpgsql
AS $$
DECLARE
    v_ward_exists boolean;
    v_valid_wards text;
    v_bucket      record;
    v_to_order    integer := 0;
    v_ordered     integer := 0;
    v_sql         text;
BEGIN
    -- 1. Validate the parameters.
    IF p_as_of IS NULL THEN
        RAISE EXCEPTION 'p_as_of must not be NULL'
            USING ERRCODE = 'null_value_not_allowed';
    ELSIF p_horizon_days IS NULL OR p_horizon_days NOT BETWEEN 0 AND 90 THEN
        RAISE EXCEPTION 'p_horizon_days must be between 0 and 90, got %', p_horizon_days
            USING ERRCODE = 'invalid_parameter_value';
    END IF;

    IF p_ward_type IS NOT NULL THEN
        SELECT EXISTS (SELECT 1 FROM ward WHERE wardtype = p_ward_type)
        INTO v_ward_exists;                                   -- implicit cursor
        IF NOT v_ward_exists THEN
            SELECT string_agg(DISTINCT wardtype, ', ' ORDER BY wardtype)
            INTO v_valid_wards
            FROM ward;
            RAISE EXCEPTION 'Unknown ward type "%"', p_ward_type
                USING ERRCODE = 'invalid_parameter_value',
                      HINT = 'Valid ward types: ' || v_valid_wards;
        END IF;
    END IF;

    -- 2. Summary for the person running it (implicit cursor in a FOR loop).
    FOR v_bucket IN
        SELECT CASE WHEN d.days_overdue > 0 THEN 'Overdue' ELSE 'Due within horizon' END AS bucket,
               d.order_state,
               count(*) AS tests
        FROM fn_monitoring_due(p_as_of, p_horizon_days) d
        WHERE p_ward_type IS NULL OR d.wardtype = p_ward_type
        GROUP BY 1, 2
        ORDER BY 1, 2
    LOOP
        RAISE NOTICE '  % / %: % test(s)', v_bucket.bucket, v_bucket.order_state, v_bucket.tests;
        CASE v_bucket.order_state
            WHEN 'NotOrdered' THEN v_to_order := v_to_order + v_bucket.tests;
            ELSE v_ordered := v_ordered + v_bucket.tests;
        END CASE;
    END LOOP;

    RAISE NOTICE 'Monitoring worklist as of % (%): % test(s) to order, % already ordered',
        p_as_of, coalesce(p_ward_type, 'all wards'), v_to_order, v_ordered;

    -- 3. Build the query. The ward filter is added only when a ward was given.
    v_sql := $q$
        SELECT d.prescriptioncode,
               d.patientid,
               d.patient_name,
               coalesce(d.wardtype, '-') AS wardtype,
               d.ingredientname,
               d.testcode,
               d.dateissued,
               d.due_date,
               d.days_overdue,
               CASE WHEN d.days_overdue > 60 THEN 'STAT'
                    WHEN d.days_overdue > 0  THEN 'Urgent'
                    ELSE 'Routine' END AS suggested_priority
        FROM fn_monitoring_due($1, $2) d
        WHERE d.order_state = 'NotOrdered'
    $q$;
    IF p_ward_type IS NOT NULL THEN
        v_sql := v_sql || ' AND d.wardtype = $3';
    END IF;
    v_sql := v_sql || ' ORDER BY d.days_overdue DESC, d.prescriptioncode, d.testcode';

    -- 4. Open the REF CURSOR and hand it to the caller.
    OPEN p_cursor FOR EXECUTE v_sql USING p_as_of, p_horizon_days, p_ward_type;
    RETURN p_cursor;
END;
$$;

COMMENT ON FUNCTION fn_monitoring_worklist(date, varchar, integer, refcursor) IS
    'Stage D Function 1: REF CURSOR with monitoring tests to order, most overdue first.';
```

**הוכחה.** קריאה לפונקציה בתוך טרנזקציה וקריאת 15 שורות מהסמן שהיא החזירה, למחלקה גריאטרית:

![Function 1 ב־pgAdmin](DBProject_216217489_326335387/שלב%20ד/screenshots/06-function1-refcursor.jpg)

ההדפסה של הפונקציה מופיעה גם בתחילת ההרצה של Main 1 ([תוכנית ראשית לניטור המעבדה](#monitoring-run)), ו[בדיקת החריגות](#exceptions) מדגימה פנייה למחלקה שאינה קיימת.

<a name="stock-forecast"></a>

### פונקציית תחזית מלאי

**תיאור מילולי.** הפונקציה מקבלת אצוות מלאי ומחזירה **רשומה** מטיפוס מורכב `stock_forecast`: אילו תרופות באצווה, צריכה יומית ממוצעת, השבוע עם הצריכה הגבוהה, כמה ימים המלאי יחזיק, כמה יישאר בעוד 60 יום, כמה יפוג בלי שימוש, הסטטוס, וכמה להזמין.

**איך היא עובדת:**

1. `SELECT * INTO STRICT` טוען את האצווה לרשומה מסוג `medwarehouse%ROWTYPE`. אם אין אצווה כזו, `STRICT` זורק `no_data_found`, והבלוק הפנימי תופס אותה וזורק הודעה ברורה עם HINT.
2. **סמן מפורש עם פרמטרים** `c_weeks(c_inventoryid, c_from, c_to)` מחזיר את הכמות שנופקה בכל אחד מ־12 השבועות האחרונים. הניפוק מגיע לאצווה דרך `prescription → medication → medwarehouse`.
3. לולאת `OPEN / FETCH / EXIT WHEN NOT FOUND / CLOSE` מחשבת **ממוצע משוקלל**: לשבוע הראשון משקל 1 ולאחרון משקל 12, כי צריכה של השבוע שעבר מנבאת יותר טוב מצריכה של לפני שלושה חודשים. באותה לולאה נמצא גם שבוע השיא.
4. ימי כיסוי = מלאי ÷ צריכה יומית. כשאין צריכה בכלל החלוקה זורקת `division_by_zero`, ובלוק `EXCEPTION` מחזיר NULL, כלומר "לא ייגמר".
5. שרשרת `IF / ELSIF` קובעת סטטוס מהדחוף לפחות דחוף: Expired, Critical (מתחת למינימום או פחות מ־14 ימי כיסוי), Reorder (בעוד 60 יום יהיה מתחת למינימום), ExpiringSoon (יישאר מלאי שיפוג), Available.
6. כמות להזמנה: צריכה ל־60 יום + מלאי מינימום − מה שיש, מעוגל כלפי מעלה לעשרות.

```sql
-- Function 2: fn_stock_forecast
-- Forecasts one stock batch of the pharmacy: how much is used per day (weighted
-- moving average of the last 12 weeks, recent weeks weigh more), how many days
-- the stock will last, what will be left at the end of the horizon, how much will
-- expire unused, the status of the batch and how much to order.
--
-- Programming elements: explicit cursor with parameters (OPEN / FETCH / CLOSE),
-- %ROWTYPE record, composite return type, SELECT INTO STRICT, loops, IF/ELSIF
-- branches, nested BEGIN ... EXCEPTION blocks (no_data_found, division_by_zero).
--
-- Use from SQL (pgAdmin):
--   SELECT * FROM fn_stock_forecast(17);
--   SELECT f.* FROM medwarehouse w CROSS JOIN LATERAL fn_stock_forecast(w.inventoryid) f
--   ORDER BY f.days_of_cover NULLS LAST LIMIT 10;

DROP TYPE IF EXISTS stock_forecast CASCADE;
CREATE TYPE stock_forecast AS (
    inventoryid         integer,
    medications         text,
    quantityinstock     integer,
    minimumthreshold    integer,
    expirationdate      date,
    weeks_analysed      integer,
    avg_daily_use       numeric(10,2),
    peak_week_use       integer,
    days_of_cover       numeric(10,1),
    projected_stock     integer,
    expected_waste      integer,
    status              varchar(20),
    suggested_order_qty integer
);

CREATE OR REPLACE FUNCTION fn_stock_forecast(
    p_inventoryid  integer,
    p_as_of        date    DEFAULT DATE '2026-12-01',
    p_horizon_days integer DEFAULT 60
)
RETURNS stock_forecast
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    -- Explicit cursor: dispensed quantity per week for one batch.
    -- Dispensing reaches a batch through prescription -> medication -> medwarehouse.
    c_weeks CURSOR (c_inventoryid integer, c_from date, c_to date) FOR
        SELECT wk.week_start::date AS week_start,
               coalesce(sum(ds.quantitydispensed), 0)::integer AS used
        FROM generate_series(c_from::timestamp, (c_to - 7)::timestamp, interval '7 days') AS wk(week_start)
        LEFT JOIN (prescription pr
                   JOIN medication m  ON m.medicationcode = pr.medicationcode
                   JOIN dispensing ds ON ds.dispenseid = pr.dispenseid)
               ON m.inventoryid = c_inventoryid
              AND ds.dispensestatus IN ('Completed', 'Partially Dispensed')
              AND ds.dispensedate >= wk.week_start
              AND ds.dispensedate <  wk.week_start + interval '7 days'
        GROUP BY wk.week_start
        ORDER BY wk.week_start;

    c_lookback_weeks CONSTANT integer := 12;
    c_critical_days  CONSTANT integer := 14;

    v_batch    medwarehouse%ROWTYPE;
    v_week     record;
    v_result   stock_forecast;
    v_weight   integer := 0;
    v_weighted numeric := 0;
    v_weights  numeric := 0;
    v_days_to_expiry integer;
    v_need     numeric;
BEGIN
    IF p_as_of IS NULL OR p_horizon_days IS NULL OR p_horizon_days <= 0 THEN
        RAISE EXCEPTION 'p_as_of is required and p_horizon_days must be positive (got %, %)', p_as_of, p_horizon_days
            USING ERRCODE = 'invalid_parameter_value';
    END IF;

    -- The batch must exist: STRICT turns "no row" into no_data_found.
    BEGIN
        SELECT * INTO STRICT v_batch
        FROM medwarehouse
        WHERE inventoryid = p_inventoryid;
    EXCEPTION
        WHEN no_data_found THEN
            RAISE EXCEPTION 'Stock batch % does not exist', p_inventoryid
                USING ERRCODE = 'no_data_found',
                      HINT = 'Pick an inventoryid from medwarehouse.';
    END;

    v_result.inventoryid      := v_batch.inventoryid;
    v_result.quantityinstock  := v_batch.quantityinstock;
    v_result.minimumthreshold := v_batch.minimumthreshold;
    v_result.expirationdate   := v_batch.expirationdate;
    v_result.weeks_analysed   := 0;
    v_result.peak_week_use    := 0;

    SELECT coalesce(string_agg(medname || ' ' || dosage, ', ' ORDER BY medname), '(no medication linked)')
    INTO v_result.medications
    FROM medication
    WHERE inventoryid = p_inventoryid;

    -- Weighted moving average: week 1 has weight 1, the latest week has weight 12.
    OPEN c_weeks(p_inventoryid, p_as_of - 7 * c_lookback_weeks, p_as_of);
    LOOP
        FETCH c_weeks INTO v_week;
        EXIT WHEN NOT FOUND;
        v_weight   := v_weight + 1;
        v_weighted := v_weighted + v_week.used * v_weight;
        v_weights  := v_weights + v_weight;
        v_result.weeks_analysed := v_result.weeks_analysed + 1;
        IF v_week.used > v_result.peak_week_use THEN
            v_result.peak_week_use := v_week.used;
        END IF;
    END LOOP;
    CLOSE c_weeks;

    v_result.avg_daily_use := round(v_weighted / v_weights / 7, 2);

    -- Days of cover. With no use at all the division fails and the stock never runs out.
    BEGIN
        v_result.days_of_cover := round(v_batch.quantityinstock / v_result.avg_daily_use, 1);
    EXCEPTION
        WHEN division_by_zero THEN
            v_result.days_of_cover := NULL;
    END;

    v_result.projected_stock :=
        greatest(v_batch.quantityinstock - ceil(v_result.avg_daily_use * p_horizon_days), 0)::integer;

    -- Stock that will still be on the shelf when the batch expires inside the horizon.
    v_days_to_expiry := v_batch.expirationdate - p_as_of;
    IF v_days_to_expiry <= p_horizon_days THEN
        v_result.expected_waste :=
            greatest(v_batch.quantityinstock - ceil(v_result.avg_daily_use * greatest(v_days_to_expiry, 0)), 0)::integer;
    ELSE
        v_result.expected_waste := 0;
    END IF;

    -- Status, from the most urgent to the least.
    IF v_days_to_expiry <= 0 THEN
        v_result.status := 'Expired';
    ELSIF v_batch.quantityinstock < v_batch.minimumthreshold
          OR v_result.days_of_cover < c_critical_days THEN
        v_result.status := 'Critical';
    ELSIF v_result.projected_stock < v_batch.minimumthreshold THEN
        v_result.status := 'Reorder';
    ELSIF v_result.expected_waste > 0 THEN
        v_result.status := 'ExpiringSoon';
    ELSE
        v_result.status := 'Available';
    END IF;

    -- Order quantity: enough for the horizon plus the safety threshold, rounded up to tens.
    IF v_result.status IN ('Critical', 'Reorder', 'Expired') THEN
        v_need := v_result.avg_daily_use * p_horizon_days + v_batch.minimumthreshold
                  - CASE WHEN v_result.status = 'Expired' THEN 0 ELSE v_batch.quantityinstock END;
        v_result.suggested_order_qty := greatest(ceil(v_need / 10.0) * 10, 10)::integer;
    ELSE
        v_result.suggested_order_qty := 0;
    END IF;

    RETURN v_result;
END;
$$;

COMMENT ON FUNCTION fn_stock_forecast(integer, date, integer) IS
    'Stage D Function 2: weighted consumption forecast, days of cover, waste and status of one stock batch.';
```

**הוכחה.** הפונקציה רצה על כל 500 האצוות (`CROSS JOIN LATERAL`), ו־12 האצוות שיחזיקו הכי פחות זמן:

![Function 2 ב־pgAdmin](DBProject_216217489_326335387/שלב%20ד/screenshots/07-function2-forecast.jpg)

לדוגמה, באצווה 86 יש 21 יחידות, הצריכה היא 1.19 ליום, ולכן המלאי יחזיק 17.6 ימים. בעוד 60 יום לא יישאר כלום, ולכן הסטטוס Reorder וההמלצה היא להזמין 70.

<a name="monitoring-orders"></a>

### פרוצדורת יצירת הזמנות ניטור

**תיאור מילולי.** הפרוצדורה סוגרת את הפער שהמבט של שלב ג׳ מצא. לכל מרשם פעיל שצריך בדיקות שלא הוזמנו, היא פותחת הזמנת בדיקה (`testorder`) שמקושרת למרשם, ומתזמנת בדיקת מעבדה (`labtest`) לכל סוג בדיקה חסר. העדיפות נקבעת לפי האיחור: מעל 60 יום STAT, איחור כלשהו Urgent, אחרת Routine. לפני כן היא מבטלת בדיקות אוטומטיות שחיכו יותר מ־30 יום ולא התחילו. כל הרצה נרשמת ב־`program_run_log`.

**איך היא עובדת:**

1. בדיקת פרמטרים: `p_max_orders` חייב להיות חיובי, אחרת חריגה עם HINT שמראה קריאה נכונה.
2. `INSERT … RETURNING runid INTO` פותח שורת יומן.
3. `UPDATE … FROM` מבטל בדיקות אוטומטיות שנתקעו, ו־`GET DIAGNOSTICS v_stale = ROW_COUNT` סופר אותן.
4. **סמן מפורש עם פרמטרים** `c_due(c_as_of, c_ward)` מחזיר שורה אחת לכל מרשם, עם **מערך** של סוגי הבדיקות החסרים (`array_agg`).
5. לכל מרשם יש **בלוק `BEGIN … EXCEPTION` משלו**: `INSERT` להזמנה עם `RETURNING orderid`, ואז לולאת **`FOREACH`** על המערך עם `INSERT` לכל בדיקה. אם מרשם אחד נכשל (מפתח זר, CHECK, NOT NULL), רק הוא מתבטל, נרשם כ"דולג", והריצה ממשיכה.
6. הספירה לפי עדיפות נשמרת ב־JSONB, ובסוף מתעדכנת שורת היומן ונשלחת הודעת סיכום. הערכים חוזרים לקורא דרך פרמטרי `INOUT`.

```sql
-- Procedure 1: pr_generate_monitoring_orders
-- Closes the loop between the two wings: for every active prescription whose drug
-- needs a blood test that nobody ordered yet, it opens a lab test order linked to
-- the prescription and schedules one lab test per missing test type.
--   * Priority follows how late the test is: more than 60 days -> STAT, late -> Urgent, due soon -> Routine.
--   * Before that, it cancels automatic tests that waited more than 30 days and never started.
--   * Every run is written to program_run_log.
--
-- Programming elements: explicit cursor with parameters (OPEN / FETCH / CLOSE),
-- RECORD, FOREACH over an array, DML (INSERT, UPDATE, RETURNING, GET DIAGNOSTICS),
-- a BEGIN ... EXCEPTION block per prescription (one bad row does not stop the run),
-- INOUT parameters, branches.
--
-- Use from SQL (pgAdmin):
--   CALL pr_generate_monitoring_orders(DATE '2026-12-01', 20, 'Cardiology', NULL, NULL, NULL);
CREATE OR REPLACE PROCEDURE pr_generate_monitoring_orders(
    p_as_of          date    DEFAULT DATE '2026-12-01',
    p_max_orders     integer DEFAULT 150,
    p_ward_type      varchar DEFAULT NULL,
    INOUT p_orders_created integer DEFAULT 0,
    INOUT p_tests_created  integer DEFAULT 0,
    INOUT p_skipped        integer DEFAULT 0
)
LANGUAGE plpgsql
AS $$
DECLARE
    -- Explicit cursor: one row per prescription, with the missing test types as an array.
    c_due CURSOR (c_as_of date, c_ward varchar) FOR
        SELECT d.prescriptioncode,
               d.patientid,
               d.doctorid,
               max(d.days_overdue)                              AS worst_overdue,
               array_agg(d.testtypeid ORDER BY d.testcode)      AS testtypes,
               string_agg(d.testcode, ', ' ORDER BY d.testcode) AS testcodes,
               min(d.ingredientname)                            AS ingredientname
        FROM fn_monitoring_due(c_as_of, 7) d
        WHERE d.order_state = 'NotOrdered'
          AND (c_ward IS NULL OR d.wardtype = c_ward)
        GROUP BY d.prescriptioncode, d.patientid, d.doctorid
        ORDER BY worst_overdue DESC, d.prescriptioncode;

    v_rx         record;
    v_testtypeid integer;
    v_orderid    integer;
    v_priority   varchar(20);
    v_runid      integer;
    v_stale      integer;
    v_by_priority jsonb := '{"STAT": 0, "Urgent": 0, "Routine": 0}';
BEGIN
    IF p_as_of IS NULL THEN
        RAISE EXCEPTION 'p_as_of must not be NULL' USING ERRCODE = 'null_value_not_allowed';
    END IF;
    IF p_max_orders IS NULL OR p_max_orders <= 0 THEN
        RAISE EXCEPTION 'p_max_orders must be a positive number, got %', p_max_orders
            USING ERRCODE = 'invalid_parameter_value',
                  HINT = 'Example: CALL pr_generate_monitoring_orders(DATE ''2026-12-01'', 50, NULL, NULL, NULL, NULL);';
    END IF;

    p_orders_created := 0;
    p_tests_created  := 0;
    p_skipped        := 0;

    INSERT INTO program_run_log (programname, asofdate)
    VALUES ('pr_generate_monitoring_orders', p_as_of)
    RETURNING runid INTO v_runid;

    -- Housekeeping: automatic tests that waited more than 30 days and never started are cancelled.
    UPDATE labtest l
    SET status = 'Cancelled'
    FROM testorder o
    WHERE l.orderid = o.orderid
      AND o.ordersource = 'AutoMonitoring'
      AND l.status = 'Scheduled'
      AND l.scheduledat < p_as_of - 30;
    GET DIAGNOSTICS v_stale = ROW_COUNT;
    IF v_stale > 0 THEN
        RAISE NOTICE 'Cancelled % stale automatic test(s)', v_stale;
    END IF;

    OPEN c_due(p_as_of, p_ward_type);
    LOOP
        FETCH c_due INTO v_rx;
        EXIT WHEN NOT FOUND;
        EXIT WHEN p_orders_created >= p_max_orders;

        v_priority := CASE
                          WHEN v_rx.worst_overdue > 60 THEN 'STAT'
                          WHEN v_rx.worst_overdue > 0  THEN 'Urgent'
                          ELSE 'Routine'
                      END;

        BEGIN   -- one subtransaction per prescription
            INSERT INTO testorder (orderedat, priority, notes, patientid, doctorid, prescriptioncode, ordersource)
            VALUES (p_as_of + time '07:00',
                    v_priority,
                    format('Automatic monitoring of %s for prescription %s: %s (worst delay %s days)',
                           v_rx.ingredientname, v_rx.prescriptioncode, v_rx.testcodes, v_rx.worst_overdue),
                    v_rx.patientid,
                    v_rx.doctorid,
                    v_rx.prescriptioncode,
                    'AutoMonitoring')
            RETURNING orderid INTO v_orderid;

            FOREACH v_testtypeid IN ARRAY v_rx.testtypes LOOP
                INSERT INTO labtest (status, performedlocation, scheduledat, orderid, testtypeid)
                VALUES ('Scheduled',
                        'Central Laboratory',
                        (p_as_of + 1) + CASE v_priority WHEN 'STAT' THEN time '07:30'
                                                        WHEN 'Urgent' THEN time '09:00'
                                                        ELSE time '11:00' END,
                        v_orderid,
                        v_testtypeid);
                p_tests_created := p_tests_created + 1;
            END LOOP;

            p_orders_created := p_orders_created + 1;
            v_by_priority := jsonb_set(v_by_priority, ARRAY[v_priority],
                                       to_jsonb((v_by_priority ->> v_priority)::integer + 1));
        EXCEPTION
            WHEN foreign_key_violation OR check_violation OR not_null_violation THEN
                p_skipped := p_skipped + 1;
                RAISE NOTICE 'Skipped prescription %: % (%)', v_rx.prescriptioncode, SQLERRM, SQLSTATE;
        END;
    END LOOP;
    CLOSE c_due;

    UPDATE program_run_log
    SET finishedat   = clock_timestamp(),
        rowsaffected = p_orders_created + p_tests_created + v_stale,
        details      = format('ward=%s orders=%s tests=%s skipped=%s stale_cancelled=%s by_priority=%s',
                              coalesce(p_ward_type, 'all'), p_orders_created, p_tests_created,
                              p_skipped, v_stale, v_by_priority)
    WHERE runid = v_runid;

    RAISE NOTICE 'pr_generate_monitoring_orders: % order(s), % test(s), % skipped, priorities %',
        p_orders_created, p_tests_created, p_skipped, v_by_priority;
END;
$$;

COMMENT ON PROCEDURE pr_generate_monitoring_orders(date, integer, varchar, integer, integer, integer) IS
    'Stage D Procedure 1: opens lab orders for monitoring tests that active prescriptions still need.';
```

**הוכחה.** קריאה עצמאית לפרוצדורה למחלקה גריאטרית, בתוך טרנזקציה שבוטלה אחר כך. פרמטרי ה־INOUT חוזרים כשורה אחת: 25 הזמנות, 49 בדיקות, אף מרשם לא דולג.

![Procedure 1 ב־pgAdmin](DBProject_216217489_326335387/שלב%20ד/screenshots/18-procedure1-call.jpg)

ההרצה המלאה, עם השינוי בבסיס, נמצאת ב־Main 1 ([תוכנית ראשית לניטור המעבדה](#monitoring-run)). יומן ההרצות:

![program_run_log](DBProject_216217489_326335387/שלב%20ד/screenshots/15-program-run-log.jpg)

<a name="stock-maintenance"></a>

### פרוצדורת תחזוקת מלאי

**תיאור מילולי.** בדיקת המלאי הלילית של בית המרקחת. הפרוצדורה עוברת על כל אצווה, קוראת ל־Function 2, ולפי הסטטוס:

- **Expired:** רושמת ב־`stock_movement` מחיקה של כל המלאי שנשאר, ומאפסת את הכמות.
- **Critical / Reorder / Expired:** פותחת בקשת רכש ב־`reorder_request`. אם כבר יש בקשה פתוחה לאותה אצווה, האינדקס הייחודי החלקי זורק `unique_violation`. הפרוצדורה תופסת את החריגה ומעדכנת את הבקשה הקיימת לכמות הגדולה מבין השתיים.
- **כל אצווה:** מקבלת את הסטטוס החדש ואת תאריך הבדיקה.

בסוף היא **מוחקת** (`DELETE`) בקשות פתוחות של אצוות שכבר לא צריכות אותן.

**איך היא עובדת:** סמן מפורש `c_batches … FOR UPDATE` נועל את השורות, וכל עדכון נעשה ב־`UPDATE … WHERE CURRENT OF c_batches`, כלומר על השורה שהסמן עומד עליה. משפט `CASE` בוחר מה לעשות לפי הסטטוס. הרשומות הן `medwarehouse%ROWTYPE` ו־`stock_forecast`.

```sql
-- Procedure 2: pr_pharmacy_stock_maintenance
-- The pharmacy's nightly stock check. For every batch in medwarehouse it calls
-- fn_stock_forecast (Function 2) and then:
--   * Expired       -> writes the remaining stock off (stock_movement) and sets the quantity to 0,
--   * Critical / Reorder / Expired -> opens a purchase request (reorder_request),
--     or raises the quantity of the request that is already open,
--   * every batch   -> gets its new batchstatus and the check date.
-- At the end it deletes open requests that are no longer needed.
--
-- Programming elements: explicit cursor FOR UPDATE with UPDATE ... WHERE CURRENT OF,
-- %ROWTYPE and composite records, CASE statement, a BEGIN ... EXCEPTION block that
-- catches unique_violation, DML (INSERT, UPDATE, DELETE), INOUT parameters, loops.
--
-- Use from SQL (pgAdmin):
--   CALL pr_pharmacy_stock_maintenance(DATE '2026-12-01', 60, NULL, NULL, NULL, NULL);
CREATE OR REPLACE PROCEDURE pr_pharmacy_stock_maintenance(
    p_as_of        date    DEFAULT DATE '2026-12-01',
    p_horizon_days integer DEFAULT 60,
    INOUT p_checked     integer DEFAULT 0,
    INOUT p_flagged     integer DEFAULT 0,
    INOUT p_reorders    integer DEFAULT 0,
    INOUT p_written_off integer DEFAULT 0
)
LANGUAGE plpgsql
AS $$
DECLARE
    c_batches CURSOR FOR
        SELECT * FROM medwarehouse ORDER BY inventoryid FOR UPDATE;

    v_batch     medwarehouse%ROWTYPE;
    v_forecast  stock_forecast;
    v_runid     integer;
    v_updated   integer := 0;
    v_withdrawn integer := 0;
BEGIN
    IF p_as_of IS NULL OR p_horizon_days IS NULL OR p_horizon_days NOT BETWEEN 1 AND 365 THEN
        RAISE EXCEPTION 'p_as_of is required and p_horizon_days must be 1..365 (got %, %)', p_as_of, p_horizon_days
            USING ERRCODE = 'invalid_parameter_value';
    END IF;

    p_checked := 0; p_flagged := 0; p_reorders := 0; p_written_off := 0;

    INSERT INTO program_run_log (programname, asofdate)
    VALUES ('pr_pharmacy_stock_maintenance', p_as_of)
    RETURNING runid INTO v_runid;

    OPEN c_batches;
    LOOP
        FETCH c_batches INTO v_batch;
        EXIT WHEN NOT FOUND;
        p_checked := p_checked + 1;

        v_forecast := fn_stock_forecast(v_batch.inventoryid, p_as_of, p_horizon_days);

        CASE v_forecast.status
            WHEN 'Expired' THEN
                IF v_batch.quantityinstock > 0 THEN
                    INSERT INTO stock_movement (inventoryid, movementtype, quantity, movedon, note)
                    VALUES (v_batch.inventoryid, 'WriteOff', v_batch.quantityinstock, p_as_of,
                            format('Batch %s expired on %s', v_batch.batchnumber, v_batch.expirationdate));
                    p_written_off := p_written_off + v_batch.quantityinstock;
                END IF;
                UPDATE medwarehouse
                SET quantityinstock = 0, batchstatus = 'Expired', lastcheckedon = p_as_of
                WHERE CURRENT OF c_batches;
            WHEN 'Available' THEN
                UPDATE medwarehouse
                SET batchstatus = 'Available', lastcheckedon = p_as_of
                WHERE CURRENT OF c_batches;
            ELSE   -- Critical, Reorder, ExpiringSoon
                UPDATE medwarehouse
                SET batchstatus = v_forecast.status, lastcheckedon = p_as_of
                WHERE CURRENT OF c_batches;
        END CASE;
        v_updated := v_updated + 1;

        IF v_forecast.status <> 'Available' THEN
            p_flagged := p_flagged + 1;
        END IF;

        IF v_forecast.status IN ('Critical', 'Reorder', 'Expired') THEN
            BEGIN
                INSERT INTO reorder_request (inventoryid, requestedqty, reason, createdon, note)
                VALUES (v_batch.inventoryid, v_forecast.suggested_order_qty, v_forecast.status, p_as_of,
                        format('%s: %s in stock, %s per day, %s days of cover',
                               v_forecast.medications, v_batch.quantityinstock,
                               v_forecast.avg_daily_use, coalesce(v_forecast.days_of_cover::text, 'no use')));
                p_reorders := p_reorders + 1;
            EXCEPTION
                WHEN unique_violation THEN
                    -- uq_reorder_request_open allows one open request per batch.
                    UPDATE reorder_request
                    SET requestedqty = greatest(requestedqty, v_forecast.suggested_order_qty),
                        note = note || format(' | rechecked %s', p_as_of)
                    WHERE inventoryid = v_batch.inventoryid AND status = 'Open';
                    RAISE NOTICE 'Batch %: an open request already exists, quantity kept at the larger value',
                        v_batch.inventoryid;
            END;
        END IF;
    END LOOP;
    CLOSE c_batches;

    -- Requests for batches that recovered are withdrawn.
    DELETE FROM reorder_request r
    USING medwarehouse w
    WHERE r.inventoryid = w.inventoryid
      AND r.status = 'Open'
      AND w.batchstatus IN ('Available', 'ExpiringSoon');
    GET DIAGNOSTICS v_withdrawn = ROW_COUNT;

    UPDATE program_run_log
    SET finishedat   = clock_timestamp(),
        rowsaffected = v_updated + p_reorders + v_withdrawn,
        details      = format('horizon=%s checked=%s flagged=%s new_requests=%s withdrawn=%s written_off=%s',
                              p_horizon_days, p_checked, p_flagged, p_reorders, v_withdrawn, p_written_off)
    WHERE runid = v_runid;

    RAISE NOTICE 'pr_pharmacy_stock_maintenance: % batch(es) checked, % flagged, % new request(s), % withdrawn, % unit(s) written off',
        p_checked, p_flagged, p_reorders, v_withdrawn, p_written_off;
END;
$$;

COMMENT ON PROCEDURE pr_pharmacy_stock_maintenance(date, integer, integer, integer, integer, integer) IS
    'Stage D Procedure 2: nightly stock check: batch status, write-offs and purchase requests.';
```

**הוכחה.** ב־1.12.2026 עוד אין אצווה שפג תוקפה, ולכן את ענף ה־Expired הרצנו "כאילו" ב־20.1.2027, בתוך טרנזקציה שבוטלה. 20 אצוות פגו, המלאי שלהן נמחק (5,024 יחידות), הכמות התאפסה ונפתחה להן בקשת רכש:

![Procedure 2, ענף Expired](DBProject_216217489_326335387/שלב%20ד/screenshots/16-procedure2-expired-branch.jpg)

הריצה הרגילה, עם השינוי בבסיס, נמצאת ב־Main 2 ([תוכנית ראשית למלאי בית המרקחת](#stock-run)), והטיפול ב־`unique_violation` מופיע ב[בדיקות החריגות](#exceptions).

<a name="status-trigger"></a>

### טריגר לשמירה על מעברי סטטוס של מרשמים

**תיאור מילולי.** טריגר **BEFORE UPDATE OF status** על `prescription`. למרשם יש מחזור חיים קבוע:

```
Pending ──► Active ──► Completed
   │           │
   └──► Cancelled ◄──┘        Completed ו־Cancelled הם סופיים
```

הטריגר:

1. **דוחה** כל שינוי אחר בחריגה עם קוד SQLSTATE משלנו, `HS001`, ו־HINT שאומר מה כן מותר.
2. **מחתים** את `statuschangedat` ו**רושם** שורה ב־`prescription_status_history`.
3. כשמרשם **מבוטל**, הוא **מבטל** את בדיקות הניטור שלו שעוד לא התחילו (UPDATE על `labtest`) ומוריד את דגל הבדיקה לרוקח.

הטריגר רץ רק כשהסטטוס באמת משתנה, בזכות `WHEN (OLD.status IS DISTINCT FROM NEW.status)`. המעברים המותרים נשמרים במערך, ולולאת `FOREACH` בודקת אם הסטטוס החדש נמצא בו.

```sql
-- Trigger 1 (BEFORE UPDATE): trg_prescription_status_guard on prescription
-- A prescription moves through a fixed life cycle:
--     Pending -> Active -> Completed
--     Pending -> Cancelled,  Active -> Cancelled
-- Completed and Cancelled are final. The trigger:
--   1. rejects any other change with an exception (custom SQLSTATE HS001),
--   2. stamps statuschangedat and writes a row to prescription_status_history,
--   3. when a prescription is cancelled, cancels its monitoring lab tests that
--      have not started yet, and clears the pharmacist review flag.
--
-- Programming elements: trigger function, OLD/NEW records, TG_OP, FOREACH over an
-- array, IF/CASE branches, RAISE EXCEPTION with custom ERRCODE and HINT,
-- DML on two other tables, GET DIAGNOSTICS.
CREATE OR REPLACE FUNCTION trg_fn_prescription_status_guard()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_allowed   text[];
    v_next      text;
    v_is_legal  boolean := false;
    v_cancelled integer := 0;
BEGIN
    v_allowed := CASE OLD.status
                     WHEN 'Pending' THEN ARRAY['Active', 'Cancelled']
                     WHEN 'Active'  THEN ARRAY['Completed', 'Cancelled']
                     ELSE ARRAY[]::text[]          -- Completed and Cancelled are final
                 END;

    FOREACH v_next IN ARRAY v_allowed LOOP
        IF v_next = NEW.status THEN
            v_is_legal := true;
            EXIT;
        END IF;
    END LOOP;

    IF NOT v_is_legal THEN
        RAISE EXCEPTION 'Illegal status change for prescription %: % -> %',
                        OLD.prescriptioncode, OLD.status, NEW.status
            USING ERRCODE = 'HS001',
                  HINT = CASE WHEN cardinality(v_allowed) = 0
                              THEN format('%s is a final status and cannot change.', OLD.status)
                              ELSE 'Allowed next status: ' || array_to_string(v_allowed, ' or ')
                         END;
    END IF;

    NEW.statuschangedat := clock_timestamp();

    INSERT INTO prescription_status_history (prescriptioncode, oldstatus, newstatus, note)
    VALUES (OLD.prescriptioncode, OLD.status, NEW.status,
            format('%s by %s', TG_OP, current_user));

    IF NEW.status = 'Cancelled' THEN
        UPDATE labtest l
        SET status = 'Cancelled'
        FROM testorder o
        WHERE l.orderid = o.orderid
          AND o.prescriptioncode = OLD.prescriptioncode
          AND l.status = 'Scheduled';
        GET DIAGNOSTICS v_cancelled = ROW_COUNT;

        NEW.reviewrequired := false;
        IF v_cancelled > 0 THEN
            RAISE NOTICE 'Prescription % cancelled: % scheduled monitoring test(s) cancelled too',
                OLD.prescriptioncode, v_cancelled;
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_prescription_status_guard ON prescription;
CREATE TRIGGER trg_prescription_status_guard
    BEFORE UPDATE OF status ON prescription
    FOR EACH ROW
    WHEN (OLD.status IS DISTINCT FROM NEW.status)
    EXECUTE FUNCTION trg_fn_prescription_status_guard();

COMMENT ON TRIGGER trg_prescription_status_guard ON prescription IS
    'Stage D Trigger 1: enforces the prescription life cycle, keeps history, cancels pending monitoring tests.';
```

**הוכחה.** [Proof_Trigger1_StatusGuard.sql](DBProject_216217489_326335387/שלב%20ד/Proof_Trigger1_StatusGuard.sql) לוקח את המרשם הראשון שקיבל הזמנה אוטומטית (50472, פעיל, עם 3 בדיקות מתוזמנות) ומבטל אותו. אחר כך הוא מנסה להחזיר אותו ל־Active, ולהחזיר מרשם שהושלם ל־Pending:

![Trigger 1 — הודעות](DBProject_216217489_326335387/שלב%20ד/screenshots/08-trigger1-proof-messages.jpg)

הבסיס התעדכן: שורת היסטוריה, זמן השינוי, הסטטוס החדש ו־3 בדיקות שבוטלו:

![Trigger 1 — מה השתנה](DBProject_216217489_326335387/שלב%20ד/screenshots/09-trigger1-history.jpg)

והחריגה עצמה, כשמריצים את ה־UPDATE הלא חוקי לבד:

![Trigger 1 — חריגה](DBProject_216217489_326335387/שלב%20ד/screenshots/10-trigger1-raw-error.jpg)

<a name="result-trigger"></a>

### טריגר ליצירת התראה מתוצאת ניטור

**תיאור מילולי.** טריגר **AFTER INSERT OR UPDATE OF isabnormal** על `testresult`, והוא חוצה אגפים. כשמגיעה תוצאה לבדיקה שמנטרת מרשם:

- **תוצאה חריגה** (INSERT, או UPDATE מתקין לחריג) פותחת `labalert` שמצביע על המרשם. החומרה תלויה בתרופה: תרופה מיוחדת Critical, תרופת קירור High, ואם המטופל עדיין לוקח את התרופה לפחות High. בנוסף המרשם מסומן `reviewrequired` לרוקח.
- **תיקון לתקין** (UPDATE מחריג לתקין) סוגר את ההתראות הפתוחות של התוצאה, ומוריד את הדגל אם לא נשארה התראה פתוחה אחרת למרשם.
- **בדיקה רגילה** שלא מנטרת מרשם: הטריגר מזהה ב־`IF NOT FOUND` ויוצא בלי לעשות כלום.

```sql
-- Trigger 2 (AFTER INSERT OR UPDATE): trg_monitoring_result_alert on testresult
-- A cross-wing trigger. When a lab result arrives for a test that monitors a
-- prescription (testorder.prescriptioncode is set):
--   * abnormal result  -> opens a lab alert that points at the prescription, with a
--     severity that depends on the drug (Special -> Critical, Fridge -> High,
--     still Active -> at least High), and flags the prescription for pharmacist review;
--   * result corrected from abnormal to normal (UPDATE) -> resolves the open alerts
--     and clears the review flag when no other open alert remains.
-- Ordinary lab tests that do not monitor a prescription are left alone.
--
-- Programming elements: trigger function, TG_OP, OLD/NEW, SELECT INTO a RECORD with
-- FOUND, IF/ELSIF/CASE, DML (INSERT, UPDATE) in two wings, RETURNING, GET DIAGNOSTICS.
CREATE OR REPLACE FUNCTION trg_fn_monitoring_result_alert()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_ctx      record;
    v_severity varchar(20);
    v_alertid  integer;
    v_resolved integer := 0;
BEGIN
    SELECT o.prescriptioncode,
           pr.status AS rx_status,
           t.testcode,
           coalesce(NEW.unit, t.defaultunit) AS unit,
           a.ingredientname,
           m.medname,
           CASE WHEN s.medicationcode IS NOT NULL THEN 'Special'
                WHEN f.medicationcode IS NOT NULL THEN 'Fridge'
                ELSE 'Regular' END AS medication_type
    INTO v_ctx
    FROM labtest l
    JOIN testorder o         ON o.orderid = l.orderid
    JOIN testtype t          ON t.testtypeid = l.testtypeid
    JOIN prescription pr     ON pr.prescriptioncode = o.prescriptioncode
    JOIN medication m        ON m.medicationcode = pr.medicationcode
    JOIN activeingredient a  ON a.ingredientid = m.ingredientid
    LEFT JOIN specialmed s   ON s.medicationcode = m.medicationcode
    LEFT JOIN fridgemed f    ON f.medicationcode = m.medicationcode
    WHERE l.labtestid = NEW.labtestid;

    IF NOT FOUND THEN
        RETURN NULL;                         -- not a monitoring test
    END IF;

    IF NEW.isabnormal AND (TG_OP = 'INSERT' OR NOT OLD.isabnormal) THEN
        v_severity := CASE v_ctx.medication_type
                          WHEN 'Special' THEN 'Critical'
                          WHEN 'Fridge'  THEN 'High'
                          ELSE 'Medium'
                      END;
        IF v_ctx.rx_status = 'Active' AND v_severity = 'Medium' THEN
            v_severity := 'High';            -- the patient is still taking the drug
        END IF;

        IF EXISTS (SELECT 1 FROM labalert WHERE resultid = NEW.resultid AND status <> 'Resolved') THEN
            RAISE NOTICE 'Result % already has an open alert', NEW.resultid;
        ELSE
            INSERT INTO labalert (severity, message, status, resultid, prescriptioncode)
            VALUES (v_severity,
                    format('Monitoring of %s (%s), prescription %s: %s = %s %s is abnormal. Review the dose.',
                           v_ctx.ingredientname, v_ctx.medname, v_ctx.prescriptioncode, v_ctx.testcode,
                           coalesce(NEW.numericvalue::text, NEW.textvalue), coalesce(v_ctx.unit, '')),
                    'Open', NEW.resultid, v_ctx.prescriptioncode)
            RETURNING alertid INTO v_alertid;
            RAISE NOTICE 'Alert % (%) opened for prescription %', v_alertid, v_severity, v_ctx.prescriptioncode;
        END IF;

        IF v_ctx.rx_status = 'Active' THEN
            UPDATE prescription
            SET reviewrequired = true
            WHERE prescriptioncode = v_ctx.prescriptioncode
              AND NOT reviewrequired;
        END IF;

    ELSIF TG_OP = 'UPDATE' AND OLD.isabnormal AND NOT NEW.isabnormal THEN
        UPDATE labalert
        SET status = 'Resolved',
            acknowledgedat = greatest(clock_timestamp()::timestamp, createdat)
        WHERE resultid = NEW.resultid
          AND status <> 'Resolved';
        GET DIAGNOSTICS v_resolved = ROW_COUNT;

        UPDATE prescription pr
        SET reviewrequired = false
        WHERE pr.prescriptioncode = v_ctx.prescriptioncode
          AND pr.reviewrequired
          AND NOT EXISTS (SELECT 1 FROM labalert la
                          WHERE la.prescriptioncode = pr.prescriptioncode
                            AND la.status <> 'Resolved');

        RAISE NOTICE 'Result % corrected to normal: % alert(s) resolved', NEW.resultid, v_resolved;
    END IF;

    RETURN NULL;                             -- AFTER trigger: the return value is ignored
END;
$$;

DROP TRIGGER IF EXISTS trg_monitoring_result_alert ON testresult;
CREATE TRIGGER trg_monitoring_result_alert
    AFTER INSERT OR UPDATE OF isabnormal ON testresult
    FOR EACH ROW
    EXECUTE FUNCTION trg_fn_monitoring_result_alert();

COMMENT ON TRIGGER trg_monitoring_result_alert ON testresult IS
    'Stage D Trigger 2: abnormal monitoring result -> alert linked to the prescription and review flag.';
```

**הוכחה.** [Proof_Trigger2_MonitoringAlert.sql](DBProject_216217489_326335387/שלב%20ד/Proof_Trigger2_MonitoringAlert.sql) מבצע בדיקה מתוזמנת של מרשם 69888, מכניס תוצאה חריגה (INSERT), ואז מתקן אותה לתקינה (UPDATE):

![Trigger 2 — הודעות](DBProject_216217489_326335387/שלב%20ד/screenshots/11-trigger2-proof-messages.jpg)

ובהרצה חיה, בתוך טרנזקציה שבוטלה: התוצאה מסומנת שוב כחריגה ב־UPDATE, ונפתחת התראה חדשה (3884) לצד ההתראה הסגורה (3883), והמרשם מסומן לרוקח:

![Trigger 2 — UPDATE](DBProject_216217489_326335387/שלב%20ד/screenshots/12-trigger2-live-update.jpg)

<a name="monitoring-run"></a>

### תוכנית ראשית לניטור המעבדה

**תיאור מילולי.** תוכנית ראשית (בלוק `DO`) שקוראת ל־**Function 1** ול־**Procedure 1** עבור מחלקת קרדיולוגיה:

1. קוראת ל־`fn_monitoring_worklist`, מקבלת REF CURSOR, קוראת ממנו ב־`FETCH` בלולאה ומדפיסה את 10 הבדיקות המאחרות ביותר.
2. קוראת ל־`pr_generate_monitoring_orders`, ומקבלת בחזרה את מספר ההזמנות, הבדיקות והדילוגים דרך פרמטרי ה־INOUT.
3. קוראת שוב לפונקציה, סופרת מה נשאר, ובודקת שהרשימה קטנה בדיוק במספר הבדיקות שתוזמנו.
4. מסמנת שבדיקה אחת מהבדיקות שהוזמנו בוצעה, ומכניסה לה תוצאה חריגה להדגמה. ה־`INSERT` ל־`testresult` מפעיל את **Trigger 2**, והתוכנית קוראת מ־`labalert` את ההתראה שהוא פתח ומדפיסה אותה.

בלוק `EXCEPTION WHEN OTHERS` מדפיס את השגיאה ואת ה־SQLSTATE וזורק אותה הלאה, כדי שכישלון לא יעבור בשקט. אחרי הבלוק, `SELECT` מראה את ההזמנות החדשות.

```sql
-- Main program 1: the lab's monitoring run for one ward (Cardiology).
-- Calls Function 1 (fn_monitoring_worklist) and Procedure 1 (pr_generate_monitoring_orders):
--   step 1  the function returns a REF CURSOR; the program reads it and prints the 10 most overdue tests,
--   step 2  the procedure opens lab orders for up to 150 prescriptions of the ward,
--   step 3  the function is called again to show how much of the worklist is left,
--   step 4  the lab performs one of the ordered tests; its abnormal result fires Trigger 2.
-- In pgAdmin: run the whole file (F5). The printout is in the Messages tab,
-- and the SELECT at the end shows the new orders in Data Output.
DO $$
DECLARE
    c_as_of      CONSTANT date    := DATE '2026-12-01';
    c_ward       CONSTANT varchar := 'Cardiology';
    c_max_orders CONSTANT integer := 150;
    v_cursor  refcursor;
    v_item    record;
    v_before  integer := 0;
    v_after   integer := 0;
    v_orders  integer;
    v_tests   integer;
    v_skipped integer;
    v_test    record;
    v_alert   record;
BEGIN
    RAISE NOTICE '=== Main 1: lab monitoring run for % as of % ===', c_ward, c_as_of;

    -- Step 1: Function 1 -> REF CURSOR
    v_cursor := fn_monitoring_worklist(c_as_of, c_ward, 7, 'main1_before');
    LOOP
        FETCH v_cursor INTO v_item;
        EXIT WHEN NOT FOUND;
        v_before := v_before + 1;
        IF v_before <= 10 THEN
            RAISE NOTICE '%. prescription % | % | % -> % | due % | % days late | %',
                v_before, v_item.prescriptioncode, v_item.patient_name, v_item.ingredientname,
                v_item.testcode, v_item.due_date, v_item.days_overdue, v_item.suggested_priority;
        END IF;
    END LOOP;
    CLOSE v_cursor;
    RAISE NOTICE 'Tests waiting to be ordered: %', v_before;

    -- Step 2: Procedure 1
    CALL pr_generate_monitoring_orders(c_as_of, c_max_orders, c_ward, v_orders, v_tests, v_skipped);

    -- Step 3: Function 1 again
    v_cursor := fn_monitoring_worklist(c_as_of, c_ward, 7, 'main1_after');
    LOOP
        FETCH v_cursor INTO v_item;
        EXIT WHEN NOT FOUND;
        v_after := v_after + 1;
    END LOOP;
    CLOSE v_cursor;

    RAISE NOTICE 'Before: % | orders opened: % | tests scheduled: % | skipped: % | after: %',
        v_before, v_orders, v_tests, v_skipped, v_after;

    IF v_before - v_after <> v_tests THEN
        RAISE WARNING 'Expected the worklist to shrink by %, it shrank by %', v_tests, v_before - v_after;
    ELSE
        RAISE NOTICE 'Check passed: the worklist shrank by exactly the number of scheduled tests.';
    END IF;

    -- Step 4: an abnormal result arrives -> Trigger 2
    SELECT l.labtestid, l.testtypeid, o.prescriptioncode
    INTO v_test
    FROM labtest l
    JOIN testorder o ON o.orderid = l.orderid
    WHERE o.ordersource = 'AutoMonitoring' AND l.status = 'Scheduled'
    ORDER BY l.labtestid DESC
    LIMIT 1;

    IF NOT FOUND THEN
        RAISE NOTICE 'No scheduled test is waiting, so Trigger 2 was not fired.';
    ELSE
        UPDATE labtest
        SET status = 'Completed',
            scheduledat = c_as_of + time '12:00',
            startedat   = c_as_of + time '12:00',
            completedat = c_as_of + time '13:00',
            technicianid = (SELECT min(technicianid) FROM labtechnician)
        WHERE labtestid = v_test.labtestid;

        INSERT INTO testresult (numericvalue, resultedat, isabnormal, labtestid)
        SELECT 1.25 * max(r.numericvalue), c_as_of + time '14:00', true, v_test.labtestid
        FROM testresult r
        JOIN labtest l ON l.labtestid = r.labtestid
        WHERE l.testtypeid = v_test.testtypeid;

        SELECT a.alertid, a.severity, a.status, a.message
        INTO v_alert
        FROM labalert a
        WHERE a.prescriptioncode = v_test.prescriptioncode
        ORDER BY a.alertid DESC
        LIMIT 1;
        RAISE NOTICE 'Trigger 2 fired: alert % | % | % | %',
            v_alert.alertid, v_alert.severity, v_alert.status, v_alert.message;
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Main 1 stopped: % (SQLSTATE %)', SQLERRM, SQLSTATE;
        RAISE;
END;
$$;

-- What changed in the database: the automatic orders and their tests.
SELECT o.orderid, o.priority, o.prescriptioncode, o.patientid,
       string_agg(t.testcode, ', ' ORDER BY t.testcode) AS tests,
       min(l.scheduledat) AS scheduled_for, o.notes
FROM testorder o
JOIN labtest l  ON l.orderid = o.orderid
JOIN testtype t ON t.testtypeid = l.testtypeid
WHERE o.ordersource = 'AutoMonitoring'
GROUP BY o.orderid
ORDER BY o.orderid
LIMIT 20;
```

**הוכחה.** הפונקציה מצאה 210 בדיקות שחסרות בקרדיולוגיה. הפרוצדורה פתחה 95 הזמנות עם 210 בדיקות. אחר כך נשארו 0:

![Main 1 — הודעות](DBProject_216217489_326335387/שלב%20ד/screenshots/02-main1-messages.jpg)

השינוי בבסיס: ההזמנות האוטומטיות החדשות, עם הבדיקות שלהן והמועד שנקבע:

![Main 1 — ההזמנות שנוצרו](DBProject_216217489_326335387/שלב%20ד/screenshots/03-main1-data.jpg)

שלב 4: התוצאה החריגה הפעילה את Trigger 2, והוא פתח התראה. שני הצילומים למעלה הם מ־19.12, לפני שנוסף שלב 4, ולכן זה הפלט שלו מהבנייה של 28.12:

```text
Alert 3883 (High) opened for prescription 52760
Trigger 2 fired: alert 3883 | High | Open | Monitoring of semaglutide (Ozempic 109), prescription 52760: GLU = 210.000 mg/dL is abnormal. Review the dose.
```

[הפלט המלא](DBProject_216217489_326335387/שלב%20ד/audit/Main1_LabMonitoringRun.log)

<a name="stock-run"></a>

### תוכנית ראשית למלאי בית המרקחת

**תיאור מילולי.** תוכנית ראשית שקוראת ל־**Function 2** ול־**Procedure 2**:

1. מריצה את `fn_stock_forecast` על כל האצוות, ממיינת לפי ימי כיסוי ומדפיסה את 5 האצוות שייגמרו ראשונות.
2. קוראת ל־`pr_pharmacy_stock_maintenance` לאופק של 60 יום.
3. מסכמת את המלאי לפי `batchstatus` בלולאת `FOR`.
4. בוחרת מרשם ממתין שהתרופה שלו במלאי תקין והופכת אותו לפעיל. ה־`UPDATE` ל־`prescription.status` מפעיל את **Trigger 1**, והתוכנית קוראת את השורה שהוא כתב ב־`prescription_status_history` ומדפיסה אותה.

```sql
-- Main program 2: the pharmacy's nightly stock run.
-- Calls Function 2 (fn_stock_forecast) and Procedure 2 (pr_pharmacy_stock_maintenance):
--   step 1  forecasts every batch with the function and prints the 5 with the fewest days of cover,
--   step 2  the procedure updates every batch and opens purchase requests,
--   step 3  prints the result of the run by batch status,
--   step 4  activates one waiting prescription whose medicine is in stock; this fires Trigger 1.
-- In pgAdmin: run the whole file (F5). The printout is in the Messages tab,
-- and the SELECT at the end shows the purchase requests in Data Output.
DO $$
DECLARE
    c_as_of   CONSTANT date    := DATE '2026-12-01';
    c_horizon CONSTANT integer := 60;
    v_batch    record;
    v_forecast stock_forecast;
    v_status   record;
    v_rank     integer := 0;
    v_checked  integer;
    v_flagged  integer;
    v_reorders integer;
    v_written  integer;
    v_rx       record;
    v_history  record;
BEGIN
    RAISE NOTICE '=== Main 2: pharmacy stock run as of %, horizon % days ===', c_as_of, c_horizon;

    -- Step 1: Function 2 for every batch, the 5 tightest batches are printed.
    FOR v_batch IN
        SELECT w.inventoryid
        FROM medwarehouse w
        CROSS JOIN LATERAL fn_stock_forecast(w.inventoryid, c_as_of, c_horizon) f
        ORDER BY f.days_of_cover NULLS LAST, w.inventoryid
        LIMIT 5
    LOOP
        v_forecast := fn_stock_forecast(v_batch.inventoryid, c_as_of, c_horizon);
        v_rank := v_rank + 1;
        RAISE NOTICE '%. batch % (%) | stock % / min % | % per day | % days of cover | in % days: % | % | order %',
            v_rank, v_forecast.inventoryid, v_forecast.medications, v_forecast.quantityinstock,
            v_forecast.minimumthreshold, v_forecast.avg_daily_use, v_forecast.days_of_cover,
            c_horizon, v_forecast.projected_stock, v_forecast.status, v_forecast.suggested_order_qty;
    END LOOP;

    -- Step 2: Procedure 2
    CALL pr_pharmacy_stock_maintenance(c_as_of, c_horizon, v_checked, v_flagged, v_reorders, v_written);

    -- Step 3: the stock after the run
    FOR v_status IN
        SELECT batchstatus, count(*) AS batches, sum(quantityinstock) AS units
        FROM medwarehouse
        GROUP BY batchstatus
        ORDER BY batches DESC
    LOOP
        RAISE NOTICE '  %: % batch(es), % unit(s)', rpad(v_status.batchstatus, 12), v_status.batches, v_status.units;
    END LOOP;

    RAISE NOTICE 'Checked %, flagged %, new purchase requests %, units written off %',
        v_checked, v_flagged, v_reorders, v_written;

    -- Step 4: a waiting prescription becomes active -> Trigger 1
    SELECT pr.prescriptioncode, m.medname
    INTO v_rx
    FROM prescription pr
    JOIN medication m   ON m.medicationcode = pr.medicationcode
    JOIN medwarehouse w ON w.inventoryid = m.inventoryid
    WHERE pr.status = 'Pending' AND pr.dateissued <= c_as_of AND w.batchstatus = 'Available'
    ORDER BY pr.dateissued DESC, pr.prescriptioncode
    LIMIT 1;

    IF NOT FOUND THEN
        RAISE NOTICE 'No waiting prescription was found, so Trigger 1 was not fired.';
    ELSE
        UPDATE prescription
        SET status = 'Active'
        WHERE prescriptioncode = v_rx.prescriptioncode;

        SELECT h.oldstatus, h.newstatus
        INTO v_history
        FROM prescription_status_history h
        WHERE h.prescriptioncode = v_rx.prescriptioncode
        ORDER BY h.historyid DESC
        LIMIT 1;
        RAISE NOTICE 'Trigger 1 fired: prescription % (%) changed from % to %, saved in the history table',
            v_rx.prescriptioncode, v_rx.medname, v_history.oldstatus, v_history.newstatus;
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Main 2 stopped: % (SQLSTATE %)', SQLERRM, SQLSTATE;
        RAISE;
END;
$$;

-- What changed in the database: the open purchase requests.
SELECT r.requestid, r.inventoryid, w.batchnumber, w.batchstatus, w.quantityinstock,
       w.minimumthreshold, r.requestedqty, r.reason, r.createdon, r.note
FROM reorder_request r
JOIN medwarehouse w ON w.inventoryid = r.inventoryid
WHERE r.status = 'Open'
ORDER BY r.reason, r.inventoryid;
```

**הוכחה.** 500 אצוות נבדקו: 449 תקינות, 29 עם מלאי שיפוג, 18 להזמנה, 4 קריטיות. נפתחו 22 בקשות רכש:

![Main 2 — הודעות](DBProject_216217489_326335387/שלב%20ד/screenshots/04-main2-messages.jpg)

השינוי בבסיס: בקשות הרכש הפתוחות, עם הסטטוס החדש של כל אצווה:

![Main 2 — בקשות הרכש](DBProject_216217489_326335387/שלב%20ד/screenshots/05-main2-data.jpg)

שלב 4: הפעלת המרשם הפעילה את Trigger 1, והוא רשם את השינוי בהיסטוריה. גם כאן הצילומים הם מ־19.12, וזה הפלט מהבנייה של 28.12:

```text
Trigger 1 fired: prescription 50665 (Morphine 26) changed from Pending to Active, saved in the history table
```

[הפלט המלא](DBProject_216217489_326335387/שלב%20ד/audit/Main2_PharmacyStockRun.log)

<a name="programming-elements"></a>

### אלמנטים של PL/pgSQL בתוכניות

| אלמנט שהמרצה ביקשה | איפה בדיוק |
|---|---|
| **Cursor מרומז** | F1: `FOR v_bucket IN SELECT …` ו־`SELECT … INTO`. F2: `SELECT … INTO STRICT`. M2: `FOR v_batch IN SELECT …`. M1 ו־M2, שלב 4: `SELECT … INTO` עם `IF NOT FOUND`. T2: `SELECT … INTO` עם `IF NOT FOUND` |
| **Cursor מפורש** | F2: `c_weeks` עם פרמטרים, `OPEN / FETCH / CLOSE`. P1: `c_due` עם פרמטרים. P2: `c_batches … FOR UPDATE` עם `WHERE CURRENT OF` |
| **החזרת Ref Cursor** | F1 מחזירה `refcursor` שנפתח ב־`OPEN … FOR EXECUTE … USING`. M1 קוראת ממנו ב־`FETCH` |
| **פקודות DML** | P1: `INSERT` ×3, `UPDATE` ×2. P2: `INSERT` ×3, `UPDATE` ×5, `DELETE`. T1: `INSERT`, `UPDATE`. T2: `INSERT`, `UPDATE` ×3. M1: `INSERT`, `UPDATE`. M2: `UPDATE` |
| **הסתעפויות** | `IF / ELSIF` בכל התוכניות. משפט `CASE` ב־F1 וב־P2. ביטוי `CASE` ב־P1, T1 ו־T2 |
| **לולאות** | `LOOP … EXIT WHEN` (F2, P1, P2, M1), `FOR … IN query` (F1, M2), `FOREACH … IN ARRAY` (P1, T1) |
| **Exception** | ראו [בדיקות חריגות](#exceptions): תשעה מקרים, כולל קוד משלנו `HS001`, `GET STACKED DIAGNOSTICS` ובלוקים מקוננים |
| **רשומות** | `RECORD` (F1, F2, P1, T2, M1, M2), `medwarehouse%ROWTYPE` (F2, P2), טיפוס מורכב `stock_forecast` (F2, P2, M2), `OLD` ו־`NEW` (T1, T2) |
| **עוד** | SQL דינמי, פרמטרי `INOUT`, `RETURNING … INTO`, `GET DIAGNOSTICS`, JSONB, טריגר עם `WHEN`, אינדקס ייחודי חלקי |

[לתוכן העניינים](#contents)

<a name="restore-d"></a>

## הרצה, גיבוי ובדיקות

<a name="backup4"></a>

### הרצה, גיבוי ושחזור של סביבת התוכניות

**בנייה בפקודה אחת** (PowerShell, מתוך התיקייה, Docker Desktop פתוח):

```powershell
.\stage-d.ps1 up            # מעלה PostgreSQL (55434) ו־pgAdmin (18082)
.\stage-d.ps1 rebuild       # משחזר את backup3 של שלב ג׳ ל־hospital_stage4 ומריץ את כל הקבצים לפי הסדר
.\stage-d.ps1 backup        # יוצר backup4.dump ו־backup4.sql
.\stage-d.ps1 restore-test  # משחזר את backup4 לבסיס ריק ומריץ עליו את TestPrograms.sql
```

**סדר ההרצה ב־`rebuild`** ([build_stage_d.sh](DBProject_216217489_326335387/שלב%20ד/scripts/build_stage_d.sh)): `AlterTable` → העזר → F1 → F2 → P1 → P2 → T1 → T2 → Main 1 → Main 2 → ארבעת קובצי ההוכחה → `TestPrograms`. הפלט של כל קובץ נשמר ב־[audit/](DBProject_216217489_326335387/שלב%20ד/audit/).

**הרצה ב־pgAdmin.** כל הקבצים הם SQL רגיל, בלי פקודות psql, ולכן אפשר לפתוח אותם ב־Query Tool ולהריץ ב־F5. את ההדפסות רואים בלשונית Messages ואת השאילתה האחרונה בלשונית Data Output.

**הגיבוי.**

| קובץ | פורמט | גודל | SHA-256 |
|---|---|---|---|
| [backup4.dump](DBProject_216217489_326335387/שלב%20ד/backup4.dump) | Custom (`pg_dump -Fc -O -x`) | 1.4 MB | `4a2f6906…4d36d849` |
| [backup4.sql](DBProject_216217489_326335387/שלב%20ד/backup4.sql) | SQL רגיל (`pg_dump -Fp -O -x`) | 9.0 MB | `645efcfd…ddc4eca7` |

הגיבוי נוצר מחדש ב־28.12.2026, אחרי הוספת שלב 4, ושוחזר לבסיס ריק ב־PostgreSQL 16.16 (12 מתוך 12). ה־CI משחזר אותו שוב ב־Docker ‏(`restore-test`) בכל push. [הטביעות המלאות](DBProject_216217489_326335387/שלב%20ד/audit/backup4_sha256.txt).

```powershell
# שחזור ידני במחשב אחר
createdb hospital_stage4
pg_restore --no-owner --no-privileges -d hospital_stage4 backup4.dump
psql -d hospital_stage4 -f TestPrograms.sql
```

**CI.** [ה־workflow](.github/workflows/stage-d-programs.yml) רץ בכל push לתיקייה הזו: שרת של GitHub משחזר את `backup3`, מריץ את כל התוכניות וההוכחות, ואז משחזר את `backup4` ומריץ עליו את הבדיקות.

<a name="exceptions"></a>

### בדיקות חריגות

| איפה | החריגה | איך מטפלים |
|---|---|---|
| F1 | מחלקה לא קיימת → `invalid_parameter_value` (22023) עם HINT של כל המחלקות | נזרקת לקורא |
| F1 | תאריך חסר → `null_value_not_allowed`, אופק לא חוקי → `invalid_parameter_value` | נזרקת לקורא |
| F2 | אצווה לא קיימת → `no_data_found` מ־`SELECT INTO STRICT` | נתפסת בבלוק פנימי ונזרקת מחדש עם הודעה ברורה |
| F2 | צריכה אפס → `division_by_zero` | נתפסת: ימי הכיסוי NULL |
| P1 | `p_max_orders` לא חיובי → `invalid_parameter_value` | נזרקת לקורא, עם HINT |
| P1 | מפתח זר / CHECK / NOT NULL במרשם אחד | נתפסת בבלוק של המרשם: רק הוא מתבטל, הריצה ממשיכה |
| P2 | בקשת רכש כפולה → `unique_violation` | נתפסת: הבקשה הקיימת מתעדכנת |
| T1 | מעבר סטטוס לא חוקי → `HS001`, קוד משלנו | נזרקת: ה־UPDATE נכשל |
| M1, M2 | כל שגיאה (`WHEN OTHERS`) | מודפסת עם SQLSTATE ונזרקת הלאה |

[Proof_Exceptions.sql](DBProject_216217489_326335387/שלב%20ד/Proof_Exceptions.sql) קורא לכל תוכנית עם ערך שגוי, תופס את החריגה ומדפיס אותה עם `GET STACKED DIAGNOSTICS`. בסוף הוא מריץ את Procedure 2 פעם שנייה על אותו תאריך: כל 22 הבקשות כבר קיימות, `unique_violation` נתפס 22 פעמים, ונפתחו 0 בקשות חדשות:

![חריגות](DBProject_216217489_326335387/שלב%20ד/screenshots/14-exceptions-proof.jpg)

והחריגה של Function 1 כשהיא לא נתפסת:

![Function 1 — חריגה](DBProject_216217489_326335387/שלב%20ד/screenshots/13-function1-raw-error.jpg)

<a name="program-tests"></a>

### בדיקות אוטומטיות לתוכניות

[TestPrograms.sql](DBProject_216217489_326335387/שלב%20ד/TestPrograms.sql) רץ בסוף הבנייה ובודק 12 תנאים. כל בדיקה נשמרת כשורה בטבלה זמנית, ואם אחת נכשלת הקובץ זורק חריגה.

| # | מה נבדק |
|---|---|
| 1–2 | 2 פונקציות, 2 פרוצדורות, 2 טריגרים, ואחד מהם על UPDATE (נבדק ב־`pg_trigger.tgtype`) |
| 3 | רשימת העבודה של קרדיולוגיה ריקה אחרי Main 1 |
| 4 | לכל הזמנה אוטומטית יש מרשם ולפחות בדיקה אחת |
| 5–6 | Trigger 1 רשם היסטוריה, גם למרשם ש־Main 2 הפעיל, ביטל את הבדיקות, ודוחה Active → Pending |
| 7 | Trigger 2 פתח התראה ב־Main 1, סגר את ההתראה של קובץ ההוכחה, והדגל `reviewrequired` דולק רק כשנשארה התראה פתוחה |
| 8 | הסטטוס של כל 500 האצוות זהה למה ש־Function 2 מחשבת |
| 9 | לכל אצווה Reorder או Critical יש בדיוק בקשה פתוחה אחת |
| 10 | הדגמת התפוגה בוטלה ולא השאירה שינוי |
| 11 | כל הרצה של פרוצדורה נרשמה ביומן עם זמן סיום |
| 12 | הנתונים והמבטים של שלב ג׳ עובדים: 3,500 מטופלים, 1,000 רופאים, 20,000 מרשמים, שלושת המבטים |

![12 מתוך 12](DBProject_216217489_326335387/שלב%20ד/screenshots/17-test-programs.jpg)

אחרי הוספת שלב 4 הבדיקות עברו שוב בבנייה מלאה מ־`backup3`, על השחזור של `backup4`, ואחרי הרצה חוזרת של שתי התוכניות הראשיות. הצילומים נעשו ב־19.12 ב־pgAdmin, על `hospital_stage4_demo`, לפני שנוסף שלב 4. הפלט של הבנייה: [audit/TestPrograms.log](DBProject_216217489_326335387/שלב%20ד/audit/TestPrograms.log).

[לתוכן העניינים](#contents)

<a name="delivery-d"></a>

## הגשה והכנה להגנה

<a name="program-delivery"></a>

### דרישות ההגשה לתוכניות

| דרישה של המרצה | איפה | מצב |
|---|---|---|
| 2 פונקציות | F1, F2 | הושלם |
| 2 פרוצדורות | P1, P2 | הושלם |
| 2 טריגרים, אחד לפחות על UPDATE | T1 (BEFORE UPDATE), T2 (AFTER INSERT OR UPDATE) | הושלם |
| 2 תוכניות ראשיות, כל אחת מזמנת פונקציה ופרוצדורה ומפעילה טריגר | M1 (F1 + P1, מפעילה את T2), M2 (F2 + P2, מפעילה את T1) | הושלם |
| מתייחסות לבסיס המורחב משלב ג׳ | כל התוכניות עובדות על הטבלאות של שני האגפים ועל הקשרים שנוצרו באינטגרציה | הושלם |
| Cursor מרומז ומפורש, Ref Cursor, DML, הסתעפויות, לולאות, Exception, רשומות | [אלמנטים של PL/pgSQL בתוכניות](#programming-elements) | הושלם |
| AlterTable.sql | [AlterTable.sql](DBProject_216217489_326335387/שלב%20ד/AlterTable.sql) | הושלם |
| קובץ נפרד לכל תוכנית | [קובצי PL/pgSQL](#program-files) | הושלם |
| backup4 | [backup4.dump](DBProject_216217489_326335387/שלב%20ד/backup4.dump), [backup4.sql](DBProject_216217489_326335387/שלב%20ד/backup4.sql) | הושלם, שוחזר ונבדק |
| דוח: תיאור, קוד והוכחה לכל תוכנית | [פונקציות, פרוצדורות, טריגרים ותוכניות ראשיות](#programs) | הושלם |
| הצגה למרצה של תוכנית אחת מכל סוג | סדרה א׳: F1, P1, T1, M1 | ממתין לשיעור |
| בונוסים | [שישה בונוסים](DBProject_216217489_326335387/שלב%20ד/בונוסים/README.md), [קובץ עם כל ההרצות של שלב ג׳ ושלב ד׳](DBProject_216217489_326335387/שלב%20ד/בונוסים/בונוסים%20שלב%20ג%20ושלב%20ד.pdf) | הושלם |
| תג הגשה | [stage-d-bonuses](https://github.com/moriyakaduri/databaseproject/tree/stage-d-bonuses) | כולל את קובצי שלב ד׳, הדוח והבונוסים |


<a name="program-defense"></a>

### שאלות להגנה על תוכניות PL/pgSQL

**מה ההבדל בין פונקציה לפרוצדורה אצלכן?**
פונקציה מחזירה ערך ונקראת מתוך שאילתה (`SELECT fn_stock_forecast(17)`, או `CROSS JOIN LATERAL` על כל האצוות). פרוצדורה נקראת ב־`CALL`, לא מחזירה ערך, ומחזירה תוצאות דרך פרמטרי `INOUT`. לכן הפונקציות אצלנו לא משנות נתונים (F2 מוגדרת `STABLE`), וכל ה־DML נמצא בפרוצדורות ובטריגרים.

**למה F1 מחזירה REF CURSOR ולא טבלה?**
כי רשימת העבודה יכולה להיות ארוכה, והקורא לא תמיד צריך את כולה. עם סמן הוא קורא כמה שהוא צריך: Main 1 מדפיס 10 ראשונות וסופר את השאר. בנוסף, השאילתה נבנית דינמית (עם סינון מחלקה או בלעדיו), ו־`OPEN … FOR EXECUTE` מתאים לזה.

**למה P2 משתמשת ב־`FOR UPDATE` וב־`WHERE CURRENT OF`?**
`FOR UPDATE` נועל כל אצווה כשהסמן מגיע אליה, כדי שאף תהליך אחר לא ישנה אותה באמצע הבדיקה. `WHERE CURRENT OF` מעדכן בדיוק את השורה שהסמן עומד עליה, בלי לחפש אותה שוב לפי מפתח.

**למה בלוק `BEGIN … EXCEPTION` לכל מרשם ב־P1?**
כל בלוק כזה הוא נקודת שמירה (savepoint). אם מרשם אחד נכשל, רק ההזמנה שלו מתבטלת, והשאר נשמרים. בלי זה, שגיאה אחת הייתה מבטלת את כל ההרצה.

**איך התוכניות הראשיות מפעילות את הטריגרים?**
אף תוכנית לא קוראת לטריגר בשם. Main 1 מכניסה תוצאה חריגה ל־`testresult`, ו־Trigger 2 פועל לבד. Main 2 משנה סטטוס של מרשם ב־`prescription`, ו־Trigger 1 פועל לבד.

**למה Trigger 1 הוא BEFORE ו־Trigger 2 הוא AFTER?**
T1 צריך לעצור שינוי לא חוקי לפני שהוא נכתב, ולשנות את השורה עצמה (`NEW.statuschangedat`), ואת שני הדברים אפשר לעשות רק ב־BEFORE. T2 צריך שהתוצאה כבר תהיה שמורה, כי ההתראה מצביעה עליה במפתח זר (`labalert.resultid`), ולכן הוא AFTER.

**איך יודעים שטריגר אחד לא מפעיל את השני בלולאה?**
T2 מעדכן ב־`prescription` רק את `reviewrequired`, ו־T1 מוגדר `UPDATE OF status`, ולכן הוא לא נדלק. T1 מעדכן ב־`labtest` ולא ב־`testresult`, ולכן T2 לא נדלק.

**למה הקוד `HS001`?**
קוד SQLSTATE משלנו מאפשר לתפוס בדיוק את החריגה הזו (`WHEN SQLSTATE 'HS001'`) בלי לתפוס בטעות שגיאות אחרות. כך עושים ב־Proof_Trigger1 וב־TestPrograms.

**איך בדקתן ש־Procedure 2 ו־Function 2 מסכימות?**
בדיקה 8 ב־TestPrograms מריצה את הפונקציה על כל 500 האצוות ומשווה לסטטוס שהפרוצדורה כתבה. אפס אי־התאמות.

**למה שלב ד׳ בבסיס נפרד?**
כי שלב ג׳ עוד לא אושר. `AlterTable.sql` משנה טבלאות, ואם היינו מריצים אותו על הבסיס של שלב ג׳, הגיבוי `backup3` והבדיקות של שלב ג׳ היו מפסיקים להתאים.

[לתוכן העניינים](#contents)

<a name="submission"></a>

# סיכום ההגשה

<a name="submission-status"></a>

## סטטוס ההגשה

| שלב | תוצר | תג הגשה ומצב |
|---|---|---|
| א׳ | [סכמה ואכלוס](#schema) | [stage-a-2026-11-08](https://github.com/moriyakaduri/databaseproject/tree/stage-a-2026-11-08) · הוגש והוצג בהגנה |
| ב׳ | [שאילתות ואילוצים](#queries) | [stage-b-final](https://github.com/moriyakaduri/databaseproject/tree/stage-b-final) · הוגש והוצג בהגנה |
| ג׳ | [אינטגרציה ומבטים](#integration) | [stage-c-final](https://github.com/moriyakaduri/databaseproject/tree/stage-c-final) · פרטי האישור מופיעים ב[רשימת דרישות ההגשה](#integration-delivery) |
| ד׳ | [תוכניות PL/pgSQL](#programs) | [stage-d-bonuses](https://github.com/moriyakaduri/databaseproject/tree/stage-d-bonuses) · התוכניות והבדיקות הושלמו, ממתינות להצגה למרצה |
