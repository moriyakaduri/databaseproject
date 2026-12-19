"""Run every query in VisualData.sql and save its JSON under data/.

Usage: python3 extract_data.py <database>
Connection settings come from the usual PG* environment variables.
"""
from pathlib import Path
import json
import subprocess
import sys

HERE = Path(__file__).resolve().parent


def queries():
    name, lines = None, []
    for line in (HERE / 'VisualData.sql').read_text(encoding='utf-8').splitlines():
        if line.startswith('-- @'):
            if name:
                yield name, '\n'.join(lines)
            name, lines = line[4:].strip(), []
        elif name:
            lines.append(line)
    if name:
        yield name, '\n'.join(lines)


def main(database):
    out = HERE / 'data'
    out.mkdir(exist_ok=True)
    for name, sql in queries():
        text = subprocess.run(['psql', '-X', '-At', '-v', 'ON_ERROR_STOP=1', '-d', database, '-c', sql],
                              check=True, capture_output=True, text=True).stdout
        data = json.loads(text)
        (out / f'{name}.json').write_text(json.dumps(data, ensure_ascii=False, indent=1), encoding='utf-8')
        print(f'{name}: {len(data)} item(s)')


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'hospital_integrated')
