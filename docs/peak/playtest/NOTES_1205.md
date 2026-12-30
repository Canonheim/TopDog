# Playtest notes, 12-05 (Parker, notes mode)

Notes only: each is Parker's words, his picture, what's going on (read from the code), and a plan. No fixes until he says.
The numbers carry on from PLAYTEST_NOTES.html (last: 221).

## 222. The mine's sitting skeleton: into the background, fix his pose

![222](shots/222.webp)

> "put the skeleton into the background here instead of the play space and fix his pose."

**What's going on:**
- **Placement:** this is a1's statue `A.statue(-167.0, -12.28, "sit", flip=True)`, the one who kept count by his cold lantern (`tools/peak/areas/a1.py` line 234), sitting by the tally marks in the gallery.
- **Depth:** statues have no depth setting (`peaklib.statue`: x, y, pose, rot, flip), so the game builds him in the play plane, right where the climber walks.
- **Model:** on 12-02 every statue was switched to Skelly Tim (`models/skeleton_knight.glb`, `peak_things.gd` `_build_statue`).
- **Pose:** the "sit" pose was written for the old stone climber's rig, so on Skelly Tim it comes out bent wrong: knees splayed, arms out at his sides.

**Plan:**
1. Give `peaklib.statue` a `z`, and `_build_statue` a depth. Set this one back against the gallery's back wall (about z -1.4, in front of `mine_lining_gallery` at -1.65), sitting on the floor or on a crate.
2. Re-pose "sit" for Skelly Tim's rig: back against the wall, knees up, head down, one arm across his knees, the other hand on the floor by the lantern. Check his feet and seat touch the floor (nothing floats), and that he never sits in a climber's path.
3. Check the other "sit" statues on the climb with the new pose.

**State:** DONE 12-08 (engine fc16e190, 56f7e3bc: scenery statues with `z`, the `slump` pose; COURSE-a1a3 59b7b4a5): the skeleton sits against the gallery's back wall at x -166.7, z -1.4, never solid, slumped (knees drawn up, head hung, one forearm across the knees, the other hand on the floor), his lantern, rope coil and pickaxe moved round him; nothing floats.

## 223. The crystal cave's column (3.9): remove the crystal rods; the spike discs are all it needs

![223](shots/223_gruta_handoff_nubs.jpg)

> "remove these, the disks with their spikes are all we need in this area"

**What's going on:** the circled pieces are 3.9 La Columna's three hand-off holds: thin crystal rods grown out of the column with a pale tip (`HANDOFF`, `tools/peak/areas/a3.py` about line 548: holds with skin `gruta_nub`; the dress's `gruta_nub_reach`). The route today is R8, then hand-off 1, then disc 1's spikes, then hand-off 2, then disc 2, then hand-off 3, then disc 3, then the west horn. The discs (`A.spike_disc`, collars 1 to 3) turn, and their spikes cross the play plane about 10 s of every 50.8 s turn.

**Plan:**
1. Take out the three `HANDOFF` holds and their rod decos.
2. Re-place and re-time the discs so they carry the whole climb: from R8 to a spike of disc 1 as it comes round, and from each disc's spike to the next disc's. The collars are 4.8 m apart at a 20 degree slant, so this means one of: moving them closer, phasing them so the next spike is in reach while you ride, or lengthening the crossing window.
3. Run the reach checker and a 3.9 probe so the climb stays possible.

**State:** DONE 12-08 (COURSE-a1a3, 7f104b44): the rods and nubs are out. No two discs' spikes ever come within a reach with the landed models, so each hand-off is a short F2 fling (about 2.8 m up) onto the next disc's spike: the discs turn slower (a turn in 72 s), collars 2 and 3 a little lower, each 11.5 s behind the one below; R8 is 0.5 m higher so the first spike is a reach. **3.9 is now D5** (a fling onto a moving thing). Longer spike heads (a model change) would make the hand-offs plain reaches again, if it plays too hard. **Parker's call (12-09):** keep the flings (D5).

## 224. The west horn (3.9 to 3.10): slide in and out of the block on its right

![224](shots/224_gruta_west_horn.png)

> "have this spike move in and out of the brick to it's right"

**What's going on:** the long spike is `gruta_west_horn`: a level beam 7.7 m long from R9's slab (x -324.3) west over the column to a point at -332 (a3.py about line 555). It is static; you reach it from disc 3's spikes and climb on to R9.

**Plan:**
1. Make the horn a mover: a timed path from out (today's place) to in (slid east into R9's slab, its tip at about x -324), a piston out of the block.
2. Time it with the discs' 50.8 s turn, so the window from disc 3 is fair.
3. Its skin moves with it, and R9's slab gets a socket mouth (a touch for `gruta_shelf_r9`).
4. Re-check 3.9's last reaches with the checker.

**State:** DONE 12-08 (COURSE-a1a3 7f104b44, 1adcc8ba; maker `gruta_shelf_r9` 8.5): the west horn slides into a socket mouth in R9's slab (its butt 0.25 m inside at full out, stroke 7.75 m). The horn's welded neck is gone too (`gruta_west_horn` re-landed 12-08, r1 8.5): it fits the socket's throat all the way in. Not yet seen in a game frame.

## 225. By R9's sill and the door (about 268 m): a crystal garden with crystal mushrooms

![225](shots/225_gruta_crystal_garden.jpg)

> "make this area pretty, make it a crystal garden with crystal mushrooms"

**What's going on:** the circled area is the step down from R9 to the door's sill (`gruta_door_sill`, a3.py about line 571: x -314..-306, y 262..264.25), under the great horn (3.10), beside the dark slot and the great falls' shaft. Its walls are plain dark blocks today.

**Plan:**
1. A small crystal garden on the step and the walls round it, in a3's crystal language (GRUTA_ROCK_RULES): crystal mushrooms (faceted caps on crystal stalks, pale lilac and teal, some in clusters of three, some tiny), short crystal grass, and a mossy crystal ledge.
2. Keep it matte, with no glow, and out of the play space except along the floor's back edge.
3. New kit stems `gruta_crystal_mushroom` (three or four sizes) and `gruta_crystal_grass`, one maker per model with the reviewer; then dress them in a3_dress.

**State:** DONE 12-08 (maker: `gruta_crystal_mushroom_a/b/c`, 8.5 each; COURSE-a1a3 e357f8ef): nine crystal mushrooms in groups (a clump at the foot of R9's step, a stray on the sill's back edge, two in the door's split, three on R9's back top), all behind the play space, every stalk standing on stone.

## 226. The mushroom garden (a4): the caps' collision should match their shape

![226](shots/226_jardin_mushroom_collision.jpg)

> "fix the collisoin on the mushrooms so they more closely match the actual geometry"

**What's going on:** every springy cap is made by `cap()` in `tools/peak/areas/a4.py` (about line 53): ONE box as wide as the cap and 0.7 m thick under its top face (turned by its lean), plus a bounce line on the top. The cap models are domes with a thin rim and a curved underside, so near the rim and under the cap the box is solid where the model is air (and the reverse at the dome's crown). In the picture the climber's hands hang on the box's underside, well below the cap's thin rim.

**Plan:**
1. Replace each cap's box with a polygon traced from its model's side profile: the domed top, the thin rim at each end, the underside rising to the stalk. Read it from the cap glb, by its cross-section at z 0.
2. Keep the bounce line on the top face (follow the dome, or keep it level over the middle), so the throws don't change.
3. Check the stalks too: solid or not, and whether they match.
4. Do the great cap (a4.py about line 512) the same way.
5. Re-run the a4 arcs (`ARCS`) and the reach checker.

**State:** DONE 12-08 (engine b6b27849 `hull`; COURSE-a4 d5b06463): the 10 springy caps look and squash as before but are touched as their own traced shape (flat top, rim rolling to its tip, underside rising from the middle); no hollow to be stuck in.

## 227. The spore lift (4.3): a soft lock; make it a mushroom button that turns the wind on for 10 s

![227](shots/227_jardin_spore_lift.webp)

> "you get soft locked here if you dont make the jump sometimes. Make it so there is a little mushroom button on the launch platform that you press and it turns on the animations, spores, and wind. The wind lasts for 10 seconds before it turns off again and you have to press the button again to start it up again."

**What's going on:** 4.3 El Ascensor de Esporas is two always-on wind boxes over the column east of L2 (`tools/peak/areas/a4.py` lines 176-177). The lower one, y 277.3..285, lifts at 3.70 against gravity's 2.79; the upper one, 285..292.5, at 2.00. Miss the vines (their ends at 291.5) and you sink and bob about y 285 forever: too high to fall out to the ramp, too low to reach L3. That's the soft lock.

**Plan:**
1. A small mushroom button on L2, the launch saucer (x -244.5..-240.5 at 277.5), as a new kit stem `jardin_spore_button`: a squat cap that squashes when you press it.
2. Pressing it (a hand or foot on it, as the levers and grab triggers work) turns on, for 10 s:
   - both wind boxes;
   - the spores' look;
   - the column's animations (the lift vines' gold ends swaying, the puffs).
   After 10 s it all turns off and the button rises again. Pressing it again restarts the 10 s.
3. With the wind off, a climber stuck in the column falls out to the ramp. No more soft lock.
4. Engine: give wind zones an `on` switch driven by a timer that a button sets. The course already has `levers` and timed `gust` winds, so this is a gust started by a press rather than by the clock. A short warning (the spores thinning, a hiss) in the last second.
5. Re-run the reach checker for 4.3: the float is unchanged while it's on, so 10 s is plenty.

