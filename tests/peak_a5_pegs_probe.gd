extends Node
## THE CRACKED PEGS (note 218, the COURSE-a5 thread of the 11-28 change pass): with the three who tried gone (Parker:
## "Cracked pegs only"), the top half of 5.10's peg wall is the five cracked pegs alone (y 473.6 to 478.8, x -312.72),
## each breaking a moment after it is touched and growing back later. Their times are read from the course
## (a5.json's solids, the brittle kind's hold in _meta.json) and from the game's own holds.
##   0. THE PACE: the same scripted climber hand over hand up the three sound pegs below (469.4 .. 472.2, 1.4 m apart,
##      unbreakable) from a settled hang: how long a brisk move takes when nothing breaks, against the cracked peg's time.
##      (The climber is driven as a player drives: press a hand, steer it round the room side of the holding hand to the
##      peg, let go on it and it plants. One driving style: a person's swing may be quicker; frames decide.)
##   1. THE BRISK CLIMB: a real climber hangs from the top sound peg (472.2) and goes hand over hand up the five and
##      onto the sill, each hand pointed at the next hold the moment the other has its peg. Every peg must be caught
##      before the one below it breaks: the margin printed is the time left on the peg you hang from when the next
##      is caught (negative: it broke under you first: that's the timing gap).
##   2. THE PAUSE: a climber hangs by one hand from each cracked peg and does nothing. The peg breaks and he falls:
##      where to, followed until he holds on or comes to rest (nothing pressed, his hands and feet plant on whatever they
##      touch, as a still player's do). Safe: he holds on to something, or rests lower with holdable stone in reach; not
##      on slick with nothing to take, not out of the world, not still thrown about after a minute.
##   -- --climb: the pace and the climb only; -- --verbose: every tenth of a second of each reach.
##   gdl.sh 600 --headless --path . res://tests/peak_a5_pegs_probe.tscn
const ClimberScript := preload("res://climber/climber.gd")
const Drivers := preload("res://climber/drivers.gd")
const WALL_X := -312.72
const SOUND_TOP := 472.2          # the top sound peg
const SILL := Vector2(-312.25, 480.05)  # the sill's top at its west end (5.10's last move)
const MOVE_MAX_S := 3.0           # a hand that hasn't caught its hold in this long has missed it
const FALL_MAX_S := 60.0
var VERBOSE := false  # (-- --verbose: every tenth of a second of each reach)

var pk: Peak
var world: Node3D
var hz := 60
var grips := {}  # kind -> true
var a5: Dictionary


