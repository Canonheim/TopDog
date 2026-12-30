# Playtest notes, 12-11 (Parker, notes mode, build 0.3.170)

Notes only. Each note has Parker's words, his picture, what's going on (read from the code), and a plan. No fixes until he
says. The numbers carry on from NOTES_1205.md (last: 291).

## 292. The garden's mushroom button (4.3): a red cap

![292](shots/292.webp)

> "make the top of the button mushroom red"

**What's going on:**
- **The button:** this is note 227's mushroom button on L2, the launch platform of 4.3 (`tools/peak/areas/a4.py` lines
  321-338, `BUTTON = (-242.4, 277.5)`). Stand on it or grab it and it sinks 0.15 m. The column's wind and spores then run for
  10 s.
- **The model:** it has no model of its own. It borrows the frog's cream toadstool stool, `jardin_toadstool_stool`, at 0.8
  (`model="jardin_toadstool_stool", model_scale=BUTTON_S`). The a4.py comment already says "until a button of its own is made".
- **Why the cap can't just be recoloured:** that glb is one node and one mesh, painted from the shared atlas. Movers take no
  tint, and a tint would turn the stem red too. The frog's stool in `a4_dress.py:557` uses the same stem, so changing that
  model would turn the frog's stool red as well.

**Plan:**
1. A maker makes the button its own model, `jardin_button_toadstool` (a new stem). It has the stool's exact outline and size
   (the solid is the traced outline, so what is drawn stays what is touched) and its foot as the origin. The cap is a
   saturated red, matte, with a few pale spots so it reads as a mushroom and a thing to press. The stem stays cream.
   Reviewer gate 8.5, seen at the close frame and the zoom-out.
2. Wire it in `a4.py`'s `spore_button` mover (`model="jardin_button_toadstool"`). The frog keeps the cream stool.
3. Check: a4's sweeps (ZFIGHT 0, FLOAT 0), and a frame of the button up and pressed.

**State:** DONE 12-16. `jardin_button_toadstool` (r3 8.5 PASS, first review): red cap, pale spots (Parker 12-15: "it can have
the spots its fine, its small"), cream stem, on the stool's outline. The first piece made in Sculta. Wired in a4.py; the frog
keeps the cream stool. Stood on in the game: it sinks and the wind starts. Lint 427/0; `--peak --peakrules --peakride` fails=0;
a4's sweeps all 0.

## 293. The temple serpent's tail (5.8, 459 m): remove the lump

![293](shots/293.webp)

> "remove this lump."

**What's going on (corrected 12-11 from his second picture, 296: the column stands by the frog's room at the serpent's west
end, so it is the tail, not the neck):**
- **The piece:** the serpent's tail, a solid curl of stone on the exit ledge's east end, climbed from the ledge onto
  vertebra 1 (`tools/peak/areas/a5.py` lines 491-502, `SERPENT_TAIL`, note 249). Its look is `templo_serpent_tail` (landed
  12-08: carved vertebrae getting smaller to the tip; `a5_dress.py` line 740, `size=(2.3, 5.0, 1.48)`, a skin).
- **The lump:** the tan, sack-shaped mass with the small carved pug face, standing beside the cream vertebrae and filling the
  inside of the curl down to the ledge, is part of that model. The solid is the model's held outline, so part of the lump is
  very likely solid too.

**Plan:**
1. A maker re-makes `templo_serpent_tail` without the lump: only the curl of carved vertebrae, tapering to the tip, standing
   on its foot. It gets a new held outline, and `SERPENT_TAIL` takes it (the solid gets thinner where the lump was).
   Gate 8.5, seen at the close frame and the zoom-out.
2. Check the climb still works with the new outline: the tail's east face stays at least 0.87 m clear of vertebra 1, the
   reaches in 5.8's moves (up the tail, over its tip, onto vertebra 1) are each under 1.9 m, and nothing floats.
