# The great falls' shaft, 780 down to 494 m: its art (the FALLS thread, 12-16)

The design: `docs/peak/playtest/CHUTES_1216.md`, section 2. **Not wired, not tested.** The draft is `st.json`'s; the sheet of the final
frames is `FALLS_SHEET.jpg` (this folder): one frame every 14 m, the game's own light at each height, a stand-in fall and rider.

## Where it stands

**Done: 21 of 21 frames at 8.5 or more (round 5's reviewer, on the landed models).** All 16 stems are landed in the kit.

| Frame | r1 | r2 | r3 | r4 | final | | Frame | r1 | r2 | r3 | r4 | final |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 781 | 8 | 8 | 8 | 8.5 | 8.5 | | 627 | 7.5 | 8.5 | 8.5 | 8.5 | 8.5 |
| 767 | 7 | 8.5 | 8.5 | 8.5 | 8.5 | | 613 | 6.5 | 7.5 | 8 | 8 | 8.5 |
| 753 | 8.5 | 9 | 9 | 9 | 9 | | 599 | 7.5 | 7.5 | 7.5 | 8.5 | 8.5 |
| 739 | 8 | 8 | 8.5 | 8.5 | 8.5 | | 585 | 7 | 8.5 | 8 | 8 | 8.5 |
| 725 | 8 | 8.5 | 8.5 | 8.5 | 8.5 | | 571 | 8 | 8.5 | 9 | 9 | 9 |
| 711 | 8 | 8.5 | 8.5 | 8.5 | 8.5 | | 557 | 8 | 9 | 8.5 | 8.5 | 8.5 |
| 697 | 7 | 7.5 | 8.5 | 8.5 | 8.5 | | 543 | 7.5 | 8 | 8 | 8.5 | 8.5 |
| 683 | 6 | 8.5 | 8 | 8.5 | 8.5 | | 529 | 8.5 | 8.5 | 8.5 | 9 | 9 |
| 669 | 8 | 8.5 | 8.5 | 8.5 | 8.5 | | 515 | 8 | 8 | 8.5 | 8.5 | 8.5 |
| 655 | 7.5 | 8 | 8.5 | 8.5 | 8.5 | | 501 | 7.5 | 7.5 | 8 | 9 | 9 |
| 641 | 7.5 | 9 | 8 | 8.5 | 8.5 | | | | | | | |

(A fresh reviewer for rounds 1 to 4; round 4's came back for the changed frames and the final check. After it, seen by me only: 697's sign
chain made shorter, its ring clear of the bulbs.)

## The strip, top to bottom (W west, E east)

- **The glacier's root:** 778 W a shoal in a pane of ice; 777 E a champion's mask; 770 W the luchador frozen mid-leap; 770 E his belt; 753 E the
  great fish's bones in a lit hollow; 749 W a red boot; 742 W a pick driven in. **Seam 740 to 729:** ice fingers down over tan rock, the pylon's legs up into the ice.
- **The cableway:** 725 W the great wheel; 735 to 717 E the broken pylon; 711 E the wedged cabin, lit, somebody waving; 710 W the counterweight;
  702 W the bulbs, two lit; 696 W the station's sign; 698 E a girder torn out, and on its rope: 684 E the last chair, a frog cheering in it.
  **Seam 694 to 681**, the east side 8 m higher: chalk bursting up, a lattice mast stuck through it.
- **The cliffs:** 669 W a hole to the sky, a vulture out over the valley; 669 E a cave with eyes; 655 E the nest; 641 W the painted burro; 640 E the bull's skull; 628 W a
  rope ladder; 626 E the kite in the dead tree; 613 W a second hole, a far cabin on its cable; 613 E the wind sock; 600 E the cave of eyes; 600 W
  the first brick, its crack alight. **Seam 596 to 584**, brick climbing in steps, each side its own way.
- **The forge:** 582 E gears in a hot recess; 581 W the broken flue; 571 W the furnace; 571 E the great crack; 557 E the iron dog, fire in its jaws;
  545 W pipes, gauge, valve; 547 E the sprung hatch; 529 W the ladle pouring; 529 E the burst pipe; 512 W the frog smith; 501 both: **the iron
  dog's paws hold the throat**, fires behind bars under them.

## How it is made

- **The walls and all the wreckage:** `Top Dog Kit\source\chute_falls_gen.py` (`python chute_falls_gen.py <stem>|all`), tools in `chute_falls_lib.py`: st_rock_gen.py's
  blocks with windows and real cracks cut through them, masonry with no running course, plain beams, tubes and plates. Each rock and
  stone is its own closed prism (a union of hundreds in Sculta leaves slivers the ink draws as crumbs: RESUME.md), so this is numbers built by the kit's builder.
  **The numbers are the course's own: if a solid of the shaft moves in st.py, change `W`, `E` and the throat's points there.**
- **The ice, the fish, the boot, the burro:** Sculta (the ice through `glaciar_lib.py`, in bluer tones; written by the same gen file).
- **One skin hides the panels:** `SKINS` names `chute_falls_cable` on every solid of the shaft, the throat and the cap. `DROP` takes st_shaft out.
- **My frames:** the scratchpad's `falls\strip.py` (a private copy of the viewer: each height in the game's own blended light, dark and open zones counted, the
  fall drawn). The stock viewer lights the whole shaft as the cliffs.
