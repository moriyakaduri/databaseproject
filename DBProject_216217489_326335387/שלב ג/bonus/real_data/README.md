# מקורות ייחוס ציבוריים

נמשכו ואומתו 28 מזהי RxCUI ו־20 קודי LOINC מול ממשקי NLM. תוויות openFDA סיפקו קטעים הקשריים לתשע מתוך 13 תרופות שנבדקו. ריבוי סיווגי ATC נשמר בטבלה. כשהממשק החזיר כמה סיווגים, הקוד ב־activeingredient נשאר ריק.

[28 החומרים וסיווגי ATC](drugs.csv) · [20 בדיקות LOINC](tests.csv) · [קטעי תוויות](labels.csv) · [כתובות, זמנים וטביעות SHA-256](manifest.json).

`fetch_reference_data.py` מרענן את התיעוד ממקורות פתוחים. צינור השחזור קורא את [RealReferenceData.sql](RealReferenceData.sql) מהמאגר ועובד גם ללא רשת. ערכי הניטור ומרווחי הזמן הוגדרו לצורך ההדגמה. הקוד אינו מסיק חלונות קליניים מתוויות.

מקורות: [NLM RxNorm](https://rxnav.nlm.nih.gov/RxNormAPIs.html) · [NLM RxClass](https://rxnav.nlm.nih.gov/RxClassAPIs.html) · [NLM Clinical Tables](https://clinicaltables.nlm.nih.gov/) · [openFDA Drug Label](https://open.fda.gov/apis/drug/label/).
