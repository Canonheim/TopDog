# The change pass's threads: the rules every thread follows (11-29)

The run is `CHANGE_PASS_1128.md` (this folder). It covers Parker's notes 149 to 221 on `PLAYTEST_NOTES.html` (search
`id="nNNN"`; his pictures are in `shots/`, named by note number). The Second Director coordinates and receives your
report. Several threads work at once in this one checkout, **main**, at
`C:\Users\Parke\OneDrive\Desktop\Clod Things\TopYourPals`.

## Read first

- `CLAUDE.md` (the repo root) and the parts of `docs/BOOK.md` your files touch.
- Your notes on the notes page, every word: Parker's words, the cause found in the code, and the plan.
- `CHANGE_PASS_1128.md`, the "Top Dog" section, if you touch `climber/climber.gd`. Top Dog's commit 849dbe7b changed
  it as well: `_soft_space`, `_space()`, and `roster_find(id, space)`.

## One writer per file

| Thread | Owns (no one else writes these) |
|---|---|
| CODE-THINGS | `stages/peak/peak_things.gd`, `stages/peak/peak_audio.gd`, `tools/peak/peaklib.py` |
| CODE-ZONES | `stages/peak/peak_zones.gd`, `climber/climber.gd`, `game/main.gd`, `ui3d/peak_hud.gd`, and any new shader file it needs under `stages/peak/` |
| COURSE-aN | `tools/peak/areas/aN.py`, `tools/peak/areas/aN_dress.py`, `stages/peak/course/aN.json` (generated), `kit/models/*` for the stems it wires (copied with `python tools/sync_kit.py`) |
| The Director | `tools/peak/sweeps.py`, the notes page, the plan, the tracker, `docs/peak/quality/SWEEPS.md` |

- If you need a change in a file you don't own, send the Director one line saying what it is and why (SendMessage to `main`, or put it in your report), and work around it until then.
- **`game/main.gd` has Parker's uncommitted first-launch-fullscreen hunk.** Leave it exactly as it is, and never commit it. Commit main.gd only with `git add -p` style staging of your own hunks, or ask the Director.
- New probes and tests go in new files under `tests/`, named for your thread (e.g. `tests/peak_crunch_probe.gd`). `tests/battery.gd` is shared: add a battery to it only in one small block, and tell the Director.

## Godot: one at a time, always through the lock

- **Every Godot run goes through** `bash "C:\Users\Parke\AppData\Local\Temp\claude\8b9d18b9f80e5f73\09c303a1-9f02-44c4-8751-dc3d5fae36c3\scratchpad\gdl.sh" <timeout_s> <godot args>`.
  - It waits for the lock and for any other Godot to exit.
  - It runs with a hard timeout, and kills the tree if that runs out.
  - Never start Godot any other way.
- **Keep runs short:**
  - headless only;
  - one battery part at a time;
  - a timeout that fits the run (lint about 300 s; a battery part 300 to 600 s).
  - Others are waiting on the same lock.
- **Exit code 127** from a Godot run is the known teardown crash. Read the output for the verdict.
- **No windowed runs.** Frames are the Director's.
  - If you need one, ask for it.
  - If it must run windowed, set APPDATA to a scratch folder first, or the game goes full screen on Parker's screen.
- **The lint:** `tests/lint.gd` (see BOOK). **The batteries:** `tests/battery.tscn` with `--peak --peakrules --peakride --peakrope` (and whichever part you add).

## Git

- **Commit by path, your own files only.** Never `git add -A` or `git add .`, never `git stash`, never `git reset --hard`, never `git checkout -- <file>` on a file that isn't yours, and never push.
- **Messages:** say which notes the commit answers, and end with the line `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- **Index lock:** if `.git/index.lock` exists, another thread is committing. Wait a few seconds and retry; never delete it.
- **Run the generators before you commit:** `python tools/peak/areas/aN.py` writes `stages/peak/course/aN.json` and prints its sweeps. Commit the `.py` and the `.json` together.

## The laws that hold for every change

- **The house look:**
  - matte, no emissive;
  - no stripes, no strata, no ruled rows;
  - held things are pale, dry and carved;
  - things you can't hold are dark, polished and damp.
- **Nothing floats** (note 215). The FLOAT sweep (`python tools/peak/sweeps.py aN`) must end at 0 for each area you touch, apart from the things listed in `FLOAT_OK`. If a hit is truly on purpose, tell the Director; don't edit `FLOAT_OK` yourself.
- **The ZFIGHT and SEAM sweeps end at 0** for each area you touch.
- **Feel numbers** live in `data/feel.gd` only, if they're feel. A course number lives in its area file.
- **No reference-game names** anywhere.

## Your report (your final message)

- **Commits:** each one, with its hash, its notes and one line.
- **Per note:** what changed, and how it was checked (each probe's or battery's own verdict line, quoted).
- **Anything left undone** and why. Anything that needs a frame, a sound, a model or Parker's call.
