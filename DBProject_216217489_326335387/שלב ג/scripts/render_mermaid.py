"""Render Mermaid diagrams (.mmd) to PNG images for the README.

Usage: python3 render_mermaid.py <mermaid.min.js> <diagram.mmd> [<diagram.mmd> ...]
Each PNG is written next to its .mmd file. Needs Playwright with Chrome; mermaid.min.js comes
from `npm install mermaid@11`. The Hebrew labels use the Rubik font of the visual bonus.

Why images: GitHub draws Mermaid blocks in frames that load after the page. In the long root
README they kept reloading after a jump to a section, the page height changed and the page
jumped. A plain image loads once.
"""
from pathlib import Path
import base64
import json
import sys

from playwright.sync_api import sync_playwright

FONTS = Path(__file__).resolve().parents[1] / 'bonus' / 'visual' / 'src' / 'vendor'


def font_css():
    css = []
    for weight in (400, 500, 700):
        for subset in ('hebrew', 'latin'):
            data = base64.b64encode((FONTS / f'rubik-{subset}-{weight}-normal.woff2').read_bytes()).decode()
            css.append(f"@font-face{{font-family:Rubik;font-weight:{weight};"
                       f"src:url(data:font/woff2;base64,{data}) format('woff2')}}")
    return '\n'.join(css)


def main(mermaid_js, sources):
    page_html = f"""<!DOCTYPE html><html><head><meta charset="utf-8"><style>{font_css()}
      body {{ margin:0; background:#ffffff; font-family:Rubik, sans-serif; }}
      #out {{ display:inline-block; padding:24px; background:#ffffff; }}
    </style></head><body><div id="out"></div></body></html>"""
    with sync_playwright() as p:
        browser = p.chromium.launch(channel='chrome')
        page = browser.new_page(device_scale_factor=2, viewport={'width': 1600, 'height': 1200})
        page.set_content(page_html)
        page.add_script_tag(path=mermaid_js)
        page.evaluate("""async () => {
            await document.fonts.load('400 16px Rubik'); await document.fonts.load('700 16px Rubik');
            mermaid.initialize({startOnLoad:false, theme:'default', fontFamily:'Rubik, sans-serif',
                                flowchart:{htmlLabels:true}, securityLevel:'strict'});
        }""")
        for src in sources:
            src = Path(src)
            code = src.read_text(encoding='utf-8')
            page.evaluate("""async (code) => {
                const {svg} = await mermaid.render('d' + Date.now(), code);
                document.getElementById('out').innerHTML = svg;
                const el = document.querySelector('#out svg'), vb = el.viewBox.baseVal;
                el.style.maxWidth = 'none';
                el.style.width = vb.width + 'px';
                el.style.height = vb.height + 'px';
            }""", code)
            out = src.with_suffix('.png')
            page.locator('#out').screenshot(path=str(out))
            print(out)
        browser.close()


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2:])
