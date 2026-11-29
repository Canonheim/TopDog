extends Node
## THE GRAPPLE BENCH (Parker 11-28: "you can end up locking limbs with segments getting squished in
## between 2 separate climbers ... it just feels super wrong ... make it so it doesn't shake like crazy
## ... push people if you get momentum ... scrape them off the tower").
##
## Scripted two-climber scenes, each measured, each run two ways:
##   local   both climbers simulated here (the practice partner, two pads on one machine);
##   online  TWO MACHINES IN ONE PROCESS: machine 1's world stands at x = 0 and machine 2's at
##           x = DX. Each owns one live climber and shows the other's as a puppet, fed that
##           climber's pose the way the game streams it (a sample every STREAM_EVERY ticks,
##           played back DELAY ticks behind), with the grab pulls carried across as game.gd does.
##
## Run (headless, always with a timeout):
##   Godot_console.exe --headless --path . res://tests/grapple_bench.tscn -- [--only=NAME] [--feel=key:value]
## Lines: "BENCH <scene> <local|online> key=value ..." then PASS/FAIL and "RESULT fails=N".
const ClimberScript := preload("res://climber/climber.gd")
const Drivers := preload("res://climber/drivers.gd")
const Layout := preload("res://climber/body_layout.gd")

const DX := 40.0  # machine 2's world
const STREAM_EVERY := 4  # ticks between pose samples (30 a second at 120)
const DELAY := 14  # ticks a puppet plays behind its owner (the game's 0.1 s and a little network)
const LAT := 3  # ticks a pull sample takes to cross
const DT := 1.0 / 120.0

var world: Node3D
var fails := 0
var tick := 0
var _next_id := 1
var links: Array = []  # {owner, ghost, shift, buf}
var owner_of := {}  # ghost -> owner
var ghost_of := {}  # owner -> ghost
var _mail: Array = []  # [deliver_tick, target, key, sample or null]
var _gripping := {}  # key -> target, the grips told across
var meters: Array = []


func t(label: String, ok: bool, extra = "") -> void:
	print(("PASS  " if ok else "FAIL  ") + label + ("" if str(extra) == "" else "  [%s]" % str(extra)))
	if not ok:
		fails += 1


func _ready() -> void:
	get_tree().create_timer(280.0 * Engine.time_scale).timeout.connect(func(): print("TIMEOUT"); get_tree().quit(1))
	Game.grow_spawns = false
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.get_slice("=", 1)
		elif a == "--say":
			Climber.soft_debug = true
		elif a.begins_with("--feel="):
			var kv := a.get_slice("=", 1).split(":")
			Feel.set_k(kv[0], float(kv[1]))
			print("FEEL ", kv[0], " = ", Feel.get_k(kv[0]))
	world = Node3D.new()
	add_child(world)
	for scene in ["solo", "interlock", "pin", "scrum", "check", "scrape", "tug", "hang", "stand", "eight"]:
		if only != "" and scene != only:
			continue
		for online in [false, true]:
			if scene == "eight" and online:
				continue
			await call("_scene_" + scene, online)
			await _clear()
	print("RESULT fails=", fails)
	get_tree().quit(mini(fails, 100))


# ================================================================ the rig

func frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame
		_net_step()
		for m: Meter in meters:
			m.sample()


func _clear() -> void:
	meters.clear()
	links.clear()
	owner_of.clear()
	ghost_of.clear()
	_mail.clear()
	_gripping.clear()
	for c in get_children():
		if c is Climber:
			c.remove()
	for c in world.get_children():
		c.queue_free()
	for i in 3:
		await get_tree().physics_frame


func box(centre: Vector2, half: Vector2, both := true) -> Array:
	var out: Array = []
	for w in (2 if both else 1):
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
		sb.position = Vector3(centre.x + DX * w, centre.y, 0)
		world.add_child(sb)
		Climber.sync_server(sb)
		out.append(sb)
	return out


func spawn(feet: Vector2) -> Climber:
	var c: Climber = ClimberScript.new()
	c.climber_id = _next_id
	_next_id += 1
	add_child(c)
	c.build(feet, world, null)
	c.driver = Drivers.ScriptDriver.new()
	return c


