extends Node
## THE TEMPLE'S PROBES (the COURSE-a5 thread of the 12-05 change pass). One part per run:
##   gdl.sh 600 --headless --path . res://tests/peak_a5_probe.tscn -- --part=gears|roller|serpent|falls [--secs=20] [--only=NAME,NAME]
##   gears   (note 246) 5.4's time trial: asleep, the gears stand still with their teeth sunk; the lever drawn into its
##           notch wakes them (teeth out all round, turning); after the trial they sink and stop and the lever springs back.
##   roller  (note 248) 5.7's rolling gear: set rolling, let go half way: 8 s untouched it starts home, and gets there.
##   serpent (note 256) 5.8/5.9's "random" knock-outs: a limp and a live climber left at a spread of spots (the tail, the
##           vertebrae and their gaps, under the rattles, the phantom blocks' mouths, the head's ledge) for --secs each;
##           every knock-out printed with the crunch's own record (peak_things.last_crunch) or the torn-body guard's count.
##   falls   (note 290) twenty limp riders dropped down the great falls' shaft from across its width pass 5.11's censers
##           inside the clear band: none touches a censer (bowl, chain or tassel), nor the banner beam's end at 380 m.
const ClimberScript := preload("res://climber/climber.gd")
const Drivers := preload("res://climber/drivers.gd")

var pk: Peak
var world: Node3D
var hz := 60
var _id := 900


func _ready() -> void:
	hz = Engine.physics_ticks_per_second
	var part := "serpent"
	var secs := 20.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--part="):
			part = a.get_slice("=", 1)
		if a.begins_with("--secs="):
			secs = float(a.get_slice("=", 1))
	world = Node3D.new()
	add_child(world)
	pk = Peak.new()
	world.add_child(pk)
	pk.setup(null)
	pk.begin()
	pk.dev_warp = true
	for i in 4:
		await get_tree().physics_frame
	match part:
		"gears":
			await _gears()
		"roller":
			await _roller()
		"serpent":
			await _serpent(secs)
		"falls":
			await _falls()
	get_tree().quit()


func _run(s: float) -> void:
	for i in int(s * hz):
		pk.tick(1.0 / hz)
		await get_tree().physics_frame


## A climber stood with his feet at `feet`, turned `turn` radians about his chest; limp: he can't take hold.
func _climber(feet: Vector2, turn := 0.0, limp := false) -> Climber:
	_id += 1
	var c: Climber = ClimberScript.new()
	c.climber_id = _id
	add_child(c)
	c.build(pk.world_of(feet), world, null)
	c.driver = Drivers.ScriptDriver.new()
	pk.on_player(c, true)
	c.release_all()
	c.apply_pose(c.pose())
	if absf(turn) > 0.001:
		var piv := Climber.pos2(c.bodies["chest"])
		var p := c.pose()
		for k in range(0, p.size(), 3):
			var r := (Vector2(p[k], p[k + 1]) - piv).rotated(turn) + piv
			p[k] = r.x
			p[k + 1] = r.y
			p[k + 2] += turn
		c.apply_pose(p)
	for b: RigidBody3D in c.bodies.values():
		b.linear_velocity = Vector3.ZERO
		b.angular_velocity = Vector3.ZERO
	if limp:
		for l in c.limbs:
			l.regrip = 99.0
	return c


func _local(c: Climber, part := "chest") -> Vector2:
	return pk.local_of(Climber.pos2(c.bodies[part]))


