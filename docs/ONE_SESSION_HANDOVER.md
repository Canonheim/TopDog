# One session (2026-12-24)

Parker: "everything is better run through one session". Top Dog is now run by ONE session, the former Second Director. It directs, makes models, wires, tests, pushes and builds (the last two only when Parker asks). The fourteen other Top Dog sessions were read to the end and retired. None had unfinished work in progress.

## Where each role's knowledge lives now
| Was | Read |
|---|---|
| Top Dog (coordinator, grapple, input, HUD) | `docs/BOOK.md`; `docs/GRAPPLE_*.md`; memory `top-dog-grapple-branch`, `top-dog-input-law` |
| UI creator | `Top Dog Kit\docs\RESUME.md`, `PARTS.md`, `UI_PASS.md`, `HOW_WE_MAKE_KIT_PIECES.md` |
| Environment, Building, Prop Maker, Carpenter | `Top Dog Kit\docs\PEAK_*_RESUME.md`, `PEAK_*_PARTS.md` |
| Station threads A, B, C; beetle; playtest fixes | `Top Dog Kit\docs\session_notes\` (hand-overs copied from the app's own storage), `PARTS.md` |
| Peak looks rater | `docs/peak/rating/REVIEW_LOG.md` |

## Rules worth repeating from those sessions
- Before re-landing a kit model, compare the kit copy with the game's `kit/models` copy: Dan patches the game's copy (`title_logo`, `xp_title_belt`, `reward_card`, `food_*`).
- `hud_tag_l` / `hud_tag_r` stretch in code between x -0.90 and 1.27 (mirrored on r). A re-make keeps the face on exactly that range, with only the bar and face inside it.
- The ink is screen-space: painted detail must be one flush sheet with no sides or bevels, or it gets lines.
- Del Mar's scenery draws from one random stream: removing a loop moves everything built after it unless the stream's state is restored.
- The plaza's far Peak: flag, cable, storm cloud and mine mouth stay children of its root, or they won't hide.
- Foreground scenery stays under 0.3 m, or it hides climbers.
- Held things are matte. Can't-hold is polished: mud `#3A2616`, grotto glass `#160C3E`, black ice `#0C2440`.
- `tools/build_windows.ps1` fails under this PC's PowerShell 5.1 (Godot warnings trip it). Run its steps by hand: set Parker's uncommitted files aside by path, `--headless --path . --export-release "Windows Desktop" builds/TopDog.exe`, check the log for errors, write `builds/build-info.json`, put his files back byte for byte.
- `--net` has a bell check that sometimes fails and passes on a rerun.
- The burro's remodel must keep: metres, Y up, facing +X, feet on y 0, about 2.46 x 2.12 x 0.79 m, a mesh named `head`, separate body/legs/neck/head/tail. Names with `eye`, `nostril`, `inner`, `hoof_edge` or ending `_brow`/`_mouth` are not solid; any other mesh (a blanket too) is.

## Open: Parker's calls
1. F4 dev mode is still on in every build: turn it off before release (he said leave it for now).
2. The title's XP plate says "NEXT LEVEL UP REWARD: COMING SOON" (`ui3d/xp_championship.gd`).
3. Lock-in judges a smaller ball than the drawn pug head (7-12 cm). Should the whole drawn head count? Never answered.
4. `palette/house_atlas.png.import`: his copy's UID differs from the tracked one.
5. Hitboxes are 2-7 cm smaller than the drawn body. He said not to touch it for now.

## Open: never confirmed in play
- The Xbox A button fix under a real Steam launch (a0b18e40). If it fails, read `%APPDATA%\Godot\app_userdata\Top Dog\input_log.txt`.
- The new grips, both fight tags, and the packed grip messages in a real online match with Dan. All players need the same version.

## Small leftovers
- Unused models `hud_nameplate`, `hud_lockin_tab`, `ladder_piece`.
- `..\TopDog-grapple` is an old 1.6 GB worktree (branch `main-ungrapple`). Never delete `change-pass-1129-backup`.
