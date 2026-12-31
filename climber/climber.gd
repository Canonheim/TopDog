class_name Climber
extends Node
## THE CLIMBER: one physical knight. 16 RigidBody3D pieces on 15 hinge joints,
## every piece locked to the play plane (z = 0): it moves in x/y and turns about z
## only, so it plays exactly flat and looks fully 3D.
##
## Physics: Jolt. Godot 2D's pins were tried first and failed the P1 spike (no
## working angle limits; joints stretched 0.3-1.4 m under swings). The record is
## docs/BOOK.md "The physics call" and docs/spike/.
##
## The rules it plays by (the reference game's, Parker 2026-11-07):
## - A hand or foot that is NOT held sticks to whatever it touches, by itself, and
##   stays stuck. Pressing its button picks it up (unsticks it); while held it aims
##   where the driver says (stick or mouse) and cannot stick. Letting go plants it:
##   if it's on something, it sticks right there.
## - A held limb only DRIVES while you're attached by something else: another hand
##   or foot stuck, or another climber holding you. Pick up your last stuck limb
##   in midair and you fall. On landing, loose limbs settle into a passive grip.
## - The torso is three pieces with springy left/right flex. With one grip the
##   active limb can swing the whole body about the planted end.
## - freeze() turns every piece static where it is: the body joins the tower.
##
## THE DRAG (the reference game's model, read off it by playing it, 2026-11-07):
## holding a limb PULLS ITS HAND OR FOOT toward the target (the mouse point, or the
## pad's steered point) with a strong elastic pull, capped at Feel drag_strength
## body-weights. Nothing aims the joints: the pulled hand drags the arm straight
## toward the target and the body after it. Every joint has FRICTION (a Jolt hinge
## motor holding still with a capped torque), so the body keeps whatever pose it's
## pushed into, and under a pull the knees and elbows buckle sideways, either way.
## The pulled limb's own joints are nearly free so it follows the pull. The torso's
## two spine joints and the neck are soft springs. Elbows and knees turn all the
## way round, through themselves, against THE SOFT FOLD.

const Layout := preload("res://climber/body_layout.gd")

const LAYER_WORLD := 1
const LAYER_LIVE := 2
const LAYER_FROZEN := 4
const LAYER_PROP := 8
const SOLID_MASK := LAYER_WORLD | LAYER_LIVE | LAYER_FROZEN
const DEPTH := 0.24  # how thick a box piece is through the plane, for contacts (m)
## THE SOFT FOLD (Parker 11-08): elbows and knees turn a full 360 degrees again,
## but folding through the joint meets resistance from FOLD_START degrees of bend,
## strongest at 180 (Feel fold_resistance). Past 180 it helps you through, so a
## limb rotated around comes easily and a straight pull back inward doesn't.
const ANKLE_LIMIT_DEG := 30.0  # feet turn at most this far either way from the shin (Parker 11-09)
const WRIST_LIMIT_DEG := 30.0  # hands the same from the forearm (Parker 11-09, with THE SLIP)
## THE SLIP (Parker 11-09): a stuck hand or foot turns on what it holds once its wrist
## or ankle comes this close to the stop, so the body still swings all the way round it.
const SLIP_EDGE_DEG := 3.0
const WRIST_CLOSE_RATE := 4.0  # a let-go hand's stop closes back to 30 degrees this fast (rad/s)
const SLAP_QUIET_S := 0.6  # no slaps for this long after spawning (the feet settle)
## THE ROPES (Parker 11-08: "the ropes on the side of the ring to bounce you if you
## run into them, with more force than you hit them with"): the side ropes stand at
## +-rope_x, between ROPE_LOW and ROPE_HIGH above the canvas. Set by Game from the
## stage; 0 = no ropes (tests, the dock).
static var rope_x := 0.0
const ROPE_LOW := 0.15
const ROPE_HIGH := 1.55
const ROPE_COOLDOWN := 0.25
var _rope_wait := 0.0
const FOLD_START_DEG := 150.0  # the old stop's angle: everything before it is free
const FOLD_REACH_DEG := 150.0  # the folded reach the steering keeps clear of the root
## The engine's hinge sign conventions, pinned by the --spike "signs" test.
const END_PIECES := ["hand_l", "hand_r", "foot_l", "foot_r"]  # what a grip or a weld holds by
const MOTOR_SIGN := -1.0  # Jolt: a positive motor velocity spins the child CW (pinned by --spike signs)
const LIMIT_FLIP := true  # Jolt: the hinge angle runs clockwise about +z (pinned by --spike signs)

enum State { LIVE, PUPPET, FROZEN }

signal froze(climber: Climber)
signal limb_selected(index: int, release_velocity: Vector3)
signal grab_lost(climber: Climber, limb: int)
signal grip_anchor_changed(climber: Climber, limb: int, target: Climber)
signal push_load_requested(source_id: int, limb: int, pressure: float)
signal rope_bounced(at: Vector3, speed: float)
signal grab_made(climber: Climber, limb: int, other: Object)
signal release_contact(position: Vector3)
signal exerted
signal knocked_out
signal knockout_changed(active: bool)

var state := State.LIVE
var climber_id := 0
var local_slot := -1  # the local Players slot driving this climber, or -1
var owner_peer := 1
var player_id := 0
var display_name := "Climber"
var tint := Color(1, 1, 1)
## Something with held(limb: int) -> bool, aim(climber, limb: int) -> Variant
## (null = keep the pose; {"dir": Vector2, "mag": float}; or {"point": Vector2}),
## lock_pressed() -> bool. See climber/drivers.gd.
var driver: Object = null

var body_scale := 0.9
var bodies := {}  # piece name -> RigidBody3D
# Same build order as bodies.values(), without allocating a copy for every physics read.
var _pieces: Array[RigidBody3D] = []
## LIVE CLIMBERS GRAB EACH OTHER (Parker's call 10; taken out in 0.3.30, put back
## 11-08: "Dan took out grabbing people. Put it back in").
var grabbed_by := 0  # grabs other climbers hold on me (local joints)
var held_by: Array = []  # the climbers holding me (one entry per holder), for THE GROUNDED GROUP
var puppet_on_support := false
var remote_grabbed := 0  # grabs on me reported from other machines
## Online: forces other machines' climbers put on my pieces, piece -> Vector2 (N).
var remote_pulls := {}
var incoming_grip_pieces := {}  # Reliable contact lifetime, independent of force packet expiry.
var remote_grip_pieces := {}
var presentation: Node
var reset_charge := 0.0
var visual_grips := {}
var remote_grip_targets := {}  # Logical outgoing edges from remote grip notifications.
var remote_grip_extra := {}  # limb -> the [my hand, its piece] pairs my holding hand passes through there (set_remote_grip)
var joints := {}  # joint name -> Dictionary
var limbs: Array = []  # per limb: Dictionary (see _build_limbs)
var total_mass := 0.0
var spawn_at := Vector2.ZERO
const KNOCKOUT_DURATION := 1.6
var knockout_left := 0.0
var knockout_stars: Node3D
const KnockoutStars := preload("res://climber/knockout_stars.gd")
var _impact_guard := 0.0
var _pull_load := 0.0
var _incoming_pull := 0.0
var remote_support := false
var live_time := 0.0
var removed := false
## THE PEAK (stages/peak). In water (`float_mode`) the limbs work with nothing gripped,
## and what a held limb pulls with is paid by the chest, so only the water's push on a
## moving hand carries the body: that's the swim. `scramble` is the Peak's softlock
## net: lying on slick with nothing to hold, a weak pull that drags along the ground.
var float_mode := false
var scramble := false
var support_extra: bool:
	get:
		return float_mode or scramble
var _shape_geo := {}  # piece -> [kind, data...] for height reads (local, m)
var _grunt_wait := 2.0
var _active_limb := -1
var _rope_reach_time := 0.0
var _rope_reach_limb := -1
var _neutral_angles := {}
var _buttons_down := [false, false, false, false]
var _gravity_scale := -1.0
var _root: Node3D
var remote_strain := PackedByteArray()
var remote_strain_at := -1.0
var remote_strain_seq := -1
var strain_visible := true
var _glyphs: Array = []  # per limb: the Sprite3D / Label3D riding the hand or foot
var _neck: Array = []  # [the head's mesh, the chest's]: THE BENDING NECK
var _hand_meshes := {}  # hand piece -> [mesh, its rest transform on the body]: THE DRAWN WRIST
var _wrists := {}  # hand piece -> [forearm body, hand body, the wrist in the forearm's frame]
## THE GROW-IN (Parker 11-10): "when a players spawns, make them grow from nothing at
## ground level and get bigger, pushing anything in their way out of the way... Grow
## over the time frame of .3 seconds". While it runs the pieces are held (no physics,
## no collisions) and drawn scaled about the feet, and an invisible block the climber's
## size grows with them, shoving climbers, the chair and the partner aside.
const GROW_S := 0.3
var _grow_t := -1.0  # seconds into the grow-in; < 0 = not growing
var _grow_full := {}  # piece -> its full-size Transform3D
var _grow_kids := {}  # Node3D child of a piece -> its full-size local transform
var _grow_block: StaticBody3D = null
var _grow_box: BoxShape3D = null
var _grow_size := Vector2.ONE  # the block at full size (w, h), from the feet up


# ---------------------------------------------------------------- frames

## WHOSE BODY IS THIS (the 11-10 input sweep): a piece's climber, or null for the
## arena, a prop, or a GHOST (a piece whose climber no longer exists). Every lookup
## goes through here: a typed read of a freed climber is a script error, and one of
## those inside the tick stopped that climber's grabs and steering dead for as long as
## it touched the ghost ("his controller randomly stopped working").
static func climber_of(o: Object) -> Climber:
	if o == null or not is_instance_valid(o) or not o.has_meta("climber"):
		return null
	var m = o.get_meta("climber")
	if m == null or not is_instance_valid(m):
		return null
	return m as Climber


## A piece that says it's a climber's but whose climber is gone: touches nothing,
## holds nobody up, can't be grabbed.
static func is_ghost(o: Object) -> bool:
	return o != null and is_instance_valid(o) and o.has_meta("climber") and climber_of(o) == null


static func angle_of(b: Node3D) -> float:
	var x := b.global_transform.basis.x
	return atan2(x.y, x.x)


static func pos2(b: Node3D) -> Vector2:
	var p := b.global_position
	return Vector2(p.x, p.y)


static func xf2(b: Node3D) -> Transform2D:
	return Transform2D(angle_of(b), pos2(b))


## THE LATE TRANSFORM LAW: push a moved body's transform to the physics server
## now, so a joint made next anchors where the body IS (Godot 2D anchored pins to
## stale transforms and tore them 2 m apart; 3D is pushed too, to be sure).
static func sync_server(b: CollisionObject3D) -> void:
	PhysicsServer3D.body_set_state(b.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, b.global_transform)


# ---------------------------------------------------------------- build

## Build the body standing in the T-pose with its feet at `feet` (y-up metres).
## root: a Node3D in the world (physics and visuals share it). model: the knight
## glb, or null for a headless battery.
func build(feet: Vector2, root: Node3D, model: PackedScene = null) -> void:
	add_to_group("climbers")
	body_scale = Feel.get_k("body_scale")
	spawn_at = feet
	_root = root
	var s := body_scale
	var friction_ends := Feel.get_k("friction_ends")
	var friction_body := Feel.get_k("friction_body")
	var visual: Node3D = null
	if model != null:
		visual = model.instantiate()
		root.add_child(visual)
		# The knight faces -z in its file: turn it to face the camera, and scale it.
		visual.global_transform = Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE * s), Vector3(feet.x, feet.y, 0.0))
	for pname in Layout.ORDER:
		var p: Dictionary = Layout.PIECES[pname]
		var shape: Array = p.shape
		var centre: Vector2
		var col := CollisionShape3D.new()
		match shape[0]:
			"circle":
				centre = (shape[1] + Layout.shift(pname)) * s
				var sp := SphereShape3D.new()
				sp.radius = shape[2] * s
				col.shape = sp
				_shape_geo[pname] = ["circle", shape[2] * s]
			"capsule":
				var a: Vector2 = (shape[1] + Layout.shift(pname)) * s
				var b: Vector2 = (shape[2] + Layout.shift(pname)) * s
				centre = (a + b) * 0.5
				var r: float = shape[3] * s
				var cap := CapsuleShape3D.new()
				cap.radius = r
				cap.height = a.distance_to(b) + 2.0 * r
				col.shape = cap
				var d := b - a
				# CapsuleShape3D runs along local y; lay it onto a->b in the plane.
				col.rotation = Vector3(0, 0, d.angle() - PI * 0.5)
				_shape_geo[pname] = ["capsule", -d * 0.5, d * 0.5, r]
			"box":
				centre = (shape[1] + Layout.shift(pname)) * s
				var bx := BoxShape3D.new()
				var he: Vector2 = shape[2] * s
				bx.size = Vector3(he.x * 2.0, he.y * 2.0, DEPTH)
				col.shape = bx
				_shape_geo[pname] = ["box", he]
		var body := RigidBody3D.new()
		body.name = "%s_%d" % [pname, climber_id]
		body.mass = float(p.mass) * s * s * s
		total_mass += body.mass
		var mat := PhysicsMaterial.new()
		mat.friction = friction_ends if _is_end(pname) else friction_body
		mat.bounce = Feel.get_k("bounce")
		body.physics_material_override = mat
		body.gravity_scale = Feel.climber_gravity(false)
		body.linear_damp = Feel.get_k("linear_damp")
		body.angular_damp = Feel.get_k("angular_damp")
		body.can_sleep = false
		body.axis_lock_linear_z = true
		body.axis_lock_angular_x = true
		body.axis_lock_angular_y = true
		body.collision_layer = LAYER_LIVE
		body.collision_mask = SOLID_MASK | LAYER_PROP
		body.contact_monitor = true
		body.max_contacts_reported = 16 if _is_end(pname) else 6
		if _is_end(pname):
			body.continuous_cd = true
		body.set_meta("climber", self)
		body.set_meta("piece", pname)
		body.add_child(col)
		body.position = root.to_local(Vector3(feet.x + centre.x, feet.y + centre.y, 0.0))
		root.add_child(body)
		sync_server(body)
		bodies[pname] = body
		_pieces.append(body)
		if visual != null:
			var mesh: Node3D = visual.find_child(p.mesh, true, false)
			if mesh != null:
				var keep := mesh.global_transform
				var sh := Layout.shift(pname) * s  # the wide shoulders: the arm mesh rides out with its piece
				keep.origin += Vector3(sh.x, sh.y, 0.0)
				mesh.get_parent().remove_child(mesh)
				body.add_child(mesh)
				mesh.global_transform = keep
				if pname.begins_with("hand"):
					_hand_meshes[pname] = [mesh, mesh.transform]
					# THE DRAWN WRIST IS NOT BLENDED (Parker 11-22: spinning the hand, it was "glitching off my
					# body a bunch for a few frames"): _draw_wrists turns the mesh every frame, so smooth
					# motion's blend between ticks smeared it up to half a metre off the wrist while the
					# physics hand never left it (tests/hand_spin_probe). It still rides the blended hand.
					mesh.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if bodies.has("head") and visual != null:
		_neck = [bodies["head"].find_child("Head", true, false), bodies["chest"].find_child("Chest", true, false)]
	if visual != null:
		visual.queue_free()
	# No self-collision: a climber's own pieces pass through each other, limbs fold
	# through themselves (Parker 11-07, again 11-08: "go through each other
	# completely"). THE SOFT FOLD in the joints is the only resistance.
	var names := Layout.ORDER
	for i in names.size():
		for j in range(i + 1, names.size()):
			bodies[names[i]].add_collision_exception_with(bodies[names[j]])
	_build_joints(feet)
	for hand_name in _hand_meshes:
		var wrist: Dictionary = joints.get("wrist" + (hand_name as String).substr(4), {})
		if not wrist.is_empty():
			_wrists[hand_name] = [wrist.a, wrist.b, wrist.local_a]  # kept past the joints (puppets, the frozen)
	_build_limbs()
	_hands_on_hips()
	_stand_rel = pose()  # (standing_pose: the body as built, kept relative to its feet)
	for k in range(0, _stand_rel.size(), 3):
		_stand_rel[k] -= feet.x
		_stand_rel[k + 1] -= feet.y
	set_tint(tint)
	presentation = preload("res://climber/grip_presentation.gd").new()
	presentation.actor = self
	add_child(presentation)


## The file's T-pose is the build pose; a climber STANDS with its arms at its sides
## (0.46 m wide, not 1.8 m), so spawns next to each other or next to the barrel
## don't start tangled. Each arm swings 90 degrees about its shoulder, pieces and
## joints together, before the first physics tick.
## HANDS ON HIPS (Parker 11-08: "when climber spawns, their hands are on their
## hips"): each arm is solved as two bones before the first physics tick. The
## shoulder stays, the hand goes to the side of the pelvis, the elbow bends
## outward. Forearm and hand turn together (wrist straight).
func _hands_on_hips() -> void:
	var pelvis: RigidBody3D = bodies["pelvis"]
	var P := pos2(pelvis)
	var half_w := 0.22 * body_scale
	for ld in Layout.LIMBS:
		if not bool(ld.arm):
			continue
		var side := -1.0 if ld.id == "arm_l" else 1.0  # screen side
		var S0: Vector2 = joints[ld.root].at
		var E0: Vector2 = joints[ld.mid].at
		var hand: RigidBody3D = bodies[ld.end]
		var H0 := pos2(hand)
		var l1 := S0.distance_to(E0)
		var l2 := E0.distance_to(H0)
		var T := P + Vector2(side * (half_w + 0.06 * body_scale), 0.03 * body_scale)
		var d := clampf(S0.distance_to(T), absf(l1 - l2) + 0.001, l1 + l2 - 0.001)
		var to_t := (T - S0).normalized()
		var a := acos(clampf((l1 * l1 + d * d - l2 * l2) / (2.0 * l1 * d), -1.0, 1.0))
		# Two elbow solutions: take the one further out from the body.
		var e1 := S0 + to_t.rotated(a) * l1
		var e2 := S0 + to_t.rotated(-a) * l1
		var E := e1 if absf(e1.x - P.x) > absf(e2.x - P.x) else e2
		var th1 := (E - S0).angle() - (E0 - S0).angle()
		var th2 := (T - E).angle() - (H0 - E0).angle()
		_turn_piece(bodies[ld.up], S0, S0, th1)
		_turn_piece(bodies[ld.lo], E0, E, th2)
		_turn_piece(hand, E0, E, th2)


## Turn a piece by `th` about its old pivot, and carry it to the new pivot.
func _turn_piece(b: RigidBody3D, pivot_old: Vector2, pivot_new: Vector2, th: float) -> void:
	var p := pos2(b)
	var q := pivot_new + (p - pivot_old).rotated(th)
	b.global_transform = Transform3D(Basis(Vector3.BACK, angle_of(b) + th), Vector3(q.x, q.y, 0.0))
	sync_server(b)


func _arms_down() -> void:
	for ld in Layout.LIMBS:
		if not bool(ld.arm):
			continue
		var j: Dictionary = joints[ld.root]
		var S: Vector2 = j.at
		var turn := PI * 0.5 if ld.id == "arm_l" else -PI * 0.5  # left arm: 180 -> 270; right: 0 -> -90
		for pname in [ld.up, ld.lo, ld.end]:
			var b: RigidBody3D = bodies[pname]
			var p := pos2(b)
			var q := S + (p - S).rotated(turn)
			b.global_transform = Transform3D(Basis(Vector3.BACK, angle_of(b) + turn), Vector3(q.x, q.y, 0.0))
			sync_server(b)


static func _is_end(pname: String) -> bool:
	return pname.begins_with("hand") or pname.begins_with("foot")


