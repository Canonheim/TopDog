# La Chimenea (a6) art pass: where it stands (12-01, after w4)

The method is the one the earlier biomes used:
- Makers' brief: `Top Dog Kit\docs\CHIMENEA_MAKERS.md`; reviewer's brief: `CHIMENEA_REVIEWER.md`; the look law: `FORJA_RULES.md`.
- One maker per model, with a reviewer gate at 8.5.
- Every scene goes to 9, then Parker's sheet.
- REVIEW_LOG rows are under "a6".
- Frames are in `frames\`, with sheets `W1_SHEET.jpg` .. `W4_SHEET.jpg`.

## Landed (all at 8.5 or more)
- **Walls and rock:**
  - `forja_flue_far_wall` (b8eab780), the rock example
  - `forja_hall_wall_low` (re-landed 5e9dccc6), the masonry example
  - `forja_hall_wall_high` (683edf29)
  - `forja_crack_back_wall` (af97090a)
  - `forja_crack_roof` (f7ee6ba4)
  - `forja_flue_crown` (417cf54a)
  - `forja_flue_west_wall` (cf41ee95)
  - `forja_east_wall` (84073457)
  - `forja_crack_east` (5b0b1e4b)
  - `forja_pillar` (1378c953)
  - `forja_pillar_root` (eeea2c6c, NEW, wired a7f89bd8)
  - `forja_basalt_fin` (7a52b9f6)
  - `forja_chalk_overhang` (034afcd2)
  - `forja_hall_roof` (d33bfa6d)
  - `forja_west_wall` (1f7dcff8)
  - `forja_west_return` (371fdb4a, NEW, wired 1569d5f7)
  - `forja_door_head` (31705487)
- **Iron and machines:**
  - `forja_great_mask` (e3c99331)
  - `forja_mask_tongue` (9af375f0)
  - `forja_furnace` (8c908311; the scorch card is cut)
  - `forja_hammer_pier` (15d1401a)
  - `forja_bellows_shelf` (c6afb98e)
  - `forja_bellows_frame` (88f5bf1c)
  - `forja_chain_links` (5d69dbf1)
- **Held ledges:**
  - `forja_pier_landing` L5 (b663be65)
  - `forja_chalk_sill` (7f7f924c)
  - `forja_crack_steps` (295ec86f)
  - `forja_chockstone` (03050513)
  - `forja_doorstep` L8 (bdbb18c1)
- **Course:**
  - the mouths' lights moved into their recesses;
  - SKY is #A6C8DA;
  - the slit's sky card is in;
  - the daylight column card is cut;
  - st's well cards are cut at the door, and the well cap ends at x -294 (e4621006).

## w4 (7027c896, `W4_SHEET.jpg`)
- **Reads:**
  - The hall corner's slot is closed.
  - Nothing floats: the pillar foot, the fin, the chain, the bellows frame, and 6.9's last ring on its bolt stub.
  - The door's pug is centred under the cap.
  - The hall, the pier, the shelf and L5 read as stone.
- **Holders:**
  1. **`forja_furnace`: the coal is still cold.** It is luma 5.6, against the banked mouths' 79, even with the light inside the recess (a6.py, the MOUTHS loop: k 2 at z -2.85, y +1.4). The next step is to compare the furnace's coal faces and colours with forja_hall_wall_low's banked coal (tops #6A4835); this is the furnace maker's job.
  2. **Clipped white under the crack lamps.** Two ways to fix it: take each top down a step against the measured lamp, or dim the crack or door lamps a little, course-side.
     - `forja_chalk_sill`: zone 8, 5,808 px with the doorway; the way out, 3,580.
     - `forja_chockstone`: in zone 8 it is part of the 2,596 px it shares with the steps; at 6.9, 152.
     - A thin highlight on `forja_doorstep`'s top edge: about 257 px.
  3. **`w4_wide_upper`:** a6's own z -6 shell card is a flat maroon field over about two-thirds of the upper chimney's west half. It needs a new back mass there. It shows in the wide only.
- **Not yet made:**
  - the hot things: `forja_mouth_hood`, `forja_slag_pan`, `forja_pan_back`, `forja_dead_crust`
  - the machines: `forja_smelter`, `bellows_forja`, `forja_cam_wheel`, `forja_bellows_bracket`, `drop_hammer_forja`, `anvil_great_forja` (it stands 0.65 m before the pier's copings, but reads seated at the game camera), `forja_wall_jib`
  - the remaining held ledges: `forja_charging_step`, `forja_loft_lip`, `forja_pier_head`, `forja_basalt_shelf` L7, `forja_landing`, `forja_bellows_deck` (no iron under it)
  - `forja_rung_pier`, `forja_roof_split` (clipped white through the crack roof's fissure)
  - the re-tones: the vent pipe ribs, `forja_pipe_strap`, the pan's counterweight chain to black iron, `bellows_great` to black leather and dark boards
- **Then:** a scored scene review of every a6 camera (w1's method), and makers for what holds each scene.

## Open for Parker
- The pan chains' tops end in the open slot behind the roof (y 541, z -2.6). Three ways out, from the hall roof's maker: bring the chains to z -1.1 or further forward with rings in the roof; carry the roof's underside back to the wall (depth 4.8 m); or give the chains their own iron hanger beam.
- When the chockstone breaks, `peak_things.gd` `_chunk_look` (around line 2951) swaps it for plain tan boxes (#A99C86) for 1.2 s. The flint knob on its top floats for the 8 s it is gone.
- The east wall's two ring sockets sit in 6.7's climb band (FORJA_RULES 7 against the brief).
- The two bone statues (a6.py 316-317) and the pan chains' red beside the holdable chain.
- In every w4 frame the climber lies limp after the warp; w3 had him standing. It may be a code change since w3.

## 12-01 (after the weekly reset): the machines and the rest landed
All at 8.5+, committed, not pushed. The w4 holders are handled: the furnace's coal tops are tilted (ead4c31a) and its light is 2.6; the chalk sill (a3b7abbd), chockstone (a87c386f) and crack steps (276f122c) are re-toned to the measured lamp; the crack lamps are down 15% (96126436).

**Landed since w4**
- Rock and walls: roof split, flue back west (NEW, wired 1a8edb5e), hood (aa665747), forge hood ribs.
- Pan: slag pan, pan back, pan cradle (12ca821a; the chains now sit in its shackles at z -2.93), dead crust, slag rafts.
- Machines: smelter, anvils (great 3909debb, small 16128123), drop hammer, lift wheel (peg at rest under the tail), wall jib (P1 re-placed), bellows_forja, cam wheel, bellows bracket, bellows_great (lug; the crank rod is re-aimed to it).
- Drive rods: the bar plus forja_rod_eye (NEW), with rod() rewired (23d98a85); steam wheel and rake wheel with long pins.
- Pipes: vent pipe (the hearth flue re-seated), pipe strap, branch pipe (into the standpipe), hood pipe (hung; meets the flue pipe at 549.02).
- Ledges: steam grate, charging step L2 (seated on the furnace), loft lip L3 plus loft floor (NEW, wired 15b3eb4f), bellows deck L4, L6 pier head (back to -3.59), L7, landing (back to the door head).
- Hut and floor: floor (carried to the wall, level stones under every foot), smith hut, hearth (its light in to z -1.2), little bellows, tongs rack (both re-placed), quench trough (the door trough moved), coal heap, rake, cool boss (corbelled into the furnace).
- Iron details: rung pier, tapping floor, shore, shore bracket, hopper front and back, staple (sweeps' skin check fixed, 3c8cc5b6), baffle (the flap moved onto its hinges).

**w5 (18778f67)**
- Nothing floats and every rod ends on a pin.
- Still holding then:
  - the furnace coal, since lit to 2.6;
  - the sill and chockstone clip, since the lamps went -15%;
  - the shore's hot band, since remade;
  - the upper wide's card, since the back west mass covered it.
- A w6 frames round is owed to confirm all of these.

**Running at this note:** forja_flue_pipe, forja_chain_heavy (NEW, a black-iron a6 copy of counterweight_chain: switch chain() to it), forja_rung_stubs, forja_grille_bar, forja_flap.

**Not yet made:** forja_air_pipe, forja_feed_pipe, forja_chain_stub, forja_dynamite_box, forja_flint_knob, forja_floor_kerb, forja_frog_smith, forja_grille_bar_snapped, forja_hut_sill, forja_ledge_block, forja_ring_bent, forja_ring_side_pin, forja_stair_door, papel_tatters / pug_mask_iron / torch_wall / iron_ring_pin(_long) (shared stems: check before touching), grass_tuft_dry.

**Then:** w6 frames, a scored a6 scene review (every camera to 9), then Parker's sheet.

**For Parker (code or play, his call)**
- Animation:
  - the bellows' per-part motion (sole stays on its bracket; recipe in bellows_forja's PARTS line);
  - the cam sits behind the sole;
  - the lift wheels can't really lift the hammers;
  - the rake handles following the rafts.
- Collision: grates 2 and 3 are 0.256 m deeper than drawn.
- Tint: a per-placement tint for the cool bosses.
- Breakables: the chockstone's tan chunk look.
- Open calls: the pan chains' tops at 541, the east wall's sockets, the bone statues.

## 12-02 (night): EVERY a6 SCENE'S ART AT 9. Parker's sheets are ready.
**Sheets:** `CHIMENEA_AT_9.jpg` (every scene at its last frame, with its score) and `CALLS_FOR_PARKER.jpg` (his calls, a frame each). Both are built by `parker_sheets.py` in this folder.

**Scores (REVIEW_LOG "a6 w6", "a6 w7", "a6 w8"):**
- PASS at 9: the way in, 6.1, 6.2 (w8), 6.3, 6.5, 6.6, 6.7, 6.8, zone 5.
- a6 art at 9, held only by Parker's calls or a7's art:
  - 6.4 and zone 3: the bellows sole (animation code);
  - 6.9: the reaching statue;
  - zone 8: the chockstone's tan chunk code, and a7's cream lip;
  - the way out: a7's strata and its clipped balcony.

**What closed it:**
- The limp climber was a game bug: warps moved the crumpled pose. Top Dog fixed it in 6ae3a844, with `Climber.standing_pose`.
- Frames w6 (ee7f33c8), w7 (bd0d90c6), w7b (3dae9141) and w8 (e0ff3c2e).
- `forja_furnace`: the coal re-toned (r4, ff82594a), then the bed heaped (r5, fa2cd7a1). FORJA_RULES 3 has a written exception for it: its lit tops are about L88-98, against the banked mouths' 52.
- `forja_chalk_sill` re-toned to the w6 light (9854f256). It never clipped: the white near it is a7's `riscos_chalk_lip_balcon` and `riscos_balcon`. `forja_crack_east` needed no change, for the same reason.
- `anvil_great_forja` (3996df79): a pale steel lip, a scaled head and the horn. Its held face is wired to the horn's outline (2b5909a5).
- `forja_dynamite_stick` remade with a fuse (2bce567e). It now measures 1.07 x 0.46 x 0.25; the body is inside the old box. `forja_dynamite_box`'s sticks were brought into its family, with the box's own build (0c32941c).
- The slit's sky card: SKY #A6C8DA, then #718894 (too dark), then #99B6C8 (44b2545f), about L163 at 6.9's foot with no clip.

**Touches left (none holds a scene):**
- forja_furnace:
  - the back row is one height at both ends;
  - a few bare block faces show between lumps;
  - the mouth's back wall takes no warmth.
- The anvil lip clips warm white in places, and the sill's east top touches 251-254.
- The hammers' crowns still read a little like kennels.
- At the way in, a 10 px dark slot at x 506-517, with no deco owner found (likely a seam between st's well and the west wall).
- At the way out, a navy strip, owner unconfirmed.
- At 6.5, an empty beam pocket.
- At 6.8, a chain bit with no staple.
- The dynamite box's sticks read a little pink at zone 3.

**New for Parker (code), added to his list:**
- No sparks on the anvils or drop hammers: none were ever wired, and a burst at the stroke's end needs a mover hook.
- The dynamite fuse's spark ends just above the stick (peak_things.gd ~1550: end it at about (0.31, 0.02) so it burns into the crimp).
- a7's clipped chalk (for a7's pass).

Nothing pushed, nothing built.

## 12-02: PARKER'S ANSWERS TO THE CALLS (asked one by one)
Decided, not yet done. Each is his word; do them as written.
1. **The bellows (6.4, zone 3): fix in code.** The sole stays on its bracket; only the pleats and top move (recipe in bellows_forja's PARTS line).
2. **The two bone statues (a6.py 316-317): re-tone both to bone stone.** Keep them; they must stop reading as climbers.
3. **The chockstone: fix in code, AND a breakables pass.** Its chunks take its own chalk colours and the flint knob hides with it. Parker: the breaking chunks everywhere are still placeholders. Find every breakable in every finished area (a1-a6) and give its break a look in its own art. From now on, an art pass that makes a breakable also does its chunks.
4. **a7 through the door: in a7's own pass.** No a7 work now.
5. **The pan chains' tops (6.5): an iron hanger beam** across the slot behind the roof.
6. **Sparks: yes.** A spark burst at the end of each drop-hammer stroke on the anvils (6.6, zone 5), by a mover hook, following docs/LOCK_IN_EFFECTS.md.
7. **The dynamite fuse: burn into the stick.** peak_things.gd ~1550, end at about (0.31, 0.02).
- **The east wall's two ring sockets (6.7): KEEP where they are.** The brief wins over FORJA_RULES 7 here; don't flag them again.
- **Grates 2 and 3: trim the collision to match the art** (0.256 m).
- **The cool bosses: yes, a per-placement tint.**
- **The rake handles: follow the rafts** (code).
- **The three held flint knobs (zone 8): root each back to the wall and break their line** without moving the grab points.
- **The right-stick look-around: fixed cameras only.** Reviews judge the fixed cameras; what the look-around shows past them needn't be finished. Don't hold a model on it.
- **Dan's commit on origin/main (90b6da71): merge it into local main** when Parker says push. Not before.

## 12-02 (late): PARKER'S CALLS DONE ("do everything, when done, push to main")
Code (8abf770f, a735502b, afc964eb, ae355204; tests/peak_calls_probe.tscn: chunks, bellows, strike, rakes, statues, tint, all PASS):
- **The bellows:** `_frame_bellows`: the sole held on its bracket, the pleats stretched (w9: at lift 1.75 the sole stays down).
- **The statues:** tone `carved:#hex` paints the figure in one stone, a step per piece. a6: sit #6E7480, reach #6A7078 (w9b: grey stone L103 / L68, no second climber).
- **Break pieces (all areas):** `PeakThings.CHUNK_BY_SKIN / _KIND / _AREA`. The model's own box is scaled to each chunk and given a per-chunk instance-tint darkening. An uncracked breakable gets a dust puff. A rock breaks up at the end of its life (never blinks out). New pieces, each 8.5, one maker each:
  - forja_chalk_shard (a6 chockstone);
  - gruta_crazed_shard (a3 leaves);
  - templo_stone_shard (a5 slabs and pegs);
  - rotten_wood_shard (a1 planks);
  - boulder_chunk (a1 rockfall, a7 later).
  w9 frames show each break as its own material. Briefs: Top Dog Kit\docs\BREAK_CHUNKS_MAKERS.md / _REVIEWER.md. From now on, an art pass that makes a breakable also makes its piece and adds it to the table.
