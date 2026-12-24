extends "res://tests/battery.gd"
## Three ENet peers with separate worlds. Run at real time, -- --no-steam.
## Pause replication to reproduce lost/late packets without random network faults.
var games: Array[Game] = []
var peers: Array[ENetMultiplayerPeer] = []

func _ready() -> void:
	Game.grow_spawns = false
	var port := 19000 + randi() % 5000
	for i in 3:
		var viewport := SubViewport.new()
		viewport.name = "Peer%d" % i
		viewport.own_world_3d = true
		viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
		add_child(viewport)
		var api := SceneMultiplayer.new()
		get_tree().set_multiplayer(api, viewport.get_path())
		var g := Game.new()
		g.name = "Game"
		g.dress = false
		g.world = Node3D.new()
		viewport.add_child(g.world)
		viewport.add_child(g)
		games.append(g)
		var peer := ENetMultiplayerPeer.new()
		peers.append(peer)
		var err := peer.create_server(port, 3) if i == 0 else peer.create_client("127.0.0.1", port)
		if err != OK:
			get_tree().quit(1)
			return
		api.multiplayer_peer = peer
	for i in 300:
		if games.all(func(g): return g.multiplayer.get_peers().size() == 2):
			break
		await frames(1)
	var host := games[0]
	var client := games[1]
	host.bot_drivers[0] = Drivers.ScriptDriver.new()
	client.bot_drivers[1] = Drivers.ScriptDriver.new()
	var players := [{"pid":0,"name":"Host","peer":1,"slot":0,"tint":Color.RED},
		{"pid":1,"name":"Client","peer":client.me(),"slot":0,"tint":Color.BLUE}]
	host.host_start({"mode":"scramble","timer":60.0,"stage":"plaza","base":"barrel"}, players)
	await wait_phase(host, "round", 6.0)
	await frames(24)
	t("three peers in Classic", games.all(func(g): return g.phase == "round" and g._sync_enabled and g.live == host.live))
	if not fails:
		for g in games:
			g.set_physics_process(false)
			for c: Climber in g.climbers.values():
				c.set_physics_process(false)
				c.release_all()
				for body: RigidBody3D in c.bodies.values():
					body.freeze = true
		await frames(8)
		await _pose_recovery()
		_motion()
		await _objects()
		await _grips()
		await _water(players)
	for g in games:
		g.end_match()
	for peer in peers:
		peer.close()
	await frames(3)
	print("RESULT fails=", fails)
	get_tree().quit(fails)

func _pose_recovery() -> void:
	for pid in 2:
		var owner := games[pid]
		var id: int = owner.live[pid]
		var actor: Climber = owner.climbers[id]
		var p := actor.pose()
		for i in range(0, p.size(), 3):
			p[i] += 0.23
			p[i+1] += 0.04 * cos(i)
			p[i+2] = wrapf(p[i+2] + 0.1 * sin(i), -PI, PI)
		actor.apply_pose(p)
		# Simulate the last moving packet missing both receivers. Only the sender
		# remembers this position. No further motion prompts another update.
		owner._last_sent[id] = [actor.pose(), owner._now, actor.touches_solid(), not actor.is_attached()]
		owner._now += 0.6
		owner._stream_t = 0.0
		owner._tick_owned(0.001)
		await frames(10)
		for g in games:
			if g == owner: continue
			g._now += 0.8
			g._tick_puppets()
			var received: PackedFloat32Array = g.climbers[id].pose()
			var worst := 0.0
			var angle := 0.0
			for i in range(0, p.size(), 3):
				worst = maxf(worst, Vector2(p[i]-received[i], p[i+1]-received[i+1]).length())
				angle = maxf(angle, absf(angle_difference(p[i+2],received[i+2])))
			t("peer %d recovers all 16 pieces of player %d" % [games.find(g),pid], worst < 0.0002 and angle < 0.0001, [worst, angle])
			var seq: int = g._last_seq[id]
			g._store_pose(id, seq-1, received, false, false, seq-1)
			t("older pose ignored", g._last_seq[id] == seq)

