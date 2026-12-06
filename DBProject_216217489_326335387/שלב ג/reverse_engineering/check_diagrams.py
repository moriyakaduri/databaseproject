"""Compare generated DSD table, column, PK and FK data to PostgreSQL snapshots."""
from collections import Counter
import json
from pathlib import Path

from reverse_engineer import index_catalog, column_type, uid

root = Path(__file__).resolve().parents[1]
for case in ('pharmacy', 'lab', 'integrated'):
    model_name = f'{case}-DSD'
    folder = root / ('reverse_engineering/lab' if case == 'lab' else 'diagrams')
    catalog = json.loads((root / f'reverse_engineering/catalog_{case}.json').read_text(encoding='utf-8-sig'))
    expected = index_catalog(catalog)
    diagram = json.loads((folder / f'{model_name}.erdplus').read_text(encoding='utf-8'))['data']
    by_name = {x['data']['label'].lower(): x for x in diagram['nodes']}
    assert expected.keys() == by_name.keys()
    by_id = {item['id']: name for name, item in by_name.items()}
    key_targets = {'fk_' + uid(model_name, table, col['name']): col['name']
                   for table, info in expected.items() for col in info['columns']}
    observed = Counter()
    for table, columns in expected.items():
        found = by_name[table]['data']['columns']
        assert [c['name'] for c in found] == [c['name'] for c in columns['columns']], table
        for exact, actual in zip(columns['columns'], found):
            assert actual['isPrimaryKey'] == (exact['name'] in columns['pk']), exact
            assert actual['isOptional'] == (not exact['required']), exact
            assert {key: actual[key] for key in column_type(exact['type'])} == column_type(exact['type']), exact
    for edge in diagram['edges']:
        refs = edge['data']['foreignKeyProps']['columns']
        observed[by_id[edge['target']], tuple(ref['name'] for ref in refs),
                 by_id[edge['source']], tuple(key_targets[ref['id']] for ref in refs)] += 1
    expected_fks = Counter((table, tuple(key['columns']), key['target'], tuple(key['target_columns']))
                           for table, info in expected.items() for key in info['fks'])
    assert expected_fks == observed, expected_fks - observed
    print(f'PASS {case} DSD: {len(expected)} tables, {sum(len(t["columns"]) for t in expected.values())} columns, '
          f'{sum(observed.values())} foreign keys.')