## Two climbers, a (machine 1) and b (machine 2). Local: both stand in world 1. Online: b stands in
## world 2 with a's puppet beside it, and b's puppet stands in world 1. Returns [a, b]; pose them
## with the helpers below BEFORE the first tick (the puppets copy the pose at once).
func pair(feet_a: Vector2, feet_b: Vector2, online: bool) -> Array:
	var a := spawn(feet_a)
	var b := spawn(feet_b + Vector2(DX if online else 0.0, 0.0))
	b.set_meta("feet", feet_b + Vector2(DX if online else 0.0, 0.0))
	a.set_meta("feet", feet_a)
	if online:
		for pr in [[a, DX], [b, -DX]]:
			var o: Climber = pr[0]
			var g := spawn((o.get_meta("feet") as Vector2) + Vector2(pr[1], 0.0))
			g.driver = Drivers.NullDriver.new()
			g.make_puppet()
			g.owner_peer = 2
			links.append({"owner": o, "ghost": g, "shift": float(pr[1]), "buf": []})
			owner_of[g] = o
			ghost_of[o] = g
	return [a, b]


## A climber thrown through the air for a test: no weight (so the speed it is thrown at is the speed
## it arrives at) and nothing of it sticks on the way. Call every tick of the flight.
func fly(c: Climber) -> void:
	for body: RigidBody3D in c.bodies.values():
		body.gravity_scale = 0.0
	for l in c.limbs:
		l.regrip = 0.5


## Call once the owners are posed: the puppets take the same pose.
func sync_ghosts() -> void:
	for L: Dictionary in links:
		var p: PackedFloat32Array = (L.owner as Climber).pose()
		for k in range(0, p.size(), 3):
			p[k] += float(L.shift)
		(L.ghost as Climber).apply_pose(p)
		for body in (L.ghost as Climber).bodies.values():
			Climber.sync_server(body)
		L.buf = [[tick, p, false]]


## The pose stream and the pulls, one tick.
func _net_step() -> void:
	tick += 1
	for L: Dictionary in links:
		var o: Climber = L.owner
		var g: Climber = L.ghost
		if not is_instance_valid(o) or not is_instance_valid(g):
			continue
		var buf: Array = L.buf
		if tick % STREAM_EVERY == 0:
			var p := o.pose()
			for k in range(0, p.size(), 3):
				p[k] += float(L.shift)
			buf.append([tick, p, o.touches_solid()])
			while buf.size() > 60:
				buf.pop_front()
		if buf.is_empty():
			continue
		var at := tick - DELAY
		var sa: Array = buf[0]
		var sb: Array = buf[-1]
		for i in range(buf.size() - 1):
			if int(buf[i][0]) <= at and int(buf[i + 1][0]) >= at:
				sa = buf[i]
				sb = buf[i + 1]
				break
		if at >= int(buf[-1][0]):
			sa = buf[-1]
		var span := float(int(sb[0]) - int(sa[0]))
		var f := 0.0 if span <= 0.0 else clampf(float(at - int(sa[0])) / span, 0.0, 1.0)
		g.apply_pose(Game._lerp_pose(sa[1], sb[1], f))
		g.puppet_on_support = bool(sa[2])
	if links.is_empty():
		return
	# The grab pulls (game.gd: _rpc_grabbed, _rpc_pull, _refresh_remote_pulls).
	if tick % STREAM_EVERY == 0:
		for L: Dictionary in links:
			var o: Climber = L.owner
			if not is_instance_valid(o):
				continue
			for i in o.limbs.size():
				var l: Dictionary = o.limbs[i]
				var key := Vector2i(o.climber_id, i)
				var target: Climber = owner_of.get(l.grab_climber) if is_instance_valid(l.grab_climber) else null
				if target != null:
					var cap := Feel.get_k("pull_cap") * target.total_mass * 9.8
					_mail.append([tick + LAT, target, key, {"piece": l.grab_piece, "offset": l.contact_offset, "force": (l.contact_force as Vector3).limit_length(cap), "supported": o.grounded_locally(), "directly_supported": o.touches_solid(), "tick": tick + LAT}])
					_gripping[key] = target
				elif _gripping.has(key):
					_mail.append([tick + LAT, _gripping[key], key, null])
					_gripping.erase(key)
	var k := 0
	while k < _mail.size():
		var m: Array = _mail[k]
		if int(m[0]) > tick:
			k += 1
			continue
		_mail.remove_at(k)
		var target: Climber = m[1]
		if not is_instance_valid(target) or target.state != Climber.State.LIVE:
			continue
		var source: Climber = null
		for L: Dictionary in links:
			if (L.owner as Climber).climber_id == (m[2] as Vector2i).x:
				source = L.ghost
		if m[3] == null:
			target.remote_pulls.erase(m[2])
			if source != null:
				source.remote_grip_targets.erase((m[2] as Vector2i).y)
		else:
			target.remote_pulls[m[2]] = m[3]
			if source != null:
				source.remote_grip_targets[(m[2] as Vector2i).y] = target
	for L: Dictionary in links:
		var o: Climber = L.owner
		if not is_instance_valid(o):
			continue
		o.remote_support = false
		for key in o.remote_pulls.keys():
			var s: Dictionary = o.remote_pulls[key]
			if tick - int(s.tick) > 30:
				o.remote_pulls.erase(key)
			else:
				o.remote_support = o.remote_support or bool(s.supported)
		o.remote_grabbed = o.remote_pulls.size()


