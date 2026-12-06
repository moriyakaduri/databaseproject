import unittest
from reverse_engineer import model_catalog


def schema(entities, links=(), unique=()):
    cols, keys = [], []
    for table, pk, attributes in entities:
        for name in dict.fromkeys([*pk, *attributes]):
            cols.append(dict(tablename=table, name=name, type='integer', required=name in pk))
        keys.append(dict(tablename=table, kind='p', columns=pk))
    for table, src, target, dst in links:
        keys.append(dict(tablename=table, kind='f', name=f'{table}_{src[0]}_fkey', columns=src,
                         target=target, target_columns=dst))
    for table, key in unique:
        keys.append(dict(tablename=table, kind='u', columns=key))
    return model_catalog(dict(columns=cols, keys=keys))


class Rules(unittest.TestCase):
    base = ('parent', ['id'], [])

    def test_strong(self):
        _, entities, _, _ = schema([self.base])
        self.assertEqual(entities['parent']['rule'], 'R1')

    def test_subtype(self):
        _, entities, _, hierarchies = schema([self.base, ('child',['id'],['value'])],
                                             [('child',['id'],'parent',['id'])])
        self.assertEqual(entities['child']['rule'], 'R2')
        self.assertEqual(hierarchies['parent'], ['child'])

    def test_association(self):
        _, entities, rels, _ = schema([self.base, ('other',['id'],[]), ('join',['l','r'],['quantity'])],
                                      [('join',['l'],'parent',['id']),('join',['r'],'other',['id'])])
        self.assertEqual(entities['join']['rule'], 'R3')
        self.assertEqual(len(rels[0]['ends']), 2)

    def test_weak(self):
        _, entities, _, _ = schema([self.base, ('child',['owner','index'],['value'])],
                                   [('child',['owner'],'parent',['id'])])
        self.assertEqual(entities['child']['rule'], 'R4')

    def test_multivalued(self):
        _, entities, _, _ = schema([self.base, ('child',['owner','value'],[])],
                                   [('child',['owner'],'parent',['id'])])
        self.assertEqual(entities['child']['rule'], 'R5')

    def test_unique_fk(self):
        _, _, rels, _ = schema([self.base, ('child',['id'],['owner'])],
                               [('child',['owner'],'parent',['id'])], [('child',['owner'])])
        self.assertEqual([end['max'] for end in rels[0]['ends']], ['one','one'])
        self.assertEqual(rels[0]['ends'][1]['min'], 0)


if __name__ == '__main__':
    unittest.main()
