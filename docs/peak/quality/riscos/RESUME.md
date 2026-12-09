> **12-09: a7 was REMADE (note 269). This page is the old art pass's history.** The remake's record and where it stopped
> (paused by Parker at 90% usage, before the scene review) are in `REMAKE_1209.md` ("STOPPED HERE"), this folder.

# Los Riscos del Viento (a7) art pass: where it stands (12-03 night)

Parker's word, 12-03: "Do the next 2 areas if you can" (a7, then a8), once Top Dog gave the all clear; stop at 80% usage.
The pass follows the a6 method:
- the makers' brief is `Top Dog Kit\docs\RISCOS_MAKERS.md`;
- the reviewer's brief is `RISCOS_REVIEWER.md`;
- the law is `RISCOS_RULES.md`;
- one maker per model, with a reviewer gate at 8.5;
- the REVIEW_LOG rows are "a7 w1" to "a7 w4";
- the frames are in `frames\` (w1 to w4), with the sheets `W1_SHEET.jpg` to `W4_SHEET.jpg`;
- the landed models are listed in the kit's PARTS.md, section "a7 art pass, 12-03".

## Scenes (w4, before the late fixes below)

| Scene | Score |
|---|---|
| 7.1 | 8.5 |
| 7.2 | 8 |
| 7.3 | 8 |
| 7.4 | 8 |
| 7.5 | 8 |
| 7.6 | 7 |
| 7.7 | 7.5 |
| 7.8 | 6.5 |
| 7.9 | 5.5 |
| 7.10 | 6.5 |
| zone 3 | 6 (8.5 with a8's far line hidden) |
| zone 4 | 7.5 |
| zone 6 | 7 |
| zone 8 | 6 |
| way in | 8 |
| way out | 7.5 |
| wides (lower, middle, upper) | 8, 8.5, 6 |

No scene is at 9 yet. w1 was 4.5 to 6.5.

## Landed (37 stems, all 8.5 or more)
- **Rock and chalk:**
  - shoulder_a..d
  - tower_low/mid (re-fit to the game's light)
  - tower_body_low/high
  - arch_body
  - west_face
  - balcon
  - balcon_back
  - gully
  - gully_roof
  - counter_slope
  - cornice
  - cornice_body
  - colony_cliff
  - chalk_lip_balcon/_nidos/_gully
  - face_slab
  - face_body
  - horn
  - horn_stalk
  - keyhole_fin
  - fin_body
  - needle tops and bodies a/b
- **Held and new:**
  - flint_knob and flint_knob_shade (wired)
  - flint_nose
  - fence_frame and fence_rail_a/b/c (wired)
- **Wood:**
  - dead_tree (held outline wired from `tools/peak/areas/riscos_dead_tree_outline.json`)
  - dead_tree_crown
  - far_bough
  - snag and snag_trunk
  - branch_break_a/_b, with their break piece riscos_deadwood_shard (wired)
- **Station:**
  - wheel_backboard
  - wheel_drum
  - cable_station_low_tele (a8's house)
- **a6:** forja_basalt_shard (the crack steps' break piece).

## Course and code fixes made in the pass
- **a6:**
  - the back card stops at x -236 above 578;
  - the cave layers are capped at the region's top and shown only up to 1 m over it.
- **Far cards (deco z <= -10)** take no sun shadow. This is the cel shader's new `shadow_free` instance uniform, off by default elsewhere.
- **Moved into place:** the horn's flag on the stalk, the haul cable at its origin, the post stumps on R3 and R4's tops.
- **Two more fixes:**
  - the cornice's grey flint seam is now in clusters;
  - the breaking branches no longer get floating crack strokes.
- **Plank tone:** the cliffs' `wood2` is now #B89464. It reaches only plain plank solids: the fitted plank models are not tinted (`peak_fit.gd` TINTED), so the planks still read honey-orange.
- **a6 6.7:** the cross-gust's vent pipe (Parker's call 12-03).

## Open, in order
1. **Parker's calls:**
   - `ex_riscos_tower_top` (7.8 to 7.10, the biggest holder; he praised its painted lines on 11-13, which the standing no-strata law rules out);
   - `riscos_scaffold`, and whether a8's lattice towers stop at a7's deck or the scaffold gives way;
   - page 7.7's struts;
   - the deck frame's re-tone, which goes with the scaffold.
2. **a8's `tele_far_line`** (a8_dress.py line 452): its painted haze foot shows as flat pink and cream planes over a7's zone 3, 7.6 and zone 4 once a8 is shown. a8's pass owns it.
3. **The planks:** pale dry plank variants for the cliffs, or a lifting tint in peak_fit for a7.
4. **The far valley card's own kraft edge and foot** show at zone 6. It is a shared backdrop piece (peak_valley_panorama), so this is Parker's call.
5. **Loose ends with no owner yet:**
   - a yellow stick floating over zone 3's flag;
   - a dark pole at the right edge of all three wides;
   - a8's flat red gangway at the way out;
   - a8's pylon legs in the upper wide's sky.
6. **Touches:** R2's whitewash in riscos_face_slab sits at x -239.6..-238.1, while its nest is at -241.6.
7. **A w5 shoot** of all 19 cameras after the late fixes: the far cards' shadows, the cave, the station house.

## 12-04 night: where it stands (w6, `W6_SHEET.jpg`)

| Scene | Score |
|---|---|
| 7.1 | **9** |
| 7.2 | 8.5 |
| 7.3 | **9** |
| 7.4 | 8.5 |
| 7.5 | 8 |
| 7.6 | 8 |
| 7.7 | **9** |
| 7.8 | 8.5 |
| 7.9 | 8 |
| 7.10 | 8.5 |
| zone 3 | 8.5 |
| zone 4 | 8 |
| zone 6 | 8.5 |
| zone 8 | 8.5 |
| way in | 8.5 |
| way out | 8.5 |
| wides (lower, middle, upper) | 8.5, 8.5, 8 |

Parker's 12-03 calls, all done:
- **The tower top:** remade (53e990f3).
- **The planks:** a7's own dry set, `fit_drywood_*`, through peak_fit's new `wood_set`, lifted 12-04.
- **The scaffold:** the Director's judgment. a8's towers stand on a7's deck at 688; every leg sits in a bolted iron shoe; the 7.7 leg is upright with a knee; the front post and deck frame sit on rock (0b8bc02e, f3c523ab).
- **Zone 6:** the pink band and edge were a8's far line, now gone (z -40).
- **The brace:** faded held red; its rotten middle breaks into riscos_deadwood_shard.

Left:
1. **a8's pylon 2 leg** ends in the air at 7.9 and the upper wide (a8_dress `bays(-192.5, 14, top=719.4)`, foot 663.4). It needs a design: a raking bracket to the horn, or a foot on rock.
2. **fit_drywood's straps** are in the kit's rust and show as clipped orange tabs under every deck: re-tone them.
3. **The planks' median** is about 10 under 165 (p75 174-179).
4. **The shoulder's plain fields** at 7.4 and the way in.
5. **The rock bodies** at 7.5, 7.6 and zone 4 are a level of detail short.
6. **Zone 8:** a8's far-line masts show through the scaffold bays.
7. **R2's whitewash** sits away from its nest (face_slab).

## 12-05: where it stands (w7, `W7_SHEET.jpg`)

**At 9:** 7.1, 7.3, 7.4, 7.7 and the way in.

**At 8.5:** 7.2, 7.8, 7.9, 7.10, zone 3, zone 6, zone 8, the way out and all three wides.

**At 8:** 7.5, 7.6 and zone 4.

Done since w6:
- **Shoulder:** its plain fields are broken up (73d9131b).
- **Dry planks:** the straps are dark iron (0d0a6b0c).
- **a8's pylon 2:** now stands on rock through `tele_pylon2_foot` and `tele_pylon2_knee` (the reviewer: a structure on rock, not clutter).

Left:
1. **The rock bodies** are still big plain planes: tower_body_high, cornice_body, arch_body, horn_stalk. Each wants a fractured mass and a crease.
2. **bull_76's cream crossarm** clips at 7.10.
3. **a8's pale far-line masts** stand in a7's scaffold bays.
4. **Owners still to name** with an owner mask: the dark pole at the wides' right edge, and an ochre bar on the stage.
5. **The shoulder's ledges** went warm tan; they want a step of blue.
6. **Reshoot the way out** without a7's title card.

**12-05, after w7 (not yet shot):** the rock bodies got their third level for 7.5, 7.6 and zone 4.

| Body | Commit | Review |
|---|---|---|
| `riscos_tower_body_high` | a91d6c7d | reviewer 9 |
| `riscos_cornice_body` | 6822ac26 | 8.5 |
| `riscos_arch_body` | 50afa4f7 | 8.5 |

What each did:
- **Tower body:** broken-off corners and creases.
- **Cornice body:** a crease per mass and fractured chunks.
- **Arch body:** broken corners and leaning creases.

Next:
- shoot 7.5, 7.6 and zone 4 (w8);
- re-check the cornice body's seam against the new tower body;
- re-tone `riscos_tower_body_low` and `_high` together: the body lands at 85-114 against the 105-135 band.
