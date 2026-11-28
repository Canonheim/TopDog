"""THE AREAS AS THEY STAND (Parker 11-28: "Give me drawings of all of them as they currently stand, like you did with
the summit"): one sheet an area, a0 .. a10, drawn from the course files themselves (preview.py's drawing), each with
its challenges numbered and named on the drawing and THE WAY UP beside it: every challenge's name, what it is, how
hard, what a miss costs (docs/peak/CHALLENGES.md).

  python tools/peak/make_area_sheets.py            all eleven  -> docs/peak/playtest/design/areas_now/<area>.png
  python tools/peak/make_area_sheets.py a5 a6      only those
"""
import os
import re
import sys
import textwrap
import unicodedata
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Circle, Rectangle

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import preview
from peaklib import PALETTES

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
OUT_DIR = os.path.join(ROOT, "docs", "peak", "playtest", "design", "areas_now")
AREAS = ["a0", "a1", "a2", "a3", "a4", "a5", "a6", "a7", "a8", "a9", "a10"]
INK, PAPER, GOLD = "#1E1626", "#F7E7C6", "#FFC93C"
MISS = {"S": "a slip", "B": "back two or three", "A": "back to the area's start", "P": "down the Pozo", "X": "everything", "": "nothing"}


def challenges_md():
    """docs/peak/CHALLENGES.md: {area: its heading and its lead}, {challenge id: (name, what, D, miss)}."""
    heads, rows = {}, {}
    area = None
    for line in open(os.path.join(ROOT, "docs", "peak", "CHALLENGES.md"), encoding="utf-8"):
        m = re.match(r"## (A\d+) (.+)", line)
        if m:
            area = m.group(1).lower()
            heads[area] = [m.group(2).strip(), ""]
            continue
        if line.startswith("## "):
            area = None
        m = re.match(r"\|\s*(\d+\.\d+\w?)\s*\|(.+?)\|(.+)\|\s*(D\d)\s*\|\s*(\w*)\s*\|\s*$", line)
        if m:
            rows[m.group(1)] = (m.group(2).strip(), m.group(3).strip(), m.group(4), m.group(5))
        elif area and line.strip() and not line.startswith("|") and not line.startswith("#"):
            heads[area][1] = (heads[area][1] + " " + line.strip()).strip()
    return heads, rows


def slug(name):
    s = unicodedata.normalize("NFKD", name).encode("ascii", "ignore").decode()
    return re.sub(r"[^a-z0-9]+", "_", s.lower()).strip("_")


