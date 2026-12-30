# The area pass (12-09): never-built + look-around, one visit per area

Parker (12-09):
- note 291: "build all of them";
- note 245: an art pass on every area for the zoomed-out camera and the stick look-around, a0 first;
- "make sure to come up with a plan of action that will be the most efficient so we do not re do work";
- "Make sure the new art passes from now on keep the bigger camera move in mind."

So each area is opened ONCE: its never-built rows, its look-around fixes and its new models' wiring all go in one pass, framed
and reviewed once. The order is in `CHANGE_PASS_1205.md` ("THE ORDER AFTER PARKER'S CALLS"). **You are one area's thread.
The Second Director briefed you and gets your report.**

## 12-16: THE LOOK FIRST, THEN THE WIRING, THEN THE TESTS (this overrides anything below or in older briefs)

Parker: "we can wait until each piece and area is looking above 8.5 before we wire it in game, as doing all at once should be much
more efficient. We will do the tests all at once, instead of after each step. So we get the look, then do all tests".

**1. The look (you, now).** No `--import`, no game frames, no batteries, no lint, no `sync_kit.py`. Write nothing to
`stages/peak/course/` or `kit/models/`.
- **Pieces:** makers work in Sculta (`Top Dog Kit\docs\SCULTA.md`) and land in the kit only (`land.sh`). Small edits to a piece
  that has a script stay in that script. At most two makers at a time, 8.5 gate, six rounds; if a piece is stuck after three,
  change the approach, not the details.
- **The layout:** edit your `aN.py` / `aN_dress.py` and write a DRAFT (from TopYourPals):
  `PEAK_DRAFT="../Top Dog Viewer/drafts" python tools/peak/areas/aN.py`. It prints the sweeps (ZFIGHT, FLOAT, SEAM): keep them 0.
- **See it** (from TopYourPals; about 1 s a challenge): `python "../Top Dog Viewer/view.py" --area aN --set all --tag _r1`. One sheet
  a challenge (close, zoom, four looks, the game's own camera sums) in `Top Dog Kit\previews\view\aN\`. `--set 4.3,4.4` for some,
  `--stand 4.e:-293.6,264` for a camera zone with no challenge, `--at x,y --half h` by hand, `--draft stem,stem` for pieces not landed
  yet, `--full` for the six frames at full size. It draws your draft and every neighbour's newest draft, so seams are real.
- **What the viewer doesn't show** (never a holder; checked after the wiring): ropes, vines, water, particles, motion, `cut_*`
  trims, the far valley and ranges behind the open-air areas (you see plain sky), and pieces the game draws in code (bounce caps
  show as bright stand-in blocks).
- **Bare solids (changed at 00:40):** the viewer now dresses held ledges, planks, bars, poles and small holds with the kit's fitted
  pieces, as the game does: if they look right, they need NO skin. Walls, masses and slick pieces with no skin still show as
  plain flat blocks: the game gives those generic panels, which don't pass, so skin those. If a neighbour's view looks broken
  round a piece someone is re-making (an old model in a new layout), that's work in progress, not a holder.
- **Reviews:** one fresh reviewer a round for the whole area, given the sheets and the biome's reviewer brief. **The gate is 8.5
  for every place and every piece.** Stop there; don't chase 9. Re-review only what changed, with the same scale.
- **Before your last review, the flicker check:** `python tools/peak/sweeps.py near aN` (15 to 60 s; it reads your draft). Fix its BLINKS
  rows (faces under 12 mm apart: the ink blinks on them). And never butt two pieces end to end on one line with depth behind them:
  lap one at least 5 cm in front of the other (that was note 297's flickering line).
- **Play changes** (solids, movers, holds) are made now with their notes, checked against the reach rules by hand, and tested in
  step 3. Say plainly in your record what must be tested.
- **Models you want the engine to move or the stage file (`st.py`) to change:** message `main`; they have their own threads.

**2. The wiring (the Director, once, when every area is there):** every layout into the game, every model synced, one `--import`.

**3. The tests (the Director, once, after that):** lint, all the peak batteries, the probes, and game frames for what the viewer
can't show. Then fixes, then the build on Parker's word.

Scratch files: your own subfolder of the scratchpad (`scratchpad\aN\`), and `<stem>\` for each maker. Never a loose `go.sh` there.
Commit your area files and records as you go, by path (`git commit -m "..." -- <paths>`), saying "not wired, not tested". New
PARTS.md rows: `python "../Top Dog Kit/tools/parts_add.py" "<row>"`. Keep your RESUME current: a usage cap may stop you any time.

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