# ---------------------------------------------------------------- note 246
func _gears() -> void:
	var lv: Dictionary = {}
	for l: Dictionary in pk.things.levers:
		if str(l.id) == "palanca_templo":
			lv = l
	var g1: Dictionary = pk.things.movers["gear1"]
	var c := _climber(Vector2(-362.0, 412.05))   # (on R3, so the area is awake)
	await _run(2.0)
	var a0 := float(g1.angle)
	await _run(3.0)
	var ext := func(m: Dictionary) -> float:
		var s := 0.0
		for tt: Dictionary in m.teeth:
			s += float(tt.ext)
		return s / float((m.teeth as Array).size())
	var solid := func(m: Dictionary) -> int:
		var n := 0
		for tt: Dictionary in m.teeth:
			n += 1 if bool(tt.solid) else 0
		return n
	var ok_sleep: bool = absf(float(g1.angle) - a0) < 0.001 and float(ext.call(g1)) < 0.01 and int(solid.call(g1)) == 0
	print("GEARS asleep: gear1 turned %.4f rad in 3 s, teeth out %.2f, solid %d of 12 -> %s" % [float(g1.angle) - a0, ext.call(g1), solid.call(g1), "ok" if ok_sleep else "FAIL"])
	# the pull: the lever drawn into its second notch, as _tick_levers does
	lv.ang = float(lv.pull)
	lv.thrown = true
	(pk.things.movers["templo_reloj"] as Dictionary)["pulled"] = true
	var t0 := pk.clock
	await _run(1.5)
	var a1 := float(g1.angle)
	await _run(3.0)
	var rpm := (float(g1.angle) - a1) / 3.0 * 60.0 / TAU
	var all_awake := true
	for gid in ["gear1", "gear2", "gear3", "gear4"]:
		var m: Dictionary = pk.things.movers[gid]
		all_awake = all_awake and float(ext.call(m)) > 0.99 and int(solid.call(m)) == 12 and not bool(m.get("asleep", true))
	var ok_wake: bool = all_awake and absf(rpm - 5.0) < 0.3 and bool(lv.thrown)
	print("GEARS pulled: after 4.5 s all four teeth out and solid: %s; gear1 at %.2f rpm; the lever in its notch: %s -> %s" % [all_awake, rpm, lv.thrown, "ok" if ok_wake else "FAIL"])
	# the trial runs out
	var trial := float(((pk.things.movers["templo_reloj"] as Dictionary).mo as Dictionary).reset)
	var woke_for := 0.0
	while pk.clock - t0 < trial + 6.0:
		await _run(0.25)
		if not bool(g1.get("asleep", true)):
			woke_for = pk.clock - t0
	var a2 := float(g1.angle)
	await _run(2.0)
	var ok_end: bool = absf(float(g1.angle) - a2) < 0.001 and float(ext.call(g1)) < 0.01 and int(solid.call(g1)) == 0 and not bool(lv.thrown)
	print("GEARS the trial (%.0f s): awake until %.1f s after the pull; then still (turned %.4f rad in 2 s), teeth out %.2f, the lever sprung back: %s -> %s" % [
		trial, woke_for, float(g1.angle) - a2, ext.call(g1), not bool(lv.thrown), "ok" if ok_end else "FAIL"])
	print("GEARS PROBE -> %s" % ("PASS" if ok_sleep and ok_wake and ok_end else "FAIL"))
	c.remove()


# ---------------------------------------------------------------- note 248
func _roller() -> void:
	var m: Dictionary = pk.things.movers["engranaje"]
	var c := _climber(Vector2(-311.2, 443.65))   # (on the east balcony, in the area)
	await _run(1.0)
	var total: float = (m.cum as PackedFloat32Array)[(m.cum as PackedFloat32Array).size() - 1]
	m.run = true
	m.v = 0.0
	m["touch_t"] = pk.clock
	# held while it rolls half way (the probe stands for the hand: touch_t kept fresh)
	while float(m.dist) < total * 0.5:
		m["touch_t"] = pk.clock
		await _run(0.1)
	var let_go := pk.clock
	var half := float(m.dist)
	var start_home := -1.0
	var was := half
	while pk.clock - let_go < 50.0:
		await _run(0.1)
		if start_home < 0.0 and float(m.dist) < was - 0.01:
			start_home = pk.clock - let_go
		was = float(m.dist)
		if start_home >= 0.0 and pk.things.mover_home("engranaje"):
			break
	var home := pk.things.mover_home("engranaje")
	var ok := start_home >= 7.9 and start_home <= 9.0 and home
	print("ROLLER let go %.1f m along (of %.1f): it started home %.2f s later and %s home at %.1f s -> %s" % [
		half, total, start_home, "is" if home else "is NOT", pk.clock - let_go, "PASS" if ok else "FAIL"])
	c.remove()


