# Never built: the course threads' brief (12-09)

**DRAFT, not sent:** this becomes the AREA PASS brief at step 4 of `CHANGE_PASS_1205.md`'s order of 12-09, after the sort, the engine pass and the makers. Each area pass also carries that area's look-around fixes (245).

Parker's call on note 291 (12-09): **build all of them.** Every area's dress plan named moving parts and effects that were never
built. `NEVER_BUILT_1208.md` (this folder) lists them per area, with `file:line` for the plan and for what is built. Areas 1,
2 and 6 have none left, and the summit (a11) is skipped. **You are one course thread: one area (or the two you were given).
The Second Director briefed you and gets your report.**

## Read first

1. `CHANGE_PASS_1128_THREADS.md` (this folder). Follow it word for word: the one-Godot lock (`gdl.sh` in the Director's
   scratchpad), commits by path, no `.import` files, never push, never commit Parker's four files.
2. `CHANGE_PASS_1205.md` (this folder): the run's rules and the house look.
3. Your area's section of `NEVER_BUILT_1208.md`, every row, and the dress plan lines it cites in `aN_dress.py`.
4. How the course already does each kind of thing. Grep `tools/peak/peaklib.py` and the other areas' files for:
   - `A.effect`, `A.drips`, `A.light` and `A.fx` (atmosphere: mist, drips, cold light, spray, dust, water running);
   - `A.follow` (a drawing that moves with a mover: spin, roll, swing, pump, bob, hinge, veil, slats, dance, flap);
   - `A.mover` (a moving thing with a solid);
   - the zones (wind, water and so on).
   Most items are one of these, already in the engine. Reuse before inventing.

## What you own

Only your area's `tools/peak/areas/aN.py` and `aN_dress.py` (and, for its probes, a test file of your own named
`tests/peak_aN_*`). Generate the course by running the area file; never hand-edit `stages/peak/course/*.json`.

**The engine is the Director's** (`stages/peak/*.gd`, `peaklib.py`). If an item needs something the engine can't do yet, don't
edit the engine. Build everything else first, then put in your report exactly what is missing: what it must do, where, and how
you would call it from the area file. The Director adds it and you wire it.

**Models are makers' work.** If an item needs a model the kit doesn't have (for example a moving part with no model), say so
in your report: the stem, its size, its origin, what moves. Don't make models yourself. For a mover, a stand-in or an
existing kit piece is fine until a maker lands one.

## Each item

- **Build it as the plan says,** in the house look: matte, no glow, no stripes; effects soft and sparse (mist is thin, drips
  are few); lights warm or cold as the plan says, never bright. Nothing floats: an effect comes from something you can see (a
  drip from a crack or a lip, water from a spout, mist from a fall).
- **No new hazards, no change to the game.** Effects are drawing only. A moving part that was scenery stays scenery (no solid)
  unless the plan says it is held or pushes you. If a moving part would change how a challenge plays, build it without a
  solid and flag it.
- **Skip** anything Parker's notes since removed (grep NOTES_1205.md and PLAYTEST_NOTES for the spot). Say what you skipped and
  why.
- **Check:** the area's sweeps on generation (ZFIGHT 0, FLOAT 0), lint (`res://tests/lint.tscn`), the peak batteries
  (`--peak --peakrules`), then frames of each spot at its game camera (peak_watch with APPDATA pointed at a scratch folder,
  or the frames the threads page names). Look at the frames yourself before you call an item built.
- **Mark** each row in your area's section of `NEVER_BUILT_1208.md`: BUILT (commit) / FLAGGED (why) / SKIPPED (why). That
  section is yours to edit; touch no other area's section.

Commit by path as you go (one commit per few items), message `Peak never-built aN: ...`. Your last message is your report:
the commits; every item's verdict; the engine features and models you need, as above; anything for Parker.
