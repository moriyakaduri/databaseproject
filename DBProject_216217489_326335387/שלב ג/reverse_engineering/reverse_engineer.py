"""Build database diagrams from a PostgreSQL catalog JSON snapshot."""
from argparse import ArgumentParser
from collections import defaultdict
from html import escape
import json
from pathlib import Path
import re
from uuid import NAMESPACE_URL, uuid5


def uid(*parts):
    return str(uuid5(NAMESPACE_URL, "hospital-stage-c/" + "/".join(map(str, parts))))


def index_catalog(catalog):
    tables = defaultdict(lambda: {"columns": [], "pk": [], "fks": [], "unique": []})
    for col in catalog["columns"]:
        tables[col["tablename"]]["columns"].append(col)
    for key in catalog["keys"]:
        table = tables[key["tablename"]]
        if key["kind"] == "p":
            table["pk"] = key["columns"]
        elif key["kind"] == "u":
            table["unique"].append(key["columns"])
        elif key["kind"] == "f":
            table["fks"].append(key)
    return dict(tables)


def classify(name, table, tables):
    pk, fks = set(table["pk"]), table["fks"]
    fields = {col["name"] for col in table["columns"]}
    pk_fks = [key for key in fks if set(key["columns"]) <= pk]
    if len(fks) == 1 and pk_fks and set(fks[0]["columns"]) == pk:
        key = fks[0]
        parent = tables.get(key["target"])
        child_types = {col["name"]: col["type"] for col in table["columns"]}
        parent_types = {col["name"]: col["type"] for col in parent["columns"]} if parent else {}
        if parent and key["target_columns"] == parent["pk"] and all(
            child_types[child] == parent_types[base]
            for child, base in zip(key["columns"], key["target_columns"])
        ):
            return "R2", "subtype"
    fk_fields = {col for key in pk_fks for col in key["columns"]}
    if len(pk_fks) >= 2 and len(pk_fks) == len(fks) and fk_fields == pk and sum(
        len(key["columns"]) for key in pk_fks
    ) == len(pk):
        return "R3", "association"
    if len(fks) == 1 and pk_fks and len(fields - fk_fields) == 1 and fields == pk:
        return "R5", "multivalued candidate"
    if len(pk_fks) == 1 and pk - fk_fields:
        return "R4", "weak candidate"
    return ("R1", "entity") if not pk_fks else ("review", "entity")


LABELS = {
    ("patient", "wardid"): "Assigned to",
    ("medication", "inventoryid"): "Stocked in",
    ("medication", "ingredientid"): "Contains",
    ("prescription", "patientid"): "Prescribed to",
    ("prescription", "doctorid"): "Issued by",
    ("prescription", "medicationcode"): "Orders drug",
    ("prescription", "dispenseid"): "Fulfilled by",
    ("testorder", "patientid"): "Requested for",
    ("testorder", "doctorid"): "Requested by",
    ("testorder", "prescriptioncode"): "Monitors",
    ("labtest", "orderid"): "Belongs to",
    ("labtest", "technicianid"): "Performed by",
    ("labtest", "testtypeid"): "Classified as",
    ("testresult", "labtestid"): "Reports on",
    ("labalert", "resultid"): "Flags",
}


def model_catalog(catalog):
    tables = index_catalog(catalog)
    entities, relations, hierarchies = {}, [], defaultdict(list)
    for name, table in tables.items():
        rule, kind = classify(name, table, tables)
        entities[name] = {"rule": rule, "kind": kind}
        if rule == "R2":
            hierarchies[table["fks"][0]["target"]].append(name)
        elif rule == "R3" and len(table["fks"]) == 2:
            relations.append({"name": name, "link": name, "ends": [
                {"table": key["target"], "min": 0, "max": "many"} for key in table["fks"]
            ], "keys": table["fks"]})
        else:
            required = {col["name"] for col in table["columns"] if col["required"]}
            for key in table["fks"]:
                cols = set(key["columns"])
                unique = any(0 < len(constraint) and set(constraint) <= cols
                             for constraint in [table["pk"], *table["unique"]])
                relations.append({
                    "name": LABELS.get((name, key["columns"][0]), key["name"]),
                    "ends": [
                        {"table": name, "min": 0, "max": "one" if unique else "many"},
                        {"table": key["target"], "min": int(cols <= required), "max": "one"},
                    ], "keys": [key],
                })
    return tables, entities, relations, hierarchies


