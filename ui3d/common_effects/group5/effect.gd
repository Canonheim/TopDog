extends RefCounted
## THE PEAK'S BURSTS (Parker 12-24: "add unlocks for getting to each area in the solo mode, so like if you get to the
## frog oasis, you unlock a frog burst lock in"): one for each area, made of the place's own things. The pieces and
## data.gd are baked by tools/make_area_bursts.py; core/peak_unlocks.gd says who has earned which.
## docs/LOCK_IN_EFFECTS.md: every third of the screen gets the same pieces, its lanes and heights are shared out before
## the jitter, and all the randomness is this burst's own.
const Launch = preload("res://ui3d/common_effects/launch_frame.gd")
const DATA = preload("res://ui3d/common_effects/group5/data.gd")
const RESOURCE_TYPE := "PackedScene"
const LIFE := 2.9
static var cached := {}


static func variant_path(effect: String, index: int) -> String:
	return "res://ui3d/common_effects/group5/models/%s_%d.glb" % [effect, index]


static func has_variant(effect: String, index: int) -> bool:
	return cached.has("%s_%d" % [effect, index])


static func prepare_variant(effect: String, index: int) -> void:
	CelPass.one()
	if not has_variant(effect, index):
		install_variant(effect, index, load(variant_path(effect, index)))


static func install_variant(effect: String, index: int, scene: PackedScene) -> void:
	CelPass.one()
	if has_variant(effect, index):
		return
	var instance := scene.instantiate()
	var found := instance.find_children("*", "MeshInstance3D", true, false)
	assert(found.size() == 1)
	cached["%s_%d" % [effect, index]] = (found[0] as MeshInstance3D).mesh
	instance.free()


static func effect_meshes(effect: String) -> Array:
	var out: Array = []
	for i in (DATA.EFFECTS[effect] as Array).size():
		if has_variant(effect, i):
			out.append(cached["%s_%d" % [effect, i]])
	return out


static func burst(camera: Node3D, effect: String) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var root := Node3D.new()
	root.name = effect + "Burst"
	camera.add_child(root)
	Launch.align(root, -.625)
	root.set_meta("burst_profile", "%s:%d" % [effect, rng.seed])
	var rows: Array = DATA.EFFECTS[effect]
	for third in 3:
		var deal: Array = []
		for variant in rows.size():
			prepare_variant(effect, variant)
			for i in int(rows[variant][0]) / 3:
				deal.append(variant)
		for i in range(deal.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var swap = deal[i]
			deal[i] = deal[j]
			deal[j] = swap
		var n := deal.size()
		var high := rng.randi_range(0, n - 1)
		for i in n:
			var variant: int = deal[i]
			var piece := Flight.new()
			root.add_child(piece)
			var model := MeshInstance3D.new()
			model.mesh = cached["%s_%d" % [effect, variant]]
			model.material_override = CelPass.one()
			model.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			piece.add_child(model)
			piece.set_meta("variant", variant)
			piece.set_meta("coverage_region", third)
			piece.position = Vector3(rng.randf_range(-.5, .5), rng.randf_range(-.9, -.35), -5.0 + rng.randf_range(-.25, .25))
			# Its lane across this third, and its height: a different share for every piece, then a little jitter.
			var across := (float(i) + rng.randf_range(.1, .9)) / n
			var up := (float((i * 5 + high) % n) + rng.randf_range(.1, .9)) / n
			var target := Vector2(-2.25 + 1.5 * (third + across), lerpf(-.5, 1.4, up))
			piece.gravity = rng.randf_range(2.4, 3.2)
			var t := rng.randf_range(.7, .9)
			var travel := (1.0 - exp(-DRAG * t)) / DRAG
			piece.velocity = Vector3((target.x - piece.position.x) / travel,
				(target.y - piece.position.y + (piece.gravity / DRAG) * (t - travel)) / travel, rng.randf_range(-.12, .12))
			if bool(rows[variant][2]):
				piece.rotation = Vector3(rng.randf_range(-.7, .7), rng.randf_range(-.8, .8), rng.randf_range(-PI, PI))
				piece.spin = Vector3(rng.randf_range(-1.8, 1.8), rng.randf_range(-2.0, 2.0), rng.randf_range(-3.0, 3.0))
			else:
				# It has a face or a right way up: thrown, it leans and sways, and keeps looking at you.
				piece.lean = Vector3(rng.randf_range(-.2, .1), rng.randf_range(-.5, .5), rng.randf_range(-.35, .35))
				piece.sway = rng.randf_range(.18, .38) * (1.0 if rng.randf() < .5 else -1.0)
				piece.beat = rng.randf_range(4.0, 6.5)
				piece.rotation = piece.lean
			piece.base_size = float(rows[variant][1]) * rng.randf_range(.88, 1.14)
			piece.scale = Vector3.ONE * piece.base_size
			piece.delay = rng.randf_range(0.0, .3)
			piece.hide()
	root.get_tree().create_timer(3.3).timeout.connect(root.queue_free)
	return root


const DRAG := .38


class Flight extends Node3D:
	var velocity := Vector3.ZERO
	var spin := Vector3.ZERO
	var lean := Vector3.ZERO
	var sway := 0.0  # not 0: it sways about its lean in place of tumbling
	var beat := 5.0
	var gravity := 3.0
	var delay := 0.0
	var age := 0.0
	var base_size := 1.0

	func _process(dt: float) -> void:
		if delay > 0.0:
			delay -= dt
			return
		show()
		age += dt
		velocity.y -= gravity * dt
		velocity *= exp(-.38 * dt)
		position += velocity * dt
		if sway != 0.0:
			rotation = lean + Vector3(0.0, sin(age * beat * .6) * sway, cos(age * beat) * sway)
		else:
			rotate_object_local(Vector3.RIGHT, spin.x * dt)
			rotate_object_local(Vector3.UP, spin.y * dt)
			rotate_object_local(Vector3.BACK, spin.z * dt)
		# It pops out of the burst, and shrinks away at the end.
		var pop := clampf(age / .12, 0.15, 1.0)
		scale = Vector3.ONE * base_size * pop * maxf(clampf((2.9 - age) / .25, 0.0, 1.0), .001)
		if age >= 2.9:
			queue_free()
