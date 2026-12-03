extends "res://tests/peak_watch.gd"
## THE LIMP CLIMBER (a6 w4/w6 frames, 12-02): after a long stay at one spot (9-12 s, worst at 6.1 under the
## vent) the climber lay limp for the rest of the run, knockout 0, state LIVE. This stays at a challenge's
## start, then warps on, and says the climber's state each second. Headless:
##   Godot_console.exe --headless --path . --audio-driver Dummy res://tests/peak_limp_probe.tscn -- --no-steam --watch=limp:6.1:12:6.2
func _w_limp(a: Array) -> void:
	var first: String = a[0] if a.size() > 0 else "6.1"
	var stay: float = float(a[1]) if a.size() > 1 else 12.0
	var then: String = a[2] if a.size() > 2 else "6.2"
	print("WATCH limp warp ", pk.warp(first))
	for s in int(stay):
		await secs(1.0)
		_say("%s +%ds" % [first, s + 1])
	print("WATCH limp warp ", pk.warp(then))
	for s in 6:
		await secs(1.0)
		_say("%s +%ds" % [then, s + 1])


func _say(tag: String) -> void:
	var c := me()
	var ls := []
	for i in c.limbs.size():
		var l: Dictionary = c.limbs[i]
		ls.append("%s[held %s grab %s regrip %.2f]" % [str(l.def.end), l.held, str(l.grab_other.name) if l.grab_other != null and is_instance_valid(l.grab_other) else "-", float(l.regrip)])
	var com := c.centre_of_mass()
	var low := INF
	for b: RigidBody3D in c.bodies.values():
		low = minf(low, b.global_position.y)
	print("WATCH limp %s: state %d ko %.2f carried %s sinking %s attached %s touching %s active %d torn %d grav %.2f height %.2f v %.2f | %s" % [tag, c.state, c.knockout_left, c.carried, c.sinking, c.is_attached(), c._touching_solid(), c._active_limb, c.torn_count, c._gravity_scale, com.y - low, c.velocity().length(), " ".join(ls)])


## A warp puts the climber in the standing pose it is built in (Climber.standing_pose), never the pose it
## had: a fresh climber built beside the course must match it piece for piece. --watch=heap:6.1:6.2
func _w_heap(a: Array) -> void:
	var first: String = a[0] if a.size() > 0 else "6.1"
	var then: String = a[1] if a.size() > 1 else "6.2"
	pk.warp(first)
	await secs(2.0)
	var c := me()
	var fresh := Climber.new()
	fresh.climber_id = 990
	add_child(fresh)
	var feet := Vector2(c.spawn_at.x + 40.0, c.spawn_at.y)
	fresh.build(feet, c._root, null)
	var built := fresh.pose()
	var want := c.standing_pose(feet)
	var worst := 0.0
	for k in range(0, built.size(), 3):
		worst = maxf(worst, Vector2(built[k], built[k + 1]).distance_to(Vector2(want[k], want[k + 1])) + absf(built[k + 2] - want[k + 2]))
	fresh.remove()
	print("WATCH heap warp ", pk.warp(then))
	var right_away := 0.0
	var now := c.pose()
	var at := c.standing_pose(Vector2(now[0], now[1]) - Vector2(want[0], want[1]) + feet)
	for k in range(0, now.size(), 3):
		right_away = maxf(right_away, Vector2(now[k], now[k + 1]).distance_to(Vector2(at[k], at[k + 1])) + absf(now[k + 2] - at[k + 2]))
	await secs(3.0)
	_say("%s +3s" % then)
	var stuck := 0
	for i in [2, 3]:
		stuck += 1 if c.limbs[i].grab_other != null else 0
	print("WATCH heap: standing_pose against a fresh build %.4f; the warp's pose against standing %.4f; after 3 s %.2f m tall, %d feet stuck -> %s" % [worst, right_away, _height(), stuck, "PASS" if worst < 0.001 and right_away < 0.001 and stuck == 2 else "FAIL"])

func _height() -> float:
	var c := me()
	var hi := -INF
	var lo := INF
	for b: RigidBody3D in c.bodies.values():
		hi = maxf(hi, b.global_position.y)
		lo = minf(lo, b.global_position.y)
	return hi - lo
