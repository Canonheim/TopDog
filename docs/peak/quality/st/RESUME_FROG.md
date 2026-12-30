# The frogs' slide, 1003 down to 757 m: the look (12-16)

The FROG thread's record. Brief: `docs/peak/playtest/CHUTES_1216.md`, section 4. **Not wired, not tested.** All frames: `FROG_SHEET.jpg` (this folder),
28 in riding order, then two wides, shot from the landed models.

**DONE: every frame 8.5 or more, the strip 8.7, both wides pass** (a fresh reviewer each round; the last one checked its own holders and the spout).

## How it is made

- **Layout:** `tools/peak/areas/st_frog.py` (DROP `st_frog_slide`; `chute_frog_mouth` is the one skin, on every slide solid; the rest are decos).
- **The rock, the hollows, the tiles, the water's bed:** `Top Dog Kit\source\chute_frog_gen.py` draws all six stretches from the slide's own line
  (`SLIDE`, st.py's FROG_SLIDE) on `chute_frog_rock.py` (a copy of st_rock_gen's blocks). `HOLES` is the list of rooms: middle, size, depth of
  the back wall; `st_frog.py` furnishes them, so move a room in both. **If FROG_SLIDE moves, run all six again.**
  `python chute_frog_gen.py chute_frog_<x>`, then `kit_build.sh` / `land.sh <stem> 25000`.
- **The landmarks:** fourteen `.sculta` files, `chute_frog_*`.
- **Depths met:** a11's rock at z -1.35 behind the slide over y 915 (rooms there are niches, their backs at -1.22); a9's old rock at 0.3 east of x -369
  (niches at 0.46); a9's bed at 1.87 over the last stretch (our ice stands at 2.25, with the koi window in it); the falls' ice (`chute_falls_ice`, 2.2 to
  2.4) from x -318 east, ours goes in low behind it.
- **A land does not refresh `build\`,** and the viewer takes `build\` first for a stem given with `--draft`: shoot landed, or copy it over.
- **`sweeps.py near st` only with a window** (`near st x0,y0,x1,y1`, about 40 x 60 m): whole, it took 30 to 60 GB.

## The landmarks, in order (side)

996 the frogs' tiled arrow (E) | 984 cheering frogs, the champion's flag (E) | 972 the snow frog (E) | 962 the slide's sign (E) | 957 the mouth: arch, water, frog
arrow | 946 frogs' den (E), 941 towels and a duck (W) | 933 the trophy hoard (below) | 934 the great lost mask (above), pennants | 925 the ring bell (above) | 917
fight posters, the fallen stadium lamp (below) | 917 the toppled stone champion (above), 908 the weights room (below) | 910 ESTAD, the fallen sign (above) | 900 the
buried ring (below) | 902 the belt (above), 893 frog and punch bag (below) | 886 frogs at a television the lightning runs (below) | 878 the storm's window (W),
the great vein (E) | 862 the kite (E) | 853 the masked mammoth (W), tally marks (E) | 838 a frog fishing (W), a frog on a sled (E) | 826 the igloo (W), the boot
(E) | 809 the sleeping snow dog (E) | 797 the pinata (W), a last camp (E) | 786 bathers from below (E) | 772 frogs' rest (W) | 776 the diver (above) | 763 duck, ring,
ball (below) | 769 the koi (above), 760 a frog's own puddle (below) | 757 SPLASH (below), the last frog waving (above) | 757 the pour into the falls.

## Scores

| Frames | r1 | r2 | r3 | last |
|---|---|---|---|---|
| 00..04 the flank, the mouth | 6.5 to 8 | 8.2 to 8.7 | 8 to 8.8 | 8.8 8.6 8.7 8.6 8.8 |
| 05..11 the cellar | 7 to 8 | 7.8 to 8.3 | 8.5 to 9 | 8.8 8.6 8.8 8.6 8.6 8.7 8.7 |
| 12..14 the storm | 7 to 8 | 8.2 to 8.6 | 8 to 8.5 | 8.7 8.6 8.7 |
| 15..20 the glacier | 7 to 8.5 | 7.8 to 8.8 | 8 to 9 | 8.6 8.7 8.8 8.7 8.6 8.6 |
| 21..27 the pool, the way out | 6.5 to 8.5 | 7 to 8.5 | 7.5 to 8.7 | 8.7 8.6 8.5 8.7 8.7 8.7 8.8 (the pour from the falls' side 8.7) |
| the wide, the mouth's wide | 7.5 | 8.2 | 8.5, 8.8 | 8.6, 8.7 |

## Checks (on the draft, landed models)

- `cover_check.py st`: 0 pieces over a ride. `sweeps.py near st`, in windows: nothing blinks in ours.
- z-fight: 0 on 18 of the 20 stems; `chute_frog_storm` 0.027 m2 (the tip of one small vein) and `chute_frog_ice` 0.001 m2.
- **The seam with a11's rock (after the oasis re-cut `cumbre_rock_west`):** `near a11 -470,955,-425,1010` is the sweep that sees it (`near st` does not). The
  mouth's front rock ends on its own edge (x -452.9 .. -450.5, y 960 .. 947), 15 cm or more proud; east of it only a low layer (z -0.47) goes in behind a11's
  foot (`under_a11` and `Piece.cutout` in the generator: the other blocks are unchanged). The flank's tiles sit 25 cm in from a11's edge. Neither pair is listed.
- About 93,000 triangles of our own (the old slide was 9,100), about 114,000 more in 49 kit props, over 250 m. The biggest model is the cellar, 17,440.

## To check in the game after the wiring

1. **The running water:** five `waterfall` effects with a `path` at z -0.455, 8 m/s, over the painted bed. The engine has only been used like this for thin
   trickles: look at the bends, the colour against the painted water, and the cost. `ribbon`-less, the painted bed stands alone.
2. **The pour at the mouth** in front of the great falls (our sheet z -0.53, its foam -0.485 to -0.466; the falls z -0.6).
3. **The ride itself:** solids are as they were. Nobody hidden, nothing sticking out over the air.
4. The catch wall west of the flank: sky only, and a body thrown west still slides down into the mouth.
5. The light: the viewer gives one area's light a frame; the game blends them (about y 937, 876, x -345).
6. The two flags' sway, the pulsing lights (the lamp, the veins, the storm's window), snow, dust and drips, the five croaks.
7. Frame time down the ride.

## Touches left (none a holder)

The same awake and sleepy frog at 05, 12 and 22; towels and the duck twice; hollows 17 to 20 share a shape; the kite is clean; the ice axe lies on its wall;
the shelves on the flank look a little stuck on from far off. **The falls' shaft has its own red boot and ice axe** 70 to 110 m below ours (18, 16).