# ---------------------------------------------------------------- note 256
func _serpent(secs: float) -> void:
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://stages/peak/course/a5.json"))
	var serp: Array = []
	for mv: Dictionary in meta.movers:
		if str(mv.id).begins_with("vertebra"):
			serp.append(float(mv.at[0]))
	serp.sort()
	var spots: Array = []  # [name, feet, turn]
	spots.append(["tail top", Vector2(-363.8, 460.1), 0.0])
	spots.append(["tail gap (tail | vertebra 1)", Vector2(-362.22, 458.3), 0.0])
	for i in serp.size():
		spots.append(["vertebra %d top" % (i + 1), Vector2(float(serp[i]), 463.4), 0.0])
	for i in serp.size() - 1:
		spots.append(["across gap %d|%d" % [i + 1, i + 2], Vector2(float(serp[i]) + 1.0, 463.0), PI * 0.5])
	spots.append(["vertebra 9 | head ledge", Vector2(-343.9, 460.3), 0.0])
	spots.append(["seam 9 | head ledge, lying across", Vector2(-344.0, 460.5), PI * 0.5])
	for k in range(1, 6):
		var left := -340.0 + 1.7 * (k - 1)
		var top := 461.7 + 1.2 * k
		spots.append(["phantom %d mouth" % k, Vector2(left + 0.4, top - 1.15), 0.0])
		spots.append(["phantom %d top" % k, Vector2(left + 0.8, top + 0.05), 0.0])
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.get_slice("=", 1)
	var kos := 0
	var ran := 0
	for s: Array in spots:
		if only != "":
			var hit := false
			for o in only.split(","):
				hit = hit or str(s[0]).contains(o)
			if not hit:
				continue
		ran += 1
		for limp in [true, false]:
			var c := _climber(s[1], float(s[2]), limp)
			var t0 := pk.clock
			var was := false
			var n := 0
			var torn0 := c.torn_count
			pk.things.last_crunch = {}
			while pk.clock - t0 < secs:
				await _run(0.05)
				var now := c.knockout_left > 0.0
				if now and not was:
					n += 1
					kos += 1
					print("SERPENT KO at %s (%s), %.1f s in: chest at %s; crunch %s; torn %d" % [
						s[0], "limp" if limp else "live", pk.clock - t0, _local(c), str(pk.things.last_crunch), c.torn_count - torn0])
					pk.things.last_crunch = {}
				was = now
			print("SERPENT %s (%s): %d knock-outs in %.0f s, ends at %s" % [s[0], "limp" if limp else "live", n, secs, _local(c)])
			c.remove()
			await _run(0.2)
	print("SERPENT PROBE: %d knock-outs over %d runs (%d spots, limp and live)" % [kos, ran * 2, ran])


# ---------------------------------------------------------------- note 290
func _falls() -> void:
	var cz: Array = []
	for gid in ["sacrifice1", "sacrifice2"]:
		cz.append(pk.things.movers[gid])
	var band := Vector2(-300.6375, -299.4375)
	var bad := 0
	for i in 20:
		var x := lerpf(-302.0, -298.0, float(i) / 19.0)
		var c := _climber(Vector2(x, 540.0), randf_range(-PI, PI), true)
		for b: RigidBody3D in c.bodies.values():
			b.linear_velocity = Vector3(randf_range(-2.0, 2.0), -4.0, 0.0)
		var touch := ""
		var lo := INF
		var hi := -INF
		var beam := INF
		var t0 := pk.clock
		while pk.clock - t0 < 20.0:
			await _run(1.0 / hz)
			var cy := _local(c).y
			for pn: String in c.bodies:
				var p := _local(c, pn)
				if p.y < 494.0 and p.y > 477.0:
					lo = minf(lo, p.x)
					hi = maxf(hi, p.x)
					for m: Dictionary in cz:
						var q: Vector2 = (p - (m.home as Vector2) - (m.offset as Vector2)).rotated(-float(m.angle))
						for sh in (m.def as Dictionary).shapes:
							var poly := pk._pts(sh.pts)
							if Geometry2D.is_point_in_polygon(q, poly) or _dist_poly(q, poly) < 0.12:
								touch = "%s (%s at y %.1f)" % [m.id, pn, p.y]
				if p.y < 382.0 and p.y > 378.0:
					beam = minf(beam, maxf(0.0, p.x - (-300.9)) if p.x > -300.9 else 0.0)
			if cy < 372.0:
				break
		var ok := touch == "" and beam > 0.15
		if not ok:
			bad += 1
		print("FALLS rider %d from x %.2f: past the censers at x %.2f .. %.2f (band %.2f .. %.2f)%s; nearest the beam's end %.2f m; took %.1f s, last at %s -> %s" % [
			i, x, lo, hi, band.x, band.y, ("; TOUCHED " + touch) if touch != "" else "", beam, pk.clock - t0, _local(c), "ok" if ok else "BAD"])
		c.remove()
		await _run(0.2)
	print("FALLS PROBE: %d of 20 riders touched a censer or came within 0.15 m of the beam's end -> %s" % [bad, "PASS" if bad == 0 else "FAIL"])


func _dist_poly(q: Vector2, poly: PackedVector2Array) -> float:
	var d := INF
	for k in poly.size():
		var cp := Geometry2D.get_closest_point_to_segment(q, poly[k], poly[(k + 1) % poly.size()])
		d = minf(d, cp.distance_to(q))
	return d
