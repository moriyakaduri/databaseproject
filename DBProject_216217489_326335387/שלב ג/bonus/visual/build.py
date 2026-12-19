"""Build explorer/index.html: one offline file with the code, the libraries, the fonts and the data inlined."""
from pathlib import Path
import base64
import json

HERE = Path(__file__).resolve().parent
SRC, VENDOR = HERE / 'src', HERE / 'src' / 'vendor'


def fonts():
    css = []
    for weight in (400, 500, 700):
        for subset, rng in (('hebrew', 'U+0307-0308,U+0590-05FF,U+200C-2010,U+20AA,U+25CC,U+FB1D-FB4F'),
                            ('latin', 'U+0000-00FF,U+0131,U+0152-0153,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+2000-206F,U+20AC,U+2122,U+2191,U+2193,U+2212,U+2215,U+FEFF,U+FFFD')):
            data = base64.b64encode((VENDOR / f'rubik-{subset}-{weight}-normal.woff2').read_bytes()).decode()
            css.append(f"@font-face{{font-family:Rubik;font-weight:{weight};font-display:block;"
                       f"src:url(data:font/woff2;base64,{data}) format('woff2');unicode-range:{rng}}}")
    return '\n'.join(css)


def main():
    data = {p.stem: json.loads(p.read_text(encoding='utf-8')) for p in sorted((HERE / 'data').glob('*.json'))}
    page = (SRC / 'explorer.template.html').read_text(encoding='utf-8')
    for marker, value in (('/*__FONTS__*/', fonts()),
                          ('/*__D3__*/', (VENDOR / 'd3.min.js').read_text(encoding='utf-8')),
                          ('/*__SANKEY__*/', (VENDOR / 'd3-sankey.min.js').read_text(encoding='utf-8')),
                          ('/*__DATA__*/', json.dumps(data, ensure_ascii=False, separators=(',', ':')))):
        assert marker in page, marker
        page = page.replace(marker, value)
    out = HERE / 'explorer'
    out.mkdir(exist_ok=True)
    (out / 'index.html').write_text(page, encoding='utf-8')
    print(f'explorer/index.html: {len(page.encode()) // 1024} KB')


if __name__ == '__main__':
    main()
