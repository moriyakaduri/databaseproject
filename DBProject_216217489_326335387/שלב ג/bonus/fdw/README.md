# B8 — טבלאות זרות

בדיקת הצטלבות מזהי מטופלים בוצעה עם שני שרתי PostgreSQL נפרדים ב־localhost, בפורטים 55433 ו־55434. התקבלו אפס מזהים משותפים. EXPLAIN הציג Foreign Scan, ובשאילתת הסינון הודגם Pushdown באמצעות Remote SQL עם WHERE. [פלט](demo.log).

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

בהרצה המקומית, צירוף המקורות באותו שרת לקח 7.643 ms לעומת 6.358 ms דרך FDW. אלו מדידות יחידות. [תוכנית ביצוע מקומית](local_comparison.log).