## What a (machine 1) sees of b: b itself, or b's puppet.
func seen(c: Climber) -> Climber:
	return ghost_of.get(c, c)


# ---------------------------------------------------------------- posing (before the first tick)

func _anchor(c: Climber, joint: String) -> Vector2:
	var feet: Vector2 = c.get_meta("feet")
	return feet + ((Layout.JOINTS[joint].at as Vector2) + Layout.shift(joint)) * c.body_scale


## Turn `pieces` about `joint` by deg (counter-clockwise), as one rigid part.
func turn(c: Climber, joint: String, pieces: Array, deg: float, about = null) -> void:
	var at: Vector2 = about if about != null else _anchor(c, joint)
	var rot := Transform2D(deg_to_rad(deg), Vector2.ZERO)
	for pname in pieces:
		var b: RigidBody3D = c.bodies[pname]
		var p := Climber.pos2(b)
		var to := at + rot * (p - at)
		b.global_transform = Transform3D(Basis(Vector3.BACK, Climber.angle_of(b) + deg_to_rad(deg)), Vector3(to.x, to.y, 0.0))
		Climber.sync_server(b)


## Point a whole arm at `deg` from straight out along +x (arm_r) or -x (arm_l): 0 is the T-pose.
func arm(c: Climber, side: String, deg: float) -> void:
	turn(c, "shoulder_" + side, ["arm_%s_up" % side, "arm_%s_lo" % side, "hand_" + side], deg)


func shove(c: Climber, v: Vector2) -> void:
	for b: RigidBody3D in c.bodies.values():
		b.linear_velocity = Vector3(v.x, v.y, 0.0)


func com_v(c: Climber) -> Vector2:
	var acc := Vector3.ZERO
	for b: RigidBody3D in c.bodies.values():
		acc += b.linear_velocity * b.mass
	acc /= maxf(c.total_mass, 0.001)
	return Vector2(acc.x, acc.y)


func welds(c: Climber) -> int:
	var n := 0
	for l in c.limbs:
		if l.grab_other != null and (l.grab as RID).is_valid():
			n += 1
	return n


