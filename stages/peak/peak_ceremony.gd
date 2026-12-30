class_name PeakCeremony
extends Node3D
## THE BELT CEREMONY (note 101, Parker 11-13: "when you get the belt, make have you hold the belt above your head and rotate
## around and fly into the air with fanning lights coming off you spinning with a ceremonious orchestra"). Played on the
## summit before the TOP DOG card: a figure in the player's own look stands in for him (the climber himself waits, hidden,
## holding the winners' stand), lifts the belt over his head, turns round and rises while flat rays of light fan out behind
## him. `done` when it is over (a button skips it after SKIP_AFTER s); `land()` once the card is put away brings him down.
signal done

const SECONDS := 11.0
const LIFT_S := 1.1  # the arms and the belt going up
const RISE := 2.8  # m
const TURNS := 3.0
const SKIP_AFTER := 3.0
const RAYS := 14
const RAY_LEN := 26.0
const Drivers := preload("res://climber/drivers.gd")
const BodyLayout := preload("res://climber/body_layout.gd")

var peak: Peak
var _figure: Node3D
var _arms: Array = []  # [limb node, its own transform, side, shoulder pivot]
var _belt: Node3D
var _rays: Array = []
var _t := 0.0
var _over := false
var _landing := -1.0
var _driver = null
var _hidden: Array = []
var _still := Drivers.NullDriver.new()
var _podium_belt: Node3D
var _feet := Vector3.ZERO
var _hand_mid := 1.0


func begin(pk: Peak, feet: Vector2, belt: Node3D) -> void:
	peak = pk
	_podium_belt = belt
	peak.add_child(self)
	_feet = Vector3(feet.x, feet.y, 0.0)
	position = _feet
	var c := peak.player
	_driver = c.driver
	c.driver = _still
	# He stands on first place while the figure stands in: a hand on the belt from below would let go and fall.
	c.release_all()
	c.apply_pose(c.standing_pose(feet + Vector2(Peak.ORIGIN.x, Peak.ORIGIN.y) + Vector2(0, 0.05)))
	for b: RigidBody3D in c.bodies.values():
		b.linear_velocity = Vector3.ZERO
		b.angular_velocity = Vector3.ZERO
	for ch in c.bodies.values():
		if ch is Node3D and (ch as Node3D).visible:
			_hidden.append(ch)
			(ch as Node3D).visible = false
	if _podium_belt != null:
		_podium_belt.visible = false
	var look: Dictionary = Wardrobe.clean(Wardrobe.for_slot(0))
	look.belt = 0  # (it is in his hands)
	_figure = Wardrobe.model(look).instantiate() as Node3D
	Wardrobe.apply(_figure, look)
	_figure.scale = Vector3.ONE * Feel.get_k("body_scale")
	_figure.rotation.y = PI
	for side: int in [1, -1]:
		var pivot: Vector3 = BodyLayout.model_at("shoulder_l" if side == 1 else "shoulder_r")
		for nm in ["Shoulder", "Wrist", "Hand"]:
			var limb := _figure.find_child(("" if side == 1 else "L_") + nm, true, false) as Node3D
			if limb != null:
				_arms.append([limb, limb.transform, side, pivot])
	CelPass.celify(_figure)
	add_child(_figure)
	_belt = Peak.kit("champion_belt")
	if _belt != null:
		CelPass.celify(_belt)
		_figure.add_child(_belt)
	for i in RAYS:
		add_child(_ray(i))
	_pose(0.0)


func _ray(i: int) -> MeshInstance3D:
	var half := deg_to_rad(7.0 if i % 2 == 0 else 3.6)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in [Vector3.ZERO, Vector3(sin(half), cos(half), 0) * RAY_LEN, Vector3(-sin(half), cos(half), 0) * RAY_LEN]:
		st.add_vertex(p)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color("#FFE98A") if i % 2 == 0 else Color("#FFFFFF")
	mat.albedo_color.a = 0.0
	mat.no_depth_test = false
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position.z = -6.0 - 0.02 * float(i % 2)
	_rays.append(mi)
	return mi


