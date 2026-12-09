"""THE a7 REMAKE'S DESIGN SHEET (12-09, CHANGE_PASS_1205 step 4b; notes 269, 270): Los Riscos del Viento drawn new.

  python docs/peak/quality/riscos/remake_sheet.py [--old=path/to/old a7.json] [--out=DIR]

Draws the course as tools/peak/areas/a7.py builds it NOW (in memory: it does not write the course file), over the old
11-13 outlines (dashed red, from --old, by default the course file on disk), with:
  - every held piece pale, every slick piece dark, built things in their wood and iron;
  - the scenery's designed bodies behind (a7_dress.BODIES), each mass's outline as it will be painted;
  - the route: every hold, reaches (green), flings (orange), the burros' kicks and the vultures' rounds (dashed);
  - each camera: its close frame (half 5.5 at most) and its zoom (2 x close, or the zone's half), with the stick's reach;
  - the three wides (lower, middle, upper, half 22).
Out: REMAKE_SHEET_<part>.png in this folder (whole, then one sheet of camera panels).
"""
import json
import math
import os
import sys

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Polygon as MPoly, Rectangle, Circle

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "tools", "peak", "areas"))
sys.path.insert(0, os.path.join(ROOT, "tools", "peak"))
ARGS = dict(a.split("=", 1) for a in sys.argv[1:] if a.startswith("--") and "=" in a)
OLD = ARGS.get("--old", os.path.join(ROOT, "stages", "peak", "course", "a7.json"))
OUT = ARGS.get("--out", HERE)

import a7  # noqa: E402  (builds the area in memory)
import a7_dress  # noqa: E402
from peaklib import KINDS  # noqa: E402

A = a7.A
NEW = A.to_json()
old = json.load(open(OLD, encoding="utf-8")) if os.path.exists(OLD) else None
NEIGH = [json.load(open(os.path.join(ROOT, "stages", "peak", "course", n + ".json"), encoding="utf-8")) for n in ("a6", "a8")]

SKY = "#BFD8EC"
HELD = "#F1E8D2"
SLICK = "#4B3526"
WOODC = "#C9903F"
IRONC = "#B5532A"
BONEC = "#E9E2CE"
INK = "#1E1626"
BODYC = "#B9AC90"
FAR = "#8E9AA6"


def colour(kind):
    if kind in ("plank", "wood"):
        return WOODC
    if kind in ("iron", "metal"):
        return IRONC
    if kind in ("bone",):
        return BONEC
    if kind in ("rotten", "brittle"):
        return "#A99C86"
    if kind == "root":
        return "#A9825A"
    return HELD if KINDS[kind]["grip"] else SLICK


