extends Node
## The speedos (core/speedos.gd): the table, the numbers, the cloth, and the closed door in the customise screen.
const Speedos = preload("res://core/speedos.gd")
const OLD_NAMES := ["Red", "Gold", "Blue", "Turquoise", "Pink", "Purple", "Green", "Orange", "Black", "White"]
const OLD_SUITS := ["f52236", "ffce28", "3264e8", "19c6bd", "ef398e", "8c47c7", "74bb35", "f58125", "252333", "f7f0dc"]
var failures := 0
var checks := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ", message)

func _ready() -> void:
	_cloth()
	_table()
	_door()
	await _menu()
	print("RESULT speedos: %d checks, %d fails" % [checks, failures])
	get_tree().quit(failures)

func _table() -> void:
	check(Speedos.DESIGNS.size() == 50, "Fifty designs")
	check(Speedos.FIRST == Wardrobe.SUITS.size() and Wardrobe.SUITS.size() == Wardrobe.SUIT_NAMES.size(), "The designs start right after the plain colours")
	check(Wardrobe.SUIT_NAMES.slice(0, 10) == OLD_NAMES and Wardrobe.SUITS.slice(0, 10) == OLD_SUITS, "The ten old colours keep their numbers")
	check(Wardrobe.SUIT_NAMES[Wardrobe.SUIT_YELLOW] == "Yellow", "Yellow is a plain colour")
	var ids := {}
	var names := {}
	for row in Speedos.DESIGNS:
		ids[row.id] = true
		names[row.name] = true
		check(row.unlock == "", row.id + " waits for Dan")
		check(str(row.id).is_valid_identifier() and Color.html_is_valid(row.base) and Color.html_is_valid(row.trim), row.id + " is well formed")
		check(Speedos.design(Speedos.number(row.id)) == row, row.id + " is found by its number")
	check(ids.size() == 50 and names.size() == 50, "Ids and names are all different")
	check(Speedos.DESIGNS[0].id == "classic_hearts" and ids.has(Speedos.GOLD_ID), "The hearts are first and the gold is there")
	var last := Speedos.FIRST + 49
	for n in last + 1:
		check(Wardrobe.clean({"speedo": n}).speedo == n, "Number %d is kept" % n)
	check(Wardrobe.clean({"speedo": -5}).speedo == 0 and Wardrobe.clean({"speedo": 9999}).speedo == last and Wardrobe.clean({}).speedo == 0, "Numbers off the ends are clamped")
	check(Net._clean_players([{"name": "T", "slot": 0, "appearance": {"speedo": last}}])[0].appearance.speedo == last, "A design goes through the online appearance")
	check((load(Speedos.SHEET) as TextureLayered).get_layers() == 50, "The sheet has a layer for each")

func _pelvis(root: Node) -> MeshInstance3D:
	return root.find_child("Pelvis", true, false)

## Every corner of every face where the model has it, to a hundredth of a millimetre. (Not bit for bit: the engine packs
## positions and normals again when any mesh is rebuilt, and has done for the plain colours all along.)
func _still(a: Array, own: Array) -> bool:
	var at: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var from: PackedInt32Array = own[Mesh.ARRAY_INDEX]
	if at.size() != from.size():
		return false
	for c in from.size():
		if (a[Mesh.ARRAY_VERTEX][at[c]] as Vector3).distance_to(own[Mesh.ARRAY_VERTEX][from[c]]) > 0.00001 or (a[Mesh.ARRAY_NORMAL][at[c]] as Vector3).distance_to(own[Mesh.ARRAY_NORMAL][from[c]]) > 0.001:
			return false
	return true