def point(x, y):
    return {"x": x, "y": y}


def make_node(id_, type_, x, y, **data):
    return {"id": id_, "type": type_, "position": point(x, y),
            "data": {"isConnectable": False, "isSelected": False, **data}}


def make_document(kind, name, nodes, edges):
    return {"diagramType": kind, "name": name, "folder": None, "id": uid(name),
            "updatedAtTimestamp": 1796515200000,
            "data": {"nodes": nodes, "edges": edges, "viewport": {"x": 0, "y": 0, "zoom": 0.55}}}


def column_type(sql):
    match = re.fullmatch(r"character varying\((\d+)\)", sql)
    if match:
        return {"type": "VARCHAR(n)", "size": match[1]}
    if sql in {"integer", "date"}:
        return {"type": {"integer": "INT", "date": "DATE"}[sql]}
    return {"type": "Custom", "size": sql.upper()}


def dsd_document(name, tables, layout):
    nodes, edges = {}, []
    for table, details in tables.items():
        cols = [
            {"id": uid(name, table, col["name"]), "name": col["name"],
             "position": index, **column_type(col["type"]), "isPrimaryKey": col["name"] in details["pk"],
             "isUnique": [col["name"]] in details["unique"], "isOptional": not col["required"]}
            for index, col in enumerate(details["columns"])
        ]
        nodes[table] = make_node(uid(name, table), "Table", *layout[table], label=table.upper(),
                                 columns=cols, numberOfGroups=0)
    for table, details in tables.items():
        node = nodes[table]
        columns = {col["name"]: col for col in node["data"]["columns"]}
        for fk in details["fks"]:
            source = nodes[fk["target"]]["id"]
            group = uid(name, table, fk["name"])
            refs = [{"id": "fk_" + uid(name, fk["target"], ref), "name": local,
                     **column_type(next(col["type"] for col in details["columns"] if col["name"] == local))}
                    for local, ref in zip(fk["columns"], fk["target_columns"])]
            props = {"foreignKeyGroupId": group, "sourceTableId": source, "columns": refs}
            for local in fk["columns"]:
                columns[local].update(isForeignKey=True, foreignKeyProps=props)
            edges.append({"id": f"{source}->{node['id']}_{group}", "type": "Relational",
                          "source": source, "target": node["id"], "targetHandle": f"foreign-key-handle-{group}",
                          "markerStart": {"type": "arrow"}, "data": {"foreignKeyProps": props}})
    return make_document(2, name, list(nodes.values()), edges)