func _build_joints(feet: Vector2) -> void:
	var s := body_scale
	var kids := {}
	for jn in Layout.JOINTS:
		var jd: Dictionary = Layout.JOINTS[jn]
		if not kids.has(jd.a):
			kids[jd.a] = []
		kids[jd.a].append(jd.b)
	for jn in Layout.JOINTS:
		var jd: Dictionary = Layout.JOINTS[jn]
		var a: RigidBody3D = bodies[jd.a]
		var b: RigidBody3D = bodies[jd.b]
		var at := feet + ((jd.at as Vector2) + Layout.shift(jn)) * s
		var at3 := Vector3(at.x, at.y, 0.0)
		var lim: Array = jd.lim
		if jd.kind == "spine":
			var sl := Feel.get_k("spine_limit")
			lim = [-sl, sl]
		var rid := PhysicsServer3D.joint_create()
		# Hinge axis = local z of both frames; frames at the anchor, unrotated.
		PhysicsServer3D.joint_make_hinge(rid, a.get_rid(), Transform3D(Basis(), a.to_local(at3)), b.get_rid(), Transform3D(Basis(), b.to_local(at3)))
		PhysicsServer3D.joint_disable_collisions_between_bodies(rid, true)
		# Every limb joint turns freely all the way round (Parker 11-07, again 11-08);
		# folding an elbow or knee through itself meets THE SOFT FOLD instead of a stop.
		if jd.kind in ["spine", "neck"]:
			set_hinge_limits(rid, float(lim[0]), float(lim[1]))
		elif jn.begins_with("ankle") or jn.begins_with("wrist"):
			# THE ANKLE AND WRIST STOPS (Parker 11-09: "the feet keep breaking at the
			# ankles ... so they don't turn more than 30 degrees in either direction",
			# then the hands too). A stuck end SLIPS on its hold at the stop (_tick_slip),
			# so the stop shapes the look without pinning the body to one angle. The
			# hand you are steering drops its stop while held (_tick_slip, THE DRAWN WRIST).
			var stop := ANKLE_LIMIT_DEG if jn.begins_with("ankle") else WRIST_LIMIT_DEG
			lim = [-stop, stop]
			set_hinge_limits(rid, float(lim[0]), float(lim[1]))
		else:
			lim = [-360.0, 360.0]
		PhysicsServer3D.hinge_joint_set_flag(rid, PhysicsServer3D.HINGE_JOINT_FLAG_ENABLE_MOTOR, true)
		PhysicsServer3D.hinge_joint_set_param(rid, PhysicsServer3D.HINGE_JOINT_MOTOR_TARGET_VELOCITY, 0.0)
		PhysicsServer3D.hinge_joint_set_param(rid, PhysicsServer3D.HINGE_JOINT_MOTOR_MAX_IMPULSE, 0.0)
		# Effective inertia of everything hanging off the child, about the anchor.
		var ieff := 0.0
		var stack: Array = [jd.b]
		while not stack.is_empty():
			var pn: String = stack.pop_back()
			var pb: RigidBody3D = bodies[pn]
			ieff += _piece_inertia(pn, pb.mass) + pb.mass * pos2(pb).distance_squared_to(at)
			if kids.has(pn):
				stack.append_array(kids[pn])
		# And the other side: everything NOT hanging off the child, about the anchor.
		# A stuck foot's ankle holds the BODY up, so its servo is sized by this.
		var child_set := {}
		var st: Array = [jd.b]
		while not st.is_empty():
			var pn: String = st.pop_back()
			child_set[pn] = true
			if kids.has(pn):
				st.append_array(kids[pn])
		var other := 0.0
		for pn in bodies:
			if not child_set.has(pn):
				var pb: RigidBody3D = bodies[pn]
				other += _piece_inertia(pn, pb.mass) + pb.mass * pos2(pb).distance_squared_to(at)
		joints[jn] = {
			"rid": rid, "a": a, "b": b, "kind": jd.kind, "at": at,
			"lo": deg_to_rad(float(lim[0])), "hi": deg_to_rad(float(lim[1])),
			"ieff": ieff, "ieff_other": other, "local_a": xf2(a).affine_inverse() * at,
			"win": deg_to_rad(float(lim[1])), "stop_on": true,  # a wrist's live stop window (rad)
			"spin": 0.0, "impulse": 0.0,  # what its motor was last told (_tick_joints, _motor_off)
		}


## A joint's motor let go: limp.
static func _motor_off(j: Dictionary) -> void:
	j.impulse = 0.0
	PhysicsServer3D.hinge_joint_set_param(j.rid, PhysicsServer3D.HINGE_JOINT_MOTOR_MAX_IMPULSE, 0.0)


## Limits in the layout are degrees of the child CCW relative to the parent.
static func set_hinge_limits(rid: RID, lo_deg: float, hi_deg: float) -> void:
	var lo := deg_to_rad(lo_deg)
	var hi := deg_to_rad(hi_deg)
	if LIMIT_FLIP:
		var t := lo
		lo = -hi
		hi = -t
	PhysicsServer3D.hinge_joint_set_flag(rid, PhysicsServer3D.HINGE_JOINT_FLAG_USE_LIMIT, true)
	PhysicsServer3D.hinge_joint_set_param(rid, PhysicsServer3D.HINGE_JOINT_LIMIT_LOWER, lo)
	PhysicsServer3D.hinge_joint_set_param(rid, PhysicsServer3D.HINGE_JOINT_LIMIT_UPPER, hi)


func _piece_inertia(pname: String, mass: float) -> float:
	var g: Array = _shape_geo[pname]
	match g[0]:
		"circle":
			return 0.4 * mass * g[1] * g[1]
		"capsule":
			var l: float = (g[2] - g[1]).length() + 2.0 * g[3]
			return mass * (l * l / 12.0 + g[3] * g[3] * 0.25)
		"box":
			var he: Vector2 = g[1]
			return mass * (4.0 * he.x * he.x + 4.0 * he.y * he.y) / 12.0
	return 0.0


func _build_limbs() -> void:
	var s := body_scale
	for ld in Layout.LIMBS:
		var root_at: Vector2 = (Layout.JOINTS[ld.root].at + Layout.shift(ld.root)) * s
		var mid_at: Vector2 = (Layout.JOINTS[ld.mid].at + Layout.shift(ld.mid)) * s
		var end_pt: Vector2 = Layout.end_point(ld.end) * s
		var upper_length := root_at.distance_to(mid_at)
		var lower_length := mid_at.distance_to(end_pt)
		var fold_angle := deg_to_rad(FOLD_REACH_DEG)
		var folded_reach := Vector2(upper_length, 0) + Vector2.from_angle(fold_angle) * lower_length
		var end_shape: Array = Layout.PIECES[ld.end].shape
		var end_r: float = (end_shape[2] if end_shape[0] == "circle" else (end_shape[2] as Vector2).x) * s
		limbs.append({
			"def": ld,
			"l1": upper_length,
			"l2": lower_length,
			"min_reach": folded_reach.length(),
			"end_r": end_r,
			"held": false,
			"grab": RID(),  # pin joint RID while stuck
			"grab_other": null,  # the body stuck to
			"live_anchor": null,
			"live_joint": RID(),  # the spring joint of a grip on a live climber (_tick_live_contact)
			"contact_lead": Vector3.ZERO,  # online: the point this grip's pull leads the held piece to
			"load_force": Vector3.ZERO, "load_speed": Vector3.INF,  # online: the smoothed pull, and the held point's smoothed speed (INF: none yet)
			"load_hanging": false,  # online: this body hangs by this grip (its weight is on what it holds)
			"mode": -1, "mode_time": 0.0, "load_mode": GRIP_SOFT,  # how the grip is held (GRIP_*), and what is sent
			"hold": {},  # online: the held one's last word on this grip (accept_hold)
			"contact_age": 0.0, "built_end": Vector3.ZERO, "built_contact": Vector3.ZERO,
			"grab_extra": [],  # [my piece, its piece] pairs this grip lets pass through each other (attach)
			"grab_climber": null,  # its climber, if it is one
			"grab_piece": "",
			"end_offset": Vector3.ZERO, "contact_offset": Vector3.ZERO, "last_anchor": Vector3.ZERO,
			"contact_force": Vector3.ZERO, "strain_time": 0.0, "peeled_from": 0, "push_load": 0.0, "push_until": 0.0,
			"regrip": 0.0,
			"end_joint": ("wrist" if ld.arm else "ankle") + (ld.id as String).substr((ld.id as String).length() - 2),
			"grab_rel0": 0.0,  # the end's angle against its hold when it stuck (rad)
			"slipping": false,  # THE SLIP: the weld is turning as a friction pivot
			"pivot": false,  # the grip is on a rope: a free pivot, never a weld
			"grab_own_exc": true,  # the grab made the end's exception with what it holds (release takes it away); false: it was there before
			"cursor": Vector2.ZERO,  # where a held hand or foot is being steered (world m)
			"driving": false,
		})


## The house look (CelPass: cel shading on the shared colour atlas, inked by the
## screen-space outline), in the model's own colours: no wash toward the player
## colour (Parker 11-07). Players will pick skins later; any skin on the 16
## Defaultio names drops in piece by piece. `tint` still colours tags and cards.
func set_tint(c: Color) -> void:
	tint = c  # still the player's colour for name tags and cards; the body keeps its own colours
	for b in bodies.values():
		for ch in b.get_children():
			if not (ch is MeshInstance3D):
				continue
			var mi := ch as MeshInstance3D
			if mi.mesh == null:
				continue
			for si in mi.mesh.get_surface_count():
				var m := mi.get_active_material(si)
				var cel: ShaderMaterial = null
				if m is StandardMaterial3D:
					cel = CelPass.material_for(m, mi.mesh, si)
				elif m is ShaderMaterial:
					cel = m
				if cel == null:
					continue
				# No wash toward the player colour (Parker 11-07: "People can look the same
				# it's fine"; skins will tell players apart later): the shared cel material.
				mi.set_surface_override_material(si, cel)


## THE LIMB GLYPHS (the reference game's idea): the button for each limb sits ON
## the hand or foot, so you never wonder which button is which. Dim when loose,
## bright when held, on a white disc when stuck to something (Parker 11-07: half
## the old size, "a white background to indicate they are attached").
## items: [{"tex": Texture2D or null, "text"}].
## The glyphs draw over everything (no depth test): hidden under the pause menu.
func set_glyphs_visible(on: bool) -> void:
	strain_visible = on
	for g in _glyphs:
		if is_instance_valid(g) and g.visible != on:
			g.visible = on


func set_glyphs(items: Array) -> void:
	for g in _glyphs:
		if is_instance_valid(g):
			g.hide()
			g.queue_free()
	_glyphs.clear()
	if state == State.FROZEN:
		return
	for i in mini(items.size(), limbs.size()):
		var end: RigidBody3D = bodies[limbs[i].def.end]
		var item: Dictionary = items[i]
		var node: Node3D
		if item.get("tex") != null:
			var sp := Sprite3D.new()
			sp.texture = item.tex
			sp.pixel_size = 0.0019
			sp.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			sp.no_depth_test = true
			sp.render_priority = 20
			sp.shaded = false
			node = sp
		else:
			var lb := Label3D.new()
			lb.text = str(item.get("text", "?"))
			lb.font_size = 48
			lb.pixel_size = 0.00275
			lb.outline_size = 12
			lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			lb.no_depth_test = true
			lb.render_priority = 20
			node = lb
		node.position = Vector3(0.0, 0.0, 0.3)
		node.visible = strain_visible  # (made new while hidden, by a change of device, they came back over the menus)
		end.add_child(node)
		# The stuck look: the glyph baked onto a white disc with a dark rim (one image,
		# so no sorting between two see-through sprites), swapped in while stuck.
		if node is Sprite3D:
			node.set_meta("tex_free", _on_disc(item.tex, false))
			node.set_meta("tex_stuck", _on_disc(item.tex, true))
			(node as Sprite3D).texture = node.get_meta("tex_free")
		else:
			var disc := Sprite3D.new()
			disc.name = "StuckDisc"
			disc.texture = _on_disc(null, true)
			disc.pixel_size = 0.13 / 128.0
			disc.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			disc.no_depth_test = true
			disc.render_priority = 19
			disc.shaded = false
			disc.visible = false
			node.add_child(disc)
		_glyphs.append(node)


## tex (any size, or null) with its cut-out letter inked dark, over a white disc
## with a dark rim filling the canvas when `disc`.
static var _disc_cache := {}
static func _on_disc(tex: Texture2D, disc := true) -> Texture2D:
	var cache_key := "%d:%s" % [tex.get_instance_id() if tex != null else 0, disc]
	if _disc_cache.has(cache_key):
		return _disc_cache[cache_key]
	var made := _make_disc(tex, disc)
	_disc_cache[cache_key] = made
	return made


static func _make_disc(tex: Texture2D, disc := true) -> Texture2D:
	var n := 128
	var top: Image = null
	if tex != null:
		top = tex.get_image().duplicate()
		if top.is_compressed():
			top.decompress()
		top.convert(Image.FORMAT_RGBA8)
		n = top.get_width()
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var r := n * 0.5 if disc else 0.0
	var rim_w := maxf(2.0, n * 0.045)
	var rim := Color(0.08, 0.09, 0.2)
	for y in n:
		for x in n:
			var d := Vector2(x + 0.5 - n * 0.5, y + 0.5 - n * 0.5).length()
			var c := rim.lerp(Color.WHITE, clampf(r - rim_w - d, 0.0, 1.0))
			c.a = clampf(r - d, 0.0, 1.0)
			img.set_pixel(x, y, c)
	if top != null:
		img.blend_rect(top, Rect2i(0, 0, n, top.get_height()), Vector2i.ZERO)
		# The prompts cut their letter out of the cap (a see-through hole), which
		# vanishes on white: ink the holes. A hole is a clear pixel that a flood
		# from the image's edge can't reach.
		var h := top.get_height()
		var outside := PackedByteArray()
		outside.resize(n * h)
		var stack: Array[Vector2i] = []
		for x in n:
			stack.append(Vector2i(x, 0))
			stack.append(Vector2i(x, h - 1))
		for y in h:
			stack.append(Vector2i(0, y))
			stack.append(Vector2i(n - 1, y))
		while not stack.is_empty():
			var q: Vector2i = stack.pop_back()
			if q.x < 0 or q.y < 0 or q.x >= n or q.y >= h or outside[q.y * n + q.x] == 1:
				continue
			if top.get_pixel(q.x, q.y).a > 0.5:
				continue
			outside[q.y * n + q.x] = 1
			stack.append(q + Vector2i.RIGHT)
			stack.append(q + Vector2i.LEFT)
			stack.append(q + Vector2i.DOWN)
			stack.append(q + Vector2i.UP)
		for y in h:
			for x in n:
				var a := top.get_pixel(x, y).a
				if outside[y * n + x] == 0 and a < 1.0:
					var ink := Color(rim.r, rim.g, rim.b, 1.0)
					img.set_pixel(x, y, ink.lerp(img.get_pixel(x, y), a))
	return ImageTexture.create_from_image(img)


func _process(_delta: float) -> void:
	if removed:return
	if growing():
		return
	_draw_wrists()
	_draw_neck()
	if is_instance_valid(presentation): presentation.draw(_delta)
	if _glyphs.is_empty():
		return
	for i in _glyphs.size():
		var g = _glyphs[i]
		if not is_instance_valid(g):
			continue
		var l: Dictionary = limbs[i]
		var c := Color(1, 1, 1, 0.55)
		var sc := 1.0
		var stuck: bool = l.grab_other != null
		# Written only when it changes (the code review, 11-23: every glyph's texture, colour
		# and scale were set every frame).
		var state := (1 if stuck else 0) | (2 if l.held else 0)
		if (g as Node).get_meta(&"glyph_state", -1) == state:
			continue
		(g as Node).set_meta(&"glyph_state", state)
		var disc := (g as Node).get_node_or_null("StuckDisc")
		if disc != null:
			disc.visible = stuck
		if (g as Node).has_meta("tex_stuck"):
			(g as Sprite3D).texture = g.get_meta("tex_stuck") if stuck else g.get_meta("tex_free")
		if stuck:
			c = Color(1, 1, 1, 1)
			sc = 1.1
		elif l.held:
			c = Color(1, 1, 1, 1)
			sc = 1.25
		if g is Sprite3D:
			(g as Sprite3D).modulate = c
		else:
			(g as Label3D).modulate = c
		g.scale = Vector3.ONE * sc


## THE DRAWN WRIST (Parker 11-09): a hand's mesh is drawn turned back within the
## wrist stop, about the wrist, whatever the physics hand is doing (the steered hand's
## wrist is free, and remote puppets show the owner's pose). Within the stop it rests.
func _draw_wrists() -> void:
	for pname in _hand_meshes:
		var entry: Array = _hand_meshes[pname]
		var mesh := entry[0] as Node3D
		if not is_instance_valid(mesh):
			continue
		var wj: Array = _wrists.get(pname, [])
		if wj.is_empty() or not is_instance_valid(wj[0]) or not is_instance_valid(wj[1]):
			continue
		var hand := wj[1] as RigidBody3D
		var rel := wrapf(angle_of(hand) - angle_of(wj[0]), -PI, PI)
		var stop := deg_to_rad(WRIST_LIMIT_DEG)
		var back := clampf(rel, -stop, stop) - rel
		if absf(back) < 0.001:
			if mesh.get_meta(&"wrist_turned", true):
				mesh.transform = entry[1]  # (once on coming back to rest, not every frame)
				mesh.set_meta(&"wrist_turned", false)
			continue
		mesh.set_meta(&"wrist_turned", true)
		var w2 := xf2(wj[0]) * (wj[2] as Vector2)
		var pivot := hand.to_local(Vector3(w2.x, w2.y, 0.0))
		var turn := Transform3D(Basis(Vector3.BACK, back), pivot - Basis(Vector3.BACK, back) * pivot)
		mesh.transform = turn * (entry[1] as Transform3D)


## THE BENDING NECK (Parker 12-30: "can you make the necks bend so they look better? So they dont stick out to the
## sides"): a worn head's neck is part of the head, so its foot swung out over the shoulder as the head tilted.
func _draw_neck() -> void:
	if _neck.size() == 2 and is_instance_valid(_neck[0]) and is_instance_valid(_neck[1]):
		Wardrobe.bend_neck(_neck[0], _neck[1])


# ---------------------------------------------------------------- tick

func _physics_process(delta: float) -> void:
	if _grow_t >= 0.0 and not removed:
		_tick_grow(delta)
		return
	if removed or state != State.LIVE:
		return
	live_time += delta
	if carried:
		return  # (a pipe has it: CARRIED, below)
	if sinking:
		_tick_sink(delta)
		return
	_impact_guard = maxf(0, _impact_guard - delta)
	_tick_torn(delta)
	for load_key in remote_pulls:
		_tick_incoming(load_key, remote_pulls[load_key], delta)
	_forget_dead_holds()
	_tick_slip(delta)
	if knockout_left > 0:
		knockout_left = maxf(0, knockout_left - delta)
		if is_instance_valid(knockout_stars):
			knockout_stars.set_remaining(knockout_left)
		if knockout_left == 0:
			set_knockout_visual(false)
			knockout_changed.emit(false)
		_incoming_pull = 0
		_tick_ropes(delta)  # out cold you still bounce off the ropes (Parker 11-10), not through them
		return
	_tick_ropes(delta)
	_grunt_wait -= delta / Engine.time_scale
	_select_active_limb()
	for i in limbs.size():
		_tick_limb(i, delta)
	var attached := is_attached()
	var gravity := Feel.climber_gravity(attached)
	if gravity != _gravity_scale:
		for body: RigidBody3D in bodies.values():
			body.gravity_scale = gravity
		_gravity_scale = gravity
	_tick_joints(attached, delta)
	# Opposed pulls have to persist through several physics ticks to peel a grip.
	var load_ratio := _incoming_pull / maxf(1, total_mass * 9.8 * 2.0)
	_pull_load = maxf(0, _pull_load + (load_ratio - 0.9) * delta)
	_incoming_pull = 0
	if _pull_load >= 0.15:
		_pull_load = 0
		for i in limbs.size():
			var grip: Dictionary = limbs[i]
			if grip.grab.is_valid() and (grip.grab_climber == null or grip.grab_climber.state == State.FROZEN):
				release(i)
				grip.regrip = 0.65


## IN THE DRINK (Parker 11-11): limp from the moment a piece goes in, every grip let go
## and every motor off; under the surface each piece is slowed to a sink, so the body
## goes all the way under, and down a little more, before the host calls it out.
const SINK_SPEED := 1.7  # m/s down, under the water
var sinking := false
var _sink_water_y := 0.0


