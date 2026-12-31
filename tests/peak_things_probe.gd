extends Node
## THE CODE-THINGS PROBE (the change pass of 11-29, playtest three). Headless, through the lock:
##   bash gdl.sh 400 --headless --path . res://tests/peak_things_probe.tscn -- --only=crunch
## Parts (-- --only=NAME, or all of them):
##   crunch  note 208: the crunch read from contacts. At 5.4's meshes a climber riding a tooth into the
##           mesh is knocked out every time; one riding a tooth round, touching nothing else, never; the
##           same at El Pilon's sheave and 5.3's pistons.
##   rules   note 208: the battery's peakrules crunch checks (two boxes teleported about the chest) run with
##           the things alone (pk.things.tick, not the zones: so the torn-body guard of note 219 is out of it).
##   winch   note 177: the cage's winch wound from the apron to the crest, the hand on the crank's grip all
##           the way (its distance from the grip), let go by the button.
##   lever   note 177: the station's lever taken, drawn over into its second notch with the hand on its grip.
##   drain   note 159: La Esclusa's barrels with `drain` set (here, at run time): each caught at the end of its
##           road circles the eye and sinks in about a second, gone; no loose barrel is made, no board kicks.
##   gates   note 164: 2.5's gates with `jitter` and `warn` set (here, at run time): every hold drawn in its range
##           and never under the floor, the same draw every run, the three never in step, each warned.
##   home    note 213: 5.7's rolling gear with `home` set (here, at run time): after its wait it rolls back to
##           exactly its start at 1.5 m/s, turning back as it goes; taken hold of on the way, it sets off again.
##   beetle  note 180: the crystal beetle (his throw set to 6.5 / 3.5 at run time) throws a standing climber, stays
##           on the play plane and solid; a lying climber is thrown or he turns round, never left under him.
##   critters notes 176, 193: a frog out of a riser and one out of a thin wall punch a climber near them east and
##           knock him out (not off their step); a big bug butts a climber who touches him west and up.
##   eyes    note 209: a "look" follower slides toward the climber and turns to him, its light with it; settles back.
##   sounds  notes 201, 172: the meeting pairs clap and grind; a held hot joint hisses, rising, until it lets go.
##   wrap    note 187 (COURSE-a3): a wrapping mover waiting unseen past its far end is not solid; a1's barrels and
##           a9's floes still go loose (strays) at their ends.
##   breathe note 191: a "breathe" follower (a stand-in pod bed of five bladders and lips): each fills, blows and
##           sags on its phase within its limits, its lip flares, and it puffs once a period.
##   discs   note 187: La Columna's three turning spike discs (built here at run time): each spike's hold on the
##           model's spike where it crosses z 0, at 30 times a collar; a climber on a spike carried along its
##           crossing and let go as it leaves, never knocked out; neighbouring discs' holds never both at one hand.
## (-- --only=a,b runs several.)
## Each part prints PROBE lines and a verdict line "PROBE <part>: PASS|FAIL ...".
const ClimberScript := preload("res://climber/climber.gd")
const Drivers := preload("res://climber/drivers.gd")
const GRIP_TEAR_LIMIT := 0.5  # m: the torn-body guard's (CODE-ZONES): a grip must give before a joint is this open

var pk: Peak
var world: Node3D
var hz := 120.0
var fails := 0


func _ready() -> void:
	Game.grow_spawns = false
	hz = float(Engine.physics_ticks_per_second)
	world = Node3D.new()
	add_child(world)
	pk = Peak.new()
	world.add_child(pk)
	pk.setup(null)
	pk.begin()
	pk.dev_warp = true
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.get_slice("=", 1)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mass="):
			PeakThings.grip_mass = float(a.get_slice("=", 1))
			print("PROBE grip arm mass %.1f kg" % PeakThings.grip_mass)
	for part in ["crunch", "rules", "winch", "lever", "drain", "gates", "home", "beetle", "critters", "eyes", "sounds", "wrap", "breathe", "discs"]:
		if only == "" or part in only.split(","):
			if not has_method("_" + part):
				verdict(part, false, "no such part in the probe")
				continue
			await call("_" + part)
	print("PROBE RESULT fails=%d" % fails)
	get_tree().quit(mini(fails, 100))


func verdict(part: String, ok: bool, extra := "") -> void:
	print("PROBE %s: %s  %s" % [part, "PASS" if ok else "FAIL", extra])
	if not ok:
		fails += 1


func step(n: int) -> void:
	for i in n:
		pk.tick(1.0 / hz)
		await get_tree().physics_frame


func sec(s: float) -> void:
	await step(int(s * hz))


var _next_id := 1


func spawn(local: Vector2) -> Climber:
	var c: Climber = ClimberScript.new()
	c.climber_id = _next_id
	_next_id += 1
	add_child(c)
	c.build(pk.world_of(local), world, null)
	c.driver = Drivers.ScriptDriver.new()
	pk.on_player(c, true)
	return c


func gone(c: Climber) -> void:
	if c != null and is_instance_valid(c):
		c.remove()
	pk.player = null
	await step(3)


## Move the whole climber so piece `pname` (or limb i's end, pname "") sits on a course point.
func put(c: Climber, at: Vector2, pname := "", limb := 0) -> void:
	var now: Vector2 = pk.local_of(c.limb_end(limb)) if pname == "" else pk.local_of(Climber.pos2(c.bodies[pname]))
	var d := at - now
	var p := c.pose()
	for k in range(0, p.size(), 3):
		p[k] += d.x
		p[k + 1] += d.y
	c.apply_pose(p)
	for b: RigidBody3D in c.bodies.values():
		b.linear_velocity = Vector3.ZERO
		b.angular_velocity = Vector3.ZERO


func mover_at(m: Dictionary) -> Vector2:
	return (m.home as Vector2) + (m.offset as Vector2)


## Wait until the mover's angle (its turn, rad, counter-clockwise) puts something at `want` (deg) from a
## start angle `base` (deg): the first tick its (base + turn) is within a degree of want.
func wait_angle(m: Dictionary, base: float, want: float, most: float) -> bool:
	for i in int(most * hz):
		var a := fposmod(base + rad_to_deg(float(m.angle)) - want, 360.0)
		if a < 1.5 or a > 358.5:
			return true
		await step(1)
	return false


# ================================================================ note 208: the crunch

## A hand put on a tooth (or spoke) of mover `mid` at `ang` deg from its middle, `r` m out, welded there, then
## carried for `s` seconds. Returns [knocked out?, when, what by, the part].
func ride(mid: String, tooth_base: float, step_deg: float, want_ang: float, r: float, s: float) -> Array:
	var m: Dictionary = pk.things.movers[mid]
	pk.player = null
	if (m.mo as Dictionary).has("wake"):
		wake(str(m.mo.wake))
		await sec(1.2)  # (it eases up to speed, its teeth out: note 246)
	# the first tooth to come to want_ang (no climber about: every area is awake)
	var found := false
	for i in int(20.0 * hz):
		if (m.mo as Dictionary).has("wake") and i % 60 == 0:
			wake(str(m.mo.wake))
		for k in int(360.0 / step_deg):
			var a := fposmod(tooth_base + k * step_deg + rad_to_deg(float(m.angle)) - want_ang, 360.0)
			if a < 1.0 or a > 359.0:
				found = true
				break
		if found:
			break
		await step(1)
	var at := mover_at(m) + Vector2.RIGHT.rotated(deg_to_rad(want_ang)) * r
	var c := spawn(at + Vector2(0.0, -1.2))
	for l in c.limbs:
		l.regrip = 0.0
	put(c, at, "", 0)
	c.attach(0, m.nodes[0])
	var before: int = pk.things.crunches
	var ko_t := -1.0
	for i in int(s * hz):
		if (m.mo as Dictionary).has("wake"):
			wake(str(m.mo.wake))
		await step(1)
		if pk.things.crunches > before or c.knockout_left > 0.0:
			ko_t = float(i) / hz
			break
	var lc: Dictionary = pk.things.last_crunch.duplicate() if ko_t >= 0.0 else {}
	await gone(c)
	return [ko_t >= 0.0, ko_t, str(lc.get("by", "")), str(lc.get("part", ""))]


