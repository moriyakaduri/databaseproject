"""בונוס 6: שולח לטלגרם את ההודעות שמחכות בטבלה telegram_outbox."""
import json
import os
import time
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen

import psycopg

# הסיסמאות והמפתח של הבוט מגיעים מקובץ ה-env, והם לא כתובים בקוד
TOKEN = os.environ['TELEGRAM_BOT_TOKEN']
CHAT_ID = os.environ['TELEGRAM_CHAT_ID']
API = os.getenv('TELEGRAM_API', 'https://api.telegram.org')


def send(text):
    """שולח הודעה אחת ומחזיר True רק אם טלגרם אישר שקיבל אותה."""
    body = json.dumps({'chat_id': CHAT_ID, 'text': text}).encode()
    request = Request(f'{API}/bot{TOKEN}/sendMessage', data=body,
                      headers={'Content-Type': 'application/json'})
    try:
        with urlopen(request, timeout=10) as response:
            return json.load(response)['ok']
    except HTTPError as error:
        # טלגרם מסביר מה הבעיה, למשל שהמפתח לא נכון
        print('Telegram refused:', json.load(error).get('description'))
    except URLError as error:
        print('No connection to Telegram:', error.reason)
    return False


def send_next(conn):
    """לוקח את ההודעה הראשונה שמחכה, שולח אותה ומסמן שנשלחה."""
    with conn.transaction():
        row = conn.execute("""
            SELECT messageid, alertid, messagetext FROM telegram_outbox
            WHERE status = 'Waiting' ORDER BY messageid LIMIT 1
            FOR UPDATE SKIP LOCKED""").fetchone()
        if row is None or not send(row[2]):
            return False
        conn.execute("""UPDATE telegram_outbox SET status = 'Sent', sentat = CURRENT_TIMESTAMP
                        WHERE messageid = %s""", (row[0],))
        print(f'Alert {row[1]} was sent to Telegram', flush=True)
        return True


def main():
    # פרטי החיבור למסד מגיעים ממשתני הסביבה PGHOST, PGUSER וכו'
    with psycopg.connect(autocommit=True) as conn:
        print(f'Connected to {conn.info.dbname}, waiting for alerts', flush=True)
        while True:
            if not send_next(conn):
                time.sleep(3)


if __name__ == '__main__':
    main()