func _ready() -> void:
	hz = Engine.physics_ticks_per_second
	VERBOSE = "--verbose" in OS.get_cmdline_user_args()
	var climb_only := "--climb" in OS.get_cmdline_user_args()
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://stages/peak/course/_meta.json"))
	a5 = JSON.parse_string(FileAccess.get_file_as_string("res://stages/peak/course/a5.json"))
	for k in meta.kinds:
		if bool(meta.kinds[k].get("grip", false)):
			grips[k] = true
	# The pegs as the course writes them.
	var pegs: Array = []  # [y middle, t, respawn]
	for s in a5.solids:
		if str(s.kind) != "brittle":
			continue
		var lo := Vector2(INF, INF)
		var hi := Vector2(-INF, -INF)
		for p in s.pts:
			lo = lo.min(Vector2(p[0], p[1]))
			hi = hi.max(Vector2(p[0], p[1]))
		if lo.x > WALL_X - 0.4 and hi.x < WALL_X + 0.4 and lo.y > 473.0 and hi.y < 480.0:
			var hold: Dictionary = s.get("hold", meta.kinds.brittle.hold)
			pegs.append([(lo.y + hi.y) * 0.5, float(hold.t), float(hold.get("respawn", 8.0))])
	if pegs.is_empty():
		print("PEGS the course has no cracked pegs any more (note 258, 12-08, took them out): nothing to measure")
		get_tree().quit(0)
		return
	pegs.sort_custom(func(a, b): return a[0] < b[0])
	var ys: Array = pegs.map(func(p): return p[0])
	print("PEGS %d cracked pegs at y %s; each breaks %.2f s after it is touched and grows back %.1f s later (a5.json, the brittle kind's hold)" % [pegs.size(), str(ys), pegs[0][1], pegs[0][2]])
	var gaps: Array = []
	var prev := SOUND_TOP
	for y in ys:
		gaps.append(snappedf(float(y) - prev, 0.01))
		prev = float(y)
	gaps.append(snappedf(SILL.y - prev, 0.01))
	print("PEGS the steps, sound peg to sill: %s m" % str(gaps))

	world = Node3D.new()
	add_child(world)
	pk = Peak.new()
	world.add_child(pk)
	pk.setup(null)
	pk.begin()
	pk.dev_warp = true
	for i in 4:
		await get_tree().physics_frame
	# The game's own holds for the pegs (what breaks in play), matched by place.
	var hs: Array = []
	for y in ys:
		var best = null
		for h: Dictionary in pk.things.holds:
			if str(h.area) == "a5" and str(h.type) == "crumble" and pk.things._hold_at(h).distance_to(Vector2(WALL_X, float(y))) < 0.3:
				best = h
		hs.append(best)
	var found := hs.filter(func(h): return h != null).size()
	var game_t := float((hs[0].def as Dictionary).t) if hs[0] != null else -1.0
	var game_back := float((hs[0].def as Dictionary).get("respawn", 8.0)) if hs[0] != null else -1.0
	print("PEGS the game's holds: %d of %d found; break %.2f s, back %.1f s" % [found, ys.size(), game_t, game_back])
	var ok_times := found == ys.size() and absf(game_t - float(pegs[0][1])) < 1e-3 and absf(game_back - float(pegs[0][2])) < 1e-3

	# ---- 0. THE PACE: the same hand over hand up the three sound pegs below (469.4, 470.8, 472.2: 1.4 m apart, they
	# never break), from a settled hang: how long a brisk move takes with nothing breaking.
	var pace := await _climb(469.4, [[Vector2(WALL_X, 470.8), null, "sound peg 470.8"], [Vector2(WALL_X, 472.2), null, "sound peg 472.2"]])
	await _run(1.0)
	# ---- 1. THE BRISK CLIMB
	var targets: Array = []
	for k in ys.size():
		targets.append([Vector2(WALL_X, float(ys[k])), hs[k], "peg %.1f" % float(ys[k])])
	targets.append([SILL, null, "the sill"])
	var climb := await _climb(SOUND_TOP, targets)
	var ok_climb: bool = climb.ok
	if climb_only:
		get_tree().quit()
		return
	# ---- 2. THE PAUSE (wait for every peg to grow back first)
	await _run(game_back + 1.0)
	var safe_n := 0
	for k in ys.size():
		var r := await _pause(float(ys[k]), hs[k])
		if r.safe:
			safe_n += 1
		await _run(game_back + 1.0)
	var pt: Array = pace.get("times", [])
	if not pt.is_empty():
		var slow := 0.0
		for v in pt:
			slow = maxf(slow, float(v))
		print("PEGS PACE a brisk move between sound pegs takes %s s (the slowest %.2f); a cracked peg gives %.2f s: %s" % [
			str(pt), slow, game_t, ("%.2f s to spare" % (game_t - slow)) if slow < game_t else ("%.2f s SHORT" % (slow - game_t))])
	print("PEGS VERDICT: times from the course %s; the brisk climb %s; a pause falls safely %d of %d -> %s" % [
		"true" if ok_times else "false", "true" if ok_climb else "false", safe_n, ys.size(),
		"PASS" if ok_times and ok_climb and safe_n == ys.size() else "FAIL"])
	get_tree().quit()


func _run(s: float) -> void:
	for i in int(s * hz):
		pk.tick(1.0 / hz)
		await get_tree().physics_frame


## A climber hanging from the hold at local point `at` by his east hand (the one nearer the wall: his body hangs west
## of it, in the room), put there and stuck to the body under it. Returns the climber; `hand_of` says which hand.
var hand_of := {}


func _hang(id: int, at: Vector2) -> Climber:
	var c: Climber = ClimberScript.new()
	c.climber_id = id
	add_child(c)
	c.build(pk.world_of(at + Vector2(-0.6, -2.0)), world, null)
	c.driver = Drivers.ScriptDriver.new()
	pk.on_player(c, true)
	c.release_all()
	c.apply_pose(c.pose())  # (ends the grow-in: until then every piece is heaped at the feet)
	var limb := 0 if c.limb_end(0).x > c.limb_end(1).x else 1
	hand_of[c] = limb
	var w := pk.world_of(at)
	var d := w - c.limb_end(limb)
	var p := c.pose()
	for k in range(0, p.size(), 3):
		p[k] += d.x
		p[k + 1] += d.y
	c.apply_pose(p)
	for b: RigidBody3D in c.bodies.values():
		b.linear_velocity = Vector3.ZERO
		b.angular_velocity = Vector3.ZERO
	await get_tree().physics_frame
	var q := PhysicsPointQueryParameters3D.new()
	q.position = Vector3(w.x, w.y, 0.0)
	q.collide_with_areas = false
	var hit: Array = world.get_world_3d().direct_space_state.intersect_point(q, 8)
	var names: Array = []
	for r in hit:
		names.append(str(r.collider))
		if climber_of_body(r.collider) == null and c.limbs[limb].grab_other == null:
			c.attach(limb, r.collider)
	(c.driver as Drivers.ScriptDriver).clear()  # (no limb pressed: a hand that isn't pressed stays stuck, the game's rule)
	print("PEGS hang at (%.2f, %.2f): under the hand %s; held %s" % [at.x, at.y, str(names), str(c.limbs[limb].grab_other)])
	return c


