"""Verify that relative Markdown link targets exist."""
from pathlib import Path
import re
from urllib.parse import unquote, urlsplit

stage = Path(__file__).resolve().parents[1]
files = [*stage.rglob('*.md'), stage.parents[1] / 'README.md']
issues = []
count = 0
for file in files:
    if 'build' in file.relative_to(stage).parts if file.is_relative_to(stage) else False:
        continue
    for target in re.findall(r'\]\(([^()]+)\)', file.read_text(encoding='utf-8-sig')):
        link = urlsplit(target)
        if link.scheme or not link.path:
            continue
        count += 1
        if not (file.parent / unquote(link.path)).exists():
            issues.append((file.name, target))
for name, target in issues:
    print(f'Missing: {name} -> {target}')
print(f'{count} local targets checked; {len(issues)} missing.')
raise SystemExit(bool(issues))
