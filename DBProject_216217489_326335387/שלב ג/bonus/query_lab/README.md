# B7 — מעבדת שאילתות

היישום ממפה שאלה בעברית לאחת מ־12 תבניות מצרפיות, מציג SQL, הסבר, תוצאה וזמן, ומפיק EXPLAIN. במצב אופציונלי Gemini בוחר מזהה תבנית מרשימה סגורה. כך רק SQL שנבדק מראש מגיע למסד. תצוגות ייעודיות משמיטות שמות ומספרי זיהוי. לכל תוצאה LIMIT 200, והתפקיד מוגבל לשלוש תצוגות ו־statement_timeout של חמש שניות.

אחרי בניית הבסיס המשולב, הגדירו QUERY_LAB_PASSWORD ב־.env ובמשתנה הסביבה של PowerShell. מתוך תיקיית שלב ג׳ הריצו:

```powershell
docker compose --env-file .env -f docker/docker-compose.yml exec -T -e QUERY_LAB_PASSWORD db psql -X -d hospital_integrated -f /stage/bonus/query_lab/Setup.sql
docker compose --env-file .env -f docker/docker-compose.yml --profile ai up -d query_lab
```

פתחו את הפורט 8501 ב־localhost. מצב ברירת המחדל אינו דורש חיבור מודל. להפעלת Gemini הגדירו GEMINI_API_KEY ו־GEMINI_MODEL ב־.env והריצו שוב את פקודת ה־Compose. היישום שולח את השאלה ורשימת תבניות. [תיעוד מודלים רשמי](https://ai.google.dev/gemini-api/docs/models).

[הרצת התבניות ובדיקת הרשאות](DEMO.md). ממשק Streamlit נבדק במצב מקומי והריץ בהצלחה שאלה בעברית מול PostgreSQL. [צילום תוצאה](../../screenshots/query-lab/offline.jpg). החיבור האופציונלי ל־Gemini ממתין למפתח ולמודל.
