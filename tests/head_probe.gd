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


func _saves() -> void:
	var path: String = Wardrobe.SavePaths.settings("climbers.cfg")
	var backup := FileAccess.get_file_as_bytes(path) if FileAccess.file_exists(path) else PackedByteArray()
	var had := FileAccess.file_exists(path)
	# As 0.3.179 wrote it: ten heads, no mark. One climber per head, each with its own skin, speedo, effect and belt.
	var before: Array = []
	for i in 10:
		before.append({"head": i, "skin": i, "speedo": i, "effect": Wardrobe.EFFECTS[i], "belt": i % 2})
	var cfg := ConfigFile.new()
	cfg.set_value("wardrobe", "profiles", before.duplicate(true))
	cfg.set_value("wardrobe", "selected", 7)
	cfg.set_value("other", "kept", "yes")
	cfg.save(path)
	var was := ["MOUSTACHE", "MOUSTACHE", "MOUSTACHE", "SHAR-PEI", "GREYHOUND", "DACHSHUND", "BOXER", "GOLDEN", "XOLO", "BORZOI"]
	for go in 3:  # (the second and third start find the mark and leave the numbers alone)
		Wardrobe.load_profiles()
		check(Wardrobe.profiles.size() == 10 and Wardrobe.selected == 7, "all ten climbers, the same one chosen, start %d" % go)
		for i in mini(10, Wardrobe.profiles.size()):
			var p: Dictionary = Wardrobe.profiles[i]
			check(Wardrobe.HEAD_NAMES[p.head] == was[i], "climber %d keeps its head, start %d" % [i, go], Wardrobe.HEAD_NAMES[p.head])
			for field in ["skin", "speedo", "effect", "belt"]:
				check(p[field] == before[i][field], "climber %d keeps its %s" % [i, field], p[field])
		var file := ConfigFile.new()
		file.load(path)
		check(file.get_value("wardrobe", "heads", -1) == Wardrobe.HEAD_MOVES.size(), "the file is marked, start %d" % go)
		if go < 2:
			check(file.get_value("other", "kept", "") == "yes", "the rest of the file is untouched, start %d" % go)
		if go == 1:
			check(Wardrobe.save(), "saved again in the new list")
	# An odd save: no head at all, a number past the old list, and something that is not a climber.
	cfg = ConfigFile.new()
	cfg.set_value("wardrobe", "profiles", [{"skin": 3}, {"head": 999, "skin": 4}, 5])
	cfg.save(path)
	Wardrobe.load_profiles()
	check(Wardrobe.profiles[0].head == 0 and Wardrobe.profiles[0].skin == 3, "no head: his own")
	check(Wardrobe.HEAD_NAMES[Wardrobe.profiles[1].head] == "BORZOI" and Wardrobe.profiles[1].skin == 4, "past the list: the last, as before")
	check(Wardrobe.profiles.size() == 3, "nothing dropped")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	Wardrobe.load_profiles()
	check(Wardrobe.profiles.size() == 1 and Wardrobe.profiles[0].head == 0, "no save: one climber, his own head")
	if had:
		var f := FileAccess.open(path, FileAccess.WRITE)
		f.store_buffer(backup)
		f.close()
	Wardrobe.load_profiles()
