# El Teleférico (a8) art pass: where it stands (12-04 night)

Begun 12-03 on Parker's "do the next 2 areas". It follows the a6 and a7 method:
- the makers' brief is `Top Dog Kit\docs\TELEFERICO_MAKERS.md`;
- the reviewer's brief is `TELEFERICO_REVIEWER.md`;
- the law is `TELEFERICO_RULES.md`;
- the queue is in the Director's scratchpad `teleferico_makers.md` (it is regenerable from the REVIEW_LOG "a8 w1" rows);
- the frames are `frames\w1..w3`, with sheets `W1..W3_SHEET.jpg`.

## Scenes (w3)

| Scene | Score |
|---|---|
| 8.1 | 8.5 |
| 8.2 | 7.5 |
| 8.3 | 7.5 |
| 8.4 | 6.5 |
| 8.5 | 8 |
| 8.6 | 8 |
| 8.7 | 7.5 |
| 8.8 | 8 |
| 8.9 | 7 |
| 8.10 | 7 |
| 8.11 | 7 |
| zone 3 | 7.5 |
| way in | 8.5 |
| way out | 7 |
| wides (lower, middle, upper) | 6.5, 7, 7 |
| fang house | 7.5 |

w1 was 4 to 6.

## Parker's calls (12-03)
- **Stripes** may exist but must look good.
- **Geometry** may change to make things look better.
- **The void** at zone 3 and 8.10 stays empty: it is the drama.
- **The far line** is pushed back (z -40, hazed).
- **The fang's holds** keep the play.
- **A whole little house on the fang's top:** zip zone left, walk-through station, balcony over the void with a frog cheering on the railing. Done: `tele_fang_house` and `frog_cheer_tele`. The floor is a8.py's ledge -164..-155 at 725.4, and the anchor post is a ghost.

## Landed (all 8.5)
- **Cables:** cables (matte); the glossy family (14 stems).
- **Towers:** lattice bays (6 variants each, placed by bays()).
- **The fang:** the fang, its horn, and 4 chalk variants.
- **Backdrop:** the far line; the shoulder cards.
- **Buildings:** the low and high roofs (real roofs); the high station house; the fang house and frog; the chair shed and tar roof.
- **Held and moving:**
  - the gangway (worn warning plate);
  - the counterweight (worn red bands kept);
  - the gondola cars;
  - the maintenance, head and p3 decks;
  - the dock ice;
  - the wind engines.
- **Course:**
  - towers on a7's deck;
  - cable lengths alternate their flip;
  - the chalk holds' solids wear their variants;
  - the house wired;
  - the chair shed's crest and line.

## Next, worst first (w3 review)
1. **The wides:** the lattice still reads as a forest. Check what `bays()` actually draws per bay in game (it does pick a variant per bay in a8_dress), and weigh the tower count.
2. **Not on the queue:** `tele_gondola_parked` and `tele_perch` (8.2, 8.3).
3. **Not started:** `tele_landing` and `tele_grate` (grating), `gondola_dead_tele`, `tele_fang_anchor`, `chair_tele`, `tele_platform_post`, `tele_face_c` and `_d`.
4. **Course-side:**
   - `tele_level_plate` floats (a8_dress, about line 733);
   - the counterweight columns' cable ends hang at 721 and 728;
   - pylon 2's leg ends in the air (a7 7.9);
   - pylon 1's engine mast sits 0.55 m behind its frame;
   - the high deck's game-drawn ice and planks;
   - two black blobs in the sky by 8.1's hanger.
5. **a9's** (for its pass): icicle rows float at 790.5; `glaciar_tunnel_back_wall` runs 3 m into the high house.

## 12-05: where it stands (w4, `W4_SHEET.jpg`)

| Scene | Score |
|---|---|
| 8.1 | 8.5 |
| 8.2 | 8 |
| 8.3 | 8 |
| 8.4 | 8 |
| 8.5 | 8.5 |
| 8.6 | 8 |
| 8.7 | 8 |
| 8.8 | 8 |
| 8.9 | 8 |
| 8.10 | 8 |
| 8.11 | 7 |
| zone 3 | 8.5 |
| way in | 8.5 |
| way out | 7 |
| wides (lower, middle, upper) | 6.5, 7, 7 |
| fang house | 8.5 |

Landed since w3, all 8.5:
- pylon 2's foot and knees;
- the landing and grate;
- the parked gondola and perch;
- the dead gondola (its head tilts with the swinging body: hold the `*_head` child level in code, or make it a static deco);
- the fang anchor (its post is set back; the zip cable ends on its beam);
- the chairs.

Next, worst first:
1. **The wides' lattice forest:** look at the tower count with fresh eyes. `bays()` already picks a variant per bay, so check what the game draws.
2. **The high deck's game-drawn kinds:** the ice is cyan with ruled ticks, the black ice a blue bar, the planks saturated honey. Skin them or re-tone those kinds (8.11, way out).
3. **`tele_platform_post`:** a plain orange bar (way out). Not started.
4. **`tele_face_c` / `_d`:** still strata (upper wide). Not started.
5. **`tele_level_plate`:** hangs off its leg into the air (a8_dress about line 733). It wants a narrower plate on the leg, or a bracket.
6. **The counterweight columns' cable ends** hang at 721 and 728. Pylon 1's engine mast sits 0.55 m behind its frame.
