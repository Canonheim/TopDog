extends Node
## THE BATTERIES. Run one headless, always with a timeout:
##   Godot_console.exe --headless --path . res://tests/battery.tscn -- --spike
## Flags: --spike (P1 physics gate; --part=NAME runs one part), --grab, --climb,
## --frozen, --tower, --scramble, --devices, --net. Each prints PASS/FAIL lines
## and "RESULT fails=N", then quits with exit code N (capped at 100).

const ClimberScript := preload("res://climber/climber.gd")
const Drivers := preload("res://climber/drivers.gd")
const Layout := preload("res://climber/body_layout.gd")

var fails := 0
var world: Node3D
var _next_id := 1


func t(label: String, ok: bool, extra = "") -> void:
	print(("PASS  " if ok else "FAIL  ") + label + ("" if str(extra) == "" else "  [%s]" % str(extra)))
	if not ok:
		fails += 1


func _ready() -> void:
	Game.grow_spawns = false  # batteries pose climbers the instant they spawn (--grow tests it)
	var args := OS.get_cmdline_user_args()
	world = Node3D.new()
	world.name = "World"
	add_child(world)
	var ran := false
	for a in args:
		if a.begins_with("--part="):
			continue
		var fn := "_run_" + a.trim_prefix("--")
		if has_method(fn):
			ran = true
			print("== ", a)
			var t0 := Time.get_ticks_msec()
			await call(fn)
			print("   (%s took %.1f s wall)" % [a, (Time.get_ticks_msec() - t0) / 1000.0])
			await _clear()
	if not ran:
		print("no battery named; flags: --spike [--part=NAME] --grab --climb --frozen --tower --scramble --devices --net")
	print("RESULT fails=", fails)
	get_tree().quit(mini(fails, 100))


func _clear() -> void:
	for c in get_children():
		if c is Climber:
			c.remove()
	for c in world.get_children():
		c.queue_free()
	await frames(2)


## Until `ready` says so, or `most` seconds of real time have gone (a message crosses in the network's own time: counted in
## physics frames, a busy PC ran them all before the message was even read).
func _until(ready: Callable, most := 2.0) -> void:
	var end := Time.get_ticks_msec() + int(most * 1000.0)
	while not ready.call() and Time.get_ticks_msec() < end:
		await get_tree().process_frame


func frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func seconds(s: float) -> void:
	await frames(int(s * Engine.physics_ticks_per_second))


func spawn(feet: Vector2) -> Climber:
	var c: Climber = ClimberScript.new()
	c.climber_id = _next_id
	_next_id += 1
	add_child(c)
	c.build(feet, world, null)
	c.driver = Drivers.ScriptDriver.new()
	return c


## `c`'s arm held straight out sideways, as the body is drawn: its hand leads and no other part of the arm
## is past it. An arm that holds a climber is solid to it, only the hand passes through (Parker 12-02), so
## a fixture that sets a hand on another climber reaches for it the way a player does, hand first, and
## never starts with a forearm inside the other body.
func arm_out(c: Climber, arm_id: String) -> void:
	var chest: RigidBody3D = c.bodies.chest
	var from := c._piece_rest_centre("chest")
	for ld in Climber.Layout.LIMBS:
		if ld.id != arm_id:
			continue
		for pname: String in [ld.up, ld.lo, ld.end]:
			var body: RigidBody3D = c.bodies[pname]
			var at := c._piece_rest_centre(pname) - from
			body.global_transform = Transform3D(Basis(Vector3.BACK, 0.0), chest.global_position + Vector3(at.x, at.y, 0.0))
			body.linear_velocity = Vector3.ZERO
			body.angular_velocity = Vector3.ZERO
			Climber.sync_server(body)


func static_box(centre: Vector2, half: Vector2) -> StaticBody3D:
	var sb := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var r := BoxShape3D.new()
	r.size = Vector3(half.x * 2.0, half.y * 2.0, 2.0)
	col.shape = r
	sb.add_child(col)
	sb.collision_layer = Climber.LAYER_WORLD
	sb.collision_mask = 0
	var mat := PhysicsMaterial.new()
	mat.friction = 1.0
	sb.physics_material_override = mat
	sb.position = Vector3(centre.x, centre.y, 0)
	world.add_child(sb)
	Climber.sync_server(sb)
	return sb


func move(sb: CollisionObject3D, p: Vector2) -> void:
	sb.global_position = Vector3(p.x, p.y, 0)
	Climber.sync_server(sb)


func ground() -> StaticBody3D:
	return static_box(Vector2(0, -0.5), Vector2(40, 0.5))


func bar_at(p: Vector2) -> StaticBody3D:
	return static_box(p, Vector2(0.04, 0.04))


func finite_body(c: Climber) -> bool:
	for b in c.bodies.values():
		var p: Vector3 = b.global_position
		if not (is_finite(p.x) and is_finite(p.y)) or b.linear_velocity.length() > 80.0 or absf(p.z) > 0.01:
			return false
	return true


func physics_ms() -> float:
	return Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0


# ================================================================ P1: --spike

const SPIKE_PARTS := ["signs", "limits", "hang", "fling", "limp", "tower", "eight", "chain"]


func _run_spike() -> void:
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--part="):
			only = a.get_slice("=", 1)
	for part in SPIKE_PARTS:
		if only != "" and part != only:
			continue
		var t0 := Time.get_ticks_msec()
		await call("_spike_" + part)
		print("      (%s took %.1f s wall)" % [part, (Time.get_ticks_msec() - t0) / 1000.0])
		await _clear()


func _pair() -> Array:
	var a := static_box(Vector2(0, 5), Vector2(0.05, 0.05))
	var b := RigidBody3D.new()
	var col := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(0.6, 0.1, 0.1)
	col.shape = bx
	b.add_child(col)
	b.gravity_scale = 0.0
	b.axis_lock_linear_z = true
	b.axis_lock_angular_x = true
	b.axis_lock_angular_y = true
	b.position = Vector3(0.3, 5, 0)
	world.add_child(b)
	Climber.sync_server(b)
	b.add_collision_exception_with(a)
	var rid := PhysicsServer3D.joint_create()
	PhysicsServer3D.joint_make_hinge(rid, a.get_rid(), Transform3D(Basis(), Vector3.ZERO), b.get_rid(), Transform3D(Basis(), Vector3(-0.3, 0, 0)))
	return [a, b, rid]


## The engine's hinge signs, pinned once: Climber.MOTOR_SIGN and LIMIT_FLIP.
func _spike_signs() -> void:
	var p := _pair()
	var b: RigidBody3D = p[1]
	var rid: RID = p[2]
	PhysicsServer3D.hinge_joint_set_flag(rid, PhysicsServer3D.HINGE_JOINT_FLAG_ENABLE_MOTOR, true)
	PhysicsServer3D.hinge_joint_set_param(rid, PhysicsServer3D.HINGE_JOINT_MOTOR_TARGET_VELOCITY, 2.0 * Climber.MOTOR_SIGN)
	PhysicsServer3D.hinge_joint_set_param(rid, PhysicsServer3D.HINGE_JOINT_MOTOR_MAX_IMPULSE, 10.0)
	await frames(30)
	var ang := rad_to_deg(Climber.angle_of(b))
	t("signs: a +2 rad/s motor (x MOTOR_SIGN) turns the child CCW", ang > 10.0 and ang < 60.0, "%.1f deg after 0.25 s" % ang)
	PhysicsServer3D.hinge_joint_set_flag(rid, PhysicsServer3D.HINGE_JOINT_FLAG_ENABLE_MOTOR, false)
	Climber.set_hinge_limits(rid, -10.0, 30.0)
	for i in 120:
		b.apply_torque(Vector3(0, 0, 3.0))
		await get_tree().physics_frame
	var up := rad_to_deg(Climber.angle_of(b))
	for i in 240:
		b.apply_torque(Vector3(0, 0, -3.0))
		await get_tree().physics_frame
	var lo := rad_to_deg(Climber.angle_of(b))
	t("signs: a CCW push stops at the upper limit (+30)", absf(up - 30.0) < 3.0, "%.1f" % up)
	t("signs: a CW push stops at the lower limit (-10)", absf(lo + 10.0) < 3.0, "%.1f" % lo)
	PhysicsServer3D.free_rid(rid)


## Limits hold: the forearm and head shoved hard past their ends while hanging.
func _spike_limits() -> void:
	var c := spawn(Vector2(1.0, 2.0))
	var bar := bar_at(c.limb_end(1))
	c.attach(1, bar)
	var worst := 0.0
	var fore: RigidBody3D = c.bodies["arm_l_lo"]
	var head: RigidBody3D = c.bodies["head"]
	for i in 240:
		var push := 1.0 if i < 120 else -1.0
		fore.apply_torque(Vector3(0, 0, push * fore.mass * 9.8 * 0.6))  # the arm's weight at reach, x2
		head.apply_torque(Vector3(0, 0, -push * head.mass * 9.8 * 0.4))
		await get_tree().physics_frame
		worst = maxf(worst, c.worst_limit_excess())
	t("limits: joint overshoot stays under 8 deg during a loaded hang", worst < 8.0, "worst %.1f deg" % worst)
	await frames(240)
	t("limits: spine and neck back inside their limits once let go", c.worst_limit_excess() < 1.0, "%.2f deg" % c.worst_limit_excess())


func _spike_hang() -> void:
	var c := spawn(Vector2(1.0, 2.0))
	var bar := bar_at(c.limb_end(0))
	c.attach(0, bar)
	var worst := 0.0
	var worst_at := 0
	var late := 0.0  # the last 20 s: after the drop from the spawn pose has settled
	for i in int(30.0 * Engine.physics_ticks_per_second):
		await get_tree().physics_frame
		var g := c.worst_joint_gap()
		if g > worst:
			worst = g
			worst_at = i
		if i > 10 * Engine.physics_ticks_per_second:
			late = maxf(late, g)
	t("hang: 30 s by one hand, joints stay under 2 cm", worst < 0.02, "worst %.4f m (%s) at tick %d, last 20 s %.4f m" % [worst, c.last_worst_gap_joint, worst_at, late])
	t("hang: the hand is still stuck", (c.limbs[0].grab_other != null))
	t("hang: the body settles under the bar (a stiff body is a slow pendulum)", c.linear_speed() < 0.25, "%.3f m/s" % c.linear_speed())
	t("hang: nothing left the plane", finite_body(c))


func _spike_fling() -> void:
	var worst := 0.0
	var worst_lim := 0.0
	var max_speed := 0.0
	var bad := 0
	var flown := 0
	for trial in 20:
		var c := spawn(Vector2(0, 3.0))
		var bar := bar_at(c.limb_end(0))
		c.attach(0, bar)
		var d: Drivers.ScriptDriver = c.driver
		var dir0 := float(trial) * 0.7
		# Pump the swing: sweep the stick round the clock at full push for 1.8 s.
		# Hand 0 is the anchor (never held). The other three are dragged hard out to
		# one side and up (a different side each trial): the body swings out on the
		# anchor arm. Then the anchor lets go: a fling, the reference game's way.
		var side := Vector2.from_angle(dir0).normalized()
		side.y = absf(side.y) * 0.6 + 0.3
		for i in int(1.0 * Engine.physics_ticks_per_second):
			for limb in [1, 2, 3]:
				d.point_limb(limb, true, c.limb_root(limb) + side.normalized() * 2.5)
			await get_tree().physics_frame
			worst = maxf(worst, c.worst_joint_gap())
			worst_lim = maxf(worst_lim, c.worst_limit_excess())
		var before := c.centre_of_mass()
		d.clear()
		c.release(0)
		for i in int(1.2 * Engine.physics_ticks_per_second):
			await get_tree().physics_frame
			worst = maxf(worst, c.worst_joint_gap())
			max_speed = maxf(max_speed, c.linear_speed())
		if c.centre_of_mass().distance_to(before) > 0.5:
			flown += 1
		if not finite_body(c):
			bad += 1
		c.remove()
		bar.queue_free()
		await frames(1)
	t("fling: 20 hard drags and releases, no joint opens past 8 cm", worst < 0.08, "worst %.4f m" % worst)
	t("fling: joint limits hold under hard drags (under 40 deg over)", worst_lim < 40.0, "worst %.1f deg" % worst_lim)
	t("fling: nothing explodes (finite, in the plane, under 40 m/s)", bad == 0 and max_speed < 40.0, "bad %d, top %.1f m/s" % [bad, max_speed])
	t("fling: the swings actually fling (half travel > 0.5 m)", flown >= 10, "%d/20" % flown)


func _spike_limp() -> void:
	var c := spawn(Vector2(0, 6.0))
	var d: Drivers.ScriptDriver = c.driver
	for i in [0, 2, 3]:
		d.set_limb(i, true, Vector2.UP, 1.0)
	await frames(3)
	var any_drive := false
	for l in c.limbs:
		any_drive = any_drive or l.driving
	t("limp: held limbs don't drive while loose in the air", not any_drive and not c.is_attached())
	bar_at(c.limb_end(1))  # the unheld right hand touches a bar
	await frames(3)
	t("limp: an unheld hand touching a bar sticks by itself", (c.limbs[1].grab_other != null))
	await frames(1)
	t("limp: simultaneous presses select exactly one limb", c.limbs[0].driving and not c.limbs[2].held and not c.limbs[3].held)
	d.set_limb(2, false)
	await frames(2)
	d.set_limb(2, true)
	await frames(2)
	t("limp: a new press takes over and preserves the passive grip", c.limbs[2].driving and not c.limbs[0].held and (c.limbs[1].grab_other != null))
	var next_bar := bar_at(c.limb_end(0))
	await frames(4)
	t("limp: the deselected hand catches on contact despite its button staying down", c.limbs[0].grab_other == next_bar)
	d.set_limb(2, false)
	await frames(2)
	t("limp: releasing the selection hands control back to the older hand still held (the press stack)", c.limbs[0].held and not (c.limbs[0].grab_other != null) and c.active_limb() == 0)
	next_bar.queue_free()
	d.set_limb(0, false)  # let go of the other buttons: only the stuck hand's press is new
	d.set_limb(3, false)
	await frames(2)  # the bar is gone before anything can catch it again
	c.release(0)
	d.set_limb(1, true, Vector2.UP, 1.0)
	await frames(2)
	t("limp: picking up the last stuck limb drops you (nothing drives)", not (c.limbs[1].grab_other != null) and not c.is_attached())


## 20 climbers dropped in a heap on a block and frozen one by one, then one live.
func _spike_tower() -> void:
	seed(11)
	ground()
	static_box(Vector2(0, 0.8), Vector2(0.7, 0.8))
	var frozen: Array = []
	var top := 1.6
	for n in 20:
		var c := spawn(Vector2(randf_range(-0.3, 0.3), top + 0.2))
		await seconds(1.0)
		c.freeze()
		top = maxf(top, c.top_height())
		frozen.append(c)
	var live := spawn(Vector2(0, top + 0.3))
	var worst_ms := 0.0
	var sum := 0.0
	var n_ticks := 360
	for i in n_ticks:
		await get_tree().physics_frame
		var ms := physics_ms()
		worst_ms = maxf(worst_ms, ms)
		sum += ms
	t("tower: 20 frozen + 1 live, the live one stays sane", finite_body(live))
	t("tower: frozen climbers stay put", frozen[0].bodies["chest"].freeze)
	t("tower: the heap grew (top over 3 m)", top > 3.0, "%.2f m" % top)
	print("      tower: physics frame avg %.3f ms, worst %.3f ms, top %.2f m" % [sum / n_ticks, worst_ms, top])


## Eight live climbers on a block, every limb flailing and grabbing for 20 s.
func _spike_eight() -> void:
	seed(7)  # the flailing is random: a fixed seed makes the run repeatable
	ground()
	static_box(Vector2(0, 0.8), Vector2(0.7, 0.8))
	var cs: Array = []
	for n in 8:
		cs.append(spawn(Vector2(-2.6 + n * 0.75, 1.7 + (n % 2) * 1.2)))
	var worst_gap := 0.0
	var worst_ms := 0.0
	var sum := 0.0
	var ticks := int(20.0 * Engine.physics_ticks_per_second)
	var rival_grabs := [0]
	for c in cs:
		c.grab_made.connect(func(gc, gl, o):
			if o is RigidBody3D and o.has_meta("climber") and gc.limbs[gl].held:
				rival_grabs[0] += 1)  # a LOOSE limb taking a live climber (held ones may)
	for i in ticks:
		if i % 30 == 0:
			for c in cs:
				var d: Drivers.ScriptDriver = c.driver
				for limb in 4:
					d.set_limb(limb, randf() < 0.6, Vector2.from_angle(randf() * TAU), randf())
		await get_tree().physics_frame
		var ms := physics_ms()
		worst_ms = maxf(worst_ms, ms)
		sum += ms
		if i % 10 == 0:
			for c in cs:
				worst_gap = maxf(worst_gap, c.worst_joint_gap())
	var ok := true
	for c in cs:
		ok = ok and finite_body(c)
	var avg := sum / ticks
	t("eight live: 20 s welded into a blob (every unheld limb sticks), joints under 12 cm", worst_gap < 0.12, "worst %.4f m" % worst_gap)
	t("eight live: all sane (finite, in the plane)", ok)
	t("eight live: steered limbs never stick to live players", rival_grabs[0] == 0, rival_grabs[0])
	t("eight live: physics frame under 6 ms on average (eight welded climbers)", avg < 6.0, "avg %.3f ms, worst %.3f ms" % [avg, worst_ms])


## A hangs from B, B from C, C from a bar. C freezes: nobody drops.
func _spike_chain() -> void:
	var cC := spawn(Vector2(0, 7.0))
	var bar := bar_at(cC.limb_end(0))
	# Measure the built pose before it swings. The model's stored hand is in a T-pose.
	var hand_off := cC.limb_end(0) - cC.spawn_at
	cC.attach(0, bar)
	await seconds(2.0)
	var cB := spawn(cC.limb_end(2) - hand_off)
	cB.attach(0, cC.bodies["foot_l"])
	await seconds(2.0)
	var cA := spawn(cB.limb_end(2) - hand_off)
	cA.attach(0, cB.bodies["foot_l"])
	await seconds(3.0)
	t("chain: C is held by B, B by A (grabbed_by counts)", cC.grabbed_by >= 1 and cB.grabbed_by >= 1, "%d %d" % [cC.grabbed_by, cB.grabbed_by])
	var b_hand := cB.limb_end(0)
	cC.freeze()
	var worst_slip := 0.0
	var worst_gap := 0.0
	for i in int(3.0 * Engine.physics_ticks_per_second):
		await get_tree().physics_frame
		worst_slip = maxf(worst_slip, cB.limb_end(0).distance_to(b_hand))
		worst_gap = maxf(worst_gap, maxf(cA.worst_joint_gap(), cB.worst_joint_gap()))
	t("chain: after C freezes, B and A still hold on", (cB.limbs[0].grab_other != null) and (cA.limbs[0].grab_other != null))
	t("chain: B's hand stays on C's frozen foot (under 6 cm)", worst_slip < 0.06, "%.4f m" % worst_slip)
	t("chain: joints hold through the freeze (under 13 cm, two stiff climbers on one wrist)", worst_gap < 0.13, "%.4f m" % worst_gap)
	t("chain: B still counts as attached (A holds it, it holds C)", cB.is_attached())


# ================================================================ P2: --grab, --frozen

func _run_exertion() -> void:
	var c := spawn(Vector2(0, 4))
	var d: Drivers.ScriptDriver = c.driver
	var chest: RigidBody3D = c.bodies["chest"]
	c.attach(0, bar_at(c.limb_end(0)))
	var events := [0]
	c.exerted.connect(func(): events[0] += 1)
	chest.linear_velocity.y = 5.1
	d.set_limb(3, true, Vector2(0, 1), 1.0)  # Climber input is y-up.
	c._physics_process(0.01)
	t("grunt: two-second opening delay", events[0] == 0 and c._grunt_wait > 1.9)
	c._grunt_wait = -1.0
	d.set_limb(3, false)
	c._physics_process(0.01)
	t("grunt: rising while gripping without steering stays quiet", events[0] == 0)
	d.set_limb(3, true, Vector2(0, 1), 0.5)
	c._physics_process(0.01)
	t("grunt: half input stays quiet", events[0] == 0)
	d.set_limb(3, true, Vector2(0, 1), 1.0)
	chest.linear_velocity.y = 5.0
	c._physics_process(0.01)
	t("grunt: speed threshold is strict", events[0] == 0)
	chest.linear_velocity.y = 5.1
	c._physics_process(0.01)
	t("grunt: rising pull fires once and rolls a 1.5 to 3.5 second cooldown", events[0] == 1 and c._grunt_wait >= 1.5 and c._grunt_wait <= 3.5)
	c._physics_process(0.01)
	t("grunt: continuous pulling respects cooldown", events[0] == 1)
	c._grunt_wait = -1.0
	c.release_all()
	c.remote_grabbed = 1
	c._physics_process(0.01)
	t("grunt: another player's grip alone does not count", events[0] == 1)
	c.attach(0, bar_at(c.limb_end(0)))
	d.point_limb(3, true, c.limb_root(3) + Vector2(0, 2))
	c._physics_process(0.01)
	t("grunt: mouse aim uses upward reach", events[0] == 2)


func _run_grab() -> void:
	ground()
	var c := spawn(Vector2(0, 0.05))
	var d: Drivers.ScriptDriver = c.driver
	await seconds(0.6)  # the feet settle the last few cm onto the deck
	t("grab: unheld feet on the deck stick by themselves (you start standing)", (c.limbs[2].grab_other != null) and (c.limbs[3].grab_other != null))
	d.set_limb(2, true)  # press: pick the left foot up
	await frames(2)
	t("grab: pressing a stuck limb's button picks it up", not (c.limbs[2].grab_other != null))
	await seconds(0.5)
	t("grab: a held limb can't stick while held", not (c.limbs[2].grab_other != null))
	d.set_limb(2, false)
	await frames(4)
	t("grab: letting go over the deck plants it again", (c.limbs[2].grab_other != null))
	# THE SLAP on every catch, held or not (Parker 11-08): a climber dropped from the
	# air, holding nothing, slaps when its limbs catch the deck.
	var sl := spawn(Vector2(-6.0, 2.5))
	var slaps := [0]
	sl.release_contact.connect(func(_at): slaps[0] += 1)
	await seconds(2.0)
	t("grab: a loose limb catching the deck slaps (no button held)", slaps[0] > 0 and sl.stuck_count() > 0, "%d slaps, %d stuck" % [slaps[0], sl.stuck_count()])
	sl.remove()
	# THE PRESS STACK (Parker 11-08): hold A (right hand), press X (left hand): X
	# rules. Let go of X with A still held: A rules again.
	d.set_limb(1, true)
	await frames(2)
	var a_first: bool = c.active_limb() == 1
	d.set_limb(0, true)
	await frames(2)
	var x_takes: bool = c.active_limb() == 0 and c.limbs[0].held and not c.limbs[1].held
	d.set_limb(0, false)
	await frames(2)
	var a_back: bool = c.active_limb() == 1 and c.limbs[1].held
	d.set_limb(1, false)
	await frames(2)
	t("grab: the press stack (hold A, press X: X rules; let go of X: A rules again)", a_first and x_takes and a_back and c.active_limb() == -1, "A %s, X takes %s, A back %s, none after %s" % [a_first, x_takes, a_back, c.active_limb() == -1])
	await seconds(0.5)
	# A frozen climber is grabbable, and so is a live one.
	var f := spawn(Vector2(2.0, 0.05))
	await seconds(1.0)
	f.freeze()
	var e := spawn(Vector2(-2.0, 0.05))
	await seconds(1.0)
	var bar := bar_at(Vector2(0, 5))
	var h := spawn(Vector2(0, 3))
	move(bar, h.limb_end(0))
	h.attach(0, bar)
	h.attach(1, f.bodies["chest"])
	t("grab: a frozen climber can be held", (h.limbs[1].grab_other != null))
	h.attach(2, e.bodies["chest"])
	t("grab: a live rival can be held, and counts the grab", (h.limbs[2].grab_other != null) and e.grabbed_by == 1)
	e.release_all()
	await frames(1)
	t("grab: a held climber counts as attached (Parker's rule 10)", e.is_attached() and e.stuck_count() == 0)
	h.release(2)
	t("grab: releasing a rival un-counts it", e.grabbed_by == 0 and e.held_by.is_empty())  # (it still stands on the deck: touching solid counts, 11-08)
	# The practice partner is a live climber too (Parker 11-08: "You should be able
	# to grab him"): a hand that touches him sticks, and he counts the grab.
	var pp: Climber = load("res://climber/practice_partner.gd").new()
	pp.climber_id = _next_id
	_next_id += 1
	add_child(pp)
	pp.build(Vector2(6.0, 3.0), world, null)
	var g2 := spawn(Vector2(6.0, 5.5))
	g2.attach(0, bar_at(g2.limb_end(0)))
	await frames(2)
	g2.attach(1, pp.bodies["chest"])
	t("grab: the practice partner can be grabbed (and counts it)", (g2.limbs[1].grab_other != null) and g2.limbs[1].grab_climber == pp and pp.grabbed_by == 1)
	g2.release_all()
	pp.remove()
	# Start with the hand held away, then allow it to plant on the other player.
	var x1 := spawn(Vector2(10, 6))
	var x2 := spawn(Vector2(10, 6))
	var xd: Drivers.ScriptDriver = x1.driver
	xd.set_limb(0, true)
	await frames(3)
	t("player contact: the steered hand does not grab", x1.limbs[0].grab_other == null)
	xd.set_limb(0, false)
	await frames(2)
	t("player contact: releasing on a live body plants the hand", x1.limbs[0].grab_climber == x2)
	t("player contact: an airborne pair cannot power locomotion", not x1.is_attached() and not x2.is_attached())
	xd.set_limb(0, true)
	await frames(2)
	t("player contact: pressing the limb lifts it off again", x1.limbs[0].grab_other == null)
	x1.remove()
	x2.remove()


func _run_frozen() -> void:
	ground()
	var c := spawn(Vector2(0, 2.0))
	await seconds(0.7)
	var p := c.pose()
	var top_live := c.top_height()
	c.freeze()
	await seconds(1.0)
	var drift := 0.0
	var p2 := c.pose()
	for i in p.size():
		drift = maxf(drift, absf(p[i] - p2[i]))
	t("frozen: a frozen body doesn't move at all", drift < 0.0001, "%.6f" % drift)
	t("frozen: height from the pose equals height from the body", absf(c.pose_top(p) - top_live) < 0.001, "%.4f vs %.4f" % [c.pose_top(p), top_live])
	t("frozen: every piece is static and on the tower layer", c.bodies["head"].freeze and c.bodies["head"].collision_layer == Climber.LAYER_FROZEN)
	var c2 := spawn(Vector2(5, 0.05))
	c2.apply_pose(p)
	c2.freeze()
	await frames(2)
	t("frozen: a pose applied elsewhere builds the same body (the network freeze)", absf(c2.top_height() - c.top_height()) < 0.0001)


# ================================================================ P3: --tower, --scramble

const GameScript := preload("res://game/game.gd")


func make_game(mode_id: String, n: int, timer: float, arena := "dock", draw := false) -> Game:
	var g: Game = GameScript.new()
	g.world = world
	g.dress = draw
	add_child(g)
	var roster: Array = []
	for i in n:
		roster.append({"pid": i, "name": "Bot %d" % i, "tint": Color.WHITE, "peer": 1, "slot": i})
		g.bot_drivers[i] = Drivers.ScriptDriver.new()
	# Always the barrel: lift_and_lock stands a climber on the base's top at x = 0, which
	# only the barrel has (a random donkey left it in the air and the lock was refused).
	g.host_start({"mode": mode_id, "timer": timer, "spawn": "alternate", "stage": arena, "base": "barrel", "practice_npc": mode_id == "practice", "practice_mode": "tower"}, roster)
	return g


func wait_phase(g: Game, ph: String, max_s := 30.0) -> bool:
	var ticks := int(max_s * Engine.physics_ticks_per_second)
	for i in ticks:
		if g.phase == ph:
			return true
		await get_tree().physics_frame
	return false


## Put the lowest piece onto the barrel or the topmost frozen piece, matching
## the geometry on every peer. The "airborne" variant is well clear of the stack.
func lift_and_lock(g: Game, pid: int, above := 0.4, airborne := false, request_lock := true) -> Climber:
	var c: Climber = g.climbers[g.live[pid]]
	c.release_all()
	for l in c.limbs:
		l.regrip = 2.0
	var p := c.pose()
	var support := Vector2(0.0, g.stage.barrel_top)
	for cid in g.tower:
		var frozen: Climber = g.climbers[cid]
		for piece in Layout.ORDER:
			var y := frozen.piece_top(piece)
			if y > support.y:
				support = Vector2(Climber.pos2(frozen.bodies[piece]).x, y)
	var bottom := Vector2(0.0, INF)
	for i in Layout.ORDER.size():
		var k := 3 * i
		var y := -c.top_of(Layout.ORDER[i], Transform2D(p[k + 2] + PI, Vector2(0, -p[k + 1])))
		if y < bottom.y:
			bottom = Vector2(p[k], y)
	if airborne:
		support = Vector2(6.0, g.line + 2.0)
	elif above < 0:
		support = Vector2(-6.0, 0.0)
	var offset := support - bottom - Vector2(0, 0.008)
	for k in range(0, p.size(), 3):
		p[k] += offset.x
		p[k + 1] += offset.y
	c.apply_pose(p)
	# Let its new place reach the host first: a lock-in pose far from the climber's last streamed
	# pose is refused as forged (Game.POSE_STREAM_SLACK, the code review 11-23).
	if not g.is_host():
		await frames(12)
	(g.bot_drivers[pid] as Drivers.ScriptDriver).lock = request_lock
	if request_lock:
		await frames(3)
	return c


func _run_groundlock() -> void:
	for id in ["tower", "scramble", "practice"]:
		var g := make_game(id, 2 if id == "scramble" else 1, 50.0)
		await wait_phase(g, "round" if id == "scramble" else "turn")
		var c := await lift_and_lock(g, 0, 0.4, true)
		t("%s: an above-line airborne lock is refused" % id, c.state == Climber.State.LIVE and g.tower.is_empty() and g.best[0] == 0.0)
		# WELDED COUNTS (Parker 11-09): a hand welded to the barrel locks in even when
		# the pose itself sits off the barrel (a strained weld hangs a little away).
		var w := await lift_and_lock(g, 0, 0.4, true, false)
		w.attach(0, g.stage.base_bodies[0])
		(g.bot_drivers[0] as Drivers.ScriptDriver).lock = true
		await frames(3)
		t("%s: welded to the barrel (pose clear of it), the lock is accepted" % id, w.state == Climber.State.FROZEN and g.tower.size() == 1, [w.state, g.tower.size()])
		g.end_match()
		g.queue_free()
		await frames(2)
		g = make_game(id, 2 if id == "scramble" else 1, 50.0)
		await wait_phase(g, "round" if id == "scramble" else "turn")
		c = await lift_and_lock(g, 0)
		t("%s: contact with the barrel accepts the lock" % id, c.state == Climber.State.FROZEN and g.tower.size() == 1)
		g.end_match()
		g.queue_free()
		await frames(2)
	for id in ["tower", "scramble"]:
		for airborne in [false, true]:
			var timed := make_game(id, 2 if id == "scramble" else 1, 50.0)
			var active := "round" if id == "scramble" else "turn"
			await wait_phase(timed, active)
			if id == "scramble":
				await lift_and_lock(timed, 1)
			var previous := timed.tower.size()
			await lift_and_lock(timed, 0, 0.4, airborne, false)
			timed._time_up()
			if airborne:
				t("%s timeout: airborne player stays live until supported" % id, timed.alive[0] and timed.best[0] == 0.0 and timed.tower.size() == previous and timed.phase == active)
				await lift_and_lock(timed, 0, 0.4, false, false)
				timed._time_up()
			t("%s timeout: supported above-line player automatically locks in (airborne=%s)" % [id, airborne], timed.alive[0] and timed.best[0] > 0.0 and timed.tower.size() == previous + 1 and timed.phase == "between", [timed.alive, timed.best, timed.tower, timed.phase])
			timed.end_match()
			timed.queue_free()
			await frames(2)

func _run_tower() -> void:
	var g := make_game("tower", 3, 3.0)
	t("tower: the first line is out of a standing reach (barrel top + FIRST_LINE_ABOVE)", absf(g.line - (g.stage.barrel_top + Stage.FIRST_LINE_ABOVE)) < 0.001 and g.tower_top() >= g.line - 0.001, "line %.2f, barrel %.2f" % [g.line, g.stage.barrel_top])
	var plan := {0: [true, true, true], 1: [true, false], 2: [false]}  # per pid, per turn: lock above?
	var turns := {0: 0, 1: 0, 2: 0}
	var line_before := 0.0
	var line_rose := true
	var order: Array = []
	for step in 8:
		if not await wait_phase(g, "turn", 10.0):
			break
		var pid: int = g.turn_order[g.turn_i]
		order.append(pid)
		var k: int = turns[pid]
		turns[pid] = k + 1
		line_before = g.line
		var ok: bool = plan[pid][k] if k < plan[pid].size() else true
		if ok:
			var c := await lift_and_lock(g, pid)
			t("tower: %s's lock-in froze them" % g.player_name(pid), c.state == Climber.State.FROZEN)
		if not await wait_phase(g, "between", 10.0):
			break
		if ok:
			line_rose = line_rose and g.tower_top() > line_before
		if g.phase == "over" or g.alive_pids().size() <= 1:
			break
		await wait_phase(g, "turn", 5.0)
	await wait_phase(g, "over", 8.0)
	t("tower: turns go in order and skip the out (0 1 2 0 1)", order.slice(0, 5) == [0, 1, 2, 0, 1], order)
	t("tower: the top rises with every lock-in", line_rose)
	t("tower: the timed-out climbers are out", not g.alive[2] and not g.alive[1])
	t("tower: the last one in wins", g.phase == "over" and int(g.results.get("winner", -1)) == 0, g.results)
	t("tower: failed climbers stay in the tower (Parker's rule 2)", g.tower.size() == 5, g.tower.size())
	g.end_match()
	g.queue_free()


func _run_scramble() -> void:
	for n in range(2, 21):
		var pairs := Modes.round_robin(range(n))
		var seen := {}
		var counts := {}
		for pair in pairs:
			seen[Vector2i(mini(pair[0], pair[1]), maxi(pair[0], pair[1]))] = true
			for pid in pair:
				counts[pid] = counts.get(pid, 0) + 1
		t("Classic: every pair appears once with %d players" % n, seen.size() == n * (n - 1) / 2 and pairs.size() == seen.size() and counts.values().all(func(c): return c == n - 1))
	t("Classic: exact three-player rotation", Modes.round_robin([0, 1, 2]) == [[0, 1], [1, 2], [2, 0]])
	t("Classic: default mode and twenty-player limits (Parker 11-10)", Modes.default_settings().mode == "scramble" and Modes.row("scramble").name == "Classic" and Net.MAX_CLIMBERS == 20 and Net.MAX_MACHINES == 20)
	var saved_members: Dictionary = Net.members.duplicate(true)
	Net.members = {1: {"players": [{}, {}, {}, {}]}, 2: {"players": [{}, {}, {}, {}]}, 3: {"players": [{}, {}, {}]}, 5: {"players": [{}, {}, {}, {}]}, 6: {"players": [{}, {}, {}, {}]}}
	t("lobby: twentieth player fits, twenty-first is refused", Net.can_fit_players(4, 1) and not Net.can_fit_players(4, 2))
	t("lobby: existing machine may fill but not exceed capacity", Net.can_fit_players(3, 4) and not Net.can_fit_players(3, 5))
	Net.members = saved_members
	var g := make_game("scramble", 3, 50.0)
	for expected in [[0, 1], [1, 2], [2, 0]]:
		t("Classic: next round starts", await wait_phase(g, "round", 5.0))
		t("Classic: only the scheduled pair spawns", g.round_players == expected and g.live_climbers().size() == 2 and g.live.size() == 2, g.round_players)
		var previous := g.tower.size()
		var before := g.line
		await lift_and_lock(g, expected[0])
		t("Classic: first lock raises the line and waits for opponent", g.line > before and g.phase == "round")
		await lift_and_lock(g, expected[1])
		t("Classic: both successes survive; spectators do not block round end", g.phase == "between" and g.alive_pids().size() == 3 and g.tower.size() == previous + 2)
	await wait_phase(g, "round", 5.0)
	t("Classic: surviving pairs repeat after a full rotation", g.round_players == [0, 1])
	await lift_and_lock(g, 0)
	await lift_and_lock(g, 1, -3.0, false, false)
	g._time_up()
	t("Classic: missing the line eliminates only that participant", not g.alive[1] and g.alive[0] and g.alive[2] and g.phase == "between")
	await wait_phase(g, "round", 5.0)
	t("Classic: eliminated opponents are skipped", g.round_players == [2, 0] and g.live.size() == 2)
	await lift_and_lock(g, 0)
	await lift_and_lock(g, 2, -3.0, false, false)
	g._time_up()
	await wait_phase(g, "over", 5.0)
	t("Classic: last survivor wins", int(g.results.get("winner", -1)) == 0)
	g.end_match()
	g.queue_free()


# ================================================================ P2: --climb

## The reference game's limb rule on the barrel: stand against it, pick a hand up
## and press it onto the side above shoulder height, let go (it sticks); pick a foot
## up and plant it on the side too. Three limbs stuck, two of them on the barrel,
## and the body hasn't fallen. (Gaining height is swinging and flinging, which the
## fling test covers; this is the reach-and-stick part a climber does all match.)
func _run_climb() -> void:
	var st := Stage.new("dock")
	st.build(world, false)
	var bx := st.barrel_half
	var c := spawn(Vector2(bx + 1.1, 0.05))
	var d: Drivers.ScriptDriver = c.driver
	await seconds(0.7)
	c.release_all()
	var p := c.pose()
	for k in range(0, p.size(), 3):
		p[k] -= 0.85  # stand against the barrel
	c.apply_pose(p)
	await seconds(0.5)
	var y0 := c.centre_of_mass().y
	var log := ["standing at x %.2f: feet stuck %s %s, near hand stuck %s" % [c.centre_of_mass().x, (c.limbs[2].grab_other != null), (c.limbs[3].grab_other != null), (c.limbs[0].grab_other != null)]]
	d.point_limb(0, true, Vector2(bx + 0.25, 1.95))  # pick the near hand up: lift it clear of the side first
	await seconds(0.8)
	d.point_limb(0, true, Vector2(bx - 0.20, 1.95))  # then press it onto the side, high
	await seconds(0.4)
	log.append("hand reaching: end at %s" % c.limb_end(0))
	d.set_limb(0, false)
	await frames(8)
	var hand_on: bool = (c.limbs[0].grab_other != null) and c.limbs[0].grab_other != null and c.limbs[0].grab_other.has_meta("stage")
	log.append("hand stuck on the barrel: %s" % hand_on)
	d.point_limb(2, true, Vector2(bx + 0.12, 0.7))  # near foot up, clear of the side
	await seconds(0.7)
	d.point_limb(2, true, Vector2(bx - 0.03, 0.7))  # then onto it
	await seconds(0.4)
	d.set_limb(2, false)
	await frames(8)
	var foot_on: bool = (c.limbs[2].grab_other != null)
	log.append("near foot stuck: %s at %s" % [foot_on, c.limb_end(2)])
	await seconds(0.5)
	var y1 := c.centre_of_mass().y
	log.append("COM %.2f -> %.2f, stuck %d" % [y0, y1, c.stuck_count()])
	for l in log:
		print("      ", l)
	t("climb: the near hand, lifted and pressed on the barrel, sticks when let go", hand_on)
	t("climb: the near foot plants on the barrel too", foot_on)
	t("climb: three limbs stuck and the body still up (COM within 0.3 m of standing)", c.stuck_count() >= 3 and y1 > y0 - 0.3, "%.2f m, %d stuck" % [y1 - y0, c.stuck_count()])


# ================================================================ P5: --net (two machines, one process)

## A host and a client over real ENet loopback, each with its own multiplayer
## branch and its own physics world (a SubViewport), playing Scramble.
func _run_net() -> void:
	var port := 7790 + randi() % 50
	var machines := []
	for nm in ["A", "B", "Spectator"]:
		var holder := Node.new()
		holder.name = nm
		add_child(holder)
		var vp := SubViewport.new()
		vp.own_world_3d = true
		vp.size = Vector2i(64, 64)
		vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		holder.add_child(vp)
		var w := Node3D.new()
		vp.add_child(w)
		var api := SceneMultiplayer.new()
		get_tree().set_multiplayer(api, holder.get_path())
		var g: Game = GameScript.new()
		g.name = "Game"
		g.world = w
		g.dress = false
		holder.add_child(g)
		machines.append({"holder": holder, "api": api, "game": g, "world": w})
	var host_peer := ENetMultiplayerPeer.new()
	t("net: the host opens a port", host_peer.create_server(port, 4) == OK)
	machines[0].api.multiplayer_peer = host_peer
	var client_peer := ENetMultiplayerPeer.new()
	client_peer.create_client("127.0.0.1", port)
	machines[1].api.multiplayer_peer = client_peer
	var spectator_peer := ENetMultiplayerPeer.new()
	spectator_peer.create_client("127.0.0.1", port)
	machines[2].api.multiplayer_peer = spectator_peer
	for i in 240:
		await get_tree().process_frame
		if machines[1].api.get_peers().size() == 2 and machines[2].api.get_peers().size() == 2:
			break
	var cid_peer: int = machines[1].api.get_unique_id()
	t("net: the client connects", machines[0].api.get_peers().size() == 2, cid_peer)
	var A: Game = machines[0].game
	var B: Game = machines[1].game
	A.bot_drivers[0] = Drivers.ScriptDriver.new()
	B.bot_drivers[1] = Drivers.ScriptDriver.new()
	var roster := [{"pid": 0, "name": "Host bot", "tint": Color.RED, "peer": 1, "slot": 0},
		{"pid": 1, "name": "Client bot", "tint": Color.BLUE, "peer": cid_peer, "slot": 0}]
	A.host_start({"mode": "scramble", "timer": 9.0, "spawn": "alternate", "stage": "plaza", "base": "barrel"}, roster)
	await wait_phase(A, "round", 6.0)
	await wait_phase(B, "round", 3.0)
	await frames(30)
	t("net: all peers use the host-selected starting base", machines.all(func(m): return m.game.stage.base_id == A.settings.resolved_base))
	t("net: actual spawn sides agree across all peers", machines.all(func(m): return m.game._last_spawn_sides == A._last_spawn_sides))
	t("net: all peers receive the same active pair", machines.all(func(m): return m.game.round_players == [0, 1]))
	t("net: both machines start the round", A.phase == "round" and B.phase == "round", "%s %s" % [A.phase, B.phase])
	var a0: Climber = A.climbers.get(A.live.get(0, -1))
	var a1: Climber = A.climbers.get(A.live.get(1, -1))
	var b0: Climber = B.climbers.get(B.live.get(0, -1))
	var b1: Climber = B.climbers.get(B.live.get(1, -1))
	t("net: each machine owns its own climber and puppets the other",
		a0 != null and b1 != null and a0.state == Climber.State.LIVE and b1.state == Climber.State.LIVE
		and a1.state == Climber.State.PUPPET and b0.state == Climber.State.PUPPET)
	for m in machines:m.game.set_physics_process(false)
	var strain_test:=PackedByteArray([1,85,170,255])
	B._rpc_grip_strain.rpc(b1.climber_id,1000000,strain_test)
	await frames(6)
	t("net: owner strain reaches host and spectator",a1.remote_strain==strain_test and machines[2].game.climbers[b1.climber_id].remote_strain==strain_test)
	A._rpc_grip_strain.rpc(b1.climber_id,1000001,PackedByteArray([0,0,0,0]))
	await frames(6)
	t("net: another peer cannot spoof limb strain",machines[2].game.climbers[b1.climber_id].remote_strain==strain_test)
	for m in machines:
		m.game.climbers[b1.climber_id].remote_strain_seq=-1
		m.game.set_physics_process(true)
	# Every approved bell clip reaches host, client and spectator unchanged.
	var bell_audio: Array = []
	for m in machines:
		m.world.child_entered_tree.connect(func(node):
			if node is AudioStreamPlayer3D and node.stream.resource_path.get_file().get_basename() in Sound.SFX["church_bell"]:
				bell_audio.append([node.stream.resource_path.get_file().get_basename(), node.pitch_scale, node.attenuation_model]))
	t("net: all 13 approved bell clips are loaded", Sound.SFX["church_bell"].size() == 13 and Sound.SFX["church_bell"].all(func(clip): return Sound._streams.has(clip)))
	for clip in Sound.SFX["church_bell"]:
		bell_audio.clear()
		B._rpc_bell.rpc(b1.climber_id, b1.bodies["hand_r"].global_position, clip)
		await _until(func(): return bell_audio.size() >= 3)
		t("net: bell clip reaches all peers without pitch or distance changes: " + clip, bell_audio.size() == 3 and bell_audio.all(func(row): return row[0] == clip and row[1] == 1.0 and row[2] == AudioStreamPlayer3D.ATTENUATION_DISABLED), bell_audio)
	bell_audio.clear()
	A.chair.bell_struck.emit(Vector3(0, 1.8, 0))
	await _until(func(): return bell_audio.size() >= 3)
	t("net: chair bell strike reaches all three listeners with the same clip", bell_audio.size() == 3 and bell_audio.all(func(row): return row[0] == bell_audio[0][0]))
	A.chair.bell_struck.emit(Vector3(0, 1.8, 0))
	await _until(func(): return bell_audio.size() > 3, 0.25)
	t("net: chair bell cooldown prevents contact chatter", bell_audio.size() == 3)
	var ko_audio: Array = []
	for m in machines:
		m.world.child_entered_tree.connect(func(node):
			if node is AudioStreamPlayer3D and node.stream.resource_path.get_file().get_basename() in Sound.SFX["knockout"]:
				ko_audio.append(node.stream.resource_path))
	B._rpc_exertion.rpc(b1.climber_id, Sound.SFX["strain"][0])
	await _until(func(): return machines.all(func(m): return m.game.climbers[b1.climber_id].bodies["head"].get_children().any(func(n): return n is AudioStreamPlayer3D and n.has_meta("exertion_voice"))))
	var interrupted_grunts: Array = []
	for m in machines:
		var head: Node3D = m.game.climbers[b1.climber_id].bodies["head"]
		for child in head.get_children():
			if child is AudioStreamPlayer3D and child.has_meta("exertion_voice"):
				interrupted_grunts.append(child)
	t("net: grunts originate at all three heads", interrupted_grunts.size() == 3 and interrupted_grunts.all(func(v): return v.playing and v.position == Vector3.ZERO))
	b1.knock_out()
	await _until(func(): return ko_audio.size() >= 3 and machines.all(func(m): return is_instance_valid(m.game.climbers[b1.climber_id].knockout_stars)))
	t("net: knockout stars appear on host, owner and spectator", machines.all(func(m): return is_instance_valid(m.game.climbers[b1.climber_id].knockout_stars) and m.game.climbers[b1.climber_id].knockout_stars.visible))
	t("net: knockout interrupts every active grunt", interrupted_grunts.all(func(v): return not is_instance_valid(v) or not v.playing))
	B._rpc_exertion.rpc(b1.climber_id, Sound.SFX["strain"][0])
	await frames(2)
	var blocked := true
	for m in machines:
		for child in m.game.climbers[b1.climber_id].bodies["head"].get_children():
			if child is AudioStreamPlayer3D and child.has_meta("exertion_voice"):
				blocked = false
	t("net: no grunt restarts during knockout", blocked)
	t("net: knockout selects one approved whimper for every listener", ko_audio.size() == 3 and ko_audio.count(ko_audio[0]) == 3)
	b1.knock_out()
	await frames(2)
	t("net: already knocked-out player does not repeat whimper", ko_audio.size() == 3)
	await seconds(2.5)
	t("net: knockout stars disappear on every peer upon waking", machines.all(func(m): return not m.game.climbers[b1.climber_id].knockout_stars.visible))
	# A client makes a contact and holds RB. Both peers hear the same take.
	var grunts := []
	for m in machines:
		var climber: Climber = m.game.climbers[b1.climber_id]
		climber.bodies["head"].child_entered_tree.connect(func(node):
			if node is AudioStreamPlayer3D:
				grunts.append(node.stream.resource_path.get_file().get_basename()))
	b1.exerted.emit()
	await _until(func(): return grunts.size() >= 3)
	t("net: all three peers play the same approved exertion take", grunts.size() == 3 and grunts.count(grunts[0]) == 3 and grunts[0] in Sound.SFX["strain"])
	var slaps := []
	for m in machines:
		m.world.child_entered_tree.connect(func(node):
			if node is AudioStreamPlayer3D:
				slaps.append(node.stream.resource_path))
	b1.release_contact.emit(b1.bodies["hand_r"].global_position)
	Players.fake[1099] = {"buttons": {"fart": true}}
	b1.local_slot = Players.add_player(1099)
	await frames(20)
	t("net: slap reaches all three machines once", slaps.size() == 3 and slaps.count(slaps[0]) == 3)
	var voices := []
	for m in machines:
		var copy: Climber = m.game.climbers[b1.climber_id]
		voices.append(copy.bodies["pelvis"].get_node("FartVoice"))
	var first = voices[0]
	t("net: RB starts the same looping take and pitch everywhere", first.active() and voices.all(func(v):
		return v.active() and v._take == first._take and v._body.pitch_scale == first._body.pitch_scale and v._body.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD))
	Players.fake[1099].buttons.fart = false
	await seconds(0.55)
	t("net: releasing RB clears the sustain and finishes the tail everywhere", voices.all(func(v): return not v.active() and v.get_child_count() == 0))
	# A partly refilled tank must cut off on the owner, host and spectator while RB stays down.
	B._fart_fuel[b1.player_id] = 0.25
	Players.fake[1099].buttons.fart = true
	await seconds(0.10)
	t("net: partial tank plays on every peer", voices.all(func(v): return v.active()))
	await seconds(0.30)
	t("net: tank exhaustion silences every peer until release", B._fart_fuel[b1.player_id] == 0.0 and voices.all(func(v): return not v.active() and v.get_child_count() == 0))
	Players.fake[1099].buttons.fart = false
	b1.local_slot = -1
	Players.fake.erase(1099)
	Players.clear_players()
	# Let the client pick up the host-owned chair using the normal limb selection.
	t("net: the arena chair exists on host and client without a practice NPC", A.chair != null and B.chair != null and A.partner == null and B.partner == null)
	var client_hand: RigidBody3D = a1.bodies["hand_l"]
	var host_standing_pose := a0.pose()
	var standing_pose := b1.pose()
	var setup_pose := standing_pose.duplicate()
	var offset := A.chair.global_position - client_hand.global_position
	for k in range(0, setup_pose.size(), 3):
		setup_pose[k] += offset.x
		setup_pose[k+1] += offset.y
	b1.release_all()
	b1.apply_pose(setup_pose)
	(B.bot_drivers[1] as Drivers.ScriptDriver).set_limb(0, true)
	await seconds(0.25)
	A.chair.set_hit_count(A.chair.dent_hits.y)
	await seconds(0.15)
	t("net: the chair wear count reaches client and spectator", B.chair.dent_hits == A.chair.dent_hits and B.chair.damage_stage() == 2 and machines[2].game.chair.damage_stage() == 2)
	t("net: the remote pickup is shared", A.chair.holder == b1.climber_id and B.chair.holder == b1.climber_id)
	(B.bot_drivers[1] as Drivers.ScriptDriver).set_limb(0, false)
	await seconds(0.25)
	t("net: remote release drops the same chair", A.chair.holder == -1 and B.chair.holder == -1)
	# Isolate the scripted character cues from a real terrain slam on landing.
	A.chair.float_above(Vector2(0, 8))
	var chair_sounds := []
	for m in machines:
		var heard := []
		chair_sounds.append(heard)
		m.world.child_entered_tree.connect(func(node):
			if node is AudioStreamPlayer3D:
				var clip: String = node.stream.resource_path.get_file().get_basename()
				if clip in Sound.SFX.chair_light or clip in Sound.SFX.chair_heavy or clip in Sound.SFX.chair_break:
					heard.append(clip))
	var test_hit := {"piece": "chest", "offset": Vector3.ZERO, "impulse": Vector3.RIGHT, "speed": A.chair.LIGHT_HIT_MAX_SPEED}
	for kind in ["chair_light", "chair_heavy", "chair_break"]:
		for heard in chair_sounds:
			heard.clear()
		if kind == "chair_heavy":
			test_hit.speed += 0.01
		elif kind == "chair_break":
			A.chair.set_hit_count(19)
		var before_hits := A.chair.hit_count
		A._apply_chair_hits({a1.climber_id: test_hit})
		await seconds(0.08)
		if kind != "chair_break":
			var expected := before_hits + int(kind == "chair_heavy")
			t("net: wear matches the slam at the sound boundary", A.chair.hit_count == expected and B.chair.hit_count == expected)
		var expected_cues := ["chair_heavy", "chair_break"] if kind == "chair_break" else [kind]
		for heard in chair_sounds:
			var correct: bool = heard == chair_sounds[0] and heard.size() == expected_cues.size()
			for cue in mini(heard.size(), expected_cues.size()):
				correct = correct and heard[cue] in Sound.SFX[expected_cues[cue]]
			t("net: synchronized chair cue sequence " + kind, correct, heard)
	await seconds(0.12)
	t("net: the final hit removes the chair for host, client and spectator", A.chair == null and B.chair == null and machines[2].game.chair == null)
	# The stream: the client's puppet follows the host's real body.
	await seconds(1.0)
	var lag := a0.centre_of_mass().distance_to(b0.centre_of_mass())
	t("net: the puppet follows the real body (within 25 cm at rest)", lag < 0.25, "%.3f m" % lag)
	# Put the player's left hand against the near side of the remote right hand.
	b1.release_all()
	var near_pose := b1.pose()
	var shift := b0.limb_end(1) + Vector2(0.10, 0) - b1.limb_end(0)
	for k in range(0, near_pose.size(), 3):
		near_pose[k] += shift.x
		near_pose[k + 1] += shift.y
	b1.apply_pose(near_pose)
	for l in b1.limbs:
		l.regrip = 1.2
	b1.attach(0, b0.bodies["hand_r"])
	await seconds(0.12)
	t("net: an owner receives the remote surface contact", a0.remote_grabbed >= 1 and b1.limbs[0].grab_climber == b0, a0.remote_grabbed)
	t("net: receiver suppresses mirrored gripping-pair collision",a0.bodies.hand_r in a1.bodies.hand_l.get_collision_exceptions())
	b1.release_all()
	for l in b1.limbs:
		l.regrip = 1.2
	await seconds(0.2)
	t("net: release clears the remote contact and load", a0.remote_grabbed == 0 and a0.remote_pulls.is_empty())
	t("net: release restores mirrored gripping-pair collision",a0.bodies.hand_r not in a1.bodies.hand_l.get_collision_exceptions())
	# A real remote client can also release the host's isolated development NPC.
	t("net: host adds network test NPC",A.add_dev_network_npc())
	await frames(24)
	b1.set_physics_process(false)
	var npc_view: Climber=B.climbers.get(A.dev_npc_cid)
	if npc_view!=null:
		b1.attach(0,npc_view.bodies.hand_l)
		await frames(40)
		var npc_key:=Vector2i(b1.climber_id,0)
		t("net: test NPC receives client grip",A.dev_network_npc.incoming.has(npc_key))
		b1.release_all();await frames(40)
		t("net: test NPC clears reliable client release",not A.dev_network_npc.incoming.has(npc_key))
	else:t("net: test NPC replicated to client",false)
	b1.set_physics_process(true)
	# Reset the pose after the impact fixture so the lock check uses a standing
	# player tall enough to clear the line, regardless of their landing angle.
	b1.apply_pose(standing_pose)
	for body: RigidBody3D in b1.bodies.values():
		body.linear_velocity = Vector3.ZERO
		body.angular_velocity = Vector3.ZERO
	if b1.knockout_left > 0:
		await seconds(b1.knockout_left + 0.1)
	# The client locks in above the line: the host decides, both freeze it the same.
	await lift_and_lock(B, 1, 0.5, true)
	await seconds(0.3)
	t("net: host rejects airborne lock from a remote client", b1.state == Climber.State.LIVE and a1.state == Climber.State.PUPPET and A.tower.is_empty())
	var line_before := A.line
	await lift_and_lock(B, 1, 0.5)
	await seconds(0.5)
	t("net: the client's lock-in froze it on both machines", b1.state == Climber.State.FROZEN and a1.state == Climber.State.FROZEN)
	t("net: the line rose on both machines", A.line > line_before and absf(A.line - B.line) < 0.0001, "%.3f %.3f" % [A.line, B.line])
	t("net: the frozen body is identical on both machines", _pose_diff(a1.pose(), b1.pose()) < 0.0001, "%.6f" % _pose_diff(a1.pose(), b1.pose()))
	# Put the host back on its feet after the contact-load fixture; timeout
	# freezes a supported climber, while an unsupported one is removed.
	# A ring-out during the contact fixture can already have respawned the host.
	a0 = A.climbers[A.live[0]]
	b0 = B.climbers[a0.climber_id]
	a0.release_all()
	a0.apply_pose(host_standing_pose)
	for body: RigidBody3D in a0.bodies.values():
		body.linear_velocity = Vector3.ZERO
		body.angular_velocity = Vector3.ZERO
	# The host's climber runs out the clock: frozen and out, identical on both.
	await wait_phase(A, "over", 10.0)
	await seconds(0.5)
	t("net: the timed-out climber is frozen on both machines", a0.state == Climber.State.FROZEN and b0.state == Climber.State.FROZEN)
	t("net: its frozen body matches across machines", _pose_diff(a0.pose(), b0.pose()) < 0.0001, "%.6f" % _pose_diff(a0.pose(), b0.pose()))
	t("net: both machines agree on the winner (the client)", int(A.results.get("winner", -1)) == 1 and int(B.results.get("winner", -1)) == 1, "%s / %s" % [A.results.get("winner"), B.results.get("winner")])
	for m in machines:
		m.game.set_physics_process(false)
		m.game.end_match()
		t("net: leaving releases the retired climbers' network state",
			m.game._puppet_buf.is_empty() and m.game._last_seq.is_empty()
			and m.game._pulls.is_empty() and m.game._pending_freeze.is_empty())
	host_peer.close()
	client_peer.close()
	spectator_peer.close()
	for m in machines:
		m.holder.queue_free()


func _pose_diff(a: PackedFloat32Array, b: PackedFloat32Array) -> float:
	var d := 0.0
	for i in mini(a.size(), b.size()):
		d = maxf(d, absf(a[i] - b[i]))
	return d


# ================================================================ P4: --devices

## Four fake pads drive four players with no crosstalk; the triggers share one
## press point; the keyboard player is its own device.
func _run_devices() -> void:
	# THE SWAP (Parker 11-10): binding a key another action uses swaps the two.
	# (set_bind saves: the player's own binds are put back afterwards.)
	var kept_binds: Dictionary = Players.binds.duplicate(true)
	Players.reset_binds()
	Players.set_bind("kbm", "arm_l", 0, {"key": KEY_D})  # D was the right hand's
	t("devices: binding a key that's in use swaps it (left hand D, right hand gets A)", Players.binds.kbm.arm_l[0] == {"key": KEY_D} and Players.binds.kbm.arm_r[0] == {"key": KEY_A}, [Players.binds.kbm.arm_l[0], Players.binds.kbm.arm_r[0]])
	Players.set_bind("pad", "lock", 0, {"pad": JOY_BUTTON_A})  # A was the right hand's
	t("devices: on the pad too (lock gets A, right hand gets Start)", Players.binds.pad.lock[0] == {"pad": JOY_BUTTON_A} and Players.binds.pad.arm_r[0] == {"pad": JOY_BUTTON_START})
	Players.set_bind("kbm", "leg_l", 1, {"key": KEY_ENTER})  # into an empty slot: Lock's second key moves, the other side empties
	t("devices: swapping into an empty slot leaves the other slot empty", Players.binds.kbm.leg_l[1] == {"key": KEY_ENTER} and Players.binds.kbm.lock[1].is_empty())
	Players.binds = kept_binds
	Players.save()
	# AN ONLINE PLAYER (Parker 11-09): goes by the Steam name, but its climbers get
	# made names (the slot is flagged random), and the host names each new climber.
	Players.clear_players()
	var os := Players.add_online_player("SteamPal")
	t("devices: an online player keeps the Steam name and is flagged for made climber names", os == 0 and Players.slots[0].name == "SteamPal" and bool(Players.slots[0].random))
	var ng := make_game("tower", 1, 60.0)
	ng.roster = [{"pid": 0, "name": "SteamPal", "random": true, "tint": Color.WHITE, "peer": 1, "slot": 0}]
	await wait_phase(ng, "turn")
	ng.host_start({"mode": "tower", "timer": 60.0, "spawn": "alternate", "stage": "dock"}, ng.roster)
	await wait_phase(ng, "turn")
	var nc: Climber = ng.live_climbers()[0]
	t("devices: an online player's climber gets a made name, not the Steam name", nc.display_name != "SteamPal" and nc.display_name.contains(" the "), nc.display_name)
	ng.end_match()
	ng.queue_free()
	await frames(2)
	Players.clear_players()
	Players.fake.clear()
	for k in 4:
		Players.fake[1000 + k] = {"buttons": {}, "stick": Vector2.ZERO}
	for k in 4:
		t("devices: pad %d joins as player %d" % [k, k], Players.add_player(1000 + k) == k)
	t("devices: a pad can't join twice", Players.add_player(1000) == -1)
	Players.fake[1002].buttons = {"arm_r": true}
	Players.fake[1002].stick = Vector2(0.9, 0.1)
	var crosstalk := false
	for s in 4:
		for limb in 4:
			var want := s == 2 and limb == 1
			if Players.limb_held(s, limb) != want:
				crosstalk = true
	t("devices: one pad's button moves only its own player's limb", not crosstalk)
	var aim = Players.limb_aim(2, null, 1)
	t("devices: that pad's stick aims only its own player", aim != null and Players.limb_aim(0, null, 1) == null)
	await frames(2)
	Players.lock_pressed(1)  # drain anything from before
	Players.fake[1001].buttons = {"lock": true}
	await frames(2)
	t("devices: Lock In is an edge (one press, one lock)", Players.lock_pressed(1) and not Players.lock_pressed(1))
	t("devices: the keyboard is its own device", Players.slot_of_device(Players.KBM) == -1)
	Players.fake.clear()
	Players.clear_players()


# ================================================================ --bend

## The reference game's bendy limbs: hang by one hand and steer the other hand in a
## circle that passes close to the shoulder (the elbow must fold to follow it), and
## swing a leg's foot the same way (the knee must fold). Free limbs flop both ways.
func _run_bend() -> void:
	var c := spawn(Vector2(0, 3.0))
	var bar := bar_at(c.limb_end(1))
	c.attach(1, bar)
	var d: Drivers.ScriptDriver = c.driver
	await seconds(1.0)
	var lo := {"elbow_l": INF, "knee_l": INF, "knee_r": INF}
	var hi := {"elbow_l": -INF, "knee_l": -INF, "knee_r": -INF}
	for i in int(5.0 * Engine.physics_ticks_per_second):
		var ang := float(i) / Engine.physics_ticks_per_second * TAU * 0.5
		var S := c.limb_root(0)
		var H := c.limb_root(2)
		d.point_limb(0, true, S + Vector2(0.15, 0.0) + Vector2.from_angle(ang) * 0.42)
		d.point_limb(2, true, H + Vector2(-0.1, -0.2) + Vector2.from_angle(-ang) * 0.45)
		await get_tree().physics_frame
		for jn in lo:
			var j: Dictionary = c.joints[jn]
			var rel := rad_to_deg(wrapf(Climber.angle_of(j.b) - Climber.angle_of(j.a), -PI, PI))
			lo[jn] = minf(lo[jn], rel)
			hi[jn] = maxf(hi[jn], rel)
	t("bend: a steered elbow folds to follow the hand (past 60 deg)", maxf(absf(lo.elbow_l), absf(hi.elbow_l)) > 60.0, "%.0f .. %.0f deg" % [lo.elbow_l, hi.elbow_l])


# ================================================================ --feel (the reference game, as played)

## Each check is something watched in the reference game on 2026-11-07: hold a limb
## and its hand jumps to the cursor, the arm straightens toward it and the body
## leans after it; out of reach the body leans hard but the feet hold; let go and
## the arm keeps its pose; a foot does the same; loose in the air nothing pulls.
var _feel_peak_hand := 0.0


func _run_feel() -> void:
	ground()
	var c := spawn(Vector2(0, 0.05))
	var d: Drivers.ScriptDriver = c.driver
	await seconds(1.0)
	var head := c.piece_top("head")
	t("feel: you spawn standing, both feet stuck", head > 1.5 and (c.limbs[2].grab_other != null) and (c.limbs[3].grab_other != null), "head top %.2f" % head)
	# 1. Hold the left hand with the cursor up and out to the side, within reach.
	var S := c.limb_root(0)
	var reach: float = c.limbs[0].l1 + c.limbs[0].l2
	var goal := S + Vector2(-0.45, 0.35)
	d.point_limb(0, true, goal)
	var peak := 0.0
	for k in int(0.6 * Engine.physics_ticks_per_second):
		await get_tree().physics_frame
		peak = maxf(peak, c.bodies[c.limbs[0].def.end].linear_velocity.length())
	_feel_peak_hand = peak
	print("INFO feel: peak held-hand speed %.2f m/s" % peak)
	t("feel: power, not speed: a held hand never outruns drag_max_speed", peak < Feel.get_k("drag_max_speed") + 1.0, "peak %.2f m/s" % peak)
	var miss := c.limb_end(0).distance_to(goal)
	# (12 cm with the knight; the climber since 11-14 leans less and is about 17 cm off then: BOOK.md, left as it plays)
	t("feel: a held hand jumps to the cursor (within 20 cm in 0.6 s)", miss < 0.20, "%.3f m off" % miss)
	t("feel: the feet stay stuck while you reach", (c.limbs[2].grab_other != null) and (c.limbs[3].grab_other != null))
	# 2. Out of reach: the body leans after the hand, the feet hold, nothing flies.
	var com0 := c.centre_of_mass()
	d.point_limb(0, true, S + Vector2(-2.5, 1.5))
	await seconds(1.0)
	var lean := com0.x - c.centre_of_mass().x
	t("feel: out of reach, the body leans after the hand (COM 10 cm or more toward it)", lean > 0.10, "%.2f m" % lean)
	t("feel: out of reach, the feet still hold (no flying)", (c.limbs[2].grab_other != null) and (c.limbs[3].grab_other != null))
	# 3. Let go.
	d.set_limb(0, false)
	await seconds(1.0)
	# 3b. Switching hands under overlapping input keeps the pull within budget.
	d.point_limb(0, true, c.limb_root(0) + Vector2(-2.5, 1.5))
	d.point_limb(1, true, c.limb_root(1) + Vector2(-2.5, 1.5))
	var worst_total := 0.0
	for k in 30:
		await get_tree().physics_frame
		worst_total = maxf(worst_total, c._drag_total)
	var budget: float = Feel.get_k("drag_strength") * c.total_mass * 9.8
	t("feel: overlapping buttons drive one limb within its pull cap", worst_total > 0.0 and worst_total <= budget * 1.001, "%.0f of %.0f N" % [worst_total, budget])
	# 4. A foot, on a fresh climber: lifts off and follows the cursor; the other foot stays.
	d.clear()
	c = spawn(Vector2(-3.0, 0.05))
	d = c.driver
	await seconds(1.0)
	var H := c.limb_root(2)
	var fgoal := H + Vector2(-0.6, -0.35)
	d.point_limb(2, true, fgoal)
	await seconds(0.8)
	t("feel: a held foot lifts off and follows the cursor (within 20 cm)", c.limb_end(2).distance_to(fgoal) < 0.20 and not (c.limbs[2].grab_other != null), "%.3f m off" % c.limb_end(2).distance_to(fgoal))
	t("feel: the other foot stays stuck", (c.limbs[3].grab_other != null))
	var lo := INF
	var hi := -INF
	for k in 120:
		var j: Dictionary = c.joints["knee_r"]
		var rel := rad_to_deg(wrapf(Climber.angle_of(j.b) - Climber.angle_of(j.a), -PI, PI))
		lo = minf(lo, rel)
		hi = maxf(hi, rel)
		await get_tree().physics_frame
	t("feel: the standing knee buckles sideways under the lean (past 10 deg)", maxf(absf(lo), absf(hi)) > 10.0, "%.0f .. %.0f deg" % [lo, hi])
	d.clear()
	await seconds(0.5)
	# 4b. Pull yourself up with ONE limb (Parker 11-07: "I am having trouble moving
	# myself upwards with just a limb"): hang by the left hand from a bar, then
	# drag the right hand straight up, out of reach. The body must rise.
	var hc := spawn(Vector2(-6.0, 3.0))
	var hd: Drivers.ScriptDriver = hc.driver
	var hbar := bar_at(hc.limb_end(0))
	hc.attach(0, hbar)
	await seconds(2.0)
	var y0 := hc.centre_of_mass().y
	var rise := 0.0
	for k in int(1.2 * Engine.physics_ticks_per_second):
		hd.point_limb(1, true, hc.limb_root(1) + Vector2(0.0, 3.0))
		await get_tree().physics_frame
		rise = maxf(rise, hc.centre_of_mass().y - y0)
	print("INFO feel: one-hand pull-up rise %.2f m" % rise)
	t("feel: one held hand pulls the hanging body up (COM rises 25 cm or more)", rise > 0.25, "%.2f m" % rise)
	hd.clear()
	await seconds(0.3)
	# ... and with a FOOT: hang by the left hand, drag the right foot up, out of reach.
	var fc := spawn(Vector2(-9.0, 3.0))
	var fd: Drivers.ScriptDriver = fc.driver
	fc.attach(0, bar_at(fc.limb_end(0)))
	await seconds(2.0)
	var fy0 := fc.centre_of_mass().y
	var frise := 0.0
	for k in int(1.2 * Engine.physics_ticks_per_second):
		fd.point_limb(3, true, fc.limb_root(3) + Vector2(0.0, 3.0))
		await get_tree().physics_frame
		frise = maxf(frise, fc.centre_of_mass().y - fy0)
	print("INFO feel: one-foot pull-up rise %.2f m" % frise)
	t("feel: one held foot lifts the hanging body (COM rises 15 cm or more)", frise > 0.15, "%.2f m" % frise)
	fd.clear()
	await seconds(0.3)
	# THE SOFT FOLD (Parker 11-08): an elbow turns all the way round (no stop), but a
	# deep fold pushes back. Twist a forearm hard and steadily: it must pass 180.
	var tw := spawn(Vector2(14.0, 8.0))
	for b in tw.bodies.values():
		(b as RigidBody3D).gravity_scale = 0.0
	tw.attach(1, bar_at(tw.limb_end(1)))  # the other hand on a bar: attached, so the held arm drives
	(tw.driver as Drivers.ScriptDriver).set_limb(0, true)  # the twisted arm is the one held
	await frames(2)
	var ej: Dictionary = tw.joints["elbow_l"]
	var last := wrapf(Climber.angle_of(ej.b) - Climber.angle_of(ej.a), -PI, PI)
	var start := last
	var turned := 0.0  # the elbow's unwrapped turn
	for k in int(2.0 * Engine.physics_ticks_per_second):
		var fore: RigidBody3D = tw.bodies["arm_l_lo"]
		var up: RigidBody3D = tw.bodies["arm_l_up"]
		var tq := fore.mass * 9.8 * 8.0  # about a held hand's pull at the elbow
		fore.apply_torque(Vector3(0, 0, tq))
		up.apply_torque(Vector3(0, 0, -tq))  # a twist across the elbow, not a spin of the body
		await get_tree().physics_frame
		var rel := wrapf(Climber.angle_of(ej.b) - Climber.angle_of(ej.a), -PI, PI)
		turned += angle_difference(last, rel)
		last = rel
	t("feel: an elbow turns through 180 under a steady twist (360 degrees, no stop)", absf(start + turned) > PI, "turned %.0f deg from %.0f" % [rad_to_deg(turned), rad_to_deg(start)])
	t("feel: a deep fold pushes back (Feel fold_resistance is on)", Feel.get_k("fold_resistance") > 0.0)
	tw.remove()
	# THE ANKLE STOP (Parker 11-09): twist a foot hard both ways; its ankle stays
	# within the 30 degree stop (a few degrees of give under the shove).
	var ak := spawn(Vector2(18.0, 8.0))
	for b in ak.bodies.values():
		(b as RigidBody3D).gravity_scale = 0.0
	await frames(2)
	var aj: Dictionary = ak.joints["ankle_l"]
	var worst_ankle := 0.0
	for k in int(1.6 * Engine.physics_ticks_per_second):
		var foot: RigidBody3D = ak.bodies["foot_l"]
		var shin: RigidBody3D = ak.bodies["leg_l_lo"]
		var tq := foot.mass * 9.8 * 3.0 * (1.0 if k < 96 else -1.0)
		foot.apply_torque(Vector3(0, 0, tq))
		shin.apply_torque(Vector3(0, 0, -tq))
		await get_tree().physics_frame
		worst_ankle = maxf(worst_ankle, absf(rad_to_deg(wrapf(Climber.angle_of(aj.b) - Climber.angle_of(aj.a), -PI, PI))))
	t("feel: a foot twisted hard stays within the ankle stop (30 deg, a little give)", worst_ankle < Climber.ANKLE_LIMIT_DEG + 6.0, "worst %.1f deg" % worst_ankle)
	ak.remove()
	# THE SLIP (Parker 11-09): a stuck foot, then a stuck hand, is twisted hard both
	# ways by its shin / forearm. The limb swings well past the 30 degree stop because
	# the end turns on its hold, and the ankle / wrist itself stays within the stop.
	for case in [[2, "leg_l_lo", "ankle_l", "foot"], [0, "arm_l_lo", "wrist_l", "hand"]]:
		var sc := spawn(Vector2(24.0 + 4.0 * float(case[0]), 8.0))
		for b in sc.bodies.values():
			(b as RigidBody3D).gravity_scale = 0.0
		await frames(2)
		sc.attach(case[0], bar_at(sc.limb_end(case[0])))
		await frames(2)
		var lever: RigidBody3D = sc.bodies[case[1]]
		var sj: Dictionary = sc.joints[case[2]]
		var prev := Climber.angle_of(lever)
		var swung := 0.0
		var most := 0.0
		var least := 0.0
		var back_most := 0.0
		var worst_stop := 0.0
		for k in int(4.0 * Engine.physics_ticks_per_second):
			var tq := lever.mass * 9.8 * 6.0 * (1.0 if k < 2 * Engine.physics_ticks_per_second else -1.0)
			lever.apply_torque(Vector3(0, 0, tq))
			await get_tree().physics_frame
			var now := Climber.angle_of(lever)
			swung += angle_difference(prev, now)
			prev = now
			# Each push measured from where it began (the first can carry the limb a long way round).
			if k < 2 * Engine.physics_ticks_per_second:
				most = maxf(most, swung)
				least = swung
			else:
				back_most = minf(back_most, swung - least)
			worst_stop = maxf(worst_stop, absf(rad_to_deg(wrapf(Climber.angle_of(sj.b) - Climber.angle_of(sj.a), -PI, PI))))
		t("feel: a stuck %s turns on its hold, so the limb swings past the stop both ways (60 deg+)" % case[3], rad_to_deg(most) > 60.0 and rad_to_deg(back_most) < -60.0 and sc.limbs[case[0]].grab.is_valid(), "%+.0f / %+.0f deg" % [rad_to_deg(most), rad_to_deg(back_most)])
		t("feel: ...and its %s stays within the stop meanwhile" % case[2].get_slice("_", 0), worst_stop < 36.0, "worst %.1f deg" % worst_stop)
		sc.remove()
	# THE DRAWN WRIST (Parker 11-09): the hand you steer turns freely, but its mesh is
	# drawn within the 30 degree stop. A climber with the model, its left hand turned 100
	# degrees back about the wrist: the mesh sits 30 degrees off the forearm.
	var dw: Climber = ClimberScript.new()
	dw.climber_id = _next_id
	_next_id += 1
	add_child(dw)
	dw.build(Vector2(40.0, 8.0), world, GameScript.KNIGHT)
	dw.driver = Drivers.ScriptDriver.new()
	for b in dw.bodies.values():
		(b as RigidBody3D).gravity_scale = 0.0
	await frames(2)
	var dwj: Dictionary = dw.joints["wrist_l"]
	var dhand: RigidBody3D = dw.bodies["hand_l"]
	var dw2: Vector2 = Climber.xf2(dwj.a) * (dwj.local_a as Vector2)
	var dpivot := Vector3(dw2.x, dw2.y, 0.0)
	var dbent := Basis(Vector3.BACK, deg_to_rad(100.0))
	dhand.freeze = true
	dhand.global_transform = Transform3D(dbent * dhand.global_basis, dpivot + dbent * (dhand.global_position - dpivot))
	dw._draw_wrists()
	var dmesh: Node3D = dw._hand_meshes["hand_l"][0]
	var phys := rad_to_deg(wrapf(Climber.angle_of(dhand) - Climber.angle_of(dwj.a), -PI, PI))
	var dturn: Transform3D = dmesh.transform * (dw._hand_meshes["hand_l"][1] as Transform3D).affine_inverse()
	var drawn := phys + rad_to_deg(atan2(dturn.basis.x.y, dturn.basis.x.x))
	t("feel: a hand bent past the stop is drawn at the stop (30 deg)", absf(absf(drawn) - Climber.WRIST_LIMIT_DEG) < 3.0 and absf(phys) > 60.0, "drawn %.1f deg, physics %.1f deg" % [drawn, phys])
	dw.remove()
	# 5. Loose in the air, a held limb isn't pulled anywhere.
	var air := spawn(Vector2(4.0, 6.0))
	var ad: Drivers.ScriptDriver = air.driver
	await frames(2)
	var before := air.limb_end(0) - air.limb_root(0)
	ad.point_limb(0, true, air.limb_root(0) + Vector2(-0.6, 0.6))
	await seconds(0.3)
	var moved := (air.limb_end(0) - air.limb_root(0)).distance_to(before)
	t("feel: loose in the air, a held limb isn't pulled (under 10 cm)", moved < 0.10 and not air.is_attached(), "%.3f m" % moved)

func _run_recovery() -> void:
	var c := spawn(Vector2.ZERO)
	# Lay the climber sideways across a narrow ledge with its ends clear.
	var pivot := (c.bodies["chest"] as RigidBody3D).global_position
	var turn := Basis(Vector3.BACK, PI / 2.0)
	for b: RigidBody3D in c.bodies.values():
		b.global_transform = Transform3D(turn * b.global_basis, turn * (b.global_position - pivot) + Vector3.UP)
		Climber.sync_server(b)
	static_box(Vector2(0, 0.74), Vector2(0.08, 0.10))
	var d: Drivers.ScriptDriver = c.driver
	# Wait for contact instead of assuming a fall time at a particular gravity.
	for tick in 240:
		await frames(1)
		if c._touching_solid():
			break
	var drive_ticks := 0
	var loose_ticks := 0
	for tick in 100:
		d.set_limb(3, true, Vector2.from_angle(TAU * tick / 48.0))
		await frames(1)
		if not c.is_attached():
			loose_ticks += 1
			if c._drag_total > 0.001:
				drive_ticks += 1
	t("recovery: sweeping B while supported without a grip supplies no propulsion", loose_ticks > 0 and drive_ticks == 0, "%d powered ticks out of %d loose" % [drive_ticks, loose_ticks])

func _run_freeflight() -> void:
	var tuned := Feel.get_k("free_gravity_multiplier")
	var rises := []
	for multiplier in [1.0, tuned]:
		Feel.set_k("free_gravity_multiplier", multiplier)
		var c := spawn(Vector2(0, 5))
		var bar := bar_at(c.limb_end(0))
		c.attach(0, bar)
		await frames(3)
		var body: RigidBody3D = c.bodies["chest"]
		t("fling: swing uses latched gravity", is_equal_approx(body.gravity_scale, Feel.get_k("gravity_scale") * Feel.get_k("latched_gravity_multiplier")))
		c.release(0)
		bar.queue_free()
		var start := c.centre_of_mass().y
		var peak := start
		for b: RigidBody3D in c.bodies.values():
			b.linear_velocity = Vector3(2, 4, 0)
		for tick in Engine.physics_ticks_per_second:
			await frames(1)
			peak = maxf(peak, c.centre_of_mass().y)
		t("fling: release switches to free-flight gravity", is_equal_approx(body.gravity_scale, Feel.get_k("gravity_scale") * multiplier))
		rises.append(peak - start)
		var catch_bar := bar_at(c.limb_end(1))
		c.attach(1, catch_bar)
		await frames(2)
		t("fling: catching restores latched gravity", is_equal_approx(body.gravity_scale, Feel.get_k("gravity_scale") * Feel.get_k("latched_gravity_multiplier")))
		c.remove()
		catch_bar.queue_free()
		await frames(2)
	t("fling: same launch rises higher with free-flight gravity", rises[1] > rises[0] * 1.1, "%.2f m -> %.2f m" % rises)


func _run_swing() -> void:
	var c := spawn(Vector2(0, 5))
	var anchor := bar_at(c.limb_end(0))
	c.attach(0, anchor)
	# The bar sits at the hand on the hip; the new climber's feet stand wide (11-18), so
	# its idle left foot hangs right under that bar, touches it and holds the body up.
	# The idle foot passes through it: the check is one anchored hand, one pumping foot.
	c.bodies["foot_l"].add_collision_exception_with(anchor)
	var d: Drivers.ScriptDriver = c.driver
	await seconds(1.0)
	var previous := c.centre_of_mass()
	var release_speed := 0.0
	var peak_speed := 0.0
	# Pump the opposite foot across the bottom and up the far side of the arc.
	for tick in 180:
		var phase := TAU * float(tick) / 96.0
		d.set_limb(3, true, Vector2(cos(phase), sin(phase)))
		await frames(1)
		var centre := c.centre_of_mass()
		release_speed = (centre.y - previous.y) * Engine.physics_ticks_per_second
		previous = centre
		peak_speed = maxf(peak_speed, release_speed)
		if tick > 6 and release_speed > 1.0 and release_speed < peak_speed:
			break
	# Transfer control to the anchor hand to release exactly as a player would.
	d.set_limb(0, true)
	await frames(2)
	t("swing: the last grip releases on the button handoff", not c.is_attached())
	var takeoff := c.centre_of_mass().y
	var peak := takeoff
	for tick in Engine.physics_ticks_per_second * 2:
		await frames(1)
		if c.is_attached():
			break
		peak = maxf(peak, c.centre_of_mass().y)
	t("swing: a single foot pumps an upward launch from one anchored hand", peak > takeoff + 0.18 and release_speed > 1.0, "upward %.2f m/s, rise %.2f m" % [release_speed, peak - takeoff])


func _run_horizontal() -> void:
	await _horizontal_trials()


func _horizontal_trials() -> Array:
	var trials := []
	for anchor_limb in [0, 2]:
		var c := spawn(Vector2(0, 6))
		if anchor_limb == 2:
			# Bend the free leg away so it cannot plant on the same foothold.
			var leg: Dictionary = c.limbs[3].def
			var hip := c.limb_root(3)
			var spread := Basis(Vector3.BACK, PI / 2.0)
			var hip3 := Vector3(hip.x, hip.y, 0)
			for name in [leg.up, leg.lo, leg.end]:
				var piece: RigidBody3D = c.bodies[name]
				piece.global_transform = Transform3D(spread * piece.global_basis, hip3 + spread * (piece.global_position - hip3))
				Climber.sync_server(piece)
		var anchor_pos := c.limb_end(anchor_limb)
		var radius := c.centre_of_mass() - anchor_pos
		var turn := Basis(Vector3.BACK, -radius.angle())
		var pivot := Vector3(anchor_pos.x, anchor_pos.y, 0)
		for body: RigidBody3D in c.bodies.values():
			body.global_transform = Transform3D(turn * body.global_basis, pivot + turn * (body.global_position - pivot))
			Climber.sync_server(body)
		# Touch the outer edge of just this extremity, like a narrow peg.
		var outward := (anchor_pos - c.limb_end(anchor_limb + 1)).normalized()
		var bar := static_box(anchor_pos + outward * c.limbs[anchor_limb].end_r, Vector2(0.015, 0.015))
		c.attach(anchor_limb, bar)
		var start := c.centre_of_mass().y
		var d: Drivers.ScriptDriver = c.driver
		d.set_limb(1, true, Vector2(0, 1))  # The 3D play plane is y-up.
		var release_speed := 0.0
		var lift_ticks := 0
		for tick in 60:
			await frames(1)
			lift_ticks += 1
			if c.centre_of_mass().y > start + 0.25:
				break
		t("horizontal: only the intended extremity holds the peg", c.stuck_count() == 1)
		var rise := c.centre_of_mass().y - start
		d.set_limb(anchor_limb, true)
		await frames(2)
		t("horizontal: switching to the anchor releases it", not c.is_attached())
		# Isolate ballistic rise from any later regrab of the starting peg.
		bar.queue_free()
		var launch := c.centre_of_mass().y
		for body: RigidBody3D in c.bodies.values():
			release_speed += body.mass * body.linear_velocity.y / c.total_mass
		var peak := launch
		for tick in 100:
			if c.is_attached():
				break
			peak = maxf(peak, c.centre_of_mass().y)
			await frames(1)
		trials.append(Vector3(float(lift_ticks) / Engine.physics_ticks_per_second, release_speed, peak - launch))
		t("horizontal: one grip lifts the torso and releases upward", rise > 0.20 and release_speed > 1.5 and peak - launch > 0.3, "anchor %d, lift %.2f m in %d ticks, launch %.2f m/s, airborne rise %.2f m" % [anchor_limb, rise, lift_ticks, release_speed, peak - launch])
		c.remove()
		await frames(2)
	return trials


func _run_floor() -> void:
	ground()
	var c := spawn(Vector2.ZERO)
	# Head and shoulders land first with all four ends clear of the flat deck.
	var head: RigidBody3D = c.bodies["head"]
	var origin := head.global_position
	var turn := Basis(Vector3.BACK, PI - 0.18)
	for piece: RigidBody3D in c.bodies.values():
		piece.global_transform = Transform3D(turn * piece.global_basis, turn * (piece.global_position - origin) + Vector3.UP * 0.22)
		Climber.sync_server(piece)
	var d: Drivers.ScriptDriver = c.driver
	var supported_ticks := 0
	var powered_ticks := 0
	for tick in 480:
		d.set_limb(3, true, Vector2.from_angle(TAU * tick / 48.0))
		await frames(1)
		if c.is_attached():
			break
		if c._touching_solid():
			supported_ticks += 1
			if c.limbs[3].driving or c._drag_total > 0.001:
				powered_ticks += 1
	t("floor: B cannot propel a body resting on the deck without a grip", supported_ticks > 0 and powered_ticks == 0, "%d powered ticks out of %d supported" % [powered_ticks, supported_ticks])
	for tick in 120:
		if c.stuck_count() > 0:
			break
		await frames(1)
	t("floor: an inactive extremity settles into a grip on the deck", c.stuck_count() > 0)


func _run_pace() -> void:
	var main := preload("res://game/main.gd").new()
	main.screen = "hud"
	var baseline := await _horizontal_trials()
	main._on_phase("between")
	main._on_phase("turn")
	await frames(3)
	var slower := await _horizontal_trials()
	for i in baseline.size():
		var before: Vector3 = baseline[i]
		var after: Vector3 = slower[i]
		t("pace: release window expands and launch is preserved", absf(after.x - before.x * 1.25) <= 1.01 / Engine.physics_ticks_per_second and absf(after.y - before.y) < 0.05 and absf(after.z - before.z) < 0.05, "%.0f -> %.0f ms, %.2f -> %.2f m apex" % [before.x * 1000, after.x * 1000, before.z, after.z])
	var g := Game.new()
	add_child(g)
	g.phase = "turn"
	g.clock = 10.0
	g._clock_t = 10.0
	await frames(Engine.physics_ticks_per_second)
	t("pace: the round clock counts real seconds", absf(g.clock - 9.0) < 0.001)
	g.free()
	main._on_phase("over")
	t("pace: ending a match restores the engine clock", Engine.physics_ticks_per_second == 120 and is_equal_approx(Engine.time_scale, 1.0))
	main.free()


func _run_fullreach() -> void:
	await _check_reach(1.0)


func _run_partialreach() -> void:
	for magnitude in [Feel.get_k("stick_deadzone") + 0.001, 0.35, 0.5, 0.65, 0.8, 0.86, 0.88, 0.89, 0.9, 0.91, 0.99]:
		await _check_reach(magnitude)


func _check_reach(magnitude: float) -> void:
	var main := preload("res://game/main.gd").new()
	main.screen = "hud"
	main._on_phase("turn")
	await frames(3)
	# Two holds keep the torso supported without putting the reaching end on a surface.
	for i in 4:
		var c := spawn(Vector2(0, 5))
		var anchors: Array = []
		for j in ([2, 3] if i < 2 else [1 - (i % 2), i ^ 1]):
			var bar := bar_at(c.limb_end(j))
			anchors.append(bar)
			c.attach(j, bar)
		var d: Drivers.ScriptDriver = c.driver
		var dir := Vector2(-1.0 if i % 2 == 0 else 1.0, 0.6 if i < 2 else -0.6).normalized()
		d.set_limb(i, true, dir, magnitude)
		await seconds(2.0)
		var end: RigidBody3D = c.bodies[c.limbs[i].def.end]
		var previous := c.limb_end(i) - c.limb_root(i)
		var last_step := Vector2.ZERO
		var previous_angle := Climber.angle_of(end)
		var last_turn := 0.0
		var jitter := 0.0
		var twist := 0.0
		for tick in 120:
			await frames(1)
			var pos := c.limb_end(i) - c.limb_root(i)
			var step := pos - previous
			var angle := Climber.angle_of(end)
			var turn := angle_difference(previous_angle, angle)
			if tick > 0:
				jitter = maxf(jitter, (step - last_step).length())
				twist = maxf(twist, absf(turn - last_turn))
			previous = pos
			last_step = step
			previous_angle = angle
			last_turn = turn
		var extension := previous.dot(dir) / float(c.limbs[i].l1 + c.limbs[i].l2)
		var minimum := float(c.limbs[i].min_reach) / float(c.limbs[i].l1 + c.limbs[i].l2)
		var expected := clampf(magnitude * Feel.get_k("stick_reach"), minimum, 1.0)
		t("a sustained pull reaches the stick target smoothly", absf(extension - expected) < 0.10 and jitter < 0.003 and twist < deg_to_rad(3.0), "limb %d, %.1f%% stick, %.0f%% reach, %.1f mm and %.1f deg frame-step variation" % [i, 100 * magnitude, 100 * extension, jitter * 1000, rad_to_deg(twist)])
		c.remove()
		for bar in anchors:
			bar.queue_free()
		await frames(2)
	main._on_phase("over")
	main.free()


func _run_neutral() -> void:
	for i in 4:
		var c := spawn(Vector2(0, 5))
		var anchors := []
		for j in ([2, 3] if i < 2 else [1 - (i % 2), i ^ 1]):
			var bar := bar_at(c.limb_end(j))
			anchors.append(bar)
			c.attach(j, bar)
		var d: Drivers.ScriptDriver = c.driver
		var base: RigidBody3D = c.joints[c.limbs[i].def.root].a
		var end: RigidBody3D = c.bodies[c.limbs[i].def.end]
		for action in ["press", "recenter", "reselect bent limb"]:
			if action == "reselect bent limb":
				d.set_limb(i, false)
				await frames(3)
			elif action == "recenter":
				d.set_limb(i, true, Vector2(1 if i % 2 else -1, 0.4), 0.45)
				await frames(40)
				t("neutral: steering resumes without a second press", c._drag_total > 0.0)
			d.set_limb(i, true)
			await frames(2)
			var rest := base.to_local(end.global_position)
			var rotation := Climber.angle_of(end) - Climber.angle_of(base)
			var drift := 0.0
			var twist := 0.0
			var drag := 0.0
			for tick in 120:
				await frames(1)
				drag = maxf(drag, c._drag_total)
				if tick >= 24:
					drift = maxf(drift, rest.distance_to(base.to_local(end.global_position)))
					twist = maxf(twist, absf(angle_difference(rotation, Climber.angle_of(end) - Climber.angle_of(base))))
			t("neutral: selected limb waits in its body-relative pose", drag == 0 and drift < 0.05 and twist < deg_to_rad(12), "limb %d, %s, %.3f m, %.1f deg, %.1f N drag" % [i, action, drift, rad_to_deg(twist), drag])
		c.remove()
		for bar in anchors:
			bar.queue_free()
		await frames(2)


func _run_selffold() -> void:
	for i in 4:
		var c := spawn(Vector2(0, 6))
		var ld: Dictionary = c.limbs[i].def
		c.set_physics_process(false)
		for name in c.bodies:
			var b: RigidBody3D = c.bodies[name]
			b.gravity_scale = 0
			b.freeze = name not in [ld.up, ld.lo, ld.end]
		var root: Dictionary = c.joints[ld.root]
		var mid: Dictionary = c.joints[ld.mid]
		for j in [root, mid]:
			PhysicsServer3D.hinge_joint_set_param(j.rid, PhysicsServer3D.HINGE_JOINT_MOTOR_MAX_IMPULSE, 2.0)
		PhysicsServer3D.hinge_joint_set_param(root.rid, PhysicsServer3D.HINGE_JOINT_MOTOR_TARGET_VELOCITY, 5.0 * Climber.MOTOR_SIGN)
		var previous := Climber.angle_of(root.b)
		var travel := 0.0
		for tick in 220:
			await frames(1)
			var angle := Climber.angle_of(root.b)
			travel += angle_difference(previous, angle)
			previous = angle
		t("fold: the whole limb can revolve past 360 degrees", travel > TAU, "%s %.0f deg" % [ld.id, rad_to_deg(travel)])
		PhysicsServer3D.hinge_joint_set_param(root.rid, PhysicsServer3D.HINGE_JOINT_MOTOR_TARGET_VELOCITY, 0)
		for direction in [1.0, -1.0]:
			PhysicsServer3D.hinge_joint_set_param(mid.rid, PhysicsServer3D.HINGE_JOINT_MOTOR_TARGET_VELOCITY, direction * 7.0 * Climber.MOTOR_SIGN)
			var worst := 0.0
			for tick in 180:
				await frames(1)
				var fold := rad_to_deg(angle_difference(Climber.angle_of(mid.a), Climber.angle_of(mid.b)))
				worst = maxf(worst, absf(fold))
				if tick == 179:
					# (Parker 11-07 and 11-08: elbows and knees turn freely all the way round, no stop)
					t("fold: an elbow or knee turns all the way round, no stop", worst > 175.0, "%s max %.0f deg" % [ld.mid, worst])
		c.remove()
		await frames(2)


func _run_chair() -> void:
	var g := make_game("practice", 1, 50.0, "plaza")
	await wait_phase(g, "turn")
	await seconds(1)
	var c: Climber = g.climbers[g.live[0]]
	var npc := g.partner
	t("practice: chair and upright partner spawn outside the scoring roster", g.chair != null and npc != null and g.live.size() == 1 and npc.piece_top("head") > 1.40, npc.piece_top("head"))
	var d: Drivers.ScriptDriver = c.driver
	c.attach(0, npc.bodies["chest"])
	t("practice: partner can be grappled", (c.limbs[0].grab_other != null))
	c.release_all()
	t("chair: pickup floats over the center line", g.chair.in_bubble and g.chair.freeze and is_zero_approx(g.chair.position.x) and g.chair.position.y > g.line)
	var setup_pose := c.pose()
	var offset := Climber.pos2(g.chair) - c.limb_end(2)
	for k in range(0, setup_pose.size(), 3):
		setup_pose[k] += offset.x
		setup_pose[k+1] += offset.y
	c.apply_pose(setup_pose)
	var foot: RigidBody3D = c.bodies["foot_l"]
	var piece_mass := foot.mass
	d.point_limb(2, true, Climber.pos2(g.chair) + Vector2(0.18, 0.02))
	for tick in 240:
		await frames(1)
		if g.chair.holder == c.climber_id:
			break
	t("chair: reaching with an active foot collects the floating chair", g.chair.holder == c.climber_id)
	if g.chair.holder == c.climber_id:
		d.set_limb(2, true, Vector2(-1, 1).normalized())
		await frames(30)
		t("chair: held without mass or collision load", foot.mass == piece_mass and not g.chair.freeze and g.chair.collision_mask == (Climber.LAYER_WORLD | Climber.LAYER_FROZEN) and g.chair.get_collision_exceptions().has(foot))
		var head: RigidBody3D = npc.bodies["head"]
		# Independently rotating a wrist/ankle in place must never flip the prop.
		for tick in 100:
			g.chair.follow(c, 1.0 / 120)
		var stable := g.chair.global_transform
		var saved := foot.global_transform
		foot.global_basis = Basis(Vector3.BACK, PI) * foot.global_basis
		g.chair.follow(c, 1.0 / 120)
		t("chair: endpoint roll in place cannot flip the carried model", stable.is_equal_approx(g.chair.global_transform))
		foot.global_transform = saved
		var shin: RigidBody3D = npc.bodies["leg_l_lo"]
		g.chair.global_transform = Transform3D(Basis.IDENTITY, shin.global_position + Vector3(-0.30, -0.45, 0))
		g.chair.previous = g.chair.global_transform
		g.chair.previous.origin.x -= 0.065
		var low_hit := g.chair.sweep_hits(1.0 / 120, c.climber_id)
		t("chair: a low strike selects the leg or foot", low_hit.has(-2) and low_hit[-2].piece in ["leg_l_lo", "foot_l", "leg_r_lo", "foot_r"], low_hit)
		g.chair.recent_hits.clear()
		# Graze the side of the head, away from the torso, while sweeping right.
		g.chair.global_transform = Transform3D(Basis.IDENTITY, head.global_position + Vector3(-0.28, 0.51, 0))
		g.chair.previous = g.chair.global_transform
		t("chair: resting contact does not strike", g.chair.sweep_hits(1.0 / 120, c.climber_id).is_empty())
		g.chair.previous.origin.x -= 0.06
		var hits := g.chair.sweep_hits(1.0 / 120, c.climber_id)
		t("chair: head strike carries direction and a local contact point", hits.has(-2) and hits[-2].piece == "head" and hits[-2].impulse.x > 0 and hits[-2].offset.length() > 0.01, hits)
		if hits.has(-2):
			var before := head.linear_velocity
			g._apply_chair_hits(hits)
			await frames(2)
			t("chair: head recoils like a normal player", head.linear_velocity.x > before.x + 0.2)
		for direction in [-1.0, 1.0]:
			g.chair.pick_up(c, 2)
			foot.linear_velocity = Vector3(direction * 3.0, 0.3, 0)
			g.chair.carry_velocity = Vector3(-direction * 3.0, 0, 0)
			g.chair.linear_velocity = foot.linear_velocity
			g.chair.drop(c, 1.0 / 120)
			t("chair: release preserves current flight despite stale carry samples", g.chair.linear_velocity.x * direction > 2.0)
		d.clear()
	# Start the dropped chair balanced on its thin side, not already face-down.
	g.chair.global_transform = Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(-3, 0.28, 0))
	Climber.sync_server(g.chair)
	g.chair.linear_velocity = Vector3.ZERO
	g.chair.angular_velocity = Vector3.ZERO
	g.chair.sleeping = false
	await seconds(4)
	t("chair: an edge landing settles onto a broad face", absf(g.chair.global_basis.z.y) > 0.94, g.chair.global_basis.z.y)
	# Release normal terrain grips before placing the partner outside the arena.
	npc.release_all()
	var pose := npc.pose()
	var player_before: int = g.live[0]
	for k in range(0, pose.size(), 3):
		pose[k] += float(g.stage.row.side_x) + 5.0
	npc.apply_pose(pose)
	await frames(4)
	t("practice: out-of-bounds partner respawns without advancing the turn", g.partner != null and g.partner != npc and not g.stage.out_of_bounds(g.partner.centre_of_mass()) and g.live[0] == player_before and g.phase == "turn", [g.partner != null, g.partner != npc, g.partner.centre_of_mass() if g.partner != null else Vector2.ZERO, g.live[0], player_before, g.phase])
	g.end_match()
	t("practice: leaving removes chair and partner", g.chair == null and g.partner == null)
	g.queue_free()
	await frames(2)


func _run_wrestling() -> void:
	var floor_body := static_box(Vector2(0,-0.2), Vector2(8,0.2))
	var c := spawn(Vector2(0,0.05))
	var ground := spawn(Vector2(3,0.05))
	ground.freeze()
	c.attach(2,ground.bodies["chest"])
	for i in 5:
		c._incoming_pull = c.total_mass * 9.8 * 0.5
		c._physics_process(0.01)
	t("wrestling: a light tug preserves a tower grip", (c.limbs[2].grab_other != null))
	for i in 12:
		c._incoming_pull = c.total_mass * 9.8 * 3.0
		c._physics_process(0.01)
	t("wrestling: old break force no longer detaches a terrain grip", c.limbs[2].grab_other != null)
	c._pull_load = 0.0
	for i in 12:
		c._incoming_pull = c.total_mass * 9.8 * 6.0
		c._physics_process(0.01)
	t("wrestling: a sustained hard pull peels the live grip", not (c.limbs[2].grab_other != null) and c.limbs[2].regrip > 0)
	var attacker := spawn(Vector2(0.6, 0.05))
	attacker.attach(2, floor_body)
	var end: RigidBody3D = attacker.bodies["hand_l"]
	var target: RigidBody3D = c.bodies["chest"]
	attacker.attach(0, target)
	var original := target.global_position
	target.global_position.x += 0.035
	attacker._tick_live_contact(0, 1.0 / 120)
	t("player contact: a modest tug transfers force and holds", attacker.limbs[0].grab_climber == c and attacker.limbs[0].contact_force.x < -1.0)
	# Load the connection enough to peel the target from its footing while
	# the live contact remains intact. Hold the displacement fixed for this load test.
	c.attach(2, ground.bodies["chest"])
	var pull_per_metre := (attacker.limbs[0].contact_force as Vector3).length() / 0.035
	target.global_position = original + Vector3.RIGHT * (2.8 * c.total_mass * 9.8 / pull_per_metre)
	for tick in 100:
		if c.limbs[2].grab_other == null or attacker.limbs[0].grab_other == null:
			break
		attacker._tick_live_contact(0, 1.0 / 120)
		c._physics_process(1.0 / 120)
	t("player contact: a sustained shove can peel the opponent off their footing", c.limbs[2].grab_other == null and attacker.limbs[0].grab_climber == c, "foot free %s, contact load %.1f N" % [c.limbs[2].grab_other == null, attacker.limbs[0].contact_force.length()])
	target.global_position = original + Vector3.RIGHT * 0.54
	for tick in 240:  # (the strain is what the grip really pulls with, the cap at most: a second and a bit at the cap, 12-02)
		if attacker.limbs[0].grab_other == null:
			break
		attacker._tick_live_contact(0, 1.0 / 120)
	t("player contact: continued tension peels only the loaded live contact", attacker.limbs[0].grab_other == null and attacker.limbs[0].regrip > 0 and attacker.limbs[2].grab_other == floor_body)
	target.global_position = original
	attacker.release_all()
	c.attach(2,floor_body)
	c.knock_out()
	t("KO: all grips release and steering stops", c.knockout_left > 0 and c.stuck_count() == 0 and c.active_limb() == -1)
	await seconds(2)
	t("KO: player recovers", c.knockout_left == 0)
	var faller := spawn(Vector2(-3, 3))
	var upside_down := faller.pose()
	for k in range(0,upside_down.size(),3):
		upside_down[k] = -6.0 - upside_down[k]
		upside_down[k+1] = 7.8 - upside_down[k+1]
		upside_down[k+2] += PI
	faller.apply_pose(upside_down)
	faller.live_time = 1
	for body: RigidBody3D in faller.bodies.values():
		body.linear_velocity = Vector3.DOWN * 11.0
	var knocked_down := false
	for tick in 100:
		await frames(1)
		if faller.knockout_left > 0:
			knocked_down = true
			break
	t("KO: a hard head-first landing leaves the climber conscious", not knocked_down and faller.bodies["head"].global_position.y < 1.0)
	ground.knock_out()
	t("wrestling: locked pieces stay frozen", ground.state == Climber.State.FROZEN and ground.knockout_left == 0)


func _run_chairwear() -> void:
	var g := make_game("practice", 1, 50.0, "plaza", true)
	await wait_phase(g, "turn")
	var chair := g.chair
	var c: Climber = g.climbers[g.live[0]]
	var head: RigidBody3D = g.partner.bodies["head"]
	g._chair_impact(g.partner, "head", Vector3.ZERO, Vector3.RIGHT * head.mass * 5.0)
	t("KO: a hard chair strike knocks out the practice partner", g.partner.knockout_left > 0)
	var rival := spawn(Vector2(-3, 5))
	rival.climber_id = 99
	g.climbers[rival.climber_id] = rival
	t("wear: both dent thresholds fall in their allowed windows", chair.dent_hits.x in [8,9,10] and chair.dent_hits.y in [11,12,13])
	var contact := Transform3D(Basis.IDENTITY, head.global_position + Vector3(-0.28, 0.51, 0))
	var clear := contact
	clear.origin.x -= 2.0
	var paths := ["folding_chair.glb", "folding_chair_damage_1.glb", "folding_chair_damage_2.glb"]
	chair.pick_up(c, 0)
	for n in range(1, 21):
		var victim_head: RigidBody3D = head if n % 2 else rival.bodies["head"]
		contact.origin = victim_head.global_position + Vector3(-0.28, 0.51, 0)
		chair.global_transform = clear
		chair.previous = clear
		chair.sweep_hits(0.4, c.climber_id)
		chair.global_transform = contact
		chair.previous = contact
		chair.previous.origin.x -= 0.025  # 3 m/s: a real light hit, above the contact threshold.
		var light := chair.sweep_hits(1.0 / 120, c.climber_id)
		g._apply_chair_hits(light)
		t("wear: a light impact lands without advancing wear", light.size() == 1 and chair.hit_count == n - 1)
		chair.global_transform = clear
		chair.previous = clear
		chair.sweep_hits(0.4, c.climber_id)
		chair.global_transform = contact
		chair.previous = contact
		chair.previous.origin.x -= 0.06
		var ignore_id := chair.holder if chair.holder != -1 else chair.thrower
		if chair.holder == -1:
			g._tick_chair(1.0 / 120)
		else:
			g._apply_chair_hits(chair.sweep_hits(1.0 / 120, ignore_id))
		if n == 20:
			t("wear: twentieth hit removes the playable chair immediately", g.chair == null)
			t("wear: separate pieces of the damaged model scatter", is_instance_valid(g.chair_debris) and g.chair_debris.get_child_count() >= 3)
			break
		var stage := int(n >= chair.dent_hits.x) + int(n >= chair.dent_hits.y)
		t("wear: qualifying impact shows the correct model", chair.hit_count == n and chair.model.scene_file_path.get_file() == paths[stage], "hit %d: %s" % [n, chair.model.scene_file_path])
		chair.sweep_hits(0.5, ignore_id)
		chair.previous.origin.x -= 0.06
		t("wear: sustained contact cannot count a second hit", chair.sweep_hits(1.0 / 120, ignore_id).is_empty())
		if n in [1, 19]:
			chair.drop(c, 1.0 / 120)
		if n == 3:
			chair.pick_up(c, 0)
	await seconds(1.6)
	t("wear: fragments despawn and the chair stays gone", not is_instance_valid(g.chair_debris) and g.chair == null)
	g.end_match()
	g.queue_free()
	await frames(2)


# ================================================================ --ring (Parker 11-08)
## The side ropes throw you back harder than you hit them; the plaza floor outside
## the ring is RING OUT, and 3 s later you're back in the ring.
func _run_ring() -> void:
	var g := make_game("tower", 1, 60.0, "plaza", true)  # dressed: the kit ring and its ropes
	var notes: Array = []
	g.announce.connect(func(text, _big): notes.append(str(text)))
	if not await wait_phase(g, "turn", 10.0):
		t("ring: a turn starts", false)
		return
	t("ring: the plaza sets the rope line at the ring's edge", absf(Climber.rope_x - g.stage.ring_half()) < 0.001, "%.2f" % Climber.rope_x)
	var c: Climber = g.live_climbers()[0]
	var bounces := [0]
	c.rope_bounced.connect(func(_at, _sp): bounces[0] += 1)
	var rope: MeshInstance3D = g.stage.ring_kit.find_child("ring_ropes_right", true, false) if g.stage.ring_kit != null else null
	var rest_w := rope.mesh.get_aabb().size.x if rope != null else 0.0
	var rope_peak := 0.0  # how far the rope's middle bows out (mesh width growth)
	# Throw it at the right-hand ropes: standing near them, every piece moving out at 4 m/s.
	c.release_all()
	var shift := Vector3(7.6 - c.centre_of_mass().x, 0.4, 0.0)
	for b in c.bodies.values():
		var rb := b as RigidBody3D
		rb.global_position += shift
		Climber.sync_server(rb)
		rb.linear_velocity = Vector3(4.0, 0.0, 0.0)
	var back := 0.0
	for k in int(1.0 * Engine.physics_ticks_per_second):
		await get_tree().physics_frame
		var v := Vector2.ZERO
		for b in c.bodies.values():
			v += Vector2(b.linear_velocity.x, b.linear_velocity.y) * b.mass
		back = minf(back, v.x / c.total_mass)
		if rope != null:
			rope_peak = maxf(rope_peak, rope.mesh.get_aabb().size.x - rest_w)
	t("ring: the ropes throw you back harder than you hit them (in at 4 m/s)", back < -4.0, "back at %.2f m/s" % back)
	t("ring: the bounce is told (signal) and has five tension sounds", bounces[0] > 0 and Sound.SFX["rope"].size() == 5 and Sound._streams.has("rope_tension_05"), "%d bounces" % bounces[0])
	# BACK THE WAY YOU CAME (Parker 11-09): falling into the ropes at an angle (out at
	# 3 m/s, down at 4 m/s), the bounce throws you back in AND up.
	await seconds(0.5)
	c.release_all()
	var shift2 := Vector3(7.6 - c.centre_of_mass().x, 1.0 - c.centre_of_mass().y, 0.0)
	for b in c.bodies.values():
		var rb := b as RigidBody3D
		rb.global_position += shift2
		Climber.sync_server(rb)
		rb.linear_velocity = Vector3(3.0, -4.0, 0.0)
	var up := -99.0
	var inward := 0.0
	for k in int(0.5 * Engine.physics_ticks_per_second):
		await get_tree().physics_frame
		var v2 := Vector2.ZERO
		for b in c.bodies.values():
			v2 += Vector2(b.linear_velocity.x, b.linear_velocity.y) * b.mass
		v2 /= c.total_mass
		if v2.x < inward:
			inward = v2.x
			up = v2.y
	t("ring: falling into the ropes at an angle bounces you back in and up (out 3, down 4 m/s)", inward < -3.0 and up > 2.0, "back at (%.2f, %.2f) m/s" % [inward, up])
	# ONLY EVER LIFT (Parker 11-09): rising into the ropes you keep rising, never sent down.
	var rising := Climber.rope_throw(Vector2(3.0, 3.0), 1.0)
	var falling := Climber.rope_throw(Vector2(-3.0, -4.0), -1.0)
	t("ring: the rope throw only ever adds lift (rising stays rising, falling turns up)", rising.x < -3.0 and is_equal_approx(rising.y, 3.0) and falling.x > 3.0 and falling.y > 3.9, "%s / %s" % [rising, falling])
	await seconds(0.6)
	var settled: bool = rope != null and rope.mesh == rope.get_meta("rest_mesh", null)
	var rope_voice := rope.get_node_or_null("TensionSound") as AudioStreamPlayer3D
	t("ring: creak stops when rope settles", rope_voice != null and not rope_voice.playing)
	var ends_still: bool = rope != null and absf(rope.position.x) < 99.0  # the node never moves: only its middle bends
	t("ring: the side rope's middle bows out with the hit (its ends stay on the posts) and settles back", rope != null and rope_peak > 0.05 and settled and ends_still, "bowed %.2f m, back %s" % [rope_peak, settled])
	# Inspect the strands halfway from the centre badges to each fixed post.
	for side in [-1, 1]:
		g.stage.bounce_rope(side, 4.0)
	await seconds(0.055)
	t("ring: creak plays while rope is stretched", rope_voice != null and rope_voice.playing and rope_voice.volume_db > -20.0)
	for side in [-1, 1]:
		var strand_mesh: MeshInstance3D = g.stage.ring_kit.find_child("ring_ropes_right" if side > 0 else "ring_ropes_left", true, false)
		var rest: Mesh = strand_mesh.get_meta("rest_mesh")
		var peaks := PackedFloat32Array([0, 0, 0])
		for si in rest.get_surface_count():
			var before: PackedVector3Array = rest.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]
			var after: PackedVector3Array = strand_mesh.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]
			for j in before.size():
				var point := before[j]
				if absf(point.z) > 0.4 and absf(point.z) < 1.1:
					var tier := clampi(roundi((point.y - 0.5) / 0.45), 0, 2)
					peaks[tier] = maxf(peaks[tier], side * (after[j].x - point.x))
		t("ring: all three side strands flex beyond their centre fittings", peaks[0] > 0.05 and peaks[1] > 0.05 and peaks[2] > 0.05, peaks)
	# Drop it outside the ring onto the plaza stones.
	c.release_all()
	var drop := Vector3(12.0 - c.centre_of_mass().x, 0.5 - c.centre_of_mass().y, 0.0)
	for b in c.bodies.values():
		var rb := b as RigidBody3D
		rb.global_position += drop
		Climber.sync_server(rb)
		rb.linear_velocity = Vector3.ZERO
	var cid0 := c.climber_id
	var t_out := -1.0
	var t_back := -1.0
	var tt := 0.0
	while tt < 6.0:
		await get_tree().physics_frame
		tt += 1.0 / Engine.physics_ticks_per_second
		if t_out < 0.0 and "RING OUT!" in notes:
			t_out = tt
		var now: Array = g.live_climbers()
		if t_out >= 0.0 and not now.is_empty() and (now[0] as Climber).climber_id != cid0:
			t_back = tt
			break
	t("ring: landing on the plaza says RING OUT!", t_out >= 0.0, "%.2f s" % t_out)
	t("ring: back in the ring about 3 s later", t_back > 0.0 and absf((t_back - t_out) - Game.RING_OUT_S) < 0.3, "%.2f s after" % (t_back - t_out))
	if t_back > 0.0:
		var nc: Climber = g.live_climbers()[0]
		t("ring: the respawn stands in the ring", absf(nc.centre_of_mass().x) < g.stage.ring_half(), "x %.2f" % nc.centre_of_mass().x)
	g.end_match()
	g.queue_free()


func _run_roundchair() -> void:
	for mode_id in ["tower", "scramble"]:
		var g := make_game(mode_id, 2, 30.0, "plaza")
		g.host_start({"mode": mode_id, "timer": 30.0, "stage": "plaza", "base": "barrel"}, g.roster)
		var active_phase := "turn" if mode_id == "tower" else "round"
		if not await wait_phase(g, active_phase, 5.0):
			t("opening phase starts", false, mode_id)
			return
		var generation := g.chair_generation
		var c: Climber = g.climbers[g.live[0]]
		c.set_glyphs([{"text": "X"}])
		t("live climber displays its glyph", c._glyphs[0].visible)
		g.chair.in_bubble = false
		g.chair.global_position = Vector3(30, -10, 0)
		g._tick_chair(1.0 / 120.0)
		t("out-of-bounds chair stays retired until the next round", g.chair == null)
		await lift_and_lock(g, 0)
		c.set_glyphs_visible(true)
		t("locked climber has no glyphs after visibility refresh", c._glyphs.is_empty())
		if mode_id == "scramble":
			t("first lock does not replenish the chair mid-round", g.chair == null)
			await lift_and_lock(g, 1)
		await wait_phase(g, active_phase, 5.0)
		t("next play restores a fresh chair", g.chair != null and g.chair_generation == generation + 1, mode_id)
		if g.chair != null:
			t("bubble floats over the frozen tower", g.chair.in_bubble and g.chair.hit_count == 0 and is_equal_approx(g.chair.position.y, g.tower_top() + g.chair.PICKUP_HEIGHT))
			g._rpc_chair_pose(generation, -1, -1, Vector3.ZERO, Transform3D.IDENTITY, 10, false)
			t("late chair pose cannot damage the new chair", g.chair.in_bubble and g.chair.hit_count == 0)
		g.end_match()
		g.queue_free()
		await frames(2)


func _run_teamtoss() -> void:
	var base := spawn(Vector2(0, 7))
	base.attach(0, bar_at(base.limb_end(0)))
	var partner := spawn(Vector2(0, 5))
	var pose := partner.pose()
	# One hand on the anchor player's foot, the rest of the partner below it.
	for k in range(0, pose.size(), 3):
		var local := (Vector2(pose[k], pose[k + 1]) - partner.limb_end(0)).rotated(PI)
		var p := base.limb_end(3) + local + Vector2(0.07, -0.02)
		pose[k] = p.x
		pose[k + 1] = p.y
		pose[k + 2] += PI
	partner.apply_pose(pose)
	for l in partner.limbs:
		l.regrip = 3.0
	for l in base.limbs:
		l.regrip = 3.0
	partner.attach(0, base.bodies["foot_r"])
	var drive: Drivers.ScriptDriver = base.driver
	var release_speed := -INF
	drive.set_limb(3, true, Vector2(0, 1))
	for tick in 150:
		await frames(1)
		if partner.limbs[0].grab_other == null:
			break
		release_speed = 0
		for body: RigidBody3D in partner.bodies.values():
			release_speed += body.linear_velocity.y * body.mass / partner.total_mass
		if release_speed > 0.6:
			break
	var connected: bool = partner.limbs[0].grab_other == base.bodies["foot_r"]
	(partner.driver as Drivers.ScriptDriver).set_limb(0, true)
	await frames(2)
	var launch := partner.centre_of_mass().y
	var peak := launch
	for tick in 60:
		await frames(1)
		peak = maxf(peak, partner.centre_of_mass().y)
	t("team toss: a planted teammate gains lift and coasts after button release", connected and release_speed > 0.5 and peak > launch + 0.035, "upward %.2f m/s, free rise %.2f m" % [release_speed, peak - launch])


func _run_spawnspacing() -> void:
	for side in ["left", "right", "random", "alternate"]:
		var g := make_game("scramble", 8, 60, "plaza")
		g.settings.spawn = side
		await wait_phase(g, "round")
		var occupied := []
		var clear := true
		for c: Climber in g.live_climbers():
			for feet: Vector2 in occupied:
				clear = clear and c.spawn_at.distance_to(feet) >= 1.0
			occupied.append(c.spawn_at)
		t("spawn: Classic entrants have separate positions", clear and occupied.size() == 2, side)
		# Respawn one entrant while another is standing on the preferred spawn.
		g.settings.spawn = "right"
		var blocker: Climber = g.climbers[g.live[0]]
		var p := blocker.pose()
		var slide := g.stage.spawn_point(1).x - blocker.spawn_at.x
		for k in range(0, p.size(), 3):
			p[k] += slide
		blocker.apply_pose(p)
		g._spawn(1)
		var respawn: Climber = g.climbers[g.live[1]]
		t("spawn: a respawn avoids another player's current pose", respawn.spawn_at.distance_to(g.stage.spawn_point(1)) >= 1.0, respawn.spawn_at)
		g.end_match()
		g.queue_free()
		await frames(2)


func _run_practicespacing() -> void:
	var g := make_game("practice", 1, 60, "plaza")
	await wait_phase(g, "turn")
	var player: Climber = g.climbers[g.live[0]]
	var shape := player.pose()
	var delta_x := 3.2 - player.spawn_at.x
	for k in range(0, shape.size(), 3):
		shape[k] += delta_x
	player.apply_pose(shape)
	g._spawn_partner()
	t("spawn: practice partner avoids the current player", not g.partner.pose_bounds(g.partner.pose()).intersects(player.pose_bounds(player.pose())))
	# A previous turn's frozen climber still occupies the preferred spawn position.
	shape = player.pose()
	for k in range(0, shape.size(), 3):
		shape[k] += 5.5 - 3.2
	player.apply_pose(shape)
	player.freeze()
	g.tower.append(player.climber_id)
	g.settings.spawn = "right"
	g._spawn(0)
	var next: Climber = g.climbers[g.live[0]]
	t("spawn: next turn clears the frozen player too", not next.pose_bounds(next.pose()).intersects(player.pose_bounds(player.pose())))
	g.end_match()
	g.queue_free()
	await frames(2)


func _run_chairsolid() -> void:
	var g := make_game("practice", 1, 60, "plaza")
	await wait_phase(g, "turn")
	var chair := g.chair
	var c: Climber = g.climbers[g.live[0]]
	var hand: RigidBody3D = c.bodies["hand_r"]
	t("chair solid: floating pickup passes through bodies and terrain", chair.in_bubble and chair.collision_layer == 0 and chair.collision_mask == 0)
	c.attach(0, chair)
	t("chair solid: a chair contact never creates a climbing anchor", c.limbs[0].grab_other != chair)
	var wall := static_box(Vector2(-4, 3), Vector2(0.05, 2))
	g.set_physics_process(false)
	c.release_all()
	var move := Vector3(-4.72, 3, 0) - hand.global_position
	for body: RigidBody3D in c.bodies.values():
		body.global_position += move
		Climber.sync_server(body)
		body.linear_velocity = Vector3.RIGHT * 3
	chair.global_transform = Transform3D(Basis.IDENTITY, hand.global_position + Vector3.RIGHT * 0.19)
	Climber.sync_server(chair)
	await frames(2)  # let the teleported kinematic pickup settle before grabbing
	chair.pick_up(c, 1)
	var grip_gap := 0.0
	# Pull across a wall for half a second. The prop must stay on its near side.
	var reached_barrier := false
	for tick in 60:
		hand.apply_central_force(Vector3.RIGHT * 50)
		chair.follow(c, 1.0 / 120)
		await frames(1)
		grip_gap = maxf(grip_gap, hand.global_position.distance_to(chair.to_global(chair.grip_point)))
		reached_barrier = reached_barrier or chair.get_colliding_bodies().has(wall)
	t("chair solid: a held chair cannot be steered through scenery", reached_barrier and chair.global_position.x < -4.0, chair.global_position)
	t("chair solid: a blocked prop stays at the gripping hand", grip_gap < 0.06, grip_gap)
	chair.drop(c, 1.0 / 120)
	chair.global_position = Vector3(-6, 6, 0)
	Climber.sync_server(chair)
	await frames(2)
	chair.release_carrier_when_clear(0.3)
	t("chair solid: former carrier collides again after separation", not chair.get_collision_exceptions().has(hand))
	var terrain_hits := []
	chair.terrain_struck.connect(func(_at, speed): terrain_hits.append(speed))
	var wear_before := chair.hit_count
	wall.global_position = Vector3(-14, 6, 0)
	Climber.sync_server(wall)
	wall.collision_layer = Climber.LAYER_FROZEN
	chair.global_transform = Transform3D(Basis.IDENTITY, Vector3(-14.8, 6, 0))
	chair.angular_velocity = Vector3.ZERO
	Climber.sync_server(chair)
	chair.linear_velocity = Vector3.RIGHT * 12.0
	await frames(18)
	t("chair solid: a thrown chair is stopped by the frozen layer", chair.global_position.x < -14.0)
	t("chair solid: a frozen obstacle plays one heavy terrain slam without wear", terrain_hits.size() == 1 and terrain_hits[0] > chair.LIGHT_HIT_MAX_SPEED and chair.hit_count == wear_before, terrain_hits)
	terrain_hits.clear()
	wall.collision_layer = Climber.LAYER_WORLD
	chair.global_transform = Transform3D(Basis.IDENTITY, Vector3(-15, 6, 0))
	Climber.sync_server(chair)
	chair.linear_velocity = Vector3.RIGHT * 3
	chair.angular_velocity = Vector3.ZERO
	await frames(40)
	t("chair solid: scenery plays one light slam without wear", terrain_hits.size() == 1 and terrain_hits[0] <= chair.LIGHT_HIT_MAX_SPEED and chair.hit_count == wear_before, terrain_hits)
	# A real throw at a live target should generate a solid contact and heavy hit.
	var head: RigidBody3D = g.partner.bodies["head"]
	chair.global_transform = Transform3D(Basis.IDENTITY, head.global_position + Vector3(-0.85, 0.36, 0))
	Climber.sync_server(chair)
	chair.previous = chair.global_transform
	chair.linear_velocity = Vector3.RIGHT * 8
	chair.angular_velocity = Vector3.ZERO
	var contact := false
	var heavy := false
	for tick in 35:
		await frames(1)
		for other in chair.get_colliding_bodies():
			if other.has_meta("climber") and other.get_meta("climber") == g.partner:
				contact = true
		var hits := chair.sweep_hits(1.0 / 120, c.climber_id)
		if hits.has(-2):
			heavy = heavy or hits[-2].speed > chair.LIGHT_HIT_MAX_SPEED
	t("chair solid: a throw collides with a live body and registers a heavy hit", contact and heavy, [contact, heavy])
	chair.global_position = Vector3(Climber.rope_x - 0.3, 0.8, 0)
	chair.linear_velocity = Vector3.RIGHT * 4
	chair.tick_ropes(1.0 / 120)
	t("chair solid: an outward throw rebounds in the rope band", chair.linear_velocity.x < -4)
	# THE SAME ROPE RULES AS PEOPLE (Parker 11-09): a falling chair goes back in and up.
	chair.rope_wait = 0.0
	chair.global_position = Vector3(Climber.rope_x - 0.3, 0.8, 0)
	chair.linear_velocity = Vector3(3.0, -4.0, 0)
	chair.tick_ropes(1.0 / 120)
	t("chair solid: a chair falling into the ropes bounces back in and up, as people do", chair.linear_velocity.x < -3.0 and chair.linear_velocity.y > 3.0, Vector2(chair.linear_velocity.x, chair.linear_velocity.y))
	g.end_match()
	g.queue_free()
	await frames(2)


# Run these two probes in separate processes so both real Net autoloads take the
# normal handshake path and the client drives an owned climber through LocalDriver.
func _run_joinpadhost() -> void:
	var game := GameScript.new()
	game.world = world
	game.dress = false
	add_child(game)
	var test_peer := ENetMultiplayerPeer.new()
	assert(test_peer.create_server(7788, 12) == OK)
	Net.multiplayer.multiplayer_peer = test_peer
	Net._start_session_as_host()
	for tick in 1800:
		if Net.members.size() >= 2:
			break
		await frames(1)
	var roster := Net.build_roster()
	t("join pad: host receives a playable client slot", roster.size() == 2)
	if roster.size() == 2:
		game.host_start({"mode":"scramble","timer":60.0,"stage":"dock"}, roster)
		for tick in 1500:
			if Net.members.size() < 2:
				break
			await frames(1)
	game.end_match()
	Net.leave()


func _run_joinpadclient() -> void:
	var game := GameScript.new()
	game.world = world
	game.dress = false
	add_child(game)
	var si := preload("res://core/steam_input.gd").new()
	Net.add_child(si)
	Net.steam_input = si
	si.devices[3000] = {"buttons": {}, "stick": Vector2.ZERO, "gameplay_active":false, "menu_active":false}
	Players.clear_players()
	var test_peer := ENetMultiplayerPeer.new()
	assert(test_peer.create_client("127.0.0.1", 7788) == OK)
	Net.multiplayer.multiplayer_peer = test_peer
	await wait_phase(game, "round", 12.0)
	var mine: Climber
	# The round announcement can arrive one packet before the spawn RPC.
	for tick in 180:
		for c: Climber in game.live_climbers():
			if c.owner_peer == Net.me():
				mine = c
		if mine != null:
			break
		await frames(1)
	t("join pad: direct join creates a local driver for the client", mine != null and mine.driver is Drivers.LocalDriver and Players.slots.size() == 1)
	if mine != null:
		var b := InputEventJoypadButton.new()
		b.device = 7
		b.button_index = JOY_BUTTON_X
		b.pressed = true
		Input.parse_input_event(b)
		var axis := InputEventJoypadMotion.new()
		axis.device = 7
		axis.axis = JOY_AXIS_LEFT_X
		axis.axis_value = 0.8
		Input.parse_input_event(axis)
		await frames(4)
		t("join pad: native events steer when Steam has no active bindings", mine.active_limb() == 0 and mine.driver.aim(mine,0).dir.x > 0.9)
		b.pressed = false
		Input.parse_input_event(b)
		await frames(3)
		t("join pad: native release clears the limb", mine.active_limb() == -1)
		si.devices[3000].gameplay_active = true
		si.devices[3000].buttons = {"arm_r":true, "lock":true}
		si.devices[3000].stick = Vector2(0, 0.85)
		Players.note_device(3000)
		t("join pad: primary controller cannot also join as a couch player", Players.poll_join() == -2)
		si.devices[3000].buttons.erase("lock")
		await frames(4)
		t("join pad: activating Steam hands off buttons and aim", mine.active_limb() == 1 and mine.driver.aim(mine,1).dir.y > 0.9)
		si.devices[3000].buttons.clear()
		await frames(3)
		t("join pad: Steam release clears the limb", mine.active_limb() == -1)
	game.end_match()
	Players.clear_players()
	Players.add_player(0, "Returning pad")
	Players.prepare_online("Client")
	t("join pad: a single returning native player works on Steam", Players.slots.size() == 1 and Players.slots[0].device == Players.ANY and Players.slots[0].name == "Returning pad")
	Players.clear_players()
	Players.add_player(1)
	Players.add_player(0)
	si.devices[3000].gameplay_active = true
	si.devices[3000].gamepad_index = 0
	si.devices[3000].buttons = {"arm_l":true}
	si.devices[3001] = {"buttons": {"leg_r":true}, "stick": Vector2.RIGHT, "gamepad_index":1}
	Players.prepare_online("Client")
	t("join pad: separate local slots keep their own controller after takeover", Players.limb_held(0,3) and not Players.limb_held(0,0) and Players.limb_held(1,0) and not Players.limb_held(1,3))
	Net.leave()
	Net.steam_input = null
	si.queue_free()


## THE BELL BASE (Parker 11-10): its collision stands where the model does (the
## bell's hull up at the bell, not on the canvas), only bell_body rings, a limb that
## sticks to the bell rings it and pulses it, and one stuck to the pedestal doesn't.
func _run_bell() -> void:
	var g := make_game("tower", 1, 60.0, "plaza", true)
	g.host_start({"mode": "tower", "timer": 60.0, "spawn": "alternate", "stage": "plaza", "base": "bell"}, g.roster)
	await wait_phase(g, "turn")
	var st: Stage = g.stage
	var ringers := st.base_bodies.filter(func(b): return b.has_meta("bell_ring"))
	t("bell: the bell base is up, 2.20 m tall, first line FIRST_LINE_ABOVE above", st.base_id == "bell" and absf(st.barrel_top - 2.20) < 0.02 and is_equal_approx(st.first_line, st.barrel_top + Stage.FIRST_LINE_ABOVE), "top %.3f line %.3f" % [st.barrel_top, st.first_line])
	t("bell: one hull rings (bell_body), and it sits up at the bell", ringers.size() == 1 and _hull_mid_y(ringers[0]) > 1.2, "%d ringers, mid y %.2f" % [ringers.size(), _hull_mid_y(ringers[0]) if ringers.size() > 0 else -1.0])
	t("bell: the model's bell node is found for the pulse", st.bell_node != null)
	var c: Climber = g.live_climbers()[0]
	var before := g.bell_rings
	c.attach(0, ringers[0])
	await frames(2)
	t("bell: a hand stuck to the metal bell rings it", g.bell_rings == before + 1, g.bell_rings - before)
	await frames(4)
	t("bell: ...and the bell pulses", st.bell_node.scale.x > 1.01, st.bell_node.scale.x)
	c.release(0)
	var stone: Object = st.base_bodies.filter(func(b): return not b.has_meta("bell_ring"))[0]
	before = g.bell_rings
	c.attach(1, stone)
	await frames(2)
	t("bell: a hand on the stone doesn't ring it", g.bell_rings == before)
	c.release(1)
	g.end_match()
	g.queue_free()
	await frames(2)


func _hull_mid_y(body: StaticBody3D) -> float:
	var pts: PackedVector3Array = ((body.get_child(0) as CollisionShape3D).shape as ConvexPolygonShape3D).points
	var lo := INF
	var hi := -INF
	for p in pts:
		lo = minf(lo, p.y)
		hi = maxf(hi, p.y)
	return (lo + hi) * 0.5


## THE PLAZA FLOOR (Parker 11-10: "the ground outside the ring is not solid in places,
## fix that so you don't fall through the ground if ringed out"): climbers dropped all
## along the plaza outside the ring, both sides, land on the stones.
func _run_plazafloor() -> void:
	var st := Stage.new("plaza")
	st.build(world, false)
	var xs := []
	for x in [9.05, 9.3, 10.0, 12.0, 14.0, 15.5, 16.5, 18.0, 22.0, 28.0]:
		xs.append(x)
		xs.append(-x)
	var holes := []
	var lows := {}
	for x in xs:
		var c := spawn(Vector2(x, 1.5))
		c.release_all()
		await seconds(1.6)
		var low := INF
		for b in c.bodies.values():
			low = minf(low, (b as Node3D).global_position.y)
		lows[x] = snappedf(low, 0.01)
		if low < Stage.PLAZA_GROUND - 0.6:
			holes.append(x)
		c.remove()
	print("INFO plaza floor lows: ", lows)
	t("plazafloor: a climber falling anywhere outside the ring lands on the stones", holes.is_empty(), "holes at %s" % str(holes))


## DEL MAR (Parker 11-10, docs/DEL_MAR.md): the pier, the base at its end, the 45 degree
## line along x + y starting 0.75 past the base, spawns 3 m apart on the deck, a lock
## over the line moving it to 0.25 past the tower, the buoy never held, and a fall into
## the sea is out. Back to the plaza when the match ends.
func _run_delmar() -> void:
	Stage.warm_delmar()  # MODE reads DEL MAR: its pieces start loading in the background
	var asked: int = Stage._warming.size()
	var g := make_game("delmar", 2, 50.0, "plaza")
	if not await wait_phase(g, "round"):
		t("delmar: a round starts", false)
		return
	t("delmar: picking it loads its pieces on background threads, collected when the match starts", Stage._warming.is_empty() and (asked > 0 and Stage._warm.size() >= asked or asked == 0), [asked, Stage._warm.size()])
	var st: Stage = g.stage
	var base_right := st.base_root.position.x + st.barrel_half
	t("delmar: the pier is built and the base stands flush on its end", st.delmar and is_instance_valid(st.delmar_root) and absf(base_right - Stage.PIER_END) < 0.05, "base right %.2f" % base_right)
	var reach := -INF
	for b in st.base_bodies:
		for q: Vector3 in ((b.get_child(0) as CollisionShape3D).shape as ConvexPolygonShape3D).points:
			reach = maxf(reach, q.x + q.y + st.base_root.position.x)
	t("delmar: the line starts 0.75 past the base along the rope (x + y)", is_equal_approx(g.line, reach + 0.75) and is_equal_approx(st.first_line, g.line), "line %.2f, base reach %.2f" % [g.line, reach])
	var xs: Array = g.live_climbers().map(func(c): return snappedf(c.centre_of_mass().x, 0.01))
	xs.sort()
	t("delmar: two spawns on the pier, about 3 m apart near its end", xs.size() == 2 and absf(xs[1] - xs[0] - 3.0) < 0.4 and xs[1] < Stage.PIER_END and xs[1] > Stage.PIER_END - 6.0, xs)
	await frames(10)
	var eye := st.buoy_body.global_position + Stage.BUOY_EYE
	t("delmar: the buoy floats on the water with the rope's eye on the line", absf(st.buoy_body.global_position.y - Stage.WATER_Y) < 0.01 and absf(eye.x + eye.y - g.line) < 0.3, "eye x+y %.2f vs line %.2f" % [eye.x + eye.y, g.line])
	# The buoy is never held.
	var c0: Climber = g.climbers[g.live[0]]
	c0.attach(0, st.buoy_body)
	t("delmar: a hand can't weld to the buoy", c0.limbs[0].grab_other != st.buoy_body)
	# Lock in: stand climber 0 on the base's top; it reaches over the rope.
	c0.release_all()
	for l in c0.limbs:
		l.regrip = 2.0
	var p := c0.pose()
	var low := INF
	var low_x := 0.0
	for i in Layout.ORDER.size():
		var k := 3 * i
		var y := -c0.top_of(Layout.ORDER[i], Transform2D(p[k + 2] + PI, Vector2(0, -p[k + 1])))
		if y < low:
			low = y
			low_x = p[k]
	var spot := Vector2(st.base_root.position.x, st.barrel_top)
	for k in range(0, p.size(), 3):
		p[k] += spot.x - low_x
		p[k + 1] += spot.y - low - 0.008
	c0.apply_pose(p)
	var before := g.line
	var reached := g.measure(c0)
	(g.bot_drivers[0] as Drivers.ScriptDriver).lock = true
	await frames(4)
	(g.bot_drivers[0] as Drivers.ScriptDriver).lock = false
	t("delmar: over the rope and on the base, the lock is accepted", c0.state == Climber.State.FROZEN, "reach %.2f vs line %.2f" % [reached, before])
	t("delmar: the line moves to 0.25 past the tower's furthest point", absf(g.line - (reached + 0.25)) < 0.05 and g.line > before, "line %.2f, reach %.2f" % [g.line, reached])
	# A climber under the line is refused (climber 1, standing on the deck).
	var c1: Climber = g.climbers[g.live[1]]
	var refused_before := c1.state
	t("delmar: standing on the deck is under the line", g.measure(c1) < g.line, "%.2f < %.2f" % [g.measure(c1), g.line])
	# A chair into the sea: its splash once, then it sinks slowly (not a stone). The round still runs.
	g._rpc_spawn_chair(g.chair_generation + 1, Vector2(116.0, Stage.WATER_Y + 1.2), Vector2i(8, 11))
	await frames(1)
	var ch: RigidBody3D = g.chair
	ch.in_bubble = false
	ch.global_position = Vector3(116.0, Stage.WATER_Y + 0.6, 0.0)
	Climber.sync_server(ch)
	ch.freeze = false
	ch.linear_velocity = Vector3(0, -7.0, 0)
	var was_wet := g._chair_wet
	await seconds(0.5)
	t("delmar: a chair falling in the sea splashes, then sinks slowly", not was_wet and g._chair_wet and is_instance_valid(ch) and ch.linear_velocity.y > -2.5 and ch.global_position.y < Stage.WATER_Y, "wet %s, v %.2f, y %.2f" % [g._chair_wet, ch.linear_velocity.y if is_instance_valid(ch) else 0.0, ch.global_position.y if is_instance_valid(ch) else 0.0])
	# The sea: climber 1 falls in and is out.
	var drop := Vector3(0, Stage.WATER_Y - 1.0 - c1.centre_of_mass().y, 0)
	c1.release_all()
	for b in c1.bodies.values():
		var rb := b as RigidBody3D
		rb.global_position += drop + Vector3(6.0, 0, 0)
		Climber.sync_server(rb)
	await frames(6)
	# IN THE DRINK (Parker 11-11): limp and sinking first, out only once right under.
	var c1_id := c1.climber_id
	var all_let_go := c1.limbs.all(func(l): return not l.grab.is_valid())
	t("delmar: in the sea the climber goes limp and sinks; not out yet", c1.sinking and all_let_go and g.live.has(1) and g._sinking.has(c1_id), [c1.sinking, all_let_go, g.live.keys()])
	var highest := INF
	for k in int(5.0 * Engine.physics_ticks_per_second):
		if not g.live.has(1) or int(g.live[1]) != c1_id or not is_instance_valid(c1) or c1.removed:
			break  # (gone under: its player has a new climber on the dock)
		highest = -INF
		for b in c1.bodies.values():
			highest = maxf(highest, (b as Node3D).global_position.y)
		await get_tree().physics_frame
	await frames(4)
	var back: Climber = g.climbers.get(g.live.get(1, -1))
	t("delmar: falling in the sea puts you back on the dock (Parker 11-12), still in the game, once the body has gone under", highest < Stage.WATER_Y - 1.0 and g.alive[1] and g.live.has(1) and back != null and back.climber_id != c1_id and not back.sinking and back.centre_of_mass().x < Stage.PIER_END and back.centre_of_mass().y > Stage.WATER_Y, "alive %s, live %s, at %s" % [g.alive, g.live.keys(), back.centre_of_mass() if back != null else Vector2.ZERO])
	# The water (the battery's stage is undressed, so on a sheet of its own): Golemheim's
	# living surface goes on the sea, and a body going in throws a splash.
	var sea := DelMarSea.new()
	add_child(sea)
	var sheet := MeshInstance3D.new()
	add_child(sheet)
	sea.dress(sheet, Stage.WATER_Y)
	sea.splash(110.0, 1.0)
	var sheet_mat := sheet.material_override as ShaderMaterial
	t("delmar: the sea wears our own water, and a fall splashes", sheet_mat != null and sheet_mat.shader != null and sheet_mat.shader == DelMarSea.SURFACE and get_tree().get_nodes_in_group("splash_fx").size() > 0, get_tree().get_nodes_in_group("splash_fx").size())
	sea.queue_free()
	sheet.queue_free()
	# The floaties drift free on the climbers' plane; the buoy stands back out of their way.
	var fl: DelMarFloaties = st.floaties
	t("delmar: six floaties drift on the climbers' plane in the open water", fl != null and fl._items.size() == DelMarFloaties.COUNT and fl._items.all(func(it): return absf((it.node as Node3D).global_position.z) < 0.01 and float(it.x) >= Stage.FLOAT_X.x and float(it.x) <= Stage.FLOAT_X.y), fl._items.map(func(it): return snappedf(float(it.x), 0.1)) if fl != null else [])
	t("delmar: the buoy floats back behind the play plane, clear of every floatie", absf(st.buoy_body.global_position.z - Stage.BUOY_Z) < 0.01 and Stage.BUOY_Z < -1.5, st.buoy_body.global_position.z)
	# The clouds never pop (Parker 11-11): drifting past a real camera, a cloud only
	# ever jumps while every part of it is off screen, and lands off screen.
	var sky_root := Node3D.new()
	add_child(sky_root)
	var sky_cam := Camera3D.new()
	sky_root.add_child(sky_cam)
	sky_cam.position = Vector3(0, 6, 13)
	sky_cam.current = true
	var puff := Node3D.new()
	sky_root.add_child(puff)
	puff.position = Vector3(-30.0, 18.0, -80.0)
	var pops := 0
	var wraps := 0
	for k in 3000:
		var was := puff.position.x
		var seen_before := LuchaKit.cloud_seen(sky_cam, puff, was + 0.5, 8.0)  # where it would be
		LuchaKit.drift_cloud(puff, 0.5, 8.0, -30.0, 40.0, sky_cam)
		if puff.position.x < was:
			wraps += 1
			if seen_before or LuchaKit.cloud_seen(sky_cam, puff, puff.position.x, 8.0):
				pops += 1
	t("delmar: a drifting cloud wraps round only off screen (no popping in or out)", wraps > 0 and pops == 0, "wraps %d, seen %d" % [wraps, pops])
	sky_root.queue_free()
	fl._items[0].amp = 0.0  # hold this one still: it drifts out from under a test fall
	fl.tick(0.0)
	var spare := spawn(Vector2(float(fl._items[0].x), Stage.WATER_Y + 3.0))
	spare.release_all()
	await frames(1)
	var hit := -1
	for k in 60:
		for b in spare.bodies.values():
			(b as RigidBody3D).linear_velocity.y = minf((b as RigidBody3D).linear_velocity.y, -4.0)
		hit = fl.bounce(spare)
		if hit >= 0:
			break
		await get_tree().physics_frame
	var vv := Vector2.ZERO
	for b in spare.bodies.values():
		vv += Vector2((b as RigidBody3D).linear_velocity.x, (b as RigidBody3D).linear_velocity.y) * (b as RigidBody3D).mass
	vv /= spare.total_mass
	t("delmar: a fall onto a floatie throws you up and back toward the tower", hit >= 0 and vv.y > 2.5 and vv.x < -1.0, "hit %d, v (%.2f, %.2f)" % [hit, vv.x, vv.y])
	spare.remove()
	# STRONGER (Parker 11-11: "send you at least as far back up as you fell down"): a
	# plain fall from 5 m over a floatie comes back up at least that high.
	# The floaties bump (Parker 11-12): left to drift, none is ever inside another, and
	# they stay in the open water.
	var apart := true
	var inside := true
	for k in int(20.0 * Engine.physics_ticks_per_second):
		fl.tick(1.0 / Engine.physics_ticks_per_second)
		for a in fl._items.size():
			inside = inside and float(fl._items[a].x) >= Stage.FLOAT_X.x and float(fl._items[a].x) <= Stage.FLOAT_X.y
			for b in range(a + 1, fl._items.size()):
				if absf(float(fl._items[a].x) - float(fl._items[b].x)) < float(fl._items[a].kind[1]) + float(fl._items[b].kind[1]) - 0.02:
					apart = false
	t("delmar: the floaties bump off each other and the water's ends: never one inside another", apart and inside and fl._items.all(func(it): return absf(float(it.v)) > 0.05), fl._items.map(func(it): return snappedf(float(it.x), 0.1)))
	fl.drifting = false  # (still water for the drops: the faller is set over one floatie)
	for drop_h in [3.0, 6.0]:
		var faller := spawn(Vector2(float(fl._items[0].x), Stage.WATER_Y + float(fl._items[0].kind[2]) + drop_h))
		faller.climber_id = 9000 + int(drop_h)  # (not the id of the game's own climber, back on the dock: the floaties keep each climber's fall by its id)
		faller.release_all()
		for l in faller.limbs:
			l.regrip = 99.0
		await frames(1)
		var start_y := faller.centre_of_mass().y
		var bounced := false
		var apex := -INF
		for k in int(8.0 * Engine.physics_ticks_per_second):
			await get_tree().physics_frame
			var com := faller.centre_of_mass()
			if not bounced:
				bounced = fl.bounce(faller) >= 0
				continue
			apex = maxf(apex, com.y)
			var vy := 0.0
			for b in faller.bodies.values():
				vy += (b as RigidBody3D).linear_velocity.y * (b as RigidBody3D).mass
			if vy < 0.0:
				break
		t("delmar: dropped %.0f m onto a floatie, you're thrown back at least as high as you fell from" % drop_h, bounced and apex >= start_y, "apex %.2f vs start %.2f" % [apex, start_y])
		faller.remove()
	# THE SQUASH: a hit dunks and flattens the floatie, then it springs back.
	fl._items[0].squash_t = 0.0
	var n0: Node3D = fl._items[0].node
	fl.tick(0.07)
	var flat := n0.scale.y
	fl.tick(2.0)
	t("delmar: a floatie that's hit squashes flat, then springs back", flat < 0.7 and absf(n0.scale.y - 1.0) < 0.01, "flat %.2f, back %.2f" % [flat, n0.scale.y])
	t("delmar: the floatie's boing is in the sound kit", Sound.SFX.has("floatie") and Sound.SFX.floatie.all(func(c): return ResourceLoader.exists("res://audio/sfx/%s.wav" % c)))
	g.end_match()
	await frames(2)
	t("delmar: after the match the pier is gone and the base is back on the canvas", not st.delmar and not is_instance_valid(st.delmar_root) and st.base_root.position.is_zero_approx())
	g.queue_free()
	await frames(2)


## DEL MAR'S FAR SHORE AS PAINTED CARDS (the far-facade remake, Parker 11-13). Every Del
## Mar builder after the far shore draws from the one seeded stream, so with cards standing
## in the hills' and isles' places the stream must leave the far shore exactly as it does
## with the modelled ones, or every palm, dune, rock and cloud in Del Mar moves and no
## other test notices.
func _run_delmarfar() -> void:
	var keep_hills: String = DelMarScenery.far_hills_card
	var keep_isles: Array = DelMarScenery.far_isle_cards
	var states: Array = []
	var counts: Array = []
	for cards in [false, true]:
		# (a model that has landed stands in for the cards; a name with no model gives the modelled hills)
		var nm := "stn_far_hills" if cards else "-"
		DelMarScenery.far_hills_card = nm
		DelMarScenery.far_isle_cards = [nm, nm, nm]
		var sc := DelMarScenery.new()
		world.add_child(sc)
		sc._rng.seed = 2611
		sc._build_far_shore()
		states.append(sc._rng.state)
		counts.append(sc.get_child(0).get_child_count())
		sc.queue_free()
		await frames(2)
	DelMarScenery.far_hills_card = keep_hills
	DelMarScenery.far_isle_cards = keep_isles
	t("delmar far shore: the try really took the card path (the modelled hills are not built)", int(counts[1]) < int(counts[0]) - 20, "pieces: %d modelled, %d with cards" % [counts[0], counts[1]])
	t("delmar far shore: with cards the random stream leaves the far shore as it does with the modelled hills", states[0] == states[1], "%d and %d" % [states[0], states[1]])


## THE LINE YOU CAN SEE (Parker 11-11: "there are times in both modes where my hand
## seems to be over the line but I cannot lock in"): a press a moment early still locks
## once over, a lock while Del Mar's rope glides is judged by the rope as drawn, and the
## line a lock must clear is what the string and rope cover on screen (Parker 11-11: the
## flags, rope and buoy stay where they were; only the invisible line follows the view).
func _run_lockline() -> void:
	var g := make_game("delmar", 2, 60.0, "plaza")
	if not await wait_phase(g, "round"):
		t("lockline: a round starts", false)
		return
	var st: Stage = g.stage
	var notes: Array = []
	g.announce.connect(func(text, _big): notes.append(str(text)))
	var c0: Climber = g.climbers[g.live[0]]
	var c1: Climber = g.climbers[g.live[1]]
	var d0 := g.bot_drivers[0] as Drivers.ScriptDriver
	var d1 := g.bot_drivers[1] as Drivers.ScriptDriver
	var r0 := _stand_on_base(c0, st, -0.3)
	var r1 := _stand_on_base(c1, st, 0.3)
	g.judge_by_view = false  # (no longer read: the line is never judged by a camera)
	await frames(2)
	r0 = g.measure(c0)
	r1 = g.measure(c1)
	# This buffer fixture moves its line below the initial launch plane; keep its
	# supported poses eligible. delmar_dock_guard separately tests the real floor.
	st.first_line = minf(st.first_line,minf(r0,r1)-0.8)
	# 1. A press with the line out of reach: held for the buffer, then "get above".
	_set_line(g, r0 + 0.6, r0 + 0.6)
	d0.lock = true
	await frames(2)
	var held := g._lock_want.has(c0.climber_id) and c0.state == Climber.State.LIVE and not notes.has("Get above the line to lock in!")
	await seconds(Game.LOCK_BUFFER_S + 0.1)
	t("lockline: a press under the line waits a moment, then says get above", held and not g._lock_want.has(c0.climber_id) and notes.has("Get above the line to lock in!") and c0.state == Climber.State.LIVE, [held, notes])
	_set_line(g, r0 - 0.4, r0 - 0.4)
	await frames(3)
	t("lockline: ...and once it ran out, crossing later doesn't lock by itself", c0.state == Climber.State.LIVE)
	# 2. A press a hair before crossing: it locks the first tick you're over.
	_set_line(g, r0 + 0.6, r0 + 0.6)
	notes.clear()
	d0.lock = true
	await frames(6)  # 0.05 s under the line, the press waiting
	_set_line(g, r0 - 0.4, r0 - 0.4)
	await frames(3)
	t("lockline: a press just before crossing locks once you're over (no second press)", c0.state == Climber.State.FROZEN and not notes.has("Get above the line to lock in!"), [c0.state, notes])
	# 3. Del Mar's rope gliding out after a lock: judged by the rope as drawn. (Short by more than the
	# rope's sag, which is part of the line now that no camera is: Parker 11-23.)
	_set_line(g, r1 + 1.2, r1 + 1.2)
	d1.lock = true
	await frames(3)
	t("lockline: Del Mar: short of the drawn rope, refused", c1.state == Climber.State.LIVE)
	await seconds(Game.LOCK_BUFFER_S + 0.05)
	_set_line(g, r1 + 1.5, r1 - 0.4)  # the line moved out; the rope is still gliding behind
	d1.lock = true
	await frames(3)
	t("lockline: Del Mar: past the gliding rope as drawn (the line already further out), the lock is taken", c1.state == Climber.State.FROZEN, [c1.state, g.line, g._shown_line, r1])
	# 4. Del Mar: the rope where it hangs (its sag), the same whatever the camera (Parker 11-23:
	# "the line should not be camera dependant").
	var worst := 0.0
	var by_view := 0.0
	var c4: float = g.lock_line()
	var ends: Array = st.rope_ends(c4)
	var a: Vector3 = ends[0]
	var b: Vector3 = ends[1]
	for sv in [0.2, 0.5, 0.8]:
		var pt: Vector3 = a + (b - a) * sv
		pt.y -= Stage.ROPE_SAG * (b - a).length() * 4.0 * sv * (1.0 - sv)
		worst = maxf(worst, absf(g.lock_gap([Vector2(pt.x, pt.y)]) - minf(0.0, pt.x + pt.y - st.first_line)))
		var gap0: float = g.lock_gap([Vector2(pt.x, pt.y)])
		for view in [Vector3(108.0, 3.0, 14.0), Vector3(99.0, 6.5, 9.0), Vector3(118.0, -0.5, 20.0)]:
			g.view_from = view  # (no longer read)
			by_view = maxf(by_view, absf(g.lock_gap([Vector2(pt.x, pt.y)]) - gap0))
	t("lockline: Del Mar: a hand on the rope where it hangs is on the line (the launch boundary kept)", worst < 0.005, "worst %.5f" % worst)
	t("lockline: Del Mar: no camera moves the line", by_view == 0.0, by_view)
	var ends0: Array = st.rope_ends(100.0)
	t("lockline: Del Mar: the rope, mast and buoy stay where they were (eyes behind the plane, the sag back)", Stage.ROPE_SAG > 0.0 and (ends0[1] as Vector3).is_equal_approx(Vector3(Stage.MAST_X, 100.0 - Stage.MAST_X, Stage.MAST_EYE_Z)) and is_equal_approx((ends0[0] as Vector3).z, Stage.BUOY_Z) and not ("view_from" in st))
	# 5. The plaza: the line is the flag string where it hangs, sag and all; no camera, no glide.
	g.shown_bar_sag = LuchaUI.LINE_SAG
	var pworst := 0.0
	var pview := 0.0
	for sx in [-6.0, 0.0, 3.0]:
		var f: float = (sx + LuchaUI.LINE_HALF_W) / (2.0 * LuchaUI.LINE_HALF_W)
		var on_string: float = g.lock_line() - LuchaUI.LINE_SAG * 4.0 * f * (1.0 - f)
		pworst = maxf(pworst, absf(g.bar_y(sx) - on_string))  # (bar_y: the plaza's line, read directly)
		var gap0: float = g.bar_y(sx)
		for view in [Vector3(1.0, 3.5, 12.0), Vector3(-4.0, 9.0, 6.0)]:
			g.view_from = view
			g.shown_bar_y = g.line - 0.3
			pview = maxf(pview, absf(g.bar_y(sx) - gap0))
	t("lockline: the plaza: a hand on the flag string where it hangs is on the line", pworst < 0.002, "worst %.5f" % pworst)
	t("lockline: the plaza: no camera (or glide) moves the line", pview == 0.0, pview)
	g.queue_free()
	await frames(2)


func _set_line(g: Game, true_line: float, shown: float) -> void:
	g.line = true_line
	g._shown_line = shown
	g._shown_line_v = 0.0


## Stand a climber on the base's top, dx from its middle, arms down; returns its reach.
func _stand_on_base(c: Climber, st: Stage, dx: float) -> float:
	c.release_all()
	for l in c.limbs:
		l.regrip = 99.0
	var p := c.pose()
	var low := INF
	var low_x := 0.0
	for i in Layout.ORDER.size():
		var k := 3 * i
		var y := -c.top_of(Layout.ORDER[i], Transform2D(p[k + 2] + PI, Vector2(0, -p[k + 1])))
		if y < low:
			low = y
			low_x = p[k]
	var spot := Vector2(st.base_root.position.x + dx, st.barrel_top)
	for k in range(0, p.size(), 3):
		p[k] += spot.x - low_x
		p[k + 1] += spot.y - low - 0.008
	c.apply_pose(p)
	return 0.0


## THE GROW-IN (Parker 11-10): a spawn grows from nothing at its feet over 0.3 s, held
## and not colliding meanwhile, then stands at full size; and its growing block pushes a
## climber standing on the spot out of the way instead of spawning inside it.
func _run_grow() -> void:
	Game.grow_spawns = true
	var g := make_game("scramble", 2, 60.0, "plaza")
	if not await wait_phase(g, "round"):
		t("grow: a round starts", false)
		Game.grow_spawns = false
		return
	var c0: Climber = g.climbers[g.live[0]]
	var pel: RigidBody3D = c0.bodies["pelvis"]
	var head: RigidBody3D = c0.bodies["head"]
	var feet_y := c0.spawn_at.y
	await frames(3)
	t("grow: a fresh climber starts small at its feet, held and passing through", c0.growing() and pel.freeze and pel.collision_layer == 0 and head.global_position.y - feet_y < 1.0, "head %.2f above the feet" % (head.global_position.y - feet_y))
	await seconds(0.4)
	t("grow: after 0.3 s it stands at full size, live and solid", not c0.growing() and not pel.freeze and pel.collision_layer == Climber.LAYER_LIVE and head.global_position.y - feet_y > 1.2, "head %.2f above the feet" % (head.global_position.y - feet_y))
	# Climber 1 respawns right where climber 0 stands: climber 0 is shoved aside.
	await seconds(0.6)
	var spot := c0.spawn_at
	var before := c0.centre_of_mass()
	g._rpc_spawn(1, 77, Vector2(before.x, spot.y), "Grower")
	await seconds(0.5)
	var c1: Climber = g.climbers.get(77)
	var after := c0.centre_of_mass()
	t("grow: a spawn on top of someone pushes them out of the way", c1 != null and not c1.growing() and absf(after.x - before.x) > 0.25, "moved %.2f m" % absf(after.x - before.x))
	g.queue_free()
	await frames(2)
	Game.grow_spawns = false


func _run_startingbase() -> void:
	var g := make_game("tower", 1, 60, "plaza", true)
	await wait_phase(g, "turn")
	var selected: String = g.stage.base_id
	t("base: host resolves random once", selected in Modes.STARTING_BASES and g.settings.resolved_base == selected)
	var resolved := {}
	for i in 24:
		g.host_start({"mode": "tower", "timer": 60.0, "stage": "plaza", "base": "random"}, g.roster)
		resolved[g.stage.base_id] = true
	t("base: random can choose every support", resolved.size() == Modes.STARTING_BASES.size())
	for choice in Modes.STARTING_BASES:
		g.host_start({"mode": "tower", "timer": 60.0, "stage": "plaza", "base": choice}, g.roster)
		await wait_phase(g, "turn")
		var support: Node3D = g.stage.base_root
		var highest: float = {"barrel": 2.016, "cactus": 1.796, "donkey": 2.417, "bell": 2.20}[choice]
		t("base: forced choice uses matching support height", g.stage.base_id == choice and is_equal_approx(g.stage.barrel_top, highest) and is_equal_approx(g.stage.first_line, highest + Stage.FIRST_LINE_ABOVE), choice)
		t("base: support has live stage collisions", not g.stage.base_bodies.is_empty() and g.stage.base_bodies.all(func(b): return g.stage.bodies.has(b) and b.is_inside_tree()), choice)
		if choice == "donkey":
			await frames(2)
			var space := world.get_world_3d().direct_space_state
			var back_ray := PhysicsRayQueryParameters3D.create(Vector3(0,1.7,0), Vector3(0,0.6,0), Climber.LAYER_WORLD)
			var gap_ray := PhysicsRayQueryParameters3D.create(Vector3(-0.5,0.4,0), Vector3(0.0,0.4,0), Climber.LAYER_WORLD)
			t("base: donkey back supports climbing with an open gap below", not space.intersect_ray(back_ray).is_empty() and space.intersect_ray(gap_ray).is_empty())
			t("base: donkey remains stationary", g.stage.base_bodies.all(func(b): return b is StaticBody3D))
		g._next()
		t("base: a new turn keeps the same base", is_instance_valid(support) and g.stage.base_root == support and g.stage.base_id == choice, choice)
	g.end_match()
	g.queue_free()
	await frames(2)


func _run_classicdisconnect() -> void:
	var solo := make_game("scramble", 1, 50.0)
	t("Classic: refuses a solo match", solo.phase == "idle" and solo.roster.is_empty())
	solo.queue_free()
	for leaver in [1, 2]:
		var g := make_game("scramble", 4, 50.0)
		await wait_phase(g, "round", 5.0)
		g.roster[leaver].peer = 99
		await lift_and_lock(g, 0)
		g._on_peer_left(99)
		if leaver == 1:
			t("Classic: opponent disconnect completes a settled duel", g.phase == "between")
		else:
			t("Classic: spectator disconnect leaves the duel running", g.phase == "round")
			await lift_and_lock(g, 1)
		await wait_phase(g, "round", 5.0)
		t("Classic: rotation skips disconnected players", not g.round_players.has(leaver) and g.live_climbers().size() == 2)
		g.end_match()
		g.queue_free()
		await frames(2)


func _run_classicspawns() -> void:
	var g := make_game("scramble", 2, 50.0)
	g.host_start({"mode": "scramble", "timer": 50.0, "stage": "dock", "base": "barrel"}, g.roster)
	await wait_phase(g, "round", 5.0)
	var first := g._last_spawn_sides.duplicate()
	t("Classic spawns: first duel starts on opposite sides", first[0] == -first[1])
	for pid in [0, 1]:
		await lift_and_lock(g, pid)
	await wait_phase(g, "round", 5.0)
	t("Classic spawns: both entrants lock before rematch", g.round_n == 2)
	t("Classic spawns: rematch swaps each player's actual previous side", g._last_spawn_sides[0] == -first[0] and g._last_spawn_sides[1] == -first[1])
	g.set_physics_process(false)
	g._last_spawn_sides = {0: -1, 1: 1}
	t("Classic spawns: histories follow player IDs, not pair order", g._classic_spawn_sides([1, 0]) == [-1, 1])
	g._last_spawn_sides = {0: -1}
	t("Classic spawns: newcomer accommodates returning player's swap", g._classic_spawn_sides([0, 1]) == [1, -1] and g._classic_spawn_sides([1, 0]) == [-1, 1])
	for previous in [-1, 1]:
		g._last_spawn_sides = {0: previous, 1: previous}
		var seen := {}
		var opposite := true
		for attempt in 128:
			var sides := g._classic_spawn_sides([0, 1])
			seen[sides[0]] = true
			opposite = opposite and sides[0] == -sides[1]
		t("Classic spawns: same-side history randomly assigns opposite sides", opposite and seen.size() == 2)
	g._last_spawn_sides = {0: -1, 1: 1}
	g._spawn(0)
	var respawn: Climber = g.climbers[g.live[0]]
	t("Classic spawns: history records collision-resolved position", g._last_spawn_sides[0] == (-1 if respawn.spawn_at.x < 0 else 1))
	g.host_start(g.settings, g.roster)
	t("Classic spawns: new match clears previous sides", g._last_spawn_sides.is_empty())
	g.end_match()
	g.queue_free()

func _run_lockrecovery() -> void:
	var g := make_game("scramble", 2, 60.0)
	await wait_phase(g, "round")
	var locked: Climber = g.climbers[g.live[0]]
	var actor: Climber = g.climbers[g.live[1]]
	locked.release_all()
	actor.release_all()
	var chest: RigidBody3D = actor.bodies["chest"]
	chest.global_position = locked.bodies["chest"].global_position + Vector3(0.03, 0, 0)
	Climber.sync_server(chest)
	locked.freeze()
	g._snap_static(locked)
	var before := chest.global_position
	g._free_locked_overlaps(locked)
	t("lock recovery: overlapping live chest moves clear of frozen player", chest.global_position.distance_to(before) > 0.025)
	t("lock recovery: frozen player remains frozen", locked.state == Climber.State.FROZEN)
	g.end_match()
	g.queue_free()
	await frames(2)
func _run_personalcamera() -> void:
	var g := make_game("scramble", 2, 60.0)
	await wait_phase(g, "round")
	var mine: Climber = g.climbers[g.live[0]]
	var other: Climber = g.climbers[g.live[1]]
	other.owner_peer = 2
	for piece: RigidBody3D in other.bodies.values():
		piece.global_position += Vector3(0, 45, 0)
		Climber.sync_server(piece)
	var main = load("res://game/main.gd").new()
	# Exercise camera logic without starting another application scene.
	main.game = g
	main.cam = Camera3D.new()
	add_child(main.cam)
	main.line_bar = MeshInstance3D.new()
	add_child(main.line_bar)
	main.screen = "hud"
	var was_online := Net.online
	Net.online = true
	main._tick_camera(1.0)
	t("camera: distant online players get a personal view", main._personal_camera and absf(main._cam_target.y - mine.centre_of_mass().y) < 1.0)
	mine.freeze()
	var burst := Node3D.new()
	add_child(burst)
	g.effect_camera_subject = mine
	main.follow_lock_effect(burst)
	g.effect_camera_subject = null
	main._tick_camera(1.0)
	t("camera: own lock stays framed while burst plays", absf(main._cam_target.y - mine.centre_of_mass().y) < 1.0)
	burst.queue_free()
	main._tick_camera(1.0)
	t("camera: short burst keeps a three-second hold", main._lock_camera_until_ms - Time.get_ticks_msec() > 2900 and main._current_lock_subject() == mine)
	main._lock_camera_until_ms = 0
	main._tick_camera(1.0)
	t("camera: locked player follows the next active climber", absf(main._cam_target.y - other.centre_of_mass().y) < 1.0)
	Net.online = false
	main._tick_camera(1.0)
	t("camera: local matches retain shared camera", not main._personal_camera)
	var baseline: Vector3 = main._cam_target
	var loot = preload("res://game/cosmetic_pinata.gd").new()
	loot.contact_enabled = false
	loot.position = Vector3(25, 65, 0)
	g.world.add_child(loot)
	g.pinata_director.current = loot
	main._set_camera_mode(2)
	main._tick_camera(10.0)
	t("camera: shared view widens and pans toward loot", main._cam_target.z > baseline.z and main._cam_target.y > baseline.y)
	var half_height: float = main._cam_target.z * tan(deg_to_rad(main._cam_fov * 0.5))
	t("camera: loot fits despite plaza centre clamp", absf(loot.position.y - (main._cam_target.y - 0.3)) + 1.0 < half_height and absf(loot.position.x - main._cam_target.x) + 1.0 < half_height * 16.0/9.0)
	Net.online = true
	mine.state = Climber.State.LIVE
	main._tick_camera(10.0)
	t("camera: personal view also includes loot", main._personal_camera and main._cam_target.y > mine.centre_of_mass().y + 5.0)
	mine.state = Climber.State.FROZEN
	Net.online = false
	loot.taken = true
	main._tick_camera(10.0)
	t("camera: collected loot stops influencing framing", main._cam_target.is_equal_approx(baseline))
	g.pinata_director.current = null
	loot.queue_free()
	Net.online = was_online
	main.cam.queue_free()
	main.line_bar.queue_free()
	main.free()
	g.end_match()
	g.queue_free()
	await frames(2)
## THE CODE REVIEW'S LEFTOVERS (12-17): the waiting room's ids, the weld's word, the half-joined machine, the carried
## lump, the strain stream, the joints' motors.
func _run_reviewfixes() -> void:
	# 1. Network ids run to 31 bits; a grip is filed under a Vector2i.
	var g := GameScript.new()
	g.world = world
	g.dress = false
	add_child(g)
	var big := [2147483646, 1987654321, 2]
	var ids: Array = []
	for peer in big:
		for slot in 2:
			ids.append(g._waiting_id(peer, slot))
	var distinct := {}
	for id in ids:
		distinct[id] = true
	t("review: every waiting climber has its own id, and it fits a grip's key", distinct.size() == 6 and ids.all(func(id): return Vector2i(id, 3).x == id), ids)
	t("review: ...and keeps it through later syncs", g._waiting_id(big[1], 1) == ids[3])
	g.queue_free()
	await frames(2)
	# 3. Only the lobby's members decide the state sync.
	t("review: a lobby whose guests all sync, syncs", GameScript.lobby_syncs({1: {}, 5: {"state_sync": true}}))
	t("review: ...one old guest turns it off", not GameScript.lobby_syncs({1: {}, 5: {"state_sync": true}, 6: {}}))
	# 2. A guest's word that it is welded.
	g = make_game("scramble", 2, 50.0)
	await wait_phase(g, "round")
	var c := await lift_and_lock(g, 0, 0.4, true, false)
	var far := c.pose()
	t("review: 'welded' from mid-air isn't believed", not g._weld_possible(c, far))
	var bx: float = g.stage.barrel_half
	var near := far.duplicate()
	var k := Climber.Layout.ORDER.find("hand_l") * 3
	var off := Vector2(bx + 0.068 + 0.15, 0.6) - Vector2(near[k], near[k + 1])
	for i in range(0, near.size(), 3):
		near[i] += off.x
		near[i + 1] += off.y
	t("review: ...a hand 15 cm off the base is (a strained weld)", g._weld_possible(c, near))
	# 6. The motors: written only on a change, and back on after a knockout.
	var writes := true
	for jn in c.joints:
		var j: Dictionary = c.joints[jn]
		writes = writes and is_equal_approx(PhysicsServer3D.hinge_joint_get_param(j.rid, PhysicsServer3D.HINGE_JOINT_MOTOR_MAX_IMPULSE), j.impulse) \
				and is_equal_approx(PhysicsServer3D.hinge_joint_get_param(j.rid, PhysicsServer3D.HINGE_JOINT_MOTOR_TARGET_VELOCITY), j.spin)
	t("review: every joint's motor is what the climber last told it", writes)
	for j in c.joints.values():
		Climber._motor_off(j)
	await frames(6)
	var on := 0
	for j: Dictionary in c.joints.values():
		if PhysicsServer3D.hinge_joint_get_param(j.rid, PhysicsServer3D.HINGE_JOINT_MOTOR_MAX_IMPULSE) > 0.0:
			on += 1
	t("review: motors let go come back by themselves", on > 0, on)
	# 5. The strain stream is quiet with nothing to show.
	t("review: an idle climber's strain is all zeros, and nothing is due", c.grip_strain_bytes() == GameScript.NO_STRAIN and int(g._strain_ends.get(c.climber_id, 0)) == 0)
	# 4. Two lumps of one climber: let go of one, the other takes the whole weight.
	c._carry(Vector2i(77, 0), "hand_l", 10.0)
	c._carry(Vector2i(77, 1), "hand_r", 10.0)
	c._share_carried(77, 10.0)
	var half: float = c._carried[Vector2i(77, 1)].body.mass
	c._drop_carried(Vector2i(77, 0))
	c._share_carried(77, 10.0)
	t("review: the carried lump left behind takes the whole weight", is_equal_approx(half, 5.0) and is_equal_approx(c._carried[Vector2i(77, 1)].body.mass, 10.0), [half, c._carried[Vector2i(77, 1)].body.mass])
	c._drop_all_carried()
	g.end_match()
	g.queue_free()
	await frames(2)


func _run_waitingroom() -> void:
	var g := GameScript.new()
	g.world = world
	g.dress = false
	add_child(g)
	var guests := [{"pid": 32, "peer": 2, "slot": 0, "name": "Guest", "tint": Color.WHITE}]
	g._rpc_waiting_room(guests, {})
	t("lobby: new bell model is the waiting ring base", g.stage.base_id == "bell" and not g.stage.base_bodies.is_empty())
	t("lobby: authenticated guest appears without a host body", g.phase == "lobby" and g.climbers.size() == 1 and g.live.has(32))
	var first: Climber = g.climbers[32]
	var expanded := guests.duplicate()
	expanded.append({"pid": 48, "peer": 3, "slot": 0, "name": "Second", "tint": Color.WHITE})
	g._rpc_waiting_room(expanded, {})
	t("lobby: new guest preserves the first climber", g.climbers.size() == 2 and g.climbers[32] == first)
	g._rpc_waiting_room([expanded[1]], {})
	t("lobby: leaving guest is removed", g.climbers.size() == 1 and not g.live.has(32))
	g._rpc_start({"mode": "scramble", "stage": "plaza", "base": "barrel"}, expanded)
	t("lobby: match load clears waiting actors", g.phase == "loading" and g.climbers.is_empty())
	# The two synthetic guests never send effect-ready packets. Simulate leaving
	# during loading and check that the remaining machine can finish its warmup.
	g._on_peer_left(2)
	g._on_peer_left(3)
	await wait_phase(g, "between", 5.0)
	t("lobby: match start clears waiting actors and button", g.phase == "between" and g.climbers.is_empty())
	g.end_match()
	g.queue_free()
	await frames(2)
func _run_waitinghost() -> void:
	var g := GameScript.new()
	g.name = "WaitingGame"
	g.world = world
	g.dress = false
	add_child(g)
	Net.members_changed.connect(g.sync_waiting_room)
	var peer := ENetMultiplayerPeer.new()
	assert(peer.create_server(7789, 12) == OK)
	Net.multiplayer.multiplayer_peer = peer
	Net._start_session_as_host()
	for tick in 1200:
		if Net.members.size() > 1 and not g.climbers.is_empty():
			break
		await frames(1)
	t("network lobby: host sees one fully joined guest", g.climbers.size() == 1 and g.phase == "lobby")
	if not g.climbers.is_empty():
		var c: Climber = g.climbers.values()[0]
		t("network lobby: host remains a spectator", c.owner_peer != 1)
		await seconds(2.0)
		t("network lobby: guest pose reaches host", g._last_seq.has(c.climber_id))
		Net.set_in_match(true)
		g.host_start(Net.settings.duplicate(), Net.build_roster())
		await wait_phase(g, "round", 5.0)
		t("network lobby: host starts match without ready menus", g.phase == "round" and g.live_climbers().size() == 2)
		await seconds(2.0)
	Net.members_changed.disconnect(g.sync_waiting_room)
	g.end_match()
	Net.leave()
	g.queue_free()
	await frames(2)


func _run_waitingclient() -> void:
	var g := GameScript.new()
	g.name = "WaitingGame"
	g.world = world
	g.dress = false
	add_child(g)
	var peer := ENetMultiplayerPeer.new()
	assert(peer.create_client("127.0.0.1", 7789) == OK)
	Net.multiplayer.multiplayer_peer = peer
	await wait_phase(g, "lobby", 10.0)
	t("network lobby: guest enters waiting ring", g.phase == "lobby" and g.climbers.size() == 1)
	if not g.climbers.is_empty():
		var c: Climber = g.climbers.values()[0]
		t("network lobby: guest owns playable limbs", c.state == Climber.State.LIVE and c.driver is Drivers.LocalDriver)
		c.bodies["chest"].apply_central_impulse(Vector3(25, 0, 0))
		await wait_phase(g, "round", 8.0)
		t("network lobby: guest transitions to match", g.phase == "round")
		await seconds(1.0)
	g.end_match()
	Net.leave()
	g.queue_free()
	await frames(2)
func _run_joinrecovery() -> void:
	var messages: Array[String] = []
	var capture := func(message: String): messages.append(message)
	Net.status.connect(capture)
	Net._pending_lobby = true
	Net._joining_lobby = 42
	Net._join_started_ms = Time.get_ticks_msec()
	Net.join_steam(42)
	t("join: duplicate attempt reports progress instead of silently returning", not messages.is_empty())
	Net._join_started_ms = Time.get_ticks_msec() - Net.JOIN_TIMEOUT_MS - 1
	Net._process(0.0)
	t("join: stalled attempt releases pending state for retry", not Net._pending_lobby and Net._joining_lobby == 0 and not Net.online)
	Net._awaiting_accept = true
	Net._pending_lobby = true
	Net._joining_lobby = 42
	Net._rpc_members({Net.me(): {"name": "Accepted", "players": [], "ready": false}})
	t("join: host membership acceptance completes the join", Net.online and not Net._pending_lobby and not Net._awaiting_accept)
	Net.leave()
	Net.status.disconnect(capture)
## THE INPUT LAW (the 11-10 rewrite, after a client's pad "randomly stopped working"):
## each protection in core/players.gd and core/steam_input.gd, proven on fake and
## synthetic devices. No single thing may silence a player.
func _run_input() -> void:
	await _run_hotswap()  # (hot swapping is part of every input run)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 2, 10)
	add_child(cam)
	Players.camera = cam
	Players.fake.clear()
	Players.clear_players()
	Players.add_player(Players.ANY)
	Players.fake[1000] = {"buttons": {}, "stick": Vector2.ZERO}
	Players.fake[1001] = {"buttons": {}, "stick": Vector2.ZERO}
	# 1. The ANY slot reads everything at once.
	Players.fake[1001].buttons = {"leg_r": true}
	t("input: the one-player slot reads every pad on the machine at once", Players.limb_held(0, 3) and not Players.limb_held(0, 0))
	Players.fake[1001].buttons = {}
	# 2. Nothing "spoke last" can take a pad player's controls: a key press (push to
	#    talk), a mouse move.
	Players.fake[1000].buttons = {"arm_l": true}
	Players.fake[1000].stick = Vector2(0.9, 0.0)
	var key := InputEventKey.new()
	key.physical_keycode = KEY_V
	key.keycode = KEY_V
	key.pressed = true
	Input.parse_input_event(key)
	var mm := InputEventMouseMotion.new()
	mm.relative = Vector2(40, 0)
	Input.parse_input_event(mm)
	Input.flush_buffered_events()
	var aim = Players.limb_aim(0, null, 0)
	t("input: a key press and a mouse move don't take a pad player's aim (glyphs may flip, reads don't)", Players.last_device == Players.KBM and Players.limb_held(0, 0) and aim is Dictionary and aim.has("dir") and aim.dir.x > 0.9, [Players.last_device, aim])
	key = key.duplicate()
	key.pressed = false
	Input.parse_input_event(key)
	Input.flush_buffered_events()
	# 3. A keyboard player is never steered by a second pad's drifting stick.
	Players.fake[1000].buttons = {}
	Players.fake[1000].stick = Vector2(0.45, 0.1)  # drift, past the deadzone
	var ka := InputEventKey.new()
	ka.physical_keycode = int(Players.binds.kbm.arm_l[0].key)
	ka.keycode = ka.physical_keycode
	ka.pressed = true
	Input.parse_input_event(ka)
	Input.flush_buffered_events()
	await frames(2)
	aim = Players.limb_aim(0, null, 0)
	t("input: a limb held by a key is aimed by the mouse, never by a pad's drifting stick", Players.limb_held(0, 0) and aim is Dictionary and aim.has("point"), aim)
	# ...and held on both, the pad's stick has it.
	Players.fake[1000].buttons = {"arm_l": true}
	aim = Players.limb_aim(0, null, 0)
	t("input: held on a pad as well, that pad's stick aims it", aim is Dictionary and aim.has("dir"))
	ka = ka.duplicate()
	ka.pressed = false
	Input.parse_input_event(ka)
	Input.flush_buffered_events()
	Players.fake[1000].buttons = {}
	Players.fake[1000].stick = Vector2.ZERO
	await frames(2)
	# 4. THE LATCH: a press and release inside one frame is still seen by one tick.
	var jb := InputEventJoypadButton.new()
	jb.device = 7
	jb.button_index = int(Players.binds.pad.arm_l[0].pad)
	jb.pressed = true
	Input.parse_input_event(jb.duplicate())
	var up := jb.duplicate()
	up.pressed = false
	Input.parse_input_event(up.duplicate())
	Input.flush_buffered_events()
	var godot_says := Input.is_joy_button_pressed(7, jb.button_index)
	await get_tree().physics_frame  # (we run before Players each tick: it latched in the tick just gone)
	var latched := Players.limb_held(0, 0)
	await get_tree().physics_frame
	t("input: a tap shorter than a frame is latched for exactly one physics tick", not godot_says and latched and not Players.limb_held(0, 0), [godot_says, latched])
	# 5. THE STALE GUARD: what a raw pad held when Steam took it never reads as held.
	Input.parse_input_event(jb.duplicate())
	var axis := InputEventJoypadMotion.new()
	axis.device = 7
	axis.axis = JOY_AXIS_LEFT_X
	axis.axis_value = 0.8
	Input.parse_input_event(axis)
	Input.flush_buffered_events()
	await frames(3)
	var before := Players.limb_held(0, 0) and Players.stick(7).x > 0.7
	Players.suspect_raw("the battery's Steam took the pad")
	var stale_ignored := not Players.limb_held(0, 0) and Players.stick(7) == Vector2.ZERO and Input.is_joy_button_pressed(7, jb.button_index)
	t("input: a button and stick down when Steam takes the pad are ignored (Godot still says held)", before and stale_ignored, [before, stale_ignored])
	# The pad speaks again (it wasn't taken after all): it carries straight on.
	axis = axis.duplicate()
	axis.axis_value = 0.6
	Input.parse_input_event(axis)
	Input.parse_input_event(up.duplicate())
	Input.parse_input_event(jb.duplicate())
	Input.flush_buffered_events()
	await frames(3)
	t("input: a pad that speaks again is live again at once", Players.limb_held(0, 0) and is_equal_approx(Players.stick(7).x, 0.6), [Players.limb_held(0, 0), Players.stick(7)])
	Input.parse_input_event(up.duplicate())
	axis = axis.duplicate()
	axis.axis_value = 0.0
	Input.parse_input_event(axis)
	Input.flush_buffered_events()
	Players._on_joy_connection_changed(7, false)
	await frames(3)
	# 6. STEAM'S HOLD: an action going "inactive" for a blink never drops a held limb.
	var si := preload("res://core/steam_input.gd").new()
	var d := {"buttons": {}, "stick": Vector2.ZERO}
	si.devices[3000] = d
	var pressed_edge := si.feed_digital(d, "arm_r", true, true, 1000)
	si.feed_steer(d, true, Vector2(0.0, 0.9), 1000)
	si.feed_flags(3000, d, true, true, 1000)
	si.feed_digital(d, "arm_r", false, false, 1100)  # the blink: Steam says "inactive"
	si.feed_steer(d, false, Vector2.ZERO, 1100)
	si.feed_flags(3000, d, false, false, 1100)
	var through_blink := si.button(3000, "arm_r") and si.stick(3000).y > 0.8 and bool(d.gameplay_active)
	si.feed_digital(d, "arm_r", true, true, 1150)  # back
	var still := si.button(3000, "arm_r")
	si.feed_digital(d, "arm_r", false, false, 1160)
	si.feed_digital(d, "arm_r", false, false, 1160 + si.HOLD_MS + 20)  # really gone: it lets go
	si.feed_steer(d, false, Vector2.ZERO, 1160 + si.HOLD_MS + 20)
	si.feed_flags(3000, d, false, false, 1160 + si.HOLD_MS + 20)
	var let_go := not si.button(3000, "arm_r") and si.stick(3000) == Vector2.ZERO
	var live_kept := bool(d.gameplay_active)
	si.feed_flags(3000, d, false, false, 1150 + si.LIVE_MS + 500)
	t("input: Steam's one-frame 'inactive' blink doesn't drop a held limb or the stick", pressed_edge and through_blink and still, [pressed_edge, through_blink, still])
	t("input: an action really gone is released after the hold, and the layout's 'live' flag outlasts a blink", let_go and live_kept and not bool(d.gameplay_active), [let_go, live_kept, d.gameplay_active])
	# Steam's own latch: a press between two physics ticks.
	var d2 := {"buttons": {}, "stick": Vector2.ZERO}
	si.devices[3001] = d2
	si.feed_digital(d2, "lock", true, true, 5000)
	si.feed_digital(d2, "lock", true, false, 5008)  # up again before any physics tick
	si.tick_latch()
	var seen_once := si.button(3001, "lock")
	si.tick_latch()
	t("input: a Steam press between two physics ticks is seen by exactly one", seen_once and not si.button(3001, "lock"))
	si.free()
	# 7. THE DRIVER'S SLOT: a climber this machine owns always has a driver.
	Players.clear_players()
	var made := Players.resolve_slot(3, 0)
	t("input: a machine with no local player gets one when a climber needs a driver", made == 0 and Players.slots.size() == 1 and int(Players.slots[0].device) == Players.ANY)
	Players.fake[1000].buttons = {"leg_l": true}
	t("input: a slot index that doesn't exist reads the whole machine (one local player)", Players.limb_held(5, 2) and Players.resolve_slot(5, 0) == 0)
	Players.fake[1000].buttons = {"lock": true}
	await frames(2)
	t("input: ...and its Lock In edge arrives too", Players.lock_pressed(5) and not Players.lock_pressed(5))
	Players.fake[1000].buttons = {}
	# 8. The window's focus is known (main shows the notice), and the log has it all.
	Players._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	var lost := not Players.focused
	Players._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	t("input: losing the window's focus is noticed and logged", lost and Players.focused and Players.health().contains("PLAYER 1") and FileAccess.file_exists(Players.LOG_PATH) and Players._log.any(func(l): return str(l).contains("LOST FOCUS")))
	Players.fake.clear()
	Players.clear_players()
	Players.camera = null
	cam.queue_free()
	# 8b. NO GHOSTS: a piece whose climber is gone must not silence a climber that
	#     touches it (the typed read of the freed climber was a script error inside
	#     the tick: no grabs, no "touching the ground", no steering).
	var floor := static_box(Vector2(0, -0.5), Vector2(6, 0.5))
	var alive := spawn(Vector2(0, 0.05))
	await seconds(0.6)
	var stood := alive.touches_solid()
	var dead: Climber = ClimberScript.new()
	dead.climber_id = 9001
	add_child(dead)
	var ghost := RigidBody3D.new()
	var gcol := CollisionShape3D.new()
	var gshape := SphereShape3D.new()
	gshape.radius = 0.25
	gcol.shape = gshape
	ghost.add_child(gcol)
	ghost.collision_layer = Climber.LAYER_LIVE
	ghost.collision_mask = 0
	ghost.freeze = true
	ghost.set_meta("climber", dead)
	ghost.set_meta("piece", "torso")
	world.add_child(ghost)
	ghost.global_position = alive.bodies["hand_l"].global_position
	Climber.sync_server(ghost)
	dead.free()  # the climber is gone; its piece stands in the world with its name on it
	await frames(6)
	var touching_ghost: bool = (alive.bodies["hand_l"] as RigidBody3D).get_colliding_bodies().has(ghost)
	t("ghosts: a piece whose climber is gone reads as nobody's (no error)", Climber.climber_of(ghost) == null and Climber.is_ghost(ghost) and not Climber.is_ghost(floor))
	(alive.driver as Drivers.ScriptDriver).set_limb(1, true, Vector2.UP)
	await frames(4)
	t("ghosts: a climber touching one still stands, grabs and steers", stood and touching_ghost and alive.touches_solid() and alive.active_limb() == 1 and alive.limbs[0].grab_other != ghost, [stood, touching_ghost, alive.touches_solid(), alive.active_limb()])
	# A climber freed any way but remove() takes its pieces with it.
	var doomed := spawn(Vector2(4, 0.05))
	var pieces: Array = doomed.bodies.values()
	doomed.free()
	await frames(2)
	t("ghosts: a climber freed under the game leaves no pieces behind", pieces.all(func(b): return not is_instance_valid(b)))
	alive.remove()
	ghost.queue_free()
	floor.queue_free()
	await frames(2)
	# 9. TWENTY: the lobby takes twenty climbers and no more, a 20-player match starts,
	#    and the waiting room's stream slows to keep the host's load level.
	Net.members.clear()
	for i in 19:
		Net.members[i + 1] = {"name": "M%d" % i, "players": [{"name": "P%d" % i, "tint": Color.WHITE, "slot": 0}], "ready": true}
	t("twenty: a lobby of 19 takes a 20th climber and refuses a 21st", Net.MAX_CLIMBERS == 20 and Net.MAX_MACHINES == 20 and Net.can_fit_players(99, 1) and not Net.can_fit_players(99, 2))
	t("twenty: the roster for 19 machines has 19 climbers, each on its own machine's slot 0", Net.build_roster().size() == 19 and Net.build_roster().all(func(r): return int(r.slot) == 0))
	Net.members.clear()
	var g := make_game("tower", 20, 30.0, "plaza")
	t("twenty: a 20-player Tower match starts", await wait_phase(g, "turn") and g.roster.size() == 20)
	t("twenty: one live climber streams at the full rate", is_equal_approx(g.stream_hz(), Game.STREAM_HZ))
	g.queue_free()
	await frames(2)
	var g2 := make_game("scramble", 20, 30.0, "plaza")
	t("twenty: a 20-player Classic starts its first one-versus-one", await wait_phase(g2, "round") and g2.live.size() == 2, g2.live.size())
	# Twenty moving at once (the waiting room): the rate falls to the floor.
	for k in 18:
		g2._rpc_spawn(2 + k if g2.roster.size() > 2 + k else 0, 500 + k, Vector2(-7.0 + 0.7 * k, 0.05), "W%d" % k)
	await frames(2)
	var moving := g2.climbers.values().filter(func(c): return c.state != Climber.State.FROZEN).size()
	t("twenty: with twenty moving climbers the stream falls to %d a second" % int(Game.STREAM_MIN_HZ), moving >= 20 and is_equal_approx(g2.stream_hz(), Game.STREAM_MIN_HZ), [moving, g2.stream_hz()])
	g2.queue_free()
	await frames(2)


## OUT COLD, STILL BOUNCED (Parker 11-10: "knocked out climbers should bounce off the
## ropes and the floating things in Del Mar"): knocked out and thrown at the ring ropes,
## the climber comes back; knocked out and dropped on a floatie, it's thrown up.
func _run_korope() -> void:
	var g := make_game("tower", 1, 60.0, "plaza")
	if not await wait_phase(g, "turn", 10.0):
		t("korope: a turn starts", false)
		return
	var c: Climber = g.live_climbers()[0]
	await seconds(0.6)
	c.release_all()
	c._impact_guard = 0.0
	c.knock_out()
	var shift_ko := Vector3(7.6 - c.centre_of_mass().x, 0.4, 0.0)
	for b in c.bodies.values():
		var rb := b as RigidBody3D
		rb.global_position += shift_ko
		Climber.sync_server(rb)
		rb.linear_velocity = Vector3(4.0, 0.0, 0.0)
	var was_out := c.knockout_left > 0.0
	var back_ko := 0.0
	for k in int(0.8 * Engine.physics_ticks_per_second):
		await get_tree().physics_frame
		var v := Vector2.ZERO
		for b in c.bodies.values():
			v += Vector2(b.linear_velocity.x, b.linear_velocity.y) * b.mass
		back_ko = minf(back_ko, v.x / c.total_mass)
	t("korope: a knocked-out climber bounces off the ring ropes", was_out and back_ko < -3.0 and c.centre_of_mass().x < Climber.rope_x, "back at %.2f m/s, x %.2f" % [back_ko, c.centre_of_mass().x])
	g.end_match()
	g.queue_free()
	await frames(2)
	# The floaties: a knocked-out climber falling onto one is thrown up like anyone.
	var fl := DelMarFloaties.new()
	add_child(fl)
	fl.setup(5, Stage.WATER_Y, 104.5, 135.0)
	fl.tick(0.0)
	var k2 := spawn(Vector2(float(fl._items[0].x), Stage.WATER_Y + 0.6))
	k2._impact_guard = 0.0
	k2.knock_out()
	for b in k2.bodies.values():
		(b as RigidBody3D).linear_velocity = Vector3(0, -4.0, 0)
	var hit := -1
	for k in 40:
		await get_tree().physics_frame
		hit = fl.bounce(k2)
		if hit >= 0:
			break
	var up := 0.0
	for b in k2.bodies.values():
		up += (b as RigidBody3D).linear_velocity.y * (b as RigidBody3D).mass
	t("korope: a knocked-out climber bounces off a floatie", k2.knockout_left > 0.0 and hit >= 0 and up / k2.total_mass > 2.0, "hit %d, up %.2f m/s" % [hit, up / k2.total_mass])
	k2.remove()
	fl.queue_free()
	await frames(2)


## HOT SWAPPING (Parker 11-11: "some games are weird and dont let you hot swap
## between a newly plugged in controller and your keyboard. Make sure we can"). The
## one-player slot (Practice, and every player online) on a pad plugged in mid-session,
## mid-hold, unplugged mid-hold, and back on the keyboard, with the glyphs following.
func _run_hotswap() -> void:
	var cam := Camera3D.new()
	cam.position = Vector3(0, 2, 10)
	add_child(cam)
	Players.camera = cam
	Players.fake.clear()
	Players.clear_players()
	Players.add_online_player("Hot Swapper")  # the online player: the ANY slot
	Players.prepare_online("Hot Swapper")
	t("hotswap: the online player reads every device (one slot, ANY)", Players.slots.size() == 1 and int(Players.slots[0].device) == Players.ANY)
	var arm_l_key := int(Players.binds.kbm.arm_l[0].key)
	var press := func(code: int, down: bool) -> void:
		var e := InputEventKey.new()
		e.physical_keycode = code
		e.keycode = code
		e.pressed = down
		Input.parse_input_event(e)
		Input.flush_buffered_events()
	# 1. On the keyboard, no pad on the machine.
	press.call(arm_l_key, true)
	await frames(2)
	var aim = Players.limb_aim(0, null, 0)
	t("hotswap: keyboard first: the key holds the hand, the mouse aims it", Players.limb_held(0, 0) and aim is Dictionary and aim.has("point"), aim)
	# 2. A pad is plugged in MID-HOLD and grabs the same hand: its stick takes the
	#    hand that very frame (the pad list is rebuilt when the count moves).
	Players.fake[1005] = {"buttons": {"arm_l": true}, "stick": Vector2(0.0, 0.95)}
	aim = Players.limb_aim(0, null, 0)
	t("hotswap: a pad plugged in mid-hold steers the hand at once", Players.limb_held(0, 0) and aim is Dictionary and aim.has("dir") and aim.dir.y > 0.9, aim)
	# 3. The key lets go while the pad still holds: the hand never drops.
	press.call(arm_l_key, false)
	await frames(2)
	t("hotswap: the key letting go doesn't drop a hand the pad holds", Players.limb_held(0, 0) and Players.limb_aim(0, null, 0).has("dir"))
	# 4. Every limb and Lock In work from the new pad.
	Players.fake[1005].buttons = {"arm_r": true, "leg_l": true, "leg_r": true}
	var all_limbs: bool = not Players.limb_held(0, 0) and Players.limb_held(0, 1) and Players.limb_held(0, 2) and Players.limb_held(0, 3)
	Players.fake[1005].buttons = {}
	await frames(2)
	Players.lock_pressed(0)  # (drop anything queued)
	Players.fake[1005].buttons = {"lock": true}
	await frames(2)
	var locked := Players.lock_pressed(0)
	Players.fake[1005].buttons = {}
	await frames(2)
	t("hotswap: every limb and Lock In work from the newly plugged pad", all_limbs and locked, [all_limbs, locked])
	# 5. Back to the keyboard with the pad still plugged in and its stick resting off
	#    centre: the key's hand is aimed by the mouse, and Lock In works from the keyboard.
	Players.fake[1005].stick = Vector2(0.4, 0.2)
	press.call(arm_l_key, true)
	await frames(2)
	aim = Players.limb_aim(0, null, 0)
	t("hotswap: back on the keyboard, the mouse aims (the resting pad doesn't)", Players.limb_held(0, 0) and aim is Dictionary and aim.has("point"), aim)
	press.call(arm_l_key, false)
	await frames(2)
	Players.lock_pressed(0)
	press.call(int(Players.binds.kbm.lock[0].key), true)
	await frames(2)
	var kb_lock := Players.lock_pressed(0)
	press.call(int(Players.binds.kbm.lock[0].key), false)
	await frames(2)
	t("hotswap: Lock In from the keyboard with a pad plugged in", kb_lock)
	# 6. Unplugged MID-HOLD while the key holds the same hand: no error, the hand stays
	#    held, the mouse takes the aim back.
	press.call(arm_l_key, true)
	Players.fake[1005].buttons = {"arm_l": true}
	await frames(2)
	Players.fake.erase(1005)
	aim = Players.limb_aim(0, null, 0)
	t("hotswap: the pad unplugged mid-hold leaves the key's hand held, the mouse aiming", Players.limb_held(0, 0) and aim is Dictionary and aim.has("point"), aim)
	press.call(arm_l_key, false)
	await frames(2)
	t("hotswap: ...and let go, nothing is left held", not Players.limb_held(0, 0) and not Players.limb_held(0, 1))
	# 7. A REAL raw pad appearing (Godot's connect signal and its first events) never
	#    makes a second player or turns the online player into a pad-only one.
	Players._on_joy_connection_changed(6, true)
	var jb := InputEventJoypadButton.new()
	jb.device = 6
	jb.button_index = int(Players.binds.pad.arm_r[0].pad)
	jb.pressed = true
	Input.parse_input_event(jb.duplicate())
	Input.flush_buffered_events()
	await frames(2)
	var raw_holds := Players.limb_held(0, 1)
	var glyph_dev := Players.effective_device(0)
	var pad_glyphs := Glyphs.limb_glyphs(0)
	jb.pressed = false
	Input.parse_input_event(jb.duplicate())
	Input.flush_buffered_events()
	await frames(2)
	t("hotswap: a raw pad plugged in mid-session drives the online player at once", raw_holds and Players.slots.size() == 1 and int(Players.slots[0].device) == Players.ANY, [raw_holds, Players.slots.size()])
	# (The left hand: X on the pad, A on the keys. The pad's right hand is A too.)
	t("hotswap: the glyphs switch to the pad's buttons on its first press", glyph_dev == 6 and str(pad_glyphs[0].text) == Players.bind_label(Players.binds.pad.arm_l[0]) and str(pad_glyphs[0].text) != Players.bind_label(Players.binds.kbm.arm_l[0]), [glyph_dev, pad_glyphs[0].text])
	press.call(arm_l_key, true)
	await frames(2)
	var kbm_glyphs := Glyphs.limb_glyphs(0)
	press.call(arm_l_key, false)
	await frames(2)
	t("hotswap: ...and back to the keys' letters on a key press", Players.effective_device(0) == Players.KBM and str(kbm_glyphs[0].text) == Players.bind_label(Players.binds.kbm.arm_l[0]), kbm_glyphs[0].text)
	Players._on_joy_connection_changed(6, false)
	t("hotswap: the raw pad unplugged leaves the online player whole (still ANY, not 'disconnected')", Players.slots.size() == 1 and int(Players.slots[0].device) == Players.ANY and not Players.slots[0].get("disconnected", false))
	# 8. A Steam controller appearing mid-session (Steam lists them twice a second)
	#    is read by the one-player slot too: the battery fakes its device entry.
	var si = Net.steam_input
	var stand_in: bool = si == null  # (--no-steam: a bare Steam Input with no Steam behind it)
	if stand_in:
		si = load("res://core/steam_input.gd").new()
		Net.steam_input = si
	if si != null:
		si.devices[3007] = {"buttons": {"arm_l": true}, "stick": Vector2(0.9, 0.0), "gameplay_active": true, "menu_active": true}
		aim = Players.limb_aim(0, null, 0)
		var steam_holds := Players.limb_held(0, 0)
		si.devices.erase(3007)
		t("hotswap: a Steam controller appearing mid-session holds and steers", steam_holds and aim is Dictionary and aim.has("dir"), [steam_holds, aim])
	if stand_in:
		Net.steam_input = null
		si.free()
	Players.fake.clear()
	Players.clear_players()
	cam.queue_free()


func _run_inputreconnect() -> void:
	var cleaned := Net._clean_players([{"name": "Steam Guest", "random": true, "slot": 0}])
	t("names: host preserves guest randomized character flag", cleaned[0].random)
	t("names: explicit custom name remains supported", not Net._clean_players([{"name": "Custom", "random": false}])[0].random)
	Players.clear_players()
	Players.add_player(0, "Pad player")
	Players.add_player(1, "Other pad")
	Players._pause_edge[0] = true
	Players._on_joy_connection_changed(0, false)
	t("input: disconnect clears queued pause press", not Players.pause_pressed(0))
	Players._on_joy_connection_changed(2, true)
	t("input: reconnect under new ID restores original player", Players.slots[0].device == 2 and Players.slots[1].device == 1)
	Players._pause_edge[1] = true
	Players.remove_player(0)
	t("input: removing a slot clears stale pause indexes", not Players.pause_pressed(0) and not Players.pause_pressed(1))
	Players.clear_players()
	Players.add_player(Players.ANY)
	Players.fake[1000] = {"buttons": {}, "stick": Vector2.RIGHT}
	Players.last_device = Players.KBM
	# (the 11-10 input law: who HOLDS a limb aims it; "who spoke last" only picks glyphs)
	var idle = Players.limb_aim(0, null, 0)
	t("input: an idle controller's stick is still read (nothing is switched off by the last device)", Players.stick(Players.ANY) == Vector2.RIGHT and idle is Dictionary and idle.has("dir"))
	Players.fake[1000].buttons = {"arm_l": true}
	var held = Players.limb_aim(0, null, 0)
	t("input: a limb held on the pad is aimed by that pad's stick whatever spoke last", held is Dictionary and held.has("dir") and held.dir == Vector2.RIGHT)
	Players.fake.erase(1000)
	Players.clear_players()
func _run_chairbodyhits() -> void:
	var g := make_game("practice", 1, 60.0, "plaza", true)
	await wait_phase(g, "turn")
	var victim: Climber = g.partner
	for piece_name in victim.bodies:
		if piece_name == "head":
			continue
		g.chair.set_hit_count(0)
		var piece: RigidBody3D = victim.bodies[piece_name]
		var hit := {"piece": piece_name, "offset": Vector3.ZERO, "impulse": Vector3.RIGHT * piece.mass * 9.0, "speed": 8.0}
		g._apply_chair_hits({-2: hit})
		t("chair: heavy hit to %s damages chair without knockout" % piece_name, g.chair.hit_count == 1 and victim.knockout_left == 0)
		hit.speed = 3.0
		g._apply_chair_hits({-2: hit})
		t("chair: light hit to %s preserves durability" % piece_name, g.chair.hit_count == 1 and victim.knockout_left == 0)
	var head: RigidBody3D = victim.bodies["head"]
	g._apply_chair_hits({-2: {"piece": "head", "offset": Vector3.ZERO, "impulse": Vector3.RIGHT * head.mass * 9.0, "speed": 8.0}})
	t("chair: heavy head hit still damages chair and knocks out victim", g.chair.hit_count == 2 and victim.knockout_left > 0)
	g.end_match()
	g.queue_free()
	await frames(2)

func _run_kostars() -> void:
	var g := make_game("practice", 1, 50.0, "plaza", true)
	await wait_phase(g, "turn")
	var c: Climber = g.partner
	var head: RigidBody3D = c.bodies["head"]
	var events := [0]
	c.knocked_out.connect(func(): events[0] += 1)
	g._chair_impact(c, "head", Vector3.ZERO, Vector3.RIGHT * head.mass * 5)
	t("KO stars: head hit shows six atlas stars immediately", is_instance_valid(c.knockout_stars) and c.knockout_stars.visible and c.knockout_stars.stars.size() == 6)
	var halo = c.knockout_stars
	var first: Vector3 = halo.stars[0].position
	halo._process(.2)
	t("KO stars: carousel advances", first.distance_to(halo.stars[0].position) > .05)
	c.set_physics_process(false)
	t("KO stars: begin invisible at individual orbit positions", halo.stars.all(func(star): return not star.visible) and halo.stars[0].position.length() > .1)
	c._physics_process(.15)
	t("KO stars: grow halfway in 0.15 seconds", is_equal_approx(halo.stars[0].scale.x, c.body_scale * .85 * .5))
	c._physics_process(.15)
	t("KO stars: reach 15 percent smaller full size at 0.3 seconds", is_equal_approx(halo.stars[0].scale.x, c.body_scale * .85))
	c._physics_process(.3)
	var remaining := c.knockout_left
	var guard := c._impact_guard
	for i in 8:
		g._chair_impact(c, "head", Vector3.ZERO, Vector3.RIGHT * head.mass * 6)
	t("KO: repeated chair hits cannot refresh timer or guard", c.knockout_left == remaining and c._impact_guard == guard and events[0] == 1)
	c._physics_process(remaining - .3)
	t("KO stars: hold full size until last 0.3 seconds", is_equal_approx(halo.stars[0].scale.x, c.body_scale * .85))
	c._physics_process(.15)
	t("KO stars: shrink halfway with 0.15 seconds left", is_equal_approx(halo.stars[0].scale.x, c.body_scale * .85 * .5))
	c._physics_process(c.knockout_left)
	t("KO stars: disappear on exact wake tick", c.knockout_left == 0 and not halo.visible)
	c._physics_process(.81)
	g._chair_impact(c, "head", Vector3.ZERO, Vector3.RIGHT * head.mass * 5)
	t("KO: new knockout allowed after waking and recovery guard", c.knockout_left == Climber.KNOCKOUT_DURATION and halo.visible and events[0] == 2)
	head.global_position += Vector3(1,2,0)
	head.rotation.z = PI
	halo._process(0)
	t("KO stars: follow fallen head while staying world upright", halo.global_position.y > head.global_position.y and halo.global_basis.is_equal_approx(Basis.IDENTITY))
	c.freeze()
	t("KO stars: freeze removes halo", not halo.visible)
	g.end_match()
	g.queue_free()
	await frames(2)


func _run_donkey() -> void:
	var g := make_game("tower", 1, 60, "plaza", true)
	g.host_start({"mode": "tower", "timer": 60.0, "stage": "plaza", "base": "donkey"}, g.roster)
	await wait_phase(g, "turn")
	t("donkey: collision hulls activate contact trigger", g.stage.base_bodies.all(func(b): return b.has_meta("donkey_voice")))
	# (one mesh now: its head is what is drawn inside the head and muzzle pieces)
	var skin: MeshInstance3D = g.stage.base_root.find_children("*", "MeshInstance3D", true, false)[0]
	var seen := AABB()
	for si in skin.mesh.get_surface_count():
		for v: Vector3 in skin.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]:
			if ["head", "muzzle"].any(func(k): return Geometry2D.is_point_in_polygon(Vector2(v.x, v.y), PackedVector2Array(DonkeyBase.PIECES[k]))):
				seen = AABB(v, Vector3.ZERO) if seen == AABB() else seen.expand(v)
	t("donkey: sound origin matches visible head", seen.has_volume() and g.stage.base_root.to_global(g.stage.donkey_head).distance_to(skin.to_global(seen.get_center())) < 0.001, "%s against %s" % [g.stage.donkey_head, seen.get_center()])
	t("donkey: contact cooldown prevents repeated rolls", g._donkey_contact_ready("test") and not g._donkey_contact_ready("test"))
	t("donkey: chance is ten percent", is_equal_approx(g.DONKEY_CHANCE, 0.10))
	for clip in Sound.SFX["donkey"]:
		g._play_donkey(clip)
		var voices := g.stage.base_root.get_children().filter(func(n): return n is AudioStreamPlayer3D and n.stream.resource_path.contains(clip))
		t("donkey: approved clip plays once from head", voices.size() == 1 and voices[0].playing and voices[0].global_position.distance_to(g.stage.base_root.to_global(g.stage.donkey_head)) < 0.001, clip)
		var active: AudioStreamPlayer3D = g._donkey_voice
		g._play_donkey(clip, true)
		t("donkey: repeated proc cannot overlap or interrupt", g._donkey_voice == active and not g._donkey_contact_ready("busy"))
		t("donkey: normal volume matches bell gain", is_equal_approx(active.volume_db, linear_to_db(2.0)))
		await seconds(2.1)
		t("donkey: natural finish unlocks playback", not g._donkey_busy())
		g._play_donkey(clip, true)
		t("donkey: chair adds same double volume as bell", g._donkey_busy() and is_equal_approx(g._donkey_voice.volume_db, linear_to_db(4.0)))
		await seconds(2.1)
	g.stage.set_base(g.world, "bell")
	t("donkey: bell contacts cannot activate donkey", not g._donkey_contact_ready("other"))
	g.end_match()
	g.queue_free()
	await frames(2)


func _run_ropesides() -> void:
	var old_rope := Climber.rope_x
	Climber.rope_x = 8.0
	var c: Climber = ClimberScript.new()
	add_child(c)
	c.build(Vector2.ZERO, world)
	c.set_physics_process(false)
	var bounces := [0]
	c.rope_bounced.connect(func(_at, _speed): bounces[0] += 1)
	for side in [-1.0, 1.0]:
		for speed in [-3.0, 0.0, 3.0]:
			for body: RigidBody3D in c.bodies.values():
				body.global_position = Vector3(side * (Climber.rope_x + 0.18), 0.8, 0)
				body.linear_velocity = Vector3(side * speed, -4.0, 0)
				Climber.sync_server(body)
			c._rope_wait = 0.0
			var before: int = bounces[0]
			c._tick_ropes(1.0 / 120)
			t("outside rope: left/right, incoming/outgoing/falling launches inward and up", c.bodies.chest.linear_velocity.x * side < 0 and c.bodies.chest.linear_velocity.y > 0 and bounces[0] == before + 1, [side, speed])
			c._tick_ropes(1.0 / 120)
			t("outside rope: cooldown prevents repeated launch events", bounces[0] == before + 1)
		for body: RigidBody3D in c.bodies.values():
			body.global_position = Vector3(side * (Climber.rope_x - 0.1), 0.8, 0)
			body.linear_velocity = Vector3(-side * 3.0, 2.0, 0)
			Climber.sync_server(body)
		c._rope_wait = 0.0
		var before: int = bounces[0]
		c._tick_ropes(1.0 / 120)
		t("inside rope: moving away stays unchanged", bounces[0] == before and c.bodies.chest.linear_velocity.is_equal_approx(Vector3(-side * 3.0, 2.0, 0)))
	c.remove()
	c.queue_free()
	Climber.rope_x = old_rope
	await frames(2)


func _check_practice_camera(g: Game, mode_id: String) -> void:
	var main = load("res://game/main.gd").new()
	main.game = g
	main.cam = Camera3D.new()
	add_child(main.cam)
	main.line_bar = MeshInstance3D.new()
	add_child(main.line_bar)
	main.screen = "hud"
	var player: Climber = g.climbers[g.live[0]]
	player.local_slot = 0
	main._tick_camera(1.0)
	var shared: Vector3 = main._cam_target
	var original_line := g.line
	g.line += 30.0
	main._tick_camera(1.0)
	t(mode_id + ": practice ignores buoy movement", main._cam_target.is_equal_approx(shared))
	g.line = original_line
	main._set_camera_mode(1)
	main._tick_camera(1.0)
	var personal: Vector3 = main._cam_target
	t(mode_id + ": practice follows player", absf(personal.x - player.centre_of_mass().x) < 0.1)
	var loot := preload("res://game/cosmetic_pinata.gd").new()
	loot.contact_enabled = false
	loot.position = Vector3(personal.x, personal.y + 14, 0)
	world.add_child(loot)
	g.pinata_director.current = loot
	main._set_camera_mode(2)
	main._tick_camera(1.0)
	t(mode_id + ": practice includes loot", main._cam_target.z > personal.z and main._cam_target.y > personal.y + 5)
	loot.taken = true
	main._set_camera_mode(0)
	for body: RigidBody3D in g.partner.bodies.values():
		body.global_position.y += 40
	main._tick_camera(1.0)
	t(mode_id + ": distant NPC leaves player in focus", main._personal_camera and main._cam_target.is_equal_approx(personal))
	for body: RigidBody3D in g.partner.bodies.values():
		body.global_position.y -= 40
	g.effect_camera_subject = player
	main.follow_lock_effect(loot)
	g.effect_camera_subject = null
	t(mode_id + ": practice holds lock effect", main._current_lock_subject() == player and main._lock_camera_until_ms - Time.get_ticks_msec() > 2900)
	g.pinata_director.current = null
	loot.queue_free()
	main.cam.queue_free()
	main.line_bar.queue_free()
	main.free()


func _run_practicesettings() -> void:
	for game_type in ["scramble", "tower", "delmar"]:
		var g: Game = GameScript.new()
		g.world = world
		g.dress = false
		add_child(g)
		g.bot_drivers[0] = Drivers.ScriptDriver.new()
		var roster := [{"pid": 0, "name": "Practice", "tint": Color.WHITE, "peer": 1, "slot": 0}]
		var options := {"mode": "practice", "practice_mode": game_type, "base": "cactus", "stage": "plaza", "timer": 45.0}
		t("practice setup: starts solo " + game_type, g.host_start(options, roster))
		await wait_phase(g, "turn")
		t("practice setup: defaults to no NPC", g.partner == null)
		t("practice setup: selected arena and base", g.stage.delmar == (game_type == "delmar") and g.stage.base_id == "cactus")
		var clock := g.clock
		await seconds(0.25)
		t("practice setup: untimed and non-eliminating", is_equal_approx(clock, g.clock) and g.practice and not g._game_decided([0]))
		if game_type == "delmar":
			var c: Climber = g.live_climbers()[0]
			var old_id := c.climber_id
			c.bodies.head.global_position.y = Stage.WATER_Y - 1.0
			g._check_bounds()
			# (in the drink it sinks first: back once under, or after Game.SINK_MAX_S)
			for k in int((Game.SINK_MAX_S + 1.0) * Engine.physics_ticks_per_second):
				if g.live[0] != old_id:
					break
				await get_tree().physics_frame
			t("practice setup: sea fall respawns without elimination", g.live[0] != old_id and g.alive[0] and g.phase == "turn")
		g.end_match()
		options.practice_npc = true
		g.host_start(options, roster)
		await wait_phase(g, "turn")
		var npc: Climber = g.partner
		t("practice setup: NPC opt-in creates standard climber", npc != null and npc.bodies.size() == 16 and npc.driver is Drivers.ScriptDriver)
		t("practice setup: stationary NPC uses passive inputs", npc.driver != null and npc.active_limb() == -1)
		var c: Climber = g.live_climbers()[0]
		_check_practice_camera(g, game_type)
		if g.chair != null:
			g.chair.pick_up(npc, 0)
			npc.limb_selected.emit(-1, Vector3.ZERO)
			t(game_type + ": NPC releases chair immediately", g.chair.holder == -1)
		t("practice setup: NPC mass matches player", is_equal_approx(npc.total_mass, c.total_mass))
		npc.attach(0, c.bodies.chest)
		t("practice setup: NPC can grip a player", npc.limbs[0].grab_other == c.bodies.chest)
		npc.knock_out()
		t("practice setup: NPC knockout releases grips", npc.knockout_left > 0 and npc.stuck_count() == 0)
		g.end_match()
		t("practice setup: leaving removes NPC", g.partner == null)
		g.queue_free()
		await frames(2)

func _run_practiceai() -> void:
	for level in ["easy", "hard"]:
		var g := make_game("practice", 1, 60.0, "plaza")
		await wait_phase(g, "turn")
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("--ai-base=") or arg.begins_with("--ai-mode="):
				var options := g.settings.duplicate()
				options["base" if arg.begins_with("--ai-base=") else "practice_mode"] = arg.get_slice("=", 1)
				g.host_start(options, g.roster)
				await wait_phase(g, "turn")
		g.set_practice_ai(level)
		var peak := 0.0
		var invalid_inputs := false
		for tick in 3600:
			await frames(1)
			var bot = g.partner
			peak = maxf(peak, bot.top_height())
			var pressed := 0
			for held in bot.brain.holds:
				pressed += int(held)
			invalid_inputs = invalid_inputs or pressed > 1
			if bot.state == Climber.State.FROZEN:
				break
		t("AI " + level + ": only one active limb", not invalid_inputs)
		t("AI " + level + ": climbs and locks under normal rules", g.partner.state == Climber.State.FROZEN, "peak=" + str(peak))
		g.end_match()
		g.queue_free()
		await frames(3)
		await _clear()


func _run_practiceairules() -> void:
	var g := make_game("practice", 1, 60.0, "plaza")
	await wait_phase(g, "turn")
	var bot = g.partner
	await frames(30)
	t("AI stationary: no active limb", bot.active_limb() == -1)
	g.set_practice_ai("hard")
	t("AI setting: changes live partner without respawning", g.partner == bot and bot.difficulty == "hard")
	bot.set_physics_process(false)
	bot.release_all()
	var pose: PackedFloat32Array = bot.pose()
	for i in range(0, pose.size(), 3):
		pose[i] += 5.0
		pose[i + 1] += 8.0
	bot.apply_pose(pose)
	t("AI airborne: cannot lock above line", not g.partner_can_lock())
	g.lock_partner()
	t("AI airborne: lock request leaves NPC live", bot.state == Climber.State.LIVE)
	g.set_practice_ai("stationary")
	g._spawn_partner()
	t("AI respawn: preserves chosen setting", g.partner.difficulty == "stationary")
	bot = g.partner
	await frames(20)
	g.chair.pick_up(bot, 0)
	bot.brain.set_limb(0, true, Vector2(1, 0))
	bot._select_active_limb()
	g._tick_chair(1.0 / 120.0)
	t("AI chair: negative NPC id remains a valid carrier", g.chair.holder == -2 and g.chair.grip_joint.is_valid())
	g.set_practice_ai("none")
	t("AI none: removes NPC and releases carried chair", g.partner == null and g.chair.holder == -1 and not g.settings.practice_npc)
	await frames(30)
	t("AI none: stays removed", g.partner == null)
	g.set_practice_ai("easy")
	t("AI re-enable: spawns selected difficulty", g.partner != null and g.partner.difficulty == "easy")
	g.end_match()
	t("AI cleanup: no partner or stale tower id", g.partner == null and not g.climbers.has(-2) and not g.tower.has(-2))
	g.queue_free()
	await frames(3)

func _run_practiceaicombat() -> void:
	var g := make_game("practice", 1, 60.0, "plaza")
	await wait_phase(g, "turn")
	await frames(20)
	var bot = g.partner
	var rival: Climber = g.climbers[g.live[0]]
	rival.release_all()
	var pose := rival.pose()
	var shift := bot.centre_of_mass().x + 1.25 - rival.centre_of_mass().x
	for i in range(0, pose.size(), 3):
		pose[i] += shift
	rival.apply_pose(pose)
	g.set_practice_ai("hard")
	bot.brain.set_limb(1, true, Vector2(1, 0))
	bot._select_active_limb()
	g.chair.pick_up(bot, 1)
	var struck := false
	var attacked := false
	for tick in 720:
		await frames(1)
		attacked = attacked or bot.intent == "Chair strike"
		struck = struck or rival.knockout_left > 0
		if struck:
			break
	t("AI hard: uses carried chair against nearby rival", attacked)
	t("AI hard: physical head strike can knock rival out", struck)
	g.end_match()
	g.queue_free()
	await frames(3)

func _run_practiceairounds() -> void:
	var g := make_game("practice", 1, 60.0, "plaza")
	await wait_phase(g, "turn")
	await frames(30)
	var stationary = g.partner
	g._next()
	t("AI rounds: Stationary persists without replacement", g.partner == stationary and g.partner.difficulty == "stationary")
	for level in ["easy", "hard"]:
		g.set_practice_ai(level)
		g.partner.set_physics_process(false)
		g.line = -100.0  # legal floor fixture isolates lifecycle from route planning
		await frames(180)
		var old = g.partner
		g.lock_partner()
		var old_id: int = old.climber_id
		t("AI rounds: locked NPC has unique tower id", old.state == Climber.State.FROZEN and old_id >= 0 and g.tower.has(old_id))
		g._next()
		t("AI rounds: " + level + " returns next round", g.partner != old and g.partner.state == Climber.State.LIVE and g.partner.difficulty == level)
		t("AI rounds: previous NPC remains climbable", is_instance_valid(old) and not old.removed and g.climbers.get(old_id) == old and g.tower.has(old_id))
	g.set_practice_ai("none")
	var tower_count := g.tower.size()
	g._next()
	t("AI rounds: No NPC remains disabled", g.partner == null)
	t("AI rounds: disabling NPC preserves built tower", g.tower.size() == tower_count)
	g.end_match()
	t("AI rounds: ending practice clears archived NPCs", g.climbers.is_empty() and g.tower.is_empty())
	g.queue_free()
	await frames(3)

func _run_aicalibration() -> void:
	var base := "barrel"
	var mode_id := "tower"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--ai-base="):
			base = arg.get_slice("=", 1)
		if arg.begins_with("--ai-mode="):
			mode_id = arg.get_slice("=", 1)
	var trial_seeds := [11, 29]
	var levels := ["easy", "hard"]
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--ai-seed="):
			trial_seeds = [int(arg.get_slice("=", 1))]
		if arg.begins_with("--ai-level="):
			levels = [arg.get_slice("=", 1)]
	for trial_seed in trial_seeds:
		for level in levels:
			seed(trial_seed)
			var g := make_game("practice", 1, 60.0, "plaza")
			var options := g.settings.duplicate()
			options.base = base
			options.practice_mode = mode_id
			options.practice_ai = level
			g.host_start(options, g.roster)
			await wait_phase(g, "turn")
			for attempt in 2:
				var start := Time.get_ticks_msec()
				var bot = g.partner
				bot.adapt_to_stalls = not OS.get_cmdline_user_args().has("--ai-baseline")
				bot.placement_speed_limit = 5.0 if bot.adapt_to_stalls else 2.5
				var initial_height := g.measure(bot)
				var highest := initial_height
				var shelf := false
				var obstruction := false
				for tick in 4800:
					await frames(1)
					bot = g.partner
					highest = maxf(highest, g.measure(bot))
					if OS.get_cmdline_user_args().has("--ai-trace") and tick % 600 == 0:
						print("AI_TRACE ", JSON.stringify({"level":level,"round":attempt+1,"tick":tick,"pos":str(bot.centre_of_mass()),"measure":g.measure(bot),"line":g.line,"intent":bot.intent,"grips":bot.stuck_count(),"target":str(bot.target),"ends":[str(bot.limb_end(0)),str(bot.limb_end(1)),str(bot.limb_end(2)),str(bot.limb_end(3))]}))
					shelf = shelf or bot.intent == "Build launch shelf"
					obstruction = obstruction or bot.intent == "Obstruct rival approach"
					if bot.state == Climber.State.FROZEN:
						break
				var success: bool = bot.state == Climber.State.FROZEN
				if OS.get_cmdline_user_args().has("--ai-require-success"):
					t("AI replay: %s %s seed %d round %d locks legally" % [mode_id, level, trial_seed, attempt + 1], success)
				print("AI_TRIAL ", JSON.stringify({"policy":"baseline" if OS.get_cmdline_user_args().has("--ai-baseline") else "tuned","base":base,"mode":mode_id,"seed":trial_seed,"level":level,"round":attempt+1,"success":success,"seconds":(Time.get_ticks_msec()-start)/1000.0,"height_gain":highest-initial_height,"position":str(bot.centre_of_mass()),"shelf":shelf,"obstruction":obstruction,"intent":bot.intent}))
				if attempt == 0:
					g._next()
			g.end_match()
			g.queue_free()
			await frames(3)
			await _clear()  # each trial must start with exactly one arena, not old overlapping stage colliders


# ================================================================ THE PEAK (the solo climb): --peak, --peakride

## The lab: one of each of the mountain's mechanics on a flat floor (tools/peak/areas/lab.py).
func _peak(dir := "") -> Peak:
	var pk := Peak.new()
	world.add_child(pk)
	if dir != "":
		pk.course_dir = dir
	pk.setup(null)
	pk.begin()
	pk.dev_warp = true  # a battery never writes the save
	return pk


func pticks(pk: Peak, n: int) -> void:
	for i in n:
		pk.tick(1.0 / Engine.physics_ticks_per_second)
		await get_tree().physics_frame


func psec(pk: Peak, s: float) -> void:
	await pticks(pk, int(s * Engine.physics_ticks_per_second))


func _peak_climber(pk: Peak, x: float, y: float) -> Climber:
	var c := spawn(pk.world_of(Vector2(x, y)))
	pk.on_player(c, true)
	return c


## Move the whole climber so limb `i`'s end sits on a world point.
func _put_hand(c: Climber, i: int, at: Vector2) -> void:
	var d := at - c.limb_end(i)
	var p := c.pose()
	for k in range(0, p.size(), 3):
		p[k] += d.x
		p[k + 1] += d.y
	c.apply_pose(p)


func _free(c: Climber) -> void:
	c.release_all()
	for l in c.limbs:
		l.regrip = 99.0  # (it won't catch anything until told)


## THE MOUNTAIN'S RULES OF PLAY (the fix run of 11-13, group 1): sharp tips are blunt as
## solids (note 90), a crunch of the head or body knocks you out and a pinched hand does not
## (notes 49, 78), and held between two moving things the one with fewer of your limbs
## (then the lower) lets go (note 83).
func _run_peakrules() -> void:
	var pk := _peak()
	# ---- note 90: a 14 degree spike's point is cut back to a blunt end; a square is untouched
	var spike := PackedVector2Array([Vector2(0, 0), Vector2(0.3, 0), Vector2(0.15, 1.2)])
	var bl := Peak.blunt(spike)
	var tip_w := bl[2].distance_to(bl[3]) if bl.size() == 4 else 0.0
	var tip_y := maxf(bl[2].y, bl[3].y) if bl.size() == 4 else 9.0
	t("peak rules: a sharp point is blunt as a solid (note 90)", bl.size() == 4 and tip_w >= 0.07 and tip_y <= 1.2 - 0.15,
		"end %.3f m across, %.2f m short of the point" % [tip_w, 1.2 - tip_y])
	var sq := PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
	t("peak rules: a square corner is left as it is", Peak.blunt(sq) == sq)
	var c := _peak_climber(pk, -5.0, 2.5)
	await psec(pk, 1.0)
	# ---- notes 49 and 78: the crunch
	var jaw := _rule_box(Vector3(0.2, 0.7, 1.0), true)
	var wall := _rule_box(Vector3(0.2, 0.7, 1.0), false)
	var fake := {"id": "test_jaw", "speed": 1.2, "spin": 0.0}
	pk.things._mover_of[jaw.get_instance_id()] = fake
	var before: int = pk.things.crunches
	for i in int(0.12 * Engine.physics_ticks_per_second):
		var foot := (c.bodies["chest"] as RigidBody3D).global_position
		wall.global_position = foot + Vector3(0.8, 0, 0)  # (beside, not in it: only the jaw touches)
		jaw.global_position = foot + Vector3(-0.8, 0, 0)
		await pticks(pk, 1)
	var hand_only := pk.things.crunches == before and c.knockout_left <= 0.0
	# the jaw closes on the hand only: the hand slips free, nothing happens
	for i in int(0.4 * Engine.physics_ticks_per_second):
		var hp := (c.bodies[c.limbs[1].def.end] as RigidBody3D).global_position
		wall.scale = Vector3(0.35, 0.25, 1.0)
		jaw.scale = Vector3(0.35, 0.25, 1.0)
		wall.global_position = hp + Vector3(0.06, 0, 0)
		jaw.global_position = hp + Vector3(-0.06, 0, 0)
		await pticks(pk, 1)
	hand_only = hand_only and pk.things.crunches == before and c.knockout_left <= 0.0
	t("peak rules: a hand caught between a moving piece and a wall slips free (no knock-out)", hand_only,
		"crunches %d, knocked out %s" % [pk.things.crunches - before, c.knockout_left > 0.0])
	# a still piece and a wall closing on the chest: nobody moves, nothing happens
	wall.scale = Vector3.ONE
	jaw.scale = Vector3.ONE
	fake.speed = 0.0
	c.torn_guard = false  # (CODE-ZONES, note 219: boxes set onto the chest every tick tear the body, which the torn-body guard would knock out; this checks the crunch only)
	for i in int(0.3 * Engine.physics_ticks_per_second):
		var cp := (c.bodies["chest"] as RigidBody3D).global_position
		wall.global_position = cp + Vector3(0.12, 0, 0)
		jaw.global_position = cp + Vector3(-0.12, 0, 0)
		await pticks(pk, 1)
	var still_ok := pk.things.crunches == before and c.knockout_left <= 0.0
	c.torn_guard = true
	t("peak rules: squeezed between two still things is not a crunch", still_ok, "crunches %d" % (pk.things.crunches - before))
	# the moving jaw closes on the chest against the wall: knocked out
	fake.speed = 1.2
	var ko_at := -1.0
	var seen := ""
	for i in int(0.4 * Engine.physics_ticks_per_second):
		var cp2 := (c.bodies["chest"] as RigidBody3D).global_position
		wall.global_position = cp2 + Vector3(0.12, 0, 0)
		jaw.global_position = cp2 + Vector3(-0.12, 0, 0)
		await pticks(pk, 1)
		if i == 3:
			seen = "state %s, ko %.2f, wait %.2f, chest at %s" % [c.state, c.knockout_left, pk.things._ko_wait, (c.bodies["chest"] as RigidBody3D).global_position]
		if c.knockout_left > 0.0:
			ko_at = float(i) / Engine.physics_ticks_per_second
			break
	t("peak rules: the chest crunched between a moving piece and a wall knocks you out (notes 49, 78)",
		ko_at >= 0.0 and pk.things.crunches == before + 1, "after %.2f s; %s" % [ko_at, seen])
	jaw.global_position = Vector3(0, -500, 0)
	wall.global_position = Vector3(0, -510, 0)
	pk.things._mover_of.erase(jaw.get_instance_id())
	c.remove()
	await psec(pk, 0.3)
	# ---- note 83: held between two moving things
	var res: Array = []
	# (one each: a hand on A and a FOOT on B, so A's held point is clearly the higher; which
	# way each thing goes does not matter, only the height when the grip breaks)
	for case in [["two limbs up, one down", [0, 2], [1], 1.0, -1.0], ["hand up, foot down", [0], [2], 1.0, -1.0],
			["hand down, foot up", [0], [2], -1.0, 1.0], ["one moving, one still", [0], [1], 1.0, 0.0]]:
		var c2 := _peak_climber(pk, -5.0, 6.0)
		await psec(pk, 0.4)
		var hi_box := _rule_box(Vector3(0.5, 0.5, 0.5), true)
		var lo_box := _rule_box(Vector3(0.5, 0.5, 0.5), true)
		var on_a: Array = case[1]
		var on_b: Array = case[2]
		var mid := (c2.bodies["chest"] as RigidBody3D).global_position
		hi_box.global_position = mid + Vector3(-0.35, 0.3, 0)  # (level: which ends up lower is
		lo_box.global_position = mid + Vector3(0.35, 0.3, 0)  # decided by which way each goes)
		Climber.sync_server(hi_box)
		Climber.sync_server(lo_box)
		var va := float(case[3])
		var vb := float(case[4])
		pk.things._mover_of[hi_box.get_instance_id()] = {"id": "test_a", "speed": absf(va), "spin": 0.0}
		pk.things._mover_of[lo_box.get_instance_id()] = {"id": "test_b", "speed": absf(vb), "spin": 0.0}
		c2.release_all()
		for i: int in on_a:
			c2.attach(i, hi_box)
		for i: int in on_b:
			c2.attach(i, lo_box)
		var gone_a := 0
		var gone_b := 0
		for k in int(2.0 * Engine.physics_ticks_per_second):
			hi_box.global_position += Vector3(0, va / Engine.physics_ticks_per_second, 0)
			lo_box.global_position += Vector3(0, vb / Engine.physics_ticks_per_second, 0)
			await pticks(pk, 1)
			gone_a = 0
			gone_b = 0
			for i: int in on_a:
				gone_a += 1 if c2.limbs[i].grab_other != hi_box else 0
			for i: int in on_b:
				gone_b += 1 if c2.limbs[i].grab_other != lo_box else 0
			if gone_a + gone_b > 0:
				break
		res.append([case[0], gone_a, on_a.size(), gone_b, on_b.size(), pk.things.last_strain.duplicate()])
		pk.things.last_strain = []
		pk.things._mover_of.erase(hi_box.get_instance_id())
		pk.things._mover_of.erase(lo_box.get_instance_id())
		c2.remove()
		hi_box.queue_free()
		lo_box.queue_free()
		await psec(pk, 0.2)
	t("peak rules: two limbs on the rising thing, one on the sinking: the one-limb grip lets go (note 83)",
		int(res[0][1]) == 0 and int(res[0][3]) == 1, str(res[0]))
	t("peak rules: one limb each: the lower held thing's grip lets go", int(res[1][1]) == 0 and int(res[1][3]) == 1, str(res[1]))
	t("peak rules: one limb each, going the other ways: still the lower one", int(res[2][1]) == 0 and int(res[2][3]) == 1, str(res[2]))
	t("peak rules: one thing still: the grip on the still thing lets go (the moving thing wins)", int(res[3][3]) == 1 and int(res[3][1]) == 0, str(res[3]))
	await _rules_come_back(pk)
	await _rules_flap(pk)
	_rules_flags(pk)
	_rules_pennants(pk)
	await _rules_trophies(pk)


## ---- note 299: nothing comes back inside anyone. A climber hangs from two bars with their chest on the spot of a blown
## dynamite stick, then of a crumbled rung, its time long up: it stays away. They go: it is back. The one hanging there is
## NOT the local player the second time round (any climber counts: the host decides for everyone).
func _rules_come_back(pk: Peak) -> void:
	for case in [["dynamite", {"type": "dynamite", "fuse": 1.0, "respawn": 10.0}, true], ["crumble", {"type": "crumble", "t": 1.0, "respawn": 8.0}, true],
			["crumble, another player's climber", {"type": "crumble", "t": 1.0, "respawn": 8.0}, false]]:
		var c := _peak_climber(pk, -5.0, 7.0)
		_free(c)
		var bars := [bar_at(c.limb_end(0)), bar_at(c.limb_end(1))]
		c.attach(0, bars[0])
		c.attach(1, bars[1])
		var other: Climber = null
		if not bool(case[2]):
			other = _peak_climber(pk, 5.0, 2.5)
		await psec(pk, 1.5)
		var at := pk.local_of(Climber.pos2(c.bodies["chest"]))
		var pts := PackedVector2Array([at + Vector2(-0.4, -0.11), at + Vector2(0.4, -0.11), at + Vector2(0.4, 0.11), at + Vector2(-0.4, 0.11)])
		var sb := StaticBody3D.new()
		sb.collision_layer = 0
		sb.collision_mask = 0
		pk._add_shapes(sb, pts, -Peak.HALF, Peak.HALF)
		sb.set_meta("peak_pts", pts)
		var look := Node3D.new()
		sb.add_child(look)
		pk.add_child(sb)
		Climber.sync_server(sb)
		pk.things.add_hold(sb, case[1], look, Color.WHITE, Color.WHITE, pk.areas[0])
		var h: Dictionary = sb.get_meta("peak_hold")
		h["layer"] = Climber.LAYER_WORLD
		look.visible = false
		h["back_at"] = pk.clock + 0.3
		var crunches: int = pk.things.crunches
		var came := false
		var drift := 0.0
		for i in int(2.0 * Engine.physics_ticks_per_second):
			await pticks(pk, 1)
			came = came or sb.collision_layer != 0
			drift = maxf(drift, pk.local_of(Climber.pos2(c.bodies["chest"])).distance_to(at))
		var clean: bool = c.knockout_left <= 0.0 and pk.things.crunches == crunches
		c.release_all()
		for l in c.limbs:
			l.regrip = 99.0
		var p := c.pose()
		for k in range(0, p.size(), 3):
			p[k] -= 5.0
		c.apply_pose(p)
		var took := -1.0
		for i in int(1.0 * Engine.physics_ticks_per_second):
			await pticks(pk, 1)
			if sb.collision_layer != 0:
				took = float(i) / Engine.physics_ticks_per_second
				break
		t("peak rules: a hold doesn't come back inside a climber (note 299): %s" % str(case[0]), not came and clean and drift < 0.3,
			"came back %s, the climber moved %.2f m, knocked out %s" % [came, drift, not clean])
		t("peak rules: ...and is back once they have gone: %s" % str(case[0]), took >= 0.0, "after %.2f s" % took)
		pk.things.holds.erase(h)
		sb.queue_free()
		for b in bars:
			b.queue_free()
		c.remove()
		if other != null:
			other.remove()
		await psec(pk, 0.3)


## ---- note 300: the forge's flap (a6's flap67) never swings past shut, closes its last 15 degrees slowly, and crunches nobody:
## a hand, a foot, then a body lying on the sill as it closes.
func _rules_flap(pk: Peak) -> void:
	if not pk.things.movers.has("flap67"):
		t("peak rules: the flap (note 300)", false, "no mover flap67")
		return
	var hz := Engine.physics_ticks_per_second
	var m: Dictionary = pk.things.movers["flap67"]
	var mo: Dictionary = m.mo
	var gu: Dictionary = mo.gust
	var loop := float(gu.on) + float(gu.off)
	var way := signf(float(mo.open))
	var lo := INF  # the plate's lowest point under its pin
	for sh in (m.def as Dictionary).shapes:
		for q in sh.pts:
			lo = minf(lo, float(q[1]))
	var sill: Vector2 = (m.home as Vector2) + Vector2(0.0, lo)
	# a whole turn of its clock with nobody there
	var c := _peak_climber(pk, sill.x + 2.5, sill.y - 6.0)
	_free(c)
	m.active = true
	var past := 0.0
	var top := 0.0
	var slow_from := -1.0
	var slow_s := -1.0  # (the last whole closing seen: the two turns may end with it open again, by where its clock began)
	var closing := false
	for i in int(loop * 2.0 * hz):
		await pticks(pk, 1)
		var a := rad_to_deg(float(m.angle)) * way
		past = minf(past, a)
		top = maxf(top, a)
		var cyc := fposmod(pk.clock + float(gu.get("phase", 0.0)), loop)
		if a > 15.0:
			slow_from = pk.clock
			closing = true
		elif a < 1.0 and closing and cyc > float(gu.on):
			slow_s = pk.clock - slow_from
			closing = false
	t("peak rules: the flap opens, and never swings past shut (note 300)", past >= -0.01 and top > 60.0, "from %.2f to %.1f degrees open" % [past, top])
	t("peak rules: ...and its last 15 degrees of closing are slow", slow_s >= 0.4 and slow_s < float(gu.off) - float(gu.get("warn", 0.8)), "%.2f s" % slow_s)
	c.remove()
	for case: String in ["a hand", "a foot", "a lying body"]:
		c = _peak_climber(pk, sill.x + 2.5, sill.y + 0.5)
		_free(c)
		# the gust is just over and the flap stands open: whoever is on the sill is in its way
		pk.clock += fposmod(float(gu.on) - 0.02 - fposmod(pk.clock + float(gu.get("phase", 0.0)), loop), loop)
		m.angle = deg_to_rad(float(mo.open))
		var p := c.pose()
		var by := sill + Vector2(0.0, 0.25)
		if case == "a lying body":
			var mid := pk.local_of(c.centre_of_mass())
			for k in range(0, p.size(), 3):
				var q := (pk.local_of(Vector2(p[k], p[k + 1])) - mid).rotated(PI / 2.0) + by + Vector2(0.0, 0.2)
				var w := pk.world_of(q)
				p[k] = w.x
				p[k + 1] = w.y
				p[k + 2] += PI / 2.0
			c.apply_pose(p)
		else:
			_put_hand(c, 0 if case == "a hand" else 2, pk.world_of(by))
		var before: int = pk.things.crunches
		var held := int(m.get("yields", 0))
		var shut := -1.0
		var gap := 0.0
		for i in int((float(gu.off) - float(gu.get("warn", 0.8)) - 0.1) * hz):
			await pticks(pk, 1)
			gap = maxf(gap, c.worst_joint_gap())
			past = minf(past, rad_to_deg(float(m.angle)) * way)
			if shut < 0.0 and absf(rad_to_deg(float(m.angle))) < 1.0:
				shut = float(i) / hz
		held = int(m.get("yields", 0)) - held
		t("peak rules: the flap closing on %s on the sill crunches nobody (note 300)" % case,
			pk.things.crunches == before and past >= -0.01 and finite_body(c) and (shut >= 0.0 or held > 0),
			"crunches %d (%s), shut after %.2f s, held for them %d ticks, joints opened %.2f m, knocked out %s" % [pk.things.crunches - before, pk.things.last_crunch, shut, held, gap, c.knockout_left > 0.0])
		c.remove()
		await psec(pk, 0.3)


## ---- note 302: every streamer pole on the mountain flies one flag, the moving one.
func _rules_flags(pk: Peak) -> void:
	var poles := 0
	for a: Dictionary in pk.areas:
		for d in a.get("decos", []):
			if PeakZones.STREAMER_POLES.has(str(d.model)):
				poles += 1
	var frozen := 0
	for n in pk.find_children("*", "Node3D", true, false):
		if PeakZones.STREAMER_POLES.has(str(n.get_meta("deco", ""))):
			var own := n.find_child("streamer", true, false) as Node3D
			frozen += 1 if own != null and own.visible else 0
	var was_on: Dictionary = pk._area_active.duplicate()
	var clock := pk.clock
	for id in pk._area_active:
		pk._area_active[id] = true
	var lo: Array = []
	var hi: Array = []
	for i in 60:
		pk.clock += 0.1
		pk.zones._frame_streamers()
		for k in pk.zones.streamers.size():
			var tip: Vector3 = (pk.zones.streamers[k].pieces as Array)[-1].position
			if i == 0:
				lo.append(tip)
				hi.append(tip)
			lo[k] = (lo[k] as Vector3).min(tip)
			hi[k] = (hi[k] as Vector3).max(tip)
	var least := INF
	for k in lo.size():
		least = minf(least, (lo[k] as Vector3).distance_to(hi[k]))
	pk.clock = clock
	for id in was_on:
		pk._area_active[id] = was_on[id]
	t("peak rules: every streamer pole flies one flag and it moves (note 302)", poles > 0 and pk.zones.streamers.size() == poles and frozen == 0 and least > 0.05,
		"%d poles, %d flags, %d frozen ones still drawn, the stillest tip moves %.2f m in 6 s" % [poles, pk.zones.streamers.size(), frozen, least])


## ---- 12-16: a line of pennants streams downwind in the world, whatever way its cord slopes or is flipped, and hangs
## straight down in none (made of plain parts here, so it doesn't wait on the model).
func _rules_pennants(pk: Peak) -> void:
	var z := {"type": "wind", "rect": [-1.0, -1.0, 1.0, 1.0], "accel": [3.0, 0.0], "look": "flags"}
	var out: Array = []
	for case in [[0.0, 1.0, 3.0], [-12.0, 1.0, 3.0], [-12.0, -1.0, 3.0], [8.0, 1.0, -3.0], [-12.0, 1.0, 0.0]]:
		var n := Node3D.new()
		n.rotation.z = deg_to_rad(float(case[0]))
		n.scale = Vector3(float(case[1]), 1.0, 1.0)
		var flag := Node3D.new()
		flag.name = "pennant_1"
		n.add_child(flag)
		pk.add_child(n)
		z.accel = [case[2], 0.0]
		var how := {"how": "wind", "mode": "pennants", "amp": 35.0}
		if absf(float(case[2])) > 0.0:
			how["_w"] = z
		else:
			how["_w"] = {}
		for key in ["_a", "_v"]:
			how[key] = 0.0
		how["_sx"] = n.scale.x
		how["_p0"] = n.position
		var player = pk.player
		pk.player = null
		var sum := Vector2.ZERO
		for i in 40:
			pk.clock += 0.05
			pk.things._frame_wind(n, [n, how, n.position, n.rotation.z, 1.0], how, 0.05)
			var tail := n.basis * (flag.basis * Vector3(0, -1, 0))
			sum += Vector2(tail.x, tail.y) / 40.0
		pk.player = player
		pk.clock -= 2.0
		var want := 35.0 * signf(float(case[2]))
		var got := rad_to_deg(atan2(sum.x, -sum.y))
		out.append([case, snappedf(got, 0.1), absf(got - want) < 3.0])
		n.queue_free()
	t("peak rules: a pennant line's tails stream downwind, and hang down in no wind", out.all(func(r): return r[2]), str(out))


## ---- 12-16 (note 288's art): a "trophy" fall is a rock in all but its look: the same ball, weight and fall; cup, medal and
## belt in turn over every source; drawn as wide as its ball (or as a rock until its model lands); it breaks up at its end.
func _rules_trophies(pk: Peak) -> void:
	var at := Vector2(-5.0, 9.0)
	var def := {"kind": "rock", "at": [at.x, at.y], "period": 99.0, "vel": [0.0, 0.0], "r": 0.3, "life": 7.0, "warn": 1.2, "mass": 3.0}
	var tdef := def.duplicate()
	tdef["kind"] = "trophy"
	var rock := {"def": def, "area": str(pk.areas[0].id), "root": pk, "n": -1, "live": [], "warned": -1}
	var two := [{"def": tdef, "area": str(pk.areas[0].id), "root": pk, "n": -1, "live": [], "warned": -1},
		{"def": tdef, "area": str(pk.areas[0].id), "root": pk, "n": -1, "live": [], "warned": -1}]
	pk.things._spawn_faller(rock, def, at)
	var a: RigidBody3D = rock.live[0][0]
	var order: Array = []
	var same := true
	var wide: Array = []
	var landed := 0
	for i in 7:
		var sp: Dictionary = two[i % 2]
		pk.things._spawn_faller(sp, tdef, at + Vector2(1.5 * (i + 1), 0.0))
		var b: RigidBody3D = sp.live[-1][0]
		order.append(str(b.get_meta("trophy", "?")))
		var sa := (a.get_child(0) as CollisionShape3D).shape as SphereShape3D
		var sb := (b.get_child(0) as CollisionShape3D).shape as SphereShape3D
		same = same and sb != null and is_equal_approx(sa.radius, sb.radius) and a.mass == b.mass and a.gravity_scale == b.gravity_scale \
			and a.collision_layer == b.collision_layer and a.collision_mask == b.collision_mask and b.angular_velocity == a.angular_velocity
		if b.has_meta("trophy_look"):
			landed += 1
			var box := Peak._model_box(b.get_meta("trophy_look"))
			wide.append(snappedf(maxf(box.size.x, box.size.y), 0.01))
	var alike := 0
	for i in range(1, order.size()):
		alike += 1 if order[i] == order[i - 1] else 0
	t("peak rules: a falling trophy is a rock in all but its look", same)
	t("peak rules: ...dealt in turn over every source, two alike never in a row", alike == 0 and not order.has("?"), str(order))
	t("peak rules: ...drawn as wide as what hits you", wide.all(func(w): return absf(w - 0.6) < 0.02), "%d of 7 wear a landed model; widths %s" % [landed, wide])
	var bits: int = pk.things._debris.size()
	pk.things._break_faller(two[0].live[0][0], 0.3)
	t("peak rules: ...and it breaks up", pk.things._debris.size() == bits + 6)
	for sp: Dictionary in [rock] + two:
		for row: Array in sp.live:
			if is_instance_valid(row[0]):
				(row[0] as Node).queue_free()
	await psec(pk, 0.2)


func _rule_box(size: Vector3, moving: bool) -> CollisionObject3D:
	var b: CollisionObject3D = AnimatableBody3D.new() if moving else StaticBody3D.new()
	if moving:
		(b as AnimatableBody3D).sync_to_physics = false
	b.collision_layer = Climber.LAYER_WORLD
	b.collision_mask = 0
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = size
	cs.shape = bx
	b.add_child(cs)
	world.add_child(b)
	b.global_position = Vector3(0, -500, 0)
	return b


func _run_peak() -> void:
	var pk := _peak("res://tests/peak_lab/")
	var hz := Engine.physics_ticks_per_second
	t("peak: the lab loads (1 area, movers, ropes, zones)", pk.areas.size() == 1 and pk.things.movers.size() == 5 and pk.things.ropes.size() == 2 and pk.zones.waters.size() == 2)
	# ---- a rock source on a written rhythm (the cave-in's, 11-12): drops on its list, round its loop
	var beat := {"times": [0.0, 5.0, 10.5], "loop": 12.0}
	var d0: Array = PeakThings._drops(beat, 4.9)
	var d1: Array = PeakThings._drops(beat, 5.0)
	var d2: Array = PeakThings._drops(beat, 11.0)
	var d3: Array = PeakThings._drops(beat, 12.0)
	t("peak spawner: a written rhythm drops on its list and loops", d0[0] == 1 and is_equal_approx(d0[1], 0.1) and d1[0] == 2 and d2[0] == 3 and is_equal_approx(d2[1], 1.0) and d3[0] == 4, [d0, d1, d2, d3])
	var steady: Array = PeakThings._drops({"period": 4.0}, 9.0)
	t("peak spawner: a steady period still counts as it did", steady[0] == 2 and is_equal_approx(steady[1], 3.0), steady)
	# ---- the rope holds a hanging climber
	var rope: Dictionary = pk.things.ropes[0]
	var seg: RigidBody3D = rope.segs[rope.segs.size() - 2]
	var c := _peak_climber(pk, -70, 6)
	_free(c)
	# (Ropes are taken by touch and kept with no button held, like the walls: playtest three, note 165.)
	_put_hand(c, 0, Vector2(seg.global_position.x, seg.global_position.y))
	c.attach(0, seg)
	await psec(pk, 4.0)
	var top := pk.world_of(Vector2(-70, 12))
	var stretch := Vector2(seg.global_position.x, seg.global_position.y).distance_to(top)
	t("peak rope: it holds a hanging climber for 4 s and doesn't stretch", c.limbs[0].grab_other == seg and stretch < 8.0 and finite_body(c), "hand %.2f m under the top (rope 8 m), joints %.3f" % [stretch, c.worst_joint_gap()])
	t("peak rope: hanging on a rope counts as holding on (limbs work)", c.is_attached())
	# ---- and swings when pumped
	var d: Drivers.ScriptDriver = c.driver
	var x0 := c.centre_of_mass().x
	var swing := 0.0
	for i in int(5.0 * hz):
		# (The whole body's speed, as the rope bench times its pushes: a thrown leg jerks the chest about, and
		# timed by the chest the pushes went back and forth with it. Since playtest three's notes 149 and 165
		# a moving limb's sideways pull is no longer handed to the grip on the rope, which had hidden that.)
		var v := c.velocity()
		d.set_limb(3, true, Vector2(1 if v.x >= 0.0 else -1, 0))
		pk.tick(1.0 / hz)
		await get_tree().physics_frame
		swing = maxf(swing, absf(c.centre_of_mass().x - x0))
	t("peak rope: pumping swings it", swing > 0.8, "%.2f m" % swing)
	d.clear()
	# ---- one limb on a rope at a time (playtest note 236, Parker 12-05)
	await psec(pk, 0.5)
	var seg2: RigidBody3D = rope.segs[rope.segs.size() - 4]
	_put_hand(c, 1, Vector2(seg2.global_position.x, seg2.global_position.y))
	c.limbs[1].regrip = 0.0
	await pticks(pk, 4)
	t("peak rope: with one hand on a rope, a second hand touching it does not take it", c.limbs[0].grab_other == seg and not pk.things._is_rope_piece(c.limbs[1].grab_other), [c.limbs[0].grab_other, c.limbs[1].grab_other])
	c.release(0)
	c.limbs[0].regrip = 2.0  # (let go for good: its button pressed)
	_put_hand(c, 1, Vector2(seg2.global_position.x, seg2.global_position.y))
	c.limbs[1].regrip = 0.0
	await pticks(pk, 4)
	var on_rope := 0
	for rl: Dictionary in c.limbs:
		if pk.things._is_rope_piece(rl.grab_other):
			on_rope += 1
	t("peak rope: once it lets go, the other hand takes the rope, and only one limb is on it", pk.things._is_rope_piece(c.limbs[1].grab_other) and on_rope == 1, on_rope)
	c.remove()
	await pticks(pk, 2)
	# ---- water: float, drift, swim
	c = _peak_climber(pk, -42, 5.2)
	_free(c)
	await psec(pk, 5.0)
	var fy := pk.local_of(c.centre_of_mass()).y
	t("peak water: a body floats at the surface", c.float_mode and fy > 4.2 and fy < 5.3, "centre at %.2f (surface 5.0)" % fy)
	c.remove()
	await pticks(pk, 2)
	var drift := []
	for mode in [0, 1, -1]:
		c = _peak_climber(pk, -30, 5.0)
		_free(c)
		await psec(pk, 1.5)
		d = c.driver
		var xs := pk.local_of(c.centre_of_mass()).x
		for i in int(5.0 * hz):
			if mode != 0:
				d.set_limb(1, true, Vector2.from_angle(-mode * TAU * 1.3 * float(i) / hz))
			pk.tick(1.0 / hz)
			await get_tree().physics_frame
		drift.append(pk.local_of(c.centre_of_mass()).x - xs)
		d.clear()
		c.remove()
		await pticks(pk, 2)
	t("peak water: the current carries a still body (1.5 m/s for 5 s)", drift[0] > 4.0, "%.1f m" % drift[0])
	t("peak water: THE SWIM: circling an arm one way goes with the current, the other way fights it", absf(drift[1] - drift[2]) > 1.5, "still %.1f m, clockwise %.1f m, counter %.1f m" % drift)
	# ---- a platform carries a standing climber
	c = _peak_climber(pk, 0, 5)
	var plat: Dictionary = pk.things.movers["plat"]
	var pn: Node3D = plat.nodes[0]
	var feet := Vector2(pn.global_position.x, pn.global_position.y + 0.22)
	var low := INF
	for b: RigidBody3D in c.bodies.values():
		low = minf(low, b.global_position.y)
	var p := c.pose()
	for k in range(0, p.size(), 3):
		p[k] += feet.x - c.centre_of_mass().x
		p[k + 1] += feet.y - low + 0.08
	c.apply_pose(p)
	await psec(pk, 7.0)
	var off := absf(c.centre_of_mass().x - pn.global_position.x)
	t("peak mover: a platform carries the climber standing on it", off < 1.2 and c.touches_solid(), "%.2f m from its middle after 7 s" % off)
	c.remove()
	await pticks(pk, 2)
	# ---- a grip breaks before the body does, and the moving thing wins
	c = _peak_climber(pk, 0, 6)
	_free(c)
	_put_hand(c, 0, Vector2(pn.global_position.x, pn.global_position.y - 0.25))
	c.attach(0, pn)
	var foot_bar := bar_at(c.limb_end(2))
	c.attach(2, foot_bar)
	var worst_gap := 0.0
	for i in int(5.0 * hz):
		pk.tick(1.0 / hz)
		await get_tree().physics_frame
		worst_gap = maxf(worst_gap, c.worst_joint_gap())
	t("peak strain: a hand on a moving platform and a foot on a fixed bar: the foot's grip breaks, the hand rides on", c.limbs[0].grab_other == pn and c.limbs[2].grab_other == null and worst_gap < 0.35, "joints opened %.2f m at most" % worst_gap)
	c.remove()
	foot_bar.queue_free()
	await pticks(pk, 2)
	# ---- crumble and timed holds
	var rotten: Dictionary = {}
	var ice: Dictionary = {}
	var burro: Dictionary = {}
	for h in pk.things.holds:
		if str(h.type) == "crumble":
			rotten = h
		elif str(h.type) == "timed":
			ice = h
		elif str(h.type) == "kick":
			burro = h
	c = _peak_climber(pk, 14, 6)
	_free(c)
	_put_hand(c, 0, pk.world_of(Vector2(14, 3.95)))
	c.attach(0, rotten.body)
	await psec(pk, 0.6)
	var held: bool = c.limbs[0].grab_other == rotten.body
	await psec(pk, 1.0)
	t("peak hold: a rotten ledge holds, then breaks under the hand (1.2 s)", held and c.limbs[0].grab_other == null and (rotten.body as CollisionObject3D).collision_layer == 0)
	await psec(pk, 8.5)
	t("peak hold: ...and grows back", (rotten.body as CollisionObject3D).collision_layer != 0 and (rotten.vis as Node3D).visible)
	c.remove()
	await pticks(pk, 2)
	c = _peak_climber(pk, 18, 6)
	_free(c)
	_put_hand(c, 0, pk.world_of(Vector2(18, 3.95)))
	c.attach(0, ice.body)
	await psec(pk, 1.5)
	held = c.limbs[0].grab_other == ice.body
	await psec(pk, 0.8)
	t("peak hold: ice holds for 2 s, then lets go of you", held and c.limbs[0].grab_other == null)
	c.remove()
	await pticks(pk, 2)
	# ---- the cap throws
	c = _peak_climber(pk, 24, 5)
	_free(c)
	var up := 0.0
	for i in int(4.0 * hz):
		pk.tick(1.0 / hz)
		await get_tree().physics_frame
		up = maxf(up, (c.bodies["chest"] as RigidBody3D).linear_velocity.y)
	t("peak bounce: a cap throws a falling climber up at its power (8 m/s)", up > 6.5 and up < 9.5, "%.1f m/s" % up)
	c.remove()
	await pticks(pk, 2)
	# ---- geyser and wind
	c = _peak_climber(pk, 30, 0.02)
	_free(c)
	var high := 0.0
	for i in int(6.0 * hz):
		pk.tick(1.0 / hz)
		await get_tree().physics_frame
		high = maxf(high, pk.local_of(c.centre_of_mass()).y)
	t("peak geyser: it carries a climber up its column", high > 5.0, "to %.1f m" % high)
	c.remove()
	await pticks(pk, 2)
	c = _peak_climber(pk, 35, 4)
	_free(c)
	await psec(pk, 1.2)
	var wx := pk.local_of(c.centre_of_mass()).x
	t("peak wind: it pushes a falling climber (4 m/s2)", wx > 36.5, "%.1f m in 1.2 s" % (wx - 35.0))
	c.remove()
	await pticks(pk, 2)
	# ---- slick: nothing sticks, a slope pours you off; the softlock net
	c = _peak_climber(pk, 49.5, 5.2)
	await psec(pk, 5.0)
	var sx := pk.local_of(c.centre_of_mass())
	t("peak slick: a wet slope can't be held: the climber slides off it", sx.y < 2.6 and sx.x < 49.0, "now at %s" % sx)
	c.remove()
	await pticks(pk, 2)
	c = _peak_climber(pk, 59, 0.45)
	await psec(pk, 6.0)
	t("peak softlock: lying on flat slick, the scramble wakes (or a hand found grip)", c.scramble or c.touches_solid(), "scramble %s, holding %s" % [c.scramble, c.touches_solid()])
	c.remove()
	await pticks(pk, 2)
	# ---- the burro kicks
	c = _peak_climber(pk, -76, 4)
	_free(c)
	_put_hand(c, 1, pk.world_of(Vector2(-76.86, 1.2)))
	c.attach(1, burro.body)
	await pticks(pk, 3)
	var kv: Vector3 = (c.bodies["chest"] as RigidBody3D).linear_velocity
	t("peak kick: grabbing the burro throws you", kv.y > 5.0 and c.limbs[1].grab_other == null, "%s" % kv)
	c.remove()
	await pticks(pk, 2)
	# ---- the ones who tried: frozen and solid
	var st: Climber = pk.things.statues[0]
	t("peak statue: one of the ones who tried hangs frozen", st.state == Climber.State.FROZEN)
	c = _peak_climber(pk, -20, 3)
	_free(c)
	var foot: RigidBody3D = st.bodies["foot_l"]
	_put_hand(c, 0, Vector2(foot.global_position.x, foot.global_position.y - 0.1))
	c.attach(0, foot)
	await psec(pk, 2.0)
	t("peak statue: you can hang off him", c.limbs[0].grab_other == foot and c.is_attached())
	c.remove()
	pk.leave()
	await pticks(pk, 2)


## The first ride: in the cart at the trailhead, into the mountain, out at the buffer.
func _run_peakride() -> void:
	var pk := _peak()
	t("peak course: the mountain loads", pk.areas.size() >= 2 and pk.challenges.size() >= 3, "%d areas, %d challenges" % [pk.areas.size(), pk.challenges.size()])
	var cart: Dictionary = pk.things.movers.get("cart0", {})
	if cart.is_empty():
		t("peak ride: the cart exists", false)
		return
	var c := _peak_climber(pk, -8.5, 2.8)  # (in the cart's east end: since note 177 the hand must really reach the lever's grip all the way over)
	await psec(pk, 2.5)
	t("peak ride: standing in the cart does not start it (Parker 11-13: only the lever does)", not bool(cart.run) and float(cart.dist) == 0.0)
	# THE LEVER (note 72): the right hand, its button held, is put on the handle and takes
	# it; drawn half way and let go, it springs back and nothing moves; drawn all the way,
	# it drops into its second notch and the cart goes.
	var lv: Dictionary = pk.things.levers[0] if pk.things.levers.size() > 0 else {}
	if lv.is_empty():
		t("peak ride: the station has its lever", false)
		return
	var d: Drivers.ScriptDriver = c.driver
	var rest_handle: Vector2 = pk.things.lever_handle(lv)
	var took := false
	for i in int(2.0 * Engine.physics_ticks_per_second):
		d.point_limb(1, true, pk.world_of(rest_handle))
		await pticks(pk, 1)
		if int(lv.limb) == 1:
			took = true
			break
	t("peak ride: a held hand at the lever's grip takes it", took, "handle at %s, the hand at %s" % [rest_handle, pk.local_of(c.limb_end(1))])
	for i in int(0.6 * Engine.physics_ticks_per_second):
		d.point_limb(1, true, pk.world_of(rest_handle + Vector2(0.3, 0.0)))
		await pticks(pk, 1)
	var half: float = pk.things.lever_handle(lv).x - rest_handle.x
	d.set_limb(1, false)
	await psec(pk, 0.6)
	t("peak ride: drawn half way and let go, it springs back and the cart stays", half > 0.12 and absf(pk.things.lever_handle(lv).x - rest_handle.x) < 0.03 and not bool(cart.run) and not bool(lv.thrown),
		"drawn %.2f m, back to %.2f m off" % [half, pk.things.lever_handle(lv).x - rest_handle.x])
	var pulled_at := -1.0
	for i in int(3.0 * Engine.physics_ticks_per_second):
		var aim: Vector2 = rest_handle if int(lv.limb) != 1 and not bool(lv.thrown) else rest_handle + Vector2(1.0, 0.0)
		d.point_limb(1, true, pk.world_of(aim))
		await pticks(pk, 1)
		if bool(lv.thrown):
			pulled_at = float(i) / Engine.physics_ticks_per_second
			break
	d.set_limb(1, false)
	await pticks(pk, 3)
	t("peak ride: drawn all the way it drops into its second notch and the cart rolls", pulled_at >= 0.0 and bool(cart.run),
		"in %.2f s; the handle went %.2f m east" % [pulled_at, pk.things.lever_handle(lv).x - rest_handle.x])
	var worst := 0.0
	for i in int(32.0 * Engine.physics_ticks_per_second):  # (the longer ride, note 146: 203 m of road, about 25 s)
		pk.tick(1.0 / Engine.physics_ticks_per_second)
		await get_tree().physics_frame
		if bool(cart.run):
			worst = maxf(worst, pk.local_of(c.centre_of_mass()).distance_to((cart.home as Vector2) + (cart.offset as Vector2)))
		elif float(cart.arrived) >= 0.0:
			break
	var at := pk.local_of(c.centre_of_mass())
	t("peak ride: the cart reaches the buffer in the mine", float(cart.arrived) >= 0.0 and ((cart.home as Vector2) + (cart.offset as Vector2)).x < -147.0)
	t("peak ride: the climber rode it all the way (never more than 2.5 m from it)", worst < 2.5 and at.x < -140.0, "worst %.2f m, now at %s" % [worst, at])
	t("peak ride: the lever stays in its second notch while the cart is away", bool(lv.thrown))
	# THE SLAM (Parker 11-19): against the buffer the cart stops dead and throws the rider on,
	# out over the buffer (its west face at x -209.6) toward the mine's door.
	var thrown_v := Vector2(c.bodies["chest"].linear_velocity.x, c.bodies["chest"].linear_velocity.y)
	var past := INF
	for i in int(1.5 * Engine.physics_ticks_per_second):
		pk.tick(1.0 / Engine.physics_ticks_per_second)
		await get_tree().physics_frame
		past = minf(past, pk.local_of(c.centre_of_mass()).x)
	t("peak ride: at the buffer the cart slams and throws the rider out over it, west and up (Parker 11-19)",
		thrown_v.x < -3.0 and thrown_v.y > 1.0 and past < -209.6,
		"thrown at (%.1f, %.1f) m/s, got to x %.1f" % [thrown_v.x, thrown_v.y, past])
	# the cart home again (its own rule: 25 s after it stops, once the climber is 22 m from it)
	c.remove()
	await psec(pk, 26.5)
	t("peak ride: the cart comes home and the lever goes back to its first notch", float(cart.dist) == 0.0 and not bool(lv.thrown) and absf(pk.things.lever_handle(lv).x - rest_handle.x) < 0.05,
		"cart at %.1f m along, lever thrown %s" % [float(cart.dist), lv.thrown])
	pk.leave()
	await pticks(pk, 2)


func _run_peakdetails() -> void:
	var pk := _peak()
	var things := pk.things
	var wheel: Dictionary = things.movers.rueda
	t("peak custom: positive wheel spin and paddle immersion", wheel.mo.rpm > 0 and wheel.home.y - 2.085 < 98.2)
	var base: Transform3D = wheel.mount.global_transform
	var dripping := false
	var previous: float = pk.clock
	for i in 40:
		pk.clock = float(i) / 32.0
		things._tick_mover(wheel, 0.03125)
		for bead: MeshInstance3D in wheel.beads:
			if bead.visible and bead.position.x > wheel.home.x and bead.position.y > 98.2:
				dripping = true
	t("peak custom: stationary wheel support and rising pegs drip", dripping and wheel.mount.global_transform == base and wheel.angle > 0.0)
	pk.clock = previous
	var bird: Dictionary = things.movers.vulture1
	var wing: Node3D = bird.wings[0]
	var start := wing.basis.x.y
	pk.clock = 0.25
	things._tick_mover(bird, 0.01)
	t("peak custom: condor flaps", not is_equal_approx(start, wing.basis.x.y) and is_equal_approx(wing.basis.x.y, bird.wings[1].basis.x.y))
	var inward := 0
	for rope in things.ropes:
		if rope.id in ["bridge_w", "bridge_e"]:
			var expected := 1.0 if rope.id == "bridge_w" else -1.0
			var correct := true
			for piece in rope.segs:
				if piece.get_child(0).basis.z.x * expected < 0.95:
					correct = false
			if correct and rope.bob == null and not rope.planks:
				inward += 1
	t("peak custom: both broken decks face the gap without end panels", inward == 2, inward)
	var falls := 0
	var chute_water := 0
	var joined_count := 0
	var wall_flows := 0
	for stream in pk.zones.fall_sheets:
		# (the chutes' own water, 12-16, is not one of these: the frogs' slide runs down its line, and the well has three thin falls)
		if stream.area == "st" and absf(stream.x + 300.0) > 0.5:
			chute_water += 1
			continue
		if stream.mat.get_shader_parameter("joined") == true:
			joined_count += 1
		if stream.mat.get_shader_parameter("flush_lip") == true:
			wall_flows += 1
		t("peak: no geode or chimney trickle", stream.area not in ["a3", "a7"])
		if stream.area == "st":
			t("great falls: visible even when the source area sleeps", stream.node.get_parent() == pk._roots.st and stream.mat.get_shader_parameter("joined") == true)
		if stream.area == "a2" and (is_equal_approx(stream.foot, 115.0) or is_equal_approx(stream.foot, 91.0)):
			var wall := -320.5 if stream.foot > 100.0 else -288.0
			var width := float(stream.mat.get_shader_parameter("width_m"))
			t("peak: spill stays against the channel at " + str(wall), absf(stream.x - width * 0.5 - wall) < 0.001)
		if stream.area == "a2" and is_equal_approx(stream.foot, 136.0):
			var original := maxf(0.13, 1.5 * 1.2 / sqrt(1.2 * 1.2 + 2.0 * 7.0 * 15.0))
			t("peak: Chica is 50 percent wider", is_equal_approx(float(stream.mat.get_shader_parameter("width_m")), original * 1.5))
		if stream.area == "a2" and is_equal_approx(stream.foot, 98.2):
			var shared := false
			for body in pk.zones.water_bodies:
				if body.face == stream.node and body.mat == stream.mat:
					shared = true
			t("peak custom: mill channel and spill share one surface", shared and stream.node.mesh.get_surface_count() == 1 and stream.mat.get_shader_parameter("joined"))
			t("peak custom: mill spill blends at pool level and mists", is_equal_approx(stream.mat.get_shader_parameter("landing_y"), 98.2 + Peak.ORIGIN.y) and stream.has("steam") and stream.steam.emitting)
		if stream.node.mesh.get_aabb().size.z > 0.1:
			falls += 1
	t("peak custom: every rendered fall has depth", falls == pk.zones.fall_sheets.size() - chute_water and falls == 14, falls)  # (Dan's eleven and the storm's three runs of water, 10.9)
	t("peak custom: the chutes' water: five runs down the slide, three falls in the well", chute_water == 8, chute_water)
	t("peak custom: seven flowing channels and two flush spills", joined_count == 7 and wall_flows == 2, [joined_count, wall_flows])
	for h in things.holds:
		if h.area != "a1" or h.type != "wet":
			continue
		for sample in [[0.1, 0.5], [0.2, 1.0], [1.7, 1.0], [1.85, 0.5], [2.0, 0.0]]:
			pk.clock = 7.0 + float(sample[0]) - float(h.def.phase)
			things._tick_holds(0.01)
			t("peak custom: staple at " + str(sample[0]), absf(float(h.amount) - float(sample[1])) < 0.001 and h.body.has_meta("no_weld") == (sample[0] < 2.0))
		break
	# Catch the unweighted end with a moving climber on each side.
	var climber := _peak_climber(pk, -215.0, 618.0)
	for rope in things.ropes:
		if rope.id not in ["bridge_w", "bridge_e"]:
			continue
		var tip: RigidBody3D = rope.segs.back()
		var origin := Climber.pos2(tip)
		var c := climber
		_free(c)
		c.limbs[1].regrip = 0.0
		_put_hand(c, 1, Climber.pos2(tip))
		await pticks(pk, 3)
		var direction := 1.0 if rope.id == "bridge_w" else -1.0
		for body: RigidBody3D in c.bodies.values():
			body.linear_velocity = Vector3(direction * 4.0, 0, 0)
		await psec(pk, 0.4)
		var travel := (Climber.pos2(tip).x - origin.x) * direction
		t("peak: held rope swings inward " + rope.id, rope.segs.has(c.limbs[1].grab_other) and travel > 0.1, travel)
	climber.remove()
	pk.player = null
	await frames(1)
	for id in ["burro_town", "burro1", "burro2", "burro3"]:
		var m: Dictionary = things.movers[id]
		var rear := signf(float(m.def.hold.v[0]))
		var c := _peak_climber(pk, m.home.x, m.home.y)
		_free(c)
		_put_hand(c, 1, pk.world_of(m.home + Vector2(-rear * 0.5, 0.9)))
		c.attach(1, m.nodes[0])
		things._tick_holds(0.01)
		t("peak custom: front stays safe " + id, c.limbs[1].grab_other == m.nodes[0])
		_free(c)
		things._tick_holds(0.01)
		_put_hand(c, 1, pk.world_of(m.home + Vector2(rear * 0.5, 0.9)))
		c.attach(1, m.nodes[0])
		c.attach(2, m.nodes[0])
		things._tick_holds(0.01)
		var v: Vector3 = c.bodies.chest.linear_velocity
		t("peak custom: all grips released at 45 degrees " + id, c.stuck_count() == 0 and v.y > 0 and is_equal_approx(v.x * rear, v.y), v)
		c.remove()
		pk.player = null
		await frames(1)



## THE TOWN'S DONKEY AND THE TOWN'S EDGE (Parker 11-20): the burro in front of the yellow house kicks a climber
## who touches it back west toward the station, and the world's east edge stands out past the house (x 19.5).
func _run_peakdonkey() -> void:
	var pk := _peak()
	var m: Dictionary = pk.things.movers.get("burro_town", {})
	if m.is_empty():
		t("peak donkey: the town's burro exists", false)
		return
	var c := _peak_climber(pk, 15.8, 1.2)
	await psec(pk, 0.5)
	# its rump: put the right hand on it (button up, so it sticks as a hand does)
	var rump: Vector2 = pk.world_of(Vector2(17.4 - 0.6, 0.9))
	_free(c)
	for l in c.limbs:
		l.regrip = 0.0
	var kicked := false
	var v := Vector2.ZERO
	for i in int(1.5 * Engine.physics_ticks_per_second):
		_put_hand(c, 1, rump)
		await pticks(pk, 1)
		var chest: RigidBody3D = c.bodies["chest"]
		v = Vector2(chest.linear_velocity.x, chest.linear_velocity.y)
		if v.x < -3.0 and v.y > 2.0:
			kicked = true
			break
	t("peak donkey: touch the burro and it kicks you west and up, toward the station", kicked, "the chest at (%.1f, %.1f) m/s" % [v.x, v.y])
	await psec(pk, 3.0)
	var landed := pk.local_of(c.centre_of_mass())
	t("peak donkey: the kick lands you back toward the station (west of x 10)", landed.x < 10.0, "at %s" % landed)
	c.remove()
	await pticks(pk, 2)
	# the edge: a climber walked east is stopped short of x 19.5
	var c2 := _peak_climber(pk, 19.0, 1.2)
	for b: RigidBody3D in c2.bodies.values():
		b.linear_velocity = Vector3(4.0, 0.0, 0.0)
	await psec(pk, 1.5)
	var east := -INF
	for b: RigidBody3D in c2.bodies.values():
		east = maxf(east, pk.local_of(Vector2(b.global_position.x, b.global_position.y)).x)
	t("peak donkey: the town's east edge holds at x 19.5", east < 19.6, "the climber's east-most piece at x %.2f" % east)
	c2.remove()
	pk.leave()
	await pticks(pk, 2)


## ROPES ARE HELD LIKE LEVERS (Parker 11-19): a hand takes a rope only while its button is held,
## and lets go when the button comes up; a free hand (button up) at a rope does not take it.
func _run_peakrope() -> void:
	var pk := _peak()
	var r: Dictionary = {}
	for rr in pk.things.ropes:
		if not bool(rr.planks) and str(rr.area) == "a1":
			r = rr
			break
	if r.is_empty():
		t("peak rope: the mine has a rope", false)
		return
	var segs: Array = r.segs
	var seg: RigidBody3D = segs[segs.size() / 2]
	var spot := pk.local_of(Climber.pos2(seg))
	var c := _peak_climber(pk, spot.x + 0.6, spot.y - 0.6)
	var d: Drivers.ScriptDriver = c.driver
	var tps := float(Engine.physics_ticks_per_second)
	await pticks(pk, 2)
	_free(c)
	# ROPES ARE TAKEN BY TOUCH, LIKE THE WALLS (playtest three, note 165, Parker 11-28: "They should be on the
	# auto grab thing again like the walls"). A hand being steered (its button down) sticks to nothing.
	c.limbs[1].regrip = 0.0
	var steered_took := false
	for i in int(0.4 * tps):
		d.point_limb(1, true, Climber.pos2(seg))
		_put_hand(c, 1, Climber.pos2(seg))
		await pticks(pk, 1)
		steered_took = steered_took or segs.has(c.limbs[1].grab_other)
	t("peak rope: a hand being steered (its button down) does not take the rope it touches", not steered_took)
	# The button up, on the rope: it takes it, and keeps it.
	d.set_limb(1, false)
	var free_took := false
	for i in int(0.4 * tps):
		_put_hand(c, 1, Climber.pos2(seg))
		await pticks(pk, 1)
		if segs.has(c.limbs[1].grab_other):
			free_took = true
			break
	t("peak rope: a free hand that touches the rope takes it", free_took, "the hand %.2f m from the rope" % Climber.pos2(seg).distance_to(c.limb_end(1)))
	await pticks(pk, 60)
	t("peak rope: it keeps the rope with no button held", segs.has(c.limbs[1].grab_other))
	# THE TETHER (notes 149, 165: "ropes are weirdly springy, they should not stretch and launch you"): hanging,
	# then thrown down hard, the hand is never far past the rope's own length to it, and nothing throws it back.
	var hand: RigidBody3D = c.bodies[c.limbs[1].def.end]
	var top: Vector2 = pk.things._rope_end(r, false)
	await pticks(pk, int(2.0 * tps))
	var hold: Array = pk.things._rope_hold(c.limbs[1].grab_other, hand)
	var hang_over := 0.0
	if not hold.is_empty():
		for i in int(1.0 * tps):
			await pticks(pk, 1)
			hold = pk.things._rope_hold(c.limbs[1].grab_other, hand)
			if hold.is_empty():
				break
			hang_over = maxf(hang_over, pk.things._rope_end(r, false).distance_to(Climber.pos2(hand)) - float(hold[2]))
	t("peak rope: hanging by one hand, the rope does not stretch", not hold.is_empty() and hang_over < 0.02, "%.1f cm past its length" % (hang_over * 100.0))
	for body: RigidBody3D in c.bodies.values():
		body.linear_velocity = Vector3(0.0, -4.0, 0.0)
	var jolt_over := 0.0
	var thrown := 0.0
	for i in int(2.0 * tps):
		await pticks(pk, 1)
		hold = pk.things._rope_hold(c.limbs[1].grab_other, hand)
		if hold.is_empty():
			break
		jolt_over = maxf(jolt_over, pk.things._rope_end(r, false).distance_to(Climber.pos2(hand)) - float(hold[2]))
		thrown = maxf(thrown, c.velocity().y)
	t("peak rope: thrown down on it at 4 m/s, it is caught within the rope's length and not thrown back", not hold.is_empty() and jolt_over < 0.12 and thrown < 0.8, "%.1f cm past its length, %.2f m/s back up" % [jolt_over * 100.0, thrown])
	# Press that hand's button: it lets go, as it does of rock.
	d.point_limb(1, true, Climber.pos2(hand) + Vector2(1.5, 0.0))
	await pticks(pk, 3)
	var let_go: bool = not segs.has(c.limbs[1].grab_other)
	await pticks(pk, 12)
	t("peak rope: its button pressed, it lets go (and stays off while steered)", let_go and not segs.has(c.limbs[1].grab_other))
	# STILL PASSED THROUGH AFTER (Parker 11-21: ropes "freak out like crazy and make you fly around", "I keep
	# colliding with them kinda"): on Jolt a grab's joint took away the rope's pass-through for the limb that held
	# it, and the hand let go of from inside the rope was thrown out of it. tests/peak_rope_snap_probe.tscn has the numbers.
	var passes := true
	for piece: RigidBody3D in segs:
		passes = passes and piece.get_collision_exceptions().has(hand)
	var touches := 0
	for i in 36:
		await pticks(pk, 1)
		for body: RigidBody3D in c.bodies.values():
			for o in body.get_colliding_bodies():
				if segs.has(o):
					touches += 1
	t("peak rope: let go of, the rope still passes the hand through (no contacts after)", passes and touches == 0, "every piece passes it: %s, contacts %d" % [passes, touches])
	# A ROPE BESIDE A MOVING THING WINS (note 151: "when it comes to a moving object and a rope, the rope should
	# be prioritized"): a free hand stuck to a mover lets it go for a rope it touches.
	d.clear()
	_free(c)
	var mover_body: Object = null
	for id in pk.things.movers:
		for node in pk.things.movers[id].nodes:
			if node is PhysicsBody3D and not (node as Node).has_meta("no_weld") and ((node as CollisionObject3D).collision_layer & Climber.SOLID_MASK) != 0:
				mover_body = node
				break
		if mover_body != null:
			break
	if mover_body == null:
		t("peak rope: the mountain has a mover to test the rope against", false)
	else:
		_put_hand(c, 1, Climber.pos2(seg) + Vector2(1.5, 0.0))
		c.attach(1, mover_body)
		var on_mover: bool = c.limbs[1].grab_other == mover_body
		c.limbs[1].regrip = 0.0
		var swapped := false
		for i in int(0.4 * tps):
			_put_hand(c, 1, Climber.pos2(seg))
			await pticks(pk, 1)
			if segs.has(c.limbs[1].grab_other):
				swapped = true
				break
		t("peak rope: a hand on a moving thing lets it go for a rope it touches", on_mover and swapped, "on the mover first: %s" % on_mover)
	d.clear()
	c.remove()
	pk.leave()
	await pticks(pk, 2)


func _run_push_tension() -> void:
	# The old peel mechanic is removed; keep this entry point checking its replacement.
	await _run_movingterrain()


func _run_cameratoggles() -> void:
	var g := make_game("scramble", 2, 60.0)
	await wait_phase(g, "round")
	var main = load("res://game/main.gd").new()
	main.game = g
	main.cam = Camera3D.new()
	add_child(main.cam)
	main.line_bar = MeshInstance3D.new()
	add_child(main.line_bar)
	main.screen = "hud"
	var old_slots := Players.slots.duplicate(true)
	var old_fake := Players.fake.duplicate(true)
	var old_focus := Players.focused
	Players.slots = [{"device": 42}]
	Players.fake[42] = {"buttons": {}}
	Players.focused = true
	t("camera cycle: defaults to players without loot", main._camera_shared and not main._camera_loot)
	Players.fake[42].buttons.camera_players = true
	main._tick_camera_controls()
	t("camera cycle: first LT selects personal without loot", not main._camera_shared and not main._camera_loot)
	main._tick_camera_controls()
	t("camera cycle: hold advances once", main._camera_mode==1)
	main._tick_camera(1.0)
	t("camera cycle: personal framing works locally",main._personal_camera)
	Players.fake[42].buttons.camera_loot=true
	main._tick_camera_controls()
	t("camera cycle: old right trigger action has no effect",main._camera_mode==1)
	Players.fake[42].buttons={};main._tick_camera_controls()
	Players.fake[42].buttons.camera_players=true;main._tick_camera_controls()
	t("camera cycle: second LT frames self plus pinata",not main._camera_shared and main._camera_loot)
	Players.fake[42].buttons={};main._tick_camera_controls()
	Players.fake[42].buttons.camera_players=true;main._tick_camera_controls()
	t("camera cycle: third LT returns to players",main._camera_shared and not main._camera_loot)
	main.screen="pause";Players.fake[42].buttons={};main._tick_camera_controls()
	Players.fake[42].buttons.camera_players=true;main._tick_camera_controls()
	main.screen="hud";main._tick_camera_controls()
	t("camera cycle: menu presses do not leak into match",main._camera_mode==0)
	var steam = preload("res://core/steam_input.gd").new()
	var config: String = steam._config("controller_xboxone")
	t("camera cycle: Steam maps LT without separate loot action",config.contains("left_trigger active") and config.contains("camera_players") and not config.contains("camera_loot"))
	steam.free()
	Players.slots = old_slots
	Players.fake = old_fake
	Players.focused = old_focus
	main.cam.queue_free()
	main.line_bar.queue_free()
	main.free()
	g.end_match()
	g.queue_free()
	await frames(2)


func _run_neutralgrapple() -> void:
	for held in [false, true]:
		var floor_body := static_box(Vector2(0,-0.1),Vector2(10,0.1))
		var a := spawn(Vector2(-1,0.1))
		var b := spawn(Vector2(1,0.1))
		var hand: RigidBody3D = a.bodies.hand_r
		var target: RigidBody3D = b.bodies.hand_l
		# Hand to hand at arm's length, rim to rim: nothing of one arm inside the other (arm_out).
		arm_out(a,"arm_r");arm_out(b,"arm_l")
		var shift := Vector3(-b.reach_of("hand_l",Climber.xf2(target),Vector2.LEFT)-a.reach_of("hand_r",Climber.xf2(hand),Vector2.RIGHT)-.001,target.global_position.y-hand.global_position.y,0)
		for body: RigidBody3D in a.bodies.values():
			body.global_position += shift
			Climber.sync_server(body)
		a.attach(2,floor_body)
		b.attach(2,floor_body)
		if held: b.driver.set_limb(0,true)
		a.attach(1,target)
		var peak := 0.0
		var turns := 0
		var previous := 0.0
		var push := 0.0
		var tail_peak := 0.0
		var relative_peak := 0.0
		var worst_contact: Array=[]
		for tick in 480:
			await frames(1)
			if tick > 180:
				peak = maxf(peak,absf(target.angular_velocity.z))
				relative_peak = maxf(relative_peak,absf(target.angular_velocity.z-b.bodies.arm_l_lo.angular_velocity.z))
				if previous * target.angular_velocity.z < 0 and absf(target.angular_velocity.z)>2: turns+=1
				previous = target.angular_velocity.z
			if tick > 360:
				if absf(target.angular_velocity.z)>tail_peak:
					worst_contact=[]
					for name in ["hand_l","arm_l_lo","arm_l_up"]:
						var rb: RigidBody3D=b.bodies[name]
						var contacts: Array=[]
						for other in rb.get_colliding_bodies():contacts.append(str(other.get_meta("piece","world")))
						worst_contact.append([name,rb.angular_velocity.z,contacts])
				tail_peak = maxf(tail_peak,absf(target.angular_velocity.z))
			push = maxf(push,a.limbs[1].push_load)
		print("NEUTRAL held=",held," peak_spin=",peak," reversals=",turns," push=",push," attached=",a.limbs[1].grab_climber==b," tail=",tail_peak," relative_peak=",relative_peak," contacts=",worst_contact)
		t("neutral grapple has no deliberate push load",push == 0)
		t("neutral grapple settles without runaway wrist spin", relative_peak < 5.0 and tail_peak < 5.0 and a.limbs[1].grab_climber == b)
		if held:
			var at := b.limb_end(0)
			b.driver.point_limb(0,true,at + Vector2(0.04,0.02))
			var kept := true
			for tick in 24:
				await frames(1)
				kept = kept and a.limbs[1].grab_climber == b
			t("neutral grapple: small steering input does not instantly shed holder",kept)
		a.set_physics_process(false)
		b.set_physics_process(false)
		# Reciprocal hand grips share collision suppression until the final release.
		b.driver.clear()
		b.attach(0,hand)
		a.attach(1,target)
		b.release(0)
		t("neutral grapple: releasing reciprocal grip preserves collision suppression", target in hand.get_collision_exceptions() or hand in target.get_collision_exceptions())
		a.release(1)
		await frames(2)
		t("neutral grapple: final release restores both collision directions", target not in hand.get_collision_exceptions() and hand not in target.get_collision_exceptions())
		a.remove()
		b.remove()
		floor_body.queue_free()
		await frames(2)


func _run_pinatabounce() -> void:
	var g := make_game("scramble",2,60.0)
	await wait_phase(g,"round")
	g.set_physics_process(false)
	var c: Climber = g.climbers[g.live[0]]
	var other: Climber = g.climbers[g.live[1]]
	for actor in [c,other]:
		actor.release_all()
		actor.set_physics_process(false)
		for piece: RigidBody3D in actor.bodies.values():
			piece.global_position += Vector3(0,20,0)
			piece.linear_velocity = Vector3.ZERO
			piece.angular_velocity = Vector3.ZERO
			piece.gravity_scale = 0
			Climber.sync_server(piece)
	await frames(2)
	var d = g.pinata_director
	var normal := Vector3.LEFT
	var incoming := Vector3(4,3,0)
	var boost: Vector3 = d.pickup_bounce(incoming,normal)
	t("pinata bounce: reverses full trajectory at half speed", (incoming+boost).is_equal_approx(Vector3(-2,-1.5,0)) and is_equal_approx((incoming+boost).length(),incoming.length()*0.5))
	t("pinata bounce: stationary pickup adds no kick",d.pickup_bounce(Vector3.ZERO,normal)==Vector3.ZERO)
	t("pinata bounce: direction is independent of the surface angle",(Vector3.LEFT*4+d.pickup_bounce(Vector3.LEFT*4,Vector3.UP)).is_equal_approx(Vector3.RIGHT*2))
	for piece: RigidBody3D in c.bodies.values(): piece.linear_velocity=incoming
	var before := Vector3.ZERO
	var other_before := Vector3.ZERO
	for piece: RigidBody3D in c.bodies.values(): before += piece.linear_velocity*piece.mass/c.total_mass
	for piece: RigidBody3D in other.bodies.values(): other_before += piece.linear_velocity*piece.mass/other.total_mass
	d.generation += 1
	d._spawn(d.generation,Vector3(8,24,0),1)
	d._collect(d.generation,"",0,c.climber_id,normal)
	d._collect(d.generation,"",0,c.climber_id,normal)
	await frames(2)
	var after := Vector3.ZERO
	var other_after := Vector3.ZERO
	for piece: RigidBody3D in c.bodies.values(): after += piece.linear_velocity*piece.mass/c.total_mass
	for piece: RigidBody3D in other.bodies.values(): other_after += piece.linear_velocity*piece.mass/other.total_mass
	t("pinata bounce: collector reflects exactly once", (after-before).distance_to(boost)<0.15, str(after-before))
	t("pinata bounce: other players receive no boost", other_after.distance_to(other_before)<0.1)
	t("pinata bounce: free scramble player counts as airborne",d.pickup_airborne(c))
	c.attach(0,other.bodies.hand_l)
	t("pinata bounce: holding another player blocks expulsion",not d.pickup_airborne(c))
	c.release(0)
	var floor_body := static_box(Vector2(0,18),Vector2(20,0.2))
	c.attach(0,floor_body)
	t("pinata bounce: terrain latch blocks expulsion",not d.pickup_airborne(c))
	for piece: RigidBody3D in c.bodies.values(): piece.linear_velocity=Vector3.ZERO
	d._apply_pickup_bounce(c.climber_id,normal)
	var blocked_speed:=0.0
	for piece: RigidBody3D in c.bodies.values():blocked_speed+=piece.linear_velocity.length()
	t("pinata bounce: latched collector receives no impulse",is_zero_approx(blocked_speed))
	c.release(0)

	g.end_match()
	g.queue_free()
	await frames(2)


func _run_chairunstick() -> void:
	var floor_body := static_box(Vector2(20, 4.5), Vector2(8, 0.5))
	var c := spawn(Vector2(30, 6))
	c.set_physics_process(false)
	var chair := preload("res://game/arena_chair.gd").new()
	chair.setup(false, Vector2i(9,12))
	world.add_child(chair)
	chair.in_bubble = false
	chair.freeze = false
	chair.axis_lock_angular_x = true
	chair.axis_lock_angular_y = true
	chair.axis_lock_angular_z = true
	chair.global_transform = Transform3D(Basis(Vector3.RIGHT, PI/2), Vector3(20,5.07,0))
	Climber.sync_server(chair)
	await seconds(0.5)
	t("chair unstick: unloaded chair remains still", absf(chair.position.x-20) < 0.05)
	# An isolated live torso reproduces the broad, balanced support contact.
	var torso := RigidBody3D.new()
	torso.mass = 8
	torso.collision_layer = Climber.LAYER_LIVE
	torso.collision_mask = Climber.SOLID_MASK | Climber.LAYER_PROP
	torso.axis_lock_linear_z = true
	torso.axis_lock_angular_x = true
	torso.axis_lock_angular_y = true
	torso.axis_lock_angular_z = true
	torso.set_meta("climber", c)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.6,0.4,0.2)
	col.shape = shape
	torso.add_child(col)
	world.add_child(torso)
	torso.position = Vector3(20,5.35,0)
	Climber.sync_server(torso)
	await seconds(1)
	t("chair unstick: baseline balanced body remains stranded above ground", torso.position.y > 5.28 and absf(chair.position.x-20) < 0.05, torso.position)
	await seconds(3)
	t("chair safety removed: grounded chair does not propel itself", absf(chair.position.x-20) < 0.05, chair.position)
	t("chair safety removed: resting player does not trigger slide-out", torso.position.y > 5.28, torso.position)
	t("chair unstick: chair stays solid", chair.collision_layer == Climber.LAYER_PROP and chair.collision_mask == Climber.SOLID_MASK)
	c.remove()


func _run_chairrelease() -> void:
	var g := make_game("practice", 1, 60, "plaza")
	await wait_phase(g,"turn")
	g.set_physics_process(false)
	var c: Climber = g.climbers[g.live[0]]
	c.set_physics_process(false)
	c.release_all()
	var hand: RigidBody3D = c.bodies["hand_r"]
	var chair := g.chair
	chair.global_transform = Transform3D(Basis.IDENTITY, hand.global_position + Vector3(0.15,0.15,0))
	chair.pick_up(c,1)
	var flight := Vector3(3,2,0)
	var spin := Vector3(2,1,4)
	chair.linear_velocity = flight
	chair.angular_velocity = spin
	hand.linear_velocity = Vector3(-1,0,0)
	chair.carry_velocity = Vector3(-3,0,0)
	chair.carry_spin = -6
	chair.drop(c,1.0/120)
	t("chair release: preserves actual chair flight instead of reversing to hand speed", chair.linear_velocity.is_equal_approx(flight), chair.linear_velocity)
	t("chair release: preserves physical rotation without snapping axes", chair.angular_velocity.is_equal_approx(spin), chair.angular_velocity)
	t("chair release: immediate handoff is allowed", chair.can_reach(c,1))
	t("chair release: thrower remains collision protected", chair.get_collision_exceptions().has(hand))
	chair.release_carrier_when_clear(0.1)
	t("chair release: overlapping carrier remains collision protected", chair.get_collision_exceptions().has(hand))
	chair.pick_up(c,1)
	chair.angular_velocity = Vector3(0,0,4)
	var remote_hand := Vector3(2,1,0)
	var expected := remote_hand + chair.angular_velocity.cross(chair.global_position-hand.global_position)
	expected.z = 0
	chair.drop(c,1.0/120,remote_hand)
	t("chair release: client hand velocity converts to chair center velocity", chair.linear_velocity.is_equal_approx(expected.limit_length(8)), chair.linear_velocity)

	g.end_match()
	g.queue_free()
	await frames(2)


func _run_intermission() -> void:
	var g := make_game("practice",1,60,"plaza")
	await wait_phase(g,"turn")
	g.set_physics_process(false)
	g._end_of_play()
	t("round break: starts at three seconds", g.phase == "between" and is_equal_approx(g._between_t,3.0), g._between_t)
	for i in 240: g._physics_process(Engine.time_scale/120.0)
	t("round break: does not restart early", g.phase == "between" and g._between_t > 0.9,g._between_t)
	for i in 132: g._physics_process(Engine.time_scale/120.0)
	t("round break: next play begins after three seconds", g.phase in ["turn","round"],g.phase)
	g.end_match()
	g.queue_free()
	await frames(2)


func _run_movingterrain() -> void:
	await _run_springgrapple() # Historical test entry point now verifies restored behavior.

func _run_springgrapple() -> void:
	var c := spawn(Vector2(0,8))
	var target := spawn(Vector2(3,8))
	for actor in [c,target]:
		actor.set_physics_process(false)
		actor.release_all();actor._free_joints()
		for piece: RigidBody3D in actor.bodies.values():
			piece.gravity_scale=0;piece.collision_layer=0;piece.collision_mask=0
			piece.linear_velocity=Vector3.ZERO;piece.angular_velocity=Vector3.ZERO
	var hand: RigidBody3D=c.bodies.hand_r
	var body: RigidBody3D=target.bodies.arm_l_lo
	body.collision_layer=Climber.LAYER_LIVE
	hand.global_position=body.global_position
	Climber.sync_server(hand)
	c.attach(1,body)
	var grip: Dictionary=c.limbs[1]
	t("spring grip: no moving-terrain anchor or rigid live joint",grip.grab_other==body and not grip.grab.is_valid() and not is_instance_valid(grip.live_anchor))
	body.position.x+=.08;Climber.sync_server(body)
	c._tick_live_contact(1,1.0/120)
	t("spring grip: restoring force opposes displacement",grip.contact_force.x<0)
	await frames(2)
	t("spring grip: both players receive force",hand.linear_velocity.x>0 and body.linear_velocity.x<0)
	t("spring grip: internal force conserves linear momentum",(hand.linear_velocity*hand.mass+body.linear_velocity*body.mass).length()<.01)
	c.set_push_load(1,target,100.0)
	t("spring grip: no deliberate shove meter",grip.push_load==0 and grip.grab_other==body)
	body.position.x+=1.0;Climber.sync_server(body)
	c._tick_live_contact(1,1.0/120)
	t("spring grip: excessive stretch breaks contact",grip.grab_other==null and is_equal_approx(grip.regrip,Feel.get_k("grapple_regrip")) and grip.peeled_from==target.get_instance_id())
	hand.global_position=body.global_position;Climber.sync_server(hand)
	c.attach(1,body)
	body.linear_velocity=Vector3(100,0,0)
	for tick in 240:  # (the strain is what the grip really pulls with, the cap at most: a second and a bit at the cap, 12-02)
		if grip.grab_other==null:break
		c._tick_live_contact(1,1.0/120)
	t("spring grip: sustained load breaks contact without overstretch",grip.grab_other==null)
	var g: Game=GameScript.new();g.world=world;add_child(g);g.set_physics_process(false)
	g.climbers[target.climber_id]=target
	var key:=Vector2i(c.climber_id,1)
	g._pulls[target.climber_id]={key:{"piece":"arm_l_lo","offset":Vector3.ZERO,"force":Vector3.LEFT,"supported":true,"time":g._now}}
	g._refresh_remote_pulls()
	t("spring network: fresh samples provide force and support",target.remote_pulls.has(key) and target.remote_support)
	g._now+=Game.PULL_STALE_S+.01;g._refresh_remote_pulls()
	t("spring network: stale samples cannot keep pulling or supporting",target.remote_pulls.is_empty() and not target.remote_support)
	g.climbers.clear();g.queue_free()
	c.remove();target.remove();await frames(2)

func _run_chairrestpickup() -> void:
	var g := make_game("practice",1,60,"plaza")
	await wait_phase(g,"turn")
	g.set_physics_process(false)
	var c: Climber = g.climbers[g.live[0]]
	c.set_physics_process(false)
	var hand: RigidBody3D = c.bodies["hand_r"]
	var chair := g.chair
	chair.global_transform=Transform3D(Basis.IDENTITY,hand.global_position)
	chair.pick_up(c,1)
	chair.linear_velocity=Vector3.RIGHT*3
	chair.drop(c,1.0/120)
	t("chair recovery: moving chair permits immediate pickup",chair.can_reach(c,1))
	chair.linear_velocity=Vector3.ZERO;chair.angular_velocity=Vector3.ZERO
	t("chair recovery: stationary chair is immediately reachable under thrower",chair.can_reach(c,1))
	chair.release_carrier_when_clear(0.0)
	t("chair recovery: no timed pickup protection",chair.can_reach(c,1))
	chair.pick_up(c,1)
	t("chair recovery: stationary overlapping chair can be picked up",chair.holder==c.climber_id)
	g.end_match();g.queue_free();await frames(2)


func _run_chairlatency() -> void:
	var g := make_game("practice",1,60,"plaza")
	await wait_phase(g,"turn")
	var c: Climber = g.climbers[g.live[0]]
	var d: Drivers.ScriptDriver=c.driver
	d.set_limb(1,true)
	await frames(2)
	g.chair.pick_up(c,1)
	var released_at: Array[int]=[]
	c.limb_selected.connect(func(i,_v):
		if i==-1:released_at.append(Engine.get_physics_frames()))
	d.clear()
	for tick in 8:
		await frames(1)
		if g.chair.holder==-1:break
	var drop_frame:=Engine.get_physics_frames()
	t("chair latency: local release observed",not released_at.is_empty() and g.chair.holder==-1)
	if not released_at.is_empty():print("CHAIR_RELEASE_TIMING observed ticks after selection=",drop_frame-released_at[0],"; physics Hz=",Engine.physics_ticks_per_second)
	g.end_match();g.queue_free();await frames(2)


func _run_chairhandoff() -> void:
	var g := make_game("practice",1,60,"plaza")
	await wait_phase(g,"turn")
	g.set_physics_process(false)
	var c: Climber=g.climbers[g.live[0]]
	c.set_physics_process(false)
	var d: Drivers.ScriptDriver=c.driver
	d.set_limb(1,true);c._select_active_limb()
	g.chair.pick_up(c,1)
	c.bodies.hand_l.global_position=g.chair.global_position
	Climber.sync_server(c.bodies.hand_l)
	d.set_limb(1,false);d.set_limb(0,true)
	c._select_active_limb()
	t("chair handoff: switches hands in input tick without pickup timer",g.chair.holder==c.climber_id and g.chair.limb==0)
	var all_angles:=true
	for i in 16:
		var v:=Vector3(cos(TAU*i/16),sin(TAU*i/16),0)*4
		g.chair.pick_up(c,0);g.chair.linear_velocity=v
		g.chair.drop(c,1.0/120)
		all_angles=all_angles and g.chair.linear_velocity.is_equal_approx(v)
	t("chair release: preserves all sixteen tested angles without snapping",all_angles)
	var victim:=g.partner
	victim.set_physics_process(false);victim.release_all();victim._free_joints()
	var body: RigidBody3D=victim.bodies.arm_l_lo
	body.gravity_scale=0;body.linear_velocity=Vector3.ZERO
	g._chair_impact(victim,"arm_l_lo",Vector3.ZERO,Vector3.RIGHT*body.mass*5)
	await frames(2)
	t("chair body nudge: small positive impulse without knockout",body.linear_velocity.x>0.05 and body.linear_velocity.x<0.5 and victim.knockout_left<=0,body.linear_velocity)
	g.end_match();g.queue_free();await frames(2)


func _run_chairreplica() -> void:
	var c := spawn(Vector2(0, 5))
	c.set_physics_process(false)
	var g: Game = GameScript.new()
	g.world = world
	add_child(g)
	g.set_physics_process(false)
	g.climbers[c.climber_id] = c
	g._rpc_spawn_chair(42, Vector2.ZERO, Vector2i(9, 12))
	var chair = g.chair
	var end: RigidBody3D = c.bodies[c.limbs[0].def.end]
	end.global_transform = Transform3D(Basis(Vector3.BACK, .8), Vector3(2, 4, 0))
	Climber.sync_server(end)
	var relative := Basis(Vector3.UP, .65) * Basis(Vector3.BACK, -.4)
	var point := Vector3(.1, .35, 0)
	var host_pose := Transform3D(Basis(Vector3.BACK, -1.0), Vector3(-2, 1, 0))
	g._rpc_chair_pose(42, c.climber_id, 0, point, host_pose, 10, false, relative)
	t("chair replica: frozen with no local grip joint", chair.freeze and not chair.grip_joint.is_valid())
	t("chair replica: host grip rotation follows displayed limb", chair.global_basis.is_equal_approx(end.global_basis * relative))
	t("chair replica: contact point stays on displayed hand", (chair.global_transform * point).distance_to(end.global_position) < .00001)
	var updated := Basis(Vector3.UP, -.9) * Basis(Vector3.BACK, .3)
	g._rpc_chair_pose(42, c.climber_id, 0, point, host_pose, 12, false, updated)
	end.position.x += .1
	end.rotate_z(.1)
	chair.follow_replica(end, 1.0/120.0)
	t("chair replica: subsequent snapshots update held angle", chair.global_basis.is_equal_approx(end.global_basis * updated))
	t("chair replica: estimates finite release motion", chair.linear_velocity.is_finite() and chair.angular_velocity.is_finite())
	t("chair replica: wear updates while held", chair.hit_count == 12)
	g._rpc_chair_pose(42, -1, -1, Vector3.ZERO, host_pose, 12, false)
	t("chair replica: release stays host driven", chair.holder == -1 and chair.freeze and not chair.grip_joint.is_valid() and chair.loose_target.is_equal_approx(host_pose))
	g._rpc_chair_pose(41, c.climber_id, 0, point, host_pose, 0, false, relative)
	t("chair replica: stale round snapshot ignored", chair.holder == -1)
	g.climbers.clear()
	g._clear_chair()
	g.queue_free()
	c.remove()
	await frames(2)


func _run_devnetworknpc() -> void:
	await _dev_npc_profile(0.0,0.0,0.0)
	await _dev_npc_profile(.05,.015,.01)
	await _dev_npc_profile(.1,.025,.03)

func _dev_npc_profile(latency: float,jitter: float,loss: float,neutral:=false) -> void:
	var g:=make_game("practice",1,60,"plaza")
	await wait_phase(g,"turn")
	t("dev NPC: host may add test actor",g.add_dev_network_npc())
	if not is_instance_valid(g.dev_network_npc):return
	var sim=g.dev_network_npc
	sim.one_way=latency;sim.jitter=jitter;sim.loss=loss
	var owner: Climber=sim.actor
	var visible: Climber=g.climbers[g.dev_npc_cid]
	t("dev NPC: owner physics isolated from host world",owner.bodies.pelvis.get_world_3d()!=visible.bodies.pelvis.get_world_3d())
	t("dev NPC: displayed actor is a remote puppet",visible.state==Climber.State.PUPPET)
	t("dev NPC: excludes test match from XP",not g.xp_tracker.eligible)
	if neutral:
		# Set up a real hand-to-hand contact in clear space. Keep the limbs still
		# while the starting pose travels through both simulated network buffers.
		for c: Climber in [owner,g.climbers[g.live[0]]]:
			c.release_all()
			for body: RigidBody3D in c.bodies.values():
				body.freeze = true
				body.global_position.y += 5.0
				body.linear_velocity = Vector3.ZERO
				body.angular_velocity = Vector3.ZERO
				Climber.sync_server(body)
			for l in c.limbs:l.regrip=1000
		arm_out(owner,"arm_l")
		arm_out(g.climbers[g.live[0]],"arm_r")
	await frames(180)
	t("dev NPC: delayed quantized poses delivered",sim.sent>0 and sim.delivered>0 and g._puppet_buf.has(g.dev_npc_cid))
	var player: Climber=g.climbers[g.live[0]]
	var controls: Drivers.ScriptDriver=player.driver
	var offset: Vector3=visible.bodies.hand_l.global_position-player.bodies.hand_r.global_position
	if neutral:
		var left: float=-visible.reach_of("hand_l",Climber.xf2(visible.bodies.hand_l),Vector2.LEFT)
		var right: float=player.reach_of("hand_r",Climber.xf2(player.bodies.hand_r),Vector2.RIGHT)
		offset.x=left-right-.001
	player.release_all()
	for piece: RigidBody3D in player.bodies.values():
		piece.global_position+=offset;piece.linear_velocity=Vector3.ZERO;piece.angular_velocity=Vector3.ZERO;Climber.sync_server(piece)
	if neutral:
		await frames(90)
		var start_gap := player.limb_end(1).distance_to(visible.limb_end(0))
		var contact_distance: float = player.limbs[1].end_r + visible.limbs[0].end_r
		t("neutral network test starts at hand contact", absf(start_gap - contact_distance) < 0.002, start_gap)
		for c: Climber in [owner,player]:
			for piece in c.bodies:
				if piece != "pelvis" and piece != "chest":
					c.bodies[piece].freeze = false
	player.attach(1,visible.bodies.hand_l)  # (the tie is at the hand's own middle: Climber.attach, 12-02)
	var peak_gap:=0.0
	var peak_spin:=0.0
	var release_count:=0
	var held_before:=true
	for tick in 360:
		# Control both players: neutral, slight input, opposing pull, release.
		if tick==90 and not neutral:sim.driver.set_limb(0,true,Vector2.RIGHT,.15)
		if tick==180 and not neutral:
			controls.set_limb(0,true,Vector2.UP,.7)
			sim.driver.set_limb(0,true,Vector2.RIGHT,.7)
		if tick==270:controls.clear();sim.driver.clear()
		await frames(1)
		peak_gap=maxf(peak_gap,visible.centre_of_mass().distance_to(owner.centre_of_mass()))
		if not neutral or tick>180:peak_spin=maxf(peak_spin,absf(player.bodies.hand_r.angular_velocity.z-player.bodies.arm_r_lo.angular_velocity.z))
		var held_now: bool=player.limbs[1].grab_climber==visible
		if held_before and not held_now:release_count+=1
		held_before=held_now
	if neutral:t("neutral network grip stays stable",peak_spin<3 and release_count==0)
	print("DEV_NPC_INTERACTION neutral=",neutral," rtt_ms=",latency*2000," peak_display_gap=",peak_gap," peak_relative_wrist=",peak_spin," releases=",release_count," sent=",sim.sent," dropped=",sim.dropped," delivered=",sim.delivered," kinds=",sim.received_kinds)
	# Explicitly swap holder roles instead of depending on an accidental reciprocal catch.
	player.set_physics_process(false);owner.set_physics_process(false)
	player.release_all();owner.release_all();await frames(45)
	var mirror: Climber=sim.mirrors[player.climber_id]
	var end: RigidBody3D=owner.bodies.hand_l
	end.global_position=mirror.bodies.pelvis.global_position;Climber.sync_server(end)
	owner.attach(0,mirror.bodies.pelvis)
	owner._tick_live_contact(0,1.0/120.0)
	await frames(45)
	t("dev NPC: interaction forces transported in both directions",int(sim.received_kinds.get("load",0))>0 and int(sim.received_kinds.get("force",0))>0)
	t("dev NPC: both controlled simulations remain finite",owner.centre_of_mass().is_finite() and player.centre_of_mass().is_finite())
	var old_id:=g.dev_npc_cid
	t("dev NPC: reset replaces existing actor",g.add_dev_network_npc() and g.dev_npc_cid!=old_id and not g.climbers.has(old_id))
	g.end_match()
	t("dev NPC: match exit clears simulator and puppet",g.dev_network_npc==null and g.dev_npc_cid==-1)
	g.queue_free();await frames(3)


func _run_gripfeedback() -> void:
	var a:=spawn(Vector2(0,8));var blocked:=spawn(Vector2(3,8));var valid:=spawn(Vector2(6,8))
	for c in [a,blocked,valid]:
		c.set_physics_process(false);c.release_all();c._free_joints()
		for body: RigidBody3D in c.bodies.values():
			body.freeze=true;body.collision_mask=0
	var hand: RigidBody3D=a.bodies.hand_r
	blocked.bodies.hand_l.global_position=hand.global_position;Climber.sync_server(blocked.bodies.hand_l)
	valid.bodies.hand_l.global_position=hand.global_position+Vector3(.01,0,0);Climber.sync_server(valid.bodies.hand_l)
	blocked.attach(0,a.bodies.pelvis)
	a._grab_candidates(1,[blocked.bodies.hand_l,valid.bodies.hand_l])
	t("passive catch: nearest reciprocal target is allowed",a.limbs[1].grab_climber==blocked)
	a.release(1)
	a._grab_candidates(1,[blocked.bodies.hand_l])
	t("passive catch: both players retain their grips",a.limbs[1].grab_climber==blocked and blocked.limbs[0].grab_climber==a)
	a.attach(1,valid.bodies.hand_l)
	a.limbs[1].strain_time=Feel.get_k("grapple_strain_limit")*.5
	var bytes:=a.grip_strain_bytes()
	t("feedback: own strain uses real release threshold",absi(int(bytes[1])-128)<=1 and bytes[0]==0)
	var before: float=a.limbs[1].strain_time
	valid.make_puppet();valid.accept_grip_strain(bytes,100)
	t("feedback: remote sample matches owner",valid.displayed_grip_strain()==bytes)
	valid.accept_grip_strain(PackedByteArray([0,0,0,0]),99)
	t("feedback: stale packet cannot erase current strain",valid.displayed_grip_strain()==bytes)
	valid.accept_grip_strain(PackedByteArray([255]),101)
	t("feedback: malformed sample rejected",valid.displayed_grip_strain()==bytes)
	valid.remote_strain_at-=1
	t("feedback: lost stream clears remote glow",valid.displayed_grip_strain()==PackedByteArray([0,0,0,0]))
	t("feedback: observation never changes grip physics",is_equal_approx(before,a.limbs[1].strain_time))
	a.release(1)
	t("feedback: release clears indicator immediately",a.grip_strain_bytes()[1]==0)
	# Real Jolt contact against an interpolated/kinematic remote body, with no stick input.
	blocked.remove();a.release_all();valid.release_all()
	for c in [a,valid]:
		for body: RigidBody3D in c.bodies.values():body.collision_layer=0
	var target: RigidBody3D=valid.bodies.arm_l_lo
	target.collision_layer=Climber.LAYER_LIVE
	hand.freeze=false;hand.gravity_scale=0;hand.collision_layer=Climber.LAYER_LIVE;hand.collision_mask=Climber.LAYER_LIVE
	hand.global_position=target.global_position;Climber.sync_server(hand)
	var caught:=false
	for tick in 12:
		await frames(1)
		a._try_grab(1)
		if a.limbs[1].grab_climber==valid:caught=true;break
	t("passive catch: actual puppet collision latches without directional input",caught)
	if DisplayServer.get_name()!="headless":
		a.release_all();hand.freeze=true
		a.set_glyphs([{"text":"W"},{"text":"A"},{"text":"S"},{"text":"D"}])
		var camera:=Camera3D.new();world.add_child(camera);camera.position=Vector3(0,0,10);camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=4;camera.current=true
		for i in 4:
			var end: RigidBody3D=a.bodies[a.limbs[i].def.end]
			end.global_position=Vector3(-2.3+i*1.5,.7,0);Climber.sync_server(end)
			a.attach(i,target);a.limbs[i].strain_time=Feel.get_k("grapple_strain_limit")*float(i+1)/4.0
			var remote_end: RigidBody3D=valid.bodies[valid.limbs[i].def.end]
			remote_end.global_position=Vector3(-2.3+i*1.5,-.7,0);Climber.sync_server(remote_end)
			var marker:=MeshInstance3D.new();marker.mesh=SphereMesh.new();marker.scale=Vector3.ONE*.14;remote_end.add_child(marker)
		for frame in 12:
			valid.accept_grip_strain(a.grip_strain_bytes(),200+frame)
			await frames(1)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("C:/Users/growi/AppData/Local/Temp/topdog-grip-feedback.png")
		camera.queue_free()


func _run_contactjitter() -> void:
	for remote in [false,true]:
		for part in ["hand_l","arm_l_lo","head","foot_l"]:
			for noise in [0.0,0.001]:
				var a:=spawn(Vector2(-3,4));var b:=spawn(Vector2(0,4))
				for c in [a,b]:
					c.release_all()
					for body: RigidBody3D in c.bodies.values():body.gravity_scale=0
					c._gravity_scale=Feel.climber_gravity(true)
					c.bodies.pelvis.freeze=true;c.bodies.chest.freeze=true
				if remote:b.make_puppet()
				var hand: RigidBody3D=a.bodies.hand_r
				var target: RigidBody3D=b.bodies[part]
				arm_out(a,"arm_r")  # (the hand reaches in first: the arm behind it is solid to b)
				var left: float=-b.reach_of(part,Climber.xf2(target),Vector2.LEFT)
				var right: float=a.reach_of("hand_r",Climber.xf2(hand),Vector2.RIGHT)
				var shift:=Vector3(left-right-.001,target.global_position.y-hand.global_position.y,0)
				for body: RigidBody3D in a.bodies.values():body.global_position+=shift;Climber.sync_server(body)
				# An edge contact, not coincident hand centres or an overlapping whole-body teleport.
				a.attach(1,target)  # (the tie is at the hand's own middle: Climber.attach, 12-02)
				var origin:=target.global_position
				var peak:=0.0;var flips:=0;var prev:=0.0;var gap_peak:=0.0;var lost:=false
				for tick in 480:
					if remote and noise>0 and tick%4==0:
						target.global_position=origin+Vector3(noise*(1 if tick%8==0 else -1),0,0)
					await frames(1)
					if a.limbs[1].grab_climber!=b:lost=true
					if tick>240:
						var spin: float=hand.angular_velocity.z-a.bodies.arm_r_lo.angular_velocity.z
						peak=maxf(peak,absf(spin))
						if spin*prev<0 and absf(spin)>.5 and absf(prev)>.5:flips+=1
						prev=spin
						if a.limbs[1].grab_climber==b:gap_peak=maxf(gap_peak,hand.to_global(a.limbs[1].end_offset).distance_to(target.to_global(a.limbs[1].contact_offset)))
				print("CONTACT_JITTER remote=",remote," target=",part," noise=",noise," tail_spin=",peak," reversals=",flips," gap=",gap_peak," lost=",lost)
				t("neutral contact settles: %s remote=%s noise=%s"%[part,remote,noise],peak<3 and flips<12 and not lost)
				a.remove();b.remove();await frames(3)


func _run_incomingjitter() -> void:
	var a:=spawn(Vector2(0,4));var remote:=spawn(Vector2(5,4));remote.make_puppet()
	for c in [a,remote]:
		for body: RigidBody3D in c.bodies.values():body.gravity_scale=0;body.collision_layer=0;body.collision_mask=0
	a.bodies.pelvis.freeze=true;a.bodies.chest.freeze=true
	var hand: RigidBody3D=a.bodies.hand_r
	var ghost: RigidBody3D=remote.bodies.hand_l
	var origin:=hand.global_position+Vector3(.055,.025,0)
	ghost.global_position=origin;Climber.sync_server(ghost)
	ghost.collision_layer=Climber.LAYER_LIVE;hand.collision_mask=Climber.LAYER_LIVE
	a.remote_pulls[Vector2i(remote.climber_id,0)]={"piece":"hand_r","offset":Vector3.ZERO,"force":Vector3.ZERO}
	if remote.has_method("set_remote_grip"):remote.set_remote_grip(0,a,"hand_r")
	else:remote.remote_grip_targets[0]=a
	var peak:=0.0;var reversals:=0;var prev:=0.0
	for tick in 480:
		if tick%4==0:ghost.global_position=origin+Vector3(.002*(1 if tick%8==0 else -1),0,0)
		await frames(1)
		if tick>120:
			var spin: float=hand.angular_velocity.z-a.bodies.arm_r_lo.angular_velocity.z
			peak=maxf(peak,absf(spin))
			if spin*prev<0 and absf(spin)>.1 and absf(prev)>.1:reversals+=1
			prev=spin
	print("INCOMING_JITTER tail_spin=",peak," reversals=",reversals)
	t("remote hold suppresses duplicate gripping-hand collision",hand in ghost.get_collision_exceptions())
	a.remote_pulls.clear()
	t("packet gap cannot re-enable neutral pose servo",a._limb_has_incoming_grip(a.limbs[1]))
	t("remote neutral grip settles despite snapshot noise",peak<1 and reversals<10)
	if remote.has_method("set_remote_grip"):
		remote.set_remote_grip(0,null,"")
		t("remote release restores contact",hand not in ghost.get_collision_exceptions())
		t("release clears reliable held-limb state",not a._limb_has_incoming_grip(a.limbs[1]))
	a.remove();remote.remove();await frames(3)

func _run_neutralnetwork() -> void:
	for latency in [0.0,.05,.1]:
		await _dev_npc_profile(latency,.015,.01,true)


func _run_gripmotors() -> void:
	var a:=spawn(Vector2(0,5));var b:=spawn(Vector2(3,5))
	a.set_physics_process(false);b.set_physics_process(false)
	b.attach(1,a.bodies.arm_l_lo)
	var joint: Dictionary=a.joints.elbow_l
	joint.b.global_basis=joint.a.global_basis*Basis(Vector3.BACK,deg_to_rad(165))
	Climber.sync_server(joint.b)
	a._tick_joints(true,1.0/120)
	t("neutral grabbed fold does not drive into the holder",is_zero_approx(PhysicsServer3D.hinge_joint_get_param(joint.rid,PhysicsServer3D.HINGE_JOINT_MOTOR_TARGET_VELOCITY)))
	a.driver.set_limb(0,true,Vector2.LEFT,.7);a._select_active_limb();a.limbs[0].held=true
	a._tick_joints(true,1.0/120)
	t("steered fold retains resistance",absf(PhysicsServer3D.hinge_joint_get_param(joint.rid,PhysicsServer3D.HINGE_JOINT_MOTOR_TARGET_VELOCITY))>1)
	a.remove();b.remove();await frames(3)


func _run_chairrigresponse() -> void:
	var g:=GameScript.new();add_child(g)
	for jointed in [false,true]:
		for part in ["hand_l","arm_l_lo","arm_l_up","chest","leg_l_lo"]:
			var c:=spawn(Vector2(0,8))
			if not jointed:c._free_joints();c.set_physics_process(false)
			for body: RigidBody3D in c.bodies.values():body.gravity_scale=0;body.collision_mask=0;body.collision_layer=0
			c._gravity_scale=Feel.climber_gravity(false)
			var body: RigidBody3D=c.bodies[part]
			var origin:=body.global_position
			g._chair_impact(c,part,Vector3.ZERO,Vector3.RIGHT*body.mass*5)
			var peak:=0.0
			for tick in 24:
				await frames(1);peak=maxf(peak,body.linear_velocity.x)
			print("CHAIR_RIG jointed=",jointed," part=",part," peak_speed=",peak," displacement=",body.global_position.x-origin.x)
			t("chair body contact never knocks out",c.knockout_left<=0)
			if jointed:t("intact %s has a small measurable reaction"%part,body.global_position.x-origin.x>.01 and body.global_position.x-origin.x<.08 and peak<1.5)
			c.remove();await frames(2)
	g.queue_free();await frames(2)


func _run_roundreset() -> void:
	var hold=preload("res://core/reset_hold.gd").new()
	t("reset: begins at three",not hold.tick(true,true,.01) and hold.remaining()==3)
	hold.tick(true,true,.99);t("reset: two after one real second",hold.remaining()==2)
	hold.tick(true,true,1);t("reset: one after two real seconds",hold.remaining()==1)
	t("reset: waits the whole last second",not hold.tick(true,true,.99))
	t("reset: completes at three seconds",hold.tick(true,true,.01) and hold.elapsed==0)
	t("reset: holding after success cannot repeat",not hold.tick(true,true,4))
	hold.tick(false,true,0);hold.tick(true,true,2);hold.tick(false,true,0)
	t("reset: release cancels all progress",hold.elapsed==0 and not hold.latched)
	hold.tick(true,true,2);hold.tick(true,false,.1)
	t("reset: pause cancels progress",hold.elapsed==0)
	var old_slots:=Players.slots.duplicate(true);var old_fake:=Players.fake.duplicate(true);var old_focus:=Players.focused
	Players.focused=true;Players.slots=[{"device":1000}];Players.fake={1000:{"buttons":{"reset_left":true}},1001:{"buttons":{"reset_left":true}}}
	t("reset: left bumper alone starts reset",Players.reset_held(0))
	Players.fake[1000].buttons={"reset_right":true,"fart":true}
	t("reset: right bumper alone does not reset",not Players.reset_held(0) and Players.fart_held(0))
	Players.fake[1000].buttons={"reset_left":true,"fart":true}
	t("reset: right bumper remains independent",Players.reset_held(0) and Players.fart_held(0))
	Players.focused=false;t("reset: focus loss cancels input",not Players.reset_held(0))
	Players.slots=old_slots;Players.fake=old_fake;Players.focused=old_focus
	var g:=make_game("practice",1,60,"plaza")
	await wait_phase(g,"turn");g.set_physics_process(false)
	var c: Climber=g.climbers[g.live[0]]
	var original:=c.spawn_at;var old_id:=c.climber_id;var name_before:=c.display_name
	g._rpc_spawn(0,999,original+Vector2(0,5),name_before)
	t("reset: ordinary respawn preserves round origin",g._round_reset_spawns[0].feet==original)
	g.request_round_reset(999)
	var reset: Climber=g.climbers[g.live[0]]
	t("reset: returns to round origin and retains name",reset.spawn_at.distance_to(original)<.01 and reset.display_name==name_before and reset.climber_id!=999)
	var fresh:=reset.climber_id
	g.request_round_reset(999);t("reset: stale actor request rejected",g.live[0]==fresh)
	g._reset_used_at.clear();reset.freeze();g.request_round_reset(fresh)
	t("reset: locked player cannot reset",g.live[0]==fresh)
	var overlay=preload("res://ui/reset_overlay.gd").new();add_child(overlay)
	overlay.show_progress(2.2,1)
	t("reset: centered countdown and desaturation progress",overlay.visible and overlay.label.text=="Reset in 1..." and is_equal_approx(float(overlay.shade.material.get_shader_parameter("amount")),2.2/3))
	overlay.show_progress(0,3);t("reset: success/cancel clear visual",not overlay.visible and overlay.label.text=="" and overlay.shade.material.get_shader_parameter("amount")==0.0)
	overlay.queue_free();g.end_match();g.queue_free();await frames(3)


func _run_resetnet() -> void:
	var machines: Array=[]
	for nm in ["ResetHost","ResetClient"]:
		var holder:=Node.new();holder.name=nm;add_child(holder)
		var viewport:=SubViewport.new();viewport.own_world_3d=true;holder.add_child(viewport)
		var w:=Node3D.new();viewport.add_child(w)
		var api:=SceneMultiplayer.new();get_tree().set_multiplayer(api,holder.get_path())
		var g:=GameScript.new();g.name="Game";g.world=w;g.dress=false;holder.add_child(g)
		machines.append({"holder":holder,"api":api,"game":g})
	var host:=ENetMultiplayerPeer.new();var client:=ENetMultiplayerPeer.new();var port:=7850+randi()%40
	t("reset net: server starts",host.create_server(port,2)==OK);machines[0].api.multiplayer_peer=host
	client.create_client("127.0.0.1",port);machines[1].api.multiplayer_peer=client
	for tick in 180:
		await frames(1)
		if client.get_connection_status()==MultiplayerPeer.CONNECTION_CONNECTED and machines[0].api.get_peers().size()==1:break
	var A: Game=machines[0].game;var B: Game=machines[1].game
	A.bot_drivers[0]=Drivers.ScriptDriver.new();B.bot_drivers[1]=Drivers.ScriptDriver.new()
	A.host_start({"mode":"scramble","timer":60.0,"spawn":"alternate","stage":"plaza","base":"barrel"},[{"pid":0,"name":"Host","tint":Color.RED,"peer":1,"slot":0},{"pid":1,"name":"Client","tint":Color.BLUE,"peer":client.get_unique_id(),"slot":0}])
	t("reset net: peers connected",machines[0].api.get_peers().size()==1)
	await wait_phase(A,"round",6);await wait_phase(B,"round",6);await frames(20)
	print("RESET_PHASES ",A.phase," / ",B.phase)
	if not A.live.has(1) or not B.live.has(1):
		t("reset net: both players spawned",false)
		for m in machines:m.game.set_physics_process(false);m.game.end_match();m.api.multiplayer_peer.close();m.holder.queue_free()
		await frames(3);return
	var host_id: int=A.live[0];var client_id: int=A.live[1];var origin: Vector2=A._round_reset_spawns[1].feet
	for machine in [A,B]:
		machine.set_physics_process(false)
		for actor in machine.climbers.values():
			actor.set_physics_process(false)
			for body in actor.bodies.values():body.freeze=true
	for machine in [A,B]:
		var delta: Vector3=machine.climbers[host_id].bodies.hand_l.global_position-machine.climbers[client_id].bodies.hand_l.global_position
		for body in machine.climbers[client_id].bodies.values():body.global_position+=delta;Climber.sync_server(body)
	A.climbers[host_id].attach(0,A.climbers[client_id].bodies.hand_l)
	B.climbers[client_id].attach(0,B.climbers[host_id].bodies.hand_l)
	await frames(12)
	t("reciprocal net: both owner grips survive notifications",A.climbers[host_id].limbs[0].grab_climber!=null and B.climbers[client_id].limbs[0].grab_climber!=null)
	t("reciprocal net: visual anchors reach the other owner",A.climbers[client_id].visual_grips.has(0) and B.climbers[host_id].visual_grips.has(0))
	B.request_round_reset(host_id);await frames(15)
	t("reset net: cannot reset another owner",A.live[0]==host_id)
	B.request_round_reset(client_id);await frames(25)
	t("reset net: client reset replicated by host",A.live[1]!=client_id and A.live[1]==B.live[1])
	t("reset net: original round location preserved",A._round_reset_spawns[1].feet==origin and B._round_reset_spawns[1].feet==origin)
	var fresh: int=A.live[1]
	B.request_round_reset(client_id);B.request_round_reset(fresh);await frames(15)
	t("reset net: stale and rapid duplicate requests rejected",A.live[1]==fresh)
	for m in machines:
		m.game.set_physics_process(false)
		m.game.end_match()
	await frames(3)
	for m in machines:
		m.api.multiplayer_peer.close();m.holder.queue_free()
	await frames(3)

func _run_resetvisual() -> void:
	var backdrop:=Control.new();add_child(backdrop);backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for i in 3:
		var panel:=ColorRect.new();panel.color=[Color.RED,Color.GREEN,Color.BLUE][i];panel.position=Vector2(get_viewport().get_visible_rect().size.x*i/3,0);panel.size=Vector2(get_viewport().get_visible_rect().size.x/3,get_viewport().get_visible_rect().size.y);backdrop.add_child(panel)
	var overlay=preload("res://ui/reset_overlay.gd").new();add_child(overlay)
	for value in [0.01,1.5,2.99,0.0]:
		overlay.show_progress(value,maxi(1,ceili(3-value)))
		await frames(2);await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("C:/Users/growi/AppData/Local/Temp/topdog-reset-%d.png"%roundi(value*100))
	overlay.queue_free();backdrop.queue_free();await frames(2)

func _run_grapplerefine() -> void:
	var a:=spawn(Vector2(-1,4));var b:=spawn(Vector2(1,4))
	for c in [a,b]:
		c.set_physics_process(false);c.release_all()
		for body: RigidBody3D in c.bodies.values():body.freeze=true
	a.attach(1,b.bodies.hand_l);b.attach(0,a.bodies.hand_r)
	t("reciprocal: both hands latch simultaneously",a.limbs[1].grab_climber==b and b.limbs[0].grab_climber==a)
	a.attach(0,b.bodies.arm_l_lo);a.release(1)
	t("reciprocal: releasing one grip retains incoming holder",a in b.held_by and b._limb_has_incoming_grip(b.limbs[0]))
	var before: Transform3D=a.bodies.hand_l.global_transform
	var mesh:=MeshInstance3D.new();mesh.mesh=BoxMesh.new();a.bodies.hand_l.add_child(mesh)
	a.presentation.wraps["hand_l"]=mesh
	a.limbs[0].contact_offset+=Vector3(.1,0,0)
	a.presentation.draw(1.0/60)
	t("presentation: grip closes visible contact without moving physics",mesh.position.length()>.05 and a.bodies.hand_l.global_transform==before)
	var visual_gap: Vector3=b.bodies.arm_l_lo.to_global(a.limbs[0].contact_offset)-a.bodies.hand_l.to_global(a.limbs[0].end_offset)
	t("presentation: visual closure matches latch separation",(a.bodies.hand_l.global_basis*mesh.position).is_equal_approx(visual_gap.limit_length(Feel.get_k("grapple_visual_reach")*a.body_scale)))
	a.release_all();a.reset_charge=1;a.presentation.draw(.1)
	t("reset shake: changes mesh only",mesh.position.length()>0 and a.bodies.hand_l.global_transform==before)
	a.reset_charge=0;a.presentation.draw(.1)
	t("reset shake: cancel restores mesh immediately",mesh.transform==Transform3D.IDENTITY)
	var show=preload("res://climber/grip_presentation.gd")
	t("reset shake: strength rises with charge",show.shake_offset(.9,.37).length()>show.shake_offset(.2,.37).length())
	a.remove();b.remove();await frames(2)

func _run_thrownbodyhit() -> void:
	var victim:=spawn(Vector2(0,5));victim.set_physics_process(false);victim._free_joints();victim.release_all()
	for name in victim.bodies:
		var piece: RigidBody3D=victim.bodies[name];piece.freeze=true;piece.collision_layer=0;piece.collision_mask=0
	var target: RigidBody3D=victim.bodies.chest
	target.global_transform=Transform3D(Basis.IDENTITY,Vector3(0,6,0));target.collision_layer=Climber.LAYER_LIVE;target.collision_mask=Climber.LAYER_PROP;Climber.sync_server(target)
	var chair=preload("res://game/arena_chair.gd").new();chair.setup(false,Vector2i(9,12));world.add_child(chair)
	chair.in_bubble=false;chair.freeze=false;chair.gravity_scale=0;chair.thrower=999
	chair.global_transform=Transform3D(Basis.IDENTITY,Vector3(-1.3,6,0));Climber.sync_server(chair)
	chair.linear_velocity=Vector3(6,0,0);chair.incoming_linear=chair.linear_velocity;chair.previous=chair.global_transform
	var found: Dictionary={};var physical:=false
	for tick in 100:
		await frames(1)
		physical=physical or not chair.pending_body_hits.is_empty()
		var hits: Dictionary=chair.sweep_hits(1.0/120,999) if not chair.pending_body_hits.is_empty() else {}
		chair.previous=chair.global_transform
		if hits.has(victim.climber_id) and found.is_empty():found=hits[victim.climber_id];print("THROWN_FIRST ",found)
	t("thrown chair: real collision produces body hit",not found.is_empty())
	t("thrown chair: incoming collision captured before speed is lost",physical)
	if not found.is_empty():
		t("thrown chair: impulse follows incoming throw",found.impulse.x>0 and found.piece=="chest")
		var g:=GameScript.new();add_child(g)
		target.freeze=false;target.gravity_scale=0;target.linear_velocity=Vector3.ZERO
		g._chair_impact(victim,found.piece,found.offset,found.impulse);await frames(1)
		t("thrown chair: body moves without knockout",target.linear_velocity.x>0 and victim.knockout_left<=0)
		g.queue_free()
	victim.remove();chair.queue_free();await frames(2)

func _run_airchair() -> void:
	var carrier := spawn(Vector2(-4, 10))
	carrier.make_puppet()
	var rival := spawn(Vector2(4, 10))
	rival.driver.set_limb(0, true)
	var chair := preload("res://game/arena_chair.gd").new()
	chair.setup(false, Vector2i(9,12))
	world.add_child(chair)
	var hand: RigidBody3D = carrier.bodies.hand_r
	var centre := hand.global_position + Vector3.RIGHT * 0.48
	chair.global_transform = Transform3D(Basis(Vector3.BACK, PI/2), centre)
	chair.pick_up(carrier, 1)
	var shift: Vector3 = centre + Vector3(0.24, 0.25 + rival.limbs[0].end_r, 0) - rival.bodies.hand_l.global_position
	for body: RigidBody3D in rival.bodies.values():
		body.global_position += shift
		Climber.sync_server(body)
	var start := rival.centre_of_mass().y
	t("chair: second player reaches the same airborne chair", chair.can_reach(rival, 0))
	await seconds(1.0)
	var fallen := start - rival.centre_of_mass().y
	t("chair: a remote grip cannot suspend the other player", fallen > 1.0, fallen)
	chair.clear_grip()


func _run_matchfeedback() -> void:
	var g := make_game("delmar", 2, 60, "plaza")
	await wait_phase(g, "round")
	var main = load("res://game/main.gd").new()
	main.game = g
	main.cam = Camera3D.new()
	add_child(main.cam)
	main.line_bar = MeshInstance3D.new()
	add_child(main.line_bar)
	main.screen = "hud"
	var mine: Climber = g.climbers[g.live[0]]
	mine.local_slot = 0
	var other: Climber = g.climbers[g.live[1]]
	other.owner_peer = 2
	main._tick_camera(1.0)
	var shared_target: Vector3 = main._cam_target
	var original_line := g.line
	g.line += 30.0
	main._tick_camera(1.0)
	t("Del Mar: moving the buoy cannot pan or zoom Players view", main._cam_target.is_equal_approx(shared_target))
	g.line = original_line
	var slots := Players.slots
	var old_input := Net.steam_input
	var old_focus := Players.focused
	Players.focused = true
	Players.slots = [{"device":3000}]
	var steam := preload("res://core/steam_input.gd").new()
	Net.steam_input = steam
	steam.devices[3000] = {"buttons":{"zoom":true}}
	main._tick_camera_controls()
	t("camera: Steam full LT enters personal", main._camera_mode == 1)
	steam.devices[3000].buttons = {"camera_players":true}
	main._tick_camera_controls()
	t("camera: easing off LT does not advance twice", main._camera_mode == 1)
	Players.slots = slots
	Net.steam_input = old_input
	Players.focused = old_focus
	steam.free()
	main._set_camera_mode(1)
	main._tick_camera(1.0)
	t("Del Mar: personal view centers on climber", absf(main._cam_target.x - mine.centre_of_mass().x) < 0.1, main._cam_target)
	# Also exercise the second roster position with a remote climber first.
	mine.owner_peer = 2
	other.owner_peer = g.me()
	other.local_slot = 0
	main._tick_camera(1.0)
	t("Del Mar: second player follows their own climber", absf(main._cam_target.x - other.centre_of_mass().x) < 0.1)
	var loot := preload("res://game/cosmetic_pinata.gd").new()
	loot.contact_enabled = false
	loot.position = Vector3(other.centre_of_mass().x + 12, 6, 0)
	g.world.add_child(loot)
	g.pinata_director.current = loot
	main._set_camera_mode(2)
	main._tick_camera(1.0)
	t("Del Mar: loot framing follows the player and pinata", absf(main._cam_target.x - other.centre_of_mass().x - 6.5) < 0.1)
	var notices := preload("res://ui/pinata_reward_notice.gd").new()
	add_child(notices)
	g.xp_achievement.connect(notices.enqueue_xp)
	g.match_over.connect(notices.clear_xp.unbind(1))
	notices.enqueue("Test", 1)
	notices.enqueue_xp("Climb", 5)
	notices._process(0.1)
	g._rpc_over({"winner":0,"xp":{0:{"rows":{"VICTORY":10}}}})
	g._rpc_xp_notice(0, "Late", 10)
	t("results: only loot remains after late XP", notices.active.size() == 1 and notices.active[0].kind == "loot")
	notices.queue_free()
	main.cam.queue_free()
	main.line_bar.queue_free()
	main.free()
	g.end_match()
	g.queue_free()
	await frames(2)
