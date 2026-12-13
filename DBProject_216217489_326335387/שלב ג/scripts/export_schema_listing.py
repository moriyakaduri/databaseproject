"""Write a readable CREATE TABLE listing of the integrated schema (createTables_integrated.sql).

The listing is read from the catalog of a database built by Integrate.sql; it is documentation,
not the way the database is built. Connection settings come from the usual PG* environment
variables, for example inside the Stage C db container:
    python3 scripts/export_schema_listing.py hospital_integrated createTables_integrated.sql
"""
import json, re, subprocess, sys

PSQL = ["psql", "-X", "-At", "-v", "ON_ERROR_STOP=1", "-d", sys.argv[1]]
OUT = sys.argv[2]

def q(sql):
    return json.loads(subprocess.check_output(PSQL + ["-c", sql]).decode())

cols = q("""select json_agg(x order by tbl, pos) from (
  select c.relname tbl, a.attname col, a.attnum pos, format_type(a.atttypid,a.atttypmod) typ,
         a.attnotnull nn, a.attidentity ident, pg_get_expr(d.adbin,d.adrelid) def
  from pg_class c join pg_namespace n on n.oid=c.relnamespace
  join pg_attribute a on a.attrelid=c.oid and a.attnum>0 and not a.attisdropped
  left join pg_attrdef d on d.adrelid=c.oid and d.adnum=a.attnum
  where n.nspname='public' and c.relkind='r') x""")
cons = q("""select json_agg(x order by tbl, ord, name) from (
  select c.relname tbl, k.conname name, k.contype kind,
         case k.contype when 'p' then 1 when 'u' then 2 when 'c' then 3 else 4 end ord,
         pg_get_constraintdef(k.oid) def, t.relname target
  from pg_constraint k join pg_class c on c.oid=k.conrelid
  join pg_namespace n on n.oid=c.relnamespace left join pg_class t on t.oid=k.confrelid
  where n.nspname='public' and c.relkind='r') x""")
idx = q("""select json_agg(x order by tablename, indexname) from (
  select tablename, indexname, indexdef from pg_indexes i
  where schemaname='public' and not exists (
    select 1 from pg_constraint k where k.conindid = (quote_ident(i.schemaname)||'.'||quote_ident(i.indexname))::regclass)
  and tablename in (select relname from pg_class where relkind='r')) x""")

def typ(t):
    t = re.sub(r"character varying\((\d+)\)", r"varchar(\1)", t)
    t = re.sub(r"^character\((\d+)\)", r"char(\1)", t)
    t = t.replace("timestamp without time zone", "timestamp")
    return t

def expr(e):
    # ((x)::text = ANY (ARRAY[('A'::character varying)::text, ...])) -> x IN ('A', ...)
    def any_repl(m):
        vals = re.findall(r"'([^']*)'::character varying", m.group(2))
        return f"{m.group(1)} IN (" + ", ".join(f"'{v}'" for v in vals) + ")"
    e = re.sub(r"\(\((\w+)\)::text = ANY \(ARRAY\[(.*?)\]\)\)", any_repl, e)
    e = re.sub(r"'(-?\d+)'::integer", r"\1", e)
    e = re.sub(r"\((\w+)\)::text", r"\1", e)
    e = re.sub(r"'([^']*)'::character varying", r"'\1'", e)
    return e

def strip_outer(e):
    # remove redundant wrapping parentheses
    while e.startswith("(") and e.endswith(")"):
        depth = 0
        for i, ch in enumerate(e):
            depth += ch == "("
            depth -= ch == ")"
            if depth == 0 and i < len(e) - 1:
                return e
        e = e[1:-1]
    return e

def condef(c):
    d = c["def"]
    if c["kind"] == "c":
        inner = d[len("CHECK "):]
        return "CHECK (" + strip_outer(expr(inner)) + ")"
    return d.replace("REFERENCES public.", "REFERENCES ")

