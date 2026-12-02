# Top Your Pals: rules for sessions

- **Read `docs/BOOK.md` first.** It holds every decision Parker made and the record.
- **No reference-game names** in files or commits. The game this is a spiritual
  successor to is "the reference game". Copy its mechanics only: never its art,
  names, characters, music, sounds, text, word lists or levels.
- **One Godot at a time.** Stopping a run means killing the whole process tree.
  Headless batteries always run with a timeout. A fresh checkout needs
  `--import` first.
- **Never `git push`** unless Parker asks. Never `git add -A` blindly; check
  `git status` first. Commit by path.
- **Physics is Jolt with every piece locked to the z = 0 plane.** Godot 2D
  physics was tried first and failed (see BOOK). Hinge motors drive the limbs.
- **THE LATE TRANSFORM LAW:** after moving a physics body, call
  `Climber.sync_server(body)` before making a joint to it.
- **Hinge signs are pinned** (`Climber.MOTOR_SIGN`, `LIMIT_FLIP`) by
  `--spike --part=signs`. If Godot or Jolt changes, rerun it first.
- **The host decides; owners simulate.** Never re-simulate a frozen body: build
  it from the broadcast pose. `Layout.ORDER` is the wire order: never reorder.
- **Steam:** app 480 with lobby tag `topdog` until our own app exists; the
  tag in `net.gd` and `lobby_logic.gd` must match. `GAME_VERSION` is the shared release version committed to main. Never bump it for a local rebuild. Advance it once when preparing and committing a new shared release, before pushing; both players must pull that same commit and export with Godot 4.7.2. Use tools/build_windows.ps1 for a version-preserving export and build-info.json.
- **Skins** follow the 16 Defaultio piece names; any skin on that contract drops in.
- Feel numbers live in `data/feel.gd` only (the F1 panel edits the same table).
- Give Parker full absolute paths. Downloads need his permission.
- Windows rebuilds overwrite builds/TopDog.exe in place. Keep one main Windows build in that folder. If the executable is locked, close it before retrying the same output path.
- Validate packaged Windows builds with tools/check_windows_build.ps1 (see docs/WINDOWS_BUILD_CHECK.md). Do not use --quit-after for exported startup checks: it bypasses Main.quit_game and triggers the known native teardown crash. Inspect captures before claiming gameplay passed. Verify palette/house_atlas.png.import retains its tracked UID and atlas settings after import.

- **All new lock-in effects:** follow `docs/LOCK_IN_EFFECTS.md` for bounded per-burst randomness, continuous coverage, balanced object types/sizes across directions, cached assets and validation. This is a standing user requirement.