# A slow frame can miss a whole interval. Check that a jump still snaps
# instead of sweeping a limb across the ring and that ordinary motion blends.
func _motion() -> void:
	var observer := games[2]
	var id: int = observer.live[0]
	var puppet: Climber = observer.climbers[id]
	var first := puppet.pose()
	var second := first.duplicate()
	for i in range(0, first.size(), 3):
		second[i] += 0.16
		second[i+1] += 0.02 * sin(i)
		second[i+2] += 0.05
	var delay := maxf(Feel.get_k("puppet_delay"), 1.25 / observer.stream_hz())
	var now := observer._now
	observer._puppet_buf[id] = [[now,first],[now+0.04,second]]
	observer._now = now + delay + 0.02
	observer._tick_puppets()
	var mid := puppet.pose()
	var correct := true
	for i in range(0, first.size(), 3):
		correct = correct and absf(mid[i] - first[i] - 0.08) < 0.0001
		correct = correct and absf(angle_difference(first[i+2],mid[i+2]) - 0.025) < 0.0001
	t("all moving pieces interpolate at the same instant", correct)
	var jumped := second.duplicate()
	for i in range(0, first.size(), 3):
		jumped[i] += 2.0
	observer._puppet_buf[id].append([now+0.08,jumped])
	observer._now += 0.2
	observer._tick_puppets()
	t("skipped interval snaps the entire body", absf(puppet.pose()[0]-jumped[0]) < 0.0001 and observer._puppet_buf[id].size() == 1)
	puppet.apply_pose(first)


func _objects() -> void:
	var host := games[0]
	var client := games[1]
	var id: int = client.live[1]
	var generation := host.chair_generation
	var base := host.chair.global_transform
	client.chair.float_time += 0.75
	host._send_chair_transition()
	await frames(8)
	t("bubble rotation realigned", absf(client.chair.float_time - host.chair.float_time) < 0.04)
	var point := Vector3(0.1,0.31,0)
	var basis := Basis(Vector3.BACK,0.35)
	for limb in 4:
		host._chair_serial += 1
		host._rpc_chair_pose.rpc(generation,id,limb,point,base,4,false,basis,host._chair_serial,0.0)
		await frames(7)
		for g in [client,games[2]]:
			var c: Climber = g.climbers[id]
			var end: RigidBody3D = c.bodies[c.limbs[limb].def.end]
			t("chair stays anchored on limb %d" % limb, g.chair.limb == limb and (g.chair.global_transform * point).distance_to(end.global_position) < 0.0001 and g.chair.global_basis.is_equal_approx(end.global_basis * basis))
	# Miss every pickup sample on one receiver, then deliver the throw.
	games[2].chair.float_above(host.chair_spawn_top)
	games[2].chair.holder = -1
	games[2].chair.limb = -1
	var released := Transform3D(Basis(Vector3.BACK,-0.45),Vector3(3,4,0))
	host._chair_serial += 1
	host._rpc_chair_pose.rpc(generation,-1,-1,Vector3.ZERO,released,6,false,Basis.IDENTITY,host._chair_serial,0.0)
	await frames(8)
	for g in [client,games[2]]:
		g._rpc_chair_pose(generation,id,3,point,base,4,false,basis,host._chair_serial-1,0.0)
		for i in 120: g._tick_chair(1.0/120.0)
		t("throw converges without duplicate hits or stale regrab", g.chair.holder == -1 and g.chair.hit_count == 6 and g.chair.collision_layer == 0 and g.chair.global_transform.is_equal_approx(released))
	var pos := Vector3(4.25, 8.0, 0)
	host.pinata_director._spawn.rpc(45,pos,2)
	await frames(10)
	t("pinata position and rarity agree", games.all(func(g): return is_instance_valid(g.pinata_director.current) and g.pinata_director.current.global_position == pos and g.pinata_director.current.rarity == 2))
	host.pinata_director._collect.rpc(45)
	await frames(8)
	t("pinata collected across peers", games.all(func(g): return g.pinata_director.collected_generation == 45))

