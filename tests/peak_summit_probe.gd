extends Node
## THE SUMMIT PROBE (a11 v3, the slim summit's block-out, 12-07). Headless, through the lock:
##   bash gdl.sh 400 --headless --path . res://tests/peak_summit_probe.tscn
## The machine room's timed door and what waits on it:
##   - the breaker is a lever that starts the door "puerta";
##   - with the door down, the room is black and its spit-out pipes are on; the void's pipe is always on;
##   - pulled, the door runs up: the room's dark lifts and its pipes go off;
##   - LIGHT_S after it got there the door drops home again, and the dark and the pipes come back.
## Prints PROBE lines and "PROBE RESULT fails=N".
var pk: Peak
var world: Node3D
var hz := 120.0
var fails := 0
const ROOM_MID := Vector2(-385.0, 973.0)


func _ready() -> void:
	Game.grow_spawns = false
	hz = float(Engine.physics_ticks_per_second)
	world = Node3D.new()
	add_child(world)
	pk = Peak.new()
	world.add_child(pk)
	pk.setup(null)
	pk.begin()
	await _door()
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


func _room_pipes_on() -> Array:
	var on := []
	for row in pk.zones.pipes:
		var z: Dictionary = row.def
		if str(row.area) == "a11":
			on.append(pk.zones._zone_on(z))
	return on


func _door() -> void:
	var m: Dictionary = pk.things.movers.get("puerta", {})
	verdict("door exists", not m.is_empty())
	if m.is_empty():
		return
	var lever := {}
	for lv in pk.things.levers:
		if str(lv.get("id", "")) == "breaker":
			lever = lv
	verdict("breaker", not lever.is_empty() and str(lever.get("starts", "")) == "puerta", str(lever.get("starts", "")))
	await step(10)
	var dark0 := pk.zones.dark_at(ROOM_MID)
	var pipes0 := _room_pipes_on()
	verdict("shut: home, black, pipes on", pk.things.mover_home("puerta") and dark0 > 0.5 and pipes0 == [true, true, true],
			"dark %.2f pipes %s" % [dark0, str(pipes0)])
	m["pulled"] = true  # (what the breaker does when drawn over: _tick_levers)
	var n := 0
	while float(m.arrived) < 0.0 and n < int(hz * 5.0):
		await step(1)
		n += 1
	var exit_share := pk.things.mover_share("salida")
	verdict("open: the exit door has sunk with it (mirror)", exit_share > 0.95, "salida share %.2f" % exit_share)
	var leaves_open := true
	var veil_hidden := true
	for f in pk.things.followers:
		var how: Dictionary = f[1]
		if str(how.get("how", "")) == "hinge" and absf((f[0] as Node3D).rotation.y - float(f[3] if false else 0.0)) > 0.05:
			leaves_open = false
		if str(how.get("how", "")) == "veil" and (f[0] as Node3D).visible:
			veil_hidden = false
	verdict("open: leaves swung open, veil gone", leaves_open and veil_hidden)
	var dark1 := pk.zones.dark_at(ROOM_MID)
	var pipes1 := _room_pipes_on()
	verdict("open: up, lit, room pipes off, void on", not pk.things.mover_home("puerta") and dark1 < 0.3 and pipes1 == [false, false, true],
			"after %.2f s, dark %.2f pipes %s" % [n / hz, dark1, str(pipes1)])
	pk.clock = float(m.arrived) + float((m.mo as Dictionary).get("reset", 40.0)) + 0.5  # (as if the light's time were up)
	await step(5)
	var dark2 := pk.zones.dark_at(ROOM_MID)
	var pipes2 := _room_pipes_on()
	var shut_ok := true
	for f in pk.things.followers:
		var how: Dictionary = f[1]
		if str(how.get("how", "")) == "hinge" and absf(absf((f[0] as Node3D).rotation.y) - PI * 0.5) > 0.05:
			shut_ok = false
		if str(how.get("how", "")) == "veil" and not (f[0] as Node3D).visible:
			shut_ok = false
	verdict("time up: leaves shut across the doorway, veil back", shut_ok)
	verdict("time up: home, black, pipes on", pk.things.mover_home("puerta") and dark2 > 0.5 and pipes2 == [true, true, true],
			"dark %.2f pipes %s" % [dark2, str(pipes2)])