def er_document(name, tables, entities, relationships, hierarchies, layout):
    nodes, edges = [], []
    parents = {child: parent for parent, children in hierarchies.items() for child in children}

    def attributes(owner, table, x, y, inherited=False):
        details = tables[table]
        foreign = {c for k in details["fks"] for c in k["columns"]}
        visible = [c for c in details["columns"] if c["name"] not in foreign or
                   (c["name"] in details["pk"] and not inherited)]
        for i, col in enumerate(visible):
            attr = uid(owner, col["name"])
            col_name = col["name"]
            item = make_node(attr, "Attribute", (i % 3 - 1) * 135, -60 - i // 3 * 55,
                             label=col_name, types={"Unique": col_name in details["pk"] or [col_name] in details["unique"],
                                                    "Optional": not col["required"]})
            item["parentId"] = owner
            nodes.append(item)
            edges.append({"id": uid(owner, attr), "type": "Attribute", "source": owner, "target": attr})

    for table, details in sorted(entities.items(), key=lambda item: item[0] in parents):
        if details["kind"] == "association" and len(tables[table]["fks"]) == 2:
            continue
        x, y = layout[table]
        id_ = uid(name, table)
        node = make_node(id_, "Entity", x, y, label=table.upper(),
                         type="Supertype" if table in hierarchies else "Regular")
        if table in hierarchies and table == "medication":
            node["data"].update(supertypeDefinition="Disjointed", totalSpecialization=True)
        if table in parents:
            parent = uid(name, parents[table])
            node["data"]["parentId"] = parent
            node["parentId"] = parent
            px, py = layout[parents[table]]
            node["position"] = point(x - px, y - py)
            edges.append({"id": f"{parent}->{id_}", "type": "Supertype", "source": parent, "target": id_, "data": node["data"].copy()})
        nodes.append(node)
        attributes(id_, table, x, y, table in parents)

    for index, relation in enumerate(relationships):
        end_a, end_b = relation["ends"]
        a, b = end_a["table"], end_b["table"]
        ax, ay = layout[a]
        bx, by = layout[b]
        x, y = (ax + bx) / 2 + (index % 3 - 1) * 32, (ay + by) / 2 + (index % 4 - 1) * 30
        id_ = uid(name, "relationship", index)
        details = [{"id": uid(name, end["table"]), "minCardinality": "Mandatory" if end["min"] else "Optional",
                    "maxCardinality": "Many" if end["max"] == "many" else "One"} for end in relation["ends"]]
        nodes.append(make_node(id_, "Relationship", x, y, label=relation["name"],
                               sourceEntityDetails=details[0], targetEntityDetails=details[1], type="Regular"))
        for endpoint, other in (details, reversed(details)):
            target = endpoint["id"]
            connection = f"{id_}->{target}"
            edges.append({"id": f"{connection};{target}->{other['id']}", "type": "Relationship",
                          "source": id_, "target": target, "data": {**endpoint, "id": connection}})
        if "link" in relation:
            attributes(id_, relation["link"], x, y, True)
    return make_document(1, name, nodes, edges)


def mermaid(tables, entities, relationships, hierarchies, logical):
    lines = ["erDiagram"]
    fields = {}
    for table, details in tables.items():
        if not logical and entities[table]["kind"] == "association":
            continue
        lines.append(f"    {table.upper()} {{")
        fields[table] = {c for key in details["fks"] for c in key["columns"]}
        for col in details["columns"]:
            field = col["name"]
            if not logical and field in fields[table] and field not in details["pk"]:
                continue
            tags = []
            if field in details["pk"]:
                tags.append("PK")
            if logical and field in fields[table]:
                tags.append("FK")
            if [field] in details["unique"]:
                tags.append("UK")
            field_type = re.sub(r"[^a-zA-Z0-9_]", "_", col["type"]).strip("_")
            lines.append(f"        {field_type} {field} {','.join(tags)}".rstrip())
        lines.append("    }")
    for rel in relationships:
        if logical and "link" in rel:
            for end in rel["ends"]:
                lines.append(f"    {end['table'].upper()} ||--o{{ {rel['link'].upper()} : links")
            continue
        a, b = rel["ends"]
        marker_a = ("|" if a["max"] == "one" else "}") + ("|" if a["min"] else "o")
        marker_b = ("|" if b["min"] else "o") + ("|" if b["max"] == "one" else "{")
        lines.append(f"    {a['table'].upper()} {marker_a}--{marker_b} {b['table'].upper()} : \"{rel['name']}\"")
    for parent, children in hierarchies.items():
        for child in children:
            lines.append(f"    {parent.upper()} ||--o| {child.upper()} : ISA")
    return "\n".join(lines) + "\n"


def layout_for(tables, case):
    preferred = [
        ["ward","patient","prescription","doctor","medication","medwarehouse","dispensing","drawn_from",
         "regularmed","fridgemed","specialmed"]
    ] if case == "pharmacy" else [
        ["labtechnician","labtest","testresult","labalert"],
        ["testtype","testorder","patient","doctor"],
        ["monitoringrule","activeingredient","prescription","ward"],
        ["regularmed","fridgemed","medication","specialmed"],
        ["medwarehouse","drawn_from","dispensing"],
    ]
    if case == "pharmacy":
        order = preferred[0]
        preferred = [order[:4], order[4:8], order[8:]]
    rows = [[table for table in row if table in tables] for row in preferred]
    used = {table for row in rows for table in row}
    extra = [table for table in tables if table not in used]
    rows.extend(extra[n:n+4] for n in range(0, len(extra), 4))
    return {table: (x * 440 + 125, y * 360 + 230)
            for y, row in enumerate(row for row in rows if row) for x, table in enumerate(row)}