3. Check: a5's sweeps, lint, `--peak --peakrules`, `tests/peak_a5_probe --part=serpent`, and 5.8's route check.

**State:** DONE 12-16, in the game (461652a8) and tested (790e1b68). `templo_serpent_tail` re-made in Sculta without the lump (r3 8.5): an open curl of fourteen vertebrae, its tip lying on the ledge. `SERPENT_TAIL` is its new 36-point held outline, 0.91 m clear of vertebra 1; every reach in 5.8 is 1.62 m or less. To test: the climb up the thinner tail, and `tests/peak_a5_probe --part=serpent`.

## 294. The serpent's rattles (5.8, 461 m): remove them

![294](shots/294.webp)

> "just remove these rattlers on the ceiling, they dont need to be there"

**What's going on:**
- **The rattles:** three dark ringed rattles hang from the roof over vertebrae 2, 5 and 8 (`tools/peak/areas/a5.py` lines
  530-538: `RATTLE`, `FANGS = [SERP[1], SERP[4], SERP[7]]`). Each is a `wet` solid in the play plane, skinned
  `templo_fang` (`a5_dress.py` lines 729-731). Under each there is room only while the vertebra below is in its trough. That
  is 5.8's squeeze ("under one there is room only when the vertebra below is in its trough", a5.py line 488).
- **Their warning:** E18's shake (a5.py lines 818-820, note 256): each rattle shakes as the vertebra under it rises.
- **It also settles a call:** the open call **256, the rattles' crush** (riders who slip back off the phantom stair are
  crushed under rattle 3) goes away with them.
- **Play changes:** with the rattles gone, the serpent's back has open headroom all the way. 5.8 becomes riding the wave
  without ducking. Its difficulty (D3) and the 5.8 camera stay as they are unless Parker says otherwise.

**Plan:**
1. In `a5.py`: drop the three rattle solids, `RATTLE` and `FANGS`, and E18's three `rattle` followers. Rewrite 5.8's header
   comment (no rattles; note 294).
2. In `a5_dress.py`: drop the three `templo_fang` skins. Check that nothing else hangs from the roof where they were (the
   roof keeps its own carving; no bare sockets left in it).
3. Check: a5's sweeps (ZFIGHT 0, FLOAT 0), lint, `--peak --peakrules`, `tests/peak_a5_probe --part=serpent`, and 5.8's route
   check. Then a frame of 5.8 at the close frame and the zoom-out.
4. Mark call 256 settled in `CHANGE_PASS_1205.md`.

**State:** DONE 12-16, in the game (461652a8) and tested (790e1b68). The three rattles, their skins and their `rattle` followers are out; the roof shows no sockets. Call 256 is settled with them.

## 295. The serpent's east end (5.8, 460 m): the brick out, slick bellies, the neck back in line

![295](shots/295.webp)

> "remove this brick, and instead have the bottom of these vertebre be non grabbable. the ones one the left should still be
> fully grabbabale. There will be a little gap but the non grabbable surface would make it really hard to get in anyway so
> it's fine. Make the final vertebre move in line with the others again."

(In his picture the brick, crossed out, is the dark block under the last vertebra by the head. The purple boxes mark the
bottoms of the five eastern vertebrae, 5 to 9.)

**What's going on:**
- **The brick:** this is vertebra 9's ram (note 256, a5.py lines 512-527). The neck rises only 1.2 m on a slick block 1.8 m
  deep under it (`_shapes.append((box_pts(0, -1.5, 1.9, 1.8), "wet"))`), drawn by its own model, `serpent_segment_jade_neck`
  (12-09). It was the guard against 12-08's probe crush: a body lying on the head's ledge with a hip out over the slot was
  crushed as vertebra 9 came down.
- **The vertebrae:** each is one box, 1.9 x 1.2, all `stone` (grip everywhere: `_shapes = [(box_pts(0, 0, 1.9, 1.2),
  "stone")]`). They rise and fall 3 m on a 4 s cycle, each half a second behind the one before. Only the neck is different
  (`NECK_RISE = 1.2`, its start raised 1.8 m).