def draw(ax, area, bodies=True, route=True, olds=True, lw=0.7):
    ax.set_facecolor(SKY)
    for nb in NEIGH:  # a6's and a8's rock beside ours (muted)
        for s in nb["solids"]:
            if not s.get("ghost"):
                ax.add_patch(MPoly(s["pts"], closed=True, fc="#8C7D6A", ec="#5A4E40", lw=0.4, zorder=2.5, alpha=0.9))
    if bodies:
        for b in getattr(a7_dress, "BODIES", []):
            ax.add_patch(MPoly(b["pts"], closed=True, fc=b.get("tone", BODYC), ec="#6E6450", lw=0.6, alpha=0.95, zorder=1))
        for nm, sk, ctrl, pts in a7.MASSES:  # (each mass's outline drawn once more in ink, so the silhouette reads)
            if sk and pts:
                ax.add_patch(MPoly(pts, closed=True, fill=False, ec=INK, lw=1.3, zorder=3.5))
        for stem_, nm_, line in getattr(a7_dress, "SKIN_HINTS", []):  # (the skin's own shapes, dashed)
            ax.plot([p[0] for p in line], [p[1] for p in line], color="#3A2616", lw=1.4, ls=(0, (2, 1.5)), zorder=3.7)
        for nm, line in getattr(a7_dress, "CRACKS", []):
            ax.plot([p[0] for p in line], [p[1] for p in line], color="#1A0F08", lw=1.8, zorder=3.6, solid_capstyle="round")
    for s in area["solids"]:
        if s.get("ghost"):
            continue
        ax.add_patch(MPoly(s["pts"], closed=True, fc=colour(s["kind"]), ec=INK, lw=lw, zorder=3))
    if olds and old:
        for s in old["solids"]:
            if s.get("ghost"):
                continue
            ax.add_patch(MPoly(s["pts"], closed=True, fill=False, ec="#D21E1E", lw=0.6, ls=(0, (3, 2)), zorder=4, alpha=0.75))
    for w in area["zones"]:
        if w.get("type") == "wind":
            r = w["rect"]
            ax.add_patch(Rectangle((r[0], r[1]), r[2] - r[0], r[3] - r[1], fill=False, ec="#2C9DB8", lw=0.8, ls=":", zorder=2))
    if route:
        for rp in area["ropes"]:
            x, y = rp["at"]
            ax.plot([x, x], [y, y - rp["len"]], color="#1F8A3A", lw=1.6, zorder=5)
        for mv in area["movers"]:
            m = mv["motion"]
            if m.get("type") == "path":
                xs = [p[0] for p in m["pts"]]
                ys = [p[1] for p in m["pts"]]
                ax.plot(xs, ys, color="#7A2BB8", lw=0.9, ls="--", zorder=5)
            for sh in mv["shapes"]:
                pts = [(mv["at"][0] + p[0], mv["at"][1] + p[1]) for p in sh["pts"]]
                ax.add_patch(MPoly(pts, closed=True, fc="#C06A3A", ec=INK, lw=0.5, zorder=6))
            if mv.get("hold", {}).get("type") == "kick":
                v = mv["hold"]["v"]
                x0, y0 = mv["at"][0] + 0.2, mv["at"][1] + 1.1
                xs, ys = [], []
                for k in range(60):
                    t = k * 0.06
                    xs.append(x0 + v[0] * t)
                    ys.append(y0 + v[1] * t - 0.5 * 2.79 * t * t)
                ax.plot(xs, ys, color="#C0392B", lw=1.0, ls="--", zorder=6)
        for d in area["discs"] if "discs" in area else []:
            pass
        for c in area["challenges"]:
            for mv in c["moves"]:
                col = "#FF8A1A" if mv[0] == "fling" else "#16B04A"
                ax.annotate("", xy=tuple(mv[2]), xytext=tuple(mv[1]),
                            arrowprops=dict(arrowstyle="-|>", color=col, lw=1.6 if mv[0] == "fling" else 1.0), zorder=9)
            ax.add_patch(Circle(tuple(c["anchor"]), 0.7, fc="#FFC93C", ec=INK, lw=1.0, zorder=10))
            ax.text(c["anchor"][0], c["anchor"][1], c["id"].split(".")[1], fontsize=7, ha="center", va="center", zorder=11,
                    weight="bold", clip_on=True)


def cam_frames(cz):
    """(close half, zoom half) for a camera zone: game/main.gd _peak_camera."""
    half = cz["half_h"]
    close = min(half, cz.get("close") or 5.5)
    return close, max(half, 2 * close)


def frame_rect(ax, cx, cy, half, col, ls="-", lw=1.2, label=None):
    w = half * 16.0 / 9.0
    ax.add_patch(Rectangle((cx - w, cy - half), 2 * w, 2 * half, fill=False, ec=col, lw=lw, ls=ls, zorder=12))
    if label:
        ax.text(cx - w + 0.3, cy + half - 0.3, label, fontsize=6, color=col, va="top", zorder=12)


