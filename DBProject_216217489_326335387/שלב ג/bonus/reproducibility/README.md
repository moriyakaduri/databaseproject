# B1 — שחזור בפקודה אחת

סקריפט הבנייה הופעל מול PostgreSQL 16.16 נייד עם שני הגיבויים המקוריים. בדיקת Verify וטביעות הטבלאות עברו. [יומן בנייה](../../audit/pipeline_rebuild.log) · [טביעות](../../audit/fingerprint_moriya.txt) · [השוואת שחזור](../../audit/restore_fingerprint_comparison.txt).

השותפה מריצה את `.\stage-c.ps1 rebuild` ואת בדיקות השחזור, ואז משווה את הטביעה שלה לטביעת ההגשה. [הוראות למחשב השני](../../PARTNER_COMPUTER.md).