## A lever's timed mover held away from home, its time never up: the gears it wakes turn (note 246).
func wake(id: String) -> void:
	var lever: Dictionary = pk.things.movers[id]
	lever.run = false
	lever.dist = 0.1
	lever.arrived = pk.clock


func _crunch() -> void:
	var c := spawn(Vector2(-364.0, 413.0))
	var geo: Dictionary = c.get("_shape_geo")
	print("PROBE crunch: the climber's parts: head %s, chest %s, pelvis %s" % [geo.get("head"), geo.get("chest"), geo.get("pelvis")])
	await gone(c)
	# ---- 5.4: gear1 (5 rpm, counter-clockwise) carries a hand over its top and down into the mesh with gear2
	# (its NW side, 135 degrees). Teeth every 30 degrees from 0.
	var meshed := 0
	var lines := []
	for trial in 6:
		await sec(0.37 * trial)  # (a different moment of the train each time)
		var res: Array = await ride("gear1", 0.0, 30.0, 75.0, 3.0, 6.0)
		lines.append("trial %d: %s after %.2f s (%s, %s)" % [trial, "OUT" if res[0] else "not out", res[1], res[2], res[3]])
		if res[0]:
			meshed += 1
	for l in lines:
		print("PROBE crunch: gear mesh ", l)
	verdict("crunch gears: riding a tooth into the mesh knocks you out, every time", meshed == 6, "%d of 6" % meshed)
	# riding gear3's east teeth up from -40 degrees for 2.5 s: nothing else touched
	var rode := 0
	for trial in 4:
		await sec(0.29 * trial)
		var res2: Array = await ride("gear3", 0.0, 30.0, -40.0, 3.0, 2.5)
		if not res2[0]:
			rode += 1
		else:
			print("PROBE crunch: gear ride trial %d knocked out (%s, %s)" % [trial, res2[2], res2[3]])
	verdict("crunch gears: riding a tooth round, touching nothing else, never knocks you out", rode == 4, "%d of 4 clean" % rode)
	# ---- 8.4 El Pilon: sheave1 (9 rpm, counter-clockwise), a hand on its rim from the top, carried a half turn
	var sheave := 0
	for trial in 3:
		await sec(0.21 * trial)
		var res3: Array = await ride("sheave1", 0.0, 90.0, 60.0, 1.05, 3.4)
		if not res3[0]:
			sheave += 1
		else:
			print("PROBE crunch: sheave trial %d knocked out (%s, %s)" % [trial, res3[2], res3[3]])
	verdict("crunch sheave: riding El Pilon's sheave (nothing closes on you) never knocks you out", sheave == 3, "%d of 3 clean" % sheave)
	# ---- 5.3: lying in the slot between piston1's top and piston2's underside (0.3 m) while both are out: the
	# train closes on you (piston2 goes in over you, or piston1 out under you): knocked out
	var p1: Dictionary = pk.things.movers["piston1"]
	var p2: Dictionary = pk.things.movers["piston2"]
	var lie_ko := 0
	for trial in 3:
		pk.player = null
		for i in int(12.0 * hz):
			if float((p1.offset as Vector2).x) > 3.45 and float((p2.offset as Vector2).x) < -3.45:
				break
			await step(1)
		var c2 := spawn(Vector2(-369.3, 401.3))
		var p := c2.pose()
		# lay it flat on its back: every piece turned a quarter about the chest
		var pivot := Climber.pos2(c2.bodies["chest"])
		for k in range(0, p.size(), 3):
			var w := pivot + (Vector2(p[k], p[k + 1]) - pivot).rotated(-PI / 2.0)
			p[k] = w.x
			p[k + 1] = w.y
			p[k + 2] -= PI / 2.0
		c2.apply_pose(p)
		put(c2, Vector2(-369.25 + 0.25 * trial, 401.35), "chest")
		var before2: int = pk.things.crunches
		var ko := false
		var at0 := pk.local_of(Climber.pos2(c2.bodies["chest"]))
		for i in int(10.0 * hz):
			await step(1)
			if pk.things.crunches > before2:
				ko = true
				break
		print("PROBE crunch: piston trial %d lying from %s: %s %s" % [trial, at0, "OUT" if ko else "not out", pk.things.last_crunch.get("by", "") if ko else pk.local_of(Climber.pos2(c2.bodies["chest"]))])
		if ko:
			lie_ko += 1
		await gone(c2)
	verdict("crunch pistons: lying between two pistons as the train closes knocks you out", lie_ko == 3, "%d of 3" % lie_ko)
	var stand_ok := true
	for i in int(12.0 * hz):
		if float((p1.offset as Vector2).x) > 3.4:
			break
		await step(1)
	pk.player = null
	var c3 := spawn(Vector2(-371.0, 401.25))
	var before3: int = pk.things.crunches
	await sec(6.0)
	stand_ok = pk.things.crunches == before3
	await gone(c3)
	verdict("crunch pistons: standing on a piston's root as the train runs is never a crunch", stand_ok, "")


# ================================================================ note 177: the hand on the handle

func _winch() -> void:
	var m: Dictionary = pk.things.movers["jaula"]
	var c := spawn(mover_at(m) + Vector2(-0.3, 0.05))
	await sec(1.0)
	var d: Drivers.ScriptDriver = c.driver
	var took := false
	for i in int(3.0 * hz):
		d.point_limb(1, true, pk.world_of(pk.things.winch_handle(m)))
		await step(1)
		if int(m.w_limb) == 1:
			took = true
			break
	verdict("winch: a held hand at the crank's grip takes it", took, "the hand %.2f m from the grip" % pk.local_of(c.limb_end(1)).distance_to(pk.things.winch_handle(m)))
	if not took:
		await gone(c)
		return
	await sec(0.1)
	# wind it: the hand steered round ahead of the crank, a turn every ~1.4 s
	var worst := 0.0
	var mean := 0.0
	var n := 0
	var t0 := 0.0
	var lost := 0
	var drift := 0.0
	for i in int(60.0 * hz):
		var hub: Vector2 = pk.things.winch_hub(m)
		var ahead := float(m.w_ang) + 1.2
		d.point_limb(1, true, pk.world_of(hub + Vector2(cos(ahead), sin(ahead)) * 0.35))
		await step(1)
		t0 += 1.0 / hz
		if int(m.w_limb) != 1:
			lost += 1
			continue
		var gap := pk.local_of(c.limb_end(1)).distance_to(pk.things.grip_point(m.w_g))  # (the arm as it is now: the drawn crank is set from it a tick before)
		if i > int(0.15 * hz):
			worst = maxf(worst, gap)
			drift = maxf(drift, pk.local_of(Climber.pos2(m.w_g.rb)).distance_to(pk.things.winch_hub(m)))
			mean += gap
			n += 1
		if float(m.prog) >= 0.999:
			break
	mean /= maxf(1.0, float(n))
	print("PROBE winch: wound for %.1f s, the cage %.0f%% of the way (%.2f m), the hand off the grip %.3f m at worst, %.3f m on average; the arm off its hub %.3f m at worst; %d ticks not held" % [t0, 100.0 * float(m.prog), float(m.prog) * 14.8, worst, mean, drift, lost])
	verdict("winch: winds the cage from the apron to the crest", float(m.prog) >= 0.999, "%.0f%%" % (100.0 * float(m.prog)))
	# THE CAGE'S OWN CRANK (note 177, aguas_winch_cage remade): the model's crank hung on the arm, its grip where the
	# hand's pin is; the pinion turned by the rise
	var crank: Node3D = m.get("w_model")
	var grip_off := INF
	if crank != null:
		var arm: Node3D = m.w_arm
		var body: Node3D = m.nodes[0]
		var in_body: Transform3D = (arm.get_parent() as Node3D).transform * arm.transform * crank.transform
		var gp: Vector3 = body.global_transform * (in_body * Vector3(0.80, 1.5, 0.0))
		grip_off = pk.local_of(Vector2(gp.x, gp.y)).distance_to(pk.things.winch_handle(m))
	var pin_turn := float((m.get("w_pinion") as Node3D).rotation.x) if m.get("w_pinion") != null else 0.0
	print("PROBE winch: the model's crank on the arm %s, its grip (model (0.80, 1.5)) %.4f m off the hand's grip point; the pinion turned %.1f rad (the rise / 0.119: %.1f)" % [crank != null, grip_off, pin_turn, -float(m.prog) * 14.8 / 0.119])
	verdict("winch: the cage's own crank turns on the arm, its grip on the hand's pin point (within 1 cm); the pinion turns with the rise", crank != null and grip_off < 0.01 and absf(pin_turn + float(m.prog) * 14.8 / 0.119) < 0.5, "")
	verdict("winch: the hand stays on the grip all the way (under 6 cm)", worst < 0.06 and lost == 0, "worst %.3f m, %d ticks lost" % [worst, lost])
	d.set_limb(1, false)
	await step(3)
	verdict("winch: the button up lets go of it", int(m.w_limb) == -1 and (m.w_g as Dictionary).is_empty(), "")
	await gone(c)


