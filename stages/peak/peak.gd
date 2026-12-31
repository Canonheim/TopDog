class_name Peak
extends Node3D
signal build_progress(value: float)
## THE PEAK OF DEGAYO: the solo climb (docs/peak/PEAK_DESIGN.md).
##
## The course is data: stages/peak/course/<area>.json, written by tools/peak/areas/*.py
## through tools/peak/peaklib.py. This node builds it and runs it:
##   - solids: cardboard rock, grip or slick (`no_weld`), with the holds that crumble,
##     let go, or get wet;
##   - things (peak_things.gd): movers, ropes, free bodies, fallers, the ones who tried;
##   - zones (peak_zones.gd): water, wind, geysers, bounce, lightning, dark, the finish;
##   - sound (peak_audio.gd): twelve loops in step, mixed by where you are.
## Everything is in the course's local metres under this node, which stands at ORIGIN
## (the trailhead, at the west edge of the plaza's land). Altitude = local y.

const ORIGIN := Vector3(-110.0, -0.9, 0.0)
const COURSE := "res://stages/peak/course/"
const HALF := 1.2  # solids are this thick each side of the play plane
const ACTIVE_PAD := 55.0  # an area's moving things run while the climber is this near its region
const BLEND_M := 14.0  # areas' looks and sounds cross-fade over this far past a region's edge
const SavePaths := preload("res://core/save_paths.gd")
const SAVE_PATH := "user://peak.cfg"
const SAVE_EVERY_S := 2.0
const FALL_COUNT_M := 15.0  # a drop of this much is a fall on the tally
## SLICK IS WET MUD (Parker 11-12: "the slick surfaces should be a muddy dark brown and
## metallic max shiney to indicate they are wet"): one colour for everything that can't be
## held, in every area, with the house shader's polished glint and rim.
const SLICK := Color("#3A2616")
const STRETCH := ["hanger_chain", "counterweight_chain", "forja_chain_heavy", "balloon_tether", "forja_drive_rod", "mina_hoist_cable"]
const FACET := 0.3  # how far a rock face's facets stand out of its body
const LIGHT_FADE_S := 0.5  # a lantern takes this long to come on or go off
const LIGHT_FLICKER := 0.05  # how far a flickering lantern's cast light swings (it was 0.14 each side of 0.86)
const LAMP_OUT := 4.2  # the climber's lamp: metres out from the play plane, toward the camera (was 2.2)
const LAMP_UP := 0.9  # ...above the climber's middle (was 0.6)
const LAMP_RANGE := 12.0  # (was 9)
const LAMP_ENERGY := 1.0  # (was 1.1)
const LAMP_FOLLOW := 3.0  # 1/s: how fast it catches the climber up
## ICE AND CRYSTAL ARE EXEMPT (Parker 11-12: "ice and crystal should be exempt"): slick
## glass is dark indigo glass and black ice is blue-black ice, each as glossy as the mud.
## Three kinds of slick, then: "mud" (everything else), "glass", "ice".
const SLICK_GLASS := Color("#160C3E")
const SLICK_ICE := Color("#0C2440")
const SLICK_LOOKS := {
	# colour, the sheen in the sun, the lit rim, the painted edge band, the drips ("" = none),
	# the sheen inside the mountain
	"mud": [SLICK, Color(0.42, 0.31, 0.2, 0.5), Color(0.95, 0.8, 0.6, 0.5), "#8A5E34", "#A87A48", Color(0.78, 0.63, 0.46, 0.5)],
	"glass": [SLICK_GLASS, Color(0.34, 0.27, 0.62, 0.5), Color(0.85, 0.78, 1.0, 0.5), "#6A52C8", "", Color(0.58, 0.48, 0.98, 0.5)],
	"ice": [SLICK_ICE, Color(0.27, 0.45, 0.62, 0.5), Color(0.78, 0.93, 1.0, 0.5), "#4E8FC4", "#8FC8E8", Color(0.48, 0.75, 0.98, 0.5)],
	# A HOLD THE SPRAY HAS SOAKED (La Cortina; Parker 11-12: "we will have it be wet drippy
	# like it is, but make it so there is more of an indication of what is going on"). A wet
	# hold turned the mud's near-black: against a dark wall that read as a hold GONE. Wet
	# stone is a shiny blue-grey: plainly still there, plainly wet. (A hold asks for it with
	# "look": "water"; the rest of the mountain's wet holds are as they were.)
	"water": [Color("#3F6A8C"), Color(0.5, 0.66, 0.8, 0.5), Color(0.85, 0.95, 1.0, 0.5), "#8FB8D8", "", Color(0.62, 0.82, 1.0, 0.5)],
	# A WATER FILM ON STONE (playtest three, note 173: the keepers' stair at 2.10). Its skins are
	# only the film on the held stone, so "water"'s blue read as a blue cap: here the stone itself
	# goes dark with the water's sheen and rim. (The test is Parker's 11-12 one: plainly wet; if a
	# frame says it doesn't read, the stair goes back to "water".)
	# (11-29 frames: with water's full cave sheen the film went white as snow under a lamp and barely showed elsewhere;
	# now the stone goes plainly darker than the pale dry stone, with a low soft sheen in the caves and out.)
	# (r3 frames: the lowest tread, under the lamp, still capped pale blue-white: a tread's top is seen nearly edge-on,
	# where the rim light is strongest; the rim and sheen are now a dark neutral, so wet is dark stone with a dull gleam.)
	"stone_wet": [Color("#5A5546"), Color(0.2, 0.21, 0.22, 0.5), Color(0.3, 0.31, 0.32, 0.25), "#B4AFA2", "", Color(0.2, 0.21, 0.22, 0.5)],
}
static var _slick_mats := {}
## SHINY IN THE CAVES, SOFT IN THE SUN (Parker 11-12, of "metallic max shiney"): inside the
## mountain slick wears its full sheen; out on the cliffs and the ridge, where the same
## sheen went white in full sun, a soft one. Set for each area as it is built; a change
## made later (a hold going wet) sets it from the hold's own area first.
static var shiny := true
var _shiny_of := {}  # area id -> is its slick the shiny kind


static func slick_class(kind: String) -> String:
	if kind in ["glass", "crystal"]:
		return "glass"
	if kind in ["blackice", "ice", "snow", "snowbridge"]:
		return "ice"
	return "mud"


## `cls` may end in "+" or "-": a lighter or a darker shade of the same wet stuff (a slick
## rock face's facets).
static func slick_material(cls := "mud") -> ShaderMaterial:
	var key := cls + ("!" if shiny else "")
	if not _slick_mats.has(key):
		var shade := 1.0
		var base := cls
		if cls.ends_with("+"):
			shade = 1.6
			base = cls.left(-1)
		elif cls.ends_with("-"):
			shade = 0.62
			base = cls.left(-1)
		var look: Array = SLICK_LOOKS[base]
		var m := ShaderMaterial.new()
		m.shader = CelPass.SHADER
		var col: Color = look[0]
		m.set_shader_parameter("color", Color(minf(col.r * shade, 1.0), minf(col.g * shade, 1.0), minf(col.b * shade, 1.0)))
		# A broad sheen where light falls, not white (in this shader a broad bright band
		# whited out every flat face), and a lit rim on the edges.
		m.set_shader_parameter("specular", look[5] if shiny else look[1])
		m.set_shader_parameter("fresnel", look[2])
		m.resource_name = "SLICK_" + key
		_slick_mats[key] = m
	return _slick_mats[key]


## Before a slick look is asked for outside an area's building: whose area is it?
func shine_for(area_id: String) -> void:
	shiny = bool(_shiny_of.get(area_id, true))


## A KIT MODEL FOR THE PEAK, ITS SLICK PARTS WET. The makers paint what can't be held in
## the one slick brown, from the atlas's polished rows; the one atlas material draws those
## rows with a glint so broad a flat face goes white. So the faces painted that brown are
## cut out into a surface of their own and drawn with slick_material(): a model's slick
## part and a slick wall of the course are the same stuff, to the eye. Done once a mesh.
static var _wet_meshes := {}  # the model's Mesh -> {mesh, from: [the old surface of each new one], wet: [its slick kind, or ""]}
static var _wet_texels := {}  # atlas texel -> 0, or 1 + the index of its slick kind in WET_KINDS
const WET_KINDS := ["mud", "glass", "ice"]
static var _wet_atlas: Image


## Crystal and ice pieces the makers painted in the mud brown (the day slick was one colour
## everywhere): their slick is glass or ice, whatever colour the file carries.
const WET_AS := {"geode_wheel": "glass", "crystal_ring_3": "glass", "crystal_ring_4": "glass", "crystal_ring_4x": "glass",
	"quartz_pendulum": "glass", "crystal_raft": "glass", "crystal_column": "glass", "serac": "ice"}


## A new model that replaces another under a new stem, and what shows until it lands.
const KIT_FALLBACK := {"vulture_flying": "vulture", "tele_gondola_express": "gondola", "bellows_forja": "bellows",
	"slag_raft_forja": "slag_raft", "drop_hammer_forja": "drop_hammer", "anvil_forja": "anvil", "anvil_great_forja": "anvil_great",
	"bull_wheel_76": "bull_wheel", "gondola_tele": "gondola", "gondola_dead_tele": "gondola_dead", "chair_tele": "chair",
	"zip_trolley_tele": "zip_trolley", "counterweight_hung_tele": "counterweight_hung", "cable_station_low_tele": "cable_station_low",
	"tormenta_vane": "anemometer", "tormenta_kite": "kite", "tormenta_balloon": "weather_balloon", "tormenta_wind_sock": "wind_sock",
	"cumbre_bell": "summit_bell"}


static func kit(model: String) -> Node3D:
	var n := LuchaKit.kit_model(model)
	if n == null and model.ends_with("_jade"):
		n = LuchaKit.kit_model(model.trim_suffix("_jade"))  # (a jade-band re-make not landed yet: the original shows)
	if n == null and KIT_FALLBACK.has(model):
		n = LuchaKit.kit_model(str(KIT_FALLBACK[model]))  # (a new stem not landed yet: the one it replaces shows)
	if n != null:
		var mud_as := str(WET_AS.get(model, "mud"))
		if n is MeshInstance3D:
			_wet(n as MeshInstance3D, mud_as)
		for mi in n.find_children("*", "MeshInstance3D", true, false):
			_wet(mi as MeshInstance3D, mud_as)
	return n


static func _wet(mi: MeshInstance3D, mud_as := "mud") -> void:
	var src := mi.mesh as ArrayMesh
	if src == null or src.get_blend_shape_count() > 0 or mi.skin != null:
		return
	if not _wet_meshes.has(src):
		_wet_meshes[src] = _wet_cut(src)
	var cut: Dictionary = _wet_meshes[src]
	if cut.is_empty():
		return
	var over: Array = []
	for i in src.get_surface_count():
		over.append(mi.get_surface_override_material(i))
	mi.mesh = cut.mesh
	for i in (cut.from as Array).size():
		var cls := str(cut.wet[i])
		if cls == "mud":
			cls = mud_as
		mi.set_surface_override_material(i, slick_material(cls) if cls != "" else over[int(cut.from[i])])


