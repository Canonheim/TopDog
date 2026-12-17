# The change pass for playtest four (notes 222 to 290, and the things never built)

Parker, 12-05: "ok create the plan to implement all notes and things that haven't been built yet, I will tell you when
to start". The notes are in `NOTES_1205.md` (this folder): each has his words, his picture (`shots/`, named by note
number), the cause read from the code, and a plan. This page is how the pass runs. **It starts only on Parker's word.**

**State (12-05):**
- **49 notes:**
  - **1 done:** 236, one limb on a rope at a time (Top Dog, fde4bc39). It's pushed in 0.3.167 (02b85c6d) but Parker hasn't played it yet.
  - **48 to do.**
- **The never-built list:**
  - a6's is below ("Never built");
  - a0 to a5 and a7 to a11 are not checked yet: that's step 0.
- **Main:** local main = origin/main = 02b85c6d (Shared 0.3.167). Since then Top Dog pushed 0.3.168 (7d73e4bf, 12-05), so the pass's build is 0.3.169, bumped only when preparing a push on Parker's word.
- **Weekly usage was 90% when this was written** (it resets 12-09). The pass is big: it runs at a pace that fits what's left, or after the reset, on Parker's call.

## THE RUN, STARTED 12-08 (Parker: "ok get to work, it is ok if we hit the limit cap, as we can resume in a few hours. Get your plan in place to fix everything on the docket, then get started on it")

**Where it stands (12-08):**
- **Done:** 236 (Top Dog); the summit block-out (5d6e59a9) and its notes 271-289 (728a376d). Parts of 277 and 286 are still open: see their states.
- **Open:** 222-235, 237-270, 277's and 286's rest, 288's break-up, 290, the never-built check (step 0), the a7 remake (4b), 245's look-around pass.

**How it runs now** (each thread owns its files; the Director, this session, owns the engine and the notes page):

