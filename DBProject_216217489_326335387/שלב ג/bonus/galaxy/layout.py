"""Compute the two 3D pictures of the galaxy: before and after the integration.

Usage: python3 layout.py
Reads data/nodes.json and data/links.json, compiles layout.c with gcc and writes data/layout.json.

Before: the lab world and the pharmacy world are each laid out by force physics (layout.c) on
        their own links only, and drawn side by side with a wide gap: no link crosses it.
After:  the two worlds move closer, and the entities that the integration made shared form a
        bridge in the gap between them: the 13 gateway test types (used by both worlds) and the
        28 active ingredients (new). Every link keeps its two ends, so the integration links are
        drawn as beams from the pharmacy patients to the bridge.
Positions are a picture of the graph, not data: distances in space have no clinical meaning.
"""
from pathlib import Path
import json
import math
import random
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
SEED = 20261201
WEIGHT, GRAVITY, ITERATIONS = 8.0, 0.03, 400
GAP_BEFORE, GAP_AFTER = 1.6, 1.25     # gap between the worlds, in lab radii


def force_layout(work, binary, members, edges, start):
    """Run layout.c on the subgraph `members` (list of node indices) and return {node: (x, y, z)}."""
    local = {node: i for i, node in enumerate(members)}
    sub = [(local[a], local[b], w) for a, b, w in edges if a in local and b in local]
    src, dst = work / 'in.txt', work / 'out.txt'
    with src.open('w') as f:
        f.write(f'{len(members)} {len(sub)}\n')
        for node in members:
            f.write('%.5f %.5f %.5f\n' % start[node])
        for a, b, w in sub:
            f.write(f'{a} {b} {w}\n')
    subprocess.run([str(binary), str(src), str(dst), str(ITERATIONS), '3.0', str(GRAVITY)], check=True)
    rows = dst.read_text().split('\n')
    return {node: tuple(map(float, rows[i].split())) for i, node in enumerate(members)}


def centre(pos, members):
    return [sum(pos[n][k] for n in members) / len(members) for k in range(3)]


def radius(pos, members):
    """90th percentile distance from the centre: the visible size of a world."""
    c = centre(pos, members)
    d = sorted(math.dist(pos[n], c) for n in members)
    return d[int(0.9 * (len(d) - 1))]


def place(pos, members, size, x):
    """Scale a world to radius `size` and centre it at (x, 0, 0)."""
    c, f = centre(pos, members), size / radius(pos, members)
    return {n: (x + (pos[n][0] - c[0]) * f, (pos[n][1] - c[1]) * f, (pos[n][2] - c[2]) * f) for n in members}


