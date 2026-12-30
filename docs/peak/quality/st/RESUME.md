# st: the mountain's shared structure (the look pass, 12-16)

The ST thread owns `tools/peak/areas/st.py`, the `st_*` models and, since 12-16, a8's `tele_face`. Not wired, not tested
(AREA_PASS_1209.md, "THE LOOK FIRST"). Verdicts: REVIEW_LOG rows under each stem.

## How the pieces are made

- **One generator:** `Top Dog Kit\source\st_rock_gen.py` draws every piece by rule (big leaning blocks, each one tilted plane
  painted flush in three or four facets, the steps between blocks real). `python source/st_rock_gen.py <stem>`, then `round.sh` /
  `land.sh` as ever.
- **It reads st.py's own solids** (`course(boxes)`), so a skin follows its solid: **if a solid moves, run its stem again.** Edges
  stay within about 0.15 m of the played line (0.4 m on the open slopes). `tele_face` copies a8.py's FACE by hand.
- **Not Sculta, and why:** its unions of a hundred tilted blocks leave slivers a millimetre wide, and the ink draws them as
  crumbs. Here every block is its own closed prism, overlapping its neighbours by 3 to 8 cm.
- **Ink dots in `build\` files** on a big many-coloured piece: the viewer packs each colour's points separately. Judge the landed
  file (one atlas surface).
- `JIT` nudges a piece's z-fight check to 0. `nudge()` moves a few blocks in depth, off a neighbour's face they nearly touched.
- **Slate goes violet in firelight** (temple, forge): use NEUTRAL or UMBER there.
- **Shoot every area that can see a piece, a0 included.** Round 1's worst fault was the outer slope's foot hanging over the station.

## The pieces

| Stem | What it stands for | Final |
|---|---|---|
| `st_garganta_scree` | st 74, note 301's "hershey bar" | r3 8.5 PASS; its back cut for a6's crack after, score stands |
| `st_colmillo_low` | st 75 | r3 8.5 PASS |
| `st_well_wall_west` | the well's west wall, 278..362 | r1 8.5 PASS |
| `st_well_wall_east` | the well's east wall, 385..476 (a4's `jardin_well_wall_east` below) | r2 8.5 PASS; one stretch 16 cm forward after, off a6's `forja_body_rock` |
| `st_well_back` | the well behind the fall, 168..390, for `gruta_well_back` and the inside-out `jardin_well_back` | r2 8.5 PASS; regreyed above 350, stands |
| `st_shaft` | the falls' cap, throat and shaft, the rock round them, 488..780 | r2 8.5 PASS |
| `st_rock_deep` | the rock between the rooms, placed 9 times | r4 8.5 PASS |
| `st_tobogan_low` | El Tobogan, its back, the rock round it (not the garden's stretch, `tobogan_wall`) | r5 8.5 PASS; after it, its rock over the garden's east end run down behind a4's `jardin_roof_back_east` crest (seen by me, not reviewed) |
| `st_outer_slope` | the slope from La Boca to the trailhead | r2 8.5 PASS |
| `st_frog_slide` | the frogs' slide; its catch wall (x -469.6..-466.6, 957..1003) is a leaning spire, its play side on the solid | r8 8.5 PASS, whole length; holds none of 11.10, 11.11, 11.11b |
| `tele_face` | a8's `tele_face_a` .. `_d` and both bodies | r3 8.5 PASS; 8.1, 8.2, 8.11 stay at 8.5 |

## What changed in the layouts

- **No solid moved.** Every st solid but the unseen `void` walls has a skin. The ice plug wears `tormenta_ridge_mass`.
- Out of st.py: the banded `_dark_rock` cards, the well's three flat cards and 46 glints, the shaft's black card, the snow cap card,
  the slide's flat back card.
- The body card is `#14111A` inside the mountain (`_INSIDE`), pale only on the outer flank, and ends at y 925.
- a8: FACE's four edges and the plug wear `tele_face`; one deco for six.

## Touches left (none holds a place)

- `st_frog_slide`: the head's snow and the upper drift show a thin underside (sink them 0.2 m); the spire's upper shaft is its plainest part.
- `st_tobogan_low`: a hairline by the east wall, x -170.5, y 383..386; a black wedge west of the west wall at the mouth.
- `st_outer_slope`: one brown block's level lip at about y 60.
- `tele_face`: two pale flakes on a dark facet, seen only from the air.
- NEAR sweep: re-run it when a neighbour lands (two pairs reached the ink's threshold when a6's and a11's new rock came in, and were moved
  apart); `st_colmillo_low` crosses `riscos_spire`'s and
  `tele_colmillo`'s faces at a shallow angle (15 to 19 mm apart along the crossing).

## To check in the game after the wiring

- The falls drawn in front of `st_well_back` and `st_shaft` (the viewer draws no water).
- A ride down each: the falls (the throat, the censers), El Tobogan, La Garganta, the outer slope, the frogs' slide (a9 cuts its rock
  along the pipe, x -364..-306). The solids are the old ones: check that no rider is hidden or sunk in the new rock.
- The frame time in the well, the shaft and the throat (`st_shaft` is the biggest, 14,738 triangles).
