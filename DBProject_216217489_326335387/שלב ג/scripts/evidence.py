"""Turn measured psql output and fingerprints into submission tables."""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
AUDIT = ROOT / 'audit'
RERUN = ROOT / 'stage_b_rerun'


def table(header, rows):
    def line(fields):
        return '| ' + ' | '.join(str(v).replace('|', r'\|') for v in fields) + ' |'
    return '\n'.join([line(header), line(['---'] * len(header)), *(line(row) for row in rows)])


def blocks(path, limit):
    lines = path.read_text(encoding='utf-8-sig').splitlines()
    for i, rule in enumerate(lines):
        if not re.fullmatch(r'[-+]+', rule) or i == 0:
            continue
        header = [value.strip() for value in lines[i-1].split('|')]
        rows = []
        pos = i + 1
        while pos < len(lines) and not re.fullmatch(r'\(\d+ rows?\)', lines[pos]):
            if lines[pos].strip():
                rows.append([value.strip() for value in lines[pos].split('|')])
            pos += 1
        if pos == len(lines):
            continue
        count = int(re.search(r'\d+', lines[pos])[0])
        time = next((line.removeprefix('Time: ') for line in lines[pos+1:pos+4] if line.startswith('Time: ')), '—')
        title = lines[i-2].strip() if i > 1 else ''
        yield title, header, rows[:limit], count, time


view_sections = ['# פלט המדידות של שלושת המבטים', 'PostgreSQL 16.16, תאריך ייחוס של דוחות ההדגמה 1.12.2026.']
for title, header, rows, count, timing in blocks(AUDIT/'views.log', 10):
    view_sections += [f'## {title}', f'**{count} שורות · {timing}**', table(header, rows)]
(AUDIT/'views_output.md').write_text('\n\n'.join(view_sections)+'\n', encoding='utf8')

labels = ['Q1A','Q1B','Q2A','Q2B','Q3A','Q3B','Q4A','Q4B','Q5','Q6','Q7','Q8']
before = list(blocks(RERUN/'lab_before.log', 5))[:len(labels)]
after = list(blocks(RERUN/'lab_after.log', 5))[:len(labels)]
assert len(before) == len(after) == len(labels)
lab = ['# הרצה חוזרת של שאילתות המעבדה', 'אותו קובץ SQL הורץ מול גיבוי שלב ב׳ ומול הבסיס המשולב. '
       'הנתונים שנוספו משפיעים על עומסים, הזמנות פתוחות ותוצאות חריגות. משכי הריצה הם מדידה יחידה בכל בסיס.',
       table(('שאילתה','שורות לפני','שורות אחרי','זמן לפני','זמן אחרי'),
             [(label, b[3], a[3], b[4], a[4]) for label,b,a in zip(labels,before,after)])]
for label, b, a in zip(labels,before,after):
    lab += [f'## {label}', 'לפני', table(b[1], b[2]), 'אחרי', table(a[1], a[2])]
for name in ('before','after'):
    log = (RERUN/f'lab_{name}.log').read_text(encoding='utf-8-sig')
    rows = [item for item in log.splitlines() if re.fullmatch(r'(DELETE|UPDATE) \d+|ROLLBACK',item)]
    lab += [f'תוצאות DML ({name})', '```text\n'+'\n'.join(rows)+'\n```']
(RERUN/'lab_before_after.md').write_text('\n\n'.join(lab)+'\n', encoding='utf8')

masks = {'pharmacy': ['dispensing','doctor','drawn_from','fridgemed','medication','medwarehouse',
                      'patient','prescription','regularmed','specialmed','ward']}
source = {'public': {}, 'pharmacy': {}}
for line in (AUDIT/'source_measurements.log').read_text(encoding='utf-8-sig').splitlines():
    row = re.fullmatch(r'\s+(public|pharmacy)\.([a-z_]+)\s+\|\s+(\d+)\s*', line)
    if row:
        side, item, quantity = row.groups()
        source[side][item] = int(quantity)
counts = []
for line in (AUDIT/'fingerprint_moriya.txt').read_text(encoding='utf-8-sig').splitlines():
    name, quantity, _ = line.split('|')
    counts.append((name, source['public'].get(name,'—'), source['pharmacy'].get(name,'—'), quantity))
(AUDIT/'counts.md').write_text('# ספירות השחזור והאינטגרציה\n\n' +
    table(('טבלה', 'מעבדה במקור', 'בית מרקחת במקור', 'בסיס משולב'), counts) + '\n', encoding='utf8')

sample_labels = ['S1A','S1B','S2A','S2B','S3A','S3B','S4A','S4B','S5','S6','S7','S8','S9']
samples = list(blocks(RERUN/'pharmacy_after.log', 5))
assert len(samples) == len(sample_labels)
pharmacy = ['# הרצת שאילתות בית המרקחת', 'בוצעה בתוך טרנזקציה. בסופה הורץ ROLLBACK.']
for label, (_, header, rows, count, timing) in zip(sample_labels, samples):
    pharmacy += [f'## {label}', f'{count} שורות · {timing}', table(header, rows)]
mutations = [line for line in (RERUN/'pharmacy_after.log').read_text(encoding='utf-8-sig').splitlines()
             if re.fullmatch(r'(DELETE|UPDATE) \d+|ROLLBACK', line)]
pharmacy += ['## פעולות שינוי', '```text\n'+'\n'.join(mutations)+'\n```']
(RERUN/'pharmacy_output.md').write_text('\n\n'.join(pharmacy)+'\n', encoding='utf8')
