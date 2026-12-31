extends Node
## THE ENGINE PASS PROBE (12-09: the never-built engine items, docs/peak/playtest/ENGINE_PASS_1209.md). Headless,
## through the lock:
##   bash gdl.sh 400 --headless --path . res://tests/peak_engine_probe.tscn -- --only=e3,e5
## One part per item; each builds what it checks from the real course (pk.setup) and prints PROBE lines and a verdict
## line "PROBE <part>: PASS|FAIL ...". Nothing here changes a course: new keys are put on copies or on test rows.
##   e3   the new burst kinds (chalk, snow, straw, flakes, leaf, feather) make particles; the tumblers are cards that
##        turn (rotate-y, their own mesh); a burst's tone colours it; a "leaves" effect with orbit swirls.
##   e5   the clock followers: sway turns within its amp, tremble shakes only in its warn, pulse swells and comes back,
##        slide eases to `to` and back, belt goes round its loop at its speed.
##   e7   the sound zone: "every" plays once a period near the climber; "near" once on coming near, not again while
##        there; "enter" once on coming in; a loop sounds while its gate is on and falls silent while it is off.
##   e13  an effect with lit_at is drawn by the lit-mote shader with its points (world space); one without is as before.
##   e15  a puffball told to turn turns toward a climber standing east of it, and only so far; one not told stays.
##   e1   mover events: a cycle mover fires start, out_end and in_end once a cycle each; a spin mover's tooth fires
##        once per pitch; take fires once when a hand takes it.
##   e6   light_pulse: a breath runs lo..hi..lo over its period; a flash is hi for `on` s and lo between; every built
##        light without a pulse is as before (its row's pulse empty, its energy its own).
##   e14  a jaw's slots puff once each.
##   e18  a rattle over a rising mover shakes only while it rises, back at rest after, and rattles once a rise.
##   e19  a rider leaving a funnel has no sideways speed left; the funnel counted one exit.
##   e2   a hold with `take` fires once when taken (and again with `every` while held); a solid with `stand` sounds
##        once as a foot comes onto it, not again while it stays.
##   e4   in a gusting wind a "lean" deco leans the wind's way only as it blows, a "sock" droops between gusts, a
##        "swing" swings; a "flags" wind draws no lines and pushes no one, where a plain one pushes.
##   e8   a follower with `show` is drawn only while its place is in the window.
##   e9   a "lag" deco rides its body and turns after it, a beat behind; a body's turn event fires while it turns.
##   e10  a rig: its head turns toward the climber, its lids blink, its ear twitches, its hoof stamps near him; a part
##        its model lacks is skipped.
##   e16  a breakable with `grow` is drawn growing down from its collar for its respawn's last seconds, whole after.
##   e11  a waterfall with `path` is a ribbon along it, not falling (fall_g 0).
##   e12  a wind with `ropes` pushes the banner ropes in its box in its gust (and its warning); one without does not.
var pk: Peak
var world: Node3D
var hz := 120.0
var fails := 0
const PARTS := ["e3", "e5", "e7", "e13", "e15", "e1", "e6", "e14", "e18", "e19", "e2", "e4", "e8", "e9", "e10", "e16", "e11", "e12"]
const ClimberScript := preload("res://climber/climber.gd")
const Drivers := preload("res://climber/drivers.gd")
var _id := 900


func _ready() -> void:
	Game.grow_spawns = false
	hz = float(Engine.physics_ticks_per_second)
	world = Node3D.new()
	add_child(world)
	pk = Peak.new()
	world.add_child(pk)
	await pk.setup(null)
	pk.begin()
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.get_slice("=", 1)
	for part in PARTS:
		if only == "" or part in only.split(","):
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
		pk.things.frame(1.0 / hz)
		await get_tree().physics_frame


## A climber stood with his feet at `feet` (the course's metres), limp: he takes hold of nothing.
func climber(feet: Vector2) -> Climber:
	_id += 1
	var c: Climber = ClimberScript.new()
	c.climber_id = _id
	add_child(c)
	c.build(pk.world_of(feet), world, null)
	c.driver = Drivers.ScriptDriver.new()
	pk.on_player(c, true)
	c.release_all()
	for b: RigidBody3D in c.bodies.values():
		b.linear_velocity = Vector3.ZERO
		b.angular_velocity = Vector3.ZERO
	for l in c.limbs:
		l.regrip = 99.0
	return c


func a_wind(id: String) -> Dictionary:
	for row: Dictionary in pk.zones.winds:
		if str(row.area) == id and (row.def as Dictionary).has("gust") and str(row.def.get("look", "wind")) != "flags":
			return row
	return {}


func area(id: String) -> Dictionary:
	for a: Dictionary in pk.areas:
		if str(a.id) == id:
			return a
	return {}


# ---------------------------------------------------------------- E3