func _grips() -> void:
	var host := games[0]
	var client := games[1]
	var id: int = client.live[1]
	var target_id: int = host.live[0]
	var actor: Climber = client.climbers[id]
	var target: Climber = client.climbers[target_id]
	var receiver: Climber = host.climbers[target_id]
	var key := Vector2i(id,0)
	var anchor := Vector3(0.03,0.07,0)
	client._rpc_grabbed.rpc_id(1,target_id,id,0,true,"hand_r",35)
	actor.limbs[0].grab_piece = "hand_r"
	actor.limbs[0].contact_offset = anchor
	actor.grip_anchor_changed.emit(actor,0,target)
	await frames(8)
	t("spectator receives moved grip anchor",games[2].climbers[id].visual_grips.get(0,{}).get("contact") == anchor)
	for serial in [37,36,35]:
		client._rpc_pull.rpc_id(1,target_id,id,0,"hand_r",anchor,Vector3.RIGHT*serial,true,false,Vector3.ZERO,false,Climber.GRIP_SOFT,Vector3.ZERO,serial)
		await frames(5)
	t("delayed pull cannot move a newer contact", host._pulls.get(target_id,{}).get(key,{}).get("seq") == 37)
	client._rpc_grabbed.rpc_id(1,target_id,id,0,false)
	client._rpc_grabbed.rpc_id(1,target_id,id,0,true,"hand_r",41)
	await frames(8)
	client._rpc_pull.rpc_id(1,target_id,id,0,"hand_r",anchor,Vector3.RIGHT,true,false,Vector3.ZERO,false,Climber.GRIP_SOFT,Vector3.ZERO,40)
	await frames(6)
	t("old force stays out of regrab", receiver.remote_grabbed == 1 and not host._pulls[target_id][key].has("force"))
	host._rpc_spawn.rpc(1,999,Vector2(3,1),"Reset")
	await frames(8)
	t("respawn clears incoming grips even before release",receiver.remote_grabbed == 0 and receiver.incoming_grip_pieces.is_empty() and not host._pulls.has(target_id))
	t("all peers removed old climber", games.all(func(g): return not g.climbers.has(id) and g.live[1] == 999))
	var frozen := receiver.pose()
	host._rpc_freeze.rpc(target_id,frozen,"made","locked",3.0,4.0,true)
	await frames(8)
	host._rpc_pose_q.rpc(target_id,999999,Game.PoseWire.pack(frozen),0)
	host._rpc_reset_charge.rpc(target_id,1.0)
	await frames(8)
	for g in games:
		var tower_piece: Climber = g.climbers[target_id]
		t("tower stays locked despite late updates", tower_piece.state == Climber.State.FROZEN and tower_piece.reset_charge == 0.0 and _pose_diff(tower_piece.pose(), frozen) < 0.0001 and not g._puppet_buf.has(target_id))

func _water(players: Array) -> void:
	var host := games[0]
	for g in games: g.set_physics_process(true)
	host.host_start({"mode":"delmar","timer":60.0,"stage":"plaza","base":"barrel"},players)
	await wait_phase(host,"round",6.0)
	await frames(18)
	t("three peers in Del Mar",games.all(func(g): return g.phase == "round" and g.stage.floaties != null))
	if host.stage.floaties == null: return
	for g in games: g.set_physics_process(false)
	await frames(8)
	var client := games[1]
	for i in 120: client.stage.floaties.tick(1.0/120.0)
	var water := host.stage.floaties.drift_snapshot()
	host._clock_serial += 1
	host._rpc_clock.rpc(42.0,host.line,host.settings.seed,host._phase_id,host._clock_serial,water)
	await frames(10)
	t("host restores drift after one second of skew", client.stage.floaties.drift_snapshot() == water and client.clock == 42.0)
	for g in [client,games[2]]:
		g._rpc_clock(10.0,999.0,host.settings.seed,host._phase_id-1,host._clock_serial+1,water)
		g._rpc_clock(15.0,999.0,host.settings.seed,host._phase_id,host._clock_serial-1,water)
		t("old clocks cannot change timer or line", g.clock == 42.0 and g.line == host.line)
	# No capabilities in the simulated lobby. The host must use legacy packets.
	var online := Net.online
	Net.online = true
	var members: Dictionary = Net.members
	Net.members = {1: {}, client.me(): {}}  # (a guest on an older build: it never says state_sync)
	host.host_start({"mode":"scramble","timer":60.0,"stage":"plaza","base":"barrel"},players)
	Net.online = online
	Net.members = members
	for g in games: g.set_physics_process(true)
	await wait_phase(host,"round",6.0)
	await frames(30)
	t("mixed lobby falls back to legacy packets",games.all(func(g): return not g._sync_enabled and g.phase == "round" and g.chair != null and absf(g.clock-host.clock)<0.25))
