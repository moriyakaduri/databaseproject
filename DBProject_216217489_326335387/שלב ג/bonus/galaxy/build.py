"""Build galaxy.html: one offline file with the code, the fonts, the graph and the SQL results inlined.

Usage: python3 build.py
Reads data/*.json (from extract_data.py and layout.py) and the Rubik fonts of the visual bonus.
"""
from pathlib import Path
import base64
import json
import struct

HERE = Path(__file__).resolve().parent
FONTS = HERE.parent / 'visual' / 'src' / 'vendor'   # the same Rubik files as the B12 explorer


def fonts():
    css = []
    for weight in (400, 500, 700):
        for subset, rng in (('hebrew', 'U+0307-0308,U+0590-05FF,U+200C-2010,U+20AA,U+25CC,U+FB1D-FB4F'),
                            ('latin', 'U+0000-00FF,U+0131,U+0152-0153,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+2000-206F,U+20AC,U+2122,U+2191,U+2193,U+2212,U+2215,U+FEFF,U+FFFD')):
            data = base64.b64encode((FONTS / f'rubik-{subset}-{weight}-normal.woff2').read_bytes()).decode()
            css.append(f"@font-face{{font-family:Rubik;font-weight:{weight};font-display:block;"
                       f"src:url(data:font/woff2;base64,{data}) format('woff2');unicode-range:{rng}}}")
    return '\n'.join(css)


def packed(fmt, values):
    return base64.b64encode(struct.pack(f'<{len(values)}{fmt}', *values)).decode()


def g5_text():
    text = (HERE / 'Galaxy.sql').read_text(encoding='utf-8')
    body = text.split('-- @g5', 1)[1].split('-- @g6', 1)[0]
    return '-- Galaxy.sql §G5' + body.rstrip() + '\n'


def main():
    data = HERE / 'data'
    nodes = json.loads((data / 'nodes.json').read_text(encoding='utf-8'))
    graph = json.loads((data / 'links.json').read_text(encoding='utf-8'))
    layout = json.loads((data / 'layout.json').read_text(encoding='utf-8'))
    alerts = json.loads((data / 'alerts.json').read_text(encoding='utf-8'))
    sql = json.loads((data / 'sql_results.json').read_text(encoding='utf-8'))

    kinds = ['patient', 'doctor', 'test type', 'medication', 'ward', 'active ingredient']
    worlds = graph['worlds']
    index = {n[0]: i for i, n in enumerate(nodes)}
    links = graph['links']
    meta = {
        'keys': [n[0] for n in nodes],
        'labels': [n[3] for n in nodes],
        'kinds': kinds, 'worlds': worlds,
        'kind': [kinds.index(n[1]) for n in nodes],
        'world': [worlds.index(n[2]) for n in nodes],
        'gateways': layout['gateways'], 'ingredients': layout['ingredients'],
        'alerts': [[index[p], index[t], index[i], sev] for p, t, i, sev in alerts],
        'sql': sql,
        'g5': g5_text(),
    }
    binary = {
        'pos': packed('h', layout['before'] + layout['after']),
        'la': packed('H', [a for a, _, _ in links]),
        'lb': packed('H', [b for _, b, _ in links]),
        'lw': packed('B', [w for _, _, w in links]),
    }
    page = (HERE / 'src' / 'galaxy.template.html').read_text(encoding='utf-8')
    for marker, value in (('/*__FONTS__*/', fonts()),
                          ('/*__META__*/', json.dumps(meta, ensure_ascii=False, separators=(',', ':'))),
                          ('/*__BIN__*/', json.dumps(binary, separators=(',', ':')))):
        assert page.count(marker) == 1, marker
        page = page.replace(marker, value)
    (HERE / 'galaxy.html').write_text(page, encoding='utf-8')
    print(f'galaxy.html: {len(page.encode()) // 1024} KB')


if __name__ == '__main__':
    main()
