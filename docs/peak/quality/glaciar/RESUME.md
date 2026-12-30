# El Glaciar (a9): the art pass record

Brief: `docs/peak/playtest/AREA_PASS_1209.md`, "12-16: the look first". Rules: `GLACIAR_RULES.md` (this folder).
**Nothing here is wired into the game or tested.** The layout is a draft (`Top Dog Viewer\drafts\a9.json`).

## How it is made

- **Outlines:** `a9_dress.py` `OUT` (one list a mass). `a9.py` makes its solids from them, the kit's models are cut to them.
- **Models:** `Top Dog Kit\source\glaciar_lib.py` (the ice, snow, icicles) and `glaciar_pieces.py` (one function a piece). They write
  `<stem>.sculta`. All at once: `python glaciar_build.py all` (about 15 s; `SLIM` in the lib thins the seven biggest masses; a layout Sculta refuses is laid again with another
  seed). Then `bash land.sh <stem> 60000`. Change a piece in `glaciar_pieces.py`, never in its `.sculta`.
- **Look:** write the draft, then `view.py --area a9 --set all --tag _rN `; every stem is landed, so `--draft` is only for a build not landed yet.

## State (12-16): the look is done, waiting for the wiring

- The old set was boxes in ruled bands. Replaced whole: 49 stems (48 pieces and the Director's `glaciar_serac_crack`, only wired here), all
  new `glaciar_*` names, so the game keeps the old set until the wiring. All landed; z-fight 0.0000 on each.
- Placed: 141 decos (172 before), about 125,000 triangles (the old set about 56,000).
- `NEVER_BUILT_1208.md`, the a9 table: every row's verdict. E17 (frost from a cold hold letting go) is Parker's.

## Rounds (a fresh reviewer each; rows in `docs/peak/rating/REVIEW_LOG.md`)

| set | r1 | r2 | r3 | r4 | r5 | r6 |
|---|---|---|---|---|---|---|
| 9.0 | 7.5 | 8 | 8 | 8.5 | | |
| 9.1 | 7.5 | 8.5 | 8.5 | | | |
| 9.2 | 8 | 8 | 8 | 8.5 | | |
| 9.3 | 8.5 | 8.5 | 8.5 | | | |
| 9.4 | 8 | 8 | 8.5 | | | |
| 9.5 | 7.5 | 8 | 8 | 8.5 | | |
| 9.6 | 8 | 8 | 8 | 8 | 8 | 8.5 |
| 9.7 | 7.5 | 8.5 | 8.5 | | | |
| 9.8 | 7.5 | 7.5 | 8.5 | 8.5 | | |
| 9.9 | 7.5 | 8 | 8.5 | 8.5 | | |
| 9.10 | 8 | 8 | 8.5 | 8.5 | | |
| balcony | 8 | 8 | 8.5 | | | |
| chimney | 8 | 8 | 8.5 | | | |
| pool | 7 | 8 | 8 | 8.5 | | 8.5 |
| frog | 8 | 8.5 | 8.5 | | | |
| chute | 6.5 | 7.5 | 8 | 8.5 | | |

r6 also compared the other 14 sets with their last passed pictures after the masses were thinned: 8.5 stands. Every piece that was
scored is at 8.5.

**After r6, looked at by me and not by a reviewer (tag r7):** the bed's east edge stops at x -304.6 (it touched st's shaft wall),
the kicker's two back slabs stand 0.3 to 0.65 m further back (they stood in front of open air), and the west mass is thinned
less (the thinning had blunted a lip in the chimney).

## Checks (on the draft, none in the game)

- **Sweeps:** ZFIGHT 0, FLOAT 0, CARD 0, DEPTH 2 (the ice axe and the rope coil against the far wall), SKIN 31 (shared masses and
  roots), STANDIN 6. `sweeps.py near a9`: 2 rows of 14 and 15 mm, neither on the ink's threshold; BUTT 0.
- **Crossings** (the frogs' slide, the falls' shaft, the climber's air): `python tools/peak/cover_check.py a9` takes every drawn triangle
  in front of z -0.45 and tests it against the solids' free space and the rides' runs. 0 pieces over open air, 0 over a ride.
- **Faces:** `inside_out.py` still lists `glaciar_knob_stone` (0.65) and `glaciar_knob_long` (0.77). No face is missing: the signed volume
  of every shell of every a9 stem is positive. They are small holds with long roots into the wall, so most of their area
  faces sideways or back. (`glaciar_upper_body` has one closed inner void of 0.0006 m3, never seen.)

## Play changes to test after the wiring

1. Ragged roofs, walls and pit sides: recesses up to about 1.3 m; the pool's bed up to 0.85 m lower.
2. 9.2's ledge R1: a black ice wedge under a snow ledge now 0.35 thick.
3. The tongue: inner wall up to 0.95 m back, outer up to 0.75.
4. 9.7's face: 0.2 to 0.4 m recesses between the holds. The snow jets' timing is guessed: 9.7's two (phases 0.1 and 3.1 s) should match the gusts, 9.8's (phase 3.2 s) should follow each burst.
5. 9.6's kicker: the ramp is where it was; its underside and back are new.
6. 9.2's icicles grow back over 2.5 s; 9.3's bridge pieces burst into snow as they go.
7. 9.5's serac: crack, creep, the bare tower that grows back, the stump; the new floe.
8. 9.8: two different long stones; the thrown slab against the hollow in the gap wall (x -292.2..-287.85, y 864.45..869.1).

## Look at in the game (the viewer can't show it)

- The frozen climbers' skeletons against `glaciar_climber_ice` and `glaciar_horn`.
- The pool with its water: the snow on `glaciar_fallen` should stand just over y 784. The falls in the shaft.
- The frogs' slide from inside, the whole run; skins leaving and returning with their holds; the lamps' new cold colour; frames
  a second with twice the triangles.
