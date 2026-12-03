extends Node
## THE HOIST'S LINES (note 150, the COURSE-a1 thread, 11-29): the first decos on the "hang" follow. With the lift
## running, each line's top must stay at the sheave (y 14.4, a1's 31.4 moved) and its foot on its weight (the
## counterweight's socket, the bucket's yoke) through the whole travel; the sheave turns as fast as the line runs.
##   Godot_console.exe --headless --path . res://tests/peak_a1_hoist_probe.tscn
const ClimberScript := preload("res://climber/climber.gd")
const Drivers := preload("res://climber/drivers.gd")


func _ready() -> void:
	var world := Node3D.new()
	add_child(world)
	var pk := Peak.new()
	world.add_child(pk)
	pk.setup(null)
	pk.begin()
	pk.dev_warp = true
	var hz := Engine.physics_ticks_per_second
	var c: Climber = ClimberScript.new()
	c.climber_id = 701
	add_child(c)
	c.build(pk.world_of(Vector2(-255.0, 10.5)), world, null)  # on El Cubo's station deck, by the hoistway
	c.driver = Drivers.ScriptDriver.new()
	pk.on_player(c, true)
	for i in 30:
		pk.tick(1.0 / hz)
		await get_tree().physics_frame
	var lines: Array = []
	var sheave: Array = []
	for f in pk.things.followers:
		var how: Dictionary = f[1]
		if str(how.how) == "hang" and str(how.mover) in ["cubo_peso", "cubo"]:
			lines.append(f)
		if str(how.how) == "roll" and str(how.mover) == "cubo_peso":
			sheave.append(f)
	print("HOIST lines found %d, sheave found %d" % [lines.size(), sheave.size()])
	var worst_top := 0.0
	var foot_gap := {}
	var spin_err := 0.0
	var t := 0.0
	var next := 0.0
	while t < 26.0:
		pk.tick(1.0 / hz)
		pk.things.frame(1.0 / hz)  # (the game frames its followers from main's frame; headless, the probe does)
		await get_tree().physics_frame
		t += 1.0 / hz
		for f in lines:
			var n: Node3D = f[0]
			var top := pk.local_of(Vector2(0.0, (n.global_transform * Vector3(0, 0.5, 0)).y)).y
			var foot := pk.local_of(Vector2(0.0, (n.global_transform * Vector3(0, -0.5, 0)).y)).y
			var m: Dictionary = pk.things.movers[str(f[1].mover)]
			var wy := float((m.home as Vector2).y + (m.offset as Vector2).y)
			worst_top = maxf(worst_top, absf(top - 14.4))
			var gap := foot - wy
			var k := str(f[1].mover)
			if not foot_gap.has(k):
				foot_gap[k] = [gap, gap]
			foot_gap[k] = [minf(foot_gap[k][0], gap), maxf(foot_gap[k][1], gap)]
			if t >= next:
				print("HOIST t %.1f %s: top %.3f foot %.3f weight at %.3f (foot - weight %.3f)" % [t, k, top, foot, wy, gap])
		for f in sheave:
			var m: Dictionary = pk.things.movers["cubo_peso"]
			var want := float(f[3]) - ((m.offset as Vector2).x + (m.offset as Vector2).y) / 1.25
			spin_err = maxf(spin_err, absf((f[0] as Node3D).rotation.z - want))
		if t >= next:
			next += 2.0
	for k in foot_gap:
		print("HOIST %s: foot - weight ranges %.3f .. %.3f over the travel (%.3f)" % [k, foot_gap[k][0], foot_gap[k][1], foot_gap[k][1] - foot_gap[k][0]])
	var ok := lines.size() == 2 and sheave.size() == 1 and worst_top < 0.02 and spin_err < 0.01
	for k in foot_gap:
		ok = ok and foot_gap[k][1] - foot_gap[k][0] < 0.02
	print("HOIST tops off the sheave by at most %.3f m; the sheave's turn off the line's by at most %.4f rad" % [worst_top, spin_err])
	print("HOIST VERDICT: %s" % ("true" if ok else "false"))
	c.remove()
	get_tree().quit()
