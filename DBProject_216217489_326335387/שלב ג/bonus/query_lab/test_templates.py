import unittest
from templates import REPORTS, approved_sql, route


class TemplateTests(unittest.TestCase):
    def test_sample_prompts(self):
        for name, report in REPORTS.items():
            with self.subTest(name=name):
                self.assertEqual(route(report.prompt), name)
                self.assertTrue(approved_sql(report).endswith('LIMIT 200'))

    def test_free_text(self):
        self.assertEqual(route('תרופות שדורשות קירור'), 'refrigerated')
        self.assertEqual(route('מלאי נמוך מהסף'), 'low_stock')

    def test_unmatched_deletion_request(self):
        self.assertIsNone(route('מחק את כל הרשומות'))


if __name__ == '__main__':
    unittest.main()