func sink(water_y: float) -> void:
	if sinking or state != State.LIVE:
		return
	sinking = true
	_sink_water_y = water_y
	release_all()
	_drop_all_carried()  # (a hand of somebody else's on him lets go too: nothing answers its pull any more)
	_active_limb = -1
	_press_stack.clear()
	_buttons_down.fill(false)
	_neutral_angles.clear()
	limb_selected.emit(-1, Vector3.ZERO)
	for l in limbs:
		l.held = false
		l.driving = false
	for joint in joints.values():
		_motor_off(joint)
	_gravity_scale = Feel.get_k("gravity_scale")  # full weight: nothing holds it up now
	for body: RigidBody3D in bodies.values():
		body.gravity_scale = _gravity_scale


func _tick_sink(delta: float) -> void:
	var k := 1.0 - exp(-4.5 * delta)
	for body: RigidBody3D in bodies.values():
		if body.global_position.y < _sink_water_y:
			var v := body.linear_velocity
			v.y += 9.8 * body.gravity_scale * delta * 0.8  # the water bears most of the weight
			body.linear_velocity = v.lerp(Vector3(v.x * 0.25, -SINK_SPEED, 0.0), k)
			body.angular_velocity *= 1.0 - k * 0.6


## CARRIED (notes 159 and 202, Parker 11-28: going down a pipe or into the void "take a second and have an
## animation ... instead of an instant teleport"): the whole body is taken limp, every grip let go, its pieces
## held (no physics, no collisions) in the shape they were in, and drawn wherever the carrier puts it each tick:
## turned, squashed (its pieces drawn closer and smaller), or hidden. carry_end lets it go moving at `vel`.
var carried := false
var _carry_rel := {}  # piece -> its Transform2D in the frame of the body's middle when it was taken
var _carry_kids := {}  # Node3D child of a piece -> its own local transform


func carry_begin() -> void:
	if carried or bodies.is_empty() or removed:
		return
	if growing():
		_end_grow()
	release_all()
	_active_limb = -1
	_press_stack.clear()
	_buttons_down.fill(false)
	_neutral_angles.clear()
	limb_selected.emit(-1, Vector3.ZERO)
	for l in limbs:
		l.held = false
		l.driving = false
	for joint in joints.values():
		_motor_off(joint)
	var mid := Transform2D(0.0, centre_of_mass()).affine_inverse()
	_carry_rel.clear()
	_carry_kids.clear()
	for b: RigidBody3D in bodies.values():
		_carry_rel[b] = mid * xf2(b)
		for ch in b.get_children():
			if ch is Node3D and not ch is CollisionShape3D:
				_carry_kids[ch] = (ch as Node3D).transform
		b.collision_layer = 0
		b.collision_mask = 0
		b.linear_velocity = Vector3.ZERO
		b.angular_velocity = Vector3.ZERO
		b.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
		b.freeze = true
	carried = true


## Draw the carried body with its middle at `at`, turned by `turn` (rad) from how it was taken, its shape
## squashed by `squash` (x and y on the screen: 1 = as it was) and its pieces drawn at `size` of their own.
func carry_to(at: Vector2, turn: float, squash := Vector2.ONE, size := 1.0, shown := true) -> void:
	if not carried:
		return
	for b: RigidBody3D in _carry_rel:
		if not is_instance_valid(b):
			continue
		var rel: Transform2D = _carry_rel[b]
		var o := rel.origin.rotated(turn) * squash
		var to := Vector3(at.x + o.x, at.y + o.y, 0.0)
		var jumped := b.global_position.distance_to(to) > 2.0
		b.global_transform = Transform3D(Basis(Vector3.BACK, rel.get_rotation() + turn), to)
		if jumped:
			b.reset_physics_interpolation()
		b.visible = shown
	var k := maxf(size, 0.02)
	for ch in _carry_kids:
		if is_instance_valid(ch):
			var t: Transform3D = _carry_kids[ch]
			(ch as Node3D).transform = Transform3D(t.basis.scaled(Vector3.ONE * k), t.origin * k)


func carry_end(vel := Vector2.ZERO) -> void:
	if not carried:
		return
	carried = false
	for ch in _carry_kids:
		if is_instance_valid(ch):
			(ch as Node3D).transform = _carry_kids[ch]
	for b: RigidBody3D in _carry_rel:
		if not is_instance_valid(b):
			continue
		b.visible = true
		b.collision_layer = LAYER_FROZEN if state == State.FROZEN else LAYER_LIVE
		b.collision_mask = SOLID_MASK | LAYER_PROP
		if state == State.LIVE:
			b.freeze = false
		b.linear_velocity = Vector3(vel.x, vel.y, 0.0)
		b.angular_velocity = Vector3.ZERO
		sync_server(b)
	_carry_rel.clear()
	_carry_kids.clear()


## True during the spawn's grow-in.
func growing() -> bool:
	return _grow_t >= 0.0


## Start the grow-in (call right after build, on every machine): from nothing at the
## feet to full size in GROW_S, the growing block pushing whatever stands there away.
func grow_in() -> void:
	if bodies.is_empty() or removed:
		return
	_grow_full.clear()
	_grow_kids.clear()
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for b in bodies.values():
		var rb: RigidBody3D = b
		_grow_full[rb] = rb.global_transform
		for ch in rb.get_children():
			if ch is Node3D and not ch is CollisionShape3D:
				_grow_kids[ch] = (ch as Node3D).transform
		var g: Array = _shape_geo.get(rb.get_meta("piece"), [])
		var r := 0.12
		if not g.is_empty():
			match str(g[0]):
				"circle":
					r = float(g[1])
				"capsule":
					r = float(g[3]) + (g[2] as Vector2).length()
				"box":
					r = (g[1] as Vector2).length()
		var p := pos2(rb)
		lo = lo.min(p - Vector2(r, r))
		hi = hi.max(p + Vector2(r, r))
		rb.collision_layer = 0
		rb.collision_mask = 0
		rb.linear_velocity = Vector3.ZERO
		rb.angular_velocity = Vector3.ZERO
		rb.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
		rb.freeze = true
	# The block: the climber's standing width (both sides of the feet) and height.
	var half_w := maxf(spawn_at.x - lo.x, hi.x - spawn_at.x)
	_grow_size = Vector2(half_w * 2.0, maxf(hi.y - spawn_at.y, 0.2))
	_grow_block = StaticBody3D.new()
	_grow_block.name = "GrowBlock_%d" % climber_id
	_grow_block.collision_layer = LAYER_WORLD  # everything that stands on the world feels it
	_grow_block.collision_mask = 0
	_grow_block.set_meta("no_weld", true)  # never held, never a support
	_grow_box = BoxShape3D.new()
	var col := CollisionShape3D.new()
	col.shape = _grow_box
	_grow_block.add_child(col)
	_root.add_child(_grow_block)
	_grow_t = 0.0
	_apply_grow(0.0)


func _tick_grow(delta: float) -> void:
	_grow_t += delta
	if _grow_t >= GROW_S:
		_end_grow()
		return
	_apply_grow(_grow_t / GROW_S)
	_grow_push(delta)


## Shove whatever the block overlaps out sideways: a whole climber one way together
## (by its centre against the feet), a loose body (the chair) by its own centre, fast
## enough to be clear by the time the block reaches it.
func _grow_push(delta: float) -> void:
	if _grow_block == null or not _grow_block.is_inside_tree():
		return
	var space := _grow_block.get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _grow_box
	q.transform = _grow_block.global_transform
	q.collision_mask = SOLID_MASK | LAYER_PROP
	q.exclude = [_grow_block.get_rid()]
	var half := _grow_box.size.x * 0.5
	var done := {}
	for hit in space.intersect_shape(q, 32):
		var rb := hit.collider as RigidBody3D
		if rb == null or rb.freeze:
			continue
		var group: Array = [rb]
		var cx := rb.global_position.x
		var who: Climber = climber_of(rb)
		if who != null and who != self:
			if done.has(who):
				continue
			done[who] = true
			group = (who as Climber).bodies.values()
			cx = (who as Climber).centre_of_mass().x
		var dx := cx - spawn_at.x
		var side := signf(dx) if absf(dx) > 0.02 else (1.0 if climber_id % 2 == 0 else -1.0)
		var need := half + 0.25 - absf(dx)
		if need <= 0.0:
			continue
		var speed := minf(need / maxf(delta, 0.008), 4.0)  # a firm shove aside, never a launch
		if who != null:
			for li in who.limbs.size():
				var hold: Dictionary = who.limbs[li]
				if hold.grab_other != null and (hold.grab as RID).is_valid() and (hold.grab_climber == null or hold.grab_climber.state == State.FROZEN):
					who.release(li)  # its feet were welded to the spot: let go, to be moved
					hold.regrip = 0.35
		for b in group:
			var body := b as RigidBody3D
			if body != null and not body.freeze and side * body.linear_velocity.x < speed:
				body.linear_velocity.x = side * speed


## Draw everything at k of full size about the feet, and size the block to match.
func _apply_grow(f: float) -> void:
	var k := maxf(0.02, 1.0 - pow(1.0 - clampf(f, 0.0, 1.0), 2.0))  # eased out: quick, then settling
	var feet := Vector3(spawn_at.x, spawn_at.y, 0.0)
	for rb in _grow_full:
		var full: Transform3D = _grow_full[rb]
		(rb as RigidBody3D).global_transform = Transform3D(full.basis, feet + (full.origin - feet) * k)
	for ch in _grow_kids:
		if is_instance_valid(ch):
			var t: Transform3D = _grow_kids[ch]
			(ch as Node3D).transform = Transform3D(t.basis.scaled(Vector3.ONE * k), t.origin * k)
	if _grow_box != null:
		var w := maxf(_grow_size.x * k, 0.02)
		var h := maxf(_grow_size.y * k, 0.02)
		_grow_box.size = Vector3(w, h, 4.0)  # deep: the push comes out sideways or up, never along z (locked)
		_grow_block.global_position = feet + Vector3(0.0, h * 0.5, 0.0)


func _end_grow() -> void:
	_grow_t = -1.0
	for ch in _grow_kids:
		if is_instance_valid(ch):
			(ch as Node3D).transform = _grow_kids[ch]
	for rb in _grow_full:
		var body := rb as RigidBody3D
		if not is_instance_valid(body):
			continue
		body.global_transform = _grow_full[rb]
		body.linear_velocity = Vector3.ZERO
		body.angular_velocity = Vector3.ZERO
		if state == State.FROZEN:
			body.collision_layer = LAYER_FROZEN
		else:
			body.collision_layer = LAYER_LIVE
		body.collision_mask = SOLID_MASK | LAYER_PROP
		if state == State.LIVE:
			body.freeze = false
		sync_server(body)
	_grow_full.clear()
	_grow_kids.clear()
	if is_instance_valid(_grow_block):
		_grow_block.queue_free()
	_grow_block = null
	_grow_box = null


func set_knockout_visual(active: bool) -> void:
	if active and (removed or state == State.FROZEN or not bodies.has("head")):
		return
	if active and not is_instance_valid(knockout_stars):
		knockout_stars = KnockoutStars.new()
		knockout_stars.name = "KnockoutStars"
		bodies["head"].add_child(knockout_stars)
		knockout_stars.setup(body_scale)
	if is_instance_valid(knockout_stars):
		knockout_stars.show_active(active, KNOCKOUT_DURATION)
		if active and state == State.LIVE:
			knockout_stars.set_remaining(knockout_left)


func knock_out() -> void:
	if state != State.LIVE or knockout_left > 0 or _impact_guard > 0:
		return
	knockout_left = KNOCKOUT_DURATION
	set_knockout_visual(true)
	knockout_changed.emit(true)
	knocked_out.emit()
	_impact_guard = knockout_left + 0.8
	release_all()
	_active_limb = -1
	_press_stack.clear()
	_buttons_down.fill(false)
	_neutral_angles.clear()
	limb_selected.emit(-1, Vector3.ZERO)
	for l in limbs:
		l.held = false
		l.driving = false
	for joint in joints.values():
		_motor_off(joint)
	_gravity_scale = Feel.climber_gravity(false)
	for body: RigidBody3D in bodies.values():
		body.gravity_scale = _gravity_scale


## THE GROUNDED GROUP (Parker 11-08: "you cannot exert force unless at least one
## connected person is touching something solid like the ground or tower"): I can
## drive only if someone in my chain of grabs (me, whoever I hold, whoever holds me,
## and on through) is stuck to or touching the arena or the frozen tower. Two climbers
## holding each other in the air can't fly. A rival on another machine counts while
## their pull arrives (their machine sends it only while they're grounded).
## Contact from either side of the rope throws the whole climber back
## into the ring at Feel rope_bounce times the speed it hit (relative motion kept).
func _tick_ropes(delta: float) -> void:
	_rope_wait -= delta
	if rope_x <= 0.0:
		return
	# Well inside the ring (no piece is 2 m from the pelvis): no rope can be near.
	var pelvis: RigidBody3D = bodies.get("pelvis")
	if pelvis != null and absf(pelvis.global_position.x) < rope_x - 2.2:
		return
	var pieces := bodies.values()
	var com_v := Vector2.ZERO
	var velocity_ready := false
	for b in pieces:
		var p: Vector3 = (b as Node3D).global_position
		var body := b as RigidBody3D
		var side := signf(p.x)
		var outward := body.linear_velocity.x * side
		var outside := absf(p.x) > rope_x
		var reach := 0.3 + absf(body.linear_velocity.x) * delta
		if absf(p.x) < rope_x - 0.22 or absf(p.x) > rope_x + reach or p.y < ROPE_LOW or p.y > ROPE_HIGH:
			continue
		if not velocity_ready:
			for piece: RigidBody3D in pieces:
				var v := piece.linear_velocity
				com_v += Vector2(v.x, v.y) * piece.mass
			com_v /= maxf(total_mass, 0.001)
			velocity_ready = true
		# Resist individual limbs even during the audiovisual bounce cooldown.
		# A slow limb can otherwise pass through while the body's average speed is zero.
		if outward > 0.0:
			body.linear_velocity.x = -side * maxf(0.3, outward * 0.5)
		if absf(p.x) > rope_x + 0.12:
			body.global_position.x = side * (rope_x + 0.12)
			sync_server(body)
		if _rope_wait > 0.0:
			continue
		# Outside contact uses the same inward throw, even when already moving inward.
		# Keep the original directional gate for a wrestler inside leaving the rope.
		var out_speed: float = maxf(0.3, absf(com_v.x)) if outside else com_v.x * side
		if out_speed < 0.3:
			continue
		var new_v := rope_throw(Vector2(side * out_speed, com_v.y), side)
		for o in pieces:
			var rb := o as RigidBody3D
			rb.linear_velocity.x += new_v.x - com_v.x
			rb.linear_velocity.y += new_v.y - com_v.y
		_rope_wait = ROPE_COOLDOWN
		rope_bounced.emit(Vector3(side * rope_x, p.y, 0.0), com_v.length())


## THE ROPE THROW, for climbers and the chair alike (Parker 11-09: "bounce you in the
## opposite direction to where you are coming from, so if you are falling off the
## tower and hit it, it can potentially bounce you up and back on ... only ever add
## lift ... the chair should have the same rules as the people"). v: the velocity
## into the ropes on `side` (-1 left, +1 right). The sideways part turns round at
## rope_bounce; a fall turns into a throw UP at rope_bounce_up; rising, you keep
## rising as you were (it never sends you down).
static func rope_throw(v: Vector2, side: float) -> Vector2:
	var out_speed := maxf(0.0, v.x * side)
	var up := -v.y * Feel.get_k("rope_bounce_up") if v.y < 0.0 else v.y
	return Vector2(-side * out_speed * Feel.get_k("rope_bounce"), up)


func is_attached() -> bool:
	return remote_support or float_mode or scramble or grounded_locally()


## THE GROUNDED GROUP on this machine only (what the network pull is sent on, so
## two airborne rivals on two machines can't hold each other up either).
func grounded_locally() -> bool:
	# (the code review, 12-17: the two common answers first, before any list is built. Asked every tick.)
	if touches_solid():
		return true
	if held_by.is_empty():
		var holds_one := false
		for l in limbs:
			if l.grab_other != null and l.grab_climber != null:
				holds_one = true
				break
		if not holds_one:
			return false
	var seen := {self: true}
	var queue: Array = [self]
	while not queue.is_empty():
		var c: Climber = queue.pop_back()
		if c.touches_solid():
			return true
		var next: Array = c.held_by.duplicate()
		for l in c.limbs:
			if l.grab_other != null and l.grab_climber != null:
				next.append(l.grab_climber)
		for o in next:
			if o != null and is_instance_valid(o) and not seen.has(o) and o.state != State.FROZEN:
				seen[o] = true
				queue.append(o)
	return false


## WELDED TO A SUPPORT (Parker 11-09: "If I am welded to the tower, I should be able to
## lock in if I am above the line"): a hand or foot stuck to the arena or the frozen
## tower. A strained weld can hang a few centimetres off the surface, so the host's
## pose test alone missed it; the lock-in request carries this too.
func welded_to_support() -> bool:
	for l in limbs:
		if (l.grab as RID).is_valid() and l.grab_other != null and (l.grab_climber == null or not is_instance_valid(l.grab_climber) or l.grab_climber.state == State.FROZEN):
			return true
	return false


## Stuck to the arena or the frozen tower, or an end piece touching either.
var _solid_frame := -1
var _solid_value := false
func touches_solid() -> bool:
	if state == State.PUPPET:
		return puppet_on_support
	# One answer per physics frame: the tick, the pose stream, the pulls and the HUD
	# all ask, and each ask read every end's contact list. attach / release reset it.
	var f := Engine.get_physics_frames()
	if f == _solid_frame:
		return _solid_value
	_solid_value = _touches_solid_now()
	_solid_frame = f
	return _solid_value


func _touches_solid_now() -> bool:
	for l in limbs:
		if l.grab_other != null and (l.grab_climber == null or not is_instance_valid(l.grab_climber) or l.grab_climber.state == State.FROZEN):
			return true
	for l in limbs:
		if l.held:
			continue  # a limb you're lifting off doesn't hold you up
		var end: RigidBody3D = bodies.get(l.def.end)
		if end == null or not end.contact_monitor:
			continue
		for o in end.get_colliding_bodies():
			if o == null or not is_instance_valid(o) or (o.collision_layer & SOLID_MASK) == 0:
				continue
			if o.has_meta("no_weld"):
				continue  # the buoy holds nobody up
			if not (o is RigidBody3D and o.has_meta("climber")):
				return true  # the arena (static world)
			var oc := climber_of(o)
			if oc != null and oc != self and oc.state == State.FROZEN:
				return true
	return false


func stuck_count() -> int:
	var n := 0
	for l in limbs:
		if l.grab_other != null:
			n += 1
	return n


# THE PRESS STACK (Parker 11-08): one limb is active at a time, the most recent
# press still held. Hold A, press X: X takes over. Let go of X with A still down:
# A takes over again, as if you never stopped holding it. Edges sampled in the
# same tick: the first limb in controller order ends on top.
func active_limb() -> int:
	return _active_limb


var _press_stack: Array[int] = []


func _select_active_limb() -> void:
	var previous := _active_limb
	var fresh: Array[int] = []
	for i in limbs.size():
		var down: bool = driver != null and driver.held(i)
		if down and not _buttons_down[i]:
			fresh.append(i)
		elif not down and _buttons_down[i]:
			_press_stack.erase(i)
		_buttons_down[i] = down
	for k in range(fresh.size() - 1, -1, -1):  # lowest index pushed last: on top
		_press_stack.erase(fresh[k])
		_press_stack.append(fresh[k])
	_active_limb = _press_stack.back() if not _press_stack.is_empty() else -1
	if previous != _active_limb:
		var velocity := Vector3.ZERO
		if previous >= 0:
			var end: RigidBody3D = bodies[limbs[previous].def.end]
			velocity = end.linear_velocity
		limb_selected.emit(_active_limb, velocity)


