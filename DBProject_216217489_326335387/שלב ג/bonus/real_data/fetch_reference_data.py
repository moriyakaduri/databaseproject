"""Refresh public drug and laboratory references; the core rebuild is offline."""
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone
from hashlib import sha256
import csv
import json
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.parse import urlencode
from urllib.request import Request, urlopen

ROOT = Path(__file__).resolve().parent
RXNORM = 'https://rxnav.nlm.nih.gov/REST'
LOINC = 'https://clinicaltables.nlm.nih.gov/api/loinc_items/v3/search'
FDA = 'https://api.fda.gov/drug/label.json'
CODES = {
    'GLU':'2345-7','HGB':'718-7','WBC':'6690-2','PLT':'777-3','CREA':'2160-0','NA':'2951-2',
    'K':'2823-3','CA':'17861-6','ALT':'1742-6','AST':'1920-8','CRP':'1988-5','CHOL':'2093-3',
    'HDL':'2085-9','LDL':'13457-7','TRIG':'2571-8','TSH':'3016-3','VITD':'62292-8','HBA1C':'4548-4',
    'UCULT':'630-4','BTYPE':'882-1',
}
NAMES = ('acetaminophen','adalimumab','amlodipine','amoxicillin','aspirin','calcitonin','cetirizine',
         'diazepam','epinephrine','fentanyl','hepatitis b vaccine','ibuprofen','infliximab',
         'insulin glargine','ketamine','loratadine','lorazepam','metamizole','metformin','methadone',
         'methylphenidate','morphine','omeprazole','oxycodone','pantoprazole','semaglutide',
         'simvastatin','trastuzumab')
FDA_NAMES = ('metformin','insulin glargine','semaglutide','simvastatin','ibuprofen','aspirin',
             'acetaminophen','adalimumab','infliximab','amoxicillin','metamizole','calcitonin','epinephrine')


def main():
    raw = ROOT / 'raw'
    raw.mkdir(exist_ok=True)
    manifest = []
    evidence = {}

    def get(filename, base, params):
        url = base + '?' + urlencode(params)
        record = {'url': url, 'retrieved_at': datetime.now(timezone.utc).isoformat(), 'file': f'raw/{filename}.json'}
        path = raw / f'{filename}.json'
        try:
            with urlopen(Request(url, headers={'User-Agent':'Stage-C-Database-Course'}), timeout=20) as response:
                blob = response.read()
                record['status'] = response.status
        except HTTPError as error:
            blob = error.read()
            record['status'] = error.code
        except (URLError, TimeoutError) as error:
            record.update(error=str(error), file=None)
            manifest.append(record)
            return {}
        path.write_bytes(blob)
        record['sha256'] = sha256(blob).hexdigest()
        manifest.append(record)
        try:
            return json.loads(blob)
        except ValueError:
            return {}

    def drug(name):
        stem = name.replace(' ', '_')
        match = get(f'rx_{stem}', RXNORM + '/rxcui.json', {'name': 'dipyrone' if name == 'metamizole' else name})
        identifiers = (match.get('idGroup', {}) or {}).get('rxnormId', [])
        identifier = identifiers[0] if len(identifiers) == 1 else ''
        classes = {}
        if identifier:
            groups = get(f'atc_{stem}', RXNORM + '/rxclass/class/byRxcui.json',
                         {'rxcui': identifier, 'relaSource':'ATC'})
            for item in (groups.get('rxclassDrugInfoList', {}) or {}).get('rxclassDrugInfo', []):
                if str(item.get('minConcept', {}).get('rxcui')) == identifier:
                    category = item.get('rxclassMinConceptItem', {})
                    if category.get('classId'):
                        classes[category['classId']] = category.get('className', '')
        return name, identifier, classes

    def loinc(item):
        local, code = item
        response = get(f'loinc_{local}', LOINC, {'terms': code, 'df':'LOINC_NUM,LONG_COMMON_NAME'})
        candidates = response[3] if isinstance(response, list) and len(response) >= 4 else []
        exact = next((label for returned_code, label in candidates if returned_code == code), '')
        return local, code, exact

    def fda(name):
        data = get('fda_' + name.replace(' ', '_'), FDA,
                   {'search': f'openfda.generic_name:"{name}"', 'limit':1})
        rows = data.get('results', [])
        for key in ('laboratory_tests','warnings_and_cautions','precautions'):
            if rows and rows[0].get(key):
                text = ' '.join(rows[0][key][0].split())[:180]
                return name, key, text
        return name, '', ''

    with ThreadPoolExecutor(max_workers=8) as pool:
        drugs = list(pool.map(drug, NAMES))
        labs = list(pool.map(loinc, CODES.items()))
        labels = list(pool.map(fda, FDA_NAMES))
    (ROOT/'manifest.json').write_text(json.dumps(sorted(manifest, key=lambda row: row['url']), indent=2)+'\n', encoding='utf8')

    def literal(value):
        return "'" + str(value).replace("'", "''") + "'" if value else 'NULL'

    statements = ['-- Optional, verified public identifiers. A single ATC class is chosen only when unambiguous.', 'BEGIN;']
    for name, identifier, classes in drugs:
        if identifier:
            code = next(iter(classes)) if len(classes) == 1 else ''
            statements.append(
                f"UPDATE activeingredient SET rxcui={literal(identifier)}, atccode={literal(code)}, "
                f"atcclassname={literal(classes.get(code))} WHERE ingredientname={literal(name)};"
            )
    for local, code, label in labs:
        if label:
            statements.append(f"UPDATE testtype SET loinccode={literal(code)} WHERE testcode={literal(local)};")
    statements.append('COMMIT;')
    (ROOT/'RealReferenceData.sql').write_text('\n'.join(statements)+'\n', encoding='utf8')
    for name, header, rows in (
        ('drugs.csv', ('Ingredient','RxCUI','ATC matches'), ((n,i,'; '.join(f'{k} {v}' for k,v in sorted(c.items()))) for n,i,c in drugs)),
        ('tests.csv', ('Local code','Candidate LOINC','Exact result'), labs),
        ('labels.csv', ('Generic name','FDA field','Excerpt'), labels),
    ):
        with (ROOT/name).open('w', encoding='utf-8', newline='') as stream:
            writer = csv.writer(stream)
            writer.writerow(header)
            writer.writerows(rows)
    print(f"RxCUIs {sum(bool(i) for _,i,_ in drugs)}/{len(drugs)}; "
          f"LOINC exact results {sum(bool(t) for _,_,t in labs)}/{len(labs)}; "
          f"FDA excerpts {sum(bool(text) for _,_,text in labels)}/{len(labels)}.")


if __name__ == '__main__':
    main()
