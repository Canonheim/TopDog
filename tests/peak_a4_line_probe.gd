extends "res://tests/peak_watch.gd"
## COURSE-a4, note 199 (the white line under the diving board's sill, beside the great cap, n199_great_cap_r2): COURSE-a3's
## method (tests/peak_a3_band_probe): every drawn mesh near the sill copied as a trimesh on a spare layer (the fitted kit's
## batched pieces too: each MultiMesh instance), then rays from the game camera aimed at world points just under the
## sill's front bottom edge (x -294 .. -290.5, y 363.25 .. 362.75, the play space's front z 1.2) and a little round them.
## Prints, for each ray, what it meets first and second. No shots, so it runs headless:
##   Godot_console.exe --headless --path . res://tests/peak_a4_line_probe.tscn -- --no-steam --watch=line
const LAYER := 1 << 19


func _w_line(_a: Array) -> void:
	pk.warp("4.10")
	await secs(3.0)
	look(Vector2(-289.5, 367.0), 5.4)
	await secs(2.0)
	var w := pk.world_of(Vector2(-292.0, 363.0))
	var near := AABB(Vector3(w.x - 8.0, w.y - 6.0, -14.0), Vector3(16.0, 12.0, 18.0))
	var made := 0
	for n: Node in pk.find_children("*", "", true, false):
		if n is MeshInstance3D:
			var mi := n as MeshInstance3D
			if mi.mesh == null or not mi.is_visible_in_tree():
				continue
			if not (mi.global_transform * mi.get_aabb()).intersects(near):
				continue
			made += _copy(mi.mesh, mi.global_transform, _label(mi))
		elif n is MultiMeshInstance3D:
			var mm := (n as MultiMeshInstance3D).multimesh
			if mm == null or mm.mesh == null or not (n as Node3D).is_visible_in_tree():
				continue
			for k in mm.instance_count:
				var xf: Transform3D = (n as Node3D).global_transform * mm.get_instance_transform(k)
				if not (xf * mm.mesh.get_aabb()).intersects(near):
					continue
				made += _copy(mm.mesh, xf, "multimesh:%s#%d" % [str(n.name), k])
	print("WATCH line: %d meshes copied" % made)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var cam: Camera3D = main.cam
	var space := cam.get_world_3d().direct_space_state
	for y in [363.35, 363.25, 363.15, 363.05, 362.95, 362.8]:
		var row := []
		for x in [-293.8, -293.3, -292.8, -292.3, -291.8, -291.3, -290.8]:
			var target := Vector3(pk.world_of(Vector2(x, y)).x, pk.world_of(Vector2(x, y)).y, 1.2)
			var o := cam.global_position
			var d := (target - o).normalized()
			var ex: Array[RID] = []
			var hits := []
			for k in 2:
				var q := PhysicsRayQueryParameters3D.create(o, o + d * 300.0, LAYER, ex)
				q.hit_back_faces = false
				var r := space.intersect_ray(q)
				if r.is_empty():
					break
				var lp := pk.local_of(Vector2((r.position as Vector3).x, (r.position as Vector3).y))
				hits.append("%s@(%.2f,%.2f,z%.2f)" % [str((r.collider as Node).get_meta("src")), lp.x, lp.y, (r.position as Vector3).z])
				ex.append((r.collider as CollisionObject3D).get_rid())
			row.append("%.1f=%s" % [x, " > ".join(hits)])
		print("WATCH line y %.2f: %s" % [y, " | ".join(row)])
	# every drawn piece whose box reaches the strip under the sill's front (x -294 .. -290.5, y 362.7 .. 363.5, z 0.3 .. 2)
	var w0 := pk.world_of(Vector2(-294.0, 362.7))
	var w1 := pk.world_of(Vector2(-290.5, 363.5))
	var strip := AABB(Vector3(w0.x, w0.y, 0.3), Vector3(w1.x - w0.x, w1.y - w0.y, 1.7))
	for n: Node in pk.find_children("*", "", true, false):
		if n is MeshInstance3D and (n as MeshInstance3D).mesh != null and (n as Node3D).is_visible_in_tree():
			var bx: AABB = (n as MeshInstance3D).global_transform * (n as MeshInstance3D).get_aabb()
			if bx.intersects(strip):
				var lo := pk.local_of(Vector2(bx.position.x, bx.position.y))
				var hi := pk.local_of(Vector2(bx.end.x, bx.end.y))
				print("WATCH strip mesh %s: x %.2f .. %.2f, y %.2f .. %.2f, z %.2f .. %.2f" % [_label(n as MeshInstance3D), lo.x, hi.x, lo.y, hi.y, bx.position.z, bx.end.z])
		elif n is MultiMeshInstance3D and (n as Node3D).is_visible_in_tree():
			var mm := (n as MultiMeshInstance3D).multimesh
			if mm == null or mm.mesh == null:
				continue
			for k in mm.instance_count:
				var bx2: AABB = (n as Node3D).global_transform * mm.get_instance_transform(k) * mm.mesh.get_aabb()
				if bx2.intersects(strip):
					var lo2 := pk.local_of(Vector2(bx2.position.x, bx2.position.y))
					var hi2 := pk.local_of(Vector2(bx2.end.x, bx2.end.y))
					print("WATCH strip multimesh %s/%s #%d: x %.2f .. %.2f, y %.2f .. %.2f, z %.2f .. %.2f" % [str(n.get_parent().name), str(n.name), k, lo2.x, hi2.x, lo2.y, hi2.y, bx2.position.z, bx2.end.z])
	print("WATCH line done")


