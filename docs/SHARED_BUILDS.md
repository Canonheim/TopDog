# Building the same release on both computers

1. Pull GitHub main and confirm both checkouts show the same `git rev-parse HEAD`.
2. Use Godot 4.7.2 with its matching Windows export templates.
3. Do not change `GAME_VERSION` when rebuilding. The shared version is committed in `net/net.gd`.
4. Run `./tools/build_windows.ps1 -Godot 'C:/path/to/Godot_console.exe'` from PowerShell. Add `-CheckOnly` to check source/version/engine without exporting.
5. Compare `version`, `commit`, and `godot` in `builds/build-info.json`. These should match on both computers. Executable hashes can differ between independent exports; the version and source commit establish which gameplay/network code was built.

The script overwrites the single `builds/TopDog.exe`, includes the exporter-generated runtime DLLs, and never increments the shared version. It refuses tracked source edits so an edited checkout cannot accidentally be presented as the same committed release. Avoid untracked runtime scripts/assets in the project when exporting a shared build.

After export, run `./tools/check_windows_build.ps1` for rendered startup and normal-shutdown validation. A new shared release version is advanced once and committed before the source is pushed; the individual testers do not increment it again.

Current coordinated release: **0.3.160**. This contains our standalone grappling refinements and Parker's removal of the soft-body system, plus the retained Peak/rope updates. The earlier 0.3.159-grapple-test ZIP is a separate, older test package.
