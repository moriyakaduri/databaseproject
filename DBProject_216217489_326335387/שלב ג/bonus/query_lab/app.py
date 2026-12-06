import json
import os
from time import perf_counter
from urllib.request import Request, urlopen

import psycopg
import streamlit as st

from templates import REPORTS, approved_sql, route


def select_report(question):
    key, model = os.getenv('GEMINI_API_KEY'), os.getenv('GEMINI_MODEL')
    if not (key and model):
        return route(question), 'לא מקוון'
    options = {identifier: report.prompt for identifier, report in REPORTS.items()}
    prompt = ("Choose a read-only report ID for the question or return null. Return JSON only. "
              "Candidate IDs and purposes: " + json.dumps(options, ensure_ascii=False) + "\nQuestion: " + question)
    message = {'contents': [{'parts': [{'text': prompt}]}], 'generationConfig': {'responseMimeType': 'application/json'}}
    request = Request(f'https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent',
                      data=json.dumps(message).encode(),
                      headers={'Content-Type':'application/json', 'x-goog-api-key': key}, method='POST')
    try:
        with urlopen(request, timeout=7) as response:
            payload = json.load(response)
        selected = json.loads(payload['candidates'][0]['content']['parts'][0]['text'])
        return (selected if isinstance(selected, str) and selected in REPORTS else None), 'Gemini'
    except (OSError, ValueError, KeyError, IndexError):
        return route(question), 'לא מקוון'


st.title('מעבדת שאילתות')
st.caption('השאילתות פועלות על תצוגות ההדגמה. במצב Gemini טקסט השאלה נשלח לשירות; השתמשו בשאלות מצרפיות ללא פרטים אישיים.')
choice = st.selectbox('שאלה לדוגמה', [report.prompt for report in REPORTS.values()])
question = st.text_input('שאלו בעברית', value=choice, max_chars=400)
if st.button('הרצה'):
    identifier, mode = select_report(question)
    if identifier is None:
        st.warning('לא נמצאה התאמה חד־משמעית. בחרו שאלה לדוגמה.')
        st.stop()
    report = REPORTS[identifier]
    sql = approved_sql(report)
    st.write(report.explanation)
    st.caption(f'מצב {mode}')
    st.code(sql, language='sql')
    try:
        with psycopg.connect(host=os.getenv('PGHOST','db'), port=os.getenv('PGPORT','5432'),
                             dbname='hospital_integrated', user='query_lab_reader',
                             password=os.environ['QUERY_LAB_PASSWORD'], connect_timeout=5) as conn:
            conn.read_only = True
            started = perf_counter()
            with conn.cursor() as cursor:
                cursor.execute(sql)
                rows = [dict(zip([column.name for column in cursor.description], row)) for row in cursor]
                elapsed = (perf_counter() - started) * 1000
                cursor.execute('EXPLAIN ' + sql)
                plan = '\n'.join(row[0] for row in cursor)
        st.dataframe(rows)
        st.caption(f'{len(rows)} שורות · {elapsed:.1f} ms')
        with st.expander('EXPLAIN'):
            st.code(plan)
    except (psycopg.Error, KeyError):
        st.error('לא ניתן להריץ את הדוח. בדקו את החיבור והרשאות Query Lab.')