def svg_render(path, tables, entities, relations, hierarchies, layout, logical, case):
    # A compact local rendering with field lists. ERDPlus sources keep individual attribute nodes.
    scale_x, scale_y = 0.93, 0.85
    positions = {t: (int(x * scale_x) - 85, int(y * scale_y) - 40) for t, (x,y) in layout.items()
                 if logical or entities[t]["kind"] != "association"}
    box_width = 325
    width = max(x for x,y in positions.values()) + box_width + 135
    height = max(y for x,y in positions.values()) + 290
    svg = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}">',
           '<rect width="100%" height="100%" fill="#f6f8fb"/>']

    def label(x,y,value,size=14,color="#203347",weight=400):
        svg.append(f'<text x="{x}" y="{y}" font-family="Arial,sans-serif" font-size="{size}" fill="{color}" font-weight="{weight}">{escape(value)}</text>')

    label(32,40, f'{case.title()}  /  {"Relational schema (DSD)" if logical else "Entity–relationship model"}', 24, weight=700)
    label(32,62,'Local catalog rendering  |  Violet = cross-department monitoring  |  Dashed = ISA', 12)
    connectors = []
    heights = {}
    stored = {}
    for name, (x,y) in positions.items():
        info = tables[name]
        fk_cols = {field for key in info["fks"] for field in key["columns"]}
        cols = [c for c in info["columns"] if logical or c["name"] not in fk_cols or c["name"] in info["pk"]]
        stored[name] = (cols, fk_cols)
        heights[name] = 37 + 18 * len(cols)

    lanes = defaultdict(int)
    def wire(a, b, title, stroke, dashed=False):
        ax, ay = positions[a]
        bx, by = positions[b]
        key = tuple(sorted((ay, by)))
        lane = lanes[key]
        lanes[key] += 1
        center = box_width // 2
        if ay == by:
            track = ay - 17 - 13 * lane
            start, finish = (ax+center, ay), (bx+center, by)
            coords = [start, (start[0], track), (finish[0], track), finish]
            mid = ((start[0]+finish[0])//2, track-3)
        elif abs(ay-by) > 310:
            offset = box_width + 22 + 15 * (lane % 3)
            start, finish = (ax+box_width, ay+18), (bx+box_width, by+18)
            track_x = max(ax,bx) + offset
            track_y = (ay+by)//2
            coords = [start, (track_x,start[1]), (track_x,finish[1]), finish]
            mid = (track_x+24, track_y+15)
        else:
            reverse = ay > by
            delta = 20 * (lane % 3 - 1)
            start = (ax+center+delta, ay if reverse else ay+heights[a])
            finish = (bx+center+delta, by+heights[b] if reverse else by)
            coords = [start, finish]
            fraction = (0.35, 0.55, 0.68)[lane % 3]
            mid = (int(start[0] + fraction*(finish[0]-start[0])),
                   int(start[1] + fraction*(finish[1]-start[1])))
        stroke = stroke if stroke else "#697c93"
        dash = ' stroke-dasharray="6 4"' if dashed else ''
        for begin, end in zip(coords, coords[1:]):
            svg.append(f'<line x1="{begin[0]}" y1="{begin[1]}" x2="{end[0]}" y2="{end[1]}" stroke="{stroke}" stroke-width="2"{dash}/>')
        connectors.append((mid, title, stroke))

    for rel in relations:
        a, b = rel["ends"]
        if logical and "link" in rel:
            for end in [a, b]:
                wire(rel["link"], end["table"], "", None)
        else:
            def notation(end):
                return ("1" if end["max"] == "one" else "N") if end["min"] else ("0..1" if end["max"] == "one" else "0..N")
            title = rel["name"] if logical else f'{notation(a)}  {rel["name"]}  {notation(b)}'
            violet = "#744da2" if rel["name"] in {"Contains", "Monitors", "monitoringrule"} else None
            wire(a["table"], b["table"], title if not logical else "", violet)
    for parent, children in hierarchies.items():
        for child in children:
            wire(parent, child, "ISA" if not logical else "", None, True)
    for ((x,y), title, stroke) in connectors:
        if title:
            w = len(title)*6+12
            svg.append(f'<rect x="{x-w//2}" y="{y-12}" width="{w}" height="17" rx="3" fill="#f6f8fb"/>')
            label(x-w//2+5,y,title,11,stroke,700)

    for name, (x,y) in positions.items():
        info = tables[name]
        cols, fk_cols = stored[name]
        fill = "#64418e" if name in {"monitoringrule","activeingredient"} else "#183b59"
        svg.append(f'<rect x="{x}" y="{y}" width="{box_width}" height="{heights[name]}" rx="5" fill="white" stroke="#cad4de"/>')
        svg.append(f'<rect x="{x}" y="{y}" width="{box_width}" height="29" rx="4" fill="{fill}"/>')
        label(x+12,y+20,name.upper(),14,"white",700)
        for i,col in enumerate(cols):
            flags = ["PK"] if col["name"] in info["pk"] else []
            if logical and col["name"] in fk_cols:
                flags.append("FK")
            if not col["required"]:
                flags.append("NULL")
            suffix = f' · {"/".join(flags)}' if flags else ''
            label(x+12,y+47+i*18,f'{col["name"]}  {col["type"]}{suffix}',12)
    svg.append("</svg>")
    path.write_text("\n".join(svg)+"\n", encoding="utf8")


def write_json(path, payload):
    path.write_text(json.dumps(payload, indent=2, ensure_ascii=False) + "\n", encoding="utf8")


def fingerprint_to_compare(tables, entities, relationships, hierarchies):
    derived_fk = {
        (k["tablename"], tuple(k["columns"]), k["target"], tuple(k["target_columns"]))
        for relation in relationships for k in relation["keys"]
    }
    for parent, children in hierarchies.items():
        for child in children:
            derived_fk.add((child, tuple(tables[child]["pk"]), parent, tuple(tables[parent]["pk"])))
    expected_fk = {(table, tuple(k["columns"]), k["target"], tuple(k["target_columns"]))
                   for table, details in tables.items() for k in details["fks"]}
    if expected_fk != derived_fk:
        raise ValueError(f"Incomplete relationship roundtrip: {expected_fk ^ derived_fk}")
    return len(derived_fk)


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("catalog", type=Path)
    parser.add_argument("--case", choices=("pharmacy","lab","integrated"), required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    catalog = json.loads(args.catalog.read_text(encoding="utf-8-sig"))
    case, out = args.case, args.output
    out.mkdir(parents=True, exist_ok=True)
    tables, entities, relations, hierarchies = model_catalog(catalog)
    layout = layout_for(tables, case)
    fk_count = fingerprint_to_compare(tables, entities, relations, hierarchies)
    for kind in ("ERD", "DSD"):
        name = f"{case}-{kind}"
        is_dsd = kind == "DSD"
        document = dsd_document(name, tables, layout) if is_dsd else er_document(
            name, tables, entities, relations, hierarchies, layout)
        write_json(out / f"{name}.erdplus", document)
        (out / f"{name}.mmd").write_text(mermaid(tables, entities, relations, hierarchies, is_dsd), encoding="utf8")
        svg_render(out / f"{name}.svg", tables, entities, relations, hierarchies, layout, is_dsd, case)
    write_json(out / f"{case}-model.json",
               {"entities": entities, "relationships": relations, "hierarchies": hierarchies, "tables": tables})
    print(f"{case}: {len(tables)} tables, {sum(len(t['columns']) for t in tables.values())} columns, "
          f"{fk_count} PK/FK mappings accounted for (relation + subtype).")


if __name__ == "__main__":
    main()