## SHAKE: how violently a climber's pieces are being thrown about. The limb being STEERED is left
## out (alone, with nobody to wrestle, a steered hand already reads 200 reversals a second: its wrist
## is free and its drive hunts; the drawn wrist hides it, and that is not this bench's business).
##   accel  the mean piece acceleration, mass-weighted (m/s2): a body at rest or moving smoothly is near 0
##   flips  velocity reversals a second, summed over the pieces (a piece going back and forth at over
##          FLIP_SPEED both ways): the "shaking like crazy"
##   buzz   the reversals that come within BUZZ_TICKS of the one before (a twelfth of a second): the
##          real shake. A limb swung there and back reverses too, but not that fast.
##   core   the reversals of the head, chest, navel and pelvis alone
##   peak   the fastest any piece went (m/s), and spin the fastest any turned (rad/s)
class Meter:
	const FLIP_SPEED := 0.6
	const BUZZ_TICKS := 8  # two reversals this close together are a BUZZ: shaking, not swinging
	const CORE := ["head", "chest", "navel", "pelvis"]
	var c: Climber
	var prev := {}
	var last_dir := {}
	var acc := 0.0
	var flips := 0
	var core_flips := 0
	var peak := 0.0
	var spin := 0.0
	var n := 0
	var by_piece := {}
	var last_flip := {}
	var buzz := 0
	var shove_peak := 0.0
	var grabs := 0
	var knocks := 0

	func _init(climber: Climber) -> void:
		c = climber
		c.grab_made.connect(func(_c, _i, other): grabs += 1 if Climber.climber_of(other) != null else 0)
		if c.has_signal("shoved"):
			c.connect("shoved", func(_c, _s, _l): knocks += 1)

	func sample() -> void:
		if not is_instance_valid(c) or c.removed:
			return
		n += 1
		if "_shove" in c:
			shove_peak = maxf(shove_peak, float(c.get("_shove")))
		var steered := {}
		for l in c.limbs:
			if l.held:
				for pname in [l.def.up, l.def.lo, l.def.end]:
					steered[pname] = true
		for pname in c.bodies:
			var b: RigidBody3D = c.bodies[pname]
			var v := b.linear_velocity
			if steered.has(pname):
				prev.erase(pname)
				continue
			if prev.has(pname):
				acc += (v - (prev[pname] as Vector3)).length() * b.mass
			prev[pname] = v
			peak = maxf(peak, v.length())
			spin = maxf(spin, absf(b.angular_velocity.z))
			for axis in 2:
				var comp := v.x if axis == 0 else v.y
				if absf(comp) < FLIP_SPEED:
					continue
				var key := "%s%d" % [pname, axis]
				var dir := signf(comp)
				if last_dir.has(key) and float(last_dir[key]) != dir:
					flips += 1
					if n - int(last_flip.get(key, -1000)) <= BUZZ_TICKS:
						buzz += 1
						by_piece[pname] = int(by_piece.get(pname, 0)) + 1
					last_flip[key] = n
					if pname in CORE:
						core_flips += 1
				last_dir[key] = dir

	func accel() -> float:
		return acc / maxf(1.0, float(n)) / maxf(c.total_mass, 0.001) * 120.0

	func flip_rate() -> float:
		return float(flips) / maxf(1.0, float(n)) * 120.0

	func buzz_rate() -> float:
		return float(buzz) / maxf(1.0, float(n)) * 120.0

	func core_rate() -> float:
		return float(core_flips) / maxf(1.0, float(n)) * 120.0

	func line() -> String:
		var names := by_piece.keys()
		names.sort_custom(func(x, y): return int(by_piece[x]) > int(by_piece[y]))
		var worst := ""
		for k in mini(3, names.size()):
			worst += " %s:%d" % [names[k], by_piece[names[k]]]
		return "accel=%.1f buzz=%.1f/s flips=%.1f/s core=%.1f/s peak=%.1f spin=%.1f grabs=%d knocks=%d shove=%.2f worst[%s ]" % [accel(), buzz_rate(), flip_rate(), core_rate(), peak, spin, grabs, knocks, shove_peak, worst]

	## Calm, for a climber NOT steering (one being held, leaned on, stood beside).
	func calm() -> bool:
		return buzz_rate() < 3.0 and core_rate() < 6.0 and peak < 12.0

	## For the one steering: its own swinging about reads up to core 5, flips 10 alone (solo).
	func steady() -> bool:
		return buzz_rate() < 12.0 and peak < 18.0


func meter(c: Climber) -> Meter:
	var m := Meter.new(c)
	meters.append(m)
	return m


func mode_name(online: bool) -> String:
	return "online" if online else "local"


# ================================================================ the scenes

## ALONE: one climber steering an arm about, by a point (the mouse) and by a direction (a stick).
## The bench's own noise floor: what the meter reads with nobody to wrestle.
func _scene_solo(online: bool) -> void:
	if online:
		return
	for kind in ["point", "stick", "point_far"]:
		box(Vector2(0, -0.5), Vector2(12, 0.5), false)
		var a := spawn(Vector2(0, 0))
		a.set_meta("feet", Vector2(0, 0))
		arm(a, "l", 80.0)
		arm(a, "r", -33.0)
		await frames(40)
		var ma := meter(a)
		for rep in 6:
			var hi := rep % 2 == 0
			if kind == "point":
				a.driver.point_limb(1, true, Vector2(0.7, 1.5) if hi else Vector2(0.5, 0.9))
			elif kind == "point_far":
				a.driver.point_limb(1, true, Vector2(2.5, 2.5) if hi else Vector2(2.0, -0.5))
			else:
				a.driver.set_limb(1, true, Vector2(0.6, 0.8) if hi else Vector2(0.8, -0.6), 1.0)
			await frames(60)
		print("BENCH solo %s | a %s" % [kind, ma.line()])
		await _clear()


