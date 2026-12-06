"""Approved read-only reports. Neither input text nor model output is used as SQL."""
from dataclasses import dataclass


@dataclass(frozen=True)
class Query:
    prompt: str
    keywords: tuple[str, ...]
    explanation: str
    sql: str


REPORTS = {
    'metformin': Query('כמה מרשמי מטפורמין לא עמדו בבדיקת HbA1c?', ('מטפורמין', 'hba1c'),
        'בדיקות מטפורמין באיחור לפי מחלקה.',
        """SELECT wardtype, count(*) AS overdue FROM query_lab.monitoring
        WHERE ingredientname = 'metformin' AND testcode = 'HBA1C' AND monitoring_status = 'Overdue' GROUP BY 1 ORDER BY 2 DESC"""),
    'low_stock': Query('אילו תרופות מתחת לסף המלאי?', ('מלאי', 'סף'),
        'תרופות שעבורן הכמות במלאי קטנה מהסף.',
        """SELECT DISTINCT medname, quantityinstock, minimumthreshold FROM query_lab.pharmacy
        WHERE quantityinstock < minimumthreshold ORDER BY quantityinstock"""),
    'anomalies': Query('כמה חריגות תאריך ניפוק יש לפי מחלקה?', ('ניפוק', 'חריגות', 'תאריך'),
        'ניפוקים שמתוארכים לפני המרשם.',
        """SELECT wardtype, count(*) AS anomalies FROM query_lab.pharmacy
        WHERE date_anomaly GROUP BY 1 ORDER BY 2 DESC"""),
    'alerts': Query('אילו קטגוריות מעבדה עם התראות פתוחות?', ('התראות', 'פתוחות'),
        'סכום התראות פתוחות לפי קטגוריית בדיקה.',
        """SELECT category, sum(open_alerts) AS alerts FROM query_lab.lab
        WHERE open_alerts > 0 GROUP BY 1 ORDER BY 2 DESC"""),
    'turnaround': Query('מה זמן התגובה לפי עדיפות?', ('זמן', 'תגובה', 'עדיפות'),
        'ממוצע שעות מן ההזמנה עד התוצאה.',
        """SELECT priority, round(avg(turnaround_hours), 2) AS hours, count(*) AS results
        FROM query_lab.lab GROUP BY 1 ORDER BY 2"""),
    'monitoring': Query('מה העמידה בניטור לפי חומר פעיל?', ('עמידה', 'ניטור', 'חומר'),
        'השלמה מתוך דרישות שהושלמו או שמועדן חלף.',
        """SELECT ingredientname, count(*) AS requirements,
        round(100.0*count(*) FILTER (WHERE monitoring_status = 'Completed')/count(*), 2) AS completed_pct
        FROM query_lab.monitoring WHERE monitoring_status IN ('Completed','Overdue') GROUP BY 1 ORDER BY 2 DESC"""),
    'expiration': Query('אילו אצוות פגות בתוך 90 יום?', ('אצוות', 'תוקף', 'פגות'),
        'אצוות שיפוגו במהלך 90 יום מתאריך הייחוס.',
        """SELECT DISTINCT medname, expirationdate, quantityinstock FROM query_lab.pharmacy
        WHERE expirationdate BETWEEN DATE '2026-12-01' AND DATE '2026-12-01' + 90 ORDER BY expirationdate, medname"""),
    'active': Query('מה התפלגות מרשמים פעילים?', ('מרשמים', 'פעילים'),
        'ספירת מרשמים פעילים לפי מחלקה וסוג תרופה.',
        """SELECT wardtype, medication_type, count(*) AS active FROM query_lab.pharmacy
        WHERE prescription_status = 'Active' GROUP BY 1, 2 ORDER BY 3 DESC"""),
    'refrigerated': Query('כמה מרשמים יש לתרופות בקירור?', ('קירור', 'מקרר'),
        'ספירת מרשמים לתרופות בקירור לפי מחלקה.',
        """SELECT wardtype, count(*) AS prescriptions FROM query_lab.pharmacy
        WHERE medication_type = 'Fridge' GROUP BY 1 ORDER BY 2 DESC"""),
    'tests': Query('מה נפח בדיקות המעבדה לפי חודש?', ('נפח', 'בדיקות', 'חודש'),
        'ספירת תוצאות לפי חודש וסוג בדיקה.',
        """SELECT date_trunc('month',resultedat)::date AS month, testcode, count(*) AS results
        FROM query_lab.lab GROUP BY 1, 2 ORDER BY 1 DESC, 3 DESC, 2"""),
    'abnormal': Query('אילו תוצאות בדיקה חריגות שכיחות?', ('תוצאות', 'חריגות', 'שכיחות'),
        'ספירת תוצאות חריגות לפי סוג בדיקה וקטגוריה.',
        """SELECT category, testcode, count(*) AS abnormal FROM query_lab.lab
        WHERE isabnormal GROUP BY 1, 2 ORDER BY 3 DESC, 2"""),
    'overdue': Query('איזה ניטור באיחור לפי בדיקה?', ('באיחור', 'בדיקה'),
        'דרישות ניטור באיחור לפי מחלקה וסוג בדיקה.',
        """SELECT wardtype, testcode, count(*) AS overdue FROM query_lab.monitoring
        WHERE monitoring_status = 'Overdue' GROUP BY 1, 2 ORDER BY 3 DESC"""),
}


def route(question):
    normalized = question.strip().lower().rstrip('?')
    for name, report in REPORTS.items():
        if normalized == report.prompt.lower().rstrip('?'):
            return name
    matches = [(sum(word in normalized for word in report.keywords), name) for name, report in REPORTS.items()]
    matches.sort(reverse=True)
    return matches[0][1] if matches[0][0] > 0 and matches[0][0] > matches[1][0] else None


def approved_sql(report):
    return f'SELECT * FROM ({report.sql}) AS report LIMIT 200'