## The mesh with its slick-brown faces in surfaces of their own; {} when it has none.
static func _wet_cut(src: ArrayMesh) -> Dictionary:
	if _wet_atlas == null:
		_wet_atlas = CelPass.ATLAS.get_image()
		if _wet_atlas.is_compressed():
			_wet_atlas.decompress()
	var w := _wet_atlas.get_width()
	var h := _wet_atlas.get_height()
	var out := ArrayMesh.new()
	var from: Array = []
	var wet: Array = []
	var any := false
	for si in src.get_surface_count():
		var arrays := src.surface_get_arrays(si)
		var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] if arrays[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
		var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var parts: Array = [PackedInt32Array(), PackedInt32Array(), PackedInt32Array(), PackedInt32Array()]  # dry, then each of WET_KINDS
		var wet_n := 0
		if src.surface_get_primitive_type(si) == Mesh.PRIMITIVE_TRIANGLES and not uvs.is_empty():
			if idx.is_empty():
				idx.resize(uvs.size())
				for i in uvs.size():
					idx[i] = i
			var flag := PackedByteArray()
			flag.resize(uvs.size())
			for i in uvs.size():
				var px := Vector2i(clampi(int(uvs[i].x * w), 0, w - 1), clampi(int(uvs[i].y * h), 0, h - 1))
				if not _wet_texels.has(px):
					var c := _wet_atlas.get_pixelv(px)
					var which := 0
					if px.y >= AtlasPalette.MATTE_ROWS:
						for k in WET_KINDS.size():
							var want: Color = SLICK_LOOKS[WET_KINDS[k]][0]
							if Vector3(c.r - want.r, c.g - want.g, c.b - want.b).length() < 0.05:
								which = k + 1
								break
					_wet_texels[px] = which
				flag[i] = int(_wet_texels[px])
			for t in range(0, idx.size() - 2, 3):
				var f := flag[idx[t]]
				var to: int = f if (f == flag[idx[t + 1]] and f == flag[idx[t + 2]]) else 0
				var list: PackedInt32Array = parts[to]
				list.append(idx[t])
				list.append(idx[t + 1])
				list.append(idx[t + 2])
				parts[to] = list
				if to > 0:
					wet_n += 1
		if wet_n == 0:
			out.add_surface_from_arrays(src.surface_get_primitive_type(si), arrays)
			out.surface_set_material(out.get_surface_count() - 1, src.surface_get_material(si))
			from.append(si)
			wet.append("")
			continue
		any = true
		for k in parts.size():
			var part: PackedInt32Array = parts[k]
			if part.is_empty():
				continue
			var a2 := arrays.duplicate()
			a2[Mesh.ARRAY_INDEX] = part
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a2)
			var cls: String = "" if k == 0 else str(WET_KINDS[k - 1])
			out.surface_set_material(out.get_surface_count() - 1, slick_material(cls) if cls != "" else src.surface_get_material(si))
			from.append(si)
			wet.append(cls)
	return {"mesh": out, "from": from, "wet": wet} if any else {}


var fit_placed := 0  # solids wearing the fitted kit, and the tiles they took (the batteries read these)
var fit_tiles := 0
var game  # Game
var course_dir := COURSE  # (the batteries point it at tests/peak_lab/)
var meta := {}
var areas: Array = []  # the area dictionaries, in climbing order
var challenges: Array = []  # every challenge, in order: {id, name, anchor, d, miss, area}
var clock := 0.0  # the course's own clock: every cycle in the world reads it (saved, so a resume matches)
var things: PeakThings
var zones: PeakZones
var audio: PeakAudio
var backdrop: PeakBackdrop
var player: Climber = null
var active := false
var finished := false
var _save_skips := 0
var built := false

# the tally (saved)
var time_s := 0.0
var spawn_warming := false
var falls := 0
var best_m := 0.0
var summits := 0
var best_time_s := 0.0
var saved_pose := PackedFloat32Array()
var saved_clock := 0.0  # the mountain's clock when that pose was taken: a continue puts its moving pieces back under him
var area_now := ""
var weights := {}  # area id -> 0..1, how much of that area's look and sound is on

var _roots := {}  # area id -> Node3D holding its drawn and moving things
var _area_active := {}
var _save_t := 0.0
var _firm_pose := PackedFloat32Array()  # the last pose with a hand or foot on something
var _high_y := -INF  # the highest the climber has been since it last held on (a fall is measured from it)
var _falling := false
var _yelled := false
var _riding := false  # (this drop has passed through a ride: it is not a fall when it ends)
var _still_t := 0.0
var _lamp: OmniLight3D
var _lamp_at := Vector2.INF  # where the lamp is: it follows the climber smoothly (see frame)
var _lights_near: Array = []  # the rows of _lights within reach of where the climber was (_lights_from) when last looked
var _lights_from := Vector2.INF
var _lights_n := -1
const LIGHT_REACH := 34.0  # m: a lantern this near the climber burns
const LIGHT_STEP := 4.0  # m: how far the climber goes before the lanterns near are looked for again
var _lights: Array = []  # [OmniLight3D, base energy, flicker, area id, its own phase, how far it has faded in (0..1)]
var _milestone := 0
var dev_warp := false
var _warp_i := 0

signal area_entered(id: String, name: String, number: int)
signal fell(metres: float)
signal milestone(metres: int)
signal summit(time_s: float, falls: int, best_s: float)
signal achieved(id: String, title: String)
signal found(place: String)  # a place that is no area of its own, reached (12-24: the frogs' baths)


static func v2(a) -> Vector2:
	return Vector2(float(a[0]), float(a[1]))


static func rect_has(r: Array, p: Vector2, pad := 0.0) -> bool:
	return p.x >= float(r[0]) - pad and p.x <= float(r[2]) + pad and p.y >= float(r[1]) - pad and p.y <= float(r[3]) + pad


## A climber's place in the course's own metres.
func local_of(world_p: Vector2) -> Vector2:
	return world_p - Vector2(ORIGIN.x, ORIGIN.y)


func world_of(p: Vector2) -> Vector2:
	return p + Vector2(ORIGIN.x, ORIGIN.y)


## Where the player is, worked out once at the top of each tick and each frame (the code review, 12-17): the things and
## zones ask this many times a tick for "is the player near", and each ask was a walk of the climber's 16 pieces.
var near_p := Vector2.ZERO


func player_at() -> Vector2:
	if player == null or not is_instance_valid(player):
		near_p = Vector2.ZERO
		return Vector2.ZERO
	near_p = local_of(player.centre_of_mass())
	return near_p


# ================================================================ build

## THE LOADING STAR KEEPS TURNING (Parker 11-28: "can this star be a gif or something so it is always
## spinning?"): it was spinning, but the climb's first build held the game for seconds and nothing is drawn
## while it does (a gif would have stopped the same). `setup(game, true)` builds a slice at a time behind
## the shut star, a frame drawn between slices, so the star beside LOADING turns the whole time. Plain
## setup() builds in one go, as before (the --peak launch and the tests).
const SLICE_MS := 12  # building this long, then a frame is drawn (12 + the frame's own draw fits a 60 Hz frame)
var _slicing := false
var _slice_t0 := 0


## While slicing: once this slice has run its time, wait for the next frame.
func _breathe() -> void:
	if _slicing and Time.get_ticks_msec() - _slice_t0 >= SLICE_MS:
		await get_tree().process_frame
		_slice_t0 = Time.get_ticks_msec()


# Free pins before the course's child bodies and physics world are torn down.
# A retained RefCounted may otherwise finalize after PhysicsServer3D shuts down.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and things != null:
		things.release_joints()


func setup(p_game, sliced := false) -> void:
	game = p_game
	position = ORIGIN
	name = "Peak"
	if built:
		return
	built = true
	_slicing = sliced
	_slice_t0 = Time.get_ticks_msec()
	var text := FileAccess.get_file_as_string(course_dir + "_meta.json")
	meta = JSON.parse_string(text) if not text.is_empty() else {}
	if meta.is_empty():
		push_error("Peak: no course meta")
		return
	things = PeakThings.new(self)
	zones = PeakZones.new(self)
	audio = PeakAudio.new()
	audio.name = "PeakAudio"
	add_child(audio)
	audio.setup(self)
	for id in meta.order:
		var t2 := FileAccess.get_file_as_string(course_dir + str(id) + ".json")
		if t2.is_empty():
			continue
		var a: Dictionary = JSON.parse_string(t2)
		areas.append(a)
		await _build_area(a, not sliced)
		build_progress.emit(float(areas.size()) / (meta.order.size() + 2))
		for c in a.get("challenges", []):
			var row: Dictionary = (c as Dictionary).duplicate()
			row["area"] = a.id
			challenges.append(row)
		await _breathe()
	zones.build_late()  # (the effects that need every area built: st's great falls)
	challenges.sort_custom(func(x, y): return _cid_key(str(x.id)) < _cid_key(str(y.id)))
	await _breathe()
	backdrop = PeakBackdrop.build(self, ORIGIN)  # the far layers: the valley, the ranges, the sea of cloud (the Environment Maker's)
	await _breathe()
	_lamp = OmniLight3D.new()
	_lamp.light_color = Color("#FFD9A0")
	_lamp.omni_range = LAMP_RANGE
	_lamp.light_energy = 0.0
	_lamp.shadow_enabled = false
	add_child(_lamp)
	_load()
	# NEAR THINGS FIRST (Parker 11-28: "Maybe load only the things around you first?"): four fifths of the build
	# is placing the props, about 3,000 models. Built in slices, every area's rock, holds, movers and zones are
	# made here, but only the areas around where the climb starts are dressed; the rest are dressed a few props a
	# frame while you climb (_dress_some), the nearest first, long before you can reach them.
	var start := start_point()
	for id in _undressed.keys():
		if rect_has(_undressed[id][0].region, start, PREFETCH_PAD) or str(id) == "st":
			await _dress_area(str(id))
	_slicing = false


static func _cid_key(id: String) -> float:
	return float(id.get_slice(".", 0)) * 100.0 + float(id.get_slice(".", 1))


func palette_of(a: Dictionary) -> Dictionary:
	return meta.palettes[a.palette]


func tone(a: Dictionary, slot: String) -> Color:
	if slot.begins_with("#"):
		return Color(slot)
	var pal: Dictionary = palette_of(a)
	return Color(str(pal.get(slot, "#FF00FF")))


func kind_color(a: Dictionary, kind: String) -> Color:
	return tone(a, str(meta.kinds[kind].tone))


func kind_grips(kind: String) -> bool:
	return bool(meta.kinds[kind].grip)


