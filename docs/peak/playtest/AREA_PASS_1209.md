# The area pass (12-09): never-built + look-around, one visit per area

Parker (12-09):
- note 291: "build all of them";
- note 245: an art pass on every area for the zoomed-out camera and the stick look-around, a0 first;
- "make sure to come up with a plan of action that will be the most efficient so we do not re do work";
- "Make sure the new art passes from now on keep the bigger camera move in mind."

So each area is opened ONCE: its never-built rows, its look-around fixes and its new models' wiring all go in one pass, framed
and reviewed once. The order is in `CHANGE_PASS_1205.md` ("THE ORDER AFTER PARKER'S CALLS"). **You are one area's thread.
The Second Director briefed you and gets your report.**

## 12-16: THE LOOK FIRST, THEN THE WIRING, THEN THE TESTS (this overrides anything below that says otherwise)

Parker: "we can wait until each piece and area is looking above 8.5 before we wire it in game, as doing all at once should be much
more efficient. We will do the tests all at once, instead of after each step. So we get the look, then do all tests".

1. **The look (you, now).** No `--import`, no game frames, no batteries, no lint, no `sync_kit.py`, nothing written to
   `stages/peak/course/` or `kit/models/`.
   - Pieces: makers work in Sculta (`Top Dog Kit\docs\SCULTA.md`) and land in the kit only.
   - The area: edit your `aN.py` / `aN_dress.py`, then write a DRAFT layout: `PEAK_DRAFT="../Top Dog Viewer/drafts" python
     tools/peak/areas/aN.py`. It still prints the sweeps (ZFIGHT, FLOAT, SEAM): keep them 0, they cost nothing.
   - See it in the Top Dog Viewer, about 5 s a place, close + zoom + the four looks in one go: `python "../Top Dog Viewer/view.py"
     --area aN --at x,y --name 4.3 --half <the zone's close half> --zoom <its half_h> --course "../Top Dog Viewer/drafts/aN.json"`
     (`--draft stem,stem` also shows pieces not landed yet). It draws models, cards, lights and bare solids, standing still:
     not ropes, water, effects or model cuts. Judge those after the wiring.
   - Reviews score those sheets. **Every piece and every place must reach 8.5 or more.**
2. **The wiring (the Director, once, when every area is there):** all areas written to the game, all models synced, one
   `--import`.
3. **The tests (the Director, once, after that):** lint, all the peak batteries, the probes, and game frames to check what the
   viewer can't show (ropes, water, effects, motion). Then fixes, then the build on Parker's word.

Code and play changes still get made in step 1, but are tested in step 3. Commit your area files and records as you go; say
"not wired, not tested" in the message.

## Read first

1. `CHANGE_PASS_1128_THREADS.md` (this folder), word for word. It covers the one-Godot lock (`gdl.sh` in the Director's
   scratchpad), commits by path, no `.import` files, no push, and never committing Parker's four files.
2. `CHANGE_PASS_1205.md`: the run's rules and the house look (matte, no glow, no stripes or strata, nothing floats; held things
   pale, dry and carved, things you can't hold dark, polished and damp).
3. Your area's section of `NEVER_BUILT_SORTED_1209.md` (this folder): every row labelled *course*, *engine* or
   *engine+model*, with the call to use and a pattern to copy. Its parts 2 and 3 list the engine items (E1..E17) and the models.
4. Your area's rows in `WIRING_QUEUE_1209.md` (this folder): models landed tonight, with how to wire them. Then your area's part of `docs/peak/rating/LOOK_SWEEP.md`, made by `tools/peak/look_sweep.py`. It lists void clumps, card
   edges and stand-ins in the ring each camera zone shows past its fixed frame. It gives candidates, not verdicts: in open
   air "void" is often sky, by design.
