extends RefCounted
## Native Sculta bundles. The public ID doubles as the filename. The short art
## code identifies a baked model layout and its motion cues, never a save slot.
const Body = preload("res://ui3d/lock_collection/body.gd")
const Toss = preload("res://ui3d/lock_collection/toss.gd")
const Film = preload("res://ui3d/lock_collection/skin.tres")
const Model = preload("res://models/character_cufinalt.glb")
const LIBRARY := "res://kit/effects/lock_collection/"
const BODY_NODE := "CollectionBody"
# Art code, instances, triangles, cached meshes, serialized mesh bytes, nodes.
enum { CODE, PIECES, TRIANGLES, MESHES, ARRAY_BYTES, NODES }
const ENTRIES := {
	"jolly_plunder": ["t01", 63, 25884, 7, 392720, 8],
	"happy_camper": ["t02", 63, 23220, 7, 348464, 8],
	"reef_ruckus": ["t03", 63, 23022, 7, 320432, 8],
	"dusty_spurs": ["t04", 63, 21708, 6, 257712, 7],
	"boo_crew": ["t05", 63, 27204, 6, 321648, 7],
	"knight_time": ["t06", 63, 22524, 7, 308288, 8],
	"magic_trick": ["t08", 63, 22248, 7, 292976, 8],
	"reel_deal": ["t09", 63, 24102, 7, 339896, 8],
	"coin_op": ["t11", 63, 21852, 6, 232944, 7],
	"cast_party": ["t13", 63, 23796, 6, 253632, 7],
	"stage_dive": ["t14", 63, 26260, 8, 383104, 9],
	"pit_stop": ["t15", 63, 23700, 8, 376384, 9],
	"rush_hour": ["t17", 63, 27776, 8, 412720, 9],
	"fresh_fade": ["t19", 63, 22224, 6, 237024, 7],
	"jet_set": ["t20", 63, 28020, 5, 236944, 6],
	"bun_voyage": ["t21", 63, 25644, 7, 346640, 8],
	"send_noods": ["t22", 63, 24180, 7, 348536, 8],
	"hot_stuff": ["t23", 63, 20256, 7, 297224, 8],
	"you_got_crabs": ["t24", 63, 36624, 3, 246672, 4],
	"green_thumbs": ["t25", 63, 24036, 7, 363944, 8],
	"times_up": ["t27", 63, 29220, 6, 329280, 7],
	"tropic_flock": ["t29", 63, 29814, 6, 399240, 7],
	"book_worm": ["t30", 63, 22068, 8, 333136, 9],
	"solar_regent": ["b01", 29, 2644, 4, 137072, 5],
	"abyssal": ["b02", 23, 6864, 8, 436432, 9],
	"dragonhide": ["b05", 22, 3118, 7, 295592, 8],
	"midnight_bloom": ["b06", 45, 12222, 5, 196168, 6],
	"gravity_well": ["b09", 21, 2380, 4, 152960, 5],
	"hive_mind": ["b10", 23, 4480, 6, 158472, 7],
	"kintsugi": ["b12", 25, 5984, 4, 183968, 5],
	"monarch": ["b13", 19, 4074, 8, 274600, 9],
	"pow": ["b14", 25, 1256, 4, 57008, 5],
	"disco_fever": ["b18", 20, 4552, 3, 115344, 4],
	"phoenix_king": ["b20", 36, 4196, 8, 130960, 9],
}
static var assets := {}
static var primed := {}

static func is_body(id: String) -> bool:
	return ENTRIES.has(id) and ENTRIES[id][CODE].begins_with("b")

static func path_for(id: String) -> String:
	return LIBRARY + id + ".res"

# The Sculta geometry, UVs, swatches and placement metadata are one .res.
# No JSON, glTF, text mesh, or per-variant file lookups on a published load.
static func _unpack(id:String,blob:Resource):
	if not blob or not blob.has_meta(&"info") or not blob.has_meta(&"props"):return null
	var info=blob.get_meta(&"info")
	var meshes=blob.get_meta(&"props")
	var reverse=blob.get_meta(&"reflections",{})
	if not info is Dictionary or info.get("id","")!=id:return null
	if not meshes is Array or not reverse is Dictionary or not info.get("pieces") is Array:return null
	if meshes.is_empty() or meshes.size()!=info.pieces.size():return null
	for m in meshes+reverse.values():
		if not m is ArrayMesh or m.get_surface_count()!=1:return null
	if id.begins_with("b") and (not info.has("cells") or info.cells.size()!=6):return null
	var row={"bundle":blob,"info":info,"meshes":meshes,"reverse":reverse}
	if id.begins_with("b"):
		row.shader=Film
		Body.prepare(row)
		for k in row.species:
			if k>=meshes.size() or (k<0 and not reverse.has(-k-1)):return null
	else:
		row.quota=Toss.quota(info.pieces)
		if info.has("mixes"):
			row.layouts=[]
			for mix in info.mixes:
				var sections=[[],[],[]]
				var cursor=0
				for j in mix.size():
					for i in int(mix[j]):
						sections[cursor%3].append(j)
						cursor+=1
				if cursor!=63 or mix.size()!=info.pieces.size():return null
				row.layouts.append(sections)
		var area:=PackedFloat32Array()
		for mesh in meshes:
			var s:Vector3=mesh.get_aabb().size
			area.append(s.x*s.y+s.y*s.z+s.z*s.x)
		row.area=area
	return row

