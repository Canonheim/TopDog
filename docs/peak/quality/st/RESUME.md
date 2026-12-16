# st: the mountain's shared structure (the look pass, 12-16)

The ST thread owns `tools/peak/areas/st.py` and the `st_*` models. Not wired, not tested (AREA_PASS_1209.md, "THE LOOK FIRST").

## How the pieces are made

- **One generator:** `Top Dog Kit\source\st_rock_gen.py` draws every `st_*` piece by rule (big leaning blocks, each one tilted
  plane painted flush in three or four facets, the steps between blocks real). `python source/st_rock_gen.py <stem>`, then
  `round.sh` / `land.sh` as ever.
- **It reads st.py's own solids** (`course(boxes)`), so a skin follows its solid: **if a solid here moves, run its stem again.**
  Edges stay within 0.15 m of the played line (0.4 m on the open slopes).
- **Not Sculta, and why:** its unions of a hundred tilted blocks leave slivers a millimetre wide, and the ink draws them as
  crumbs. Here every block is its own closed prism, overlapping its neighbours by 3 to 8 cm.
- **Ink dots in `build\` files** on a big many-coloured piece: the viewer packs each colour's points separately. Judge the landed
  file (one atlas surface).
- `JIT` in the generator is a nudge that brings a piece's z-fight check to 0.

## The pieces

| Stem | What it stands for | State |
|---|---|---|
| `st_garganta_scree` | st 74, note 301's "hershey bar" | r1 6.5, r2 8, **r3 8.5 PASS** |
| `st_colmillo_low` | st 75 | r1 8, r2 8, **r3 8.5 PASS**; re-landed after with one tongue 7 cm back (a8's 14 mm lap) |
| `st_well_wall_west` | the well's west wall, 278..362 | landed, review pending |
| `st_well_back` | the well behind the fall, 168..390 (over a3's `gruta_well_back` and a4's inside-out `jardin_well_back`) | landed, review pending |
| `st_shaft` | the falls' cap, throat, both shaft walls, the rock behind and beside them, 488..780 | landed, review pending |
| `st_rock_deep` | the rock between the rooms, placed 8 times | landed, review pending |
| `st_tobogan_low` | El Tobogan, but the garden's stretch (`tobogan_wall`) | landed, review pending |
| `st_outer_slope` | the bare slope from La Boca to the trailhead | landed, review pending |
| `st_frog_slide` | the frogs' slide and its catch wall | landed, review pending |

## What changed in st.py

- No solid moved. Every solid but the unseen `void` walls has a skin.
- Out: the banded `_dark_rock` cards, the well's three flat cards and 46 glints, the shaft's black card, the snow cap card.
- The body card is `#14111A` inside the mountain (`_INSIDE`), pale only on the outer flank, and ends at y 925.

## To check in the game after the wiring

- The falls drawn in front of `st_well_back` and `st_shaft` (the viewer draws no water).
- A ride down each: the falls (the throat and the censers), El Tobogan, La Garganta, the frogs' slide. The solids are the old ones:
  check that a rider isn't hidden or sunk in the new rock.
- The frame time in the well and the shaft (`st_shaft` is the biggest piece, about 15,000 triangles).
