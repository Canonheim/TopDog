extends Area3D
## Collectible visual and contact effect; the match director handles spawning and authority.
signal collected(body: Node3D)
signal burst_prepared
static var burst_cache_ready := false
static var shared_paper: BoxMesh
enum Rarity { WHITE, GREEN, BLUE, PURPLE, RED }
@export_enum("White", "Green", "Blue", "Purple", "Red") var rarity: int = Rarity.WHITE
const RarityStyle := preload("res://game/pinata_rarity.gd")
const PICKUP_RADIUS := 0.4736 # Scaled body mesh: center to farthest branch tip, excluding tassels/rope.
const BREAK_SOUND := preload("res://audio/sfx/pinata_break_party.wav")
const PINATA := preload("res://kit/models/pinata.glb")
const COLORS := [Color("ff365c"),Color("ffd533"),Color("22d9ce"),Color("a758ef"),Color("ff852e"),Color("70d94d")]
var contact_enabled := true
var burst_seed := -1
var taken := false
var pulse_time := 0.0
var visual: Node3D
var spinner: Node3D
var stars: Array[MeshInstance3D] = []
var burst_root: Node3D
var cleaning_burst := false

func _ready() -> void:
	collision_layer = 0
	collision_mask = Climber.LAYER_LIVE | Climber.LAYER_FROZEN | Climber.LAYER_PROP
	monitorable = false
	var shape := CollisionShape3D.new()
	shape.name = "PickupSphere"
	var sphere := SphereShape3D.new()
	sphere.radius = PICKUP_RADIUS
	shape.shape = sphere
	add_child(shape)
	visual = Node3D.new()
	add_child(visual)
	spinner = Node3D.new()
	visual.add_child(spinner)
	var model := PINATA.instantiate()
	spinner.add_child(model)
	model.scale = Vector3.ONE*.72
	model.position.y = .56
	CelPass.celify(model)
	for i in 2:
		var star := MeshInstance3D.new()
		star.mesh = _star(1.0)
		star.position.z = -.55 if i == 0 else -.48
		star.rotation.z = .28 if i == 0 else -.20
		star.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		visual.add_child(star)
		if i == 0:
			RarityStyle.decorate(star,clampi(rarity,0,4))
		else:
			CelPass.paint(star,Color("ff852e"))
		stars.append(star)
	_update_star_pulse()
	body_entered.connect(_touch)
	_prepare_burst()
	if not burst_cache_ready: _warm_burst()

## Called during boot, before the player reaches a match. Keep resources resident.
static func warm_at_boot(camera: Camera3D) -> Node3D:
	if burst_cache_ready: return null
	var holder := Node3D.new()
	holder.name = "PinataPreparation"
	camera.add_child(holder)
	holder.position = Vector3(0,0,-2)
	holder.scale = Vector3.ONE * 0.00001
	var pickup = new()
	pickup.contact_enabled = false
	pickup.monitoring = false
	pickup.burst_prepared.connect(func():
		holder.hide()
		holder.process_mode = Node.PROCESS_MODE_DISABLED)
	holder.add_child(pickup)
	return holder

