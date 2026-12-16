# The well's art (12-16, the WELL thread): NOT WIRED, NOT TESTED

Design: `docs/peak/playtest/CHUTES_1216.md`, section 3. Layout: `tools/peak/areas/st_well.py` (drafts only).

## How it is made
- `Top Dog Kit\source\chute_well_gen.py` has the tools (stones, roots, crystals, lathes, over `st_rock_gen.py`'s rock layers);
  `chute_well_pieces.py`, `2`, `3`, `4` hold the pieces, in the course's own metres. `bash source/chute_well_all.sh [stem ...]`
  builds them all into `build\` in about 10 s; `land.sh` lands one.
- **Run st.py only with `PEAK_DRAFT` set.** Once, on 12-16, I ran it without, and it wrote the game's own `course/st.json`. Restored from git
  the same minute (it was unmodified before); nothing else was touched.
- **The walls of finished areas are not changed.** Our stone lies over them (x -314 .. -306 and -294 .. -285), its front at z 1.5 to 2.1, the
  landmarks on it to about 3.4. That is in front of the design's z 1.2, but only ever over solid wall: from the rider's camera it leans away from the air.
- Laws met on the way: nothing orange is scenery in the garden (an orange cap bounces); nothing made stands in the crystal cave; nothing of
  ours in the mine wears the holds' orange, and no ladder.

## The strip
One frame every 15 m, half height 7.5, with the water drawn as a flat column: the scratchpad's `well\review.sh <tag>` (a copy of the viewer that
draws the whole well once and blends the areas' light by height as peak.gd does).
