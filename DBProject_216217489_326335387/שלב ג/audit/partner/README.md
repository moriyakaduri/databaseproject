# שחזור שלב ג׳ במחשב של מוריה

הבנייה והבדיקות שוחזרו במחשב השני (של מוריה כדורי) ב־6.12.2026 לפי [הוראות השחזור](../../PARTNER_COMPUTER.md). Docker Desktop 29.5.3, Docker Compose v5.1.4, PostgreSQL 16.16 ו־pgAdmin 4 9.18, בפורטים 55433 ו־18081 ב־localhost. הפקודות של `stage-c.ps1` הורצו דרך סקריפט עוטף מקומי ששמר את הפלטים בתיקייה הזו.

| בדיקה | תוצאה | ראיה |
|---|---|---|
| `.\stage-c.ps1 rebuild` | עבר. 19 הטבלאות נבנו מחדש מהגיבויים של שני האגפים | [rebuild.log](rebuild.log) · [צילום הסביבה](../../screenshots/partner/01-compose.png) · [פלט docker compose](docker_compose.txt) |
| `.\stage-c.ps1 verify` | 31 מתוך 31 בדיקות עברו | [verify.log](verify.log) · [צילום](../../screenshots/partner/02-verify.png) |
| `.\stage-c.ps1 restore-test` | PASS. טביעות האצבע אחרי שחזור `backup3.dump` זהות | [restore_test.log](restore_test.log) |
| `.\stage-c.ps1 fingerprint -Machine moriya` | זהה לטביעה מהמחשב של נועה בכל 19 הטבלאות (0 הבדלים ב־Compare-Object) | [fingerprint_moriya.txt](fingerprint_moriya.txt) · [השוואה](fingerprint_comparison.txt) · [צילום](../../screenshots/partner/03-fingerprint.png) |
| שחזור ב־pgAdmin לבסיס `stage_c_restore_pgadmin` | Successfully completed, פורמט Custom עם No owner ו־No privileges | [צילום התהליך](../../screenshots/partner/04-pgadmin-restore.png) |
| ספירות ב־Query Tool | 20,000 מרשמים, 3,500 מטופלים, 1,000 רופאים, 27,647 תוצאות במבט המעבדה | [צילום](../../screenshots/partner/05-pgadmin-counts.png) |
| Verify וטביעות על הבסיס ששוחזר ב־pgAdmin | 31/31 עברו, 19 טבלאות זהות לבסיס המשולב | [pgadmin_restore_verify.log](pgadmin_restore_verify.log) · [השוואה](pgadmin_restore_fingerprint_comparison.txt) |

את `backup3.dump` הכנסנו לתיקיית האחסון של pgAdmin עם `docker compose cp`, ומשם בחרנו אותו ב־Storage Manager בחלון ה־Restore.