func climber_of_body(o: Object) -> Climber:
	return Climber.climber_of(o)


func _held(c: Climber, limb: int) -> Object:
	return c.limbs[limb].grab_other


func _climb(from_y: float, targets: Array) -> Dictionary:
	var c := await _hang(801 + int(from_y), Vector2(WALL_X, from_y))
	var d: Drivers.ScriptDriver = c.driver
	var hand: int = hand_of[c]  # the hand on the top hold
	await _run(1.2)  # (settle into a real hang from the sound peg: it never breaks)
	if _held(c, hand) == null:
		print("PEGS CLIMB could not hang from the sound peg at %.1f" % from_y)
		c.remove()
		return {"ok": false}
	var on_hold = null  # the cracked peg's hold we hang from (null: the sound peg)
	var t := 0.0
	var ok := true
	var worst := INF
	var times: Array = []
	for tg in targets:
		var free := 1 - hand
		var goal := pk.world_of(tg[0])
		# Press the free hand (it comes off what it held) and steer it round the room side of the hand that holds, as a
		# player would: straight up the wall it runs under the peg the other hand holds, and stops there.
		var here := c.limb_end(hand)
		var vias: Array = [Vector2(here.x - 0.55, here.y - 0.1), goal + Vector2(-0.45, -0.1)]
		var aim: Vector2 = vias.pop_front()
		d.point_limb(free, true, aim)
		var caught := -1.0
		var s := 0.0
		var gone_s := -1.0  # how far into the reach the peg under him broke
		var pressed := true
		var closest := INF
		while s < MOVE_MAX_S:
			pk.tick(1.0 / hz)
			await get_tree().physics_frame
			s += 1.0 / hz
			t += 1.0 / hz
			# Let go of the button the moment the hand is on the hold (it plants on what it touches); press it again
			# if it planted on something else.
			closest = minf(closest, c.limb_end(free).distance_to(goal))
			if VERBOSE and int(s * hz) % 6 == 0:
				print("PEGS   %.2f s: free hand %d at %s (aim %s, pressed %s, holds %s), the other at %s (holds %s), middle %s" % [s, free,
					str(pk.local_of(c.limb_end(free))), str(pk.local_of(aim)), pressed, str(_held(c, free) != null), str(pk.local_of(c.limb_end(hand))),
					str(_held(c, hand) != null), str(pk.local_of(c.centre_of_mass()))])
			if aim != goal and c.limb_end(free).distance_to(aim) < 0.3:
				aim = vias.pop_front() if not vias.is_empty() else goal
				if pressed:
					d.point_limb(free, true, aim)
			if pressed and c.limb_end(free).distance_to(goal) < 0.34:  # (on the hold: its middle is 0.2 m in from its face)
				d.set_limb(free, false)
				pressed = false
			var g = _held(c, free)
			if not pressed and g == null and c.limb_end(free).distance_to(goal) > 0.45:
				d.point_limb(free, true, goal)
				pressed = true
			if g != null:
				var gh = (g as Node).get_meta("peak_hold", null) if g is Node else null
				var right: bool = (gh != null and gh == tg[1]) if tg[1] != null else (gh == null and c.limb_end(free).distance_to(goal) < 0.5)
				if right:
					caught = s
					break
				elif not pressed:
					d.point_limb(free, true, goal)  # (stuck on the wrong thing: up again)
					pressed = true
			if gone_s < 0.0 and on_hold != null and float((on_hold as Dictionary).break_at) < 0.0:
				gone_s = s
			if _held(c, hand) == null and _held(c, free) == null:
				break  # nothing held: he's falling
		var left := INF
		if on_hold != null:
			var h: Dictionary = on_hold
			if float(h.break_at) >= 0.0:
				left = float(h.break_at) - pk.clock  # still whole: this long before it goes
			elif float(h.back_at) >= 0.0:
				left = float(h.back_at) - float((h.def as Dictionary).get("respawn", 8.0)) - pk.clock  # it broke this long ago (negative)
			else:
				left = INF  # never touched (can't be: the hand was on it)
		var line := "PEGS CLIMB to %s: " % tg[2]
		if caught < 0.0:
			line += "MISSED (not caught in %.1f s; the hand came within %.2f m of it, the arm %.2f m long%s)" % [s, closest, float(c.limbs[free].l1) + float(c.limbs[free].l2), ("; the peg under him broke %.2f s into the reach" % gone_s) if gone_s >= 0.0 else ""]
			ok = false
		else:
			line += "caught in %.2f s" % caught
			times.append(caught)
			if on_hold != null:
				line += ", the peg under it with %.2f s left" % left
				worst = minf(worst, left)
				if left <= 0.0:
					ok = false
		print(line)
		if caught < 0.0:
			break
		# Go on from the new hold (the lower hand comes off when it is pressed for the next one).
		d.clear()
		hand = free
		on_hold = tg[1]
	print("PEGS CLIMB from %.1f: %s in %.1f s; the moves %s s; the tightest margin %.2f s (a margin is the time left on the peg you hang from when the next hold is caught)" % [
		from_y, ("reached " + str(targets[-1][2])) if ok else "FAILED", t, str(times), worst if worst < INF else 0.0])
	c.remove()
	return {"ok": ok, "times": times}