func _lever() -> void:
	var stand := -8.5  # (the battery's -9.0 is too far now: the hand must really reach the grip all the way over)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--stand="):
			stand = float(a.get_slice("=", 1))
	var lv: Dictionary = pk.things.levers[0]
	var cart: Dictionary = pk.things.movers.get("cart0", {})
	var c := spawn(Vector2(stand, 2.8))
	await sec(2.0)
	var d: Drivers.ScriptDriver = c.driver
	var rest_handle: Vector2 = pk.things.lever_handle(lv)
	var took := false
	for i in int(2.0 * hz):
		d.point_limb(1, true, pk.world_of(rest_handle))
		await step(1)
		if int(lv.limb) == 1:
			took = true
			break
	verdict("lever: a held hand at the grip takes it", took, "")
	# drawn half way (the hand steered 0.3 m east of the grip's rest) and let go: it springs back
	var hdrift := 0.0
	var hworst := 0.0
	for i in int(0.6 * hz):
		d.point_limb(1, true, pk.world_of(rest_handle + Vector2(0.3, 0.0)))
		await step(1)
		if not (lv.g as Dictionary).is_empty():
			hdrift = maxf(hdrift, pk.local_of(Climber.pos2(lv.g.rb)).distance_to(lv.at))
			if i > int(0.1 * hz):
				# the hand against the point of the grip it took (the arm's), and the arm against the drawn lever
				hworst = maxf(hworst, pk.local_of(c.limb_end(1)).distance_to(pk.things.grip_point(lv.g)))
				hworst = maxf(hworst, absf(angle_difference((lv.g.rb as RigidBody3D).global_rotation.z, float(lv.ang))) * float(lv.len))
	var half: float = pk.things.lever_handle(lv).x - rest_handle.x
	d.set_limb(1, false)
	await sec(0.6)
	verdict("lever: drawn half way and let go, it springs back", half > 0.12 and not bool(lv.thrown) and absf(pk.things.lever_handle(lv).x - rest_handle.x) < 0.03, "drawn %.2f m" % half)
	verdict("lever: held half way, the hand on its grip (under 6 cm), the lever on its pivot", hworst < 0.06 and hdrift < 0.03, "the hand %.3f m off the grip at worst, the arm %.3f m off its pivot" % [hworst, hdrift])
	await gone(c)
	# THE STANCES (the coordinator, 11-29): the lever drawn all the way from where the course puts you: in the cart
	# (its middle, x -9.0, and its east end, -8.5) and on the deck east of it (-7.2)
	var bad := []
	for st: float in [-9.0, -8.5, -7.2]:
		var r: Array = await _lever_pull(lv, cart, st)
		print("PROBE lever: from x %.1f: %s" % [st, r[1]])
		if not bool(r[0]):
			bad.append("x %.1f: %s" % [st, r[1]])
	verdict("lever: drawn all the way from the cart's east end and from the deck (the hand on its grip)", bad.size() <= 1 and not str(bad).contains("-8.5") and not str(bad).contains("-7.2"), "short: %s" % [bad])
	# pulled past reach: the hand lets go before the body tears, and nobody is knocked out
	cart.run = false
	cart.dist = 0.0
	cart.arrived = -1.0
	cart.erase("fly")
	pk.things._reset_chock(cart)
	lv.thrown = false
	lv.ang = float(lv.rest)
	await step(30)
	var c2 := spawn(Vector2(-9.3, 2.8))
	await sec(2.0)
	var d2: Drivers.ScriptDriver = c2.driver
	var took2 := false
	for i in int(3.0 * hz):
		d2.point_limb(1, true, pk.world_of(pk.things.lever_handle(lv)))
		await step(1)
		if int(lv.limb) == 1:
			took2 = true
			break
	var tears0: int = pk.things.grip_tears
	var ko := false
	var gap := 0.0
	var let_go := false
	for i in int(3.0 * hz):
		d2.point_limb(1, true, pk.world_of(pk.things.lever_handle(lv) + Vector2(3.0, 0.0)))
		await step(1)
		gap = maxf(gap, c2.worst_joint_gap())
		ko = ko or c2.knockout_left > 0.0
		if took2 and int(lv.limb) != 1 and not bool(lv.thrown):
			let_go = true
	d2.set_limb(1, false)
	print("PROBE lever: pulled past reach from x -9.3: took it %s, let go %s (%d tears), thrown %s, the worst joint %.2f m open, knocked out %s" % [took2, let_go, pk.things.grip_tears - tears0, lv.thrown, gap, ko])
	verdict("lever: pulled past your reach the hand lets go (or it goes over), never tearing the body or knocking you out", took2 and not ko and gap < GRIP_TEAR_LIMIT, "let go %s, the worst joint %.2f m open" % [let_go, gap])
	await gone(c2)


## Take the lever from `stand` (in the cart, x) and pull it all the way. [drawn over?, what happened]
func _lever_pull(lv: Dictionary, cart: Dictionary, stand: float) -> Array:
	# (wait for the cart to be home and the lever back in its first notch)
	pk.player = null
	# (the cart put home and the lever back in its first notch at once: their own way home takes the best part of a minute)
	cart.run = false
	cart.dist = 0.0
	cart.arrived = -1.0
	cart.v = 0.0
	cart.erase("fly")
	cart.erase("homing")
	pk.things._reset_chock(cart)
	lv.thrown = false
	lv.ang = float(lv.rest)
	await step(30)
	var c := spawn(Vector2(stand, 2.8 if stand < -7.8 else 2.2))
	await sec(1.5)
	var d: Drivers.ScriptDriver = c.driver
	var rest_handle: Vector2 = pk.things.lever_handle(lv)
	var hand := 1 if stand < float((lv.at as Vector2).x) else 0  # (the hand on the lever's side)
	var took := false
	for i in int(3.0 * hz):
		d.point_limb(hand, true, pk.world_of(rest_handle))
		await step(1)
		if int(lv.limb) == hand:
			took = true
			break
	if not took:
		var why := "could not take it (the hand came to %.2f m of the grip)" % pk.local_of(c.limb_end(hand)).distance_to(rest_handle)
		await gone(c)
		return [false, why]
	var best := float(lv.ang)
	var worst := 0.0
	var thrown := false
	var t_at := 0.0
	for i in int(3.0 * hz):
		d.point_limb(hand, true, pk.world_of(rest_handle + Vector2(1.0, 0.0)))
		await step(1)
		best = minf(best, float(lv.ang))
		if bool(lv.thrown):
			thrown = true
			t_at = float(i) / hz
			break
		if int(lv.limb) == hand and i > int(0.1 * hz):
			worst = maxf(worst, pk.local_of(c.limb_end(hand)).distance_to(pk.things.grip_point(lv.g)))
	d.set_limb(hand, false)
	await step(3)
	var r := float(lv.len) - float(lv.grip) * 0.5
	var short := (best - float(lv.pull)) * r
	var ok := thrown and worst < 0.06 and bool(cart.get("run", false))
	var let_go := int(lv.limb) != hand
	await gone(c)
	return [ok, ("drawn over in %.2f s, the hand %.3f m off its grip at worst, the cart away" % [t_at, worst]) if thrown else ("NOT drawn over: %.2f m short of the second notch at the handle (the hand let go: %s)" % [short, let_go])]


