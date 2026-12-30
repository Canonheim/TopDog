extends Node
## The head list and the saves that point into it: every head loads as one mesh on the atlas, its neck runs on into the
## chest, and a save from before 12-30 keeps the heads it had. Works on its own save folder, never the player's.
var failures := 0


func check(ok: bool, what: String, seen: Variant = "") -> void:
	if not ok:
		failures += 1
		print("FAIL ", what, " ", seen)


func _ready() -> void:
	var names: Array = Wardrobe.HEAD_NAMES
	check(names.size() == Wardrobe.HEAD_SCENES.size(), "a scene for every head name")
	check(names[0] == "MOUSTACHE" and Wardrobe.HEAD_SCENES[0] == null, "his own head is first")
	check(not "PUG" in names and not "SPIRAL" in names, "the placeholders are out", names)
	var seen := {}
	for n in names:
		check(not seen.has(n), "every head has its own name", n)
		seen[n] = true
	var figure: Node3D = Wardrobe.CLIMBER.instantiate()
	add_child(figure)
	var worn := figure.find_child("Head", true, false) as MeshInstance3D
	for i in range(1, names.size()):
		var mesh: Mesh = Wardrobe._head_mesh(i)
		check(mesh != null and mesh.get_surface_count() == 1, "one mesh, one surface", names[i])
		if mesh == null:
			continue
		var corners: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var box := AABB(corners[0], Vector3.ZERO)  # (at rest: the mesh's own box also holds the two neck shapes)
		for p in corners:
			box = box.expand(p)
		check(box.position.y < 1.55 and box.position.y > 1.40, "the neck ends inside the chest", [names[i], box.position.y])
		check(absf(box.get_center().x) < 0.04, "centred on the neck", [names[i], box.get_center().x])
		Wardrobe.apply(figure, {"head": i})
		check(worn.mesh == mesh, "the climber wears it", names[i])
	Wardrobe.apply(figure, {"head": 0})
	check(worn.mesh.get_aabb().size.y < 0.4, "and takes it off again")
	check(Wardrobe.clean({"head": 999}).head == names.size() - 1 and Wardrobe.clean({"head": -4}).head == 0, "unknown numbers are clamped")
	_saves()
	print("RESULT head_probe fails=%d" % failures)
	get_tree().quit(failures)


## The climbers live in the progress vault since 0.3.180. Three ways in: a climbers.cfg from before (no mark), one that a
## build after the move has already brought over (marked), and a vault 0.3.180 itself wrote (no mark). All in a scratch folder.
func _saves() -> void:
	var Vault = Wardrobe.Vault
	var real = Vault.instance()
	var before: Array = []
	for i in 10:
		before.append({"head": i, "skin": i, "speedo": i, "effect": Wardrobe.EFFECTS[i], "belt": i % 2})
	var was := ["MOUSTACHE", "MOUSTACHE", "MOUSTACHE", "SHAR-PEI", "GREYHOUND", "DACHSHUND", "BOXER", "GOLDEN", "XOLO", "BORZOI"]
	for way in ["old file", "marked file", "0.3.180 vault"]:
		var dir := ProjectSettings.globalize_path("user://head_probe/")
		DirAccess.make_dir_recursive_absolute(dir)
		for f in DirAccess.get_files_at(dir):
			DirAccess.remove_absolute(dir + f)
		if way != "0.3.180 vault":
			var cfg := ConfigFile.new()
			cfg.set_value("wardrobe", "profiles", before.duplicate(true))
			cfg.set_value("wardrobe", "selected", 7)
			if way == "marked file":
				cfg.set_value("wardrobe", "heads", 1)
			cfg.save(dir + "climbers.cfg")
		var names := range(10).map(func(i): return Wardrobe.HEAD_NAMES[i]) if way == "marked file" else was
		for go in 3:  # (the second and third start find the mark and leave the numbers alone)
			Vault.live = Vault.new()
			check(Vault.live.open(dir, dir + "test.key"), way + ": the vault opens")
			if way == "0.3.180 vault" and go == 0:
				check(Vault.live.save_section("wardrobe", "", {"profiles": before.duplicate(true), "selected": 7}), "written as 0.3.180 did")
			Wardrobe.load_profiles()
			check(Wardrobe.profiles.size() == 10 and Wardrobe.selected == 7, "%s: all ten climbers, the same one chosen, start %d" % [way, go])
			for i in mini(10, Wardrobe.profiles.size()):
				var p: Dictionary = Wardrobe.profiles[i]
				check(Wardrobe.HEAD_NAMES[p.head] == names[i], "%s: climber %d keeps its head, start %d" % [way, i, go], Wardrobe.HEAD_NAMES[p.head])
				for field in ["skin", "speedo", "effect", "belt"]:
					check(p[field] == before[i][field], "%s: climber %d keeps its %s" % [way, i, field], p[field])
			check(Vault.live.data.wardrobe.get("heads", -1) == Wardrobe.HEAD_MOVES.size(), "%s: marked, start %d" % [way, go])
			if go == 1:
				check(Wardrobe.save(), "saved again in the new list")
	# An odd save: no head at all, a number past the old list, and something that is not a climber.
	Vault.live.save_section("wardrobe", "", {"profiles": [{"skin": 3}, {"head": 999, "skin": 4}, 5]})
	Wardrobe.load_profiles()
	check(Wardrobe.profiles[0].head == 0 and Wardrobe.profiles[0].skin == 3, "no head: his own")
	check(Wardrobe.HEAD_NAMES[Wardrobe.profiles[1].head] == "BORZOI" and Wardrobe.profiles[1].skin == 4, "past the list: the last, as before")
	check(Wardrobe.profiles.size() == 3, "nothing dropped")
	Vault.live.save_section("wardrobe", "", {})
	Wardrobe.load_profiles()
	check(Wardrobe.profiles.size() == 1 and Wardrobe.profiles[0].head == 0, "no save: one climber, his own head")
	Vault.live = real
	Wardrobe.load_profiles()