def sheet(aid, heads, rows):
    a = preview.load(aid)
    if a is None:
        print("no course file for", aid)
        return None
    x0, y0, x1, y1 = a["region"][0] - 5, a["region"][1] - 5, a["region"][2] + 5, a["region"][3] + 5
    wm, hm = x1 - x0, y1 - y0
    side = hm >= wm * 0.55          # the list beside the drawing, or under it when the area is a long low one
    ppm = max(11.0, min(26.0, 2700.0 / max(wm, hm)))
    dw, dh = wm * ppm / 100.0, hm * ppm / 100.0
    # the list's text, measured first
    cs = sorted(a["challenges"], key=lambda c: [float(t) if t.replace(".", "").isdigit() else 0.0 for t in re.findall(r"\d+", c["id"])])
    wrap = 62 if side else 150
    lines = []  # (text, bold, gap before)
    for c in cs:
        name, what, d, miss = rows.get(c["id"], (c["name"], "(not in CHALLENGES.md)", "D%s" % c.get("d", "?"), c.get("miss", "")))
        lines.append(("%s   %s" % (c["id"], c["name"]), True, 0.9))
        lines.append(("%s   a miss costs: %s" % (d, MISS.get(miss, miss)), False, 0.0))
        for t in textwrap.wrap(what, wrap):
            lines.append((t, False, 0.0))
    lead = textwrap.wrap(heads.get(aid, ["", ""])[1], wrap)
    fs = 11.5
    lh = fs * 1.42 / 72.0  # a line, in inches
    list_h = (len(lines) + len(lead) + 0.9 * len(cs) + 7) * lh
    if side:
        pw, ph = 6.9, max(dh, list_h)
        fig = plt.figure(figsize=(dw + pw + 0.5, ph + 1.0), dpi=100)
        fw, fh = dw + pw + 0.5, ph + 1.0
        ax = fig.add_axes([0.15 / fw, (fh - 0.75 - dh) / fh, dw / fw, dh / fh])
        px = fig.add_axes([(dw + 0.4) / fw, 0.1 / fh, pw / fw, (fh - 0.85) / fh])
    else:
        pw, ph = dw, list_h
        fig = plt.figure(figsize=(dw + 0.3, dh + ph + 1.1), dpi=100)
        fw, fh = dw + 0.3, dh + ph + 1.1
        ax = fig.add_axes([0.15 / fw, (ph + 0.3) / fh, dw / fw, dh / fh])
        px = fig.add_axes([0.15 / fw, 0.1 / fh, pw / fw, ph / fh])
    fig.patch.set_facecolor(PAPER)
    ax.set_facecolor(PALETTES[a["palette"]]["back2"])
    b = dict(a)
    b["cams"] = []       # (the camera's zones are the game's business, not the drawing's)
    b["challenges"] = [dict(c, moves=[]) for c in a["challenges"]]
    preview.draw_area(ax, b, labels=False, light=False)
    # the big props, as the boxes they fill (the models themselves are the game's): anything 2 m and over; each kind is
    # named once, on its biggest piece, if that is 4 m and over
    biggest = {}
    for d in a["decos"]:
        sz = d.get("size")
        if not sz or max(sz[0], sz[1]) < 2.0:
            continue
        w, h = sz[0], sz[1]
        ax.add_patch(Rectangle((d["at"][0] - w / 2, d["at"][1]), w, h, fc="#FFFFFF", ec="#FFFFFF", alpha=0.10, lw=0.8, zorder=1.5))
        if max(w, h) >= 4.0 and w * h > biggest.get(d["model"], (0.0, None))[0]:
            biggest[d["model"]] = (w * h, d)
    for model, (_area, d) in biggest.items():
        w, h = d["size"][0], d["size"][1]
        ax.text(d["at"][0], d["at"][1] + h / 2, model, fontsize=7, color="#FFFFFF", alpha=0.7, ha="center", va="center",
                rotation=90 if h > w * 1.5 else 0, zorder=1.6)
    # the way, drawn bolder than preview's: reaches green, flings orange
    for c in a["challenges"]:
        for mv in c["moves"]:
            if mv[0] in ("reach", "fling"):
                ax.annotate("", xy=tuple(mv[2]), xytext=tuple(mv[1]),
                            arrowprops=dict(arrowstyle="-|>", color="#FF8A1A" if mv[0] == "fling" else "#7CFF9A",
                                            lw=2.2 if mv[0] == "fling" else 1.3), zorder=9)
    # the challenges, numbered and named (a name steps up clear of one already set beside it)
    placed = []
    for c in cs:
        ax_, ay_ = c["anchor"]
        cx_ = ax_
        while any(abs(cx_ - qx) < 44.0 / ppm and abs(ay_ - qy) < 30.0 / ppm for qx, qy, _ly in placed):
            cx_ += 46.0 / ppm   # (two starts on one spot: the second's number stands beside the first's)
        ly = ay_ + 24.0 / ppm
        while any(abs(cx_ - qx) < 420.0 / ppm and abs(ly - qly) < 38.0 / ppm for qx, _qy, qly in placed):
            ly += 40.0 / ppm
        placed.append((cx_, ay_, ly))
        ax.add_patch(Circle((cx_, ay_), 22.0 / ppm, fc=GOLD, ec=INK, lw=1.5, zorder=12))
        ax.text(cx_, ay_, c["id"].split(".")[1], fontsize=11, ha="center", va="center", color=INK, weight="bold", zorder=13)
        ax.text(cx_ + 30.0 / ppm, ly, "%s  %s" % (c["id"], c["name"]), fontsize=10.5, color=INK, zorder=13, weight="bold",
                bbox=dict(fc="#FFF6D0", ec=INK, lw=0.8, pad=2.5))
    for name, p, col in (("IN", a["entry"], "#0B7A2A"), ("OUT", a["exit"], "#B01818")):
        ax.text(p[0], p[1] - 40.0 / ppm, name, fontsize=12, color="white", ha="center", va="center", weight="bold", zorder=13,
                bbox=dict(fc=col, ec="white", lw=1.0, pad=3))
    ax.set_xlim(x0, x1)
    ax.set_ylim(y0, y1)
    ax.set_aspect("equal")
    step = 10
    ax.set_xticks(range(int(x0 // step) * step, int(x1) + 1, step))
    ax.set_yticks(range(int(y0 // step) * step, int(y1) + 1, step))
    ax.grid(True, color="#FFFFFF", alpha=0.16, lw=0.5)
    ax.tick_params(labelsize=8, colors=INK)
    for sp in ax.spines.values():
        sp.set_edgecolor(INK)
    n = int(aid[1:])
    fig.text(0.15 / fw, 1.0 - 0.42 / fh, "A%d  %s" % (n, a["name"].upper()), fontsize=24, color=INK, weight="bold", va="center")
    fig.text(0.15 / fw + (len(a["name"]) * 0.21 + 1.1) / fw, 1.0 - 0.46 / fh,
             "as it stands today (11-28), drawn from the course file; %d m to %d m up the mountain" % (a["region"][1], a["region"][3]),
             fontsize=12, color=INK, va="center")
    # the list
    px.set_axis_off()
    px.set_xlim(0, 1)
    px.set_ylim(0, 1)
    px.add_patch(Rectangle((0, 0), 1, 1, fc="#FFF6D0", ec=INK, lw=1.2, transform=px.transAxes))
    panel_h = (fh - 0.85) if side else ph
    y = 1.0 - 0.28 / panel_h
    step_y = lh / panel_h
    px.text(0.025, y, "THE WAY UP", fontsize=15, color=INK, weight="bold", va="top")
    y -= 1.5 * step_y
    for t in lead:
        px.text(0.025, y, t, fontsize=fs - 0.5, color="#4A3A2A", va="top", style="italic")
        y -= step_y
    for t, bold, gap in lines:
        y -= gap * step_y
        px.text(0.025, y, t, fontsize=fs + (1.0 if bold else 0.0), color=INK, va="top", weight="bold" if bold else "normal")
        y -= step_y
    y -= 1.2 * step_y
    for t in ("ON THE DRAWING: pale rock is held, near-black is slick. Red outlines move (dashes: where).",
              "Green lines are ropes; blue is water, cyan boxes wind. Green arrows are reaches, orange arrows flings.",
              "Gold numbers are the challenges' starts. Faint boxes are the big props (each kind named once); yellow dots are lamps."):
        for tt in textwrap.wrap(t, wrap):
            px.text(0.025, y, tt, fontsize=fs - 1.5, color="#4A3A2A", va="top")
            y -= step_y * 0.92
    os.makedirs(OUT_DIR, exist_ok=True)
    out = os.path.join(OUT_DIR, "%s_%s.png" % (aid, slug(a["name"])))
    fig.savefig(out, dpi=100, facecolor=fig.get_facecolor())
    plt.close(fig)
    print(out)
    return out


if __name__ == "__main__":
    heads, rows = challenges_md()
    for aid in ([x for x in sys.argv[1:] if x in AREAS] or AREAS):
        sheet(aid, heads, rows)