func _build_area(a: Dictionary, dress := true) -> void:
	var root := Node3D.new()
	root.name = "Area_" + str(a.id)
	add_child(root)
	_roots[a.id] = root
	_area_active[a.id] = true
	shiny = float(palette_of(a).get("inside", 1.0)) >= 0.5
	_shiny_of[str(a.id)] = shiny
	# ---- the plain rock: one body of grip, one of slick, one drawn mesh
	var grip := _static_body(1.0)
	var slick := _static_body(0.02)
	slick.set_meta("no_weld", true)
	root.add_child(grip)
	root.add_child(slick)
	var mb := PeakMesh.new()
	var ms := {}  # the slick rock, a mesh for each kind of slick: "mud" / "glass" / "ice" -> PeakMesh
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(a.id))
	# THE FITTED KIT: a box wears the kit's modules where they have landed (peak_fit.gd).
	var fit := PeakFit.new(self, a, root)
	for s in a.get("solids", []):
		await _breathe()
		var kind := str(s.kind)
		var pts := _pts(s.pts)
		var hold = s.get("hold", meta.kinds[kind].get("hold"))
		if s.has("stand"):
			things.add_stand(s.stand, pts, a)  # (E2: it answers a foot that comes onto it)
		var z0 := -HALF
		var z1 := HALF
		if s.has("z"):
			z0 = float(s.z[0])
			z1 = float(s.z[1])
		if kind == "void":
			_add_shapes(slick, pts, z0, z1)
			continue
		# SLIM BARS (Parker 11-12: ladders were "big chunky squares"): a rung, a peg or a
		# small nub is drawn slim through the plane, a bar and not a shelf 2.4 m deep. Its
		# collision keeps the full depth.
		var vz0 := z0
		var vz1 := z1
		if not s.has("z"):
			var lo := pts[0]
			var hi := pts[0]
			for p in pts:
				lo = lo.min(p)
				hi = hi.max(p)
			var size := hi - lo
			if minf(size.x, size.y) <= 0.3 and maxf(size.x, size.y) <= 1.5:
				vz0 = -0.2
				vz1 = 0.2
			elif maxf(size.x, size.y) <= 0.75:
				vz0 = -0.3
				vz1 = 0.3
			elif bool(s.get("ghost", false)):
				vz0 = -0.26
				vz1 = -0.14  # (a ladder's rails stand just behind the rungs)
		# A SKIN: once its model has landed, the model is this solid's look (the deco that
		# places it has skin = true) and the solid is only its collision.
		var skinned: bool = s.has("skin") and LuchaKit.kit_model_exists(str(s.skin))
		if bool(s.get("ghost", false)):
			# Drawn only: nothing touches it.
			if not skinned and not fit.place(s, pts, kind, vz0, vz1):
				mb.prism(pts, vz0, vz1, AtlasPalette.matte_uv(kind_color(a, kind).darkened(0.12)), AtlasPalette.matte_uv(tone(a, "edge")))
			continue
		if hold != null or s.has("tag"):
			# A hold with a behaviour (or a tag): its own body and its own drawn piece.
			var sb := _static_body(1.0)
			root.add_child(sb)
			_add_shapes(sb, _pts(s.hull) if s.has("hull") else pts, z0, z1)  # (a hull: touched as traced, drawn as its box: note 226)
			var piece: Node3D = null if skinned else fit.single(s, pts, kind, vz0, vz1)
			var mi: MeshInstance3D = null
			if skinned:
				# ITS SKIN IS ITS PIECE (a3_dress: "the skin must go with its leaf when it breaks
				# and come back with it"): an empty piece now; once the area's decos are built,
				# the skin deco nearest it is moved into it (_wear_skins), so whatever this hold
				# does to its piece (it shakes, breaks, comes back) its model does.
				piece = Node3D.new()
				_skin_pieces.append([piece, str(s.skin), _centre(pts), pts, kind, vz0, vz1, a])
			elif piece == null:
				mi = MeshInstance3D.new()
				var one := PeakMesh.new()
				one.prism(pts, vz0, vz1, Vector2.ZERO, Vector2.ZERO)
				mi.mesh = one.commit()
				CelPass.paint(mi, kind_color(a, kind))
				piece = mi
			sb.add_child(piece)
			sb.set_meta("peak_pts", pts)
			sb.set_meta("peak_z", Vector2(vz0, vz1))
			sb.set_meta("peak_kind", kind)  # (12-02: its break pieces are found by its kind and skin; _crack sets it too)
			if skinned:
				sb.set_meta("peak_skin", str(s.skin))
			sb.set_meta("slick_class", slick_class(kind))  # (what it looks like when it turns slick)
			if not kind_grips(kind):
				sb.set_meta("no_weld", true)
				if mi != null:
					mi.material_override = slick_material(slick_class(kind))
			if s.has("tag"):
				sb.set_meta("peak_tag", str(s.tag))
				zones.tag(str(s.tag), sb)
			if hold != null:
				# (12-03, a7 art pass: not on the dead tree's breaking branches: their skins draw their own rot and split,
				# and the strokes, on the beam's front face, stood a metre in front of the thin bough)
				if str((hold as Dictionary).get("type", "")) == "crumble" and CRACK_INK.has(kind) and not str(s.get("skin", "")).begins_with("riscos_branch_break"):
					_crack(sb, piece, pts, vz1, kind, rng, s.has("skin"))
				things.add_hold(sb, hold, piece, kind_color(a, kind), tone(a, "slick"), a)
			continue
		var grips := kind_grips(kind)
		_add_shapes(grip if grips else slick, pts, z0, z1)
		if skinned or fit.place(s, pts, kind, vz0, vz1):
			continue
		# A ROCK FACE: a big piece of rock, ice or crystal that no module fits (a slope, a
		# wedge, the mountain's own masses) is cut into facets, and wears the kit's ground
		# along its open top edges once that has landed.
		var rocky := false
		if str(PeakFit.MATERIAL.get(kind, "")) in ["rock", "ice", "crystal"] and not s.has("z"):
			var blo := pts[0]
			var bhi := pts[0]
			for p in pts:
				blo = blo.min(p)
				bhi = bhi.max(p)
			rocky = minf(bhi.x - blo.x, bhi.y - blo.y) >= 1.2
		var front := vz1 - (FACET if rocky else 0.0)
		if rocky and fit.buried(pts):
			# A core set inside a bigger mass (grip rock in a slick wall: only its top is
			# grip). The mass's face is the face; this one stands back behind it.
			rocky = false
			front = vz1 - FACET - 0.02
			fit.top_caps(pts, kind, vz0, vz1)
		if rocky:
			fit.top_caps(pts, kind, vz0, vz1)
		# (A mass of three sides, or five and more, wears the panels cut to its outline; its
		# plain body then stands behind them, seen only at the cut sides.)
		var cut_front := fit.clipped(pts, kind, vz0, vz1) if rocky else INF
		var cut := cut_front < INF
		if cut:
			rocky = false
			front = cut_front
		if not grips:
			var cls := slick_class(kind)
			if not ms.has(cls):
				ms[cls] = PeakMesh.new()
			(ms[cls] as PeakMesh).prism(pts, vz0, front, Vector2.ZERO, Vector2.ZERO)
			if rocky:
				for shade in ["+", "-"]:
					if not ms.has(cls + shade):
						ms[cls + shade] = PeakMesh.new()
				(ms[cls] as PeakMesh).facets(pts, front, vz1, [], [ms[cls + "+"], ms[cls], ms[cls + "-"]])
			# Painted wet: a paler band along its edges and runs of drips.
			var look: Array = SLICK_LOOKS[cls]
			if not cut:
				mb.rim(pts, front + 0.006, 0.09, AtlasPalette.matte_uv(Color(str(look[3]))))
			if str(look[4]) != "" and not rocky and not cut:
				_drips(mb, pts, vz1, AtlasPalette.matte_uv(Color(str(look[4]))), rng)
			continue
		var face_c: Color = kind_color(a, kind)
		mb.prism(pts, vz0, front, AtlasPalette.matte_uv(face_c), AtlasPalette.matte_uv(tone(a, "edge")))
		if rocky:
			mb.facets(pts, front, vz1, [AtlasPalette.matte_uv(face_c.lightened(0.1)), AtlasPalette.matte_uv(face_c), AtlasPalette.matte_uv(face_c.darkened(0.12))], [], 0.04)
		elif not cut:
			PeakDress.dress(mb, pts, vz1 + 0.007, kind, face_c, rng)
	fit.commit()
	fit_placed += fit.placed
	fit_tiles += fit.tiles
	if not mb.empty():
		var mi := MeshInstance3D.new()
		mi.mesh = mb.commit()
		mi.material_override = CelPass.one()
		mi.name = "Rock"
		root.add_child(mi)
	for cls: String in ms:
		if (ms[cls] as PeakMesh).empty():
			continue
		var mi := MeshInstance3D.new()
		mi.mesh = (ms[cls] as PeakMesh).commit()
		mi.material_override = slick_material(cls)
		mi.name = "Slick_" + cls
		root.add_child(mi)

	# ---- the painted cards behind and in front
	for c in a.get("cards", []):
		await _breathe()
		var pts := _pts(c.pts)
		if Geometry2D.triangulate_polygon(pts).is_empty():
			continue
		var cm := PeakMesh.new()
		var z := float(c.z)
		cm.prism(pts, z - 0.06, z, Vector2.ZERO, Vector2.ZERO)
		var mi := MeshInstance3D.new()
		mi.mesh = cm.commit()
		CelPass.paint(mi, tone(a, str(c.tone)))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	# ---- props
	# (its skinned holds wait with them: a hold's skin is one of the area's props)
	_undressed[str(a.id)] = [a, root, _skin_pieces.duplicate(), 0]
	_skin_pieces.clear()
	if dress:
		await _dress_area(str(a.id))
	for l in a.get("lights", []):
		var o := OmniLight3D.new()
		o.position = Vector3(float(l.at[0]), float(l.at[1]), float(l.at[2]))
		o.light_color = Color(str(l.color))
		o.omni_range = float(l.range)
		o.light_energy = float(l.energy)
		o.shadow_enabled = false
		o.visible = false
		o.light_negative = bool(l.get("negative", false))  # (E6: it takes its colour away, a local shade)
		root.add_child(o)
		_lights.append([o, float(l.energy), bool(l.get("flicker", false)), a.id, randf() * 10.0, 0.0, l.get("pulse", {})])
	await _breathe()
	things.build_area(a, root)
	await _breathe()
	zones.build_area(a, root)


## The held solids of the area being built whose skins have landed: [piece, skin, centre].
var _skin_pieces: Array = []
## The areas whose props are not placed yet: area id -> [the area, its root, its skinned holds, the next prop].
var _undressed := {}
const DRESS_US := 1000
const PREFETCH_PAD := ACTIVE_PAD + 90.0


## Models are loaded through LuchaKit's retained scene cache as each area is dressed.
## Do not queue parallel loads for every area here: those requests shared scene
## dependencies with main-thread instantiation and reproduced a native heap crash
## during the sliced menu launch. Existing dressing slices keep loading incremental.


## Where the climb will start: where the save left the climber, or the station's entry.
func start_point() -> Vector2:
	if saved_pose.size() >= 2:
		return local_of(Vector2(saved_pose[0], saved_pose[1]))
	for a in areas:
		if str(a.id) == "a0":
			return v2(a.entry)
	return v2(areas[0].entry) if not areas.is_empty() else Vector2.ZERO


## Place an area's props, all of what is left of them (in slices, while setup is slicing).
func _dress_area(id: String) -> void:
	while _undressed.has(id):
		await _breathe()
		_dress_step(id)


## One more prop of an area; after its last, its skinned holds put their skins on.
func _dress_step(id: String) -> void:
	var row: Array = _undressed[id]
	var a: Dictionary = row[0]
	var root: Node3D = row[1]
	var decos: Array = a.get("decos", [])
	var i := int(row[3])
	if i < decos.size():
		shine_for(id)
		var n := _deco(a, decos[i])
		if n != null:
			root.add_child(n)
		row[3] = i + 1
		return
	_skin_pieces = row[2]
	_wear_skins(root)
	_undressed.erase(id)


## Stream only approaching areas, once per rendered frame. Physics catch-up must never multiply loading work.
func _dress_some(p: Vector2) -> void:
	if _undressed.is_empty():
		return
	var best := ""
	var best_d := INF
	for id in _undressed:
		var r: Array = _undressed[id][0].region
		var d := Vector2(maxf(maxf(float(r[0]) - p.x, p.x - float(r[2])), 0.0), maxf(maxf(float(r[1]) - p.y, p.y - float(r[3])), 0.0)).length()
		if d < best_d:
			best_d = d
			best = str(id)
	if best_d > PREFETCH_PAD:
		return
	var deadline := Time.get_ticks_usec() + DRESS_US
	while _undressed.has(best):
		_dress_step(best)
		if Time.get_ticks_usec() >= deadline:
			break


static func _centre(pts: PackedVector2Array) -> Vector2:
	var c := Vector2.ZERO
	for p in pts:
		c += p
	return c / maxf(1.0, float(pts.size()))


## Each held solid's skin deco (the nearest one of that model, within 3 m) goes into its piece.
func _wear_skins(root: Node3D) -> void:
	var taken := {}
	for row in _skin_pieces:
		var piece: Node3D = row[0]
		var best: Node3D = null
		var best_d := 3.0
		for n in root.get_children():
			if n is Node3D and not taken.has(n) and str((n as Node).get_meta("deco", "")) == str(row[1]):
				var d := ((n as Node).get_meta("skin_at", Vector2((n as Node3D).position.x, (n as Node3D).position.y)) as Vector2).distance_to(row[2])
				if d < best_d:
					best_d = d
					best = n
		if best != null:
			taken[best] = true
			best.reparent(piece, true)
		else:
			# no deco of its skin near it: it draws its own shape, as it did before (never invisible)
			var mi := MeshInstance3D.new()
			var one := PeakMesh.new()
			one.prism(row[3], float(row[5]), float(row[6]), Vector2.ZERO, Vector2.ZERO)
			mi.mesh = one.commit()
			CelPass.paint(mi, kind_color(row[7], str(row[4])))
			piece.add_child(mi)
	_skin_pieces.clear()


func _pts(arr) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in arr:
		out.append(Vector2(float(p[0]), float(p[1])))
	return out


func _static_body(friction: float) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.collision_layer = Climber.LAYER_WORLD
	sb.collision_mask = 0
	var pm := PhysicsMaterial.new()
	pm.friction = friction
	sb.physics_material_override = pm
	sb.set_meta("stage", true)
	return sb


## Collision for a polygon: convex pieces, extruded through the plane.
func _add_shapes(body: CollisionObject3D, pts: PackedVector2Array, z0: float, z1: float, at := Vector2.ZERO) -> void:
	pts = blunt(pts)
	var parts: Array = [pts] if _convex(pts) else Geometry2D.decompose_polygon_in_convex(pts)
	if parts.is_empty():
		var back := pts.duplicate()
		back.reverse()
		parts = Geometry2D.decompose_polygon_in_convex(back)
	if parts.is_empty():
		parts = [pts]
	for part: PackedVector2Array in parts:
		if part.size() < 3:
			continue
		var cv := ConvexPolygonShape3D.new()
		var p3 := PackedVector3Array()
		for p in part:
			p3.append(Vector3(p.x - at.x, p.y - at.y, z0))
			p3.append(Vector3(p.x - at.x, p.y - at.y, z1))
		cv.points = p3
		var col := CollisionShape3D.new()
		col.shape = cv
		body.add_child(col)


