# La Garganta, El Tobogan and the outer slope (the chutes' art, 12-16)

The GARGANTA thread: CHUTES_1216.md sections 5 and 6. **Done as drafts: not wired, not tested.** All 44 scored frames at 8.5 or more.
Sheets: `CHUTE_GARGANTA.jpg`, `CHUTE_SLOPE.jpg` (this folder), one frame each 10 to 16 m and each 20 m.

## Where it stands (stopped 12-16, Parker needed the PC)
- **At 8.5 or more: all 44 scored frames of both strips** (list below). None is under. All 13 models are landed, none half-written. Nothing of this thread is running.
- **Next step:** none here. The Director wires it, then goes through "To check in the game" at the end. The one open look is a6's 6.7 and 6.8.

## How the pieces are made
- `Top Dog Kit\source\chute_kit.py`: the shapes (roots, crystals, moss that lies on a block's own tilted face, masonry, arches,
  caps, caves, painted blocks), on `st_rock_gen.py`'s blocks. World metres in, `<stem>_shapes.json` out, then `land.sh <stem> 25000`.
- `Top Dog Kit\source\chute_garg.py` and `chute_slope.py`: one function a stem. `python source/chute_garg.py <stem>`, then land.
  Not Sculta, for st_rock_gen's reason: its unions of many tilted blocks leave slivers that ink as crumbs.
- `tools\peak\areas\st_garganta.py`, `st_slope.py`: where each stands, with the kit's props and the lights.
- `Top Dog Kit\tools\chute_strip.py garg|slope` shoots the strips, each height in the light the game gives there.
- `Top Dog Kit\tools\chute_aircheck.py`: every face in front of z -0.45 over the air (law: none past 0.15 m, 0.4 on the slope).
  Two slivers of 0.08 and 0.09 m2 are left (the great root at 351.7, the throat's edge at 480). It reads our pieces, not props.
- **No solid moved, and st.py needs no change:** `dress` takes `st_garganta_scree` off its solid and deco and puts
  `chute_garg_throat` on; `SKINS` / `DROP` replace `st_tobogan_low` and `st_outer_slope`. `st_colmillo_low` stays, with
  `chute_garg_fang` over its foot. a4's `tobogan_wall` stays, dressed over.
- A change to one piece reshuffles its blocks (one random run a piece); each crystal spray has its own fixed numbers. Look again after any edit.

## Lessons
- Crystal sprays: no rock collar (they read as pots, then as turtles). Long crystals with a pointed foot, and a knot of short
  points (`druse`) over the root.
- Moss: never a level top (it reads as a ledge); `crown` lies on the block's own plane and skips level edges.
- A hole that all but reaches its block's edge was filled by the layer's few-cm overlap: `carve` splits such a block.
- Daylight runs about 1.3 times up: chalk is #B0A691 at its brightest, or it burns white.

## The landmarks
| La Garganta and El Tobogan | | The outer slope | |
|---|---|---|---|
| 567 | papel picado across the gap | 317 | pale caps in a hollow |
| 552 / 545 | a masked dog in a hole / a vulture's cave | 302 | a frog cheering on a root that arches into the sky |
| 533 | a dead tree, a snagged flag, a nest | 284 | two orange caps on the skyline |
| 521 | the hermit's hole: blanket, rope ladder | 272 | two sleepy eyes |
| 513 | the cable basket hung on a snag | 264 | the seam: crystals up through the moss |
| 504 | a kite, its string on a twig | 243 | the violet cave mouth |
| 486 | a burro in a lamplit cave; a vulture on the stack | 218 | the great crystal fan on the skyline |
| 475 | a horned skull | 206 | the split geode |
| 460 | an owl in its hole | 178 | the seam: crystals through the first stones |
| 447 | the cableway's wheel; pennants to the fang | 163 | the outlet arch and its fall, into a basin |
| 431 | the painted skull and arrow | 139 | the pipes, the great pipe pouring |
| 412 | the stone dog's face; claw marks on the fang | 124 | the mill wheel on its arm |
| 400 | La Boca, its mouth | 102 | barred arches, eyes, a green lamp |
| 386 | under its jaw, moss and vines | 89 | the hoist's frame and bucket |
| 367 | the bell caps' hollow | 63 | an adit; the cart going over the rail's end |
| 352 | the great root, a frog cheering on it | 44 | the boarded adit, ore at its sill |
| 341 | the red toadstool | 31 | cactus and agave |
| 326 | a lit glade; two great sleepy eyes | | |
| 312 | the great snail (west); pale caps (east) | | |
| 292 | the frog's hut, its frog | | |
| 278 | a bug who cheers; orange caps | | |
| 263 | the seam: crystals up through the garden | | |
| 247 | thick single crystals at the bend | | |
| 244 | the geode | | |
| 229 | crystal mushrooms in a hollow | | |
| 218 | the hollow of points | | |
| 205 | the seam: violet rock onto dressed stone | | |
| 192 | the great pipe pouring; the barred culvert and its eyes | | |
| 178 | the dog gate and its lamp; the river's glint | | |

## Scores (stills, the Top Dog Viewer)
Five fresh reviewers over the rounds. The last one scored every frame, then scored again what changed until all 44 passed, so the final
passes on the late fixes are his, not a new pair of eyes.
- Garganta: 566 8.5, 551 8.6, 536 8.5, 521 8.5, 506 8.5, 491 8.7, 476 8.5, 461 8.6, 446 8.5, 431 8.8, 416 9.0, 401 8.9, 386 8.5,
  371 8.5, 356 8.5, 341 8.6, 326 8.5, 311 8.6, 296 8.5, 281 8.5, 266 8.8, 252 8.6, 242 8.6, 232 8.5, 222 8.6, 212 8.6, 202 8.6,
  192 8.7, 181 8.5.
- Slope: 322 8.5, 302 8.7, 282 8.5, 262 8.8, 242 8.5, 222 8.7, 202 8.5, 182 8.5, 162 8.6, 142 8.5, 122 8.7, 102 8.5, 82 8.7, 62 8.8,
  42 8.5. (22 is a0's: the join is good.)
- Flicker (`sweeps.py near st`, in windows over both chutes): no BLINKS, no BUTT. Some pairs 12 to 27 mm apart are left.

## To check in the game after the wiring
- A ride down each at speed: nothing hides the rider. Nothing solid changed.
- The garden to crystal stretch, 264 to 231: the game's light there is still the garden's green. The frames used it.
- Lights: 29 in the throat and tube, 5 on the slope. Frame time in the tube, where a4's lights are near too.
- Drawn still, as models: the outlet's two falls, the pipe at 192, the trickles at 175. Make them move if wanted (`waterfall` with a path).
- The spores (two `A.effect` boxes), and four pulsing lights: not seen in the viewer.
- **The forge looks out on the throat:** in a6's 6.7 and 6.8, zoomed out or looking right, its east edge now shows pale chalk, a
  vulture's cave and the masked dog where brown rock was. Its light turns them tan. a6 has not been reviewed again with it.
- The slope's foot at y 31 to 26 under a0's `dsc_rock_mass_over`.
