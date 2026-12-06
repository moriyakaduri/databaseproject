# צילומי שלב ג׳

צילומי pgAdmin 4 9.19 הופקו מטעם נועה במחשב שלה ב־6.12.2026 על PostgreSQL 16.16 מקומי, בפורט 55433. המבטים ושש השאילתות הורצו ב־Query Tool על `hospital_integrated`. ביסוס המספרים וה־SQL המלא מופיעים ב־[דוח הפלטים](../audit/views_output.md) וב־[ViewQueries.sql](../ViewQueries.sql).

| רכיב | צילום המבט | שאילתה ראשונה | שאילתה שנייה |
|---|---|---|---|
| מעבדה | [10 תוצאות](views/view-1.jpg) | [לוח חודשי, 10 שורות](views/query-1-1.jpg) | [5 רופאים](views/query-1-2.jpg) |
| בית המרקחת | [10 מרשמים](views/view-2.jpg) | [פילוח חודשי, 10 שורות](views/query-2-1.jpg) | [מצב אצוות ומלאי, 10 שורות](views/query-2-2.jpg) |
| ניטור חוצה אגפים | [10 דרישות בדיקה](views/view-3.jpg) | [עמידה בניטור, 10 שורות](views/query-3-1.jpg) | [תוצאות חריגות, 10 שורות](views/query-3-2.jpg) |

## שחזור ב־pgAdmin

שחזרנו את `backup3.dump` בפורמט Custom לבסיס ריק בשם `stage_c_restore_pgadmin`, עם אפשרויות No owner ו־No privileges. תהליך השחזור הסתיים ב־Finished. ב־Query Tool התקבלו 3,500 מטופלים, 1,000 רופאים, 20,000 מרשמים ו־27,647 תוצאות במבט המעבדה. כל 31 בדיקות Verify עברו, וטביעות האצבע של כל 19 הטבלאות העסקיות תאמו לבסיס המשולב. [צילום התהליך](pgadmin/restore.jpg) · [צילום הספירות](pgadmin/counts.jpg) · [פלט Verify](../audit/restore_pgadmin_verify.log) · [השוואת טביעות](../audit/restore_pgadmin_fingerprint_comparison.txt).

## Query Lab

ממשק Streamlit הציג שאלה בעברית על מעקב HbA1c למרשמי מטפורמין, SQL, 20 שורות, זמן ריצה ותוכנית EXPLAIN. ההרצה התבצעה במצב לא מקוון דרך תצוגות ההדגמה. [צילום ההרצה](query-lab/offline.jpg).