## SHARP TIPS ARE BLUNT AS SOLIDS (playtest note 90; Parker 11-13, of the glacier's icicles:
## "a hand was on one side of the point, and getting a little caught, like the hand was on
## one side and the forearm on the other since the icicle was sharp enough to go into the
## wrist crevasse"). Every solid's outline loses its sharp points before it becomes a
## collision: a corner narrower than BLUNT_DEG is cut back along both its edges until the
## end it leaves is BLUNT_W across (and at least BLUNT_MIN back from the point), never more
## than BLUNT_MOST of either edge. What is drawn stays sharp. Icicles, needles, spikes, a
## crystal's point, a wedge of rock: one rule, so nothing can wedge between a hand and its
## forearm.
const BLUNT_DEG := 40.0
const BLUNT_W := 0.08  # m: the blunt end is at least this wide
const BLUNT_MIN := 0.15  # m: and cut at least this far back
const BLUNT_MOST := 0.3  # of the shorter of the corner's two edges


static func blunt(pts: PackedVector2Array) -> PackedVector2Array:
	var n := pts.size()
	if n < 3:
		return pts
	var area := 0.0
	for i in n:
		area += pts[i].cross(pts[(i + 1) % n])
	if absf(area) < 0.0001:
		return pts
	var turn := signf(area)  # (+1 counter-clockwise)
	var out := PackedVector2Array()
	var cut := false
	for i in n:
		var a := pts[(i + n - 1) % n]
		var b := pts[i]
		var c := pts[(i + 1) % n]
		var e1 := a - b
		var e2 := c - b
		var l1 := e1.length()
		var l2 := e2.length()
		if l1 < 0.001 or l2 < 0.001:
			out.append(b)
			continue
		var convex := signf((b - a).cross(c - b)) == turn
		var ang := e1.angle_to(e2)
		if not convex or absf(rad_to_deg(ang)) >= BLUNT_DEG:
			out.append(b)
			continue
		var half := absf(ang) * 0.5
		var back := maxf(BLUNT_MIN, BLUNT_W * 0.5 / maxf(tan(half), 0.01))
		back = minf(back, minf(l1, l2) * BLUNT_MOST)
		out.append(b + e1 / l1 * back)
		out.append(b + e2 / l2 * back)
		cut = true
	return out if cut else pts


static func _convex(pts: PackedVector2Array) -> bool:
	var n := pts.size()
	var sign := 0.0
	for i in n:
		var c := (pts[(i + 1) % n] - pts[i]).cross(pts[(i + 2) % n] - pts[(i + 1) % n])
		if absf(c) < 0.000001:
			continue
		if sign == 0.0:
			sign = signf(c)
		elif signf(c) != sign:
			return false
	return true


## A PIECE THAT WILL BREAK LOOKS IT (Parker 11-12: "make these dark parts breakable
## pieces", "I think these are supposed to be breakable crystals, make that more obvious",
## "make this whole platform break"). One language for the whole mountain: at rest it is
## already cracked through and has a corner gone; once touched, the cracks spread (a second
## set, shown while its clock runs: peak_things) and it shudders and sheds dust. The cracks
## are drawn here, on the piece's own face, in an ink for its material. (Rotten planks have
## the kit's own rotten look; ice and snow are left as they were until Parker has played
## them.) Real cracked models are asked for in docs/peak/playtest/MODEL_REQUESTS.md.
const CRACK_INK := {"brittle": "#4A3A2E", "rusty": "#5A2E16", "crazed": "#6A52B8"}


func _crack(sb: Node, piece: Node3D, pts: PackedVector2Array, z: float, kind: String, rng: RandomNumberGenerator, skinned := false) -> void:
	var lo := pts[0]
	var hi := pts[0]
	for p in pts:
		lo = lo.min(p)
		hi = hi.max(p)
	var size := hi - lo
	var across := size.x >= size.y  # cracks run through the short way
	var long := maxf(size.x, size.y)
	var short := minf(size.x, size.y)
	var uv := AtlasPalette.matte_uv(Color(str(CRACK_INK[kind])))
	if piece.has_meta("fitted"):
		z += 0.07  # (a kit piece's face stands a little proud of its box: the cracks go on top of it)
	var stages: Array = []
	for stage in 2:
		var mb := PeakMesh.new()
		var count := clampi(int(long / (0.55 if stage == 0 else 0.3)), 2 if stage == 0 else 3, 14)
		if stage == 0 and skinned and kind == "rusty":
			count = 0  # (note 175: a skinned rusty hold's model is its rust; painted strokes at rest stood 13 mm proud of its face)
		for k in count:
			var at := (float(k) + rng.randf_range(0.25, 0.75)) / count * long
			var steps := maxi(2, int(short / 0.12))
			var prev := Vector2.ZERO
			var drift := 0.0
			var reach := 1.0 if (stage == 1 or k % 2 == 0) else rng.randf_range(0.45, 0.8)  # (some stop part way)
			for sidx in steps + 1:
				var f := float(sidx) / steps * reach
				drift += rng.randf_range(-0.07, 0.07)
				var q := Vector2(lo.x + at + drift, hi.y - f * short) if across else Vector2(lo.x + f * short, lo.y + at + drift)
				if sidx > 0 and Geometry2D.is_point_in_polygon(q, pts) and Geometry2D.is_point_in_polygon(prev, pts):
					var w := (q - prev).normalized().orthogonal() * (0.022 if stage == 0 else 0.016)
					mb.quad(Vector3(prev.x - w.x, prev.y - w.y, z + 0.013), Vector3(q.x - w.x, q.y - w.y, z + 0.013),
						Vector3(q.x + w.x, q.y + w.y, z + 0.013), Vector3(prev.x + w.x, prev.y + w.y, z + 0.013), Vector3(0, 0, 1), uv)
				prev = q
		if stage == 0 and long > 0.6 and not skinned:
			# a corner gone (not on a hold with a landed skin: the skin draws its own chipped corner, and this
			# triangle's tip stuck out past a skin's slanted end: the crystal cave's leaves, 11-25)
			var c := Vector2(hi.x, hi.y) if rng.randf() < 0.5 else Vector2(lo.x, hi.y)
			var inx := (-1.0 if c.x == hi.x else 1.0) * minf(0.22, long * 0.2)
			mb.tri(Vector3(c.x, c.y, z + 0.014), Vector3(c.x + inx, c.y, z + 0.014), Vector3(c.x, c.y - minf(0.16, short * 0.6), z + 0.014), Vector3(0, 0, 1), uv)
		var mi := MeshInstance3D.new()
		if not mb.empty():
			mi.mesh = mb.commit()
			mi.material_override = CelPass.one()
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = stage == 0
		piece.add_child(mi)
		stages.append(mi)
	sb.set_meta("peak_cracks", stages[1])
	sb.set_meta("peak_kind", kind)


## Wet look for slick rock: a few pale drip strokes on its face.
func _drips(mb: PeakMesh, pts: PackedVector2Array, z: float, uv: Vector2, rng: RandomNumberGenerator) -> void:
	var lo := pts[0]
	var hi := pts[0]
	for p in pts:
		lo = lo.min(p)
		hi = hi.max(p)
	var size := hi - lo
	var want := clampi(int(size.x * size.y / 14.0), 0, 10)
	var tries := 0
	while want > 0 and tries < 60:
		tries += 1
		var p := Vector2(rng.randf_range(lo.x, hi.x), rng.randf_range(lo.y, hi.y))
		var h := rng.randf_range(0.35, 1.1)
		if not Geometry2D.is_point_in_polygon(p, pts) or not Geometry2D.is_point_in_polygon(p - Vector2(0, h), pts):
			continue
		want -= 1
		var w := rng.randf_range(0.05, 0.09)
		mb.quad(Vector3(p.x - w, p.y - h, z + 0.012), Vector3(p.x + w, p.y - h, z + 0.012), Vector3(p.x + w, p.y, z + 0.012), Vector3(p.x - w, p.y, z + 0.012), Vector3(0, 0, 1), uv)


## The bright points of light on wet mud: short slanted dashes, sparse.
func _glints(mb: PeakMesh, pts: PackedVector2Array, z: float, uv: Vector2, rng: RandomNumberGenerator) -> void:
	var lo := pts[0]
	var hi := pts[0]
	for p in pts:
		lo = lo.min(p)
		hi = hi.max(p)
	var size := hi - lo
	var want := clampi(int(size.x * size.y / 9.0), 0, 14)
	var tries := 0
	while want > 0 and tries < 80:
		tries += 1
		var p := Vector2(rng.randf_range(lo.x, hi.x), rng.randf_range(lo.y, hi.y))
		var q := p + Vector2(0.22, 0.16) * rng.randf_range(0.7, 1.5)
		if not Geometry2D.is_point_in_polygon(p, pts) or not Geometry2D.is_point_in_polygon(q, pts):
			continue
		want -= 1
		var n := (q - p).normalized().orthogonal() * 0.022
		mb.quad(Vector3(p.x - n.x, p.y - n.y, z + 0.014), Vector3(q.x - n.x, q.y - n.y, z + 0.014), Vector3(q.x + n.x, q.y + n.y, z + 0.014), Vector3(p.x + n.x, p.y + n.y, z + 0.014), Vector3(0, 0, 1), uv)


## A prop: the kit's model if it has landed, else a stand-in box in the area's tones.
## Lines of flags are units that TILE end to end (their cords meet); they are never stretched.
const LINE_UNITS := {"papel_string": 8.0, "papel_tatters": 8.0, "papel_line": 8.0, "pennant_line": 6.0, "marigold_garland": 4.0}