ORDER = [
    ("ward", "pharmacy"), ("patient", "shared"), ("doctor", "shared"),
    ("labtechnician", "lab"), ("testtype", "lab"), ("activeingredient", "new"),
    ("medwarehouse", "pharmacy"), ("medication", "pharmacy"), ("regularmed", "pharmacy"),
    ("fridgemed", "pharmacy"), ("specialmed", "pharmacy"), ("dispensing", "pharmacy"),
    ("drawn_from", "pharmacy"), ("prescription", "pharmacy"), ("testorder", "lab"),
    ("labtest", "lab"), ("testresult", "lab"), ("labalert", "lab"), ("monitoringrule", "new"),
]
ORIGIN = {
    "lab": "טבלת המעבדה (האגף שלנו, משלבים א׳–ב׳)",
    "pharmacy": "טבלת בית המרקחת (האגף שקיבלנו), הועברה ב־ALTER TABLE ... SET SCHEMA",
    "shared": "ישות משותפת: טבלת המעבדה, שאליה מוזגו הרשומות של בית המרקחת",
    "new": "טבלה חדשה של שלב ג׳ (שכבת הניטור), CREATE TABLE ב־Integrate.sql",
}
ADDED = {
    ("patient", "address"): "נוספה באינטגרציה (מבית המרקחת)",
    ("patient", "wardid"): "נוספה באינטגרציה: קשר Assigned to למחלקה",
    ("doctor", "nationalid"): "נוספה באינטגרציה: תעודת הזהות של רופאי בית המרקחת",
    ("doctor", "email"): "נוספה באינטגרציה (מבית המרקחת)",
    ("prescription", "patientid"): "הוחלפה באינטגרציה: integer שמפנה ל־patient.patientid (במקור varchar(9), תעודת זהות)",
    ("prescription", "doctorid"): "הוחלפה באינטגרציה: integer שמפנה ל־doctor.doctorid (במקור varchar(20), תעודת זהות)",
    ("medication", "ingredientid"): "נוספה באינטגרציה: קשר Contains לחומר פעיל",
    ("testtype", "loinccode"): "נוספה באינטגרציה: קוד LOINC",
    ("testorder", "prescriptioncode"): "נוספה באינטגרציה: קשר Monitors למרשם",
}

by_tbl = {}
for c in cols: by_tbl.setdefault(c["tbl"], []).append(c)
cons_by = {}
for c in cons: cons_by.setdefault(c["tbl"], []).append(c)
idx_by = {}
for i in idx: idx_by.setdefault(i["tablename"], []).append(i)
assert sorted(by_tbl) == sorted(t for t, _ in ORDER), sorted(by_tbl)

lines = []
w = lines.append
w("-- =====================================================================")
w("-- createTables_integrated.sql")
w("-- הסכמה של הבסיס המשולב (DSD לאחר אינטגרציה): 19 טבלאות, לעיון ובדיקה.")
w("--")
w("-- חשוב: הבסיס המשולב לא נבנה מהקובץ הזה. הוא נוצר מהטבלאות ששוחזרו משני")
w("-- הגיבויים, בפקודות ALTER TABLE שב־Integrate.sql, כפי שההוראות דורשות.")
w("-- הקובץ הופק מהקטלוג של הבסיס המשולב אחרי Integrate.sql, כך שכל טבלה,")
w("-- עמודה, טיפוס ואילוץ כאן הם בדיוק מה שקיים בבסיס. שמות האילוצים נשמרו.")
w("-- הקובץ רץ גם על בסיס ריק (הטבלאות מסודרות לפי תלויות המפתחות הזרים).")
w("--")
w("-- סימונים: [מעבדה] טבלה שלנו · [בית מרקחת] טבלה מהאגף שקיבלנו ·")
w("-- [משותפת] ישות שמוזגה · [חדשה] טבלה שנוספה בשלב ג׳.")
w("-- עמודה שנוספה או שונתה באינטגרציה מסומנת בהערה בסוף השורה.")
w("-- לא נכללו כאן שתי טבלאות התיעוד של integration_audit (conflict_log, run_log).")
w("-- =====================================================================")
w("")
labels = {"lab": "[מעבדה]", "pharmacy": "[בית מרקחת]", "shared": "[משותפת]", "new": "[חדשה]"}
for tbl, origin in ORDER:
    w(f"-- {labels[origin]} {tbl}: {ORIGIN[origin]}")
    w(f"CREATE TABLE {tbl} (")
    items = []
    for c in by_tbl[tbl]:
        s = f"{c['col']} {typ(c['typ'])}"
        if c["ident"] == "d": s += " GENERATED BY DEFAULT AS IDENTITY"
        elif c["ident"] == "a": s += " GENERATED ALWAYS AS IDENTITY"
        if c["def"] and not c["ident"]: s += " DEFAULT " + expr(c["def"])
        if c["nn"]: s += " NOT NULL"
        items.append((s, ADDED.get((tbl, c["col"]))))
    for k in cons_by.get(tbl, []):
        items.append((f"CONSTRAINT {k['name']} {condef(k)}", None))
    for i, (s, note) in enumerate(items):
        sep = "," if i < len(items) - 1 else ""
        w(f"    {s}{sep}" + (f"  -- {note}" if note else ""))
    w(");")
    w("")
w("-- =====================================================================")
w("-- אינדקסים שאינם חלק מאילוץ: משלבי ב׳ של שני האגפים ומשלב ג׳")
w("-- (אינדקסים של PRIMARY KEY ו־UNIQUE נוצרים אוטומטית עם האילוץ)")
w("-- =====================================================================")
for tbl, _ in ORDER:
    for i in idx_by.get(tbl, []):
        w(i["indexdef"].replace("ON public.", "ON ").replace(" USING btree", "") + ";")
w("")
open(OUT, "w", encoding="utf-8", newline="\n").write("\n".join(lines))
print("tables", len(ORDER), "columns", len(cols), "constraints", len(cons), "indexes", len(idx))