NOTES = [
    "THE LAW OF THE REMAKE (note 269, Parker 12-06)",
    "Natural rock: no straight rock edge over 1.5 m, no right angles, no box holes. Built things (planks, deck,",
    "scaffold, wheel, brace) stay straight. Every hold, rope, mover, wind and move end is where it was: the",
    "route plays the same. The joins to a6 (the door) and a8 (the deck) are exact.",
    "",
    "ON THE DRAWING: pale = held (grip), dark = slick, honey = wood, rust = iron. Grey-tan behind = the",
    "designed BODIES (1.25 to 3.5 m back): the big silhouettes, free of the climb. Dashed red = the old",
    "11-13 outlines. Green arrows reach, orange fling; purple dashes the vultures' rounds; red dashes the",
    "burros' kicks; cyan dots the winds.",
    "",
    "THE MASSES (one model each: its near skin and its body in one piece)",
    "riscos_shelf: El Balcon, a hard bed out of the face; the burros' worn way on top; its lip sags east and",
    "  breaks in hanging blocks and one fang; its back wall steps down a bed at a time to the stack's foot.",
    "riscos_face_low: the door's lintel; the slick slab, convex: steep (62 deg) at its foot, laid back (47) above,",
    "  broken twice across; R2 the nest ledge in uneven beds; its back leaning in under a roof; buttresses to the",
    "  arch's springing; behind, the colony's cliff, a buttress mass stepping in shoulders, nests on them.",
    "riscos_face_high: R6 the gully's head; the boulders' roof, an overhung block with two blocks hung under it,",
    "  its top their road in two pitches off a launch lip; three leaning buttresses overhung at 664, 671 and 680",
    "  and a diagonal crack; its seam with the low face a jagged bed-break; the plug of the last chalk.",
    "riscos_stack_low / _mid / _top: LA TORRE. Its near face: blocks set in and out, two stood out at 600..612",
    "  on the west, a waist cut back to x -207 at 602..619 on the east (it only ever steps BACK of -204: a miss",
    "  from La Cornisa stays X), ragged caves, a rising cleft for the stair tunnel, the fins leaning in, three",
    "  teeth. Behind, the stack itself out of the throat from 540, in three blocks of three leans: the low one",
    "  4 deg east with a bulge at 595, the middle 5 west, its foot overhanging the low one's top 1.1 m over a dark",
    "  undercut, the top 7 east again; its west one leaning line with a fracture notch; its crown a tilted block",
    "  and a slab snapped east. Split into the three models on jagged seams (~625, ~646).",
    "riscos_keyfin: a leaning blade of flint-banded chalk snapped off-centre, R3 on top; its body carries it",
    "  up as the keyhole's two jambs into the vault (no point hangs in air), the keyhole a dark doorway.",
    "riscos_brim: LA CORNISA, a hard bed like a hat's brim, thick at its root (its body a root boss stepping",
    "  into the stack, a pendant), thinning to a lopsided flint nose; the knob line under it exact (the hand runs there):",
    "  the skin's back half hangs two lumps 0.6-0.8 m and the back one crown bulge 0.5 m, behind the hand's path.",
    "riscos_arch_west / _east: EL ARCO, its vault raised to 632 over the bridge, a block hung in it; the",
    "  gully's treads each their own (35, 41, 28.5 deg), each sagging with one hop; two risers of their own",
    "  form (an overhung lip, a slab step); the counter-slope in four facets steepening up; behind, the gully's",
    "  far wall in blocks stepping up west with a leaning flake; El Ojo cut through it, its walls broken.",
    "riscos_needles: a hoodoo (a, its cap wider than its neck) and a blade leaning west (b, its cap a tilted",
    "  slab); both stand out of the arch's wall against the sky.",
    "riscos_spire: EL CUERNO, a horn of drums out of the throat, tapering 12.6 m to 5, curving 9 m west as it rises;",
    "  each drum set back or overhung 1.4 to 2.2 m by turns, a flake off its east; its head hooked east, the near rock its lit face.",
    "",
    "KEPT FOR THE REVIEWER TO JUDGE AGAINST THIS SHEET: the dead tree (its held outline is its model's),",
    "the bull wheel (a solid disc, note 277), the flint knobs, the station's built pieces.",
    "",
    "THE LOOK (all masses): chalk in great masses cut into 2 to 4 big leaning planes, each plane one tone by",
    "its facing (lit, body, shade); a broken lit lip along some upper edges; flint as a few dark nodules,",
    "never rows; NO bands, beds, strata or painted lines; white only where held; dry straw grass and",
    "silver dead wood on a few outcrops, nothing green; the slick dark brown and polished. Judged at the",
    "close camera, the zoom and the stick's four reaches (AREA_PASS_1209).",
]