func _e3() -> void:
	var ok := true
	for kind in ["chalk", "snow", "straw", "flakes", "leaf", "feather"]:
		if not PeakZones.BURSTS.has(kind):
			print("PROBE e3  no burst kind ", kind)
			ok = false
			continue
		var p := pk.zones.burst_node(Vector2(1, 2), kind, 1.0, Vector2.DOWN, -0.3)
		var tumbles := PeakZones.TUMBLERS.has(kind)
		var card := p.mesh is ArrayMesh and p.particle_flag_rotate_y and absf(p.angular_velocity_max) > 0.0
		var flat := (p.material_override as StandardMaterial3D).billboard_mode == BaseMaterial3D.BILLBOARD_DISABLED
		print("PROBE e3  %s: %d motes, tumbles %s, a turning card %s, at z %.2f" % [kind, p.amount, tumbles, card, p.position.z])
		if tumbles and not (card and flat):
			ok = false
		if not tumbles and card:
			ok = false
		if absf(p.position.z + 0.3) > 0.001:
			ok = false
		p.free()
	var red := pk.zones.burst_node(Vector2.ZERO, "flakes", 1.0, Vector2.DOWN, 0.5, Color("#D8262E"))
	var col := (red.material_override as StandardMaterial3D).albedo_color
	print("PROBE e3  flakes with tone #D8262E: albedo %s" % col)
	if not col.is_equal_approx(Color(Color("#D8262E"), 0.92)):
		ok = false
	red.free()
	var plain := pk.zones.burst_node(Vector2.ZERO, "dust", 1.0)
	if not (plain.material_override as StandardMaterial3D).albedo_color.is_equal_approx(Color(Color("#E9DCC0"), 0.8)):
		print("PROBE e3  dust without a tone is not its own colour")
		ok = false
	plain.free()
	if not pk.zones.tone_of("a4", "#FFFFFF").is_equal_approx(Color.WHITE) or pk.zones.tone_of("a4", "").a != 0.0:
		ok = false
	var root := Node3D.new()
	world.add_child(root)
	pk.zones._effect(area("a4"), {"type": "leaves", "rect": [0.0, 0.0, 4.0, 10.0], "vel": [0.0, 1.2], "orbit": 1.5}, root)
	pk.zones._effect(area("a4"), {"type": "feathers", "rect": [0.0, 0.0, 4.0, 4.0]}, root)
	var lv := root.get_child(0) as CPUParticles3D
	var fe := root.get_child(1) as CPUParticles3D
	print("PROBE e3  leaves effect: %d, tangential %.2f, radial %.2f, pull %s; feathers %d" % [lv.amount,
		lv.tangential_accel_max, lv.radial_accel_max, lv.gravity, fe.amount])
	if not (lv.mesh is ArrayMesh and lv.tangential_accel_max > 1.0 and lv.radial_accel_max < 0.0 and lv.gravity.y > 0.5):
		ok = false
	if not (fe.mesh is ArrayMesh and fe.tangential_accel_max == 0.0):
		ok = false
	root.free()
	verdict("e3", ok)


# ---------------------------------------------------------------- E5

func _follower(how: Dictionary, at := Vector3(0, 0, -1)) -> Node3D:
	var n := Node3D.new()
	world.add_child(n)
	n.position = at
	pk.things.followers.append([n, how, n.position, n.rotation.z, n.scale.y])
	return n


func _e5() -> void:
	var sway := _follower({"how": "sway", "mover": "", "amp": 8.0, "period": 2.0})
	var trem := _follower({"how": "tremble", "mover": "", "amp": 0.04, "period": 3.0, "warn": 1.0, "phase": 0.0})
	var pul := _follower({"how": "pulse", "mover": "", "amp": 0.2, "period": 2.0, "tint": "#FFD23F"})
	var sli := _follower({"how": "slide", "mover": "", "to": [0.5, 0.0], "period": 2.0})
	var belt := _follower({"how": "belt", "mover": "", "path": [[0, 0], [4, 0], [4, 3], [0, 3]], "speed": 1.0, "at": 0.0})
	var t0 := pk.clock
	var most_turn := 0.0
	var shook_out := 0
	var shook_in := 0
	var most_scale := 1.0
	var most_slide := 0.0
	var belt_path := 0.0
	var was := Vector3.INF
	for i in int(hz * 6.0):
		await step(1)
		var u := fposmod(pk.clock, 3.0)
		most_turn = maxf(most_turn, absf(rad_to_deg(sway.rotation.z)))
		var moved := trem.position.distance_to(Vector3(0, 0, -1)) > 0.0005
		if moved and u < 1.95:
			shook_out += 1
		if moved and u > 2.05:
			shook_in += 1
		most_scale = maxf(most_scale, pul.scale.x)
		most_slide = maxf(most_slide, sli.position.x)
		if was.is_finite():
			belt_path += belt.position.distance_to(was)
		was = belt.position
	var el := pk.clock - t0
	print("PROBE e5  sway most %.1f deg (amp 8); tremble frames out of warn %d, in it %d; pulse most %.3f; slide most %.3f; belt %.2f m in %.2f s" % [
		most_turn, shook_out, shook_in, most_scale, most_slide, belt_path, el])
	var ok := most_turn > 5.0 and most_turn <= 8.01 and shook_out == 0 and shook_in > 20 and most_scale > 1.18 and most_scale < 1.21
	ok = ok and most_slide > 0.49 and most_slide < 0.501 and absf(belt_path - el) < 0.1
	for n in [sway, trem, pul, sli, belt]:
		n.queue_free()
	pk.things.followers = pk.things.followers.filter(func(f): return not (f[0] in [sway, trem, pul, sli, belt]))
	verdict("e5", ok)