# ================================================================ note 159: down the drain

func _drain() -> void:
	var ids: Array = []
	for i in 8:
		var m: Dictionary = pk.things.movers.get("esclusa_barril%d" % (i + 1), {})
		if m.is_empty():
			continue
		ids.append(m.id)
		(m.mo as Dictionary)["drain"] = {"x": -286.5, "z": 0.0, "y": 77.2, "turns": 1.5, "time": 1.1, "depth": 1.6, "dir": 1}
	pk.player = null
	var old := {}
	for s0 in pk.things._strays:
		old[s0[0]] = true
	var new_strays := 0
	var d0: int = pk.things.drained
	var longest := 0.0
	var born := {}
	var gone_n := 0
	var deepest := 0.0
	for i in int(70.0 * hz):
		await step(1)
		pk.things.frame(1.0 / hz)
		for s1 in pk.things._strays:
			if not old.has(s1[0]) and is_instance_valid(s1[0]) and str((s1[0] as Node).get_meta("area", "")) == "a1":
				old[s1[0]] = true
				new_strays += 1
		for dn: Dictionary in pk.things._drains:
			if not born.has(dn.n):
				born[dn.n] = pk.clock
			deepest = maxf(deepest, float(dn.y) - (dn.n as Node3D).position.y)
		for n in born.keys():
			if not is_instance_valid(n) or (n as Node).is_queued_for_deletion():
				longest = maxf(longest, pk.clock - float(born[n]))
				born.erase(n)
				gone_n += 1
	var made: int = pk.things.drained - d0
	print("PROBE drain: %d barrels went down in 70 s (%d gone from sight), the longest %.2f s, %.2f m under at most; loose barrels made %d" % [made, gone_n, longest, deepest, new_strays])
	verdict("drain: every barrel at the end of its road goes down the eye in about a second, gone", made >= 4 and gone_n >= made - 1 and longest > 0.9 and longest < 1.4 and deepest > 1.2, "%d down, the longest %.2f s" % [made, longest])
	verdict("drain: no loose barrel, nothing kicked into the background", new_strays == 0 and pk.things._kicked.is_empty(), "%d new loose barrels" % new_strays)
	for id in ids:
		(pk.things.movers[id].mo as Dictionary).erase("drain")


# ================================================================ note 164: the gates' random timing

func _gates() -> void:
	var jit := {"hold_out": [0.4, 1.2], "hold_in": [0.5, 2.5], "floor": 0.5}
	for i in 3:
		var m: Dictionary = pk.things.movers["compuerta%d" % (i + 1)]
		var mo: Dictionary = m.mo
		mo["t_out"] = 0.6
		mo["t_in"] = 0.2
		mo["jitter"] = jit.duplicate()
		mo.jitter["seed"] = 1640 + i
		mo["warn"] = {"t": 0.3, "shake": 0.04, "sound": "steam_hiss"}
		m.erase("cy")
	pk.player = null
	var warned := [0, 0, 0]
	var was := [false, false, false]
	var together := 0.0
	var ups := [[], [], []]
	var up_t := [-1.0, -1.0, -1.0]
	for k in int(120.0 * hz):
		await step(1)
		var down := 0
		for i in 3:
			var m: Dictionary = pk.things.movers["compuerta%d" % (i + 1)]
			var on := bool(m.get("warn_on", false))
			if on and not bool(was[i]):
				warned[i] += 1
			was[i] = on
			var lowd := (m.offset as Vector2).y < 0.02
			if lowd:
				down += 1
				if float(up_t[i]) >= 0.0:
					(ups[i] as Array).append(pk.clock - float(up_t[i]))
					up_t[i] = -1.0
			elif float(up_t[i]) < 0.0:
				up_t[i] = pk.clock
		if down == 3:
			together += 1.0 / hz
	var lo_h := INF
	var hi_h := 0.0
	var n := 0
	var ok_range := true
	for i in 3:
		var holds: Array = pk.things.cycle_holds.get("compuerta%d" % (i + 1), [])
		n += holds.size()
		for hh in holds:
			lo_h = minf(lo_h, minf(float(hh[0]), float(hh[1])))
			hi_h = maxf(hi_h, float(hh[1]))
			if float(hh[0]) < 0.5 or float(hh[0]) > 1.2 or float(hh[1]) < 0.5 or float(hh[1]) > 2.5:
				ok_range = false
	# the same draw every run: drawn again from the same seed
	var m1: Dictionary = pk.things.movers["compuerta1"]
	var again := []
	for k in 5:
		var cy := {"n": k, "start": 0.0}
		pk.things._cycle_draw(m1, m1.mo, cy)
		again.append([cy.h_out, cy.h_in])
	var first5: Array = (pk.things.cycle_holds.get("compuerta1", []) as Array).slice(0, 5)
	var same := str(again) == str(first5)
	var beat := []
	for i in 3:
		var u: Array = ups[i]
		var mean := 0.0
		for v in u:
			mean += float(v)
		beat.append("gate %d: %d cycles, up %.2f s on average" % [i + 1, u.size(), mean / maxf(1.0, u.size())])
	print("PROBE gates: %s; %d holds drawn, %.2f .. %.2f s; all three down together %.1f s of 120; warned %s" % [beat, n, lo_h, hi_h, together, warned])
	verdict("gates: every hold in its range, never under the floor", ok_range and lo_h >= 0.5, "%.2f .. %.2f" % [lo_h, hi_h])
	verdict("gates: the same draw every run (seeded)", same, "%s / %s" % [again.slice(0, 2), first5.slice(0, 2)])
	verdict("gates: each slam warned (a shudder and a hiss before every drop)", int(warned[0]) >= (ups[0] as Array).size() and int(warned[0]) > 15, "%s" % [warned])
	for i in 3:
		var m: Dictionary = pk.things.movers["compuerta%d" % (i + 1)]
		for key in ["jitter", "warn"]:
			(m.mo as Dictionary).erase(key)


func _freeze(c: Climber) -> void:
	c.release_all()
	for b: RigidBody3D in c.bodies.values():
		b.freeze = true


# ================================================================ note 213: it rolls home

func _home() -> void:
	var m: Dictionary = pk.things.movers["engranaje"]
	var mo: Dictionary = m.mo
	mo["home"] = 1.5
	var total: float = (m.cum as PackedFloat32Array)[(m.cum as PackedFloat32Array).size() - 1]
	pk.player = null
	m.run = true
	m.v = 0.9
	m.dist = total - 0.3
	await sec(1.0)
	var arrived := float(m.arrived) >= 0.0
	var reset := float(mo.get("reset", 12.0))
	await sec(reset + 0.5)
	var homing := bool(m.get("homing", false))
	var d0 := float(m.dist)
	var a0 := float(m.angle)
	await sec(4.0)
	var went := d0 - float(m.dist)
	var turned := float(m.angle) - a0
	print("PROBE home: arrived %s; rolling home %s after its wait; in 4 s it went %.2f m back and turned %.2f rad" % [arrived, homing, went, turned])
	verdict("home: after its wait it rolls back at its own pace (1.5 m/s), turning back as it goes", arrived and homing and absf(went - 6.0) < 0.2 and absf(turned + went / float(mo.roll)) < 0.05, "%.2f m, %.2f rad" % [went, turned])
	# taken hold of on its way home: it sets off west again from there
	var tooth: Dictionary = {}
	for tt: Dictionary in m.teeth:
		if bool(tt.solid) and sin(float(tt.a) + float(m.angle)) > 0.6:
			tooth = tt
			break
	var c := spawn(mover_at(m) + Vector2(0.0, 2.6))
	for l in c.limbs:
		l.regrip = 99.0
	var tp := Climber.pos2(tooth.node as Node3D)
	put(c, pk.local_of(tp) + Vector2.UP.rotated(float(tooth.a) + float(m.angle) - PI / 2.0) * 0.0, "", 0)
	c.attach(0, tooth.node)
	await sec(0.5)
	var from := float(m.dist)
	await sec(2.0)
	verdict("home: taken hold of on the way home it stops and sets off again from where it is", bool(m.run) and not bool(m.get("homing", false)) and float(m.dist) > from + 1.0 and from > 1.0, "from %.1f m to %.1f m" % [from, float(m.dist)])
	await gone(c)
	# and home for good
	m.dist = total - 0.3
	await sec(1.0)
	var t0 := pk.clock
	for i in int((reset + 40.0) * hz):
		await step(1)
		if float(m.dist) <= 0.0 and not bool(m.get("homing", false)):
			break
	var at := mover_at(m)
	print("PROBE home: home after %.1f s, at %s (its start %s), its turn %.4f rad" % [pk.clock - t0, at, m.home, float(m.angle)])
	verdict("home: it rolls back to exactly its start", float(m.dist) == 0.0 and at.distance_to(m.home) < 0.001 and absf(float(m.angle)) < 0.001 and not bool(m.run), "")
	mo.erase("home")


