"""LANDMARKS ON THE BARE WALLS (12-24). barewalls.py finds every stretch with nothing on it that a player can see from the
course (each challenge's start and half way to the next, the camera held out and pushed each way); this hangs one of that
place's own big pieces on it, on the wall's true face, lit by its own lamp, and writes tools/peak/areas/look_walls.py.
    python tools/peak/dress_walls.py a3        one area's rows -> tools/peak/areas/look_rows/a3.json   (areas may run side by side)
    python tools/peak/dress_walls.py --join    look_rows/*.json -> look_walls.py
Then the areas' own scripts, as ever."""
import json, os, random, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import barewalls as bw

ROWS = os.path.join(HERE, "areas", "look_rows")
W = "chute_well_"
# place -> [(model, colour of its lamp, may it be turned round)]; every one of them already rated in the chutes' pass
KITS = {
    "mine": [(W + "mine_vein", "#FFC45A", 1), (W + "mine_adit", "#FFB050", 1), (W + "mine_cage", "#FFB860", 1), (W + "mine_boards", "#FFB050", 0),
             (W + "mine_cart", "#FFB050", 1), (W + "mine_trough", "#FFB860", 1), (W + "mine_fall", "#FFC880", 1), (W + "mine_peg", "#FFB050", 1)],
    "aguas": [(W + "mosaic", "#BFF4FF", 0), (W + "porthole", "#7CF0D8", 0), (W + "spout", "#9FF2E0", 1), (W + "tiles", "#BFF4FF", 0),
              (W + "mains_low", "#9FF2E0", 1)],
    "gruta": [(W + "ammonite", "#F0DCF4", 1), (W + "skull", "#D6CCFF", 1), (W + "gruta_fan", "#B79CFF", 1), (W + "shrooms", "#E0CCFF", 1), (W + "rose", "#F4C0E4", 0)],
    "jardin": [(W + "flytrap", "#F0C8DC", 1), (W + "flowers", "#F4D0E0", 1), (W + "hut", "#FFD28A", 1), (W + "bells", "#8CF0C8", 1), (W + "pod", "#E6F0B0", 1), (W + "perch", "#D6FFC0", 1)],
    "templo": [(W + "great_face", "#FF9C4A", 0), (W + "blind_door", "#FF9C4A", 0), (W + "jade_hole", "#7CF0C8", 0), (W + "belt_relief", "#FF9C4A", 0),
               (W + "totem", "#FF9C4A", 0), (W + "serpent_hole", "#FF9C4A", 0), (W + "cave_face", "#FF9C4A", 0)],
    "forja": [("pug_mask_iron", "#FF7A38", 0), (W + "forge_sign", "#FF8C40", 0), ("forja_steam_wheel", "#FF9A50", 1), ("forja_cam_wheel", "#FF9A50", 1),
              ("forja_rake_wheel", "#FF9A50", 1), ("winding_wheel", "#FF9A50", 1)],
    "riscos": [("chute_falls_burro", "#FFF0D0", 1), ("riscos_petroglyph", "#FFF0D0", 0), ("vulture_nest", "#FFF0D0", 1)],
    "glaciar": [("chute_frog_mammoth", "#BFE4FF", 1), ("chute_frog_yeti", "#BFE4FF", 1), ("chute_falls_fish", "#9FE8FF", 1), ("chute_frog_igloo", "#FFD8A0", 1),
                ("chute_frog_snowfrog", "#BFE4FF", 1), ("chute_frog_koi", "#9FE8FF", 1)],
    "cumbre": [("chute_frog_mask", "#FFB860", 0), ("chute_frog_posters", "#FFB860", 0), ("chute_frog_bell", "#FFC880", 0), ("chute_frog_boot", "#FFB860", 1)],
}
BY_SKIN = [("mine", "mine"), ("mina", "mine"), ("aguas", "aguas"), ("esclusa", "aguas"), ("gruta", "gruta"), ("jardin", "jardin"), ("templo", "templo"), ("forja", "forja"), ("glaciar", "glaciar"), ("cumbre", "cumbre")]
BY_AREA = {"a0": "mine", "a1": "mine", "a2": "aguas", "a3": "gruta", "a4": "jardin", "a5": "templo", "a6": "forja", "a7": None, "a8": None, "a9": "glaciar", "a10": None, "a11": "cumbre"}
# walls that are pictures already
RICH = ("gruta_far_wall", "tele_", "riscos_", "tormenta_", "mina_backdrop_cavern", "chute_", "st_")
PERCH = {"chute_frog_igloo": (-.2, -.07, 5.95), "chute_frog_yeti": (-.1, .37, 8.0), "chute_frog_snowfrog": (-.2, -.03, 3.4)}
AIR = -0.55     # nothing in the play's own air stands nearer than this
MOST = {"a1": 15, "a2": 18, "a3": 12, "a4": 12, "a5": 12, "a6": 10, "a9": 10}


def views(area):
    c = json.load(open(os.path.join(bw.COURSE, area + ".json"), encoding="utf8"))["challenges"]
    p = [tuple((k.get("at") or k.get("anchor"))[:2]) for k in c]; p += [((a[0] + b[0]) / 2, (a[1] + b[1]) / 2) for a, b in zip(p, p[1:])]
    return [(x + dx * 16.6, y + 1 + dy * 9.35, 11.0) for x, y in p for dx, dy in ((0, 0), (0, 1), (0, -1), (1, 0), (-1, 0), (1, 1), (-1, 1))]