**State:** DONE 12-08 (engine 0bdf43ec, 8ea81b9a; COURSE-a4 e5651bff, d106a72d): a cream toadstool button on L2 (the hut's stool for now); stand on it 0.7 s or grab it and both wind boxes blow for 10 s, with the column's 8 spore effects and the pod bed's breathing; press to vines about 8 s. The two warm lights stay lit.

## 228. Solo mode: remove the reset

> "Also get rid of the ability to use the reset in this solo mode, it is super broken"

**What's going on:** the reset is a hold-to-reset (`core/reset_hold.gd`, its ring `ui/reset_overlay.gd`), available in the Peak.

**Plan:**
1. Turn the reset off in the Peak (solo mode): no hold, no ring, no input.
2. Leave the other modes as they are, unless Parker says.
3. Check the battery's reset tests (`tests/battery.gd` uses reset_hold) and the controls guide / HUD for any mention of reset in the Peak.

**State:** in the game (the 12-30 check of every old note).

## 229. 4.4 (about 300 m): mushroom stalks into the ground, rocks tilted to the slope

![229](shots/229_jardin_bells_boulders.webp)

> "make these mushroom bottoms reach into the ground so they look like they are groweing from the ground, make the rocks here tilted to match the ground slope"

**What's going on:** `tools/peak/areas/a4_dress.py`, section 4.4 Rebote Doble (about lines 486-490):
- **The bells:** three bell mushrooms (`stand([...], (-4.5, -4.6, -4.4))`, the kit's `jardin_bell_mushroom` at 9 to 12.2 m) stand at `ramp(x)` with their stalk's foot exactly on that line. Seen at 4.5 m back on a 35 degree slope, the foot reads as stopping above the ground: there's no buried length and no root flare.
- **The rocks:** four mossy boulders (`boulder(x, ramp(x), s, -5.4)`, `jardin_mossy_boulder`) sit level (rot 0) on the 35 degree slope, so they read as balanced on a corner.

**Plan:**
1. Sink each bell 0.6 to 1.0 m (its foot below `ramp(x)` at its own depth), so its stalk grows out of the ground; or, better, give the bell model a root flare and a buried length, a touch for the bell maker.
2. Turn each boulder to the slope (rot about 35 degrees, as the game turns decos), seat it a little into the ground, and vary each by a few degrees so they don't read as a row.
3. Check the same everywhere `boulder(x, ramp(x), ...)` and `stand` sit on a slope (4.4, and the ramp under 4.2 and 4.3), and run the FLOAT sweep.

**State:** DONE 12-08 (COURSE-a4, b23fe11a): 4.4's three bells and the 4.2/4.3 stands sit 0.7 to 1.0 m into the slope; the boulders lie along the 35 degree slope.

## 230. 4.4's vine: grab both sides of the root knot at its top

![230](shots/230_jardin_root_knot.png)

> "at the top of this rope, you cannot grab both sides of this little roots, make both sides grabable"

**What's going on:** the vine `rebote` hangs from a short held beam, `A.beam((-221.5, 308.2), (-220.7, 308.2), t=0.3, kind="root", skin="jardin_root_knot")` (`tools/peak/areas/a4.py` line 205), 0.8 m long and 0.3 thick. It's skinned by `jardin_root_knot` (a4_dress line 499, the same box), and the vine hangs from x -221.0. The knot as drawn reads as two sides: the pale cut end on the west and the dark root collar it grows from on the east (`a4_dress` line 495: the root from the frog's garden, body-thick where it leaves the east wall). Only the 0.8 m beam is solid, so a hand that reaches for the collar side, or round to the far end, finds nothing to hold.

**Plan:**
1. Make the knot solid on both sides of the vine: lengthen the held beam east over the collar (to about x -220.0, where the root thickens), or add a second held piece for the collar, so a hand on either side of the vine catches wood.
2. Re-land or re-place `jardin_root_knot` so the drawing matches the new solid (drawing = solid where held).
3. Check the vine still hangs from the knot's middle, and that 4.4's throw (back over the vine's root to L4, clearing y 308 by 4 m) still clears the longer knot. Run the reach checker.

**State:** DONE 12-08 (COURSE-a4, 051c5fd7): the knot is solid to its own outline, both its pale west end and the dark collar east of the vine held.

## 231. The terrace west of the great cap (about 334 m): an angry bug who dances if you fart at him; achievement "Start the party"

![231](shots/231_jardin_party_bug.webp)

> "this is the area to the left of the large mushroom at the top of the snail wall. This area is unneeded to go to, so lets add another thing to fart at. Put an angry looking bug in the background that starts dancing happily if you fart at it. Make the achievement called "Start the party""

**What's going on:** this is a4's mossy terrace (`TERRACE = 333.6` in a4_dress.py, the island's top under the great cap), an optional stretch west of the cap with bell mushrooms and boulders.
- **The one fart target so far:** the altars. In `stages/peak/peak.gd`, `_tick_respects` (about line 1690) awards "Pay Your Respects" when you press fart within 2.5 m of an `altar` deco.
- **How achievements work:** `ACHIEVEMENTS` is a table (id to title), `award(id)` earns one for good and tells the HUD, and the Peak's save keeps them.

**Plan:**
1. **The bug:** a new kit stem `jardin_party_bug`, a big beetle in the garden's colours, angry: brows down, mandibles bared, arms crossed. Stand him in the background on the terrace (about 1.5 to 3 m back, on a boulder or the moss), clear of the play space.
2. **Its dance:** the model carries a dance as frames or parts: legs kicking, arms up, antennae bouncing, a happy face swapped in. The game plays it in a loop once he's been farted at. Spores puff and the little lamps around him blink (matte, no emissive).
3. **The trigger:** generalise `_tick_respects` into a small table of fart targets (model, radius, achievement, answer), so the altar and the bug share one path. Pressing fart within about 3 m of the bug's middle awards `start_the_party` ("Start the Party") and starts the dance. It stays dancing for that visit, and on later visits if the achievement is already earned.
4. **Achievements:** add `"start_the_party": "Start the Party"` to `ACHIEVEMENTS`. Steam picks it up when the game has its own app.
5. **Tests:** extend the calls probe to fart by the bug and check the award and the dance flag.

**State:** DONE 12-08 (maker 8.5; engine ebea43b7, 9e9ab406; COURSE-a4 2d5d5a6d): the angry bug on the terrace's moss at (-246.0, 333.6), 2 m back; fart within 3.5 m and he dances for good (two dance frames traded on the beat) and "Start the Party" is won.

## 232. The pit's climbing root (about 361 m, L7's west lip): collision to match it; you go through it

![232](shots/232_jardin_pit_root.webp)

> "fix the collision on this root thing to match its geometry better, you go through it right now"

**What's going on:** the root that climbs L7's west wall and hooks out over its lip is `jardin_pit_climb_root` (a4_dress line 675: a skin 2.17 x 7.82 x 1.86 at (-249.3, 354)). The course gives it only four small round holds, r 0.22 each:
- the knob on L7's west lip, `A.hold(-249.7, 361.1, ...)` (a4.py line 393);
- three holds down the root (a4.py about line 402, at y 355.9, 357.6, 359.3).

They are the pale knobs. The trunk, the hook that curls over the lip, and the root's foot are drawing only, so a body or a hand passes straight through them (as in the picture, where the climber is inside the hook).

**Plan:**
1. Trace the root's real outline from its model (the trunk up the wall, the hook's curl over L7's lip, the foot) and add it as root solids, so you can't pass through. Make it grip, so a hand on any part of the root holds, keeping the four knobs as the best holds.
2. Keep the hook out of the way of the reach from the lip to the first root and of L7's landing (the reach checker), or make the hook's top the lip's handhold.
3. Check `jardin_pit_climb_root`'s drawing matches the new solids (drawing = solid where held), and run the SKIN and FLOAT sweeps.

**State:** DONE 12-08 (COURSE-a4, 051c5fd7): the pit root is solid where it's drawn (foot, trunk and knobs, the hook over L7's lip); the gap inside the hook is filled.

## 233. 4.8 La Escuela de los Ojos: the roots solid but not grabbable; only the outer two vines

![233](shots/233_jardin_escuela_roots.webp)

> "make the roots that the ropes are coming out of solid. Not grabbable but solid. Remove the 2 middle ropes as well, so only 2 ropes remain, the one on far left and right stay"

**What's going on:** 4.8 (`tools/peak/areas/a4.py` about lines 368-386) hangs four vines over four eye puffs (`ESC_ROOTS` x -251.3, -254.2, -258.0, -261.1). Each vine comes out of the tip of an upper root, `jardin_mother_root`, a deco 4.3 to 5.2 m long leaning out of the roof at `ESC_LEAN`. The roots are drawing only, with no solid, so you pass through them.

**Plan:**
1. Give each upper root a solid that follows its drawn shape, in a slick kind that can't be held (as the course's other "wet" or "slime" solids), so it blocks a body but no hand catches it.
2. Remove the two middle vines (`escuela_r1`, `escuela_r2`, at x -254.2 and -258.0). Keep the far left and far right (x -261.1 and -251.3).
3. The middle roots stay as roots, now solid with nothing hanging from them; or shorten them, whichever reads better.
4. Re-solve the crossing with two vines and the four eyes. The eyes' power, `ESC_POWER`, may need retuning, and maybe the eyes' places too. Re-run the 4.8 probe (the eye-to-eye sweep) and the reach checker so the way across to L8 stays possible.

**State:** DONE 12-08, NEEDS PARKER'S CALL (COURSE-a4, cadc719b): only the far left and right vines remain; their roots are solid and slick; the middle roots hang just behind the play space. The crossing is now one long 9.8 m throw (the first eye throws at 7.8, moved 0.68 m east): dropped from the middle of the east vine or a little west of it you reach the west vine; 0.15 m east of it you fall short into the pit (safe, climb out). If that's too hard, one vine back in the middle fixes it. **Parker's call (12-09):** keep the long throw (two vines only).

## 234. The better vines everywhere: replace the old straight vines with 4.8's

![234](shots/234_jardin_vines.webp)

> "These vines look better than the old vines, replace the old vines with these better ones"

**What's going on:**
- **The better ones:** 4.8's vines are drawn with `look="vine"` (a4.py line 388: a knotted, twisted pale stem with tufts, from note 198; `peak_things.gd` builds it with `_vine_plan`).
- **The old ones:** every other vine in a4 is `kind="vine"` with the plain default look, a straight orange pole with leaf tufts. That covers the well's root ropes (line 109), the lianas (160), the lift vines (179), rebote (206), and the ojo vines (432-442), the X in the picture.

**Plan:**
1. Give every `kind="vine"` rope `look="vine"`: all of a4, and any other area's vines (the vine ropes in other biomes, by grep), keeping the lift vines' gold spore ends (`gold_end`).
2. Check that `_vine_plan`'s knots and tufts don't change the rope's physics (the look is drawing only) and that each vine's top still meets what it hangs from (the root knot at 4.4; note 230).
3. Shoot every vine in game (the look varies with length).

**State:** in the game (the 12-30 check of every old note).

## 235. 4.9 Los Ojos: the walls natural, not rectangles (the vines stay, for now)

![235](shots/235_jardin_ojos.webp)

> "remove all ropes but the circled one from this area. Make the wall geometry in this area more natural and less just rectangles"

**What's going on:** 4.9 (`tools/peak/areas/a4.py` about lines 432-442) has seven vines:
- `ojo_v0`, the way up off L8;
- `ojo_ra` and `ojo_rb`, the roots you slide down onto eye A and eye B;
- `ojo_ca0` and `ojo_ca1`, the catch in the dome;
- `ojo_cb0` and `ojo_cb1`, over the exit sill's end.

The circled one is the west vine of the dome's pair, `ojo_ca1` (x -274.2, y 364.5..372). The route today is the knots, then slide down `ojo_ra` onto eye A, which throws you up through the dome's two vines; then the knots, then slide down `ojo_rb` onto eye B, which throws you over the sill's end.

The walls round the dome and the ceiling's edges are cut from the hall's air as plain boxes (`air_box`), so they read as rectangles.

**Parker, a minute later:** "actaully the change with removing ropes here, scratch that. Dont reomove those ropes yet". So the vines all STAY: steps 1 and 2 are struck, kept below only as a record.

**Plan:**
1. ~~Remove `ojo_v0`, `ojo_ra`, `ojo_ca0`, `ojo_rb`, `ojo_cb0` and `ojo_cb1`. Keep `ojo_ca1`, and give it the better vine look (note 234).~~ (Struck: all seven vines stay; they get the better look with note 234.)
2. ~~Re-solve 4.9 without the slide-down roots.~~ (Struck, with step 1.) Options:
   - the eyes found from the knots directly (let your legs hang from a knot over each eye: the knots move to sit over A and B);
   - a root knot or hanging root (solid, as note 233) in place of each removed vine;
   - the eyes' powers retuned.
   The single dome vine is the catch after eye A. After eye B, the landing on the sill must work without the two vines (it tops out at 368 under the diving board today, with 1.8 m to spare). Run the reach checker and the eye sweep probe.
3. The walls: re-cut the dome and the ceiling's edges as natural cave shapes (leaning planes, bulges, a few overhangs and notches, the root knots growing out of the rock), not `air_box` rectangles. Keep every held edge exact, then re-skin them (a maker for the dome's rock, in a4's language).

**State:** WAITING on a model: `jardin_roof_ojos` re-made to a natural outline (a maker is on it); then COURSE-a4 re-cuts the shell solids to it.

## 236. Ropes: only one limb on a rope at a time

> "ok for ropes, we need another change. This time, we will make it so only one limb can attach at once. So whichever limb touches first, it attaches. You can still use all your limbs, but until you unnatach the one that is attached, no limb can connect to a rope, other or the same rope you are on"

**What's going on:** ropes are taken by touch (note 165). `PeakThings._tick_rope_grabs` (`stages/peak/peak_things.gd` about line 2203) runs every tick. For each free hand or foot (button up, holding nothing, or stuck to a mover), it finds the nearest rope piece within `ROPE_REACH` and attaches it. Each limb is judged on its own, so two, three or four limbs can be on ropes at once, on one rope or on several.

**Plan:**
1. In `_tick_rope_grabs`, first look whether any of the climber's limbs is attached to a rope piece (a limb whose `grab_other` is one of `ropes[*].segs`). If one is, no other limb takes a rope this tick: not the same rope, not another.
2. Otherwise, as today, the first limb to touch takes it. If two touch in the same tick, the one nearest the rope wins, so it is always exactly one.
3. Nothing else changes:
   - the other limbs still move and grab rock, walls, movers and planks as before;
   - letting go of the rope (its button, as today) frees the rule at once;
   - a rope bridge's planks (`r.planks`) are a floor, not a rope, so they don't count.
4. Check the tether (THE TETHER, below `_tick_rope_grabs`) still holds the one limb. Check the rope moves written as two-hand climbs (the reach checker's rope moves, a4's vines, a1's ropes) still work with one limb on. Run the peak battery's rope tests and a rope probe (one limb on; a second limb touching doesn't attach; release, then the other attaches).

**State:** DONE by Top Dog, fde4bc39 (12-05; pushed in 0.3.167, 02b85c6d). `_tick_rope_grabs` returns at once while any limb holds a rope piece; otherwise the single nearest touching limb takes it (`_is_rope_piece`, planks excluded). Two battery checks added; --peak, --peakrope, --peakrules and --peakride 0 fails, lint 410/0. Not yet played: the two-hand rope climbs (a1's ropes, a4's vines) with one limb on.

## 237. The bouncy caps: three bounces in a row, then they turn green, stop bouncing and can be held; orange again after 5 s untouched

![237](shots/237_jardin_caps_tire.webp)

> "make it so you can only bounce on any one mushroom top 3 times in a row before it turns the greenish of the mushroom to the right and becomes non bouncy and grabbable instead. It doesn't turn orange again until you dont touch it for 5 seconds"

**What's going on:** each orange springy cap in a4 is made by `cap()` (`tools/peak/areas/a4.py` about line 53):
- a solid box of kind `cap`, tagged `a4_capN`;
- a bounce zone along its top face, with `squash` naming that tag.

`PeakZones._tick_bounce` (`stages/peak/peak_zones.gd` about line 1074) throws whoever touches the line, and `_bounce_squash` squashes the cap when it throws. The green saucer on the right (the great saucer, `jardin_saucer_*`, a `gill` ledge) is grip: you hold it, it doesn't bounce.

**Plan:**
1. **A count per cap**, kept on its bounce zone's row: each throw adds one. It resets when the climber hasn't touched that cap for 5 s, and when another cap throws them, since "in a row" means on this cap.
2. **On the 3rd throw** the cap TIRES:
   - its bounce turns off (the zone skips it);
   - its solid becomes grip (as `gill`), so a hand or foot holds it;
   - its look turns the saucer's green: the same cap model with an instance tint, or a green twin of each cap model so it stays matte. Add a soft squelch.
3. **Tired, and untouched for 5 s straight:** it turns orange again, bouncy again, the count back to 0. Any touch, grip or stand, restarts the 5 s.
4. **Every cap the same:** all of `cap()`'s, the great cap, and the wall cap.
5. **Check the arcs** that use one cap twice (`ARCS`) and the reach checker. A climb that needs a 4th bounce in a row on one cap would break; I'll list any I find.
6. **A probe:** three bounces, then it's green and grabbable; leave it 5 s, then it's orange again.

**State:** DONE 12-08 (engine 0bdf43ec; COURSE-a4 d5b06463): each cap tires after 3 bounces in a row, turns an olive green (the engine's tint multiplies the cap's own colours, so the saucer's exact green can't be reached; a green twin of each cap model would match it) and can be held, back after 5 s untouched. The great cap at 4.10 doesn't tire (one model over three bounce lines). **Parker's call (12-09):** olive is fine.

## 238. Under 4.9's dome (the moss floor west of the pit): random eyes to hit, and the background's art pass with the walls

![238](shots/238_jardin_ojos_floor.webp)

> "add some random eye balls in this area that you might hit, also do another art pass of the background in this whole area, since we will be doing an art pass on the walls anyway"

**What's going on:** (corrected with note 239) the green "floor" in the picture is not a floor: it is `jardin_far_ledge`, a background ledge 42 m wide, 9 m behind the climb (a4_dress line 661). In front of it, under 4.9's dome and west of the pit's root sling (`jardin_pit_sling`), is open air over the west hall's 100 m drop, about y 350-358, x -295 to -267. The eyes are puffballs, `A.puff(x, y, 0.6, power, respawn=4.0)` with a light, each throwing you straight away from its middle (a4.py 4.9's `EYES`).

**Plan:**
1. **Eyes:** add 3 to 5 eye puffs in that air, at uneven heights and sizes (0.5 to 0.66, as 4.8's), where a fall or a fling across can hit them: hazards that push you about, not part of the route.
   - Keep them off the landings and reaches the checker uses (4.8's way back from the pit, 4.9's way up), and out of the line a faller takes from the dome.
   - Each with its little light, at power 4-5.
   - Check none can throw you into a soft lock: an eye under the dome's roof could pin you. Test with the eye sweep.
2. **The background's art pass for the whole 4.8/4.9 area**, with note 235's walls:
   - the back wall here is flat dark planes;
   - give it the garden's language: mossy rock masses, root curtains, bell clusters, a few eyes set into the rock far back, and mycelium threads.
   - One maker per model, reviewer to 8.5, then this area's scenes to 9 by the art-pass method (frames, scene review).

**State:** PART DONE 12-08 (COURSE-a4, 036b044d): four more lit eyes low on the brow under 4.9's dome, clear of the route and the climb back. The background art pass waits for the art wave.

## 239. Under 4.9: the green platform goes, for another background

![239](shots/239_jardin_far_ledge.jpg)

> "this green platform thing, it can be removed in favor of another background"

**What's going on:** the green platform is `jardin_far_ledge`, `A.deco("jardin_far_ledge", -267.0, 350.5, z=-9.0, size=(42.0, 3.6, 2.0))` (a4_dress line 661): a background ledge 9 m back, with nothing solid in it. Removing it changes nothing in the climb.

**Plan:**
1. Take `jardin_far_ledge` out.
2. In its place, the background of note 238's art pass. The west hall's depth reads better as falling away: deep mossy rock masses at 6 to 12 m back stepping down into the hall's dark, bell clusters, root curtains, and a few eyes set far back in the rock (not puffs).
3. Keep the pit's sling, the roots and 4.8's eyes in front of it. Check the dark (`A.dark` over 4.9) still reads with the new background.

**State:** DONE 12-08 (COURSE-a4, b23fe11a): `jardin_far_ledge` and the 15 young bells on it are gone; the far wall shows.

## 240. The temple's door over the well (about 369 m): remove the west banner chain

![240](shots/240_templo_banner_chain.webp)

> "remove this chain"

**What's going on:** a4's last cap throws you at a5's entry door, where two banner chains hang from the banner beam over the well (`tools/peak/areas/a5.py` lines 81-89):
- `banner_chain_1` at x -303.0, in front of the red-and-gold banner (`temple_banner` z -1.3);
- `banner_chain_2` at x -301.5, over the falls, in front of the gold banner.

The X is on the west one, `banner_chain_1`, by the wall.

**Plan:**
1. Remove `banner_chain_1`.
2. Its banner (`temple_banner` at -303.0, 374, z -1.3): keep it hanging from the beam on its own (as a banner, not a chain), or take it out with the chain. A banner on the beam alone reads fine, so keep it unless Parker says.
3. Check a4.10's throw (a4.py, 4.10 El Salto del Pozo II: the great cap's throw at the door). It was written to be caught on either chain, so it must still meet `banner_chain_2` or the sill. Re-run the a4 arcs and the reach checker; a4.py's comment about the two chains gets updated.
4. Check the beam's pug boss and ring at -303.0 (notes 212, 215): drop the ring, or leave an empty ring in the boss's teeth.

**State:** DONE 12-08 (COURSE-a5, 42e4ffd3): the west banner chain is gone; its banner and pug boss stay.

## 241. The great falls: hitting the water should give your fall distance

> "right now if you drop down the main waterfall, it does not give you a fall distance when you hit the water. Fix that"

**What's going on:**
- **The ride flag:** the great falls are a RIDE (`tools/peak/areas/st.py`, the falls' `A.ride`; the Second Director, 11-19, on note 147: "no card, no fall counted, no cry"). In `stages/peak/peak.gd` `_tick_fall` (about line 1504), being in a ride sets `_riding`, and a riding drop never counts and never emits `fell` (the fall card and its distance).
- **Water doesn't end a fall:** a fall ends only when the climber touches something solid (`touches_solid()` or `support_extra`). Splashing into the Sump's water ends nothing, so even without the ride flag the distance would only come when you next touch the bottom or a wall.

**Plan:**
1. End a fall when the climber enters water (`zones.in_water(player)`) as well as on touching a solid: measure the drop from the high point to the water's surface.
2. For the great falls' ride, give the fall distance on hitting the water. Show the card with the metres: it's the biggest drop on the mountain, so make it a moment.
   - Parker's word is "give you a fall distance", so show the distance.
   - Whether it also counts as a fall in the run's stats (`falls += 1`), and gets the cry, is his call; today rides are free. Default: show the distance, don't count it as a fall.
3. Leave the other rides (the frog slide's own drop, a11's spring) as they are unless he says. The frog slide pours into these same falls, so its drop gets the card at the water too: check that reads right.
4. Test with the drop probe: down the falls, the card shows about 1,000 m at the Sump's water.

**State:** done 12-30: a long ride that ends in water shows its metres and lands with the splash; it isn't counted as a fall.

## 242. a5's lower hall (about 367 m): the sliding slab slams into the block on its right, with the noise and dust

![242](shots/242_templo_losa_slam.webp)

> "when the platform hits here, make it slam with the noise and dust"

**What's going on:** this is `barredora_e` (`tools/peak/areas/a5.py` line 152): a slab on a back-and-forth road from (-344.0, 365.6) to (-379.0, 367.6) at 10 m/s, stopping hard at each end.
- **The far end:** it carries `clack=(-2.0, 0.0)` and `clack_pitch=0.8`. At its FAR end (west, where it meets `barredora_w`) it strikes with a knock, its pitched stone clap and a puff of dust (`PeakThings`, the `clack` path about line 2870, only on `far_now`).
- **The home end:** at its HOME end (east, x -344), it stops against the big block on its right with no sound and no dust. That is the circled spot.

**Plan:**
1. Give the slab moves a slam at the home end too: a `clack_home` (the strike point from its middle, here its east edge, about (+2.0, 0.0)), played when it arrives home just as `clack` plays at the far end. The same knock, a pitched clap (its own note, after note 201) and the dust puff where it meets the block.
2. Check the other slabs that stop against a wall or block at either end (`barredora_w` at -418, `tope_w` and `tope_e`, `via_corta`, `embolo`) and give each the slam where it meets stone. One with nothing to hit gets none.
3. A short camera jolt at the slam, as the cart's hop does, if Parker likes it. A small one, only when the climber is near.

**State:** DONE 12-08 (engine 24f8fc84; COURSE-a5 3d4e6380): the east Barredora slams with dust and a clap at home against the dock, the west Tope at home against La Isla. The others hit nothing at home.

## 243. a5's sliding slabs: getting crushed by them knocks you out

> "also if you get crushed here or by the other platforms, make it knock you out"

**What's going on:** a crunch already knocks you out (notes 49, 78 and 208; `stages/peak/peak_things.gd` `_tick_crunch`, the rule about line 1993). If the head, chest or hips are pressed from opposite sides by two things, at least one a MOVING piece, for `CRUNCH_S`, you're knocked out, with stars and the sound. (A pinched hand or foot slips free, which the `--peakrules` battery checks.) The slabs (`losa()` in a5.py: the Barredoras, the Topes, the Gemelos, the Via Corta and the Embolo) slip through it because of their HARD stops. A slab slams into its partner or its block and stops dead to wait (1.5-2 s). `_crunch_side` then reads it as "still" (`_mover_moving` is false while it waits), so a climber squeezed in the slam is caught between two still things and never counts.

**Plan:**
1. Count a slab that has just slammed as moving for a short beat after it arrives (about 0.25 s, at least `CRUNCH_S`). A body caught in the slam, between the slab and its partner or block, is then a crunch and is knocked out.
2. Or, more directly, a slab arriving at an end checks the gap it closes: whoever's head or body is in that gap at the slam is knocked out (the same stars and sound), however short the contact.
3. Apply it to every `losa()` slab, and the slam of note 242 at its home end.
4. A climber standing on top of a slab, or hanging from its edge, is never crushed by it. The rule needs the opposite side.
5. Battery: add a case to `--peakrules` (a body in a Barredora's slam is knocked out; a hand isn't). Re-run `--peakrules` and the calls probe.

**State:** DONE 12-08 (engine 24f8fc84): a slab arriving at either end counts as moving for 0.25 s, so whoever is caught in the slam is crushed. Every slab that should crush has something to crush against.

## 244. 5.3 Los Pistones: remove the two stray rings on the pug faces

![244](shots/244_templo_piston_rings.webp)

> "remove these 2 random ring circle things from these faces"

**What's going on:** in the piston shaft (5.3, `tools/peak/areas/a5.py` about lines 199-235), nine pistons slide out of the mouths of carved pug heads built into the walls (`templo_shaft_wall_low` on the west, `templo_pier` on the east, landed 11-29). The pistons come in three variants up the shaft (`temple_piston_jade`, `_b`, `_c`). The two circled rings sit at a mouth's lower corner, over a piston's end: one on a west head, one on an east head. They're either carved on those two heads (part of the wall or pier models) or carried on one piston variant's end.

**Plan:**
1. Find which model carries them: the two heads (`templo_shaft_wall_low`, `templo_pier`) or the piston variant at those two places (the pistons at those heights; `_pi % 3`).
2. Remove the ring from that model in the kit (its maker's script; one reviewer round, re-land). If it's the piston variant, its other placements lose the ring too; check none needs it.
3. If a ring is a leftover deco instead, take it out of a5_dress.

**State:** WAITING on a model: the two rings are carved into `templo_piston_pug` heads (`ring=True` on SPECS_W[3] and SPECS_E[2]); re-land `templo_shaft_wall_low` and `templo_pier` without them.

## 245. An art pass on every area for the zoomed-out camera and the stick look-around

> "ok we do need to to an art pass on all areas based on the zoomed out camera and the left and right stick movement of the camera"

**What's going on:** every art pass so far (the mine to the cableway) judged each scene at its fixed game camera only. The second Director's own note says so: the reviews judge fixed cameras, not the look-around. But the player can see more (`game/main.gd` about lines 819-1000):
- **Hold to zoom out** (L trigger, or Shift): the camera pulls back to the frame the spot's author drew (the launch, the landing and the fall below), or to TWICE the view where none was drawn.
- **The close camera** is capped at 5.5 m half-height (`PEAK_CAM_HALF_MAX`), but falling or flying steps it back up to 6 m more.
- **The stick look** (right stick, or mouse): pans up to 85% of the way to the screen's edge (`PEAK_LOOK_REACH`), so another half a screen in every direction.

So every area shows things no review has looked at: card edges and backs, unskinned solids, the backs of walls, stand-ins, gaps between areas, the far layers' feet, voids.

**Plan:**
1. **New review cameras for every area,** shot by the frames agent, a0 to a11 plus st and the lab:
   - at each challenge, the zoomed-out frame (its author's frame, or 2x);
   - four look-around frames at the stick's full reach (up, down, left and right of the close camera);
   - a zoomed-out look in each direction where it matters.
   This adds about 6 to 9 frames a challenge, so it gets shot area by area.
2. **A scene review per area** on those frames, by the same scale and rules, naming the holders by owner. Most will be course-side (cards, backs, gaps, stand-ins) or a model's unseen side.
3. **Makers and course fixes** by the art-pass method, until each area's wide and look frames reach 9 as its fixed cameras did.
4. **Order:** the areas Parker plays most first. Probably a0 to a3, then a4 to a8, then a9 to a11; his call.
5. **Before it starts:** a sweep that lists, per area, what lies just outside each camera's fixed frame inside the look-around reach (cards' edges, the stand-ins, solids with no skin). Cheap, and it ranks the work.

This is a big job (twelve areas). It waits for his word to start, like the rest of the notes.

**State:** in the game (the 12-30 check of every old note). **Parker's call (12-09):** all areas, a0 first, starting with the cheap sweep that ranks what lies just outside each fixed frame.

## 246. 5.4 Engranajes, reworked: the gears asleep until an ancient lever wakes them (a time trial room)

![246](shots/246_templo_gear_room.webp)

> "remove this thing in the background. We are going to rework this room. In the second circled area, add an ancient lever. When pulled, it makes the gears start spinning. Before they spin, the teeth of the gears are not out, they come out when the lever is pulled, like the other gear higher up that moves with gears coming out, where the inside is not grabbable. So it becomes a time trial room"

**What's going on:** 5.4 is four meshing gears zigzagging up the gear room (`tools/peak/areas/a5.py` about lines 240-268, `gear()`): a greased disc (the inside, not holdable) with twelve stone teeth. They turn all the time at 5 rpm; you ride a tooth and change gears before the mesh. The first circle (the background thing) is the grease shelf in the west niche: `templo_grease_trough` (-372.1, 413.4, z -2.5) and `templo_offering_niche` beside it (-373.6, 413.4), from a5_dress's "grease shelf low in the west corner". The second circle is the east end of the ledge you start on (R3, about x -360 .. -356 at 412). "The other gear higher up" is 5.7 El Engranaje, the rolling gear whose teeth sink in and come out (`roller()` with `teeth` and `tooth_model`, `_tick_teeth`).

**Plan:**
1. **The background:** remove the grease trough and the offering niche from the west niche. The room is being reworked, so leave the niche plain stone for now, or fill it in as part of the rework.
2. **The lever:** an ancient lever at the east end of R3 (the second circle). Use the course's lever (`A.lever`: a hand takes it and draws it over; the station's cart lever works this way), with a new kit stem in the temple's language: a stone and bronze lever with a pug-head knob, `templo_lever`.
3. **Asleep:** before the pull, the four gears stand still with their teeth sunk into the discs: only the greased discs show, and nothing on them holds. 5.7's teeth already sink and rise (`teeth`, `_tick_teeth`), so the four gears use the same.
4. **The pull:** the teeth come out (with a grind and dust), and the gears start turning, at today's 5 rpm or a bit faster.
5. **The time trial:** they run for a set time (about 30-45 s, timed to the climb up the four gears with a little spare), then slow, the teeth sink, and they stop. The lever springs back, to be pulled again. The HUD shows the time left (a ticking clock, a stone dial on the wall, or both). A miss drops you into the piston shaft (B) as today.
6. **Checks:** the crunch rule still applies while they turn (note 49). Re-run the reach checker for 5.4's moves with the gears running, and a probe: pull, then the teeth are out and spinning; wait, then they sink and stop.

**State:** in the game (the 12-30 check of every old note).

## 247. Chains sound like ropes: give chains their own sound

> "Chains currently sound like ropes, we need chains to have a different sound to them"

**What's going on:** a rope of `kind="chain"` (the temple's banner chains, the gallery chain, a6's hall chains, a1's chains) is built and taken exactly like a rope. Every rope sound plays the same `rope_creak` (`stages/peak/peak_things.gd`):
- the grab in `_tick_rope_grabs` (about line 2257);
- the strain letting a limb go (about lines 1949 and 1956).

The game already has `chain_rattle_01..03` in `audio/sfx/peak/`.

**Plan:**
1. Each rope knows its kind; where a rope sound plays, pick by kind:
   - a chain plays `chain_rattle` (grab: a sharp clink and rattle; strain or let-go: a heavier clank);
   - a rope or vine keeps `rope_creak`.
2. Vines could get their own soft leafy creak too, if Parker wants (not asked).
3. While a chain swings with someone on it, a low rattle every so often, by speed, as the ropes' swing sounds do if there are any.
4. If `chain_rattle` reads too thin, make a small set (a clink, a clank, a slide) in the sound tool, after its fashion.

**State:** in the game (the 12-30 check of every old note).

## 248. 5.7 El Engranaje: the rolling gear comes home after 8 s untouched

![248](shots/248_templo_gear_home.webp)

> "when you have not been connected to any part of the moving gear for 8 seconds, make it come back to the starting point"

**What's going on:** 5.7's rolling gear (`tools/peak/areas/a5.py` about lines 396-403):
- `A.roller("engranaje", (GEAR_FROM, GEAR_Y), (GEAR_TO, GEAR_Y), ..., speed=0.9, reset=12.0, home=1.5, ...)`, from x -314.2 west to -359.6 along the slot in the back wall.
- Taking a tooth sets it rolling west. It goes home east at 1.5 m/s only `reset` (12) s after it has ARRIVED at the far end and been let go (`peaklib.roller`'s rule; note 213).

So a gear left halfway, if you let go or fall off mid-roll, stays where it stopped: in the picture it's gone off west, leaving the empty slot. The next try finds it far from the start.

**Plan:**
1. Change the roller's home rule: once no hand or foot has touched any part of the gear (disc or teeth) for 8 s, wherever it is (moving, stopped mid-way, or at the far end), it rolls home east at its `home` speed (1.5 m/s), ridable on the way as today. Taking hold of it on its way home sets it off west again from there (note 213, unchanged).
2. `reset` becomes "8 s since last touched" for this gear, so the roller needs a "since touched" timer instead of "since arrived". Keep the old meaning for any other roller unless Parker wants them all the same.
3. Probe: roll it halfway and let go; after 8 s it starts home and arrives at -314.2. Touch it at 7 s and the 8 s starts over.

**State:** in the game (the 12-30 check of every old note).

## 249. 5.8 La Serpiente (about 460 m): remove the little stand with the disc under the serpent's tail

![249](shots/249_templo_bed_end.webp)

> "remove this thing"

**What's going on:** (placed with notes 250 and 252) the circled stand is `templo_axle_cheeks`, at (-363.25, 457.3, z -1.75), 1.4 x 1.4: the pale arched cheek and the jade disc where 5.7's rolling gear's axle slot (`templo_engranaje_riel`) ends at the west. It stands by the torch at (-364.8, 457.0), under the old tail ledge.

**Plan:**
1. Remove `templo_axle_cheeks` (its line in `tools/peak/areas/a5_dress.py`).
2. Check the gear's rail then ends cleanly: the rail (`templo_engranaje_riel`) runs to the doorway's west jamb, so its west end may want a plain stone stop in place of the cheeks. And check the gear itself never rolls past where the cheeks were (`GEAR_TO` -359.6, well east of it).

**State:** DONE 12-08 (COURSE-a5, 8ba56f64).

## 250. 5.8 La Serpiente: remove the serpent's tail chain too

> "remove the chain here too"

**What's going on:** the red chain in note 249's picture is `serpent_tail`, `A.rope("serpent_tail", (-363.5, 459.9), 4.5, kind="chain")` (`tools/peak/areas/a5.py` line 431). It's 5.8's way up: "Up the serpent's tail (a chain) to its tail ledge, then 20 m along its back". You come off the rolling gear onto the exit ledge (about (-362.3, 455.0)), climb the chain 4.5 m, and step onto SL (x -366..-364 at 460.2).

**Plan:**
1. Remove `serpent_tail`.
2. 5.8 needs another way from the gear's exit ledge up to SL, about 5 m. Options, in the temple's language:
   - a short stair of carved stone blocks or bone knobs up the wall (held, pale and worn);
   - the serpent's actual tail as a solid curl of vertebrae rising from the bed to SL (climbable, not a chain);
   - raising the exit ledge or lowering SL so it's one reach.

   My pick is the tail as solid stone vertebrae curling up, which fits "La Serpiente" and replaces the chain with the serpent itself. Its make is a new kit stem.
3. Re-run the reach checker for 5.8's first moves, and check the fall from 5.7's gear still lands right.

**State:** DONE 12-08 (COURSE-a5, 8ba56f64): the tail chain and its boss are gone.

## 251. 5.8 La Serpiente: remove the tail ledge too

![251](shots/251_templo_tail_ledge.jpg)

> "remove the platform here too"

**What's going on:** the circled platform is SL, the tail ledge: `A.ledge(-366.0, -364.0, 460.2, "stone", t=0.6, skin="templo_tail_ledge")` (`tools/peak/areas/a5.py` line 430), with the `serpent_tail` chain (note 250) hanging from the pug boss beside it.
- **Today's route:** from the gear's exit ledge below (the white ledge, about 455), up the chain to SL, then onto the first vertebra.
- **The vertebrae:** they rise and fall 3 m on a 4 s beat from y 459.6, so vertebra 1's top at its lowest is about 460.2, 5 m over the exit ledge.

**Plan (notes 249, 250 and 251 together):**
1. Remove SL and its skin, the chain (250), its pug boss, and the stand at the bed's west end (249).
2. A new way from the exit ledge onto the serpent. The cleanest is the serpent's real tail: a solid curl of stone vertebrae (held, pale and worn on top) rising from the bed's west end, where the stand was, to just under vertebra 1's trough, a new kit stem `templo_serpent_tail`. You climb the tail and step onto vertebra 1 as it comes down; the wave then carries on as today.
3. Re-run the reach checker for 5.8 from the exit ledge, check a miss still falls to the champions' west balcony (B), and re-shoot 5.8's camera.

**State:** PART DONE 12-08 (COURSE-a5, 8ba56f64): the tail ledge is gone; a solid stone tail stands on the exit ledge's east end (climb it to vertebra 1), drawn as a pale stone column until the model `templo_serpent_tail` is made.

## 252. The frog's little shrine nook (5.8's foot, about 455 m): an art pass

![252](shots/252_templo_frog_nook.png)

> "do an art pass on frogs little area"

**What's going on:** the nook in the temple's west wall beside the gear's exit ledge (`templo_exit_ledge`, -366..-362.3 at 455) holds (`a5_dress.py`; a5.json):
- `templo_frog_shrine` (-367.4, 455.0, z -1.825; 2.8 x 2.8): the box niche;
- `templo_offering_table` (-367.9, 455.0) with the frog `frog_sit` on it;
- `templo_offering_niche` behind it;
- two `templo_lamp_small`;
- `templo_pug_shelves` (-366.75, 456.2): two plain shelves of little pug figures.

It reads boxy: the niche is a plain square cut with a flat back, the shelves are two bare boards, and the table and frame are plain cream blocks. The frog is tiny in it.

**Plan:**
1. **The shrine:** a real little shrine cut in the stone, in the temple's language (TEMPLO_MASONRY_RULES): an arched or stepped niche with a carved pug lintel, worn steps up to it, and its back wall with a faded painted offering scene or carved relief.
2. **The things in it:**
   - the offering table as a carved altar with a cloth, marigold heads and jade beads;
   - the shelves as carved stone ledges with little clay pug figures of different sizes, some knocked over, wax drips;
   - the two lamps lit as the cel shader allows (a lamp's own circle light);
   - the frog a touch bigger, or on a raised cushion, so he reads at the game camera.
3. **The nook's surround:** the west wall's niche cut (`templo_west_wall`'s solids at -371.8..-366) given worn edges, not a sharp box.
4. **Method:** makers per piece (`templo_frog_shrine`, `templo_offering_table`, `templo_pug_shelves`) to TEMPLO rules with the reviewer to 8.5, then frames of the nook at the game camera and the look-around (note 245).

**State:** done 12-30: a new shrine (templo_frog_shrine), an altar with the bigger frog on it, and shelves of offerings.

## 253. 5.8 La Serpiente: remove the snake faces; the rattles stop dripping

![253](shots/253_templo_serpent_heads.webp)

> "remove these snake faces. Also the stalactite things are dripping water, make them not drip"

**What's going on:**
- **The snake faces:** the three faces on the ceiling are `templo_serpent_head_down` decos, placed by a5_dress about line 628, over the vertebrae's run, one each side of the rattles.
- **The drips:** the "stalactite things" are the serpent's rattles, `templo_fang` (note 214), three slick solids hanging from the roof at x -360, -354 and -348. Their drips are placed on purpose: `A.effect("drips", (_fx - 0.15, 459.6, _fx + 0.15, 463.5), density=0.6)`, "a drip off each fang (5.8)" (`tools/peak/areas/a5.py` line 633). They're dry carved stone and bronze rings in a dry room, so the drops are wrong.

**Plan:**
1. Remove the three `templo_serpent_head_down` decos (and their line in a5_dress).
2. Remove those three drip effects (a5.py line 633). Keep the other drips in the temple where water or grease belongs: 5.4's grease off the lowest wheel (line 631) and the drip at (-313, 444..450) (line 627). Parker can say if those go too.

**State:** DONE 12-08 (COURSE-a5, 8ba56f64): the three snake faces and the rattles' drips are gone.

## 254. 5.8 La Serpiente's east end: lower the serpent's head and its ledge; close the gap you sneak up through

![254](shots/254_templo_serpent_head.webp)

> "lower this head and platform to about this line. Also you can sneak into this area from the bottom, make the platform on the right a little longer so you cannot fit through the snake boddy and the platform from the bottom"

**What's going on:** at 5.8's east end:
- **The ledge:** the serpent's head sits on HL, `A.ledge(-344.0, -340.0, 461.7, "stone", t=0.6, skin="templo_head_ledge")` (`tools/peak/areas/a5.py` line 109).
- **The head:** the deco `serpent_head` at (-342.8, 461.7, z -2.125), on top of the stair block's west end (`templo_stair_ramp`, a wet solid x -344..-323.5, y 457.5..467.7).
- **The gap:** the last vertebra (`vertebra9`, centred x -346, 1.9 wide, its east edge -345.05) rises and falls 3 m beside the block, leaving a gap of about 1.05 m between them. A climber can squeeze up through it from below into the serpent's run and HL, skipping 5.8.

**Plan:**
1. **Lower the head and HL** to Parker's line, about 1.5-1.6 m: HL's top from 461.7 to about 460.1, the `serpent_head` deco with it (and its skin `templo_head_ledge`). The stair block's west end under HL steps down to meet it, or HL becomes a notch cut into the block's west face. Then check:
   - the reach from vertebra 9 onto HL at the wave's crest and trough (it's lower now, so easier from the trough);
   - 5.9's first moves from HL (`Bloques Fantasma`, its start (-342.0, 461.7) moves down with it);
   - 5.8's and 5.9's cameras.
2. **Close the gap:** lengthen the block on the right westward: the stair block's west face from x -344.0 to about -344.7, leaving 0.35 m to vertebra 9's edge (too narrow for a body) while never touching the vertebra as it moves. Or add a slick lip on the block's west face below HL that reaches to -344.7. Check the vertebra's box never meets it (a crunch would be wrong here), and that the gap is closed at every height of the wave.
3. Re-run the reach checker for 5.8 and 5.9, the FLOAT and ZFIGHT sweeps, and try the sneak with a probe: from below, through the gap, which should now be blocked.

**State:** PART DONE 12-08 (COURSE-a5, 8ba56f64): the sneak gap is closed (the whole serpent moved 0.9 m east; the last vertebra 0.15 m from the block). The head and its ledge aren't lowered yet: the stair block's skin is drawn to the old outline, so it needs a re-made `templo_stair_ramp` first.

## 255. The drummer over the serpent's head: more frames in his drum beat, so it isn't a teleport

![255](shots/255_templo_drummer.png)

> "the drum guy looks great, but make his drum beat animation have a few more frames so it's not a teleport"

**What's going on:** the drummer (`templo_drummer`, note 216) beats with `templo_mallet_arm`, a follower with how `"mallet"` (`tools/peak/areas/a5.py` line 655: period 5 s, a beat every `COUNT`, lift 1.0 rad). In `stages/peak/peak_things.gd` (about line 997) the arm's angle is `amp * up`, where `up` ramps from 0 to 1 over the last 0.45 s before each beat. At the beat `to_next` wraps round to a full count, so `up` drops from 1 to 0 in ONE frame. The strike has no frames at all: the mallet jumps from raised to the drum. That is the teleport.

**Plan:**
1. **A real beat curve** over each count:
   - **Rest:** at the drum.
   - **Lift:** about 0.35 s, easing out, a small anticipation dip first.
   - **Hold:** a beat at the top (0.06 s).
   - **Strike:** down in about 0.1 s, fast but over 5-6 frames at 60 fps, easing in.
   - **Rebound:** a small bounce off the skin (up 15% and back over 0.15 s).
   - **Settle:** back to rest.

   It stays on the same clock, so the strike still lands exactly on the count (the blocks' bar, note 216), hardest on the first.
2. Optionally his body nods with the strike (a small rotation of the drummer about his hips), and the drum skin dips on the hit. The sound and dust stay on the count.
3. Check at 30 and 60 fps that the strike reads as a swing, not a snap.

**State:** in the game (the 12-30 check of every old note).

## 256. The serpent room (5.8/5.9) knocks you out "randomly": find out why

> "this room is randomly knocking me out, what could be causing that? We gotta look into that"

**What's going on:** the only knock-out here is the crunch rule (`stages/peak/peak_things.gd` `_tick_crunch`, notes 49, 78, 208). The head, chest or hips pressed from opposite sides (contact normals 120 degrees or more apart, `CRUNCH_APART`), with at least one side a MOVING piece (0.15 m/s or more), for just 0.08 s (`CRUNCH_S`), knocks you out. The room has three ways to set it off:
1. **The rattles (on purpose).** Three slick rattles hang from the roof at x -360, -354 and -348, their tips at 463.5, over vertebrae 2, 5 and 8 (`tools/peak/areas/a5.py` about lines 432-444). Each vertebra rises and falls 3 m on a 4 s beat; standing on one at its crest puts your head about 0.3 m from the tip. A5's design: "under one there is room only when the vertebra below is in its trough", so riding a vertebra up under a rattle crushes you. That's the intended trap, but nothing shows it: it reads as random.
2. **The gaps between the vertebrae (almost certainly NOT on purpose).** The nine vertebrae are 1.9 m wide on 2.0 m spacing: 0.1 m gaps, with each one half a second behind the last, so neighbours move against each other. A body lying across a gap, or a hip or chest slipping into it, is pressed from both sides by two moving stones: a crunch. It happens only at some moments and some poses, which reads as random.
3. **5.9's phantom blocks.** Five blocks slide 1.9 m in and out of the ramp in 0.3 s (about 6 m/s, `t_out` 0.3). A block coming out can catch a body against the next block's underside or the ramp: a crunch.

**Plan:**
1. **Read it, don't guess.** The game already records the last crunch: `last_crunch` = {part, by, at, t}. Show it on the dev readout (F2) and print it to the log on every knock-out, then play the room and see which it is.
2. **Fix by cause:**
   - **Gaps:** close them so a body can't wedge (vertebrae 1.95-2.0 wide, still clear of each other), or don't count two vertebrae pressing together as a crunch (they're one serpent: exclude pairs of the same mover family).
   - **Rattles:** keep the trap, but make it readable. The rattle shakes and rattles (sound) as the vertebra under it rises, so you see the danger; maybe a little more room at the crest. Parker's call whether the crush stays at all.
   - **Phantom blocks:** if they're the cause, slow `t_out` a little (0.3 to 0.45 s), or don't count a block sliding out against the stair as a crunch. That one's a push, not a squash.
3. **A probe:** a climber lying across a vertebra gap through a full wave, and standing under each rattle, with the knock-outs counted, before and after the fix.

**State:** in the game (the 12-30 check of every old note). The cause needs the log first.

## 257. 5.9 Bloques Fantasma: an art pass on the blocks; they vanish into the wall when they go in

![257](shots/257_templo_phantom_blocks.webp)

> "do an art pass on these, you do not need to see them when they go in the wall"

**What's going on:** 5.9's five phantom blocks (`temple_block_jade`, `tools/peak/areas/a5.py` about line 462) slide 1.9 m out of the slick stair ramp as steps (`templo_stair_ramp`, x -344..-323.5) and back in, on the drum. When one goes in, it doesn't vanish: the ramp shows a dark square slot where it went, and the block's end or edges show inside it (the black recesses in the picture). The blocks are plain cream boxes with a jade meander on the end.

**Plan:**
1. **Gone means gone:** a block that goes in disappears into the masonry with no hole. Either:
   - the ramp's skin is solid stone over the slot, and the block, drawn only while out, slides out through the face (the face hides its back half; when fully in it's behind the face and unseen);
   - or the block's mouth is a closing stone shutter that slides over it as it goes in.

   The first is simpler and needs only the ramp's skin closed, the block's draw depth behind the face, and no slot in the model.
2. **The blocks' art pass** in the temple's language (TEMPLO_LEDGE_RULES): held stepping stones, pale and worn on the tread with a grab line, the jade meander carved on the end face and worn, a pug boss on one, and chips. The five vary (three variants, like the other temple pieces).
3. **Sound and dust:** the grind as each slides (already on the drum), a puff at the mouth as it comes out.
4. **Then frames** at 5.9's camera at every count of the bar, and the look-around (note 245).

**State:** done 12-30: three carved blocks (templo_phantom_a/b/c) dealt along the wave.

## 258. 5.10 El Altar: remove the ladder on the right wall; breakable tiles all the way to the wall

![258](shots/258_templo_altar_floor.webp)

> "remove this ladder on the right, and add one more breakable tiles here so the whole floor has breakable tiles"

**What's going on:** in 5.10 (`tools/peak/areas/a5.py` about lines 473-535):
- **The floor:** the beam under the turning cross is six cracked stone pieces, `templo_bridge_slab` (and `_b`, `_c`), 1.52 m each from x -323.5 to -314.4, each crumbling 3.5 s after you touch it (`BEAM_T`) and back in 8 s. Between the last piece (-315.92..-314.4) and the east wall (`templo_peg_wall`, from -312.5) is a 1.9 m stretch with no breakable piece: the circled plain stone end.
- **The "ladder":** the east wall's holds at `WALL_X` -312.72: three stone knobs (`templo_peg`, y 469.4, 470.8, 472.2) then five cracked pegs (`templo_peg_cracked`, y 473.6 to 478.8, each crumbling in 1.15 s), up to the exit ledge (about 480). They are 5.10's way up to the altar.

**Plan:**
1. Add a seventh breakable piece from -314.4 to the wall (-312.5): 1.9 m, or re-cut all seven evenly (9.1 + 1.9 = 11.0 m, 1.57 m each), with its own slab variant and the same crumble, so the whole floor falls away.
2. Remove the three knobs and five cracked pegs (and their skins and decos). 5.10 then needs another way up the 11 m to the exit ledge. The cross is the natural one: its arms brush the east wall between 473.4 and 475.4 ("go WITH it ... it leads you up the east wall"), so you ride an arm up and step off onto the exit ledge, or a short hand-off near its top. That means re-solving the cross's reach to the ledge (arm length, phase, the ledge's lip) and probing it. Parker might also want something else up the wall; ask if the cross ride doesn't work.
3. Re-run the reach checker for 5.10, `tests/peak_a5_pegs_probe` (retire it or rework it), the crunch rule with the cross (note 49), and the frames.

**State:** DONE 12-08, NEEDS A PLAY CHECK (COURSE-a5, 3c9cce42): seven breakable pieces wall to wall, the knobs and cracked pegs gone. With the ladder gone there was no way up, so one carved knob stays at y 478.4: ride an arm of the cross up past the east wall, let go onto the knob, reach the sill. That ride is untested, and the single knob is Parker's call. **Parker's call (12-09):** no knob: the cross alone must carry you to the sill (COURSE-a5 re-solves the arm or the ledge and probes the ride).

## 259. 5.10/5.11 (about 481 m): z-fighting flicker on the wall right of the altar

![259](shots/259_templo_zfight_wall.webp)

> "there is z fighting flicker on this wall"

**What's going on:** the circled wall, right of the altar's shrine above its ledge, is where two skinned wall solids meet:
- `templo_peg_wall` (x -312.5..-309, y 457..479.3; the wall that carried 5.10's pegs, note 258);
- `templo_east_wall` (x -309..-306, y 382..479).

Both are drawn in the play space's depth with their front faces on one plane, so where one skin's model runs past x -309 over the other, two faces share a plane and flicker. A6's sweeps catch deco-against-deco z-fights. A skin made in place that overhangs its solid onto a neighbouring skin can slip through. The back wall behind (`templo_altar_back_wall`, z -3.7) is another candidate if a piece in front sits flush on it.

**Plan:**
1. Find the two faces: run `tools/peak/sweeps.py a5` for ZFIGHT with the skins' real model faces, and check the two skins' bounds at x -309. Or hide one in game: if the flicker goes when `templo_peg_wall` is hidden, it's the seam.
2. Fix:
   - trim one skin so it stops at x -309, or pull one front face back 1-2 cm;
   - or, once note 258 removes the pegs, re-make the two walls as one skin;
   - then re-run the zfight check (both the per-piece `zfight_check.py` and the sweep).
3. Look at the same seam lower down and at other a5 places where two wall skins meet (the look-around pass, note 245, will see more of them).

**State:** NOT FOUND 12-08 (COURSE-a5): no two faces share a plane in that doorway and four frames there showed no flicker. Suspects: `templo_exit_door` in front of `templo_east_wall` (2 to 8 cm apart) under the sill, and a 1.5 cm strip where the exit door's skin overlaps the peg wall's. A short clip of the flicker would help. **Parker's call (12-09):** drop it unless it shows again.

## 260. 5.11 El Sacrificio (about 494 m): the two pug chain bosses solid and grabbable

![260](shots/260_templo_chain_bosses.webp)

> "these little statues should be grabable and solid"

**What's going on:** the two pugs under the well's cap are the great chain bosses (`a5_dress.py` about lines 705-706: `boss(-303.0, 494.0, z=-0.243, s=1.429)` and `boss(-297.075, 494.0, ...)`). Each is the kit's chain boss at 1.29 m, a carved pug with a bronze ring in its mouth, its ring at the censer chain's pivot (y 493, z 0, note 221). They're decos only, drawing with no solid, so a hand reaching for one (as in the picture) catches nothing and a body passes through it.

**Plan:**
1. Give each boss a solid in the play plane from its outline: the head's round mass and its muzzle, about 1.29 m across, its top at the cap's plate (494) down to the ring (about 493). Make it grip, stone that a hand holds, as Parker asks.
2. Keep each chain's pivot free: the ring in the mouth is where the censer chain hangs. The solid stops above the ring, so the chain still swings, and nothing collides with a rope anyway.
3. Check what a new hold here does to 5.11:
   - a new route? A hand on a boss could skip the censers' swing to the exit.
   - the reach checker;
   - the fall from the bosses into the well (the falls ride below).

   If it opens a shortcut Parker doesn't want, ask; otherwise land it.
4. The bosses' look stays (note 221 passed it).

**State:** DONE 12-08 (COURSE-a5, fc23870b): both great chain bosses solid and holdable stone, down to just above the ring; the censer chains still hang free; no shortcut.

## 261. 6.4's turning wheels: the arms that look bolted to the wall spin with them (and other spinning gears have the same fault)

![261](shots/261_forja_wheel_arms.webp)

> "ok these arms look like they are supposed to be bolted to the wall I think, they are spinning. Fix those arms, the rest of the spinning is looking good. But there is a lot of that issue with spinning gears and that"

**What's going on:** on 12-02 (note 3 of the a6 solo test) the forge's wheels were set turning with the follower how `turn` (`stages/peak/peak_things.gd` `_frame_turn`; `tools/peak/areas/a6_dress.py` lines 582-673):
- **Steam and cam wheels:** `forja_steam_wheel` and `forja_cam_wheel` turn only their wheel node (`node="forja_steam_wheel"` / `"forja_cam_wheel"`). Each model's other node, `*_bearing`, stays still. But the turning node carries the crank arms, and their ends are drawn as flat plates with bolts, like feet bolted to a wall. So the circled arms read as wall brackets going round.
- **Lift and rake wheels:** `forja_lift_wheel` is one node (whatever is mounted on it spins), and `forja_rake_wheel` turns whole (wheel and cranks together), so any mount drawn on them spins too.

Parker: "there is a lot of that issue with spinning gears", so it isn't only these.

**Plan:**
1. **Each turning model gets two parts:** what turns (the rim, spokes, hub and, if it has one, a crank with a round crank PIN, not a foot) and what stays (the bearing, the bracket arms and feet bolted to the wall, the axle stand). Re-make `forja_cam_wheel`, `forja_steam_wheel`, `forja_lift_wheel` and `forja_rake_wheel` with those two objects (their makers' scripts; one review round each), and point every `turn` at the turning object only.
   - Where an arm really is a crank (it drives a rod), it keeps turning but reads as a crank: a bar with a round boss and a pin, no flat plate or bolts.
   - Where it's a bracket, it moves to the still part.
2. **Audit every spinning or turning piece on the mountain** for the same fault: the `turn`, `spin` and `roll` followers, the decos with a `spin` key, and the spin movers' models. Examples: a5's gears and wheel, a7's bull wheel and drum, a8's wheels, sheaves and wind engines, a1's winding wheel and the station's wheels. List each one with a mount that spins, and fix it the same way. Most need only their bracket split off.
3. **Frames** at each, during a turn, to check nothing that should be bolted moves.

**State:** DONE FOR a6 12-08: the root cause was a name clash: Godot's import renames a child node named after its file to "<name>2", so the turn never found the wheel and spun the whole model, brackets and feet included. The engine now finds "<name>2" (5ee79b26), which fixes every wheel built this way on the mountain. `forja_steam_wheel` and `forja_cam_wheel` re-made with only wheel and crank turning, round crank fastenings (COURSE-a6 4c09730a); `forja_bellows_bracket` re-shaped so the cam (7.9 cm) and the coupling rod (8.7 cm) clear it over a full turn (dc54997e); 6.4 frames mid-turn show nothing cutting through. Still open: the audit of every other spinner on the mountain for bolted parts that turn.

## 262. 6.4 El Fuelle (about 510 m): the steam wheel's nozzle should spray a jet of steam

![262](shots/262_forja_steam_nozzle.jpg)

> "this little nozzle should be spraying a jet of steam"

**What's going on:** the nozzle is the elbow at the top of `forja_feed_pipe` (`tools/peak/areas/a6_dress.py` line 577, x -290.9..-289.3, top 508.2), pointing east at the bottom of the steam wheel (`forja_steam_wheel`, hub -287.6, 509.0). The page's effects list (a6_dress lines 244-249) plans "a puff at the steam wheel's nozzle", but no effect was placed: a6.py's only steam effects are at 6.1 and 6.3 (lines 368-369). So the wheel turns with nothing driving it.

**Plan:**
1. A jet of steam out of the nozzle's mouth, east along the wheel's bottom: a narrow cone that widens and fades over about 1.2 m, matte white, not glowing.
2. Time it to the drive (`DRIVE`, period 4.0 s, phase 3.62): a hard burst for the stroke that kicks the wheel round, then a thin trickle between, so the steam reads as what turns the wheel.
3. A hiss with each burst, quiet (the hall's sound list).
4. The same for the other wheels' nozzles the list names (the rake wheel's at 6.5, "a puff at each wheel's nozzle" at 6.6), if they're missing too.

**State:** DONE 12-08 (engine 66e00302: `jet` zones; COURSE-a6 1c1d4c6d): steam bursts from the feed pipe's elbow under the steam wheel as its crank pin passes (every 4 s, a trickle between); puffs at the rake wheel's feed pipe as each crank pin comes to the bottom (every 2 s); a puff down from each lifting wheel's drop nozzle as its hammer starts up.

## 263. 6.4 El Fuelle (about 515 m): the great bellows only gets bigger and smaller: make it a real bellows

![263](shots/263_forja_great_bellows.jpg)

> "the bellows is not animated like a bellows at all, it is just getting bigger and smaller. Make it an actual bellows"

**What's going on:** `bellows_great` (a6_dress line 570, `(-287.0, 513.2)`, follower how `pump`, line 583) is one mesh. On its first frame, `_frame_pump` (`stages/peak/peak_things.gd` about line 1150) gives it two blend shapes, the top board swung to the least and the most of its stroke. The leather between the bottom board and the top board turns by its share of the height. So the whole pleated wedge fans open and shut evenly like a picture being stretched: the pleats don't fold, nothing hinges, and it reads as swelling and shrinking.

**Plan:**
1. **A real bellows in parts:**
   - the bottom board, still, on the shelf;
   - the top board, hinged at the nozzle end (the head block), swinging as one rigid board;
   - the leather as concertina folds between them: each fold a pair of panels meeting at a crease (with a rib or batten at each crease), the creases pulled in toward the middle as the board shuts and pushed out as it opens, the folds crowding together at the hinge end and spreading at the open end;
   - the head block and nozzle, still.
2. **Drive it from the same solve:** the board's angle (`_pump_delta`) sets each fold's crease from the board's position (a small bone or node per fold, not a blend). The crank rod keeps its lug on the board as now.
3. **The blow:** a puff of air and soot from the nozzle as it shuts, on the gust (it already drives the gust east, 1.4 s on).
4. **Model:** one maker on `bellows_great` in parts (the a6 method, reviewer 8.5), matching the hall's timber and leather.
5. **Frames** at shut, half and open.

**State:** DONE 12-09: `bellows_great` re-landed in parts (r2 8.5): the bottom board, the head block and nozzle still; the top board hinged at the head; four concertina folds on the same hinge, turning by 0.19, 0.40, 0.61 and 0.81 of the board's angle so they crowd at the hinge and spread at the open end; a smooth leather throat and nail rows by the drum. The engine drives the nodes from the same solve (`_frame_pump`'s rig path: no blend shapes) and puffs dust and soot out of the nozzle once a stroke as it shuts. Seen in the game through a stroke (`peak_watch` bellows263).

## 264. 6.4 El Fuelle (about 511 m): the first stepping bellows' body is see-through: make it solid, not grabbable

![264](shots/264_fuelle_body_intangible.jpg)

> "this should be not grabbable, not intangible"

**What's going on:** this is `fuelle1`, the stepping bellows by L3 (`tools/peak/areas/a6.py` lines 131-135, at (-270.0, 512.8)). Its mover carries two shapes: the plank top (`box_pts(0, -0.175, 2.2, 0.35)`) and a grease body only 1.2 m tall (`box_pts(0, -0.95, 1.8, 1.2)`, from 0.35 to 1.55 m under the top). The mover lifts the top 1.8 m, and the body rides up with it. But the model (`bellows_forja`) draws the leather all the way down to its bracket at every height. So when it's raised, the bottom metre or more of drawn leather has no collider, and the hand goes straight into it (the picture). The same is true of fuelle2 and fuelle3.

**Plan:**
1. **A body that fills the drawn leather at every height:** a still lower part from the bracket plate up to the shut height, plus the riding part, overlapping, so there's no gap through the stroke. Or one shape whose height follows the mover's offset each frame.
2. **Not grabbable:** keep it `grease` (no grip), so the hands slide off and the plank top stays the only hold.
3. **Mind the squeeze:** check the body doesn't crush or pin a climber under the top as it shuts, and that the KO crunch rule (CRUNCH_S, CRUNCH_APART) doesn't fire off it.
4. **All three stepping bellows**, checked in a probe at shut, half and full.

**State:** DONE 12-08 (COURSE-a6, 4c7cb383): three overlapping slick bodies per bellows (the board's, a hidden middle one riding half the stroke, a still one over the sole), so the drawn leather is solid at every height; nothing reaches under the sole to pin anyone.

## 265. 6.6 La Fragua (about 529 m): the great anvils are see-through at the bottom

![265](shots/265_forja_anvil_bottom.webp)

> "anvils are intangible on the bottom, fix that."

**What's going on:** each of the three great anvils is two solids in `tools/peak/areas/a6.py` (lines 196-199, at `HX, HY`), with the model `anvil_great_forja` on top as the skin (`a6_dress.py` line 668: placed at `Y - 1.6`, 2.63 wide, 2.0 tall):
- **the face:** `Y - 0.5 .. Y`, horn and heel, which matches;
- **the waist:** a trapezoid from `Y - 0.5` (1.5 m wide) narrowing to `Y - 1.5` (only 0.7 m wide).

The model doesn't narrow like that: below its waist it spreads into a wide iron bed and feet on the tread (about 2.6 m across at `Y - 1.6`). So the bed, the feet and the lower flanks of the waist are drawn with no collider behind them, and hands and feet go into them (the picture, the second anvil).

**Plan:**
1. **Trace the model's outline:** take `anvil_great_forja`'s silhouette in the z = 0 plane (as note 226 did for the caps) and replace the waist trapezoid with solids that follow the waist, the bed and the feet, down to the tread. Keep the face solid as it is.
2. **Material:** decide whether the waist and bed should be grabbable. They're `slag` now. Ask Parker if it isn't clear; by default, solid and grabbable like the face's iron.
3. **The hammers:** check that the die still lands on the face and that the crunch KO only fires under the die, not against the new bed.
4. **All three anvils**, and the small anvils (`anvil_forja`, a6_dress lines 473 and 512) checked too if they're on the play plane.
5. **A probe** at each anvil for no gap between the drawn iron and the collider.

**State:** DONE 12-08 (COURSE-a6, 1d6065dd): one solid traced from the model's outline (waist, neck, bed lip 1.64 m, foot 1.5 m) down to the tread, kept slick (dark polished iron; a held bed would skip the hammer's chain). The 2.6 m in the note was a footing plate drawn far back, out of the play plane. **Parker's call (12-09):** keep them slick.

## 266. 6.7 (about 536 m, L6 under the east rings): the dynamite is a line, make it a pile

![266](shots/266_forja_dynamite_pile.png)

> "this is not a pile of dynamite, this is a line. make it a pile"

**What's going on:** on 12-02 (solo test) the updraft here became "a bunch of dynamite on the ground that you blow up". It went in as three single sticks laid flat in a row on L6, 1.2 m apart (`tools/peak/areas/a6.py` lines 240-242, x -239.9, -238.7, -237.5, y 535.71). Each is its own hold (`type "dynamite"`, fuse 1.5 s, respawn 6 s, power 8, reach 2.4, lift, no KO; `stages/peak/peak_things.gd` about line 1770). So it reads as a neat line, not a bunch.

**Plan:**
1. **One heap:** about six sticks stacked loosely, three on the floor, two on them, one on top, a little crossed and askew, fuses curling out every way, in the middle of the three spots (about x -238.7).
2. **One hold, one bang:** touching any stick lights the heap: one fuse spark, then one blast from the heap's middle (same power 8, reach 2.4, lift, no KO). The whole heap comes back after 6 s.
3. **The launches still work:** on top of the heap it throws you to the ring over the band; a step off, to the staging ring (as the 12-02 tuning). Check both in a probe, with the throw from the heap's height, not the floor's.
4. **Collision:** the heap is a low solid you can stand on (its outline), the sticks not separately grabbable unless Parker wants it.
5. **The art: a new heap model** (Parker: "ok you can make a new pile model"), `forja_dynamite_pile`: one maker, the a6 method, reviewer gate 8.5. It's built from the look of `forja_dynamite_stick` (fat red sticks, paper bands, curling fuses), the sticks crossed and askew in a loose heap. A scorch ring sits on the floor under it.
   - Its parts are named so the fuse spark can run along one fuse and the heap can hide when it blows and show again on respawn.

**State:** DONE 12-09: the heap wears `forja_dynamite_pile` (r3 8.5): six fat sticks, three on the floor, two leaning, one across the top, each fuse its own lie. Its solid is the model's held outline (0.63 m tall); the spark burns down the lit fuse's own path (`spark`), and the heap no longer jumps to its middle when it is lit. The throw is 11 (Parker's call): stood on top, the chest rises to 548.2 and a hand to 548.0, past the ring over the band (547.3) (`peak_watch` heap266). **Parker's call (12-09):** keep 11.

## 267. 6.7 Tiro de Chimenea (about 544 m): a vent in the east wall for the cross-gust, not a pipe in the background

![267](shots/267_forja_gust_vent.webp)

> "add a vent on this wall, not a pipe in the background"

**What's going on:** on 12-03 (Parker: "Keep it and make sure there is a vent or something that the wind is coming from") I gave the cross-gust a source: the kit's `vent_pipe` at 0.16 scale, laid on its side, its bell mouth 0.5 m out of the east wall (`tools/peak/areas/a6_dress.py` line 699, at (-233.05, 544.5), z -1.0). At that size (0.29 m across), and with most of it buried, it reads as a small pipe stub behind the wall (the arrow), not as where a 6 m/s gust comes from. The gust is `A.wind((-241.5, 542.9, -236.0, 546.1), (-6.0, 0.0), ...)` (a6.py line 243): 1.5 s on, 3.5 s off, warning 0.9 s.

**Plan:**
1. **Remove** the vent_pipe at line 699.
2. **A vent set in the wall's face:** a new model, `forja_gust_vent`, one maker, the a6 method, reviewer 8.5. It's an iron frame let into the east wall's rock, about the band's height (around 2.5 to 3 m tall, centred about 544.5), with louvre slats or a heavy grille, bolted at the corners, soot streaks blown out across the rock from it. It sits flush on the wall at the play plane (the wall's face), not behind it.
3. **Make it the source:** in the warning (0.9 s) the slats rattle, and through the gust they swing open and air and soot stream out of it west into the window. They fall shut after.
4. **Keep clear** of the rings (541.6, 547.3) and the grille bar, and check it doesn't change the wall's collider (decoration only, unless Parker wants it as a hold).

**State:** DONE 12-08 (maker r3 8.5; engine b5130bbd how `slats`; COURSE-a6 839f6aea): `forja_gust_vent` let into the east wall, its six slats knocking in the warning and fanning open in the gust. The soot fan on the rock was skipped (a flat card would read as a sticker).

## 268. 6.7 Tiro de Chimenea (about 545 m): the flap into the play space, blown open by the gust

![268](shots/268_forja_flap_playspace.webp)

> "move this flap to the playspace and make it so it is so it opens when the wind blows it"

**What's going on:** `forja_flap` (`tools/peak/areas/a6_dress.py` line 693) is a still decoration behind the play plane (z -0.70). It hangs slack at rot -23.5 from its pin at (-241.652, 545.926), in the baffle's hinge eyes on the far side of the window (the window: y 543 .. 546 in the baffle at x -241.5 .. -241.0). It doesn't move. The page's plan (line 234) wanted it "rattling 0.9 s before the gust, flung" open, but that was never wired. The gust: `A.wind((-241.5, 542.9, -236.0, 546.1), (-6.0, 0.0), gust={"on": 1.5, "off": 3.5, "phase": 0.0, "warn": 0.9})` (a6.py line 243).

**Plan:**
1. **Into the play plane:** the flap at z 0, hung from the window's top edge on the baffle (its pin at about (-241.25, 546.1)), hanging down over the window: about 3 m long, the window's height.
2. **A real swinging piece** (a mover on a hinge, like La Esclusa's flap or the a5 hinged pieces, driven by the same gust clock):
   - **Lull:** it hangs shut, still.
   - **Warning (0.9 s):** it rattles on its pin, small fast knocks.
   - **Gust (1.5 s):** it swings open WEST, out of the window, to about 70-80 degrees, juddering in the wind, a bang as it hits open.
   - **After:** it falls back shut with a clang and a small swing.
3. **Solid:** a solid iron plate you can hit and stand against.
   - **Not grabbable** (Parker: "and no grabbing the flap"): slick, like the baffle, so it doesn't become a way to ride the gust.
   - Check it can't pin or crush a climber against the baffle or the window's edge (the crunch KO, CRUNCH_S / CRUNCH_APART), and that a climber caught in the gust still goes out of the window as now: it opens outward, ahead of them.
4. **The art:** the flap's existing remake (788eddfa) moved forward, with the hinge eyes on the baffle's play-plane face so the pin isn't hanging on nothing. A probe and frames at shut, warning, open.

**State:** DONE 12-08 (engine 66e00302 `flap` motion; COURSE-a6 92e3f635): the flap hangs in the play plane from the window's top, slick, swinging 75 degrees west in the gust on the wind's own clock, then falling shut with a bang. It's 2.0 m, not 3: shut, its foot stays 0.7 to 1.2 m above the sill, so it can't close onto the sill and crush anyone.

## 269. Los Riscos del Viento (a7): blocky, a block-out, not up to the other areas: natural climbing geometry

Pictures: `docs/peak/quality/riscos/W1_SHEET.jpg` (before the art pass) and `W7_SHEET.jpg` (the latest), shown to Parker 12-06.

> "everything is incredibly blocky and not up to the standard of the rest of our made areas. This looks like placeholder, climbing geometry is way too straight when it should be more natural. This looks like a block out in a ton of ways"

**What's going on:** the art pass (12-03 to 12-05, scenes scored 8 to 9) re-made the models, but it never changed the shapes they sit on. a7's climbing geometry in `tools/peak/areas/a7.py` is still the 11-13 block-out:
- **La Torre** is one 6 x 96 m box (`sbox(TW, 578.0, TE, 674.0)`, line 92) with box-shaped alcoves and windows cut out of it (`sbox` holes, lines 93-100). Its east face is one dead-straight drop.
- **The east face** (`FACE`, lines 69-80) is a dozen straight segments, most of them vertical (x -230 from 578 to 590; -243 from 600 to 604.6; -249.5 from 647.6 to 653).
- **El Balcon** (line 59) is a five-point slab with a flat top and square ends.
- **The ledges** are flat `A.ledge` bars with square ends (22 of them), and the solids are mostly few-point polygons with long horizontal and vertical edges.

The rock models are fitted to those outlines, so however much detail goes into their faces, the silhouettes stay rectangles: towers, steps and windows read as boxes. The reviewer judged the faces at fixed cameras; the silhouette was never the bar. a4's and a5's outlines, by contrast, were drawn as natural shapes from the start.

**Plan (a remake of a7's shapes, then its art):**
**Parker's direction (12-06):** "remember that art can change geometry, that is totally fine and expected and should happen. General game shape will stay the same anyway. Also the art can completely rework this area's look, only the general ideas need to stay. We have gotten way better at art since the time we did the test in this area, so disregard it and do what we can to make this place beautiful." So the plan below is now a full remake, run as step 4b of `CHANGE_PASS_1205.md`. The design sheet is checked by the reviewer, not held for Parker.

1. **A design sheet first.** Every a7 camera with the new natural outline drawn over today's, before anything is built:
   - La Torre as a real sea-stack style rock tower: leaning, tapering, fractured into stacked blocks with bulges, notches and overhangs, its alcoves and windows as ragged caves, the shaft and chimney as a natural crack;
   - the east face as broken rock with corners, buttresses and cracks;
   - El Balcon as a shelf with a broken, sagging lip;
   - the shoulders, arch, needles, horn, cornice and gully the same way.
2. **The route stays.** Every rest ledge, reach and challenge move keeps its distances (the `A.challenge` moves and the reach tiers), so the climb plays the same and only looks natural. Where a ledge is stood on, its top stays walkable but uneven, with ragged ends, not a square bar.
3. **The rule for the outlines:** no straight edge longer than about 1.5 m on rock, no right angles, no axis-aligned box holes. Built things can stay straight: the cableway's station, the scaffold, the deck and the fence.
4. **Rebuild the models over the new outlines:** the rock stems (`riscos_tower_*`, `riscos_face_*`, `riscos_balcon*`, `riscos_shoulder_*`, `riscos_arch_body`, `riscos_cornice*`, `riscos_horn*`, the needles, the gully), one maker per model, the reviewer at 8.5. The scenes go to 9 judged against a4 and a5, from the fixed cameras and the look-around (note 245).
5. **Checks:** the route's moves (lint, `--peakrules`, the challenge probes), the floating and z-fight sweeps, frames.
6. **The areas after it:** a8's rock (its stations and towers are built things and can stay straight) and a9 to a11 (the same 11-13 block-out method) get the same silhouette check before Parker plays them. They're likely to have the same fault.

**State:** in the game (the 12-30 check of every old note).

## 270. a7 (and a8, a9): floating flags above the prop flags

Seen on the a7 sheets (`docs/peak/quality/riscos/W7_SHEET.jpg`), 12-06.

> "Theres also like floating flags above prop flags? this is not finished"

**What's going on:** two streamers fly from every flag pole, and one of them floats.
- **The prop's own:** a7's `flag()` helper (`tools/peak/areas/a7_dress.py` line 290) places the kit's `streamer_pole`, made 4 m tall with its own streamer at the top, scaled down to the flag's height (`scale=h/4`: 0.4 to 0.75), but it keeps `size=(0.2, 4.0, 0.2)`.
- **The engine's:** note 89's wind streamers (`stages/peak/peak_zones.gd` `_streamers_in`, about line 2535) add a second streamer to every pole standing in a wind, at `at.y + size.y * 0.96`. That reads the unscaled 4.0 m size and ignores `scale`, so it flies at 3.84 m over the pole's foot while the pole is only 1.6 to 3.0 m tall: **0.8 to 2.2 m of empty air** between the pole's top and the engine's streamer.

Every scaled pole has it:
- **a7:** six `streamer_pole`s;
- **a8:** three;
- **a9:** seven (scale 0.75, about 0.8 m up).

The wind socks (`wind_sock`, `tormenta_wind_sock`, scale 1) get an engine streamer on top of their own sock as well.

**Plan:**
1. **The engine reads the real height:** `size.y * scale` (`peak_zones.gd` `_streamers_in`), so its streamer starts at the pole's top.
2. **One streamer per pole:** where the engine flies a streamer, the model's own streamer object is hidden (the pole's mesh keeps only the pole), so the one that moves with the wind is the only one. Socks keep their own sock and get no extra streamer: the sock itself turns with the wind.
3. **A lint rule:** a pole deco with a scale must have the engine's top within 5 cm of the model's top.
4. **Frames** at each a7 flag in a gust and in the lull. Part of note 269's "not finished": a7's whole pass is judged again after the remake.

**State:** DONE 12-08 (engine): the wind streamer starts at the pole's real top (size times scale), the pole's own drawn streamer is hidden so only the moving one flies, and wind socks get none. 7.1 and 7.9 frames show the flag on its pole and the sock alone. (The lint rule isn't added yet.)

## 271. The summit's machine room door (11.2, about 965 m): the spot in front of the door spits you out; only behind the door should

![271](shots/271_summit_door_spit.png)

> "ok notes mode. For some reason right here is teleporting me back out of the room. Make it so that only behind the door is what teleports you out"

**What's going on:** the block-out (5d6e59a9, `tools/peak/areas/a11.py`, section 11.2) has three void pipes that spit you onto the platform. One of them covers the doorway through the wall: `rect [-364.0, 963.5, -360.0, 967.2]`, on while the door is down (`"while": {"mover": "puerta", "home": True}`). It was meant to catch someone standing in the doorway when the door drops, but it covers the whole wall's thickness, x -364 to -360. The steel door stands in the middle of that, at x -362.5 .. -361.5, so the 1.5 m on the platform's side of the door (x -361.5 .. -360, where the arrow points, between the door and the breaker) is inside it too. Walk up to the shut door and it takes you and spits you back out.

**Plan:**
1. The doorway pipe covers only the room's side of the door: `rect [-364.0, 963.5, -362.5, 967.2]`. The room's own pipe (x -407 .. -364) stays.
2. A probe line: a body standing at x -361.0 in front of the shut door is not taken; one at x -363.0 behind it is.

**State:** DONE 12-07: the doorway's spit-out covers only the room's side of the door (x -364 .. -360.8).

## 272. The summit's machine room: falling into the void resets the room (door shut, lever up), and the void takes you deeper

> "The door should also shut and the room reset and the lever close when you get kicked out falling in the void. The void also needs to not teleport you until you fall deeper in, the teleport barrier is too clsoe right now"

**What's going on:** in the block-out (5d6e59a9, `tools/peak/areas/a11.py` section 11.2):
- **No reset:** the void's pipe (`rect [-407.0, 950.0, -367.5, 963.4]`, always on) spits you onto the platform but leaves the room as it was. The door stays up until its 40 s timer (`"timer"` in `peak_things.gd`) runs out, and the breaker stays down until then. Whatever else moved (the service trolley) stays where it was.
- **Too shallow:** the pipe's top is at 963.4, only 0.6 m under the platform's level (964) and about 2 m under the bull wheel's rim. A slip off the first machine is taken almost at once, before you see yourself fall into the dark.

**Plan:**
1. **A pipe that resets things:** a new pipe key, `"resets": ["puerta", "carrito"]` (`peak_zones.gd` `_tick_pipes`, at the moment it takes you). Each named mover goes straight home through a new `PeakThings.mover_reset(id)`:
   - the door drops shut with its clunk;
   - the breaker springs back up (it already re-arms once its door is home: `_tick_levers`);
   - the trolley goes back to the gallery's end.
   - The room's own pipe (being inside when the light dies) gets the same key, so both ways out leave the room as you first found it.
2. **Deeper:** the void's pipe top goes down to about 957, about 7 m under the platform, so you drop well into the black first. Its dark zone and the black card go down with it.
   - a11's region floor is 962 (`FRAME` in `tools/peak/peaklib.py`). If the game stops an area's zones once you're below its region, lower the floor to about 948 so the pipe still sees you.
3. **The probe** (`tests/peak_summit_probe.gd`):
   - door up and trolley moved, then a body dropped into the void: it isn't taken until under 958, comes out on the platform, and the door is home, the breaker up and the trolley home;
   - note 271's line.

**State:** DONE 12-07: the void's pipe is 7 m down (top 957); every spit-out pipe has `"resets"` (the station door, the exit door, the trolley) through `PeakThings.mover_reset`; the breaker re-arms when its door is home.

## 273. The summit's breaker (11.2): left is open, right is closed

![273](shots/273_summit_breaker_sides.png)

> "make it so the lever left is open, and right is closed"

**What's going on:** the breaker is `A.lever("breaker", (-359.1, FLOOR), "puerta", length=1.3, rest=12.0, pull=-12.0, ...)` (`tools/peak/areas/a11.py`, 11.2). A lever's angles count counter-clockwise from upright, so + leans west (left). It rests leaning left (12 degrees), the door shut, and is drawn over to the right (-12) to open the door. That's backwards from what Parker wants.

**Plan:**
1. Swap the sides: `rest=-12.0` (leaning right: closed, the door down) and `pull=12.0` (drawn over to the left: open, the door runs up).
2. Check the hand still takes the grip at its top from the platform side.
3. Note 272's reset springs it back to the right (closed).

**State:** DONE 12-07: the breaker rests leaning right (closed) and opens drawn left (rest -12, pull 12), moved to x -357.4.

## 274. The summit's machine room door (11.2): a double door that swings open towards you, with windows

![274](shots/274_summit_door.png)

Parker's reference (a swinging double door: two leaves, a window high in each, metal kick plates below): ![274 reference](shots/274_summit_door_reference.png)

> "I want this door to be a double door that opens by swinging out towards you. It does not hit you or anything. But I want it to swing open, one door going to the back of the play space, one to the front, so you can then go through. The door would obstruct the vision of you a little, that is fine, it should have a window on it that you can see yourself through like the one pictured, though window a little bigger"

**What's going on:** the block-out's door (`tools/peak/areas/a11.py` 11.2, mover `puerta`) is one iron slab, 1.0 x 3.2 m, at x -362 in the middle of the wall. The breaker's path motion slides it straight up 3.3 m into a slot in the rock (`"pts": [[-362.0, 965.6], [-362.0, 968.9]]`), and 40 s later it drops back (the `"timer"`). It reads as a portcullis, not a door.

**Plan:**
1. **Two leaves across the doorway's depth:** hinged on upright pins at the doorway's platform-side face (x -360): one at the front edge of the play space (z +1.2), one at the back (z -1.2), each 1.2 m wide and about 3.2 m tall. Shut, they meet in the middle (z 0) and fill the doorway; from the camera that reads as the door seen edge-on in its frame.
2. **They swing out towards you:** pull the breaker and both turn 90 degrees about their pins, east, over about 0.8 s. The front leaf ends up standing face-on in front of the play space, the back leaf face-on behind it, the doorway clear between them. When the light's time is up (and on note 272's reset) they swing back shut, with a bang.
3. **They never hit you:** the leaves are drawn only. What blocks the doorway while shut is one plain collider in the doorway, there only while the door is shut (the mover's own shape, put home or away as now; it no longer has to be seen sliding up). Swinging leaves don't push or knock anyone.
4. **Windows you can see yourself through:** each leaf has a window high up, bigger than the reference's (about 0.6 x 0.9 m on a 1.2 m leaf), glazed with a see-through pane, a dark rubber frame, and a scuffed metal kick plate below. The front leaf hides you a little as you pass behind it; through its window you see yourself.
5. **Room for them:** opened, the leaves stand over the platform from x -360 to -358.8, where the breaker is now (-359.1). The breaker moves east, to about -357.4, clear of the front leaf.
6. **Engine:** a follower how that turns a deco about its upright pin by the door mover's progress (0 shut .. 1 open), so the leaves follow the breaker, the timer and the reset (`peak_things.gd`'s followers, beside `turn` and `pump`).
7. **Model:** `cumbre_station_door_leaf`, one maker, the reviewer at 8.5 (a block-out stand-in until then: a pale panel with the window cut through and a dark frame).
8. **Note 271's doorway pipe** covers only the room's side of the leaves (x -364 .. -360.2).
9. **The probe:** shut, the doorway blocks and the leaves are across it; pulled, the collider is gone and the leaves stand at 90 degrees, front one at z about +1.2; time up, all back.

**State:** DONE 12-07 (block-out): a hidden collider slab blocks the doorway and runs up into the rock; two leaves (stand-in frames round an open window, model `cumbre_door_leaf` to come with the art) swing 90 degrees on upright pins (follower how `hinge`), one to the front, one to the back. The window glass and kick plate come with the art.

## 275. The summit's machine room: 60 seconds of light, not 40

> "Make the time to be in the room 60 seconds, not 40"

**What's going on:** the light holds `LIGHT_S = 40.0` seconds (`tools/peak/areas/a11.py`, the constants at the top): the door's `"reset"` with `"timer": True`, counted from the moment the door is fully open.

**Plan:** `LIGHT_S = 60.0`. The probe reads the door's own `reset`, so it follows.

**State:** DONE 12-07: `LIGHT_S = 60.0`.

## 276. The summit's machine room: black while the door is shut (now, not with the art)

![276](shots/276_summit_room_not_black.webp)

> "Im guessing the plan is to black out the room during the art pass?"

**What's going on:** the room was meant to be black already. It isn't, because of how the course's dark zones work. A dark zone (`A.dark`) doesn't paint the room: it darkens the whole screen by how dark it is where the CLIMBER stands (`stages/peak/peak_zones.gd` `darkness()`, eased, capped at `DARK_MAX` 0.55). The block-out's room dark (0.92 while the door is down, 0.15 while it's up) only darkens your screen once you're inside. Standing on the platform outside the shut door, you see straight in at full light: the bull wheel and the gears (the picture). And even inside, the cap holds it to 0.55.

**Plan (part of the block-out, not the art):**
1. **A black veil over the room:** one card covering the room's whole opening (x -407 .. -364, y 961 .. 982.4), in front of the machines, at full black while the door is shut. Nothing of the room shows from the platform: only the dark, and later the eyes.
2. **The lights come on with the door:** when the breaker opens the door, the veil fades out over about 1 s with a flicker (two or three quick blinks, like lamps catching). When the light's time is up (or note 272's reset), it snaps back to black at once, with the thump.
3. **Engine:** a card or deco that fades by a mover's state, the same "while" the zones use (`_zone_on`). For example, a deco follower how `fade` that sets its alpha from `mover_home(id)`, with the flicker on the way out.
4. **Inside:** the climber-centred dark stays as the second layer: 0.15 while lit. The spit-out's own void look already closes the screen to black when you're taken.
5. **With the art (later):** the eyes in the back wall's cracks, seen only while lit (the 11-28 drawing).

**State:** DONE 12-07: a black veil (`cumbre_room_veil`, follower how `veil`) covers the room while the door is shut, blinks out as it opens, back at once when it shuts.

## 277. Wheels: solid circles, no pockets to get stuck in (the summit's gears, and every wheel on the mountain)

![277](shots/277_wheels_pockets.png)

> "When squished between gears, I ended up stuck INSIDE this wheel, not squished thourgh and knocked out into the void. Make sure you cannot end up inside the wheels, like they should be solid circles. This applies anywhere there is a wheel. Collision should match geometry but not when there is wheels like this you can get stuck in, we don't want pockets that you can clip into"

**What's going on:** `A.wheel` (`tools/peak/peaklib.py` line 543) builds a wheel's collision from its drawn parts: a hub, its spokes, and (with `rim > 0`) twelve chords for the rim. So a rimmed wheel is a hollow ring with open wedges between the spokes. Squeezed hard between two meshing gears, a body is pushed through the rim's chords into a wedge and stays there, turning with the wheel, instead of being crushed and thrown into the void (the picture: the summit's third gear, `engranaje_3`).

The rimmed wheels with these pockets:
- **a11:** `rueda_toro` (the bull wheel) and `engranaje_1..3` (block-out, 5d6e59a9);
- **a1:** `polea_grande` (r 3.0, the winding wheel);
- **a7:** `bullwheel` (r 3.8);
- **a8:** `sheave1`, `sheave2` (r 1.0).

Open wheels without a rim (the turnstiles, a2's mill wheel, a10's vane) have no closed pockets. a5's rolling gear is `A.roller`, to be checked the same way.

**Plan:**
1. **Rimmed wheels collide as solid discs:** `A.wheel` with `rim > 0` makes one solid disc shape (a 24-gon at the rim's outer radius, the gears' teeth as small blocks on it where a wheel has them). The hub, spokes and rim are drawn only, as now by the model or the drawn pieces. So what you touch is the circle you see, and there's nothing to clip into.
2. **The squeeze still kills:** two meshing discs pinching a climber is a crush. The crunch rule (CRUNCH_S, CRUNCH_APART) knocks them out and they drop into the void, as Parker expects.
3. **The routes over them still work:**
   - the summit's machine route rides the rims (over, under, over: lint and the summit probe);
   - a1's winding wheel and a7's bull wheel are checked for any route that used a spoke as a hold, and a hold moves to the rim if so.
4. **The audit, everywhere there's a wheel:** every `A.wheel`, every `roller`, the spin movers' own shapes (a5's gears, any cog or drum built by hand), against the rule "no closed pocket a body can be pushed into". This goes with note 261's spinner audit.
5. **A probe:** a body pressed between two meshing summit gears ends knocked out and outside both wheels, never inside a rim.

**Parker, with a second picture (stuck inside the second gear, turning with it):**

![277 b](shots/277_wheels_pockets_2.webp)

> "yea see this? this can't happen. We dont want any place you can get infinitely stuck like this"

So the rule is wider than wheels: **no place on the mountain where a climber can end up stuck for good.**
6. **A pocket sweep** (`tools/peak/sweeps.py`, a new `POCKET` row beside ZFIGHT and FLOAT): every closed space inside a solid's or a mover's shapes (between spokes, inside a rim, in a cage, behind bars, in a slot between two pieces) big enough to hold a climber's piece (about 0.25 m) but with no way out wider than a body (about 0.6 m) is a hit. Run over every area. Each hit is closed off (filled solid, like the wheels) or opened up.
7. **The game's own safety net:** if a climber is held inside a moving piece's outline (inside a wheel's circle, or pinned by the same mover) for more than about 2 s, they're knocked out and dropped clear, the way a crush is. So any pocket the sweep misses can't trap anyone for good.

**State:** DONE 12-08. 12-07: the summit's bull wheel and gears are solid discs (`A.wheel(..., solid=True)`). 12-08: the game's stuck safety net (the engine), and every other rimmed wheel solid too: a1's Polea Grande (1.9), a7's bull wheel and a8's two sheaves (8.4), each one disc to its rim's outside (lint 412/0, the peak batteries 0). The wheels with no rim (a2's mill wheel, a10's vane, the summit's turnstiles) are spokes in open air, with nothing to be shut inside. Then the pocket sweep (`tools/peak/pocket_sweep.py`: every area's still solids and movers at home, at 5 cm, looking for slots 0.15 to 0.55 m wide running 0.5 m or more to a closed end). It finds 14, none a trap you can reach:
- the sawhorses (a0's town, a7's gully head): the space under each is shut by its legs, and the overhang past its east leg is open;
- a10's mast: the gaps between its rungs, a ladder;
- a9's serac: a 0.2 m gap between its ice and its snow cap, room for a hand, not a head;
- a7 under R2's back wall: a slick slot 0.48 m tall and 3 m long between the slab and the wall's underside, which opens only west into the hidden rock behind the face. Nobody can reach it; the a7 remake (4b) should close it anyway.
Moving pieces squeezing together (the gears' kind) are the stuck net's and the rules battery's job, not this sweep's.

## 278. The summit's gear train: the nip between two gears squeezes you through into the void

![278](shots/278_gears_nip.png)

> "right here should squeeze me out into the void, might need a little less overlap between the wheels here so that happens"

**What's going on:** the block-out's three gears (`tools/peak/areas/a11.py` 11.2, `GEARS`) are placed with their rims exactly touching:
- **gear 1 and gear 2:** hubs (-381.4, 969.6) and (-385.3, 970.5), 4.00 m apart, radii 2.2 + 1.8 = 4.0;
- **gear 2 and gear 3:** hubs 4.20 m apart, radii 1.8 + 2.4 = 4.2.

At the top of each meeting point both rims turn into the nip (gear 2 turns clockwise, gears 1 and 3 counter-clockwise), so a climber resting there is carried into the V between them. But the rims meet with no gap, so there's nothing to be pulled through: the climber sits in the V on top (the picture). Once note 277 makes the wheels solid discs, the V is closed for good.

**Plan:**
1. **A gap at each nip:** move the gears apart so their rims (the collision discs, at the teeth's roots) leave about 0.35 m between them at the closest point. That's narrower than a climber's body, so the nip still grips and crushes, but a body carried in is pulled down through it and drops out underneath. Each gear's turn is kept, and the drawn teeth still overlap, so they read as meshing.
2. **What happens in the nip:** the crush rule (`CRUNCH_S`, `CRUNCH_APART`, the moving-pieces KO) knocks you out as you're squeezed, and you fall into the void below: note 272's deeper void takes you and resets the room.
3. **The route keeps its flings:** the moves over, under and over are re-measured after the gears move (lint).
4. **A probe:** a limp body set in each top V is carried into the nip, out underneath, knocked out, and taken by the void. It never rests in the V or ends inside a gear (note 277).

**State:** DONE 12-07: the gears spaced for a 0.35 m nip between each pair of discs.

## 279. The summit's machine room way out: a fast trolley that throws you onto a slick stretch, and an exit door that slams behind you

![279](shots/279_summit_exit_slide.png)

> "make the zipline go faster and launch you into this hallways like the minecart does in area one. Make this circled part slippery and not grabbable, and make there be a door here that is open when the lights are on. If you are in this part of the hallway when the lights would go out, they do not and the door stay open until you go out it and then it shuts behind you. If you still have time when you make it past the door, it still slams behind you. So basically the zipline will zip you to the slippery and you will slide out of the room, with the door slamming behind you"

**What's going on:** in the block-out (`tools/peak/areas/a11.py` 11.2):
- **The trolley** (`carrito`) runs east along the roof's rail at 4.5 m/s from the gallery (x -404.35) and stops at -366.2. You let go and reach for the hallway's floor (x -364, 980.3).
- **The hallway floor** is a plain held stone ledge from x -364 to -347.8. The circled part is its first stretch, from the room's east wall to Parker's red line.
- **No exit door:** the room ends at x -364 for the spit-out (the room's pipe), and nothing marks the way out.

**Plan:**
1. **A faster trolley that throws you:** its speed up from 4.5 to about 8 m/s, with the mine cart's throw at the end of its rail (a0's cart: `"slam": {"v": 0.65, "up": 3.0, "kick": 0.2, "cap": 10.0}` on the once-mover, `peak_things.gd` `_slam`). Whoever is on its handle is flung east, low, through the room's east edge onto the hallway's slick stretch. It still rolls home after (`rolls_home`).
2. **The slick stretch:** the hallway's first stretch, from the room's east wall (x -364) to the new door at Parker's red line (about 3 m in, x about -361; set from his picture), is `wet`: slippery, not held, sloping a hair east so a thrown body slides out of the room, not back in. The rest of the hallway stays held stone.
3. **The exit door at the red line:** a slab across the hallway (block-out: plain iron; with the art, a door to match note 274's). It's open while the light is on and shut while the room is dark. Its collider is there only while it's shut, as note 274's door.
4. **The light waits for you on the slick stretch:** if the room's light would run out while you're on the slick stretch (between the room and the exit door), it doesn't. The room stays lit and the exit door stays open until you're past it.
5. **Past the door, it slams:** the moment you're through (a line just east of the exit door), the exit door slams shut behind you with a bang and dust, whatever time was left. The room goes dark: the station door shuts and the breaker comes back up, as when the time runs out. The room is reset for next time (note 272's reset).
6. **Engine** (beside note 272's `"resets"` and the zones' `"while"`):
   - a `"hold"` zone: while the climber is in it, a named timed mover's timer doesn't run out (the light's `"timer"`);
   - a `"cross"` zone: entering it sends named movers home (the exit door, the station door, the trolley), with the slam's sound and dust.
7. **Note 276's black veil** covers the room only, west of the exit door, so the hallway beyond is never blacked out.
8. **The probe:**
   - the trolley's throw lands a limp body on the slick stretch, and it slides to the exit door;
   - time runs out with a body on the slick stretch: the light holds and the door stays open;
   - cross the line: the door slams and the room goes black and resets;
   - cross with time left: the same.

**State:** DONE 12-07: the trolley at 8 m/s with the cart's throw (`slam`); a slick stretch from x -364 to -361; the exit door `salida` moves with the station door (path mode `mirror`); a `hold` zone on the stretch keeps the light on; a `cross` zone past the exit door slams everything home with dust.

## 280. The gym's floor 1 (11.5, about 1012 m): all of the east floor breakable

![280](shots/280_gym_floor_breakable.webp)

> "make all this floor breakable"

**What's going on:** in the block-out (`tools/peak/areas/a11.py` 11.5), floor 1 east of the broken bay is two pieces:
- a 2 m rotten board beside the bay (x -356 .. -354, `plank` with `hold=STEP`: it goes 3 s after you land, back in 12 s);
- the held floor from -354 to the east wall (x -344.5, `wood`, solid for good).

Out of the door, the ticket booth's landing (x -344.5 .. -335.2, `plank`) is held too. The circle takes in all of it: floor 1 east of the bay and on out under the door onto the landing.

**Plan:**
1. **Breakable boards:** floor 1 from the bay (x -356) to the east wall, and on out across the landing, laid as boards about 1.8 m long. Each board breaks on its own 3 s after something lands on it (the rotten boards' `STEP`, `crumble`, back in 12 s), dropping its pieces down through the stilts onto the face, as a5's breakable tiles do (with their own break piece, not a box: `peak_things.gd` `CHUNK_BY_SKIN`).
2. **What it means for the route:** you come up the booth's ladder onto the landing, then in at the door and west along floor 1 to the bar over the bay. With every board breakable, it's a run: stop on a board for 3 s and you're through it, onto the open face and down to the balloon (a10). The ladder's top keeps its hand holds, so you can wait on the ladder.
3. **Whether the landing breaks too:** the circle runs out past the wall onto it, so it's in by default. If Parker would rather the landing by the booth stay a safe place to stand, it stays held. A question at the fix pass.
4. **Lint:** the route's reaches along floor 1 are unchanged. A probe: each board drops 3 s after a body lands and comes back.

**State:** DONE 12-07: floor 1 from the bay to the door is six breakable boards, and the landing three more. The booth's own end (x -339.4 .. -335.2) stays held (Parker's question still open). **Parker's call (12-09):** the booth's end stays solid and held.

## 281. The gym's floor 2 (11.5, about 1017 m): the east floor and the ladder's foot gone from the play space

![281](shots/281_gym_floor2_east_gone.webp)

> "remove this floor and this much of the ladder, it can be broken off in the background, but remove the play space part here"

**What's going on:** in the block-out (`tools/peak/areas/a11.py` 11.5), floor 2 east of the bay is:
- a rotten board (x -356 .. -354);
- the held floor from -354 to the east wall (-344.5), at 1017.

The ladder up to floor 3 stands on it at x -346.2, rungs from 1017.6 to 1022.1 (`F2 + 0.6 + 0.75 i`, seven rungs). The route swings the three heavy bags east and drops onto that floor to reach the ladder.

**Plan:**
1. **Out of the play space:** floor 2's east floor and its rotten board, and the ladder's lower half: the rungs under about 1019.8 (the boxed part in the picture), leaving the top three (about 1020.6, 1021.35, 1022.1) hanging from floor 3.
2. **In the background only:** what's left is drawn behind the climb, never held:
   - the floor's snapped joist ends in the east wall, a few boards hanging;
   - the ladder's broken-off rails.
3. **The new move:** from the last heavy bag (x -351), fling east to the ladder's hanging foot (x -346.2, about 1020.6). A miss drops onto floor 1's breakable boards (note 280). The lint re-measures the fling.

**State:** DONE 12-07: floor 2's east part out; the ladder keeps its top three rungs; a broken stub drawn behind.

## 282. The gym's floor 2 (11.5): the west walkway gone too, so floor 2 is only the bags

![282](shots/282_gym_floor2_west_gone.webp)

> "remove this walkway too"

**What's going on:** floor 2's west walkway (`tools/peak/areas/a11.py` 11.5) runs from x -368.2 to the rotten board at the bay (-362 .. -360), at 1017. The route comes up the climbing rope by the west wall (x -369.0, from its beam at about 1018.5), steps onto the walkway, and swings off it to the first heavy bag (x -365).

**Plan:**
1. **Out of the play space:** the west walkway and its rotten board. With note 281, floor 2 is gone from the play space entirely: the three heavy bags hang over the open room between floor 1 and floor 3.
2. **In the background only:** its snapped joist ends in the west wall and a hanging board or two, never held.
3. **The new move:** up the climbing rope to near its beam, swing, and fling east to the first bag. Then bag to bag, and from the last bag to the ladder's hanging foot (note 281). A miss anywhere drops to floor 1's breakable boards (note 280) or through the bay onto the face.
4. **The rope's beam** (the short ledge by the west wall) stays as what the rope hangs from. Not a floor to stand on: lined slick on top, or held only as the rope's anchor. Lint re-measures the rope-to-bag fling.

**State:** DONE 12-07: floor 2's west walkway out; the rope's beam is slick; off the rope straight to the first bag.

## 283. The gym (11.5): the undersides of floor 3 and the roof can't be held

![283](shots/283_gym_undersides.webp)

> "make the undersides of these walkways not grabable"

**What's going on:** in the block-out (`tools/peak/areas/a11.py`):
- **Floor 3** (1022) is held `wood` ledges, 0.5 m thick.
- **The gym's roof**, the stadium's floor (1032), is held `stone`, 0.6 m thick.

Every face of a held solid grips, so a climber can hang from their undersides and go hand over hand along the ceiling: past the heavy bags under floor 3 and past the fixed rings under the roof (the boxed strips in the picture). That skips the bags and the rings.

**Plan:**
1. **Each of those floors in two layers:** a thin held top (about 0.15 m: the walking surface and the lip a hand can still catch at the edge, as the pits' rule, note 52) over a slick body (`wet`) making up the rest, so the underside and the lower part of each end can't be held. Done through a small helper in a11.py (a floor with a slick belly), used for floor 3 (both halves; the joist over the bay keeps its grip, it's a hold of the route), and for the roof's underside inside the hall (x -371 .. -344.5).
2. **The rings and the ladder stay held:** the rings' brackets and the hanging ladder are their own pieces.
3. **The other gym floors:** floor 1's breakable boards (note 280) have nothing under them but the stilts; their undersides follow the same rule.
4. **The probe:** a hand reaching up to each underside finds no grip; a hand at each floor's lip still holds.

**State:** DONE 12-07: floor 3 and the roof inside the hall are a thin held top over a slick belly (`floor()`).

## 284. The gym's hanging ladder (11.5, about 1031 m): its top rung blocks the hatch

![284](shots/284_gym_hatch_rung.webp)

> "remove the top rung of this ladder as it is impassable right now"

**What's going on:** the ladder hanging from the hatch (`tools/peak/areas/a11.py` 11.5, `HANG_X = -346.4`, `RUNGS_G = [1027.4 .. 1031.4]`) has its top rung at 1031.4. That's level with the underside of the roof (the stadium's floor, 1031.4 .. 1032), right in the hatch: a 1.6 m gap, x -347.2 .. -345.6. The rung is a solid bar across the opening, so nobody can climb up through it.

**Plan:**
1. Drop the top rung: `RUNGS_G` ends at 1030.6. The ladder's rails stop at the roof's underside, so nothing stands across the hatch.
2. Check the hatch is wide enough for the body to pass with a hand on the roof's lip (widen it to about 2.0 m if the probe says not).
3. The lint re-measures the last rung to the stadium's floor (1030.6 to 1032: a reach of about 1.6 m); the probe climbs a body through.

**State:** DONE 12-07: the hanging ladder ends at 1030.6.

## 285. The gym's floor 1 (11.5): the big barbell over the bay goes; weights in the background instead

![285](shots/285_gym_barbell_gone.webp)

> "remove this thing entirely, we can have some like dumbels and barbells in the background but remove this big ol thing"

**What's going on:** the block-out's barbell (`tools/peak/areas/a11.py` 11.5) spans the broken bay at `BAR = 1013.8`, x -362 .. -354:
- the bar (`A.beam`, iron, held);
- two plates (`A.hold`, r 0.7);
- their rack's uprights (ghost).

The route crosses the bay hand over hand along it.

**Plan:**
1. **Out entirely:** the bar, its plates and its uprights.
2. **The bay's crossing without it:** the bay is 4 m (x -360 .. -356) with a 2 m rotten board each side, and floor 1 east of it all breakable (note 280). It becomes a run and a fling: across the breaking boards and over the gap to the west floor (about 5 to 6 m, F2), with the lint re-measuring it. If it's too much, a plain beam end or a broken joist stub at the bay's edge gives a hold. A question for after the next play.
3. **The background:** a rack of dumbbells and a couple of barbells on the back wall (x about -368 .. -364 and -352 .. -348), a bench, a plate tree. Drawn only (`ghost` / decos behind the climb), never held. Block-out shapes now, kit models with the art.
4. **The two weight blocks on the floor** (x -366.5, -364.5, the orange crates) stay as the low obstacles they are, unless Parker says otherwise.

**State:** DONE 12-07: the barbell is gone; dumbbells, two barbells and a bench drawn behind; the bay crossed by a fling over the rotten boards.

## 286. Holding a heavy bag (or anything hanging) lets you fly: steer through the air with no swing

![286](shots/286_bag_flying.png)

> "right now, if I hold a pumching bag, I can just fly. Like I can control where I go magically, just pulling one way, no momentum needed no swing needed. Lets see if we can fix that. It would apply to any hanging thing too"

**What's going on:** the climber's limb pull (`climber/climber.gd` `_tick_joints`, about line 2199) has two rules.
- **On rock:** the steered limb pulls with the full `drag_strength` (several body-weights). When the hold is something loose (`_loose_holds`), the same force is put back on that loose thing the other way.
- **On ropes (all holds `peak_rope`):** the pull drops to `rope_pull` (a little more than the body's weight) and is paid by the climber's own gripping hands along the rope (note 11-12: "it moves the body on the rope and never the body through the air").

The rope's segments carry the `peak_rope` meta (`stages/peak/peak_things.gd` line 662), but a rope's **bob** doesn't (the heavy bag, line 683: it gets only `peak_swing`). So holding a bag isn't "on ropes": the limb pulls with the full rock-strength force, and its reaction goes into the bag, which is pinned to its anchor by the chain. The anchor soaks it up, and the climber is pushed wherever they aim, with no swing needed. The same goes for any hanging loose thing that isn't a rope segment: bobs (the bell rope's handle, the bags), and possibly hanging bodies and pendulums.

**Plan:**
1. **Everything that hangs follows the rope rule:** a rope's bob gets `peak_rope` like its segments (and keeps its `peak_swing` head), so holding it means the rope's pull: `rope_pull`, paid by your own hands along the line to the anchor, lifting only from above (`rope_lift`).
2. **The audit:** every held thing that swings or hangs free, checked the same way: rope and chain bobs, `A.body` pieces on hinges, pendulum bobs, the cable trolleys (`trigger: grab`, which move on their own), the bell's cord, the summit's bags. Anything free to swing that isn't a rope segment gets the rule.
3. **What you can still do:** pump. Swing your body by moving your limbs (the force stays inside the body), build momentum and let go at the right moment, as on a rope. You can't steer through the air on it.
4. **`climber/climber.gd` is in Top Dog's lane** (the rope work, notes 236 and grapple): the change is made with Top Dog, or by Top Dog.
5. **A probe:** a climber holding a still bag with one hand, the stick held hard to one side for 3 s: the body's centre moves less than about 0.3 m. From a pump, the swing still grows.

**State:** DONE 12-08. 12-07: a rope's bob carries `peak_rope`, so a held bag is on the rope rule (`peak_things.gd`). 12-08, the audit: every other hanging thing is either a rope (its pieces and planks already carry `peak_rope`), a mover the engine drives (the censers, the swings: fixed, so holding one is holding rock), or one rigid body on a hinge. The only hinged body on the mountain is a8's dead gondola (8.9); the lab's crank is the test lab only. A held hinged body pays every pull back itself (`climber.gd` `_loose_holds`), and its hinge pushes only through the pivot, so you can climb about it and pump it, but not steer through the air. Nothing more to change; play will show if the gondola feels wrong.

## 287. The summit's saddle meets the gym's west wall (about 1011 m): stuck there for good

![287](shots/287_saddle_gym_corner.webp)

> "you get stuck forever here"

**What's going on:** the slim mountain's saddle (`tools/peak/areas/a11.py`, `FACE` and `TOP`) comes down from the tower's foot (-386, 1015.5) to the face's top corner at (-372, 1011.0), and the east face falls away from there. The gym's west wall (x -372.2 .. -371) starts at 1011.2, right on that corner. So the slick slope runs down into the foot of a wall with no gap under it: a V where the slope meets the wall. A climber sliding down the saddle (a miss off the bridge, or anyone sent this way) comes to rest in the V and can't get out. The 11-28 drawing has the falls slide on under the gym and down the open face.

**Plan:**
1. **A gap under the gym:** the face's top corner comes down from 1011.0 to about 1008.5 (the saddle a little steeper from the tower's foot, about 27 degrees). The gym's west wall and floor 1 then stand 2.5 m or more over the rock at their west end. A slider goes on under the hall, between its stilts, and down the open east face to the balloon (a10), as every miss outside does.
2. **The stilts** lengthen to the new face (`face_y`). None stand where a slider passes at the west end, or their feet are drawn behind (ghost) as now.
3. **No other V on the saddle:** the tower's base on its slope (x -411 .. -401) gets the same check. A body sliding off the tower's east side must carry on east, not rest against the base. Note 277's pocket sweep catches any like it.
4. **A probe:** limp bodies dropped onto the saddle at five points between the tower and the gym all end on a10's balloon side, none at rest on the summit.

**State:** DONE 12-07: the face's top corner is at 1008.5, 2.5 m under the gym's west end.

## 288. The trophy tower (11.8): the trophies don't fall: two of the three fall lines land on the case-top holds

![288](shots/288_tower_falls_caught.png)

> "the falling trophies are not falling, 2 of the fall chanels are being caught right here"

**What's going on:** in the block-out (`tools/peak/areas/a11.py` 11.8), the falls drop from three columns at x -407.5, -406.0 and -404.5 (`A.spawner("rock", ...)` on the written rhythm). The case-top holds between the alcoves are placed by interpolating a line from one alcove to the next: two holds per crossing, each 0.9 m wide. That puts them all over the shaft's middle, including right under the falls. The first crossing's top holds sit under the west and east fall lines (the circled ones), so those falls land on a hold and stop there, and nothing comes down below them. Only the middle line falls clear.

**Plan:**
1. **Three clear fall lanes:** the shaft (x -410 .. -402) gets three lanes about 0.8 m wide that nothing stands in, top to bottom: no hold, no roof, no case:
   - west at x about -407.8;
   - middle at -406.0;
   - east at -404.2.
2. **The holds between the lanes, not in them:** the case-top holds placed in the two gaps between lanes (about x -406.9 and -405.1, 0.6 m wide), at the heights each crossing needs. The alcoves stay against the walls, outside the lanes. Crossing still means stepping through a lane between waves (the point of the room).
3. **Falls that land on something still leave:** a fall that comes to rest anywhere but the floor's heap breaks up into a few pieces and is gone within about 1 s (no pile-ups on a hold).
4. **Lint and the probe:** the route's reaches re-measured with the new hold places; a probe runs a minute of the rhythm and checks every fall reaches the shaft's floor, and nothing stands in a lane.
5. **The art later:** cups, medals and belts instead of rocks (the spawner's own kinds, as the library's books were).

**State:** DONE 12-07: three clear lanes (x -407.8, -406.0, -404.2); the case-top holds only in the gaps between them (x -406.9, -405.1). The break-up of falls that come to rest isn't done.

## 289. The announcer's bell (11.9, about 1063 m): no cord, and a shorter clapper

![289](shots/289_bell_cord.png)

> "remove the rope on the bell and make the dongle on the bell a little shorter"

**What's going on:** in the block-out (`tools/peak/areas/a11.py` 11.9):
- **The bell** is the old summit bell (`cumbre_bell`) on a still mover, `campana`, drawn at 0.75 scale.
- **The cord:** a short rope, `bell_cord`, hangs from its mouth with the old toll handle. Its def names the bell (`"bell": "cumbre_bell"`), and that's what makes the engine swing the bell and hang a clapper in it (`stages/peak/peak_things.gd` about line 2461: the bell follows the rope's swing, the clapper strikes and it tolls).
- **The clapper** (`cumbre_bell_clapper`) is hung from the bell's pin and isn't scaled with the bell (made for the full-size bell), so at 0.75 it hangs well below the lip, nearly to the floor (the arrow).

**Plan:**
1. **No cord:** `bell_cord` out.
2. **The bell rings from being hit or held:** the bell's swing and toll move from "a rope that names it" to the bell itself. A hand that takes hold of the bell's rim, or a body that hits it, tips it and it tolls (louder the harder), rocking to rest on its spring, the clapper striking at each turn. The same code as now (`BELL_FOLLOW`, `BELL_K`, the clapper's own spring), driven by the bell's own tip, set by the hit. The old summit's rope bell keeps its rope way if it's ever used again.
3. **A shorter clapper:** the clapper scaled with its bell (0.75), and shortened so its ball hangs just inside the lip, about a hand's breadth higher than now.
4. **The probe:** a hand on the rim tolls it once; the clapper's lowest point stays above the bell's lip.

**State:** DONE 12-07: the cord is gone; the bell tolls and rocks when a limb takes hold of it (`toll`, `_tick_toll`); its clapper hangs in it at 0.75 of its length.

## 290. The great falls (the well's cap, about 495 m): the ride jumps for a moment on the way down

> "Falling down the main waterfal, there is some weird part that you teleport for a sec, i see why, it is to avoid the swinging things right?"

**What's going on:** yes, mostly. At the foot of the falls' shaft, where the column comes through the well's cap (y 494 .. 498) into 5.11's room, a pipe zone straightens every rider (`tools/peak/areas/st.py` line 210: `{"type": "pipe", "rect": [-299.8, 494.0, -297.8, 497.0], "to": [-298.8, 492.6], "vel": [0.0, -16.0]}`).
- **Why it's there** (the drop probes and the watch, 11-19): riders bounced off the slick throat's sides and left it sideways, landing on censer 2's chain or the banner beam over the well. The pipe puts every rider in the middle of the clear band, falling straight down at 16 m/s, past 5.11's two swinging censers. Those also let a fast rider pass straight through them (the `through` ride zone, st.py line 119).
- **Why it looks like a teleport:** since notes 159 and 202 (11-28), every pipe takes about a second with an animation (`stages/peak/peak_zones.gd` `PIPE_TIMES`: the waterworks' swirl round the eye, drawn down, a beat gone, then out). That was made for the waterworks' whirlpool. Here it means a fast rider stops dead in the throat, swirls, vanishes for a beat and pops out 4 m lower.

**Plan:**
1. **No pipe in the falls:** replace it with a funnel that never stops you, a ride zone key (`"funnel": {"x": -298.8, "v": -16.0}`) in the throat's last 3 m:
   - it eases a rider's sideways speed to nothing and their x to the column's middle over those 3 m;
   - it sets them falling at 16 m/s, all while they keep moving, seen the whole way.
2. **The censers' pass-through stays,** so a rider coming down the middle can't land on a bowl or a chain.
3. **The probe** (as 11-19's): twenty limp riders dropped down the shaft from different sides all leave the throat in the clear band, none rests on a censer, chain or beam, and none is ever taken by a pipe. The ride stays one unbroken fall (note 241's fall distance at the water is unchanged: it's a ride).

**State:** DONE 12-08 (engine 0bdf43ec; COURSE-a5 fc23870b): the censers swing 9.6 degrees, stopping 0.6 m short of the centre line (x -300.04): a clear band 1.2 m wide. The throat is centred over it, its pipe replaced by a ride zone with `"funnel": {"x": -300.038, "v": -16.0}`. At 5.11's meet the tassels are 1.9 m apart, so the crossing goes bowl to bowl (every reach under 1.9). Still to probe: no limp rider clips the banner beam's end (the column runs 0.86 m east of it at 380 m).

**Parker's call (12-07):** "make it so the censers don't swing fully into the middle and yea make the funnel just spit you straight down the center, so you would miss the censers no matter what. No teleport."

**So the plan, firmly:**
4. **A clear centre line through 5.11:** the two censers (`great_censer` in `tools/peak/areas/a5.py` line 571) hang from x -303.0 and -297.075, on 9.8 m chains, swinging 12.8 degrees. Their bowls and tassels sweep right across the middle of the well, where 5.11's crossing has the two tassels meet (the route's tassel-to-tassel reach at -300.39 .. -299.69). Each censer's swing is cut so its bowl, chain and tassel stop about 0.6 m short of the centre line on its side (an amplitude worked out from the bowl's real outline, `GREAT_BOWL`). That leaves a clear band about 1.2 m wide that nothing ever enters.
   - The crossing stays possible: the tassels come within about 1.2 to 1.4 m of each other at the meet, a reach under the 1.9 m limit. The lint re-measures it.
5. **The funnel spits you straight down that line:** the throat's funnel (point 1) sets x to the band's middle and falling straight down at 16 m/s, never stopping you, no pipe and no teleport. The band's middle is the line halfway between the censers' pins (about x -300.0). The throat's exit (now centred on -298.8, between its walls at -299.8 and -297.8) moves to sit over it, so the funnel only straightens you, it never carries you sideways.
6. **The censers' pass-through** (`through`) can stay as a backstop, but nothing should ever reach them now.
7. **The probe:** twenty riders from every side of the shaft pass the censers' level inside the clear band, with no contact at any phase of the swings. A slow body (5.11's own climber) still meets the censers as ever.

## 291. The never-built lists, every area (the change pass's step 0)

Each area's dress file lists, at its head, the things that would move and the effects the page planned. Not all were built. a6's list is in `CHANGE_PASS_1205.md` ("Never built: a6"); the rest are in **`NEVER_BUILT_1208.md`** (this folder), area by area, with what is built and what is partly built (file:line evidence).

| Area | Never built |
|---|---|
| a0 | 4 |
| a1 | 0 |
| a2 | 0 |
| a3 | 5 |
| a4 | 10 |
| a5 | 17 |
| a6 | about 25 (the plan's list) |
| a7 | 18 |
| a8 | 19 |
| a9 | 15 |
| a10 | 21 |

Some were wishes for later and some no longer suit the area (items tied to removed parts are listed as dropped, not counted). A few worth knowing:
- **a8:** the pennants and socks don't stream because a8 has no wind zone.
- **a7:** the haul cable doesn't run; the warning sign doesn't swing.
- **a0:** no mist, drips or cold light at the gap.

**Plan:** Parker picks which to build, area by area or "all". Picked items join the change pass's engine and course waves. The checker's line numbers for a8 to a10's engine side may be off by about 20 lines (the engine was being edited while it read).

**State:** waiting for Parker's pick. **Parker's call (12-09):** build all of them, area by area (109 items).
