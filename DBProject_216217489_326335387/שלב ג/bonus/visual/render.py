"""Render the static images and the integration movie from explorer/index.html with headless Chrome.

Usage: python3 render.py            # images + movie
       python3 render.py images     # only the PNG images
Needs: playwright (Python) with Chrome, and ffmpeg for the movie.
"""
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
from playwright.sync_api import sync_playwright

HERE = Path(__file__).resolve().parent
PAGE = (HERE / 'explorer' / 'index.html').as_uri()
IMAGES = {'schema': 'schema-map.png', 'sankey': 'monitoring-sankey.png', 'patient': 'patient-360.png',
          'heat-ward': 'heatmap-ward-month.png', 'heat-comp': 'heatmap-compliance.png'}
MOVIE_SECONDS, FPS = 26, 25


def open_view(browser, view, width=1600, height=900):
    page = browser.new_page(viewport={'width': width, 'height': height}, device_scale_factor=1)
    page.goto(f'{PAGE}?static={view}')
    page.wait_for_selector('body[data-ready="1"]')
    page.evaluate('document.fonts.ready')
    return page


def images(browser, out):
    for view, name in IMAGES.items():
        page = open_view(browser, view)
        page.locator(f'#{view}-svg').screenshot(path=str(out / name))
        page.close()
        print('wrote', name)
    page = open_view(browser, 'movie')
    for t, name in ((24.2, 'integration-final.png'), (17.4, 'integration-step5.png')):
        page.evaluate(f'setMovieTime({t})')
        page.locator('#movie-svg').screenshot(path=str(out / name))
        print('wrote', name)
    page.close()


def movie(browser, out):
    frames = Path(tempfile.mkdtemp())
    page = open_view(browser, 'movie', 1280, 720)
    total = MOVIE_SECONDS * FPS
    for i in range(total + FPS):                       # one extra second on the last frame
        page.evaluate(f'setMovieTime({min(i / FPS, MOVIE_SECONDS - 0.01)})')
        page.locator('#movie-svg').screenshot(path=str(frames / f'f{i:04d}.jpg'), type='jpeg', quality=92)
    page.close()
    mp4, gif = out / 'integration-movie.mp4', out / 'integration-movie.gif'
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-framerate', str(FPS), '-i', str(frames / 'f%04d.jpg'),
                    '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '23', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', str(mp4)], check=True)
    palette = frames / 'palette.png'
    vf = 'fps=10,scale=960:-1:flags=lanczos'
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', str(mp4), '-vf', f'{vf},palettegen=max_colors=96:stats_mode=diff', str(palette)], check=True)
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', str(mp4), '-i', str(palette),
                    '-lavfi', f'{vf}[x];[x][1:v]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle', str(gif)], check=True)
    shutil.rmtree(frames)
    print('wrote', mp4.name, mp4.stat().st_size // 1024, 'KB;', gif.name, gif.stat().st_size // 1024, 'KB')


def main():
    out = HERE / 'images'
    out.mkdir(exist_ok=True)
    with sync_playwright() as p:
        browser = p.chromium.launch(channel='chrome')
        images(browser, out)
        if 'images' not in sys.argv[1:]:
            movie(browser, out)
        browser.close()


if __name__ == '__main__':
    main()