# ---------------------------------------------------------------- E7

var _heard := {}


func _count_sound(n: Node) -> void:
	# (only the probe's own: their pitch 1.37, which the one-shot varies by 4%)
	if n is AudioStreamPlayer3D and (n as AudioStreamPlayer3D).stream != null and absf((n as AudioStreamPlayer3D).pitch_scale - 1.37) < 0.06:
		var path := (n as AudioStreamPlayer3D).stream.resource_path.get_file()
		_heard[path.get_slice("_0", 0)] = int(_heard.get(path.get_slice("_0", 0), 0)) + 1


func _e7() -> void:
	var a0 := area("a0")
	var feet := Peak.v2(a0.entry)
	var c := climber(feet)
	await step(10)
	var me := pk.player_at()
	var rows: Array = []
	for z: Dictionary in [
			{"type": "sound", "name": "rock_hit", "mode": "every", "per": 1.0, "ph": 0.0, "at": [me.x, me.y], "reach": 30.0, "db": -10.0, "pitch": 1.37},
			{"type": "sound", "name": "dust_trickle", "mode": "near", "r": 6.0, "at": [me.x + 2.0, me.y], "pitch": 1.37},
			{"type": "sound", "name": "plank_creak", "mode": "enter", "rect": [me.x - 3.0, me.y - 3.0, me.x + 3.0, me.y + 3.0], "pitch": 1.37},
			{"type": "sound", "name": "steam_loop", "mode": "loop", "at": [me.x, me.y], "db": -10.0},
			{"type": "sound", "name": "steam_loop", "mode": "loop", "at": [me.x, me.y], "db": -10.0, "while": {"mover": "no_such_mover", "home": false}}]:
		var row := {"def": z, "area": "a0", "armed": true, "was_in": false, "n": null}
		if str(z.mode) == "loop":
			row["p3"] = pk.audio.emitter(str(z.name), Peak.v2(z.at), float(z.db), 30.0)
		pk.zones.sounds.append(row)
		rows.append(row)
	pk.child_entered_tree.connect(_count_sound)
	await step(int(hz * 3.5))
	pk.child_entered_tree.disconnect(_count_sound)
	var loud: float = (rows[3].p3 as AudioStreamPlayer3D).volume_db
	var hushed: float = (rows[4].p3 as AudioStreamPlayer3D).volume_db
	print("PROBE e7  heard %s; the open loop at %.1f dB (wants -6), the gated one at %.1f dB" % [_heard, loud, hushed])
	# (frog_croak and tin_boom, E7's new files, sound only once Godot has imported them: the editor does it on opening)
	var ok := int(_heard.get("rock_hit", 0)) >= 3 and int(_heard.get("rock_hit", 0)) <= 4 and int(_heard.get("dust_trickle", 0)) == 1
	ok = ok and int(_heard.get("plank_creak", 0)) == 1 and absf(loud + 6.0) < 0.5 and hushed < -70.0
	for row in rows:
		pk.zones.sounds.erase(row)
		if row.has("p3") and row.p3 != null:
			(row.p3 as Node).queue_free()
	c.queue_free()
	pk.player = null
	verdict("e7", ok)


# ---------------------------------------------------------------- E13

func _e13() -> void:
	var root := Node3D.new()
	world.add_child(root)
	pk.zones._effect(area("a4"), {"type": "spores", "rect": [0.0, 0.0, 4.0, 4.0], "lit_at": [[1.0, 1.0, 2.0, "#FFF0C8"], [3.0, 3.0, 1.5]]}, root)
	pk.zones._effect(area("a4"), {"type": "spores", "rect": [0.0, 0.0, 4.0, 4.0]}, root)
	var lit := root.get_child(0) as CPUParticles3D
	var flat := root.get_child(1) as CPUParticles3D
	var sm := lit.material_override as ShaderMaterial
	var ok := sm != null and int(sm.get_shader_parameter("lit_n")) == 2 and flat.material_override is StandardMaterial3D
	if sm != null:
		var at: PackedVector4Array = sm.get_shader_parameter("lit_at")
		var want := pk.global_transform * Vector3(1.0, 1.0, 0.0)
		print("PROBE e13  lit points %d, the first at %s (wants %s), r %.1f; the plain one %s" % [int(sm.get_shader_parameter("lit_n")),
			Vector3(at[0].x, at[0].y, at[0].z), want, at[0].w, flat.material_override.get_class()])
		ok = ok and Vector3(at[0].x, at[0].y, at[0].z).distance_to(want) < 0.01 and absf(at[0].w - 2.0) < 0.01
	root.free()
	verdict("e13", ok)


# ---------------------------------------------------------------- E15

