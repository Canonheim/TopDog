extends Node
## THE TEMPLE'S PROBES (the COURSE-a5 thread of the 12-05 change pass). One part per run:
##   gdl.sh 600 --headless --path . res://tests/peak_a5_probe.tscn -- --part=gears|roller|serpent|wayup|falls [--secs=20] [--only=NAME,NAME]
##   gears   (note 246) 5.4's time trial: asleep, the gears stand still with their teeth sunk; the lever drawn into its
##           notch wakes them (teeth out all round, turning); after the trial they sink and stop and the lever springs back.
##   roller  (note 248) 5.7's rolling gear: set rolling, let go half way: 8 s untouched it starts home, and gets there.
##   serpent (note 256) 5.8/5.9's "random" knock-outs: a limp and a live climber left at a spread of spots (the exit ledge, the
##           vertebrae and their gaps, under the rattles, the phantom blocks' mouths, the head's ledge) for --secs each;
##           every knock-out printed with the crunch's own record (peak_things.last_crunch) or the torn-body guard's count.
##   wayup   (Parker 12-30, the serpent's tail gone) six climbers at the exit ledge's end take vertebra 1's west side as it
##           comes down and ride it up.
##   cross   (note 258) 5.10 with no holds on the east wall: a climber hanging by one hand from an arm's head of the
##           turning cross, taken as it passes the bottom, rides it up past the east wall and reaches the other hand for
##           the exit sill as the head comes nearest it; caught, he lets go of the cross. Eight rides, each on a later arm.
##           Every knock-out on the way (the crunch with the wall, note 49) is printed.
##   fling   (note 258, Parker 12-09 "no knob: cross only") a limp let-go FLING off an arm's head onto the exit sill: hung
##           from a head taken at the bottom, let go when the arm reaches each angle from -40 to +45 degrees (5 apart);
##           LANDED if the body comes to rest on the sill. -- --rpm=X tries a faster cross (default today's 6.4).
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
		"wayup":
			await _wayup()
		"falls":
			await _falls()
		"cross":
			await _cross()
		"fling":
			await _fling()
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
	spots.append(["ledge end by vertebra 1", Vector2(-362.45, 455.05), 0.0])
	spots.append(["gap (exit ledge | vertebra 1)", Vector2(-361.95, 455.6), 0.0])
	spots.append(["on the gear, under vertebra 1", Vector2(-360.0, 455.0), 0.0])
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


# ---------------------------------------------------------------- the way up onto the serpent (12-30)
func _wayup() -> void:
	var v1: Dictionary = pk.things.movers["vertebra1"]
	var up := 0
	var kos := 0
	for run in 6:
		var c := _climber(Vector2(-362.55, 455.02))
		var d: Drivers.ScriptDriver = c.driver
		await _run(0.4 + 1.3 * run)
		var t0 := pk.clock
		var took := false
		var ko := false
		var top := -INF
		var hand := -1
		var near := INF
		var near_s := ""
		while pk.clock - t0 < 20.0:
			await _run(1.0 / hz)
			ko = ko or c.knockout_left > 0.0
			top = maxf(top, _local(c).y)
			var y1: float = float(v1.def.at[1]) + float(v1.offset.y)
			var side := Vector2(float(v1.def.at[0]) - 0.95, y1 - 0.45)
			if not took:
				if hand < 0:
					hand = 0 if pk.local_of(c.limb_end(0)).x > pk.local_of(c.limb_end(1)).x else 1
				var gap := pk.local_of(c.limb_end(hand)).distance_to(side)
				if gap < near:
					near = gap
					near_s = "hand %s for %s, chest %s" % [pk.local_of(c.limb_end(hand)), side, _local(c)]
				if side.y < 457.6:
					d.point_limb(hand, true, pk.world_of(side))
					if pk.local_of(c.limb_end(hand)).distance_to(side) < 0.16:
						d.set_limb(hand, false)
				took = c.limbs[hand].grab_other == v1.nodes[0]
		up += int(took and top > 459.5)
		kos += int(ko)
		print("WAYUP %d: took vertebra 1 %s, highest chest %.2f, knocked out %s, %.1f s; nearest %.2f (%s)" % [run, took, top, ko, pk.clock - t0, near, near_s])
		c.remove()
		await _run(0.2)
	print("WAYUP PROBE: %d of 6 rode up, %d knock-outs -> %s" % [up, kos, "PASS" if up == 6 and kos == 0 else "FAIL"])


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