func _cloth() -> void:
	var body: Node3D = Wardrobe.CLIMBER.instantiate()
	add_child(body)
	CelPass.celify(body)
	var pelvis := _pelvis(body)
	var src := pelvis.mesh
	var own := src.surface_get_arrays(0)
	var classes: PackedInt32Array = Wardrobe._classes_of(src)[0]
	var skin_uv: Vector2 = AtlasPalette.swatch(Color(Wardrobe.SKINS[3])).uv
	for n in Speedos.FIRST:
		Wardrobe.apply(body, {"speedo": n, "skin": 3})
		var a := pelvis.mesh.surface_get_arrays(0)
		check(_still(a, own) and a[Mesh.ARRAY_VERTEX].size() == own[Mesh.ARRAY_VERTEX].size(), "Plain %d keeps the mesh" % n)
		check(a[Mesh.ARRAY_TEX_UV2] == null and pelvis.get_active_material(0) == CelPass.one(), "Plain %d wears the one material" % n)
		if n < 10:
			var suit: Dictionary = AtlasPalette.swatch(Color(OLD_SUITS[n]))
			var own_c := Wardrobe.CLIMBER_SUIT
			var shade_c := Wardrobe.CLIMBER_SUIT_SHADE
			var trim := AtlasPalette.matte_uv(Color(suit.color.r * shade_c.r / own_c.r, suit.color.g * shade_c.g / own_c.g, suit.color.b * shade_c.b / own_c.b))
			var same := true
			for v in classes.size():
				if classes[v] >= 2:
					same = same and (a[Mesh.ARRAY_TEX_UV][v] as Vector2).is_equal_approx(suit.uv if classes[v] == 2 else trim)
			check(same, "Plain %d is the same colour as before" % n)
	var sheet_mat: Material = null
	var first := Time.get_ticks_usec()
	Wardrobe.apply(body, {"speedo": Speedos.FIRST, "skin": 3})
	print("THE FIRST DESIGN WORN in %.1f ms (sheet, map and layout read)" % ((Time.get_ticks_usec() - first) / 1000.0))
	for i in 50:
		var id: String = Speedos.DESIGNS[i].id
		Wardrobe.apply(body, {"speedo": Speedos.FIRST + i, "skin": 3})
		var a := pelvis.mesh.surface_get_arrays(0)
		var at: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		var from: PackedInt32Array = own[Mesh.ARRAY_INDEX]
		var laid := true
		var skin := true
		for c in from.size():
			var v := at[c]
			var w := from[c]
			var uv2: Vector2 = a[Mesh.ARRAY_TEX_UV2][v]
			if classes[w] == 2:
				laid = laid and uv2.y > i and uv2.y < i + 1 and uv2.x > -0.6 and uv2.x < 1.6
			else:
				laid = laid and uv2.y < 0.0
				skin = skin and (classes[w] != 0 or (a[Mesh.ARRAY_TEX_UV][v] as Vector2).is_equal_approx(skin_uv))
		check(_still(a, own), id + ": every face where it was")
		check(laid, id + ": the cloth is laid out on the suit alone")
		check(skin, id + ": the skin keeps its colour")
		check(pelvis.mesh.get_surface_count() == src.get_surface_count(), id + ": no extra surface")
		check(pelvis.mesh.get_meta("lock_geometry_source", "") == src.resource_path, id + ": the geometry source is named")
		var m := pelvis.get_active_material(0)
		if id == Speedos.GOLD_ID:
			check(m != sheet_mat and m == Speedos.material(Speedos.DESIGNS[i]), "The gold has its own material")
		else:
			if sheet_mat == null:
				sheet_mat = m
			check(m == sheet_mat, id + " shares the one sheet material")
		var worn := pelvis.mesh
		CelPass.celify(body)
		Wardrobe.apply(body, {"speedo": Speedos.FIRST + i, "skin": 3})
		check(pelvis.mesh == worn and pelvis.get_active_material(0) == m, id + ": dressed again, the same shared look")
	check((body.find_child("Chest", true, false) as MeshInstance3D).get_active_material(0) == CelPass.one(), "The chest stays on the one material")
	Wardrobe.apply(body, {"speedo": 2, "skin": 3, "belt": 1})
	check(pelvis.get_active_material(0) == CelPass.one() and pelvis.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV2] == null, "Back to a plain colour, nothing is left")
	Wardrobe.apply(body, {"speedo": Speedos.FIRST, "skin": 3, "belt": 1})
	check(pelvis.get_children().any(func(n): return n.has_meta("champion_belt")), "The belt goes over a design")
	var t := Time.get_ticks_usec()
	var other: Node3D = Wardrobe.CLIMBER.instantiate()
	Wardrobe.apply(other, {"speedo": Speedos.FIRST + 5, "skin": 3})
	print("SECOND CLIMBER DRESSED in %.2f ms" % ((Time.get_ticks_usec() - t) / 1000.0))
	t = Time.get_ticks_usec()
	Wardrobe.apply(other, {"speedo": Speedos.FIRST + 5, "skin": 7})
	print("A NEW LOOK MADE in %.2f ms" % ((Time.get_ticks_usec() - t) / 1000.0))
	other.free()
	body.free()

func _door() -> void:
	var was := Wardrobe.profiles.duplicate(true)
	var sel: int = Wardrobe.selected
	check(Wardrobe.speedo_choices() == range(Speedos.FIRST), "Only the plain colours are offered")
	Wardrobe.profiles = [Wardrobe.clean({"speedo": Speedos.FIRST + 3})]
	Wardrobe.selected = 0
	check(Wardrobe.for_slot(0).speedo == 0, "A design that isn't open stays out of a match")
	Wardrobe.open_speedo(Speedos.DESIGNS[3].id)
	Wardrobe.open_speedo("no_such_speedo")
	check(Wardrobe.for_slot(0).speedo == Speedos.FIRST + 3 and Wardrobe.speedo_choices() == range(Speedos.FIRST) + [Speedos.FIRST + 3], "Opened, it is offered and worn")
	Wardrobe._open_speedos.clear()
	Wardrobe.profiles = was
	Wardrobe.selected = sel

func _menu() -> void:
	var path: String = Wardrobe.SavePaths.settings("climbers.cfg")
	var saved := FileAccess.get_file_as_bytes(path) if FileAccess.file_exists(path) else PackedByteArray()
	var was := Wardrobe.profiles.duplicate(true)
	var sel: int = Wardrobe.selected
	var main = load("res://game/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(1.0).timeout
	Wardrobe.profiles = [Wardrobe.clean({})]
	Wardrobe.selected = 0
	main.show_screen("customize")
	var editor: Control = main.screens.customize
	var row: Dictionary = editor.menu.items[3]
	check(row.options == Wardrobe.SUIT_NAMES, "The SPEEDO row shows the plain colours only")
	Wardrobe.open_speedo("leopard")
	editor._refresh()
	check(row.options.size() == Speedos.FIRST + 1 and row.options[-1] == "Leopard", "An opened design joins the row")
	row.on_change.call(Speedos.FIRST)
	check(Wardrobe.profiles[0].speedo == Speedos.number("leopard") and row.index == Speedos.FIRST, "Picked, it is worn by its number")
	check(_pelvis(editor.preview).mesh.has_meta("speedo_design"), "The figure beside the menu wears it")
	Wardrobe._open_speedos.clear()
	Wardrobe.profiles = was
	Wardrobe.selected = sel
	if saved.is_empty():
		DirAccess.remove_absolute(path)
	else:
		var f := FileAccess.open(path, FileAccess.WRITE)
		f.store_buffer(saved)
		f.close()