5. Your biome's art-pass record and method: `docs/peak/quality/<biome>/RESUME.md` (or `MINE_PASS.md`). Also its rules and
   reviewer briefs in `Top Dog Kit\docs\` (`*_RULES.md`, `*_REVIEWER.md`, or `CHANGE_PASS_1205_REVIEWER.md` where the biome
   has none). The pass judges by the same scale and laws, now at the bigger camera move too.

## What you own

Your area's `tools/peak/areas/aN.py` and `aN_dress.py`; test files you make named `tests/peak_aN_*`; your area's section of
`NEVER_BUILT_1208.md`; and `docs/peak/quality/<biome>/` (make it if it is missing). Generate the course by running the area
file; never hand-edit `stages/peak/course/*.json`. **The engine is the Director's** (`stages/peak/*.gd`, `peaklib.py`): never
edit it.

## The pass

1. **The never-built rows labelled *course*:** build them as the plan says, in the house look. Effects are soft and sparse,
   and each comes from something you can see. Effects and scenery movers never change how a challenge plays (no new solid
   unless the plan says it is held or pushes). Skip rows marked *gone?* if the spot is really gone, and say so.
   - **Rows labelled *engine*:** check `ENGINE_PASS_1209.md` (this folder) for that E-item. If it has landed, wire it. If not, leave
     the row, and say so in your report: the Director wires the late ones after the engine pass.
   - **Rows needing a model:** the Director runs those makers; wire the model if it has landed.
2. **The look-around frames,** one set per challenge (and per camera zone with no challenge), shot through `gdl.sh`. Write
   your own `tests/peak_aN_look.gd` (+ `.tscn`) on the pattern of `tests/peak_watch.gd`: stand the climber at the challenge's
   start, then point the camera by hand with `look(at, half)`. The game's numbers (`game/main.gd` `_peak_camera`):
   - **close:** half = the zone's `half_h` capped at 5.5 (or the zone's `close`), aimed at the climber's middle + the zone's
     bias + half x 0.08;
   - **zoom:** half = max(the zone's `half_h`, 2 x close), same aim;
   - **look:** the zoom frame slid by 0.85 x half x 16/9 across and 0.85 x half up or down: four frames (left, right, up and
     down).
   That is six frames a challenge: close, zoom and four looks. Run with APPDATA pointed at a scratch folder (main reads the
   player's display setting). Look at every frame yourself.
3. **The scene review:** a fresh reviewer subagent (the Agent tool), briefed with your biome's reviewer brief plus this law:
   "judge every frame, the close one AND the zoom and the four looks; what the bigger camera shows must hold up too: no card
   edges against the void, no backs of walls, no gaps between areas, no stand-ins, no empty slabs, nothing floating". It scores
   each challenge's set out of 10 and names each holder by owner: *course* (yours) or *model* (a stem).
4. **Fix and repeat until every set is 9:**
   - **Course holders:** fix them yourself (cards cut or extended, backs closed, gaps filled, painted backdrops carried on).
   - **Model holders:** brief one maker per model with `Top Dog Kit\docs\CHANGE_PASS_1205_MAKERS.md` (reviewer gate 8.5,
     `land.sh`), adding "it is seen at the zoom-out and the stick's reach too". Run at most two makers at a time; sync what
     lands into `kit/models` (glb only) and wire it.
   - Re-shoot and re-review only the sets that changed.
5. **Check:** the sweeps on generation (ZFIGHT 0, FLOAT 0), lint (`res://tests/lint.tscn`), the peak batteries (`--peak
   --peakrules`, and `--peakrope --peakride` if you touched ropes or rides), and your area's probes if you moved anything held.
6. **Record:**
   - mark each row in your area's section of `NEVER_BUILT_1208.md` as BUILT (commit), FLAGGED (why) or SKIPPED (why);
   - write the pass into `docs/peak/quality/<biome>/RESUME.md` under "Look-around pass (12-09)", with a contact sheet of the
     final sets;
   - REVIEW_LOG rows go under the area.

Commit by path as you go, with messages like `Peak area pass aN: ...`. Your last message is your report:
- the commits;
- every never-built row's verdict;
- each set's final score;
- the engine items and models still owed;
- anything for Parker.

The usage cap may stop you mid-pass: commit as you go, and keep the RESUME current so the pass can pick up where it stopped.