## THE INTERLOCK: a's arm goes down between b's hanging arm and b's body; b clamps the arm in
## against its hip; a pulls back out. Locked = a's hand never gets home.
func _scene_interlock(online: bool) -> void:
	box(Vector2(0, -0.5), Vector2(12, 0.5))
	var ab := pair(Vector2(-0.55, 0), Vector2(0.55, 0), online)
	var a: Climber = ab[0]
	var b: Climber = ab[1]
	arm(a, "l", 80.0)  # a's far arm hangs out of the way
	arm(a, "r", -33.0)  # a's near arm down into the gap
	arm(b, "l", 75.0)  # b's near arm hangs beside its body
	arm(b, "r", -80.0)
	sync_ghosts()
	await frames(40)  # feet weld, everything settles
	var ma := meter(a)
	var mb := meter(b)
	var bx := DX if online else 0.0
	# b clamps: its near hand to its own hip.
	b.driver.point_limb(0, true, Vector2(0.50 + bx, 0.80))
	# a pushes in deeper for a moment, then pulls out and away.
	a.driver.point_limb(1, true, Vector2(0.45, 0.95))
	await frames(120)
	var home := Vector2(-0.95, 1.25)
	a.driver.point_limb(1, true, home)
	var freed := -1
	for i in 360:
		await frames(1)
		if freed < 0 and a.limb_end(1).distance_to(home) < 0.2:
			freed = i
	print("BENCH interlock %s freed_ticks=%d hand_off_home=%.2f | a %s | b %s" % [mode_name(online), freed, a.limb_end(1).distance_to(home), ma.line(), mb.line()])
	t("interlock %s: the arm comes back out" % mode_name(online), freed >= 0, freed)
	t("interlock %s: nobody shakes" % mode_name(online), ma.steady() and mb.calm())


## THE PIN: b stands with a wall at its back; a leans its arm into b's chest. On b's machine the
## arm is a puppet's. Nobody may shake.
func _scene_pin(online: bool) -> void:
	box(Vector2(0, -0.5), Vector2(12, 0.5))
	box(Vector2(1.33, 1.5), Vector2(0.3, 1.5))  # the wall, at b's back
	var ab := pair(Vector2(-0.45, 0), Vector2(0.72, 0), online)
	var a: Climber = ab[0]
	var b: Climber = ab[1]
	arm(a, "l", 80.0)
	arm(a, "r", -70.0)
	arm(b, "l", 80.0)
	arm(b, "r", -80.0)
	sync_ghosts()
	await frames(40)
	var ma := meter(a)
	var mb := meter(b)
	# a drives its hand through b's chest toward the wall, hard, then keeps leaning.
	a.driver.point_limb(1, true, Vector2(1.2, 1.3))
	await frames(360)
	a.driver.point_limb(1, true, Vector2(1.2, 0.9))
	await frames(240)
	print("BENCH pin %s | a %s | b %s" % [mode_name(online), ma.line(), mb.line()])
	t("pin %s: nobody shakes" % mode_name(online), ma.steady() and mb.calm())
	t("pin %s: bodies stay whole" % mode_name(online), _whole(a) and _whole(b))


## THE BODY-CHECK: a flies into b, who stands on its two welded feet. How much of a's speed does b
## take, and from what speed do b's feet come off?
func _scene_check(online: bool) -> void:
	for speed in [1.5, 2.5, 3.5, 5.0, 7.0]:
		box(Vector2(0, -0.5), Vector2(12, 0.5))
		var ab := pair(Vector2(-1.9, 0.3), Vector2(0.6, 0), online)
		var a: Climber = ab[0]
		var b: Climber = ab[1]
		for c: Climber in ab:
			arm(c, "l", 80.0)
			arm(c, "r", -80.0)
		sync_ghosts()
		a.set_physics_process(false)  # (it hangs in the air till it is thrown)
		for body: RigidBody3D in a.bodies.values():
			body.gravity_scale = 0.0
		await frames(40)
		a.set_physics_process(true)
		var mb := meter(b)
		shove(a, Vector2(speed, 0.0))
		var b_peak := 0.0
		var b_start := b.centre_of_mass()
		var off_at := -1
		for i in 180:
			await frames(1)
			if mb.shove_peak <= 0.0:
				fly(a)
			b_peak = maxf(b_peak, com_v(b).x)
			if off_at < 0 and welds(b) == 0:
				off_at = i
		var moved := b.centre_of_mass().x - b_start.x
		print("BENCH check %s speed=%.1f b_peak_vx=%.2f b_moved=%.2f b_welds=%d knocked_off_at=%d a_vx=%.2f | b %s" % [mode_name(online), speed, b_peak, moved, welds(b), off_at, com_v(a).x, mb.line()])
		if speed <= 1.5:
			t("check %s %.1f m/s: a nudge leaves b standing" % [mode_name(online), speed], off_at < 0 and mb.knocks == 0)
		if speed >= 5.0:
			t("check %s %.1f m/s: a hard hit carries b away" % [mode_name(online), speed], off_at >= 0 and (moved > 0.6 or b_peak > speed * 0.35), "moved %.2f peak %.2f" % [moved, b_peak])
		t("check %s %.1f m/s: bodies stay whole" % [mode_name(online), speed], _whole(a) and _whole(b))
		await _clear()