- `Piece` gotcha: lay `blocks()` with its own `over`; with `over=0` joints fall short and blocks come out 100 m2.

## Placed besides models (st_falls.py)

- `A.dark` level 0.34 over x -309..-291, y 590..784 (a9 has 0.3 over its pool): the day dimmed inside the mountain, so the lights read.
- Two `A.open_air`: 735..779.5 (the ice in cool light, not the cableway's amber) and 592..676 (the chalk keeps its daylight to the first brick). The forge's light takes over at 597 to 592.
- 24 or so lights, snow, drips, dust, feathers, embers, four jets. All beside the fall.

## Checks (on the draft and the landed models)

- `cover_check.py st`: none of these pieces over the ride's air. The sweeps' ZFIGHT: none of them; FLOAT: a few rows on kit props (the axe, the
  counterweight, the vulture, a tuft, the cheering frog) that do touch these walls: the sweep doesn't count a skin as a holder.
- `sweeps.py near st` in six windows (always pass one of about 40 x 60 m, one at a time): one row on the ink's threshold, a 12 cm sliver
  at x -297, y 583 to 585, behind the fall's film, never seen. The walls behind the fall lie 22 cm apart by turns, so that no two lap flush.
  (These backs, and the lower forge's west wall 28 cm further back, were moved after the last review; looked at by me only.)

## What touches the neighbours

- **Over a9's `glaciar_bed_mass`** (its dark rock stands at z 1.9 west and 1.45 east, down to y 762): blue ice in front of it, to z 2.5 (2.0 east), beside the air. Nothing of a9's changed.
- **Over a6's `forja_west_wall`** (x -294..-292.6, its face z 1.1): the shaft's hot brick at z 1.24, broken off short of its dressed edge, so the real hall shows past it. It shows at the left edge of the forge's own frames.
- **The frogs' slide** comes out at 757..760 west: my ice stops round its mouth, and stands in front of `chute_frog_pool` under it.
- Proud of z 1.2, all beside the air, none over it (`cover_check.py st`: 0): pipes, paws, hatch, signs to 1.5 .. 2.0; the ice as above.

## To check in the game after the wiring

1. The ride down: nothing hides the rider; the limp body against the new edges (within 0.13 m of the old line).
2. The light's changes at 779, 735, 676 and 597 to 592 at 15 m/s, and the dark zone's ease with a9's at 784.
3. The fall in front of the new backs (z -1.22 and behind), and the throat: the claws stop at x -300.97 and -299.11.
4. Steam, smoke, embers, snow: density, and that none drifts over the rider.
5. `chute_falls_sky` at z -10 takes no shadow; the two holes.
6. Frame time: 96,000 triangles in 16 stems and 38,000 in 22 kit props, against st_shaft's 14,700. At most three or four stems are on screen together.
7. a6's left edge, a9's pool from below, a8's and a7's look left.

## Touches left (none holds a frame)

585: the crack goes dark for 2 m at the join. 711: its two footing plates are still alike. 655 W is a quiet stretch on purpose. 515 E has a smaller cousin of 571's crack.
