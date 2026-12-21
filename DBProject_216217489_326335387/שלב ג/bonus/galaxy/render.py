"""Render the galaxy movie and the still images from galaxy.html.

Usage: python3 render.py
Needs Playwright with Chrome and ffmpeg. The page draws every frame itself (window.__film),
so the movie is the same on every machine.
"""
from pathlib import Path
import base64
import subprocess
import tempfile

from playwright.sync_api import sync_playwright

HERE = Path(__file__).resolve().parent
IMAGES = HERE / 'images'
W, H, FPS = 960, 540, 25

STILLS = {
    'galaxy-before': {'view': {'t': 0, 'yaw': -0.45, 'pitch': 0.3, 'zoom': 1.15},
                      'caption': ['לפני האינטגרציה: שני עולמות נפרדים',
                                  '0 מטופלים משותפים · 0 רופאים משותפים · אין אף מסלול בין העולמות']},
    'galaxy-after': {'view': {'t': 1, 'yaw': -0.45, 'pitch': 0.3, 'zoom': 1.15, 'alerts': True}, 'time': 5,
                     'caption': ['אחרי: גלקסיה אחת',
                                 '13 בדיקות־שער · 28 חומרים פעילים · 3,464 קשרים חדשים · 725 התראות זורמות']},
    'galaxy-path': {'view': {'t': 1, 'yaw': -0.6, 'pitch': 0.25, 'zoom': 1.2, 'alerts': False},
                    'path': ['P:17', 'M:1201'],
                    'caption': ['המסלול הקצר ביותר, ב-SQL עם WITH RECURSIVE',
                                'Uri Cohen → CA Calcium → calcitonin → Calcitonin 2 · בדיוק כמו Galaxy.sql §G5']},
}


def save(data_url, path):
    path.write_bytes(base64.b64decode(data_url.split(',', 1)[1]))


def main():
    IMAGES.mkdir(exist_ok=True)
    with sync_playwright() as p, tempfile.TemporaryDirectory() as tmp:
        browser = p.chromium.launch(channel='chrome')
        page = browser.new_page(viewport={'width': 1400, 'height': 820})
        errors = []
        page.on('pageerror', lambda e: errors.append(str(e)))
        page.goto((HERE / 'galaxy.html').as_uri())
        page.wait_for_timeout(1500)
        page.screenshot(path=str(IMAGES / 'galaxy-page.png'))

        # Check the page's path finder against the SQL result of §G5.
        assert page.evaluate("() => window.__shortestPath('P:17', 'M:1201', true).join(' ')") == 'P:17 T:8 I:6 M:1201'
        assert page.evaluate("() => window.__shortestPath('P:17', 'M:1201', false)") is None

        for name, state in STILLS.items():
            save(page.evaluate('([s, w, h]) => window.__still(s, w, h)', [state, W, H]), IMAGES / f'{name}.png')

        frames = Path(tmp)
        total = int(page.evaluate('() => window.__filmLength') * FPS)
        for f in range(total):
            save(page.evaluate('([s, w, h]) => window.__film(s, w, h)', [f / FPS, W, H]), frames / f'{f:04d}.jpg')
        browser.close()
        assert not errors, errors

        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-framerate', str(FPS), '-i', str(frames / '%04d.jpg'),
                        '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '22', '-pix_fmt', 'yuv420p',
                        '-movflags', '+faststart', str(IMAGES / 'galaxy-movie.mp4')], check=True)
        palette = frames / 'palette.png'
        scale = 'fps=10,scale=640:-1:flags=lanczos'
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-framerate', str(FPS), '-i', str(frames / '%04d.jpg'),
                        '-vf', f'{scale},palettegen=max_colors=96:stats_mode=diff', str(palette)], check=True)
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-framerate', str(FPS), '-i', str(frames / '%04d.jpg'),
                        '-i', str(palette), '-lavfi',
                        f'{scale}[v];[v][1:v]paletteuse=dither=bayer:bayer_scale=5:diff_mode=rectangle',
                        str(IMAGES / 'galaxy-movie.gif')], check=True)
    for f in sorted(IMAGES.iterdir()):
        print(f'{f.name}: {f.stat().st_size // 1024} KB')


if __name__ == '__main__':
    main()