## A hold on something that was freed under us (a piece, the chair): forget it
## cleanly, before the slip, the limbs or a knockout read it. (A freed object compares
## equal to null, so release() alone left its joint and its fields dangling.)
func _forget_dead_holds() -> void:
	for i in limbs.size():
		var l: Dictionary = limbs[i]
		if not is_instance_valid(l.grab_other) and (typeof(l.grab_other) == TYPE_OBJECT or (l.grab as RID).is_valid()):
			if (l.grab as RID).is_valid():
				PhysicsServer3D.free_rid(l.grab)
			l.grab = RID()
			_free_live_spring(l)
			l.grab_extra = []
			if is_instance_valid(l.live_anchor): l.live_anchor.queue_free()
			l.live_anchor = null
			l.grab_other = null
			l.grab_climber = null
			l.grab_piece = ""
			_solid_frame = -1
			grab_lost.emit(self, i)
		elif typeof(l.grab_climber) == TYPE_OBJECT and not is_instance_valid(l.grab_climber):
			l.grab_climber = null


func _tick_limb(i: int, delta: float) -> void:
	var l: Dictionary = limbs[i]
	var held := i == _active_limb
	var just_released: bool = l.held and not held
	if held and not l.held:
		# Press: pick the limb up. It won't stick while held.
		if l.grab_other != null:
			release(i)
		l.regrip = 0.0
		_neutral_angles.clear()
		l.cursor = limb_end(i)  # steering starts from where the hand is
	elif just_released:
		l.regrip = 0.0  # release: plant it right now if it's on something
	if l.held != held:
		_solid_frame = -1
	l.held = held
	l.regrip = maxf(0.0, l.regrip - delta)
	var was_stuck: bool = l.grab_other != null
	if is_instance_valid(l.grab_climber) and l.grab_other != null and not l.grab.is_valid():
		_tick_live_contact(i, delta)
	if not held and l.grab_other == null and l.regrip <= 0.0:
		_try_grab(i)
	# THE SLAP on every catch (Parker 11-08: "anytime a hand connects, it should make
	# the noise", held or not: a flung limb landing, a held one grabbing someone),
	# except the feet settling onto the canvas at spawn.
	if l.grab_other != null and not was_stuck and live_time > SLAP_QUIET_S:
		var end: RigidBody3D = bodies[l.def.end]
		release_contact.emit(end.global_position)


func _try_grab(i: int) -> void:
	var l: Dictionary = limbs[i]
	var end: RigidBody3D = bodies[l.def.end]
	# The end pieces report their contacts (contact_monitor), so a stick check is
	# a list read, not a shape query: every unheld limb checks every tick.
	var hits := end.get_colliding_bodies()
	if hits.is_empty():
		l.peeled_from = 0
		return
	_grab_candidates(i, hits)

func _grab_candidates(i: int, hits: Array) -> void:
	var l: Dictionary = limbs[i]
	var end: RigidBody3D = bodies[l.def.end]
	# Prefer the arena and frozen stack when the same end touches both.
	var still_touching_peeled := false
	var best: Object = null
	var best_score := INF
	for o in hits:
		if o == null or not is_instance_valid(o) or o == end or (o.collision_layer & SOLID_MASK) == 0 or o.has_meta("no_weld"):
			continue
		if o.has_meta("peak_rope"):
			continue  # (nothing collides with a rope, so a rope is taken by nearness, not by contact: peak_things' _tick_rope_grabs; only a bridge's planks get here)
		var score := 0.0
		if o is RigidBody3D and o.has_meta("climber"):
			var oc := climber_of(o)
			if oc == null or oc == self or oc.removed:
				continue  # (null: a ghost piece, its climber gone)
			if oc.state != State.FROZEN:
				if oc.get_instance_id() == l.peeled_from:
					still_touching_peeled = true
					continue
				score += 1.0
		if o is Node3D:
			score += (o as Node3D).global_position.distance_to(end.global_position) * 0.001
		if score < best_score:
			best_score = score
			best = o
	if not still_touching_peeled:
		l.peeled_from = 0
	if best != null:
		attach(i, best)


## A LIVE GRIP IS A SPRING JOINT (Parker 12-02, playing online: "the location of our limbs was still sliding a
## decent amount, instead of being better attached"; "a large amount of shaking back and forth, even with no
## inputs from us ... it seems like some kind of physics bug").
##
## It was a force this script put on the hand each tick, divided down so a 0.4 kg hand could take it: it came
## out five times softer than its number (a hanging player sat 6-11 cm off the grip). Now the hand is tied to
## the held piece by a spring JOINT, solved with the body's own joints, as stiff as it says (4 mm under the
## same load). This tick measures it (for the strain that peels a grip) and softens it at the force cap.
##
## ONLINE the held climber is a puppet, a moment behind its own machine (the stream's delay), and anything
## sent back arrives later still. A stiff tie answered late shakes: a player hanging from another's foot
## whipped it to and fro, harder each time, until the grip tore after 1-4 s with nobody steering
## (tests/grapple_shake_probe). So whose machine holds what depends on who hangs by the grip:
##  - TIGHT: I hang by it (nothing else holds me up). My end follows the held piece, tight, here: my weight is
##    carried on my own machine. There, the held piece carries my mass at once (_carry); only what is left of
##    my pull crosses, smoothed.
##  - LED: the held one hangs by my grip (I caught it). The same, the other way round: ITS piece follows my
##    hand on its machine (_tick_follow), my hand carries its mass here.
##  - SOFT: both of us stand on something. Nobody's weight is on the grip: a soft, well damped tether on EACH
##    machine (my hand to its piece here, its piece to my hand there), and nothing sent across. (A pull sent
##    across and answered late was only ever kept quiet by heavy friction in the held limb.)
##  - LOCAL: both climbers are on this machine. One solver, no delay: tight.
## The grip's owner decides which, and says so with every pull it sends.
const GRIP_LOCAL := 0
const GRIP_TIGHT := 1
const GRIP_SOFT := 2
const GRIP_LED := 3
const GRIP_IDLE := 4  # (only ever sent: this grip borrows its pair's tie, the held one has nothing to do for it)
const GRIP_SWITCH_S := 0.25  # a change of who hangs has to last this long to change the grip
const HOLD_FRESH_S := 0.5  # how long the held one's last word stands
const FOLLOW_REEL := 0.3  # m/s: a caught piece is drawn in to where the grip was made
## A tie that pulls on a light hand or foot simulated on this machine, off its middle (the hand a local player
## holds; my own hand when another machine's hand caught it), is this much softer: at full stiffness it spins
## the little piece instead of holding it.
const END_ON_END := 0.3


func _tick_live_contact(i: int, dt: float) -> void:
	var l: Dictionary = limbs[i]
	var other: RigidBody3D = l.grab_other
	var rival: Climber = l.grab_climber
	if rival.state == State.FROZEN:
		release(i)
		attach(i, other)
		return
	var end: RigidBody3D = bodies[l.def.end]
	var mode := _grip_mode(l, rival, dt)
	var held_back := _pair_held_back(l, end, other, rival)
	var borrowed := (l.end_offset as Vector3) != Vector3.ZERO  # (the pair's tie is the other grip's: attach)
	if borrowed and (not held_back or mode == GRIP_TIGHT):
		# The other grip of the pair is gone (or I hang by this one now): this one holds, through my own middle.
		var tie_was := other.to_global(l.contact_offset)
		l.end_offset = Vector3.ZERO
		l.contact_offset = other.to_local(end.global_position)
		l.last_anchor = (l.last_anchor as Vector3) + end.global_position - tie_was  # (the tie moved on the piece: that is not the piece's speed)
		borrowed = false
	if l.end_offset != l.built_end or l.contact_offset != l.built_contact:
		# (the tie was moved: the joint goes where the grip now says it is)
		_free_live_spring(l)
		l.live_joint = _make_live_spring(end, l.end_offset, other, l.contact_offset)
		l.built_end = l.end_offset
		l.built_contact = l.contact_offset
		grip_anchor_changed.emit(self, i, rival)
	var weight := total_mass * 9.8
	l.contact_age = float(l.contact_age) + dt
	var ramp := clampf(float(l.contact_age) / maxf(dt, Feel.get_k("grapple_catch_ramp")), 0.0, 1.0)
	var tight := mode == GRIP_LOCAL or mode == GRIP_TIGHT
	var stiffness := weight * ramp * Feel.get_k("grapple_stiffness" if tight else "grapple_soft_stiffness")
	var damping := stiffness * Feel.get_k("grapple_damping" if tight else "grapple_soft_damping")
	if mode == GRIP_LOCAL and _is_end(str(l.grab_piece)):
		stiffness *= END_ON_END  # (the held piece is a light hand or foot simulated here: see END_ON_END)
		damping *= END_ON_END
	if mode == GRIP_LED or borrowed:
		stiffness = 0.0
		damping = 0.0
	elif mode != GRIP_TIGHT and held_back:
		stiffness *= 0.5  # (both closed at once, each through its own middle: one spring's worth between them)
		damping *= 0.5
	var m := _measure_link(l, end, l.end_offset, other, l.contact_offset, rival.state == State.PUPPET, stiffness, damping, dt)
	var force: Vector3 = m.force  # (on my end)
	var gap: Vector3 = m.gap
	# THE CAP: past it the joint is softened to pull exactly the cap, so a snap (a jump in the stream, a
	# body flung past, two bodies shoved apart by their own collisions) is a firm tug, never a launch.
	var cap := weight * Feel.get_k("grapple_force_cap")
	var soften := minf(1.0, cap / maxf(force.length(), 0.001))
	_set_live_spring(l.live_joint, stiffness * soften, damping * soften)
	force *= soften
	# THE STRAIN is what the grip really pulls with (the cap at most): a stiff joint a few centimetres
	# off would read as many body weights, and a pile of bodies jostling would shed every grip in it.
	var strain_force := force.length()
	var stretch := Feel.get_k("grapple_max_stretch")
	if mode == GRIP_LED:
		# (the joint is on the held one's machine: what it measures there comes with its holds; and my view
		# of the gap is a stream's delay late, so a fast pair is not a torn grip)
		strain_force = float(l.hold.get("strain", 0.0)) if _hold_fresh(l) else 0.0
		stretch *= 2.0
	var ratio := strain_force / (weight * 2.0)
	l.strain_time = maxf(0, float(l.strain_time) + dt * (ratio - Feel.get_k("grapple_strain_ratio")))
	if l.strain_time > Feel.get_k("grapple_strain_limit") or gap.length() > stretch:
		l.peeled_from = rival.get_instance_id()
		release(i)
		l.regrip = Feel.get_k("grapple_regrip")
		return
	l.load_mode = GRIP_IDLE if borrowed else mode
	if mode == GRIP_LOCAL:
		l.contact_force = -force
		rival._incoming_pull = maxf(rival._incoming_pull, force.length() * (1.0 if touches_solid() else 0.2))
		return
	_send_link(l, -force, m, rival, mode == GRIP_TIGHT, mode != GRIP_TIGHT, dt)
	var led_key := Vector2i(rival.climber_id, -1 - i)
	if mode == GRIP_LED and _hold_fresh(l) and bool(l.hold.get("following", false)):
		# The held one follows my hand on its machine: here my hand carries its mass, and takes what is
		# left of its pull.
		if not _carried.has(led_key):
			_carry(led_key, l.def.end, rival.total_mass)
			_share_carried(rival.climber_id, rival.total_mass * Feel.get_k("grapple_carried_mass"))
		set_carried_hanging(led_key, bool(l.hold.get("hanging", false)))
		_apply_led_pull(end, m.at - end.global_position, l.hold.get("force", Vector3.ZERO), l.hold.get("lead", Vector3.INF))
	elif _carried.has(led_key):
		_drop_carried(led_key)
		_share_carried(rival.climber_id, rival.total_mass * Feel.get_k("grapple_carried_mass"))


## Who hangs by this grip decides how it is held (see above). A change has to last GRIP_SWITCH_S.
func _grip_mode(l: Dictionary, rival: Climber, dt: float) -> int:
	if rival.state != State.PUPPET:
		l.mode = GRIP_LOCAL
		return GRIP_LOCAL
	var me_hangs := not _anchored_without(rival)
	var rival_hangs: bool = bool(l.hold.get("hanging", false)) if _hold_fresh(l) else not rival.puppet_on_support
	l.load_hanging = me_hangs
	var want := GRIP_SOFT
	if me_hangs and (not rival_hangs or climber_id < rival.climber_id):
		want = GRIP_TIGHT
	elif rival_hangs:
		want = GRIP_LED  # (it hangs and I don't; or we both do, and the lower id is the one that follows)
	if int(l.mode) < 0 or int(l.mode) == GRIP_LOCAL:
		l.mode = want
		l.mode_time = 0.0
	elif want != int(l.mode):
		l.mode_time = float(l.mode_time) + dt
		if float(l.mode_time) >= GRIP_SWITCH_S:
			l.mode = want
			l.mode_time = 0.0
			l.contact_age = 0.0  # (the joint comes in over the catch ramp again)
			l.load_force = Vector3.ZERO
	else:
		l.mode_time = 0.0
	return int(l.mode)


## Something other than `rival` holds me up: the arena or the tower under me, or another climber who stands
## on them (one step along the grips; a longer chain reads as hanging).
func _anchored_without(rival: Climber) -> bool:
	if touches_solid() or float_mode or scramble:
		return true
	for l in limbs:
		var c = l.grab_climber
		if l.grab_other != null and c != null and is_instance_valid(c) and c != rival and c.touches_solid():
			return true
	for holder in held_by:
		if is_instance_valid(holder) and holder != rival and holder.touches_solid():
			return true
	for key in remote_pulls:
		if key is Vector2i and (rival == null or key.x != rival.climber_id) and bool(remote_pulls[key].get("directly_supported", false)):
			return true
	return false


func _hold_fresh(l: Dictionary) -> bool:
	return l.hold.has("at") and live_time - float(l.hold.at) < HOLD_FRESH_S


## The held one's word on a grip of mine (online, from its machine): whether it hangs by it, and, where its
## piece follows my hand there (LED), what is left of its pull and what its joint measures.
func accept_hold(limb: int, sample: Dictionary) -> void:
	if limb < 0 or limb >= limbs.size():
		return
	sample["at"] = live_time
	limbs[limb].hold = sample


## The rival holds this same pair of ends back (hand in hand, both gripping).
func _pair_held_back(l: Dictionary, end: RigidBody3D, other: RigidBody3D, rival: Climber) -> bool:
	for grip in rival.limbs:
		if grip.grab_other == end and rival.bodies[grip.def.end] == other:
			return true
	for remote_limb in rival.remote_grip_targets:
		if rival.remote_grip_targets[remote_limb] == self and rival.bodies[rival.limbs[remote_limb].def.end] == other and rival.remote_grip_pieces.get(remote_limb, "") == l.def.end:
			return true
	return false


## One spring tie, measured: `mine` at `mine_off` to `theirs` at `their_off` (each in its body's own space).
## `st` keeps its state between ticks (a limb, or a follow entry). A puppet's speed is read off its motion.
func _measure_link(st: Dictionary, mine: RigidBody3D, mine_off: Vector3, theirs: RigidBody3D, their_off: Vector3, puppet: bool, stiffness: float, damping: float, dt: float) -> Dictionary:
	var point := theirs.to_global(their_off)
	var lever := point - theirs.global_position
	var speed := theirs.linear_velocity + theirs.angular_velocity.cross(lever)
	if puppet:
		speed = (point - (st.last_anchor as Vector3)) / dt
	st.last_anchor = point
	var arm := mine.global_basis * mine_off
	var mine_speed := mine.linear_velocity + mine.angular_velocity.cross(arm)
	var gap := point - (mine.global_position + arm)
	return {"gap": gap, "force": gap * stiffness + (speed - mine_speed) * damping, "point": point, "speed": speed, "at": mine.global_position + arm}


## What crosses to the other machine for one tie: `pull` is its pull on the other's piece, now.
func _send_link(st: Dictionary, pull: Vector3, m: Dictionary, rival: Climber, carried_there: bool, silent: bool, dt: float) -> void:
	if silent:
		st.load_force = Vector3.ZERO
		st.load_speed = Vector3.INF
		st.contact_force = Vector3.ZERO
		st.contact_lead = m.point
		return
	var smooth := Feel.get_k("grapple_load_smooth")
	var blend := 1.0 if smooth <= 0.0 else 1.0 - exp(-dt / smooth)
	if carried_there:
		# WHAT ITS OWN MACHINE ALREADY HAS IS NOT SENT: there the other's piece carries this body's mass at
		# once (_carry: its weight while this body hangs by the tie, and what it takes to move it along).
		# Only the rest crosses, smoothed: a pull by hand, a body braced against something.
		var before: Vector3 = st.load_speed
		if not before.is_finite():
			before = m.speed  # (just tied: its speed is what it is, not a jump up from standing, which shoved the caught one)
		st.load_speed = before.lerp(m.speed, blend)
		var carried := total_mass * Feel.get_k("grapple_carried_mass") / maxf(1.0, float(_tight_links(rival)))
		var along := ((st.load_speed as Vector3) - before) / dt  # (the held point's smoothed acceleration)
		var hanging := 1.0 if bool(st.load_hanging) else 0.0
		pull -= Vector3(0.0, -carried * 9.8 * Feel.climber_gravity(true) * hanging, 0.0) - along * carried
		pull *= Feel.get_k("grapple_load_gain")
	else:
		st.load_speed = Vector3.INF
	st.load_force = (st.load_force as Vector3).lerp(pull, blend)
	st.contact_force = st.load_force
	# (and the point the pull leads to: as far along it as this body's middle is from the tie)
	var com := centre_of_mass()
	var at: Vector3 = m.at
	var reach := maxf(0.5, Vector2(com.x - at.x, com.y - at.y).length())
	var aim: Vector3 = st.contact_force
	st.contact_lead = (m.point as Vector3) + aim.normalized() * reach if aim.length() > 0.001 else m.point


## The ties to `rival` that carry me (my tight grips on it, and my pieces that follow its hands).
func _tight_links(rival: Climber) -> int:
	var n := 0
	for l in limbs:
		if l.grab_other != null and l.grab_climber == rival and int(l.mode) == GRIP_TIGHT:
			n += 1
	for key: Vector2i in _carried:
		if key.x == rival.climber_id and bool(_carried[key].get("follow", false)) and bool(_carried[key].get("tight", false)):
			n += 1
	return n


## A grip of my own already ties me to `source` the way its grip on my piece asks: a tight one of mine
## anywhere on it (I hang by that), or, for the soft tether, mine on the same two pieces (hand in hand).
func _ties_same_pair(key: Vector2i, info: Dictionary, source: Climber, tight: bool) -> bool:
	var its_end: RigidBody3D = source.bodies.get(source.limbs[key.y].def.end)
	for l in limbs:
		if l.grab_other == null or l.grab_climber != source:
			continue
		if tight and int(l.mode) == GRIP_TIGHT:
			return true
		if not tight and l.grab_other == its_end and str(l.def.end) == str(info.piece) and (l.end_offset as Vector3) == Vector3.ZERO:
			return true  # (and mine is the pair's own tie, not one that borrows the other's: attach)
	return false


## A pull from another machine on one of my pieces, aimed at the point it leads to (see _tick_incoming).
func _apply_led_pull(piece: RigidBody3D, arm: Vector3, pull: Vector3, lead: Vector3) -> void:
	if pull.length() < 0.001:
		return
	if lead.is_finite() and Feel.get_k("grapple_load_lead") > 0.0:
		var to := lead - (piece.global_position + arm)
		to.z = 0.0
		if to.length() > 0.05:
			pull = to.normalized() * pull.length()
	piece.apply_force(pull, arm)


