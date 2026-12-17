extends Peak
## Offline rig using the production Peak rope and the player's regular controls.
## Keep the loaded mountain intact and never read or write its save.
const FLOOR_Y := 1400.0
const SIDE := 4.0
const HALF_GAP := 2.5
const LENGTH := 6.0
var mountain: Peak

func setup(p_game, _sliced := false) -> void:
	game = p_game
	mountain = game.peak
	position = ORIGIN
	name = "RopeRoom"
	meta = {"order":[]}
	things = PeakThings.new(self)
	zones = PeakZones.new(self)
	audio = PeakAudio.new()
	add_child(audio)
	audio.setup(self)
	var top := FLOOR_Y + LENGTH + 0.55
	things.build_area({"id":"test", "ropes":[{"id":"swing", "kind":"rope",
		"at":[0.0, top], "seg":0.5, "len":LENGTH}]}, self)
	add_child(LuchaKit.box(Vector3(0.88,0.24,0.64), LuchaKit.GOLD, Vector3(0,top+0.12,0)))
	for side in [-1,1]:
		var body := _static_body(1.0)
		body.position = Vector3(side * (HALF_GAP + SIDE/2), FLOOR_Y - SIDE/2, 0)
		var size := Vector3(SIDE,SIDE,1.4)
		var shape := CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		shape.shape.size = size
		body.add_child(shape)
		body.add_child(LuchaKit.box(size, LuchaKit.RED))
		body.add_child(LuchaKit.box(Vector3(SIDE,0.22,1.42), LuchaKit.GOLD, Vector3(0,SIDE/2-0.11,0)))
		body.add_child(LuchaKit.box(Vector3(SIDE-0.4,SIDE-0.62,0.04), LuchaKit.GOLD, Vector3(0,-0.11,0.71)))
		body.add_child(LuchaKit.box(Vector3(SIDE-0.58,SIDE-0.8,0.04), LuchaKit.RED, Vector3(0,-0.11,0.74)))
		add_child(body)
		Climber.sync_server(body)

func begin() -> Vector2:
	active = true
	audio.begin()
	return world_of(Vector2(-HALF_GAP-1.3,FLOOR_Y+0.04))

func on_player(c: Climber, _fresh: bool) -> void:
	player = c
	things.on_player(c)
	_firm_pose = c.pose()

func tick(delta: float) -> void:
	if not active: return
	clock += delta
	if not is_instance_valid(player) or player.removed: player = null
	things.tick(delta)

func frame(delta: float, _cam: Camera3D) -> void:
	things.frame(delta)

func out_of_world(world_p: Vector2) -> bool:
	var p := local_of(world_p)
	return p.y < FLOOR_Y-4.3 or absf(p.x) > 10.0

func frame_room(cam: Camera3D) -> void:
	var size := cam.get_viewport().get_visible_rect().size
	var half := maxf(6.65, 7.3 * size.y / maxf(1.0,size.x))
	cam.position = position + Vector3(0,FLOOR_Y+1.5,half/tan(deg_to_rad(cam.fov*0.5)))

func save_now() -> void:
	pass

func leave() -> void:
	if game.peak != self: return
	active = false
	audio.end()
	player = null
	things.sleep_all()
	game.peak = mountain
	queue_free()