## The whole picture `t` s in.
func _pose(t: float) -> void:
	var up := smoothstep(0.0, LIFT_S, t)
	var fly := smoothstep(LIFT_S, SECONDS - 2.0, t)
	_figure.position.y = RISE * fly + 0.06 * sin(t * 2.2) * fly
	_figure.rotation.y = PI + TAU * TURNS * smoothstep(LIFT_S, SECONDS - 0.8, t)
	var hands := Vector3.ZERO
	var n := 0
	for a: Array in _arms:
		var turn := Basis(Vector3.BACK, float(a[2]) * lerpf(-0.6, ARM_UP, up))
		(a[0] as Node3D).transform = Transform3D(turn, (a[3] as Vector3) - turn * (a[3] as Vector3)) * (a[1] as Transform3D)
		if str((a[0] as Node3D).name).ends_with("Hand"):
			hands += _in_figure(a[0])
			n += 1
	if _belt != null and n > 0:
		_belt.position = hands / float(n) + Vector3(0, BELT_UP, 0)
		_belt.rotation.y = PI
		_belt.scale = Vector3.ONE * BELT_SCALE / _figure.scale.x
	var show := smoothstep(LIFT_S * 0.7, LIFT_S + 0.9, t) * (1.0 - smoothstep(SECONDS - 0.5, SECONDS + 0.3, t) * 0.35)
	for i in _rays.size():
		var r: MeshInstance3D = _rays[i]
		r.position.y = _figure.position.y + 1.0
		r.rotation.z = TAU * float(i) / float(RAYS) + t * 0.42
		r.scale = Vector3(1, maxf(0.001, show), 1)
		((r.material_override) as StandardMaterial3D).albedo_color.a = (0.50 if i % 2 == 0 else 0.62) * show


const ARM_UP := 1.12  # rad past the model's own arms-out
const BELT_UP := -0.12
const BELT_SCALE := 1.0


## Where the follow camera wants to be: him and the belt, close (half the picture's height is CAM_HALF m).
func cam_at(tan_half: float) -> Vector3:
	return Vector3(_feet.x + Peak.ORIGIN.x, _feet.y + Peak.ORIGIN.y + _figure.position.y + 1.25, CAM_HALF / tan_half)


const CAM_HALF := 3.3


## The middle of a limb's mesh, in the figure's own frame.
func _in_figure(n: Node3D) -> Vector3:
	var x := Transform3D.IDENTITY
	var q: Node = n
	while q != null and q != _figure:
		if q is Node3D:
			x = (q as Node3D).transform * x
		q = q.get_parent()
	var mi := n as MeshInstance3D
	return x * (mi.mesh.get_aabb().get_center() if mi != null and mi.mesh != null else Vector3.ZERO)


func _process(delta: float) -> void:
	if _landing >= 0.0:
		_landing += delta
		_figure.position.y = move_toward(_figure.position.y, 0.0, 6.0 * delta)
		for r: MeshInstance3D in _rays:
			r.scale.y = maxf(0.001, r.scale.y - delta * 3.0)
		if _figure.position.y <= 0.0 and _landing > 0.35:
			end()
		return
	_t = minf(_t + delta, SECONDS) if not _over else _t + delta
	_pose(minf(_t, SECONDS))
	if _over:  # (behind the card he keeps turning in his light)
		_figure.rotation.y = PI + (_t - SECONDS) * 0.5
		for i in _rays.size():
			(_rays[i] as MeshInstance3D).rotation.z = TAU * float(i) / float(RAYS) + _t * 0.42
	elif _t >= SECONDS:
		_finish()


func _input(event: InputEvent) -> void:
	if _over or _t < SKIP_AFTER or event.is_echo() or not event.is_pressed() or _pauses(event):
		return
	if event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton:
		_t = SECONDS
		_pose(_t)
		_finish()


## The button that pauses only pauses.
func _pauses(event: InputEvent) -> bool:
	if event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_ESCAPE:
		return true
	for b: Dictionary in Players.binds["kbm"].get("pause", []):
		if event is InputEventKey and int(b.get("key", -1)) == (event as InputEventKey).physical_keycode:
			return true
		if event is InputEventMouseButton and int(b.get("mouse", -1)) == (event as InputEventMouseButton).button_index:
			return true
	for b: Dictionary in Players.binds["pad"].get("pause", []):
		if event is InputEventJoypadButton and int(b.get("pad", -1)) == (event as InputEventJoypadButton).button_index:
			return true
	return false


## Its orchestra stops and goes on with the game (the Peak's sounds play on under the pause menu).
func _notification(what: int) -> void:
	if peak != null and is_instance_valid(peak) and (what == NOTIFICATION_PAUSED or what == NOTIFICATION_UNPAUSED):
		peak.audio.ceremony_paused(what == NOTIFICATION_PAUSED)


func _finish() -> void:
	if _over:
		return
	_over = true
	done.emit()


## Down again, and the climber back in his own body.
func land() -> void:
	if _landing < 0.0:
		_over = true
		_landing = 0.0


func end() -> void:
	if peak != null and is_instance_valid(peak.player):
		for ch in _hidden:
			if is_instance_valid(ch):
				(ch as Node3D).visible = true
		if peak.player.driver == _still:
			peak.player.driver = _driver
	if peak != null and peak.ceremony == self:
		peak.ceremony = null
		peak.audio.ceremony_stop(0.6)
	queue_free()


## The belt back on the stand (a new climb).
static func belt_back(pk: Peak) -> void:
	var b := pk.podium_belt()
	if b != null:
		b.visible = true