def whole(path):
    x0, y0, x1, y1 = -266, 566, -168, 694
    fig = plt.figure(figsize=(21.5, 18.5), dpi=110)
    ax = fig.add_axes([0.03, 0.03, 0.555, 0.92])
    draw(ax, NEW)
    for nm, sk, ctrl, pts in a7.MASSES:
        if not pts or not sk:
            continue
        xs = [p[0] for p in pts]
        ys = [p[1] for p in pts]
    ax.set_xlim(x0, x1)
    ax.set_ylim(y0, y1)
    ax.set_aspect("equal")
    ax.grid(True, color="white", alpha=0.35, lw=0.5)
    ax.set_xticks(range(-266, -167, 4))
    ax.set_yticks(range(566, 695, 4))
    ax.tick_params(labelsize=6)
    fig.text(0.04, 0.975, "A7 LOS RISCOS DEL VIENTO: THE REMAKE (12-09). The new rock over the old 11-13 outlines (dashed red).",
             fontsize=15, weight="bold", color=INK)
    tx = fig.add_axes([0.6, 0.03, 0.39, 0.92])
    tx.set_axis_off()
    y = 0.995
    for t in NOTES:
        bold = bool(t) and not t.startswith(" ") and t.split(" ")[0].isupper() and ":" not in t.split(" ")[0]
        tx.text(0.0, y, t, fontsize=10.5, va="top", color=INK, weight="bold" if bold else "normal")
        y -= 0.0215
    fig.savefig(path, facecolor="#F7E7C6")
    plt.close(fig)
    print(path)


def panels(path):
    cams = NEW["cams"]
    chs = NEW["challenges"]
    sets = []
    for c in chs:
        ax_, ay_ = c["anchor"]
        zone = None
        for cz in cams:
            r = cz["rect"]
            if min(r[0], r[2]) - 0.01 <= ax_ <= max(r[0], r[2]) + 0.01 and min(r[1], r[3]) - 0.01 <= ay_ <= max(r[1], r[3]) + 0.01:
                zone = cz
                break
        sets.append((c["id"] + " " + c["name"], (ax_, ay_), zone))
    for k, cz in enumerate(cams):
        r = cz["rect"]
        if not any(s[2] is cz for s in sets):
            sets.append(("zone %d" % (k + 1), ((r[0] + r[2]) / 2, (r[1] + r[3]) / 2), cz))
    wides = [("wide lower", (-211.0, 592.0), 22.0), ("wide middle", (-211.0, 630.0), 22.0), ("wide upper", (-211.0, 668.0), 22.0)]
    n = len(sets) + len(wides)
    cols = 2
    rows = (n + cols - 1) // cols
    fig = plt.figure(figsize=(cols * 11.0, rows * 6.6), dpi=90)
    for i, (name, (ax_, ay_), cz) in enumerate(sets):
        ax = fig.add_subplot(rows, cols, i + 1)
        draw(ax, NEW, lw=0.6)
        close, zoom = cam_frames(cz) if cz else (5.5, 11.0)
        bias = cz.get("bias", [0, 0]) if cz else [0, 0]
        mid = (ax_, ay_ + 1.1)
        cb = (bias[0] * close / cz["half_h"], max(bias[1] * close / cz["half_h"], -1.0)) if cz else (0, 0)
        c_aim = (mid[0] + cb[0], mid[1] + cb[1] + close * 0.08)
        z_aim = (mid[0] + bias[0], mid[1] + bias[1] + zoom * 0.08)
        frame_rect(ax, c_aim[0], c_aim[1], close, "#FF2D7A", lw=1.6, label="close %.1f" % close)
        frame_rect(ax, z_aim[0], z_aim[1], zoom, "#1E3CFF", lw=1.0, label="zoom %.1f" % zoom)
        reach_w, reach_h = 0.85 * zoom * 16 / 9, 0.85 * zoom
        frame_rect(ax, z_aim[0], z_aim[1], zoom + reach_h, "#1E3CFF", ls=":", lw=0.8)
        w = (zoom + reach_h) * 16 / 9
        ax.set_xlim(z_aim[0] - (zoom * 16 / 9 + reach_w), z_aim[0] + (zoom * 16 / 9 + reach_w))
        ax.set_ylim(z_aim[1] - (zoom + reach_h), z_aim[1] + (zoom + reach_h))
        ax.set_aspect("equal")
        ax.set_title(name, fontsize=10, weight="bold")
        ax.tick_params(labelsize=5)
    for j, (name, (cx, cy), half) in enumerate(wides):
        ax = fig.add_subplot(rows, cols, len(sets) + j + 1)
        draw(ax, NEW, lw=0.5)
        ax.set_xlim(cx - half * 16 / 9, cx + half * 16 / 9)
        ax.set_ylim(cy - half, cy + half)
        ax.set_aspect("equal")
        ax.set_title(name + " (half %.0f)" % half, fontsize=10, weight="bold")
        ax.tick_params(labelsize=5)
    fig.suptitle("A7 REMAKE: every camera (pink: the close frame; blue: the zoom; dotted: the stick's reach) and the three wides",
                 fontsize=14, weight="bold")
    fig.tight_layout(rect=(0, 0, 1, 0.98))
    fig.savefig(path, facecolor="#F7E7C6")
    plt.close(fig)
    print(path)