# ================================================================ note 180: the beetle stays on the plane and solid

func _lay_flat(c: Climber) -> void:
	var p := c.pose()
	var pivot := Climber.pos2(c.bodies["chest"])
	for k in range(0, p.size(), 3):
		var w := pivot + (Vector2(p[k], p[k + 1]) - pivot).rotated(-PI / 2.0)
		p[k] = w.x
		p[k + 1] = w.y
		p[k + 2] -= PI / 2.0
	c.apply_pose(p)


func _beetle() -> void:
	var m: Dictionary = pk.things.movers["beetle"]
	var w: Dictionary = (m.def as Dictionary).walker
	w["v"] = 6.5
	w["up"] = 3.5
	var st: Dictionary = m.walk
	# a standing climber in his way, ahead of him
	pk.player = null
	await sec(0.5)
	var pos := mover_at(m)
	var ahead := pos.x + float(st.face) * 2.0
	ahead = clampf(ahead, -440.0, -416.0)
	var c := spawn(Vector2(ahead, 176.05))
	var b0: int = pk.things.bumps
	var off_plane := 0.0
	var ghostly := false
	var thrown_v := Vector2.ZERO
	for i in int(8.0 * hz):
		await step(1)
		off_plane = maxf(off_plane, absf((st.root as Node3D).position.z))
		for node in m.nodes:
			if (node as CollisionObject3D).collision_layer != Climber.LAYER_WORLD:
				ghostly = true
		if pk.things.bumps > b0 and thrown_v == Vector2.ZERO:
			await step(1)
			var ch: RigidBody3D = c.bodies["chest"]
			thrown_v = Vector2(ch.linear_velocity.x, ch.linear_velocity.y)
	var lb: Dictionary = pk.things.last_bump
	print("PROBE beetle: standing: %d throws, the first at %s (the chest at %s m/s); off the play plane %.3f m at most; ever not solid %s" % [pk.things.bumps - b0, lb.get("v", Vector2.ZERO), thrown_v, off_plane, ghostly])
	verdict("beetle: walks into a standing climber and throws him at the new speed (6.5 m/s, 3.5 up)", pk.things.bumps > b0 and absf(absf((lb.v as Vector2).x) - 6.5) < 0.6 and (lb.v as Vector2).y >= 3.4, "%s" % lb.get("v", ""))
	verdict("beetle: he never leaves the play plane and is always solid", off_plane < 0.001 and not ghostly, "%.3f m, %s" % [off_plane, ghostly])
	await gone(c)
	# a climber lying in his way: thrown, or he turns round; never under him
	await sec(0.3)
	pos = mover_at(m)
	ahead = clampf(pos.x + float(st.face) * 1.5, -440.0, -416.0)
	var c2 := spawn(Vector2(ahead, 176.2))
	_lay_flat(c2)
	put(c2, Vector2(ahead, 176.17), "chest")
	var b1: int = pk.things.bumps
	var tb: int = pk.things.turns_back
	var under := 0
	for i in int(10.0 * hz):
		await step(1)
		var mp := mover_at(m)
		for pname in ["head", "chest", "pelvis"]:
			var bp := pk.local_of(Climber.pos2(c2.bodies[pname]))
			if absf(bp.x - mp.x) < 0.25 and bp.y < mp.y + 0.3 and bp.y > mp.y - 0.3:
				under += 1
				break
	print("PROBE beetle: lying: %d throws, %d turns back, %d ticks with a piece under him" % [pk.things.bumps - b1, pk.things.turns_back - tb, under])
	verdict("beetle: a lying climber is thrown or he turns round there, never trapped under him", under < 6 and (pk.things.bumps > b1 or pk.things.turns_back > tb), "%d ticks under" % under)
	await gone(c2)
	w["v"] = 3.0
	w["up"] = 1.8


# ================================================================ notes 176 and 193: the critters

