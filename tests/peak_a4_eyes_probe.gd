extends Node
## COURSE-a4's probe for 4.8, LA ESCUELA DE LOS OJOS (notes 196 and 198): a real climber, limp, let go with its feet
## over each of the four eyes where sliding down that eye's root leaves them (the root's x, just under the root's
## end), falls onto the eye and is thrown. Prints the throw's angle, the height its middle crosses the next root's
## line at (the catch: the root hangs from 370 down to the eye's height + 2.2), and, for the last eye, where its feet
## come down (L8 is x -266 .. -263, top 361). Then it lets each body fall on and says where it comes to rest (a miss
## should end in the pit, top y 354).
##   Godot_console.exe --headless --path . res://tests/peak_a4_eyes_probe.tscn
const ClimberScript := preload("res://climber/climber.gd")
const Drivers := preload("res://climber/drivers.gd")
const ROOTS := [-251.3, -254.4, -257.7, -261.1]  # a4.py's ESC_ROOTS
const EYE_YS := [358.75, 358.45, 358.7, 358.6]  # a4.py's ESC_Y (each eye's height)
const FOOT := [2.5, 2.0, 2.6, 2.2]  # a4.py's ESC_FOOT (each root's foot over its eye)
const EYE_Y := 358.6  # (the row's middle, for the catch test)
const MAX_S := 30.0


func _ready() -> void:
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
	for k in ROOTS.size():
		for dx in [-0.15, 0.0, 0.15]:  # (where on the root the body hangs: a little either side of its line)
			var c: Climber = ClimberScript.new()
			c.climber_id = 700 + k * 3 + int(dx / 0.15) + 1
			add_child(c)
			var feet := Vector2(float(ROOTS[k]) + dx, float(EYE_YS[k]) + float(FOOT[k]) - 1.45)  # (its head just under the root's end: let go there)
			c.build(pk.world_of(feet), world, null)
			c.driver = Drivers.ScriptDriver.new()
			pk.on_player(c, true)
			c.release_all()
			var t := 0.0
			var thrown := ""
			var angle := 0.0
			var cross := ""
			var land := ""
			var prev := pk.local_of(c.centre_of_mass())
			var still := 0.0
			var held := 0.0
			var how := "still moving"
			var vel_prev := Vector2.ZERO
			while t < MAX_S:
				pk.tick(1.0 / hz)
				await get_tree().physics_frame
				t += 1.0 / hz
				var p := pk.local_of(c.centre_of_mass())
				var v := (p - prev) * float(hz)
				if thrown == "" and v.length() > 3.0 and v.y > 1.0 and t < 3.0:
					angle = rad_to_deg(atan2(-v.x, v.y))
					thrown = "thrown %.1f deg west at %.2f m/s, its middle at (%.2f, %.2f)" % [angle, v.length(), p.x, p.y]
				if thrown != "" and cross == "" and k < ROOTS.size() - 1 and p.x <= float(ROOTS[k + 1]) and prev.x > float(ROOTS[k + 1]):
					cross = "crosses root %d's line with its middle at y %.2f (the root: %.1f .. 370)" % [k + 2, p.y, float(EYE_YS[k + 1]) + float(FOOT[k + 1])]
				if thrown != "" and land == "" and k == ROOTS.size() - 1 and v.y < 0.0 and p.y < 362.2 and p.x < -262.5:
					land = "comes down at x %.2f, its middle at y %.2f (L8: x -266 .. -263, top 361)" % [p.x, p.y]
				prev = p
				vel_prev = v
				if c.touches_solid():
					held += 1.0 / hz
					if held > 1.5:
						how = "HOLDS ON"
						break
				else:
					held = 0.0
				if c.linear_speed() < 0.1:
					still += 1.0 / hz
					if still > 3.0:
						how = "AT REST"
						break
				else:
					still = 0.0
			var end := pk.local_of(c.centre_of_mass())
			var where := "the pit" if end.y < 357.0 and end.x > -267.5 and end.x < -248.8 else ("L8" if end.x > -266.5 and end.x < -262.5 and end.y > 360.5 and end.y < 363.5 else "ELSEWHERE")
			print("EYES eye %d, hung %+.2f off its root: %s; %s%s; %s at (%.1f, %.1f): %s" % [k + 1, dx, thrown if thrown != "" else "NOT THROWN", cross, land, how, end.x, end.y, where])
			var good := thrown != "" and angle > 12.0 and angle < 38.0
			if k < ROOTS.size() - 1:
				# (caught: its middle crossed the next root's line, or the root stopped it and it hangs on it there: a
				# short throw meets the root's foot and swings it east, so its body rests up to 2 m east of the root's line)
				var caught := how == "HOLDS ON" and absf(end.x - float(ROOTS[k + 1])) < 2.0 and end.y > EYE_Y + 2.0
				good = good and (cross != "" or caught)
			else:
				good = good and where == "L8"
			if good:
				ok += 1
			c.remove()
			for i in 30:
				pk.tick(1.0 / hz)
				await get_tree().physics_frame
			# (the eyes grow back over 4 s: wait them out before the next body)
			for i in int(4.5 * hz):
				pk.tick(1.0 / hz)
				await get_tree().physics_frame
	print("EYES VERDICT %s: %d of %d throws as worked" % ["PASS" if ok == ROOTS.size() * 3 else "FAIL", ok, ROOTS.size() * 3])
	get_tree().quit()
