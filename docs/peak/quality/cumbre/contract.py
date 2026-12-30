"""python docs/peak/quality/cumbre/contract.py <stem>: the solids a11's draft gives this skin (and the bodies of a mover that
wears it as its model), in the model's own metres: its zero where a11_dress places it, +x east, +y up."""
import json, math, os, sys
here = os.path.dirname(os.path.abspath(__file__))
d = json.load(open(os.path.join(here, *[".."] * 5, "Top Dog Viewer", "drafts", "a11.json"), encoding="utf-8"))
for stem in sys.argv[1:]:
    at = [q for q in d["decos"] if q["model"] == stem]
    print("==", stem, "placed", len(at), "time(s):")
    for q in at[:9]:
        print("   at x %.2f y %.2f z %.2f rot %s%s%s" % (*q["at"], q.get("rot", 0), " flip" if q.get("flip") else "", " size %s" % q["size"] if q.get("size") else ""))
    for m in d["movers"]:
        if m.get("model") == stem:
            print("   MOVER", m["id"], "its zero at", m["at"], "motion", m["motion"].get("type"))
            for s in m["shapes"]:
                print("    ", s["kind"], s["pts"])
            break
    if at:
        x0, y0 = at[0]["at"][:2]
        a = -math.radians(at[0].get("rot", 0))
        for s in d["solids"]:
            if s.get("skin") == stem:
                pts = []
                for x, y in s["pts"]:
                    dx, dy = x - x0, y - y0
                    pts.append([round(dx * math.cos(a) - dy * math.sin(a), 3), round(dx * math.sin(a) + dy * math.cos(a), 3)])
                print("  ", "drawn only" if s.get("ghost") else ("HELD" if s["kind"] not in ("wet", "blackice") else "slick"), s["kind"], "z", s.get("z", [-1.2, 1.2]), pts)
