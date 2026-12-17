extends Node
var main
var failures := 0

func check(ok: bool, what: String) -> void:
	print("PASS " if ok else "FAIL ", what)
	if not ok: failures += 1

func frames(n: int) -> void:
	for i in n: await get_tree().physics_frame

func key(code: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	get_viewport().push_input(e,true)

func shot(tag: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_environment("TEMP")+"/tdrope-"+tag+".png")

func _ready() -> void:
	main = preload("res://game/main.tscn").instantiate()
	add_child(main)
	await frames(50)
	key(KEY_F6)
	await frames(6)
	check(main.screen == "title" and not main._rope_button.visible, "hidden and disabled")
	key(KEY_F4)
	await frames(10)
	check(main._rope_button.visible, "F4 shows room")
	await shot("title")
	for down in [true,false]:
		var e := InputEventMouseButton.new()
		e.position = main._rope_button.get_global_rect().get_center()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		get_viewport().push_input(e,true)
		await frames(3)
	for i in 1800:
		if main.game.peak != null and main.game.peak.player != null: break
		await frames(1)
	await frames(120)
	var room: Peak = main.game.peak
	check(room != null and main.screen == "hud" and not main._rope_button.visible, "click opens room")
	if room == null or room.player == null:
		print("state ",main.screen," ",main.game.phase)
		get_tree().quit(1)
		return
	var c := room.player
	print("spawn ",room.player_at())
	check(c.touches_solid() and room.player_at().x < -2.5,"left platform")
	var rope: Dictionary = room.things.ropes[0]
	check(rope.segs.size()==12,"production rope")
	await shot("start")
	c.release_all()
	var hand: RigidBody3D = c.bodies[c.limbs[0].def.end]
	var diff: Vector3 = rope.segs[10].global_position-hand.global_position
	for b: RigidBody3D in c.bodies.values():
		b.global_position += diff
		b.linear_velocity = Vector3(5,1,0)
		Climber.sync_server(b)
	c.limbs[0].regrip = 0.0
	room.things._tick_rope_grabs()
	check(c.limbs[0].grab_other in rope.segs,"grabs by contact")
	var max_x := 0.0
	var landed := false
	for i in 62:
		if i == 27: c.release_all()
		await frames(4)
		if room.player_at().x > 2.5 and c.touches_solid(): landed = true
		max_x = maxf(max_x,rope.segs[10].global_position.x-room.position.x)
		await shot("%03d"%i)
	print("travel ",max_x)
	check(landed,"landed on right")
	check(max_x>0.4,"free end swings")
	c.release_all()
	for b: RigidBody3D in c.bodies.values():
		b.global_position.y -= 14
		Climber.sync_server(b)
	await frames(70)
	check(room.player_at().x < -2.5 and c.touches_solid(),"reset after falling")
	main._toggle_pause()
	main._peak_start_over()
	check(main.screen == "hud","restart resumes")
	main._to_title("")
	await frames(12)
	check(main.game.peak==null and main._rope_button.visible,"room removed")
	key(KEY_F6)
	await frames(30)
	check(main.game.peak!=null and main.screen=="hud","F6 reopens")
	main._to_title("")
	key(KEY_F4)
	await frames(10)
	check(not main._rope_button.visible,"F4 hides room")
	print("RESULT ",failures)
	if DisplayServer.get_name() == "headless": get_tree().quit(failures)
	else: main.quit_game()