## ANOTHER MACHINE'S GRIP ON ONE OF MY PIECES, each tick: its pull, and my half of how it is held.
func _tick_incoming(key, info: Dictionary, dt: float) -> void:
	var piece: RigidBody3D = bodies.get(info.piece)
	if piece == null:
		return
	var arm: Vector3 = piece.global_basis * (info.offset as Vector3)
	var source: Climber = incoming_grip_from.get(key) if key is Vector2i else null
	if is_instance_valid(source) and not source.removed:
		var mode := int(info.get("mode", GRIP_SOFT))
		var out := {"hanging": not _anchored_without(source), "following": false, "force": Vector3.ZERO, "lead": Vector3.INF, "strain": 0.0}
		var share := source.total_mass * Feel.get_k("grapple_carried_mass")
		if mode == GRIP_TIGHT:
			# It hangs by its grip and follows my piece on its machine: my piece carries its mass.
			if not _carried.has(key) or bool(_carried[key].get("follow", false)):
				_carry(key, info.piece, share)
				_share_carried(source.climber_id, share)
			set_carried_hanging(key, bool(info.get("hanging", false)))
		elif (mode == GRIP_LED or mode == GRIP_SOFT) and info.has("end") and key.y >= 0 and key.y < source.limbs.size() and not _ties_same_pair(key, info, source, mode == GRIP_LED) and live_time >= float(_follow_block.get(key, 0.0)):
			_tick_follow(key, info, piece, source, out, mode == GRIP_LED, dt)
		elif _carried.has(key):
			_drop_carried(key)
			_share_carried(source.climber_id, share)
		hold_out[key] = out
	# THE PULL LEADS TO A POINT, NOT ALONG A LINE. The other machine worked it out from where this piece was
	# a moment ago; kept as a fixed direction it lags this body's own swing and feeds it. It comes with the
	# point it leads to (the puller's own middle, for a hanging player) and is aimed there from where this
	# piece is NOW: a rope tied to a point, which steadies a swing.
	var force: Vector3 = info.force
	_apply_led_pull(piece, arm, force, info.get("lead", Vector3.INF))
	_incoming_pull = maxf(_incoming_pull, force.length() * (1.0 if info.get("directly_supported", false) else 0.2))


## THE CAUGHT ONE FOLLOWS (LED, the held one's half): I hang by another machine's grip on my piece, so my
## piece is tied tight to its hand HERE, where my weight is. What is left of my pull goes back with my holds.
func _tick_follow(key: Vector2i, info: Dictionary, piece: RigidBody3D, source: Climber, out: Dictionary, tight: bool, dt: float) -> void:
	var hand: RigidBody3D = source.bodies.get(source.limbs[key.y].def.end)
	if hand == null:
		return
	var e: Dictionary = _carried.get(key, {})
	if e.is_empty() or not bool(e.get("follow", false)):
		_drop_carried(key)
		# (tied where the hand is on my piece NOW: the grip was made a stream's delay ago, and I have fallen
		# a little since; taking that up at once would read as a tear)
		var here: Vector3 = piece.to_local(hand.to_global(info.end))
		e = {"body": null, "joint": _make_live_spring(piece, here, hand, info.end), "piece": str(info.piece), "follow": true, "off": here, "built": here,
			"last_anchor": hand.to_global(info.end), "contact_age": 0.0, "load_force": Vector3.ZERO, "load_speed": Vector3.INF,
			"contact_force": Vector3.ZERO, "contact_lead": Vector3.ZERO, "load_hanging": false, "tight": tight}
		_carried[key] = e
		_share_carried(source.climber_id, source.total_mass * Feel.get_k("grapple_carried_mass"))
	e.contact_age = float(e.contact_age) + dt
	# (and reeled in to where the grip was made, FOLLOW_REEL m/s: both machines then draw the one contact)
	e.off = (e.off as Vector3).move_toward(info.offset, FOLLOW_REEL * dt)
	if (e.off as Vector3).distance_to(e.built) > 0.004:
		PhysicsServer3D.free_rid(e.joint)
		e.joint = _make_live_spring(piece, e.off, hand, info.end)
		e.built = e.off
	var ramp := clampf(float(e.contact_age) / maxf(dt, Feel.get_k("grapple_catch_ramp")), 0.0, 1.0)
	var weight := total_mass * 9.8
	var stiffness := weight * ramp * (Feel.get_k("grapple_stiffness") * (END_ON_END if _is_end(str(info.piece)) else 1.0) if tight else Feel.get_k("grapple_soft_stiffness"))
	var damping := stiffness * Feel.get_k("grapple_damping" if tight else "grapple_soft_damping")
	e.tight = tight
	var m := _measure_link(e, piece, e.off, hand, info.end, true, stiffness, damping, dt)
	var force: Vector3 = m.force
	var soften := minf(1.0, weight * Feel.get_k("grapple_force_cap") / maxf(force.length(), 0.001))
	_set_live_spring(e.joint, stiffness * soften, damping * soften)
	if not tight:
		return  # (SOFT: my half of the tether, and nothing to send)
	e.load_hanging = bool(out.hanging)
	_send_link(e, -force * soften, m, source, true, false, dt)
	out.following = true
	out.force = e.contact_force
	out.lead = e.contact_lead
	out.strain = (force * soften).length()


## The holding hand or foot `end`, AND ONLY IT, stops colliding with `target`'s body and limbs (but not with
## `held`, which the grip itself looks after). The arm behind the hand stays solid to the climber it holds
## (Parker 12-02: "the arm shouldn't be able to phase through people other than just the hand"). And NOT
## with its hands and feet: those still meet the holding hand, so the held climber can catch it back.
## Returns the pairs it made, for _end_pass_through.
func _pass_through(end: RigidBody3D, held: Object, target: Climber) -> Array:
	var made: Array = []
	if end == null:
		return made
	var has := end.get_collision_exceptions()
	for theirs: RigidBody3D in target.bodies.values():
		if theirs == held or theirs in has or _is_end(str(theirs.get_meta("piece", ""))):
			continue
		end.add_collision_exception_with(theirs)
		made.append([end, theirs])
	return made


func _end_pass_through(pairs: Array) -> void:
	for pair in pairs:
		if is_instance_valid(pair[0]) and is_instance_valid(pair[1]):
			(pair[0] as RigidBody3D).remove_collision_exception_with(pair[1])


## The spring joint of a live tie: `end` at `end_offset` tied to `other` at `contact_offset` (each in its own
## body's space), free to turn. Its stiffness is set each tick.
func _make_live_spring(end: RigidBody3D, end_offset: Vector3, other: PhysicsBody3D, contact_offset: Vector3) -> RID:
	# (On Jolt, a joint told to let its two bodies collide takes away every exception between them, both
	# ways: see attach. What was excepted before the joint stays excepted: a reciprocal grip's, the other
	# machine's (set_remote_grip), this grip's own when its joint is remade.)
	var had := other in end.get_collision_exceptions()
	var had_back := end in other.get_collision_exceptions()
	var rid := PhysicsServer3D.joint_create()
	PhysicsServer3D.joint_make_generic_6dof(rid, end.get_rid(), Transform3D(Basis(), end_offset), other.get_rid(), Transform3D(Basis(), contact_offset))
	for axis in [Vector3.AXIS_X, Vector3.AXIS_Y, Vector3.AXIS_Z]:
		PhysicsServer3D.generic_6dof_joint_set_flag(rid, axis, PhysicsServer3D.G6DOF_JOINT_FLAG_ENABLE_LINEAR_LIMIT, false)
		PhysicsServer3D.generic_6dof_joint_set_flag(rid, axis, PhysicsServer3D.G6DOF_JOINT_FLAG_ENABLE_ANGULAR_LIMIT, false)
	for axis in [Vector3.AXIS_X, Vector3.AXIS_Y]:
		PhysicsServer3D.generic_6dof_joint_set_flag(rid, axis, PhysicsServer3D.G6DOF_JOINT_FLAG_ENABLE_LINEAR_SPRING, true)
		PhysicsServer3D.generic_6dof_joint_set_param(rid, axis, PhysicsServer3D.G6DOF_JOINT_LINEAR_SPRING_EQUILIBRIUM_POINT, 0.0)
	_set_live_spring(rid, 0.0, 0.0)
	# (collisions between the two: the explicit exception attach makes, as a weld's; see attach)
	PhysicsServer3D.joint_disable_collisions_between_bodies(rid, false)
	if had and other not in end.get_collision_exceptions():
		end.add_collision_exception_with(other)
	if had_back and end not in other.get_collision_exceptions():
		other.add_collision_exception_with(end)
	return rid


func _set_live_spring(rid: RID, stiffness: float, damping: float) -> void:
	if not rid.is_valid():
		return
	for axis in [Vector3.AXIS_X, Vector3.AXIS_Y]:
		PhysicsServer3D.generic_6dof_joint_set_param(rid, axis, PhysicsServer3D.G6DOF_JOINT_LINEAR_SPRING_STIFFNESS, stiffness)
		PhysicsServer3D.generic_6dof_joint_set_param(rid, axis, PhysicsServer3D.G6DOF_JOINT_LINEAR_SPRING_DAMPING, damping)


func _free_live_spring(l: Dictionary) -> void:
	if (l.live_joint as RID).is_valid():
		PhysicsServer3D.free_rid(l.live_joint)
	l.live_joint = RID()

## Stick limb i's end to `other` (a PhysicsBody3D) right where it is.
# Legacy entry points remain harmless for existing callers; pushing never peels grips.
func _tick_push_contacts(_dt: float) -> void:
	pass

func set_push_load(_i: int, _target: Climber, _pressure: float) -> void:
	pass


## Reachability diagnostic only; reciprocal and cyclic live grips are allowed.
func _grips_reach(wanted: Climber) -> bool:
	var pending: Array = [self]
	var seen := {}
	while not pending.is_empty():
		var actor: Climber = pending.pop_back()
		if actor == wanted: return true
		if seen.has(actor): continue
		seen[actor] = true
		for remote_target in actor.remote_grip_targets.values():
			if is_instance_valid(remote_target) and remote_target.state != State.FROZEN: pending.append(remote_target)
		for grip in actor.limbs:
			if is_instance_valid(grip.grab_climber) and grip.grab_climber.state != State.FROZEN:
				pending.append(grip.grab_climber)
	return false

## Stick limb i's end to `other` (a PhysicsBody3D) right where it is.
func attach(i: int, other: Object) -> void:
	if other == null or not is_instance_valid(other) or is_ghost(other):
		return
	if other is CollisionObject3D and (other.collision_layer & SOLID_MASK) == 0:
		return
	if other is Node and (other as Node).has_meta("no_weld"):
		return  # Del Mar's buoy: solid, never held (Parker 11-10)
	if climber_of(other) == self:
		return
	var l: Dictionary = limbs[i]
	if l.grab_other != null:
		release(i)
	var end: RigidBody3D = bodies[l.def.end]
	var ob := other as CollisionObject3D
	var at := end.global_position
	var target := climber_of(other)
	# WHAT WAS EXCEPTED BEFORE THE GRAB STAYS EXCEPTED (Parker 11-21: ropes "freak out like crazy and make you
	# fly around", "I keep colliding with them kinda, even on limbs that are not being controlled"). On Jolt,
	# turning a joint's collisions back on (below) takes away EVERY exception between its two bodies, both
	# ways, including any made before the grab: the Peak's ropes pass a climber through them by one, and
	# every take of a rope piece stripped it, so after letting go that hand or foot was solid against the
	# piece, and let go of from inside it, on the rope's own line, it was thrown out. Held world things
	# (not a climber's pieces: their latches keep their own rules) get back what they had.
	var had_end := ob in end.get_collision_exceptions()
	var had_other := target == null and ob is PhysicsBody3D and end in (ob as PhysicsBody3D).get_collision_exceptions()

	if target != null and target.state != State.FROZEN:
		# THE TIE IS AT THIS END'S OWN MIDDLE: where the middle of the hand or foot is now, on the held
		# piece. (It was the touching point on the hand's rim. A stiff tie on the rim of a 0.4 kg hand turns
		# the hand rather than holding it, and the solver cannot keep that: two hands tied rim to rim were
		# driven 12 cm through each other. Through the middle it pulls the hand, and the arm behind it,
		# straight. A hand in a hand: each grip ties its own hand's middle.)
		l.end_offset = Vector3.ZERO
		l.contact_offset = ob.to_local(end.global_position)
		# A HAND IN A HAND IS ONE TIE: the second to close takes the first one's (and only draws by it; the
		# first one's joint does the holding: _tick_live_contact). Two ties, each through its own hand's
		# middle, agree only until one hand turns: then they hold the pair 10 cm apart.
		for reverse in target.limbs:
			if reverse.grab_other == end and target.bodies[reverse.def.end] == other:
				l.end_offset = reverse.contact_offset
				l.contact_offset = reverse.end_offset
		for reverse_i in target.visual_grips:
			var reverse: Dictionary = target.visual_grips[reverse_i]
			if reverse.body == end and target.bodies[target.limbs[reverse_i].def.end] == other:
				l.end_offset = reverse.contact
				l.contact_offset = reverse.end
		l.last_anchor = ob.to_global(l.contact_offset)
		l.contact_force = Vector3.ZERO
		l.load_force = Vector3.ZERO
		l.load_speed = Vector3.INF
		l.contact_lead = l.last_anchor
		l.strain_time = 0.0
		l.contact_age = 0.0
		l.mode = -1
		l.mode_time = 0.0
		l.hold = {}
		l.live_joint = _make_live_spring(end, l.end_offset, ob as PhysicsBody3D, l.contact_offset)
		l.built_end = l.end_offset
		l.built_contact = l.contact_offset
	else:
		# A WELD, as the reference game's grabs are: a hinge on z locked at its current
		# angle, so a stuck hand or foot can't turn on what it holds (a free pin let the
		# standing body topple over its feet at the first lean).
		var rid := PhysicsServer3D.joint_create()
		var frame_end := Transform3D(Basis(), Vector3.ZERO)
		var frame_other := ob.global_transform.affine_inverse() * end.global_transform
		# A HAND ON A ROPE PIVOTS (the Peak, Parker 11-12: "you can't get a good swing on
		# them"): held firmly on the rope's own line, free to turn, as a hand holds a
		# real rope. Welded, every push of the arm twisted one half-metre piece of rope
		# and the rope whipped it straight again.
		l.pivot = ob.has_meta("peak_rope")
		if l.pivot:
			frame_other.origin.x = 0.0  # (a rope piece's long axis is its own y)
		PhysicsServer3D.joint_make_hinge(rid, end.get_rid(), frame_end, ob.get_rid(), Transform3D(Basis(Vector3.BACK, 0.0) * frame_other.basis.orthonormalized(), frame_other.origin))
		if not l.pivot:
			PhysicsServer3D.hinge_joint_set_flag(rid, PhysicsServer3D.HINGE_JOINT_FLAG_USE_LIMIT, true)
			PhysicsServer3D.hinge_joint_set_param(rid, PhysicsServer3D.HINGE_JOINT_LIMIT_LOWER, 0.0)
			PhysicsServer3D.hinge_joint_set_param(rid, PhysicsServer3D.HINGE_JOINT_LIMIT_UPPER, 0.0)
		# The end and what it holds must not push apart while stuck. NOT the joint's own
		# disable-collisions flag: on Jolt that exception outlived the freed joint, so a
		# released foot never touched the deck again (0.1.3). An explicit exception,
		# removed on release, is reversible.
		PhysicsServer3D.joint_disable_collisions_between_bodies(rid, false)
		if had_other and end not in (ob as PhysicsBody3D).get_collision_exceptions():
			(ob as PhysicsBody3D).add_collision_exception_with(end)  # (the Peak's rope pieces: see above)
		l.grab = rid
		l.grab_rel0 = angle_of(end) - angle_of(ob)
		l.slipping = false
	if ob not in end.get_collision_exceptions():
		end.add_collision_exception_with(ob)
	l.grab_own_exc = target != null or not had_end  # (release takes away only what the grab made)
	# THE HAND THAT HOLDS A CLIMBER PASSES THROUGH IT, the arm behind it does not: only the holding hand or
	# foot against the held climber's body and limbs (_pass_through). A hand tied by its middle to a piece
	# it touched is shoved off its grip by whatever else of that climber comes against it, and floats there
	# ("sliding ... instead of being better attached", Parker 12-02). The forearm and upper arm stay solid
	# to it: "Arms that hold players should not pass through them" (Parker, the same day).
	l.grab_extra = []
	if target != null and target.state != State.FROZEN:
		l.grab_extra = _pass_through(end, ob, target)
	_solid_frame = -1
	l.grab_other = other
	l.grab_climber = null
	l.grab_piece = ""
	if other is RigidBody3D and other.has_meta("climber"):
		var oc := climber_of(other)
		if oc != null and oc != self:
			l.grab_climber = oc
			l.grab_piece = other.get_meta("piece")
			if oc.state != State.FROZEN:
				oc.grabbed_by += 1
				if self not in oc.held_by:oc.held_by.append(self)
	grab_made.emit(self, i, other)


## THE SLIP (Parker 11-09: "make it so the foot that is connected to the ground rotates
## on the ground as you move if you hit the rotational limit, so you have full freedom
## again ... Add this to the hands as well"). A weld is a hinge locked at one angle. When
## a stuck end's wrist or ankle comes SLIP_EDGE_DEG short of its stop, the weld unlocks
## into a FRICTION PIVOT as stiff as that joint (a foot's ankle holds like a hip, a
## hand's wrist stays loose), so the end turns on its hold with the limb and the body
## keeps its full swing, but stands exactly as firmly as a free ankle held it. Off the
## stop again, the weld locks where the end now sits. (A free turn with no friction let
## the standing body topple over its feet.)
func _tick_slip(dt: float) -> void:
	var weight := total_mass * 9.8 * Feel.climber_gravity(true)
	# THE DRAWN WRIST: the hand you steer turns freely (a stopped one handed its whole
	# swing to the body, which toppled on a plain reach); its mesh is drawn within the
	# stop instead (_draw_wrists). Let go, and the real stop closes back in from wherever
	# the hand is, WRIST_CLOSE_RATE at a time, rather than snapping it.
	for l: Dictionary in limbs:
		if not bool(l.def.arm):
			continue
		var wj: Dictionary = joints[l.end_joint]
		var stop: float = wj.hi
		if l.held and not _limb_has_incoming_grip(l):
			if wj.stop_on:
				wj.stop_on = false
				PhysicsServer3D.hinge_joint_set_flag(wj.rid, PhysicsServer3D.HINGE_JOINT_FLAG_USE_LIMIT, false)
			continue
		var bend := absf(wrapf(angle_of(wj.b) - angle_of(wj.a), -PI, PI))
		var win: float = wj.win
		if not wj.stop_on:
			win = maxf(stop, bend + 0.01)
		win = maxf(stop, minf(win, bend + 0.01) - WRIST_CLOSE_RATE * dt)
		if not wj.stop_on or not is_equal_approx(win, float(wj.win)):
			wj.win = win
			set_hinge_limits(wj.rid, -rad_to_deg(win), rad_to_deg(win))
			wj.stop_on = true
	for l: Dictionary in limbs:
		if not (l.grab as RID).is_valid() or bool(l.pivot):
			continue
		var jn: String = l.end_joint
		var jd: Dictionary = joints[jn]
		var edge: float = jd.hi - deg_to_rad(SLIP_EDGE_DEG)
		var rel := wrapf(angle_of(jd.b) - angle_of(jd.a), -PI, PI)
		var at_stop := absf(rel) >= edge
		if at_stop:
			var friction := Feel.get_k("joint_friction" if jn.begins_with("ankle") else "wrist_friction") * weight * 0.5
			if not l.slipping:
				l.slipping = true
				PhysicsServer3D.hinge_joint_set_flag(l.grab, PhysicsServer3D.HINGE_JOINT_FLAG_USE_LIMIT, false)
				PhysicsServer3D.hinge_joint_set_flag(l.grab, PhysicsServer3D.HINGE_JOINT_FLAG_ENABLE_MOTOR, true)
				PhysicsServer3D.hinge_joint_set_param(l.grab, PhysicsServer3D.HINGE_JOINT_MOTOR_TARGET_VELOCITY, 0.0)
			PhysicsServer3D.hinge_joint_set_param(l.grab, PhysicsServer3D.HINGE_JOINT_MOTOR_MAX_IMPULSE, friction * dt)
		elif l.slipping and absf(rel) < edge - deg_to_rad(1.0):
			# Lock again where the end sits now (the weld's angle is the end's CCW turn
			# against its hold since it stuck).
			l.slipping = false
			var hold := l.grab_other as Node3D
			var turn := wrapf(angle_of(bodies[l.def.end]) - angle_of(hold) - float(l.grab_rel0), -PI, PI)
			PhysicsServer3D.hinge_joint_set_flag(l.grab, PhysicsServer3D.HINGE_JOINT_FLAG_ENABLE_MOTOR, false)
			PhysicsServer3D.hinge_joint_set_param(l.grab, PhysicsServer3D.HINGE_JOINT_LIMIT_LOWER, turn)
			PhysicsServer3D.hinge_joint_set_param(l.grab, PhysicsServer3D.HINGE_JOINT_LIMIT_UPPER, turn)
			PhysicsServer3D.hinge_joint_set_flag(l.grab, PhysicsServer3D.HINGE_JOINT_FLAG_USE_LIMIT, true)


