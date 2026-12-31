extends Node3D
## THE FIRST TICKS OF A TIE (12-31): a climber who catches somebody already moving must not be sent a shove for it. What a
## tie sends leaves out the weight it carries, reckoned from the held point's speed smoothed; that began at nothing, so
## the first tick read a jump from standing to full speed. Steady speed, no pull: nothing may be sent.
##   Godot --headless --path . res://tests/link_start_probe.tscn
const ClimberScript = preload("res://climber/climber.gd")
const Drivers = preload("res://climber/drivers.gd")


func _ready() -> void:
	var pair: Array = []
	for n in 2:
		var c: Climber = ClimberScript.new()
		c.climber_id = n + 1
		add_child(c)
		c.build(Vector2(n * 3.0, 1.0), self, null)
		c.driver = Drivers.ScriptDriver.new()
		pair.append(c)
	await get_tree().physics_frame
	var a: Climber = pair[0]
	var dt := 1.0 / Engine.physics_ticks_per_second
	var st: Dictionary = a.limbs[0]
	st.load_hanging = false
	var worst := 0.0
	for i in 30:
		var m := {"speed": Vector3(4.0, 0, 0), "point": Vector3.ZERO, "at": Vector3.ZERO}
		a._send_link(st, Vector3.ZERO, m, pair[1], true, false, dt)
		worst = maxf(worst, (st.load_force as Vector3).length() / (a.total_mass * 9.8))
	print("LINK START worst push sent for a steady 4 m/s: %.3f body weights" % worst)
	# ... and a real change of speed still counts.
	var kick := 0.0
	for i in 30:
		a._send_link(st, Vector3.ZERO, {"speed": Vector3(6.0, 0, 0), "point": Vector3.ZERO, "at": Vector3.ZERO}, pair[1], true, false, dt)
		kick = maxf(kick, (st.load_force as Vector3).length() / (a.total_mass * 9.8))
	print("LINK START a real jump of 2 m/s sends %.3f" % kick)
	var ok := worst < 0.001 and kick > 0.01
	print("LINK START: ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)