def shade_poly(ax, pts, base, lit, shade, z, lw_lip=2.6):
    """A mass in rough values: its base tone, a lit lip along edges facing up and toward the sun (upper left), a shade
    band along edges facing down (the undersides, overhangs)."""
    ax.add_patch(MPoly(pts, closed=True, fc=base, ec=INK, lw=0.9, zorder=z))
    n = len(pts)
    area2 = sum(pts[i][0] * pts[(i + 1) % n][1] - pts[(i + 1) % n][0] * pts[i][1] for i in range(n))
    sg = 1.0 if area2 > 0 else -1.0
    for i in range(n):
        a, b = pts[i], pts[(i + 1) % n]
        L = math.dist(a, b)
        if L < 1e-6:
            continue
        nx, ny = sg * (b[1] - a[1]) / L, -sg * (b[0] - a[0]) / L  # outward
        if ny > 0.45 and nx < 0.5:
            ax.plot([a[0], b[0]], [a[1], b[1]], color=lit, lw=lw_lip, zorder=z + 0.1, solid_capstyle="round")
        elif ny < -0.45:
            ax.plot([a[0], b[0]], [a[1] - 0.12, b[1] - 0.12], color=shade, lw=lw_lip * 1.6, zorder=z + 0.1, alpha=0.8)


def values(path):
    wides = [("lower", (-213.0, 592.0)), ("middle", (-213.0, 630.0)), ("upper", (-213.0, 668.0))]
    fig = plt.figure(figsize=(30, 8.6), dpi=90)
    for k, (nm, (cx, cy)) in enumerate(wides):
        ax = fig.add_axes([0.005 + k * 0.333, 0.02, 0.325, 0.9])
        ax.set_facecolor("#9FC6E6")
        for nb in NEIGH:
            for s in nb["solids"]:
                if not s.get("ghost"):
                    ax.add_patch(MPoly(s["pts"], closed=True, fc="#6E5A48", ec="#3A2E24", lw=0.4, zorder=1.5))
        for b in a7_dress.BODIES:
            shade_poly(ax, b["pts"], "#B4A88E", "#D8CDB2", "#8A7F68", 2, lw_lip=2.0)
        for nm2, sk, ctrl, pts in a7.MASSES:
            if not sk or not pts:
                continue
        for s in NEW["solids"]:
            if s.get("ghost"):
                continue
            k_ = s["kind"]
            if KINDS[k_]["grip"] and k_ in ("rock",):
                shade_poly(ax, s["pts"], "#EFE6CF", "#FFFFFF", "#B8AC90", 4, lw_lip=1.2)
            elif k_ == "wet":
                shade_poly(ax, s["pts"], "#4E3727", "#7A5A40", "#2A1C12", 3, lw_lip=2.2)
            else:
                ax.add_patch(MPoly(s["pts"], closed=True, fc=colour(k_), ec=INK, lw=0.6, zorder=4))
        for nm3, line in a7_dress.CRACKS:
            ax.plot([p[0] for p in line], [p[1] for p in line], color="#1A0F08", lw=1.6, zorder=3.6)
        half = 22.0
        ax.set_xlim(cx - half * 16 / 9, cx + half * 16 / 9)
        ax.set_ylim(cy - half, cy + half)
        ax.set_aspect("equal")
        ax.set_xticks([])
        ax.set_yticks([])
        ax.set_title("the %s wide in rough values (lit lips up and toward the sun, shade under overhangs)" % nm, fontsize=12)
    fig.savefig(path, facecolor="#F7E7C6")
    plt.close(fig)
    print(path)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    whole(os.path.join(OUT, "REMAKE_SHEET_WHOLE.png"))
    panels(os.path.join(OUT, "REMAKE_SHEET_CAMERAS.png"))
    values(os.path.join(OUT, "REMAKE_SHEET_VALUES.png"))