| Wave | Thread | Owns | Notes |
|---|---|---|---|
| 1 | **CHECK** (read-only agent) | nothing; writes `scratchpad/never_built.md` | step 0: every area's never-built list. The Director writes it up as notes for Parker to pick from. |
| 1 | **COURSE-a1a3** (agent) | `a1.py`, `a1_dress.py`, `a3.py`, `a3_dress.py` | 222, 223, 224 (225's garden waits for its models) |
| 1 | **COURSE-a4** (agent) | `a4.py`, `a4_dress.py` | 226, 229, 230, 232, 233, 235, 239, 238's eyes and background (227, 231, 237 wait for the engine) |
| 1 | **COURSE-a5** (agent) | `a5.py`, `a5_dress.py`, `st.py` | 240, 244, 249, 250, 251, 253, 254, 258, 259, 260, 290's censers (242, 243, 246, 248, 255, 256, 257 wait for the engine) |
| 1 | **COURSE-a6** (agent) | `a6.py`, `a6_dress.py` | 265 (264, 266, 268, 262 wait for the engine; 261, 263, 266, 267 for models) |
| 1 | **ENGINE** (the Director) | `peak_things.gd`, `peak_zones.gd`, `peak_audio.gd`, `peak.gd`, `peaklib.py`, `climber/climber.gd` with Top Dog | 290's funnel, 227, 237, 242, 243, 246, 247, 248, 255, 256, 257, 262, 264, 266, 268, 277's safety net and pocket sweep, 286's audit, 288's break-up, 234's vine look, 228 |
| 2 | the course threads again | as above | the engine-waiting notes, once their engine part lands |
| 2 | **MAKERS** (one per model) | `Top Dog Kit` stems | the models list (step 3) |
| 3 | **ART** | as step 4 and 4b | the a7 remake, 245's look-around pass, 238, 252, 257, 225 |
| last | the checks and the build | | step 5, on Parker's word |

The usage cap may stop the run mid-wave: each thread commits as it goes, and this table is where to resume.

**Progress (12-08):**
- CHECK done: note 291 (`NEVER_BUILT_1208.md`), waiting for Parker's pick.
- ENGINE done (0bdf43ec, 24f8fc84, 6a6ef59a, 66e00302, ebea43b7): 290's funnel, 255, 247, 237, 227's wind hook, 228, 242's `clack_home`, 243, 248's `idle`, 246's `wake` and `teeth_all`, 257's `hide_in`, 262's `jet` zones, 268's `flap` motion, 277's stuck net, 288's `rest_break`, 234, 231's fart targets, `dance` and "Start the Party". Since then: 286's audit (done: the gondola pays its own pulls), 277's last wheels and the pocket sweep (done), 224's horn neck (landed), 264 (the course did it). Still to do: 256's probe (COURSE-a5), 263's bellows in parts (a maker is building it; the engine wires it from the maker's rig table).
- PAUSED 12-08 evening for Parker's computer, RESUMED the same evening: a5 wave 2, the dynamite pile, the roof_ojos and the horn neck picked up where they stopped.
- COURSE-a1a3, -a4, -a5, -a6: running (wave 1).
- MAKERS running: `jardin_party_bug` (231), `templo_lever_base`/`_arm` (246), `forja_dynamite_pile` (266), `forja_gust_vent` (267). Next makers: the spinners split (261), the crystal mushrooms (225), the bellows in parts (263), the serpent's tail (251, design first).
- Wave 2 for the course threads (after wave 1): wire 227 (the button: a timed once-mover; the wind's `"while": {"mover": id, "home": False}`), 231 (the bug: deco `fart`, follow how `dance`), 237 (`"tire"` on the caps' bounce zones with their `squash_tag`), 242 (`clack_home` in `losa()`), 246 (`wake`, `teeth_all`, the lever), 248 (`motion["idle"] = 8.0` on the roller), 257 (`hide_in`), 262 and a6's nozzles (`jet` zones), 266 (one hold for the heap), 267 (the vent), 268 (the flap as a `flap` mover).


## THE ORDER AFTER PARKER'S CALLS (12-09)

Parker (12-09): build all 109 never-built items (291), and do the look-around art pass (245) on every area, a0 first. Then:
"make sure to come up with a plan of action that will be the most efficient so we do not re do work". So:

1. **Finish what is in flight:** 266's heap wiring (the Director), COURSE-a5's wave 2 (258 without the knob), the
   `jardin_roof_ojos` maker (235, then a4's wiring), the `bellows_great` in-parts maker (263, then the engine wiring).
2. **Sort before building (no Godot):**
   - every never-built row gets a label: *course* (the engine can already do it), *engine* (needs a new feature: what and
     where), or *model* (needs a kit piece: stem, size, origin);
   - the look-around sweep (`tools/peak/look_sweep.py`, 245's step 5): for each challenge's camera, what lies outside its
     fixed frame but inside the zoom-out and stick reach: card edges, unskinned solids, stand-ins, empty backdrop, gaps
     between areas. It ranks the course-side fixes per area.
3. **One engine pass** for every *engine* row (the Director), and **one round of makers** for every *model* row and model holder
   the sweep finds, so no area thread waits or gets rewired halfway.
4. **One AREA PASS per area** (a course thread owns the area's files): its never-built rows, the sweep's course-side fixes,
   and the wiring of its new models, all at once. Then one set of frames (the fixed camera, the zoom-out, four looks at the
   stick's reach) and one scene review per area, to 9. Never two threads on one area; at most three area threads at a time
   (one Godot at a time is the bottleneck).
   - Order: a0, a1, a2, a3, a4, a6, a8, a9, a10 (245's order; a1, a2 and a6 have no never-built rows, only the look-around).
   - **a5** goes after its wave 2, in the same thread.
   - **a7** goes into the a7 remake (4b): its never-built rows and its look-around are part of the remake's brief, never built
     twice.
   - **a11 (the summit)** waits for Parker's test of the block-out, then its art pass, then its look-around.
5. **Last:** the checks, and the build on Parker's word.

**Progress (night of 12-09):**
- **a0 DONE** (57e606ab): 10 sets at 9; t_end at 8.5, held only by a1's coal heaps and bent rail end (handed to the a1+a2
  thread). The water-over-the-sill row is SKIPPED (the sill is gone). 17 stems landed (5 new, 12 remade). Record:
  `docs/peak/quality/estacion/RESUME.md`.
- **a3 DONE** (48c1c5f7): all 11 sets and the west horn at 9; all five never-built rows built. Record:
  `docs/peak/quality/gruta/RESUME.md`.
- **PARKER'S ANSWERS, 12-16 (midday):** push and build: "not yet". E17, frost puff on cold holds: NO. The plaza's look-down camera: leave it. a8's hazy
  far line: YES, it suits. The new sounds: he'll listen later today.
- **THE FROGS' OASIS AND THE CHUTES ARE IN THE GAME, 12-16** (`CHUTES_1216.md`; pictures `docs/peak/quality/st/IN_GAME_1216.jpg`). Not pushed, not built.
  - **The wiring:** f09e5944 (the oasis, the falls, the slide, the well, La Garganta, the outer slope; the far-left cliff is an invisible wall),
    Dan's 0.3.172 merged b0ac9f62, the fixes after the tests f30c027a. The painted falls stay still (Parker: "they're fine for now").
  - **The tests:** lint, the Peak, grip, wrestling and net batteries fails=0; a limp body rides every chute clear to the bottom; rain
    `--everywhere` no new stuck spot; no blinks. Out of the frogs' pool by hand: swum to the bank and out in 3 s, west and east (`peak_watch climbout:`).
  - **THE FRAME TIMES (the game had grown slower):** the processor, not the graphics card (1.2 ms). Dan's update added nothing; the chutes' art
    about 1 ms (212 lamps); the PC was busier than the night before. What was dear: every area's flags, gears and tails were moved each
    frame though asleep and not drawn (and each move costs the drawing again), all 511 lamps walked each frame, every rope and hold searched each
    tick, still movers put in place again. Fixed in `peak.gd` and `peak_things.gd`: 4.10 from 9.5 to 6.3 ms, the typical spot from 8.7 to 6.2.
    **The rule:** anything done each frame first asks whether its area is awake (`peak._area_active`).
    To measure: `peak_watch --watch=cost:CH` (what each part costs), `parts:CH` (which part makes the drawing dear), `scripts:CH` (microseconds a function).
- **THE OVERNIGHT RUN IS DONE, 12-16 (every area 8.5 or more, notes 292-302 in, one wiring, one round of tests).** Not pushed, not built.
  - **The wiring:** 461652a8, all thirteen layouts (each the same file as the reviewed draft) and 288 models. **The fixes:** 790e1b68.
  - **The tests:** lint 429/0; `--peak --peakrules --peakrope --peakride` fails=0 (twice: after the wiring and after the fixes); sweeps `near` no
    blinks; inside_out clean; cover_check nothing over a route. Probes PASS: gears, roller, serpent (no knock-out at any spot; its run hits the
    900 s cap), hoist, boulders, summit, a4 eyes (7 of 7), lock, drip, torn (0 of 100). `peak_falls --everywhere` (new: a ball on
    all 1,558 slick tops) against the old course: no new softlock. Real climbers rode the frogs' slide and the whole falls (994 m) and slid off the
    summit's saddle (note 287).
  - **Out of date, not faults:** `peak_a5_pegs_probe` (its pegs are gone, note 258), `cross` (Parker: fine as it is), `peak_engine_probe` e6, e12, e15
    (the areas use pulses and rope wind now, only the pore turns), `things` crunch gears (asleep until the lever) and wrap, `calls` rakes (counts 9,
    the balloon made it 10), `pipes` (the summit's have no jaw), `a4_ojos` 6 of 8 (its two 0.15 m misses, as before), `a5_falls` (a foot brushes a censer
    now and then; the shaft is unchanged).
  - **The game's frames:** `peak_watch --watch=tour` (new) shot all 119 challenges close and zoomed: 3.5 to 7.6 ms a frame everywhere, the summit included.
    297's line holds still over a moving camera at x -306 and -309. Found and fixed there: a trickle at one speed drew black (0/0), the veil under the floor's lip.
  - **Not tried by a climber:** 6.9's chockstone (1.2 s to the sill), the podium's new steps, the ring's upright ropes: for Parker's hands.
  - **A touch left:** 9.10's falling snow slab (`glaciar_snow_slab`) is still the plain box it always was.
- **Was: running again, the night of 12-16 (Parker: "lets get started on the overnight run ... do everything on our to do list").**
  Dan's 0.3.171 merged first (ed4705d6). Nine threads: a1+a2, a4, a5 (with notes 293-297), a6 (298, 300, 301), a7, a8, a9, the
  ENGINE (299, 302, the NEAR sweep, the spinner audit: DONE, untested) and ST (`st.py`); a10 and the summit started after it. Each writes
  a draft layout and its RESUME; the Director wires everything once and tests once at the end. No push, no build without Parker.
- **Was PAUSED 12-09 (Parker: usage at 90%, save the rest for the week).** Every thread stopped clean, committed, and wrote
  where it stopped in its biome's RESUME. Nothing is running. Where each stands:
  - **a1 + a2** (`mine/RESUME.md`, `aguas/RESUME.md`): no never-built rows. Only r1 has been reviewed (a1 5-8, a2 6.5-8.5).
    Many fixes and remade models since. Next: `--import`, re-shoot a1 r4, a2 r3 and a0's t_end, then review.
    `mine_el_diente` stopped at 8 (not landed). a2 makers are owed (list in its RESUME). Call: the a0/a1 join at x -205.
  - **a4** (`jardin/RESUME.md`): all 10 never-built rows BUILT; note 235's ceiling wired. Only r1 reviewed (4-7). Next: wire
    `jardin_well_wall_east`, re-shoot, review. Two makers ran out of rounds (`jardin_under_floor_west` 8,
    `jardin_pocket_back_wall` 8.5). Seven makers not yet briefed. Two st seams left (the black strip by the waterfall, the
    banded `_dark_rock` seed 24).
  - **a5** (`templo/RESUME.md`): 15 never-built rows BUILT, 2 SKIPPED (gone); 27 stems landed. r3 6-7.5; r4 shot, not
    reviewed. About 12 makers owed. Engine: each gear tooth reads its own cog model. 258 settled (above).
  - **a6** (`chimenea/RESUME.md`): 12 of 16 sets at 9; 6.8 and 6.8z at 8.5, 6.9 and 6.9z at 8. Their fixes have landed but
    haven't been re-shot. Still held by a7's `riscos_face_low` wedge and one `forja_body_rock` tip. PARTS lines owed (5 stems).
  - **a7 remake** (`riscos/REMAKE_1209.md`, "STOPPED HERE"): steps 1-4 done, all checks pass, 87 frames shot and not
    reviewed. Next: the `riscos_face_low` wedge in a6's split, then the scene review. `st 75` (a flat slab east of El
    Cuerno) needs st's owner.
  - **a8** (`teleferico/RESUME.md`): 17 of 19 never-built rows BUILT, 2 FLAGGED (the car shadow; the pennants need a
    per-pennant model). 7 sets at 9; 4 at 8.5, held only by a7's pieces; 8.11 at 6.5. Next: wire the six high-deck skins,
    make `tele_dock_ice`, run the battery. PARTS lines owed: 17, in a table in the RESUME.
  - **Not started:** a9, a10, the summit (a11) art pass, and the 0.3.169 build and push (Parker said "Build and push" at a
    clean point, cleared with Top Dog first).
  - **12-16, the new way of working (AREA_PASS_1209.md, "THE LOOK FIRST"):** models in Sculta, reviews from the Top Dog Viewer,
    every area to 8.5 or more in draft, then ONE wiring and ONE round of tests.
  - **To resume:** re-brief each area from its RESUME with AREA_PASS_1209.md. Then a9 and
    a10: a10's wind socks take the follower's `pivot` (2db7584a), and a9 re-syncs `glaciar_serac_bare` with its wiring
    (`tools/sync_kit.py glaciar_serac_bare`; the working-tree copy was reverted 12-11 for the push). Then the summit, then the build.
  - **For Parker, from a8:** the new `tin_boom` sounds haven't been listened to (hums, creaks and clacks were set by numbers).
    Does the far line's lowered, hazed look, with its east tower fallen, suit his "push it back"?
- **TO DO: Parker's notes 292-302 (12-11/14, build 0.3.170, `NOTES_1211.md`): ALL DONE 12-16.** Parker: "add it to the to do list, we will
  do it when we have the tokens". Folded into each area's pass, so each area is opened once:
  - **First (Parker: "we gotta fix that soon"):** 297, the altar room's flickering line (5.11; note 259 back). Plus the
    sweeps' new NEAR check (faces under 3 cm apart), run on every area.
  - **Engine (the Director):** 299, a hold that respawns waits until no climber is on its spot (dynamite, crumble, brittle,
    wind rungs); a new `--peakrules` case.
  - **a5 (one change on the serpent):** 293 the tail's lump; 294 the rattles out (settles call 256); 295 the brick out, slick
    bellies on vertebrae 5-9, the neck back in line (Parker accepts the gap); 296 the rock covering the frog's room.
  - **a6:** 298 the cam wheels' bolted sticks, plus 261's audit of every spinner on the mountain; 300 the flap, bigger with
    its hinge in place (crush rule kept by a stop); 301 6.9's step 3 out, a slope under the rotten steps, and an art pass on
    the brown slab outside the door (owner by frame).
  - **a4:** 292, the mushroom button's own model with a red cap.
  - **Flags (engine + a10), note 302 (12-14):** every pole flies one moving flag, wind box or not (no frozen modelled streamer
    anywhere), and a10's eight socks get the wind follower with `pivot`.
- Threads share one git index: commit with `git commit -m "..." -- <paths>` only.
- Both threads found that a glb synced into `kit/models` shows in the game only after `--headless --import`, and that
  `sync_kit.py` ignored its stem arguments and copied the whole kit (fixed in 4cd95dfb: it now copies only the stems named; never run it bare).

## CALLS FOR PARKER, gathered through the night of 12-09 (ask him one by one)

- **256, the rattles' crush: SETTLED (note 294, 12-16: the rattles are gone).** It was: riders who slip back off the phantom stair slide onto vertebra 8 under rattle 3 and are crushed,
  which reads as "random". Keep the crush? (Either way, E18 makes the rattle shake and sound as its vertebra rises.)
- **258: SETTLED (Parker 12-09):** "You can easily make the jump if you are a human, it doesn't need changing", then "Remove the knob". The last knob and its carving are gone. The route is the beam, then the arm's head, then a jump (F2) to the sill. The bot's let-go flings never reach it (COURSE-a5's probes), so it is a human jump.
- **The burros (7.7):** SKIPPED, Parker 12-09: "dont add donkey animations yet since it will get a new model eventually".
- **E17, the cold hold's tell: SETTLED, NO (Parker 12-16).** It was: frost puffing from a cold nub as it lets go (a9.9). It changes every cold timed hold on the
  cableway and the glacier.
- **`palette/house_atlas.png.import`:** the working copy has a new UID (`gwdf3oxagk4i`, the tracked one is `1ltgo5qqksei`) and
  different import settings. It is one of his four files and is never committed, but CLAUDE.md asks that a build keeps the
  tracked UID and settings. Restore it for the build?

- **The plaza's look-down: SETTLED, leave it (Parker 12-16).** It was: zoomed out with the stick down, the camera goes about 5.6 m under the
  plaza. The new earth (`stn_ground_section`) fills the view but hides the climber, so only his grip markers show. Clamp the
  look-down at the ground in that zone (a camera change in `game/main.gd`), or leave it?

## The rules for the run

The threads follow `CHANGE_PASS_1128_THREADS.md` (this folder) word for word, with these changes:
- the notes page is `NOTES_1205.md` (`## NNN.` headings), not `PLAYTEST_NOTES.html`;
- this page replaces `CHANGE_PASS_1128.md`;
- `climber/climber.gd` has Top Dog's 12-05 rope change (`_tick_rope_grabs`, fde4bc39): read it before touching ropes or grabs.

In short:
- **Pushes and builds:** only on Parker's word, coordinated with Top Dog (local_1aca735b).
- **Commits:** by path only, never `git add -A`.
- **Parker's four files:** never commit `game/main.gd`'s fullscreen hunk, `docs/peak/preview/a5.png`, `kit/models/reward_card.glb` or `palette/house_atlas.png.import`.
- **No `.import` files.**
- **One Godot at a time,** through the scratchpad `gdl.sh` lock, always with a timeout. Never touch a Godot that Top Dog or Parker started. If the scratchpad was cleared by a reboot, rebuild `gdl.sh` from the threads page before any run.
- **One writer per file** (the table below).
- **The course is generated:** edit `tools/peak/areas/aN.py` and `aN_dress.py`, then run them. Never hand-edit `stages/peak/course/*.json`.
- **Models:** one model per maker session in `Top Dog Kit`, a reviewer gate at 8.5 per model and 9 per scene, each landed with `land.sh` (a z-fight check of 0).
- **The house look:**
  - nothing floats;
  - no stripes, no strata;
  - matte, no glow;
  - held things are pale, dry and carved; things you can't hold are dark, polished and damp.

## Order

### 0. First: the never-built check, and the sweeps (tools only, no Godot)

1. **The never-built check, a0 to a11.** Each area's `aN_dress.py` header has the page's plan: the "things that would move" list and the "Effects" list (a6's is lines 229-252).
   - Check every item against the course (`A.follow`, `A.effect`, `strike=`, movers, lights) and the engine (`stages/peak/*.gd`). Mark it built, partly built or never built, with `file:line`.
   - Skip anything Parker's notes since removed.
   - Read-only agents, one per three areas, can do this in parallel.
   - The result goes on the notes page as new notes after the last one (one per area), with a plan for each item.
   - **Then Parker picks** which of them to build. Some were wishes for later, and some may no longer suit the area.
2. **The floating sweep** (`tools/peak/sweeps.py` `sweep_float`) and **the z-fight sweep** over every area. The lists go into `docs/peak/quality/SWEEPS.md`. They're the base line the art passes are checked against (notes 245, 259).

### 0b. The summit block-out, early, for Parker to test (COURSE-a11)

Parker, 12-07: "Have we added the basic testing geometry of the rework to the summit? I need to test it out before we do
the art pass." It hasn't been built. The summit redesign was agreed on 11-28 and waited for his word. The drawing is
`docs/peak/playtest/design/summit_gym/SUMMIT_SLIM.png`, made by `tools/peak/make_summit_gym_layout.py slim` and
`tools/peak/summit_slim.py`.

**The block-out, in `a11.py`:** plain playable shapes in the house's block-out tones, no new models. Laid out to the drawing:
1. the gondola station in place of the tea house (passengers' hall, dead gondolas, the dead cable down to a8);
2. the machine room over the void:
   - a breaker on the platform opens a steel door, and the light holds for a tuned time;
   - the route: bull wheel, gear train (over, under, over), two counterweights, gallery, service trolley, maintenance hallway;
   - falling in, or being inside when the light dies, spits you out of the door;
3. the broken lift (background) and its middle landing at the passengers' door (east face, 980 m);
4. the fallen sign's letters as the flings, then the 14 m fling;
5. the three turnstiles in the wrecked entrance ramp and the ticket booth;
6. El Gimnasio de los Campeones on stilts over the east face:
   - weights and heavy bags;
   - the practice ring as a launch pad on floor 3's west;
   - fixed iron rings, a hanging ladder;
   - the broken bay through every floor onto the open face;
7. the stadium on top: ring, stands, tunnel, west gate;
8. the broken rope bridge's 20 m fling;
9. the trophy tower: falling cups and medals down the shaft, seven safe alcoves;
10. the announcer's perch and bell;
11. the winners' stand (podium, belt on first);
12. then the cable to the frogs' oasis and their slide, all 34 m east (the peak 132 m wide at its foot).

**Checks:** lint (fling tiers by speed), `--peakrules`, the challenge probes, a route probe from the gate to the belt,
and frames of each beat. Then a build for Parker to play.

**Order:** this runs first, alongside step 0, so the summit is in Parker's hands while the rest of the pass goes on. **The
summit's art pass waits for his test notes.** Those notes come back through notes mode and join this pass.

### 1. The code threads (engine, files by owner)

| Thread | Files | Notes |
|---|---|---|
| CODE-THINGS | `stages/peak/peak_things.gd`, `stages/peak/peak_audio.gd`, `tools/peak/peaklib.py` | 227 (the mushroom button: a pressable hold that switches a wind zone, its spores and its animations on for 10 s); 231 (the bug's fart reaction: angry idle, a happy dance, the achievement hook); 234 (the better vine look as the default for vines); 242 (the slab's slam at its home end: `clack_home` dust and sound); 243 (crushed by a slab: a KO, through the crunch rule); 246 (gears asleep until a lever: teeth hidden and the spin stopped, then woken; the time trial's clock); 247 (chain sounds: `chain_rattle_01..03` for chains instead of `rope_creak`); 248 (the rolling gear comes home after 8 s untouched); 255 (the drummer's strike frames, peak_things about line 997: an ease in and out, not a snap from 1 to 0); 257 (phantom blocks hidden when they're in the wall); 263 (the great bellows in parts: the board's angle drives each fold, not two blend shapes in `_frame_pump`); 264 (a mover body whose height follows its offset, for the stepping bellows); 266 (one hold for the dynamite heap: one fuse, one blast, the heap hidden and back); 268 (a hinged mover on a gust's clock: rattle in the warning, open in the gust, shut after); 262 (an effect timed to a follower's drive: a burst on the stroke) |
| CODE-ZONES | `stages/peak/peak_zones.gd`, `climber/climber.gd` (with Top Dog), `core/reset_hold.gd`, `game/main.gd` (own hunks only) | 228 (no reset in solo); 237 (the bouncy caps tire: three bounces in a row, then green, not bouncy and holdable; orange again after 5 s untouched); 241 (a fall into the great falls' water gives its distance: `_tick_fall` with `_riding`; water doesn't end the count); 270 (the wind streamers read the pole's scale, one streamer per pole, socks get none); 256 (the serpent room's random KOs: read `last_crunch` in a probe, then fix the cause: rattles, the vertebrae's 0.1 m gaps, phantom blocks) |

**Checks:**
- After each file: the lint, and the battery parts it touches (`--peak --peakrules --peakride --peakrope`).
- New probes:
  - the button's 10 s;
  - the caps tiring and coming back;
  - the falls' fall distance;
  - the slab KO;
  - the serpent room's KOs (none in a hundred runs);
  - the lever and the time trial;
  - the gear coming home;
  - the stepping bellows' body at shut, half and full;
  - the dynamite heap's two launches;
  - the flap never pinning a climber.

### 2. The course threads (one session per area; different areas can run at the same time)

| Thread | Files | Notes |
|---|---|---|
| COURSE-a1 | `a1.py`, `a1_dress.py` | 222 (the sitting skeleton into the background, re-posed) |
| COURSE-a3 | `a3.py`, `a3_dress.py` | 223 (the column's crystal rods out, the HANDOFF nubs out), 224 (the west horn as a piston into its block), 225 (a crystal garden with crystal mushrooms by R9's sill) |
| COURSE-a4 | `a4.py`, `a4_dress.py` | 226 (the caps' collision to their shape), 227 (the button's placing, the wind 10 s), 229 (stalks into the ground, boulders tilted), 230 (both sides of the root knot held), 231 (the bug on the terrace, "Start the party"), 232 (the pit root solid), 233 (the 4.8 roots solid not grabbable, the outer two vines only), 235 (4.9's walls natural; the vines stay), 237 (which caps tire), 238 (eyes to hit under 4.9's dome, its background's art pass), 239 (`jardin_far_ledge` out, a4_dress line 661) |
| COURSE-a5 | `a5.py`, `a5_dress.py` | 240 (`banner_chain_1` out, line 86), 242 and 243 (the slabs' placing), 244 (5.3's stray rings off the pug faces), 246 (the lever; `templo_grease_trough`, `templo_offering_niche` out), 248, 249 (`templo_axle_cheeks` out), 250 (the tail chain out), 251 (the tail ledge out; the serpent's tail solid), 252 (the frog's nook art pass), 253 (the snake faces out ×3; the fang drips out, line 633), 254 (the head and its ledge lower; the 1.05 m gap closed), 256 (whatever the probe finds in the course), 257 (the phantom blocks' art pass), 258 (5.10's knobs and cracked pegs out; a 7th breakable slab, -314.4 to -312.5), 259 (the z-fight at about x -309), 260 (the great chain bosses solid and grabbable, a5_dress lines 705-706) |
| COURSE-a6 | `a6.py`, `a6_dress.py` | 261 (the wheels' bolted arms still), 262 (the nozzle's jet), 263 (the bellows wired), 264 (the stepping bellows' bodies), 265 (the great anvils' bed and feet solid), 266 (the dynamite heap), 267 (the vent in the east wall), 268 (the flap in the play plane), and a6's never-built list (below) |
| COURSE-a11 | `a11.py`, `a11_dress.py` | the summit block-out (step 0b), then its art pass after Parker's test |
| COURSE-a7 | `a7.py`, `a7_dress.py` | 269 and 270: **the a7 remake** (step 4b below): new geometry and a new look, keeping only the area's general ideas; the same silhouette check on a8's rock and a9 to a11 |
| COURSE-all | `aN.py` with vines | 234 (every old straight vine to the new look), after CODE-THINGS lands it |

Each area: run it, lint, the sweeps, the area's battery parts, then frames for the reviewer at the cameras the notes name.

### 3. The models (one maker per model, the reviewer at 8.5)

| Model | Note |
|---|---|
| a skeleton pose (or the existing one re-posed) for a1's background | 222 |
| crystal mushrooms, small and big, for the garden | 225 |
| the angry bug with its dance | 231 |
| the 5.4 ancient lever | 246 |
| the serpent's solid tail | 251 |
| `forja_dynamite_pile` | 266 |
| `forja_gust_vent` (louvres that swing) | 267 |
| `bellows_great` in parts (boards, folds, head) | 263 |
| a7's whole set, new: the rock bodies, ledges, caves, plants, nests and props of the remake (step 4b), one maker per model | 269 |
| the spinners split into turning and still parts: `forja_cam_wheel`, `forja_steam_wheel`, `forja_lift_wheel`, `forja_rake_wheel`, then every spinner the audit finds | 261 |

Models land before their area thread wires them; until then, the thread leaves a clear placeholder slot.

### 4. The art passes (the reviewer at 9)

- **245, the big one:** every area judged again with the zoomed-out camera and the stick look-around, not only the fixed cameras. Area by area, after its course thread; the frames come from the look-around's limits, left, right, up, down and zoomed out.
- **The rest:** 238 (4.9's background), 252 (the frog's nook), 257 (the phantom blocks), 225 (the crystal garden).

### 4b. The a7 remake: Los Riscos del Viento made beautiful (notes 269, 270)

Parker, 12-06: "remember that art can change geometry, that is totally fine and expected and should happen. General
game shape will stay the same anyway. Also the art can completely rework this area's look, only the general ideas need
to stay. We have gotten way better at art since the time we did the test in this area, so disregard it and do what we
can to make this place beautiful."

**The brief:**
- **Disregard the old pass:** the 12-03 to 12-05 pass (W1 to W7, the RISCOS rules' fits and scores) and the 11-13 block-out it sat on are not the base. Start from a design sheet, the way the later areas were made (`islands-from-scratch-rule`: design sheet first).
- **What stays:**
  - the general game shape: the climb's beats in order and roughly where they are;
  - the general ideas:
    - wind-scoured chalk and flint sea-cliff towers over the void;
    - El Balcon's catch from the chimney;
    - the east face;
    - La Torre with its alcoves, window, stair tunnel and chimney;
    - La Cornisa's gust with its flags and socks;
    - the arch and the gully;
    - the needles and the horn;
    - the vultures, nests and dead wood;
    - the cableway's station and bull wheel at the top, handing over to a8.
- **What changes, freely:**
  - every outline and every solid (`A.solid`, `A.wall`, `A.ledge`, the tower's `sbox` holes);
  - every model;
  - the palette within the house look;
  - the dressing.
  - Geometry follows the art. The reach and move distances are kept close enough that the route still plays as the same climb.
- **The bar:** as good as the best of a4 and a5, and better where we can now.
  - Natural rock: no straight rock edge longer than about 1.5 m, no right angles, no box holes. Silhouettes of leaning, tapering, fractured towers, buttresses, cracks, overhangs, ragged caves and broken lips.
  - Built things (station, scaffold, deck, fence) can stay straight.
  - Judged from the fixed cameras **and** the zoomed-out view and the look-around (note 245).

**The steps:**
1. **The design sheet** (the Director): every a7 camera and the three wides drawn new, with the route's holds marked. The reviewer checks it against a4 and a5 before any building.
2. **The geometry** (COURSE-a7): a7.py's outlines redrawn to the sheet, the route's moves re-checked (lint, `--peakrules`, the challenge probes, the reach tiers). Note 270's streamers come with CODE-ZONES' fix.
3. **The models** (makers, one per model, the reviewer at 8.5): the whole set over the new outlines. The old `riscos_*` stems are replaced, not patched; any worth keeping (the dead tree, the bull wheel) stay only if the reviewer passes them against the new sheet.
4. **The dressing** (a7_dress.py): placed new to the sheet; nothing floats; the flags fixed (note 270).
5. **The scenes to 9:** frames rounds at every camera, the wides and the look-around, until every scene is at 9 or better.

**The areas after it:** a8's rock and a9 to a11 get the same silhouette check during step 0. What it finds becomes notes, for Parker to pick the same way.

### 5. Last: checks, then the build on Parker's word

- The full lint.
- Every battery part.
- All the probes above.
- The two sweeps at 0 new.
- A frames sheet of every note's spot for Parker.
- Then 0.3.169, on his word, pushed with Top Dog.

## Never built: a6 (from `a6_dress.py` lines 229-252, checked 12-05)

**Moving parts:** all built except the flap (note 268). The great bellows moves but wrongly (note 263).

| Spot | Never built |
|---|---|
| 6.0 | the furnace mouths' red swelling and sinking like breathing (they only flicker); a thread of smoke from the hearth's pipe; the frog tapping its anvil, a spark each tap (`forja_frog_smith` is still); its croak |
| 6.1 | wisps from the mask's nostrils before each blast; the door's flame leaning into the hall |
| 6.2 | the furnace mouth and the red crack brightening together; heat shimmer; sparks out of the crown; wisps at the cool bosses |
| 6.3 | the falling slag: bright drops behind the funnel (x -264.0 .. -263.2, y 501 .. 522.2, z -3.2), a bigger gob before the second vent blows, the hopper's rim glowing where a drop lands |
| 6.4 | sparks along the bellows' wind; the nozzle's pug puffing its cheeks; soot off the frame; the steam wheel's nozzle (262) |
| 6.5 | the slag pouring from the spout in a slow bright rope, sparks where it splashes; the rake wheel's nozzle |
| 6.6 | a puff at each lifting wheel's nozzle before its hammer rises; each chain swinging when its hammer lands |
| 6.7 | the flap (268); steam and soot up the shaft and out of the window in the gust; dust in the pale column |
| 6.8 | steam seeping from grates 2 and 3; each blast lit paler than the one below |
| 6.9 | grit from under the chockstone; the climber's long shadow; the forge's rumble fading into wind |

**Built:**
- embers (two, the thick ones over the pan);
- steam at 6.1 and 6.3;
- drips;
- the daylight dust at the top;
- the bellows' gust lines;
- the hammers' sparks;
- the dynamite's fuse spark;
- the lights, the fire ones flickering.

**How (when Parker picks them):**
- The glows are colour through the house shader, never emissive.
- Each puff is timed to its drive's clock (`DRIVE` per 4.0, ph 3.62; the hammers' 7.15 s cycle).
- The slag drops are a new falling effect kind in peak_zones (bright, matte, a short streak).
- The frog gets a tap loop with a spark on the strike frame.

## Parker's calls still open

- **265:** the anvils' waist and bed holdable? The default is solid and holdable, like the face.
- **251:** the serpent's solid tail: the shape, once the tail ledge is gone (a design picture first).
- **245:** whether the look-around art pass covers every area now, or only the areas he's played (a0 to a6).
- **The never-built lists:** which items to build (after step 0).
- **The summit:** his test of the block-out (step 0b) before its art pass; how long the machine room's light holds is tuned in his play.