static func install(id: String, resource: Resource) -> bool:
	if assets.has(id): return true
	if not ENTRIES.has(id): return false
	var entry: Array = ENTRIES[id]
	var row = _unpack(entry[CODE], resource)
	if row == null or row.meshes.size() + row.reverse.size() != entry[MESHES]:
		return false
	if is_body(id) and row.tracks.size() != entry[PIECES]: return false
	CelPass.one()
	assets[id] = row
	return true

# A click can beat the background wardrobe queue. Never delay or reroll it.
static func ensure_now(id: String) -> bool:
	if assets.has(id): return true
	if not ENTRIES.has(id): return false
	var path := path_for(id)
	return ResourceLoader.exists(path) and install(id, ResourceLoader.load(path, "Resource"))

static func cached_meshes(id: String) -> Array:
	if not assets.has(id): return []
	return assets[id].meshes + assets[id].reverse.values()

static func burst(id: String, camera: Node3D) -> Node3D:
	if not is_instance_valid(camera) or not camera.is_inside_tree() or camera.is_queued_for_deletion(): return null
	if is_body(id) or not ensure_now(id): return null
	var fx := Toss.new()
	fx.name = "Burst_" + id
	fx.set_meta("effect_id", id)
	camera.add_child(fx)
	fx.begin(assets[id])
	return fx

static func attach(id: String, actor: Node, animate := true, replay := false) -> Node3D:
	if not is_instance_valid(actor) or not actor.is_inside_tree() or actor.is_queued_for_deletion(): return null
	if actor is Climber and (actor.removed or actor.state != Climber.State.FROZEN): return null
	if not is_body(id) or not ensure_now(id): return null
	var prior := actor.get_node_or_null(BODY_NODE)
	if prior:
		if not prior is Body or prior.is_queued_for_deletion(): return null
		if not replay and prior.get_meta("effect_id", "") == id: return prior
		prior.free()
	var fx := Body.new()
	fx.name = BODY_NODE
	fx.set_meta("effect_id", id)
	fx.set_meta("persistent_lock_effect", true)
	actor.add_child(fx)
	if not fx.begin(actor, assets[id]):
		fx.free()
		return null
	if not animate: fx.finish_opening()
	fx.set_meta("ready", true)
	return fx

# Draw immutable input layouts once per MSAA level. Never run an activation
# during preparation, advance cosmetic randomness, or touch a visible actor.
static func sample_skin(parent: Node, material: ShaderMaterial) -> void:
	var figure := Model.instantiate()
	parent.add_child(figure)
	figure.rotation.y = PI
	for mesh in figure.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = material
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func sample_prop(parent: Node, mesh: Mesh) -> void:
	var node := MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = 1
	var box := mesh.get_aabb()
	var basis := Basis.IDENTITY.scaled(Vector3.ONE * (.6 / maxf(.001, box.size.length())))
	mm.set_instance_transform(0, Transform3D(basis, Vector3(-1.1, 1, 0) - basis * box.get_center()))
	node.multimesh = mm
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.material_override = CelPass.one()
	parent.add_child(node)

static func prime_shader(host: Node) -> void:
	var level := host.get_viewport().msaa_3d
	if primed.has(level): return
	var mat := Film.duplicate(false) as ShaderMaterial
	mat.set_shader_parameter("sheet", CelPass.ATLAS)
	var base := PackedVector2Array()
	base.resize(6)
	mat.set_shader_parameter("cells", base)
	var view := SubViewport.new()
	view.size = Vector2i(64,64)
	view.msaa_3d = level
	view.own_world_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	host.add_child(view)
	var eye := Camera3D.new()
	eye.position = Vector3(0,1,5)
	eye.projection = Camera3D.PROJECTION_ORTHOGONAL
	eye.size = 3.4
	view.add_child(eye)
	view.add_child(DirectionalLight3D.new())
	sample_skin(view, mat)
	for frame in 4:
		await preload("res://ui3d/drawn_frames.gd").wait()
		if not is_instance_valid(view) or not view.is_inside_tree(): return
	view.queue_free()
	primed[level] = true