# ---------------------------------------------------------------- note 258
func _cross() -> void:
	var m: Dictionary = pk.things.movers["altar_cross"]
	var hub: Vector2 = m.home
	var sill := Vector2(-312.3, 480.05)
	var made := 0
	var kos := 0
	for run in 8:
		# an arm passing the bottom (pointing straight down, within 3 degrees), a little later each run
		await _run(0.6 * run + 0.1)
		var k_down := -1
		while k_down < 0:
			await _run(1.0 / hz)
			for k in 4:
				var a := wrapf(float(m.angle) + k * PI * 0.5, -PI, PI)
				if absf(a + PI * 0.5) < deg_to_rad(3.0):
					k_down = k
		var head := hub + Vector2.from_angle(float(m.angle) + k_down * PI * 0.5) * 4.85
		var c := _climber(head + Vector2(-0.6, -2.0))
		var d: Drivers.ScriptDriver = c.driver
		var hand := 0 if c.limb_end(0).x > c.limb_end(1).x else 1
		var w := pk.world_of(head)
		var dd := w - c.limb_end(hand)
		var p := c.pose()
		for i in range(0, p.size(), 3):
			p[i] += dd.x
			p[i + 1] += dd.y
		c.apply_pose(p)
		for b: RigidBody3D in c.bodies.values():
			b.linear_velocity = Vector3.ZERO
		await get_tree().physics_frame
		c.attach(hand, m.nodes[0])
		d.clear()
		var free := 1 - hand
		var t0 := pk.clock
		var reached := false
		var pressed := false
		var ko := false
		var closest := INF
		var arm_at := 0.0
		while pk.clock - t0 < 6.0:
			await _run(1.0 / hz)
			var a := rad_to_deg(wrapf(float(m.angle) + k_down * PI * 0.5, -PI, PI))
			if c.knockout_left > 0.0 and not ko:
				ko = true
				kos += 1
				print("CROSS KO on ride %d, the arm at %.0f deg: crunch %s, torn %d" % [run, a, str(pk.things.last_crunch), c.torn_count])
			closest = minf(closest, pk.local_of(c.limb_end(free)).distance_to(sill))
			if not pressed and a > 10.0 and a < 80.0:
				d.point_limb(free, true, pk.world_of(sill))
				pressed = true
			if pressed and pk.local_of(c.limb_end(free)).distance_to(sill) < 0.34:
				d.set_limb(free, false)
			var g = c.limbs[free].grab_other
			if g != null and g != m.nodes[0] and pk.local_of(c.limb_end(free)).distance_to(sill) < 0.6:
				reached = true
				arm_at = a
				break
		var stays := false
		if reached:
			d.clear()
			c.release(hand)
			await _run(2.0)
			stays = c.limbs[free].grab_other != null and c.limbs[free].grab_other != m.nodes[0] and c.knockout_left <= 0.0
		if reached and stays:
			made += 1
		print("CROSS ride %d: %s%s; the free hand came within %.2f m of the sill's end; knocked out: %s" % [run,
			("caught the sill with the arm at %.0f deg" % arm_at) if reached else "MISSED the sill",
			(", let go of the cross and hangs from the sill" if stays else ", but lost it") if reached else "", closest, ko])
		c.remove()
		await _run(0.3)
	print("CROSS PROBE: %d of 8 rides reached the sill and held it; %d knock-outs -> %s" % [made, kos, "PASS" if made >= 6 and kos == 0 else "FAIL"])