func _deco(a: Dictionary, d: Dictionary) -> Node3D:
	var model := str(d.model)
	if model == "temple_banner" and d.has("size") and float(d.size[1]) > 8.0:
		model = "temple_banner_long"
	var n := kit(model)
	if model == "aguas_flume_weir_lip" and n != null:
		# Keep the stonework. The flume's continuous surface replaces the baked water.
		var baked := n.find_child("weir_sheet", true, false) as Node3D
		if baked != null:
			baked.visible = false
	var at := Vector3(float(d.at[0]), float(d.at[1]), float(d.at[2]))
	if n == null and bool(d.get("skin", false)):
		return null  # (a skin not landed yet: its solids are drawn instead)
	if n != null and LINE_UNITS.has(model) and d.has("size"):
		var unit := float(LINE_UNITS[model])
		var span := float(d.size[0])
		var count := maxi(1, int(round(span / unit)))
		var row := Node3D.new()
		for i in count:
			var piece: Node3D = n if i == 0 else kit(model)
			piece.position.x = -span * 0.5 + (float(i) + 0.5) * span / count
			piece.scale.x = span / (count * unit)
			row.add_child(piece)
		row.position = at
		row.rotation.z = deg_to_rad(float(d.get("rot", 0.0)))
		var ls := float(d.get("scale", 1.0))
		row.scale = Vector3(ls, ls, ls)
		row.name = model
		if d.has("follow"):
			things.followers.append([row, d.follow, row.position, row.rotation.z, row.scale.y, str(a.id)])  # (12-16: a line of units never moved)
		return row
	if n == null:
		var size := Vector3(0.6, 0.6, 0.3)
		if d.has("size"):
			size = Vector3(float(d.size[0]), float(d.size[1]), float(d.size[2]))
		if at.z > HALF and not model.ends_with("_veil"):  # (a black veil over a dark room is meant to cover it: note 276)
			# NOTHING STANDS IN FRONT OF WHERE A CLIMBER CAN BE (Parker 11-12): a foreground piece
			# (a snow fringe, a lip, a kerb) is made as a thin strip that misses the holds; its
			# stand-in would be its whole box in front of the climb. Until it lands it is not drawn.
			return null
		if at.z <= -10.0:
			# A FAR CARD (a shoulder, a far line, the glacier's far side) is a cut-out painted to its
			# outline; its stand-in would be its whole box, a flat wall over the sky and the given far
			# view (the Director, 11-14: the cableway's far line stood in as a 90 x 129 m tan wall
			# that caught the towers' shadows). Until it lands it is not drawn.
			return null
		var c := tone(a, str(d.get("tone", "rock2")))
		n = _standin(str(d.model), size, c)
		n.set_meta("standin", true)
	n.position = at
	n.set_meta("deco", str(d.model))  # (a rope that rings a bell finds it by this)
	n.rotation.z = deg_to_rad(float(d.get("rot", 0.0)))
	if d.has("turn"):
		# `turn`: degrees about the model's own up, for a model made facing away from the camera (a2's
		# aguas_hopper_back: every face and normal toward -z, so the front saw none of it: the Second Director, 11-20)
		n.rotation.y = deg_to_rad(float(d.turn))
	var s := float(d.get("scale", 1.0))
	# A landed model far from the size the author drew for (a mask asked for at 21 m,
	# modelled at 10) is scaled to it; within a quarter either way it is left as made.
	# (Not a stretched piece: its length is set below, its width and depth are its own: a6_dress 6e.)
	if not n.has_meta("standin") and d.has("size") and not bool(d.get("skin", false)) and not model in STRETCH:
		var box := _model_box(n)
		var want := Vector2(float(d.size[0]), float(d.size[1]))
		if box.size.x > 0.05 and box.size.y > 0.05:
			var wide := want.x > want.y * 2.0
			var ratio := (want.x / box.size.x) if wide else (want.y / box.size.y)
			if ratio > 1.3 or ratio < 0.75:
				s *= ratio
	n.scale = Vector3(-s if bool(d.get("flip", false)) else s, s, s)
	# A chain or a tether runs exactly from one end of its span to the other: stretched
	# along its length alone (one model, many spans).
	if model in STRETCH and not n.has_meta("standin") and d.has("size"):
		var tall := _model_box(n).size.y
		if tall > 0.05:
			n.scale.y = float(d.size[1]) / tall
	if d.has("follow"):
		# it moves with its mover; its own place, turn and length are its rest
		things.followers.append([n, d.follow, n.position, n.rotation.z, n.scale.y, str(a.id)])
	if PeakZones.STREAMER_POLES.has(model) and not n.has_meta("standin"):
		# ONE MOVING FLAG A POLE (note 302): the model's own frozen streamer is never drawn; the zones fly the moving one
		var own := n.find_child("streamer", true, false) as Node3D
		if own != null:
			own.visible = false
	if d.has("cut_below") and not n.has_meta("standin"):
		_cut_at(n, 1, float(d.cut_below))
	if d.has("cut_west") and not n.has_meta("standin"):
		_cut_at(n, 0, float(d.cut_west))
	if d.has("cut_east") and not n.has_meta("standin"):
		_cut_at(n, 0, float(d.cut_east), true)
	if d.has("skin_at"):
		n.set_meta("skin_at", Vector2(float(d.skin_at[0]), float(d.skin_at[1])))  # (which held piece wears it, when two share a place)
	if d.has("cut_notch") and not n.has_meta("standin"):
		_cut_notch(n, float(d.cut_notch[0]), float(d.cut_notch[1]))
	n.name = str(d.model)
	if d.has("glow") and not n.has_meta("standin"):
		_glow_cracks(n, d.glow)
	if d.has("tint") and not n.has_meta("standin"):
		# A PLACEMENT'S OWN TINT (`tint`: a colour the model's colours are multiplied by; Parker 12-02, a6's cool bosses:
		# one stone, each boss a hair cooler or warmer so all three read neutral in their own light)
		var tc := Color(str(d.tint))
		for g in n.find_children("*", "GeometryInstance3D", true, false):
			(g as GeometryInstance3D).set_instance_shader_parameter(&"tint", tc)
	if d.has("spin") and not n.has_meta("standin"):
		# A PART OF A MODEL THAT TURNS (`spin`: {node, rps}): about its own up, a whole turn every 1/rps s
		# (esclusa_drain's funnel under the whirlpool, MINE_PASS F-C11)
		var part: Node3D = n.find_child(str(d.spin.node), true, false) as Node3D
		if part != null:
			_spinners.append([part, float(d.spin.get("rps", 0.25)) * TAU])
	if model.contains("torch") and not n.has_meta("standin"):
		_light_torch(n)
	if at.z <= -10.0 and not n.has_meta("standin"):
		# A FAR CARD takes no sun shadow (12-03, a7 art pass: the scaffold, 11 m in front of a7's shoulder cards, cast
		# its posts on them, so they read see-through at 7.7): the cel shader's `shadow_free` drops the sun's shadow only.
		for g in n.find_children("*", "GeometryInstance3D", true, false):
			(g as GeometryInstance3D).set_instance_shader_parameter(&"shadow_free", 1.0)
	return n


## A MODEL CUT SHORT (`cut_below`, a height in the course's numbers): a model made to reach
## lower than its place now lets it (a2's pier and east wall, made down to the old mine's
## roof, hung 3.4 m into La Esclusa's lock) is cut level there, and the cut closed with a
## flat underside in the colour of its front edge. `cut_west` (an x) cuts a model off level
## at its west end the same way, closed with a flat end (the station tunnel's last bed slab,
## dsc_bed_d, made level to the old end of the line, cut where the moved line drops away).
## axis: 1 keeps what is at or above the height, 0 what is at or east of the x.
func _cut_at(n: Node3D, axis: int, cut: float, keep_below := false) -> void:
	var sgn := -1.0 if keep_below else 1.0  # (keep_below: keep the side under the cut, `cut_east`, 12-02)
	var found: Array = n.find_children("*", "MeshInstance3D", true, false)
	if n is MeshInstance3D:
		found.append(n)
	for mi: MeshInstance3D in found:
		if mi.mesh == null:
			continue
		var xf := Transform3D()
		var p: Node = mi
		while p != null and p != n:
			xf = (p as Node3D).transform * xf
			p = p.get_parent()
		xf = n.transform * xf  # (the deco's root stands in the area's own frame)
		var back := xf.affine_inverse()
		var out := ArrayMesh.new()
		var rim: Array = []  # [world point, uv] where the cut crosses
		for si in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(si)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var norms := PackedVector3Array()
			if arr[Mesh.ARRAY_NORMAL] != null:
				norms = arr[Mesh.ARRAY_NORMAL]
			var uvs := PackedVector2Array()
			if arr[Mesh.ARRAY_TEX_UV] != null:
				uvs = arr[Mesh.ARRAY_TEX_UV]
			var idx := PackedInt32Array()
			if arr[Mesh.ARRAY_INDEX] != null:
				idx = arr[Mesh.ARRAY_INDEX]
			if idx.is_empty():
				for i in verts.size():
					idx.append(i)
			var has_n := norms.size() == verts.size()
			var has_uv := uvs.size() == verts.size()
			var ov := PackedVector3Array()
			var on := PackedVector3Array()
			var ouv := PackedVector2Array()
			for t in range(0, idx.size() - 2, 3):
				var poly: Array = []  # [world, local normal, uv]
				for j in 3:
					var k := idx[t + j]
					poly.append([xf * verts[k], norms[k] if has_n else Vector3.BACK, uvs[k] if has_uv else Vector2.ZERO])
				var kept: Array = []
				for j in 3:
					var a: Array = poly[j]
					var b: Array = poly[(j + 1) % 3]
					var da := ((a[0] as Vector3)[axis] - cut) * sgn
					var db := ((b[0] as Vector3)[axis] - cut) * sgn
					if da >= 0.0:
						kept.append(a)
					if (da >= 0.0) != (db >= 0.0):
						var f := da / (da - db)
						var c := [(a[0] as Vector3).lerp(b[0], f), (a[1] as Vector3).lerp(b[1], f), (a[2] as Vector2).lerp(b[2], f)]
						kept.append(c)
						rim.append([c[0], c[2]])
				for j in range(1, kept.size() - 1):
					for e: Array in [kept[0], kept[j], kept[j + 1]]:
						ov.append(back * (e[0] as Vector3))
						on.append((e[1] as Vector3).normalized())
						ouv.append(e[2])
			if ov.is_empty():
				continue
			var na := []
			na.resize(Mesh.ARRAY_MAX)
			na[Mesh.ARRAY_VERTEX] = ov
			na[Mesh.ARRAY_NORMAL] = on
			na[Mesh.ARRAY_TEX_UV] = ouv
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, na)
			out.surface_set_material(out.get_surface_count() - 1, mi.mesh.surface_get_material(si))
		if rim.size() >= 3 and out.get_surface_count() > 0:
			# The underside (or the end): the cut's outline (its hull, seen from outside), both ways round.
			var other := 1 - axis  # (the plane's other axis beside z: x for a level cut, y for an end)
			var flat := PackedVector2Array()
			var cap_uv: Vector2 = rim[0][1]
			var front := -INF
			for r: Array in rim:
				var w: Vector3 = r[0]
				flat.append(Vector2(w[other], w.z))
				if w.z > front:
					front = w.z
					cap_uv = r[1]
			var hull := Geometry2D.convex_hull(flat)
			if hull.size() >= 4:
				var cv := PackedVector3Array()
				var cn := PackedVector3Array()
				var cu := PackedVector2Array()
				var out_n := (Vector3.DOWN if axis == 1 else Vector3.LEFT) * sgn
				var down := (xf.basis.transposed() * out_n).normalized()
				for j in range(1, hull.size() - 2):
					for tri: Array in [[0, j, j + 1], [0, j + 1, j]]:
						for h: int in tri:
							var q := Vector3(0.0, 0.0, hull[h].y)
							q[axis] = cut
							q[other] = hull[h].x
							cv.append(back * q)
							cn.append(down)
							cu.append(cap_uv)
				var ca := []
				ca.resize(Mesh.ARRAY_MAX)
				ca[Mesh.ARRAY_VERTEX] = cv
				ca[Mesh.ARRAY_NORMAL] = cn
				ca[Mesh.ARRAY_TEX_UV] = cu
				out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ca)
				out.surface_set_material(out.get_surface_count() - 1, out.surface_get_material(0))
		var keep_override := mi.material_override
		mi.mesh = out
		mi.material_override = keep_override


## A MODEL NOTCHED (`cut_notch`: [x, y]): its lower east corner, east of x and under y, cut away and the notch's two
## faces closed (an upright face at x, facing east; a level one at y, facing down). a2's aguas_borde_bed was made as a
## box to x -244 and filled the lock's roof (a1 solid 214, x -252 .. -244 under 89.4), which a2's own solid there no
## longer is: only its strip over the roof, 89.4 .. 90, is a2's (11-18).
func _cut_notch(n: Node3D, nx: float, ny: float) -> void:
	var found: Array = n.find_children("*", "MeshInstance3D", true, false)
	if n is MeshInstance3D:
		found.append(n)
	for mi: MeshInstance3D in found:
		if mi.mesh == null:
			continue
		var xf := Transform3D()
		var p: Node = mi
		while p != null and p != n:
			xf = (p as Node3D).transform * xf
			p = p.get_parent()
		xf = n.transform * xf
		var back := xf.affine_inverse()
		var out := ArrayMesh.new()
		var lo := Vector3(INF, INF, INF)
		var hi := Vector3(-INF, -INF, -INF)
		var edge_uv := Vector2.ZERO
		var edge_d := INF
		for si in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(si)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var norms := PackedVector3Array()
			if arr[Mesh.ARRAY_NORMAL] != null:
				norms = arr[Mesh.ARRAY_NORMAL]
			var uvs := PackedVector2Array()
			if arr[Mesh.ARRAY_TEX_UV] != null:
				uvs = arr[Mesh.ARRAY_TEX_UV]
			var idx := PackedInt32Array()
			if arr[Mesh.ARRAY_INDEX] != null:
				idx = arr[Mesh.ARRAY_INDEX]
			if idx.is_empty():
				for i in verts.size():
					idx.append(i)
			var has_n := norms.size() == verts.size()
			var has_uv := uvs.size() == verts.size()
			var ov := PackedVector3Array()
			var on := PackedVector3Array()
			var ouv := PackedVector2Array()
			for t in range(0, idx.size() - 2, 3):
				var tri: Array = []
				for j in 3:
					var k := idx[t + j]
					var w: Vector3 = xf * verts[k]
					tri.append([w, norms[k] if has_n else Vector3.BACK, uvs[k] if has_uv else Vector2.ZERO])
					lo = lo.min(w)
					hi = hi.max(w)
					var dd := Vector2(w.x - nx, w.y - ny).length() + absf(w.z - 1.2) * 0.1
					if has_uv and dd < edge_d:
						edge_d = dd
						edge_uv = uvs[k]
				var west := _clip_half(tri, 0, nx, false)
				var up := _clip_half(_clip_half(tri, 0, nx, true), 1, ny, true)
				for poly: Array in [west, up]:
					for j in range(1, poly.size() - 1):
						for e: Array in [poly[0], poly[j], poly[j + 1]]:
							ov.append(back * (e[0] as Vector3))
							on.append((e[1] as Vector3).normalized())
							ouv.append(e[2])
			if ov.is_empty():
				continue
			var na := []
			na.resize(Mesh.ARRAY_MAX)
			na[Mesh.ARRAY_VERTEX] = ov
			na[Mesh.ARRAY_NORMAL] = on
			na[Mesh.ARRAY_TEX_UV] = ouv
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, na)
			out.surface_set_material(out.get_surface_count() - 1, mi.mesh.surface_get_material(si))
		if out.get_surface_count() > 0 and hi.x > nx and lo.y < ny:
			# the notch's two faces, both ways round: upright at nx (y lo .. ny), level at ny (x nx .. hi)
			var cv := PackedVector3Array()
			var cn := PackedVector3Array()
			var cu := PackedVector2Array()
			var faces := [[Vector3(nx, lo.y, lo.z), Vector3(nx, ny, lo.z), Vector3(nx, ny, hi.z), Vector3(nx, lo.y, hi.z), Vector3.RIGHT],
				[Vector3(nx, ny, lo.z), Vector3(hi.x, ny, lo.z), Vector3(hi.x, ny, hi.z), Vector3(nx, ny, hi.z), Vector3.DOWN]]
			for f: Array in faces:
				var nrm := (xf.basis.transposed() * (f[4] as Vector3)).normalized()
				for tri: Array in [[0, 1, 2], [0, 2, 3], [0, 2, 1], [0, 3, 2]]:
					for h: int in tri:
						cv.append(back * (f[h] as Vector3))
						cn.append(nrm)
						cu.append(edge_uv)
			var ca := []
			ca.resize(Mesh.ARRAY_MAX)
			ca[Mesh.ARRAY_VERTEX] = cv
			ca[Mesh.ARRAY_NORMAL] = cn
			ca[Mesh.ARRAY_TEX_UV] = cu
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ca)
			out.surface_set_material(out.get_surface_count() - 1, out.surface_get_material(0))
		var keep_override := mi.material_override
		mi.mesh = out
		mi.material_override = keep_override