def main():
    nodes = json.loads((HERE / 'data' / 'nodes.json').read_text(encoding='utf-8'))
    graph = json.loads((HERE / 'data' / 'links.json').read_text(encoding='utf-8'))
    worlds = graph['worlds']
    links = [(a, b, worlds[w]) for a, b, w in graph['links']]
    rng = random.Random(SEED)

    linked = {a for a, _, _ in links} | {b for _, b, _ in links}
    lab = [i for i, n in enumerate(nodes) if n[2] == 'lab' and i in linked]
    pharmacy = [i for i, n in enumerate(nodes) if n[2] == 'pharmacy' and i in linked]
    integration = [i for i, n in enumerate(nodes) if n[2] == 'integration']
    isolated = [i for i in range(len(nodes)) if i not in linked]
    neighbours = {i: set() for i in range(len(nodes))}
    for a, b, _ in links:
        neighbours[a].add(b)
        neighbours[b].add(a)
    gateways = sorted({b if nodes[b][1] == 'test type' else a
                       for a, b, w in links if w == 'integration' and 'test type' in (nodes[a][1], nodes[b][1])})

    def ball(r):
        while True:
            v = [rng.uniform(-1, 1) for _ in range(3)]
            if sum(x * x for x in v) <= 1:
                return tuple(x * r for x in v)

    # 1. Each world by force physics on its own links. The pull of a link is normalised by the
    #    degrees of its ends, so the dense pharmacy graph (about 80 links per patient) stays readable.
    degree = {i: len(neighbours[i]) for i in neighbours}
    own = [(a, b, round(WEIGHT / math.sqrt(degree[a] * degree[b]), 5)) for a, b, w in links if w != 'integration']
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        binary = work / 'layout'
        subprocess.run(['gcc', '-O3', '-march=native', '-ffast-math', '-o', str(binary),
                        str(HERE / 'layout.c'), '-lm'], check=True)
        start = {i: ball(10.0) for i in range(len(nodes))}
        raw = {}
        raw.update(force_layout(work, binary, lab, own, start))
        raw.update(force_layout(work, binary, pharmacy, own, start))

    # 2. Size: the volume of a world is proportional to its number of entities.
    rl = 1.0
    rp = rl * (len(pharmacy) / len(lab)) ** (1 / 3)
    states = {}
    for name, gap in (('before', GAP_BEFORE), ('after', GAP_AFTER)):
        pos = {}
        pos.update(place(raw, lab, rl, -(rl + gap / 2)))
        pos.update(place(raw, pharmacy, rp, rp + gap / 2))
        states[name] = pos
    before, after = states['before'], states['after']

    # 3. After: the bridge in the gap. Gateways (sorted by how many pharmacy patients use them) form
    #    a gently curved column; each ingredient with a monitoring rule sits beside the gateways it
    #    monitors, on the pharmacy side; the other ingredients face the lab from the pharmacy world.
    def pharmacy_users(t):
        return sum(1 for n in neighbours[t] if nodes[n][2] == 'pharmacy')
    gateways.sort(key=lambda t: (-pharmacy_users(t), nodes[t][3]))
    height = 0.85
    level = {}
    for k, t in enumerate(gateways):
        u = k / (len(gateways) - 1)
        level[t] = height * (1 - 2 * u)
        after[t] = (-0.05, level[t], 0.28 * math.sin(math.pi * u))
    ruled = [i for i in integration if any(t in level for t in neighbours[i])]
    ruled.sort(key=lambda i: (-sum(level[t] for t in neighbours[i] if t in level)
                              / sum(1 for t in neighbours[i] if t in level), nodes[i][3]))
    for k, i in enumerate(ruled):
        u = k / (len(ruled) - 1)
        after[i] = (0.36, height * (1 - 2 * u), 0.2 * math.sin(math.pi * u) - 0.05)
    cp = rp + GAP_AFTER / 2
    others = [i for i in integration if i not in ruled]
    for k, i in enumerate(others):
        a = 2 * math.pi * k / len(others)
        after[i] = (cp - rp * 1.02, 0.32 * math.cos(a), 0.32 * math.sin(a))
    for i in integration:
        before[i] = after[i]  # hidden until the integration happens

    # 4. Entities with no link at all drift as dust around the laboratory world in both states.
    for n in isolated:
        u = [rng.gauss(0, 1) for _ in range(3)]
        norm = math.sqrt(sum(x * x for x in u))
        f = rng.uniform(1.1, 1.4) / norm
        for state, gap in ((before, GAP_BEFORE), (after, GAP_AFTER)):
            state[n] = (-(rl + gap / 2) + u[0] * f, u[1] * f, u[2] * f)

    # Shared scale: both pictures fit in a unit sphere; store as integers.
    span = max(max(math.hypot(*p) for p in before.values()), max(math.hypot(*p) for p in after.values()))
    scale = 10000 / span

    def pack(state):
        return [round(state[n][k] * scale) for n in range(len(nodes)) for k in range(3)]

    out = {'scale': 10000, 'before': pack(before), 'after': pack(after),
           'gateways': gateways, 'ingredients': integration}
    (HERE / 'data' / 'layout.json').write_text(json.dumps(out, separators=(',', ':')), encoding='utf-8')
    print(f'layout.json: {len(nodes)} entities, lab {len(lab)}, pharmacy {len(pharmacy)}, '
          f'integration {len(integration)}, gateways {len(gateways)}, never linked {len(isolated)}')


if __name__ == '__main__':
    main()