# ---------------------------------------------------------------- note 258, the fling
func _fling() -> void:
	var m: Dictionary = pk.things.movers["altar_cross"]
	var rpm := float((m.mo as Dictionary).rpm)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--rpm="):
			rpm = float(a.get_slice("=", 1))
			(m.mo as Dictionary)["rpm"] = rpm
	var hub: Vector2 = m.home
	var landed: Array = []
	var lo_i := -8
	var hi_i := 10
	for a2 in OS.get_cmdline_user_args():
		if a2.begins_with("--angles="):
			lo_i = int(a2.get_slice("=", 1).get_slice(",", 0))
			hi_i = int(a2.get_slice("=", 1).get_slice(",", 1))
	for ang_i in range(lo_i, hi_i):
		var rel := 5.0 * ang_i
		# an arm at the bottom (within 4 degrees)
		var k_down := -1
		while k_down < 0:
			await _run(1.0 / hz)
			for k in 4:
				var a := wrapf(float(m.angle) + k * PI * 0.5, -PI, PI)
				if absf(a + PI * 0.5) < deg_to_rad(4.0):
					k_down = k
		var head := hub + Vector2.from_angle(float(m.angle) + k_down * PI * 0.5) * 4.85
		var c := _climber(head + Vector2(-0.6, -2.0), 0.0, true)
		var hand := 0 if c.limb_end(0).x > c.limb_end(1).x else 1
		var held_ok := true
		var dd := pk.world_of(head) - c.limb_end(hand)
		var p := c.pose()
		for i in range(0, p.size(), 3):
			p[i] += dd.x
			p[i + 1] += dd.y
		c.apply_pose(p)
		for b: RigidBody3D in c.bodies.values():
			b.linear_velocity = Vector3.ZERO
		await get_tree().physics_frame
		c.attach(hand, m.nodes[0])
		var t0 := pk.clock
		var ko := false
		while pk.clock - t0 < 8.0:
			await _run(1.0 / hz)
			ko = ko or c.knockout_left > 0.0
			var a := rad_to_deg(wrapf(float(m.angle) + k_down * PI * 0.5, -PI, PI))
			if a > rel and a < rel + 30.0:
				break
		var a_rel := rad_to_deg(wrapf(float(m.angle) + k_down * PI * 0.5, -PI, PI))
		var v := (c.bodies["chest"] as RigidBody3D).linear_velocity
		# let go as a player does: the holding hand's button pressed (a hand that isn't pressed stays stuck), held down
		(c.driver as Drivers.ScriptDriver).set_limb(hand, true, Vector2(0.0, 1.0))
		c.release(hand)
		for l in c.limbs:
			l.regrip = 99.0
		await _run(0.1)
		held_ok = c.limbs[hand].grab_other == null
		var top_y := -INF
		var t1 := pk.clock
		while pk.clock - t1 < 3.5:
			await _run(1.0 / hz)
			ko = ko or c.knockout_left > 0.0
			top_y = maxf(top_y, _local(c).y)
		var at := _local(c)
		var on_sill := at.x > -312.6 and at.y > 480.0 and at.y < 481.6
		var holding: Array = []
		for li in c.limbs.size():
			if c.limbs[li].grab_other != null:
				holding.append("%d:%s" % [li, str(c.limbs[li].grab_other.name) if c.limbs[li].grab_other is Node else "?"])
		if OS.get_cmdline_user_args().has("--debug"):
			print("FLING   held at the end: %s; state %s" % [str(holding), c.state])
		if on_sill:
			landed.append(rel)
		print("FLING rpm %.1f: let go at %.0f deg (the chest moving %.1f, %.1f m/s): the middle rose to %.2f and lies at %s -> %s%s" % [
			rpm, a_rel, v.x, v.y, top_y, at, "ON THE SILL" if on_sill else "missed", (" (knocked out)" if ko else "") + ("" if held_ok else " (THE HAND DID NOT LET GO)")])
		c.remove()
		await _run(0.2)
	print("FLING PROBE rpm %.1f: landed on the sill from %d of 18 let-go angles %s (each 5 degrees is %.2f s at this speed)" % [
		rpm, landed.size(), str(landed), 5.0 / (rpm * 6.0)])