func release(i: int) -> void:
	var l: Dictionary = limbs[i]
	if is_instance_valid(l.live_anchor): l.live_anchor.queue_free()
	l.live_anchor = null
	if l.grab_other == null:
		return
	if l.grab.is_valid():
		PhysicsServer3D.free_rid(l.grab)
		l.grab = RID()
	_free_live_spring(l)
	_end_pass_through(l.grab_extra)
	l.grab_extra = []
	for led_key: Vector2i in _carried.keys():
		if led_key.y == -1 - i:
			_drop_carried(led_key)  # (what my hand carried of a climber I had caught)
			# (what is left of it here, by another hand, takes its whole weight back: 12-17, it was left weighing 0.1 kg)
			if is_instance_valid(l.grab_climber):
				_share_carried(led_key.x, l.grab_climber.total_mass * Feel.get_k("grapple_carried_mass"))
	var end: RigidBody3D = bodies[l.def.end]
	if l.grab_other != null and is_instance_valid(l.grab_other) and l.grab_other is CollisionObject3D:
		# Inactive hands can latch each other in both directions. Releasing one
		# side must not restore collisions while the opposite grip still holds.
		var reciprocal := false
		var holder := climber_of(l.grab_other)
		if holder != null and holder != self:
			for grip in holder.limbs:
				if grip.grab_other == end and holder.bodies[grip.def.end] == l.grab_other:
					reciprocal = true
					break
		if holder != null:
			for remote_limb in holder.remote_grip_targets:
				if holder.remote_grip_targets[remote_limb]==self and holder.bodies.get(holder.limbs[remote_limb].def.end)==l.grab_other and holder.remote_grip_pieces.get(remote_limb,"")==l.def.end:reciprocal=true
		if not reciprocal:
			if bool(l.grab_own_exc):
				end.remove_collision_exception_with(l.grab_other)
			if holder != null and l.grab_other is PhysicsBody3D:
				l.grab_other.remove_collision_exception_with(end)
	var oc = l.grab_climber
	if oc != null and is_instance_valid(oc) and oc.state != State.FROZEN:
		oc.grabbed_by = maxi(0, oc.grabbed_by - 1)
		var still_holding:=false
		for other_i in limbs.size():
			if other_i!=i and limbs[other_i].grab_climber==oc:still_holding=true
		if not still_holding:oc.held_by.erase(self)
	_solid_frame = -1
	l.grab_other = null
	l.grab_climber = null
	l.grab_piece = ""
	l.pivot = false
	l.regrip = Feel.get_k("regrip_delay")
	grab_lost.emit(self, i)


func release_all() -> void:
	_forget_dead_holds()
	for i in limbs.size():
		release(i)


## THE JOINTS: friction everywhere (a motor holding still with a capped torque, so a
## pose holds until something pushes harder), soft springs in the spine and neck.
## Then THE DRAG on every held hand or foot, while attached.
## The summed drag force this tick (N), for the batteries: never over one budget.
var _drag_total := 0.0


func _touching_solid() -> bool:
	for body in _pieces:
		if body.get_contact_count() == 0:
			continue  # (no Array built for a piece touching nothing: the code review, 11-23)
		for other in body.get_colliding_bodies():
			if other.collision_layer & (LAYER_WORLD | LAYER_FROZEN):
				return true
	return false


func _tick_joints(attached: bool, dt: float) -> void:
	var g := 9.8 * (Feel.climber_gravity(true) if attached else Feel.get_k("gravity_scale"))
	var weight := total_mass * g
	var settling := not attached and _touching_solid()
	var aim = driver.aim(self, _active_limb) if attached and _active_limb >= 0 and driver != null else null
	# A neutral limb being held by another player yields to their grip rather
	# than servoing back to a stale pose. Actual steering still gets normal drive.
	var held_joints := {}
	var passive_grip_ends := {}
	var passive_grip_mids := {}
	for l in limbs:
		var steering: bool = l.held and aim != null
		var incoming := not steering and _limb_has_incoming_grip(l)
		if not steering and (incoming or (is_instance_valid(l.grab_climber) and l.grab_climber.state != State.FROZEN)):
			passive_grip_ends[l.end_joint] = true
			passive_grip_mids[l.def.mid] = true
		if l.held and attached and not incoming:
			held_joints[l.def.root] = true
			held_joints[l.def.mid] = true
			held_joints[l.end_joint] = true
	# A centered stick holds joint angles relative to the body. Pulling toward
	# the old world-space cursor here makes a bent wrist or ankle chase it.
	if aim != null or held_joints.is_empty():
		_neutral_angles.clear()
	elif _neutral_angles.is_empty():
		for jn in held_joints:
			var j: Dictionary = joints[jn]
			_neutral_angles[jn] = angle_of(j.b) - angle_of(j.a)
	# Keep a single rope grip slightly open even before the lift begins.
	# Blend in extra support when the free limb is steered upward.
	var brace_joint := ""
	var brace := 0.0
	var extend_grip := 0.0
	var upward_pull := 0.0
	if attached and stuck_count() == 1:
		for support: Dictionary in limbs:
			if not support.pivot or support.grab_other == null:
				continue
			brace_joint = support.def.mid
			brace = 0.25
			if aim != null and limbs[_active_limb].grab_other == null:
				var moving: Dictionary = limbs[_active_limb]
				var steer: Vector2
				if aim.has("dir"):
					steer = aim.dir * aim.mag
				else:
					steer = ((aim.point - limb_root(_active_limb)) / (moving.l1 + moving.l2)).limit_length(1.0)
				brace += 0.75 * smoothstep(0.2, 0.75, steer.y)
				# Measure outward input before adding the automatic reach arc.
				# A sideways pull opens the joint without adding vertical lift.
				var anchor := pos2(bodies[support.def.end])
				var away := (limb_end(_active_limb) - anchor).normalized()
				upward_pull = smoothstep(0.35, 0.9, steer.y)
				extend_grip = maxf(upward_pull, smoothstep(0.1, 0.85, steer.dot(away)))
			break
	var f_root := Feel.get_k("joint_friction") * weight * 0.5
	var f_mid := Feel.get_k("bend_friction") * weight * 0.5
	var f_held := Feel.get_k("held_friction") * weight * 0.5
	var f_end := Feel.get_k("wrist_friction") * weight * 0.5
	var f_fold := Feel.get_k("fold_resistance") * weight * 0.5
	var f_fold_held := Feel.get_k("fold_resistance_held") * weight * 0.5
	var spine_w := Feel.get_k("spine_spring") * 20.0
	var neck_w := Feel.get_k("neck_spring") * 20.0
	for jn in joints:
		var j: Dictionary = joints[jn]
		# Root and end joints use friction alone unless holding a neutral pose.
		var neutral := _neutral_angles.has(jn)
		var kind: String = j.kind
		var rel := 0.0
		if neutral or (kind != "root" and kind != "end"):
			rel = wrapf(angle_of(j.b) - angle_of(j.a), -PI, PI)
		var ie: float = j.ieff
		var want_w := 0.0  # rel spin the motor asks for (rad/s, CCW); 0 = friction
		var torque := 0.0  # its torque cap (N m)
		match kind:
			"spine":
				want_w = -spine_w * rel
				torque = ie * spine_w * spine_w * absf(rel) + ie * spine_w
			"neck":
				want_w = -neck_w * rel
				torque = ie * neck_w * neck_w * absf(rel) + ie * neck_w
			"end":
				# A planted FOOT's ankle is as stiff as a hip: it holds the body up over
				# the welded foot. A stuck hand's wrist stays loose, so you swing from it.
				if held_joints.has(jn):
					torque = f_held
				elif jn.begins_with("ankle") and _end_stuck(jn):
					torque = f_root
				else:
					torque = f_end
			"mid":
				torque = f_held if held_joints.has(jn) else f_mid
				# THE SOFT FOLD: deep in a fold the joint pushes back toward straight
				# (and past 180, on through), capped so a strong swing still carries.
				var bend := rad_to_deg(absf(rel))
				if jn == brace_joint:
					# Upward or outward steering opens the planted elbow/knee during the pull.
					# Blend back to ordinary fold protection as soon as steering stops.
					var support_depth := smoothstep(110.0, 145.0, bend) * brace
					var opening := smoothstep(2.0, 30.0, bend) * extend_grip
					want_w = -signf(rel) * maxf(4.0 * support_depth, 6.5 * opening)
					torque = maxf(torque, f_fold * maxf(support_depth, 0.85 * opening))
				if bend > FOLD_START_DEG:
					var depth := smoothstep(FOLD_START_DEG, 180.0, bend)
					want_w = -signf(rel) * 6.0
					# The limb you're moving meets a lighter hump you can swing through;
					# every other knee and elbow holds a load like the old stop did (it
					# keeps the body up), and still turns through under enough of one.
					torque = maxf(torque, (f_fold_held if held_joints.has(jn) else f_fold) * depth)
			_:
				torque = f_held if held_joints.has(jn) else f_root
		# A neutral grabbed fold resists motion but must not keep driving into
		# the other player. Steering retains the normal fold-restoring motor.
		if passive_grip_mids.has(jn):
			want_w = 0.0
			torque=maxf(torque,Feel.get_k("grapple_idle_friction")*weight*.5)
		if passive_grip_ends.has(jn):
			torque = maxf(torque, Feel.get_k("grapple_idle_friction") * weight * 0.5)
		if neutral:
			want_w = 30.0 * angle_difference(rel, _neutral_angles[jn])
			torque = f_root
		# On a loose landing, let gravity lower the limbs into a passive grip.
		if settling and jn != "neck" and not jn.begins_with("spine"):
			torque = 0.0
		# Written only when it changes (12-17): most joints ask for the same friction tick after tick.
		var spin := want_w * MOTOR_SIGN
		var impulse := torque * dt
		if spin != j.spin:
			j.spin = spin
			PhysicsServer3D.hinge_joint_set_param(j.rid, PhysicsServer3D.HINGE_JOINT_MOTOR_TARGET_VELOCITY, spin)
		if impulse != j.impulse:
			j.impulse = impulse
			PhysicsServer3D.hinge_joint_set_param(j.rid, PhysicsServer3D.HINGE_JOINT_MOTOR_MAX_IMPULSE, impulse)
	_drag_total = 0.0
	for l in limbs:
		l.driving = l.held and attached
	if not attached or aim == null:
		_rope_reach_limb = -1
		return
	# The cap is in body-weights at FULL gravity, so turning gravity down (Feel
	# gravity_scale) never weakens the hands (Parker 11-07: more force, less gravity).
	var cap := Feel.get_k("drag_strength") * total_mass * 9.8
	var vmax := Feel.get_k("drag_max_speed")
	var k := Feel.get_k("drag_stiffness") * total_mass
	var c := Feel.get_k("drag_damping") * total_mass
	var loose := _loose_holds()
	# HANGING BY ROPES ONLY (the Peak, Parker 11-12: ropes "launch you up weird"): a rope
	# takes any pull along itself and none against it, so a limb pulled as hard as it is
	# against rock threw the body up past its own grip. On ropes the pull is a little more
	# than the climber's weight, and it is paid by the climber's own gripping hands: it
	# moves the body on the rope and never the body through the air.
	var on_ropes := _all_ropes(loose)
	var rope_lift := 1.0
	if on_ropes and aim.has("dir") and aim.dir.y > 0.8 and aim.mag > 0.2 and absf(aim.dir.x) < 0.35:
		# Lead a straight upward reach around the body, then follow the stick
		# exactly. Keep the player's chosen strength and deliberate diagonals.
		if _rope_reach_limb != _active_limb:
			_rope_reach_limb = _active_limb
			_rope_reach_time = 0.0
		var arc := 0.4 * (1.0 - smoothstep(0.65, 1.1, _rope_reach_time))
		arc *= 1.0 - smoothstep(0.05, 0.35, absf(aim.dir.x))
		_rope_reach_time += dt
		if arc > 0.0:
			var side := -1.0 if _active_limb in [0, 2] else 1.0
			var direction: Vector2 = aim.dir
			aim = {"dir": (direction + Vector2(side * arc, 0)).normalized(), "mag": aim.mag}
	else:
		_rope_reach_limb = -1
	if on_ropes:
		cap = Feel.get_k("rope_pull") * weight
		# A ROPE HOLDS YOU UP ONLY FROM ABOVE: an upward pull lifts the body (through the
		# rope) while its middle hangs below its highest grip, less and less over the
		# last ROPE_LIFT_FADE metres, and not at all once it is level with it. Then the
		# limb still goes where it is pointed, but against the body's own chest. (Lifted
		# all the way, the body rose past its grip at speed and the slack rope let it fly.)
		var top_grip := -INF
		for grip: Dictionary in limbs:
			if grip.grab_other != null:
				top_grip = maxf(top_grip, pos2(bodies[grip.def.end]).y)
		rope_lift = clampf((top_grip - centre_of_mass().y) / ROPE_LIFT_FADE, 0.0, 1.0)
		# ...and never at speed: past ROPE_LIFT_SLOW the lift eases off, and it is gone
		# by ROPE_LIFT_FAST (m/s, the whole body's rise). From a straight-armed hang
		# there is a metre to rise through, and at full pull the body arrived going
		# fast enough to sail a metre past its grip.
		rope_lift *= 1.0 - smoothstep(ROPE_LIFT_SLOW, ROPE_LIFT_FAST, velocity().y)
	for i in limbs.size():
		var l: Dictionary = limbs[i]
		if not l.held:
			continue
		var target := _aim_target(i, aim)
		if on_ropes and loose.size() == 1 and stuck_count() == 1 and l.grab_other == null:
			var steer: Vector2 = aim.dir * aim.mag if aim.has("dir") else ((target - limb_root(i)) / (l.l1 + l.l2)).limit_length(1.0)
			if steer.y > 0.35:
				_rope_curl(1.2 * weight * smoothstep(0.35, 0.9, steer.y), upward_pull)
		_try_exertion(i, aim)
		var end: RigidBody3D = bodies[l.def.end]
		var p := pos2(end)
		var v := Vector2(end.linear_velocity.x, end.linear_velocity.y)
		var swing_force := _drive_swing(aim, target - p, l.l1 + l.l2, cap)
		# A light end needs timestep-safe braking throughout a reachable stick
		# command. Beyond reach, retain the tuned swing until the limb straightens.
		var reach: float = l.l1 + l.l2
		var root := limb_root(i)
		var outward := (target - root) / reach
		var alignment := (p - root).dot(outward.normalized()) / reach
		var extended := smoothstep(0.92, 0.99, alignment) * smoothstep(0.94, 1.0, outward.length())
		var reachable := 1.0 - smoothstep(1.0, 1.04, outward.length()) if aim.has("dir") else 0.0
		var folded := 1.0 - smoothstep(l.min_reach, float(l.min_reach) + 0.05 * reach, target.distance_to(root))
		var damping := lerpf(c, minf(c, end.mass / dt), maxf(folded, maxf(reachable, extended)))
		var f := ((target - p) * k - v * damping).limit_length(maxf(0, cap - swing_force.length()))
		# Limit the full velocity change, including sideways steering at speed.
		# A limb already moving faster from the swing can coast or brake.
		var next_v := v + f * dt / end.mass
		next_v = next_v.limit_length(maxf(vmax, v.length()))
		f = (next_v - v) * end.mass / dt
		# HOLDING ONLY WHAT SWINGS (the Peak's ropes; Parker 11-12: "if you are attached to
		# a rope you can basically fly"): the pull on the held limb is paid by whatever
		# the other limbs hold, so it moves the climber on the rope, never the two of them
		# through the air. Holding anything fixed, the pull is as it always was.
		if on_ropes:
			var through := f.y * rope_lift if f.y > 0.0 else f.y  # (the part the rope answers)
			# (Paid by the OTHER gripping hands. Since ropes are held like levers (11-19) the hand moving is often the
			# one on the rope: counted among the payers its own pull cancelled itself, and "you seem to lose all
			# power with the hand that grabbed it" (Parker 11-20). With no other grip it is the anchor, and its pull
			# moves the body about it: paid by the chest, the whole of it, so the body is never thrown.)
			var payers: Array = []
			for gi in limbs.size():
				if gi != i and limbs[gi].grab_other != null:
					payers.append(limbs[gi])
			var chest_pays := Vector2(-f.x, -f.y)
			if not payers.is_empty():
				chest_pays = Vector2(0.0, through - f.y)
				var each := Vector2(-f.x, -through) / float(payers.size())
				for grip: Dictionary in payers:
					var pb: RigidBody3D = bodies[grip.def.end]
					# A ROPE ANSWERS ONLY A PULL ALONG ITSELF (playtest three, notes 149 and 165, Parker 11-28:
					# "we need them not bouncing and flying around"). The gripping hand was handed the whole of
					# the moving limb's pull, sideways part and all, and a hanging rope answers nothing sideways:
					# the grip was shoved across, the rope swung out, and the body went with it (the bench:
					# reaching one hand straight up for 3 s carried the body 1.4 m sideways and its GRIP a metre
					# up). So the grip is given only the part along its rope that pulls on it; the rest, and any
					# push up the rope (a rope cannot push), is paid by the chest: the limb moves against the
					# body, and the rope hangs where it hung. Swinging is the pump's (_pump), on purpose.
					var held: Node3D = grip.grab_other
					if held.has_meta("peak_swing") and is_instance_valid((held.get_meta("peak_swing") as Array)[0]):
						var head: Array = held.get_meta("peak_swing")
						var first: Node3D = head[0]
						var top := pos2(first) + Vector2(first.global_basis.y.x, first.global_basis.y.y) * float(head[1])
						var up_rope := (top - pos2(pb)).normalized()
						var along := minf(0.0, each.dot(up_rope))
						pb.apply_central_force(Vector3(up_rope.x, up_rope.y, 0.0) * along)
						chest_pays += each - up_rope * along
					else:
						pb.apply_central_force(Vector3(each.x, each.y, 0.0))
			(bodies["chest"] as RigidBody3D).apply_central_force(Vector3(chest_pays.x, chest_pays.y, 0.0))
		else:
			for o: RigidBody3D in loose:
				o.apply_central_force(Vector3(-f.x, -f.y, 0.0) / float(loose.size()))
		if (float_mode or scramble) and not touches_solid():
			if float_mode:
				(bodies["chest"] as RigidBody3D).apply_central_force(Vector3(-f.x, -f.y, 0.0))  # (the swim: no pull on nothing)
			else:
				f = f.limit_length(total_mass * 9.8 * 0.5)  # (the scramble: it drags, it never lifts)
		_drag_total += f.length() + swing_force.length()
		end.apply_central_force(Vector3(f.x, f.y, 0.0))