func _e15() -> void:
	var told: Dictionary = {}
	var plain: Dictionary = {}
	for row: Dictionary in pk.zones.puffs:
		if told.is_empty():
			told = row
		elif plain.is_empty():
			plain = row
	if plain.is_empty():
		verdict("e15", false, "fewer than two puffballs")
		return
	(told.def as Dictionary)["turn"] = true  # (in memory only)
	told.erase("lid")  # (so its first frame reads its keys again)
	plain.erase("lid")
	var c := climber(Peak.v2(told.def.at) + Vector2(6.0, -1.0))
	await step(4)  # (its area wakes and is drawn)
	for i in 300:
		pk.zones._frame_puffs()
	var ty := (told.vis as Node3D).rotation.y - (told.rest_rot as Vector3).y
	var py := (plain.vis as Node3D).rotation.y - (plain.rest_rot as Vector3).y
	print("PROBE e15  the told ball turned %.2f rad toward a climber 6 m east (most 0.7); a plain one %.2f (turns: %s)" % [ty, py, plain.turns])
	(told.def as Dictionary).erase("turn")
	c.queue_free()
	pk.player = null
	if told.get("pore") != null:  # (since 12-09 a puffball with a pore turns that alone, 8 degrees at most)
		verdict("e15", float(told.yaw) > deg_to_rad(6.0) and float(told.yaw) <= deg_to_rad(8.1) and absf(ty) < 0.001, "the pore alone, %.1f degrees" % rad_to_deg(float(told.yaw)))
		return
	verdict("e15", ty > 0.5 and ty <= 0.701 and (absf(py) < 0.001 or bool(plain.turns)))


# ---------------------------------------------------------------- E1

func _e1() -> void:
	# two movers of the probe's own, built as an area's are (in a0's root, far under the course), each with every event
	var a := area("a0")
	var root: Node3D = pk._roots["a0"]
	var box := [[-0.5, -0.5], [0.5, -0.5], [0.5, 0.5], [-0.5, 0.5]]
	var cdef := {"id": "probe_cyc", "at": [0.0, -80.0], "shapes": [{"pts": box, "kind": "stone"}],
		"motion": {"type": "cycle", "to": [0.0, 1.5], "t_out": 0.5, "hold_out": 0.5, "t_in": 0.5, "hold_in": 0.5},
		"emit": [{"on": "start", "burst": "dust"}, {"on": "out_end", "burst": "dust"}, {"on": "in_end", "sound": "rock_hit"}, {"on": "take", "burst": "chalk"}]}
	var sdef := {"id": "probe_spin", "at": [6.0, -80.0], "shapes": [{"pts": box, "kind": "stone"}], "motion": {"type": "spin", "rpm": 10.0},
		"emit": [{"on": "tooth", "pitch_deg": 30.0, "burst": "sparks", "at": [1.0, 0.0]}, {"on": "always", "burst": "smoke", "turn": true, "at": [1.0, 0.0]}]}
	pk.things._build_mover(a, cdef, root)
	pk.things._build_mover(a, sdef, root)
	var cyc: Dictionary = pk.things.movers["probe_cyc"]
	var spin: Dictionary = pk.things.movers["probe_spin"]
	await step(1)  # (a spin's angle is the clock's from its first tick)
	pk.things.emits.clear()
	var secs := 2.0 * 3.0
	var a0 := float(spin.angle)
	await step(int(hz * secs))
	var turned := absf(rad_to_deg(float(spin.angle) - a0))
	var e: Dictionary = pk.things.emits
	print("PROBE e1  cycle (2 s a cycle) over %.1f s: start %d, out_end %d, in_end %d; spin turned %.0f deg: tooth %d" % [secs,
		int(e.get("probe_cyc:start", 0)), int(e.get("probe_cyc:out_end", 0)), int(e.get("probe_cyc:in_end", 0)), turned, int(e.get("probe_spin:tooth", 0))])
	var ok := true
	for k in ["start", "out_end", "in_end"]:
		if absi(int(e.get("probe_cyc:" + k, 0)) - 3) > 1:
			ok = false
	if absf(float(e.get("probe_spin:tooth", 0)) - turned / 30.0) > 1.5:
		ok = false
	var c := climber(Peak.v2(a.entry))
	await step(3)
	c.limbs[0].grab_other = cyc.nodes[0]  # (a hand on it, as a grab leaves it)
	await step(3)
	c.limbs[0].grab_other = null
	await step(3)
	c.limbs[0].grab_other = cyc.nodes[0]
	await step(3)
	c.limbs[0].grab_other = null
	print("PROBE e1  take: %d (two takes)" % int(e.get("probe_cyc:take", 0)))
	ok = ok and int(e.get("probe_cyc:take", 0)) == 2
	for m: Dictionary in [cyc, spin]:
		pk.things.movers.erase(m.id)
		for nd: Node in m.nodes:
			nd.queue_free()
	c.queue_free()
	pk.player = null
	verdict("e1", ok)


# ---------------------------------------------------------------- E6