## THE SCRAPE: b hangs on a wall by both hands; a comes down the wall onto it from a fat jump.
func _scene_scrape(online: bool) -> void:
	for speed in [1.5, 3.0, 5.0, 6.5]:
		var walls := box(Vector2(1.0, 4.0), Vector2(0.5, 4.0))
		var ab := pair(Vector2(-0.1, 4.6), Vector2(0.0, 2.0), online)
		var a: Climber = ab[0]
		var b: Climber = ab[1]
		arm(a, "l", 80.0)
		arm(a, "r", -80.0)
		arm(b, "l", -60.0)
		arm(b, "r", 40.0)
		sync_ghosts()
		# b's hands on the wall (its own machine's wall).
		var wall: StaticBody3D = walls[1 if online else 0]
		for i in 2:
			var end: RigidBody3D = b.bodies[b.limbs[i].def.end]
			end.global_position = Vector3(0.43 + (DX if online else 0.0), 3.45 - 0.5 * i, 0.0)
			Climber.sync_server(end)
			b.attach(i, wall)
		for body: RigidBody3D in a.bodies.values():
			body.gravity_scale = 0.0
		a.set_physics_process(false)
		await frames(60)
		a.set_physics_process(true)
		var before := welds(b)
		var mb := meter(b)
		shove(a, Vector2(0.0, -speed))
		var off_at := -1
		var b_start := b.centre_of_mass()
		var trace: bool = "--trace" in OS.get_cmdline_user_args() and speed == 6.0
		for i in 240:
			await frames(1)
			if mb.shove_peak <= 0.0:
				fly(a)
			if off_at < 0 and welds(b) == 0:
				off_at = i
			if trace and i < 110 and i % 2 == 0:
				var att: Climber = seen(a) if online else a
				att._soft_refresh()
				print("  t=%d a_real_y=%.2f a_seen_y=%.2f a_seen_vy=%.2f b_head_y=%.2f b_hit=%.2f b_vy=%.2f welds=%d" % [i, a.bodies["pelvis"].global_position.y, att.bodies["pelvis"].global_position.y, att._soft_v[3].y, b.bodies["head"].global_position.y, b._shove, com_v(b).y, welds(b)])
		var fell := b_start.y - b.centre_of_mass().y
		print("BENCH scrape %s speed=%.1f welds_before=%d welds_after=%d knocked_off_at=%d b_fell=%.2f | b %s" % [mode_name(online), speed, before, welds(b), off_at, fell, mb.line()])
		if speed >= 6.5:
			t("scrape %s %.1f m/s: a fat jump takes b off the wall" % [mode_name(online), speed], off_at >= 0 and fell > 0.8, "off_at %d fell %.2f" % [off_at, fell])
		elif speed <= 1.5:
			t("scrape %s %.1f m/s: a soft bump leaves b hanging" % [mode_name(online), speed], mb.knocks == 0 and fell < 0.3)
		await _clear()


## THE TUG: a takes b's wrist and heaves it back and forth; both stand. The hold should keep, and
## neither should shake.
func _scene_tug(online: bool) -> void:
	box(Vector2(0, -0.5), Vector2(12, 0.5))
	var ab := pair(Vector2(-0.8, 0), Vector2(0.8, 0), online)
	var a: Climber = ab[0]
	var b: Climber = ab[1]
	arm(a, "l", 80.0)
	arm(b, "r", -80.0)
	arm(a, "r", -12.0)
	arm(b, "l", 12.0)
	sync_ghosts()
	await frames(40)
	var target: RigidBody3D = seen(b).bodies["arm_l_lo"]
	var hand: RigidBody3D = a.bodies["hand_r"]
	var at := target.global_position
	a.driver.point_limb(1, true, Vector2(at.x, at.y))
	await frames(90)
	a.driver.set_limb(1, false)  # let go of the button: the hand takes what it touches
	await frames(30)
	var took: bool = a.limbs[1].grab_climber == seen(b)
	var ma := meter(a)
	var mb := meter(b)
	var kept := 0
	# a heaves with its other arm planted... it has none on anything: heave by the legs' lean. Steer
	# the free arm instead: it swings the body, the held wrist follows.
	for rep in 6:
		a.driver.point_limb(0, true, Vector2(-1.6 if rep % 2 == 0 else -0.4, 1.5 if rep % 2 == 0 else 0.6))
		for i in 60:
			await frames(1)
			if a.limbs[1].grab_climber == seen(b):
				kept += 1
	a.driver.clear()
	print("BENCH tug %s took=%s kept=%d/360 hand_gap=%.2f | a %s | b %s" % [mode_name(online), took, kept, hand.global_position.distance_to(target.global_position), ma.line(), mb.line()])
	t("tug %s: the hand takes the wrist" % mode_name(online), took)
	t("tug %s: nobody shakes" % mode_name(online), ma.steady() and mb.calm())