## Curl the far end of the torso toward a single rope grip. The grip takes
## the opposite force. Ease off as the torso catches up or rises quickly.
func _rope_curl(weight: float, upward_pull: float) -> void:
	for gi in limbs.size():
		var grip: Dictionary = limbs[gi]
		if grip.grab_other == null:
			continue
		var mount: RigidBody3D = bodies[grip.def.end]
		var core: RigidBody3D = bodies["pelvis" if gi < 2 else "chest"]
		var gap := pos2(mount).y - pos2(core).y
		var closing := core.linear_velocity.y - mount.linear_velocity.y
		var lift := clampf((gap + 0.32 + 0.37 * upward_pull) * 4.0 - closing * 0.85, 0.0, 1.5 + 0.45 * upward_pull)
		# A hand-to-leg reach needs the same leverage as a foot-to-hand reach.
		# Keep lifting through horizontal while the torso is out to the side.
		var leg_reach := gi < 2 and _active_limb >= 2
		if (gi >= 2 or leg_reach) and upward_pull > 0.0:
			var span := pos2(core) - pos2(mount)
			var leverage := smoothstep(0.1, 0.55, absf(span.x) / body_scale)
			leverage *= 1.0 - smoothstep(0.15, 0.55, gap / body_scale)
			var target := 0.69 + 0.52 * body_scale
			var sit_up := clampf((target + gap) * 4.0 - closing * 0.85, 0.0, 2.1)
			lift = lerpf(lift, maxf(lift, sit_up), upward_pull * leverage)
		lift *= 1.0 - smoothstep(0.7, 1.25, velocity().y)
		# Let the supporting shoulder rise with the pelvis instead of
		# leaving the straight arm pointing sideways below the grip.
		if leg_reach and upward_pull > 0.0:
			var shoulder: RigidBody3D = bodies["chest"]
			var offset := pos2(mount) - limb_root(gi)
			var speed := shoulder.linear_velocity.y - mount.linear_velocity.y
			var drive := clampf((offset.y + 0.44 * body_scale) * 2.0 - 0.65 * speed, 0.0, 0.85)
			drive *= smoothstep(0.05, 0.4, absf(offset.x) / body_scale)
			drive *= 1.0 - smoothstep(0.7, 1.25, velocity().y)
			var push := Vector3.UP * weight * drive * upward_pull
			shoulder.apply_central_force(push)
			mount.apply_central_force(-push)
		var curl := Vector3.UP * weight * lift
		core.apply_central_force(curl)
		mount.apply_central_force(-curl)
		return


## Use part of the active limb's budget to turn the whole body about its sole grip.
## Apply the opposite force at the planted end so a moving anchor feels the reaction.
func _drive_swing(aim: Variant, target_error: Vector2, reach: float, cap: float) -> Vector2:
	if not (aim is Dictionary):
		return Vector2.ZERO
	var steer := (target_error / reach).limit_length(1.0)
	if aim.has("dir"):
		steer = (aim.dir as Vector2).normalized() * clampf(aim.mag, 0, 1)
	var head: Variant = _swing_head()
	if head != null:
		return _pump(head, steer)
	if stuck_count() != 1:
		return Vector2.ZERO
	for anchor in limbs:
		if anchor.grab_other == null:
			continue
		var planted: RigidBody3D = bodies[anchor.def.end]
		var tangent := (centre_of_mass() - pos2(planted)).normalized().orthogonal()
		var swing := tangent * steer.dot(tangent) * cap * Feel.get_k("swing_share")
		var force := Vector3(swing.x, swing.y, 0)
		for piece: RigidBody3D in bodies.values():
			piece.apply_central_force(force * piece.mass / total_mass)
		planted.apply_central_force(-force)
		return swing
	return Vector2.ZERO

## Where limb i's held hand or foot is being pulled (world m). The mouse puts it
## on its point. A pad's stick POINTS the limb, at once (Parker 11-07: the stick is
## instant, as in the reference game): the target sits out from the limb's root
## (shoulder or hip) in the stick's direction, at the stick's push times a little
## over the limb's full reach. A resting stick suspends the pull and holds the pose. The cursor
## starts where the hand was when the button went down.
func drag_target(i: int) -> Vector2:
	return _aim_target(i, driver.aim(self, i) if driver != null else null)


func _try_exertion(i: int, aim: Variant) -> void:
	# Only the live driver's actively steered limb calls this. Measure ascent at the torso.
	if _grunt_wait >= 0.0 or not (aim is Dictionary) or stuck_count() == 0:
		return
	var chest: RigidBody3D = bodies["chest"]
	if chest.linear_velocity.y <= 500.0 / Feel.PPM:
		return
	var up := 0.0
	if aim.has("dir"):
		up = (aim.dir as Vector2).normalized().y * clampf(aim.mag, 0.0, 1.0)
	elif aim.has("point"):
		var reach: float = (limbs[i].l1 + limbs[i].l2) * Feel.get_k("stick_reach")
		up = (((aim.point as Vector2) - limb_root(i)) / reach).limit_length(1.0).y
	if up > 0.5:
		_grunt_wait = randf_range(1.5, 3.5)
		exerted.emit()


func _aim_target(i: int, aim: Variant) -> Vector2:
	var l: Dictionary = limbs[i]
	if aim is Dictionary:
		if aim.has("point"):
			var root := limb_root(i)
			var offset: Vector2 = aim.point - root
			if offset.length() < l.min_reach:
				# At the pivot itself, keep the direction the limb already faces.
				var direction := offset.normalized() if not offset.is_zero_approx() else (limb_end(i) - root).normalized()
				l.cursor = root + direction * float(l.min_reach)
			else:
				l.cursor = aim.point
		elif aim.has("dir"):
			var reach: float = (l.l1 + l.l2) * Feel.get_k("stick_reach")
			var radius := maxf(l.min_reach, clampf(float(aim.mag), 0.0, 1.0) * reach)
			var dir := (aim.dir as Vector2).normalized()
			if float_mode:
				dir = _swim_dir(l, dir)
			l.cursor = limb_root(i) + dir * radius
	return l.cursor


const ROPE_LIFT_FADE := 0.35  # m
const ROPE_LIFT_SLOW := 0.8  # m/s
const ROPE_LIFT_FAST := 1.3


## THE PUMP (the Peak, Parker 11-12: "Make it so you can swing back and forth on them
## better"). Hanging only from something that hangs (a rope, a chain, a vine, the weight on
## its end), steering a limb to one side pushes the whole body that way along the swing:
## a sixth of its weight (Feel rope_pump). Pushed in time with the swing it builds, push
## by push; held against the swing it takes it off again. By itself it cannot hold the
## body more than about 9 degrees off straight down, so it carries nobody anywhere. (The turn about a single grip, which is what a limb's push does on rock,
## spun the body round its hand on a rope and left the rope where it was.)
func _pump(head: Array, steer: Vector2) -> Vector2:
	var first: Node3D = head[0]
	var top := Vector2(first.global_position.x, first.global_position.y) + Vector2(first.global_basis.y.x, first.global_basis.y.y) * float(head[1])
	var down := centre_of_mass() - top
	if down.length() < 0.3:
		return Vector2.ZERO
	var tangent := down.normalized().orthogonal()
	var along := steer.dot(tangent)
	var g := 9.8 * Feel.climber_gravity(true)
	var push := tangent * along * Feel.get_k("rope_pump") * g
	for piece: RigidBody3D in bodies.values():
		piece.apply_central_force(Vector3(push.x, push.y, 0.0) * piece.mass)
	var seen := {}
	for l in limbs:
		var o = l.grab_other
		if o != null and not seen.has(o) and float((o as RigidBody3D).mass) > 2.0:
			seen[o] = true  # (the weight on a rope's end swings with you: it is pushed too)
			(o as RigidBody3D).apply_central_force(Vector3(push.x, push.y, 0.0) * (o as RigidBody3D).mass)
	return push * total_mass


## The top of what the climber hangs from, if every grip it has is on something that
## hangs from one point (the Peak's ropes mark their pieces "peak_swing": [first piece,
## half its length]); or null.
func _swing_head() -> Variant:
	var head: Variant = null
	for l in limbs:
		var o = l.grab_other
		if o == null:
			continue
		if not is_instance_valid(o) or not (o is RigidBody3D) or (o as RigidBody3D).freeze or not (o as Node).has_meta("peak_swing"):
			return null
		head = (o as Node).get_meta("peak_swing")
	if head != null and not is_instance_valid(head[0]):
		return null
	return head


func _all_ropes(loose: Array) -> bool:
	if loose.is_empty():
		return false
	for o: Node in loose:
		if not o.has_meta("peak_rope"):
			return false
	return true


## What the stuck limbs hold, if ALL of it is free to move (a rope's segments, a crank, a
## hanging gondola): the bodies a held limb's pull is paid by. Empty when anything fixed
## is held (the arena, a frozen climber, a mover), or nothing is.
func _loose_holds() -> Array:
	var out: Array = []
	for l in limbs:
		var o = l.grab_other
		if o == null or not is_instance_valid(o):
			continue
		if o is RigidBody3D and not (o as RigidBody3D).freeze and not (o as Node).has_meta("climber"):
			out.append(o)
		else:
			return []
	return out


## THE PINWHEEL (the Peak's swim, Parker 11-11: "pinwheel an arm fast to fight the
## current"). In water a stick being spun turns the arm round at up to SWIM_TURNS a
## second, however fast the stick itself goes: spun faster than the arm could follow, the
## hand used to stall at the shoulder and the stroke was lost, so spinning HARDER swam
## slower. A stick that isn't spinning still points the limb as it always does.
const SWIM_TURNS := 1.25
func _swim_dir(l: Dictionary, dir: Vector2) -> Vector2:
	var dt := 1.0 / Engine.physics_ticks_per_second
	var now := dir.angle()
	var was: float = l.get("swim_stick", now)
	l["swim_stick"] = now
	var w := angle_difference(was, now) / dt
	var spin: float = lerpf(float(l.get("swim_spin", 0.0)), w, 0.25)  # the stick's turning rate, steadied
	l["swim_spin"] = spin
	if absf(spin) < 3.0:
		l["swim_ang"] = now
		return dir
	var ang: float = float(l.get("swim_ang", now)) + clampf(spin, -SWIM_TURNS * TAU, SWIM_TURNS * TAU) * dt
	l["swim_ang"] = ang
	return Vector2.from_angle(ang)


## Is the limb whose elbow or knee this is stuck to something?
func _limb_of_mid_stuck(mid_joint: String) -> bool:
	for l in limbs:
		if (l.def.mid as String) == mid_joint:
			return l.grab_other != null
	return false


func _end_stuck(joint_name: String) -> bool:
	for l in limbs:
		if l.grab_other != null and (l.def.end as String) == Layout.JOINTS[joint_name].b:
			return true
	return false


## World position (y-up m) of limb i's root joint and end.
func limb_root(i: int) -> Vector2:
	var j: Dictionary = joints[limbs[i].def.root]
	return xf2(j.a) * (j.local_a as Vector2)


func limb_end(i: int) -> Vector2:
	return pos2(bodies[limbs[i].def.end])


# ---------------------------------------------------------------- freeze, pose, height

## Turn to stone where we are: every piece static, our grabs and joints gone.
## Grabs OTHER climbers hold on us stay: they now hold a static piece.
func freeze() -> void:
	if growing():
		_end_grow()  # frozen mid grow-in: stand at full size first
	set_knockout_visual(false)
	if state == State.FROZEN:
		return
	release_all()
	_free_joints()
	_drop_all_carried()
	for b in bodies.values():
		var rb: RigidBody3D = b
		rb.linear_velocity = Vector3.ZERO
		rb.angular_velocity = Vector3.ZERO
		rb.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
		rb.freeze = true
		rb.collision_layer = LAYER_FROZEN
	state = State.FROZEN
	grabbed_by = 0
	held_by.clear()
	remote_grabbed = 0
	remote_pulls.clear()
	remote_support = false
	set_glyphs([])
	reset_charge=0;visual_grips.clear()
	if is_instance_valid(presentation):presentation.draw(0)
	_draw_wrists()  # the hands as they stand, for good
	_draw_neck()
	set_process(false)
	set_physics_process(false)
	for b in bodies.values():
		(b as RigidBody3D).contact_monitor = false  # nothing reads a frozen piece's own contacts
	froze.emit(self)


## OUT OF A CLIMBER THAT FROZE INSIDE US (Parker 11-22: a frozen climber's foot "has penetrated and
## severed and made this guy stuck ... This sort of thing can't happen"). Online, a freeze poses the
## frozen climber where its owner had it, which can be inside this one; a nudge piece by piece left it
## stuck there, held by its own planted hands and feet (8 times in 9 in the test). So first the light
## nudge (each piece out by its overlap); if any piece is still sunk past IMPALE_DEPTH into the frozen
## climber, this climber lets go and moves as one, to the nearest clear spot (up first, then aside).
const IMPALE_DEPTH := 0.04  # m
const SHOVE_STEP := 0.05  # m between the spots tried
const SHOVE_MAX := 3.0  # m: no further than this
const SHOVE_DIRS := [Vector2(0, 1), Vector2(-1, 0), Vector2(1, 0), Vector2(-0.7071, 0.7071), Vector2(0.7071, 0.7071)]


func free_from(locked: Climber) -> void:
	if state != State.LIVE or removed or not is_instance_valid(locked):
		return
	# A planted hand or foot the frozen climber now overlaps lets go first: its weld would pull
	# it straight back in after the nudge.
	for i in limbs.size():
		if limbs[i].grab_other == null or climber_of(limbs[i].grab_other) == locked:
			continue
		var end: RigidBody3D = bodies[limbs[i].def.end]
		var hit := _overlap(end, end.global_transform)
		if not hit.is_empty() and climber_of(hit.collider) == locked and hit.depth > 0.01:
			release(i)
	for body: RigidBody3D in bodies.values():
		var query := PhysicsTestMotionParameters3D.new()
		query.margin = 0.025
		query.recovery_as_collision = true
		for attempt in 6:
			query.from = body.global_transform
			query.motion = Vector3.ZERO
			var result := PhysicsTestMotionResult3D.new()
			if not PhysicsServer3D.body_test_motion(body.get_rid(), query, result):
				break
			var recovery := result.get_travel()
			recovery.z = 0.0
			if recovery.length_squared() < 0.000001:
				break
			body.global_position += recovery
			sync_server(body)
			body.sleeping = false
	if sunk_in(locked) > IMPALE_DEPTH:
		shove_clear()


## How deep the deepest piece of this climber sits in `other`'s pieces (m).
func sunk_in(other: Climber) -> float:
	var deepest := 0.0
	for body: RigidBody3D in bodies.values():
		var r := _overlap(body, body.global_transform)
		if not r.is_empty() and climber_of(r.collider) == other:
			deepest = maxf(deepest, r.depth)
	return deepest


## Let go, and move the whole climber to the nearest spot where no piece is sunk in anything.
func shove_clear() -> bool:
	var dist := SHOVE_STEP
	while dist <= SHOVE_MAX + 0.001:
		for dir: Vector2 in SHOVE_DIRS:
			var shift := Vector3(dir.x, dir.y, 0.0) * dist
			var clear := true
			for body: RigidBody3D in bodies.values():
				var xf := body.global_transform
				xf.origin += shift
				var r := _overlap(body, xf)
				if not r.is_empty() and r.depth > 0.01:
					clear = false
					break
			if clear:
				release_all()
				for body: RigidBody3D in bodies.values():
					body.global_position += shift
					body.linear_velocity = Vector3.ZERO
					body.angular_velocity = Vector3.ZERO
					sync_server(body)
					body.sleeping = false
				return true
		dist += SHOVE_STEP
	return false


## What `body` would be sunk in at `xf`, and how deep: {} if nothing.
func _overlap(body: RigidBody3D, xf: Transform3D) -> Dictionary:
	var q := PhysicsTestMotionParameters3D.new()
	q.from = xf
	q.motion = Vector3.ZERO
	q.margin = 0.001
	q.recovery_as_collision = true
	var r := PhysicsTestMotionResult3D.new()
	if not PhysicsServer3D.body_test_motion(body.get_rid(), q, r):
		return {}
	return {"collider": r.get_collider(), "depth": r.get_travel().length()}


## Remote climbers: every piece kinematic, moved by apply_pose from the stream.
func make_puppet() -> void:
	state = State.PUPPET
	release_all()
	_free_joints()
	_drop_all_carried()
	for b in bodies.values():
		var rb: RigidBody3D = b
		rb.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
		rb.freeze = true


func _free_joints() -> void:
	for jn in joints:
		PhysicsServer3D.free_rid(joints[jn].rid)
	joints.clear()


## The pose as x, y (m) and angle (rad) per piece, in Layout.ORDER.
func pose() -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(Layout.ORDER.size() * 3)
	var k := 0
	for pname in Layout.ORDER:
		var b: RigidBody3D = bodies[pname]
		# Mid grow-in the pieces are drawn small at the feet: the pose is where they
		# will stand (a freeze, the spawn search and the stream must not get the heap).
		var xf: Transform3D = _grow_full[b] if _grow_t >= 0.0 and _grow_full.has(b) else b.global_transform
		out[k] = xf.origin.x
		out[k + 1] = xf.origin.y
		out[k + 2] = atan2(xf.basis.x.y, xf.basis.x.x)
		k += 3
	return out


## The climber standing as it is built, its feet at `feet` (world metres), in pose()'s form. A warp puts
## the climber in this, never in the pose it had: nothing stands a crumpled climber back up, so a body
## left heaped by a throw or a fall stayed heaped through every warp after (the a6 frames, 12-02).
var _stand_rel := PackedFloat32Array()


func standing_pose(feet: Vector2) -> PackedFloat32Array:
	var out := _stand_rel.duplicate()
	for k in range(0, out.size(), 3):
		out[k] += feet.x
		out[k + 1] += feet.y
	return out


func apply_pose(p: PackedFloat32Array) -> void:
	if p.size() < Layout.ORDER.size() * 3:
		return
	if growing():
		_end_grow()  # a pose from outside ends the grow-in: it must not be overwritten
	if carried:
		carry_end()  # (and a carry: a warp or a respawn mid-pipe)
	var k := 0
	var any_jumped := false
	for pname in Layout.ORDER:
		var b: RigidBody3D = bodies[pname]
		var to := Vector3(p[k], p[k + 1], 0.0)
		var jumped := b.global_position.distance_to(to) > 1.0
		any_jumped = any_jumped or jumped
		b.global_transform = Transform3D(Basis(Vector3.BACK, p[k + 2]), to)
		if jumped:
			b.reset_physics_interpolation()  # (a respawn or a warp is drawn where it lands, not slid to: core/smooth_motion.gd)
		if state != State.PUPPET:
			sync_server(b)
		k += 3
	if any_jumped and state == State.LIVE:
		# (a warp or a respawn leaves the hands that had caught me behind: a piece still tied to one of them
		# (_tick_follow) would be hauled straight back; their own machines let go when they see the jump)
		for key: Vector2i in _carried.keys():
			if bool(_carried[key].get("follow", false)):
				_drop_carried(key)
				hold_out.erase(key)
				_follow_block[key] = live_time + 1.0
	for e in _carried.values():  # (and it carries its loads along)
		if not is_instance_valid(e.body) or not bodies.has(e.piece):
			continue
		var lump: RigidBody3D = e.body
		if true:
			lump.global_position = (bodies[e.piece] as RigidBody3D).global_position
			lump.linear_velocity = Vector3.ZERO
			sync_server(lump)


## The highest point of any piece, metres above y = 0.
func top_height() -> float:
	var best := -INF
	for pname in bodies:
		best = maxf(best, piece_top(pname))
	return best


func piece_top(pname: String) -> float:
	return top_of(pname, xf2(bodies[pname]))


## Top of a piece at a given 2D transform (also used on poses from the network).
func top_of(pname: String, xf: Transform2D) -> float:
	var g: Array = _shape_geo[pname]
	match g[0]:
		"circle":
			return xf.origin.y + g[1]
		"capsule":
			return maxf((xf * (g[1] as Vector2)).y, (xf * (g[2] as Vector2)).y) + g[3]
		"box":
			var he: Vector2 = g[1]
			var top := -INF
			for c in [Vector2(-he.x, -he.y), Vector2(he.x, -he.y), Vector2(he.x, he.y), Vector2(-he.x, he.y)]:
				top = maxf(top, (xf * c).y)
			return top
	return xf.origin.y


## REACH ALONG A DIRECTION (Del Mar, Parker 11-10): how far a piece reaches along
## `d` (not normalised: the line's maths are in its units), its furthest point's
## dot with d. d = (0, 1) is the piece's top; Del Mar's diagonal line uses (1, 1).
func reach_of(pname: String, xf: Transform2D, d: Vector2) -> float:
	var g: Array = _shape_geo[pname]
	match g[0]:
		"circle":
			return xf.origin.dot(d) + float(g[1]) * d.length()
		"capsule":
			return maxf((xf * (g[1] as Vector2)).dot(d), (xf * (g[2] as Vector2)).dot(d)) + float(g[3]) * d.length()
		"box":
			var he: Vector2 = g[1]
			var best := -INF
			for c in [Vector2(-he.x, -he.y), Vector2(he.x, -he.y), Vector2(he.x, he.y), Vector2(-he.x, he.y)]:
				best = maxf(best, (xf * c).dot(d))
			return best
	return xf.origin.dot(d)


