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
