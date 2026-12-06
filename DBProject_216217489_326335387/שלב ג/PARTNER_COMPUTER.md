# שחזור במחשב של מוריה

הבנייה והבדיקות המקומיות בוצעו מטעם נועה במחשב שלה. מוריה משחזרת את ההגשה במחשב השני ומשווה את התוצאות לאימות של נועה. נדרשים Git, PowerShell ו־Docker Desktop שפועל במצב Linux Containers.

1. הריצי `git pull --ff-only` במאגר הפרויקט. היכנסי ל־`DBProject_216217489_326335387/שלב ג`.
2. הריצי `Copy-Item .env.example .env`. הגדירי סיסמאות ל־POSTGRES_PASSWORD ול־PGADMIN_DEFAULT_PASSWORD. שמרי את POSTGRES_USER כ־stagec כדי שהשרת המוגדר מראש ב־pgAdmin יתאים.
3. הריצי `.\stage-c.ps1 rebuild`, אחר כך `.\stage-c.ps1 verify` ולבסוף `.\stage-c.ps1 restore-test`. חפשי PASS בכל בדיקה. פלט הבנייה נשמר ב־`build/rebuild.log`.
4. הריצי `.\stage-c.ps1 fingerprint -Machine moriya`. השווי את `build/fingerprint_moriya.txt` עם [טביעת המקור](audit/fingerprint_noa.txt). ב־PowerShell אפשר להריץ `Compare-Object (Get-Content build/fingerprint_moriya.txt) (Get-Content audit/fingerprint_noa.txt)`. פלט ריק משמעו התאמה.
5. הריצי `.\stage-c.ps1 up` ופתחי את הדפדפן ל־`http://localhost:18081`. התחברי ל־pgAdmin לפי .env. פתחי את השרת Stage C PostgreSQL והזיני את סיסמת POSTGRES_PASSWORD.
6. לייבוא הגיבוי העלי את backup3.dump דרך Storage Manager. צרי בסיס בשם `stage_c_restore_pgadmin`. בחרי בו Restore עם פורמט Custom, סמני No owner ו־No privileges והריצי. צלמי את חלון ההצלחה ואת תוצאות `SELECT count(*) FROM prescription;` ו־`SELECT count(*) FROM patient;`.
7. צרי `audit/partner/` ו־`screenshots/partner/`. העתיקי לראשונה את `fingerprint_moriya.txt`, פלט `verify`, פלט `restore-test` ופלט `docker compose` של הסביבה. שמרי בשנייה את `01-compose.png`, `02-verify.png`, `03-fingerprint.png`, `04-pgadmin-restore.png` ו־`05-pgadmin-counts.png`.
8. בצעי stage ו־commit רק לשתי תיקיות הראיות. הריצי `git pull --rebase` ולאחריו `git push`.

אם פורט תפוס, הגדירי STAGE_C_DB_PORT או STAGE_C_PGADMIN_PORT ב־.env. הרשאות שיתוף קבצים ב־Docker Desktop צריכות לאפשר את תיקיית המאגר. ה־converter בצינור משתמש ב־pg_restore 18 לקריאת הגיבוי של בית המרקחת. עייני ב־[הדגמת FDW](bonus/fdw/README.md) וב־[מעבדת השאילתות](bonus/query_lab/README.md) להרצת הבונוסים.

אחרי שהראיות ממוריה נכנסות ל־main ואישור התרשימים הושלם, אפשר ליצור את תג ההגשה מתוך גרסת ההגשה:

```powershell
git pull --ff-only
git tag -a stage-c-final -m "Stage C submission: integration and views"
git push origin stage-c-final
```