- **Non-grabbable:** the course's `wet` kind is the no-grip surface (`peaklib` line 117: `"wet": {"grip": False}`). A
  mover's shapes can mix kinds, so a vertebra can be stone on top and `wet` underneath.

**Plan:**
1. **The neck back in line:** vertebra 9 rises 3 m like the rest, from the same 459.6, with no ram block (`NECK_RISE` and the
   `neck` branch go). Its model goes back to the plain segment (`serpent_segment_jade_c`, following the dealt order).
   `serpent_segment_jade_neck` is retired, which also drops the brick's drawing.
2. **Slick bellies on 5 to 9:** each of vertebrae 5, 6, 7, 8 and 9 becomes two shapes: the top 0.9 m `stone` (grip) and a
   bottom strip 0.3 m deep `wet` (no grip). The strip is the full 1.9 m width, so its underside and the lower 0.3 m of its
   sides can't be held. Vertebrae 1 to 4 stay all stone. A model touch shows the bellies: the five eastern segments get a
   darker, polished underside band in the house's no-grip look (dark, polished, damp). That is either a maker re-making
   `serpent_segment_jade`/`_b`/`_c` as `_belly` variants, or a thin dark skin under each. The maker brief chooses.
3. **The gap Parker accepts:** with the ram gone, the slot between vertebra 9 and the head's ledge opens again as 9 comes
   down. Parker: "the non grabbable surface would make it really hard to get in anyway so it's fine." Re-run
   `tests/peak_a5_probe --part=serpent` and record what it finds there as accepted (not a fail), so the record says why.
4. **The route:** 5.8's last move becomes the neck in its trough down onto the head's ledge, at the old trough height
   (the step down from 462.0 changes). Re-check every reach in `moves`.
5. **Check:** a5's sweeps (ZFIGHT 0, FLOAT 0), lint, `--peak --peakrules`, 5.8's route check, and a frame of 5.8 at the close
   frame and the zoom-out with the bellies showing.
6. Note 294 (the rattles) lands in the same change, so the serpent's back is opened once.

**State:** DONE 12-16, in the game (461652a8) and tested (790e1b68). The ram is out and vertebra 9 rises 3 m with the rest. Vertebrae 5 to 9 have a `wet` strip, their bottom 0.3 m, drawn by `serpent_segment_jade_belly`, `_b_belly` and `_c_belly` (8.5 each): dark, polished, damp. 1 to 4 hold all over. At its lowest, vertebra 9's top is level with the head's ledge (460.2): step across. The gap by the ledge is accepted (Parker); the old probe crush there is not a fault.

## 296. The frog's room (5.8's west end, 455 m): the rock covers it

![296](shots/296.webp)

> "Also the frog's zone got covered a bit"

**What's going on:**
- **The room:** the frog's room sits west of the serpent's tail: the frog shrine (`a5_dress.py` line 707,
  `templo_frog_shrine`, x -368.8 .. -366.0, z -1.25 .. -2.4) and the pug shelves with their little figures (line 717, at
  -366.75, 456.2, z -2.2).
- **What covers it:** in his picture a big dark faceted rock mass stands in front of the room's west half, over the shrine and
  the shelves' left side. That is the rock a5's area pass laid round the temple on 12-09 (about 1,100 rock cards, "the rock's
  laps ragged, slabs stepped in depth"). One of its masses comes forward of the room's back wall (z -1.25 .. -2.4), so it
  draws in front of the shrine.
- **Which piece:** not yet known by name. A frame shot at 5.8's west end will name it (the card or deco nearest the camera
  over x -371 .. -366, y 454 .. 459).

**Plan:**
1. Shoot the frog's room (close, zoom and the left look) and name the covering piece.
2. Cut it back to the room's edge (the room's west wall at x -368.8), or set it behind the room's back wall (z below -2.4),
   so the shrine, the shelves and the frog show whole. The rock keeps covering the void beyond the room.
