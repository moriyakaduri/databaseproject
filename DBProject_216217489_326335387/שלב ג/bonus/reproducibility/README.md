# B1 — שחזור בפקודה אחת

סקריפט הבנייה הופעל מטעם נועה במחשב שלה מול PostgreSQL 16.16 נייד עם שני הגיבויים המקוריים. בדיקת Verify וטביעות הטבלאות עברו. [יומן בנייה](../../audit/pipeline_rebuild.log) · [טביעות](../../audit/fingerprint_noa.txt) · [השוואת שחזור](../../audit/restore_fingerprint_comparison.txt).

מוריה הריצה במחשב שלה ב־6.12.2026 את `.\stage-c.ps1 rebuild`, את `verify` ואת `restore-test`, ושחזרה את `backup3.dump` גם ב־pgAdmin. טביעות כל 19 הטבלאות זהות לטביעת ההגשה. [ראיות](../../audit/partner/README.md). [הוראות למחשב של מוריה](../../PARTNER_COMPUTER.md).