func _critters() -> void:
	# a frog at a hole on a step, one out of a thin wall (z), and a big bug, put in at run time on a1's ... no: in
	# the lab's open floor at the town's edge (a0: x 0 .. 10 on the flat).
	var root: Node3D = (pk.things._anchors["a0"] as Node).get_parent()
	var area := {"id": "a0"}
	pk.things._build_critter(area, {"id": "probe_frog", "at": [4.0, 0.0], "z": 0.0, "v": [5.5, 1.6], "ko": true, "cool": 1.8, "face": 1,
		"model": "aguas_presa_frog", "near": 1.5, "lunge": 0.3, "swell": 0.12, "pop": {"axis": "x", "out": 0.55, "t": 0.15, "rest": [-1.5, 0.0, 0.0]}}, root)
	pk.things._build_critter(area, {"id": "probe_frog_z", "at": [-2.0, 0.0], "z": 0.0, "v": [5.5, 1.6], "ko": true, "cool": 1.8, "face": 1,
		"model": "aguas_presa_frog", "near": 1.5, "zone": [-3.5, -1.0, -0.5, 3.0], "lunge": 0.3, "swell": 0.12, "pop": {"axis": "x", "out": 0.55, "t": 0.15, "rest": [0.0, -0.72, -0.5]}}, root)
	var body := [[1.15, 0.0], [1.09, 1.07], [1.0, 1.23], [0.64, 1.44], [-1.47, 1.51], [-1.39, 0.55], [-1.22, 0.0]]  # (r5, peaklib BIG_BUG_OUTLINE)
	pk.things._build_critter(area, {"id": "probe_bug", "at": [12.0, 0.0], "z": 0.0, "v": [-7.0, 2.0], "ko": false, "cool": 1.0, "face": -1,
		"model": "jardin_big_bug", "flip": false, "pad": 0.12, "lunge": 0.06, "shapes": [{"pts": body, "kind": "slime"}],
		"pivots": [["head", "jardin_big_bug_head", [-0.66, 0.78, 0.0], ""], ["ant_n", "jardin_big_bug_antenna_n", [-1.18, 0.66, 0.22], "head"],
			["ant_f", "jardin_big_bug_antenna_f", [-1.18, 0.66, -0.22], "head"], ["paw", "jardin_big_bug_paw", [-0.44, 0.52, 0.24], ""]],
		"body_node": "jardin_big_bug_body"}, root)
	await step(2)
	for cr: Dictionary in pk.things.critters:
		if str(cr.id).begins_with("probe_"):
			print("PROBE critters: %s: its model %s, fist %s, pivots %s" % [cr.id, not (cr.look as Node).has_meta("standin") and (cr.look as Node).get_child_count() > 0, cr.has("fist"), (cr.get("piv", {}) as Dictionary).keys()])
	# the frog: a climber walked up to 1.2 m of its hole
	var res := {}
	for case in [["frog", Vector2(4.0 + 1.2, 0.05), 1], ["frog_z", Vector2(-2.0 + 1.0, 0.05), 1], ["frog_z out of its step", Vector2(-2.0 + 1.3, 0.05), 0]]:
		await sec(2.0)
		var cid: String = "probe_frog" if str(case[0]) == "frog" else "probe_frog_z"
		var spot: Vector2 = case[1]
		if int(case[2]) == 0:
			# the same reach, but standing outside the frog's step
			for cr: Dictionary in pk.things.critters:
				if cr.id == "probe_frog_z":
					(cr.def as Dictionary)["zone"] = [-2.5, -1.0, -1.2, 3.0]
		var c := spawn(spot)
		var h0: int = pk.things.critter_hits
		var v := Vector2.ZERO
		var hit := false
		for i in int(1.0 * hz):
			await step(1)
			if pk.things.critter_hits > h0 and not hit:
				hit = true
				await step(1)
				v = c.velocity()
		res[case[0]] = [hit, v, c.knockout_left > 0.0]
		print("PROBE critters: %s: punched %s, thrown at %s m/s, knocked out %s" % [case[0], hit, v, c.knockout_left > 0.0])
		await gone(c)
	verdict("critters: a frog pops out and punches a climber within 1.5 m east and a little up, knocked out (out of a riser)", bool(res.frog[0]) and (res.frog[1] as Vector2).x > 4.0 and (res.frog[1] as Vector2).y > 0.5 and bool(res.frog[2]), "%s" % [res.frog])
	verdict("critters: the same from a hole in a thin wall (forward along z)", bool(res.frog_z[0]) and (res.frog_z[1] as Vector2).x > 4.0 and bool(res.frog_z[2]), "%s" % [res.frog_z])
	verdict("critters: off the frog's own step it stays in its hole", not bool(res["frog_z out of its step"][0]), "")
	# the big bug: walked into from the west, dropped on from above (the frogs put away first: a climber the bug
	# throws west flies past them)
	for cr: Dictionary in pk.things.critters.duplicate():
		if str(cr.id).begins_with("probe_frog"):
			(cr.mover as Node3D).get_parent().queue_free()
			pk.things.critters.erase(cr)
	var bug := {}
	for cr: Dictionary in pk.things.critters:
		if cr.id == "probe_bug":
			print("PROBE critters: the big bug's pivots: %s, his body %s" % [(cr.get("piv", {}) as Dictionary).keys(), cr.has("body_node")])
		if str(cr.id).begins_with("probe_frog"):
			print("PROBE critters: %s's fist %s" % [cr.id, cr.has("fist")])
	for case in [["walked into", Vector2(10.1, 0.05)], ["dropped on", Vector2(12.0, 1.75)]]:
		await sec(1.5)
		var c := spawn(case[1])
		if str(case[0]) == "walked into":
			for b: RigidBody3D in c.bodies.values():
				b.linear_velocity = Vector3(1.2, 0, 0)
		var h0: int = pk.things.critter_hits
		var v := Vector2.ZERO
		var hit := false
		var east := -INF
		for i in int(2.0 * hz):
			await step(1)
			east = maxf(east, pk.local_of(c.centre_of_mass()).x)
			if pk.things.critter_hits > h0 and not hit:
				hit = true
				await step(1)
				v = c.velocity()
		bug[case[0]] = [hit, v, c.knockout_left > 0.0, east]
		print("PROBE critters: the bug %s: butted %s, thrown at %s m/s, knocked out %s, east-most %.2f" % [case[0], hit, v, c.knockout_left > 0.0, east])
		await gone(c)
	var ok := true
	for k in bug:
		ok = ok and bool(bug[k][0]) and (bug[k][1] as Vector2).x < -4.0 and not bool(bug[k][2]) and float(bug[k][3]) < 13.2
	verdict("critters: touched from the west or from above, the big bug butts you west and up, never into his east side, not knocked out", ok, "%s" % [bug])
	for cr: Dictionary in pk.things.critters.duplicate():
		if str(cr.id).begins_with("probe_"):
			pk.things.critters.erase(cr)


# ================================================================ note 209: the eyes follow the climber

func _eyes() -> void:
	var eyes: Array = []
	for f in pk.things.followers:
		pass
	# put a look follower on a deco of our own (the a5 decos are the course thread's to wire)
	var root: Node3D = (pk.things._anchors["a5"] as Node).get_parent()
	var eye := Node3D.new()
	eye.position = Vector3(-329.55, 379.85, -1.9)
	root.add_child(eye)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(-329.55, 380.4, 1.6)
	root.add_child(lamp)
	var how := {"mover": "", "how": "look", "r": 0.5, "slide": 0.2, "reach": 60.0, "turn": 0.45, "rate": 1.4, "deep": 1.0, "light_r": 1.2}
	pk.things.followers.append([eye, how, eye.position, eye.rotation.z, eye.scale.y])
	var c := spawn(Vector2(-345.0, 366.0))  # the dock, down and west of the mask
	_freeze(c)
	for i in int(6.0 * hz):
		await step(1)
		pk.things.frame(1.0 / hz)
	var off := Vector2(eye.position.x - (-329.55), eye.position.y - 379.85)
	var found: Node3D = (how.get("_s", {}) as Dictionary).get("light")
	if found != null:
		lamp = found as OmniLight3D
	var lamp_off := Vector2(lamp.position.x - (-329.55), lamp.position.y - 380.4)
	print("PROBE eyes: the climber down and west: the eye slid %s (%.3f m), turned %s; its light moved %s" % [off, off.length(), eye.rotation, lamp_off])
	var toward := off.normalized().dot((Vector2(-345.0, 367.0) - Vector2(-329.55, 379.85)).normalized())
	verdict("eyes: within 60 m it slides toward the climber, up to 0.2 m, and turns to him; its light goes with it", off.length() > 0.15 and off.length() <= 0.2001 and toward > 0.9 and eye.rotation.y < -0.1 and eye.rotation.x > 0.1 and lamp_off.distance_to(off) < 0.02, "%.3f m, toward %.2f (the light is the course's, which its own eye deco moves too)" % [off.length(), toward])
	await gone(c)
	var c2 := spawn(Vector2(-420.0, 420.0))  # far off: more than 60 m
	_freeze(c2)
	for i in int(8.0 * hz):
		await step(1)
		pk.things.frame(1.0 / hz)
	var back := Vector2(eye.position.x - (-329.55), eye.position.y - 379.85)
	verdict("eyes: out of reach it settles back to its rest", back.length() < 0.02 and absf(eye.rotation.y) < 0.03, "%.3f m off" % back.length())
	await gone(c2)
	# THE WHOLE SOCKET (note 209 r2): slide_x 1.4, slide_y 0.7; a climber 10 m west at the eye's height, then 10 m east
	how["slide_x"] = 1.4
	how["slide_y"] = 0.7
	var xs := []
	for wx: float in [-339.55, -319.55]:
		var c3 := spawn(Vector2(wx, 378.9))
		_freeze(c3)
		for i in int(8.0 * hz):
			await step(1)
			pk.things.frame(1.0 / hz)
		xs.append(eye.position.x - (-329.55))
		await gone(c3)
	print("PROBE eyes: the whole socket (1.4 x 0.7): with the climber 10 m west the eye is %.2f m over, 10 m east %.2f m: %.2f m of travel" % [xs[0], xs[1], float(xs[1]) - float(xs[0])])
	verdict("eyes: west to east it crosses the socket (up to slide_x each way)", float(xs[0]) < -1.2 and float(xs[1]) > 1.2, "%.2f .. %.2f" % [xs[0], xs[1]])
	pk.things.followers.pop_back()
	eye.queue_free()


# ================================================================ notes 201 and 172: the sounds