func _e6() -> void:
	var br := {"per": 4.0, "lo": 0.3, "hi": 1.0, "ph": 1.0}
	var fl := {"per": 6.0, "lo": 0.0, "hi": 2.0, "ph": 2.0, "on": 0.5}
	var b0 := Peak.light_pulse(br, 1.0)
	var b1 := Peak.light_pulse(br, 3.0)
	var f_in := Peak.light_pulse(fl, 2.25)
	var f_out := Peak.light_pulse(fl, 4.0)
	var f_edge := Peak.light_pulse(fl, 2.02)
	var plain := 0
	for row: Array in pk._lights:
		if row.size() > 6 and (row[6] as Dictionary).is_empty() and not (row[0] as OmniLight3D).light_negative:
			plain += 1
	print("PROBE e6  breath %.2f at its start, %.2f halfway; flash %.2f in it, %.2f out of it, %.2f at its edge; %d of %d lights plain" % [
		b0, b1, f_in, f_out, f_edge, plain, pk._lights.size()])
	verdict("e6", absf(b0 - 0.3) < 0.01 and absf(b1 - 1.0) < 0.01 and absf(f_in - 2.0) < 0.01 and f_out == 0.0 and f_edge > 0.0 and f_edge < 2.0
		and plain > pk._lights.size() / 2)  # (the course has pulsing lights of its own by now)


# ---------------------------------------------------------------- E14

func _e14() -> void:
	var before := pk.zones.slot_puffs
	pk.zones._jaw_slots({"def": {"jaw": {"slots": [[0.0, -80.0], [1.0, -80.0, 0.3]]}}, "area": "a5"})
	pk.zones._jaw_slots({"def": {"jaw": {"open": 18}}, "area": "a5"})
	pk.zones._jaw_slots({"def": {}, "area": "a5"})
	print("PROBE e14  slot puffs %d (wants 2)" % (pk.zones.slot_puffs - before))
	verdict("e14", pk.zones.slot_puffs - before == 2)


# ---------------------------------------------------------------- E18

func _e18() -> void:
	var a := area("a0")
	var root: Node3D = pk._roots["a0"]
	var box := [[-0.5, -0.5], [0.5, -0.5], [0.5, 0.5], [-0.5, 0.5]]
	pk.things._build_mover(a, {"id": "probe_vert", "at": [0.0, -80.0], "shapes": [{"pts": box, "kind": "stone"}],
		"motion": {"type": "cycle", "to": [0.0, 3.0], "t_out": 2.0, "hold_out": 0.0, "t_in": 2.0, "hold_in": 0.0}}, root)
	var n := _follower({"how": "rattle", "mover": "probe_vert", "amp": 0.04}, Vector3(0.0, -76.0, -0.5))
	var before := pk.things.rattles
	var shook_up := 0
	var shook_down := 0
	var m: Dictionary = pk.things.movers["probe_vert"]
	var was_y := (m.offset as Vector2).y
	for i in int(hz * 8.0):
		await step(1)
		var y := (m.offset as Vector2).y
		var moved := n.position.distance_to(Vector3(0.0, -76.0, -0.5)) > 0.0001
		if moved and y > was_y:
			shook_up += 1
		if moved and y < was_y - 0.0005:
			shook_down += 1
		was_y = y
	var rises := pk.things.rattles - before
	print("PROBE e18  over 8 s (two rises): rattled %d, frames shaken rising %d, falling %d" % [rises, shook_up, shook_down])
	pk.things.movers.erase("probe_vert")
	for nd: Node in m.nodes:
		nd.queue_free()
	n.queue_free()
	pk.things.followers = pk.things.followers.filter(func(f): return f[0] != n)
	verdict("e18", rises >= 2 and rises <= 3 and shook_up > 100 and shook_down <= 1)  # (a third: it may start mid-rise)


# ---------------------------------------------------------------- E19

func _e19() -> void:
	var c := climber(Peak.v2(area("a0").entry) + Vector2(0.0, 30.0))
	await step(1)
	var com := pk.local_of(c.centre_of_mass())
	var row := {"def": {"type": "ride", "rect": [com.x - 1.0, com.y - 1.0, com.x + 1.0, com.y + 1.0], "funnel": {"x": com.x + 0.5, "v": -16.0}}, "area": "a0"}
	pk.zones.rides.append(row)
	var before := pk.zones.funnel_exits
	var most_in := 0.0
	var after_vx := -1.0
	for i in 40:
		await step(1)
		var inside := Peak.rect_has(row.def.rect, pk.local_of(c.centre_of_mass()))
		var vx := 0.0
		for b: RigidBody3D in c.bodies.values():
			vx = maxf(vx, absf(b.linear_velocity.x))
		if inside:
			most_in = maxf(most_in, vx)
		elif pk.zones.funnel_exits > before and after_vx < 0.0:
			after_vx = vx
	print("PROBE e19  sideways in the funnel up to %.2f m/s; the tick after it left %.2f m/s; exits %d" % [most_in, after_vx, pk.zones.funnel_exits - before])
	pk.zones.rides.erase(row)
	c.queue_free()
	pk.player = null
	verdict("e19", most_in > 1.0 and after_vx >= 0.0 and after_vx < 0.6 and pk.zones.funnel_exits - before == 1)


# ---------------------------------------------------------------- E2