## The point where a piece reaches furthest along d (reach_of's own point).
func reach_point_of(pname: String, xf: Transform2D, d: Vector2) -> Vector2:
	var g: Array = _shape_geo[pname]
	var n := d.normalized()
	match g[0]:
		"circle":
			return xf.origin + n * float(g[1])
		"capsule":
			var p1: Vector2 = xf * (g[1] as Vector2)
			var p2: Vector2 = xf * (g[2] as Vector2)
			return (p1 if p1.dot(d) >= p2.dot(d) else p2) + n * float(g[3])
		"box":
			var he: Vector2 = g[1]
			var best := xf.origin
			var best_r := -INF
			for c in [Vector2(-he.x, -he.y), Vector2(he.x, -he.y), Vector2(he.x, he.y), Vector2(-he.x, he.y)]:
				var p: Vector2 = xf * c
				if p.dot(d) > best_r:
					best_r = p.dot(d)
					best = p
			return best
	return xf.origin


## Each piece's furthest point along d: live, and a pose's (the lock-in judges these
## against the line as the camera shows it).
func reach_points(d: Vector2) -> Array:
	var out: Array = []
	for pname in bodies:
		out.append(reach_point_of(pname, xf2(bodies[pname]), d))
	return out


func pose_reach_points(p: PackedFloat32Array, d: Vector2) -> Array:
	var out: Array = []
	var k := 0
	for pname in Layout.ORDER:
		out.append(reach_point_of(pname, Transform2D(p[k + 2], Vector2(p[k], p[k + 1])), d))
		k += 3
	return out


## The climber's reach along d (live bodies), and a pose's (from the network).
func reach(d: Vector2) -> float:
	var best := -INF
	for pname in bodies:
		best = maxf(best, reach_of(pname, xf2(bodies[pname]), d))
	return best


func pose_reach(p: PackedFloat32Array, d: Vector2) -> float:
	var best := -INF
	var k := 0
	for pname in Layout.ORDER:
		best = maxf(best, reach_of(pname, Transform2D(p[k + 2], Vector2(p[k], p[k + 1])), d))
		k += 3
	return best


## Screen occlusion only. Read the same standing transforms during grow-in
## as pose(), without serializing a pose or rotating every piece four times.
func hud_bounds() -> Rect2:
	var low := Vector2.INF
	var high := -Vector2.INF
	for i in Layout.ORDER.size():
		var b := _pieces[i]
		var xf: Transform3D = _grow_full[b] if _grow_t >= 0.0 and _grow_full.has(b) else b.global_transform
		var centre := Vector2(xf.origin.x, xf.origin.y)
		var axis := Vector2(xf.basis.x.x, xf.basis.x.y).normalized()
		var g: Array = _shape_geo[Layout.ORDER[i]]
		var extent := Vector2.ZERO
		match g[0]:
			"circle":
				extent = Vector2.ONE * float(g[1])
			"capsule":
				# Capsule endpoints are symmetric about the origin.
				var tip: Vector2 = g[2]
				extent = (axis * tip.x + Vector2(-axis.y, axis.x) * tip.y).abs() + Vector2.ONE * float(g[3])
			"box":
				var half: Vector2 = g[1]
				extent = axis.abs() * half.x + Vector2(axis.y, axis.x).abs() * half.y
		low = low.min(centre - extent)
		high = high.max(centre + extent)
	return Rect2(low, high - low)


## Axis-aligned bounds of all collision pieces in a submitted pose.
func pose_bounds(p: PackedFloat32Array) -> Rect2:
	var bounds := Rect2(Vector2(p[0], p[1]), Vector2.ZERO)
	for i in Layout.ORDER.size():
		var k := i * 3
		var xf := Transform2D(p[k + 2], Vector2(p[k], p[k + 1]))
		var piece: String = Layout.ORDER[i]
		var low := Vector2(-top_of(piece, xf.rotated(-PI * 0.5)), -top_of(piece, xf.rotated(PI)))
		var high := Vector2(top_of(piece, xf.rotated(PI * 0.5)), top_of(piece, xf))
		bounds = bounds.expand(low).expand(high)
	return bounds


func pose_top(p: PackedFloat32Array) -> float:
	var best := -INF
	var k := 0
	for pname in Layout.ORDER:
		best = maxf(best, top_of(pname, Transform2D(p[k + 2], Vector2(p[k], p[k + 1]))))
		k += 3
	return best


func centre_of_mass() -> Vector2:
	var acc := Vector2.ZERO
	for b in _pieces:
		var p := b.global_position
		acc += Vector2(p.x, p.y) * b.mass
	return acc / maxf(total_mass, 0.001)


func linear_speed() -> float:
	var acc := Vector3.ZERO
	for b in _pieces:
		acc += b.linear_velocity * b.mass
	return (acc / maxf(total_mass, 0.001)).length()


## The whole body's velocity (m/s): its centre of mass's.
func velocity() -> Vector2:
	var acc := Vector3.ZERO
	for b in _pieces:
		acc += b.linear_velocity * b.mass
	acc /= maxf(total_mass, 0.001)
	return Vector2(acc.x, acc.y)


## Largest gap between a joint's two anchors (m): the "did it tear" number.
var last_worst_gap_joint := ""
var _gap_rows: Array = []  # per joint: [piece a, piece b, the joint in a's rest frame, in b's, its name]
var _gap_scale := 0.0


func worst_joint_gap() -> float:
	# (the code review, 12-17: each joint's two rest anchors are worked out once. They never change after the build, and
	# the Peak's torn-body guard asks this every tick.)
	if _gap_rows.is_empty() or _gap_scale != body_scale:
		_gap_rows.clear()
		_gap_scale = body_scale
		for jn in Layout.JOINTS:
			var jd: Dictionary = Layout.JOINTS[jn]
			var at: Vector2 = spawn_at + ((jd.at as Vector2) + Layout.shift(jn)) * body_scale
			_gap_rows.append([bodies[jd.a], bodies[jd.b], _rest_local(jd.a, at), _rest_local(jd.b, at), jn])
	var worst := 0.0
	for row: Array in _gap_rows:
		var gp := (xf2(row[0]) * (row[2] as Vector2)).distance_to(xf2(row[1]) * (row[3] as Vector2))
		if gp > worst:
			worst = gp
			last_worst_gap_joint = row[4]
	return worst


## THE TORN-BODY GUARD (note 219; Parker 11-28 at the altar's turning cross: "you get split and stuck. That's
## not good."): caught where a turning arm meets a still hub, one piece is pushed one way and its neighbour
## the other, and the joints (soft enough to stretch in a swing) are pulled metres apart, the pieces left
## wedged in a heap. Every tick the worst joint's stretch is read; past TORN_GAP for TORN_S running
## the climber is knocked out at once and pulled back together: each piece is put back on its joint from the
## chest out, keeping its own angle (a limited joint's turned back inside its stop), and the whole body moves
## at the chest's speed. Nobody is ever left in pieces. On where it's switched on (the Peak, from its zones).
const TORN_GAP := 0.5  # m: a joint this far open is torn (a hard swing or a strained grip opens one 0.35 m at most)
const TORN_S := 0.15  # s held open (longer than the Peak's crunch takes to call a squeeze of the head or body)
var torn_guard := false
var torn_hold := false  # set while something else is already timing a hit on this body (the Peak's crunch): it has first claim
var torn_count := 0  # how many times the guard has put this climber back together (probes read it)
var _torn_t := 0.0


func _tick_torn(dt: float) -> void:
	if not torn_guard or joints.is_empty():
		return
	if worst_joint_gap() < TORN_GAP:
		_torn_t = 0.0
		return
	if torn_hold:
		return  # (kept, not started over: the crunch's own call comes first)
	_torn_t += dt
	if _torn_t < TORN_S:
		return
	_torn_t = 0.0
	torn_count += 1
	if knockout_left <= 0.0:
		_impact_guard = 0.0
		knock_out()
	else:
		release_all()
		knockout_left = maxf(knockout_left, KNOCKOUT_DURATION * 0.5)
	mend_pose()


## Put every piece back on its joint, from the chest out (the torn-body guard; usable by anything that has
## to make a body whole again).
func mend_pose() -> void:
	var chest: RigidBody3D = bodies.get("chest")
	if chest == null:
		return
	var placed := {"chest": xf2(chest)}
	var queue: Array = ["chest"]
	while not queue.is_empty():
		var pn: String = queue.pop_front()
		for jn in Layout.JOINTS:
			var jd: Dictionary = Layout.JOINTS[jn]
			if jd.a != pn or placed.has(jd.b):
				continue
			var at: Vector2 = spawn_at + ((jd.at as Vector2) + Layout.shift(jn)) * body_scale
			var pa: Transform2D = placed[pn]
			var anchor := pa * _rest_local(jd.a, at)
			var th := angle_of(bodies[jd.b])
			if joints.has(jn):
				var j: Dictionary = joints[jn]
				var lo := float(j.lo)
				var hi := float(j.hi)
				if hi - lo < TAU:  # (a limb's free joint has no stop to keep inside)
					var rel := clampf(wrapf(th - pa.get_rotation(), -PI, PI), lo, hi)
					th = pa.get_rotation() + rel
			var lb := _rest_local(jd.b, at)
			placed[jd.b] = Transform2D(th, anchor - Vector2.from_angle(th) * lb.x - Vector2.from_angle(th + PI * 0.5) * lb.y)
			queue.append(jd.b)
	var v := chest.linear_velocity
	var p := PackedFloat32Array()
	p.resize(Layout.ORDER.size() * 3)
	var k := 0
	for pname in Layout.ORDER:
		var xf: Transform2D = placed.get(pname, xf2(bodies[pname]))
		p[k] = xf.origin.x
		p[k + 1] = xf.origin.y
		p[k + 2] = xf.get_rotation()
		k += 3
	apply_pose(p)
	for b: RigidBody3D in bodies.values():
		b.linear_velocity = v
		b.angular_velocity = Vector3.ZERO


## Largest overshoot past any joint limit (deg): the "do the limits hold" number.
func worst_limit_excess() -> float:
	var worst := 0.0
	for jn in joints:
		var j: Dictionary = joints[jn]
		var rel := wrapf(angle_of(j.b) - angle_of(j.a), -PI, PI)
		if jn.begins_with("wrist"):
			# THE DRAWN WRIST: a steered hand's stop is open on purpose, and a let-go
			# one's closes in from where it was; judge a wrist by its live window.
			if not j.stop_on:
				continue
			worst = maxf(worst, absf(rel) - float(j.win))
			continue
		worst = maxf(worst, maxf(rel - j.hi, j.lo - rel))
	return rad_to_deg(worst)


var _rest_xf := {}


func _rest_local(pname: String, at: Vector2) -> Vector2:
	if not _rest_xf.has(pname):
		_rest_xf[pname] = Transform2D(0.0, spawn_at + _piece_rest_centre(pname)).affine_inverse()
	return _rest_xf[pname] * at


func _piece_rest_centre(pname: String) -> Vector2:
	var shape: Array = Layout.PIECES[pname].shape
	if shape[0] == "capsule":
		return ((shape[1] + shape[2]) * 0.5 + Layout.shift(pname)) * body_scale
	return (shape[1] + Layout.shift(pname)) * body_scale


# Scene teardown can destroy a live climber without calling remove().
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for limb in limbs:
			if limb.grab.is_valid():
				PhysicsServer3D.free_rid(limb.grab)
			if (limb.live_joint as RID).is_valid():
				PhysicsServer3D.free_rid(limb.live_joint)
		for e in _carried.values():
			if (e.joint as RID).is_valid():
				PhysicsServer3D.free_rid(e.joint)
		_free_joints()
		# NO GHOSTS: the pieces live in the world, not under this node. A climber freed
		# any way but remove() (its game freed under it) takes its pieces with it, so
		# nothing is left standing in the world with a dead climber's name on it.
		for piece in bodies.values():
			if is_instance_valid(piece) and not (piece as Node).is_queued_for_deletion():
				(piece as Node).queue_free()
		if is_instance_valid(_grow_block):
			_grow_block.queue_free()


func remove() -> void:
	if is_instance_valid(_grow_block):
		_grow_block.queue_free()
	_grow_block = null
	for limb in remote_grip_targets.keys():set_remote_grip(limb,null,"")
	set_knockout_visual(false)
	removed = true
	release_all()
	_free_joints()
	_drop_all_carried()
	for b in bodies.values():
		b.queue_free()
	bodies.clear()
	_pieces.clear()
	queue_free()

## Incoming live grips on any segment of this limb, local or remotely simulated.
func _limb_has_incoming_grip(limb: Dictionary) -> bool:
	if held_by.is_empty() and incoming_grip_pieces.is_empty() and remote_pulls.is_empty():
		return false
	var names: Array = [limb.def.up, limb.def.lo, limb.def.end]
	for holder in held_by:
		if not is_instance_valid(holder): continue
		for grip in holder.limbs:
			if grip.grab_climber == self and grip.grab_piece in names: return true
	for key in incoming_grip_pieces:
		if incoming_grip_pieces[key] in names: return true
	for key in remote_pulls:
		if remote_pulls[key].get("piece", "") in names: return true
	return false

## Read-only feedback: zero encodes no live grip; 1..255 encodes its release progress.
func grip_strain_bytes() -> PackedByteArray:
	var out:=PackedByteArray([0,0,0,0])
	for i in mini(4,limbs.size()):
		var l: Dictionary=limbs[i]
		if not is_instance_valid(l.grab_climber) or l.grab_climber.state==State.FROZEN or not is_instance_valid(l.grab_other):continue
		var end: RigidBody3D=bodies[l.def.end]
		var gap: float=l.grab_other.to_global(l.contact_offset).distance_to(end.to_global(l.end_offset))
		var progress:=maxf(float(l.strain_time)/Feel.get_k("grapple_strain_limit"),gap/Feel.get_k("grapple_max_stretch"))
		out[i]=1+roundi(clampf(progress,0,1)*254)
	return out

func accept_grip_strain(data: PackedByteArray,seq: int) -> void:
	if data.size()!=4 or seq<=remote_strain_seq:return
	remote_strain_seq=seq;remote_strain=data.duplicate();remote_strain_at=Time.get_ticks_msec()/1000.0

func displayed_grip_strain() -> PackedByteArray:
	if state!=State.PUPPET:return grip_strain_bytes()
	if Time.get_ticks_msec()/1000.0-remote_strain_at>.35:return PackedByteArray([0,0,0,0])
	return remote_strain

## THE CARRIED LOAD (Parker 12-02, online: "a large amount of shaking back and forth, even with no inputs").
## Another machine's climber that hangs by a tie to one of my pieces follows it there, a moment late (the
## stream's delay), and what its body does to mine comes back later still. A light piece (a foot, a hand)
## answering the late weight of a whole body overshoots, is pulled back late, and overshoots further: the held
## foot whipped to and fro every half second, four times harder each time, until the grip tore
## (tests/grapple_shake_probe). So the piece carries the hanging climber's mass HERE, at once: a lump pinned
## to it, weighing what the climber weighs while it hangs, there for as long as the tie is tight. The late
## pull is then only the little that is left (_send_link).
## An entry is either that lump, or (follow) the spring joint of a piece of mine that follows a hand (_tick_follow).
var _carried := {}  # Vector2i(the other's climber id, its limb; -1 - my limb for one I caught) -> Dictionary
var incoming_grip_from := {}  # Vector2i(holder's id, its limb) -> its Climber here (a puppet)
var hold_out := {}  # the same key -> my word on that grip, for its machine (Game sends it; accept_hold there)
var _follow_block := {}  # the same key -> live_time until which I do not follow that hand again (a warp: apply_pose)


func _carry(key: Vector2i, piece: String, mass: float) -> void:
	_drop_carried(key)
	if state != State.LIVE or removed or mass <= 0.0 or not bodies.has(piece) or not is_instance_valid(_root):
		return
	var on: RigidBody3D = bodies[piece]
	var lump := RigidBody3D.new()
	lump.name = "carried_%d_%d_%d" % [climber_id, key.x, key.y]
	var col := CollisionShape3D.new()
	var ball := SphereShape3D.new()
	ball.radius = 0.05
	col.shape = ball
	lump.add_child(col)
	lump.mass = mass
	lump.gravity_scale = 0.0
	lump.can_sleep = false
	lump.axis_lock_linear_z = true
	lump.axis_lock_angular_x = true
	lump.axis_lock_angular_y = true
	lump.collision_layer = 0
	lump.collision_mask = 0
	_root.add_child(lump)
	lump.global_position = on.global_position
	lump.linear_velocity = on.linear_velocity
	sync_server(lump)
	var rid := PhysicsServer3D.joint_create()
	PhysicsServer3D.joint_make_pin(rid, on.get_rid(), Vector3.ZERO, lump.get_rid(), Vector3.ZERO)
	_carried[key] = {"body": lump, "joint": rid, "piece": piece, "follow": false}


func _drop_carried(key: Vector2i) -> void:
	if not _carried.has(key):
		return
	var e: Dictionary = _carried[key]
	_carried.erase(key)
	if (e.joint as RID).is_valid():
		PhysicsServer3D.free_rid(e.joint)
	if is_instance_valid(e.body):
		(e.body as Node).queue_free()


## One climber's mass is shared among the lumps of it I carry.
func _share_carried(other_id: int, mass: float) -> void:
	var lumps: Array = []
	for key: Vector2i in _carried:
		if key.x == other_id and is_instance_valid(_carried[key].body):
			lumps.append(_carried[key].body)
	for lump: RigidBody3D in lumps:
		lump.mass = maxf(0.1, mass / lumps.size())


## It weighs on my piece only while its climber hangs by the tie (the other machine says, with each pull).
func set_carried_hanging(key: Vector2i, hanging: bool) -> void:
	if not _carried.has(key):
		return
	var lump = _carried[key].body
	if is_instance_valid(lump):
		(lump as RigidBody3D).gravity_scale = Feel.climber_gravity(true) if hanging else 0.0


func _drop_all_carried() -> void:
	for key in _carried.keys():
		_drop_carried(key)
	hold_out.clear()


## Mirror only the gripping pair's collision exception on the receiving machine.
## The remote end must not push kinematically against its own spring contact.
func set_remote_grip(limb: int,target: Climber,piece: String) -> void:
	if limb<0 or limb>=limbs.size():return
	var end: RigidBody3D=bodies.get(limbs[limb].def.end)
	if end==null:return
	var old=remote_grip_targets.get(limb)
	var old_piece: String=remote_grip_pieces.get(limb,"")
	if old==target and old_piece==piece:return
	if is_instance_valid(old):
		old.incoming_grip_pieces.erase(Vector2i(climber_id,limb))
		old.incoming_grip_from.erase(Vector2i(climber_id,limb))
		old._follow_block.erase(Vector2i(climber_id,limb))
		old.hold_out.erase(Vector2i(climber_id,limb))
		old._drop_carried(Vector2i(climber_id,limb))
		old._share_carried(climber_id,total_mass*Feel.get_k("grapple_carried_mass"))
	if is_instance_valid(old) and old.bodies.has(old_piece):
		var body: RigidBody3D=old.bodies[old_piece]
		var held_locally: bool=limbs[limb].grab_other==body
		for grip in old.limbs:
			if grip.grab_other==end and old.bodies.get(grip.def.end)==body:held_locally=true
		if not held_locally:end.remove_collision_exception_with(body)
	_end_pass_through(remote_grip_extra.get(limb,[]))
	remote_grip_extra.erase(limb)
	remote_grip_targets.erase(limb);remote_grip_pieces.erase(limb)
	if is_instance_valid(target):
		remote_grip_targets[limb]=target;remote_grip_pieces[limb]=piece
		target.incoming_grip_pieces[Vector2i(climber_id,limb)]=piece
		target.incoming_grip_from[Vector2i(climber_id,limb)]=self  # (how it is held comes with its pulls: _tick_incoming)
		# (and my holding hand passes through it, as on the grip's own machine: attach)
		remote_grip_extra[limb]=_pass_through(end,target.bodies.get(piece),target)
		if target.bodies.has(piece):end.add_collision_exception_with(target.bodies[piece])