3. Check: a5's sweeps, and the frames again (close, zoom and the four looks), so nothing opens onto the void.

**State:** DONE 12-16, in the game (461652a8) and tested (790e1b68). It was the front rock over the west wall's cut side (z 1.3). That rock is one model now (`templo_rock_lap`), narrow at the room: nothing of it east of x -369 from 453 to 460. The shrine, the shelves and the frog show whole at every look.

## 297. The altar room's east edge (5.11, 480 m): the line still flickers (note 259 is back)

![297](shots/297.webp)

> "this line here flickers like crazy still, we gotta fix that soon"

**What's going on:**
- **The same spot as note 259** (12-05: "there is z fighting flicker on this wall"). On 12-08 COURSE-a5 couldn't find two faces
  sharing a plane, four still frames showed no flicker, and Parker's 12-09 call was "drop it unless it shows again". It shows
  again, and clearly, so it's a real defect. Still frames won't catch it; it needs a run of consecutive frames.
- **Where:** the vertical line in the back wall just right of the altar's shrine, above the sill (480), where the altar
  room's back wall ends and the exit doorway to the well begins. The pieces that meet within a few cm there:
  - `templo_altar_back_wall` (`a5_dress.py` line 769): ends at x -309.0, faces at the altar's face depth, back to z -4.0;
  - `templo_exit_door` (line 818): a skin over x -309.1 .. -306.0, y 474 .. 488.2. It overlaps the back wall's end by 0.1 m.
    COURSE-a5's suspect: it stands 2 to 8 cm in front of `templo_east_wall`;
  - `templo_peg_wall` (line 790): x -312.5 .. -309.0, up to 479.3 (just under the sill), and `templo_sill` /
    `templo_sill_back` (lines 816-817) at 479.2 .. 480;
  - `templo_east_wall` (line 519): x -309 .. -306, up to 479.02.
- **Why a line flickers:** the game's ink outline is drawn where depth jumps. Two faces a centimetre or two apart, or crossing
  each other at a shallow angle, give a depth edge that changes frame to frame as the camera moves, so the ink line blinks
  on and off. The z-fight sweep looks for faces on the *same* plane, so faces a centimetre apart slip through it.

**Plan:**
1. **Catch it:** shoot a burst of consecutive frames (e.g. 60 frames as the camera drifts 0.5 m) at 5.11's start. Diff them
   in the circled box to find the flickering pixels, then read the depth of each piece there (hide one piece at a time) to
   name the pair.
2. **Fix by separation, not by nudging:** the pair gets at least 10 cm between its faces, or one piece ends before the
   other begins (e.g. the back wall's end moves behind the door's jamb, or the door skin stops at x -309.0 with no overlap).
   Where a piece hangs over another by a few cm, that overlap is cut.
3. **Catch the kind:** extend `tools/peak/sweeps.py` with a NEAR check: two faces facing the same way, overlapping, closer
   than 3 cm in depth, reported like ZFIGHT. Run it on every area, since the same near-flush pairs flicker elsewhere
   (notes 27, 48 and 207 were this kind).
4. **Check:** the burst again (no flickering pixels in the box), a5's sweeps, and the look-around frames at 5.10/5.11.

**State:** DONE 12-16, in the game (461652a8) and tested (790e1b68). **Two causes, both fixed.** (1) The circled line is at x -306.0 (measured off his picture against the sill), not -309: the west edge of `templo_well_back` comes forward to z -1.250 there, 11 mm in front of `templo_exit_door_side` (-1.261), so a thread of the well's wall poked through the doorway's side. The side now stands at -1.10, 15 cm in front. (2) At x -309.0 that side only butted `templo_sacrifice_niche` (the engine thread's find); it laps it by 0.15 m now. The near-flush pairs round it (the exit's lintel with the roof, sill and peg wall; the altar with its niche) are 10 cm apart or more. `sweeps.py near a5`: no BLINKS, no BUTT left. To check in the game: a moving camera at 5.11.

