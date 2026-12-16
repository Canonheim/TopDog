# La Garganta, El Tobogan and the outer slope (the chutes' art, 12-16)

The GARGANTA thread: CHUTES_1216.md sections 5 and 6. Drafts only: not wired, not tested.

## How the pieces are made
- `Top Dog Kit\source\chute_kit.py`: the shapes (roots, crystals, moss that lies on a block's own tilted face, masonry, arches,
  caps, caves, painted blocks), on `st_rock_gen.py`'s blocks. World metres in, `<stem>_shapes.json` out, then `round.sh` / `land.sh`.
- `Top Dog Kit\source\chute_garg.py` and `chute_slope.py`: one function per stem. `python source/chute_garg.py <stem>`, then land.
  Not Sculta, for st_rock_gen's reason: its unions of many tilted blocks leave slivers that ink as crumbs.
- `tools\peak\areas\st_garganta.py`, `st_slope.py`: where each stands, with the kit's props and the lights.
- **No solid moved and no st.py line has to change:** `dress` takes `st_garganta_scree` off its solid and puts ours on;
  `SKINS` / `DROP` do the rest (`st_tobogan_low`, `st_outer_slope`). `st_colmillo_low` stays: `chute_garg_fang` lies over its foot.
- Frames: a strip shooter in the session's scratchpad (`garganta\strip.py garg|slope`), the viewer's own drawing, each height in
  the light the game gives there (open air over 404 and on the whole slope; green, violet, then blue in the tube).

## The landmarks
| La Garganta and El Tobogan | | The outer slope | |
|---|---|---|---|
| 568 | torn papel under El Balcon | 314 | glowing caps in a hollow |
| 545 | a vulture's cave | 300 | roots arching out into the sky |
| 533 | a dead tree | 284 | two great orange caps on the skyline |
| 521 | the hermit's hole: blanket, rope ladder | 272 | two sleepy eyes |
| 513 | the cable basket hung on a snag | 264 | the seam: crystals up through the moss |
| 504 | a kite caught on the rock | 243 | the violet cave mouth |
| 486 | a burro in a lamplit cave; a nest on the stack | 218 | the great crystal fan on the skyline |
| 475 | a vulture before the sea stack | 206 | the split geode |
| 460 | eyes in a hole | 180 | the seam: masonry through crystal |
| 441 | pennants across the gap | 163 | the outlet arch and its fall |
| 431 | the painted skull and arrow | 139 | the pipes and the great pipe's mouth |
| 422 | La Boca's face; the claw marks opposite | 124 | the mill wheel on its arm |
| 400 | La Boca's mouth | 102 | barred arches, eyes, a green lamp |
| 387 | little glowing caps | 89 | the hoist's frame and bucket |
| 367 | the bell caps' hollow | 63 | an adit; the cart going over the rail's end |
| 353 | the great root you pass under | 44 | the boarded adit, ore and gold spilt |
| 341 | the red toadstool | 31 | cactus and agave |
| 326 | a lit glade behind the slide | | |
| 312 | the great snail | | |
| 291 | the frog's hut | | |
| 279 | a bug who cheers | | |
| 263 | the seam: crystals up through the moss | | |
| 250 | the great spray at the bend | | |
| 242 | the geode | | |
| 233 | shafts across the slide, a blue spray | | |
| 220 | the hollow full of light | | |
| 205 | the seam: violet rock onto dressed stone | | |
| 192 | the great pipe; the barred culvert and its eyes | | |
| 178 | the green regulator; the river's glint | | |

