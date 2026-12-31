class_name PeakThings
extends RefCounted
## The Peak's moving things: movers (bodies on a clock or a trigger), physics ropes, free
## bodies, the things that fall on a timer, the holds with behaviours (crumble, let go,
## get wet, kick), and the ones who tried (frozen climbers). Data: docs/peak/AUTHORING.md.

const ClimberScript := preload("res://climber/climber.gd")
const Layout := preload("res://climber/body_layout.gd")
const SEG_R := 0.065
## Per half-metre segment. Three times what they were (Parker 11-12: "the ropes need to be
## about 3x heavier": holding one, a climber could haul it anywhere and nearly fly).
## THE ROPES SWING WITH YOU (playtest note 20, Parker 11-12: "Make it so you can swing back
## and forth on them better. Right now they like launch you up weird but you can't get a
## good swing on them"). A rope is a string of half-metre pieces. Each weighs a fraction
## of the climber (22 kg), falls at the climber's own slow gravity so the two swing as one
## pendulum, and is barely braked. The old rope outweighed its climber six to one, fell
## three and a half times as fast and lost a quarter of its speed every second. What
## keeps a climber from hauling a light rope about and flying (Parker, earlier on 11-12,
## which is why these were once tripled) is in the climber: Feel rope_pull, and a pull
## paid by its own hands (Climber._tick_joints). tests/peak_rope_bench.tscn has the numbers.
const ROPE_MASS := {"rope": 0.3, "chain": 0.5, "vine": 0.3, "cable": 0.5, "banner": 0.25, "thread": 0.5}
const PLANK_MASS := 7.2  # a bridge's planks are stood on, not swung on: as they were
const ROPE_DAMP := 0.03
const ROPE_SPIN_DAMP := 0.15
const ROPE_REACH := 0.2  # m: a free hand or foot this near a rope's line is touching it, and takes it
## THE TETHER (playtest three, notes 149 and 165). ROPE_BRAKE: the most speed AWAY from the rope's
## top that is taken off a tick, as a slowing (m/s2): hanging and swinging it is all of it, at once;
## a fall caught on a rope is stopped in a few ticks, not in one. ROPE_CREEP: how fast what has
## gone past the rope's length is brought back (m/s): moved, never thrown.
const ROPE_BRAKE := 150.0
## NOTHING THROWS: hanging by ropes alone, the body goes TOWARD the rope's top at a climbing pace at
## most (ROPE_RISE, m/s), and at ROPE_RISE_SLACK once its middle is within ROPE_RISE_ROOM of its
## highest grip (a rope cannot push: a body that rises past its grip was thrown). Across the rope,
## the swing, it goes as fast as it likes.
const ROPE_RISE := 1.5
const ROPE_RISE_SLACK := 0.4
const ROPE_RISE_ROOM := 0.5
static var rope_tether := true  # (the rope bench's "--no-tether": the ropes as they were, to measure against)
const ROPE_CREEP := 1.2
const ROPE_TONE := {"rope": "#C9A36A", "chain": "#B5532A", "vine": "#7FA04A", "cable": "#B9B2A6", "banner": "#C9A36A",
	"thread": "#C3A6EE"}  # (thread: the crystal cave's grown threads of lilac crystal, page 3.3; a chain's weight)
const BOARD_S := 0.7  # in the cart this long and it rolls
## joints in parent-before-child order, with every piece that hangs off each one
const POSE_TREE := [
	["neck", ["head"]],
	["spine_hi", ["navel", "pelvis", "leg_l_up", "leg_l_lo", "foot_l", "leg_r_up", "leg_r_lo", "foot_r"]],
	["spine_lo", ["pelvis", "leg_l_up", "leg_l_lo", "foot_l", "leg_r_up", "leg_r_lo", "foot_r"]],
	["shoulder_l", ["arm_l_up", "arm_l_lo", "hand_l"]], ["elbow_l", ["arm_l_lo", "hand_l"]], ["wrist_l", ["hand_l"]],
	["shoulder_r", ["arm_r_up", "arm_r_lo", "hand_r"]], ["elbow_r", ["arm_r_lo", "hand_r"]], ["wrist_r", ["hand_r"]],
	["hip_l", ["leg_l_up", "leg_l_lo", "foot_l"]], ["knee_l", ["leg_l_lo", "foot_l"]], ["ankle_l", ["foot_l"]],
	["hip_r", ["leg_r_up", "leg_r_lo", "foot_r"]], ["knee_r", ["leg_r_lo", "foot_r"]], ["ankle_r", ["foot_r"]],
]
## Statue poses: joint turns in degrees (counter-clockwise) from the T-pose (arms straight out).
const POSES := {
	"stand": {"shoulder_l": 80, "shoulder_r": -80},
	"reach": {"shoulder_l": -85, "shoulder_r": -70, "elbow_r": -20, "knee_l": 15, "hip_l": -10},
	"hang": {"shoulder_l": -88, "shoulder_r": 88},
	"sit": {"shoulder_l": 70, "shoulder_r": -70, "elbow_l": -30, "elbow_r": 30, "hip_l": 85, "hip_r": 85, "knee_l": -85, "knee_r": -85, "neck": -15},
	"star": {"shoulder_l": -35, "shoulder_r": 35, "hip_l": -38, "hip_r": 38},
	"cling": {"shoulder_l": -70, "shoulder_r": 60, "elbow_l": -35, "elbow_r": 50, "hip_l": -60, "knee_l": 95, "hip_r": 20},
	"fall": {"shoulder_l": -40, "shoulder_r": 115, "elbow_r": 40, "hip_l": -55, "knee_l": 70, "hip_r": 30, "knee_r": -40, "neck": 20},
	"bridge": {"shoulder_l": -88, "shoulder_r": 88, "hip_l": 0, "hip_r": 0},
	# (note 222, Parker 12-05: the mine's sitting skeleton "fix his pose": slumped against the wall, knees drawn up,
	# head hung, one arm across the knees, the other loose at his side)
	"slump": {"shoulder_l": 75, "elbow_l": 20, "shoulder_r": -75, "elbow_r": 85, "hip_l": 150, "hip_r": 145,
		"knee_l": -150, "knee_r": -150, "neck": -35, "wrist_r": -45},
}

var peak: Peak
var movers := {}  # id -> Dictionary
var ropes: Array = []
var _bob_ropes: Array = []  # (the code review, 12-17: indexes into `ropes`, so a tick walks the few with a weight or a bell, not all)
var _bell_ropes: Array = []
var _winch_movers: Array = []
var _leaf_ok := true  # (the vine leaf's model is there; once missing, not looked for again)
var bodies := {}  # id -> {rb, last_angle, turned, area}
var holds: Array = []  # Dictionary per hold with a behaviour
var spawners: Array = []
var boards: Array = []  # the boards a rock fall leaves by: {def, area, pts, pivot, reach}
var statues: Array = []
var _anchors := {}  # area id -> StaticBody3D the joints tie to
var _rock := {}  # area id -> [[Rect2, outline], ...]: every solid of the area ("is this point inside rock?")
var _grip_on := {}  # limb index -> the timed hold it's on
var _grip_t := {}
var _grip_warned := {}
var _last_grab := {}  # limb index -> what it held last tick (new grabs: kicks, creaks)
var _ko_wait := 0.0


# Server-created joints outlive their bodies. Keep them while the course sleeps,
# and release the surviving hinges, rope pins and grip pins with the course.
var _owned_joints := {}

func _new_joint() -> RID:
	var joint := PhysicsServer3D.joint_create()
	_owned_joints[joint] = true
	return joint


func _release_joint(joint: RID) -> void:
	if _owned_joints.erase(joint):
		PhysicsServer3D.free_rid(joint)


func release_joints() -> void:
	for joint: RID in _owned_joints:
		PhysicsServer3D.free_rid(joint)
	_owned_joints.clear()


func _init(p: Peak) -> void:
	peak = p


# ================================================================ build

func build_area(a: Dictionary, root: Node3D) -> void:
	var anchor := StaticBody3D.new()
	anchor.collision_layer = 0
	anchor.collision_mask = 0
	root.add_child(anchor)
	Climber.sync_server(anchor)
	_anchors[a.id] = anchor
	var rock: Array = []
	for s in a.get("solids", []):
		if bool(s.get("ghost", false)):
			continue
		var outline: PackedVector2Array = peak._pts(s.pts)
		var box := Rect2(outline[0], Vector2.ZERO)
		for p in outline:
			box = box.expand(p)
		rock.append([box, outline])
	_rock[str(a.id)] = rock
	for m in a.get("movers", []):
		_build_mover(a, m, root)
	for b in a.get("bodies", []):
		_build_body(a, b, root)
	for r in a.get("ropes", []):
		_build_rope(a, r, root)
	for s in a.get("spawners", []):
		spawners.append({"def": s, "area": str(a.id), "root": root, "n": -1, "live": [], "warned": -1})
	for l in a.get("levers", []):
		_build_lever(a, l, root)
	for b in a.get("boards", []):
		_build_board(a, b, root)
	for s in a.get("statues", []):
		_build_statue(a, s, root)
	for cr in a.get("critters", []):
		_build_critter(a, cr, root)
	for dd in a.get("discs", []):
		_build_disc(a, dd, root)


func add_hold(body: CollisionObject3D, def: Dictionary, vis: Node3D, col: Color, slick: Color, a: Dictionary) -> void:
	var h := {"body": body, "def": def, "vis": vis, "col": col, "slick": slick, "area": str(a.id),
		"type": str(def.type), "break_at": -1.0, "back_at": -1.0, "wet": false, "layer": body.collision_layer}
	if body.has_meta("peak_cracks"):
		h["cracks"] = body.get_meta("peak_cracks")  # the cracks that spread once it is touched
	h["kind"] = str(body.get_meta("peak_kind", ""))
	h["skin"] = str(body.get_meta("peak_skin", ""))  # (its break pieces are found by it: CHUNK_BY_SKIN)
	body.set_meta("peak_hold", h)
	holds.append(h)


## matte: its slick shapes drawn matte in their kind's own tone, not the slick sheen (a mover's `look: "matte"`: the
## lock's flap at the chamber's head, seen from below, read as a bright lit panel under the lanterns: q32).
func _shapes_mesh(a: Dictionary, shapes: Array, matte := false) -> MeshInstance3D:
	var mb := PeakMesh.new()
	var ms := {}  # slick kind -> PeakMesh
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for sh in shapes:
		var kind := str(sh.kind)
		var pts: PackedVector2Array = peak._pts(sh.pts)
		if not peak.kind_grips(kind) and not matte:
			var cls := Peak.slick_class(kind)
			if not ms.has(cls):
				ms[cls] = PeakMesh.new()
			(ms[cls] as PeakMesh).prism(pts, -Peak.HALF * 0.85, Peak.HALF * 0.85, Vector2.ZERO, Vector2.ZERO)
			continue
		var c: Color = peak.kind_color(a, kind)
		mb.prism(pts, -Peak.HALF * 0.85, Peak.HALF * 0.85, AtlasPalette.matte_uv(c), AtlasPalette.matte_uv(peak.tone(a, "edge")))
		PeakDress.dress(mb, pts, Peak.HALF * 0.85 + 0.007, kind, c, rng)
	var mi := MeshInstance3D.new()
	if not mb.empty():
		mi.mesh = mb.commit()
		mi.material_override = CelPass.one()
	for cls: String in ms:
		var wet := MeshInstance3D.new()
		wet.mesh = (ms[cls] as PeakMesh).commit()
		wet.material_override = Peak.slick_material(cls)
		mi.add_child(wet)
	return mi


func _build_mover(a: Dictionary, def: Dictionary, root: Node3D) -> void:
	var home := Peak.v2(def.at)
	var grip_shapes: Array = []
	var slick_shapes: Array = []
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for sh in def.shapes:
		if peak.kind_grips(str(sh.kind)):
			grip_shapes.append(sh)
		else:
			slick_shapes.append(sh)
		for p in sh.pts:
			lo = lo.min(Peak.v2(p))
			hi = hi.max(Peak.v2(p))
	var nodes: Array = []
	for group in [grip_shapes, slick_shapes]:
		if group.is_empty():
			continue
		var ab := AnimatableBody3D.new()
		ab.sync_to_physics = false
		ab.collision_layer = Climber.LAYER_WORLD
		ab.collision_mask = 0
		var pm := PhysicsMaterial.new()
		pm.friction = 1.0 if group == grip_shapes else 0.02
		ab.physics_material_override = pm
		if group == slick_shapes:
			ab.set_meta("no_weld", true)
		for sh in group:
			peak._add_shapes(ab, peak._pts(sh.pts), -Peak.HALF, Peak.HALF)
		ab.position = Vector3(home.x, home.y, 0)
		root.add_child(ab)
		Climber.sync_server(ab)
		if def.has("tag"):
			ab.set_meta("peak_tag", str(def.tag))
			peak.zones.tag(str(def.tag), ab)
		nodes.append(ab)
	if nodes.is_empty():
		return
	# A ROLLING GEAR'S TEETH (Parker 11-28; peaklib roller()): each its own body with its own drawn piece, so each
	# can sink into the disc and come out again on its own (_tick_teeth).
	var teeth: Array = []
	for tdef in def.get("teeth", []):
		var tb := AnimatableBody3D.new()
		tb.sync_to_physics = false
		tb.collision_layer = Climber.LAYER_WORLD
		tb.collision_mask = 0
		var tpm := PhysicsMaterial.new()
		tpm.friction = 1.0
		tb.physics_material_override = tpm
		peak._add_shapes(tb, peak._pts(tdef.pts), -Peak.HALF, Peak.HALF)
		tb.position = Vector3(home.x, home.y, 0)
		root.add_child(tb)
		Climber.sync_server(tb)
		var ta := deg_to_rad(float(tdef.a))
		# Its look: the gear's own tooth model once it has landed (origin the tooth's middle, +y out from the
		# hub), set on the tooth's place and turned to point out; till then its shape, plain.
		# (12-16: a tooth's own `model` first, a5's three cog carvings; `tooth_model` may be a list, dealt round the gear)
		var tmesh: Node3D = Peak.kit(str(tdef.model)) if (tdef as Dictionary).has("model") else null
		if tmesh == null and def.has("tooth_model"):
			var deal: Array = def.tooth_model if def.tooth_model is Array else [def.tooth_model]
			tmesh = Peak.kit(str(deal[teeth.size() % deal.size()]))
		if tmesh != null:
			var mid := Vector2.ZERO
			for p in tdef.pts:
				mid += Peak.v2(p)
			mid /= float((tdef.pts as Array).size())
			tmesh.transform = Transform3D(Basis(Vector3.BACK, ta - PI / 2.0), Vector3(mid.x, mid.y, 0.0))
		else:
			tmesh = _shapes_mesh(a, [tdef])
		tb.add_child(tmesh)
		teeth.append({"node": tb, "mesh": tmesh, "base": tmesh.position, "a": ta, "h": float(tdef.h),
			"dir": Vector3(cos(ta), sin(ta), 0.0), "ext": 1.0 if sin(ta) > TOOTH_UP else 0.0, "solid": true})
		nodes.append(tb)
	var vis: Node3D = Peak.kit(str(def.model)) if def.has("model") else null
	if vis == null:
		vis = _shapes_mesh(a, def.shapes, str(def.get("look", "")) == "matte")
		if bool(def.get("hidden", false)):
			vis.visible = false  # (felt, not seen: the summit door's collider, note 274: its leaves are drawn apart)
	elif def.has("model_scale"):
		vis.scale = Vector3.ONE * float(def.model_scale)
	elif bool(def.get("model_flip", false)):
		vis.scale.x = -1.0
	if def.has("model") and def.has("model_at"):
		# Where the model's own zero sits against the collision's (the ore bucket's is its
		# middle; its collision's is its floor).
		var off := Peak.v2(def.model_at)
		# (a third number sets the model back from the play plane: the mask's jaw stood a
		# metre in front of whoever rode it)
		vis.position = Vector3(off.x, off.y, float(def.model_at[2]) if (def.model_at as Array).size() > 2 else 0.0)
	(nodes[0] as Node3D).add_child(vis)
	if def.has("model") and def.has("drawn"):
		# WHAT CAN BE TOUCHED IS DRAWN (note 77): shapes the model lacks, as plain pieces.
		var extra: Array = []
		for k in def.drawn:
			if int(k) < (def.shapes as Array).size():
				extra.append(def.shapes[int(k)])
		if not extra.is_empty():
			(nodes[0] as Node3D).add_child(_shapes_mesh(a, extra))
	var mo: Dictionary = def.motion
	var m := {"id": str(def.id), "def": def, "area": str(a.id), "home": home, "nodes": nodes, "vis": vis, "mo": mo, "type": str(mo.type),
		"offset": Vector2.ZERO, "angle": 0.0, "lo": lo, "hi": hi, "run": false, "dist": 0.0, "v": 0.0, "arrived": -1.0,
		"board_t": 0.0, "tip_t": -1.0, "prog": 0.0, "prev": home, "speed": 0.0, "active": true}
	if def.get("model") == "aguas_turbine":
		var stand := Peak.kit("aguas_trestle")
		stand.position = Vector3(home.x, home.y, -0.8)
		root.add_child(stand)
		m.mount = stand
		m.beads = peak.zones.make_beads(root, 4)
	if def.get("model") == "riscos_condor":
		m.wings = []
		for side in [-1.0, 1.0]:
			var wing := Peak.kit("riscos_wing")
			wing.position = Vector3(side * 0.22, 0.42, -0.05)
			wing.rotation.y = PI if side < 0 else 0.0
			vis.add_child(wing)
			m.wings.append(wing)
	if not teeth.is_empty():
		m["teeth"] = teeth
	if vis != null and str(def.get("model", "")) == "bellows_forja":
		var sole := vis.find_child("bellows_forja_base", true, false) as Node3D
		var leather := vis.find_child("bellows_forja_pleats", true, false) as Node3D
		if sole != null and leather != null:
			_bellows.append([m, sole, leather, sole.position, leather.position])
	if def.has("string"):
		# A KITE'S STRING (a10_dress 6e): a dark thread from the kite's back to its reel behind, drawn
		# each frame as the kite flies; never solid.
		var cord := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.018
		cm.bottom_radius = 0.018
		cm.height = 1.0
		cm.radial_segments = 6
		cord.mesh = cm
		cord.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		CelPass.paint(cord, Color("#2A2622"))
		(nodes[0] as Node3D).get_parent().add_child(cord)
		strings.append([m, cord, Vector3(float(def.string[0]), float(def.string[1]), float(def.string[2]))])
	if m.type == "path":
		var pts := PackedVector2Array()
		for p in mo.pts:
			pts.append(Peak.v2(p))
		if str(mo.get("mode", "loop")) == "loop":
			pts.append(pts[0])
		var cum := PackedFloat32Array([0.0])
		for i in range(1, pts.size()):
			cum.append(cum[i - 1] + pts[i - 1].distance_to(pts[i]))
		m["pts"] = pts
		m["cum"] = cum
		if mo.has("hop"):
			# where on the road it leaves it: the path's point at the crest's x
			var hx := float((mo.hop as Dictionary).x)
			for i in pts.size():
				if absf(pts[i].x - hx) < 0.01:
					m["hop_d"] = cum[i]
	if def.has("hold"):
		add_hold(nodes[0], def.hold, vis, Color.WHITE, peak.tone(a, "slick"), a)
	if def.has("winch"):
		_build_winch(m, a)
		if m.has("w_arm"):
			_winch_movers.append(m)
	if (def.motion as Dictionary).has("chock"):
		_build_chock(m, def.motion.chock, root)
	movers[m.id] = m
	for node: Node in nodes:
		_mover_of[node.get_instance_id()] = m
	if def.has("walker") and m.type == "path":
		_build_walker(m)


func _build_body(a: Dictionary, def: Dictionary, root: Node3D) -> void:
	var at := Peak.v2(def.at)
	var rb := RigidBody3D.new()
	rb.mass = float(def.mass)
	rb.collision_layer = Climber.LAYER_WORLD
	rb.collision_mask = Climber.LAYER_WORLD
	rb.axis_lock_linear_z = true
	rb.axis_lock_angular_x = true
	rb.axis_lock_angular_y = true
	rb.angular_damp = float(def.get("damp", 0.4))
	rb.linear_damp = 0.1
	rb.can_sleep = false
	var grips := false
	for sh in def.shapes:
		peak._add_shapes(rb, peak._pts(sh.pts), -Peak.HALF * 0.8, Peak.HALF * 0.8)
		grips = grips or peak.kind_grips(str(sh.kind))
	if not grips:
		rb.set_meta("no_weld", true)
	rb.position = Vector3(at.x, at.y, 0)
	root.add_child(rb)
	Climber.sync_server(rb)
	var vis: Node3D = Peak.kit(str(def.model)) if def.has("model") else null
	if vis == null:
		vis = _shapes_mesh(a, def.shapes)
	rb.add_child(vis)
	if def.has("hinge"):
		var h := Peak.v2(def.hinge)
		var rid := _new_joint()
		var anchor: StaticBody3D = _anchors[a.id]
		PhysicsServer3D.joint_make_hinge(rid, rb.get_rid(), Transform3D(Basis(), Vector3(h.x - at.x, h.y - at.y, 0)), anchor.get_rid(), Transform3D(Basis(), Vector3(h.x, h.y, 0)))
		if def.has("limits"):
			Climber.set_hinge_limits(rid, float(def.limits[0]), float(def.limits[1]))
		rb.set_meta("peak_joint", rid)
	if def.has("tag"):
		rb.set_meta("peak_tag", str(def.tag))
		peak.zones.tag(str(def.tag), rb)
	bodies[str(def.id)] = {"rb": rb, "last": 0.0, "turned": 0.0, "area": str(a.id), "home": rb.transform, "def": def}


## A ROPE OF LAID HEMP (a rope's `look: "hemp"`; the reviewer's q28, La Cortina's rope read as a thin pole): each piece a
## round strand 11 cm across in the held honey, three darker twist bands slanting round it (one every 17 cm on a
## 0.5 m piece), and at its foot a whipping of twine and a short frayed tuft. The drawing only: the piece's body,
## its length and its grip are a rope's as ever.
const HEMP := Color("#C9903F")
const HEMP_TWIST := Color("#AB7221")  # (30 levels under the strand: #8C5F27 read as a hazard stripe at true size, q29)


func _hemp_piece(mi: MeshInstance3D, rb: RigidBody3D, seg_len: float, last: bool) -> void:
	var cm := CylinderMesh.new()
	cm.top_radius = 0.055
	cm.bottom_radius = 0.055
	cm.height = seg_len + 0.02
	cm.radial_segments = 10
	cm.rings = 1
	mi.mesh = cm
	CelPass.paint(mi, HEMP)
	for k in 3:
		var band := MeshInstance3D.new()
		var bm := CylinderMesh.new()
		bm.top_radius = 0.06
		bm.bottom_radius = 0.06
		bm.height = 0.025
		bm.radial_segments = 10
		bm.rings = 1
		band.mesh = bm
		band.position = Vector3(0, -seg_len * 0.5 + (k + 0.5) * seg_len / 3.0, 0)
		band.rotation.z = 0.38  # (slanted: the lay's spiral, seen from the front)
		CelPass.paint(band, HEMP_TWIST)
		rb.add_child(band)
	if last:
		var whip := MeshInstance3D.new()
		var wm := CylinderMesh.new()
		wm.top_radius = 0.062
		wm.bottom_radius = 0.062
		wm.height = 0.07
		wm.radial_segments = 10
		wm.rings = 1
		whip.mesh = wm
		whip.position = Vector3(0, -seg_len * 0.5 + 0.09, 0)
		CelPass.paint(whip, HEMP_TWIST)
		rb.add_child(whip)
		for f: float in [-0.5, -0.2, 0.15, 0.45]:
			var strand := LuchaKit.box(Vector3(0.018, 0.13, 0.018), HEMP, Vector3.ZERO)
			strand.rotation.z = f
			strand.position = Vector3(sin(f) * 0.06, -seg_len * 0.5 - 0.055, 0)
			rb.add_child(strand)


## A VINE THAT READS AS A VINE (a rope's `look: "vine"`; note 198, the scene review r3 and r4: the garden's school
## vines read as straight gold cane poles, then, knotted, as lime bamboo). Each piece is two strands twisted round
## each other in a slow helix (one turn in VINE_PITCH), one in the stem's tone and one in the twist's, their width
## wobbling along the rope (two slow waves, from the rope's own seed: no two vines alike, no even beat anywhere);
## a few small dark leaves at uneven spacing, some single and some in pairs, to either side; and one or two short
## curled tendrils, big enough to read. Matte. The colours are warm and dry (held, so pale) as the garden's light
## shows them, not as their raw values: there (measured off the r4 frame, the leaves' #B4C47E seen as about
## (203, 254, 100)) red comes out about x1.2, green x1.3 and blue x0.85, and the first try's #D6D09A burned to
## lime-yellow (255, 255, 139). So the stem is a redder straw than it looks raw, which the light brings to a tan
## straw of about (238, 211, 118), and the twist to about (202, 172, 94). The drawing only: the piece's body, its
## length and its grip are a rope's as ever.
const VINE_STEM := Color("#C6A28A")
const VINE_TWIST := Color("#A8846E")
const VINE_LEAF := Color("#5E7A3E")
const VINE_PITCH := 0.62  # m: one turn of the two strands round each other
const VINE_STRAND := 0.032  # m: a strand's radius, before its wobble
const VINE_OFF := 0.024  # m: each strand's middle from the vine's


## The vine's own plan, from its seed: {wobble phases, leaves [[distance from the top, side, pair?, tilt]],
## tendrils [[distance, side]], helix phase}.
static func _vine_plan(rid: String, n: int, seg_len: float) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(rid) & 0x7fffffff
	var total := float(n) * seg_len
	var leaves: Array = []
	var d := rng.randf_range(0.15, 0.9)
	while d < total - 0.15:
		leaves.append([d, -1.0 if rng.randf() < 0.5 else 1.0, rng.randf() < 0.4, rng.randf_range(-0.35, 0.35)])
		d += rng.randf_range(0.35, 1.5)  # (uneven: from a hand's width to a body's length apart)
	var tendrils: Array = []
	var nt := 1 if total < 3.5 else 2
	for k in nt:
		tendrils.append([rng.randf_range(0.2, 0.85) * total if nt == 1 else rng.randf_range(0.15 + 0.45 * k, 0.5 + 0.45 * k) * total,
			-1.0 if rng.randf() < 0.5 else 1.0])
	return {"w1": rng.randf_range(0.0, TAU), "w2": rng.randf_range(0.0, TAU), "f1": rng.randf_range(1.6, 2.6),
		"f2": rng.randf_range(4.1, 6.3), "turn": rng.randf_range(0.0, TAU), "leaves": leaves, "tendrils": tendrils}


static func _vine_wobble(plan: Dictionary, dist: float) -> float:
	return 1.0 + 0.22 * sin(dist * float(plan.f1) + float(plan.w1)) + 0.12 * sin(dist * float(plan.f2) + float(plan.w2))


## One strand of a piece: a six-sided tube round a helix, from the piece's top (local +y) to its foot.
static func _vine_strand(plan: Dictionary, i: int, seg_len: float, phase: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 8
	var sides := 6
	var ext := 0.015  # (each piece laps a little into the next)
	var pts: Array = []
	for k in rings + 1:
		var f := float(k) / float(rings)
		var y := (seg_len * 0.5 + ext) - f * (seg_len + 2.0 * ext)
		var dist := float(i) * seg_len + (seg_len * 0.5 - y)
		var a := dist * TAU / VINE_PITCH + float(plan.turn) + phase
		var w := _vine_wobble(plan, dist)
		var c := Vector3(cos(a) * VINE_OFF * w, y, sin(a) * VINE_OFF * w)
		var ring: Array = []
		for sdx in sides:
			var b := TAU * float(sdx) / float(sides)
			ring.append(c + Vector3(cos(b), 0.0, sin(b)) * VINE_STRAND * w)
		pts.append(ring)
	for k in rings:
		for sdx in sides:
			var a0: Vector3 = pts[k][sdx]
			var a1: Vector3 = pts[k][(sdx + 1) % sides]
			var b0: Vector3 = pts[k + 1][sdx]
			var b1: Vector3 = pts[k + 1][(sdx + 1) % sides]
			for v: Vector3 in [a0, b0, a1, a1, b0, b1]:
				st.add_vertex(v)
	st.generate_normals()
	return st.commit()


func _vine_piece(mi: MeshInstance3D, rb: RigidBody3D, seg_len: float, i: int, plan: Dictionary) -> void:
	mi.mesh = _vine_strand(plan, i, seg_len, 0.0)
	CelPass.paint(mi, VINE_STEM)
	var twist := MeshInstance3D.new()
	twist.mesh = _vine_strand(plan, i, seg_len, PI)
	CelPass.paint(twist, VINE_TWIST)
	rb.add_child(twist)
	var top := float(i) * seg_len
	for lf: Array in plan.leaves:
		var along := float(lf[0]) - top
		if along < 0.0 or along >= seg_len:
			continue
		var y := seg_len * 0.5 - along
		var r := (VINE_OFF + VINE_STRAND) * _vine_wobble(plan, float(lf[0]))
		var sides: Array = [float(lf[1])]
		if bool(lf[2]):
			sides.append(-float(lf[1]))
		for k in sides.size():
			rb.add_child(_vine_leaf(float(sides[k]), r, y - 0.05 * k, float(lf[3]) + 0.2 * k, 1.0 - 0.18 * k))
	for td: Array in plan.tendrils:
		var along2 := float(td[0]) - top
		if along2 < 0.0 or along2 >= seg_len:
			continue
		rb.add_child(_vine_tendril(float(td[1]), (VINE_OFF + VINE_STRAND) * _vine_wobble(plan, float(td[0])), seg_len * 0.5 - along2))


## A small leaf: a pointed blade 0.22 m long and 0.1 across, out to `side` and a little down, matte dark green.
func _vine_leaf(side: float, r: float, y: float, tilt: float, size: float) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = Vector3(side * r, y, 0.03)
	pivot.rotation.z = side * (-0.9 + tilt)  # (out and drooping)
	var blade := Node3D.new()
	blade.scale = Vector3(1.0, 0.42, 1.0)
	blade.position = Vector3(side * 0.11 * size, 0.0, 0.0)
	var box := LuchaKit.box(Vector3(0.155 * size, 0.155 * size, 0.014), VINE_LEAF, Vector3.ZERO)
	box.rotation.z = PI * 0.25  # (a square turned on its corner and squashed: a pointed leaf)
	blade.add_child(box)
	pivot.add_child(blade)
	return pivot


## A short curled tendril: seven little links along a tightening spiral, about 0.3 m of it, out to `side`.
func _vine_tendril(side: float, r: float, y: float) -> Node3D:
	var root := Node3D.new()
	root.position = Vector3(side * r, y, 0.035)
	var p := Vector2.ZERO
	var ang := -0.35  # (out and a little down, then curling up and back)
	for k in 7:
		var ln := 0.055 - 0.004 * k
		var link := LuchaKit.box(Vector3(ln + 0.01, 0.022, 0.022), VINE_LEAF.lightened(0.12), Vector3.ZERO)
		var mid := p + Vector2(cos(ang), sin(ang)) * ln * 0.5
		link.position = Vector3(side * mid.x, mid.y, 0.0)
		link.rotation.z = ang if side > 0.0 else PI - ang
		root.add_child(link)
		p += Vector2(cos(ang), sin(ang)) * ln
		ang += 0.62 + 0.06 * k
	return root


func _build_rope(a: Dictionary, def: Dictionary, root: Node3D) -> void:
	var top := Peak.v2(def.at)
	var kind := str(def.kind)
	var seg := float(def.seg)
	var length := float(def.len)
	var both := def.has("to")
	var end := Peak.v2(def.to) if both else top + Vector2(0, -length)
	var n := maxi(2, int(ceil(length * (float(def.get("slack", 1.0)) if both else 1.0) / seg)))
	var planks := both and int(def.get("planks", 0)) > 0
	var col := Color(str(ROPE_TONE.get(kind, "#C9A36A")))
	if kind == "vine":
		col = peak.tone(a, "root")
	var segs: Array = []
	var prev: PhysicsBody3D = _anchors[a.id]
	var prev_local := Vector3(top.x, top.y, 0)
	if def.has("anchor") and movers.has(str(def.anchor)):
		var mv: Dictionary = movers[str(def.anchor)]
		prev = mv.nodes[0]
		prev_local = Vector3(top.x - (mv.home as Vector2).x, top.y - (mv.home as Vector2).y, 0)
	var hang_body: PhysicsBody3D = prev  # what the rope's top is pinned to, and where on it (THE TETHER)
	var hang_local := prev_local
	var joints: Array = []
	var dir := (end - top).normalized() if both else Vector2(0, -1)
	var step := (end - top) / float(n) if both else Vector2(0, -seg)
	var seg_len := step.length()
	# (note 234, Parker 12-05: "These vines look better than the old vines, replace the old vines with these better
	# ones": every vine wears 4.8's look unless its def asks for another)
	var vine_look := str(def.get("look", "vine" if str(def.kind) == "vine" else ""))
	var vine_plan: Dictionary = _vine_plan(str(def.id), n, seg_len) if vine_look == "vine" else {}
	for i in n:
		var rb := RigidBody3D.new()
		rb.mass = PLANK_MASS if planks else float(ROPE_MASS.get(kind, 0.3))
		rb.collision_layer = Climber.LAYER_WORLD
		rb.collision_mask = 0
		rb.axis_lock_linear_z = true
		rb.axis_lock_angular_x = true
		rb.axis_lock_angular_y = true
		rb.linear_damp = 0.25 if planks else ROPE_DAMP
		rb.angular_damp = 1.2 if planks else ROPE_SPIN_DAMP
		if not planks:
			rb.gravity_scale = Feel.climber_gravity(true)
		rb.can_sleep = false
		var cs := CollisionShape3D.new()
		var mi := MeshInstance3D.new()
		var plank_vis: Node3D = null
		if planks:
			var bx := BoxShape3D.new()
			bx.size = Vector3(0.12, maxf(0.1, seg_len - 0.06), 1.0)
			cs.shape = bx
			# A bridge's planks can wear a model (page 4.8: shelf-fungus treads), its length
			# along the rope: the model's own x is laid along the plank's y.
			plank_vis = Peak.kit(str(def.plank_model)) if def.has("plank_model") else null
			if plank_vis != null:
				plank_vis.rotation.z = PI * 0.5
			else:
				var bm := BoxMesh.new()
				bm.size = Vector3(0.1, maxf(0.1, seg_len - 0.08), 0.9)
				mi.mesh = bm
				CelPass.paint(mi, Color("#B07A32"))
		else:
			var cap := CapsuleShape3D.new()
			cap.radius = SEG_R
			cap.height = seg_len + SEG_R * 2.0
			cs.shape = cap
			if str(def.get("look", "")) == "hemp":
				_hemp_piece(mi, rb, seg_len, i == n - 1)
			elif not vine_plan.is_empty():
				_vine_piece(mi, rb, seg_len, i, vine_plan)
			elif kind == "chain" and not def.has("ladder"):
				# A CHAIN OF LINKS (the reviewer's w1 at 2.6, 11-20: "two thin red hanging lines ... as thin as a drawn
				# line. Give them visible links and some weight"): each piece one forged link, turned face on and edge
				# on by turns, as a chain hangs: face on an open oval of four bars, edge on one bar reaching into its
				# neighbours. The held iron's colour (ROPE_TONE), chunky enough to read at the game's distance.
				mi.visible = false
				var lh := seg_len + 0.06  # (each link laps a little into the next)
				if i % 2 == 0:
					var lw := 0.24
					var bar := 0.055
					for sx in [-(lw - bar) * 0.5, (lw - bar) * 0.5]:
						rb.add_child(LuchaKit.box(Vector3(bar, lh - bar, bar), col, Vector3(sx, 0.0, 0.0)))
					for sy in [-(lh - bar) * 0.5, (lh - bar) * 0.5]:
						rb.add_child(LuchaKit.box(Vector3(lw, bar, bar), col, Vector3(0.0, sy, 0.0)))
				else:
					rb.add_child(LuchaKit.box(Vector3(0.07, lh + 0.1, 0.16), col, Vector3.ZERO))
			else:
				var bm := BoxMesh.new()
				var wide := 0.085
				bm.size = Vector3(wide, seg_len + 0.02, wide)
				mi.mesh = bm
				CelPass.paint(mi, col)
			if def.has("ladder"):
				# Two continuous ropes remain even across the missing treads.
				mi.visible = false
				var missing := (def.ladder.get("missing", []) as Array).has(float(i))
				var tread := Peak.kit("riscos_frayed" if missing else "riscos_tread")
				# The severed decks hang edge-on, with the two cables running in depth.
				tread.rotation.y = PI * 0.5 if def.id == "bridge_w" else -PI * 0.5
				tread.scale = Vector3(1.55, (seg_len + 0.07) / 0.56, 1.0)
				rb.add_child(tread)
		rb.add_child(cs)
		rb.add_child(plank_vis if plank_vis != null else mi)
		if planks and bool(def.get("cords", false)):
			# the bridge's two white mycelium cords, along every tread (page 4.8)
			for zc in [-0.36, 0.36]:
				var cord := LuchaKit.box(Vector3(0.07, seg_len + 0.04, 0.07), Color("#F0ECE2"), Vector3(0.0, 0.0, zc))
				rb.add_child(cord)
		if kind == "vine" and not planks:
			if i % 2 == 1 and _leaf_ok and vine_plan.is_empty():
				# a vine hangs leaves (a4_dress item 8), turned to either side by turns
				var leaf: Node3D = Peak.kit("vine_leaf")
				if leaf == null:
					_leaf_ok = false
				else:
					leaf.scale = Vector3.ONE * 0.5
					leaf.rotation.z = 0.5 if i % 4 == 1 else -0.5
					leaf.position.z = 0.06
					rb.add_child(leaf)
			if def.has("gold_end") and (n - i) * seg_len <= float(def.gold_end) + 0.01:
				CelPass.paint(mi, Color("#E8C25A"))  # (furred gold with spores, the lift's vines' last metre)
		if kind == "banner" and i % 2 == 1:
			var flag := LuchaKit.papel_flag([Color("#E0287A"), Color("#1FB8AE"), Color("#F28A1E"), Color("#7CC83A"), Color("#8A3FC0"), Color("#FFC928")][i / 2 % 6], i / 2)
			flag.scale = Vector3.ONE * 0.8
			flag.rotation.z = PI * 0.5 if both else 0.0
			rb.add_child(flag)
		var c := top + step * (float(i) + 0.5)
		# The segment's long axis is its own y: hang it along the rope.
		rb.transform = Transform3D(Basis(Vector3.BACK, dir.angle() + PI * 0.5), Vector3(c.x, c.y, 0))
		rb.set_meta("peak_rope", true)
		rb.set_meta("rope_kind", kind)  # (note 247: a chain sounds like a chain)
		if not both:
			rb.set_meta("peak_swing", [segs[0] if i > 0 else rb, seg_len * 0.5])
		root.add_child(rb)
		Climber.sync_server(rb)
		var j := _new_joint()
		PhysicsServer3D.joint_make_pin(j, prev.get_rid(), prev_local, rb.get_rid(), Vector3(0, seg_len * 0.5, 0))
		joints.append(j)
		prev = rb
		prev_local = Vector3(0, -seg_len * 0.5, 0)
		rb.set_meta("rope_seg", true)
		segs.append(rb)
	var bob: RigidBody3D = null
	if both:
		var j := _new_joint()
		var anchor: StaticBody3D = _anchors[a.id]
		PhysicsServer3D.joint_make_pin(j, prev.get_rid(), prev_local, anchor.get_rid(), Vector3(end.x, end.y, 0))
		joints.append(j)
	elif def.has("bob"):
		var bd: Dictionary = def.bob
		var w := float(bd.w)
		var h := float(bd.h)
		bob = RigidBody3D.new()
		bob.mass = float(bd.get("mass", 12.0))
		bob.collision_layer = Climber.LAYER_WORLD
		bob.collision_mask = 0
		bob.axis_lock_linear_z = true
		bob.axis_lock_angular_x = true
		bob.axis_lock_angular_y = true
		bob.linear_damp = ROPE_DAMP
		bob.angular_damp = 1.0
		bob.gravity_scale = Feel.climber_gravity(true)
		bob.set_meta("peak_swing", [segs[0], seg_len * 0.5])
		# (note 286, Parker 12-07: holding a heavy bag let you "just fly": a bob was not on the rope rule, so the limb
		# pulled with its full rock strength against the anchor. Whatever hangs on a rope is held as the rope is.)
		bob.set_meta("peak_rope", true)
		bob.set_meta("rope_kind", kind)
		bob.can_sleep = false
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = Vector3(w, h, Peak.HALF * 1.4)
		cs.shape = bx
		bob.add_child(cs)
		var bkind := str(bd.get("kind", "iron"))
		var vis: Node3D = Peak.kit(str(bd.model)) if bd.has("model") else null
		if vis == null:
			vis = LuchaKit.box(Vector3(w, h, Peak.HALF * 1.2), peak.kind_color(a, bkind))
		else:
			vis.position.y = h * 0.5  # (a hung model's origin is its hanging point)
			if bd.has("model_scale"):
				vis.scale = Vector3.ONE * float(bd.model_scale)
		bob.add_child(vis)
		if not peak.kind_grips(bkind):
			bob.set_meta("no_weld", true)
		var bc := top + Vector2(0, -(seg_len * n + h * 0.5))
		bob.position = Vector3(bc.x, bc.y, 0)
		root.add_child(bob)
		Climber.sync_server(bob)
		var j := _new_joint()
		PhysicsServer3D.joint_make_pin(j, prev.get_rid(), prev_local, bob.get_rid(), Vector3(0, h * 0.5, 0))
		joints.append(j)
	for rope_piece: RigidBody3D in segs:
		rope_piece.set_meta(&"rope_i", ropes.size())
	if bob != null:
		bob.set_meta(&"rope_i", ropes.size())
		_bob_ropes.append(ropes.size())
	if str(def.get("bell", "")) != "":
		_bell_ropes.append(ropes.size())
	ropes.append({"id": str(def.id), "segs": segs, "bob": bob, "joints": joints, "area": str(a.id), "kind": kind, "creak": 0.0,
		"planks": planks, "seg_len": seg_len, "top": top, "reach": length + 2.0,
		"hang_body": hang_body, "hang_local": hang_local, "far_body": _anchors[a.id] if both else null, "far_local": Vector3(end.x, end.y, 0),
		"bob_top": Vector3(0, float((def.bob as Dictionary).h) * 0.5, 0) if bob != null else Vector3.ZERO,
		"bell": str(def.get("bell", "")), "bell_mover": str(def.get("bell_mover", "")), "root": root, "wide": float(def.get("wide", 0.0))})


const SKELLY_TIM := preload("res://models/skeleton_knight.glb")


## One of the ones who tried: a climber built, posed by joint turns from the T-pose, and frozen.
func _build_statue(a: Dictionary, def: Dictionary, root: Node3D) -> void:
	var c: Climber = ClimberScript.new()
	c.climber_id = 9000 + statues.size()
	c.display_name = ""
	root.add_child(c)
	var at := peak.world_of(Peak.v2(def.at))
	# (12-02 solo test, Parker: the ones who tried are Skelly Tim, the artist's skeleton (models/skeleton_knight.glb, the
	# same 16 pieces as Golemheim's skelly_tim, on the house atlas), not a stone climber)
	c.build(at, root, SKELLY_TIM if peak.game == null or peak.game.dress else null)
	var s := c.body_scale
	var angles: Dictionary = POSES.get(str(def.pose), POSES.stand)
	var flip := bool(def.get("flip", false))
	var xf := {}
	for pname in Layout.ORDER:
		xf[pname] = Transform2D.IDENTITY
	for row in POSE_TREE:
		var jn: String = row[0]
		var src := jn
		if flip:  # mirror the pose: the other side's turn, the other way
			src = jn.replace("_l", "_#").replace("_r", "_l").replace("_#", "_r")
		var deg := float(angles.get(src, 0.0)) * (-1.0 if flip else 1.0)
		if deg == 0.0:
			continue
		var jd: Dictionary = Layout.JOINTS[jn]
		var anchor: Vector2 = (xf[jd.a] as Transform2D) * (((jd.at as Vector2) + Layout.shift(jn)) * s)
		var th := deg_to_rad(deg)
		var turn := Transform2D(th, anchor - anchor.rotated(th))
		for piece in row[1]:
			xf[piece] = turn * (xf[piece] as Transform2D)
	# The whole body turned about the pelvis, and the pelvis put on the point.
	var pelvis_rest: Vector2 = c._piece_rest_centre("pelvis")
	var pelvis_now: Vector2 = (xf["pelvis"] as Transform2D) * pelvis_rest
	var rot := deg_to_rad(float(def.get("rot", 0.0)))
	var world := Transform2D(rot, at - pelvis_now.rotated(rot))
	var pose := PackedFloat32Array()
	for pname in Layout.ORDER:
		var t: Transform2D = world * (xf[pname] as Transform2D)
		var p: Vector2 = t * c._piece_rest_centre(pname)
		pose.append(p.x)
		pose.append(p.y)
		pose.append(t.get_rotation())
	c.apply_pose(pose)
	c.freeze()
	if def.has("z"):
		# SCENERY, NOT A HOLD (note 222: "put the skeleton into the background here instead of the play space"): set
		# `z` metres back and never solid
		for b in c.bodies.values():
			var rb: RigidBody3D = b
			rb.collision_layer = 0
			rb.collision_mask = 0
			rb.position.z += float(def.z)
	_wash_statue(c, a, str(def.get("tone", "bone")))
	statues.append(c)


## A STATUE'S TONE: "bone" (every statue till 11-26) keeps the climber's own colours; any other tone
## washes the whole figure in it, multiplied through the cel shader's `color` on its own copy of each
## material (the mushroom garden's pass, 11-26: its frozen climber grown over with moss, a step under
## the caps, not a pale figure in the climber's own shape beside the route).
## "carved:<tone>" (Parker 12-02, a6's two statues: "re-tone to bone stone") paints the whole figure in that one
## stone, every piece its own step lighter or darker, so it reads as a carving and never as a second climber in
## the climber's own colours.
func _wash_statue(c: Climber, a: Dictionary, tone_name: String) -> void:
	if tone_name == "bone":
		return
	if tone_name.begins_with("carved:"):
		var stone := peak.tone(a, tone_name.substr(7))
		for pname in c.bodies:
			var step := float(hash(str(pname)) % 7 - 3) * 0.02
			var col := stone.lightened(step) if step > 0.0 else stone.darkened(-step)
			for mi in (c.bodies[pname] as Node).find_children("*", "MeshInstance3D", true, false):
				CelPass.paint(mi as MeshInstance3D, col)
		return
	var wash := peak.tone(a, tone_name)
	for b in c.bodies.values():
		for ch in (b as Node).get_children():
			if not (ch is MeshInstance3D) or (ch as MeshInstance3D).mesh == null:
				continue
			var mi := ch as MeshInstance3D
			for si in mi.mesh.get_surface_count():
				var m := mi.get_active_material(si)
				if m is ShaderMaterial:
					var own := (m as ShaderMaterial).duplicate() as ShaderMaterial
					var was: Color = own.get_shader_parameter("color") if own.get_shader_parameter("color") != null else Color.WHITE
					own.set_shader_parameter("color", Color(was.r * wash.r, was.g * wash.g, was.b * wash.b, was.a))
					mi.set_surface_override_material(si, own)


# ================================================================ the player

func on_player(c: Climber) -> void:
	_grip_on.clear()
	_grip_t.clear()
	_last_grab.clear()
	# NOTHING COLLIDES WITH A ROPE (Parker 11-12: "You should not have collision with ropes,
	# only sticky hands and feet should grab them"): every piece passes through it, and a
	# free hand or foot that touches one takes hold (_tick_rope_grabs). A bridge's
	# planks are the exception: feet stand on those.
	for r in ropes:
		for seg: RigidBody3D in r.segs:
			for pname in c.bodies:
				if not bool(r.planks) or not Climber._is_end(pname):
					seg.add_collision_exception_with(c.bodies[pname])


func set_area_active(area: String, on: bool) -> void:
	for r in ropes:
		if r.area == area:
			for seg: RigidBody3D in r.segs:
				seg.freeze = not on
			if r.bob != null:
				(r.bob as RigidBody3D).freeze = not on
	for id in bodies:
		if bodies[id].area == area:
			(bodies[id].rb as RigidBody3D).freeze = not on
	for id in movers:
		if movers[id].area == area:
			movers[id].active = on
			if not on:
				_roll_quiet(movers[id])
			if movers[id].get("loose") != null:
				(movers[id].loose as RigidBody3D).freeze = not on


## The mountain's clock goes back by `by` seconds (a continue): what is stamped with it goes back too (Zones.clock_back).
func clock_back(by: float) -> void:
	for id in movers:
		var m: Dictionary = movers[id]
		if float(m.arrived) >= 0.0:
			m.arrived = maxf(0.0, float(m.arrived) - by)  # (under 0: it has not arrived)
		for key in ["slam_t", "slam_until", "toll_t"]:
			if m.has(key):
				m[key] = float(m[key]) - by
		if m.has("walk"):
			m.walk.hit_t = float(m.walk.hit_t) - by
	for r in ropes:
		if r.has("next_toll"):
			r.next_toll = float(r.next_toll) - by
	for sp in spawners:
		sp.n = -1
	for row in _burns:
		row[2] = float(row[2]) - by
	for row in _kicked:
		row[5] = float(row[5]) - by
	for dn in _drains:
		dn.born = float(dn.born) - by
		dn.next_swirl = float(dn.next_swirl) - by


func sleep_all() -> void:
	for id in movers:
		_roll_quiet(movers[id])
	for row: Array in _strays + _debris:  # (nothing ticks them once the climb is left: they moved on under the menus)
		if is_instance_valid(row[0]):
			(row[0] as Node).queue_free()
	_strays.clear()
	_debris.clear()
	for sp in spawners:
		for row in sp.live:
			if is_instance_valid(row[0]):
				(row[0] as Node).queue_free()
		sp.live.clear()


# ================================================================ tick

var _rope_g := -1.0


func tick(delta: float) -> void:
	_ko_wait = maxf(0.0, _ko_wait - delta)
	var rope_g := Feel.climber_gravity(true)
	if not is_equal_approx(rope_g, _rope_g):
		_rope_g = rope_g  # (the F1 panel changed the climber's gravity: the ropes follow)
		for r in ropes:
			if bool(r.planks):
				continue
			for seg: RigidBody3D in r.segs:
				seg.gravity_scale = rope_g
			if r.bob != null:
				(r.bob as RigidBody3D).gravity_scale = rope_g
	for id in bodies:
		var b: Dictionary = bodies[id]
		var ang := (b.rb as RigidBody3D).rotation.z
		b.turned = absf(angle_difference(float(b.last), ang))
		b.last = ang
		if (b.def as Dictionary).has("emit"):
			_tick_body_emit(b, delta)
	for id in movers:
		var m: Dictionary = movers[id]
		if m.active:
			_tick_mover(m, delta)
			if (m.def as Dictionary).has("strike"):
				_tick_strike(m)
			if (m.def as Dictionary).has("emit"):
				_tick_emit(m)
	for dd: Dictionary in discs:
		if bool(peak._area_active.get(dd.area, true)):
			_tick_disc(dd)
	_tick_rope_grabs()
	_tick_rope_tethers(delta)
	_tick_bells(delta)
	_tick_levers(delta)
	_tick_winches()
	_tick_strain(delta)
	_tick_crunch(delta)
	_tick_stuck(delta)
	_tick_critters(delta)
	_tick_holds(delta)
	_tick_stands()
	_tick_burns()
	_tick_strays()
	_tick_debris()
	_tick_spawners(delta)
	_tick_wettings()


func frame(delta: float) -> void:
	_fly_thrown(delta)
	_fly_kicked(delta)
	_fly_drains()
	_frame_glyphs()
	_frame_followers(delta)
	_frame_strings()
	_frame_bellows()


## A STROKE THAT ENDS IN A STRIKE THROWS SPARKS (Parker 12-02, a6's drop hammers: "Yes, add the burst"). A mover
## whose def has `strike` {"at": [x, y] in its own frame, "scale": s} throws a burst of sparks there the moment
## it comes home at the end of a stroke (its offset back to nothing after it was out), with the clang of iron.
## As the lock-in effects are made (docs/LOCK_IN_EFFECTS.md): each strike's own local RNG, its sparks thrown in
## two bounded bands, one each side, so neither side is ever left bare, and only the game's cached spark burst.
const STRIKE_HOME := 0.02  # m: a mover this near home has come home
var strikes := 0  # (for the probes: how many strikes there have been)


func _tick_strike(m: Dictionary) -> void:
	var out := (m.offset as Vector2).length()
	var was := float(m.get("strike_was", 0.0))
	m["strike_was"] = out
	if not (was >= STRIKE_HOME and out < STRIKE_HOME):
		return
	strikes += 1
	var st: Dictionary = (m.def as Dictionary).strike
	var at := _mover_at(m) + Peak.v2(st.get("at", [0.0, 0.0]))
	var sc := float(st.get("scale", 1.0))
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for side in [-1.0, 1.0]:
		var dir := Vector2(side * rng.randf_range(0.55, 0.95), rng.randf_range(0.05, 0.45)).normalized()
		peak.zones.burst(at + Vector2(side * rng.randf_range(0.1, 0.4), 0.0), "sparks", sc * rng.randf_range(0.8, 1.1), dir)
	peak.audio.play("hammer_clang", at, -2.0, rng.randf_range(0.85, 1.0))


## A MOVER'S OWN EVENTS (E1, the never-built rows of 12-09): a mover whose def has `emit` [{on, at, burst, scale, dir,
## tone, z, sound, db, pitch, near, turn, pitch_deg, life, rate}, ...] puffs a burst and/or plays a sound at `at` (its own
## frame: added to where it is now; `turn`: turned with it as well, a censer on its chain, a cup on a wheel's rim)
## when, by `on`:
##   start    it sets off from home (a5.8 "a grind from the bed as each ram starts")
##   out_end  it comes to a stop away from home (a5.3 "dust from a track's stop when its piston hits it", a5.8)
##   in_end   it comes home (as `strike` does, any burst)
##   tooth    its turn passes each `pitch_deg` degrees (30) (a5.4 "a clank and a few sparks each time two bronze faces
##            close"; a10.4 "rain thrown off each cup as it comes over the top": a fixed `at`, the cups' pitch)
##   take     a hand or foot takes hold of it (a8.4 "flakes of red paint off the lower sheave's rim when it is taken")
##   tip      a tipping mover starts to tip; grow: its next one starts to grow (a9.5's serac)
##   always   A TRAIL: its burst's motes let go all the time from that point, `rate` a second, each living `life` s,
##            left in the world where they were let go, so its swing is drawn in the air (a5.6, a5.11 "the censer's
##            smoke trail hanging so its swing is drawn in the air"; a4.5 "drips off each snail's foot")
## Each only while the climber is within `near` m (30); a burst at the depth `z` it comes from.
const EMIT_HOME := 0.02  # m: nearer home than this, it is home
const EMIT_STILL := 0.05  # m/s: slower than this, it has stopped
var emits := {}  # (for the probes: "mover id:on" -> how many times it has fired)


func _tick_emit(m: Dictionary) -> void:
	var list: Array = (m.def as Dictionary).emit
	var away := (m.offset as Vector2).length() > EMIT_HOME
	var moving := float(m.speed) > EMIT_STILL
	var held := _player_limbs_on(m.nodes)
	var tip := str(m.get("tip_state", "tip" if float(m.get("tip_t", -1.0)) >= 0.0 else "up"))
	if not m.has("emit_st"):
		m["emit_st"] = {"away": away, "moving": moving, "held": held, "tip": tip, "teeth": {}, "trails": {},
			"live": list.any(func(e: Dictionary) -> bool: return str(e.get("on", "out_end")) in ["always", "tooth"])}
	var st: Dictionary = m.emit_st
	if not bool(st.live) and away == bool(st.away) and moving == bool(st.moving) and held == bool(st.held) and tip == str(st.tip):
		return  # (the code review, 12-17: nothing about it changed, so nothing can fire: its list isn't walked)
	var fired := {
		"start": moving and not bool(st.moving) and not bool(st.away),
		"out_end": bool(st.moving) and not moving and away,
		"in_end": bool(st.away) and not away,
		"take": held and not bool(st.held),
		"tip": tip != str(st.tip) and tip in ["tip", "fall"],
		"grow": tip != str(st.tip) and tip == "grow",
	}
	var near := peak.player != null
	var me := peak.near_p if near else Vector2.ZERO
	for i in list.size():
		var e: Dictionary = list[i]
		var on := str(e.get("on", "out_end"))
		var at := Peak.v2(e.get("at", [0.0, 0.0]))
		if bool(e.get("turn", false)):
			at = at.rotated(float(m.angle))
		var p := _mover_at(m) + at
		var close := near and me.distance_to(p) < float(e.get("near", 30.0))
		if on == "always":
			_emit_trail(m, e, i, p, close)
			continue
		var go := bool(fired.get(on, false))
		if on == "tooth":
			var k := int(floor(rad_to_deg(float(m.angle)) / maxf(1.0, float(e.get("pitch_deg", 30.0)))))
			go = (st.teeth as Dictionary).has(i) and int(st.teeth[i]) != k
			st.teeth[i] = k
		if not go:
			continue
		var key := "%s:%s" % [m.id, on]
		emits[key] = int(emits.get(key, 0)) + 1
		if not close:
			continue
		if e.has("burst"):
			var tone := peak.zones.tone_of(str(m.area), str(e.get("tone", "")))
			peak.zones.burst(p, str(e.burst), float(e.get("scale", 1.0)), Peak.v2(e.get("dir", [0.0, 1.0])), float(e.get("z", 0.5)), tone)
		if e.has("sound"):
			peak.audio.play(str(e.sound), p, float(e.get("db", -6.0)), float(e.get("pitch", 1.0)))
	st.away = away
	st.moving = moving
	st.held = held
	st.tip = tip


func _emit_trail(m: Dictionary, e: Dictionary, i: int, p: Vector2, close: bool) -> void:
	if DisplayServer.get_name() == "headless" or not e.has("burst"):
		return  # (particles skip headless runs, as every burst does)
	var trails: Dictionary = (m.emit_st as Dictionary).trails
	var t := peak.clock
	if not close or t < float(trails.get(i, 0.0)):
		return
	trails[i] = t + 1.0 / maxf(0.5, float(e.get("rate", 10.0)) * 0.5)  # (two motes a puff)
	var tone := peak.zones.tone_of(str(m.area), str(e.get("tone", "")))
	peak.zones.trail_puff(p, str(e.burst), float(e.get("scale", 1.0)), tone, float(e.get("z", 0.5)), float(e.get("life", 2.0)),
		Peak.v2(e.get("dir", [0.0, 1.0])))


## THE BELLOWS' SOLE STAYS ON ITS BRACKET (Parker 12-02): a stepping bellows' mover lifts its whole model, so
## its iron sole (`bellows_forja_base`) is held down where it rests, on its bracket table, and its leather
## (`bellows_forja_pleats`, 1.01 m from the board's underside at y -0.35) stretched between the two
## (bellows_forja's PARTS line). Only the top board and the pleats move.
const BELLOWS_PLEAT_TOP := -0.35
const BELLOWS_PLEAT_H := 1.01
var _bellows: Array = []  # [mover, sole, pleats, the sole's rest position, the pleats' rest position]


func _frame_bellows() -> void:
	for row in _bellows:
		var m: Dictionary = row[0]
		var sole: Node3D = row[1]
		var leather: Node3D = row[2]
		if not is_instance_valid(sole) or not is_instance_valid(leather):
			continue
		var lift := maxf(0.0, (m.offset as Vector2).y)
		sole.position = (row[3] as Vector3) + Vector3(0.0, -lift, 0.0)
		var sy := (BELLOWS_PLEAT_H + lift) / BELLOWS_PLEAT_H
		leather.scale = Vector3(1.0, sy, 1.0)
		leather.position = (row[4] as Vector3) + Vector3(0.0, BELLOWS_PLEAT_TOP * (1.0 - sy), 0.0)  # (its top stays on the board)


## The kites' strings: [mover, its cord, its reel].
var strings: Array = []


func _frame_strings() -> void:
	for row in strings:
		var cord: MeshInstance3D = row[1]
		if not is_instance_valid(cord):
			continue
		var at := _mover_at(row[0])
		var a := Vector3(at.x, at.y, -0.3)  # (the kite's back)
		var b: Vector3 = row[2]
		var d := b - a
		var ln := d.length()
		if ln < 0.01:
			continue
		var up := d / ln
		var side := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
		cord.transform = Transform3D(Basis(side, up, side.cross(up)).scaled(Vector3(1.0, ln, 1.0)), (a + b) * 0.5)


## DECOS THAT MOVE WITH A MOVER (a1_dress item 9, a2_dress item 8: the water wheels turn
## with the wheels you ride, the pulley with the lift, each gate's leaf with its ram):
## [node, {mover, how, r}, its own position, its own turn].
var followers: Array = []
const MALLET_STRIKE_S := 0.09  # s: the drummer's mallet comes down over this, not in one frame (note 255)


func _frame_followers(delta := 1.0 / 60.0) -> void:
	_frame_follows(delta)
	# A FOLLOWER SEEN ONLY IN ITS WINDOW (E8, 12-09: a7.2 "a vulture's shadow across the slab", a8.1 "a car's long shadow
	# sliding over the low roof"): `show` [x0, y0, x1, y1]: drawn only while its place, as it now is, is inside.
	for f in followers:
		if f.size() > 5 and not bool(peak._area_active.get(f[5], true)):
			continue
		if (f[1] as Dictionary).has("show") and is_instance_valid(f[0]):
			var n: Node3D = f[0]
			n.visible = Peak.rect_has(f[1].show, Vector2(n.position.x, n.position.y))


func _frame_follows(delta: float) -> void:
	var awake := peak._area_active
	for f in followers:
		if f.size() > 5 and not bool(awake.get(f[5], true)):
			continue  # (12-16: its area is asleep and not drawn. Moving every area's flags and gears cost 2 ms a frame)
		var n: Node3D = f[0]
		if not is_instance_valid(n):
			continue
		var how: Dictionary = f[1]
		var kind: String = how.how
		if kind == "look":
			_frame_look(n, f, how, delta)
			continue
		if kind == "wind":
			_frame_wind(n, f, how, delta)
			continue
		if kind == "lag":
			_frame_lag(n, f, how, delta)
			continue
		if kind == "rig":
			_frame_rig(n, how, delta)
			continue
		if kind == "breathe":
			if how.has("while") and not peak.zones._zone_on(how):
				continue  # (note 227: the pod bed breathes only while the lift's button is pressed)
			_frame_breathe(n, how)
			continue
		if kind == "mallet":
			# THE DRUM'S MALLET (page 5.9): it lifts before each count of the bar and strikes on it,
			# hardest on the first. period = the bar, count = a count, lift = the first's lift (rad).
			var per := float(how.get("period", 5.0))
			var cnt := float(how.get("count", 1.25))
			var t := fmod(peak.clock, per)
			var k := int(t / cnt)
			var to_next := cnt - fmod(t, cnt)
			var next_k := (k + 1) % int(round(per / cnt))
			var lift := float(how.get("lift", 0.8))
			var amp := lift * (1.0 if next_k == 0 else 0.5)
			# (note 255, Parker 12-05: "make his drum beat animation have a few more frames so it's not a teleport": an
			# eased wind-up over the last 0.45 s, the stroke down over STRIKE_S instead of in one frame, a small rebound)
			var since := fmod(t, cnt)
			var amp_was := lift * (1.0 if k == 0 else 0.5)
			var ang := 0.0
			if since < MALLET_STRIKE_S:
				var d := since / MALLET_STRIKE_S
				ang = amp_was * (1.0 - d * d)
			elif since < MALLET_STRIKE_S + 0.16:
				ang = amp_was * 0.12 * sin(PI * (since - MALLET_STRIKE_S) / 0.16)
			if to_next < 0.45:
				ang = maxf(ang, amp * smoothstep(0.0, 1.0, (0.45 - to_next) / 0.45))
			n.rotation.z = float(f[3]) + ang
			continue
		if kind == "turn":
			_frame_turn(n, how)
			continue
		if kind == "link":
			_frame_link(n, f, how)
			continue
		if kind == "pump":
			_frame_pump(n, how)
			continue
		if kind == "hinge":
			_frame_hinge(n, how)
			continue
		if kind == "veil":
			_frame_veil(n, how)
			continue
		if kind == "slats":
			_frame_slats(n, how)
			continue
		if kind == "dance":
			# THE PARTY BUG (note 231): angry until farted at (it trembles, a little cross shake), then it dances for good:
			# a bob and a sway on the beat. The deco's own def carries "dancing" (peak._tick_respects sets it).
			var tt := peak.clock
			if bool(how.get("_dancing", false)) or bool((f[0] as Node3D).get_meta("dancing", false)):
				var sw := sin(tt * 7.0)
				n.rotation.z = float(f[3]) + 0.28 * sw
				n.position.y = (f[2] as Vector3).y + 0.12 * absf(sw)
				# its dance frames (`frames`: two kit models with the same origin), traded on the beat: A while it
				# leans east (sw < 0), B while it leans west; the angry model hidden
				if how.has("frames") and not how.has("_fr"):
					var fr: Array = []
					for stem in how.frames:
						var m3: Node3D = Peak.kit(str(stem))
						if m3 != null:
							n.add_child(m3)
							m3.visible = false
							fr.append(m3)
					how["_fr"] = fr
					for ch in n.get_children():
						if ch is Node3D and not (ch in fr):
							(ch as Node3D).visible = false
				var frs: Array = how.get("_fr", [])
				if frs.size() >= 2:
					(frs[0] as Node3D).visible = sw < 0.0
					(frs[1] as Node3D).visible = sw >= 0.0
			else:
				n.rotation.z = float(f[3]) + 0.03 * sin(tt * 31.0)
			continue
		if CLOCK_HOWS.has(kind):
			_frame_clock(n, f, how)
			continue
		var m: Dictionary = movers.get(str(how.mover), {})
		if m.is_empty():
			continue
		var off: Vector2 = m.get("offset", Vector2.ZERO)
		if kind != "rattle" and kind != "reach":
			# (the code review, 12-17: a part tied to a mover that has not moved is left as it is; writing the same
			# turn or place each frame rebuilt its transform and every child's)
			var key := Vector3(off.x, off.y, float(m.get("angle", 0.0)))
			if how.get("_k") == key:
				continue
			how["_k"] = key
		var sc := float(how.get("scale", 1.0))
		match kind:
			"rattle":
				_frame_rattle(n, how, m)
			"spin":
				_turning_part(n, how).rotation.z = float(how._r0) + float(m.get("angle", 0.0))
			"ride":
				n.position = (f[2] as Vector3) + Vector3(off.x, off.y, 0.0) * sc
			"roll":
				_turning_part(n, how).rotation.z = float(how._r0) - (off.x + off.y) / maxf(0.05, float(how.r))
			"tip":
				# a balance beam over two linked pans: its east end `rise` above its west at rest,
				# the mover's pan going down by off.y and the other coming up by as much
				n.rotation.z = atan2(float(how.get("rise", 0.0)) + 2.0 * off.y * sc, maxf(0.1, float(how.get("span", 1.0))))
			"hang":
				# a chain from a fixed top down to a weight that rides: it stretches as the weight drops
				var ln := maxf(0.1, float(how.get("len", 1.0)))
				var d := -off.y * sc
				n.position = (f[2] as Vector3) + Vector3(0.0, -d * 0.5, 0.0)
				n.scale.y = maxf(0.05, float(f[4]) * (ln + d) / ln)
			"reach":
				# A ROD FROM A FIXED PIN TO A THING THAT RIDES (Parker 12-02, a6's rake handles "follow the rafts"):
				# its pin end stays at (pin_x, pin_y), its tip end (tip_x, tip_y) at rest rides the mover. part 0, the
				# bar: re-aimed between the two and stretched to the span, as the dress's rod() stretches it to its
				# span at rest; part 1, the eye on the pin: turned with the bar; part 2, the eye on the tip: carried
				# and turned with it.
				# (12-02 solo test: the pin may ride a turning wheel, pin_hx/pin_hy/pin_per...: the rake wheel turns)
				var pin0 := Vector2(float(how.get("pin_x", 0.0)), float(how.get("pin_y", 0.0)))
				var pin := _pin_at(how, "pin_")
				var tip0 := Vector2(float(how.get("tip_x", 0.0)), float(how.get("tip_y", 0.0)))
				var tip := tip0 + off * sc
				var turn := angle_difference((tip0 - pin0).angle(), (tip - pin).angle())
				n.rotation.z = float(f[3]) + turn
				match int(how.get("part", 0)):
					0:
						var mid := (pin + tip) * 0.5
						n.position = Vector3(mid.x, mid.y, (f[2] as Vector3).z)
						n.scale.y = float(f[4]) * pin.distance_to(tip) / maxf(0.05, pin0.distance_to(tip0))
					1:
						n.position = Vector3(pin.x, pin.y, (f[2] as Vector3).z)
					2:
						n.position = (f[2] as Vector3) + Vector3(off.x, off.y, 0.0) * sc


## THE RATTLE WARNS (E18, note 256: the serpent room "randomly knocking me out": riding a vertebra up under a rattle
## crushes you, and nothing showed it). A deco following mover `mover` with how "rattle" shakes while that mover rises,
## harder the higher it is (`amp` m at the top, a little turn with it), and rattles once (`sound`, chain_rattle) as each
## rise begins, when the climber is within 30 m; still while the mover is still or going down. Its rest is where it is
## the first time it is drawn (a skin deco is moved into its solid's piece after it is made).
var rattles := 0  # (for the probes: rises that rattled)


func _frame_rattle(n: Node3D, how: Dictionary, m: Dictionary) -> void:
	if not how.has("_p0"):
		how["_p0"] = n.position
		how["_r0"] = n.rotation.z
		how["_y"] = (m.offset as Vector2).y
		how["_up"] = false
	var y := (m.offset as Vector2).y
	var up := y > float(how._y) + 0.0005
	how["_y"] = y
	var p0: Vector3 = how._p0
	if up:
		var top := maxf(0.05, absf(Peak.v2((m.mo as Dictionary).get("to", [0.0, 1.0])).y))
		var k := clampf(y / top, 0.0, 1.0)
		var a := float(how.get("amp", 0.03)) * (0.3 + 0.7 * k)
		n.position = p0 + Vector3(randf_range(-a, a), randf_range(-a, a) * 0.3, 0.0)
		n.rotation.z = float(how._r0) + randf_range(-a, a) * 0.6
		if not bool(how._up):
			rattles += 1
			var g := peak.to_local(n.global_position) if n.is_inside_tree() else p0
			var at := Vector2(g.x, g.y)
			if peak.player != null and peak.near_p.distance_to(at) < 30.0:
				peak.audio.play(str(how.get("sound", "chain_rattle")), at, float(how.get("db", -8.0)), float(how.get("pitch", 0.8)))
	elif bool(how._up):
		n.position = p0
		n.rotation.z = float(how._r0)
	how["_up"] = up


## A BODY'S OWN EVENTS (E9, 12-09: a8.9 "paint and rust flakes from the carriage" of the dead gondola as it swings): a
## body whose def has `emit` [{on: "turn", over, at, burst, scale, tone, dir, z, sound, db, pitch, every}, ...] puffs
## (and sounds) at `at` (its own frame, turned with it) while it turns faster than `over` degrees a second, at most
## once in `every` s (0.6), while the climber is within 30 m.
func _tick_body_emit(b: Dictionary, delta: float) -> void:
	var rb: RigidBody3D = b.rb
	var rate := rad_to_deg(float(b.turned)) / maxf(delta, 0.0001)
	var t := peak.clock
	for e: Dictionary in (b.def as Dictionary).emit:
		if str(e.get("on", "turn")) != "turn" or rate < float(e.get("over", 20.0)) or t < float(e.get("_next", 0.0)):
			continue
		e["_next"] = t + float(e.get("every", 0.6))
		var p := Vector2(rb.position.x, rb.position.y) + Peak.v2(e.get("at", [0.0, 0.0])).rotated(rb.rotation.z)
		if peak.player == null or peak.near_p.distance_to(p) > 30.0:
			continue
		if e.has("burst"):
			peak.zones.burst(p, str(e.burst), float(e.get("scale", 0.6)), Peak.v2(e.get("dir", [0.0, -1.0])), float(e.get("z", 0.5)),
				peak.zones.tone_of(str(b.area), str(e.get("tone", ""))))
		if e.has("sound"):
			peak.audio.play(str(e.sound), p, float(e.get("db", -8.0)), float(e.get("pitch", 1.0)))


## THINGS IN THE WIND (E4, the never-built rows of 12-09: a7.1 "the back wall's tufts leaning west in the gust", a7.5
## "the warning sign swinging and creaking in the crosswind", a10 "the lamp swinging a little in each gust", a10.5-6
## "the sock itself hanging slack between gusts and lifting before one"). A deco with how "wind" moves with the wind
## whose box holds `zone` [x, y] (else its own place), on that wind's own gust (and its warning):
##   lean   leans `amp` degrees (12) the wind's way as it blows, fluttering a little (tufts, grass, a pennant's pole)
##   swing  swings on its origin (a sign's ring, a lamp's hook) toward a lean of `amp` (10) and rings down on a spring,
##          so each gust sets it going and it settles between
##   sock   placed streaming the wind's way: between gusts it droops `amp` degrees (60) and shortens, in the warning it
##          starts to lift, in the gust it streams; hanging, it stirs a little (note 302: never a frozen one). It droops
##          DOWN whichever way it is placed, and with no wind there it hangs and stirs all the time
##   pennants  (12-16, a8) a line of flags on a cord (`pennant_line`: parts `pennant_1`.. , each pivoted on the cord): every
##          pennant is SHEARED, not turned, its top edge staying sewn along the cord, its tail hanging straight down in the
##          world (not square to a sloping cord) and streaming `amp` degrees (35) downwind in the gust, fluttering
## With no wind there the first two stay as placed.
func _frame_wind(n: Node3D, f: Array, how: Dictionary, delta: float) -> void:
	if not how.has("_w"):
		var at := Peak.v2(how.zone) if how.has("zone") else Vector2(n.position.x, n.position.y)
		var w: Dictionary = {}
		for row: Dictionary in peak.zones.winds:
			if Peak.rect_has(row.def.rect, at, 0.5):
				w = row.def
				break
		how["_w"] = w
		how["_a"] = 0.0
		how["_v"] = 0.0
		how["_sx"] = n.scale.x
		how["_p0"] = n.position
	var z: Dictionary = how._w
	if z.is_empty() and not str(how.get("mode", "lean")) in ["sock", "pennants"]:
		return
	var k := peak.zones._gust(z) if not z.is_empty() else 0.0
	if not z.is_empty() and peak.zones._gust_warn(z):
		k = maxf(k, 0.3)  # (it stirs before the gust: the warning you can see)
	var side := -signf(Peak.v2(z.get("accel", [0.0, 0.0])).x)  # (a wind blowing east turns a thing's top east: the clock's way)
	var t := peak.clock
	var rest := float(f[3])
	match str(how.get("mode", "lean")):
		"pennants":
			_frame_pennants(n, how, side, k, t)
			return
		"lean":
			var amp := deg_to_rad(float(how.get("amp", 12.0)))
			n.rotation.z = rest + side * amp * k * (1.0 + 0.15 * sin(t * 7.0 + (f[2] as Vector3).x * 1.7))
		"swing":
			var want := side * deg_to_rad(float(how.get("amp", 10.0))) * k
			var acc := 30.0 * (want - float(how._a)) - 2.2 * float(how._v)
			how._v = float(how._v) + acc * delta
			how._a = float(how._a) + float(how._v) * delta
			n.rotation.z = rest + float(how._a)
		"sock":
			var droop := deg_to_rad(float(how.get("amp", 60.0))) * (1.0 - k)
			var down := signf(float(how._sx))  # (the model streams west, or east flipped: either way the turn that takes it down)
			var own := (f[2] as Vector3).x * 1.7
			var stir := (1.0 - k) * (0.07 * sin(t * 1.3 + own) + 0.03 * sin(t * 2.9 + own * 1.3))
			n.rotation.z = rest + down * droop + stir + 0.06 * k * sin(t * 9.0)
			n.scale.x = float(how._sx) * lerpf(0.75, 1.0, k)
	if how.has("pivot"):  # (12-09, a8's E4 ask: a sock's eye stays on its post. `pivot` [dx, dy] is in the deco's own
		# metres; the follower turns and scales about it, not the origin. Flip-aware: the rest scale's sign carries it.)
		var pv: Array = how.pivot
		var pl := Vector2(float(pv[0]), float(pv[1]))
		var at_rest := (pl * Vector2(float(how._sx), n.scale.y)).rotated(rest)
		var now := (pl * Vector2(n.scale.x, n.scale.y)).rotated(n.rotation.z)
		var p0: Vector3 = how._p0
		n.position = Vector3(p0.x + at_rest.x - now.x, p0.y + at_rest.y - now.y, p0.z)


const PENNANT_FAR := Vector2(60.0, 40.0)  # m: a line further than this from the climber is out of any view


func _frame_pennants(n: Node3D, how: Dictionary, side: float, k: float, t: float) -> void:
	if not how.has("_flags"):
		var flags: Array = []  # [pennant, its rest x axis, its parent's axes undone, its own beat]
		for c in n.find_children("pennant_*", "Node3D", true, false):
			var num := str(c.name).trim_prefix("pennant_")
			if not num.is_valid_int():
				continue  # (the cord)
			var up := Basis()  # its parent's axes in the area's frame: the deco's turn, size and flip, all told
			var p: Node = c.get_parent()
			while p is Node3D:
				up = (p as Node3D).basis * up
				if p == n:
					break
				p = p.get_parent()
			flags.append([c, (c as Node3D).basis.x, up.inverse(), float(num) * 1.9 + n.position.x + (c as Node3D).position.x + flags.size() * 0.37])
		how["_flags"] = flags
	if (how._flags as Array).is_empty():
		return  # (an old copy of the model, in one piece)
	if peak.player != null:
		var off := peak.near_p - Vector2(n.position.x, n.position.y)
		if absf(off.x) > PENNANT_FAR.x or absf(off.y) > PENNANT_FAR.y:
			return
	var lean := side * deg_to_rad(float(how.get("amp", 35.0))) * k
	var beat := deg_to_rad(6.0) * (0.35 + 0.65 * k)
	for row: Array in how._flags:
		var c: Node3D = row[0]
		if not is_instance_valid(c):
			continue
		var ph: float = row[3]
		var a := lean + beat * (sin(t * 8.0 + ph) * 0.7 + sin(t * 5.3 + ph * 1.7) * 0.3)
		# (up from its tail, in the world: the tail goes the other way, downwind; then in the pennant's own frame)
		var y: Vector3 = ((row[2] as Basis) * Vector3(sin(a), cos(a), 0.05 * sin(t * 7.1 + ph * 2.3))).normalized()
		c.basis = Basis(row[1], y, Vector3.BACK)


## A DECO THAT HANGS ON A BODY, A BEAT BEHIND (E9, 12-09: a8.9 "its door swinging a beat behind" the dead gondola). A
## deco with how "lag" and `body` (a body's id) rides that body (its place on it as placed) and turns with it on a
## spring `lag` s behind (0.3), so it swings on past it and back, never more than `limit` degrees off the body. (The door is its own model, its origin its hinge.)
func _frame_lag(n: Node3D, f: Array, how: Dictionary, delta: float) -> void:
	var b: Dictionary = bodies.get(str(how.get("body", "")), {})
	if b.is_empty():
		return
	var rb: RigidBody3D = b.rb
	var ang := rb.rotation.z
	if not how.has("_o"):
		how["_o"] = Vector2(n.position.x - rb.position.x, n.position.y - rb.position.y).rotated(-ang)
		how["_r0"] = float(f[3]) - ang
		how["_a"] = ang
		how["_v"] = 0.0
	var lag := maxf(0.05, float(how.get("lag", 0.3)))
	var kk := 4.0 / (lag * lag)
	var acc := kk * angle_difference(float(how._a), ang) - 0.7 * sqrt(kk) * float(how._v)
	how._v = float(how._v) + acc * delta
	how._a = float(how._a) + float(how._v) * delta
	if how.has("limit"):  # (degrees either way of the body: the dead gondola's door clears its frame only to about 11)
		var lim := deg_to_rad(float(how.limit))
		var rel := angle_difference(ang, float(how._a))
		if absf(rel) > lim:
			how._a = ang + signf(rel) * lim
			how._v = 0.0
	var o := (how._o as Vector2).rotated(ang)
	n.position = Vector3(rb.position.x + o.x, rb.position.y + o.y, (f[2] as Vector3).z)
	n.rotation.z = float(how._r0) + float(how._a)


## A RIG: NAMED PARTS OF ONE MODEL THAT ACT (E10, 12-09: a7.7 "a burro flicking an ear and stamping within 3 m", a8.0
## "the frog blinking and turning its head to each car"). A deco with how "rig" and `parts` [{node, do, ...}, ...]; each
## part is a node of its model (found by name, or the name Godot gives a child named like its file, "<name>2"); a
## part its model doesn't have yet is skipped, so the rig waits for the remade model. Each part's `do`:
##   turn    turns about its own `axis` ("y": its up; "z": in the picture) toward the climber, or toward mover
##           `mover` (or the nearest of `movers`), at most `amp` degrees (30), easing at `rate` (2) a second, within `within` m (20)
##   blink   every `per` s (4) it shows for `len` s (0.15) and is hidden between (lids drawn shut); `squash`: it is
##           squashed flat for that long instead
##   twitch  every `per` s (3) a quick flick of `amp` degrees (25) about its `axis` and back (an ear)
##   stamp   while the climber is within `r` m (3): every `per` s (1.6) it lifts `lift` m (0.12) and comes down hard,
##           with `sound` (rock_hit) and a puff of dust where it lands
## Each part runs on its own phase, so two never move together.
func _frame_rig(n: Node3D, how: Dictionary, delta: float) -> void:
	if not how.has("_parts"):
		var list: Array = []
		for pd in how.get("parts", []):
			if not pd is Dictionary:
				continue
			var c := n.find_child(str(pd.get("node", "")), true, false) as Node3D
			if c == null or c == n:
				c = n.find_child(str(pd.get("node", "")) + "2", true, false) as Node3D
			if c == null:
				continue
			list.append([c, pd, c.transform, 0.0, randf(), -1])
		how["_parts"] = list
	var t := peak.clock
	var me := peak.near_p if peak.player != null else Vector2.INF
	var at := Vector2(n.position.x, n.position.y)
	for row: Array in how._parts:
		var c: Node3D = row[0]
		var pd: Dictionary = row[1]
		var rest: Transform3D = row[2]
		var axis := Vector3.FORWARD if str(pd.get("axis", "y")) == "z" else Vector3.UP
		var per := maxf(0.2, float(pd.get("per", 4.0)))
		var u := fposmod(t + float(row[4]) * per, per)
		match str(pd.get("do", "turn")):
			"turn":
				var tgt := me
				if pd.has("mover"):
					var mv: Dictionary = movers.get(str(pd.mover), {})
					tgt = _mover_at(mv) if not mv.is_empty() else Vector2.INF
				if pd.has("movers"):  # (several: the nearest one, "to each car")
					tgt = Vector2.INF
					for mid in pd.movers:
						var mv2: Dictionary = movers.get(str(mid), {})
						if not mv2.is_empty():
							var p2 := _mover_at(mv2)
							if not tgt.is_finite() or p2.distance_to(at) < tgt.distance_to(at):
								tgt = p2
				var want := 0.0
				if tgt.is_finite() and tgt.distance_to(at) < float(pd.get("within", 20.0)):
					var amp := deg_to_rad(float(pd.get("amp", 30.0)))
					want = clampf(atan2(tgt.x - at.x, float(pd.get("deep", 3.0))), -amp, amp) * signf(n.scale.x)
				row[3] = lerpf(float(row[3]), want, 1.0 - exp(-delta * float(pd.get("rate", 2.0))))
				c.transform = rest.rotated_local(axis, float(row[3]))
			"blink":
				var on := u < float(pd.get("len", 0.15))
				if bool(pd.get("squash", false)):
					c.transform = rest.scaled_local(Vector3(1.0, 0.12 if on else 1.0, 1.0))
				else:
					c.visible = on
			"twitch":
				var d := 0.18
				var k := sin(PI * u / d) if u < d else 0.0
				c.transform = rest.rotated_local(axis, deg_to_rad(float(pd.get("amp", 25.0))) * k)
			"stamp":
				var near := me.is_finite() and me.distance_to(at) < float(pd.get("r", 3.0))
				var lift := float(pd.get("lift", 0.12))
				var y := 0.0
				if near or float(row[3]) > 0.0:
					var sp := fposmod(t, maxf(0.4, float(pd.get("per", 1.6))))
					y = lift * sin(PI * sp / 0.3) if sp < 0.3 else 0.0
					var n_st := int(t / maxf(0.4, float(pd.get("per", 1.6))))
					if near and sp >= 0.3 and int(row[5]) != n_st:
						row[5] = n_st
						var g := peak.to_local(c.global_position) if c.is_inside_tree() else Vector3(at.x, at.y, 0.0)
						peak.audio.play(str(pd.get("sound", "rock_hit")), Vector2(g.x, g.y), float(pd.get("db", -10.0)), 1.3)
						peak.zones.burst(Vector2(g.x, g.y), "dust", 0.35, Vector2.UP, g.z)
				row[3] = y
				c.transform = Transform3D(rest.basis, rest.origin + rest.basis.y.normalized() * y)


## DECOS ON THE CLOCK (E5, the never-built rows of 12-09): they move on the course's own clock, no mover. Each runs a
## cycle of `period` s, `phase` s into it (at clock = -phase a cycle begins), of size `amp`; its place, turn and
## size as placed are its rest.
##   sway     (a7.4 "the frayed rope ends swaying, never streaming"; a8.3 "stirring slowly, stiff"): turns about its
##            own origin (a tail's top) by `amp` degrees each way, a slow beat with a slower one under it.
##   tremble  (a7.6 "the pile shaking ... before each wave"): shakes `amp` m for the last `warn` s of each cycle, more
##            as the end comes, still the rest. Give it the spawner's own period and phase: it shakes as the drop comes.
##   pulse    (a4.7 "the web's three knots pulsing slowly from the bottom up"): swells by the share `amp` and back,
##            its colours leaning to `tint` (a hex, the cel shader's own tint) as it swells; one phase a knot.
##   slide    (a4.6 "a wet sheen moving a little on the giant's cap"): eases out by `to` [dx, dy] m and back.
##   belt     (a7.10 "the haul cable running"): rides round the closed loop `path` [[x, y], ...] at `speed` m/s (minus:
##            the other way), `at` (0..1) of the way round at clock 0: one deco a tag, each at its own share.
const CLOCK_HOWS := ["sway", "tremble", "pulse", "slide", "belt"]


func _frame_clock(n: Node3D, f: Array, how: Dictionary) -> void:
	var per := maxf(0.1, float(how.get("period", 4.0)))
	var u := fposmod((peak.clock + float(how.get("phase", 0.0))) / per, 1.0)
	var amp := float(how.get("amp", 0.0))
	var rest: Vector3 = f[2]
	match str(how.how):
		"sway":
			var a := sin(TAU * u) + 0.3 * sin(TAU * u * 2.0 + 1.3) * sin(peak.clock * 0.37 + rest.x)
			n.rotation.z = float(f[3]) + deg_to_rad(amp if amp != 0.0 else 6.0) * a / 1.3
		"tremble":
			var warn := maxf(0.05, float(how.get("warn", 1.0)))
			var left := (1.0 - u) * per
			if left < warn:
				var k := (1.0 - left / warn) * (amp if amp != 0.0 else 0.03)
				n.position = rest + Vector3(randf_range(-k, k), randf_range(-k, k) * 0.5, 0.0)
			else:
				n.position = rest
		"pulse":
			if not how.has("_s0"):
				how["_s0"] = n.scale
			var k := 0.5 - 0.5 * cos(TAU * u)
			n.scale = (how["_s0"] as Vector3) * (1.0 + (amp if amp != 0.0 else 0.12) * k)
			if how.has("tint"):
				var tc := Color.WHITE.lerp(Color(str(how.tint)), k)
				for g in n.find_children("*", "GeometryInstance3D", true, false):
					(g as GeometryInstance3D).set_instance_shader_parameter(&"tint", tc)
		"slide":
			var ta: Array = how.get("to", [0.3, 0.0])
			var to := Vector2(float(ta[0]), float(ta[1]))
			var k := 0.5 - 0.5 * cos(TAU * u)
			n.position = rest + Vector3(to.x, to.y, 0.0) * k
		"belt":
			if not how.has("_cum"):
				var loop := PackedVector2Array()
				for q in how.get("path", []):
					loop.append(Vector2(float(q[0]), float(q[1])))
				if loop.size() < 2:
					how["_cum"] = PackedFloat32Array()
					return
				loop.append(loop[0])
				var run := PackedFloat32Array([0.0])
				for k in range(1, loop.size()):
					run.append(run[k - 1] + loop[k - 1].distance_to(loop[k]))
				how["_pts"] = loop
				how["_cum"] = run
			var cum: PackedFloat32Array = how["_cum"]
			if cum.size() < 2:
				return
			var total := cum[cum.size() - 1]
			var d := fposmod(float(how.get("at", 0.0)) * total + float(how.get("speed", 1.0)) * peak.clock, total)
			var pts: PackedVector2Array = how["_pts"]
			var i := 1
			while i < cum.size() - 1 and cum[i] < d:
				i += 1
			var seg := maxf(0.0001, cum[i] - cum[i - 1])
			var q := pts[i - 1].lerp(pts[i], clampf((d - cum[i - 1]) / seg, 0.0, 1.0))
			n.position = Vector3(q.x, q.y, rest.z)


## THE FORGE'S MACHINES TURN (12-02 solo test, Parker: "these background bellows should be pumping and the wheels should
## be turning", "this gear should be spinning", "the gears in the background should be spinning"). A wheel turns at a
## steady rate: its angle `ang0` + `dir` x a whole turn every `per` s, `ph` s into it (at clock = -ph it is as placed,
## plus ang0). Keys carry a prefix: "" for the wheel itself (how "turn"), "a_"/"b_" for a rod's ends (how "link"),
## "pin_" for a reach's pin. A wheel deco may name the one `node` of its model that turns (its bearing stays).
func _wheel_angle(how: Dictionary, k: String) -> float:
	var per := maxf(0.1, float(how.get(k + "per", 4.0)))
	return float(how.get(k + "ang0", 0.0)) + float(how.get(k + "dir", 1.0)) * TAU * fposmod((peak.clock + float(how.get(k + "ph", 0.0))) / per, 1.0)


## A pin where it is now: on a turning wheel (k + "per" > 0, about its hub k + "hx", k + "hy"), on the great bellows'
## lug (k + "lug" > 0: how "pump"'s keys), or fixed where it was placed (k + "x", k + "y").
func _pin_at(how: Dictionary, k: String) -> Vector2:
	var p := Vector2(float(how.get(k + "x", 0.0)), float(how.get(k + "y", 0.0)))
	if float(how.get(k + "per", 0.0)) > 0.0:
		var hub := Vector2(float(how.get(k + "hx", p.x)), float(how.get(k + "hy", p.y)))
		return hub + (p - hub).rotated(_wheel_angle(how, k))
	if float(how.get(k + "lug", 0.0)) > 0.0:
		return _pump_lug(how)
	return p


## How far a path mover is along its road, 0 home .. 1 its far end.
func mover_share(id: String) -> float:
	var m: Dictionary = movers.get(id, {})
	if m.is_empty() or not m.has("cum") or (m.cum as PackedFloat32Array).size() == 0:
		return 0.0
	var total: float = (m.cum as PackedFloat32Array)[(m.cum as PackedFloat32Array).size() - 1]
	return clampf(float(m.dist) / maxf(0.001, total), 0.0, 1.0)


## A DOOR LEAF ON AN UPRIGHT PIN (how "hinge", note 274: the summit's swinging double door): the deco is placed OPEN
## and turns about the upright line through (hx, *, hz) by `deg` degrees as its mover comes home (none at its far
## end), so it swings open as the door's (hidden) collider leaves the doorway and shut as it comes back.
func _frame_hinge(n: Node3D, how: Dictionary) -> void:
	if not how.has("_p0"):
		how["_p0"] = n.position
		how["_r0"] = n.rotation.y
	var ang := deg_to_rad(float(how.get("deg", 90.0))) * (1.0 - mover_share(str(how.mover)))  # (placed open)
	var h := Vector3(float(how.get("hx", 0.0)), 0.0, float(how.get("hz", 0.0)))
	var p0: Vector3 = how["_p0"]
	var off := Vector3(p0.x - h.x, 0.0, p0.z - h.z).rotated(Vector3.UP, ang)
	n.position = Vector3(h.x + off.x, p0.y, h.z + off.z)
	n.rotation.y = float(how["_r0"]) + ang


## A VENT'S LOUVRES IN THE GUST (how "slats", note 267: `forja_gust_vent`): its child nodes `slat_1`.. turn about `axis`
## (the model's own frame) on the gust's clock (`gust`: on, off, phase, warn, as the wind's). In the warning they knock
## (a few degrees), in the gust they fan open, slat k to `open[k]` degrees (negative: the tip out), each a beat behind
## the one above and fluttering on its own phase, and after it they fall shut.
func _frame_slats(n: Node3D, how: Dictionary) -> void:
	if not how.has("_s"):
		var list: Array = []
		var k := 1
		while true:
			var c := n.find_child("slat_%d" % k, true, false) as Node3D
			if c == null:
				break
			list.append([c, c.transform.basis])
			k += 1
		how["_s"] = list
	var gu: Dictionary = how.get("gust", {})
	var g_on := float(gu.get("on", 1.5))
	var g_off := float(gu.get("off", 3.5))
	var t := peak.clock
	var cyc := fposmod(t + float(gu.get("phase", 0.0)), g_on + g_off)
	var axa: Array = how.get("axis", [0.0, 0.0, 1.0])
	var ax := Vector3(float(axa[0]), float(axa[1]), float(axa[2])).normalized()
	var opens: Array = how.get("open", [])
	var i := 0
	for row: Array in how["_s"]:
		var lag := 0.08 * i
		var c2 := cyc - lag
		var deg := 0.0
		if c2 >= 0.0 and c2 < g_on:
			var k2 := clampf(minf(c2 / 0.3, (g_on - c2) / 0.35), 0.0, 1.0)
			deg = float(opens[i] if i < opens.size() else -40.0) * k2 + 4.0 * sin(t * 23.0 + i * 1.7) * k2
		elif cyc > g_on + g_off - float(gu.get("warn", 0.9)):
			deg = 3.0 * absf(sin(t * 30.0 + i * 2.1))
		(row[0] as Node3D).transform.basis = (row[1] as Basis).rotated(ax, deg_to_rad(deg))
		i += 1


## A BLACK VEIL OVER A ROOM (how "veil", note 276: the summit's machine room): shown while its mover is home (the
## room dark); as the mover sets off it blinks out like lamps catching, and it is back at once when the mover is home.
func _frame_veil(n: Node3D, how: Dictionary) -> void:
	var share := mover_share(str(how.mover))
	if share <= 0.0:
		n.visible = true
	elif share < 0.6:
		n.visible = int(share * 12.0) % 2 == 0  # (two or three blinks as it opens)
	else:
		n.visible = false


func _frame_turn(n: Node3D, how: Dictionary) -> void:
	_turning_part(n, how).rotation.z = float(how._r0) + _wheel_angle(how, "")


## What a `turn`, `spin` or `roll` follower turns: its `node` (a part of the model: what it leaves out stands still, as a
## wheel's bracket or the cable laid over it should), or the whole model. Its rest turn goes in how._r0.
func _turning_part(n: Node3D, how: Dictionary) -> Node3D:
	var part: Node3D = how.get("_n")
	if part == null:
		part = n
		if str(how.get("node", "")) != "":
			var c := n.find_child(str(how.node), true, false) as Node3D
			if c == null or c == n:
				# (note 261: Godot's import keeps the file's name for the scene's root and renames a child of the same
				# name "<name>2", so a wheel named after its own file was never found and the whole model turned,
				# its wall brackets with it)
				c = n.find_child(str(how.node) + "2", true, false) as Node3D
			if c != null:
				part = c
			else:
				push_warning("turn: no node %s in %s; the whole model turns" % [str(how.node), n.name])
		how["_n"] = part
		how["_r0"] = part.rotation.z
	return part


## A ROD BETWEEN TWO PINS THAT MOVE (how "link"): its ends a_ and b_ (see _pin_at). part 0 is the bar: put between the
## two, turned and stretched to the span as the dress's rod() made it at rest; any other part is an eye at the fraction
## `t` of the way from a to b, turned with the bar.
func _frame_link(n: Node3D, f: Array, how: Dictionary) -> void:
	var a0 := Vector2(float(how.get("a_x", 0.0)), float(how.get("a_y", 0.0)))
	var b0 := Vector2(float(how.get("b_x", 0.0)), float(how.get("b_y", 0.0)))
	var a := _pin_at(how, "a_")
	var b := _pin_at(how, "b_")
	n.rotation.z = float(f[3]) + angle_difference((b0 - a0).angle(), (b - a).angle())
	var z := (f[2] as Vector3).z
	if int(how.get("part", 0)) == 0:
		var mid := (a + b) * 0.5
		n.position = Vector3(mid.x, mid.y, z)
		n.scale.y = float(f[4]) * a.distance_to(b) / maxf(0.05, a0.distance_to(b0))
	else:
		var p := a.lerp(b, float(how.get("t", 0.0)))
		n.position = Vector3(p.x, p.y, z)


## THE GREAT BELLOWS PUMPS (how "pump"): its top board swings about its hinge (pump_hx, pump_hy) so that its lug (b_x,
## b_y at rest) stays one crank rod's length from the steam wheel's pin (the a_ keys, a wheel): the board's turn from
## its rest, solved each frame (+ shuts it).
func _pump_delta(how: Dictionary) -> float:
	var h := Vector2(float(how.get("pump_hx", 0.0)), float(how.get("pump_hy", 0.0)))
	var lug0 := Vector2(float(how.get("b_x", 0.0)), float(how.get("b_y", 0.0)))
	var pin := _pin_at(how, "a_")
	var ln := lug0.distance_to(Vector2(float(how.get("a_x", 0.0)), float(how.get("a_y", 0.0))))
	var lo := -0.8
	var hi := 0.8
	var f_lo := (h + (lug0 - h).rotated(lo)).distance_to(pin) - ln
	var f_hi := (h + (lug0 - h).rotated(hi)).distance_to(pin) - ln
	if signf(f_lo) == signf(f_hi):
		return lo if absf(f_lo) < absf(f_hi) else hi
	for i in 24:
		var mid := (lo + hi) * 0.5
		var f_mid := (h + (lug0 - h).rotated(mid)).distance_to(pin) - ln
		if signf(f_mid) == signf(f_lo):
			lo = mid
			f_lo = f_mid
		else:
			hi = mid
	return (lo + hi) * 0.5


func _pump_lug(how: Dictionary) -> Vector2:
	var h := Vector2(float(how.get("pump_hx", 0.0)), float(how.get("pump_hy", 0.0)))
	var lug0 := Vector2(float(how.get("b_x", 0.0)), float(how.get("b_y", 0.0)))
	return h + (lug0 - h).rotated(_pump_delta(how))


## The bellows' one mesh is given two blend shapes at its first frame, the board swung to the least and the most of its
## stroke (one wheel turn sampled): the board turns whole about the hinge; the leather between the bottom board's top
## (`pump_floor`, model y) and the board's underside turns by its share of the height; east of the hinge, the head
## block and below the floor nothing moves. Each frame the solved turn sets the two weights.
func _frame_pump(n: Node3D, how: Dictionary) -> void:
	# A BELLOWS IN PARTS (note 263, Parker 12-05: "make it an actual bellows"; bellows_great re-landed 12-08): a model
	# with a `top` node (its origin on the hinge, +z the hinge's axis) is driven by node transforms, not blend shapes:
	# the top board turns by the solve's angle, each `fold_k` (origin on the hinge too) by its share `fan[k-1]` of it, so
	# the leather's creases crowd at the hinge and spread at the open end. As it shuts it blows: a puff of air and soot
	# from the nozzle (`nozzle`: [x, y, z] in the course's metres), once a stroke, near the end of the shut.
	if not how.has("_rig"):
		var top := n.find_child("top", true, false) as Node3D
		how["_rig"] = []
		if top != null:
			var parts: Array = [[top, 1.0]]
			var fan: Array = how.get("fan", [0.19, 0.40, 0.61, 0.81])
			for k in fan.size():
				var fold := n.find_child("fold_%d" % (k + 1), true, false) as Node3D
				if fold != null:
					parts.append([fold, float(fan[k])])
			how["_rig"] = parts
			var lo := INF
			var hi := -INF
			var per := maxf(0.1, float(how.get("a_per", 4.0)))
			var keep := peak.clock
			for i in 48:
				peak.clock = keep + per * float(i) / 48.0
				var dd := _pump_delta(how)
				lo = minf(lo, dd)
				hi = maxf(hi, dd)
			peak.clock = keep
			how["_shut"] = hi  # (positive shuts)
			how["_span"] = maxf(0.001, hi - lo)
	if not (how._rig as Array).is_empty():
		var d := _pump_delta(how)
		for pr: Array in how._rig:
			(pr[0] as Node3D).rotation.z = d * float(pr[1])
		var was := float(how.get("_was", d))
		how["_was"] = d
		var near_shut := float(how._shut) - 0.12 * float(how._span)
		if was < near_shut and d >= near_shut and how.has("nozzle") and peak.player != null:
			var nz: Array = how.nozzle
			var at := Vector2(float(nz[0]), float(nz[1]))
			if peak.local_of(peak.player.centre_of_mass()).distance_to(at) < 40.0:
				var dir := Vector2(float(how.get("blow_x", 1.0)), float(how.get("blow_y", 0.15))).normalized()
				peak.zones.burst(at, "dust", 1.0, dir, float(nz[2]) if nz.size() > 2 else 0.5)
				peak.zones.burst(at, "smoke", 0.6, dir, float(nz[2]) if nz.size() > 2 else 0.5)
		pumps += 1
		return
	if not how.has("_mi"):
		how["_mi"] = null
		var mi := n.find_child("*", true, false) as MeshInstance3D
		for c in n.find_children("*", "MeshInstance3D", true, false):
			mi = c
			break
		if mi == null or not (mi.mesh is ArrayMesh):
			return
		var lo := INF
		var hi := -INF
		var per := maxf(0.1, float(how.get("a_per", 4.0)))
		var keep := peak.clock
		for i in 48:
			peak.clock = keep + per * float(i) / 48.0
			var d := _pump_delta(how)
			lo = minf(lo, d)
			hi = maxf(hi, d)
		peak.clock = keep
		var to_mesh := (n.global_transform.affine_inverse() * mi.global_transform).affine_inverse() * n.transform.affine_inverse()
		var h3 := to_mesh * Vector3(float(how.get("pump_hx", 0.0)), float(how.get("pump_hy", 0.0)), 0.0)
		var h := Vector2(h3.x, h3.y)
		var floor_y := float(how.get("pump_floor", 0.45))
		var slope := tan(deg_to_rad(float(how.get("pump_deg", 38.9))))
		var src := mi.mesh as ArrayMesh
		var out := ArrayMesh.new()
		out.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_RELATIVE
		out.add_blend_shape(&"shut")
		out.add_blend_shape(&"open")
		for si in src.get_surface_count():
			var arr := src.surface_get_arrays(si)
			var shapes: Array = []
			for target in [lo, hi]:
				var vs := (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
				var ns: PackedVector3Array = (arr[Mesh.ARRAY_NORMAL] as PackedVector3Array).duplicate() if arr[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
				var ts: PackedFloat32Array = (arr[Mesh.ARRAY_TANGENT] as PackedFloat32Array).duplicate() if arr[Mesh.ARRAY_TANGENT] != null else PackedFloat32Array()
				for vi in vs.size():
					var v := vs[vi]
					if v.x >= h.x or v.y <= floor_y:
						continue
					var under := h.y + slope * (h.x - v.x) - 0.15  # (the board's underside at this x)
					var k := clampf((v.y - floor_y) / maxf(0.05, under - floor_y), 0.0, 1.0)
					var ang := float(target) * k
					var p := Vector2(v.x, v.y) - h
					p = p.rotated(ang) + h
					vs[vi] = Vector3(p.x, p.y, v.z)
					if vi < ns.size():
						var nn := ns[vi]
						var n2 := Vector2(nn.x, nn.y).rotated(ang)
						ns[vi] = Vector3(n2.x, n2.y, nn.z)
					if vi * 4 + 3 < ts.size():
						var t2 := Vector2(ts[vi * 4], ts[vi * 4 + 1]).rotated(ang)
						ts[vi * 4] = t2.x
						ts[vi * 4 + 1] = t2.y
				var bs: Array = []
				bs.resize(Mesh.ARRAY_MAX)
				bs[Mesh.ARRAY_VERTEX] = vs
				if arr[Mesh.ARRAY_NORMAL] != null:
					bs[Mesh.ARRAY_NORMAL] = ns
				if arr[Mesh.ARRAY_TANGENT] != null:
					bs[Mesh.ARRAY_TANGENT] = ts
				shapes.append(bs)
			out.add_surface_from_arrays(src.surface_get_primitive_type(si), arr, shapes)
			out.surface_set_material(si, src.surface_get_material(si))
		mi.mesh = out
		how["_mi"] = mi
		how["_lo"] = lo
		how["_hi"] = hi
	var m: MeshInstance3D = how.get("_mi")
	if m == null or not is_instance_valid(m):
		return
	var d := _pump_delta(how)
	m.set_blend_shape_value(0, clampf(d / float(how._lo), 0.0, 1.0) if float(how._lo) < -0.001 else 0.0)
	m.set_blend_shape_value(1, clampf(d / float(how._hi), 0.0, 1.0) if float(how._hi) > 0.001 else 0.0)
	pumps += 1


var pumps := 0  # (for the probes: frames the great bellows has pumped)


## THINGS THAT FILL AND BLOW (playtest three, note 191: the garden's pod bed, `jardin_pod_bed`). A deco whose follow
## is how "breathe" (peaklib `breathe`) has parts that swell and puff, each on its own phase of one `period`:
## - its `nodes` (a name with %d, 1..count: each swells along its own +y from its root) ease in to `fill` [x/z, y]
##   over `fill_t` s, snap to `blow` by `blow_t`, and sag back to 1 with a little `wobble` by the period's end,
##   kept within `lo` .. `hi` ([x/z, y] each);
## - its `lips` (the same, %d: each at its vent) are put under their part at load (where they are) and flare to
##   `flare` [x/z, y] as it blows, back by `lip_back` s;
## - at `puff_at` s it puffs: the zones' `puff` burst from the vent, `dir` up, and the `sound` (when the climber
##   is within 40 m). `phases`: each part's offset into the period (s).
func _frame_breathe(n: Node3D, how: Dictionary) -> void:
	var st: Dictionary = how.get("_s", {})
	if st.is_empty():
		var parts: Array = []
		var cnt := int(how.get("count", 5))
		for i in cnt:
			var b := n.find_child(str(how.get("nodes", "")) % (i + 1), true, false) as Node3D
			if b == null:
				continue
			var lip: Node3D = null
			if str(how.get("lips", "")) != "":
				lip = n.find_child(str(how.lips) % (i + 1), true, false) as Node3D
				if lip != null and lip.get_parent() != b:
					lip.reparent(b, true)
			parts.append({"b": b, "s": b.scale, "lip": lip, "ls": lip.scale if lip != null else Vector3.ONE, "last": -1.0, "i": i})
		st = {"parts": parts}
		how["_s"] = st
	var per := maxf(0.2, float(how.get("period", 2.5)))
	var fill_t := float(how.get("fill_t", 1.6))
	var blow_t := float(how.get("blow_t", 1.78))
	var lip_back := float(how.get("lip_back", 2.1))
	var puff_at := float(how.get("puff_at", 1.62))
	var fill: Array = how.get("fill", [1.16, 1.10])
	var blow: Array = how.get("blow", [0.88, 0.90])
	var flare: Array = how.get("flare", [1.12, 1.10])
	var lo: Array = how.get("lo", [0.88, 0.90])
	var hi: Array = how.get("hi", [1.18, 1.12])
	var phases: Array = how.get("phases", [])
	var wob := float(how.get("wobble", 0.04))
	var near := peak.player != null and peak.near_p.distance_to(peak.local_of(Vector2(n.global_position.x, n.global_position.y))) < 40.0
	for p: Dictionary in st.parts:
		var i := int(p.i)
		var tt := fposmod(peak.clock + (float(phases[i]) if i < phases.size() else 0.0), per)
		var sxz := 1.0
		var sy := 1.0
		if tt < fill_t:
			var k := _ease(tt / maxf(0.01, fill_t))
			sxz = lerpf(1.0, float(fill[0]), k)
			sy = lerpf(1.0, float(fill[1]), k)
		elif tt < blow_t:
			var k := 1.0 - pow(1.0 - (tt - fill_t) / maxf(0.01, blow_t - fill_t), 3.0)  # (a snap)
			sxz = lerpf(float(fill[0]), float(blow[0]), k)
			sy = lerpf(float(fill[1]), float(blow[1]), k)
		else:
			var k := (tt - blow_t) / maxf(0.01, per - blow_t)
			var w := wob * sin(k * TAU * 1.5) * (1.0 - k)
			sxz = lerpf(float(blow[0]), 1.0, _ease(k)) + w
			sy = lerpf(float(blow[1]), 1.0, _ease(k)) - w
		sxz = clampf(sxz, float(lo[0]), float(hi[0]))
		sy = clampf(sy, float(lo[1]), float(hi[1]))
		var s0: Vector3 = p.s
		(p.b as Node3D).scale = Vector3(s0.x * sxz, s0.y * sy, s0.z * sxz)
		if p.lip != null and is_instance_valid(p.lip):
			var fk := 0.0
			if tt >= fill_t and tt < blow_t:
				fk = (tt - fill_t) / maxf(0.01, blow_t - fill_t)
			elif tt >= blow_t and tt < lip_back:
				fk = 1.0 - _ease((tt - blow_t) / maxf(0.01, lip_back - blow_t))
			var ls: Vector3 = p.ls
			(p.lip as Node3D).scale = Vector3(ls.x * lerpf(1.0, float(flare[0]), fk), ls.y * lerpf(1.0, float(flare[1]), fk), ls.z * lerpf(1.0, float(flare[0]), fk))
		var last := float(p.last)
		if near and last >= 0.0 and ((last < puff_at and tt >= puff_at) or (tt < last and puff_at >= last)):
			var vent: Node3D = p.lip if p.lip != null else p.b
			var at := peak.local_of(Vector2(vent.global_position.x, vent.global_position.y))
			peak.zones.burst(at, str(how.get("puff", "spores")), float(how.get("puff_size", 0.8)), Vector2.UP, vent.global_position.z)
			peak.audio.play(str(how.get("sound", "spore_puff")), at, float(how.get("db", -6.0)), randf_range(0.9, 1.1))
			breaths += 1
		p.last = tt


var breaths := 0  # (for the probes: how many puffs the breathing decos have made)


## THE EYES FOLLOW YOU (playtest three, note 209, Parker 11-28, of the First Top Dog's mask: "make his little eye
## rock parts follow you and look at you while you move around"). A deco whose follow is how "look" (peaklib
## `look_at_climber`) watches the climber: within `within` m of him it slides up to `slide` m from its rest
## toward him (in x and y: it stays in its socket) and turns its face (+z, toward the camera) toward his middle,
## at most `turn` rad either way, easing heavily (`rate` a second: a slow stone stare, not a twitch). Out of
## reach (`reach`) it settles back. Its own light (an OmniLight3D of the area's within `light_r` m of it, found once)
## moves with it. Two eyes looking at one point converge as he comes close under them.
func _frame_look(n: Node3D, f: Array, how: Dictionary, delta: float) -> void:
	var st: Dictionary = how.get("_s", {})
	if st.is_empty():
		st = {"rot": n.rotation, "off": Vector2.ZERO, "yaw": 0.0, "pitch": 0.0, "light": null, "light_at": Vector3.ZERO}
		n.scale *= float(how.get("scale", 1.0))  # (a bigger stone, if the course says: note 209 r2)
		var lr := float(how.get("light_r", 1.2))
		var me := n.global_position
		var par := n.get_parent()
		for up in 2:
			if par == null or lr <= 0.0 or st.light != null:
				break
			for ch in par.find_children("*", "OmniLight3D", true, false):
				var lp := (ch as Node3D).global_position
				if Vector2(lp.x - me.x, lp.y - me.y).length() < lr:
					st.light = ch
					st.light_at = (ch as Node3D).position
					break
			par = par.get_parent()
		how["_s"] = st
	var rest: Vector3 = f[2]
	var want_off := Vector2.ZERO
	var want_yaw := 0.0
	var want_pitch := 0.0
	if peak.player != null:
		var me := peak.near_p
		var d := me - Vector2(rest.x, rest.y)
		if d.length() < float(how.get("reach", 60.0)):
			# THE WHOLE SOCKET (note 209, the scene review r2: "the eyes move only about 30 px inside a socket about 200
			# px wide"): across and up each on its own, `slide_x` and `slide_y` (else `slide`) at most, reached when the
			# climber is `span` m off that way, kept inside that ellipse. (Taking the direction whole, a climber far
			# below moved the eye almost only down, and west to east hardly at all.)
			var sx := float(how.get("slide_x", how.get("slide", 0.2)))
			var sy := float(how.get("slide_y", how.get("slide", 0.2)))
			var span := maxf(0.5, float(how.get("span", 8.0)))
			var o := Vector2(sx * clampf(d.x / span, -1.0, 1.0), sy * clampf(d.y / span, -1.0, 1.0))
			var e := Vector2(o.x / maxf(sx, 0.001), o.y / maxf(sy, 0.001)).length()
			want_off = o / e if e > 1.0 else o
			var deep := maxf(0.5, -rest.z + float(how.get("deep", 1.0)))  # (how far in front of it his middle is)
			var turn := float(how.get("turn", 0.45))
			want_yaw = clampf(atan2(d.x, deep), -turn, turn)
			want_pitch = clampf(-atan2(d.y, deep), -turn, turn)
	var k := 1.0 - exp(-delta * float(how.get("rate", 1.4)))
	st.off = (st.off as Vector2).lerp(want_off, k)
	st.yaw = lerpf(float(st.yaw), want_yaw, k)
	st.pitch = lerpf(float(st.pitch), want_pitch, k)
	var off: Vector2 = st.off
	n.position = rest + Vector3(off.x, off.y, 0.0)
	var r0: Vector3 = st.rot
	n.rotation = Vector3(r0.x + float(st.pitch), r0.y + float(st.yaw), r0.z)
	if st.light != null and is_instance_valid(st.light):
		(st.light as Node3D).position = (st.light_at as Vector3) + Vector3(off.x, off.y, 0.0)


## A LEVER A HAND TAKES AND DRAWS OVER (playtest note 72, Parker 11-13: "make it so you
## have to pull the lever to start the cart, regardless of if you are in the cart. If you
## pull the lever it goes. It controls like the chair whaere you are hlding the activated
## limb"). It is taken as the arena's chair is: by the limb whose button is DOWN, when that
## hand or foot comes to its grip, and it is kept for as long as the button is held. While
## it is held it follows the hand round its pivot, between its two notches. Drawn all the
## way it drops into the second notch with a clunk and starts its mover, and stays there
## until the mover is home again. Let go short of that and it springs back. It stands
## behind the climb and is never solid: nothing sticks to it and nothing is stopped by it.
## THE HAND IS ON THE HANDLE (playtest three, note 177, Parker 11-28: "make it so when you attach to
## the handles of thing, you actually are attached, not using telekinesis"). It used to follow the hand
## from up to 0.8 m away. Now taking it pins the hand to its grip (THE GRIP ARM below): the lever is a
## light body turning on its pivot, the hand carried with it, and it turns only as the hand drags it.
## Let go of the button and the hand lets go of it, as before.
const LEVER_TAKE := 0.3  # m: a held hand this near the grip takes it
const LEVER_SPRING := 12.0  # 1/s: how fast it springs back
const LEVER_CHOCK_M := 0.42  # m: how far the rod draws the chock out, the lever fully over
var levers: Array = []


func _build_lever(a: Dictionary, def: Dictionary, root: Node3D) -> void:
	var at := Peak.v2(def.at)
	var length := float(def.len)
	var z := float(def.get("z", -0.45))
	var base: Node3D = Peak.kit(str(def.get("base", "")))
	if base == null:
		# (a stand-in until the Kit's quadrant lands: a plain block where the pivot is)
		base = LuchaKit.box(Vector3(0.6, 0.3, 0.22), Color("#3A3F4A"))
		base.position.y = 0.15
	var base_at := Node3D.new()
	base_at.position = Vector3(at.x, at.y, z)
	base_at.add_child(base)
	root.add_child(base_at)
	# THE ROD AND THE CHOCK (the Kit's base carries them as its own object): the rod runs
	# from the lever to a chock under the cart's near wheel. Drawing the lever over draws
	# the chock out from under the wheel, and it goes back with the lever.
	var rod := base.find_child("stn_lever_rod", true, false) as Node3D
	var turn := Node3D.new()  # the arm turns about the pivot
	turn.position = Vector3(at.x, at.y, z)
	var arm: Node3D = Peak.kit(str(def.get("arm", "")))
	if arm == null:
		# (a stand-in until the Kit's arm lands: an iron bar with a red grip on its top)
		arm = Node3D.new()
		var bar := LuchaKit.box(Vector3(0.09, length, 0.09), Color("#6A7078"))
		bar.position.y = length * 0.5
		arm.add_child(bar)
		var grip := LuchaKit.box(Vector3(0.14, float(def.get("grip", 0.4)), 0.14), Color("#C8322E"))
		grip.position.y = length - float(def.get("grip", 0.4)) * 0.5
		arm.add_child(grip)
	turn.add_child(arm)
	root.add_child(turn)
	var rest := deg_to_rad(float(def.get("rest", 12.0)))
	turn.rotation.z = rest
	levers.append({"id": str(def.id), "area": str(a.id), "at": at, "len": length, "grip": float(def.get("grip", 0.4)),
		"rest": rest, "pull": deg_to_rad(float(def.get("pull", -12.0))), "ang": rest, "starts": str(def.get("starts", "")),
		"limb": -1, "thrown": false, "turn": turn, "rod": rod, "rod_x": rod.position.x if rod != null else 0.0,
		"arm": _grip_arm(root, _anchors[a.id], at, rest, Vector3(0.0, length - float(def.get("grip", 0.4)) * 0.5, 0.0)), "g": {}})


## Where a lever's handle is (the middle of its grip), in the course's metres.
func lever_handle(lv: Dictionary) -> Vector2:
	var r := float(lv.len) - float(lv.grip) * 0.5
	return (lv.at as Vector2) + Vector2(-sin(float(lv.ang)), cos(float(lv.ang))) * r


func _tick_levers(delta: float) -> void:
	var c := peak.player
	for lv: Dictionary in levers:
		if not bool(peak._area_active.get(lv.area, true)):
			if not (lv.g as Dictionary).is_empty():
				_grip_drop(lv.g)  # (the code review, 12-17: its area fell asleep with a hand still pinned to it, as the winch already lets go)
				lv.limb = -1
			continue
		var m: Dictionary = movers.get(lv.starts, {})
		var rest := float(lv.rest)
		var pull := float(lv.pull)
		var held := -1
		if c != null and c.state == Climber.State.LIVE and c.knockout_left <= 0.0:
			held = c.active_limb()
		var want := rest
		if bool(lv.thrown):
			# In its second notch until what it started is home again.
			want = pull
			lv.limb = -1
			_grip_drop(lv.g)
			if m.is_empty() or (not bool(m.run) and float(m.arrived) < 0.0 and float(m.dist) <= 0.0 and not bool(m.get("pulled", false))):
				lv.thrown = false
				peak.audio.play("lever_clunk", lever_handle(lv), -5.0)
		else:
			if int(lv.limb) >= 0 and (held != int(lv.limb) or not _grip_ok(lv.g)):
				_grip_drop(lv.g)  # the button came up: the hand lets go and it springs back
				lv.limb = -1
			if int(lv.limb) < 0 and held >= 0:
				# along the grip: its top `grip` metres
				var dir := Vector2(-sin(float(lv.ang)), cos(float(lv.ang)))
				var h := peak.local_of(c.limb_end(held))
				var along := clampf((h - (lv.at as Vector2)).dot(dir), float(lv.len) - float(lv.grip), float(lv.len))
				if h.distance_to((lv.at as Vector2) + dir * along) <= LEVER_TAKE:
					lv.g = _grip_take(lv.arm, c, held, Vector3(0.0, along, 0.0))
					if not (lv.g as Dictionary).is_empty():
						lv.limb = held
						Sound.play_at("grip", Vector3(c.limb_end(held).x, c.limb_end(held).y, 0), -2.0)
			if int(lv.limb) >= 0:
				want = _grip_turn(lv.g, delta, minf(rest, pull), maxf(rest, pull))
		if int(lv.limb) >= 0:
			lv.ang = want  # (the hand turns it)
		else:
			lv.ang = lerp_angle(float(lv.ang), want, 1.0 - exp(-delta * LEVER_SPRING))
		if not bool(lv.thrown) and int(lv.limb) >= 0 and absf(float(lv.ang) - pull) < 0.025:
			# all the way: into the second notch
			lv.ang = pull
			lv.thrown = true
			lv.limb = -1
			_grip_drop(lv.g)
			peak.audio.play("lever_clunk", lever_handle(lv), 0.0)
			if not m.is_empty():
				m["pulled"] = true
		if int(lv.limb) < 0:
			_grip_steer(lv.arm, float(lv.ang), delta)  # (nobody has it: the arm is turned where the lever is)
		(lv.turn as Node3D).rotation.z = float(lv.ang)
		if lv.rod != null and not is_equal_approx(rest, pull):
			(lv.rod as Node3D).position.x = float(lv.rod_x) + LEVER_CHOCK_M * clampf((rest - float(lv.ang)) / (rest - pull), 0.0, 1.0)


## THE WINCH THAT RIDES ITS LIFT (playtest note 25; Parker 11-13: "stand in the elevator and
## spin the winch"; "it connects to the hand like the chair does"). The handle is taken by
## the limb whose button is held, when that hand comes within LEVER_TAKE of it, and kept
## while the button is held; every bit the crank turns (either way) winds the lift up.
## THE HAND IS ON THE HANDLE (note 177, Parker 11-28: "you actually are attached, not using
## telekinesis"): taken, the hand is pinned to the crank's grip, a light arm turning on the hub
## (THE GRIP ARM), so the hand is carried round the circle and the crank turns only as the hand
## drags it. A plain stand-in (a hub, an arm, a red grip) until its model lands.
## THE CAGE'S OWN CRANK (note 177, aguas_winch_cage remade, 833bbea5): when the mover's model has its crank
## (`<model>_winch`: hub, spokes, rim, the iron arm to r 0.35 and the turned grip, made in the cage's own frame,
## pivot (0.45, 1.5) along z) it is hung on the arm in place of the stand-in drum, bar and red grip, so the arm's
## turn turns it about its pivot; and its pinion (`<model>_pinion`, about x through y 1.5, z -1.196) turns on the
## shaft's rack as the lift rises, by -(the rise) / WINCH_PINION_R rad. The hand's pin is on the model's grip:
## (0.45, 1.5) + 0.35 along the arm, (0.80, 1.5) at angle 0, the winch's own `at` and `r`.
const WINCH_PINION_R := 0.119  # m: the pinion's pitch radius on the rack
const WINCH_PINION_AT := Vector3(0.0, 1.5, -1.196)  # its axle, in the cage's frame


## `to`'s transform in `from`'s frame (to is somewhere under from).
static func _xf_under(from: Node3D, to: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var n: Node = to
	while n != null and n != from:
		if n is Node3D:
			xf = (n as Node3D).transform * xf
		n = n.get_parent()
	return xf


func _build_winch(m: Dictionary, a: Dictionary) -> void:
	var w: Dictionary = (m.def as Dictionary).winch
	var r := float(w.get("r", 0.35))
	var at := Peak.v2(w.at)
	var hub := Node3D.new()
	hub.position = Vector3(at.x, at.y, -0.15)
	var arm := Node3D.new()
	hub.add_child(arm)
	(m.nodes[0] as Node3D).add_child(hub)
	var body: Node3D = m.nodes[0]
	var model := str((m.def as Dictionary).get("model", ""))
	var vis: Node3D = m.vis
	var crank: Node3D = vis.find_child(model + "_winch", true, false) as Node3D if model != "" and vis != null else null
	if crank != null:
		# the model's crank onto the arm, where it was (so its pivot sits on the arm's)
		var in_body := _xf_under(body, crank)
		crank.get_parent().remove_child(crank)
		arm.add_child(crank)
		crank.transform = (hub.transform * arm.transform).affine_inverse() * in_body
		m["w_model"] = crank
		var pinion := vis.find_child(model + "_pinion", true, false) as Node3D
		if pinion != null:
			var pivot := Node3D.new()
			pivot.name = "pinion_axle"
			pinion.get_parent().add_child(pivot)
			pivot.position = WINCH_PINION_AT
			var keep := pinion.transform
			pinion.get_parent().remove_child(pinion)
			pivot.add_child(pinion)
			pinion.transform = Transform3D(keep.basis, keep.origin - WINCH_PINION_AT)
			m["w_pinion"] = pivot
	else:
		var drum := LuchaKit.cyl(0.16, 0.3, Color("#4A4F58"), Vector3.ZERO, Vector3.BACK)
		hub.add_child(drum)
		var bar := LuchaKit.box(Vector3(r, 0.07, 0.07), Color("#6A7078"))
		bar.position = Vector3(r * 0.5, 0, 0.12)
		arm.add_child(bar)
		var grip := LuchaKit.cyl(0.06, 0.32, Color("#C8322E"), Vector3(r, 0, 0.22), Vector3.BACK)
		arm.add_child(grip)
	m["w_arm"] = arm
	m["w_ang"] = 0.0
	m["w_limb"] = -1
	m["w_turned"] = 0.0
	m["w_body"] = _grip_arm((m.nodes[0] as Node3D).get_parent(), m.nodes[0], winch_hub(m), 0.0, Vector3(r, 0.0, 0.0))
	m["w_g"] = {}


## Where a winch's hub and handle are, in the course's metres.
func winch_hub(m: Dictionary) -> Vector2:
	return (m.home as Vector2) + (m.offset as Vector2) + Peak.v2((m.def as Dictionary).winch.at)


func winch_handle(m: Dictionary) -> Vector2:
	var r := float((m.def as Dictionary).winch.get("r", 0.35))
	return winch_hub(m) + Vector2(cos(float(m.w_ang)), sin(float(m.w_ang))) * r


func _tick_winches() -> void:
	var c := peak.player
	var dt := 1.0 / float(Engine.physics_ticks_per_second)
	for m: Dictionary in _winch_movers:
		if not bool(m.active):
			if not (m.w_g as Dictionary).is_empty():
				_grip_drop(m.w_g)
				m.w_limb = -1
			continue
		var held := -1
		if c != null and c.state == Climber.State.LIVE and c.knockout_left <= 0.0:
			held = c.active_limb()
		var limb := int(m.w_limb)
		if limb >= 0 and (held != limb or not _grip_ok(m.w_g)):
			_grip_drop(m.w_g)
			m.w_limb = -1
			limb = -1
		if limb < 0 and held >= 0 and peak.local_of(c.limb_end(held)).distance_to(winch_handle(m)) <= LEVER_TAKE:
			var r := float((m.def as Dictionary).winch.get("r", 0.35))
			m.w_g = _grip_take(m.w_body, c, held, Vector3(r, 0.0, 0.0))
			if not (m.w_g as Dictionary).is_empty():
				m.w_limb = held
				limb = held
				Sound.play_at("grip", Vector3(c.limb_end(held).x, c.limb_end(held).y, 0), -2.0)
		if limb >= 0:
			var want := _grip_turn(m.w_g, dt, -INF, INF)
			var d := angle_difference(float(m.w_ang), want)
			m.w_ang = want
			m.w_turned = float(m.w_turned) + absf(d)
			# the pawl clicks every quarter turn
			m["w_click"] = float(m.get("w_click", 0.0)) + absf(d)
			if float(m.w_click) > PI * 0.5:
				m.w_click = 0.0
				peak.audio.play("lever_clunk", winch_hub(m), -14.0, 1.6)
		else:
			_grip_steer(m.w_body, float(m.w_ang), dt)  # (let go, the crank stays where it was left)
		(m.w_arm as Node3D).rotation.z = float(m.w_ang)
		if m.has("w_pinion"):
			var rise := float(m.get("prog", 0.0)) * Peak.v2((m.mo as Dictionary).to).length()
			(m.w_pinion as Node3D).rotation.x = -rise / WINCH_PINION_R


## THE GRIP ARM (note 177): the part of a lever or a crank the hand is on. A light body that touches
## nothing, pinned at its pivot to what it stands on (the area's anchor, or the lift it rides) from the
## start, and, while it is taken, pinned to the hand's end at its grip, so the hand can only go round the
## pivot and the arm turns only as the hand drags it. While nobody has it, it is turned where its lever or
## crank is (_grip_steer). `grip` is the grip's middle in the arm's own frame (its x along a crank's arm;
## its y up a lever). The hand is never left off its grip: taken up to LEVER_TAKE from it, its pin starts
## where the hand is and slides along to the grip in a few hundredths of a second (GRIP_SLIDE).
## (It is not a hold: the climber holds nothing, so a rope near it never takes the hand off it: the
## ropes leave a steered limb alone, and the arm is only kept while the button is down.)
## (Always a moving body, never frozen between takes: a pin made to a frozen body, then freed, was not
## there at all on Jolt, and the arm went wherever the hand dragged it.)
const GRIP_SLIDE := 4.0  # m/s: the hand's pin slides onto the grip
const GRIP_STRETCH := 0.4  # m: a hand further than this off its pin (the solver gave way) lets go
## PULLED PAST YOUR REACH YOU LET GO (CODE-ZONES' torn-body guard knocks you out once a joint is 0.5 m open for
## 0.15 s): a hand on a grip lets go of it as soon as any of the climber's joints is GRIP_TEAR open, as a hold
## gives way before the body does.
const GRIP_TEAR := 0.35  # m
const GRIP_SNUG := 0.015  # m: a hand this near its pin is on it
const GRIP_PULL_BACK := 0.5  # of what it is off its pin, made good each tick
const GRIP_FIX_MAX := 4.0  # m/s: at most
static var grip_mass := 1.2  # kg (a static var: the probe tries others)


func _grip_arm(root: Node3D, on: CollisionObject3D, pivot: Vector2, ang: float, grip: Vector3) -> RigidBody3D:
	var rb := RigidBody3D.new()
	rb.collision_layer = 0
	rb.collision_mask = 0
	rb.mass = grip_mass
	rb.gravity_scale = 0.0
	rb.can_sleep = false
	rb.axis_lock_linear_z = true
	rb.axis_lock_angular_x = true
	rb.axis_lock_angular_y = true
	rb.angular_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	rb.angular_damp = 3.0
	# Its middle is its pivot, and it turns like a bar of its own length: with the middle out at the grip (a
	# small ball's), the pin at the pivot pulled on a body with next to no turn in it, and the solver let the
	# arm wander half a metre off its pivot.
	rb.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	rb.center_of_mass = Vector3.ZERO
	var turn := maxf(0.02, grip_mass * grip.length_squared() * 0.4)
	rb.inertia = Vector3(turn, turn, turn)
	var cs := CollisionShape3D.new()
	var sp := SphereShape3D.new()
	sp.radius = 0.06
	cs.shape = sp
	cs.position = grip
	rb.add_child(cs)
	rb.set_meta("no_weld", true)
	rb.set_meta("crunch_ignore", true)
	root.add_child(rb)
	var w := peak.world_of(pivot)
	rb.global_transform = Transform3D(Basis(Vector3.BACK, ang), Vector3(w.x, w.y, 0.0))
	Climber.sync_server(rb)
	Climber.sync_server(on)
	var hub := _new_joint()
	PhysicsServer3D.joint_make_pin(hub, on.get_rid(), on.to_local(Vector3(w.x, w.y, 0.0)), rb.get_rid(), Vector3.ZERO)
	rb.set_meta("hub_joint", hub)
	return rb


## Nobody has it: turn it to `ang` (a turn rate, never a move).
func _grip_steer(rb: RigidBody3D, ang: float, dt: float) -> void:
	if rb == null or not is_instance_valid(rb):
		return
	var av := angle_difference(rb.global_rotation.z, ang) * 0.5 / maxf(dt, 0.001)
	PhysicsServer3D.body_set_state(rb.get_rid(), PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, Vector3(0.0, 0.0, av))


## Take it: limb `limb`'s end pinned to the arm where it is (the pin then slides onto the grip).
func _grip_take(rb: RigidBody3D, c: Climber, limb: int, grip: Vector3) -> Dictionary:
	if rb == null or not is_instance_valid(rb):
		return {}
	var end: RigidBody3D = c.bodies[c.limbs[limb].def.end]
	var from := rb.to_local(end.global_position)
	from.z = 0.0
	var hand := _new_joint()
	PhysicsServer3D.joint_make_pin(hand, end.get_rid(), Vector3.ZERO, rb.get_rid(), from)
	return {"rb": rb, "hand": hand, "at": from, "grip": grip, "end": end, "c": c}


func _grip_ok(g: Dictionary) -> bool:
	if g.is_empty() or not is_instance_valid(g.end) or not is_instance_valid(g.c) or (g.c as Climber).removed:
		return false
	var rb: RigidBody3D = g.rb
	if (g.c as Climber).worst_joint_gap() > GRIP_TEAR:
		grip_tears += 1
		return false
	return (g.end as RigidBody3D).global_position.distance_to(rb.global_transform * (g.at as Vector3)) < GRIP_STRETCH


var grip_tears := 0  # (for the probes: how many times a hand was pulled off a grip past its reach)


## The arm's angle now (its pin sliding on to the grip), kept between lo and hi (a lever's notches).
func _grip_turn(g: Dictionary, dt: float, lo: float, hi: float) -> float:
	if g.is_empty():
		return 0.0
	var rb: RigidBody3D = g.rb
	var at: Vector3 = g.at
	if at.distance_to(g.grip) > 0.001:
		# (made again where it has slid to: on Jolt a pin's own point can't be moved once it is made)
		g.at = at.move_toward(g.grip, GRIP_SLIDE * dt)
		_release_joint(g.hand)
		g.hand = _new_joint()
		PhysicsServer3D.joint_make_pin(g.hand, (g.end as RigidBody3D).get_rid(), Vector3.ZERO, rb.get_rid(), g.at)
	# THE HAND KEPT ON ITS PIN: the climber's own pull on a steered hand is several body weights, and against it
	# the pin gave by a hand's width; what it gives is taken back here, as a speed toward the pin (never a move).
	var end: RigidBody3D = g.end
	var pin: Vector3 = rb.global_transform * (g.at as Vector3)
	var off := Vector2(pin.x - end.global_position.x, pin.y - end.global_position.y)
	if off.length() > GRIP_SNUG:
		var fix := (off * GRIP_PULL_BACK / maxf(dt, 0.001)).limit_length(GRIP_FIX_MAX)
		end.linear_velocity += Vector3(fix.x, fix.y, 0.0)
	var ang := rb.global_rotation.z
	if ang < lo or ang > hi:
		# Its stop: no turning on past it, and what it went past is turned back over the next ticks. (Never put
		# back by a move: the pins answer a move of the body with a throw.)
		var av := rb.angular_velocity.z
		av = minf(av, 0.0) - (ang - hi) * 0.5 / maxf(dt, 0.001) if ang > hi else maxf(av, 0.0) + (lo - ang) * 0.5 / maxf(dt, 0.001)
		PhysicsServer3D.body_set_state(rb.get_rid(), PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, Vector3(0.0, 0.0, av))
		ang = clampf(ang, lo, hi)
	return ang


func _grip_drop(g: Dictionary) -> void:
	if g.is_empty():
		return
	if (g.hand as RID).is_valid():
		_release_joint(g.hand)
	g.clear()


## Where a grip arm's grip is now, in the course's metres (for the probes: the hand on the grip).
func grip_point(g: Dictionary) -> Vector2:
	if g.is_empty():
		return Vector2.INF
	var p: Vector3 = (g.rb as RigidBody3D).global_transform * (g.grip as Vector3)
	return peak.local_of(Vector2(p.x, p.y))


## THE DYNAMITE RUNG (playtest note 58; Parker 11-13: "make the second one from the top a
## stick of dynamite and explode if you hold it, it's fuse lights and it fuckin blows up").
## A hold of type "dynamite": touched, its fuse burns `fuse` s (a spark running along it, the
## stick shaking), and letting go does not stop it. Then it blows: smoke, flying sparks and
## dust, a flash, a bang and a jolt of the camera; everything of the climber within
## BLAST_R is thrown away from it, and the climber is knocked out if any part of it is within
## BLAST_KO (holding it, certainly). The stick is gone, and a fresh one is there `respawn` s
## later. A plain red stand-in (a stick, a fuse) until its model lands.
const BLAST_R := 2.6
const BLAST_KO := 1.3
const BLAST_V := 7.0  # m/s at the middle, falling to 0 at BLAST_R


func _build_dynamite(h: Dictionary) -> void:
	var body: Node3D = h.body
	var mid := _hold_middle(body)
	var stick := Node3D.new()
	stick.position = Vector3(mid.x, mid.y, 0.0)
	# (note 266: a hold may name its own `model`: the forge's heap wears `forja_dynamite_pile` once it lands; `foot`: the
	# model's origin on the outline's lowest point, not its middle)
	var want := str((h.def as Dictionary).get("model", "forja_dynamite_stick"))
	var made: Node3D = Peak.kit(want)
	if made == null and want != "forja_dynamite_stick":
		made = Peak.kit("forja_dynamite_stick")
	elif made != null and bool((h.def as Dictionary).get("foot", false)):
		var pts: PackedVector2Array = body.get_meta("peak_pts", PackedVector2Array())
		var lo := INF
		for p2 in pts:
			lo = minf(lo, p2.y)
		if lo < INF:
			stick.position.y = lo
	if made != null:
		stick.add_child(made)
	else:
		stick.add_child(LuchaKit.cyl(0.13, 0.82, Color("#C8322E"), Vector3.ZERO, Vector3.RIGHT))
		for e in [-0.25, 0.25]:
			stick.add_child(LuchaKit.cyl(0.135, 0.06, Color("#2E2A2C"), Vector3(e, 0, 0), Vector3.RIGHT))  # its paper bands
		var fuse := LuchaKit.box(Vector3(0.3, 0.03, 0.03), Color("#3A2E26"), Vector3(0.52, 0.08, 0.0))
		fuse.rotation.z = 0.6
		stick.add_child(fuse)
	body.add_child(stick)
	(h.vis as Node3D).visible = false
	h["stick"] = stick
	h["mid"] = mid
	h["home"] = Vector2(stick.position.x, stick.position.y)  # (where the drawing stands: its foot on the floor for a `foot` model)


func _tick_dynamite(h: Dictionary, t: float) -> void:
	if not h.has("stick"):
		_build_dynamite(h)
	var body: CollisionObject3D = h.body
	var stick: Node3D = h.stick
	var mid: Vector2 = h.mid
	var home: Vector2 = h.get("home", mid)
	var def: Dictionary = h.def
	var lit := float(h.get("lit_at", -1.0))
	if float(h.get("back_at", -1.0)) >= 0.0:
		if t >= float(h.back_at) and _spot_clear(h):
			h.back_at = -1.0
			body.collision_layer = int(h.layer)
			stick.visible = true
			stick.scale = Vector3.ONE * 0.05
			stick.create_tween().tween_property(stick, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		return
	if lit < 0.0:
		return
	var fuse := float(def.get("fuse", 1.0))
	var f := clampf((t - lit) / maxf(fuse, 0.05), 0.0, 1.0)
	stick.position = Vector3(home.x + randf_range(-1.0, 1.0) * 0.04 * f, home.y + randf_range(-1.0, 1.0) * 0.04 * f, 0.0)
	if t >= float(h.get("spark_at", 0.0)):
		h["spark_at"] = t + 0.05
		# (12-02, Parker: the spark burns down the fuse INTO the stick, ending at the east crimp, about (0.31, 0.02))
		var at := mid + Vector2(0.62 - 0.31 * f, 0.22 - 0.20 * f)
		if def.has("spark"):
			at = home + _along_line(def.spark, f)  # (note 266: the heap's lit fuse, tip to crimp, in the model's own metres)
		peak.zones.burst(at, "sparks", 0.35)
	if f < 1.0:
		return
	# it blows
	h["lit_at"] = -1.0
	h["back_at"] = t + float(def.get("respawn", 10.0))
	_release_from([body])
	body.collision_layer = 0
	stick.visible = false
	stick.position = Vector3(home.x, home.y, 0.0)
	for k in ["smoke", "dust", "sparks", "sparks"]:
		peak.zones.burst(mid, k, 2.6)
	peak.zones.flash = maxf(peak.zones.flash, 0.7)
	peak.cam_kick = 0.6
	peak.audio.play("rock_crumble", mid, 6.0, 0.7)
	peak.audio.play("cart_crash", mid, 6.0, 0.6)
	var c := peak.player
	if c == null or c.state != Climber.State.LIVE:
		return
	var nearest := INF
	for b: RigidBody3D in c.bodies.values():
		nearest = minf(nearest, peak.local_of(Climber.pos2(b)).distance_to(mid))
	# The whole climber is thrown one way, away from the stick through its middle (thrown
	# part by part, the parts either side of the stick cancelled each other out).
	# A LAUNCH STICK (12-02 solo test, Parker of 6.7: "a bunch of dynamite on the ground that you blow up to give yourself
	# some upward momentum"): `lift` throws you up (a little sideways, away from it), at up to `power` m/s within `reach`
	# m, and `ko` false never knocks you out.
	var r := float(def.get("reach", BLAST_R))
	if nearest < r:
		var com := peak.local_of(c.centre_of_mass())
		var away := (com - mid).normalized() if com.distance_to(mid) > 0.05 else Vector2.UP
		var dir := Vector3(away.x, away.y + 0.35, 0.0).normalized()
		if bool(def.get("lift", false)):
			dir = Vector3(clampf(away.x, -1.0, 1.0) * 0.18, 1.0, 0.0).normalized()
		var push := dir * float(def.get("power", BLAST_V)) * (1.0 - nearest / r)
		for b: RigidBody3D in c.bodies.values():
			if bool(def.get("lift", false)):
				b.linear_velocity.y = maxf(b.linear_velocity.y, 0.0)  # (falling onto it doesn't eat the throw)
			b.linear_velocity += push
	if bool(def.get("ko", true)) and nearest < BLAST_KO and c.knockout_left <= 0.0:
		_ko_wait = 2.5
		c.knock_out()
		peak.audio.play("knock_out_bonk", mid, 3.0)
	blasts += 1


var blasts := 0  # (for the probes: how many sticks have blown)


## A point `f` (0..1) of the way along a polyline of [x, y] (or [x, y, z]) points, by length.
func _along_line(pts: Array, f: float) -> Vector2:
	if pts.is_empty():
		return Vector2.ZERO
	var total := 0.0
	for i in range(1, pts.size()):
		total += Vector2(pts[i][0], pts[i][1]).distance_to(Vector2(pts[i - 1][0], pts[i - 1][1]))
	var want := clampf(f, 0.0, 1.0) * total
	for i in range(1, pts.size()):
		var a := Vector2(pts[i - 1][0], pts[i - 1][1])
		var b := Vector2(pts[i][0], pts[i][1])
		var d := a.distance_to(b)
		if want <= d and d > 0.0:
			return a.lerp(b, want / d)
		want -= d
	return Vector2(pts[-1][0], pts[-1][1])


## A GRIP BREAKS BEFORE THE BODY DOES (Parker 11-12: "a certain amount of force should
## break your welds ... if I grip a moving thing, it pulls me and stretches me across the
## map instead of me losing my grip on something"). When the climber's joints are pulled
## open, a grip lets go. THE MOVING THING WINS: the grip that goes is the one on whatever
## is moving least (the dock you stand on when you take a gondola's rail, the wall your
## hand brushes while you ride a lift), so you go with the ride. Stretched only by its
## own swinging on fixed holds, nothing breaks: that's the climber's own doing.
const STRAIN_GAP := 0.07  # joints open this far (m) for STRAIN_S, or STRAIN_SNAP at once
const STRAIN_SNAP := 0.12
const STRAIN_S := 0.05
var _strain_t := 0.0


func _tick_strain(delta: float) -> void:
	var c := peak.player
	if c == null or c.state != Climber.State.LIVE:
		return
	var slowest := -1
	var slowest_v := INF
	var fastest_v := 0.0
	var stuck := 0
	var vs: Array = []
	for i in c.limbs.size():
		if c.limbs[i].grab_other == null:
			continue
		stuck += 1
		var vv: Vector3 = (c.bodies[c.limbs[i].def.end] as RigidBody3D).linear_velocity
		var v := vv.length()
		vs.append(vv)
		fastest_v = maxf(fastest_v, v)
		if v < slowest_v:
			slowest_v = v
			slowest = i
	# (How differently the grips move: two things going opposite ways at one speed differ
	# as much as one moving and one still. Speeds alone called that "no strain" (note 83).)
	var apart := 0.0
	for x in vs.size():
		for y in range(x + 1, vs.size()):
			apart = maxf(apart, ((vs[x] as Vector3) - (vs[y] as Vector3)).length())
	if stuck < 2 or fastest_v < 0.4 or apart < 0.3:
		_strain_t = 0.0
		return
	var gap := c.worst_joint_gap()
	if gap < STRAIN_GAP:
		_strain_t = 0.0
		return
	_strain_t += delta
	if gap < STRAIN_SNAP and _strain_t < STRAIN_S:
		return
	_strain_t = 0.0
	# HELD BETWEEN TWO MOVING THINGS (playtest note 83; Parker 11-13: "when 2 things are
	# grabbed and moving, the one higher up should have priority, or the one you have more
	# limbs connected to"; settled: "More limbs first"). The limbs are sorted by what they
	# hold. When two or more of those things are moving, the one that loses is the one with
	# FEWER of your limbs on it, and on a tie the LOWER one; every limb on it lets go
	# together. With only one thing moving, the moving thing wins as before (below).
	var things := _held_things(c)
	var moving: Array = []
	for th: Dictionary in things.values():
		if float(th.v) >= STRAIN_MOVING:
			moving.append(th)
	if moving.size() >= 2:
		var lose: Dictionary = {}
		for th: Dictionary in moving:
			if lose.is_empty() or (th.limbs as Array).size() < (lose.limbs as Array).size() \
					or ((th.limbs as Array).size() == (lose.limbs as Array).size() and float(th.y) < float(lose.y)):
				lose = th
		var first: int = (lose.limbs as Array)[0]
		var at0 := peak.local_of(c.limb_end(first))
		last_strain = ["two moving", lose.limbs.duplicate(), things.values().map(func(th): return [th.limbs, snappedf(float(th.v), 0.01), snappedf(float(th.y), 0.01)])]
		var sound0 := _rope_sound(c.limbs[first].grab_other)  # (read before the release empties it: a chain let go here sounded like a rope)
		for i: int in lose.limbs:
			c.release(i)
			c.limbs[i].regrip = 0.5
		Sound.play_at("grip", Vector3(c.limb_end(first).x, c.limb_end(first).y, 0), -2.0)
		peak.audio.play(sound0, at0, -6.0)
		return
	var at := peak.local_of(c.limb_end(slowest))
	var sound := _rope_sound(c.limbs[slowest].grab_other)
	last_strain = ["slowest", [slowest], things.values().map(func(th): return [th.limbs, snappedf(float(th.v), 0.01), snappedf(float(th.y), 0.01)])]
	c.release(slowest)
	c.limbs[slowest].regrip = 0.5
	Sound.play_at("grip", Vector3(c.limb_end(slowest).x, c.limb_end(slowest).y, 0), -2.0)
	peak.audio.play(sound, at, -6.0)


const STRAIN_MOVING := 0.4  # m/s: a held thing moving at least this fast counts as moving
var last_strain: Array = []  # (for the batteries: what the strain rule last did and why)


## What the climber's limbs hold, thing by thing: a mover is one thing however many bodies
## it is made of; anything else is itself. {key: {"limbs": [limb indices], "v": how fast
## the thing itself moves (m/s; a mover by its own speed and turn, a loose body by its
## velocity, anything fixed 0: the hands on it lag behind it, so they don't say), "y": how
## high the held points are (the mean)}}.
func _held_things(c: Climber) -> Dictionary:
	var out := {}
	for i in c.limbs.size():
		var o = c.limbs[i].grab_other
		if o == null or not is_instance_valid(o):
			continue
		var m = _mover_of.get((o as Object).get_instance_id())
		var key: String = ("m:" + str(m.id)) if m != null else ("b:%d" % (o as Object).get_instance_id())
		if not out.has(key):
			out[key] = {"limbs": [], "v": 0.0, "y": 0.0}
		var end: RigidBody3D = c.bodies[c.limbs[i].def.end]
		(out[key].limbs as Array).append(i)
		var v := 0.0
		if m != null:
			var r := Vector2(end.global_position.x, end.global_position.y).distance_to(Vector2((o as Node3D).global_position.x, (o as Node3D).global_position.y))
			v = float(m.get("speed", 0.0)) + float(m.get("spin", 0.0)) * r
		elif o is RigidBody3D:
			v = Vector2((o as RigidBody3D).linear_velocity.x, (o as RigidBody3D).linear_velocity.y).length()
		out[key].v = maxf(float(out[key].v), v)
		out[key].y = float(out[key].y) + end.global_position.y
	for th: Dictionary in out.values():
		th.y = float(th.y) / float((th.limbs as Array).size())
	return out


## A CRUNCH KNOCKS YOU OUT (playtest notes 49 and 78; Parker 11-13, of the temple's gears:
## "Make them knock you out if you get crunched by them"; of El Pilon's sheave: "Make it
## knock you out if you get crunched"; settled: "Head or body only"). When the head, the
## chest or the hips are caught between a moving piece and anything solid (or between two
## moving pieces), you are knocked out, with the stars and the sound, and you drop. A trapped
## hand or foot slips free as before. One rule for gears, sheaves, pistons and counterweights.
## READ FROM THE CONTACTS (playtest three, note 208, Parker 11-28: "getting smooshed in the gears
## is supposed to knock you out, and it doesn't"). It used to need the two pieces INSIDE a small
## ball in the part, 38% of the way in at once; the solver pushes the part out long before, so you
## were squashed and squirted out and never knocked out. Now: the part is touched by two things
## pressing from opposite sides (their contact normals more than CRUNCH_APART apart), at least one
## of them a moving piece, for CRUNCH_S (a contact that blinks out for a tick or two, CRUNCH_GRACE,
## doesn't start it over). Riding a tooth, touching nothing else, is one side only: never a crunch.
## Resting against a wall while a piece carries you past it is one side too (the wall's), unless
## the piece is the other side, pressing you into it. The old ball is kept as well, for a piece
## driven right into you.
const CRUNCH_PARTS := ["head", "chest", "pelvis"]
const CRUNCH_IN := 0.62  # the ball's size against the part's own (a circle's radius, a box's shorter half)
const CRUNCH_S := 0.08  # s: held so long
const WAKE_S := 0.8  # s: a waking gear comes up to speed (and goes back to sleep) over this (note 246)
const SLAM_CRUSH_S := 0.25  # s: a slab that has just slammed into its stop is still "moving" this long (note 243)
const FLAP_SLOW_FROM := 15.0  # degrees: a flap closes slowly from here (its motion's `slow`; note 300)
const CRUNCH_GRACE := 0.04  # s: a squeeze that lets up no longer than this still counts as held
const CRUNCH_MOVING := 0.15  # m/s or rad/s: a piece moving this much is moving
const CRUNCH_APART := 120.0  # degrees: two contacts' normals at least this far apart press from opposite sides
var _crunch_t := 0.0
var _crunch_miss := 0.0
var _crunch_q: PhysicsShapeQueryParameters3D = null
var _mover_of := {}  # a mover's body (instance id) -> the mover
var last_crunch := {}  # (for the probes: what the last crunch was read from)


func _mover_moving(m: Dictionary) -> bool:
	# (note 243: a slab that has just slammed into its stop still counts as moving for SLAM_CRUSH_S, so whoever is caught
	# in the slam is crushed, however short the contact)
	if peak.clock - float(m.get("slam_t", -99.0)) < SLAM_CRUSH_S:
		return true
	return float(m.get("speed", 0.0)) > CRUNCH_MOVING or float(m.get("spin", 0.0)) > CRUNCH_MOVING


## What the crunch makes of something a part touches: "" (it doesn't count: a rope, a swing seat,
## the beetle, a climber's own piece), "moving" or "still".
func _crunch_side(o: Object) -> String:
	if o == null or not is_instance_valid(o) or not (o is Node):
		return ""
	var n := o as Node
	if n.has_meta(&"peak_rope") or n.has_meta(&"peak_swing") or n.has_meta(&"climber") or n.has_meta(&"crunch_ignore"):
		return ""
	var m = _mover_of.get(o.get_instance_id())
	if m != null:
		if (m as Dictionary).has("walk"):
			return ""  # (the cave's beetle throws you; he never crushes you: note 120)
		return "moving" if _mover_moving(m) else "still"
	if o is RigidBody3D and not (o as RigidBody3D).freeze:
		var rb := o as RigidBody3D
		return "moving" if Vector2(rb.linear_velocity.x, rb.linear_velocity.y).length() > CRUNCH_MOVING or absf(rb.angular_velocity.z) > CRUNCH_MOVING else "still"
	return "still"


## What a part touches, as the crunch reads it: [its normal, is it moving, the thing's name], ropes and the like left out.
func _contact_sides(b: RigidBody3D) -> Array:
	var sides: Array = []
	var st := PhysicsServer3D.body_get_direct_state(b.get_rid())
	if st == null:
		return sides
	for j in st.get_contact_count():
		var o: Object = st.get_contact_collider_object(j)
		var kind := _crunch_side(o)
		if kind == "":
			continue
		var n3 := st.get_contact_local_normal(j)
		var n := Vector2(n3.x, n3.y)
		if n.length() < 0.2:
			continue
		sides.append([n.normalized(), kind == "moving", _crunch_name(o)])  # (one mover is one thing, however many bodies)
	return sides


## Is any part of the climber, a hand or a foot too, caught between mover `m` and something else pressing from the other
## side? (The crunch's own test of "opposite sides", whatever the speed: a mover that asks can stop before it is a crunch.)
func _pinched_by(m: Dictionary) -> bool:
	var c := peak.player
	if c == null or c.state != Climber.State.LIVE:
		return false
	var apart := cos(deg_to_rad(CRUNCH_APART))
	for b: RigidBody3D in c.bodies.values():
		if not is_instance_valid(b) or b.global_position.distance_to((m.nodes[0] as Node3D).global_position) > 8.0:
			continue
		var sides := _contact_sides(b)
		for one: Array in sides:
			if one[2] != str(m.id):
				continue
			for two: Array in sides:
				if two[2] != str(m.id) and (one[0] as Vector2).dot(two[0]) <= apart:
					return true
	return false


## The part squeezed from opposite sides by what it touches (note 208), or "" if it isn't.
func _crunch_contacts(b: RigidBody3D) -> String:
	var sides := _contact_sides(b)  # [normal, moving, the thing]
	var apart := cos(deg_to_rad(CRUNCH_APART))
	for i in sides.size():
		for k in range(i + 1, sides.size()):
			if sides[i][2] == sides[k][2] or not (bool(sides[i][1]) or bool(sides[k][1])):
				continue
			if (sides[i][0] as Vector2).dot(sides[k][0]) <= apart:
				return "%s / %s" % [sides[i][2], sides[k][2]]
	return ""


func _crunch_name(o: Object) -> String:
	var m = _mover_of.get(o.get_instance_id())
	return str(m.id) if m != null else "%s#%d" % [(o as Node).name, o.get_instance_id()]


## NOWHERE TO BE STUCK FOR GOOD (note 277, Parker 12-07: "We dont want any place you can get infinitely stuck like this"):
## if the climber's chest or hips sit inside a moving piece's own shape for STUCK_S, they are knocked out and thrown
## clear of it, the way a crush is. (What the pocket sweep misses can't trap anyone.)
const STUCK_S := 2.0
var _stuck_t := 0.0


func _tick_stuck(delta: float) -> void:
	var c := peak.player
	if c == null or c.state != Climber.State.LIVE or c.knockout_left > 0.0:
		_stuck_t = 0.0
		return
	var space := (c.bodies["chest"] as RigidBody3D).get_world_3d().direct_space_state
	var inside: Dictionary = {}
	for pname in ["chest", "pelvis"]:
		var q := PhysicsPointQueryParameters3D.new()
		q.position = (c.bodies[pname] as RigidBody3D).global_position
		q.collision_mask = Climber.LAYER_WORLD
		for hit in space.intersect_point(q, 4):
			var o = hit.get("collider")
			if o != null and _mover_of.has((o as Object).get_instance_id()):
				inside = _mover_of[(o as Object).get_instance_id()]
	if inside.is_empty():
		_stuck_t = 0.0
		return
	_stuck_t += delta
	if _stuck_t < STUCK_S:
		return
	_stuck_t = 0.0
	var away := (peak.near_p - _mover_at(inside)).normalized()
	if away.length() < 0.5:
		away = Vector2.UP
	c.knock_out()
	for b: RigidBody3D in c.bodies.values():
		b.global_position += Vector3(away.x, away.y, 0.0) * 1.2
		b.linear_velocity = Vector3(away.x * 4.0, away.y * 4.0 + 1.0, 0.0)
		Climber.sync_server(b)
	last_crunch = {"how": "stuck", "mover": str(inside.get("id", ""))}


func _tick_crunch(delta: float) -> void:
	var c := peak.player
	if c == null or c.state != Climber.State.LIVE or c.knockout_left > 0.0 or _ko_wait > 0.0:
		_crunch_t = 0.0
		return
	if _crunch_q == null:
		_crunch_q = PhysicsShapeQueryParameters3D.new()
		_crunch_q.shape = SphereShape3D.new()
		_crunch_q.collision_mask = Climber.LAYER_WORLD
	var space := peak.get_world_3d().direct_space_state
	var geo: Dictionary = c.get("_shape_geo")
	var caught := ""
	var how := ""
	for pname: String in CRUNCH_PARTS:
		var b: RigidBody3D = c.bodies.get(pname)
		if b == null or not geo.has(pname):
			continue
		how = _crunch_contacts(b)
		if how != "":
			caught = pname
			break
		var g: Array = geo[pname]
		var r := 0.1
		match str(g[0]):
			"circle":
				r = float(g[1])
			"box":
				r = minf((g[1] as Vector2).x, (g[1] as Vector2).y)
			"capsule":
				r = float(g[3])
		(_crunch_q.shape as SphereShape3D).radius = maxf(0.03, r * CRUNCH_IN)
		_crunch_q.transform = Transform3D(Basis(), b.global_position)
		var moving := {}
		var still := 0
		for hit: Dictionary in space.intersect_shape(_crunch_q, 8):
			var kind := _crunch_side(hit.get("collider"))
			if kind == "moving":
				moving[_crunch_name(hit.get("collider"))] = true
			elif kind == "still":
				still += 1
		if moving.size() >= 2 or (moving.size() >= 1 and still >= 1):
			caught = pname
			how = "inside"
			break
	if caught == "":
		_crunch_miss += delta
		if _crunch_miss > CRUNCH_GRACE:
			_crunch_t = 0.0
		return
	_crunch_miss = 0.0
	_crunch_t += delta
	if _crunch_t < CRUNCH_S:
		return
	_crunch_t = 0.0
	_ko_wait = 2.5
	var at := peak.local_of(Climber.pos2(c.bodies[caught]))
	last_crunch = {"part": caught, "by": how, "at": at, "t": peak.clock}
	c.knock_out()
	peak.audio.play("knock_out_bonk", at, 3.0)
	peak.audio.play("rock_hit", at, 0.0, 0.8)
	peak.zones.burst(at, "dust", 0.8)
	crunches += 1


var crunches := 0  # (for the batteries: how many crunches have knocked the climber out)


## THE HAND TELLS YOU (playtest notes 84 and 95). Parker 11-13, of the timed ice: "make the
## glyph shiver harder until you loose grip". The button mark on a limb that holds timed
## ice shivers, harder as its seconds run out, until the hand lets go, and a little while
## that hand cannot grip again. The same mark buzzes while a limb is on metal that the
## lightning is about to take (`buzz`, set by the zones during the hum).
const SHIVER_MIN := 0.006  # m: the mark's shake as the hand takes the ice
const SHIVER_MAX := 0.05  # m: as the seconds run out
const SHIVER_AFTER := 0.008  # m: while the frozen hand can't grip again
const BUZZ := 0.03  # m: on metal during the hum
var buzz := {}  # limb index -> true while that limb is on metal under the hum
var _shivered := {}  # limb index -> true while its mark is shaken
var _cold_after := {}  # limb index -> until when it shivers after letting go of ice


func _frame_glyphs() -> void:
	var c := peak.player
	if c == null:
		return
	var glyphs: Array = c.get("_glyphs")
	if glyphs == null:
		return
	var t := peak.clock
	for i in mini(glyphs.size(), c.limbs.size()):
		var g = glyphs[i]
		if not is_instance_valid(g):
			continue
		var amp := 0.0
		var fast := false
		var o = c.limbs[i].grab_other
		if o != null and is_instance_valid(o) and (o as Node).has_meta("peak_hold") and _grip_on.get(i) == o:
			var h: Dictionary = (o as Node).get_meta("peak_hold")
			var limit := float((h.def as Dictionary).get("t", 0.0))
			if str(h.type) == "timed" and limit >= 1.8:
				var used := clampf(float(_grip_t.get(i, 0.0)) / maxf(limit, 0.05), 0.0, 1.0)
				amp = lerpf(SHIVER_MIN, SHIVER_MAX, used * used)
				_cold_after[i] = t + float((h.def as Dictionary).get("rearm", 0.6)) + 0.05
		elif t < float(_cold_after.get(i, -1.0)) and o == null:
			amp = SHIVER_AFTER
		if bool(buzz.get(i, false)):
			amp = maxf(amp, BUZZ)
			fast = true
		if amp > 0.0:
			var k := randf_range(0.6, 1.0) if fast else 1.0
			(g as Node3D).position = Vector3(randf_range(-amp, amp) * k, randf_range(-amp, amp) * k, 0.3)
			_shivered[i] = true
		elif bool(_shivered.get(i, false)):
			(g as Node3D).position = Vector3(0.0, 0.0, 0.3)
			_shivered[i] = false


## ROPES ARE TAKEN BY TOUCH, LIKE THE WALLS (playtest three, note 165, Parker 11-28: "ropes must be
## reworked again. They should be on the auto grab thing again like the walls, so a regression of
## how hands connect with them, but still we need them not bouncing and flying around"). Any free
## hand or foot (its button up, holding nothing) that touches a rope takes it and keeps it; press
## that limb's button and it lets go, as it does of rock (Climber._tick_limb). Nothing collides with
## a rope, so no contact says "touching": it is the end's distance to the rope's line (ROPE_REACH).
## History: 11-19 to 11-23 a rope was held like a lever (only the steered limb, only while its
## button was down); that is gone. What stops the bouncing is THE TETHER below, not the grab.
## A ROPE BESIDE A MOVING THING WINS (note 151: "when it comes to a moving object and a rope, the
## rope should be prioritized"): a free hand or foot stuck to a mover lets it go for a rope it touches.
## ONE LIMB ON A ROPE AT A TIME (playtest note 236, Parker 12-05: "only one limb can attach at once. So
## whichever limb touches first, it attaches. You can still use all your limbs, but until you unnatach
## the one that is attached, no limb can connect to a rope, other or the same rope you are on"). While
## any hand or foot holds a rope piece, no other takes a rope; with none on, the one nearest a rope this
## tick takes it, and only that one. Rock, walls, movers and a bridge's planks are as they were.
func _tick_rope_grabs() -> void:
	var c := peak.player
	if c == null or c.state != Climber.State.LIVE or c.knockout_left > 0.0 or c.sinking:
		return
	for l: Dictionary in c.limbs:
		if _is_rope_piece(l.grab_other):
			return
	var com := peak.local_of(c.centre_of_mass())
	var take_limb := -1
	var take_seg: RigidBody3D = null
	var take_d := ROPE_REACH
	var take_at := Vector2.ZERO
	var near_ropes: Array = []  # (the code review, 12-17: the ropes near are found once a tick, not once for each limb)
	for r in ropes:
		if bool(r.planks) or not bool(peak._area_active.get(r.area, true)):
			continue
		if com.distance_to(r.top) > float(r.reach) + 30.0:
			continue  # (a rope on a mover wanders: a wide net, then the real test)
		near_ropes.append(r)
	if near_ropes.is_empty():
		return
	for i in c.limbs.size():
		var l: Dictionary = c.limbs[i]
		if bool(l.held) or float(l.regrip) > 0.0:
			continue  # (a limb being steered sticks to nothing, a rope included)
		if l.grab_other != null and not _is_mover_body(l.grab_other):
			continue
		var end: RigidBody3D = c.bodies[l.def.end]
		var p := Vector2(end.global_position.x, end.global_position.y)
		var best: RigidBody3D = null
		var best_d := ROPE_REACH
		for r: Dictionary in near_ropes:
			var half: float = float(r.seg_len) * 0.5
			var top_seg: RigidBody3D = r.segs[0]
			if p.distance_to(Vector2(top_seg.global_position.x, top_seg.global_position.y)) > float(r.seg_len) * r.segs.size() * 1.5 + 2.0:
				continue  # (12-16: no piece of it can be near: a rope is no longer than its pieces, and half as much again for its give)
			for seg: RigidBody3D in r.segs:
				var sp := Vector2(seg.global_position.x, seg.global_position.y)
				if absf(sp.x - p.x) > half + 0.3 or absf(sp.y - p.y) > half + 0.3:
					continue
				var axis := Vector2(seg.global_basis.y.x, seg.global_basis.y.y)
				var along := clampf((p - sp).dot(axis), -half, half)
				# (a rope that is a whole hanging half, two side ropes 0.3 m apart edge-on, is taken
				# anywhere across that width: note 66)
				var d := p.distance_to(sp + axis * along) - float(r.get("wide", 0.0)) * 0.5
				if d < best_d:
					best_d = d
					best = seg
		if best != null and (take_limb < 0 or best_d < take_d):
			take_limb = i
			take_seg = best
			take_d = best_d
			take_at = p
	if take_limb >= 0:
		if c.limbs[take_limb].grab_other != null:
			c.release(take_limb)  # (the mover, for the rope)
		c.attach(take_limb, take_seg)
		peak.audio.play(_rope_sound(take_seg), peak.local_of(take_at), -4.0)


## CHAINS SOUND LIKE CHAINS (note 247, Parker 12-05: "Chains currently sound like ropes"): the sound a rope piece
## makes when taken or let go, by its rope's kind.
func _rope_sound(o) -> String:
	if o != null and is_instance_valid(o) and (o as Node).get_meta("rope_kind", "") == "chain":
		return "chain_rattle"
	return "rope_creak"


## A piece of a rope a climber can hang on (not a rope bridge's plank: that is a floor).
func _is_rope_piece(o: Object) -> bool:
	if o == null or not is_instance_valid(o):
		return false
	if not o.has_meta("rope_seg"):
		return false  # (12-16: told by its mark, not by looking through every rope of the mountain)
	for r in ropes:
		if not bool(r.planks) and (r.segs as Array).has(o):
			return true
	return false


## A mover's own body (a platform, a cart, a gear, a counterweight): what a rope beside it beats.
func _is_mover_body(o: Object) -> bool:
	if o == null or not is_instance_valid(o):
		return false
	var m = _mover_of.get(o.get_instance_id())
	return m != null and ((m as Dictionary).nodes as Array).has(o)


## THE TETHER: A ROPE DOES NOT STRETCH (playtest three, note 149, Parker 11-28: "ropes are weirdly
## springy, they should not stretch and launch you"; note 165: "we need them not bouncing and flying
## around"). A rope is a string of half-metre pieces of 0.3 kg pinned end to end, and the climber on
## it weighs 22 kg. The solver cannot hold pins between pieces that light under a load that heavy:
## they pull apart, the rope stretches like a bungee, and gives the stretch back as a throw. (The
## pieces are light on purpose, note 20: so rope and climber swing as one pendulum.)
## So the length is held here, every tick, outside the solver. Each hand or foot on a rope may be
## no further from the rope's top than the rope's own length to where it holds. Past that:
##   - the speed AWAY from the top is taken off (ROPE_BRAKE), and never given back: nothing is
##     stored, so nothing throws;
##   - what has gone past is brought back at ROPE_CREEP, moved, not pushed.
## Both are done to the WHOLE climber as one (every piece the same), so its limbs keep their own
## swing about the grip; when something that is not a rope also holds it (rock, a mover), only the
## gripping hand or foot is held to the length. A line strung between two points holds from both
## ends. The weight on a rope's end is held the same way.
func _tick_rope_tethers(dt: float) -> void:
	if not rope_tether:
		return
	for ri: int in _bob_ropes:
		var r: Dictionary = ropes[ri]
		if bool(r.planks) or r.bob == null or (r.bob as RigidBody3D).freeze:
			continue
		var bob: RigidBody3D = r.bob
		var lever := bob.global_basis * (r.bob_top as Vector3)
		var at3 := bob.global_position + lever
		var v3 := bob.linear_velocity + bob.angular_velocity.cross(lever)
		_tether([bob], Vector2(at3.x, at3.y), Vector2(v3.x, v3.y), _rope_end(r, false), float(r.seg_len) * (r.segs as Array).size(), dt)
	var c := peak.player
	if c == null or c.removed or c.state != Climber.State.LIVE:
		return
	var holds: Array = []  # [the end piece, the rope, the length from its top to the hold]
	var fixed := false
	for l: Dictionary in c.limbs:
		var o = l.grab_other
		if o == null or not is_instance_valid(o):
			continue
		var hold: Array = _rope_hold(o, c.bodies[l.def.end])
		if hold.is_empty():
			fixed = true  # (rock, a mover, a crank: the body stays where that has it)
		else:
			holds.append(hold)
	if holds.is_empty():
		return
	var whole: Array = c.bodies.values()
	var speed_before := c.velocity().length()
	var highest: Array = holds[0]
	for hold: Array in holds:
		var end: RigidBody3D = hold[0]
		var r: Dictionary = hold[1]
		var along: float = hold[2]
		var moved: Array = [end] if fixed else whole
		_tether(moved, Climber.pos2(end), Vector2(end.linear_velocity.x, end.linear_velocity.y), _rope_end(r, false), along, dt)
		if r.far_body != null:
			_tether(moved, Climber.pos2(end), Vector2(end.linear_velocity.x, end.linear_velocity.y), _rope_end(r, true), float(r.seg_len) * (r.segs as Array).size() - along, dt)
		if (end as RigidBody3D).global_position.y > (highest[0] as RigidBody3D).global_position.y:
			highest = hold
	if fixed or (highest[1] as Dictionary).far_body != null:
		return
	# NOTHING THROWS (see ROPE_RISE): the body's speed toward the top of the rope its highest grip is on.
	var com := c.centre_of_mass()
	var top := _rope_end(highest[1], false)
	var up := top - com
	if up.length() < 0.2:
		return
	up = up.normalized()
	var rise := c.velocity().dot(up)
	var room := (highest[0] as RigidBody3D).global_position.y - com.y
	var most := lerpf(ROPE_RISE_SLACK, ROPE_RISE, smoothstep(0.0, ROPE_RISE_ROOM, room))
	if c.active_limb() < 0:
		most = minf(most, 0.6)  # Absorb a passive catch without springing back up.
	if rise > most:
		var off := Vector3(up.x, up.y, 0.0) * (most - rise)
		for b: RigidBody3D in whole:
			b.linear_velocity += off
	# A wrist moving away from the anchor can be travelling opposite the
	# torso. Keep the tether's direction change, but trim any added speed.
	# Allow 0.01 m/s per 120 Hz tick for the solver, scaled with the step.
	var corrected := c.velocity()
	var trim := corrected.limit_length(speed_before + 1.2 * dt) - corrected
	if not trim.is_zero_approx():
		for part: RigidBody3D in whole:
			part.linear_velocity += Vector3(trim.x, trim.y, 0.0)


## Where a rope is hung from, now (its top; `far`: the other end of a line strung between two points).
func _rope_end(r: Dictionary, far: bool) -> Vector2:
	var body: Node3D = r.far_body if far else r.hang_body
	var at := body.to_global(r.far_local if far else r.hang_local)
	return Vector2(at.x, at.y)


## If `o` is a hanging rope's piece (or the weight on its end): [the end piece holding it, the rope,
## how much rope there is from the rope's top to where it is held]. Else empty.
func _rope_hold(o: Object, end: RigidBody3D) -> Array:
	# (the code review, 12-17: a piece carries its rope's number; every rope of the mountain was searched for each gripping limb, each tick)
	var ri: int = o.get_meta(&"rope_i", -1)
	if ri < 0:
		return []
	for r: Dictionary in [ropes[ri]]:
		if bool(r.planks):
			continue
		var seg_len: float = r.seg_len
		if o == r.bob:
			var top3 := (o as RigidBody3D).to_global(r.bob_top)
			return [end, r, seg_len * (r.segs as Array).size() + Vector2(top3.x, top3.y).distance_to(Climber.pos2(end))]
		var k := (r.segs as Array).find(o)
		if k >= 0:
			# (a piece's own +y end is its upper one, pinned to the piece above)
			var y := clampf((o as RigidBody3D).to_local(end.global_position).y, -seg_len * 0.5, seg_len * 0.5)
			return [end, r, seg_len * k + seg_len * 0.5 - y]
	return []


func _tether(moved: Array, at: Vector2, v: Vector2, top: Vector2, length: float, dt: float) -> void:
	var out := at - top
	var dist := out.length()
	if dist <= length or dist < 0.001:
		return
	out /= dist
	var away := v.dot(out)
	var brake := -minf(away, ROPE_BRAKE * dt) if away > 0.0 else 0.0
	var over := dist - length
	var back := -minf(over, ROPE_CREEP * dt) if over > 0.002 else 0.0
	if brake == 0.0 and back == 0.0:
		return
	var dv := Vector3(out.x, out.y, 0.0) * brake
	var dp := Vector3(out.x, out.y, 0.0) * back
	for b: RigidBody3D in moved:
		if brake != 0.0:
			b.linear_velocity += dv
		if back != 0.0:
			b.global_position += dp
			Climber.sync_server(b)


## THE SLAM AT THE END OF THE LINE (Parker 11-19: "make it so when the minecart hits the end
## there, it slams into it and launches you out, with dust coming off where it slams and a small
## amount of camera shake"). A mover whose motion has `slam` stops dead against its buffer at the
## end of its road: dust bursts off its leading end and its wheels, the view jolts a little the
## way it was going, and a rider (aboard, or holding on) lets go and is thrown on and up, out
## over the buffer. slam: {"v": share of the cart's speed carried on, "up": m/s added upward,
## "kick": the camera's jolt}. First-try numbers, Parker's to tune by riding it.
const SLAM_GHOST_S := 0.45  # s the slammed cart lets its rider pass through it


func _slam(m: Dictionary, mo: Dictionary, hit_v: float, total: float) -> void:
	var sl: Dictionary = mo.slam
	var at: Array = _along(m, total)
	var pos: Vector2 = at[0]
	var dir: Vector2 = (at[1] as Vector2).normalized()
	var half := maxf(absf((m.lo as Vector2).x), absf((m.hi as Vector2).x))
	var nose := pos + dir * half
	peak.zones.burst(nose + Vector2(0.0, 0.3), "dust", 2.4, -dir + Vector2(0.0, 0.8))
	peak.zones.burst(nose + Vector2(0.0, -0.3), "dust", 1.6, Vector2(0.0, 1.0))
	for e: float in [-0.9, 0.9]:
		peak.zones.burst(pos + dir * e + Vector2(0.0, -0.35), "dust", 1.2, Vector2(-dir.x * 0.5, 1.0))
	peak.audio.play("cart_crash", nose, 6.0, 0.85)
	peak.cam_kick = maxf(peak.cam_kick, float(sl.get("kick", 0.2)))
	peak.cam_kick_dir = dir
	var c := peak.player
	if c == null or c.state != Climber.State.LIVE or not (_player_aboard(m) or _player_limbs_on(m.nodes)):
		return
	# The cart steps out of the way for a moment (SLAM_GHOST_S), so the rider's legs are not caught
	# on its own front end and it sails out over it, rather than folding over the lip.
	var layers: Array = []
	for node: Node in m.nodes:
		layers.append((node as CollisionObject3D).collision_layer if node is CollisionObject3D else 0)
		if node is CollisionObject3D:
			(node as CollisionObject3D).collision_layer = 0
	m["slam_layers"] = layers
	m["slam_until"] = peak.clock + SLAM_GHOST_S
	# (the rider's whole body set going at the throw, whatever it had: it was carried at the
	# cart's speed, and adding the throw to that sent it at 15 m/s)
	var throw := dir * minf(hit_v, float(sl.get("cap", INF))) * float(sl.get("v", 0.65)) + Vector2(0.0, float(sl.get("up", 3.0)))  # (`cap`: the most of the cart's speed the throw takes)
	var com_v := Vector2.ZERO
	for b: RigidBody3D in c.bodies.values():
		com_v += Vector2(b.linear_velocity.x, b.linear_velocity.y)
	com_v /= maxf(1.0, float(c.bodies.size()))
	c.release_all()
	for l in c.limbs:
		l.regrip = 0.35
	for b: RigidBody3D in c.bodies.values():
		b.linear_velocity += Vector3(throw.x - com_v.x, throw.y - com_v.y, 0.0)


## Whether a held thing is one of the swinging ropes' segments (not a bridge's planks).
func _is_rope_seg(o: Object) -> bool:
	if not (o is RigidBody3D):
		return false
	for r in ropes:
		if not bool(r.planks) and (r.segs as Array).has(o):
			return true
	return false


## THE BELL RINGS (playtest note 100; Parker 11-13: "make it so you can actually ring the bell
## when you are dangling on the rope", "like the dangle part needs to move not be static").
## A rope whose def names a `bell` deco swings that bell on its hanging point, and a clapper
## (a plain stand-in rod and ball until the bell's model has one) under it. The bell follows
## the rope's swing at BELL_FOLLOW of its angle on a soft spring, so it lags and rocks to
## rest; the clapper follows the rope itself on a quicker one, and where it meets the bell's
## side (BELL_GAP apart) it strikes and the bell tolls, louder the harder. A climber's weight
## coming onto the rope tips the bell and tolls it at once, loudest for a fast catch (the
## last leap's). The three tolls at the belt stay the finish (peak_audio.gd).
const BELL_FOLLOW := 0.7
const BELL_MOST := 0.5  # rad the bell is led to at most (29 degrees)
const BELL_STOP := 0.6  # rad it can ever tip (34 degrees: its yoke stops it)
const BELL_K := 10.0  # the bell's spring (1/s2) and its damping (1/s)
const BELL_DAMP := 3.0
const CLAP_K := 45.0
const CLAP_DAMP := 4.0
const BELL_GAP := 0.1  # rad between clapper and bell where the clapper meets its side
const TOLL_HIT := 0.5  # rad/s of meeting below which the clapper only touches
## A 10 m rope swings slowly (7 s a swing at the climber's gravity), too slowly for the
## clapper to lag on its own: at each turn of a swing at least SWING_TOLL each side, the
## clapper is thrown on the way it was going, and strikes.
const SWING_TOLL := 0.09  # rad (5 degrees)


func _tick_bells(delta: float) -> void:
	for ri: int in _bell_ropes:
		var r: Dictionary = ropes[ri]
		if not bool(peak._area_active.get(r.area, true)):
			continue
		if not r.has("bell_node") or not is_instance_valid(r.bell_node):
			_find_bell(r)
			if r.bell_node == null:
				continue
		var bell: Node3D = r.bell_node
		var clap: Node3D = r.clapper
		var end: RigidBody3D = r.bob if r.bob != null else (r.segs as Array).back()
		var v := peak.local_of(Climber.pos2(end)) - (r.top as Vector2)
		var swing := atan2(v.x, -v.y) if v.length() > 0.3 else 0.0
		var b_ang := float(r.b_ang)
		var c_ang := float(r.c_ang)
		var b_w := float(r.b_w)
		var c_w := float(r.c_w)
		# a climber's weight coming onto the rope
		var nodes: Array = (r.segs as Array) + ([r.bob] if r.bob != null else [])
		var on := _player_limbs_on(nodes)
		if on and not bool(r.was_on):
			var hit := 0.0  # (the climber's fastest part, m/s: a leap's catch is fast)
			for pb: RigidBody3D in peak.player.bodies.values():
				hit = maxf(hit, pb.linear_velocity.length())
			var push := signf(v.x) if absf(v.x) > 0.05 else (1.0 if end.linear_velocity.x >= 0.0 else -1.0)
			b_w += push * clampf(0.6 + hit * 0.15, 0.6, 1.6)
			c_w += push * clampf(1.5 + hit * 0.4, 1.5, 4.0)
			_toll(r, clampf(-4.0 + hit * 1.5, -4.0, 4.0))
		r.was_on = on
		# the turn of a swing throws the clapper on
		var sw_v := (swing - float(r.prev_swing)) / maxf(delta, 0.001)
		r.prev_swing = swing
		if absf(sw_v) > 0.02:
			var dir := signf(sw_v)
			if dir != float(r.sw_dir):
				var amp := absf(swing - float(r.extreme)) * 0.5
				if float(r.sw_dir) != 0.0 and amp > SWING_TOLL:
					c_w += float(r.sw_dir) * clampf(2.0 + amp * 8.0, 2.0, 6.0)
				r.extreme = swing
				r.sw_dir = dir
		b_w += (BELL_K * (clampf(swing * BELL_FOLLOW, -BELL_MOST, BELL_MOST) - b_ang) - BELL_DAMP * b_w) * delta
		b_ang += b_w * delta
		if absf(b_ang) > BELL_STOP:
			b_ang = BELL_STOP * signf(b_ang)
			b_w = 0.0
		c_w += (CLAP_K * (clampf(swing, -0.9, 0.9) - c_ang) - CLAP_DAMP * c_w) * delta
		c_ang += c_w * delta
		var rel := c_ang - b_ang
		if absf(rel) > BELL_GAP:
			var meet := (c_w - b_w) * signf(rel)
			c_ang = b_ang + BELL_GAP * signf(rel)
			if meet > 0.0:
				if meet > TOLL_HIT and peak.clock >= float(r.next_toll):
					_toll(r, clampf(-14.0 + meet * 5.0, -14.0, 0.0))
				b_w += meet * 0.15 * signf(rel)
				c_w = b_w - meet * 0.35 * signf(rel)
		r.b_ang = b_ang
		r.c_ang = c_ang
		r.b_w = b_w
		r.c_w = c_w
		if r.has("bell_m"):
			(r.bell_m as Dictionary).angle = b_ang  # (a solid bell: its mover turns, and whoever is on it with it)
		else:
			bell.rotation.z = b_ang
		clap.rotation.z = c_ang


func _toll(r: Dictionary, db: float) -> void:
	r.next_toll = peak.clock + 0.35
	r.tolls = int(r.get("tolls", 0)) + 1
	var at := peak.local_of(Climber.pos2(r.bell_node))
	peak.audio.play("summit_bell", at, db)
	bell_tolls += 1


var bell_tolls := 0  # (for the probes: how many times a rope has rung its bell)


func _find_bell(r: Dictionary) -> void:
	r["bell_node"] = null
	var root: Node3D = r.root
	if not is_instance_valid(root):
		return
	var bell: Node3D = null
	var drop := 1.2
	if str(r.get("bell_mover", "")) != "" and movers.has(str(r.bell_mover)):
		# A SOLID BELL (note 100): a mover on its pin, turned by the swing (a11_dress 6b).
		var m: Dictionary = movers[str(r.bell_mover)]
		bell = m.nodes[0]
		r["bell_m"] = m
		drop = 2.5
	else:
		for n in root.get_children():
			if n is Node3D and str((n as Node).get_meta("deco", "")) == str(r.bell):
				bell = n
				break
		if bell != null:
			var box := Peak._model_box(bell)
			drop = maxf(0.6, (box.size.y if box.size.y > 0.05 else 1.2) * bell.scale.y)
	if bell == null:
		return
	# The clapper: hung from the bell's hanging point, down to a hand's breadth under its lip (its own
	# model, `cumbre_bell_clapper`, origin the pin, once it lands).
	var clap := Node3D.new()
	clap.name = "clapper"
	clap.position = Vector3(bell.position.x, bell.position.y, 0.0)
	var made: Node3D = Peak.kit("cumbre_bell_clapper")
	if made != null:
		clap.add_child(made)
	else:
		var iron := Color("#3A3532")
		clap.add_child(LuchaKit.cyl(0.05, drop, iron, Vector3(0, -drop * 0.5, 0.0)))
		clap.add_child(LuchaKit.ball(0.17, iron, Vector3(0, -drop - 0.1, 0.0)))
	bell.get_parent().add_child(clap)
	r["bell_node"] = bell
	r["clapper"] = clap
	r["b_ang"] = 0.0
	r["c_ang"] = 0.0
	r["b_w"] = 0.0
	r["c_w"] = 0.0
	r["was_on"] = false
	r["next_toll"] = 0.0
	r["prev_swing"] = 0.0
	r["sw_dir"] = 0.0
	r["extreme"] = 0.0


func _player_limbs_on(nodes: Array) -> bool:
	var c := peak.player
	if c == null:
		return false
	for l in c.limbs:
		if l.grab_other != null and nodes.has(l.grab_other):
			return true
	return false


## Is he on a one-way ride (a cart, a zip line) that has left its start? They all stand at their starts when a climb is
## loaded, so a pose saved out there put him back in mid-air: the last place before the ride is kept instead.
## The same for what else isn't saved: a winched cage that is up, a gear a lever has woken, and a piece that came loose.
func on_ride() -> bool:
	for row: Array in _strays:
		if is_instance_valid(row[0]) and _player_limbs_on([row[0]]):
			return true
	for id in movers:
		var m: Dictionary = movers[id]
		if not bool(m.get("active", true)):
			continue
		if m.get("loose") != null and _player_limbs_on([m.loose]):
			return true
		var mo: Dictionary = (m.def as Dictionary).get("motion", {})
		if mo.has("wake"):
			if _player_limbs_on(m.nodes):
				return true
			continue
		if str(mo.get("type", "")) == "winch":
			if (m.offset as Vector2).length() > 0.5 and (_player_limbs_on(m.nodes) or _player_aboard(m)):
				return true
			continue
		if float(m.get("dist", 0.0)) < 0.5:
			continue
		if str(((m.def as Dictionary).get("motion", {}) as Dictionary).get("mode", "loop")) != "once":
			continue
		if _player_limbs_on(m.nodes) or _player_aboard(m):
			return true
	return false


func _player_aboard(m: Dictionary) -> bool:
	var c := peak.player
	if c == null:
		return false
	var pelvis: RigidBody3D = c.bodies.get("pelvis")
	if pelvis == null:
		return false
	var p := peak.local_of(Climber.pos2(pelvis)) - ((m.home as Vector2) + (m.offset as Vector2))
	p = p.rotated(-float(m.angle))
	return p.x > (m.lo as Vector2).x and p.x < (m.hi as Vector2).x and p.y > (m.lo as Vector2).y - 0.2 and p.y < (m.hi as Vector2).y + 1.3


func _release_from(nodes: Array) -> void:
	var c := peak.player
	if c == null:
		return
	for i in c.limbs.size():
		if c.limbs[i].grab_other != null and nodes.has(c.limbs[i].grab_other):
			c.release(i)
			c.limbs[i].regrip = 0.3


## THE TEETH COME AND GO (Parker 11-28, a5's rolling gear: "The teeth of the gears though only pop up on the
## upper 180 degrees, and sink into the gear on the bottom 180 degrees"). A tooth over the gear's middle stands
## out; once it turns below the middle it sinks into the disc (its piece drawn sliding in, its body no longer
## there to hold, a hand on it let go) and it comes out again as it rises past the middle on the other side.
const TOOTH_UP := 0.02  # (sin of its angle above the middle: just over it, so a tooth level with the hub is in)
const TOOTH_RATE := 7.0  # 1/s: how fast one pops out or sinks in (about a seventh of a second)


func _tick_teeth(m: Dictionary, delta: float) -> void:
	for tt: Dictionary in m.teeth:
		var up := bool((m.def as Dictionary).get("teeth_all", false)) or sin(float(tt.a) + float(m.angle)) > TOOTH_UP
		var want := 1.0 if up and not bool(m.get("asleep", false)) else 0.0  # (teeth_all: out all round while awake, note 246)
		tt.ext = move_toward(float(tt.ext), want, delta * TOOTH_RATE)
		if float(tt.ext) != float(tt.get("shown", -1.0)):  # (the code review, 12-17: 62 teeth were placed every tick; one moves for a seventh of a second at a time)
			tt["shown"] = tt.ext
			(tt.mesh as Node3D).position = (tt.base as Vector3) - (tt.dir as Vector3) * (1.0 - float(tt.ext)) * float(tt.h)
		var solid := float(tt.ext) > 0.6
		if solid != bool(tt.solid):
			tt.solid = solid
			var node: AnimatableBody3D = tt.node
			node.collision_layer = Climber.LAYER_WORLD if solid else 0
			if not solid:
				_release_from([node])


static func _ease(f: float) -> float:
	return f * f * (3.0 - 2.0 * f)


func _along(m: Dictionary, d: float) -> Array:
	var pts: PackedVector2Array = m.pts
	var cum: PackedFloat32Array = m.cum
	d = clampf(d, 0.0, cum[cum.size() - 1])
	var i := 1
	while i < cum.size() - 1 and cum[i] < d:
		i += 1
	var span := cum[i] - cum[i - 1]
	var f := (d - cum[i - 1]) / span if span > 0.0001 else 0.0
	return [pts[i - 1].lerp(pts[i], f), (pts[i] - pts[i - 1]).normalized()]


## A path mover's speed at `d` along its road, from its `speeds` (one per point), in a line
## between the points either side.
func _speed_along(m: Dictionary, mo: Dictionary, d: float) -> float:
	var cum: PackedFloat32Array = m.cum
	var sp: Array = mo.speeds
	d = clampf(d, 0.0, cum[cum.size() - 1])
	var i := 1
	while i < cum.size() - 1 and cum[i] < d:
		i += 1
	var span := cum[i] - cum[i - 1]
	var f := (d - cum[i - 1]) / span if span > 0.0001 else 0.0
	return lerpf(float(sp[mini(i - 1, sp.size() - 1)]), float(sp[mini(i, sp.size() - 1)]), f)


# Twelve paddles share four reusable drops. Track the last paddle to clear the race,
# then detach successive beads at its tangential speed and let gravity take over.
func _wheel_drips(m: Dictionary) -> void:
	const SURFACE := 98.2
	const RADIUS := 2.085
	var hub: Vector2 = m.home
	var omega := float(m.mo.rpm) * TAU / 60.0
	var exit_angle := asin((SURFACE - hub.y) / RADIUS)
	var elapsed := fposmod(float(m.angle) - exit_angle, TAU / 12.0) / omega
	for i: int in m.beads.size():
		var bead: MeshInstance3D = m.beads[i]
		var release := 0.29 + 0.20 * i
		var t := maxf(elapsed - release, 0.0)
		var offset := Vector2.from_angle(exit_angle + omega * minf(elapsed, release)) * RADIUS
		var p := hub + offset + offset.orthogonal() * omega * t + Vector2(0, -4.9 * t * t)
		p.y -= 0.04
		bead.visible = elapsed > release - 0.16 and p.y > SURFACE
		if bead.visible:
			bead.position = Vector3(p.x, p.y, 0.34)
			var r := 0.062 * smoothstep(release - 0.16, release, elapsed)
			bead.set_instance_shader_parameter("lobe0", Vector4(0, 0, 0, r))
			bead.set_instance_shader_parameter("shape0", Vector2(0.85, 1.2 + t))


func _tick_mover(m: Dictionary, delta: float) -> void:
	var mo: Dictionary = m.mo
	var t := peak.clock
	var jumped := false
	if m.has("wings"):
		var phase := t * 5.6 + float(m.mo.get("phase", 0.0))
		var flap := 0.12 + 0.42 * sin(phase) + 0.075 * sin(2.0 * phase)
		for wing: Node3D in m.wings:
			wing.basis = Basis(Vector3.BACK, signf(wing.position.x) * flap) * Basis(Vector3.UP, PI if wing.position.x < 0.0 else 0.0)
	if (m.def as Dictionary).has("toll"):
		_tick_toll(m)
	if bool((m.def as Dictionary).get("hide_in", false)) and m.vis != null:
		# GONE MEANS GONE (note 257, Parker 12-05, 5.9's phantom blocks: "you do not need to see them when they go in the
		# wall"): drawn only while it stands out of its home (more than 5 cm)
		(m.vis as Node3D).visible = (m.offset as Vector2).length() > 0.05
	if m.get("loose") != null:
		_tick_loose(m)
		return
	match str(m.type):
		"path":
			var total: float = (m.cum as PackedFloat32Array)[(m.cum as PackedFloat32Array).size() - 1]
			var speed := maxf(0.05, float(mo.get("speed", 2.0)))
			var mode := str(mo.get("mode", "loop"))
			var wait := float(mo.get("wait", 0.0))
			var tt := t + float(mo.get("phase", 0.0))
			var d := 0.0
			match mode:
				"loop":
					d = fposmod(tt * speed, total)
				"mirror":
					# IT MOVES AS ANOTHER DOES (the summit's exit door, note 279): at the same share of its own road as the
					# mover `of` is along its road (0 home .. 1 far end).
					var o: Dictionary = movers.get(str(mo.get("of", "")), {})
					if not o.is_empty() and o.has("cum") and (o.cum as PackedFloat32Array).size() > 0:
						var o_total: float = (o.cum as PackedFloat32Array)[(o.cum as PackedFloat32Array).size() - 1]
						d = clampf(float(o.dist) / maxf(0.001, o_total), 0.0, 1.0) * total
				"wrap":
					var was: float = m.dist
					d = fposmod(tt * speed, total + wait * speed)
					jumped = d < was - 1.0
					m.vis.visible = d <= total
					var waiting := d > total  # (past its far end, unseen, waiting to come round again)
					d = minf(d, total)
					if mo.has("loose"):
						# IT GOES OVER THE END FOR REAL (Parker 11-12, the pool's barrels: "the
						# barrels should fall not despawn on screen"). Past `loose` metres the
						# piece on the line is gone and a loose body with its look has taken
						# its place, with whoever was on it (see _let_stray).
						var gone := d >= float(mo.loose)
						if gone and not bool(m.get("shed", false)) and not jumped:
							if mo.has("drain"):
								_drain_away(m, d)
							else:
								_let_stray(m, d)
						m["shed"] = gone
						m.vis.visible = not gone
					if mo.has("emerge"):
						# IT ARRIVES, IT DOESN'T APPEAR ("they should come out of some modeled
						# cove"): over its first metres it floats forward out of the back
						# wall, and can't be touched until it is in the play plane. With
						# `back` it slides back in over its last metres too (note 74's spikes).
						var em: Dictionary = mo.emerge
						var gone := d
						if bool(em.get("back", false)):
							gone = minf(d, total - d)
						var f := clampf(gone / maxf(0.1, float(em.over)), 0.0, 1.0)
						m["zoff"] = float(em.depth) * (1.0 - _ease(f))
					if mo.has("blink"):
						# IN AND OUT ON ITS WAY (note 34; Parker 11-13: "harder"): on its own
						# clock along the line (seconds since it set out), it shakes for `warn`
						# then goes in for `in` of every `period`, under your hand or not.
						var bl: Dictionary = mo.blink
						var per := maxf(0.5, float(bl.period))
						var cyc := fposmod(d / speed + float(bl.get("phase", 0.0)), per)
						var tin := float(bl.get("in", 1.5))
						var vis_n: Node3D = m.vis
						if cyc >= per - tin:
							m["zoff"] = minf(float(m.get("zoff", 0.0)), float((mo.get("emerge", {}) as Dictionary).get("depth", -1.2)))
							vis_n.position = Vector3.ZERO
						elif cyc >= per - tin - float(bl.get("warn", 0.5)):
							vis_n.position = Vector3(randf_range(-0.04, 0.04), randf_range(-0.04, 0.04), 0.0)
						else:
							vis_n.position = Vector3.ZERO
					# WAITING IT IS NOT THERE (note 187, COURSE-a3: a wrapping piece waiting unseen at its far end stayed
					# solid there; only an emerge's depth took it away)
					var solid := not bool(m.get("shed", false)) and absf(float(m.get("zoff", 0.0))) < 0.45 and not waiting
					if not solid and bool(m.get("was_solid", true)):
						_release_from(m.nodes)  # (it went in under the hand)
					m["was_solid"] = solid
					for node: AnimatableBody3D in m.nodes:
						node.collision_layer = Climber.LAYER_WORLD if solid else 0
				"pingpong" when m.has("walk"):
					d = _walk_step(m, total, speed, wait, delta)
				"pingpong":
					var leg := total / speed
					var cyc := fposmod(tt, 2.0 * (leg + wait))
					if cyc < leg:
						d = cyc * speed
					elif cyc < leg + wait:
						d = total
					elif cyc < 2.0 * leg + wait:
						d = total - (cyc - leg - wait) * speed
					else:
						d = 0.0
					if bool(mo.get("ease", true)) and wait > 0.0:
						d = _ease(d / total) * total
					m["far_now"] = cyc >= leg and cyc < leg + wait  # (at its far end: `clack` below)
					m["near_now"] = cyc >= 2.0 * leg + wait  # (at its home end)
				"once":
					var trig := str(mo.get("trigger", "board"))
					if mo.has("idle") and mo.has("home") and float(m.dist) > 0.0 and not bool(m.get("homing", false)):
						# HOME AFTER BEING LEFT ALONE (note 248, Parker 12-05: "when you have not been connected to any part
						# of the moving gear for 8 seconds, make it come back to the starting point"): `idle` s untouched,
						# wherever it is (rolling, stopped half way, or at its end), it rolls home (`home`, note 213)
						if _player_limbs_on(m.nodes) or _player_aboard(m):
							m["touch_t"] = t
						elif t - float(m.get("touch_t", t)) > float(mo.idle):
							m.run = false
							m.arrived = t - float(mo.get("reset", 10.0)) - 0.1
					if not m.run and float(m.arrived) < 0.0:
						var go := false
						if trig == "grab":
							go = _player_limbs_on(m.nodes)
						elif trig == "lever":
							go = bool(m.get("pulled", false))  # (only its lever starts it: _tick_levers)
							m["pulled"] = false
						else:
							m.board_t = float(m.board_t) + delta if _player_aboard(m) else 0.0
							go = float(m.board_t) >= BOARD_S or (_player_limbs_on(m.nodes) and bool(mo.get("grab_starts", false)))
						if go:
							m.run = true
							m.v = 0.0
							m["rolling"] = false  # (it gathers its speed again before gravity has it)
							peak.audio.play("cart_start" if m.id.begins_with("cart") else "zip_whirr", _mover_at(m))
							_kick_chock(m)
					if m.run and m.has("fly"):
						# in the air over the broken rail (note 73): no road under it
						if _tick_hop(m, mo, delta):
							return
					elif m.run:
						var acc := float(mo.get("accel", 0.0))
						if mo.has("gravity") and bool(m.get("rolling", false)):
							# GRAVITY ALONG THE ROAD (Parker 11-20: "make them gain speed as they go downhill"): once it
							# has gathered its speed it gains down a slope and loses up one, `g` m/s2 times the slope's
							# fall, less a little `drag`, never under `min` (it never stalls) nor over `max`.
							var gr: Dictionary = mo.gravity
							var along: Vector2 = (_along(m, float(m.dist))[1] as Vector2)
							m.v = clampf(float(m.v) + (-float(gr.get("g", 6.0)) * along.y - float(gr.get("drag", 0.15))) * delta,
									float(gr.get("min", 4.0)), float(gr.get("max", 13.0)))
						else:
							m.v = speed if acc <= 0.0 else minf(speed, float(m.v) + acc * delta)
							if mo.has("gravity") and float(m.v) >= speed - 0.01:
								m["rolling"] = true  # (from here gravity has it)
						if mo.has("speeds"):
							# a speed for each stretch of its road (note 103's cart): it gathers to
							# its first speed at `accel`, then takes the road's speed where it is
							var want := _speed_along(m, mo, float(m.dist))
							m.v = want if want > speed + 0.01 or float(m.v) > want else minf(want, float(m.v) + maxf(acc, 0.5) * delta)
						if mo.has("decel"):
							# a gentle stop at the end of its road (note 82's zip line)
							var left := maxf(0.0, total - float(m.dist))
							m.v = minf(float(m.v), maxf(0.6, sqrt(2.0 * float(mo.decel) * left)))
						var was_d := float(m.dist)
						m.dist = float(m.dist) + float(m.v) * delta
						if mo.has("hop") and was_d < float(m.get("hop_d", INF)) and float(m.dist) >= float(m.get("hop_d", INF)):
							_start_hop(m, mo)
							if _tick_hop(m, mo, 0.0):
								return
						if mo.has("loose") and float(m.dist) >= float(mo.loose):
							_let_loose(m)
							return
						if float(m.dist) >= total:
							var hit_v := float(m.v)
							m.dist = total
							m.run = false
							m.arrived = t
							peak.audio.play("cart_crash" if m.id.begins_with("cart") else "gondola_clunk", _mover_at(m))
							if mo.has("slam"):
								_slam(m, mo, hit_v, total)
					elif float(m.arrived) >= 0.0:
						if m.has("slam_layers") and peak.clock >= float(m.slam_until):
							# (the slam's moment is over: the cart is solid again)
							var layers: Array = m.slam_layers
							for k in mini(layers.size(), (m.nodes as Array).size()):
								if m.nodes[k] is CollisionObject3D:
									(m.nodes[k] as CollisionObject3D).collision_layer = int(layers[k])
							m.erase("slam_layers")
						# Home again once nobody is near (or the wait is long over).
						var away := peak.player == null or peak.near_p.distance_to((m.home as Vector2) + (m.offset as Vector2)) > 22.0
						var reset := float(mo.get("reset", 10.0))
						if bool(mo.get("timer", false)):
							# A TIMED DOOR (the summit's machine room, Parker 11-28): it stays open `reset` s from the
							# moment it got there, whoever is near, then drops home (zones with "while" read it: mover_home).
							if t - float(m.arrived) > reset and not peak.zones.holding(str(m.id)):
								m.dist = 0.0
								m.arrived = -1.0
								m.board_t = 0.0
								jumped = true
								peak.audio.play("gondola_clunk", _mover_at(m))
						elif mo.has("home") and not m.has("fly"):
							_roll_home(m, mo, trig, reset, delta)
						elif ((t - float(m.arrived) > reset and away) or (t - float(m.arrived) > reset * 3.0 and not _player_limbs_on(m.nodes) and not _player_aboard(m))) and _home_clear(m):
							m.dist = 0.0
							m.arrived = -1.0
							m.board_t = 0.0
							jumped = true
							_reset_chock(m)
					d = float(m.dist)
			if mode != "once":
				m.dist = d
			var at: Array = _along(m, d)
			m.offset = (at[0] as Vector2) - (m.home as Vector2)
			if mo.has("clack") or bool(mo.get("grind", false)):
				# THE PAIRS MEET (Parker 11-27, the temple's lower hall: "two platforms that collide in the
				# middle then separate back and forth", "hard stops nice and fast"): the moment a back-and-forth
				# slab reaches its far end it strikes its partner there, a knock of stone and a puff of dust
				# at `clack` (metres from its middle). One of each pair carries it.
				# A PITCHED CLAP (playtest three, note 201, Parker 11-28: "add a pitched sound to it"): the knock is
				# the slabs' own stone clap with a ring in it, on the pair's own note (`clack_pitch`, a playback
				# rate: 1 is D3) and a little spread each time, louder the nearer you are; and each slab grinds
				# softly as it sets off from either end (the clap's carrier, and its partner with `grind`).
				var far_now := bool(m.get("far_now", false))
				var near_now := bool(m.get("near_now", false))
				var here := at[0] as Vector2
				var close := peak.player != null and peak.near_p.distance_to(here) < 40.0
				if (far_now and not bool(m.get("far_was", false))) or (near_now and not bool(m.get("near_was", false))):
					m["slam_t"] = peak.clock  # (note 243: arriving at either end it slams: crushing for a beat)
				if near_now and not bool(m.get("near_was", false)) and mo.has("clack_home"):
					# THE HOME END SLAMS TOO (note 242, Parker 12-05: "when the platform hits here, make it slam with the
					# noise and dust"): at `clack_home` (metres from its middle) as it arrives home against its block
					var hk: Array = mo.clack_home
					var home_p := here + Vector2(float(hk[0]), float(hk[1]))
					peak.zones.burst(home_p, "dust", 1.1, Vector2.UP)
					peak.audio.play("stone_clap", home_p, float(mo.get("clack_db", 3.0)), float(mo.get("clack_home_pitch", mo.get("clack_pitch", 1.0))) * randf_range(0.97, 1.03))
					clacks += 1
				if far_now and not bool(m.get("far_was", false)) and mo.has("clack"):
					var ck: Array = mo.clack
					var hit_p := here + Vector2(float(ck[0]), float(ck[1]))
					peak.zones.burst(hit_p, "dust", 1.1, Vector2.UP)
					peak.audio.play("stone_clap", hit_p, float(mo.get("clack_db", 3.0)), float(mo.get("clack_pitch", 1.0)) * randf_range(0.97, 1.03))
					clacks += 1
				if close and ((not far_now and bool(m.get("far_was", false))) or (not near_now and bool(m.get("near_was", false)))):
					peak.audio.play("stone_grind_short", here, float(mo.get("grind_db", -8.0)), randf_range(0.9, 1.1))
					grinds += 1
				m["far_was"] = far_now
				m["near_was"] = near_now
			if bool(mo.get("tilt", false)):
				var dir: Vector2 = at[1]
				var want := atan2(dir.y, dir.x)
				if absf(want) > PI * 0.5:
					want -= signf(want) * PI
				m.angle = lerp_angle(float(m.angle), want, 1.0 - exp(-delta * float(mo.get("tilt_rate", 6.0))))
		"spin":
			if mo.has("wake"):
				# ASLEEP UNTIL A LEVER WAKES IT (note 246, Parker 12-05: a5's gear room becomes a time trial): it turns
				# only while the mover `wake` is away from home (a lever's timed mover), easing up and down over WAKE_S;
				# asleep, its teeth stay sunk.
				var awake := not mover_home(str(mo.wake))
				m["wake_k"] = move_toward(float(m.get("wake_k", 0.0)), 1.0 if awake else 0.0, delta / WAKE_S)
				m["spin_t"] = float(m.get("spin_t", 0.0)) + delta * float(m.wake_k)
				m["asleep"] = float(m.wake_k) < 0.5
				m.angle = deg_to_rad(float(mo.get("phase", 0.0))) + float(m.spin_t) * float(mo.rpm) * TAU / 60.0
			else:
				m.angle = deg_to_rad(float(mo.get("phase", 0.0))) + t * float(mo.rpm) * TAU / 60.0
		"swing":
			m.angle = deg_to_rad(float(mo.amp)) * sin(TAU * (t / maxf(0.1, float(mo.period)) + float(mo.get("phase", 0.0))))
		"flap":
			# A FLAP THE WIND BLOWS OPEN (note 268, Parker 12-05, a6 6.7: "make it so it opens when the wind blows it"): on
			# its pin (the mover's at), on the same clock as its gust (`gust`: on, off, phase, warn, as the wind's): it
			# rattles in the warning, swings `open` degrees in the gust, juddering, and falls shut after with a bang.
			# (Note 300, the plate the window's whole size: it meets a stop on the frame, so it is never past shut, on either
			# side: the rattle lifts it toward its open side; its last FLAP_SLOW_FROM degrees of closing are at `slow`
			# degrees a second (25), so what lies on the sill is pushed clear, not cut; and it never closes on anyone: while
			# a part of the climber is caught between it and something solid it holds where it is.)
			var gu: Dictionary = mo.gust
			var g_on := float(gu.get("on", 1.5))
			var g_off := float(gu.get("off", 3.5))
			var cyc := fposmod(t + float(gu.get("phase", 0.0)), g_on + g_off)
			var open_a := deg_to_rad(float(mo.get("open", 75.0)))
			var way := -1.0 if open_a < 0.0 else 1.0
			var most := absf(open_a)
			var want := 0.0  # (from here on: how far open, 0 shut)
			var rattling := false
			if cyc < g_on:
				want = most * clampf(minf(cyc, g_on - cyc) / 0.25, 0.0, 1.0) + deg_to_rad(3.0) * sin(t * 40.0)
			elif cyc > g_on + g_off - float(gu.get("warn", 0.8)):
				want = deg_to_rad(2.5) * absf(sin(t * 34.0))  # (the rattle on its pin)
				rattling = true
			var was := clampf(float(m.angle) * way, 0.0, most + deg_to_rad(3.0))
			var now := clampf(lerpf(was, want, clampf(delta * 14.0, 0.0, 1.0)), 0.0, most + deg_to_rad(3.0))
			if now < was:
				var from := deg_to_rad(FLAP_SLOW_FROM)
				if not rattling and now < from:
					now = maxf(move_toward(minf(was, from), 0.0, deg_to_rad(float(mo.get("slow", 25.0))) * delta), want if cyc < g_on else 0.0)
				if _pinched_by(m):
					now = was
					m["yields"] = int(m.get("yields", 0)) + 1  # (for the probes: ticks it has held for someone)
			m.angle = now * way
			if now > deg_to_rad(10.0):
				m["flap_open"] = true
			elif bool(m.get("flap_open", false)) and now < deg_to_rad(1.0):
				m["flap_open"] = false
				peak.audio.play("stone_clap", _mover_at(m), -2.0, 0.7)  # (the bang as it meets its stop)
		"cycle":
			var t_out := float(mo.get("t_out", 0.5))
			var h_out := float(mo.get("hold_out", 1.0))
			var t_in := float(mo.get("t_in", 0.5))
			var h_in := float(mo.get("hold_in", 1.0))
			var cyc := fposmod(t + float(mo.get("phase", 0.0)), t_out + h_out + t_in + h_in)
			if mo.has("jitter"):
				var cj := _cycle_now(m, mo, t)
				h_out = cj[0]
				h_in = cj[1]
				cyc = cj[2]
			m["cy_now"] = [t_out, h_out, t_in, h_in, cyc]
			if mo.has("warn"):
				var nth := int(m.cy.n) if m.has("cy") else int(floor((t + float(mo.get("phase", 0.0))) / maxf(0.01, t_out + h_out + t_in + h_in)))
				_cycle_warn(m, mo, cyc, t_out + h_out, nth)
			var f := 0.0
			if cyc < t_out:
				f = _ease(cyc / maxf(t_out, 0.001))
			elif cyc < t_out + h_out:
				f = 1.0
			elif cyc < t_out + h_out + t_in:
				f = 1.0 - _ease((cyc - t_out - h_out) / maxf(t_in, 0.001))
			m.offset = Peak.v2(mo.to) * f
			if mo.has("zto"):
				m["zoff"] = float(mo.zto) * f  # (it opens back, out of the play plane: La Esclusa's flap)
		"sink":
			var to := Peak.v2(mo.to)
			var loaded := _player_limbs_on(m.nodes)
			var rate := (float(mo.get("speed", 1.0)) if loaded else -float(mo.get("back", 0.6))) / maxf(to.length(), 0.01)
			m.prog = clampf(float(m.prog) + rate * delta, 0.0, 1.0)
			m.offset = to * float(m.prog)
		"link":
			var other: Dictionary = movers.get(str(mo.to), {})
			if not other.is_empty():
				m.offset = (other.offset as Vector2) * float(mo.get("scale", -1.0))
		"tip":
			if mo.has("shatter"):
				jumped = _tick_tip_fall(m, mo, t)
			elif float(m.tip_t) < 0.0:
				if _player_limbs_on(m.nodes):
					m.tip_t = t
					peak.audio.play("ice_crack", _mover_at(m))
			else:
				var el := t - float(m.tip_t)
				var dur := maxf(0.2, float(mo.get("time", 4.0)))
				var f := clampf(el / dur, 0.0, 1.0)
				m.angle = deg_to_rad(float(mo.angle)) * f * f
				if el > dur + float(mo.get("reset", 10.0)) and not _player_limbs_on(m.nodes):
					m.tip_t = -1.0
					m.angle = 0.0
					jumped = true
		"winch":
			var to := Peak.v2(mo.to)
			var w: Dictionary = (m.def as Dictionary).winch
			var turned := float(m.get("w_turned", 0.0))
			m["w_turned"] = 0.0
			var rate := turned / TAU * float(w.get("per_turn", 0.6)) - float(w.get("fall", 0.3)) * delta * (0.0 if turned > 0.004 else 1.0)
			m.prog = clampf(float(m.prog) + rate / maxf(to.length(), 0.01), 0.0, 1.0)
			m.offset = to * float(m.prog)
		"crank":
			var to := Peak.v2(mo.to)
			var b: Dictionary = bodies.get(str(mo.body), {})
			var turned := float(b.get("turned", 0.0))
			var rate := turned / TAU * float(mo.get("per_turn", 0.8)) - float(mo.get("fall", 0.25)) * delta * (0.0 if turned > 0.004 else 1.0)
			m.prog = clampf(float(m.prog) + rate / maxf(to.length(), 0.01), 0.0, 1.0)
			m.offset = to * float(m.prog)
	var pos := (m.home as Vector2) + (m.offset as Vector2)
	if mo.has("roll"):
		# IT ROLLS (a rolling gear: peaklib roller()): its turn is how far it has come, on its teeth's tips;
		# going west it turns counter-clockwise, and back east the other way.
		m.angle = -(pos.x - (m.home as Vector2).x) / maxf(0.1, float(mo.roll))
	if str(m.id).begins_with("cart"):
		_cart_sound(m)
	if jumped:
		_release_from(m.nodes)
	m.speed = 0.0 if jumped else pos.distance_to(m.prev) / maxf(delta, 0.0001)
	m.prev = pos
	m["spin"] = 0.0 if jumped else absf(angle_difference(float(m.get("prev_ang", m.angle)), float(m.angle))) / maxf(delta, 0.0001)
	m["prev_ang"] = m.angle
	var put := Transform3D(Basis(Vector3.BACK, float(m.angle)), Vector3(pos.x, pos.y, float(m.get("zoff", 0.0))))
	for node: AnimatableBody3D in m.nodes:
		if node.transform != put:  # (12-16: one standing still is left alone: putting it again cost the physics and the drawing)
			node.transform = put
	if m.has("beads"):
		_wheel_drips(m)
	if m.has("teeth"):
		_tick_teeth(m, delta)
	if bool((m.def as Dictionary).get("ko", false)):
		_mover_ko(m)
	if m.has("walk"):
		_tick_walker(m, delta)
	if str(m.type) in ["cycle", "path"]:
		_wall_wipe(m)
		if (m.def as Dictionary).has("socket") and str(m.type) == "cycle":
			_socket_tell(m)


## IT ROLLS HOME (playtest three, note 213, Parker 11-28, of 5.7's rolling gear: "the gear should slide back into
## place after instead of teleporting back"). A "once" path mover whose motion has `home` (m/s) is not put back at
## its start in one frame: once its `reset` s are up and nobody holds it, it runs back along its road at `home`
## m/s (a roller turns the other way as it goes: its turn is its travel), and can be ridden while it does. Take
## hold of it (or board it, or pull its lever: its own trigger) while it is on its way home and it stops and sets
## off again from where it is. Off unless `home` is given.
func _roll_home(m: Dictionary, mo: Dictionary, trig: String, reset: float, delta: float) -> void:
	var t := peak.clock
	if not bool(m.get("homing", false)):
		if t - float(m.arrived) > reset and not _player_limbs_on(m.nodes):
			m["homing"] = true
			peak.audio.play("zip_whirr" if not str(m.id).begins_with("cart") else "cart_start", _mover_at(m), -6.0, 0.8)
		return
	# on its way home: its trigger starts it out again from here
	var go := false
	if trig == "grab":
		go = _player_limbs_on(m.nodes)
	elif trig == "lever":
		go = bool(m.get("pulled", false))
		m["pulled"] = false
	else:
		m.board_t = float(m.board_t) + delta if _player_aboard(m) else 0.0
		go = float(m.board_t) >= BOARD_S
	if go:
		m.homing = false
		m.arrived = -1.0
		m.run = true
		m.v = 0.0
		m["rolling"] = false
		peak.audio.play("cart_start" if str(m.id).begins_with("cart") else "zip_whirr", _mover_at(m))
		return
	m.dist = maxf(0.0, float(m.dist) - float(mo.home) * delta)
	if float(m.dist) <= 0.0:
		m.homing = false
		m.arrived = -1.0
		m.board_t = 0.0
		homed += 1
		_reset_chock(m)


var clacks := 0  # (for the probes: how many times a pair has met, and slabs have set off grinding)
var grinds := 0
var homed := 0  # (for the probes: how many once-movers have rolled home)


## THE CART HOPS THE BROKEN RAIL (playtest note 73; Parker 11-13: "real hop and make dust come
## off the wheels when it lands"). A "once" path with `hop` {"x": the crest's x, "g": m/s2}
## leaves its road where it passes the crest, at its own speed along the road there, and
## flies under `g` until its floor is back on the road; there it lands with a bang, dust off
## the wheels and a jolt of the camera, and runs on from that point. Hands and feet on it go
## with it (the welds are to the cart). The rider is lighter in the air than the cart (the
## climber's own gravity is 2.79): hold on.
func _start_hop(m: Dictionary, mo: Dictionary) -> void:
	var at: Array = _along(m, float(m.hop_d))
	m["fly"] = {"p": at[0], "v": (at[1] as Vector2) * float(m.v), "t": 0.0}
	m.dist = float(m.hop_d)


## The road's height at x, past the crest (the road runs one way in x there), or INF.
func _road_y(m: Dictionary, x: float) -> float:
	var pts: PackedVector2Array = m.pts
	for i in range(1, pts.size()):
		var a := pts[i - 1]
		var b := pts[i]
		if (x - a.x) * (x - b.x) <= 0.0 and absf(b.x - a.x) > 0.001:
			return lerpf(a.y, b.y, (x - a.x) / (b.x - a.x))
	return INF


func _road_dist(m: Dictionary, x: float) -> float:
	var pts: PackedVector2Array = m.pts
	var cum: PackedFloat32Array = m.cum
	for i in range(1, pts.size()):
		var a := pts[i - 1]
		var b := pts[i]
		if (x - a.x) * (x - b.x) <= 0.0 and absf(b.x - a.x) > 0.001 and cum[i - 1] >= float(m.hop_d) - 0.01:
			return cum[i - 1] + a.distance_to(b) * clampf((x - a.x) / (b.x - a.x), 0.0, 1.0)
	return float(m.hop_d)


## One tick of the flight. True when the mover's own tick is done for this frame.
func _tick_hop(m: Dictionary, mo: Dictionary, delta: float) -> bool:
	var fly: Dictionary = m.fly
	var g := float((mo.hop as Dictionary).get("g", 8.9))
	var v: Vector2 = fly.v
	var p: Vector2 = fly.p
	v.y -= g * delta
	p += v * delta
	fly.t = float(fly.t) + delta
	var road := _road_y(m, p.x)
	if float(fly.t) > 0.05 and p.y <= road:
		# down: back on the road where it touched, at its speed along it
		m.erase("fly")
		m.dist = _road_dist(m, p.x)
		var at: Array = _along(m, float(m.dist))
		var top := float((mo.gravity as Dictionary).get("max", 13.0)) if mo.has("gravity") else float(mo.get("speed", 9.0))
		var low := float((mo.gravity as Dictionary).get("min", 4.0)) if mo.has("gravity") else 1.0
		m.v = clampf(v.dot(at[1]), low, top)
		m.offset = (at[0] as Vector2) - (m.home as Vector2)
		var c := (at[0] as Vector2)
		for e: float in [-0.9, 0.9]:
			var wheel: Vector2 = c + (at[1] as Vector2) * e + Vector2(0, -0.35)
			peak.zones.burst(wheel, "dust", 1.4, Vector2(-signf(e) * 0.4, 1.0))
		peak.audio.play("cart_crash", c, 2.0)
		peak.cam_kick = 0.35
		return false
	fly.v = v
	fly.p = p
	m.offset = p - (m.home as Vector2)
	# it noses over in the air: the floor follows the flight
	var want := atan2(v.y, v.x)
	if absf(want) > PI * 0.5:
		want -= signf(want) * PI
	m.angle = lerp_angle(float(m.angle), want, 1.0 - exp(-delta * 5.0))
	var pos := (m.home as Vector2) + (m.offset as Vector2)
	m.speed = pos.distance_to(m.prev) / maxf(delta, 0.0001)
	m.prev = pos
	for node: AnimatableBody3D in m.nodes:
		node.transform = Transform3D(Basis(Vector3.BACK, float(m.angle)), Vector3(pos.x, pos.y, 0.0))
	_cart_sound(m)
	return true


## THE SERAC FALLS ALL THE WAY (playtest note 88; Parker 11-13: "Make it fall all the way
## and then shatter in the hole so it dumps you down there. That way you have to run across
## it while it rotates"; then: "the new serac needs to grow into place by the way"). A tip
## with `shatter` (degrees) does not stop: it keeps to its curve (angle x (t / time)^2)
## through level until it reaches `shatter`, where it breaks into pieces and lets go of
## whoever is on it. After `regrow_wait` s a new one grows up out of the ice where it stood,
## over `grow` s, and can be touched only at full height.
func _tick_tip_fall(m: Dictionary, mo: Dictionary, t: float) -> bool:
	var st := str(m.get("tip_state", "up"))
	match st:
		"up":
			if _player_limbs_on(m.nodes):
				m.tip_t = t
				m["tip_state"] = "fall"
				peak.audio.play("ice_crack", _mover_at(m))
				if _tip_piece_show(m, "crack", true):  # (a9.5: the break opens across its foot as it goes)
					var ck: Node3D = (m.tip_pieces as Dictionary).crack
					ck.scale = Vector3(1.0, 0.2, 1.0)
					ck.create_tween().tween_property(ck, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		"fall":
			var el := t - float(m.tip_t)
			var dur := maxf(0.2, float(mo.get("time", 4.0)))
			var want := deg_to_rad(float(mo.angle)) * (el / dur) * (el / dur)
			var end := deg_to_rad(float(mo.shatter))
			if absf(want) >= absf(end):
				_shatter_mover(m)
				m.angle = 0.0
				m["tip_state"] = "gone"
				m["gone_t"] = t
				_tip_piece_show(m, "stump", true)
				return true
			m.angle = want
		"gone":
			if t - float(m.gone_t) >= float(mo.get("regrow_wait", 3.0)):
				m["tip_state"] = "grow"
				m["grow_t"] = t
				# (the tower that grows is the bare one, if it has landed; else the tower itself)
				if not _tip_piece_show(m, "bare", true):
					(m.vis as Node3D).visible = true
				peak.audio.play("ice_crack", _mover_at(m), -6.0, 0.7)
		"grow":
			var f := clampf((t - float(m.grow_t)) / maxf(0.1, float(mo.get("grow", 3.0))), 0.0, 1.0)
			var base: Vector3 = m.get("vis_scale", Vector3.ONE)
			var bare: Node3D = (m.get("tip_pieces", {}) as Dictionary).get("bare")
			var grows: Node3D = bare if bare != null and bare.visible else (m.vis as Node3D)
			grows.scale = Vector3(base.x * lerpf(0.6, 1.0, f), base.y * maxf(0.02, _ease(f)), base.z * lerpf(0.6, 1.0, f))
			if grows == bare and mo.has("creep"):
				_tip_creep(bare, mo.creep, f)
			if f >= 1.0 and _home_clear(m):  # (someone at its foot: it stands there, not solid yet, till he has moved)
				m["tip_state"] = "up"
				m.tip_t = -1.0
				# Full height: the bare tower is the tower with its snow side and cap, and can be held.
				if bare != null and mo.has("creep"):
					_tip_creep(bare, mo.creep, 0.0)
				_tip_piece_show(m, "bare", false)
				_tip_piece_show(m, "stump", false)
				_tip_piece_show(m, "crack", false)
				(m.vis as Node3D).scale = base
				(m.vis as Node3D).visible = true
				for node: AnimatableBody3D in m.nodes:
					node.collision_layer = Climber.LAYER_WORLD
	return false


## THE OLD ICE CREEPS (a9.5, never built till 12-09): as the bare tower grows, its bands of old ice (`layer_1`..`layer_4`,
## glaciar_serac_bare re-landed 12-09) slide out over the pit, each by its own `creep` (m, bottom to top) times f.
func _tip_creep(bare: Node3D, creep: Array, f: float) -> void:
	if not bare.has_meta("layer_rest"):
		var r0 := {}
		for k in creep.size():
			var ly := bare.find_child("layer_%d" % (k + 1), true, false) as Node3D
			if ly != null:
				r0[k] = [ly, ly.position.x]
		bare.set_meta("layer_rest", r0)
	var rest: Dictionary = bare.get_meta("layer_rest")
	for k in rest:
		var pr: Array = rest[k]
		(pr[0] as Node3D).position.x = float(pr[1]) + float(creep[k]) * f


## A tipping tower's other looks (a9_dress item 8): `bare`, the tower with no snow, shown while the
## next one grows; `stump`, the broken foot left at the pivot while it is gone and while the next
## grows. Each is the motion's stem, made lazily; false if it has none or it has not landed.
func _tip_piece_show(m: Dictionary, key: String, on: bool) -> bool:
	var mo: Dictionary = m.mo
	if not mo.has(key):
		return false
	if not m.has("tip_pieces"):
		m["tip_pieces"] = {}
	var pieces: Dictionary = m.tip_pieces
	if not pieces.has(key):
		var n: Node3D = Peak.kit(str(mo[key]))
		pieces[key] = n
		if n != null:
			var body := m.nodes[0] as Node3D
			if key == "bare":
				n.position = (m.vis as Node3D).position
				n.scale = m.get("vis_scale", (m.vis as Node3D).scale)
				body.add_child(n)  # (it stands where the tower stood, and turns with it as it will)
			else:
				n.position = Vector3(body.position.x, body.position.y, 0.0)
				if key == "crack" and mo.has("crack_at"):  # [dx, dy, z, rot deg] from the pivot (a9.5)
					var ca: Array = mo.crack_at
					n.position = Vector3(body.position.x + float(ca[0]), body.position.y + float(ca[1]), float(ca[2]))
					n.rotation.z = deg_to_rad(float(ca[3])) if ca.size() > 3 else 0.0
				body.get_parent().add_child(n)  # (it stays at the pivot)
	var piece: Node3D = pieces[key]
	if piece == null:
		return false
	piece.visible = on
	return true


## A ROTTEN RUNG SWINGS DOWN ON ITS LAST BOLT (a10_dress 6c): `hang` = [the bolt's x, y, the angle it
## hangs at]. Broken, it hangs flat against the face (its `hang_model` if that has landed, else its own
## piece turned about the bolt); whole again, it is put back. False for a hold that does not hang.
func _hang_rung(h: Dictionary, on: bool) -> bool:
	var def: Dictionary = h.def
	if not def.has("hang"):
		return false
	var hg: Array = def.hang
	var piv := Vector3(float(hg[0]), float(hg[1]), 0.0)
	var pivot: Node3D = h.get("hang_look")
	if pivot == null:
		pivot = Node3D.new()
		pivot.position = piv
		var model: Node3D = Peak.kit(str(def.hang_model)) if def.has("hang_model") else null
		if model != null:
			h["hang_made"] = true  # (made hanging: shown as it is)
			pivot.add_child(model)
		else:
			var copy := (h.vis as Node3D).duplicate() as Node3D
			copy.visible = true
			copy.position = -piv
			pivot.add_child(copy)
		(h.vis as Node3D).get_parent().add_child(pivot)
		h["hang_look"] = pivot
	if not on:
		pivot.visible = false
		return true
	pivot.visible = true
	if bool(h.get("hang_made", false)):
		pivot.rotation.z = 0.0
	else:
		pivot.rotation.z = 0.0
		var tw := pivot.create_tween()
		tw.tween_property(pivot, "rotation:z", deg_to_rad(float(hg[2])) + 0.12, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(pivot, "rotation:z", deg_to_rad(float(hg[2])), 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	return true


## THE BREAK PIECES (Parker 12-02: "when we make breakable objects in art passes, their breaking chunks
## need a pass too"): a breakable's chunks are its own model, a broken piece of it (the kit's BREAK_CHUNKS_MAKERS.md),
## found by the breakable's skin (a prefix, so a plate's variants share one), else by
## its area and kind, else by its area. The model's own box is scaled to the chunk, its middle on the chunk's.
## A breakable with none, or whose piece hasn't landed, breaks into boxes in its own tone, as before.
## (a2's catwalk breaks into aguas_catwalk_shard, note 175; a9's ice into glaciar_ice_shard.)
const CHUNK_BY_SKIN := [["forja_chockstone", "forja_chalk_shard"], ["gruta_crazed_plate", "gruta_crazed_shard"],
	["templo_bridge_slab", "templo_stone_shard"], ["templo_peg_cracked", "templo_stone_shard"],
	["aguas_catwalk_rotten", "aguas_catwalk_shard"], ["forja_crack_steps", "forja_basalt_shard"],
	["riscos_branch_break", "riscos_deadwood_shard"], ["riscos_brace_rotten", "riscos_deadwood_shard"]]  # (the crack steps, rotten 12-02: their own basalt piece, 12-03)
const CHUNK_BY_KIND := {"a1:rotten": "rotten_wood_shard", "a2:rusty": "aguas_catwalk_shard"}
const CHUNK_BY_AREA := {"a9": "glaciar_ice_shard"}
var _chunk_boxes := {}  # stem -> its model's own box, measured once


static func chunk_stem(area: String, kind: String, skin: String) -> String:
	if skin != "":
		for row: Array in CHUNK_BY_SKIN:
			if skin.begins_with(str(row[0])):
				return str(row[1])
	if CHUNK_BY_KIND.has(area + ":" + kind):
		return str(CHUNK_BY_KIND[area + ":" + kind])
	return str(CHUNK_BY_AREA.get(area, ""))


## The piece `stem`, scaled to fill `size` with its middle on the origin; null if it hasn't landed.
func _shard(stem: String, size: Vector3) -> Node3D:
	if stem == "":
		return null
	var bit := LuchaKit.kit_model(stem)
	if bit == null:
		return null
	if not _chunk_boxes.has(stem):
		_chunk_boxes[stem] = Peak._model_box(bit)
	var box: AABB = _chunk_boxes[stem]
	if box.size.x < 0.001 or box.size.y < 0.001 or box.size.z < 0.001:
		return bit
	var holder := Node3D.new()
	bit.scale = size / box.size
	bit.position = -box.get_center() * bit.scale
	holder.add_child(bit)
	return holder


func _chunk_look(size: Vector3, col: Color, area: String, kind := "", skin := "") -> Node3D:
	var bit := _shard(chunk_stem(area, kind, skin), size)
	if bit == null:
		return LuchaKit.box(size, col)
	# each piece its own step darker, as the boxes were (a model's colours are its own: the instance tint)
	var dark := Color.WHITE.darkened(randf_range(0.0, 0.12))
	for g in bit.find_children("*", "GeometryInstance3D", true, false):
		(g as GeometryInstance3D).set_instance_shader_parameter(&"tint", dark)
	return bit


## A mover breaks: whoever is on it lets go, its pieces fall, it is gone (unseen, untouchable).
func _shatter_mover(m: Dictionary) -> void:
	_release_from(m.nodes)
	var c := peak.player
	if c != null:
		for l in c.limbs:
			l.regrip = maxf(float(l.regrip), 0.4)
	var root: Node3D = (m.nodes[0] as Node3D).get_parent()
	var xf := Transform2D(float(m.angle), _mover_at(m))
	var area: Dictionary = {}
	for a in peak.areas:
		if str(a.id) == str(m.area):
			area = a
	for sh in (m.def as Dictionary).shapes:
		var pts: PackedVector2Array = peak._pts(sh.pts)
		var lo := pts[0]
		var hi := pts[0]
		for p in pts:
			lo = lo.min(p)
			hi = hi.max(p)
		var size := hi - lo
		var nx := clampi(int(size.x / 0.7), 1, 4)
		var ny := clampi(int(size.y / 0.7), 1, 10)
		var cell := Vector2(size.x / nx, size.y / ny)
		var col: Color = peak.kind_color(area, str(sh.kind)) if not area.is_empty() else Color("#BFE8F6")
		for ix in nx:
			for iy in ny:
				var cp := lo + Vector2((ix + 0.5) * cell.x, (iy + 0.5) * cell.y)
				if not Geometry2D.is_point_in_polygon(cp, pts):
					continue
				var w := xf * cp
				var rb := RigidBody3D.new()
				rb.collision_layer = 0
				rb.collision_mask = Climber.LAYER_WORLD
				rb.mass = 3.0
				rb.gravity_scale = 0.75
				var chunk := Vector3(cell.x * randf_range(0.7, 0.95), cell.y * randf_range(0.7, 0.95), 0.7)
				var cs := CollisionShape3D.new()
				var bx := BoxShape3D.new()
				bx.size = chunk
				cs.shape = bx
				rb.add_child(cs)
				rb.add_child(_chunk_look(chunk, col.darkened(randf_range(0.0, 0.12)), str(m.area)))
				rb.position = Vector3(w.x, w.y, randf_range(-0.2, 0.2))
				rb.rotation = Vector3(0, 0, float(m.angle) + randf_range(-0.3, 0.3))
				rb.linear_velocity = Vector3(randf_range(-1.0, 1.0), randf_range(-1.5, 0.8), randf_range(-0.5, 0.5))
				rb.angular_velocity = Vector3(randf_range(-4, 4), randf_range(-4, 4), randf_range(-5, 5))
				root.add_child(rb)
				_debris.append([rb, peak.clock])
	for node: AnimatableBody3D in m.nodes:
		node.collision_layer = 0
	if not m.has("vis_scale"):
		m["vis_scale"] = (m.vis as Node3D).scale
	(m.vis as Node3D).visible = false
	var at := _mover_at(m)
	peak.zones.burst(at + Vector2(3.0, -1.0), "glitter", 2.0)
	peak.zones.burst(at + Vector2(3.0, -1.0), "frost", 1.6)
	peak.audio.play("ice_shatter", at + Vector2(3.0, -1.0), 4.0)


## A HOLD THAT GOES INTO A WALL LETS GO OF YOU AT THE WALL'S FACE (Parker 11-12, of the
## temple's pistons: "when it goes into a wall and your hand is on it, it should not let you
## still be grabbed on"). A hand or foot on a sliding piece is let go the moment the point
## it holds passes into solid rock. Further out along the piece it keeps its hold until
## that part reaches the wall too: you can ride a piston toward the wall, never into it.
func _wall_wipe(m: Dictionary) -> void:
	var c := peak.player
	if c == null:
		return
	for i in c.limbs.size():
		var o = c.limbs[i].grab_other
		if o == null or not m.nodes.has(o):
			continue
		var p := peak.local_of(c.limb_end(i))
		for row: Array in _rock.get(m.area, []):
			if (row[0] as Rect2).has_point(p) and Geometry2D.is_point_in_polygon(p, row[1]):
				c.release(i)
				c.limbs[i].regrip = 0.35
				Sound.play_at("grip", Vector3(c.limb_end(i).x, c.limb_end(i).y, 0), -3.0)
				break


## RANDOM TIMING (playtest three, note 164, Parker 11-28, of 2.5's piston gates: "make these go way faster and
## have random timing"). A cycle mover with `jitter` {"hold_out": [lo, hi], "hold_in": [lo, hi], "seed": n,
## "floor": s} draws each of its holds fresh every cycle from its range, never under `floor` (so a step always
## stays open long enough to step on and off). Each mover has its own stream (its seed, or its id's), drawn
## cycle by cycle from the climb's own clock: the same run every time (the watch scenes, the batteries).
## A range left out keeps the plain hold. Off unless `jitter` is given: nothing else changes.
const JITTER_FLOOR := 0.4  # s: the shortest hold a jittered cycle draws, unless its own floor says
var cycle_holds := {}  # (for the probes: mover id -> every [hold_out, hold_in] it has drawn, in order)


## [this cycle's hold out, hold in, the time into this cycle] for a jittered cycle mover at clock t.
func _cycle_now(m: Dictionary, mo: Dictionary, t: float) -> Array:
	var tc := t + float(mo.get("phase", 0.0))
	var t_out := float(mo.get("t_out", 0.5))
	var t_in := float(mo.get("t_in", 0.5))
	var cy: Dictionary = m.get("cy", {})
	if cy.is_empty() or tc < float(cy.start):
		cy = {"n": 0, "start": 0.0}
		_cycle_draw(m, mo, cy)
		m["cy"] = cy
		cycle_holds[str(m.id)] = [[cy.h_out, cy.h_in]]
	var guard := 0
	while tc >= float(cy.start) + t_out + float(cy.h_out) + t_in + float(cy.h_in) and guard < 10000:
		cy.start = float(cy.start) + t_out + float(cy.h_out) + t_in + float(cy.h_in)
		cy.n = int(cy.n) + 1
		_cycle_draw(m, mo, cy)
		(cycle_holds[str(m.id)] as Array).append([cy.h_out, cy.h_in])
		guard += 1
	return [float(cy.h_out), float(cy.h_in), tc - float(cy.start)]


func _cycle_draw(m: Dictionary, mo: Dictionary, cy: Dictionary) -> void:
	var j: Dictionary = mo.jitter
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([int(j.get("seed", hash(str(m.id)))), int(cy.n)])
	var lo := float(j.get("floor", JITTER_FLOOR))
	for k in ["hold_out", "hold_in"]:
		var v := float(mo.get(k, 1.0))
		if j.has(k):
			var r: Array = j[k]
			v = rng.randf_range(float(r[0]), float(r[1]))
		cy["h_out" if k == "hold_out" else "h_in"] = maxf(lo, v)


## THE SLAM'S WARNING (note 164: "the slam gets a short warning (a hiss and a shudder of the head just before it
## drops)"). A cycle mover with `warn` {"t": s, "shake": m, "sound": name, "db": db} shudders (its drawn piece,
## not its solid) for the last `t` s before it sets off back (its `t_in`, the slam), and hisses once as the
## shudder starts, when the climber is within 30 m.
func _cycle_warn(m: Dictionary, mo: Dictionary, cyc: float, go_at: float, n: int) -> void:
	var w: Dictionary = mo.warn
	var wt := float(w.get("t", 0.3))
	var vis: Node3D = m.vis
	var on := cyc >= go_at - wt and cyc < go_at
	if on:
		var a := float(w.get("shake", 0.035))
		vis.position = m.get("vis_at", Vector3.ZERO) + Vector3(randf_range(-a, a), randf_range(-a, a) * 0.5, 0.0)
		if int(m.get("warned", -1)) != n:
			m["warned"] = n
			var at := _mover_at(m)
			if peak.player != null and peak.near_p.distance_to(at) < 30.0:
				peak.audio.play(str(w.get("sound", "steam_hiss")), at, float(w.get("db", -4.0)), float(w.get("pitch", 1.2)))
	elif bool(m.get("warn_on", false)):
		vis.position = m.get("vis_at", Vector3.ZERO)
	elif not on and not m.has("vis_at"):
		m["vis_at"] = vis.position  # (where its drawn piece sits when still: a model's own offset)
	m["warn_on"] = on


## ...AND YOU CAN SEE IT COMING: a piece that lives in a socket grinds and puffs dust at
## the socket's mouth just before it starts back in. (`socket`: where the mouth is.)
const SOCKET_TELL_S := 0.5


func _socket_tell(m: Dictionary) -> void:
	var mo: Dictionary = m.mo
	var t_out := float(mo.get("t_out", 0.5))
	var h_out := float(mo.get("hold_out", 1.0))
	var total := t_out + h_out + float(mo.get("t_in", 0.5)) + float(mo.get("hold_in", 1.0))
	var ph := peak.clock + float(mo.get("phase", 0.0))
	var cyc := fposmod(ph, total)
	var n := int(floor(ph / total))
	if m.has("cy"):
		h_out = float(m.cy_now[1])
		cyc = float(m.cy_now[4])
		n = int(m.cy.n)
	if int(m.get("told", -1)) == n or cyc < t_out + h_out - SOCKET_TELL_S or cyc > t_out + h_out:
		return
	m["told"] = n
	var at := Peak.v2((m.def as Dictionary).socket)
	if peak.player == null or peak.near_p.distance_to(at) > 26.0:
		return
	peak.audio.play("dust_trickle", at, -2.0, 1.25)
	peak.zones.burst(at, "dust")


## OFF THE END OF ITS ROAD A MOVER IS A LOOSE THING (Parker 11-12, of the cart that runs
## off the broken trestle: it "falls too slow and should instead have physics a little
## after it falls". It never fell: it was slid down a drawn curve to the Sump at 5 m/s,
## fifteen seconds of glide). A path with `loose` in its motion is followed only that many
## metres; there the mover becomes a rigid body with the speed and the lean it had, and
## tips, falls and knocks about as the world decides. Hands and feet on it stay on it
## (the welds are made again on the new body, which stands exactly where the old one
## did). It goes home after its usual `reset`.
func _let_loose(m: Dictionary) -> void:
	var mo: Dictionary = m.mo
	var def: Dictionary = m.def
	var at: Array = _along(m, float(m.dist))
	var pos: Vector2 = at[0]
	var dir: Vector2 = at[1]
	var rb := RigidBody3D.new()
	rb.mass = float(mo.get("mass", 140.0))
	rb.collision_layer = Climber.LAYER_WORLD
	rb.collision_mask = Climber.LAYER_WORLD
	rb.axis_lock_linear_z = true
	rb.axis_lock_angular_x = true
	rb.axis_lock_angular_y = true
	rb.gravity_scale = float(mo.get("fall_g", LOOSE_G))
	rb.linear_damp = 0.03
	rb.angular_damp = 0.25
	rb.can_sleep = false
	rb.contact_monitor = true  # (is it lying on something: see _tick_loose)
	rb.max_contacts_reported = 6
	var pm := PhysicsMaterial.new()
	pm.friction = 0.7
	pm.bounce = 0.3
	rb.physics_material_override = pm
	var grips := false
	for sh in def.shapes:
		peak._add_shapes(rb, peak._pts(sh.pts), -Peak.HALF, Peak.HALF)
		grips = grips or peak.kind_grips(str(sh.kind))
	if not grips:
		rb.set_meta("no_weld", true)
	rb.transform = Transform3D(Basis(Vector3.BACK, float(m.angle)), Vector3(pos.x, pos.y, 0))
	var first: Node3D = m.nodes[0]
	first.get_parent().add_child(rb)
	rb.linear_velocity = Vector3(dir.x, dir.y, 0) * float(m.v)
	rb.angular_velocity = Vector3(0, 0, float(mo.get("tip", 0.9)) * (1.0 if dir.x < 0.0 else -1.0))  # (nose down)
	Climber.sync_server(rb)  # THE LATE TRANSFORM LAW: the welds below anchor where it is
	(m.vis as Node3D).reparent(rb, false)
	# It falls past ropes and chains, never onto them (a rope's pieces are solid to
	# anything that looks for the world, and a hanging chain would catch a falling cart).
	for r in ropes:
		if r.area == m.area:
			for seg: RigidBody3D in r.segs:
				rb.add_collision_exception_with(seg)
			if r.bob != null:
				rb.add_collision_exception_with(r.bob)
	var c := peak.player
	if c != null:
		for i in c.limbs.size():
			if c.limbs[i].grab_other != null and m.nodes.has(c.limbs[i].grab_other):
				c.release(i)
				c.limbs[i].regrip = 0.0
				c.attach(i, rb)
	for node: AnimatableBody3D in m.nodes:
		node.collision_layer = 0
	m["loose"] = rb
	m["loose_v"] = rb.linear_velocity
	m["loose_bang"] = 0.0
	m["loose_wet"] = false
	m.run = false
	m.arrived = peak.clock
	m.speed = 0.0
	if str(m.id).begins_with("cart"):
		_cart_sound(m)  # (its roll on the rails stops)


const LOOSE_G := 0.55  # a loose mover's gravity against the engine's (a faller's: 5.4 m/s2)


## A wrapping mover's loose double: a rigid body where the piece was, with a copy of its
## look, a little speed and a tip forward. Hands and feet on the piece go with it. The
## piece itself carries on round its line unseen and comes back at its start. The stray
## splashes where it lands, sinks, and is taken away once nobody holds it.
var _strays: Array = []  # [body, born, went under at (-1: dry)]


func _let_stray(m: Dictionary, d: float) -> void:
	var mo: Dictionary = m.mo
	var def: Dictionary = m.def
	var at: Array = _along(m, d)
	var pos: Vector2 = at[0]
	var dir: Vector2 = at[1]
	var rb := RigidBody3D.new()
	rb.mass = float(mo.get("mass", 60.0))
	rb.collision_layer = Climber.LAYER_WORLD
	rb.collision_mask = Climber.LAYER_WORLD
	rb.axis_lock_linear_z = true
	rb.axis_lock_angular_x = true
	rb.axis_lock_angular_y = true
	rb.gravity_scale = float(mo.get("fall_g", LOOSE_G))
	rb.linear_damp = 0.03
	rb.angular_damp = 0.25
	rb.can_sleep = false
	var pm := PhysicsMaterial.new()
	pm.friction = 0.6
	pm.bounce = 0.35
	rb.physics_material_override = pm
	var grips := false
	for sh in def.shapes:
		peak._add_shapes(rb, peak._pts(sh.pts), -Peak.HALF * 0.5, Peak.HALF * 0.5)
		grips = grips or peak.kind_grips(str(sh.kind))
	if not grips:
		rb.set_meta("no_weld", true)
	rb.transform = Transform3D(Basis(Vector3.BACK, float(m.angle)), Vector3(pos.x, pos.y, 0))
	var first: Node3D = m.nodes[0]
	first.get_parent().add_child(rb)
	rb.set_meta("area", str(m.area))  # (a board of its area may kick it: note 146)
	var push := float(mo.get("push", 1.2))
	rb.linear_velocity = Vector3(dir.x, dir.y, 0) * maxf(push, float(mo.get("speed", 1.0)))
	rb.angular_velocity = Vector3(0, 0, float(mo.get("tip", 1.4)) * (1.0 if dir.x < 0.0 else -1.0))
	Climber.sync_server(rb)  # THE LATE TRANSFORM LAW
	var look: Node3D = Peak.kit(str(def.model)) if def.has("model") else null
	if look == null:
		look = _shapes_mesh(peak.areas[0], def.shapes)
	elif def.has("model_scale"):
		look.scale = Vector3.ONE * float(def.model_scale)  # (drawn at the size the piece on the line was: note 147's ice blocks)
	rb.add_child(look)
	for r in ropes:
		if r.area == m.area:
			for seg: RigidBody3D in r.segs:
				rb.add_collision_exception_with(seg)
	var c := peak.player
	if c != null:
		for i in c.limbs.size():
			if c.limbs[i].grab_other != null and m.nodes.has(c.limbs[i].grab_other):
				c.release(i)
				c.limbs[i].regrip = 0.0
				c.attach(i, rb)
	# (`melt`: a y. Once the stray has fallen under it, it melts away: note 147, the glacier's ice blocks go over the
	# meltwater pool's lip into the great falls "where they will melt away as they fall", never 300 m down the well.)
	_strays.append([rb, peak.clock, -1.0, float(mo.get("melt", -INF))])


func _tick_strays() -> void:
	var t := peak.clock
	for k in range(_strays.size() - 1, -1, -1):
		var row: Array = _strays[k]
		var rb: RigidBody3D = row[0]
		if not is_instance_valid(rb):
			_strays.remove_at(k)
			continue
		var here := Vector2(rb.position.x, rb.position.y)
		# THE KICKER (note 146, Los Barriles): a loose barrel that meets a board of its area is thrown up and
		# back into the background, never into the falls, as a rock is off note 91's board.
		var board := _board_under(str(rb.get_meta("area", "")), here, 0.9)
		if not board.is_empty() and not _player_limbs_on([rb]):
			_kick_stray(board, rb)
			_strays.remove_at(k)
			continue
		if float(row[2]) < 0.0 and peak.zones.water_at(here) != null:
			row[2] = t
			rb.linear_damp = 2.4
			rb.angular_damp = 2.0
			rb.gravity_scale *= 0.4
			peak.zones.splash_at(here, 1.3, rb.linear_velocity.length())
		# Gone once it has lain in the water a while, or long after it left, and nobody has it.
		var melting := row.size() > 3 and here.y < float(row[3])
		if melting and row.size() == 4:
			row.append(true)
			peak.zones.burst(here, "frost", 1.6)  # (it goes to spray in the falls)
		var done := melting or (float(row[2]) >= 0.0 and t - float(row[2]) > 5.0) or t - float(row[1]) > 20.0 or here.y < -70.0
		if done and not _player_limbs_on([rb]):
			if rb.scale.x > 0.12:
				rb.scale *= 0.9  # (it shrinks away, as a broken plank's pieces do)
			else:
				rb.queue_free()
				_strays.remove_at(k)


## DOWN THE DRAIN (playtest three, note 159, Parker 11-28, of La Esclusa's barrels: "have the barrels spin and
## get sucked down the drain instead of launching into the background, and have it take a second"). A wrapping
## mover whose motion has `drain` {"x": the eye's x, "z": its depth (0: the play plane), "y": the surface,
## "turns": 1.5, "time": 1.1, "depth": 1.6, "dir": 1 (counter-clockwise from above) or -1} is, at its `loose`
## metres (where it would have gone loose), caught by the whirlpool: its look circles the eye, the circle
## tightening, tips up end-on, spins faster and sinks into the eye, in `time` s, with a swirl of drops and a
## gulp, and is gone. Nothing touches it once it is caught (hands on it let go: the water and its pipe have
## you). The piece on its line comes back at its start, as before. (It needs no board: the course takes the
## board away.)
var _drains: Array = []  # {n, born, def}
var drained := 0  # (for the probes: how many have gone down)


func _drain_away(m: Dictionary, d: float) -> void:
	var mo: Dictionary = m.mo
	var def: Dictionary = m.def
	var dr: Dictionary = mo.drain
	var pos: Vector2 = _along(m, d)[0]
	_release_from(m.nodes)
	var look: Node3D = Peak.kit(str(def.model)) if def.has("model") else null
	if look == null:
		look = _shapes_mesh(peak.areas[0], def.shapes)
	elif def.has("model_scale"):
		look.scale = Vector3.ONE * float(def.model_scale)
	var n := Node3D.new()
	n.add_child(look)
	(m.nodes[0] as Node3D).get_parent().add_child(n)
	var eye := Vector2(float(dr.get("x", pos.x)), float(dr.get("z", 0.0)))  # (x, z: the whirlpool lies on the water)
	var from := Vector2(pos.x, float(m.get("zoff", 0.0))) - eye
	var y := float(dr.get("y", pos.y))
	n.position = Vector3(pos.x, pos.y, float(m.get("zoff", 0.0)))
	n.rotation.z = float(m.angle)
	_drains.append({"n": n, "born": peak.clock, "dr": dr, "eye": eye, "r0": maxf(0.25, from.length()), "a0": from.angle(),
		"y0": pos.y, "y": y, "roll0": float(m.angle), "gulped": false, "next_swirl": peak.clock})
	peak.audio.play("water_paddle", pos, -2.0, 0.7)
	drained += 1


func _fly_drains() -> void:
	var t := peak.clock
	for k in range(_drains.size() - 1, -1, -1):
		var dn: Dictionary = _drains[k]
		var n: Node3D = dn.n
		if not is_instance_valid(n):
			_drains.remove_at(k)
			continue
		var dr: Dictionary = dn.dr
		var dur := maxf(0.3, float(dr.get("time", 1.1)))
		var f := clampf((t - float(dn.born)) / dur, 0.0, 1.0)
		var dir := signf(float(dr.get("dir", 1.0)))
		# round the eye, faster and faster as the circle tightens
		var a := float(dn.a0) + dir * float(dr.get("turns", 1.5)) * TAU * f * f
		var r := float(dn.r0) * pow(1.0 - f, 1.3)
		var eye: Vector2 = dn.eye
		var sink := float(dr.get("depth", 1.6)) * smoothstep(0.5, 1.0, f)
		var bob := lerpf(float(dn.y0), float(dn.y), smoothstep(0.0, 0.25, f))
		n.position = Vector3(eye.x + cos(a) * r, bob - sink, eye.y + sin(a) * r)
		# it tips up end-on, and spins about its own length, faster and faster
		var spin := a + dir * TAU * 3.0 * f * f * f
		n.basis = Basis(Vector3.UP, -spin) * Basis(Vector3.BACK, lerp_angle(float(dn.roll0), PI * 0.5, smoothstep(0.15, 0.6, f)))
		var at := Vector2(eye.x, float(dn.y))
		if t >= float(dn.next_swirl):
			dn.next_swirl = t + 0.12
			peak.zones.burst(Vector2(n.position.x, float(dn.y)), "drops", 0.5 + f, Vector2.UP)
		if f > 0.75 and not bool(dn.gulped):
			dn.gulped = true
			peak.zones.splash_at(at, 0.9)
			peak.audio.play("water_paddle", at, 0.0, 0.55)
			peak.audio.play("drip", at, -2.0, 0.6)
		if f >= 1.0:
			n.queue_free()
			_drains.remove_at(k)


## A kicked stray, flown as a thrown rock is: [its look, velocity, spin, depth, gone under y, when].
var _kicked: Array = []


func _kick_stray(board: Dictionary, rb: RigidBody3D) -> void:
	var def: Dictionary = board.def
	var fly := Node3D.new()
	fly.transform = rb.transform
	rb.get_parent().add_child(fly)
	for ch in rb.get_children():
		if not ch is CollisionShape3D:
			rb.remove_child(ch)
			fly.add_child(ch)
	rb.queue_free()
	var v := Vector3(float(def.throw[0]) * randf_range(0.8, 1.25), float(def.throw[1]) * randf_range(0.92, 1.1), float(def.throw[2]) * randf_range(0.9, 1.1))
	var spin := Vector3(randf_range(-2.0, 2.0), randf_range(-1.5, 1.5), randf_range(2.0, 5.0))
	_kicked.append([fly, v, spin, float(def.depth), float(def.gone), peak.clock])
	var at := Vector2(fly.position.x, fly.position.y)
	peak.audio.play("kick_thwack", at, -5.0, randf_range(0.8, 0.95))
	peak.zones.splash_at(at, 0.8)


func _fly_kicked(delta: float) -> void:
	for k in range(_kicked.size() - 1, -1, -1):
		var row: Array = _kicked[k]
		var n: Node3D = row[0]
		if not is_instance_valid(n) or peak.clock - float(row[5]) > 6.0:
			if is_instance_valid(n):
				n.queue_free()
			_kicked.remove_at(k)
			continue
		var v: Vector3 = row[1]
		v.y -= 9.8 * FALLER_G * delta
		var p := n.position + v * delta
		if p.z <= float(row[3]):
			p.z = float(row[3])
			v.z = 0.0
		row[1] = v
		n.position = p
		n.rotation += (row[2] as Vector3) * delta
		var s := lerpf(1.0, 0.6, clampf(p.z / minf(float(row[3]), -0.01), 0.0, 1.0))
		n.scale = Vector3(s, s, s)
		if p.y < float(row[4]) and v.y < 0.0:
			n.queue_free()
			_kicked.remove_at(k)


func _tick_loose(m: Dictionary) -> void:
	var rb: RigidBody3D = m.loose
	var mo: Dictionary = m.mo
	var t := peak.clock
	var here := Vector2(rb.position.x, rb.position.y)
	# It bangs on what it hits (a sudden change of speed), not more than twice a second.
	var v := rb.linear_velocity
	if (v - (m.loose_v as Vector3)).length() > 3.0 and t - float(m.loose_bang) > 0.5:
		m.loose_bang = t
		peak.audio.play("cart_crash" if str(m.id).begins_with("cart") else "gondola_clunk", here, clampf(-8.0 + (v - (m.loose_v as Vector3)).length(), -8.0, 3.0))
	m.loose_v = v
	# Water takes its speed and lets it sink (it is iron and oak).
	var wet: bool = peak.zones.water_at(here) != null
	if wet != bool(m.loose_wet):
		m.loose_wet = wet
		rb.linear_damp = 2.2 if wet else 0.03
		rb.angular_damp = 2.0 if wet else 0.25
		rb.gravity_scale = float(mo.get("fall_g", LOOSE_G)) * (0.45 if wet else 1.0)
		if wet:
			peak.zones.splash_at(here, 1.6, v.length())
	# A FALLING CART IS HEAVIER THAN YOUR GRIP. Holding only the cart, you go with it.
	# Holding something else as well (a hand found the chain as you went under it), you
	# keep that and lose the cart: without this a 22 kg climber on a chain held 140 kg of
	# cart up by the feet. Lying on the rock or in the water it pulls on nobody.
	var held := _player_limbs_on([rb])
	if held and not wet and rb.get_colliding_bodies().is_empty():
		for l in peak.player.limbs:
			if l.grab_other != null and l.grab_other != rb:
				_release_from([rb])
				held = false
				break
	# Home again, as a cart at the end of its road goes: once its wait is over and nobody
	# is near it or on it (or the wait is long over and nobody is on it).
	var away := peak.player == null or peak.near_p.distance_to(here) > 22.0
	var reset := float(mo.get("reset", 10.0))
	var since := t - float(m.arrived)
	if ((since > reset and away and not held) or (since > reset * 3.0 and not held) or here.y < -70.0) and _home_clear(m):
		_loose_home(m)


## THE CHOCK (a1_dress item 7, page 1.7): a wooden wedge under a cart's wheel, at `chock`
## (x, y from the cart's home: on the rail). It is scenery, never solid. When the cart
## starts it jumps out, tumbling, and lies where it falls; it is back when the cart is.
func _build_chock(m: Dictionary, at: Array, root: Node3D) -> void:
	var n: Node3D = Peak.kit("mine_chock")
	if n == null:
		n = LuchaKit.box(Vector3(0.45, 0.32, 0.3), Color("#8A5A32"), Vector3(0, 0.16, 0))
	var home: Vector2 = (m.home as Vector2) + Vector2(float(at[0]), float(at[1]))
	n.position = Vector3(home.x, home.y, 0.0)
	root.add_child(n)
	m["chock"] = n
	m["chock_home"] = n.position


func _kick_chock(m: Dictionary) -> void:
	var n: Node3D = m.get("chock")
	if n == null or not n.visible:
		return
	var away := signf(n.position.x - ((m.home as Vector2).x)) if absf(n.position.x - (m.home as Vector2).x) > 0.01 else 1.0
	var tw := n.create_tween()
	tw.set_parallel(true)
	tw.tween_property(n, "position:x", n.position.x + away * 1.6, 0.7)
	tw.tween_property(n, "position:y", n.position.y + 0.9, 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(n, "position:y", n.position.y - 6.0, 0.6).set_delay(0.25).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(n, "rotation:z", -away * TAU * 1.5, 0.85)
	tw.chain().tween_callback(func() -> void: n.visible = false)


func _reset_chock(m: Dictionary) -> void:
	var n: Node3D = m.get("chock")
	if n == null:
		return
	n.position = m.chock_home
	n.rotation = Vector3.ZERO
	n.visible = true


func _loose_home(m: Dictionary) -> void:
	var rb: RigidBody3D = m.loose
	_release_from([rb])
	(m.vis as Node3D).reparent(m.nodes[0], false)
	rb.queue_free()
	m.erase("loose")
	m.dist = 0.0
	m.v = 0.0
	m.arrived = -1.0
	m.board_t = 0.0
	_reset_chock(m)
	m.angle = 0.0
	m.offset = Vector2.ZERO
	m.prev = m.home
	m.speed = 0.0
	for node: AnimatableBody3D in m.nodes:
		node.transform = Transform3D(Basis(), Vector3((m.home as Vector2).x, (m.home as Vector2).y, 0))
		node.collision_layer = Climber.LAYER_WORLD
		Climber.sync_server(node)


## A cart's own voice: the roll while it runs, a clack at every rail joint (4 m).
## A cart's rolling loop stopped (the code review, 12-17): nothing ticks it once its area sleeps or the climb is left,
## so it played on from the frozen cart.
func _roll_quiet(m: Dictionary) -> void:
	var roll = m.get("roll")
	if roll != null and is_instance_valid(roll) and (roll as AudioStreamPlayer3D).playing:
		(roll as AudioStreamPlayer3D).stop()


func _cart_sound(m: Dictionary) -> void:
	var node: Node3D = m.nodes[0]
	var roll: AudioStreamPlayer3D = m.get("roll")
	if roll == null:
		var s := PeakAudio._looped(PeakAudio.SFX_DIR + "cart_roll_loop.wav")
		if s == null:
			return
		roll = AudioStreamPlayer3D.new()
		roll.stream = s
		roll.bus = "Effects"
		roll.unit_size = 9.0
		roll.max_distance = 60.0
		node.add_child(roll)
		m["roll"] = roll
		m["clack_at"] = 0.0
	if bool(m.run) and not roll.playing:
		roll.play()
	elif not bool(m.run) and roll.playing:
		roll.stop()
	if bool(m.run):
		roll.pitch_scale = clampf(0.6 + float(m.v) * 0.07, 0.6, 1.5)
		roll.volume_db = clampf(-8.0 + float(m.v) * 1.2, -8.0, 6.0)
		if float(m.dist) - float(m.clack_at) > 4.0:
			m.clack_at = m.dist
			peak.audio.play("cart_clack", _mover_at(m), 0.0)
	else:
		m.clack_at = m.dist


## A BELL RUNG BY HAND (note 289: the announcer's bell, no cord): a mover with "toll" tolls when a limb takes hold of
## it or a body strikes it, and rocks to rest; its clapper hangs in it, short of its lip.
func _tick_toll(m: Dictionary) -> void:
	var vis: Node3D = m.vis
	if vis != null and not m.has("toll_clap"):
		var clap: Node3D = Peak.kit("cumbre_bell_clapper")
		if clap != null:
			clap.scale = Vector3(1.0, float((m.def.toll as Dictionary).get("clapper", 0.8)), 1.0)
			vis.add_child(clap)
		m["toll_clap"] = clap
	var on := _player_limbs_on(m.nodes)
	if on and not bool(m.get("toll_on", false)):
		peak.audio.play("summit_bell", _mover_at(m))
		m["toll_t"] = peak.clock
	m["toll_on"] = on
	if vis != null:
		var e := peak.clock - float(m.get("toll_t", -99.0))
		vis.rotation.z = 0.22 * exp(-e * 1.2) * sin(e * 5.5) if e < 8.0 else 0.0


## True while the mover `id` stands at its home, not started (a zone's "while": peak_zones._zone_on). An unknown id
## counts as home.
## Sends the mover `id` straight home, as if it had never set off (note 272: the void's spit-out resets the
## machine room). Its lever, if any, re-arms by itself once it is home.
func mover_reset(id: String) -> void:
	var m: Dictionary = movers.get(id, {})
	if m.is_empty() or (not bool(m.run) and float(m.arrived) < 0.0 and float(m.dist) <= 0.0):
		return
	m.run = false
	m.dist = 0.0
	m.v = 0.0
	m.arrived = -1.0
	m.board_t = 0.0
	m["pulled"] = false
	# (the code review, 12-17: a reset mid roll-home left `homing` on, so the next ride rolled back the moment it arrived;
	# a reset within the slam's ghost time left the cart with no collision for good, its restore never reached)
	m["homing"] = false
	m.erase("fly")
	if m.has("slam_layers"):
		var layers: Array = m.slam_layers
		for k in mini(layers.size(), (m.nodes as Array).size()):
			if m.nodes[k] is CollisionObject3D:
				(m.nodes[k] as CollisionObject3D).collision_layer = int(layers[k])
		m.erase("slam_layers")
	peak.audio.play("gondola_clunk", _mover_at(m))


func mover_home(id: String) -> bool:
	var m: Dictionary = movers.get(id, {})
	if m.is_empty():
		return true
	return not bool(m.run) and float(m.arrived) < 0.0 and float(m.dist) <= 0.0


func _mover_at(m: Dictionary) -> Vector2:
	return (m.home as Vector2) + (m.offset as Vector2)


## THE CRYSTAL RHINO BEETLE (playtest note 120; Parker 11-14: "add a little crystal rhino beetle
## that walks back and forth along this area's floor and if he runs into you, he knocks you
## slightly up and launches you in the direction he is facing. He turns around at each end").
## A pingpong `path` mover whose def has `walker`:
## - his model faces the way he walks and turns round on the spot in his pause at each end (his
##   face toward the camera halfway round, over `turn` s);
## - six legs (the `legs` model hung at `hips`, mirrored to the far side) step in two tripods as
##   far as he walks (a cycle every `stride` m), and his body bobs;
## - a piece of the climber he walks INTO (in front of his face, below his back: a piece on his
##   back is riding him) throws the whole climber his way, as the bounce caps throw: every grip
##   let go, the body's middle sent `v` m/s forward and `up` m/s up, a thwack and a chime, dust
##   and a glint. Never a knock-out (the crunch rule passes him by too);
## - HE STAYS ON THE PLANE AND SOLID (playtest three, note 180, Parker 11-28: "Make the bug in this room hit
##   harder and not move to the background"). He was a ghost after a throw, stepping round you behind the play
##   plane; that is gone. After a throw he waits out his `cool` s; then, if you are still in front of him, he
##   throws you again (lying in his path gets you thrown, not walked through). While he can't throw (his
##   cool-down) and you are in his way, he turns round there and walks back the other way: you are never
##   pushed under him. So his walk is his own: he goes to and fro at `speed`, waits `wait` at each end, and
##   turns round early where you block him (`_walk_step`).
const WALK_BACK := 0.33  # m over his foot: a piece above this, over his shell, is on his back
const WALK_HORN := 0.55  # m: in front of his face the horn reaches this high
var bumps := 0  # (for the probes: how many times the beetle has thrown the climber)
var last_bump := {}


func _build_walker(m: Dictionary) -> void:
	var w: Dictionary = (m.def as Dictionary).walker
	var body: Node3D = m.nodes[0]
	var vis: Node3D = m.vis
	var root := Node3D.new()
	root.name = "Walker"
	body.remove_child(vis)
	root.add_child(vis)
	body.add_child(root)
	var legs: Array = []
	var hips: Array = w.get("hips", [])
	var n := hips.size()
	for side: float in [1.0, -1.0]:
		for i in n:
			var h: Array = hips[i]
			var pivot := Node3D.new()
			pivot.position = Vector3(float(h[0]), float(h[1]), float(h[2]) * side)
			var leg: Node3D = Peak.kit(str(w.legs)) if w.has("legs") else null
			if leg == null:
				leg = LuchaKit.box(Vector3(0.03, 0.03, 0.17), Color("#4A3892"), Vector3(0.0, -0.05, 0.08))
			pivot.add_child(leg)
			vis.add_child(pivot)
			# front legs splay forward, rear legs back; the far side's are turned round
			var splay := float(w.get("splay", 0.55)) * ((1.0 - 2.0 * float(i) / float(n - 1)) if n > 1 else 0.0)
			var base := splay if side > 0.0 else PI - splay
			legs.append({"n": pivot, "base": base, "s": side, "off": PI * float((i + (0 if side > 0.0 else 1)) % 2), "y": pivot.position.y})
			pivot.rotation.y = base
	m["walk"] = {"legs": legs, "root": root, "vis": vis, "bob_y": vis.position.y, "yaw": 0.0, "set": false, "face": 1.0,
		"phase": 0.0, "prev": _mover_at(m), "hit_t": -INF, "blocked": false}


## His own walk (note 180): [where along his road he is] this tick. He starts where the plain to-and-fro would
## have him at the clock's start (his phase), then walks: `speed` along, `wait` at each end, and where you
## block him (`blocked`, set by _tick_walker) he stops, turns round (his `turn` s) and goes back.
func _walk_step(m: Dictionary, total: float, speed: float, wait: float, delta: float) -> float:
	var st: Dictionary = m.walk
	var mo: Dictionary = m.mo
	if not st.has("d"):
		var leg := total / speed
		var cyc := fposmod(peak.clock + float(mo.get("phase", 0.0)), 2.0 * (leg + wait))
		if cyc < leg:
			st["d"] = cyc * speed
			st["dir"] = 1.0
			st["wait_left"] = 0.0
		elif cyc < leg + wait:
			st["d"] = total
			st["dir"] = -1.0
			st["wait_left"] = leg + wait - cyc
		elif cyc < 2.0 * leg + wait:
			st["d"] = total - (cyc - leg - wait) * speed
			st["dir"] = -1.0
			st["wait_left"] = 0.0
		else:
			st["d"] = 0.0
			st["dir"] = 1.0
			st["wait_left"] = 2.0 * (leg + wait) - cyc
	var w: Dictionary = (m.def as Dictionary).walker
	if bool(st.blocked) and float(st.wait_left) <= 0.0:
		st.dir = -float(st.dir)
		st.wait_left = float(w.get("turn", 0.7))
		turns_back += 1
	st.blocked = false
	var dd := float(st.d)
	if float(st.wait_left) > 0.0:
		st.wait_left = float(st.wait_left) - delta
	else:
		dd += float(st.dir) * speed * delta
		if dd >= total:
			dd = total
			st.dir = -1.0
			st.wait_left = wait
		elif dd <= 0.0:
			dd = 0.0
			st.dir = 1.0
			st.wait_left = wait
	st.d = dd
	return dd


var turns_back := 0  # (for the probes: how many times a walker has turned round in front of a climber it couldn't throw)


func _tick_walker(m: Dictionary, delta: float) -> void:
	var w: Dictionary = (m.def as Dictionary).walker
	var st: Dictionary = m.walk
	var pts: PackedVector2Array = m.pts
	var cum: PackedFloat32Array = m.cum
	var total := cum[cum.size() - 1]
	var d := float(m.dist)
	var pos := _mover_at(m)
	var moved: Vector2 = pos - (st.prev as Vector2)
	st.prev = pos
	var out := signf(pts[pts.size() - 1].x - pts[0].x)  # (the way he walks from his road's first point)
	var face := out * float(st.get("dir", 1.0))  # (his own walk: the way he is going, or about to go once he has turned)
	st.face = face
	# he turns round on the spot, face to the camera halfway (yaw 0: east; -PI: west)
	var want := 0.0 if face > 0.0 else -PI
	var yaw := float(st.yaw)
	if not bool(st.set):
		yaw = want
		st.set = true
	var new_yaw := move_toward(yaw, want, PI / maxf(0.1, float(w.get("turn", 0.7))) * delta)
	var dyaw := absf(new_yaw - yaw)
	st.yaw = new_yaw
	var root: Node3D = st.root
	root.rotation.y = new_yaw
	# the legs step as far as he goes (and as he turns), in two tripods; his body bobs on each step
	var stride := maxf(0.05, float(w.get("stride", 0.24)))
	st.phase = fposmod(float(st.phase) + TAU * (moved.length() + dyaw * 0.17) / stride, TAU)
	var ph := float(st.phase)
	var amp := float(w.get("swing", 0.35))
	var lift := float(w.get("lift", 0.018))
	for L: Dictionary in st.legs:
		var a := ph + float(L.off)
		var pv: Node3D = L.n
		pv.rotation.y = float(L.base) + float(L.s) * amp * sin(a)
		pv.position.y = float(L.y) + lift * maxf(0.0, cos(a))
	(st.vis as Node3D).position.y = float(st.bob_y) + float(w.get("bob", 0.008)) * absf(sin(ph))
	# THE THROW
	var t := peak.clock
	var c := peak.player
	var live := c != null and c.state == Climber.State.LIVE
	var nearest := INF
	var hit := Vector2.INF
	if live:
		var front := float(w.get("front", 0.33))
		var reach := float(w.get("reach", 0.08))
		for b: RigidBody3D in c.bodies.values():
			nearest = minf(nearest, (peak.local_of(Climber.pos2(b)) - pos).length())
		if nearest < 2.5:
			# what he walks INTO: the climber's shapes in a box in front of him up to under his back's top
			# (a piece lying on his back is riding), and in front of his face up to his horn's point
			hit = _walker_touch(pos, face, 0.0, front + reach, 0.02, WALK_BACK - 0.06)
			if not hit.is_finite():
				hit = _walker_touch(pos, face, front - 0.04, front + reach + 0.04, 0.02, WALK_HORN)
	if bool(w.get("gentle", false)):
		# (note 135, the garden's snail: he throws nobody; he turns round in front of you)
		if live and nearest < 3.0:
			var fr := float(w.get("front", 0.33))
			if _walker_touch(pos, face, fr - 0.1, fr + float(w.get("reach", 0.08)), 0.03, 0.5).is_finite():
				st.blocked = true
		root.position.z = 0.0
		return
	if live and hit.is_finite():
		var cool := t - float(st.hit_t) >= float(w.get("cool", 1.2))
		if cool and float(st.get("wait_left", 0.0)) <= 0.0 and moved.length() / maxf(delta, 0.0001) > 0.3:
			_walker_throw(m, c, face, hit, pos)
		elif t - float(st.hit_t) > 0.4 and (not cool or float(st.get("wait_left", 0.0)) <= 0.0):
			# (he can't throw you yet, and you are still in his way once the throw has had time to clear you: he
			# turns round, never over you)
			st.blocked = true
	root.position.z = 0.0


var _walk_q: PhysicsShapeQueryParameters3D = null


## The climber's piece in a box beside the walker (x0 .. x1 along his facing from his middle, y0 .. y1
## over his foot), as the physics has its shapes; INF if none.
func _walker_touch(pos: Vector2, face: float, x0: float, x1: float, y0: float, y1: float) -> Vector2:
	if _walk_q == null:
		_walk_q = PhysicsShapeQueryParameters3D.new()
		_walk_q.shape = BoxShape3D.new()
		_walk_q.collision_mask = Climber.LAYER_LIVE
	(_walk_q.shape as BoxShape3D).size = Vector3(x1 - x0, y1 - y0, 1.0)
	var mid := peak.world_of(pos + Vector2(face * (x0 + x1) * 0.5, (y0 + y1) * 0.5))
	_walk_q.transform = Transform3D(Basis(), Vector3(mid.x, mid.y, 0.0))
	var mine: Array = peak.player.bodies.values()
	for h: Dictionary in peak.get_world_3d().direct_space_state.intersect_shape(_walk_q, 8):
		var o: Object = h.get("collider")
		if o != null and mine.has(o):
			return peak.local_of(Climber.pos2(o as RigidBody3D))
	return Vector2.INF


func _walker_throw(m: Dictionary, c: Climber, face: float, hit: Vector2, pos: Vector2) -> void:
	var w: Dictionary = (m.def as Dictionary).walker
	var st: Dictionary = m.walk
	var com_v := c.velocity()
	var want := Vector2(face * maxf(float(w.get("v", 3.0)), com_v.x * face), maxf(float(w.get("up", 1.8)), com_v.y))
	c.release_all()
	for l in c.limbs:
		l.regrip = 0.3
	for b: RigidBody3D in c.bodies.values():
		b.linear_velocity += Vector3(want.x - com_v.x, want.y - com_v.y, 0.0)
	st.hit_t = peak.clock
	peak.audio.play("kick_thwack", hit, 2.0, 1.15)
	peak.audio.play("crystal_chime", hit, -3.0, 1.3)
	peak.zones.burst(Vector2(hit.x, pos.y + 0.05), "dust", 0.7, Vector2(face, 1.0))
	peak.zones.burst(pos + Vector2(face * 0.36, 0.32), "glitter", 0.6, Vector2(face, 1.0))
	peak.cam_kick = maxf(peak.cam_kick, 0.25)
	bumps += 1
	last_bump = {"at": hit, "face": face, "v": want, "t": peak.clock}


## A mover that hits hard knocks you out: any piece inside its box while it moves fast.
func _mover_ko(m: Dictionary) -> void:
	var c := peak.player
	if c == null or _ko_wait > 0.0 or c.knockout_left > 0.0:
		return
	var tip_speed := float(m.speed)
	if str(m.type) in ["spin", "swing"]:
		tip_speed = 3.0  # (its arms sweep: judged by the hit below)
	if tip_speed < 2.5:
		return
	# (the code review, 12-17: its outlines are worked out once and a far mover is passed over; the altar cross's 13
	# shapes were rebuilt for three body parts every tick)
	if not m.has("ko_pts"):
		var polys: Array = []
		var far := 0.0
		for sh in (m.def as Dictionary).shapes:
			var poly: PackedVector2Array = peak._pts(sh.pts)
			polys.append(poly)
			for q: Vector2 in poly:
				far = maxf(far, q.length())
		m["ko_pts"] = polys
		m["ko_r"] = far + 3.0
	if peak.near_p.distance_to(_mover_at(m)) > float(m.ko_r):
		return
	for pname in ["head", "chest", "pelvis"]:
		var b: RigidBody3D = c.bodies.get(pname)
		if b == null:
			continue
		var p := (peak.local_of(Climber.pos2(b)) - _mover_at(m)).rotated(-float(m.angle))
		for poly: PackedVector2Array in m.ko_pts:
			if Geometry2D.is_point_in_polygon(p, poly):
				var rel := Vector2(b.linear_velocity.x, b.linear_velocity.y).length()
				if str(m.type) in ["spin", "swing"] and rel < 1.0 and p.length() * absf(float((m.mo as Dictionary).get("rpm", 6.0))) * TAU / 60.0 < 2.0:
					continue
				_ko_wait = 2.5
				c.knock_out()
				peak.audio.play("knock_out_bonk", peak.local_of(Climber.pos2(b)), 3.0)
				return


## THE CRITTERS: PLACED THINGS THAT ANSWER A TOUCH (playtest three, notes 176 and 193). A critter stands where
## it is put (the area's `critters`, peaklib's `critter`, `frog_hole` and `big_bug`) and does one thing when
## the climber comes to it: it throws the whole climber at `v` (m/s; every grip let go, as the burro's kick),
## knocked out if `ko`, then waits `cool` s before it can do it again.
## - note 176, LA PRESA'S FROGS (Parker 11-28: "If you get near one, a frog pops out and punches you off to the
##   right, knocking you out"): `pop` {"axis": "x" or "z", "out": m, "t": s}: the frog hides in its hole and pops
##   out along x (out of a riser, `out` m that way) or forward along z (from `out` m behind, to the play plane)
##   when any piece of the climber comes within `near` m of the hole (and inside `zone`, if given: "on that
##   step"), punches, and pulls back in. Not solid, not a hold.
## - note 193, THE GARDEN'S BIG BUG (Parker 11-28: "If you touch him, he head butts you to the left"): `shapes`
##   make him solid and slick (never a hold); touching him, any piece within `pad` of his box, has him rear
##   back and butt you `v` (west and up), not knocked out.
## The model's origin is the critter's `at` (its foot, or its hole's mouth); `face` is the way it punches or
## butts (+1 east, -1 west), and its model is mirrored for -1 unless `flip` says otherwise.
const CRITTER_NEAR := 1.5  # m: a frog's reach from its hole, if its own `near` isn't given
const CRITTER_PUNCH_S := 0.35  # s: out, the punch and the hold before it goes back in
const CRITTER_BACK_S := 0.3  # s: going back in
var critters: Array = []
var critter_hits := 0  # (for the probes: how many times a critter has thrown the climber)
var last_critter := {}


func _build_critter(a: Dictionary, def: Dictionary, root: Node3D) -> void:
	var at := Peak.v2(def.at)
	var z := float(def.get("z", 0.0))
	var holder := Node3D.new()
	holder.position = Vector3(at.x, at.y, z)
	root.add_child(holder)
	var look: Node3D = Peak.kit(str(def.get("model", ""))) if def.has("model") else null
	if look == null:
		look = LuchaKit.box(Vector3(0.5, 0.45, 0.4), Color("#6F8F3A"), Vector3(0.0, 0.22, 0.0))
	var face := float(def.get("face", 1.0))
	look.scale = Vector3.ONE * float(def.get("scale", 1.0))
	if bool(def.get("flip", face < 0.0)):
		look.scale.x = -look.scale.x
	var mover := Node3D.new()  # (what the pop and the punch move; the look sits on it)
	mover.add_child(look)
	holder.add_child(mover)
	var body: AnimatableBody3D = null
	var lo := Vector2(-0.3, 0.0)
	var hi := Vector2(0.3, 0.5)
	if def.has("shapes"):
		body = AnimatableBody3D.new()
		body.sync_to_physics = false
		body.collision_layer = Climber.LAYER_WORLD
		body.collision_mask = 0
		body.set_meta("no_weld", true)  # (solid, never a hold)
		var pm := PhysicsMaterial.new()
		pm.friction = 0.02
		body.physics_material_override = pm
		lo = Vector2(INF, INF)
		hi = Vector2(-INF, -INF)
		for sh in def.shapes:
			peak._add_shapes(body, peak._pts(sh.pts), -Peak.HALF, Peak.HALF)
			for p in sh.pts:
				lo = lo.min(Peak.v2(p))
				hi = hi.max(Peak.v2(p))
		body.position = Vector3(at.x, at.y, 0.0)
		root.add_child(body)
		Climber.sync_server(body)
	var pop: Dictionary = def.get("pop", {})
	var cr := {"id": str(def.get("id", "")), "area": str(a.id), "def": def, "at": at, "z": z, "face": face, "mover": mover,
		"look": look, "body": body, "lo": lo, "hi": hi, "pop": pop, "t": -INF, "out": 0.0, "phase": randf() * TAU}
	# ITS FIST (the maker's model: `frog` and `frog_fist`): the punch is the fist's, out along the model's +x and
	# back; without one the whole critter lunges.
	var fist := look.find_child("frog_fist", true, false) as Node3D
	if fist != null:
		cr["fist"] = fist
		cr["fist_at"] = fist.position
	# ITS PIVOTS (the maker's big bug, jardin_big_bug: identity parts): each named part is hung in a Node3D at its
	# pivot (its mesh offset by minus the pivot), a pivot's `parent` the name of another's: [name, node, at, parent].
	var piv := {}
	for pv in def.get("pivots", []):
		var part := look.find_child(str(pv[1]), true, false) as Node3D
		if part == null:
			continue
		var at3 := Vector3(float(pv[2][0]), float(pv[2][1]), float(pv[2][2]))
		var holder2 := Node3D.new()
		var up: Node3D = part.get_parent()
		var base := Vector3.ZERO
		if str(pv[3]) != "" and piv.has(str(pv[3])):
			up = piv[str(pv[3])][0]
			base = piv[str(pv[3])][1]
		up.add_child(holder2)
		holder2.position = at3 - base
		part.reparent(holder2, false)
		part.position = -at3
		piv[str(pv[0])] = [holder2, at3]
	if not piv.is_empty():
		cr["piv"] = piv
		var bnode: Node3D = null
		if def.has("body_node"):
			bnode = look.find_child(str(def.body_node), true, false) as Node3D
		if bnode != null:
			cr["body_node"] = bnode
	if not pop.is_empty():
		_critter_place(cr, 0.0, 0.0)
	critters.append(cr)


## The pop's place: `out` 0 (in its hole) .. 1 (out), and the punch's lunge on top.
## THE BIG BUG'S MOTION (note 193, the maker's contract): the butt: his head turns about +z to -25 degrees (rears
## back, 0.25 s), then to +15 (0.12 s) as he slides 6 cm forward, then back to 0 (0.25 s); idle: his body breathes
## (1.5% in y), his head nods (3 degrees), his antennae twitch (12), and now and then his paw scrapes (-20) with a
## snort. [his slide forward, m]
func _critter_bug(cr: Dictionary, since: float, delta: float) -> float:
	var piv: Dictionary = cr.piv
	cr.phase = fposmod(float(cr.phase) + delta, 1000.0)
	var ph := float(cr.phase)
	var head := 0.0
	var slide := 0.0
	if since < 0.25:
		head = -25.0 * _ease(since / 0.25)
	elif since < 0.37:
		var k := (since - 0.25) / 0.12
		head = lerpf(-25.0, 15.0, _ease(k))
		slide = 0.06 * _ease(k)
	elif since < 0.62:
		var k := (since - 0.37) / 0.25
		head = lerpf(15.0, 0.0, _ease(k))
		slide = 0.06 * (1.0 - _ease(k))
	else:
		head = 3.0 * sin(ph * 1.3)
	if piv.has("head"):
		(piv.head[0] as Node3D).rotation.z = deg_to_rad(head)
	for k2 in ["ant_n", "ant_f"]:
		if piv.has(k2):
			(piv[k2][0] as Node3D).rotation.z = deg_to_rad(12.0 * sin(ph * (7.0 if k2 == "ant_n" else 5.3)) * (0.5 + 0.5 * sin(ph * 0.9)))
	if piv.has("paw"):
		# now and then (every 6 to 9 s) the paw scrapes, to -20 and back over 0.6 s, with a snort
		var next := float(cr.get("scrape_at", ph + 4.0))
		if not cr.has("scrape_at"):
			cr["scrape_at"] = next
		var into := ph - next
		var paw := 0.0
		if into >= 0.0 and into < 0.6:
			paw = -20.0 * sin(into / 0.6 * PI)
			if not bool(cr.get("snorted", false)):
				cr["snorted"] = true
				if peak.player != null and peak.near_p.distance_to(cr.at) < 25.0:
					peak.audio.play("bellows_whoosh", cr.at, -8.0, 0.6)
		elif into >= 0.6:
			cr["scrape_at"] = ph + randf_range(6.0, 9.0)
			cr["snorted"] = false
		(piv.paw[0] as Node3D).rotation.z = deg_to_rad(paw)
	if cr.has("body_node"):
		var bn: Node3D = cr.body_node
		bn.scale = Vector3(1.0, 1.0 + 0.015 * sin(ph * 1.6), 1.0)
	return slide


## A pop's `rest` [x, y, z] (the maker's contract for aguas_presa_frog: its offset from the hole's centre while it
## hides: (-1.5, 0, 0) in a bore, (0, -0.72, -0.5) behind a thin wall with an eye and a lid showing) is slid to
## (0, 0, 0) to come out (x mirrored for a critter facing west); or the older `axis` and `out`.
func _critter_place(cr: Dictionary, out: float, lunge: float) -> void:
	var pop: Dictionary = cr.pop
	var mv: Node3D = cr.mover
	var face := float(cr.face)
	var dist := float(pop.get("out", 0.5))
	var hide := Vector3.ZERO
	if pop.has("rest"):
		var r: Array = pop.rest
		hide = Vector3(float(r[0]) * face, float(r[1]), float(r[2]))
	elif not pop.is_empty():
		hide = Vector3(0.0, 0.0, -dist) if str(pop.get("axis", "x")) == "z" else Vector3(-dist * face, 0.0, 0.0)
	var strike := Vector3.ZERO
	if cr.has("fist"):
		(cr.fist as Node3D).position = (cr.fist_at as Vector3) + Vector3(lunge, 0.0, 0.0)  # (the model's own +x; mirrored with it)
	else:
		strike = Vector3(face * lunge, 0.0, 0.0)
	mv.position = hide * (1.0 - out) + strike
	# a touch bigger while it strikes, so it reads from the camera
	var big := 1.0 + float((cr.def as Dictionary).get("swell", 0.0)) * clampf(lunge / maxf(0.01, float((cr.def as Dictionary).get("lunge", 0.18))), 0.0, 1.0)
	mv.scale = Vector3.ONE * big
	mv.visible = pop.is_empty() or pop.has("rest") or out > 0.02


func _tick_critters(delta: float) -> void:
	var c := peak.player
	var t := peak.clock
	var live := c != null and c.state == Climber.State.LIVE and c.knockout_left <= 0.0
	for cr: Dictionary in critters:
		if not bool(peak._area_active.get(cr.area, true)):
			continue
		var def: Dictionary = cr.def
		var since := t - float(cr.t)
		var cool := since >= float(def.get("cool", 1.5))
		# its motion: popped out, the punch's lunge, back in; or, for one that stands, its breath
		var pop: Dictionary = cr.pop
		var pt := float(pop.get("t", 0.12))
		var out := 0.0
		var lunge := 0.0
		if since < pt:
			out = _ease(since / maxf(0.01, pt))
		elif since < pt + CRITTER_PUNCH_S:
			out = 1.0
			var k := (since - pt) / CRITTER_PUNCH_S
			lunge = float(def.get("lunge", 0.18)) * sin(clampf(k * 2.2, 0.0, 1.0) * PI * 0.5) * (1.0 - smoothstep(0.6, 1.0, k))
		elif since < pt + CRITTER_PUNCH_S + CRITTER_BACK_S:
			out = 1.0 - _ease((since - pt - CRITTER_PUNCH_S) / CRITTER_BACK_S)
		if pop.is_empty() and cr.has("piv"):
			lunge = _critter_bug(cr, since, delta)
		elif pop.is_empty():
			# (a big bug: he rears back, then butts: a turn of his look about his foot, back and forth)
			var rear := 0.0
			if since < 0.5:
				var k2 := since / 0.5
				rear = -0.22 * sin(clampf(k2 * 2.0, 0.0, 1.0) * PI * 0.5) * (1.0 - k2) + 0.12 * sin(k2 * PI) * float(k2 > 0.35)
				lunge = float(def.get("lunge", 0.25)) * sin(clampf((k2 - 0.3) / 0.4, 0.0, 1.0) * PI)
			(cr.mover as Node3D).rotation.z = rear * -float(cr.face)
			# breathing, between times
			cr.phase = fposmod(float(cr.phase) + delta * 1.6, TAU)
			(cr.look as Node3D).position.y = 0.012 * sin(float(cr.phase))
		_critter_place(cr, out, lunge)
		if not live or not cool:
			continue
		# what sets it off
		var hit := Vector2.INF
		if pop.is_empty():
			hit = _critter_touch(cr, c)
		else:
			hit = _critter_near(cr, c)
		if not hit.is_finite():
			continue
		cr.t = t
		var v := Peak.v2(def.get("v", [4.0, 1.5]))
		var com_v := c.velocity()
		c.release_all()
		for l in c.limbs:
			l.regrip = 0.45
		for b: RigidBody3D in c.bodies.values():
			b.linear_velocity += Vector3(v.x - com_v.x, v.y - com_v.y, 0.0)
		if bool(def.get("ko", false)):
			_ko_wait = 2.5
			c.knock_out()
			peak.audio.play("knock_out_bonk", hit, 3.0)
		peak.audio.play(str(def.get("sound", "kick_thwack")), hit, 2.0, float(def.get("pitch", 1.0)))
		peak.zones.burst(hit, "dust", 0.7, Vector2(signf(v.x), 1.0))
		peak.cam_kick = maxf(peak.cam_kick, 0.3)
		critter_hits += 1
		last_critter = {"id": cr.id, "at": hit, "v": v, "t": t, "ko": bool(def.get("ko", false))}


## A frog's trigger: the climber's piece nearest its hole, if one is within `near` (and in its `zone`).
func _critter_near(cr: Dictionary, c: Climber) -> Vector2:
	var def: Dictionary = cr.def
	var near := float(def.get("near", CRITTER_NEAR))
	var zone: Array = def.get("zone", [])
	var best := Vector2.INF
	var bd := near
	for b: RigidBody3D in c.bodies.values():
		var p := peak.local_of(Climber.pos2(b))
		if not zone.is_empty() and not Peak.rect_has(zone, p):
			continue
		var d := p.distance_to(cr.at)
		if d <= bd:
			bd = d
			best = p
	return best


## A big bug's: any of the climber's pieces within `pad` of his box.
func _critter_touch(cr: Dictionary, c: Climber) -> Vector2:
	var pad := float((cr.def as Dictionary).get("pad", 0.12))
	var lo: Vector2 = (cr.at as Vector2) + (cr.lo as Vector2) - Vector2(pad, pad)
	var hi: Vector2 = (cr.at as Vector2) + (cr.hi as Vector2) + Vector2(pad, pad)
	for b: RigidBody3D in c.bodies.values():
		var p := peak.local_of(Climber.pos2(b))
		if p.x >= lo.x and p.x <= hi.x and p.y >= lo.y and p.y <= hi.y:
			return p
	return Vector2.INF


## THE TURNING SPIKE DISCS (playtest three, note 187, La Columna: the maker's gruta_collar_disc). A disc (an
## area's `discs`, peaklib `spike_disc`) is one model turning about its own +y on the climb's clock, its basis
## RotZ(rot) * RotY(a), a = -(a0 + rate * (t - shift)) degrees, its hub `at` [x, y, z] behind the play plane;
## and its spikes' holds, driven from the same clock, so the drawing and the holds never drift apart. Spike k
## stands at `spikes[k]` degrees in the model (from +x toward +z); its world angle th = spikes[k] + a0 + rate *
## (t - shift). Where it crosses the play plane (|th - 90| <= the disc's reach) its hold sits on z 0 at
## hub_xy + u * depth / tan(th) (u: the model's +x in the world, depth: how far the hub is behind), the spike's
## hexagon cut by the plane: corners along u at +-rho / sin(th) and +-rho / (2 sin th), flats +-0.866 rho along
## the axle; rho `rho` while |th - 90| <= `full`, narrowing to nothing at the disc's rim. Past `solid` degrees it
## is not there to hold (a hand on it is let go), and comes back on the far side of the turn.
var discs: Array = []


func _build_disc(a: Dictionary, def: Dictionary, root: Node3D) -> void:
	var at: Array = def.at
	var hub := Vector3(float(at[0]), float(at[1]), float(at[2]))
	var look: Node3D = Peak.kit(str(def.get("model", "gruta_collar_disc")))
	if look == null:
		look = LuchaKit.cyl(float(def.get("r", 6.17)), 0.3, Color("#55409A"), Vector3.ZERO, Vector3.UP)
	var turn := Node3D.new()
	turn.position = hub
	turn.add_child(look)
	root.add_child(turn)
	var rot := deg_to_rad(float(def.get("rot", 0.0)))
	var u := Vector2(cos(rot), sin(rot))
	var v := Vector2(-sin(rot), cos(rot))
	var m := {"id": str(def.id), "speed": 0.8, "spin": 0.0, "disc": true, "home": hub, "offset": Vector2.ZERO, "nodes": []}  # (the last three: what the stuck rule and the rope test read of any mover)
	var spikes: Array = []
	for k in (def.get("spikes", []) as Array).size():
		var sb := AnimatableBody3D.new()
		sb.sync_to_physics = false
		sb.collision_layer = 0
		sb.collision_mask = 0
		var pm := PhysicsMaterial.new()
		pm.friction = 1.0
		sb.physics_material_override = pm
		var cs := CollisionShape3D.new()
		var sh := ConvexPolygonShape3D.new()
		cs.shape = sh
		sb.add_child(cs)
		sb.position = Vector3(hub.x, hub.y - 50.0, 0.0)
		sb.set_meta("peak_kind", str(def.get("kind", "crystal")))
		root.add_child(sb)
		Climber.sync_server(sb)
		_mover_of[sb.get_instance_id()] = m
		spikes.append({"body": sb, "shape": sh, "thm": float(def.spikes[k]), "on": false})
	discs.append({"def": def, "area": str(a.id), "turn": turn, "hub": hub, "rot": rot, "u": u, "v": v, "spikes": spikes, "m": m})
	_tick_disc(discs[-1])


## The disc's turn now (degrees: the model's a) and a spike's world angle th.
func disc_angle(d: Dictionary) -> float:
	var def: Dictionary = d.def
	return -(float(def.get("a0", 54.9)) + float(def.get("rate", 7.0866)) * (peak.clock - float(def.get("shift", 0.0))))


## Where spike `sp`'s hold is now (the course's metres), its hexagon's rho and whether it is solid.
func disc_spike(d: Dictionary, sp: Dictionary) -> Array:
	var def: Dictionary = d.def
	var th := fposmod(float(sp.thm) - disc_angle(d), 360.0)
	var off := absf(th - 90.0)
	var reach := float(def.get("reach", 35.07))
	if off > reach:
		return [Vector2.INF, 0.0, false, th]
	var depth := -float((d.hub as Vector3).z)
	var s := sin(deg_to_rad(th))
	var r_now := depth / maxf(0.05, s)
	var r_full := depth / sin(deg_to_rad(90.0 - float(def.get("full", 28.6))))
	var rim := float(def.get("r", 6.17))
	var rho := float(def.get("rho", 0.22))
	if r_now > r_full:
		rho *= clampf((rim - r_now) / maxf(0.01, rim - r_full), 0.0, 1.0)
	var at := Vector2((d.hub as Vector3).x, (d.hub as Vector3).y) + (d.u as Vector2) * depth / tan(deg_to_rad(th))
	return [at, rho, off <= float(def.get("solid", 33.3)) and rho > 0.01, th]


func _tick_disc(d: Dictionary) -> void:
	var rot := float(d.rot)
	var a := deg_to_rad(disc_angle(d))
	(d.turn as Node3D).basis = Basis(Vector3.BACK, rot) * Basis(Vector3.UP, a)
	var u: Vector2 = d.u
	var v: Vector2 = d.v
	var dt := 1.0 / float(Engine.physics_ticks_per_second)
	var fastest := 0.0
	for sp: Dictionary in d.spikes:
		var r: Array = disc_spike(d, sp)
		var sb: AnimatableBody3D = sp.body
		var solid := bool(r[2])
		if solid:
			var rho := float(r[1])
			var s := maxf(0.2, sin(deg_to_rad(float(r[3]))))
			var hx := rho / s
			# (its outline made again only once it has changed by a centimetre: a shape remade under a held hand
			# every tick shook the hand off its weld and tore the body)
			if absf(hx - float(sp.get("hx", -1.0))) > 0.01 or absf(rho - float(sp.get("rho", -1.0))) > 0.01:
				sp["hx"] = hx
				sp["rho"] = rho
				var pts := PackedVector3Array()
				for p: Vector2 in [u * hx, u * hx * 0.5 + v * 0.866 * rho, -u * hx * 0.5 + v * 0.866 * rho, -u * hx,
						-u * hx * 0.5 - v * 0.866 * rho, u * hx * 0.5 - v * 0.866 * rho]:
					pts.append(Vector3(p.x, p.y, -Peak.HALF))
					pts.append(Vector3(p.x, p.y, Peak.HALF))
				(sp.shape as ConvexPolygonShape3D).points = pts
			var w: Vector2 = r[0]
			var was: Vector3 = sb.position
			sb.position = Vector3(w.x, w.y, 0.0)  # (the area's root is the course's own metres)
			if bool(sp.on):
				fastest = maxf(fastest, Vector2(w.x - was.x, w.y - was.y).length() / dt)
		if solid != bool(sp.on):
			sp.on = solid
			sb.collision_layer = Climber.LAYER_WORLD if solid else 0
			if not solid:
				_release_from([sb])  # (it leaves the play plane under the hand: let go, cleanly)
				sp.erase("hx")
				sb.position = Vector3(sb.position.x, sb.position.y - 50.0, 0.0)
	(d.m as Dictionary).speed = fastest


# ---------------------------------------------------------------- holds with behaviours

## A HOLD ANSWERS THE HAND (E2, the never-built rows of 12-09: a8.6 "chalk dust from a hold as a hand takes it", a7.7
## "the kick's puff of dust and straw", a9.1/9.3 "more snow from the bridge you are on"). Any hold's def may carry
## `take` {burst, scale, tone, sound, db, pitch, every}: as a hand or foot takes it, a burst at the hand (falling, at
## the hold's depth) and/or a sound; with `every` s, the burst again that often while it is held. Whatever the hold's
## type does, it still does ("touch": a hold that does nothing else).
var takes := 0  # (for the probes)


func _take_event(h: Dictionary, tk: Dictionary, at: Vector2, fresh: bool) -> void:
	var t := peak.clock
	if not fresh:
		if float(tk.get("every", 0.0)) <= 0.0 or t < float(h.get("take_next", 0.0)):
			return
	h["take_next"] = t + float(tk.get("every", 0.0))
	takes += 1
	if tk.has("burst"):
		var tone := peak.zones.tone_of(str(h.area), str(tk.get("tone", "")))
		peak.zones.burst(at, str(tk.burst), float(tk.get("scale", 0.6)), Peak.v2(tk.get("dir", [0.0, -1.0])), float(tk.get("z", 0.5)), tone)
	if fresh and tk.has("sound"):
		peak.audio.play(str(tk.sound), at, float(tk.get("db", -6.0)), float(tk.get("pitch", 1.0)))


## ...AND THE FOOT (E2: a8.1 "a creak from the step as it takes your weight", "a dull boom from the tin underfoot"). A
## solid with `stand` {sound, db, pitch, burst, scale, tone} plays it as a foot comes onto it (within a hand's breadth
## of its outline, from none on it), at most once in `gap` s (0.5).
var stands: Array = []  # [def, pts (PackedVector2Array), area id, feet on it last tick, when it last sounded, its box]
var stood := 0  # (for the probes)


func add_stand(def: Dictionary, pts: PackedVector2Array, a: Dictionary) -> void:
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for q in pts:
		lo = lo.min(q)
		hi = hi.max(q)
	stands.append([def, pts, str(a.id), false, -99.0, Rect2(lo, hi - lo).grow(0.5)])


func _tick_stands() -> void:
	var c := peak.player
	if c == null or stands.is_empty():
		return
	var feet: Array = []
	for i in c.limbs.size():
		if not bool(c.limbs[i].def.arm):
			feet.append([peak.local_of(c.limb_end(i)), float(c.limbs[i].end_r) + 0.06])
	for row: Array in stands:
		if not bool(peak._area_active.get(row[2], true)):
			continue
		var on := false
		var at := Vector2.ZERO
		for f: Array in feet:
			var p: Vector2 = f[0]
			if not (row[5] as Rect2).has_point(p):
				continue
			on = Geometry2D.is_point_in_polygon(p, row[1])
			var pts: PackedVector2Array = row[1]
			for k in pts.size():
				if on:
					break
				on = Geometry2D.get_closest_point_to_segment(p, pts[k], pts[(k + 1) % pts.size()]).distance_to(p) < float(f[1])
			if on:
				at = p
				break
		var def: Dictionary = row[0]
		if on and not bool(row[3]) and peak.clock - float(row[4]) > float(def.get("gap", 0.5)):
			row[4] = peak.clock
			stood += 1
			if def.has("sound"):
				peak.audio.play(str(def.sound), at, float(def.get("db", -6.0)), float(def.get("pitch", 1.0)))
			if def.has("burst"):
				peak.zones.burst(at, str(def.burst), float(def.get("scale", 0.5)), Vector2.UP, 0.5, peak.zones.tone_of(str(row[2]), str(def.get("tone", ""))))
		row[3] = on


## NOTHING COMES BACK INSIDE ANYONE (Parker 12-11, note 299, of the dynamite rung: "make this dynamite not respawn if you are
## right there, it is respawning and bisecting us"). A hold whose time is up (dynamite, a crumbled or rotten step, a brittle
## ledge, a hanging rung: every `back_at`) waits till no climber's body part, anyone's, is inside its outline grown by
## BACK_ROOM; it looks again every tick, then grows in as ever. The ones who tried are frozen: they don't count.
const BACK_ROOM := 0.4  # m
var _back_q: PhysicsShapeQueryParameters3D = null


func _spot_clear(h: Dictionary, at = null) -> bool:
	var body: CollisionObject3D = h.body
	if not is_instance_valid(body) or not body.is_inside_tree():
		return true
	if not h.has("back_room"):
		h["back_room"] = _grown_shapes(body)
	if _back_q == null:
		_back_q = PhysicsShapeQueryParameters3D.new()
		_back_q.collision_mask = Climber.LAYER_LIVE | Climber.LAYER_FROZEN
	var space := body.get_world_3d().direct_space_state
	_back_q.transform = (body.get_parent() as Node3D).global_transform * (at as Transform3D) if at != null else body.global_transform
	for shape: Shape3D in h.back_room:
		_back_q.shape = shape
		for hit: Dictionary in space.intersect_shape(_back_q, 64):
			var o = hit.get("collider")
			if o == null or not (o is Node) or not (o as Node).has_meta("climber"):
				continue
			var who = (o as Node).get_meta("climber")
			if is_instance_valid(who) and (who as Climber).state != Climber.State.FROZEN:
				return false
	return true


## The same for a mover about to stand at its start again (a cart, a zip line's trolley, the ice tower grown back): is
## anyone in the very place? No room round it: the ones waiting beside it on its dock don't hold it up.
func _home_clear(m: Dictionary) -> bool:
	var body: CollisionObject3D = m.nodes[0]
	if not m.has("home_room"):
		m["home_room"] = {"body": body, "back_room": _grown_shapes(body, -0.03)}
	return _spot_clear(m.home_room, Transform3D(Basis(), Vector3((m.home as Vector2).x, (m.home as Vector2).y, 0)))


## A body's outlines grown by BACK_ROOM all round, as convex shapes the depth of the climb, in the body's own metres.
func _grown_shapes(body: CollisionObject3D, room := BACK_ROOM) -> Array:
	var outlines: Array = []
	if body.has_meta("peak_pts"):
		outlines.append(body.get_meta("peak_pts"))
	else:
		var m = _mover_of.get(body.get_instance_id())
		if m != null:
			for sh in (m as Dictionary).def.shapes:
				outlines.append(peak._pts(sh.pts))
	var out: Array = []
	for pts: PackedVector2Array in outlines:
		for big: PackedVector2Array in Geometry2D.offset_polygon(pts, room):
			var parts: Array = Geometry2D.decompose_polygon_in_convex(big)
			if parts.is_empty():
				big.reverse()
				parts = Geometry2D.decompose_polygon_in_convex(big)
			for part: PackedVector2Array in (parts if not parts.is_empty() else [big]):
				var p3 := PackedVector3Array()
				for p in part:
					p3.append(Vector3(p.x, p.y, -Peak.HALF))
					p3.append(Vector3(p.x, p.y, Peak.HALF))
				var cv := ConvexPolygonShape3D.new()
				cv.points = p3
				out.append(cv)
	return out


## Where a growing hold grows from (E16): its def's `collar`, or the top of its outline over its middle.
func _collar_of(h: Dictionary) -> Vector2:
	var def: Dictionary = h.def
	if def.has("collar"):
		return Peak.v2(def.collar)
	var body: Node = h.body
	var mid := _hold_middle(h.body)
	if body.has_meta("peak_pts"):
		var top := -INF
		for q: Vector2 in body.get_meta("peak_pts"):
			top = maxf(top, q.y)
		return Vector2(mid.x, top)
	return mid


const STAPLE_SHADER := preload("res://stages/peak/staple.gdshader")
var _staple_materials := {}

func _staple_fade(h: Dictionary, elapsed: float, duration: float) -> void:
	if not h.has("staples"):
		var meshes := (h.vis as Node).find_children("*", "MeshInstance3D", true, false)
		if meshes.is_empty():
			return  # The decoration may still be streaming.
		for mesh: MeshInstance3D in meshes:
			var source := mesh.get_active_material(0) as ShaderMaterial
			if source == null:
				continue
			if not _staple_materials.has(source):
				var material := source.duplicate() as ShaderMaterial
				material.shader = STAPLE_SHADER
				_staple_materials[source] = material
			mesh.material_override = _staple_materials[source]
		h.staples = meshes
	var amount := smoothstep(0.0, 0.2, elapsed) * (1.0 - smoothstep(duration - 0.3, duration, elapsed))
	if h.get("amount", -1.0) != amount:
		h.amount = amount
		for mesh: MeshInstance3D in h.staples:
			mesh.set_instance_shader_parameter("wetness", amount)


func _tick_holds(delta: float) -> void:
	var t := peak.clock
	var c := peak.player
	if c != null:
		for i in c.limbs.size():
			var l: Dictionary = c.limbs[i]
			var o = l.grab_other
			var fresh: bool = o != null and _last_grab.get(i) != o
			_last_grab[i] = o
			if o == null or not is_instance_valid(o) or not (o as Node).has_meta("peak_hold"):
				if _grip_on.has(i):  # (the code review, 12-17: the hiss was "stopped" for every free limb every tick)
					_grip_on.erase(i)
					peak.audio.held_stop("hiss%d" % i)
				continue
			var h: Dictionary = (o as Node).get_meta("peak_hold")
			var def: Dictionary = h.def
			var at := peak.local_of(c.limb_end(i))
			if h.type == "kick":
				# The model faces +X unless mirrored. Only the hind leg and hip react.
				var rear := signf(float(def.v[0]))
				var local_hand: Vector3 = o.to_local(c.bodies[l.def.end].global_position)
				if rear * local_hand.x < 0.24:
					continue
			if def.has("take"):
				_take_event(h, def.take, at, fresh)
			match str(h.type):
				"timed":
					if _grip_on.get(i) != o:
						_grip_on[i] = o
						_grip_t[i] = 0.0
						_grip_warned[i] = false
					_grip_t[i] = float(_grip_t[i]) + delta
					var limit := float(def.t)
					var hot := limit < 1.8
					var tell: Dictionary = _tell_of(h)
					var used := float(_grip_t[i]) / maxf(limit, 0.05)
					if not tell.is_empty():
						# You watch the time run out: the hold heats (see the holds' own loop
						# below) and the hand on it smokes, thicker and thicker.
						h["heat"] = maxf(float(h.get("heat", 0.0)), used)
						h["held_at"] = t
						if t - float(_tell_t.get(i, -9.0)) > lerpf(0.2, 0.07, used):
							_tell_t[i] = t
							peak.zones.burst(at, str(tell.hand_puff), 0.35 + 0.9 * used)
							if float(_grip_t[i]) > limit - 0.5:
								peak.zones.burst(_hold_at(h), str(tell.spit), 0.6)
					if hot and not bool(def.get("quiet", false)):
						# THE HISS (note 172): a steam loop on the held joint from the moment the hand takes it,
						# rising in loudness and pitch with its heat, into the sizzle and the burst it has. (Every hot
						# timed hold: 2.9's hot pipe joints and the hot plates; a hold's own "quiet" stills it.)
						peak.audio.held_loop("hiss%d" % i, "steam_loop", _hold_at(h), lerpf(-20.0, -1.0, used), lerpf(0.75, 1.7, used * used))
					if not bool(_grip_warned[i]) and float(_grip_t[i]) > limit - 0.5:
						_grip_warned[i] = true
						peak.audio.play("sizzle" if hot else "ice_tick", at)
					if float(_grip_t[i]) >= limit:
						var end: RigidBody3D = c.bodies[l.def.end]
						peak.audio.held_stop("hiss%d" % i)
						c.release(i)
						l.regrip = float(def.get("rearm", 0.6))
						_grip_on.erase(i)
						peak.audio.play("steam_hiss" if hot else "ice_crack", at, -3.0)
						if not tell.is_empty():
							# It lets go with a bang you can't miss, flicks the hand off, and
							# the hand shows why it won't take the next hold yet.
							for kind in tell.go:
								peak.zones.burst(at, str(kind), 1.5)
							var away := (at - _hold_at(h))
							away = away.normalized() if away.length() > 0.02 else Vector2.UP
							end.apply_central_impulse(Vector3(away.x, away.y + 0.4, 0) * end.mass * 1.6)
							_burn_hand(i, end, tell, float(def.get("rearm", 0.6)))
				"crumble":
					if float(h.break_at) < 0.0 and float(h.back_at) < 0.0:
						h.break_at = t + float(def.t)
						var note := str((o as Node).get_meta("peak_tag", ""))
						if note.begins_with("chime"):
							# THE SCALE, IN ORDER (the design asked for a rising scale up the
							# prism's eight shelves; the eight notes were there, and the game
							# picked one at random every time): each shelf plays its own.
							peak.audio.play("crystal_chime_%02d" % clampi(int(note.substr(5)), 1, 8), at, 2.0)
						elif str(h.get("kind", "")) == "rusty":
							peak.audio.play("plank_creak", at, 0.0, 0.7)
						else:
							peak.audio.play("plank_creak" if str(h.area) in ["a0", "a1", "a7"] else ("crystal_chime" if str(h.area) == "a3" else "ice_tick"), at)
				"dynamite":
					if fresh and float(h.get("lit_at", -1.0)) < 0.0 and float(h.get("back_at", -1.0)) < 0.0:
						h["lit_at"] = t  # its fuse lights (note 58)
						peak.audio.play("sizzle", at, 2.0)
				"kick":
					if fresh:
						var launch := Peak.v2(def.v)
						var v := Vector2(signf(launch.x), 1.0).normalized() * launch.length()
						c.release_all()
						for lm in c.limbs:
							lm.regrip = 0.45
						for b: RigidBody3D in c.bodies.values():
							b.angular_velocity = Vector3.ZERO
							b.linear_velocity = Vector3(v.x, v.y, 0)
						peak.audio.play("kick_thwack", at, 2.0)
						Sound.play_at("donkey", Vector3(c.limb_end(i).x, c.limb_end(i).y, 0), -2.0)
	var awake := peak._area_active
	for h in holds:
		if float(h.back_at) < 0.0 and float(h.break_at) < 0.0 and h.type != "dynamite" and (h.type == "crumble" or not bool(awake.get(h.area, true))):
			continue  # (12-16: nothing is happening to it, or its area is asleep; a wet one is put right the tick its area wakes)
		var body: CollisionObject3D = h.body
		match str(h.type):
			"crumble":
				if float(h.break_at) >= 0.0 and t < float(h.break_at):
					# It shudders before it goes.
					var left := float(h.break_at) - t
					var amp := 0.035 * clampf(1.0 - left / maxf(0.2, float((h.def as Dictionary).t)), 0.2, 1.0)
					(h.vis as Node3D).position = Vector3(randf_range(-amp, amp), randf_range(-amp, amp), 0)
					if h.has("cracks"):
						# Touched, the cracks spread and it sheds: you watch it go.
						(h.cracks as Node3D).visible = true
						if t >= float(h.get("chip_at", 0.0)):
							h["chip_at"] = t + 0.22
							var mid := _hold_at(h)
							peak.zones.burst(mid + Vector2(randf_range(-0.4, 0.4), -0.1), "glitter" if str(h.kind) == "crazed" else "dust", 0.35, Vector2.DOWN)
				if float(h.break_at) >= 0.0 and t >= float(h.break_at):
					h.break_at = -1.0
					h.back_at = t + float((h.def as Dictionary).get("respawn", 8.0))
					_release_from([body])
					body.collision_layer = 0
					(h.vis as Node3D).visible = false
					(h.vis as Node3D).position = Vector3.ZERO
					var hangs := _hang_rung(h, true)
					if h.has("cracks"):
						(h.cracks as Node3D).visible = false  # (it comes back cracked as it was, no worse)
						var mid2 := _hold_at(h)
						peak.zones.burst(mid2, "glitter" if str(h.kind) == "crazed" else "dust", 1.6)
						if str(h.kind) == "rusty":
							peak.zones.burst(mid2, "sparks", 0.8)
							peak.audio.play("hammer_clang", mid2, -4.0, 0.8)
					elif not hangs:
						# (12-02: a breakable drawn uncracked, a1's rotten planks or a6's chockstone, goes in a puff too)
						peak.zones.burst(_hold_at(h), "dust", 1.2)
					if not hangs:
						_crumble(h)
					var at := Vector2(body.global_position.x, body.global_position.y)
					if body is StaticBody3D and body.get_child_count() > 0:
						at = _body_centre(body)
					var area := str(h.area)
					peak.audio.play("plank_snap" if area in ["a0", "a1", "a7"] else ("crystal_shatter" if area == "a3" else ("ice_shatter" if area in ["a8", "a9"] else "rock_crumble")), at, 1.0)
				elif float(h.back_at) >= 0.0 and t < float(h.back_at) and t >= float(h.back_at) - float((h.def as Dictionary).get("grow", 0.0)):
					# IT GROWS BACK FROM ITS COLLAR (E16, a9.2: "a new big icicle growing from its collar"): a breakable whose
					# def has `grow` s is drawn growing for its respawn's last `grow` s, down from `collar` [x, y] (the top
					# of its outline, over its middle), long before it can be held: thin and short, then whole.
					if not _spot_clear(h):
						h.back_at = float(h.back_at) + delta  # (someone is in its place: it stops growing till they go, note 299)
					var gv: Node3D = h.vis
					gv.visible = true
					var col := _collar_of(h)
					var g := smoothstep(0.0, 1.0, 1.0 - (float(h.back_at) - t) / maxf(0.05, float((h.def as Dictionary).grow)))
					var sx := lerpf(0.35, 1.0, g)
					var sy := maxf(0.02, g)
					gv.scale = Vector3(sx, sy, 1.0)
					gv.position = Vector3(col.x * (1.0 - sx), col.y * (1.0 - sy), 0.0)
				elif float(h.back_at) >= 0.0 and t >= float(h.back_at) and _spot_clear(h):
					h.back_at = -1.0
					body.collision_layer = int(h.layer)
					var v: Node3D = h.vis
					v.visible = true
					if _hang_rung(h, false):
						# A gust knocks it back into its socket with a clank and a puff of rust: it is whole at once.
						var mid0 := _hold_middle(body)
						v.scale = Vector3.ONE
						v.position = Vector3.ZERO
						peak.audio.play("hammer_clang", mid0, -4.0, 0.8)
						peak.zones.burst(mid0, "dust", 0.8)
						continue
					if float((h.def as Dictionary).get("grow", 0.0)) > 0.0:
						v.scale = Vector3.ONE  # (E16: it has grown already, from its collar)
						v.position = Vector3.ZERO
						continue
					# It grows back from its own middle. (Its drawn piece is laid out in the
					# area's own metres, so a bare scale grew it from the area's zero point: a
					# plank 180 m from there flew in across the mine and shot past its place.
					# Parker 11-12: "respawn with weird graphical glitches".)
					var mid := _hold_middle(body)
					var grow := func(s: float) -> void:
						if is_instance_valid(v):
							v.scale = Vector3(s, s, 1.0)
							v.position = Vector3(mid.x * (1.0 - s), mid.y * (1.0 - s), 0)
					grow.call(0.05)
					v.create_tween().tween_method(grow, 0.05, 1.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			"timed":
				_tick_tell(h, delta)
			"dynamite":
				_tick_dynamite(h, t)
			"wet":
				var def: Dictionary = h.def
				var on := float(def.get("on", 2.0))
				var elapsed := fposmod(t + float(def.get("phase", 0.0)), on + float(def.get("off", 3.0)))
				var wet := elapsed < on
				var staple: bool = h.area == "a1" and def.get("look") == "water"
				if staple and bool(peak._area_active.get(h.area, true)):
					_staple_fade(h, elapsed, on)
				var showy: bool = def.has("look")  # (it drips, and says so)
				if wet != bool(h.wet):
					var near_me: bool = showy and peak.player != null and peak.near_p.distance_to(_hold_at(h)) < 16.0  # (asked only when it turns)
					h.wet = wet
					if wet:
						body.set_meta("no_weld", true)
						_release_from([body])
					else:
						body.remove_meta("no_weld")
					peak.shine_for(str(h.area))
					var cls := str(def.get("look", body.get_meta("slick_class", "mud")))
					if staple:
						if near_me and wet:
							peak.audio.play("drip", _hold_at(h), -4.0)
						continue
					if (h.vis as Node).has_meta("fitted"):
						PeakFit.set_wet(h.vis, cls if wet else "")
					elif h.vis is GeometryInstance3D:
						if wet:
							(h.vis as GeometryInstance3D).material_override = Peak.slick_material(cls)
						else:
							(h.vis as GeometryInstance3D).material_override = null
							CelPass.paint(h.vis, h.col as Color)
					else:
						# a hold that wears its skin (a model): its meshes go wet and dry
						for g in (h.vis as Node).find_children("*", "GeometryInstance3D", true, false):
							(g as GeometryInstance3D).material_override = Peak.slick_material(cls) if wet else null
					if near_me:
						# The drip lands on it (two or three small beads, a drip's sound); or the
						# last drops fall as it dries, and its colour comes back over a moment.
						# (Playtest three, note 157, Parker 11-28: "these water drops look awful": the water is the
						# zones' own drip now; here only a few small beads, never a spray of dots.)
						peak.zones.burst(_hold_at(h), "drops", 0.35 if wet else 0.25)
						if wet:
							peak.audio.play("drip", _hold_at(h), -4.0)
						else:
							h["dry_at"] = t
				# (no more drops shed while it is wet: the zones' drip is the tell now, note 157)
				if showy and h.has("dry_at"):
					var f := clampf((t - float(h.dry_at)) / 0.45, 0.0, 1.0)
					_hold_tint(h, Color(0.62, 0.8, 1.0).lerp(Color(1, 1, 1), f))
					if f >= 1.0:
						h.erase("dry_at")


## WHAT FALLS IN WATER SPLASHES (Parker 11-12: "the water should use the water shader and
## splash effects we use in del mar"): the rocks of a rock fall, the chunks of a broken
## plank, a loose barrel or boulder. (The climber's own splash is the zones'; a cart let
## loose makes its own.)
var _wet_things := {}  # instance id -> true while it is under a surface


func _tick_wettings() -> void:
	for sp in spawners:
		if not bool(peak._area_active.get(sp.area, true)):
			continue
		for row: Array in sp.live:
			if float(row[2]) < 0.0 and row[0] != null and is_instance_valid(row[0]):
				_wetting(row[0], float((sp.def as Dictionary).get("r", 0.45)) * 2.2)
	for row: Array in _debris:
		if is_instance_valid(row[0]):
			_wetting(row[0], 0.3)
	for id in bodies:
		var b: Dictionary = bodies[id]
		if bool(peak._area_active.get(b.area, true)):
			_wetting(b.rb, clampf((b.rb as RigidBody3D).mass / 40.0, 0.5, 1.4))
	if _wet_things.size() > 400:
		for id in _wet_things.keys():
			if not is_instance_id_valid(id):
				_wet_things.erase(id)


func _wetting(n: Node3D, size: float) -> void:
	var p := Vector2(n.position.x, n.position.y)
	var id := n.get_instance_id()
	if peak.zones.water_at(p) != null:
		if not _wet_things.has(id):
			_wet_things[id] = true
			peak.zones.splash_at(p, size)
	elif _wet_things.has(id):
		_wet_things.erase(id)


## A HOLD THAT LETS GO OF YOU ON A TIMER SHOWS IT (Parker 11-12, of the hot pipe joints:
## "what is the deal with this? There is no visual for what is going on", then "make it so
## there is obvious effects and stuff for what is going on, we can use particle effects if
## we need it"; and of the chimney's hot rock: "these have no indication of what is going
## on and no leading indicator"). A hot hold was a still orange knob with a sizzle half a
## second before your hand let go for no visible reason. One language for every such hold:
##   at rest     it pulses in colour and breathes a wisp now and then: it LOOKS hot;
##   held        it brightens toward white as the time runs out, the hand on it smokes
##               thicker and thicker, and in the last half second it spits and shudders;
##   it lets go  with a burst, the hand is flicked off, and the hand stays marked and
##               smoking for as long as it can't hold anything.
## No glowing materials (the house rule): heat is colour (the house shader's tint), steam
## and sparks. `cold` is the same language for the ice holds of the cableway and the
## glacier (frost, a crack, then it lets go): written, and NOT switched on, because Parker
## has not played those areas yet (TELL_COLD).
const TELLS := {
	"hot": {"rest": [Color(1.1, 1.2, 1.15), Color(1.07, 2.0, 2.3)], "full": Color(1.1, 2.9, 7.0),
		"wisp": "steam", "spit": "sparks", "hand_puff": "steam", "go": ["steam", "sparks", "sparks"], "after": "smoke",
		"hand": Color(1.0, 0.22, 0.08)},
	"cold": {"rest": [Color(1.0, 1.0, 1.0), Color(1.08, 1.12, 1.18)], "full": Color(1.5, 1.7, 1.9),
		"wisp": "frost", "spit": "frost", "hand_puff": "frost", "go": ["frost", "glitter"], "after": "frost",
		"hand": Color(0.6, 0.85, 1.0)},
}
const TELL_COLD := false
const TELL_NEAR := 28.0  # a hold this far from the climber is not animated
var _tell_t := {}  # limb index -> when it last smoked
var _burns: Array = []  # [the mark on the hand, the limb's end, until, the tell, next puff]


func _tell_of(h: Dictionary) -> Dictionary:
	if str(h.type) != "timed":
		return {}
	if float((h.def as Dictionary).t) < 1.8:
		return TELLS.hot
	return TELLS.cold if TELL_COLD else {}


## Where a hold is, in the course's metres.
func _hold_at(h: Dictionary) -> Vector2:
	var body: Node3D = h.body
	if body.has_meta("peak_pts"):
		return _hold_middle(body)
	return peak.local_of(Vector2(body.global_position.x, body.global_position.y))


func _hold_tint(h: Dictionary, c: Color) -> void:
	var was: Color = h.get("tint", Color(1, 1, 1))
	if absf(was.r - c.r) + absf(was.g - c.g) + absf(was.b - c.b) < 0.04:
		return
	h["tint"] = c
	var v: Node = h.vis
	var list: Array = v.get_children()
	list.append(v)
	for g in list:
		if g is GeometryInstance3D:
			(g as GeometryInstance3D).set_instance_shader_parameter(&"tint", c)


func _tick_tell(h: Dictionary, delta: float) -> void:
	var tell := _tell_of(h)
	if tell.is_empty() or peak.player == null or not bool(peak._area_active.get(h.area, true)):
		return
	var at := _hold_at(h)
	if peak.near_p.distance_to(at) > TELL_NEAR:
		return
	var t := peak.clock
	var heat := float(h.get("heat", 0.0))
	if t - float(h.get("held_at", -9.0)) > 0.05:
		heat = maxf(0.0, heat - delta / 0.5)  # (let go of, it cools in half a second)
		h["heat"] = heat
	var rest: Array = tell.rest
	var pulse := 0.5 + 0.5 * sin(t * 4.2 + at.x * 1.7 + at.y * 0.9)
	_hold_tint(h, (rest[0] as Color).lerp(rest[1], pulse).lerp(tell.full, heat * heat))
	var limit := float((h.def as Dictionary).t)
	var v: Node3D = h.vis
	if heat > 1.0 - 0.5 / maxf(limit, 0.6):
		v.position = Vector3(randf_range(-0.03, 0.03), randf_range(-0.03, 0.03), 0)  # the last half second: it shudders
		h["shook"] = true
	elif bool(h.get("shook", false)):
		v.position = Vector3.ZERO
		h["shook"] = false
	if t >= float(h.get("wisp_at", 0.0)):
		h["wisp_at"] = t + randf_range(1.0, 2.4)
		# (At rest a hot hold no longer breathes its steam wisp: those pale balls floated along 2.9's pipe, the F-C11
		# fault the falls' spray had (the reviewer, 11-20). It still pulses hot in colour and spits a spark now and
		# then; held, the hand still smokes, it shudders, and it lets go with its burst.)
		if randf() < 0.35:
			peak.zones.burst(at, str(tell.spit), 0.3)


## The hand that was let go: marked (red for a burn, pale blue for cold) and smoking for
## as long as it can't hold anything.
func _burn_hand(i: int, end: RigidBody3D, tell: Dictionary, seconds: float) -> void:
	var mark := MeshInstance3D.new()
	var ball := SphereMesh.new()
	ball.radius = 0.15
	ball.height = 0.3
	mark.mesh = ball
	var col: Color = tell.hand
	mark.material_override = PeakZones._flat(col, 0.8)
	mark.position.z = 0.25
	mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	end.add_child(mark)
	_burns.append([mark, end, peak.clock + seconds, tell, 0.0])


func _tick_burns() -> void:
	var t := peak.clock
	for k in range(_burns.size() - 1, -1, -1):
		var row: Array = _burns[k]
		if not is_instance_valid(row[0]) or not is_instance_valid(row[1]) or t >= float(row[2]):
			if is_instance_valid(row[0]):
				(row[0] as Node).queue_free()
			_burns.remove_at(k)
			continue
		if t >= float(row[4]):
			row[4] = t + 0.09
			var end: RigidBody3D = row[1]
			peak.zones.burst(peak.local_of(Vector2(end.global_position.x, end.global_position.y)), str((row[3] as Dictionary).after), 0.5)


## IT CRUMBLES AWAY (Parker 11-12: "make the breaking floors crumble away instead of
## despawning"): the piece breaks into chunks that tumble and fall, knock about on the
## rock below, shrink and are gone. They touch the world, never the climber.
const DEBRIS_S := 2.6
var _debris: Array = []  # [RigidBody3D, born]


func _crumble(h: Dictionary) -> void:
	var body: Node3D = h.body
	if not body.has_meta("peak_pts"):
		return
	var pts: PackedVector2Array = body.get_meta("peak_pts")
	var zz: Vector2 = body.get_meta("peak_z", Vector2(-0.4, 0.4))
	var lo := pts[0]
	var hi := pts[0]
	for p in pts:
		lo = lo.min(p)
		hi = hi.max(p)
	var size := hi - lo
	var nx := clampi(int(size.x / 0.42), 1, 7)
	var ny := clampi(int(size.y / 0.42), 1, 4)
	var cell := Vector2(size.x / nx, size.y / ny)
	var depth := clampf(zz.y - zz.x, 0.3, 1.2)
	var col: Color = h.col
	var root: Node3D = body.get_parent()
	for ix in nx:
		for iy in ny:
			var c := lo + Vector2((ix + 0.5) * cell.x, (iy + 0.5) * cell.y)
			if not Geometry2D.is_point_in_polygon(c, pts):
				continue
			for half in 2:  # two chunks deep, so it breaks through its thickness too
				var rb := RigidBody3D.new()
				rb.collision_layer = 0
				rb.collision_mask = Climber.LAYER_WORLD
				rb.mass = 2.0
				rb.gravity_scale = 0.75
				rb.angular_damp = 0.3
				var chunk := Vector3(cell.x * randf_range(0.7, 0.95), cell.y * randf_range(0.7, 0.95), depth * 0.45)
				var cs := CollisionShape3D.new()
				var bx := BoxShape3D.new()
				bx.size = chunk
				cs.shape = bx
				rb.add_child(cs)
				rb.add_child(_chunk_look(chunk, col.darkened(randf_range(0.0, 0.14)), str(h.area), str(h.get("kind", "")), str(h.get("skin", ""))))
				rb.position = Vector3(c.x, c.y, (float(half) - 0.5) * depth * 0.5)
				rb.rotation = Vector3(randf_range(-0.3, 0.3), randf_range(-0.3, 0.3), randf_range(-0.5, 0.5))
				rb.linear_velocity = Vector3(randf_range(-1.2, 1.2), randf_range(-0.4, 1.4), randf_range(-0.6, 0.6))
				rb.angular_velocity = Vector3(randf_range(-5, 5), randf_range(-5, 5), randf_range(-6, 6))
				root.add_child(rb)
				_debris.append([rb, peak.clock])
	while _debris.size() > 160:
		var old: Array = _debris.pop_front()
		if is_instance_valid(old[0]):
			(old[0] as Node).queue_free()


func _tick_debris() -> void:
	for i in range(_debris.size() - 1, -1, -1):
		var row: Array = _debris[i]
		var rb: RigidBody3D = row[0]
		if not is_instance_valid(rb):
			_debris.remove_at(i)
			continue
		var age := peak.clock - float(row[1])
		if age > DEBRIS_S:
			rb.queue_free()
			_debris.remove_at(i)
		elif age > DEBRIS_S - 0.6:
			rb.scale = Vector3.ONE * maxf(0.05, (DEBRIS_S - age) / 0.6)


## The middle of a hold's drawn piece, in its body's own space: its outline's box if it
## has one (a solid of the course), else its collision's (a mover's hold).
func _hold_middle(body: Node3D) -> Vector2:
	if body.has_meta("peak_pts"):
		var pts: PackedVector2Array = body.get_meta("peak_pts")
		if not pts.is_empty():
			var lo := pts[0]
			var hi := pts[0]
			for p in pts:
				lo = lo.min(p)
				hi = hi.max(p)
			return (lo + hi) * 0.5
	if body.get_child_count() > 0:
		return _body_centre(body)
	return Vector2.ZERO


func _body_centre(body: Node3D) -> Vector2:
	var lo := Vector3(INF, INF, INF)
	var hi := Vector3(-INF, -INF, -INF)
	for ch in body.get_children():
		if ch is CollisionShape3D and (ch as CollisionShape3D).shape is ConvexPolygonShape3D:
			for p in ((ch as CollisionShape3D).shape as ConvexPolygonShape3D).points:
				lo = lo.min(p)
				hi = hi.max(p)
	var mid := (lo + hi) * 0.5
	return Vector2(mid.x, mid.y)


# ---------------------------------------------------------------- the things that fall

## How many drops a source has made by second `ph` of the course's clock, and how long
## until its next: on a steady `period`, or on its WRITTEN RHYTHM (`times`: the seconds
## of a `loop`-second loop at which it drops. Parker 11-12 asked for a second more between
## the cave-in's rocks and a half more after a double: two free timers can't say that,
## a written list can).
static func _drops(def: Dictionary, ph: float) -> Array:
	if def.has("times"):
		var times: Array = def.times
		var loop := maxf(0.5, float(def.loop))
		var cyc := floorf(ph / loop)
		var within := ph - cyc * loop
		var k := 0
		while k < times.size() and float(times[k]) <= within:
			k += 1
		var next := (float(times[k]) - within) if k < times.size() else (loop - within + float(times[0]))
		return [int(cyc) * times.size() + k, next]
	var period := maxf(0.5, float(def.period))
	return [int(floor(ph / period)), period - fposmod(ph, period)]


const FALLER_G := 0.55  # a faller's gravity, against the engine's


## A live faller's row: [body (once thrown: just its look), the second it gives up, the second a board threw it (-1:
## not yet), its thrown velocity, its thrown spin, how long it has lain still, the depth
## it settles at, the height it is gone under].
func _tick_spawners(delta: float) -> void:
	var t := peak.clock
	var c := peak.player
	for sp in spawners:
		if not bool(peak._area_active.get(sp.area, true)):
			continue
		var def: Dictionary = sp.def
		var at := Peak.v2(def.at)
		var drops: Array = _drops(def, t + float(def.get("phase", 0.0)))
		var n: int = drops[0]
		var warn := float(def.get("warn", 1.2))
		var near := c != null and peak.near_p.distance_to(at) < 45.0
		if near and int(sp.warned) != n and float(drops[1]) < warn:
			sp.warned = n
			peak.audio.play("dust_trickle" if str(def.kind) in ["rock", "boulder", "trophy"] else "ice_tick", at, 2.0)
		if int(sp.n) == -1:
			sp.n = n  # (the first tick only takes its place in the rhythm: every source used to drop at once on a load)
		if n != int(sp.n):
			sp.n = n
			if near:
				_spawn_faller(sp, def, at)
		_tick_coming(sp, def, at, float(drops[1]), near)
		var r := float(def.get("r", 0.45))
		var has_board := not _area_boards(str(sp.area)).is_empty()
		var keep: Array = []
		for row: Array in sp.live:
			if row[0] == null or not is_instance_valid(row[0]):
				continue
			if float(row[2]) >= 0.0:
				# Thrown by a board: it is scenery now (frame() flies it). The net under one
				# that never dropped out of sight:
				if t - float(row[2]) > 6.0:
					(row[0] as Node).queue_free()
					continue
				keep.append(row)
				continue
			var rb: RigidBody3D = row[0]
			var fp := Vector2(rb.position.x, rb.position.y)
			if rb.has_meta("trophy_look"):
				# (its tumble is the drawing's own, on top of the body's turn, so it falls and bounces exactly as a rock does;
				# it dies as the body slows, and lying still it lies still)
				(rb.get_meta("trophy_look") as Node3D).rotation.z += float(rb.get_meta("trophy_spin")) * delta * clampf((rb.linear_velocity.length() - 0.35) / 2.0, 0.0, 1.0)
			if has_board:
				# (a slab is a long box: it meets a board with its end, half its length from its middle)
				var board := _board_under(str(sp.area), fp, r * 3.0 if str(def.kind) == "slab" else r)
				if not board.is_empty():
					_board_throw(board, row)
					keep.append(row)
					continue
				# Where the fall has a board, nothing blinks out: a rock that gave up or came
				# to rest short of it breaks up where it lies.
				row[5] = (float(row[5]) + delta) if rb.linear_velocity.length() < 0.35 else 0.0
				if t > float(row[1]) or float(row[5]) > 1.5:
					_break_faller(rb, r)
					continue
			elif bool(def.get("rest_break", false)) and t - (float(row[1]) - float(def.get("life", 8.0))) > 0.4 					and _rested(row, rb, delta) > 0.8:
				_break_faller(rb, r)  # (note 288: a fall that comes to rest anywhere breaks up within a second, no pile-ups)
				continue
			elif t > float(row[1]):
				if str(def.kind) == "icicle":
					_shatter_ice(rb, r)
				elif str(def.kind) in ["rock", "boulder", "trophy"]:
					_break_faller(rb, r)  # (12-02: a rock at the end of its life breaks up where it is, never blinks out)
				else:
					rb.queue_free()
				continue
			if c != null and _ko_wait <= 0.0 and c.knockout_left <= 0.0 and rb.linear_velocity.length() > 2.2:
				for pname in ["head", "chest", "pelvis"]:
					var b: RigidBody3D = c.bodies.get(pname)
					if b != null and peak.local_of(Climber.pos2(b)).distance_to(fp) < float(def.get("hit", r + 0.32)):
						_ko_wait = 2.5
						c.knock_out()
						peak.audio.play("rock_hit", fp, 3.0)
						peak.audio.play("knock_out_bonk", fp, 2.0)
						break
			# AN ICICLE SHATTERS ON THE FIRST SOLID THING IT LANDS ON (playtest note 86; Parker
			# 11-13: "Make them shatter on the floor"): nothing is left lying, so nothing can pin.
			if str(def.kind) == "icicle" and t - (float(row[1]) - float(def.get("life", 8.0))) > 0.05 \
					and not rb.get_colliding_bodies().is_empty():
				_shatter_ice(rb, r)
				continue
			keep.append(row)
		sp.live = keep


## How long a falling thing has lain still (its row's rest timer, row[5]).
func _rested(row: Array, rb: RigidBody3D, delta: float) -> float:
	row[5] = (float(row[5]) + delta) if rb.linear_velocity.length() < 0.35 else 0.0
	return float(row[5])


# ---------------------------------------------------------------- the board a rock fall leaves by

## A LITTLE MESSED UP BOARD (Parker 11-12: "the rocks shouldnt despawn, they should bounce
## into the background off a little messed up board"). A snapped board propped at the foot
## of a rock fall: solid grip to a climber, and a falling thing that touches it is thrown
## up and back behind the climb, where it can hit nobody, and is removed only once it has
## dropped out of sight. Data: `A.board(...)` in tools/peak/peaklib.py.
func _build_board(a: Dictionary, def: Dictionary, root: Node3D) -> void:
	var pts: Array = [Peak.v2(def.a), Peak.v2(def.b)]
	if def.has("c"):
		pts.append(Peak.v2(def.c))
	var thick := float(def.get("t", 0.13))
	var sb: StaticBody3D = peak._static_body(1.0)
	if str(def.get("kind", "wood")) != "wood":
		sb.set_meta("no_weld", true)  # (a lip of ice: nothing holds it)
	root.add_child(sb)
	# It dips about its prop when a rock lands on it: the drawn pieces hang off a pivot there.
	var pivot := Node3D.new()
	pivot.position = Vector3((pts[1] as Vector2).x, (pts[1] as Vector2).y, 0)
	root.add_child(pivot)
	for i in pts.size() - 1:
		var p0: Vector2 = pts[i]
		var p1: Vector2 = pts[i + 1]
		var along := (p1 - p0).normalized()
		if along.x < 0.0:
			along = -along  # (a board has no front: lay the model left to right)
		var half := Vector2(-along.y, along.x) * thick * 0.5
		peak._add_shapes(sb, PackedVector2Array([p0 - half, p1 - half, p1 + half, p0 + half]) if p1.x > p0.x else PackedVector2Array([p1 - half, p0 - half, p0 + half, p1 + half]), -0.45, 0.45)
		var mid := (p0 + p1) * 0.5
		var piece: Node3D = Peak.kit(str(def.get("model", "plank")))
		if piece != null:
			# (the kit's board is 2 m long, its zero the middle of its underside; a board's own model
			# says the length it was made to)
			piece.scale = Vector3(p0.distance_to(p1) / float(def.get("made", 2.0)), 1.0, 1.0)
			piece.position = Vector3(mid.x - half.x, mid.y - half.y, 0) - pivot.position
		else:
			piece = LuchaKit.box(Vector3(p0.distance_to(p1), thick, 0.9), peak.kind_color(a, str(def.get("kind", "wood"))).darkened(0.1 * i))
			piece.position = Vector3(mid.x, mid.y, 0) - pivot.position
		piece.rotation.z = atan2(along.y, along.x)
		pivot.add_child(piece)
	boards.append({"def": def, "area": str(a.id), "pts": pts, "pivot": pivot, "reach": thick * 0.5 + 0.1})


func _area_boards(area: String) -> Array:
	var out: Array = []
	for b in boards:
		if str(b.area) == area:
			out.append(b)
	return out


## The board a falling thing at `p` (radius r) is touching, or {}.
func _board_under(area: String, p: Vector2, r: float) -> Dictionary:
	for b in boards:
		if str(b.area) != area:
			continue
		var pts: Array = b.pts
		for i in pts.size() - 1:
			var near := Geometry2D.get_closest_point_to_segment(p, pts[i], pts[i + 1])
			if near.distance_to(p) < r + float(b.reach):
				return b
	return {}


func _board_throw(board: Dictionary, row: Array) -> void:
	var rb: RigidBody3D = row[0]
	var def: Dictionary = board.def
	# From here it is a drawn thing only: its look goes on without its body, so nothing
	# can touch it and the physics has no say in its flight.
	var fly := Node3D.new()
	fly.transform = rb.transform
	rb.get_parent().add_child(fly)
	for ch in rb.get_children():
		if not ch is CollisionShape3D:
			rb.remove_child(ch)
			fly.add_child(ch)
	rb.queue_free()
	row[0] = fly
	row[2] = peak.clock
	row[3] = Vector3(float(def.throw[0]) * randf_range(0.8, 1.25), float(def.throw[1]) * randf_range(0.92, 1.1), float(def.throw[2]) * randf_range(0.9, 1.1))
	row[4] = Vector3(randf_range(-3.0, 3.0), randf_range(-2.0, 2.0), randf_range(3.0, 7.0))
	row[6] = float(def.depth)
	row[7] = float(def.gone)
	row.append(def.get("burst", []))  # [8]: what it bursts into where it is gone
	var at := Vector2(fly.position.x, fly.position.y)
	peak.audio.play("kick_thwack", at, -5.0, randf_range(0.8, 0.95))
	peak.audio.play("plank_creak", at, -3.0)
	# The board dips under the rock and springs back.
	var pivot: Node3D = board.pivot
	var dip := -0.16 if ((board.pts[0] as Vector2).x > (board.pts[1] as Vector2).x) else 0.16
	var tw := pivot.create_tween()
	tw.tween_property(pivot, "rotation:z", dip, 0.07)
	tw.tween_property(pivot, "rotation:z", 0.0, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


## A thrown faller's flight, every drawn frame: up and back, to its depth behind the
## climb, then down out of sight.
func _fly_thrown(delta: float) -> void:
	for sp in spawners:
		for row: Array in sp.live:
			if float(row[2]) < 0.0 or row[0] == null or not is_instance_valid(row[0]):
				continue
			var rb: Node3D = row[0]
			var v: Vector3 = row[3]
			v.y -= 9.8 * FALLER_G * delta
			var p := rb.position + v * delta
			var depth := float(row[6])
			if p.z <= depth:
				p.z = depth
				v.z = 0.0
			row[3] = v
			rb.position = p
			rb.rotation += (row[4] as Vector3) * delta
			# Smaller as it goes back (the camera is close: the depth alone hardly shows).
			var s := lerpf(1.0, 0.6, clampf(p.z / minf(depth, -0.01), 0.0, 1.0))
			rb.scale = Vector3(s, s, s)
			if p.y < float(row[7]) and v.y < 0.0:
				# (a slab bursts in the hollow it was thrown into: note 91)
				if row.size() > 8:
					for kind in (row[8] as Array):
						peak.zones.burst(Vector2(p.x, p.y), str(kind), 1.6, Vector2.UP, p.z + 0.3)
					if not (row[8] as Array).is_empty():
						peak.audio.play("snow_whump", Vector2(p.x, p.y), -4.0)
				rb.queue_free()
				row[0] = null


## WHAT FALLS IS SEEN COMING (playtest notes 86 and 93; Parker 11-13: "Make the falling
## icicles grow before they fall", "make the ice blocks come out of a hole in the wall").
## An icicle grows at its source over its last ICICLE_GROW seconds, shivers in the last
## SHIVER_S, then drops. A snow slab sits in a dark mouth in the ice at its source and
## creeps out of it during its warning, then tips out and goes. Each is a drawn piece only
## (nothing to touch) until the real faller takes its place.
const ICICLE_GROW := 2.6  # s
const COMING_SHIVER := 0.4  # s
const SLAB_CREEP := 1.6  # m: how far up the chute, set back in the mouth, a slab starts its creep


func _tick_coming(sp: Dictionary, def: Dictionary, at: Vector2, next: float, near: bool) -> void:
	var kind := str(def.kind)
	if kind != "icicle" and kind != "slab":
		return
	var r := float(def.get("r", 0.45))
	if not sp.has("pre"):
		var root: Node3D = sp.root
		var pre := Node3D.new()
		var look: Node3D
		if kind == "icicle":
			look = _falling_icicle(r)
			pre.position = Vector3(at.x, at.y + r * 1.5, 0)
		else:
			look = _slab_look(r)
			pre.position = Vector3(at.x, at.y, 0)
		if kind == "slab" and not LuchaKit.kit_model_exists("glaciar_slab_mouth"):
			# The mouth in the ice the slabs come out of: a dark hole a little bigger than a slab.
			# (Once a9_dress's glaciar_slab_mouth lands, that is the mouth: the dress places it.)
			var mouth := Node3D.new()
			var hole := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 1.0
			cm.bottom_radius = 1.0
			cm.height = 0.05
			cm.radial_segments = 20
			hole.mesh = cm
			hole.rotation.x = PI * 0.5
			hole.scale = Vector3(r * 3.8, 1.0, r * 2.2)
			hole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			CelPass.paint(hole, Color("#1C2A44"))
			mouth.add_child(hole)
			mouth.position = Vector3(at.x, at.y + r * 0.3, -Peak.HALF - 0.6)
			root.add_child(mouth)
		pre.add_child(look)
		pre.visible = false
		root.add_child(pre)
		sp["pre"] = pre
		sp["pre_dir"] = Peak.v2(def.get("vel", [1, -1])).normalized()
	var pre: Node3D = sp.pre
	var lead := ICICLE_GROW if kind == "icicle" else float(def.get("warn", 1.2))
	if not near or next > lead:
		pre.visible = false
		return
	pre.visible = true
	var f := clampf(1.0 - next / maxf(lead, 0.01), 0.0, 1.0)
	var jig := Vector3.ZERO
	if next < COMING_SHIVER:
		jig = Vector3(randf_range(-0.03, 0.03), randf_range(-0.02, 0.02), 0)
	if kind == "icicle":
		var s := lerpf(0.08, 1.0, f)
		pre.scale = Vector3(lerpf(0.4, 1.0, f), s, lerpf(0.4, 1.0, f))
		pre.position = Vector3(at.x, at.y + r * 1.5, 0) + jig
	else:
		var back: Vector2 = -(sp.pre_dir as Vector2) * SLAB_CREEP * (1.0 - f)
		pre.position = Vector3(at.x + back.x, at.y + back.y, -(Peak.HALF + 0.6) * (1.0 - f)) + jig


## AN ICICLE THAT FALLS IS NOT ONE THAT HOLDS (playtest note 86; a9_dress item 6e): smooth, sharp, no
## rings and no collar, made to the faller's capsule (r * 0.4 by r * 3.0) with its tip drawn past it.
## Its zero is its top (where it hangs from its crack). Until `glaciar_icicle_falling` lands it is a
## plain cone of the same size: never the kit's 2.5 m ringed icicle_big, which is a holding icicle.
func _falling_icicle(r: float) -> Node3D:
	var look := LuchaKit.kit_model("glaciar_icicle_falling")
	if look != null:
		return look
	look = Node3D.new()
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r * 0.4
	cm.bottom_radius = 0.02
	cm.height = r * 3.0 + 0.25
	cm.radial_segments = 12
	mi.mesh = cm
	mi.position.y = -cm.height * 0.5
	CelPass.paint(mi, Color("#9FDDF2"))
	look.add_child(mi)
	return look


## A snow slab's look (a9_dress item 8: `glaciar_snow_slab`, made to the game's slab), zero its middle.
func _slab_look(r: float) -> Node3D:
	var look := LuchaKit.kit_model("glaciar_snow_slab")
	if look != null:
		return look
	return LuchaKit.box(Vector3(r * 6.0, r * 1.6, Peak.HALF * 1.6), Color("#F4F7FA"))


## An icicle that lands breaks into harmless pieces (they touch the world, never you).
func _shatter_ice(rb: RigidBody3D, r: float) -> void:
	var root: Node3D = rb.get_parent()
	var at := rb.position
	rb.queue_free()
	for i in 7:
		var ch := RigidBody3D.new()
		ch.collision_layer = 0
		ch.collision_mask = Climber.LAYER_WORLD
		ch.mass = 1.0
		ch.gravity_scale = 0.75
		var size := Vector3(r * randf_range(0.25, 0.45), r * randf_range(0.35, 0.8), r * randf_range(0.25, 0.4))
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = size
		cs.shape = bx
		ch.add_child(cs)
		ch.add_child(_chunk_look(size, Color("#BFE8F6").darkened(randf_range(0.0, 0.15)), "a9"))  # (icicles are the glacier's)
		ch.position = at + Vector3(randf_range(-r, r) * 0.6, randf_range(-r, r) * 0.6, randf_range(-0.2, 0.2))
		ch.linear_velocity = Vector3(randf_range(-2.2, 2.2), randf_range(0.6, 2.6), randf_range(-0.6, 0.6))
		ch.angular_velocity = Vector3(randf_range(-6, 6), randf_range(-6, 6), randf_range(-8, 8))
		root.add_child(ch)
		_debris.append([ch, peak.clock - DEBRIS_S * 0.45])  # (ice goes quicker than rock)
	var p := Vector2(at.x, at.y)
	peak.zones.burst(p, "glitter", 1.0)
	peak.zones.burst(p, "frost", 0.8)
	peak.audio.play("ice_shatter", p, 0.0)


## A faller that never reached its board breaks up where it lies (chunks that tumble,
## shrink and are gone, as a breaking hold's do).
func _break_faller(rb: RigidBody3D, r: float) -> void:
	var root: Node3D = rb.get_parent()
	var at := rb.position
	var gold := rb.has_meta("trophy_look")  # (a trophy breaks in its own colour)
	rb.queue_free()
	for i in 6:
		var ch := RigidBody3D.new()
		ch.collision_layer = 0
		ch.collision_mask = Climber.LAYER_WORLD
		ch.mass = 2.0
		ch.gravity_scale = 0.75
		var size := Vector3.ONE * r * randf_range(0.45, 0.7)
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = size
		cs.shape = bx
		ch.add_child(cs)
		var bit: Node3D = null if gold else _shard("boulder_chunk", size)  # (12-02: the boulder's own broken pieces, not grey boxes)
		ch.add_child(bit if bit != null else LuchaKit.box(size, (TROPHY_GOLD if gold else Color("#8C7B6C")).darkened(randf_range(0.0, 0.2))))
		ch.position = at + Vector3(randf_range(-r, r) * 0.5, randf_range(-r, r) * 0.5, randf_range(-0.3, 0.3))
		ch.rotation = Vector3(randf_range(-PI, PI), randf_range(-PI, PI), randf_range(-PI, PI))  # (each piece turned its own way: one model, six pieces)
		ch.linear_velocity = Vector3(randf_range(-1.6, 1.6), randf_range(0.4, 2.2), randf_range(-0.6, 0.6))
		ch.angular_velocity = Vector3(randf_range(-5, 5), randf_range(-5, 5), randf_range(-6, 6))
		root.add_child(ch)
		_debris.append([ch, peak.clock])
	peak.audio.play("rock_crumble", Vector2(at.x, at.y), 0.0)


## The library's books (spawner kind "book"): their covers, old leather and cloth.
const BOOK_COVERS := [Color("#7A2E24"), Color("#2F4A6B"), Color("#3E5E3A"), Color("#8A5A22"), Color("#5B3A5E"), Color("#9C7A3C")]


## THE TROPHY TOWER'S FALLS (11.8; note 288's "the art later": "cups, medals and belts instead of rocks"; spawner kind
## "trophy"): a rock in all it does (its ball, weight, warning, hits, its end), wearing one of the kit's trophies. They are
## dealt in turn over every trophy source together, so two alike never fall one after the other. Each is drawn as wide as
## the ball that hits you, and breaks up in gold. One that hasn't landed in the kit falls as a plain rock.
const TROPHIES := ["cumbre_trophy_cup", "cumbre_trophy_medal", "cumbre_trophy_belt"]
const TROPHY_GOLD := Color("#D9A22B")
var _trophy_n := 0


func _trophy_look(rb: RigidBody3D, r: float) -> Node3D:
	var stem: String = TROPHIES[_trophy_n % TROPHIES.size()]
	_trophy_n += 1
	rb.set_meta("trophy", stem)
	var made := LuchaKit.kit_model(stem)
	if made == null:
		return null
	var box := Peak._model_box(made)
	var wide := maxf(box.size.x, box.size.y)
	made.scale = Vector3.ONE * (2.0 * r / wide if wide > 0.01 else r / 0.3)
	var holder := Node3D.new()
	holder.add_child(made)
	holder.rotation.z = randf_range(-PI, PI)
	rb.set_meta("trophy_look", holder)
	rb.set_meta("trophy_spin", randf_range(2.5, 4.5) * (1.0 if randf() < 0.5 else -1.0))
	return holder


func _spawn_faller(sp: Dictionary, def: Dictionary, at: Vector2) -> void:
	var kind := str(def.kind)
	var r := float(def.get("r", 0.45))
	var rb := RigidBody3D.new()
	rb.mass = float(def.get("mass", 30.0))
	rb.collision_layer = Climber.LAYER_PROP
	rb.collision_mask = Climber.LAYER_WORLD
	rb.axis_lock_linear_z = true
	rb.axis_lock_angular_x = true
	rb.axis_lock_angular_y = true
	rb.gravity_scale = FALLER_G
	rb.linear_damp = 0.02
	var cs := CollisionShape3D.new()
	var vis: Node3D = null
	var col := Color("#8C7B6C")
	match kind:
		"icicle":
			var cap := CapsuleShape3D.new()
			cap.radius = r * 0.4
			cap.height = r * 3.0
			cs.shape = cap
			col = Color("#9FDDF2")
			vis = _falling_icicle(r)
			vis.position.y = r * 1.5  # (its zero is its top)
		"slab":
			var bx := BoxShape3D.new()
			bx.size = Vector3(r * 6.0, r * 1.6, Peak.HALF * 1.6)
			cs.shape = bx
			col = Color("#F4F7FA")
			vis = _slab_look(r)
			rb.mass *= 4.0
		"book":
			# THE LIBRARY'S FALLING BOOKS (note 148, the summit v2's first pass): a closed book, its coloured cover
			# round a block of pale pages, tumbling as it falls. Stand-ins of the course's own: no kit model.
			var bs := Vector3(r * 1.7, r * 1.25, r * 0.7)
			var bx := BoxShape3D.new()
			bx.size = bs
			cs.shape = bx
			vis = Node3D.new()
			vis.add_child(LuchaKit.box(bs, BOOK_COVERS[randi() % BOOK_COVERS.size()]))
			vis.add_child(LuchaKit.box(Vector3(bs.x * 0.88, bs.y * 0.84, bs.z * 1.06), Color("#EFE4C8"), Vector3(bs.x * 0.07, 0, 0)))
			rb.angular_velocity = Vector3(0, 0, randf_range(-5.0, 5.0))
		"scroll":
			# ...and its scrolls: a rolled parchment with its two red wooden ends, turning end over end.
			var cap := CapsuleShape3D.new()
			cap.radius = r * 0.4
			cap.height = r * 2.6
			cs.shape = cap
			cs.rotation.z = PI * 0.5
			vis = Node3D.new()
			vis.add_child(LuchaKit.cyl(r * 0.36, r * 2.2, Color("#E8D9B0"), Vector3.ZERO, Vector3.RIGHT))
			vis.add_child(LuchaKit.cyl(r * 0.2, r * 0.5, Color("#A8342A"), Vector3(-r * 1.25, 0, 0), Vector3.RIGHT))
			vis.add_child(LuchaKit.cyl(r * 0.2, r * 0.5, Color("#A8342A"), Vector3(r * 1.25, 0, 0), Vector3.RIGHT))
			rb.angular_velocity = Vector3(0, 0, randf_range(-6.0, 6.0))
		_:
			var sph := SphereShape3D.new()
			sph.radius = r
			cs.shape = sph
			if kind == "trophy":
				vis = _trophy_look(rb, r)
			var dressed := vis != null
			if not dressed:
				vis = LuchaKit.kit_model("boulder")
			if vis == null:
				vis = LuchaKit.ball(r, col)
			elif not dressed:
				vis.scale = Vector3.ONE * (r / 0.6)
	rb.add_child(cs)
	rb.add_child(vis)
	rb.position = Vector3(at.x, at.y, 0)
	if kind == "icicle":
		rb.contact_monitor = true  # (it shatters on the first solid thing it touches)
		rb.max_contacts_reported = 4
	var v := Peak.v2(def.get("vel", [0, 0]))
	rb.linear_velocity = Vector3(v.x, v.y, 0)
	(sp.root as Node3D).add_child(rb)
	sp.live.append([rb, peak.clock + float(def.get("life", 8.0)), -1.0, Vector3.ZERO, Vector3.ZERO, 0.0, 0.0, 0.0])
	if kind != "book" and kind != "scroll":  # (a book makes no crash as it leaves its shelf; its warning was the rustle)
		peak.audio.play("icicle_drop" if kind == "icicle" else ("snow_whump" if kind == "slab" else "rock_crumble"), at, 1.0)