## 298. 6.4's cam wheels (about 513 m): the bolted-on sticks are still there (note 261 not finished)

![298](shots/298.webp)

> "the weird bolted on sticks were not fixed on the gears"

**What's going on:**
- **The wheels:** the circled pieces hang off the three stepping bellows' cam wheels, under their stacked-plate bellows
  (`tools/peak/areas/a6_dress.py` lines 620-626: each a `forja_cam_wheel` on its axle from the wall, under a
  `forja_bellows_bracket`, joined by the coupling rod and the long rod to the steam wheel).
- **Note 261 (12-05) and what 12-08 did:** the arms that looked bolted to the wall were spinning, because Godot renamed the
  wheel node and the turn spun the whole model. The engine fix (5ee79b26) and the re-made `forja_cam_wheel` (COURSE-a6
  4c09730a) made only the wheel and its crank turn, with round crank fastenings. Now the model has two parts,
  `forja_cam_wheel` (turns) and `forja_cam_wheel_bearing` (still).
- **What is still wrong:** a short stick with a bolted end still angles down and out under the wheel, ending on nothing. It
  is one of:
  - the bearing's support arm (`forja_cam_wheel_bearing`, still, but drawn as a strut with a bolted foot that reaches no
    wall);
  - the bracket's knee (`forja_bellows_bracket`, re-landed 12-08 so the cam and rod clear it), whose lower brace now ends in
    the air;
  - or a crank on the wheel that still has a flat bolted end and turns.
  
  Either way it reads as a stick bolted onto the gear, not as a fixing.
- **261's open part:** the audit of every other spinner on the mountain for bolted parts was never done.

**Plan:**
1. **Name it:** shoot 6.4 at four points of a turn. If the stick moves, it's on the turning node; if it holds still, it's the
   bearing or the bracket.
2. **Fix by what it is:**
   - a support: it runs back into the wall and ends on a wall plate you can see (or the axle comes straight out of the wall
     and the stick goes);
   - a crank: a bar with a round boss and a pin, no bolted plate;
   - an orphan brace: removed.
   
   This is a maker job on `forja_cam_wheel` and/or `forja_bellows_bracket`, gate 8.5, judged mid-turn at the close frame and
   the zoom-out.
3. **261's audit, this time done:** every `turn`, `spin` and `roll` follower and every spin mover's model on the mountain
   (a1's winding wheel, a5's gears, a7's bull wheel and drum, a8's wheels and sheaves, the station's wheels, a6's lift and
   rake wheels). Shoot each mid-turn, and list any part that should be still but turns, or any strut that ends on nothing.
   Fix each the same way.
4. **Check:** the 6.4 frames mid-turn, a6's sweeps, and 6.3/6.4 still play the same (nothing solid changes).

**State:** DONE 12-16, in the game (461652a8) and tested (790e1b68). His sticks were the still bearing's two struts and their bolted feet. `forja_cam_wheel` (8.5) has one compact wall bearing now; `forja_steam_wheel` beside it had the same struts and got the same bearing (8.5); `forja_bellows_bracket`'s deep knees, which would have read as sticks next, are shallow corbels on wall plates (8.5). Step 3's audit of every spinner is `SPINNERS_1216.md`. To check in the game: 6.4 mid-turn.
**261's audit (12-16), DONE:** `SPINNERS_1216.md` (this folder). Two models turn something that should stand still, both a8's
(`tele_top_wheel`'s cable, `tele_bull_wheel_frosted`'s snow); `forja_steam_wheel` has the same bolted struts as the cam wheels.

## 299. 6.4's dynamite rung (525 m): don't respawn into a climber

![299](shots/299.webp)

> "make this dynamite not respawn if you are right there, it is respawning and bisecting us"