def main(area):
    rng = random.Random("look " + area); rows = []; used = {}
    # every landmark that hangs already, so none has its twin in sight
    for a in bw.AREAS:
        for d in json.load(open(os.path.join(bw.COURSE, a + ".json"), encoding="utf8"))["decos"]:
            used.setdefault(d["model"], []).append(tuple(d["at"][:2]))
    spots = bw.find(views(area), 4.6)
    spots = [s for s in spots if not s[5].startswith(RICH)]
    spots.sort(key=lambda s: -min(s[2], 9) * (1 + .12 * min(s[7], 8)))
    for x, y, r, f, fmax, skin, solid, seen in spots:
        if len(rows) >= MOST.get(area, 8):
            break
        kit = next((k for p, k in BY_SKIN if skin.startswith(p)), BY_AREA[area])
        if kit is None:
            continue
        best = None
        for m, col, turn in KITS[kit]:
            T = bw.model(m)
            if T is None:
                continue
            lo, hi = T.min((0, 1)), T.max((0, 1)); half = max(hi[0] - lo[0], hi[1] - lo[1]) / 2
            s = min(.9 if m == "pug_mask_iron" else max(1.12, min(2.0, 3.2 / half)), (r - .4) * 1.12 / half)
            if s < .62:
                continue
            front = 1.0 if solid and f > .3 else AIR        # on the mountain's own rock it may stand proud; over air it may not
            z = f - lo[2] * s - .06
            if z + hi[2] * s > (fmax + 3.4 if front == 1.0 else front):
                z = (fmax + 3.4 if front == 1.0 else front) - hi[2] * s   # sunk in by what there is no room for
            sunk = (f - (z + lo[2] * s)) / max(.01, (hi[2] - lo[2]) * s)
            if sunk > .6:
                continue
            near = min([((x - a) ** 2 + (y - b) ** 2) ** .5 for a, b in used.get(m, [])] + [999])
            if near < (60 if m.startswith("chute_frog") else 34) or sum(1 for q in rows if q[0] == m) >= (3 if kit == "aguas" else 2):
                continue
            score = min(near, 90) / 90 + rng.random() * .5 - sunk + (.3 if half * s > r * .6 else 0)
            if best is None or score > best[0]:
                best = (score, m, col, turn, s, z, lo, hi)
        if best is None:
            continue
        _, m, col, turn, s, z, lo, hi = best
        flip = bool(turn and rng.random() < .5); mx = (lo[0] + hi[0]) / 2 * s * (-1 if flip else 1); my = (lo[1] + hi[1]) / 2 * s
        at = (round(x - mx, 2), round(y - my, 2)); used.setdefault(m, []).append((x, y))
        rows.append([m, at[0], at[1], round(float(z), 3), 0.0, round(float(s), 3), flip, col, round(x, 1), round(y - .1 * r, 1), round(float(z + hi[2] * s) + 2.6, 2), round(min(11.0, max(6.5, r * 1.35)), 1)])
        print("%-26s at %7.1f %6.1f r %4.1f face %5.2f on %-26s s %.2f%s" % (m, x, y, r, f, skin, s, " turned" if flip else ""))
    os.makedirs(ROWS, exist_ok=True); json.dump(rows, open(os.path.join(ROWS, area + ".json"), "w"), indent=0); print(area, len(rows), "of", len(spots))


def join():
    out = {}
    for f in sorted(os.listdir(ROWS)):
        out[f[:-5]] = json.load(open(os.path.join(ROWS, f)))
    with open(os.path.join(HERE, "areas", "look_walls.py"), "w", encoding="utf8", newline="\n") as f:
        f.write('"""THE LOOK-ROUND WALLS (12-24), written by tools/peak/dress_walls.py: one of the place\'s own landmarks on every bare stretch\n'
                'a player sees looking round, with its own lamp. Rows: model, x, y, z, rot, scale, turned, lamp colour, lamp x, y, z, reach."""\n\nWALLS = {\n')
        for a, rows in out.items():
            f.write('    "%s": [\n' % a + "".join("        %r,\n" % (tuple(r),) for r in rows) + "    ],\n")
        f.write("}\n# what stands gets the glacier's ledge under it: model -> its foot, its middle, its width\nPERCH = %r\n\n\ndef dress(A, aid):" % PERCH + "\n    for m, x, y, z, rot, s, flip, col, lx, ly, lz, reach in WALLS.get(aid, []):\n"
                "        if m in PERCH:\n            foot, mid, wide = PERCH[m]\n"
                "            A.deco(\"glaciar_perch\", x + mid * s * (-1 if flip else 1), y + foot * s, z=z, scale=round(wide * s / 7.4, 3), flip=flip)\n"
                "        A.deco(m, x, y, z=z, rot=rot, scale=s, flip=flip)\n        A.light(lx, ly, color=col, rng=reach, energy=1.7, z=lz)\n")
    print({a: len(r) for a, r in out.items()})


if __name__ == "__main__":
    join() if "--join" in sys.argv else main(sys.argv[1])