func _sounds() -> void:
	# 201: the meeting pairs (a5: Las Barredoras and Los Topes) with their pitches set at run time
	(pk.things.movers["barredora_e"].mo as Dictionary)["clack_pitch"] = 0.8
	(pk.things.movers["tope_e"].mo as Dictionary)["clack_pitch"] = 1.25
	(pk.things.movers["barredora_w"].mo as Dictionary)["grind"] = true
	var c := spawn(Vector2(-381.0, 372.0))
	_freeze(c)
	var k0: int = pk.things.clacks
	var g0: int = pk.things.grinds
	await sec(12.0)
	print("PROBE sounds: in 12 s the pairs met %d times and slabs set off grinding %d times" % [pk.things.clacks - k0, pk.things.grinds - g0])
	var exists := ResourceLoader.exists("res://audio/sfx/peak/stone_clap_01.wav") and ResourceLoader.exists("res://audio/sfx/peak/stone_grind_short_01.wav")
	verdict("sounds: the pairs clap on meeting (their own stone clap, pitched) and grind as they set off", pk.things.clacks - k0 >= 2 and pk.things.grinds - g0 >= 6 and exists, "the files %s" % ("in" if exists else "NOT IMPORTED"))
	await gone(c)
	# 172: a hand on a hot joint of 2.9: the hiss from the take to the letting go, louder and higher as it heats
	var pipe: CollisionObject3D = null
	for h: Dictionary in pk.things.holds:
		if str(h.type) == "timed" and str(h.area) == "a2" and is_equal_approx(float((h.def as Dictionary).t), 1.5):
			pipe = h.body
			break
	var at := Climber.pos2(pipe as Node3D)
	for h: Dictionary in pk.things.holds:
		if h.body == pipe:
			at = pk.world_of(pk.things._hold_at(h))
	var c2 := spawn(pk.local_of(at) + Vector2(0.0, -1.6))
	for l in c2.limbs:
		l.regrip = 99.0
	put(c2, pk.local_of(at), "", 0)
	c2.attach(0, pipe)
	var first := -1.0
	var last := -1.0
	var dbs := []
	var released := -1.0
	var after := 0
	for i in int(2.0 * hz):
		await step(1)
		pk.audio.frame(1.0 / hz, {}, 0.0, 0.0)
		var on: bool = pk.audio.held_on("hiss0")
		if released < 0.0 and c2.limbs[0].grab_other == null:
			released = float(i) / hz
		if released >= 0.0:
			if on and float(i) / hz < released + 0.5:
				after += 1
			continue
		if on:
			if first < 0.0:
				first = float(i) / hz
			last = float(i) / hz
			if i % 30 == 0:
				var pl: AudioStreamPlayer3D = pk.audio._held["hiss0"][0]
				dbs.append([snappedf(pl.volume_db, 0.1), snappedf(pl.pitch_scale, 0.01)])
	print("PROBE sounds: the hiss from %.2f s to %.2f s; [db, pitch] every quarter second %s; the hand let go at %.2f s; hissing after it %d ticks" % [first, last, dbs, released, after])
	var rising := dbs.size() >= 3 and float(dbs[-1][0]) > float(dbs[0][0]) + 6.0 and float(dbs[-1][1]) > float(dbs[0][1]) + 0.3
	verdict("sounds: a held hot joint hisses from the take to the letting go, rising in loudness and pitch", first >= 0.0 and first < 0.05 and released > 1.3 and absf(last - released) < 0.05 and rising and after == 0, "")
	await gone(c2)


# ================================================================ note 187: a waiting wrap mover is not solid

func _wrap() -> void:
	pk.player = null
	var ids := []
	for id in pk.things.movers:
		var m: Dictionary = pk.things.movers[id]
		if str((m.mo as Dictionary).get("mode", "")) == "wrap" and (str(m.area) == "a1" or str(m.area) == "a9" or str(m.area) == "a3"):
			ids.append(id)
	var seen := {}
	var solid_waiting := 0
	var waits := 0
	var loose_ids := {}
	for i in int(60.0 * hz):
		await step(1)
		for s2 in pk.things._strays:
			if is_instance_valid(s2[0]) and not seen.has(s2[0]):
				seen[s2[0]] = true
		for id in ids:
			var m: Dictionary = pk.things.movers[id]
			if not bool(m.active):
				continue
			if not (m.vis as Node3D).visible or bool(m.get("shed", false)):  # (every one left in the course goes loose short of its end, so it waits shed)
				waits += 1
				for node in m.nodes:
					if (node as CollisionObject3D).collision_layer != 0:
						solid_waiting += 1
			if bool(m.get("shed", false)):
				loose_ids[str(m.area)] = true
	print("PROBE wrap: %d wrap movers watched 60 s; %d waiting ticks, %d of them solid; %d strays made (areas going loose: %s)" % [ids.size(), waits, solid_waiting, seen.size(), loose_ids.keys()])
	verdict("wrap: a wrapping mover waiting past its far end is not solid", waits > 0 and solid_waiting == 0, "")
	verdict("wrap: the barrels and the floes still go loose at their ends", seen.size() >= 4 and loose_ids.has("a1") and loose_ids.has("a9"), "")


# ================================================================ note 208: the battery's crunch rules, the things alone

func tstep(n: int) -> void:
	for i in n:
		pk.clock += 1.0 / hz
		pk.things.tick(1.0 / hz)
		await get_tree().physics_frame


func box(size: Vector3, moving: bool) -> CollisionObject3D:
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


func _rules() -> void:
	var c := spawn(Vector2(-5.0, 2.5))
	await tstep(int(hz))
	var jaw := box(Vector3(0.2, 0.7, 1.0), true)
	var wall := box(Vector3(0.2, 0.7, 1.0), false)
	var fake := {"id": "test_jaw", "speed": 1.2, "spin": 0.0}
	pk.things._mover_of[jaw.get_instance_id()] = fake
	var before: int = pk.things.crunches
	for i in int(0.4 * hz):
		var hp := (c.bodies[c.limbs[1].def.end] as RigidBody3D).global_position
		wall.scale = Vector3(0.35, 0.25, 1.0)
		jaw.scale = Vector3(0.35, 0.25, 1.0)
		wall.global_position = hp + Vector3(0.06, 0, 0)
		jaw.global_position = hp + Vector3(-0.06, 0, 0)
		await tstep(1)
	verdict("rules: a hand caught between a moving piece and a wall slips free", pk.things.crunches == before and c.knockout_left <= 0.0, "crunches %d, out %s" % [pk.things.crunches - before, c.knockout_left > 0.0])
	wall.scale = Vector3.ONE
	jaw.scale = Vector3.ONE
	fake.speed = 0.0
	for i in int(0.3 * hz):
		var cp := (c.bodies["chest"] as RigidBody3D).global_position
		wall.global_position = cp + Vector3(0.12, 0, 0)
		jaw.global_position = cp + Vector3(-0.12, 0, 0)
		await tstep(1)
	verdict("rules: squeezed between two still things is not a crunch", pk.things.crunches == before and c.knockout_left <= 0.0, "crunches %d, out %s" % [pk.things.crunches - before, c.knockout_left > 0.0])
	fake.speed = 1.2
	var ko_at := -1.0
	for i in int(0.4 * hz):
		var cp2 := (c.bodies["chest"] as RigidBody3D).global_position
		wall.global_position = cp2 + Vector3(0.12, 0, 0)
		jaw.global_position = cp2 + Vector3(-0.12, 0, 0)
		await tstep(1)
		if c.knockout_left > 0.0:
			ko_at = float(i) / hz
			break
	verdict("rules: the chest crunched between a moving piece and a wall knocks you out", ko_at >= 0.0 and pk.things.crunches == before + 1, "after %.2f s, by %s" % [ko_at, pk.things.last_crunch.get("by", "")])
	jaw.queue_free()
	wall.queue_free()
	pk.things._mover_of.erase(jaw.get_instance_id())
	await gone(c)


# ================================================================ note 191: the pod bed breathes

