# The change pass for playtest three (notes 149 to 221)

Parker, 11-28: "all notes first then a big change pass". The notes are in `PLAYTEST_NOTES.html` (this folder), each with his words, the cause read from the code, and a plan. This page is how the pass runs. It starts on Parker's word ("the computer is yours"), on **main** in `C:\Users\Parke\OneDrive\Desktop\Clod Things\TopYourPals`.

**State:**
- 73 notes:
  - **3 done:** 149, 151 and 165, the ropes, by the Top Dog session in 82678bd6. They're in build 0.3.157; Parker hasn't played them yet.
  - **2 superseded:** 182 by 184, and 196 by 198.
  - **68 to do.**
- **Main:** Top Dog merged its grapple branch ("the soft bodies") into main, built 0.3.157 from it and pushed: GitHub is at d0df7efa. Main is 2 commits ahead of that, both of them this page and the notes page. The next build is 0.3.158 (read `net.gd` first).

## The rules for the run

- Builds and pushes happen only on Parker's word. Commits are made by path, never `git add -A`.
- One Godot at a time, always with a timeout. Windowed runs set APPDATA to a scratch folder.
- **One writer per file.** No two threads ever edit the same file. The files are split between threads below.
- **Models:** one model per maker session, in `Top Dog Kit`. The reviewer gates each model at 8.5 and each scene at 9. Each maker writes only its own stem's files and lands with `land.sh`, which must report a full z-fight check of 0.
- **The course is generated.** Edit `tools/peak/areas/aN.py` and `aN_dress.py`, then run them. Never hand-edit `stages/peak/course/*.json`.
- **Nothing floats** unless it's super intentional (Parker 11-28, note 215). The floating sweep must report 0 before any frames go to the reviewer.
- **House look:**
  - no stripes, no strata, no ruled rows;
  - matte colours, no emissive;
  - held things are pale, dry and carved;
  - things you can't hold are dark, polished and damp.

## Order

### 0. First: the two sweeps (tools only, no Godot)

1. **The floating sweep** (note 215). Add a new `sweep_float` to `tools/peak/sweeps.py`, with its exceptions list written beside it. Run it over every area and write the list into `docs/peak/quality/SWEEPS.md`.
2. **The z-fight sweep over every area.** It names the faces for notes 153, 158, 169 and 207, and finds the rest. Note 169's cause is built into `a2.py`'s `slab()` helper, so it hits every hanging platform in the works.

These two lists are the work list for steps 2 and 3, alongside the notes.

### 1. The code thread (engine, one session, files by owner)