func _e2() -> void:
	var a := area("a0")
	var root: Node3D = pk._roots["a0"]
	var c := climber(Peak.v2(a.entry))
	await step(30)
	var body := StaticBody3D.new()
	root.add_child(body)
	body.position = Vector3(0.0, -90.0, 0.0)
	pk.things.add_hold(body, {"type": "touch", "take": {"burst": "chalk", "sound": "rock_hit", "every": 0.5}}, Node3D.new(), Color.WHITE, Color.BLACK, a)
	var t0 := pk.things.takes
	c.limbs[0].grab_other = body
	await step(int(hz * 1.2))
	c.limbs[0].grab_other = null
	await step(2)
	var took := pk.things.takes - t0
	# a stand: a box round where the climber's left foot is now, then the same box again once the foot is off it
	var foot := pk.local_of(c.limb_end(2))
	var pts := PackedVector2Array([foot + Vector2(-0.5, -0.5), foot + Vector2(0.5, -0.5), foot + Vector2(0.5, -0.02), foot + Vector2(-0.5, -0.02)])
	var s0 := pk.things.stood
	pk.things.add_stand({"sound": "rock_hit", "gap": 0.2}, pts, a)
	await step(int(hz * 1.0))
	var stood := pk.things.stood - s0
	print("PROBE e2  takes %d in 1.2 s held (every 0.5: wants 3); stands %d while the foot stays (wants 1)" % [took, stood])
	pk.things.stands.pop_back()
	pk.things.holds.pop_back()
	body.queue_free()
	c.queue_free()
	pk.player = null
	verdict("e2", took == 3 and stood == 1)


# ---------------------------------------------------------------- E4

func _e4() -> void:
	var row := a_wind("a7")
	if row.is_empty():
		verdict("e4", false, "no gusting wind in a7")
		return
	var z: Dictionary = row.def
	var r: Array = z.rect
	var mid := Vector2((float(r[0]) + float(r[2])) * 0.5, (float(r[1]) + float(r[3])) * 0.5)
	var lean := _follower({"how": "wind", "mode": "lean", "amp": 12.0, "zone": [mid.x, mid.y]})
	var sock := _follower({"how": "wind", "mode": "sock", "amp": 60.0, "zone": [mid.x, mid.y]})
	var swing := _follower({"how": "wind", "mode": "swing", "amp": 10.0, "zone": [mid.x, mid.y]})
	var gu: Dictionary = z.gust
	var cyc := float(gu.get("on", 2.0)) + float(gu.get("off", 3.0))
	var side := -signf(Peak.v2(z.accel).x)
	var lean_in := 0.0
	var lean_out := 99.0
	var sock_in := 99.0
	var sock_out := 0.0
	var swing_most := 0.0
	for i in int(hz * cyc * 2.0):
		await step(1)
		var k := pk.zones._gust(z)
		var warn := pk.zones._gust_warn(z)
		if k >= 1.0:
			lean_in = maxf(lean_in, side * lean.rotation.z)
			sock_in = minf(sock_in, absf(sock.rotation.z))
		elif k <= 0.0 and not warn:
			lean_out = minf(lean_out, absf(lean.rotation.z))
			sock_out = maxf(sock_out, absf(sock.rotation.z))
		swing_most = maxf(swing_most, absf(swing.rotation.z))
	print("PROBE e4  lean %.1f deg in the gust, %.1f out of it; sock %.1f deg in it, %.1f out of it; swing up to %.1f deg" % [
		rad_to_deg(lean_in), rad_to_deg(lean_out), rad_to_deg(sock_in), rad_to_deg(sock_out), rad_to_deg(swing_most)])
	var ok := rad_to_deg(lean_in) > 10.0 and rad_to_deg(lean_out) < 0.5 and rad_to_deg(sock_in) < 5.0 and rad_to_deg(sock_out) > 55.0 and rad_to_deg(swing_most) > 5.0
	for n in [lean, sock, swing]:
		n.queue_free()
	pk.things.followers = pk.things.followers.filter(func(f): return not (f[0] in [lean, sock, swing]))
	# a flags wind pushes no one; a plain wind of the same push does
	var a0 := area("a0")
	var drift := []
	for look in ["flags", "wind"]:
		var c := climber(Peak.v2(a0.entry) + Vector2(0.0, 40.0))
		await step(1)
		var com := pk.local_of(c.centre_of_mass())
		var wz := {"type": "wind", "rect": [com.x - 5.0, com.y - 30.0, com.x + 5.0, com.y + 5.0], "accel": [8.0, 0.0], "look": look}
		var fx = pk.zones._wind_fx(a0, wz, pk._roots["a0"])
		var wrow := {"def": wz, "area": "a0", "fx": fx, "was": false}
		pk.zones.winds.append(wrow)
		await step(int(hz * 0.8))
		drift.append(pk.local_of(c.centre_of_mass()).x - com.x)
		pk.zones.winds.erase(wrow)
		if fx != null:
			(fx as Node).queue_free()
		c.queue_free()
		pk.player = null
		await step(1)
	print("PROBE e4  a falling climber's drift east in 0.8 s: flags %.2f m, plain wind %.2f m" % [drift[0], drift[1]])
	ok = ok and absf(float(drift[0])) < 0.15 and float(drift[1]) > 0.5
	verdict("e4", ok)


# ---------------------------------------------------------------- E8