## A polygon of [world point, normal, uv] clipped to one side of a plane on `axis` at `cut` (keep_high: the side over it).
static func _clip_half(poly: Array, axis: int, cut: float, keep_high: bool) -> Array:
	var out: Array = []
	var sgn := 1.0 if keep_high else -1.0
	for j in poly.size():
		var a: Array = poly[j]
		var b: Array = poly[(j + 1) % poly.size()]
		var da := ((a[0] as Vector3)[axis] - cut) * sgn
		var db := ((b[0] as Vector3)[axis] - cut) * sgn
		if da >= 0.0:
			out.append(a)
		if (da >= 0.0) != (db >= 0.0):
			var f := da / (da - db)
			out.append([(a[0] as Vector3).lerp(b[0], f), (a[1] as Vector3).lerp(b[1], f), (a[2] as Vector2).lerp(b[2], f)])
	return out


## A TORCH BURNS with Golemheim's 3D metaball fire (Parker 11-12: "for torches and fires,
## we can use the 3d metaball fire we use in golemheim"): the flame alone, sized to the
## torch's head. The course's own light is the torch's glow, so the fire's is off.
const FIRE := preload("res://scenes/effects/flame_metaball_3d.tscn")


func _light_torch(torch: Node3D) -> void:
	var box := _model_box(torch)
	for old in torch.find_children("*lame*", "MeshInstance3D", true, false):
		(old as Node3D).visible = false  # (a modelled flame steps aside for the real one)
	var fire: Node3D = FIRE.instantiate()
	fire.set("light_energy", 0.0)
	fire.set("flicker", 0.0)
	var wide := clampf(maxf(box.size.x, box.size.z), 0.25, 1.2)
	fire.scale = Vector3.ONE * (wide / 2.8) * 2.8
	fire.position = Vector3(box.get_center().x, box.end.y - box.size.y * 0.42, box.get_center().z)  # (over the modelled flame)
	torch.add_child(fire)
	var glow := fire.get_node_or_null("Glow") as OmniLight3D
	if glow != null:
		glow.visible = false


static func _model_box(root: Node3D) -> AABB:
	var box := AABB()
	var first := true
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		var xf := Transform3D()
		var node: Node = m
		while node != null and node != root:
			xf = (node as Node3D).transform * xf
			node = node.get_parent()
		var b := xf * m.get_aabb()
		box = b if first else box.merge(b)
		first = false
	return box


## Until a prop's model lands: the common ones drawn simply but as themselves, the rest
## as a flat cardboard cut-out in a quiet tone (never a loud box).
func _standin(model: String, size: Vector3, c: Color) -> Node3D:
	var n := Node3D.new()
	if model.begins_with("papel"):
		var torn := model.contains("tatter")
		var flags := LuchaKit.bunting(Vector3(-size.x * 0.5, size.y, 0), Vector3(size.x * 0.5, size.y, 0), int(size.x / (0.9 if torn else 0.6)), 0.35)
		if torn:
			var i := 0
			for f in flags.get_children():
				i += 1
				if i % 3 == 0:
					(f as Node3D).visible = false
		n.add_child(flags)
		return n
	if model.begins_with("lantern") or model.begins_with("torch"):
		var body := LuchaKit.box(Vector3(0.22, 0.3, 0.22), Color("#F2D27A"), Vector3(0, 0.25, 0))
		n.add_child(body)
		n.add_child(LuchaKit.box(Vector3(0.3, 0.07, 0.3), Color("#6A4A2A"), Vector3(0, 0.44, 0)))
		n.add_child(LuchaKit.box(Vector3(0.3, 0.08, 0.3), Color("#6A4A2A"), Vector3(0, 0.06, 0)))
		return n
	if model.begins_with("sign"):
		n.add_child(LuchaKit.box(Vector3(0.12, size.y, 0.1), Color("#8A6A45"), Vector3(0, size.y * 0.5, 0)))
		n.add_child(LuchaKit.box(Vector3(size.x, size.x * 0.7, 0.08), Color("#E9DCC0"), Vector3(0, size.y - size.x * 0.35, 0.06)))
		n.add_child(LuchaKit.box(Vector3(size.x * 0.4, size.x * 0.34, 0.03), Color("#3A2A20") if model.contains("skull") else Color("#D8262E"), Vector3(0, size.y - size.x * 0.35, 0.12)))
		return n
	var quiet := c if model.ends_with("_veil") else c.lerp(Color(0.5, 0.47, 0.43), 0.45)  # (a veil stays its own black: note 276)
	var card := LuchaKit.box(Vector3(size.x, size.y, minf(size.z, 0.12)), quiet, Vector3(0, size.y * 0.5, 0))
	card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(card)
	return n


# ================================================================ the run

## A climb begins (or picks up where it was left). Returns where the climber's feet go.
var _asleep := false  # left: the areas that were moving are held still (leave)


func begin() -> Vector2:
	active = true
	if _asleep:
		_asleep = false
		for id in _area_active:
			if bool(_area_active[id]):
				things.set_area_active(str(id), true)
	# (the code review, 12-17: `finished` is kept from the save now. Cleared here, a climb saved with a hand on the summit
	# bell rang the summit again, card, confetti and tally, on every Continue. reset_run() clears it.)
	visible = true
	_falling = false
	_high_y = -INF
	audio.begin()
	var feet := v2(areas[0].entry) if not areas.is_empty() else Vector2.ZERO
	for a in areas:
		if str(a.id) == "a0":
			feet = v2(a.entry)
	return world_of(feet)


func leave() -> void:
	if not active:
		return
	save_now()
	active = false
	if ceremony != null:
		ceremony.end()  # (left from the pause menu, its lights and close camera stayed for the next climb)
	audio.end()
	zones.leave()
	player = null
	things.sleep_all()
	# NOTHING MOVES ON A MOUNTAIN NOBODY IS ON (the code review, 12-30): the ropes, chains and loose boards of the areas he left
	# from went on being simulated under the menus and every match after. begin() wakes them.
	for id in _area_active:
		if bool(_area_active[id]):
			things.set_area_active(str(id), false)
	_asleep = true


## The climber is in the world: put it where it was saved, pose and all.
func on_player(c: Climber, fresh: bool) -> void:
	player = c
	things.on_player(c)
	if not fresh and saved_pose.size() == c.pose().size() and clock > saved_clock:
		# Continued without closing the game: the moving pieces go back to where they were when that pose was taken, as
		# they do after a restart (one could be standing in him, or gone from under him).
		var by := clock - saved_clock
		clock = saved_clock
		things.clock_back(by)
		zones.clock_back(by)
	if finished and podium_belt() != null:
		podium_belt().visible = false  # (he has it: after a restart it stood on the podium again)
	_firm_pose = PackedFloat32Array()
	if not fresh and saved_pose.size() == c.pose().size():
		c.apply_pose(saved_pose)
		_firm_pose = saved_pose
	_high_y = player_at().y
	_tick_weights(0.0, true)


func tick(delta: float) -> void:
	if not active or meta.is_empty():
		return
	clock += delta
	if not is_instance_valid(player) or player.removed:
		player = null  # (a freed climber is not null by itself)
	var p := player_at()
	for a in areas:
		var on: bool = player == null or rect_has(a.region, p, ACTIVE_PAD) or str(a.id) == "st"
		if on != bool(_area_active[a.id]):
			_area_active[a.id] = on
			things.set_area_active(str(a.id), on)
			(_roots[a.id] as Node3D).visible = on
	things.tick(delta)
	zones.tick(delta)
	if player == null:
		return
	if not finished and not spawn_warming:
		time_s += delta
	_tick_fall(delta, p)
	_tick_softlock(delta)
	_tick_respects(p)
	if not _oasis_found and rect_has(OASIS, p):
		_oasis_found = true
		found.emit("oasis")
	_save_t -= delta
	if _save_t <= 0.0:
		_save_t = SAVE_EVERY_S
		if player.touches_solid() and player.linear_speed() < 1.5 and not player.sinking:
			_firm_pose = player.pose()
			# (the code review, 12-17: standing still wrote the save file to disk every 2 s, inside the tick. Now it is
			# written when the body has moved, and every fifth time anyway for the clock; leaving saves too.)
			var moved := saved_pose.size() < 2 or _firm_pose.size() != saved_pose.size() \
					or Vector2(_firm_pose[0] - saved_pose[0], _firm_pose[1] - saved_pose[1]).length() > 0.25
			if not things.on_ride():
				saved_pose = _firm_pose
				saved_clock = clock
			_save_skips = 0 if moved else _save_skips + 1
			if moved or _save_skips >= 5:
				_save_skips = 0
				_save()
	if p.y > best_m:
		best_m = p.y
		if int(best_m / 100.0) > _milestone:
			_milestone = int(best_m / 100.0)
			milestone.emit(_milestone * 100)
			audio.play("new_best_chime", Vector2.INF, 2.0)


var _spinners: Array = []  # [node, rad a second]: the decos' turning parts


