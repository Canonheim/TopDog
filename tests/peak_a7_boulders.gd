extends Node
## THE a7 REMAKE'S BOULDER PROBE (12-09, note 269): 7.6 Desprendimiento's boulders on the remade gully (its treads now
## 35, 41 and 28.5 degrees, each sagging with a hop; risers of 2.6 and 2.8 m; the counter-slope in four facets with two
## downhill-facing breaks). A climber stands out of the way in R5's tunnel (the spawners only drop near one), and every
## boulder of every wave is followed for its whole life (the climber waits in the tea cave):
##   ACROSS   it crossed El Ojo (x -228 .. -224) and ran up the counter-slope (x > -223.5, over 629)
##   HOLE     it fell through El Ojo (under 627 between x -228.5 and -223.5): to the Balcon, as designed
##   NOOK     its middle entered a pocket under a lip (where a climber shelters): a fault
##   STUCK    it lay still 2 s on the gully or the counter-slope (over 629): a fault
##   gdl.sh 300 --headless --path . res://tests/peak_a7_boulders.tscn -- [--secs=60] [--dir=C:/path/to/course/]
## --dir runs another course (a copy of stages/peak/course with the old a7.json, for the before/after).
## Prints one line a boulder and a verdict: A7BOULDERS ... true when no NOOK and no STUCK, and most go ACROSS or HOLE.
const ClimberScript := preload("res://climber/climber.gd")
const Drivers := preload("res://climber/drivers.gd")

var pk: Peak
var world: Node3D
var hz := 60
var seen := {}  # boulder id -> {first, max_x, min_y, across, hole, nook, still, stuck, last}


func _ready() -> void:
	hz = Engine.physics_ticks_per_second
	var secs := 60.0
	var dir := ""
	var trace := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--secs="):
			secs = float(a.get_slice("=", 1))
		if a.begins_with("--dir="):
			dir = a.get_slice("=", 1)
		if a == "--trace":
			trace = true
	world = Node3D.new()
	add_child(world)
	pk = Peak.new()
	if dir != "":
		pk.course_dir = dir
	world.add_child(pk)
	pk.setup(null)
	pk.begin()
	pk.dev_warp = true
	for i in 4:
		await get_tree().physics_frame
	var c: Climber = ClimberScript.new()
	c.climber_id = 901
	add_child(c)
	c.build(pk.world_of(Vector2(-243.6, 641.75)), world, null)  # (in the tea cave: within 45 m of the spawner, out of the road)
	c.driver = Drivers.ScriptDriver.new()
	pk.on_player(c, true)
	# the pockets: the air under each lip, west of its riser's foot (the remade gully's; the old one's are near enough)
	var nooks: Array = [Rect2(Vector2(-235.5, 635.2), Vector2(1.9, 2.2)), Rect2(Vector2(-239.67, 641.6), Vector2(1.67, 2.4))]
	var t := 0.0
	var dt := 1.0 / hz
	while t < secs:
		pk.tick(dt)
		await get_tree().physics_frame
		t += dt
		for sp in pk.things.spawners:
			if str(sp.area) != "a7":
				continue
			for row: Array in sp.live:
				var rb = row[0]
				if rb == null or not is_instance_valid(rb):
					continue
				var id: int = rb.get_instance_id()
				var p: Vector2 = pk.local_of(Vector2(rb.global_position.x, rb.global_position.y))
				if not seen.has(id):
					seen[id] = {"first": t, "max_x": p.x, "min_y": p.y, "across": false, "hole": false, "nook": false,
						"still": 0.0, "stuck": false, "last": p}
				var b: Dictionary = seen[id]
				if trace and id == seen.keys()[0] and int(t * hz) % 6 == 0:
					print("A7TRACE %.2f s (%.2f, %.2f) v %.2f" % [t, p.x, p.y, (rb as RigidBody3D).linear_velocity.length()])
				b.max_x = maxf(b.max_x, p.x)
				b.min_y = minf(b.min_y, p.y)
				b.last = p
				if p.x > -223.5 and p.y > 629.0:
					b.across = true
				if p.y < 627.0 and p.x > -228.5 and p.x < -223.5:
					b.hole = true
				for n: Rect2 in nooks:
					if n.has_point(p):
						b.nook = true
				if p.y > 629.0 and (rb as RigidBody3D).linear_velocity.length() < 0.3:
					b.still += dt
					if b.still > 2.0:
						b.stuck = true
				else:
					b.still = 0.0
	var n_across := 0
	var n_hole := 0
	var faults := 0
	for id in seen:
		var b: Dictionary = seen[id]
		var tags := []
		if b.across:
			tags.append("ACROSS")
			n_across += 1
		if b.hole:
			tags.append("HOLE")
			n_hole += 1
		if b.nook:
			tags.append("NOOK")
			faults += 1
		if b.stuck:
			tags.append("STUCK")
			faults += 1
		print("A7BOULDER from %.1f s: east to x %.1f, down to y %.1f, last (%.1f, %.1f): %s" % [b.first, b.max_x, b.min_y,
			b.last.x, b.last.y, " ".join(tags) if not tags.is_empty() else "-"])
	var ok: bool = seen.size() >= 6 and faults == 0 and n_across + n_hole >= seen.size() * 0.6
	print("A7BOULDERS %s: %d boulders, %d across, %d through the hole, %d faults" % [str(ok), seen.size(), n_across, n_hole, faults])
	get_tree().quit()
