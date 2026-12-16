# The well's art (12-16, the WELL thread): every frame 8.5 for the new work. NOT WIRED, NOT TESTED

Design: `docs/peak/playtest/CHUTES_1216.md`, section 3. Layout: `tools/peak/areas/st_well.py`. Contact sheet: `WELL_1216.jpg` (this folder;
one frame every 15 m, 488 down to -37, left to right and down).

## The strip, top to bottom (W, E: which side of the fall)

| y | Landmarks | Last score, whole / new work alone |
|---|---|---|
| 488 | the censers' room (a5, a6), a warm light | 8 / 8.5 (st_falls' shaft above was in progress) |
| 473 | W a champion's belt carved in the wall; E a walled-up door, bones behind it | 8.5 |
| 458 | E the great masked dog's face; W a niche of little dogs, 464 | 9 |
| 443 | W the bone star's stack; E a jade eye in a broken hole | 8.5 |
| 428 | E the champion idol between fire bowls | 9 |
| 413 | E the treasure room, broken open; W a torch | 9 |
| 398 | W the serpent looking out; the seam: the garden breaks through the temple's wall on both sides | 8.5 |
| 383, 368 | the temple's and the garden's doors (a5, a4); caps and moss on the rock over them | 8 / 8.5 each |
| 353 | W the great eye, which watches you by and blinks | 8.5 |
| 338 | W three great hanging flowers; E the stand of big bells | 9 |
| 323 | W the frogs' mushroom house; E the beetle on its log | 8.5 |
| 308 | W the strongman bug in his hollow; E the shining pod | 9 |
| 293 | W the snail, awake; E eyes in a knot of roots | 8.5 |
| 278 | W the flytrap over the cave's door; the cave's and the garden's doors (a3, a4) | 8 / 8.5 |
| 263 | the seam: crystal rock in tongues up the green | 7.5 / 8.5 |
| 248 | E points bursting up through the garden's roots | 8 / 8.5 |
| 233 | W a beast's skull turned to stone, crystal in its eye | 8.5 |
| 218 | E the geode; rose blades | 8.5 |
| 203 | W the great fan, citrine; E the ammonite | 9 |
| 188 | W crystal mushrooms; E the crossed giants | 8.5 |
| 173 | the seam: brick steps into the crystal rock; W a lit barred slit; E the sluice's red wheel | 8.5 |
| 158 | W the barred arch, eyes behind it; E the sluice gate, its water | 9 |
| 143, 128 | E the green dog spout, pouring into a corbelled trough; W the mains, the pressure dial | 8.5; 8 / 8.5 |
| 113 | E the masked frog in tiles; the crossing of 2.7 (a2) | 8 / 9 |
| 98 | W the burst main; E the frogs' hatch, one looking out | 9 |
| 83 | W the water's landing, a pool in the rock; E a burst pipe in broken footings | 8 / 8.5 |
| 68 | W the adit, its cart, the ore trough | 8 / 8.5 |
| 53 | W the gold vein; the miners' tool rack | 8 / 8.5 |
| 38 | W the cart hung by its chain off torn rails | 8.5 |
| 23 | W the hoist beam and bucket | 8.5 |
| 8 | W the fallen cage | 8.5 |
| -7 | W the miners' shrine | 9 |
| -22 | W the dog miner behind the boards | 9 |
| -37 | W the painted dog board in a rock fall | 9 |

Where the whole is under the new work, what holds it is a finished area's own art, not ours to re-cut: the rooms beside the crossings (383, 368,
278, 263), the crystal room W at 248, a2's dim walls (128, 113), and a1's right side below 86.
Seven reviews by fresh reviewers (r1, r5, r8, r11, r13, r15, r22) and re-checks by the last two. Averages: 7.2, then 8.1 at r11, then the table above.

## How it is made
- `Top Dog Kit\source\chute_well_gen.py` has the tools (stones, roots, crystals, lathes, over `st_rock_gen.py`'s rock layers);
  `chute_well_pieces.py` and `2` .. `7` hold the pieces, in the course's own metres. `bash source/chute_well_all.sh [stem ...]` builds them into
  `build\` in about 15 s; `bash source/chute_well_land.sh <stems>` lands them, four at a time.
- **Not Sculta, for st_rock_gen.py's reason:** unions of hundreds of stones leave slivers that ink as crumbs. Every part is its own closed solid.
- **`W.trim()` in the generator keeps the hard law:** every part in front of z -0.6 over the air is cut back to the wall's line (within 0.13 m; the
  air is x -306 .. -294, and -303 .. -297 from y 83 to 113). Before it, some rock rings stood 2.9 m out over the fall and no reviewer saw it.
  **Design new landmarks inside the line:** a trimmed edge looks sawn.
- **The finished areas' walls are not changed.** Our stone lies over them (x -314 .. -306 and -294 .. -285), its front at z 1.5 to 2.1, the landmarks on
  it to about z 3.7. That is in front of the design's z 1.2, but only over solid wall: it leans away from the air as the rider sees it.
- `st_well_wall_west`, `st_well_wall_east` are DROPped and `st_well_back` is taken out in `dress()`: three backs of ours stand there.
- Laws met on the way: nothing orange is scenery in the garden (an orange cap bounces); nothing made stands in the crystal cave; nothing of
  ours in the mine wears the holds' orange, no ladders, no loose nuggets or pegs.

## The numbers
- 50 stems (`chute_well_*`), about 180,000 triangles over 540 m, plus 125,000 of kit pieces placed again. The biggest: `templo_east` 18,572.
- 104 lights in this stretch; at most 21 within the 34 m where the game keeps them lit.
- Sweeps (windows of 30 x 60 m): BLINKS 0, BUTT 0. Over the air in front of z -0.45: nothing.

## To check in the game
1. The eye at 350: it turns after the rider (`look_at_climber`), and its lid slides down and up on a clock (`follow` "slide", 6.5 s).
2. The three thin falls (sluice 139.6 .. 160.4, dog spout 128.6 .. 134.2, burst main 85 .. 98.4): their depth (z 1.75, 2.7, 3.1), width and noise
   beside the great fall. The viewer draws them as flat columns.
3. The frame time of a ride at speed (21 lights, flickering torches).
4. The crossings 3.10, 4.10, 5.11, 2.7, 1.11 from the climber's own camera: seen clean in the viewer, not in the game.
5. A rider pressed against either wall: nothing hides him.

## Touches left (none holds a frame)
- 248: one more stone over the gap at the left great crystal's foot. 233: the skull's rock ring ends on one line on its right.
- 38: the prop with a rock at each end looks a little like a bone. -22: toe lines on the paws.

## A slip, mended
Once on 12-16 I ran `st.py` without `PEAK_DRAFT`, and it wrote the game's own `stages/peak/course/st.json`. It was unmodified before, its only change
was mine, and I restored it from git within the minute. Nothing else was touched.
