"""Extract the galaxy graph and the results of every Galaxy.sql section into data/*.json.

Usage: python3 extract_data.py <database>
Connection settings come from the usual PG* environment variables.
Every query runs in a read-only transaction.
"""
from pathlib import Path
import json
import subprocess
import sys

HERE = Path(__file__).resolve().parent


def sections(file_name):
    """Yield (name, title, sql) for every '-- @name title' section of an SQL file."""
    name, title, lines = None, None, []
    for line in (HERE / file_name).read_text(encoding='utf-8').splitlines():
        if line.startswith('-- @'):
            if name:
                yield name, title, '\n'.join(lines)
            name, _, title = line[4:].strip().partition(' ')
            lines = []
        elif name:
            lines.append(line)
    if name:
        yield name, title, '\n'.join(lines)


def run_json(database, sql):
    out = subprocess.run(['psql', '-X', '-At', '-q', '-v', 'ON_ERROR_STOP=1', '-d', database,
                          '-c', 'BEGIN READ ONLY', '-c', sql, '-c', 'COMMIT'],
                         check=True, capture_output=True, text=True).stdout
    return json.loads(out.strip())


def main(database):
    out = HERE / 'data'
    out.mkdir(exist_ok=True)

    raw = {}
    for name, _, sql in sections('GalaxyData.sql'):
        raw[name] = run_json(database, sql.strip())
        print(f'{name}: {len(raw[name])} item(s)')

    results = []
    for name, title, sql in sections('Galaxy.sql'):
        body = sql.strip().rstrip(';')
        rows = run_json(database, f'SELECT coalesce(json_agg(q), \'[]\') FROM (\n{body}\n) AS q;')
        results.append({'id': name, 'title': title, 'rows': rows})
        print(f'Galaxy.sql {name}: {len(rows)} row(s)')

    # The page and the SQL must describe the same graph.
    by_world = {r['world']: r['links'] for r in next(s for s in results if s['id'] == 'g7')['rows']}
    for world, count in by_world.items():
        got = sum(1 for link in raw['links'] if link[2] == world)
        assert got == count, (world, got, count)
    alerts = next(r['links'] for r in next(s for s in results if s['id'] == 'g2')['rows']
                  if r['bridge'].startswith('open alerts'))
    assert len(raw['alerts']) == alerts, (len(raw['alerts']), alerts)

    # Links are stored as [node index, node index, world index] against the order of nodes.json.
    index = {node[0]: i for i, node in enumerate(raw['nodes'])}
    worlds = ['lab', 'pharmacy', 'integration']
    raw['links'] = {'worlds': worlds,
                    'links': [[index[a], index[b], worlds.index(w)] for a, b, w in raw['links']]}
    for name, value in raw.items():
        (out / f'{name}.json').write_text(json.dumps(value, ensure_ascii=False, separators=(',', ':')), encoding='utf-8')
    (out / 'sql_results.json').write_text(json.dumps(results, ensure_ascii=False, indent=1), encoding='utf-8')
    print('graph and SQL results agree')


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'hospital_integrated')
