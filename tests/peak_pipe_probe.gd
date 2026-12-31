extends Node
## THE PIPES OVER A SECOND (notes 159, 202 and 203, the CODE-ZONES thread of the 11-28 change pass): a limp climber
## is dropped into every pipe on the mountain (the waterworks' whirlpool in a1, the temple's void in a5) from a
## spread of spots, and followed: how long from caught to out, that it is drawn (not a one-frame move), that it
## comes out where the pipe's `to` is, moving, whole and not still carried; for the void, that the dog's jaw was
## found, opened and went back to rest.
##   gdl.sh 600 --headless --path . res://tests/peak_pipe_probe.tscn [-- --each=10]
const ClimberScript := preload("res://climber/climber.gd")
const Drivers := preload("res://climber/drivers.gd")


func _ready() -> void:
	var each := 10
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--each="):
			each = int(a.get_slice("=", 1))
	var world := Node3D.new()
	add_child(world)
	var pk := Peak.new()
	world.add_child(pk)
	pk.setup(null)
	pk.begin()
	pk.dev_warp = true
	var hz := Engine.physics_ticks_per_second
	for i in 4:
		await get_tree().physics_frame
	var bad := 0
	var n := 0
	for row: Dictionary in pk.zones.pipes:
		var z: Dictionary = row.def
		var look := str(z.get("look", "")) if str(z.get("look", "")) != "" else "waterworks"
		var rect: Array = z.rect
		var to := Peak.v2(z.to)
		var times: Array = []
		var off_worst := 0.0
		var moves_worst := 0.0
		var jaw_open_worst := 0.0
		var jaw_rest_ok := true
		var jaw_found := false
		for k in each:
			n += 1
			var fx := lerpf(float(rect[0]) + 0.6, float(rect[2]) - 0.6, (float(k) + 0.5) / float(each))
			var drop := Vector2(fx, float(rect[3]) + 1.2) if look == "void" else Vector2(fx, float(rect[3]) - 0.25)  # (into the swirl itself)
			var c: Climber = ClimberScript.new()
			c.climber_id = 900 + n
			add_child(c)
			c.build(pk.world_of(drop - Vector2(0, 1.0)), world, null)
			c.driver = Drivers.ScriptDriver.new()
			pk.on_player(c, true)
			c.release_all()
			for l in c.limbs:
				l.regrip = 99.0
			var t := 0.0
			var caught_at := -1.0
			var out_at := -1.0
			var last := c.centre_of_mass()
			var biggest_step := 0.0
			var shown_steps := 0
			var jaw: Array = []
			var jaw_rest := Transform3D()
			var jaw_max := 0.0
			while t < 8.0:
				pk.tick(1.0 / hz)
				pk.zones._frame_jaws(1.0 / hz)
				await get_tree().physics_frame
				t += 1.0 / hz
				var com := c.centre_of_mass()
				if pk.zones.pipe_busy() and caught_at < 0.0:
					caught_at = t
					if look == "void":
						jaw = pk.zones._jaw_of(row)
						if not jaw.is_empty():
							jaw_found = true
							jaw_rest = jaw[1]
				if caught_at >= 0.0 and out_at < 0.0:
					if (c.bodies["chest"] as RigidBody3D).visible:
						biggest_step = maxf(biggest_step, com.distance_to(last))  # (a drawn step: no jump while seen)
						shown_steps += 1
					if not jaw.is_empty():
						jaw_max = maxf(jaw_max, ((jaw[0] as Node3D).transform.origin - jaw_rest.origin).length())
					if not pk.zones.pipe_busy():
						out_at = t
						var o := pk.local_of(com).distance_to(to)
						off_worst = maxf(off_worst, o)
						var ok := not c.carried and c.velocity().length() > 0.5 and c.worst_joint_gap() < 0.2 and o < 1.0  # (falling fast he is stretched as he is let go; whole again is judged below)
						if not ok:
							bad += 1
							print("PIPE %s drop %d: out wrong: carried %s, speed %.2f, joints %.2f, %.2f m from the mouth" % [look, k, c.carried, c.velocity().length(), c.worst_joint_gap(), o])
				last = com
				if out_at >= 0.0 and t > out_at + 0.25 and t <= out_at + 0.25 + 1.0 / hz and c.worst_joint_gap() > 0.06:
					bad += 1
					print("PIPE %s drop %d: still pulled apart %.2f m a quarter second after" % [look, k, c.worst_joint_gap()])
				if out_at >= 0.0 and t > out_at + 1.4:
					break
			if caught_at < 0.0 or out_at < 0.0:
				bad += 1
				print("PIPE %s drop %d at x %.1f: never %s" % [look, k, fx, "caught" if caught_at < 0.0 else "let out"])
			else:
				times.append(out_at - caught_at)
				moves_worst = maxf(moves_worst, biggest_step)
				if shown_steps < int(0.4 * hz):
					bad += 1
					print("PIPE %s drop %d: drawn only %d ticks" % [look, k, shown_steps])
			if not jaw.is_empty():
				jaw_open_worst = maxf(jaw_open_worst, jaw_max)
				jaw_rest_ok = jaw_rest_ok and (jaw[0] as Node3D).transform.is_equal_approx(jaw_rest)
			c.remove()
			for i in int(1.7 * hz):  # (a pipe rests 1.5 s after it lets one out)
				pk.tick(1.0 / hz)
				await get_tree().physics_frame
		var lo := 99.0
		var hi := 0.0
		for v in times:
			lo = minf(lo, v)
			hi = maxf(hi, v)
		var line := "PIPE %s (%s): %d of %d drops in and out; caught to out %.2f to %.2f s; out %.2f m from its mouth at worst; biggest drawn step %.2f m a tick" % [
			look, str(row.area), times.size(), each, lo, hi, off_worst, moves_worst]
		if look == "void":
			line += "; the jaw %s, opened %.2f m, back at rest %s" % ["found" if jaw_found else "NOT FOUND", jaw_open_worst, jaw_rest_ok]
			# (only the temple's void is a dog's mouth)
			if (str(row.area) == "a5" and not jaw_found) or (jaw_found and jaw_open_worst < 0.1) or not jaw_rest_ok:
				bad += 1
		if times.size() < each or lo < 0.8 or hi > 1.3 or moves_worst > 0.5:
			bad += 1
		print(line)
	print("PIPE PROBE: %d drops into %d pipes -> %s" % [n, pk.zones.pipes.size(), "PASS" if bad == 0 else "FAIL (%d)" % bad])
	get_tree().quit()
