extends Node
## COURSE-a4's probe for 4.9, LOS OJOS (note 235, 12-09: the low ceiling and the dome re-cut as one natural solid, the
## maker's jardin_roof_ojos held outline). Eye A and eye B, the two you need, read from a4.json with the vines over them
## (ojo_ra, ojo_rb). A real climber, limp, is let go with its head just under each vine's end at a few offsets either side
## of its line; it falls onto that vine's eye and is thrown.
##   eye A: the throw must carry its middle up into the dome through the line of its two catching vines (ojo_ca0, ojo_ca1,
##     the middle of the pair) between their feet and the dome's roof, as a4.py works it (15 .. 30 degrees);
##   eye B: the throw must carry it over the end of the exit's sill (x -283.2) and bring it down on the sill or on the
##     two roots over the sill's end (ojo_cb0, ojo_cb1).
## Prints each throw (its angle, where it tops out, where it ends) and a verdict.
##   Godot_console.exe --headless --path . res://tests/peak_a4_ojos_probe.tscn
const ClimberScript := preload("res://climber/climber.gd")
const Drivers := preload("res://climber/drivers.gd")
const MAX_S := 14.0
const DX := [-0.15, -0.08, 0.0, 0.08]


func _ready() -> void:
	var c0 := JSON.parse_string(FileAccess.get_file_as_string("res://stages/peak/course/a4.json")) as Dictionary
	var ropes := {}
	for r in c0.ropes:
		ropes[str(r.id)] = r
	var ca0: Dictionary = ropes["ojo_ca0"]
	var ca1: Dictionary = ropes["ojo_ca1"]
	var cx := (float(ca0.at[0]) + float(ca1.at[0])) * 0.5
	var cfoot := float(ca0.at[1]) - float(ca0.len)
	var ctop := float(ca0.at[1])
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
	var ok := 0
	var n := 0
	for which in ["A", "B"]:
		var r: Dictionary = ropes["ojo_ra" if which == "A" else "ojo_rb"]
		var rx := float(r.at[0])
		var rend := float(r.at[1]) - float(r.len)
		for dx in DX:
			n += 1
			var c: Climber = ClimberScript.new()
			c.climber_id = 800 + n
			add_child(c)
			c.build(pk.world_of(Vector2(rx + float(dx), rend - 1.45)), world, null)
			c.driver = Drivers.ScriptDriver.new()
			pk.on_player(c, true)
			c.release_all()
			var t := 0.0
			var thrown := ""
			var angle := 0.0
			var cross := ""
			var top := -INF
			var prev := pk.local_of(c.centre_of_mass())
			var still := 0.0
			while t < MAX_S:
				pk.tick(1.0 / hz)
				await get_tree().physics_frame
				t += 1.0 / hz
				var p := pk.local_of(c.centre_of_mass())
				var v := (p - prev) * float(hz)
				if thrown == "" and v.length() > 3.0 and v.y > 1.0 and t < 3.0:
					angle = rad_to_deg(atan2(-v.x, v.y))
					thrown = "thrown %.1f deg west at %.2f m/s" % [angle, v.length()]
				if thrown != "":
					top = maxf(top, p.y)
				if thrown != "" and which == "A" and cross == "" and p.x <= cx and prev.x > cx:
					if p.y > cfoot - 0.6 and p.y < ctop:
						cross = "crosses the dome's vines with its middle at y %.2f (the vines %.1f .. %.1f)" % [p.y, cfoot, ctop]
					else:
						cross = "MISSES the dome's vines: its middle at y %.2f" % p.y
				if thrown != "" and which == "B" and cross == "" and p.x <= -283.2 and prev.x > -283.2:
					cross = "passes the sill's end (x -283.2) with its middle at y %.2f" % p.y
				prev = p
				if c.linear_speed() < 0.1:
					still += 1.0 / hz
					if still > 2.0:
						break
				else:
					still = 0.0
			var e := pk.local_of(c.centre_of_mass())
			var good := thrown != "" and angle > 12.0 and angle < 38.0
			var where := ""
			if which == "A":
				good = good and cross.begins_with("crosses")
			else:
				var on_sill := e.x > -294.0 and e.x < -283.0 and e.y > 364.0 and e.y < 366.6
				var on_roots := c.is_attached() and e.x < -282.5 and e.x > -286.0 and e.y > 364.0
				where = " (on the sill)" if on_sill else (" (on the roots over the sill)" if on_roots else "")
				good = good and cross.begins_with("passes") and (on_sill or on_roots)
			if good:
				ok += 1
			print("OJOS eye %s, let go %+.2f off its vine: %s; %s; tops out at y %.2f; ends at (%.1f, %.1f)%s: %s" % [which,
				float(dx), thrown if thrown != "" else "NOT THROWN", cross if cross != "" else "never crosses",
				top, e.x, e.y, where, "ok" if good else "NOT AS WORKED"])
			c.remove()
			for i in int(4.6 * hz):  # (the eyes grow back over 4 s)
				pk.tick(1.0 / hz)
				await get_tree().physics_frame
	print("OJOS VERDICT %s: %d of %d throws as worked" % ["PASS" if ok == n else "FAIL", ok, n])
	get_tree().quit()
