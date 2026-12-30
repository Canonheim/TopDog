extends Object
## Portable settings and legacy import sources. The active progression
## snapshot lives in user data so replacing a build cannot reset migration.
static func settings(file: String) -> String:
	if OS.has_feature("editor"):
		return "user://" + file
	return OS.get_executable_path().get_base_dir().path_join(file)


## Write a save beside its file, then swap it in: a crash or a full disk half way through a write leaves the old one whole
## (written in place, it left a cut-off file that read as no save at all: the code review, 12-30).
static func write(cf: ConfigFile, path: String) -> Error:
	var err := cf.save(path + ".tmp")
	if err == OK:
		err = DirAccess.rename_absolute(ProjectSettings.globalize_path(path + ".tmp"), ProjectSettings.globalize_path(path))
	if err != OK:
		push_warning("Could not write %s (%d)" % [path, err])
	return err


## All local rewards use the same identity. Resolve it on the main thread,
## once per match, so late Steam sign-in cannot retarget a queued write.
static func current_profile() -> String:
	var id := int(Steam.getSteamID()) if Net.steam_ok else 0
	return str(id) if id > 0 else "offline"


static func valid_profile(key: String) -> bool:
	return key == "offline" or (key.is_valid_int() and int(key) > 0 and str(int(key)) == key)


## The local mods folder (mod support 2026-08-30): same next-to-the-exe
## law as the saves — a build folder carries its own mods/. Editor runs
## keep user://mods. Workshop-subscribed items live where Steam puts
## them and are handed to the loader separately; this dir is the
## drop-a-pck-in road (the Mod Kit's output target).
static func mods_dir() -> String:
	if OS.has_feature("editor"):
		return "user://mods"
	return OS.get_executable_path().get_base_dir().path_join("mods")
