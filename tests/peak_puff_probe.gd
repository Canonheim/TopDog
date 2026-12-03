extends Node
## THE PUFFBALLS POP AND GROW BACK (note 197, the CODE-ZONES thread of the 11-28 change pass), on the lab's puffball
## (tests/peak_lab): a climber is put on it, and the ball is read every tick: it swells, its eye shuts, it bursts flat
## within PUFF_POP_S, lies a skin until the last PUFF_GROW_S of its respawn, grows back round by its time, and throws
## only once whole (a climber held on it while it grows is not thrown).
##   gdl.sh 300 --headless --path . res://tests/peak_puff_probe.tscn
const ClimberScript := preload("res://climber/climber.gd")
const Drivers := preload("res://climber/drivers.gd")
var fails := 0


func _check(what: String, ok: bool, detail = "") -> void:
	print("%s  %s  [%s]" % ["PASS" if ok else "FAIL", what, str(detail)])
	if not ok:
		fails += 1


func _ready() -> void:
	var world := Node3D.new()
	add_child(world)
	var pk := Peak.new()
	world.add_child(pk)
	pk.course_dir = "res://tests/peak_lab/"
	pk.setup(null)
	pk.begin()
	pk.dev_warp = true
	var hz := Engine.physics_ticks_per_second
	var row: Dictionary = pk.zones.puffs[0]
	var at := Peak.v2(row.def.at)
	var ball: Node3D = row.vis
	var rest: Vector3 = row.rest_scale
	var respawn := float(row.def.get("respawn", 4.0))
	var c: Climber = ClimberScript.new()
	c.climber_id = 950
	add_child(c)
	c.build(pk.world_of(at + Vector2(0, float(row.def.r) + 0.05)), world, null)
	c.driver = Drivers.ScriptDriver.new()
	pk.on_player(c, true)
	var t := 0.0
	var popped_t := -1.0
	var peak_swell := 0.0
	var flattest := 9.0
	var skin_mid := 0.0
	var whole_at := -1.0
	var whole_h := 0.0
	var lid: Node3D = ball.find_child("puffball_lid", true, false) as Node3D
	var lid_pop := 0.0
	var lid_skin := 0.0
	var lid_whole := -1.0
	var throws := 0
	var thrown_during_grow := false
	var was_back := -1.0
	while t < respawn + 1.5:
		# (held on it the whole time: a touch while it grows back must not throw)
		if popped_t >= 0.0 and t - popped_t > 0.5:
			var d := pk.world_of(at + Vector2(0, float(row.def.r) * 0.6)) - c.centre_of_mass()
			var p := c.pose()
			for k in range(0, p.size(), 3):
				p[k] += d.x
				p[k + 1] += d.y
			c.apply_pose(p)
			for b: RigidBody3D in c.bodies.values():
				b.linear_velocity = Vector3.ZERO
		pk.tick(1.0 / hz)
		pk.zones._frame_puffs()
		await get_tree().physics_frame
		t += 1.0 / hz
		var back := float(row.back)
		if back >= 0.0 and was_back < 0.0:
			throws += 1
			if popped_t < 0.0:
				popped_t = t
			elif whole_at < 0.0:
				thrown_during_grow = true
		was_back = back
		if popped_t < 0.0:
			continue
		var since := t - popped_t
		var sy := ball.scale.y / rest.y
		if since < PeakZones.PUFF_POP_S * 0.45:
			peak_swell = maxf(peak_swell, ball.scale.x / rest.x)
		if lid != null and since > PeakZones.PUFF_POP_S * 0.55 and since < PeakZones.PUFF_POP_S:
			lid_pop = maxf(lid_pop, rad_to_deg(lid.rotation.x))
		if lid != null and absf(since - 2.0) < 0.5 / hz:
			lid_skin = rad_to_deg(lid.rotation.x)
		if since > PeakZones.PUFF_POP_S and since < respawn - PeakZones.PUFF_GROW_S - 0.1:
			flattest = minf(flattest, sy)
		if absf(since - (respawn - PeakZones.PUFF_GROW_S * 0.5)) < 0.5 / hz:
			skin_mid = sy
		if whole_at < 0.0 and back < 0.0 and since > PeakZones.PUFF_POP_S:
			whole_at = since
			whole_h = sy
			if lid != null:
				lid_whole = rad_to_deg(lid.rotation.x)
	_check("197: touched, it pops and throws", popped_t >= 0.0, "at %.2f s" % popped_t)
	_check("197: the pop swells it a touch first", peak_swell > 1.05, "%.2f of its size" % peak_swell)
	_check("197: it bursts to a flat skin and lies so", flattest < 0.4, "%.2f of its height" % flattest)
	_check("197: half way through growing back it is part grown", skin_mid > flattest + 0.1 and skin_mid < 0.95, "%.2f of its height" % skin_mid)
	_check("197: whole again on its old clock", absf(whole_at - respawn) < 0.05 and absf(whole_h - 1.0) < 0.01, "whole at %.2f s (respawn %.1f s), height %.2f" % [whole_at, respawn, whole_h])
	_check("197: the model has its eyelid (puffball_lid)", lid != null)
	_check("197: the lid snaps shut in the pop and stays shut on the skin", lid_pop > 39.0 and lid_skin > 39.0, "%.0f deg in the pop, %.0f on the skin" % [lid_pop, lid_skin])
	_check("197: the eye is open again once it's whole", lid_whole >= 0.0 and lid_whole < 0.5, "%.1f deg" % lid_whole)
	_check("197: held on it while it grows back, it doesn't throw until whole", not thrown_during_grow, "throws %d" % throws)
	print("PUFF PROBE: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	get_tree().quit(fails)