- **The hanger beam:** forja_hanger_beam (r1 8.5), wired in a6_dress. The chains' tops hang on its clevises.
- **Sparks:** mover def `strike`: two bounded spark bands and a clang at each hammer landing, scale 1.8 (w9b: about 39 sparks).
- **The fuse:** the spark ends at (0.31, 0.02).
- **Grates 2 and 3:** t 0.144.
- **Boss tint:** a deco `tint` (per placement). Boss 1 is #EEFFFF; boss 3 takes none (w9: it is darker in its own light).
- **Rakes:** follower how "reach": the bar is re-aimed and stretched from its crank pin to its raft's eye.
- **The flint knobs:** forja_flint_knob_held (a knob on its own boss of the wall). In game (w9c) it reads as grown, the line is broken and nothing floats once the chockstone goes. Its face read as a lid at r10 (8); see the line below for how it ended.
- **Already failing, not from this work:** peak_things_probe "wrap: a wrapping mover waiting past its far end is not solid" (0 waiting ticks; untouched code).

## Look-around pass (12-09)

The brief is `docs/peak/playtest/AREA_PASS_1209.md`. a6 has no never-built rows (`NEVER_BUILT_SORTED_1209.md` has no a6
section, `WIRING_QUEUE_1209.md` no a6 rows; a6's own list was done in `CHANGE_PASS_1205.md`), so this is note 245's
look-around pass alone. Nothing here changes how a challenge plays. **PAUSED 12-09 on Parker's word (usage at 90%): see
"Where it stopped".**

### How the frames are made

- **The test:** `tests/peak_a6_look.gd` (+ `.tscn`, COURSE-a3's pattern with a4's stands), through the one-Godot lock with
  APPDATA pointed at a scratch folder:
  `--path . --audio-driver Dummy res://tests/peak_a6_look.tscn -- --no-steam --out=DIR [--sets=6.1,6.9z]`.
  Import first (`--headless --path . --import`) whenever a glb was synced.
- **The sets (16):** 6.0w and 6.0e (the hall floor's zone, no challenge, stood at by the well and by the banked mouths), 6.1
  to 6.9 at each challenge's start, and 6.3z, 6.4z, 6.6z, 6.8z, 6.9z: those five challenges' starts lie in the zone before
  theirs (the game picks the smaller), so they are seen again inside their own zone, the climber pinned mid-route. Six
  frames a set (close, zoom, four looks), by main.gd's own sums. Exit 139 at the end of a run is the known teardown crash.
- **The sheet:** `LOOK_1209_SHEET.jpg` here (one row a set: close, zoom, left, right, up, down): the latest frames of each
  set (r4 for the ten re-shot, the r2 game frames for the six that passed at r1).

### What the LOOK_SWEEP candidates were

- **Void clump 1963 cells round (-205.6, 550.3):** sky outside the mountain's east face, past st's scree: by design.
- **Void clump 216 round (-218.6, 603.6):** above El Balcon, a7's (no a6 camera reaches it).
- **`back2` long edge at (-236, 578):** the z -6 card's strip x -236..-230 east of the east wall and its corner over the crack
  (the r1 "maroon box"): now covered by forja_body_rock and a7's new rock.
- **`back3` edge at (-236, 464):** under the floor: now covered by forja_body_rock.
- **The two `#99B6C8` cards round (-243, 570):** the slit of sky in the far wall: by design, they read as sky.

### What was done

| Commit | What |
|---|---|
| a3f694be (in the a8 thread's commit: the index was shared) | `forja_body_rock` landed, r1 8.5: NEW, the mountain's own rock cut through round the forge, an L under the hall floor and up the east side between the east wall and st's scree (frames r1 showed the flat tan body card and the z -6 card there) |
| 135d4846 | `tests/peak_a6_look`; forja_body_rock wired (a6_dress, beside forja_flue_back_west) |
| 9811bb4a | look r1's course fixes: the floor's kerb OUT (its fourteen equal lengths read as a ruled row of stamps at the zoom-out); forja_body_rock 0.6 m west into st's well wall (a chip of the body card at (-290.8, 474)) and z -2.42 (ZFIGHT 0) |
| 52c813a8, ace1e50d | `forja_pillar` re-landed r3 8.5, then r4 8.5: the display-case box gone (slab ends their own leaning planes, the foot dropped into forja_pillar_root, ends over 1.8 m in tilted plates); the drawing differs from the solid only at the foot (to 553.21) and the west face set in over the sky slit, neither on a route |
| b6793a63 | `forja_crack_east` re-landed r2 8.5: the ruled box under the doorstep broken (stepped slab ends, top corner worn back); 7.0 m wide now |
| a4cffd24 | `forja_crack_back_wall` re-landed r2 8.5: the gap's wall under the chockstone (the r1 "flat dark slot") as the crack's wet basalt; 23.85 m tall now |
| f1cd9952 | `forja_east_wall` re-landed r2 8.5: its top under crack_east slanted and stepped in the crack's slabs, the outer arris broken over forja_body_rock, a step darker; 3.68 m wide now |

The Director routed one seam to the a7 remake: a7's `riscos_face_high` stood in front of a6's back rock (8174cd1b moved its
foot out of a6's view, to y 589.4..591.2).

### Where it stands (REVIEW_LOG "a6 look r1", "a6 look r2")

| Set | r1 (frames r2) | r2 (frames r4) |
|---|---|---|
| 6.0w the floor by the well | 8 | **9** |
| 6.0e the floor by the mouths | 8 | **9** |
| 6.1 Primer Vapor | 8.5 | **9** |
| 6.2 Piedra Caliente | 8 | **9** |
| 6.3 Géiseres Gemelos | 8.5 | **9** |
| 6.3z | **9** | (not re-shot) |
| 6.4 El Fuelle | **9** | (not re-shot) |
| 6.4z | **9** | (not re-shot) |
| 6.5 Escoria | **9** | (not re-shot) |
| 6.6 La Fragua | **9** | (not re-shot) |
| 6.6z | **9** | (not re-shot) |
| 6.7 Tiro de Chimenea | 8.5 | **9** |
| 6.8 El Último Aliento | 8 | 8.5 (forja_pillar's east face a blank slate board: answered by ace1e50d, not yet re-shot) |
| 6.8z | 7.5 | 8.5 (the same; a7's riscos_face_high over the flue's back rock, answered by 8174cd1b, not yet re-shot) |
| 6.9 La Luz | 7 | 8 (forja_east_wall's level top: answered by f1cd9952, not re-shot; the pale wedge through the crack roof's split: a7's `riscos_face_low` cliff, still open in the a7 remake) |
| 6.9z | 7 | 8 (the same two) |

### Where it stopped (12-09, Parker's pause) and what is next

1. Import (`gdl.sh 900 --headless --path . --import`: the a7 remake's skins landed too, 7a75ffde), then re-shoot
   `--sets=6.8,6.8z,6.9,6.9z`, then a fresh scene review (round r3, brief in the thread's scratchpad `a6look\REVIEW_BRIEF.md`;
   rebuild it from this page if the scratchpad is gone: CHIMENEA_REVIEWER.md + FORJA_RULES + AREA_PASS's law, owners named).
   Confirm: forja_pillar r4's east plates (and its maker's touch (b): one plate under step 2's cap may jut west as a plain board
   at 6.9 close, x 733-758, y 318-370); forja_east_wall's top at 566 (its maker expected a faint 4-5 luma step, likely
   prediction); a7's face_high out of the flue's back rock.
2. **Open, a6's (model):** `forja_body_rock`'s tip pokes in front of forja_crack_east's set-back slab 2 (front about z 0.85-0.92
   against the slab's 0.47-0.6, x -233.9..-232.6, y 565..569.7): a flat grey strip about 1.3 m wide above the east wall's
   top-east corner at 6.9 / 6.9z, found by the east wall's maker. A touch for forja_body_rock's maker (the tip's front behind
   z 0.4 there), or cut its tip below 565.
3. **Held by a7:** 6.9's look-up and 6.9z: the pale wedge through forja_crack_roof's split over forja_roof_split is a7's
   `riscos_face_low` cliff showing through the fissure (the a7 remake's next item). Re-shoot 6.9 and 6.9z when it lands.
4. **Not re-checked since r1:** 6.3z, 6.4, 6.4z, 6.5, 6.6, 6.6z (PASS 9 at r1; nothing that changed since shows in them).
5. **The checks still owed (step 5 of the brief):** lint after the last .gd edit passed (`LINT 422 scripts, 0 failed`, before
   the course edits, which are Python only); the sweeps at generation are ZFIGHT 0, FLOAT 0, SEAM 0 (SKIN 9: the re-landed
   skins are drawn wider than their solids by design: pillar, crack_east, and the crack steps / flint knobs as before); the
   peak batteries `--peak --peakrules` were not run (nothing held moved: only decos and skins' looks changed).
6. **Other areas' holders seen from a6's looks (routed, not a6's):** st: the well's timber cards in ruled plank rows, a pale
   slit beside the waterfall, a yellow light leak, the striped dark cards west of the well (x < -306), and the scree slab on
   the mountain's east face drawn as ruled brown planks. a7: its remake's rock above and outside the crack.
7. **Touches (not holders):** the papel picado has one green flag (6.6, 6.7; FORJA_RULES allows nothing green but the three
   tufts); the high wall above the corbel table and the hammer pier's face are broad plain fields at the looks; the east
   corner pier is small brick-like stones; a downpipe stub ends in a U (6.0w right).
8. **PARTS.md lines** for forja_body_rock (new), forja_pillar, forja_crack_east, forja_crack_back_wall and forja_east_wall
   went to the Director in the thread's report.

## The look first (12-16): notes 298, 300, 301 and the last looks

Made the new way (`AREA_PASS_1209.md`, "12-16"): a draft layout and the Top Dog Viewer. **Nothing here is wired or tested in the
game.** Sheet: `LOOK_1216_SHEET.jpg` (one block a set: close, zoom, left on top; right, up, down below).

### What was built

- **298, the sticks under the cam wheels:** they were the still bearing's two struts with bolted feet. `forja_cam_wheel` and
  `forja_steam_wheel` (the same struts) have one compact wall bearing each; `forja_bellows_bracket`'s deep knees are shallow
  corbels (its dress size is (2.84, 0.98, 4.46): the old one would make the game rescale it). All 8.5.
- **300, the flap:** `forja_flap` covers the whole window (real size, no 0.82), pin (-241.25, 545.92) in lugs under the lintel,
  shut against stops on `forja_baffle`. Both 8.5. The engine's motion is f518a6f8.
- **301, 6.9:** step 3 out; `forja_pillar`'s top one slick slope of 49 degrees; `forja_chockstone`'s top from 577.1 to 577.9. Both
  8.5. The second basalt fin (568 .. 572) is out: it stood in front of the slope. The brown slab was ST's `st 74` (done there).
- **The scene review's holders (r5), fixed:** `forja_roof_split` 0.22 m nearer (a7's `riscos_face_low` had its back 3 to 17 cm in
  front of it: that was the pale wedge open since 12-09); `forja_crack_back_wall`'s east end at the door in three leaning slab ends
  (8.5); `forja_east_wall`'s foot coursed (8.5); ST cut `st_garganta_scree` back out of the crack.
- **The door's light** (a7's ask): 2 m west, range 12 to 4.6, so it no longer throws a hard round pool on El Balcon's wall (7.1).
  One flint knob, half sunk in the new door slab, is out.
- **The flicker check:** BLINKS 0, BUTT 0. A dark card closes the hall walls' joint at y 508 from behind.
- **PARTS.md:** rows added or brought up to date for all the stems above and 12-09's five.

### Scores

Round r5 (frames `_r4`), re-reviewed at r6 (frames `_r6`) where a set went again, and 6.9 and 6.9z once more at r8 after the door's light changed.
**Every place is at 8.5 or more:**

| 6.0w | 6.0e | 6.1 | 6.2 | 6.3 | 6.3z | 6.4 | 6.4z | 6.5 | 6.6 | 6.6z | 6.7 | 6.7z | 6.8 | 6.8z | 6.9 | 6.9z |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 9 | 9 | 8.5 | 8.5 | 9 | 9 | 9 | 9 | 8.5 | 8.5 | 9 | 8.5 | 8.5 |

### After the report: a5's two asks (12-16)

- **Card 0** (z -6) starts at x -295.8, not -297: it poked through `templo_well_back` as a dark red strip at 5.11.
- **`forja_body_rock`** (r3 8.5): its foot hangs in broken slabs 2 to 6 m under the old level line at y 452
  (`source\forja_body_rock_foot.py`; land it with a budget of 26000). Checked at 5.7, 5.10, 5.11, z15 and 6.0w, 6.0e, 6.1, 6.2.

### At the wiring

Sync these eleven: `forja_body_rock`, `forja_cam_wheel`, `forja_steam_wheel`, `forja_bellows_bracket`, `forja_flap`, `forja_baffle`, `forja_pillar`,
`forja_chockstone`, `forja_crack_back_wall`, `forja_east_wall`, and `st_garganta_scree` (ST's). Then run `a6.py` without PEAK_DRAFT.

### To test (step 3)

- **6.9's slope:** a climber dropped on it slides off into the crack, never sticks.
- **6.9 without step 3:** the chockstone to the sill inside its 1.2 s. Step 3 gave a second 1.2 s; if it is too tight, the first
  thing to change is the chockstone's own time (its hold's `t`).
- **6.7's flap:** a hand, a foot and a lying body on the sill as it shuts; `--peakrules` crush cases; the rattle and the bang.
- **6.4 mid-turn:** the bearings and brackets still, the cams clear of the brackets (7.9 cm by numbers), the rods.
- **6.8:** the pillar's solid is 0.15 m wider west and 0.2 m east, its foot 0.7 m lower (553.3), to match its drawing: vent 1's
  throw past it, and a fall down the crack.
- **The chockstone's and steps' chunks** (forja_chalk_shard scaled to the new box), and the steps' `cut_*` halves.

### cover_check's rows for a6 (looked at)

`forja_pillar`: the solid now follows the rock to within 0.25 m; what is left is its ragged edge. `forja_flue_west_wall`: the flue's
far west side, up to 1 m past its solid, where no route or fall goes. `forja_bellows_deck`, `forja_bellows_bracket`, `forja_flue_pipe`:
strips under half a metre. `forja_gust_vent`: note 267's louvres on the east wall, on purpose.

### Touches (not holders)

The bellows on their plates still look a little like handcarts at the zoom; the flap edge-on is a busy thin strip; the roof split's
block is framed square, with one small pale facet beside it; the papel picado's green flag. Since the door's light moved, the
door's own slabs are darker than the wall deeper in, and the chockstone is brighter than the opening: a cool lit lip painted down
the three slabs' east edges (`forja_crack_back_wall`) would turn it back. Look at it in the game first, where the sky is real.