func _e8() -> void:
	var n := _follower({"how": "slide", "mover": "", "to": [1.0, 0.0], "period": 2.0, "show": [-1.0, -2.0, 0.5, 2.0]}, Vector3(0, 0, -1))
	var seen_in := 0
	var seen_out := 0
	var hid_in := 0
	for i in int(hz * 2.0):
		await step(1)
		var inside := n.position.x <= 0.5
		if n.visible and not inside:
			seen_out += 1
		if n.visible and inside:
			seen_in += 1
		if not n.visible and inside and n.position.x < 0.45:
			hid_in += 1
	print("PROBE e8  frames seen inside its window %d, outside %d, hidden well inside %d" % [seen_in, seen_out, hid_in])
	n.queue_free()
	pk.things.followers = pk.things.followers.filter(func(f): return f[0] != n)
	verdict("e8", seen_in > 30 and seen_out <= 1 and hid_in == 0)


# ---------------------------------------------------------------- E9

func _e9() -> void:
	var a := area("a0")
	var root: Node3D = pk._roots["a0"]
	var box := [[-0.6, -0.4], [0.6, -0.4], [0.6, 0.4], [-0.6, 0.4]]
	pk.things._build_body(a, {"id": "probe_car", "at": [0.0, -90.0], "shapes": [{"pts": box, "kind": "stone"}], "mass": 20.0,
		"hinge": [0.0, -88.0], "emit": [{"on": "turn", "over": 10.0, "burst": "flakes", "every": 0.3}]}, root)
	var b: Dictionary = pk.things.bodies["probe_car"]
	var rb: RigidBody3D = b.rb
	var door := _follower({"how": "lag", "body": "probe_car", "lag": 0.3}, Vector3(0.6, -90.0, -0.5))
	await step(2)
	var most_gap := 0.0
	var off_most := 0.0
	var turned := 0.0
	for i in int(hz * 2.0):
		if i < int(hz * 0.4):
			rb.angular_velocity = Vector3(0, 0, 2.5)  # (swung hard at first, as a gust would)
		await step(1)
		turned = maxf(turned, absf(rb.rotation.z))
		most_gap = maxf(most_gap, absf(angle_difference(rb.rotation.z, door.rotation.z)))
		var want := Vector2(rb.position.x, rb.position.y) + Vector2(0.6, 0.0).rotated(rb.rotation.z)
		off_most = maxf(off_most, Vector2(door.position.x, door.position.y).distance_to(want))
	var e: Dictionary = (b.def.emit as Array)[0]
	print("PROBE e9  the car swung up to %.1f deg; the door rode it within %.3f m, turning up to %.1f deg behind it; the car's turn event set for %.2f" % [
		rad_to_deg(turned), off_most, rad_to_deg(most_gap), float(e.get("_next", 0.0))])
	# (the probe draws before its physics step, so the car has moved one step on since: a few cm at its fastest)
	var ok := off_most < 0.06 and rad_to_deg(most_gap) > 2.0 and float(e.get("_next", 0.0)) > 0.0
	door.queue_free()
	pk.things.followers = pk.things.followers.filter(func(f): return f[0] != door)
	pk.things.bodies.erase("probe_car")
	if rb.has_meta("peak_joint"):
		pk.things._release_joint(rb.get_meta("peak_joint"))
	rb.queue_free()
	verdict("e9", ok)


# ---------------------------------------------------------------- E10

func _e10() -> void:
	var c := climber(Peak.v2(area("a0").entry))
	await step(2)
	var me := pk.player_at()
	var n := Node3D.new()
	var parts := {}
	for nm in ["head", "lids", "ear", "hoof"]:
		var p := Node3D.new()
		p.name = nm
		n.add_child(p)
		parts[nm] = p
	world.add_child(n)
	n.position = Vector3(me.x - 2.0, me.y, -0.5)
	pk.things.followers.append([n, {"how": "rig", "parts": [{"node": "head", "do": "turn", "amp": 30.0}, {"node": "lids", "do": "blink", "per": 1.0},
		{"node": "ear", "do": "twitch", "per": 1.0, "axis": "z"}, {"node": "hoof", "do": "stamp", "r": 4.0, "per": 1.0}, {"node": "tail", "do": "twitch"}]},
		n.position, 0.0, 1.0])
	var head_most := 0.0
	var lids_hidden := 0
	var lids_shown := 0
	var ear_most := 0.0
	var hoof_most := 0.0
	for i in int(hz * 3.0):
		await step(1)
		head_most = maxf(head_most, (parts.head as Node3D).rotation.y)
		if (parts.lids as Node3D).visible:
			lids_shown += 1
		else:
			lids_hidden += 1
		ear_most = maxf(ear_most, absf((parts.ear as Node3D).rotation.z))
		hoof_most = maxf(hoof_most, (parts.hoof as Node3D).position.y)
	print("PROBE e10  head turned up to %.1f deg toward him (east); lids shown %d / hidden %d frames; ear up to %.1f deg; hoof up to %.2f m; parts found %d of 5" % [
		rad_to_deg(head_most), lids_shown, lids_hidden, rad_to_deg(ear_most), hoof_most, (pk.things.followers.back()[1]._parts as Array).size()])
	var ok := rad_to_deg(head_most) > 20.0 and lids_shown > 5 and lids_hidden > lids_shown * 3 and rad_to_deg(ear_most) > 15.0 and hoof_most > 0.08
	ok = ok and (pk.things.followers.back()[1]._parts as Array).size() == 4
	pk.things.followers = pk.things.followers.filter(func(f): return f[0] != n)
	n.queue_free()
	c.queue_free()
	pk.player = null
	verdict("e10", ok)