func frame(delta: float, cam: Camera3D) -> void:
	if not active:
		return
	player_at()  # (sets near_p for this frame)
	if player != null and not _undressed.is_empty():
		_dress_some(near_p)
	for row: Array in _spinners:
		if is_instance_valid(row[0]):
			(row[0] as Node3D).rotate_y(float(row[1]) * delta)
	_tick_weights(delta, false)
	audio.frame(delta, weights, _fall_speed(), _drop_under())
	things.frame(delta)
	zones.frame(delta, cam)
	if backdrop != null:
		backdrop.tick(delta, cam)
	# The lanterns near the climber burn; the rest are off. THEY FADE, AND THEIR CAST LIGHT
	# BARELY FLICKERS (Parker 11-12, the mill race: "this area is pulsing and flashing weird,
	# lighting glitch"). A lantern crossing the 34 m line used to snap on or off in one
	# frame, and its light swung between 72% and 100% several times a second: the toon
	# shading cuts light into hard bands, so on a flat floor that was a hard patch growing
	# and shrinking. Now it fades over half a second and swings 5%. (The lively flicker is
	# the flame's own, which is where the eye looks for it.)
	var p := player_at()
	# (12-16: only the lanterns near are walked each frame, looked for again every few metres: the mountain has over 500)
	if _lights_n != _lights.size() or not _lights_from.is_finite() or _lights_from.distance_to(p) > LIGHT_STEP:
		_lights_n = _lights.size()
		_lights_from = p
		_lights_near = _lights.filter(func(r: Array) -> bool:
			var at: Vector3 = (r[0] as Node3D).position
			return float(r[5]) > 0.0 or Vector2(at.x, at.y).distance_to(p) < LIGHT_REACH + LIGHT_STEP)
	for row: Array in _lights_near:
		var o: OmniLight3D = row[0]
		var near := Vector2(o.position.x, o.position.y).distance_to(p) < LIGHT_REACH
		row[5] = move_toward(float(row[5]), 1.0 if near else 0.0, delta / LIGHT_FADE_S)
		o.visible = float(row[5]) > 0.001
		if o.visible:
			var swing := 1.0
			if bool(row[2]):
				swing = 1.0 - LIGHT_FLICKER + LIGHT_FLICKER * sin(clock * 9.0 + float(row[4])) * sin(clock * 5.3 + float(row[4]) * 2.0)
			if row.size() > 6 and not (row[6] as Dictionary).is_empty():
				swing *= light_pulse(row[6], clock)
			var e := float(row[1]) * swing * float(row[5])
			if not is_equal_approx(o.light_energy, e):
				o.light_energy = e
	if player != null:
		# THE CLIMBER'S OWN LAMP IS STEADY (Parker 11-12, the crystal cave: "the floor in here
		# spazes out"; and it was the light under the mill race too). It rode 0.6 m over the
		# climber's middle, frame by frame, 2.2 m out from the wall. A crawling or swimming
		# body's middle wobbles, so a hard-edged warm patch jittered on whatever floor was a
		# metre under it. Now it follows smoothly, stands well out toward the camera (floors
		# and beds, which face up, catch little of it; what faces you catches it broadly), and
		# takes half its colour from the cave it is in.
		var inside := inside_now()
		var want := Vector2(p.x, p.y + LAMP_UP)
		if not _lamp_at.is_finite() or _lamp_at.distance_to(want) > 8.0:
			_lamp_at = want  # (a warp, a rescue, the first frame)
		_lamp_at = _lamp_at.lerp(want, 1.0 - exp(-delta * LAMP_FOLLOW))
		_lamp.position = Vector3(_lamp_at.x, _lamp_at.y, LAMP_OUT)
		_lamp.light_energy = LAMP_ENERGY * inside
		var cave := Color(0, 0, 0)
		var total := 0.0
		for a in areas:
			var w: float = float(weights.get(str(a.id), 0.0))
			if w > 0.0005:
				cave += Color(str(palette_of(a).amb)) * w
				total += w
		if total > 0.0:
			_lamp.light_color = Color("#FFD9A0").lerp((cave / total).lightened(0.55), 0.5)


## A LIGHT THAT PULSES (E6, the never-built rows of 12-09: a5.2 "the jade eyes dimming and brightening slowly", a10.7
## "the far cloud flickering pale now and then", a10.3 "the frozen climber's mask lit white" at each strike). Its
## energy is its own times this: from `lo` to `hi` and back over `per` s, `ph` s into it (a slow breath); or, with
## `on` s, at `hi` for `on` s of every `per` from `ph` (eased in and out over a tenth of a second) and `lo` between
## (a flash on a strike's clock: give it the strike's period and phase plus its warn).
static func light_pulse(pu: Dictionary, t: float) -> float:
	var per := maxf(0.1, float(pu.get("per", 4.0)))
	var lo := float(pu.get("lo", 0.4))
	var hi := float(pu.get("hi", 1.0))
	var u := fposmod(t - float(pu.get("ph", 0.0)), per)
	var on := float(pu.get("on", 0.0))
	if on > 0.0:
		var edge := minf(0.1, on * 0.5)
		var k := clampf(minf(u / edge, (on - u) / edge), 0.0, 1.0) if u < on else 0.0
		return lerpf(lo, hi, k)
	return lerpf(lo, hi, 0.5 - 0.5 * cos(TAU * u / per))


func _fall_speed() -> float:
	if player == null or player.is_attached():
		return 0.0
	var chest: RigidBody3D = player.bodies.get("chest")
	return maxf(0.0, -chest.linear_velocity.y) if chest != null else 0.0


func _drop_under() -> float:
	return 0.0


# ---------------------------------------------------------------- falls, the softlock net, the bounds

## True while `fell` tells of a ride into water: its metres are shown, nothing is counted.
var fell_ride := false


func _tick_fall(_delta: float, p: Vector2) -> void:
	var holding := player.touches_solid()
	# THE GREAT FALLS' SPLASH (note 241, Parker 12-05: "if you drop down the main waterfall, it does not give you a fall distance
	# when you hit the water. Fix that"): a ride that ends in the water tells how far it was. It still isn't a fall: nothing counted.
	if _riding and _falling and not holding and zones.in_water(player):
		var ride := _high_y - p.y
		_falling = false
		_high_y = p.y
		if ride >= FALL_COUNT_M:
			fell_ride = true
			fell.emit(ride)
			fell_ride = false
	elif holding or player.support_extra:
		if _falling:
			var drop := _high_y - p.y
			_falling = false
			if drop >= FALL_COUNT_M and not _riding:
				falls += 1
				fell.emit(drop)
				audio.landed(drop)
		_high_y = p.y
		_yelled = false
		_riding = false
	else:
		_high_y = maxf(_high_y, p.y)
		if zones.in_ride(p):
			_riding = true  # (THE RIDE: the spring's drop and its slide are the reward, not a fall)
		if _high_y - p.y > 3.0:
			_falling = true
		if _high_y - p.y > FALL_COUNT_M and not _yelled and not _riding:
			_yelled = true
			Sound.play("fall", -4.0)


## A climber lying on slick with nothing to hold can't move at all (limbs only work
## while something grips). After a few still seconds it may scramble: a weak pull that
## drags it along the ground, never lifts it.
func _tick_softlock(delta: float) -> void:
	if zones.in_water(player):
		_still_t = 0.0
		return
	if player.touches_solid() or player.linear_speed() > 0.35:
		_still_t = 0.0
		if player.scramble and player.touches_solid():
			player.scramble = false
		return
	_still_t += delta
	if _still_t > 3.5 and not player.scramble:
		player.scramble = true


## Outside the world (a bug, never a design): back to the last firm hold.
func out_of_world(world_p: Vector2) -> bool:
	var p := local_of(world_p)
	return p.y < -60.0 or p.y > 1090.0 or p.x < -520.0 or p.x > 30.0  # (the summit v2 reaches 1069 m and x -504: note 148)


func rescue() -> void:
	if player == null:
		return
	if _firm_pose.size() == player.pose().size():
		player.release_all()
		player.apply_pose(_firm_pose)
		for b: RigidBody3D in player.bodies.values():
			b.linear_velocity = Vector3.ZERO
			b.angular_velocity = Vector3.ZERO


# ---------------------------------------------------------------- where am I: areas, looks, the camera

func _tick_weights(delta: float, snap: bool) -> void:
	var p := player_at()
	var raw := {}
	var total := 0.0
	var best := ""
	var best_w := 0.0
	for a in areas:
		if str(a.id) == "st":
			continue
		var r: Array = a.region
		var dx := maxf(maxf(float(r[0]) - p.x, p.x - float(r[2])), 0.0)
		var dy := maxf(maxf(float(r[1]) - p.y, p.y - float(r[3])), 0.0)
		var w := clampf(1.0 - Vector2(dx, dy).length() / BLEND_M, 0.0, 1.0)
		if w > 0.0:
			raw[a.id] = w
			total += w
			if w > best_w or (w == best_w and best == ""):
				best_w = w
				best = str(a.id)
	if total <= 0.0:
		# Between areas (a long fall down the well or the throat): the nearest by height.
		var near := ""
		var near_d := INF
		for a in areas:
			if str(a.id) == "st":
				continue
			var r: Array = a.region
			var d := absf(clampf(p.y, float(r[1]), float(r[3])) - p.y) + absf(clampf(p.x, float(r[0]), float(r[2])) - p.x) * 0.3
			if d < near_d:
				near_d = d
				near = str(a.id)
		raw[near] = 1.0
		total = 1.0
		best = near
	var k := 1.0 if snap else 1.0 - exp(-delta * 1.6)
	for a in areas:
		var id := str(a.id)
		if id == "st":
			continue
		var want: float = float(raw.get(id, 0.0)) / total
		weights[id] = lerpf(float(weights.get(id, 0.0)), want, k)
	# The area you're in is the one whose region holds you (a deeper one wins a tie).
	var inside_id := ""
	for a in areas:
		if str(a.id) != "st" and rect_has(a.region, p):
			inside_id = str(a.id)
	if inside_id == "":
		inside_id = best
	if inside_id != area_now and inside_id != "":
		area_now = inside_id
		if not snap:
			var n := 0
			for i in areas.size():
				if str(areas[i].id) == inside_id:
					area_entered.emit(inside_id, str(areas[i].name), int(inside_id.substr(1)))
					n = i


## The look right now: {sky, amb, sun, inside}, blended by the areas you're in or near.
func look() -> Dictionary:
	var sky := Color(0, 0, 0)
	var amb := Color(0, 0, 0)
	var sun := 0.0
	var inside := 0.0
	var total := 0.0
	for a in areas:
		var w: float = float(weights.get(str(a.id), 0.0))
		if w <= 0.0005:
			continue
		var pal: Dictionary = palette_of(a)
		sky += Color(str(pal.sky)) * w
		amb += Color(str(pal.amb)) * w
		sun += float(pal.sun) * w
		inside += float(pal.inside) * w
		total += w
	if total <= 0.0:
		return {"sky": Color("#8FD0FF"), "amb": Color(0.85, 0.85, 0.85), "sun": 1.25, "inside": 0.0}
	var dark: float = zones.darkness(player_at())
	var flash: float = zones.flash
	sky /= total
	amb /= total
	sun /= total
	inside /= total
	# OUT ON THE MOUNTAIN'S FACE the daylight is the desert's at the foot and the cliffs' by El Balcon, whatever cave is near.
	var open: float = zones.open_at(player_at())
	if open > 0.0:
		var high := clampf(player_at().y / 578.0, 0.0, 1.0)
		sky = sky.lerp(Color("#8FD0FF").lerp(Color("#58A8F0"), high), open)
		amb = amb.lerp(Color("#D9D7DA").lerp(Color("#D5DCE6"), high), open)
		sun = lerpf(sun, 1.27, open)
		inside = lerpf(inside, 0.0, open)
	var out := {"sky": sky, "amb": amb, "sun": sun, "inside": maxf(inside, dark)}
	out.sun = lerpf(float(out.sun), 0.12, dark) + flash * 0.9  # (a flash lights the scene: it must not white it out)
	out.amb = (out.amb as Color).lerp(Color(0.05, 0.05, 0.07), dark * 0.8) + Color(1, 1, 1) * flash * 0.25
	out.sky = (out.sky as Color).lerp(Color(0.02, 0.02, 0.03), dark * 0.9) + Color(1, 1, 1) * flash * 0.3
	return out


func inside_now() -> float:
	var inside := 0.0
	var total := 0.0
	for a in areas:
		var w: float = float(weights.get(str(a.id), 0.0))
		inside += float(palette_of(a).inside) * w
		total += w
	return maxf(inside / maxf(total, 0.001) * (1.0 - zones.open_at(player_at())), zones.darkness(player_at()))


## The camera's frame at the climber: [half height, bias, is it a zone an author drew].
## THE FIRST ACHIEVEMENT (playtest note 54; Parker 11-13: "make an achievement at this alter
## where if you fart, you get an achievement called "pay your respects""; settled: both
## altars count, and F is the keyboard's fart). The game had none: `achievements` is the
## list the Peak's save keeps ({id: true}), `award` earns one once and for good and tells
## the HUD (`achieved`). Steam takes them when the game has its own Steam app.
const ACHIEVEMENTS := {"pay_your_respects": "Pay Your Respects", "start_the_party": "Start the Party"}
const RESPECTS_NEAR := 2.5  # m from an altar's middle
var achievements := {}
var _fart_was := false


func award(id: String) -> void:
	if achievements.has(id) or not ACHIEVEMENTS.has(id):
		return
	achievements[id] = true
	achieved.emit(id, str(ACHIEVEMENTS[id]))
	_save_achievement()


## Earned achievements are kept even on a warped run (a warp keeps the climb's own save
## untouched, not this).
func _save_achievement() -> void:
	var cf := ConfigFile.new()
	if cf.load(SAVE_PATH) != OK and FileAccess.file_exists(SAVE_PATH):
		return  # (there but not readable just now: writing would leave the achievement and lose the climb)
	cf.set_value("peak", "achievements", achievements)
	SavePaths.write(cf, SAVE_PATH)