func _pause(y: float, h) -> Dictionary:
	var c := await _hang(810 + int(y), Vector2(WALL_X, y))
	var d: Drivers.ScriptDriver = c.driver
	var hand: int = hand_of[c]
	var t := 0.0
	var held := 0.0
	var still := 0.0
	var how := "still moving"
	var broke := false
	var path: Array = []
	var next_log := 0.0
	while t < FALL_MAX_S:
		pk.tick(1.0 / hz)
		await get_tree().physics_frame
		t += 1.0 / hz
		if not broke and _held(c, hand) == null:
			broke = true  # (the peg broke; nothing pressed, his hands and feet plant on whatever they touch, as a still player's do)
			held = 0.0
		if t >= next_log:
			next_log += 5.0
			var q := pk.local_of(c.centre_of_mass())
			path.append("%ds (%.1f, %.1f) KO %.1f" % [int(t), q.x, q.y, c.knockout_left])
		if not broke:
			continue
		if c.touches_solid():
			held += 1.0 / hz
			if held > 1.5 and t > 2.0:
				how = "HOLDS ON"
				break
		else:
			held = 0.0
		if c.linear_speed() < 0.1:
			still += 1.0 / hz
		else:
			still = 0.0
		if still > 3.0:
			how = "AT REST"
			break
		if pk.out_of_world(c.centre_of_mass()):
			how = "LEFT THE WORLD"
			break
	var end := pk.local_of(c.centre_of_mass())
	var grip_d := _nearest_grip(end)
	var on: Array = []
	for i in c.limbs.size():
		var g = _held(c, i)
		if g != null:
			on.append(_what(g))
	# Safe: he holds on to something (a still player's hands plant on what they touch), or he came to rest lower with
	# stone in reach; not on slick with nothing to take, not out of the world, not still thrown about after a minute.
	var safe := not on.is_empty() or ((how == "HOLDS ON" or how == "AT REST") and end.y < y - 0.3 and grip_d < 1.3)
	print("PEGS PAUSE on the peg at %.1f: it broke %s; %s at (%.1f, %.1f) after %.1f s, %.1f m down, holding %s; the nearest holdable stone %.2f m off -> %s" % [
		y, "under him" if broke else "NEVER", how, end.x, end.y, t, y - end.y, str(on) if not on.is_empty() else "nothing", grip_d, "safe" if safe else "NOT SAFE"])
	print("PEGS     path: %s" % " > ".join(path))
	c.remove()
	for i in 4:
		pk.tick(1.0 / hz)
		await get_tree().physics_frame
	return {"safe": safe}


## What a hand or foot holds, by name: a mover's id, a hold's kind, or the solid's skin.
func _what(o: Object) -> String:
	for id in pk.things.movers:
		if o in (pk.things.movers[id].nodes as Array):
			return "the mover " + str(id)
	if o is Node and (o as Node).has_meta("peak_hold"):
		return "a %s hold" % str(((o as Node).get_meta("peak_hold") as Dictionary).get("kind", "?"))
	if o is Node and (o as Node).has_meta("peak_kind"):
		return "%s rock" % str((o as Node).get_meta("peak_kind"))
	return str(o)


## The distance from p to the nearest holdable solid of the temple's course (a5.json).
func _nearest_grip(p: Vector2) -> float:
	var best := INF
	for s in a5.solids:
		if not grips.has(str(s.kind)) or s.get("ghost", false):
			continue
		var pts := PackedVector2Array()
		for q in s.pts:
			pts.append(Vector2(q[0], q[1]))
		if Geometry2D.is_point_in_polygon(p, pts):
			return 0.0
		for i in pts.size():
			var a := pts[i]
			var b := pts[(i + 1) % pts.size()]
			best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)))
	return best
