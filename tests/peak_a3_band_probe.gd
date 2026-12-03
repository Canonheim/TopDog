extends "res://tests/peak_watch.gd"
## COURSE-a3, note 186 (the R8 wall's dark band): a shot of the corner by the well's wall, then rays cast from the
## camera through a grid of pixels against every drawn mesh near there (trimesh copies on a spare layer, back faces
## not hit, as the cel pass culls them). Prints, for each ray, what it meets first and second, so the band can be
## named from its pixels. Then shots with candidates hidden. Run windowed off screen with APPDATA at a scratch folder:
##   Godot_console.exe --path . --audio-driver Dummy --position 4000,3000 res://tests/peak_a3_band_probe.tscn -- --no-steam --out=DIR ##     --watch=band:X:Y:HALF[:CHALLENGE[:STANDX:STANDY[:HIDE+HIDE...]]]
## (HIDE: a deco's model, a card set CARDS_<area>, or Rock(<area>) / Slick_glass(<area>): the area's plain rock meshes)
const LAYER := 1 << 19


func _w_band(a: Array) -> void:
	pk.warp(str(a[3]) if a.size() > 3 else "3.9")
	await secs(3.0)
	if a.size() > 5:
		stand(Vector2(float(a[4]), float(a[5])))
		await secs(1.0)
	var at := Vector2(float(a[0]), float(a[1]))
	look(at, float(a[2]))
	await secs(2.0)
	await shot("band_as_is")
	# trimesh copies of every visible mesh near the corner
	var w := pk.world_of(at)
	var near := AABB(Vector3(w.x - 14.0, w.y - 9.0, -14.0), Vector3(28.0, 18.0, 18.0))
	var made := 0
	for n: Node in pk.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var box: AABB = mi.global_transform * mi.get_aabb()
		if not box.intersects(near):
			continue
		var sh := mi.mesh.create_trimesh_shape()
		if sh == null:
			continue
		var body := StaticBody3D.new()
		body.collision_layer = LAYER
		body.collision_mask = 0
		var cs := CollisionShape3D.new()
		cs.shape = sh
		body.add_child(cs)
		body.set_meta("src", _label(mi))
		pk.add_child(body)
		body.global_transform = mi.global_transform
		made += 1
	print("WATCH band: %d meshes copied" % made)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var cam: Camera3D = main.cam
	var space := cam.get_world_3d().direct_space_state
	for py in range(20, 720, 40):
		var row := []
		for px in range(20, 1280, 40):
			var o := cam.project_ray_origin(Vector2(px, py))
			var d := cam.project_ray_normal(Vector2(px, py))
			var ex: Array[RID] = []
			var hits := []
			for k in 2:
				var q := PhysicsRayQueryParameters3D.create(o, o + d * 300.0, LAYER, ex)
				q.hit_back_faces = false
				var r := space.intersect_ray(q)
				if r.is_empty():
					break
				hits.append("%s@%.2f" % [str((r.collider as Node).get_meta("src")), (r.position as Vector3).z])
				ex.append((r.collider as CollisionObject3D).get_rid())
			row.append("%d,%d=%s" % [px, py, " > ".join(hits)])
		print("WATCH band row %d: %s" % [py, " | ".join(row)])
	# candidates hidden, one at a time
	var wants: Array = ["gruta_columna_back_wall", "gruta_well_wall_west", "gruta_door_sill", "gruta_breach_back", "gruta_far_wall", "CARDS_st", "CARDS_a3"]
	if a.size() > 6:
		wants = Array(str(a[6]).split("+"))
	for want: String in wants:
		var hid: Array = []
		for n: Node in pk.find_children("*", "MeshInstance3D", true, false):
			var lab := _label(n as MeshInstance3D)
			if lab.begins_with(want) or (want.begins_with("CARDS_") and lab.begins_with("card:" + want.substr(6) + ":")):
				if (n as Node3D).visible:
					(n as Node3D).visible = false
					hid.append(n)
		await secs(0.4)
		await shot("band_hide_%s" % want.replace("(", "_").replace(")", ""))
		for n: Node3D in hid:
			n.visible = true


## A mesh's name for the print: the deco it belongs to (the node under its area's root), or card:AREA:z for a card.
func _label(mi: MeshInstance3D) -> String:
	var n: Node = mi
	while n.get_parent() != null and not str(n.get_parent().name).begins_with("Area_"):
		n = n.get_parent()
		if n == pk:
			return "peak:" + str(mi.name)
	var area := str(n.get_parent().name).substr(5) if n.get_parent() != null else "?"
	if n == mi and str(mi.name).begins_with("@"):
		var box: AABB = mi.global_transform * mi.get_aabb()
		return "card:%s:%.2f" % [area, box.end.z]
	return "%s(%s)" % [str(n.name), area]