func _tick_respects(p: Vector2) -> void:
	var slot := player.local_slot
	var farting := slot >= 0 and Players.fart_held(slot)
	var pressed := farting and not _fart_was
	_fart_was = farting
	if not pressed:
		return
	# SOMETHING TO FART AT (note 231, Parker 12-05: "Put an angry looking bug in the background that starts dancing
	# happily if you fart at it. Make the achievement called "Start the party""): a deco with `fart`: {"award": id,
	# "near": m} answers a fart within `near` of it: it is marked dancing (its follower how "dance") and the award is won.
	for a in areas:
		if not rect_has(a.region, p, 6.0):
			continue
		for d in a.get("decos", []):
			if not d.has("fart"):
				continue
			var fd: Dictionary = d.fart
			var fmid := Vector2(float(d.at[0]), float(d.at[1]))
			if fmid.distance_to(p) <= float(fd.get("near", 4.0)):
				d["dancing"] = true
				if d.has("follow"):
					(d.follow as Dictionary)["_dancing"] = true  # (its follower dances from now on)
				zones.burst(fmid + Vector2(0, 0.6), "gold_puff", 1.2)
				audio.play("mushroom_boing", fmid, 0.0, 1.4)
				award(str(fd.get("award", "")))
	if achievements.has("pay_your_respects"):
		return
	for a in areas:
		if not rect_has(a.region, p, 4.0):
			continue
		for d in a.get("decos", []):
			if str(d.get("model", "")) == "altar":
				var mid := Vector2(float(d.at[0]), float(d.at[1]) + float((d.get("size", [0, 1.0]) as Array)[1]) * 0.5)
				if mid.distance_to(p) <= RESPECTS_NEAR + float((d.get("size", [1.0]) as Array)[0]) * 0.5:
					award("pay_your_respects")
					zones.burst(mid + Vector2(0, 0.6), "steam", 1.0)  # (the altar's bowl answers with a puff)
					return


## A jolt of the camera (m), set by a hard landing (the cart's hop); main.gd shakes the view
## by it and lets it die away. cam_kick_dir: which way the jolt throws the view (down for a
## landing; the cart's way at the end of the line's slam). main.gd puts it back to down once
## the jolt has died.
var cam_kick := 0.0
var cam_kick_dir := Vector2(0.0, -1.0)


## THE NINE LONG JUMPS (playtest note 7): the written flings whose landing is out of the
## close camera's view from the launch (the view is 11 m tall, main.gd's
## PEAK_CAM_HALF_MAX, and as wide as the screen). Near one of their launches, the HUD shows
## a tool tip naming the zoom bind. Found from the course's own moves, once.
var _long_jumps: Array = []  # [launch, landing]
var _long_jumps_done := false
## The six challenges the nine were counted in (WORK_LOG, the first batch: 3.5, 7.8, 9.6,
## 10.6, 11.2, 11.4), so a fling elsewhere that happens to be long (5.5's) is not one.
const LONG_JUMP_CHALLENGES := ["3.5", "7.8", "9.6", "10.6", "11.2", "11.4"]


func long_jump_near(p: Vector2, r := 3.0, half_h := 5.5, aspect := 16.0 / 9.0) -> bool:
	if not _long_jumps_done:
		_long_jumps_done = true
		for c in challenges:
			if not LONG_JUMP_CHALLENGES.has(str(c.id)):
				continue
			for mv in c.get("moves", []):
				if str(mv[0]) != "fling":
					continue
				var a := v2(mv[1])
				var b := v2(mv[2])
				if absf(b.y - a.y) > half_h * 0.9 or absf(b.x - a.x) > half_h * aspect * 0.9:
					_long_jumps.append([a, b])
	for lj in _long_jumps:
		if (lj[0] as Vector2).distance_to(p) < r:
			return true
	return false


func long_jump_count() -> int:
	long_jump_near(Vector2.INF)
	return _long_jumps.size()


func cam_frame() -> Array:
	var p := player_at()
	var half := 4.2
	var bias := Vector2.ZERO
	var close := 0.0  # (the most this spot's close camera may show, if its author says: 0 = the game's own cap)
	var best_area := INF
	for a in areas:
		if not rect_has(a.region, p, 30.0):
			continue
		for c in a.get("cams", []):
			var r: Array = c.rect
			if rect_has(r, p):
				var size := (float(r[2]) - float(r[0])) * (float(r[3]) - float(r[1]))
				if size < best_area:  # the smallest zone you're in wins
					best_area = size
					half = float(c.half_h)
					bias = v2(c.bias)
					close = float(c.get("close", 0.0))
	return [half, bias, best_area < INF, close]


# ---------------------------------------------------------------- the ending

func finish() -> void:
	if finished:
		return
	finished = true
	summits += 1
	if best_time_s <= 0.0 or time_s < best_time_s:
		best_time_s = time_s
	audio.finale()
	_save()
	Wardrobe.unlocks.reload()  # (the belt is his now)
	# THE BELT CEREMONY (note 101): it starts first, so whoever hears `summit` can wait for its `done` before the card.
	if player != null and DisplayServer.get_name() != "headless":
		var b := podium_belt()
		ceremony = PeakCeremony.new()
		ceremony.begin(self, local_of(Vector2(b.global_position.x, b.global_position.y)) if b != null else local_of(Climber.pos2(player.bodies["pelvis"])), b)
	summit.emit(time_s, falls, best_time_s)


var ceremony: PeakCeremony = null


## The belt standing on first place (11.10's deco: the highest one, there is another lower down), or null.
func podium_belt() -> Node3D:
	var top: Node3D = null
	for n in find_children("*", "Node3D", true, false):
		if str(n.get_meta("deco", "")) == "champion_belt" and (top == null or n.global_position.y > top.global_position.y):
			top = n
	return top


## Start the whole climb again from the trailhead (after a summit, or by choice).
## The frogs' baths (11.11), off the summit's side: their pool and its bank.
const OASIS := [-441.0, 1004.6, -418.0, 1020.0]
var _oasis_found := false


func reset_run() -> void:
	saved_pose = PackedFloat32Array()
	_firm_pose = PackedFloat32Array()
	time_s = 0.0
	falls = 0
	finished = false
	if ceremony != null:
		ceremony.end()
	PeakCeremony.belt_back(self)
	_save()


# ---------------------------------------------------------------- the warp keys (dev)

## Put the climber at a challenge's start. id "" steps by `step`.
func warp(id: String, step := 0) -> String:
	if not Net.tools_allowed(): return ""
	if challenges.is_empty() or player == null:
		return ""
	if id != "":
		for i in challenges.size():
			if str(challenges[i].id) == id:
				_warp_i = i
	else:
		_warp_i = posmod(_warp_i + step, challenges.size())
	var c: Dictionary = challenges[_warp_i]
	var feet := world_of(v2(c.anchor)) + Vector2(0, 0.05)
	player.release_all()
	# Standing, as built: never the pose it had (a body heaped by the vents stayed heaped through every
	# warp after, the a6 frames 12-02).
	player.apply_pose(player.standing_pose(feet))
	for b: RigidBody3D in player.bodies.values():
		b.linear_velocity = Vector3.ZERO
		b.angular_velocity = Vector3.ZERO
	_high_y = player_at().y
	_falling = false
	return "%s %s" % [c.id, c.name]


# ---------------------------------------------------------------- save

func save_now() -> void:
	if player != null and is_instance_valid(player) and player.touches_solid() and not things.on_ride():
		saved_pose = player.pose()
		saved_clock = clock
	_save()


func _save() -> void:
	if dev_warp:
		return  # a warped run never overwrites the real climb
	var cf := ConfigFile.new()
	cf.set_value("peak", "pose", saved_pose)
	cf.set_value("peak", "clock", saved_clock if saved_pose.size() > 0 else clock)
	cf.set_value("peak", "time", time_s)
	cf.set_value("peak", "falls", falls)
	cf.set_value("peak", "finished", finished)
	cf.set_value("peak", "best_m", best_m)
	cf.set_value("peak", "summits", summits)
	cf.set_value("peak", "best_time", best_time_s)
	cf.set_value("peak", "achievements", achievements)
	SavePaths.write(cf, SAVE_PATH)


func _load() -> void:
	var cf := ConfigFile.new()
	if cf.load(SAVE_PATH) != OK:
		return
	saved_pose = cf.get_value("peak", "pose", PackedFloat32Array())
	clock = float(cf.get_value("peak", "clock", 0.0))
	saved_clock = clock
	time_s = float(cf.get_value("peak", "time", 0.0))
	falls = int(cf.get_value("peak", "falls", 0))
	finished = bool(cf.get_value("peak", "finished", false))
	best_m = float(cf.get_value("peak", "best_m", 0.0))
	summits = int(cf.get_value("peak", "summits", 0))
	best_time_s = float(cf.get_value("peak", "best_time", 0.0))
	achievements = cf.get_value("peak", "achievements", {})
	_milestone = int(best_m / 100.0)


static func has_save() -> bool:
	var cf := ConfigFile.new()
	if cf.load(SAVE_PATH) != OK:
		return false
	return (cf.get_value("peak", "pose", PackedFloat32Array()) as PackedFloat32Array).size() > 0


static func summited() -> bool:
	var cf := ConfigFile.new()
	return cf.load(SAVE_PATH) == OK and int(cf.get_value("peak", "summits", 0)) > 0


## THE MELT GLOWS (12-02 solo test, Parker of a6's slag pan: "add some glowing red pulsing in the cracks so it looks
## hotter"): a deco's `glow` {"cols": [the model's colours that glow], "color", "period", "lo", "hi"} lays a thin
## additive red skin over just those faces (found by their atlas colour), pulsing in a wave along the pan. The crust's
## plates still cover it: it shows only in the cracks and pools.
static var _atlas_img: Image = null
const GLOW_SHADER := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec4 glow : source_color = vec4(1.0, 0.18, 0.06, 1.0);
uniform float period = 2.4;
uniform float lo = 0.25;
uniform float hi = 0.9;
varying float wx;
void vertex() { wx = (MODEL_MATRIX * vec4(VERTEX, 1.0)).x; }
void fragment() {
	float t = 0.5 + 0.5 * sin(TIME * 6.2832 / period - wx * 0.8);
	ALBEDO = glow.rgb * mix(lo, hi, t * t);
}
"""


func _glow_cracks(n: Node3D, g: Dictionary) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if _atlas_img == null:
		_atlas_img = CelPass.ATLAS.get_image()
		if _atlas_img.is_compressed():
			_atlas_img.decompress()
		_atlas_img.convert(Image.FORMAT_RGB8)
	var w := _atlas_img.get_width()
	var h := _atlas_img.get_height()
	var cols: Array = []
	for c in g.get("cols", []):
		cols.append(Color(str(c)))
	var mat := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = GLOW_SHADER
	mat.shader = sh
	mat.set_shader_parameter("glow", Color(str(g.get("color", "#FF2E10"))))
	mat.set_shader_parameter("period", float(g.get("period", 2.4)))
	mat.set_shader_parameter("lo", float(g.get("lo", 0.25)))
	mat.set_shader_parameter("hi", float(g.get("hi", 0.9)))
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null:
			continue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var any := false
		for si in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(si)
			var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var ns: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if arr[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
			var uvs: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] if arr[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
			if uvs.is_empty():
				continue
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var count := idx.size() if not idx.is_empty() else vs.size()
			for t in range(0, count - 2, 3):
				var i0 := idx[t] if not idx.is_empty() else t
				var uv := uvs[i0]
				var c := _atlas_img.get_pixel(clampi(int(uv.x * w), 0, w - 1), clampi(int(uv.y * h), 0, h - 1))
				var hit := false
				for want: Color in cols:
					if absf(c.r - want.r) < 0.03 and absf(c.g - want.g) < 0.03 and absf(c.b - want.b) < 0.03:
						hit = true
						break
				if not hit:
					continue
				for k in 3:
					var vi := idx[t + k] if not idx.is_empty() else t + k
					var nn := ns[vi] if vi < ns.size() else Vector3.UP
					st.add_vertex(vs[vi] + nn * 0.004)
				any = true
		if not any:
			continue
		var gm := MeshInstance3D.new()
		gm.name = "Glow"
		gm.mesh = st.commit()
		gm.material_override = mat
		gm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.add_child(gm)

