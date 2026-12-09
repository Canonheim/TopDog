# Models landed tonight, waiting for their area pass to wire them (12-09)

Each area's thread reads its rows here at the start of its pass. Sync with `python tools/peak/sync_parts.py`, which copies the
glb only, then `git checkout` any unrelated glb it touches (it also re-copies `hud_tag_l`/`_r`). Run `--import` through `gdl.sh`
before frames. PARTS.md in Top Dog Kit has each piece's full line. When a row is wired, mark it WIRED (commit).

## a9

- **`glaciar_serac_bare`** (re-landed, r2 8.5): the same placement as the `bare` key in a9.py. Nodes `layer_1`..`layer_4` creep
  +x by about 1.5 / 3 / 4.5 / 6 cm as it grows (E1 `emit`, or a `slide` follower per node). Reset them to 0 when it hides. The
  bare tower shows only while it grows (`_tick_tip_fall`, state `grow`): the creep shows then, unless the engine also shows it
  in the lean.
- **`glaciar_serac_crack`** (new, r4 8.5): a tip piece that stays at the pivot like `stump` and doesn't turn with the tower.
  From the pivot (-322.8, 832.0): x -1.80, y -1.0, z 1.2, rot +2.5. Show it at tip start (state `fall`) and hide it when the
  next tower is full height. You may open it by scaling y from 0.2 to 1 over 0.4 s. The engine keys are in (12-09): in the serac's tip motion add
  `"crack": "glaciar_serac_crack", "crack_at": [-1.80, -1.0, 1.2, 2.5]` (it opens from 0.2 to full in 0.4 s at the tip and goes when
  the next tower is full height) and `"creep": [0.015, 0.03, 0.045, 0.06]` (the bare tower's layers slide out as it grows). Open: the block's own painted white line under it (`glaciar_serac_block`'s skin).

## a8

- **WIRED (a3f694be)** **`gondola_dead_tele` + `gondola_dead_tele_door`** (both r2 8.5): sync them together, because the car alone has an empty doorway.
  Then `A.follow("gondola_dead_tele_door", (-208.08, 752.33), None, "lag", body="dead_gondola", lag=0.6, limit=10)`, at z -0.6425,
  rot 0, scale 1. The door is its own deco, placed at its hinge (check that the position matches the car at rest in a frame).
- **WIRED (a3f694be)** **`frog_cheer_tele`** (r2 8.5, in parts): sync it only together with its rig call, because its lids are modelled shut and only
  the rig hides them. Keep a8_dress.py:697 and add `A.follow("frog_cheer_tele", (-155.48, 726.4), None, "rig", parts=[{"node":
  "frog_head", "do": "turn", "movers": [<every car that passes it>], "amp": 28}, {"node": "frog_lids", "do": "blink", "per":
  4}])`. Use the default blink, not `squash`. Keep amp under 30: at 35 the near arm crosses the near eye.
- **FLAGGED (NEVER_BUILT_1208 a8.1)** **`tele_car_shadow`: NOT landed** (r3 7 AGAIN). An opaque painted shadow covers the roof's laps and rivets and reads as a
  mat. The reviewer: only a Decal (a soft texture that darkens what is under it) would pass. The Director's call (12-09): a8.1's
  car shadow is FLAGGED, not built. Line 1's cars never pass over the low roof anyway; only the express lines do.