| File | Notes |
|---|---|
| `stages/peak/peak_zones.gd` | 159 and 202 (pipes over about 1 s: the waterworks' swirl, the void's dark gulp), 170 (still-water rings off, everywhere), 190 (every mote fades in and out), 197 (puffballs pop and grow back), 178's helper if needed |
| `stages/peak/peak_things.gd` | 164 (cycle `jitter`: seeded random holds with a floor, plus a slam warning), 172 (a looped hiss on held hot joints, rising with the heat), 177 (the winch crank and levers weld the hand to the grip), 180 (the beetle: a harder throw, no ghost sidestep), 201 (a pitched slam for each meeting pair), 209 (the mask's eyes track you), 211 (a `pendulum()` bob shape), 213 (once-movers roll home), 159's barrels (whirl and sink instead of the board's throw), 191's pod loop if it's a mover |
| `climber/climber.gd` | 208 (the crunch read from opposing contacts), 219 (the torn-body guard: knocked out and re-posed past about 0.5 m of joint stretch). **Waiting on Top Dog**: see "Top Dog" below |
| `game/main.gd`, `ui3d/peak_hud.gd` | 178 (the HUD's mountain and odometer fade when you're behind them), 183 (the zoom tip: the glyph from `Players.effective_device`, 5 s, back only after you leave). **Parker's uncommitted first-launch-fullscreen hunk in main.gd stays exactly as it is.** |
| `stages/peak/peak_audio.gd` | 172 (a loop player for held things) |
| `tools/peak/peaklib.py`, lint | 179 (a lint rule: no camera zone frames the climber under the HUD or at the screen's edge), 211 (bob points), 164 (jitter in `mover`) |

**Checks:**
- After each file: the lint, and the battery parts it touches (`--peak --peakrules --peakride --peakrope`).
- New probes:
  - the crunch at the 5.4 mesh, El Pilon's sheave and the 5.3 pistons;
  - the torn-body guard at the 5.10 cross, a hundred runs;
  - the pipe and the void taking 1 s;
  - the gear rolling home;
  - the winch's hand on its grip (0 cm);
  - warping to 5.3 waits for the Embolo;
  - the gates' jitter never leaving a step shut past its floor.

### 2. The course thread (one session per area file, one after another: a1, a2, a3, a4, a5)

Each area's notes are done in its own `aN.py` and `aN_dress.py`, then the area is run, linted and swept.

- **a1, the mine:**
  - 150: the hoistway's two lines, the pulley at r 1.25;
  - 152: the board throws up and east, over the rubble;
  - 153: the porch plank and floor overlap;
  - 155: a taller chute, the rocks born 1.6 s earlier at its top, the rhythm kept;
  - 156: La Cortina's rope and bracket out;
  - 157: the metaball drip, with the code thread for its shader;
  - 158: the a1/a2 seam at the lip;
  - 159: the barrels' whirl in place of the kicker;
  - 160: handles at the dry shaft's mouth;
  - 161: the slot's curl out, the flap's sheet;
  - 154's frames for the maker.
- **a2, the works:**
  - 162: the rams' length;
  - 163: the pipe's elbow and spout;
  - 164: the gates' numbers;
  - 166: the weir lip and the ceiling gap;
  - 167: the flanks' `relieve=[]`, which is a kit rebuild;
  - 168: the gantry;
  - 169: `slab()`;
  - 171: the bracket;
  - 174: the valve hold's model;
  - 175: the catwalk pieces;
  - 176: the dam's four frog holes and the frogs' punch;
  - 177's wiring.
- **a3, the crystal cave:**
  - 179: the hole camera's bias;
  - 180: the beetle's numbers;
  - 184: the raft, rail, plate, nub and patch out, and 3.6's miss becomes A;
  - 186: the R8 wall card;
  - 187: the collars become turning discs carrying the spikes, no blink;
  - 188: the horn's root.
- **a4, the garden:**
  - 189: every stalk placed from its cap;
  - 191: the pod bed's five pods;
  - 193: the big bug at x about -194;
  - 194: the top snail's run;
  - 195: the lantern pod on the boulder;
  - 198: 4.8 becomes the eyes' school, with four eyes, the pit and the climb back on the right, and a new name to agree;
  - 199: the great cap's new look on the same three bounce lines.
- **a5, the temple:**
  - 200: the slabs' roads in the back wall;
  - 203: the mouth's jaw;
  - 204: the threshold out, 5.2 and 5.3 meeting on the Embolo;
  - 205: the shaft's walls;
  - 210: the consoles only;
  - 211: the censer's outline;
  - 212 and 221: every pug boss's ring at its chain's or pivot's top;
  - 214: the heads between the fangs, the fangs as rattles;
  - 215: the tail chain's ring;
  - 216: the drummer;
  - 217: the torch out;
  - 218: the three statues out, the cracked pegs only, plus the art pass east of the wall;
  - 220: the cross.

**Checks for each area:**
- the area's sweeps (`python tools/peak/areas/aN.py`);
- `preview.py aN --leak`;
- the lint;
- `peak_drop` wherever a fall's landing changed (184, 198, 204, 221).

### 3. The makers (Top Dog Kit, in parallel with steps 1 and 2: each on its own stem)

Each is briefed with its note, its frames, the biome's laws, and "nothing floats".

- **a1:**
  - the hoistway's lines and the bigger pulley (150);
  - the shaft's stubs (154);
  - the chute's taller mouth (155).
- **a2:**
  - the pipe's elbow and spout (163);
  - the weir lip (166);
  - the two flanks without their relieving arches (167);
  - the gantry and hooks (168);
  - the valve's hub and ring (174);
  - 2.10's stair string and treads (173);
  - the catwalk's rotten and sound pieces (175);
  - the dam's frog holes and the punching frog (176);
  - the hot-hand plate (172).
- **a3:**
  - the geode (181);
  - the tooth as a crystal growth (185);
  - the collar discs with their spikes (187);
  - the horn's root crown (188).
- **a4:**
  - the pod bed's pods (191);
  - the frog house (192);
  - the big bug and his animations (193);
  - the eyes' school pit and its climb (198);
  - the great cap (199);
  - the stalks, re-fitted rather than remade, where possible (189).
- **a5:**
  - the slab roads (200);
  - the mask's jaw (203);
  - the piston walls and pug heads (205);
  - the gear teeth for both variants (206);
  - the champions' consoles (210);
  - the rattles and the moved heads (214);
  - the tail chain's ring (215);
  - the drummer (216);
  - the well room's art (218);
  - the cross's arms and hub (219, 220).
- **Effects:**
  - the metaball water drip (157);
  - the hiss loop and the slam sounds (172, 201, from the SFX Lab);
  - the barrels' whirl.

Makers land into `kit/models` through `land.sh`; the course thread wires each one as it lands.

### 4. Frames and the reviewer

- **When:** once an area's code, course and models are in.
- **Steps:**
  1. Run the floating sweep and the z-fight sweep (both 0).
  2. Take the watch frames in Parker's framings, at each note's spot.
  3. The reviewer scores each scene; it needs 9.
  4. Mark each note on the page done or held, with its frame.

### 5. Parker plays it

- A build (0.3.158 or the next free number, read from `net.gd` first) is made on his word.
- He plays it and gives notes.
- A push happens only on his word.

## Top Dog

The Top Dog session (`local_1aca735b`) answered on 11-28:
- **Nothing of its own is in flight.** Grapple has landed: main, grapple and GitHub main are all d0df7efa, GAME_VERSION 0.3.157, the build in `builds\TopDog`. The `TopDog-grapple` worktree sits at main's commit and it won't write there.
- **This run can take `climber/climber.gd` and `stages/peak/peak_things.gd`.** Top Dog is not editing them. If Parker sends it a grappling tweak mid-run, it asks this session before touching climber.gd.
- **Waiting on Parker's word, and not this run's:**
  - the VS announcer's removal (`ui3d/vs_card.gd`, maybe `project.godot`'s text-to-speech line);
  - the A-button report: a read-only diagnosis so far. A fix would be in `core/steam_input.gd` or `core/players.gd`, and Top Dog would say first.
- **One Godot at a time across both checkouts.** Top Dog owes a battery sweep of the new grappling (about 30 minutes: scramble, climb, practice AI, chair set, ring, and `--wrestling` and `--net` against 37363e83). It runs only when this run isn't using Godot: a window is given to it before the run starts, or this run tells it when it pauses.

What the new climber.gd means for the pass:
- **Live climbers no longer meet in the solver** (LIVE_MASK is world, frozen and props, not LAYER_LIVE). The Peak is solo, so 208's opposing contacts from movers and rock are unaffected. Nothing in the pass may rely on climber-to-climber contacts.
- **New sections to steer round in climber.gd:**
  - "the soft bodies": `_soft_setup`, `_soft_refresh`, `_soft_build`, `_tick_soft` (called right after `_tick_slip`) and `_knock_loose`;
  - `_remote_grip_force`, `_tether_damp` and `roster_find`;
  - the soft-touch lines in `_try_grab`;
  - the rope payers block in `_tick_joints`.
- **For 219:**
  - The rope tether (`peak_things._tether`) moves all 16 pieces together, so it can't stretch a joint. When rock or a mover also holds the climber, it moves only the gripping end, at most 1 cm a tick.
  - `_knock_loose` only releases grips.
  - `worst_joint_gap()` is the existing "did it tear" number: the guard reads it.
- **For 177:**
  - `_tick_rope_grabs` now takes ropes for any free limb (button up, holding nothing or a mover's body) within ROPE_REACH 0.2 m, and `_is_mover_body()` is what a rope beats.
  - If the crank or a lever is a mover's node, a rope within 0.2 m of that hand would win: exempt the crank and lever grips there if it bites.

## Calls waiting for Parker (none blocks the start)

- **151:** which spot did a mover beat a rope (now done by Top Dog: to check in play)?
- **156:** the thin dark line on La Cortina's wall: out too?
- **171:** the bracket's exact spot, named from a frame.
- **198:** the eyes' school's name (proposed: La Escuela de los Ojos).
- **199:** the great cap: a real mushroom (recommended), a puffball bladder or a fungus drum.
- **205:** the piston walls: pug heads (recommended) or sleeves with bronze shutters.
- **211:** is the censer's chain meant to be holdable?
- **213:** which other once-movers should roll home instead of jumping.
- **214:** the fangs as rattles (recommended), stone weights, or coils.