func _breathe() -> void:
	var root: Node3D = (pk.things._anchors["a4"] as Node).get_parent()
	var bed := Node3D.new()
	bed.position = Vector3(-238.0, 277.0, -2.0)
	root.add_child(bed)
	for i in 5:
		var b := Node3D.new()
		b.name = "jardin_pod_bladder_%d" % (i + 1)
		b.position = Vector3(float(i) * 0.8 - 1.6, 0.0, 0.0)
		bed.add_child(b)
		var lip := Node3D.new()
		lip.name = "jardin_pod_lip_%d" % (i + 1)
		lip.position = b.position + Vector3(0.0, 0.9, 0.0)
		bed.add_child(lip)
	var how := {"mover": "", "how": "breathe", "nodes": "jardin_pod_bladder_%d", "lips": "jardin_pod_lip_%d", "count": 5,
		"phases": [0.5, 1.5, 0.0, 1.0, 2.0], "period": 2.5, "fill_t": 1.6, "blow_t": 1.78, "lip_back": 2.1, "puff_at": 1.62,
		"fill": [1.16, 1.10], "blow": [0.88, 0.90], "flare": [1.12, 1.10], "lo": [0.88, 0.90], "hi": [1.18, 1.12], "wobble": 0.04,
		"puff": "spores", "puff_size": 0.8, "sound": "spore_puff", "db": -6.0}
	pk.things.followers.append([bed, how, bed.position, 0.0, 1.0])
	var c := spawn(Vector2(-240.0, 276.0))
	_freeze(c)
	var b0: int = pk.things.breaths
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	var flare := 0.0
	var reparented := true
	for i in int(5.0 * hz):
		await step(1)
		pk.things.frame(1.0 / hz)
		for k in 5:
			var b := bed.find_child("jardin_pod_bladder_%d" % (k + 1), true, false) as Node3D
			lo = lo.min(Vector2(b.scale.x, b.scale.y))
			hi = hi.max(Vector2(b.scale.x, b.scale.y))
			var lip := b.find_child("jardin_pod_lip_%d" % (k + 1), false, false) as Node3D
			if lip == null:
				reparented = false
			else:
				flare = maxf(flare, lip.scale.x)
	print("PROBE breathe: in 5 s the bladders ran %s .. %s (x/z, y), the lips flared to %.2f, %d puffs; lips under their bladders %s" % [lo, hi, flare, pk.things.breaths - b0, reparented])
	verdict("breathe: each fills to 1.16 / 1.10, blows to 0.88 / 0.90 and back, its lip flares, a puff each period", absf(hi.x - 1.16) < 0.02 and lo.x < 0.9 and lo.x >= 0.879 and hi.y <= 1.121 and flare > 1.08 and pk.things.breaths - b0 >= 9 and reparented, "")
	await gone(c)
	pk.things.followers.pop_back()
	bed.queue_free()


# ================================================================ note 187: the turning spike discs

func _discs() -> void:
	var root: Node3D = (pk.things._anchors["a3"] as Node).get_parent()
	var area := {"id": "a3"}
	var n0: int = pk.things.discs.size()
	for c in 3:
		var hub := [-328.0, 252.8 + 4.8 * c, -5.05]
		pk.things._build_disc(area, {"id": "probe_disc%d" % c, "at": hub, "rot": 200.0 if c == 1 else -20.0, "model": "gruta_collar_disc",
			"kind": "crystal", "a0": 54.9, "rate": 7.0866, "shift": 8.0 * c, "spikes": [0, 270, 180, 90, 347, 257, 167, 77],
			"r": 6.17, "rho": 0.22, "full": 28.6, "solid": 33.3, "reach": 35.067}, root)
	var ds: Array = pk.things.discs.slice(n0)
	pk.player = null
	# 1) the hold on the model's spike, 30 times a collar over a whole turn
	var worst := 0.0
	var worst_z := 0.0
	var seen := 0
	var t_start := pk.clock
	var clearance := INF
	for k in 30:
		while pk.clock < t_start + 50.8 * float(k) / 30.0:
			await step(1)
		for d: Dictionary in ds:
			var turn: Node3D = d.turn
			for sp: Dictionary in d.spikes:
				var r: Array = pk.things.disc_spike(d, sp)
				if not bool(r[2]):
					continue
				var th := deg_to_rad(float(r[3]))
				var depth := -float((d.hub as Vector3).z)
				var R := depth / sin(th)
				var thm := deg_to_rad(float(sp.thm))
				var tip := turn.transform * (Vector3(cos(thm), 0.0, sin(thm)) * R)
				var body: Vector3 = (sp.body as Node3D).position
				worst = maxf(worst, Vector2(tip.x - body.x, tip.y - body.y).length())
				worst_z = maxf(worst_z, absf(tip.z))
				seen += 1
		# neighbouring discs: the nearest edges of any two solid spike holds
		for i in 2:
			for sa: Dictionary in ds[i].spikes:
				var ra: Array = pk.things.disc_spike(ds[i], sa)
				if not bool(ra[2]):
					continue
				for sb2: Dictionary in ds[i + 1].spikes:
					var rb: Array = pk.things.disc_spike(ds[i + 1], sb2)
					if not bool(rb[2]):
						continue
					var ha := float(ra[1]) / maxf(0.2, sin(deg_to_rad(float(ra[3]))))
					var hb := float(rb[1]) / maxf(0.2, sin(deg_to_rad(float(rb[3]))))
					clearance = minf(clearance, (ra[0] as Vector2).distance_to(rb[0]) - ha - hb)
	print("PROBE discs: %d spike holds checked over a turn: the hold off the model's spike %.4f m at worst, the spike off z 0 %.4f m; the nearest two neighbouring discs' holds %.2f m apart (edge to edge)" % [seen, worst, worst_z, clearance])
	verdict("discs: each spike's hold is on the model's spike where it crosses the play plane (within 2 cm)", seen >= 30 and worst < 0.02 and worst_z < 0.02, "")
	verdict("discs: two neighbouring discs' holds never both reach one hand (over 0.25 m apart edge to edge)", clearance > 0.25, "%.2f m" % clearance)
	# 2) a climber on a spike: carried along its crossing, let go as it leaves, never knocked out
	var d0: Dictionary = ds[0]
	var sp0: Dictionary = {}
	for i in int(60.0 * hz):
		for sp: Dictionary in d0.spikes:
			var r: Array = pk.things.disc_spike(d0, sp)
			if bool(r[2]) and bool(sp.on) and absf(float(r[3]) - 90.0) > 30.0 and absf(float(r[3]) - 90.0) < 31.0:
				sp0 = sp
		if not sp0.is_empty():
			var r0: Array = pk.things.disc_spike(d0, sp0)
			# entering: its th is moving toward 90
			var th0 := float(r0[3])
			await step(1)
			var th1 := float(pk.things.disc_spike(d0, sp0)[3])
			if absf(th1 - 90.0) < absf(th0 - 90.0):
				break
			sp0 = {}
			continue
		await step(1)
	if sp0.is_empty():
		verdict("discs: a climber on a spike is carried and let go", false, "no spike found entering")
		return
	var at0: Vector2 = pk.things.disc_spike(d0, sp0)[0]
	var c := spawn(at0 + Vector2(0.0, -1.6))
	for l in c.limbs:
		l.regrip = 99.0
	put(c, at0, "", 0)
	c.attach(0, sp0.body)
	var torn0 := int(c.get("torn_count")) if c.get("torn_count") != null else 0
	var ko := false
	var from := pk.local_of(c.limb_end(0))
	var far := 0.0
	var let_at := -1.0
	var worst_hand := 0.0
	var torn_at := -1.0
	var gap_most := 0.0
	for i in int(14.0 * hz):
		await step(1)
		gap_most = maxf(gap_most, c.worst_joint_gap())
		if torn_at < 0.0 and c.get("torn_count") != null and int(c.get("torn_count")) > torn0:
			torn_at = float(i) / hz
		ko = ko or c.knockout_left > 0.0
		if c.limbs[0].grab_other == sp0.body:
			far = maxf(far, pk.local_of(c.limb_end(0)).distance_to(from))
			var rr: Array = pk.things.disc_spike(d0, sp0)
			if bool(rr[2]):
				worst_hand = maxf(worst_hand, pk.local_of(c.limb_end(0)).distance_to(rr[0]))
		elif let_at < 0.0:
			let_at = float(i) / hz
	var torn := (int(c.get("torn_count")) if c.get("torn_count") != null else 0) - torn0
	print("PROBE discs: a climber on a spike: carried %.2f m (the hand %.2f m off the hold at worst), let go after %.2f s, knocked out %s, torn %d (at %.2f s; the worst joint %.2f m open)" % [far, worst_hand, let_at, ko, torn, torn_at, gap_most])
	verdict("discs: a climber holding a spike is carried along the crossing and let go cleanly as it leaves the plane, never knocked out", far > 3.0 and let_at > 5.0 and not ko and torn == 0, "")
	await gone(c)