func _copy(mesh: Mesh, xf: Transform3D, src: String) -> int:
	var sh := mesh.create_trimesh_shape()
	if sh == null:
		return 0
	var body := StaticBody3D.new()
	body.collision_layer = LAYER
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	cs.shape = sh
	body.add_child(cs)
	body.set_meta("src", src)
	pk.add_child(body)
	body.global_transform = xf
	return 1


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
	return "%s(%s)/%s" % [str(n.name), area, str(mi.name)]

## --watch=faces:X0:Y0:X1:Y1[:WARP]: every drawn triangle facing the camera (normal z > 0.5) with a corner or its middle inside
## x X0 .. X1, y Y0 .. Y1 (the course's metres) and z over 0.8, counted per mesh (merged area meshes included), with
## the band of z they lie in: names what draws a front face there (COURSE-a4, note 189's pocket top).
func _w_faces(a: Array) -> void:
	pk.warp(str(a[4]) if a.size() > 4 else "4.5")
	await secs(3.0)
	var x0 := float(a[0])
	var y0 := float(a[1])
	var x1 := float(a[2])
	var y1 := float(a[3])
	for n: Node in pk.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var xf := mi.global_transform
		var cnt := 0
		var zlo := INF
		var zhi := -INF
		var ylo := INF
		var yhi := -INF
		for si in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(si)
			var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var idx = arr[Mesh.ARRAY_INDEX]
			var tri := PackedInt32Array()
			if idx == null or (idx as PackedInt32Array).is_empty():
				for k in v.size():
					tri.append(k)
			else:
				tri = idx
			for t in range(0, tri.size() - 2, 3):
				var A := xf * v[tri[t]]
				var B := xf * v[tri[t + 1]]
				var C := xf * v[tri[t + 2]]
				var nz := (B - A).cross(C - A).normalized().z
				if absf(nz) < 0.5:
					continue
				var ok := false
				for P: Vector3 in [A, B, C, (A + B + C) / 3.0]:
					var lp := pk.local_of(Vector2(P.x, P.y))
					if lp.x >= x0 and lp.x <= x1 and lp.y >= y0 and lp.y <= y1 and P.z >= 0.8:
						ok = true
						break
				if ok:
					cnt += 1
					zlo = minf(zlo, minf(A.z, minf(B.z, C.z)))
					zhi = maxf(zhi, maxf(A.z, maxf(B.z, C.z)))
					var la := pk.local_of(Vector2(A.x, A.y))
					ylo = minf(ylo, la.y)
					yhi = maxf(yhi, la.y)
		if cnt > 0:
			print("WATCH faces %s: %d front tris, z %.3f .. %.3f, y %.2f .. %.2f" % [_label(mi), cnt, zlo, zhi, ylo, yhi])
	print("WATCH faces done")