**What's going on:**
- **The rung:** note 58's dynamite rung, the third rung of the pier's ladder up to the slag pan's shore
  (`tools/peak/areas/a6.py` line 168: `A.beam((-286.4, 523.1), (-285.6, 523.1), 0.22, "iron", hold={"type": "dynamite",
  "fuse": 1.0, "respawn": 10.0})`). Touch it and it blows after 1 s, and a fresh stick is back 10 s later.
- **Why it cuts through you:** the engine brings the stick back on the clock alone (`stages/peak/peak_things.gd` lines
  2438-2445: once `t >= back_at` the body's collision layer is switched back on and the stick grows in). It never looks for
  a climber in the spot. A climber who climbed past on the other rungs, or who is hanging there, gets a solid rung switched
  on inside the body, and Jolt pushes the pieces apart (the "bisecting").
- **Other holds do the same:** the crumble rungs, brittle ledges and wind rungs come back by the same `back_at` clock (lines
  5582-5630), with no check either. Some moving pieces already wait ("Home again once nobody is near", lines 3581 and
  4604), but only for the local player, by distance.

**Plan:**
1. **Engine (the Director's):** a hold whose time is up comes back only when its spot is clear: no climber's body part (any
   climber, not only the local one, since the host decides) within its outline grown by about 0.4 m. Until then it waits,
   and checks again each tick. It still grows in when it does come (the 0.35 s tween). One rule for every hold that respawns
   (dynamite, crumble, brittle, wind rungs), so nothing comes back inside anyone.
2. **Online:** the host decides when it comes back, as now (the clock lives in the host's sim). Owners only show it.
3. **Check:**
   - a new `--peakrules` case: a climber parked on the dynamite's spot when its 10 s run out; the stick doesn't come back
     until they move away, then it does, and they are never crushed or pushed;
   - the same with a crumble rung;
   - the current batteries stay green.

**State:** DONE 12-16, in the game (461652a8) and tested (790e1b68). `_spot_clear` in `peak_things.gd`: every `back_at` road (dynamite, crumbled, rotten and
brittle holds, hanging rungs, the growing icicles) waits while any live climber's part is inside the outline grown by 0.4 m.
A growing icicle stops growing while someone is under it. Test: `--peakrules` (six new lines, "note 299").

## 300. 6.7's flap in the baffle window (about 545 m): bigger, to cover the hole, with the hinge in the right spot

![300](shots/300.webp)

> "make this thing bigger to cover the hole, and make the hinge in the right spot"

**What's going on:**
- **The flap:** note 268's flap, moved into the play plane on 12-08. It is a6's mover `flap67` (`tools/peak/areas/a6.py`
  lines 292-301), model `forja_flap` at scale 0.82, pinned at `FLAP_PIN = (-241.25, 546.1)` on the window's top edge in the
  baffle. On the gust's clock it rattles, swings 75 degrees west out of the window, and bangs shut.
- **Why it is short:** its plate was kept 2.0 m long on purpose. Shut, its foot stands 0.7 m over the sill's east corner and
  1.2 m over its west one, because a full-height plate would close onto the sill and the hood's top under it (the crush rule).
  That leaves the lower part of the window open, the "hole" in his picture.
- **The hinge:** in his picture the plate's top sits below and to the side of the strap and pin drawn on the box above
  it, so it hangs from nothing you can see. Either the model's pin isn't at its origin, or the pin is placed off the
  window's top edge, or the scale moves it off.

**Plan:**
1. **Bigger:** the plate covers the whole window when shut, from the top edge down to about 3 cm above the sill and wide
   enough to lap the window's sides. A maker re-makes `forja_flap` at its real size (no 0.82 scale), with its pin at its
   origin.
2. **The crush rule, kept another way:** the plate shuts against a stop on the baffle's frame (a lip it hits), so it never
   sweeps over the sill. The closing swing slows over its last 15 degrees, so anything caught under it is pushed out east
   through the window, not crushed. The rule's check is re-run (`--peakrules` crush cases) with a hand and a foot on the
   sill as it closes.
3. **The hinge in the right spot:** the pin sits on the window's top edge, under the box's strap. The model has two knuckles
   on a pin bolted to the frame, so it's clear what it hangs from. Shoot it shut, mid-swing and open to check.
4. **Check:** a6's sweeps, the 6.7 route (the window is still passed through in the gust, as now), and the 6.7 frames at the
   close frame and the zoom-out.

**State:** DONE 12-16, in the game (461652a8) and tested (790e1b68). `forja_flap` (8.5) covers the whole window, its foot cut on the sill's slope 3 cm over it, hung from a pin in two lugs under the lintel (`forja_baffle`, 8.5) and shut against stops on the frame; pin (-241.25, 545.92), scale 1. The engine's part (f518a6f8): never past shut, the last 15 degrees slow, it yields to a climber. To test: a hand, a foot and a lying body on the sill as it closes.
**Engine (12-16), BUILT, not tested:** the `flap` motion never passes shut, closes its last 15 degrees at 25 a second (`slow`), holds
while a part of the climber is caught between it and something solid, and bangs when it meets its stop.

## 301. 6.9 La Luz (573 m): the top step out, a slope under the broken steps, and an art pass on the brown slab

![301](shots/301.webp)

> "ok get rid of this step and make the breakable steps have a slopped rock under them, instead of a slippery staircase you
> can get soft locked on. Also do an art pass on the big brown hershy bar on the right there"

**What's going on:**
- **The climb:** 6.9 runs from L8, the crack's doorstep (`forja_doorstep`, top 572.5), up the rotten steps to the chalk sill
  and out of the door (`tools/peak/areas/a6.py` lines 344-362). Every step is `rotten` (12-02: "replace the safe steps here
  with all broken steps"): grip, 1.2 s, and it goes, back in 8 s:
  - step 1 at 574.0 (x -243.4 .. -241.7);
  - step 2 at 575.5 (x -241.7 .. -240.0);
  - the chockstone, the big block, 575.5 .. 577.0;
  - **step 3 at 578.4 (x -238.8 .. -237.2), out of the east wall over the chockstone: the step he crossed out.**
- **The soft lock:** under steps 1 and 2, the top of `forja_pillar` (line 351) is a slick (`wet`) staircase. It is flat at
  573.5, then a riser, then flat at 575.0. When the steps crumble, a climber lands on those flat slick treads and can't move
  (AUTHORING law 2: "No flat slick ... limbs only work while something grips").
- **The brown slab:** the big brown board leaning on the right, past the sill outside the door, drawn as dark planks with
  ruled lines (the "hershey bar"). It sits by a7's entry (`sign_pug_arrow_east` at -226.5, 578) and is likely an a7 piece
  (near `riscos_shelf` or the stage file's), seen from 6.9's camera. A frame will name it.

**Plan:**
1. **Step 3 out:** drop the ledge at 578.4 (a6.py line 356). The way up after the chockstone is the chockstone's top to the
   sill (-237.2, 579.4). Check that reach is under 1.9 m from the chockstone's top; if it isn't, the chockstone's top is
   raised to meet it (it is rotten, so the timing stays the challenge).
2. **A slope under the steps:** `forja_pillar`'s stepped top becomes one slope, from L8's east edge (-243.4, 572.5) falling
   east and down into the crack, steeper than 30 degrees and slick. Whoever the steps drop slides off it down the crack (the
   pipe and the updraft below set them down on L6, as a miss does now: Miss A). Nobody is left standing on a flat slick
   tread. Steps 1 and 2 stay where they are, hanging over the slope on their own rock nubs. The pillar's model
   (`forja_pillar`, re-landed 12-09) is re-made by a maker to the new top, gate 8.5.
3. **The brown slab:** name it from a frame. Then an art pass by its owner's maker: rock or timber in the area's language,
   no ruled stripes, seated at its foot, judged at 6.9's zoom-out and look-around.
4. **Check:** a6's sweeps, 6.9's route check (the moves without step 3), a probe that drops a climber on the slope (they
   slide, never stick), and the 6.9 frames again (a6's 6.9 and 6.9z are still under 9 from the look-around pass).

**State:** DONE 12-16, in the game (461652a8) and tested (790e1b68). Step 3 is out. Under steps 1 and 2 `forja_pillar` (8.5) is one slick slope of 49 degrees into the crack, the steps on rock stubs of the back wall. The chockstone (`forja_chockstone`, 8.5) climbs east to 577.9, so the sill's end is 1.7 m from its top (it was 2.45). The brown slab was the stage file's `st 74`: ST's part, done (`st_garganta_scree`, 8.5). To test: nobody can stay on the slope; chockstone to sill inside its 1.2 s, without step 3.

## 302. The flags (12-14, no picture): one moving flag only, never a still one beside it

> "Fix the flags so there is only the windsock that moves instead of one doesnt move and one that does"

**What's going on (every flag and sock on the mountain, read from the built course 12-14):**
- **Two kinds of flag:**
  - The kit's `streamer_pole` carries its own modelled streamer (a node named `streamer`), frozen, streaming one way.
  - Inside a wind box, the game hides that frozen streamer and flies its own (`stages/peak/peak_zones.gd` lines
    3030-3090, note 270: "ONE STREAMER A POLE"). Outside any wind box nothing is hidden, so the pole keeps its frozen flag.
  - So the same flag moves on one ledge and is frozen on the next.
- **Where the frozen ones are:**
  - **Poles outside a wind box** (frozen flag): a7 (-209.5, 589.9) and (-205.2, 653.5); a9 (-283.4, 786.0), (-280.6, 843.2),
    (-285.0, 846.0), (-284.3, 867.8), (-293.6, 873.3), (-294.3, 880.1).
  - **Poles inside a wind box** (the moving one): a7 four, a8 three, a9 one.
  - **Socks:** a7's two and a8's two move (wind followers, a8's about their eyes with `pivot`). **a10's eight
    `tormenta_wind_sock`s don't move at all.** They stand in the storm's wind, but no follower turns them, and the engine
    flies no streamer from a sock (note 270).
- **So a player sees:** a frozen flag next to a moving one (a7 at 589.9 beside the pole at 578.2; a9 everywhere but 838),
  and a10's socks frozen in a gale while a8's swing. That is "one doesnt move and one that does".

**Plan:**
1. **Every pole flies one moving flag, wind box or not.** The engine hides every `streamer_pole`'s frozen `streamer` and
   flies its own streamer from every pole on the mountain. Outside a wind box it flies in a light still-air drift (hanging
   mostly slack, a slow lift and fall, a small flutter), so no flag is ever frozen. Inside a box it flies as now. One rule
   in `_streamers_in`, so no area has to place a wind box just for a flag.
2. **Every sock moves:** a10's eight socks get the wind follower like a8's (`mode="sock"`, `pivot=(0.45, 1.44)`, flip-aware),
   so they fill and droop with the storm's gusts. a10 is not started (its area pass waits), so this goes in its pass.
3. **No pole with two flags:** check in frames that each pole shows exactly one flag (the moving one), at a7, a8, a9 and a10.
4. **Check:** lint, `--peak`, and frames of a7's and a9's flags, a10's socks in a gust and out of it.

**State:** DONE 12-16, in the game (461652a8) and tested (790e1b68). Every `streamer_pole` flies one moving flag, wind box or not, and its
modelled streamer is never drawn (`peak_zones.gd` `_streamers_in`/`_frame_streamers`, `peak.gd` `_deco`). Two old causes of
double flags went too: a pole in two wind boxes flew two, and a pole dressed late kept its frozen one. A hanging sock stirs a
little instead of holding still, and always droops down. a10's eight socks still need their follower (its layout).