# ---------------------------------------------------------------- E16

func _e16() -> void:
	var h: Dictionary = {}
	for hh: Dictionary in pk.things.holds:
		if str(hh.type) == "crumble" and str(hh.area) == "a9" and hh.vis is Node3D:
			h = hh
			break
	if h.is_empty():
		verdict("e16", false, "no a9 breakable")
		return
	var def: Dictionary = h.def
	def["grow"] = 1.5  # (in memory only; it may be the kind's own, shared: taken off after)
	h.break_at = -1.0
	h.back_at = pk.clock + 2.0
	(h.body as CollisionObject3D).collision_layer = 0
	(h.vis as Node3D).visible = false
	await step(int(hz * 0.4))
	var hidden_early := not (h.vis as Node3D).visible
	await step(int(hz * 0.9))
	var mid_scale := (h.vis as Node3D).scale.y
	var shown_mid := (h.vis as Node3D).visible
	await step(int(hz * 0.9))
	var after := (h.vis as Node3D).scale
	print("PROBE e16  hidden before its grow %s; half way: shown %s, %.2f of its length; after: %s, solid again %s" % [hidden_early, shown_mid, mid_scale, after,
		(h.body as CollisionObject3D).collision_layer != 0])
	def.erase("grow")
	verdict("e16", hidden_early and shown_mid and mid_scale > 0.1 and mid_scale < 0.9 and after.is_equal_approx(Vector3.ONE) and (h.body as CollisionObject3D).collision_layer != 0)


# ---------------------------------------------------------------- E11

func _e11() -> void:
	var root := Node3D.new()
	world.add_child(root)
	var before := pk.zones.fall_sheets.size()
	pk.zones._effect(area("a0"), {"type": "waterfall", "rect": [0.0, -81.0, 6.0, -79.0], "path": [[0.0, -80.0], [3.0, -80.2], [6.0, -80.6]],
		"width": 0.3, "quiet": true, "through": true}, root)
	var ok := pk.zones.fall_sheets.size() == before + 1
	if ok:
		var sh: Dictionary = pk.zones.fall_sheets.back()
		var box := ((sh.node as MeshInstance3D).mesh as ArrayMesh).get_aabb()
		var g := float((sh.mat as ShaderMaterial).get_shader_parameter("fall_g"))
		print("PROBE e11  the ribbon spans x %.2f..%.2f, y %.2f..%.2f, %.2f m long, fall_g %.1f" % [box.position.x, box.end.x, box.position.y, box.end.y, float(sh.len), g])
		ok = box.position.x < 0.0 and box.end.x > 6.0 and box.position.y > -81.0 and box.end.y < -79.7 and g == 0.0 and absf(float(sh.len) - 6.05) < 0.4  # (12-16: a stream runs a little past both its ends)
		pk.zones.fall_sheets.pop_back()
	root.free()
	verdict("e11", ok)


# ---------------------------------------------------------------- E12

func _e12() -> void:
	var rope: Dictionary = {}
	for r: Dictionary in pk.things.ropes:
		if str(r.kind) == "banner" and not bool(r.planks) and (r.segs as Array).size() >= 3:
			rope = r
			break
	if rope.is_empty():
		verdict("e12", false, "no banner rope")
		return
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for sg: RigidBody3D in rope.segs:
		lo = lo.min(Vector2(sg.position.x, sg.position.y))
		hi = hi.max(Vector2(sg.position.x, sg.position.y))
	pk.things.set_area_active(str(rope.area), true)
	var rect := [lo.x - 1.0, lo.y - 1.0, hi.x + 1.0, hi.y + 1.0]
	var own: Array = pk.zones.winds  # (the course's own gusts blow on it too: still for this)
	pk.zones.winds = []
	await step(int(hz * 8.0))
	var moved := []
	for share in [0.0, 1.0]:
		var wz := {"type": "wind", "rect": rect, "accel": [6.0, 0.0], "look": "none", "gust": {"on": 2.0, "off": 2.0, "phase": -pk.clock, "warn": 0.8}}
		if share > 0.0:
			wz["ropes"] = share
		var wrow := {"def": wz, "area": str(rope.area), "fx": null, "was": false}
		pk.zones.winds.append(wrow)
		var x0 := 0.0
		for sg: RigidBody3D in rope.segs:
			x0 += sg.position.x
		await step(int(hz * 1.2))
		var x1 := 0.0
		for sg: RigidBody3D in rope.segs:
			x1 += sg.position.x
		moved.append((x1 - x0) / float((rope.segs as Array).size()))
		pk.zones.winds.erase(wrow)
		await step(int(hz * 8.0))
	pk.zones.winds = own
	print("PROBE e12  %s's pieces moved east %.3f m in a gust without ropes, %.3f m with" % [rope.id, moved[0], moved[1]])
	verdict("e12", float(moved[1]) - absf(float(moved[0])) > 0.5)  # (a long line still sways by itself: the gust must beat that)