static func _star(radius: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 10:
		var a := PI*.5+TAU*i/10
		var b := PI*.5+TAU*(i+1)/10
		var ra := radius if i%2==0 else radius*.45
		var rb := radius if (i+1)%2==0 else radius*.45
		for v in [Vector3.ZERO,Vector3(cos(b)*rb,sin(b)*rb,0),Vector3(cos(a)*ra,sin(a)*ra,0)]:
			st.set_normal(Vector3.BACK)
			st.add_vertex(v)
	return st.commit()

func _process(delta: float) -> void:
	if taken:
		if cleaning_burst and is_instance_valid(burst_root):
			if burst_root.get_child_count()>0:
				var child := burst_root.get_child(0)
				burst_root.remove_child(child)
				child.queue_free()
			else:
				burst_root.queue_free()
				queue_free()
		return
	_face_camera()
	pulse_time += delta
	_update_star_pulse()
	spinner.rotation.y += delta*.85
	stars[0].rotation.z += delta*.43
	stars[1].rotation.z -= delta*.77

func _face_camera() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null: return
	# Aim along this pickup's sightline, not just the camera's forward axis.
	# This also keeps off-center pickups aligned in perspective views.
	var direction := camera.global_basis.z if camera.projection == Camera3D.PROJECTION_ORTHOGONAL else camera.global_position - visual.global_position
	if direction.length_squared() < .000001: return
	visual.look_at(visual.global_position + direction, camera.global_basis.y, true)

func _update_star_pulse() -> void:
	# Closer base sizes, with a 30% overall reduction and opposite pulse phases.
	# Separate depth planes keep the rotating meshes from intersecting.
	var pulse := sin(pulse_time * TAU / 1.8)
	stars[0].scale = Vector3.ONE * .70 * (.96 + .05*pulse)
	stars[1].scale = Vector3.ONE * .70 * (.84 - .05*pulse)


func _touch(body: Node3D) -> void:
	if not contact_enabled or taken or not body is CollisionObject3D: return
	if not (body.collision_layer & collision_mask): return
	collect()
	collected.emit(body)

func collect() -> void:
	if taken: return
	taken = true
	visual.hide()
	set_deferred("monitoring",false)
	set_process(false)
	_burst()

func _prepare_burst() -> void:
	var rng := RandomNumberGenerator.new()
	if burst_seed < 0: rng.randomize()
	else: rng.seed = burst_seed
	burst_root = Node3D.new()
	burst_root.name = "PinataCollectionBurst"
	burst_root.hide()
	burst_root.process_mode = Node.PROCESS_MODE_DISABLED
	get_parent().add_child(burst_root)
	burst_root.global_position = global_position
	# Collection already replicates to every peer; its taken guard prevents double playback.
	var voice := AudioStreamPlayer3D.new()
	voice.name = "PinataBreakSound"
	voice.stream = BREAK_SOUND
	voice.bus = "Effects"
	voice.unit_size = 6.0
	burst_root.add_child(voice)
	voice.finished.connect(voice.queue_free)
	# Paper comes from the same center, with a dense quick burst and a falling tail.
	for i in 6:
		var paper := CPUParticles3D.new()
		paper.emitting = false
		if burst_seed >= 0:
			paper.use_fixed_seed = true
			paper.seed = burst_seed + i
		paper.amount = 12
		paper.lifetime = 1.65
		paper.one_shot = true
		paper.explosiveness = 1.0
		paper.direction = Vector3(cos(TAU*i/6),sin(TAU*i/6),.05)
		paper.spread = 38
		paper.initial_velocity_min = 1.0
		paper.initial_velocity_max = 3.3
		paper.gravity = Vector3(0,-2.5,0)
		paper.damping_min = .5
		paper.damping_max = 1.2
		paper.angular_velocity_min = -300
		paper.angular_velocity_max = 300
		paper.angle_max = 360
		paper.scale_amount_min = .55
		paper.scale_amount_max = 1.25
		if shared_paper == null:
			shared_paper = BoxMesh.new()
			shared_paper.size = Vector3(.075,.12,.008)
		paper.mesh = shared_paper
		paper.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		CelPass.paint(paper,COLORS[i])
		burst_root.add_child(paper)

	# Stratified angles leave no blank sector; each entire spark uses one swatch.
	for i in 24:
		var spark := Spark.new()
		spark.tint = COLORS[i%COLORS.size()]
		spark.history_time = -float(i%4)/120.0
		var angle := TAU*(i+rng.randf_range(-.4,.4))/24
		spark.velocity = Vector3(cos(angle),sin(angle),rng.randf_range(-.18,.18))*rng.randf_range(2.0,4.0)
		spark.bend = rng.randf_range(-1.5,1.5)
		spark.lifetime = rng.randf_range(.8,1.35)
		burst_root.add_child(spark)
		spark.set_process(false)

func _warm_burst() -> void:
	# Render a subpixel burst while the pickup appears, warming first-use pipelines.
	burst_root.scale = Vector3.ONE * 0.00001
	burst_root.show()
	burst_root.process_mode = Node.PROCESS_MODE_INHERIT
	for child in burst_root.get_children():
		if child is CPUParticles3D: child.emitting = true
		elif child is Spark:
			child.ribbon.set_instance_transform(0,Transform3D.IDENTITY)
			child.ribbon.visible_instance_count = 1
	for frame in 4:
		await get_tree().process_frame
		if taken: return
	burst_root.hide()
	burst_root.process_mode = Node.PROCESS_MODE_DISABLED
	for child in burst_root.get_children():
		if child is CPUParticles3D: child.emitting = false
		elif child is Spark: child.ribbon.visible_instance_count = 0
	burst_cache_ready = true
	burst_prepared.emit()

func _burst() -> void:
	burst_root.scale = Vector3.ONE
	burst_root.global_position = global_position
	burst_root.show()
	burst_root.process_mode = Node.PROCESS_MODE_INHERIT
	for child in burst_root.get_children():
		if child is CPUParticles3D:
			child.emitting = true
			child.restart()
		elif child is Spark: child.set_process(true)
		elif child is AudioStreamPlayer3D: child.play()
	get_tree().create_timer(2.0).timeout.connect(func():
		if is_instance_valid(burst_root): burst_root.hide()
		cleaning_burst = true
		set_process(true))

class Spark extends Node3D:
	var tint := Color.WHITE
	var velocity := Vector3.ZERO
	var bend := 0.0
	var lifetime := 1.0
	var age := 0.0
	var head: MeshInstance3D
	var tail: MultiMeshInstance3D
	var ribbon := MultiMesh.new()
	static var shared_ball: SphereMesh
	static var shared_strip: QuadMesh
	var history: Array[Vector3] = []
	var history_time := 0.0
	func _ready() -> void:
		head = MeshInstance3D.new()
		if shared_ball == null:
			shared_ball = SphereMesh.new()
			shared_ball.radius = .045
			shared_ball.height = .09
			shared_ball.radial_segments = 8
			shared_ball.rings = 4
		head.mesh = shared_ball
		head.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(head)
		CelPass.paint(head,tint)
		tail = MultiMeshInstance3D.new()
		if shared_strip == null:
			shared_strip = QuadMesh.new()
			shared_strip.size = Vector2.ONE
		ribbon.transform_format = MultiMesh.TRANSFORM_3D
		ribbon.mesh = shared_strip
		ribbon.instance_count = 6
		ribbon.visible_instance_count = 0
		tail.multimesh = ribbon
		tail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(tail)
		CelPass.paint(tail,tint)
		history.append(Vector3.ZERO)
	func _process(delta: float) -> void:
		age += delta
		if age >= lifetime:
			hide()
			set_process(false)
			return
		velocity = velocity.rotated(Vector3.BACK,bend*delta)
		velocity *= exp(-.55*delta)
		head.position += velocity*delta
		head.scale = Vector3.ONE*maxf(.03,1.0-smoothstep(lifetime*.65,lifetime,age))
		history_time += delta
		if history_time >= 1.0/30:
			history_time = fmod(history_time,1.0/30)
			history.push_front(head.position)
			if history.size()>7: history.pop_back()
		else: return
		if history.size()<2: return
		ribbon.visible_instance_count = history.size()-1
		for i in history.size()-1:
			var delta_position := history[i]-history[i+1]
			var length := maxf(delta_position.length(),.00001)
			var direction := delta_position/length
			var across := Vector3(-direction.y,direction.x,0).normalized()
			var width := .027*(1.0-(float(i)+.5)/history.size())*head.scale.x
			var basis := Basis(across*maxf(width*2,.00001),direction*length,Vector3.BACK)
			ribbon.set_instance_transform(i,Transform3D(basis,(history[i]+history[i+1])*.5))

func _exit_tree() -> void:
	if is_instance_valid(burst_root): burst_root.queue_free()
