extends Node
## THE TORN-BODY GUARD at the altar's turning cross (note 219, the CODE-ZONES thread of the 11-28 change pass).
## A limp climber is held into the 5.10 cross's hub corner (its chest pulled hard at the hub) while the cross
## turns, from a spread of angles and body turns, a hundred runs. A run is TORN if any joint stays open past
## Climber.TORN_GAP for longer than the guard's own TORN_S and 3 ticks, or is left open at the end.
##   gdl.sh 600 --headless --path . res://tests/peak_torn_probe.tscn [-- --runs=100 --noguard --hold=2.5]
const ClimberScript := preload("res://climber/climber.gd")
const Drivers := preload("res://climber/drivers.gd")
const CROSS := "altar_cross"


func _ready() -> void:
	var runs := 100
	var guard := true
	var hold_s := 2.5
	var pull_n := 2400.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--runs="):
			runs = int(a.get_slice("=", 1))
		if a == "--noguard":
			guard = false
		if a.begins_with("--hold="):
			hold_s = float(a.get_slice("=", 1))
		if a.begins_with("--pull="):
			pull_n = float(a.get_slice("=", 1))
	var world := Node3D.new()
	add_child(world)
	var pk := Peak.new()
	world.add_child(pk)
	pk.setup(null)
	pk.begin()
	pk.dev_warp = true
	var hz := Engine.physics_ticks_per_second
	for i in 4:
		await get_tree().physics_frame
	var torn_runs := 0
	var guard_fired := 0
	var worst_streak := 0
	var worst_gap := 0.0
	var knocked := 0
	var seed_rng := RandomNumberGenerator.new()
	seed_rng.seed = 219
	var straddled := 0
	for run in runs:
		# four kinds of run, in turn: 0 limp in the hub's corner; 1 the same with a hand or foot caught on the
		# cross and the chest held hard where it is; 2 limp ACROSS an arm as it comes (the body on one face, the hips and legs in its path: the tear
		# itself, a joint strung across the arm); 3 across an arm with a grip that never lets go
		var kind := run % 4
		var hub_local := Vector2(-318.0, 474.4)
		var cross: Node3D = pk.things.movers[CROSS].nodes[0]
		var hub_w: Vector3 = cross.global_position
		var ang := seed_rng.randf() * TAU
		var turn := seed_rng.randf_range(-PI, PI)
		var dist := seed_rng.randf_range(1.25, 2.4)
		var chest_at := hub_local + Vector2.from_angle(ang) * dist
		if kind >= 2:
			straddled += 1  # (kind 3's grip: below)
			var spoke := cross.global_rotation.z + float(seed_rng.randi() % 4) * PI * 0.5
			var side := 1.0 if seed_rng.randf() < 0.5 else -1.0
			var normal := Vector2.from_angle(spoke + PI * 0.5) * side
			chest_at = hub_local + Vector2.from_angle(spoke) * seed_rng.randf_range(1.4, 4.2) + normal * 0.6
			turn = normal.angle() - PI * 0.5 + seed_rng.randf_range(-0.5, 0.5)  # head away from the arm, legs across it
		var c: Climber = ClimberScript.new()
		c.climber_id = 700 + run
		add_child(c)
		c.build(pk.world_of(Vector2.ZERO), world, null)
		c.driver = Drivers.ScriptDriver.new()
		pk.on_player(c, true)
		c.release_all()
		if kind % 2 == 0:
			for l in c.limbs:
				l.regrip = 99.0
		# the whole body turned about its chest and set with its chest on chest_at
		var piv := Climber.pos2(c.bodies["chest"])
		var to := pk.world_of(chest_at)
		var p := c.pose()
		for k in range(0, p.size(), 3):
			var r := (Vector2(p[k], p[k + 1]) - piv).rotated(turn) + to
			p[k] = r.x
			p[k + 1] = r.y
			p[k + 2] += turn
		c.apply_pose(p)
		var pin: Vector3 = (c.bodies["chest"] as RigidBody3D).global_position
		var end_i := (run / 4) % 4
		var end_local: Vector3 = cross.global_transform.affine_inverse() * (c.bodies[c.limbs[end_i].def.end] as RigidBody3D).global_position
		if kind == 1:
			c.attach(end_i, cross)
		var streak := 0
		var run_streak := 0
		var run_gap := 0.0
		var was_ko := false
		for i in int(hold_s * hz):
			pk.tick(1.0 / hz)
			if not guard:
				c.torn_guard = false
			var chest: RigidBody3D = c.bodies["chest"]
			if kind == 3 and c.torn_count == 0:
				# A GRIP THAT NEVER LETS GO (the worst case, past what any real hold does: a knock-out frees a
				# real one): the hand or foot is carried round with the cross, pinched (set where the arm takes it), and the chest
				# held where it was, until the guard has had to act once
				var hb: RigidBody3D = c.bodies[c.limbs[end_i].def.end]
				var hto := cross.global_transform * end_local
				hb.global_position = Vector3(hto.x, hto.y, 0.0)  # (moved like a pinch: no force can hold it back)
				hb.linear_velocity = Vector3.ZERO
				Climber.sync_server(hb)
				var cerr := pin - chest.global_position
				cerr.z = 0.0
				chest.apply_central_force(cerr * 30000.0 - chest.linear_velocity * 600.0)
			elif kind == 1:
				# held HARD where it was put (a stiff spring on the chest) while the cross carries the caught
				# hand or foot round: the joints are pulled the cross's way and the chest's
				var err := pin - chest.global_position
				err.z = 0.0
				chest.apply_central_force(err * 30000.0 - chest.linear_velocity * 600.0)
			else:
				var pull := (hub_w - chest.global_position)
				pull.z = 0.0
				chest.apply_central_force(pull.normalized() * pull_n)  # held into the corner
			await get_tree().physics_frame
			var g := c.worst_joint_gap()
			run_gap = maxf(run_gap, g)
			if g > Climber.TORN_GAP:
				streak += 1
				run_streak = maxi(run_streak, streak)
			else:
				streak = 0
			was_ko = was_ko or c.knockout_left > 0.0
			if OS.get_cmdline_user_args().has("--debug") and i % 60 == 0:
				var hn: Node3D = pk.things.movers[CROSS].nodes[0]
				print("  run %d t %.1f: chest %s hub %s rot %.1f deg, gap %.2f, ko %s, holds %s" % [run, i / float(hz), chest.global_position, hn.global_position, rad_to_deg(hn.global_rotation.z), g, c.knockout_left > 0.0, [c.limbs[0].grab_other != null, c.limbs[1].grab_other != null, c.limbs[2].grab_other != null, c.limbs[3].grab_other != null]])
		var end_gap := c.worst_joint_gap()
		var torn := run_streak > int(Climber.TORN_S * Engine.physics_ticks_per_second) + 3 or end_gap > Climber.TORN_GAP
		if torn:
			torn_runs += 1
			print("TORN run %d (kind %d): angle %.0f deg, %.2f m out; open %d ticks running, worst %.2f m (%s), at the end %.2f m" % [run, kind, rad_to_deg(ang), dist, run_streak, run_gap, c.last_worst_gap_joint, end_gap])
		if c.torn_count > 0:
			guard_fired += 1
		if was_ko:
			knocked += 1
		worst_streak = maxi(worst_streak, run_streak)
		worst_gap = maxf(worst_gap, run_gap)
		c.remove()
		for i in 3:
			pk.tick(1.0 / hz)
			await get_tree().physics_frame
	print("TORN PROBE (%s, pull %.0f N): %d runs held into the cross's hub corner for %.1f s (%d of them across an arm): torn %d; the guard put the body back together in %d; knocked out in %d; longest open streak %d ticks, widest joint %.2f m -> %s" % [
		"guard on" if guard else "guard OFF", pull_n, runs, hold_s, straddled, torn_runs, guard_fired, knocked, worst_streak, worst_gap,
		"PASS (never torn)" if torn_runs == 0 else "FAIL"])
	get_tree().quit()
