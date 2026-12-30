extends "res://tests/battery.gd"
## Three ENet peers with separate worlds. Run at real time, -- --no-steam.
## Stop polling the collector for a second while the host and spectator continue.
## No wall clock sleeps or simulated collisions. Jolt must report the overlap.
class ReceiptStore extends RefCounted:
	var error := ""
	var ids := []
	func collect(event_id,_tier,_seed,_players,_rules) -> Array:
		ids.append(event_id)
		return []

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
		await _pickup()
	get_tree().multiplayer_poll = true
	for g in games: g.end_match()
	for peer in peers: peer.close()
	await frames(3)
	print("NET-LOOT RESULT fails=",fails)
	get_tree().quit(fails)

func _pickup() -> void:
	var host:=games[0]
	var owner:=games[1]
	var observer:=games[2]
	var id:int=owner.live[1]
	var actor:Climber=owner.climbers[id]
	for g in games:
		g.pinata_director.reward_store=ReceiptStore.new()
		g.set_physics_process(false)
		for c:Climber in g.climbers.values():
			c.set_physics_process(false)
			c.release_all()
			for b:RigidBody3D in c.bodies.values():
				b.freeze=true
		g.climbers[id].apply_pose(actor.standing_pose(Vector2(0,20)))
		g._puppet_buf.erase(id)
		g._last_seq.erase(id)
	await frames(6)
	owner._stream_t=0.
	owner._now+=1.
	owner._tick_owned(.01)
	await frames(10)
	var center:Vector3=actor.bodies.head.global_position+Vector3(1.2,0,0)
	var director=owner.pinata_director
	host.pinata_director._spawn.rpc(91,center,2)
	await frames(10)
	var item=director.current
	var original_seed:int=item.burst_seed
	t("pinata shared particle pattern",games.all(func(g):return g.pinata_director.current.burst_seed==original_seed and g.pinata_director.current.burst_root.get_child(7).velocity==item.burst_root.get_child(7).velocity))
	var forged:=Game.PoseWire.pack(actor.pose())
	director._claim.rpc_id(1,owner.settings.seed,91,id,forged)
	await frames(8)
	t("pinata host rejects contact outside pickup",not host.pinata_director.current.taken)
	var hit:=[-1]
	item.body_entered.connect(func(body):
		if Climber.climber_of(body)==actor and hit[0]<0:hit[0]=Engine.get_physics_frames())
	get_tree().multiplayer_poll=false
	for b:RigidBody3D in actor.bodies.values():
		b.freeze=false
		b.gravity_scale=0.
		b.linear_damp_mode=RigidBody3D.DAMP_MODE_REPLACE
		b.linear_damp=0.
		b.linear_velocity=Vector3(4,0,0)
	var touch_tick:=-1
	var reverse_tick:=-1
	var server_tick:=-1
	var observer_tick:=-1
	var same_tick:=false
	for i in 240:
		await frames(1)
		host.multiplayer.poll()
		observer.multiplayer.poll()
		var tick:=Engine.get_physics_frames()
		if item.taken and touch_tick<0:
			touch_tick=tick
			same_tick=item.burst_root.visible and item.burst_root.get_node("PinataBreakSound").playing and not item.visual.visible
		if velocity(actor).x<0 and reverse_tick<0:reverse_tick=tick
		if host.pinata_director.collected_generation==91 and server_tick<0:server_tick=tick
		if observer.pinata_director.collected_generation==91 and observer_tick<0:observer_tick=tick
		if hit[0]>=0 and tick-hit[0]>=120:break
	print("NET-LOOT ticks contact=",hit[0]," effect=",touch_tick," reverse=",reverse_tick," host=",server_tick," spectator=",observer_tick," v=",velocity(actor))
	t("pinata audio and burst on touch",hit[0]>=0 and same_tick and touch_tick-hit[0]<=1)
	t("pinata body reversed by next step",reverse_tick>=hit[0] and reverse_tick-hit[0]<=2 and absf(velocity(actor).x+2.)<.15)
	t("pinata host and spectator confirm without waiting for puppet",server_tick>=0 and observer_tick>=0 and observer.pinata_director.current.taken and host.pinata_director.current.taken)
	t("pinata client awaits reward authority",director.collected_generation!=91 and director.reward_store.ids.is_empty())
	get_tree().multiplayer_poll=true
	await frames(16)
	t("pinata delayed confirmation does not bounce twice",director.collected_generation==91 and absf(velocity(actor).x+2.)<.15)
	t("pinata one shared receipt, no spectator reward",director.reward_store.ids.size()==1 and host.pinata_director.reward_store.ids==director.reward_store.ids and observer.pinata_director.reward_store.ids.is_empty())
	host.pinata_director._collect.rpc(91,"duplicate",0,id)
	await frames(10)
	t("pinata duplicate ignored",director.reward_store.ids.size()==1 and absf(velocity(actor).x+2.)<.15)

	# A host pickup must also play on both other peers without moving the guest.
	var guest_v:=velocity(actor)
	var home:Climber=host.climbers[host.live[0]]
	home.apply_pose(home.standing_pose(Vector2(6,21)))
	await frames(4)
	host.pinata_director._spawn.rpc(92,home.bodies.head.global_position+Vector3(.1,0,0),2)
	for b:RigidBody3D in home.bodies.values():
		b.freeze=false
		b.gravity_scale=0.
		b.linear_damp_mode=RigidBody3D.DAMP_MODE_REPLACE
		b.linear_damp=0.
		b.linear_velocity=Vector3(-3,0,0)
	await frames(24)
	t("pinata host rebounds, guest velocity intact",absf(velocity(home).x-1.5)<.15 and velocity(actor).distance_to(guest_v)<.15)
	t("pinata host pickup audible and visible on all peers",games.all(func(g):
		var pickup=g.pinata_director.current
		return pickup.taken and pickup.burst_root.visible and pickup.burst_root.get_node("PinataBreakSound").playing))
	t("pinata both receipts agree",director.reward_store.ids.size()==2 and host.pinata_director.reward_store.ids==director.reward_store.ids)
	# Resolve another claim only after pooled effects have been cleaned up.
	host.pinata_director._spawn.rpc(93,Vector3(0,35,0),1)
	await frames(10)
	var delayed=director.current
	director.pending_cid=id
	director.pending_tier=delayed.rarity
	director.predicted_generation=93
	delayed.collect()
	await seconds(2.1)
	for i in 38:await get_tree().process_frame
	t("pinata delayed visual has finished",not is_instance_valid(delayed))
	host.pinata_director._collect.rpc(93,"late",123,id)
	await frames(20)
	t("pinata late reward survives FX cleanup",director.collected_generation==93 and director.reward_store.ids.size()==3 and host.pinata_director.reward_store.ids==director.reward_store.ids)
	t("pinata expired feedback never reverses again",velocity(actor).distance_to(guest_v)<.15)

func velocity(actor:Climber)->Vector3:
	var v:=Vector3.ZERO
	for b:RigidBody3D in actor.bodies.values():v+=b.linear_velocity*b.mass
	return v/actor.total_mass