## THE SCRUM: two climbers toe to toe, both throwing their arms into and through each other for
## six seconds. Nobody may buzz, nothing may tear, and every arm must still answer at the end.
func _scene_scrum(online: bool) -> void:
	box(Vector2(0, -0.5), Vector2(12, 0.5))
	var ab := pair(Vector2(-0.28, 0), Vector2(0.28, 0), online)
	var a: Climber = ab[0]
	var b: Climber = ab[1]
	for c: Climber in ab:
		arm(c, "l", 80.0)
		arm(c, "r", -80.0)
	sync_ghosts()
	await frames(60)
	var ma := meter(a)
	var mb := meter(b)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for rep in 15:
		for c: Climber in ab:
			var limb := rng.randi_range(0, 1)
			var into := 1.0 if c == a else -1.0
			c.driver.clear()
			c.driver.set_limb(limb, true, Vector2(into * rng.randf_range(0.2, 1.0), rng.randf_range(-0.8, 0.8)).normalized(), 1.0)
		await frames(48)
	# Arms home: each must come back to where it is pointed.
	var home_a := Climber.pos2(a.bodies["chest"]) + Vector2(-0.6, 0.3)
	var home_b := Climber.pos2(b.bodies["chest"]) + Vector2(0.6, 0.3)
	a.driver.clear()
	b.driver.clear()
	a.driver.point_limb(0, true, home_a)
	b.driver.point_limb(1, true, home_b)
	await frames(180)
	var off_a := a.limb_end(0).distance_to(home_a)
	var off_b := b.limb_end(1).distance_to(home_b)
	print("BENCH scrum %s hands_off_home=%.2f/%.2f | a %s | b %s" % [mode_name(online), off_a, off_b, ma.line(), mb.line()])
	t("scrum %s: nobody buzzes" % mode_name(online), ma.steady() and mb.steady())
	t("scrum %s: both arms still answer" % mode_name(online), off_a < 0.3 and off_b < 0.3)
	t("scrum %s: bodies stay whole" % mode_name(online), _whole(a) and _whole(b))


## THE HANG: b hangs on a wall by its hands; a takes b's shin and hangs from it with its whole
## weight. The hold should keep, a should come to rest, and b should feel a's weight (its machine
## sees a's hand dragged below the spot it holds).
func _scene_hang(online: bool) -> void:
	var walls := box(Vector2(1.0, 4.0), Vector2(0.5, 4.0))
	var ab := pair(Vector2(-0.03, 0.2), Vector2(0.0, 2.0), online)
	var a: Climber = ab[0]
	var b: Climber = ab[1]
	arm(a, "l", 80.0)
	arm(a, "r", 90.0)  # straight up
	arm(b, "l", -60.0)
	arm(b, "r", 40.0)
	sync_ghosts()
	var wall: StaticBody3D = walls[1 if online else 0]
	for i in 2:
		var end: RigidBody3D = b.bodies[b.limbs[i].def.end]
		end.global_position = Vector3(0.43 + (DX if online else 0.0), 3.45 - 0.5 * i, 0.0)
		Climber.sync_server(end)
		b.attach(i, wall)
	a.set_physics_process(false)
	for body: RigidBody3D in a.bodies.values():
		body.gravity_scale = 0.0
	await frames(60)
	# a's hand to b's shin (as a sees it), and take it.
	var shin: RigidBody3D = seen(b).bodies["leg_r_lo"]
	var hand: RigidBody3D = a.bodies["hand_r"]
	var lift := shin.global_position - hand.global_position
	for body: RigidBody3D in a.bodies.values():
		body.global_position += lift
		Climber.sync_server(body)
	a.attach(1, shin)
	a.set_physics_process(true)
	b.shove_quiet = 0.6  # (a was just PLACED there: on b's machine that reads as a body arriving fast)
	var a_start := a.centre_of_mass().y
	for body: RigidBody3D in a.bodies.values():
		body.gravity_scale = Feel.climber_gravity(true)
	var ma := meter(a)
	var mb := meter(b)
	var kept := 0
	var b_low := b.centre_of_mass().y
	var b_start := b_low
	for i in 600:
		await frames(1)
		if a.limbs[1].grab_climber == seen(b):
			kept += 1
		b_low = minf(b_low, b.centre_of_mass().y)
	var tail_a := meter(a)
	var tail_b := meter(b)
	await frames(240)
	print("BENCH hang %s kept=%d/600 b_welds=%d b_sagged=%.2f a_speed_end=%.2f | a %s | b %s | last 2 s: a acc=%.1f b acc=%.1f" % [mode_name(online), kept, welds(b), b_start - b_low, com_v(a).length(), ma.line(), mb.line(), tail_a.accel(), tail_b.accel()])
	t("hang %s: the hold keeps" % mode_name(online), kept >= 590, kept)
	t("hang %s: a hangs where it took hold" % mode_name(online), absf(a.centre_of_mass().y - a_start) < 0.6, "moved %.2f" % (a.centre_of_mass().y - a_start))
	t("hang %s: both come to rest" % mode_name(online), tail_a.accel() < 4.0 and tail_b.accel() < 4.0 and tail_a.buzz_rate() < 2.0 and tail_b.buzz_rate() < 2.0)


