# מסירת מקור המעבדה לזוג המקבל

1. קחו את [backup2.dump](../../שלב%20ב/backup2.dump) משלב ב׳ של המעבדה. SHA-256 הוא `6fcacd9ef01f0bad38d48ff35348453af207af81723bd78855ac054150ff6a98`.
2. שחזרו ל־PostgreSQL 16 או לגרסה חדשה תואמת. בדקו שהשחזור נעשה לבסיס ריק בסביבה נפרדת.
3. השתמשו ב־[createTables_lab_current.sql](createTables_lab_current.sql) כקלט ההגדרות להינדוס לאחור. הוא הופק מהגיבוי המשוחזר והוא כולל CREATE TABLE, אילוצים ואינדקסים. פקודת ההפקה היא `pg_dump -s -O -x -d lab_source`.
