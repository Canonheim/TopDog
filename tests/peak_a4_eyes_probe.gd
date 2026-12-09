extends Node
## COURSE-a4's probe for 4.8, LA ESCUELA DE LOS OJOS (notes 196, 198 and 233). Since note 233 the school has two vines,
## the east one (escuela_r0) and the west one (escuela_r3), read from a4.json. A real climber, limp, is let go with its
## head just under a vine's end at a few offsets either side of its line; it falls onto that vine's eye and is thrown.
##   the east vine's eye: the long throw, which must bring its middle to the west vine's line (0.6 m short of it
##     counts: a hand's reach) between the vine's foot and its root's tip, or have it touch the vine there;
##   the west vine's eye: the last throw, which must land it on L8 (x -266 .. -263, top 361).
## Prints each throw and a verdict.
##   Godot_console.exe --headless --path . res://tests/peak_a4_eyes_probe.tscn
const ClimberScript := preload("res://climber/climber.gd")
const Drivers := preload("res://climber/drivers.gd")
const MAX_S := 14.0
const EAST_DX := [-0.15, -0.08, 0.0, 0.08]  # (the long throw's window, note 233: 0.15 east of the vine falls short)
const WEST_DX := [-0.15, 0.0, 0.1]


func _ready() -> void:
	var c0 := JSON.parse_string(FileAccess.get_file_as_string("res://stages/peak/course/a4.json")) as Dictionary
	var ropes := {}
	for r in c0.ropes:
		ropes[str(r.id)] = r
	var east: Dictionary = ropes["escuela_r0"]
	var west: Dictionary = ropes["escuela_r3"]
	var wx := float(west.at[0])
	var wfoot := float(west.at[1]) - float(west.len)
	var wtop := float(west.at[1])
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
	for which in ["east", "west"]:
		var r: Dictionary = east if which == "east" else west
		var rx := float(r.at[0])
		var rend := float(r.at[1]) - float(r.len)
		for dx in (EAST_DX if which == "east" else WEST_DX):
			n += 1
			var c: Climber = ClimberScript.new()
			c.climber_id = 700 + n
			add_child(c)
			c.build(pk.world_of(Vector2(rx + float(dx), rend - 1.45)), world, null)
			c.driver = Drivers.ScriptDriver.new()
			pk.on_player(c, true)
			c.release_all()
			var t := 0.0
			var thrown := ""
			var angle := 0.0
			var reach := ""
			var land := ""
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
				if thrown != "" and which == "east" and reach == "" and p.x <= wx + 0.6 and prev.x > wx + 0.6:
					if p.y > wfoot - 0.6 and p.y < wtop + 0.6:
						reach = "meets the west vine with its middle at y %.2f (the vine %.1f .. %.1f)" % [p.y, wfoot, wtop]
					else:
						reach = "MISSES the west vine: its middle at y %.2f" % p.y
				if thrown != "" and which == "west" and land == "" and v.y < 0.0 and p.y < 362.2 and p.x < -262.5:
					land = "comes down at x %.2f, its middle at y %.2f" % [p.x, p.y]
				prev = p
				if c.linear_speed() < 0.1:
					still += 1.0 / hz
					if still > 2.0:
						break
				else:
					still = 0.0
			var e := pk.local_of(c.centre_of_mass())
			var on_l8 := e.x > -266.5 and e.x < -262.5 and e.y > 360.5 and e.y < 363.5
			var good := thrown != "" and angle > 12.0 and angle < 38.0
			if which == "east":
				good = good and reach.begins_with("meets")
			else:
				good = good and on_l8
			if good:
				ok += 1
			print("EYES %s vine, let go %+.2f off its line: %s; %s; ends at (%.1f, %.1f)%s: %s" % [which, float(dx),
				thrown if thrown != "" else "NOT THROWN", reach if which == "east" else land, e.x, e.y, " (L8)" if on_l8 else "",
				"ok" if good else "NOT AS WORKED"])
			c.remove()
			for i in int(4.6 * hz):  # (the eyes grow back over 4 s)
				pk.tick(1.0 / hz)
				await get_tree().physics_frame
	print("EYES VERDICT %s: %d of %d throws as worked" % ["PASS" if ok == n else "FAIL", ok, n])
	get_tree().quit()