## STANDING CLOSE: two climbers shoulder to shoulder, overlapping a little, doing nothing. They
## should ease apart and come to rest.
func _scene_stand(online: bool) -> void:
	box(Vector2(0, -0.5), Vector2(12, 0.5))
	var ab := pair(Vector2(-0.2, 0), Vector2(0.2, 0), online)
	var a: Climber = ab[0]
	var b: Climber = ab[1]
	for c: Climber in ab:
		arm(c, "l", 80.0)
		arm(c, "r", -80.0)
	sync_ghosts()
	await frames(240)
	var ma := meter(a)
	var mb := meter(b)
	await frames(240)
	print("BENCH stand %s gap=%.2f | a %s | b %s" % [mode_name(online), b.centre_of_mass().x - (DX if online else 0.0) - a.centre_of_mass().x, ma.line(), mb.line()])
	t("stand %s: at rest after two seconds" % mode_name(online), ma.accel() < 6.0 and mb.accel() < 6.0 and ma.flip_rate() < 1.0 and mb.flip_rate() < 1.0)
	t("stand %s: bodies stay whole" % mode_name(online), _whole(a) and _whole(b))


## THE COST: eight live climbers in a heap. Physics time a tick.
func _scene_eight(_online: bool) -> void:
	box(Vector2(0, -0.5), Vector2(12, 0.5), false)
	var all: Array = []
	for i in 8:
		var c := spawn(Vector2(-1.4 + 0.4 * i, 0.0 if i % 2 == 0 else 0.9))
		c.set_meta("feet", Vector2(-1.4 + 0.4 * i, 0.0 if i % 2 == 0 else 0.9))
		all.append(c)
	await frames(60)
	var worst := 0.0
	var sum := 0.0
	var n := 0
	Climber.soft_usec = 0
	for i in 480:
		await frames(1)
		var ms := Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
		worst = maxf(worst, ms)
		sum += ms
		n += 1
	var ok := true
	for c: Climber in all:
		ok = ok and _whole(c)
	print("BENCH eight local mean_ms=%.2f worst_ms=%.2f soft_ms=%.2f" % [sum / n, worst, float(Climber.soft_usec) / 1000.0 / n])
	t("eight: bodies stay whole", ok)
	# (The whole physics tick was 4.7 to 5.3 ms here before THE SOFT BODIES, on a machine also running
	# the game; it is the touch's own share that is held to a number.)
	t("eight: the touch between eight heaped climbers costs under 2.5 ms a tick", float(Climber.soft_usec) / 1000.0 / n < 2.5, "%.2f ms" % (float(Climber.soft_usec) / 1000.0 / n))


func _whole(c: Climber) -> bool:
	for b in c.bodies.values():
		var p: Vector3 = b.global_position
		if not (is_finite(p.x) and is_finite(p.y)) or b.linear_velocity.length() > 60.0 or absf(p.z) > 0.01:
			return false
	# No joint torn: the hands within arm's reach of the chest.
	var chest: Vector2 = Climber.pos2(c.bodies["chest"])
	for pname in ["hand_l", "hand_r", "foot_l", "foot_r", "head"]:
		if Climber.pos2(c.bodies[pname]).distance_to(chest) > 1.9 * c.body_scale:
			return false
	return true
