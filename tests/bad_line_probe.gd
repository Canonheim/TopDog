extends Node
## THE GAME ON A BAD LINE (the code review, 12-30): two machines over ENet on this PC, their packets handed on late, out of
## order and some lost (tests/bad_line_peer.gd, which also treats packets as the Steam add-on does).
## Headless: res://tests/bad_line_probe.tscn -- --no-steam
const GameScript := preload("res://game/game.gd")
const Drivers := preload("res://climber/drivers.gd")
const BadLine := preload("res://tests/bad_line_peer.gd")
## The network test NPC's two (F4, host only) are its own test harness's.
const ORDERED_OK := ["_rpc_dev_npc_pose", "_rpc_dev_npc_force"]
var fails := 0


func check(ok: bool, what: String, detail: Variant = "") -> void:
	fails += 0 if ok else 1
	print("%s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func ticks(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func real(s: float) -> void:
	var until := BadLine.now() + s
	while BadLine.now() < until:
		await get_tree().physics_frame


func _ready() -> void:
	_modes()
	_hitch()
	await _match()
	print("RESULT fails=%d" % fails)
	get_tree().quit(1 if fails > 0 else 0)


## Steam sends "unreliable_ordered" as reliable: nothing streamed may use it.
func _modes() -> void:
	var bad: Array = []
	for path in ["res://game/game.gd", "res://net/net.gd", "res://game/pinata_director.gd"]:
		var cfg: Variant = (load(path) as Script).get_rpc_config()
		if cfg is Dictionary:
			for fn in cfg:
				if int(cfg[fn].get("transfer_mode", 2)) == MultiplayerPeer.TRANSFER_MODE_UNRELIABLE_ORDERED and not str(fn) in ORDERED_OK:
					bad.append(str(fn))
	check(bad.is_empty(), "no streamed message is unreliable_ordered (Steam makes it reliable)", bad)


## An owner whose frame takes a whole second loses that second from its game clock: how long its climber then plays back
## with the buffer dry (it snaps from packet to packet).
func _hitch() -> void:
	for hz: float in [30.0, 10.0]:
		for lost: float in [0.3, 1.0]:
			var g = GameScript.new()
			var rng := RandomNumberGenerator.new()
			rng.seed = 5
			var arrivals: Array = []
			for i in int(30.0 * hz):
				var at := i / hz
				var owner_clock := at if at < 5.0 else at - lost
				if at >= 5.0 and at < 5.0 + lost:
					continue
				arrivals.append([at + 0.04 + rng.randf() * 0.02, owner_clock])
			arrivals.sort_custom(func(a, b): return a[0] < b[0])
			var newest := -1.0
			var dry := 0
			var k := 0
			for tick in 120 * 29:
				g._now = tick / 120.0
				while k < arrivals.size() and arrivals[k][0] <= g._now:
					newest = maxf(newest, g._owner_clock(5, int(arrivals[k][1] * 1000.0)))
					k += 1
				g._tick_extra(5, 1.0 / 120.0)
				if g._now > 5.0 + lost and g._now - maxf(0.1, 1.25 / hz) - float(g._extra.get(5, 0.0)) > newest:
					dry += 1
			check(dry / 120.0 < 1.6, "a %.1f s hitch at %d Hz: soon smooth again" % [lost, int(hz)], "dry for %.2f s" % (dry / 120.0))
			g.free()
	# A line that stalls and then hands everything over at once is no reason to move the clock.
	var h = GameScript.new()
	for i in 90:
		h._now = i / 30.0 + 0.05
		h._owner_clock(5, int(i / 30.0 * 1000.0))
	var before: float = h._clock_off[5]
	h._now = 3.5 + 0.05
	for i in range(90, 105):
		h._owner_clock(5, int(i / 30.0 * 1000.0))
	check(absf(float(h._clock_off[5]) - before) < 0.05, "a stalled line's burst moves the clock little", "%.3f s" % (float(h._clock_off[5]) - before))
	h.free()


func _charge(g: Game, amount: float) -> void:
	if g.get_method_argument_count("_rpc_reset_charge") > 2:
		g._rpc_reset_charge.rpc_id(1, g.live[1], amount, Time.get_ticks_msec())
	else:
		g._rpc_reset_charge.rpc_id(1, g.live[1], amount)


func _match() -> void:
	var port := 7850 + randi() % 50
	var games: Array = []
	var apis: Array = []
	for nm in ["A", "B"]:
		var holder := Node.new()
		holder.name = nm
		add_child(holder)
		var vp := SubViewport.new()
		vp.own_world_3d = true
		vp.size = Vector2i(64, 64)
		vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		holder.add_child(vp)
		var w := Node3D.new()
		vp.add_child(w)
		var api := SceneMultiplayer.new()
		get_tree().set_multiplayer(api, holder.get_path())
		var g: Game = GameScript.new()
		g.name = "Game"
		g.world = w
		g.dress = false
		holder.add_child(g)
		games.append(g)
		apis.append(api)
	var host := ENetMultiplayerPeer.new()
	check(host.create_server(port, 4) == OK, "the host opens a port")
	var guest := ENetMultiplayerPeer.new()
	guest.create_client("127.0.0.1", port)
	var lines: Array = [BadLine.new(host, 3), BadLine.new(guest, 4)]
	apis[0].multiplayer_peer = lines[0]
	apis[1].multiplayer_peer = lines[1]
	for i in 600:
		await get_tree().process_frame
		if apis[1].get_peers().size() == 1 and apis[0].get_peers().size() == 1:
			break
	var A: Game = games[0]
	var B: Game = games[1]
	A.bot_drivers[0] = Drivers.ScriptDriver.new()
	B.bot_drivers[1] = Drivers.ScriptDriver.new()
	A.host_start({"mode": "scramble", "timer": 170.0, "spawn": "alternate", "stage": "plaza", "base": "barrel"},
			[{"pid": 0, "name": "Host", "tint": Color.RED, "peer": 1, "slot": 0}, {"pid": 1, "name": "Guest", "tint": Color.BLUE, "peer": apis[1].get_unique_id(), "slot": 0}])
	for i in 1500:
		await get_tree().physics_frame
		if A.phase == "round" and B.phase == "round" and B.live.size() == 2:
			break
	check(B.phase == "round" and B.live.size() == 2, "a match starts over the line")
	await real(1.0)
	# How long a message that must arrive takes while the chair's pose streams, with one packet in twelve lost.
	var took: Array = []
	B.announce.connect(func(text: String, _big: bool) -> void:
		if text.begins_with("@"):
			took.append(BadLine.now() - float(text.substr(1))))
	for l in lines:
		l.loss = 0.08
	lines[1].counts.reliable = 0
	for i in 100:
		A._rpc_note.rpc_id(apis[1].get_unique_id(), "@%f" % BadLine.now())
		var until := BadLine.now() + 0.15
		while BadLine.now() < until:
			A.chair.global_position.x += 0.0004  # (a chair being carried: its pose goes out on every stream tick)
			await get_tree().physics_frame
	await real(1.0)
	took.sort()
	var late := took.filter(func(x: float) -> bool: return x > 0.1).size()
	print("MEASURE notes: %d of 100 arrived, middle %.0f ms, 90th %.0f ms, worst %.0f ms, late %d; reliable packets to the guest %d" % [took.size(), took[took.size() / 2] * 1000.0, took[int(took.size() * 0.9)] * 1000.0, took.back() * 1000.0, late, lines[1].counts.reliable])
	check(took.size() == 100, "every message that must arrive does")
	check(late <= 14, "few wait on another packet's loss", "%d of 100 over 100 ms" % late)
	# Three in ten lost: what the chair is, and where, still gets there.
	for l in lines:
		l.loss = 0.3
	A.chair.set_hit_count(3)
	var ok := false
	for i in 30:
		await real(0.1)
		ok = B.chair != null and B.chair.hit_count == 3 and B.chair.global_position.distance_to(A.chair.global_position) < 0.1
		if ok:
			break
	check(ok, "the chair's state recovers from lost packets")
	# The reset hold's shake: a late, older word never undoes the last one.
	var guest_c: Climber = A.climbers[A.live[1]]
	for l in lines:
		l.loss = 0.0
	for i in 12:
		_charge(B, i / 12.0)
		await ticks(2)
	_charge(B, 0.0)
	await real(0.4)
	check(guest_c.reset_charge == 0.0, "the reset shake ends on its last word", guest_c.reset_charge)
	# A pose that isn't numbers goes nowhere.
	var pose := guest_c.pose()
	pose.fill(NAN)
	B._rpc_lock_request.rpc_id(1, B.live[1], pose, true)
	B._rpc_final_pose.rpc_id(1, B.live[1], pose, true)
	await real(0.4)
	check(A.phase == "round" and guest_c.state == Climber.State.PUPPET, "a lock-in pose of NaNs is refused")
	for i in 200:
		B._rpc_rope.rpc_id(1, B.live[1], Vector3(7, 1, 0), 5.0)
	await real(0.4)
	var counted: Array = A._spam.get(apis[1].get_unique_id(), {}).get("rope", [0, 0])
	check(int(counted[1]) > 0 and int(counted[1]) <= 60, "a guest's rope bounces are counted against a limit", counted[1])
	A.end_match()
	B.end_match()
