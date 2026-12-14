extends "res://tests/battery.gd"
## Headless CPU comparisons. Run at --fixed-fps 120 with -- --no-steam.
## Medians of repeated batches, not predictions of frame rate or network latency.
func _ready() -> void:
	seed(117)
	Game.grow_spawns = false
	world = Node3D.new()
	add_child(world)
	await frames(2)
	var c := Climber.new()
	add_child(c)
	c.build(Vector2.ZERO, world, Wardrobe.model({}))
	c.driver = Drivers.ScriptDriver.new()
	var p := c.pose()
	t("visual wrappers present", c.presentation.wraps.size() >= 12)
	_measure("grip_draw", 1000, func(): c.presentation.draw(1.0 / 120.0))
	_measure("joints", 500, func(): c._tick_joints(false, 1.0 / 120.0))
	_measure("serialized_bounds", 1000, func(): c.pose_bounds(c.pose()))
	_measure("hud_bounds", 1000, func(): c.hud_bounds())
	var error := 0.0
	for trial in 128:
		var q := p.duplicate()
		for i in range(0, q.size(), 3):
			q[i] += randf_range(-4.0, 4.0)
			q[i+1] += randf_range(-12.0, 150.0)
			q[i+2] = randf_range(-PI, PI)
		c.apply_pose(q)
		var ref := c.pose_bounds(c.pose())
		var actual := c.hud_bounds()
		error = maxf(error, maxf(ref.position.distance_to(actual.position), ref.end.distance_to(actual.end)))
	t("HUD bounds match simulated poses", error < 0.0001, error)
	c.apply_pose(p)
	_measure("centre", 2000, func(): c.centre_of_mass())
	var g := Game.new()
	add_child(g)
	g.world = world
	var puppet := spawn(Vector2(3.0, 1.0))
	puppet.make_puppet()
	g.climbers[1] = puppet
	g._now = 2.0
	g._puppet_buf[1] = []
	for i in 12:
		g._puppet_buf[1].append([i * 0.03, p])
	g._tick_puppets()
	_measure("idle_puppet", 2000, func(): g._tick_puppets())
	g.climbers.clear()
	g.queue_free()
	c.remove()
	puppet.remove()
	await frames(2)
	var pk := _peak("res://tests/peak_lab/")
	var player := _peak_climber(pk, -70, 6)
	for i in 10:
		pk.tick(1.0 / 120.0)
	_measure("peak_zones", 200, func(): pk.zones.tick(1.0 / 120.0))
	t("finite Peak body", finite_body(player))
	pk.leave()
	await _clear()
	print("RESULT fails=", fails)
	get_tree().quit(fails)

func _measure(label: String, count: int, work: Callable) -> void:
	var batches: Array[float] = []
	for batch in 10:
		var start := Time.get_ticks_usec()
		for i in count:
			work.call()
		if batch > 0:
			batches.append(float(Time.get_ticks_usec() - start) / count)
	batches.sort()
	print("BENCH %s median_us=%.3f" % [label, batches[4]])
