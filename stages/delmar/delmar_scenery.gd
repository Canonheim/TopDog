class_name DelMarScenery
extends Node3D
## DEL MAR'S SCENERY (the TD Environment Maker, 2026-11-10): everything seen and never
## touched, built from the approved district plan (Top Dog Kit\docs\del_mar\
## DEL_MAR_DISTRICT_PLAN.md, del_mar_plan.py, delmar_placements.csv). The game owns
## what climbers touch (the pier's collision, the base, the buoy, the line, the
## mast's growth: Stage); this owns the rest:
## - the ground: ONE painted sheet (the kit's `delmar_land`, 12-17: Parker, "once the tower
##   gets big, the ground behind the buildings looks super unfinished, you can see just a
##   blank tan plane"): the beach, the seaside walk, the road, the town's lots, the river,
##   the fields to the hills; and the sea to the horizon (the land ends at z -300);
## - the headland that closes the plaza's terraces, its cliff stair, El Faro on top;
## - the boardwalk, its light posts and festoons, La Cantinita, the lifeguard tower,
##   umbrellas and chairs on the sand;
## - the beach town: huts, stalls and little scenes on the sand, the seaside walk's wall,
##   two streets of houses across the road, the arena, the chapel and a farm inland;
## - the drifting ships, the islands, the band raft and the clouds over the sea.
## Stage instances it in `delmar_root` when a Del Mar match starts and frees it when the
## match ends: that is the load boundary. Everything stands right of the district line
## B(d), so no plaza camera (clamped to |x| <= 14) ever sees it.
##
## Kit pieces come in by name (LuchaKit.kit_model); where one hasn't landed yet a plain
## stand-in is built in its place, so the scene is whole at every stage.

const GROUND_Y := -0.92  # the plaza land's top: the town's ground meets it exactly
const BEACH_W := 16.0  # the beach, from the waterline up to the seaside walk (the painted sheet's own: delmar_plan.py)
const LAND_Y := -0.89  # the painted sheet's top inland: 3 cm over the plaza's land, which it covers
const WET_W := 2.6  # the wet sand band above the waterline
const WET_TOP := -1.32  # the wet sand's top edge
const WATER_Y := -1.8  # Stage.WATER_Y
const FAR_SHORE_Z := -300.0  # the land ends here, behind the plaza's mountains
const HORIZON := 2500.0
## The waterline (land to the left and back, sea to the right and front), from the plan.
const COAST := [Vector2(84, 60), Vector2(86, 0), Vector2(90, -40), Vector2(108, -100), Vector2(150, -170),
	Vector2(190, -230), Vector2(225, -270), Vector2(240, -300)]
const SAND := Color("#E6D1A0")
const WET_SAND := Color("#A99873")
const DUNE := Color("#EBD9A8")
const FOAM := Color("#F4F8FF")
const ROCK := Color("#9C8F80")
const ROCK_DARK := Color("#7E7366")
const BEACH_GRASS := Color("#8FA84A")
const BEACH_GRASS_DARK := Color("#6E8A3A")
const SEA := Color("#2F7FD0")
const SHALLOWS := Color("#3FA9DC")
const SEA_MID := Color("#3792D6")
## The far hills' rows, front to back: [lit, mid, shade], stepping toward the sky's haze.
const HILL_ROWS := [
	[Color("#8DB257"), Color("#6F9744"), Color("#4F7339")],
	[Color("#97B583"), Color("#7C9C72"), Color("#5E7D63")],
	[Color("#9DB6AE"), Color("#839FA4"), Color("#66809A")],
]
const HAZE_ISLE := [Color("#8FA3C2"), Color("#778BB0"), Color("#5E6F99")]  # darker than the clouds, so they read as land
const STONE := Color("#C2A878")
const BRICK := Color("#8A7662")  # the mortar behind the bricks
const PARAPET := Color("#D6C3A0")
const GRASS := Color("#8E9A5C")
const KERB := Color("#D9CBB0")
const BOARD := Color("#B98A5A")
const POST := Color("#6A4128")
const BULBS := [Color("#E0287A"), Color("#FFC928"), Color("#1FB8AE"), Color("#7CC83A"), Color("#F28A1E"), Color("#8A3FC0")]

const PIECES := [
	["lifeguard_tower", 79.0, 7.0, 0], ["lighthouse_spit", 222.0, -268.0, 0],
	["surf_rack", 62.0, 6.0, 15],
]
## The back of the beach, from the headland to the point: [kit stem, metres along the bay (-z), metres up from the
## waterline]. They stand on the sand in front of the seaside walk; gaps at the steps, the square and the river.
const SAND_ROW := [
	["beach_bar", 8.0, 10.4], ["beach_hut_a", 17.0, 12.6], ["cabana_a", 23.6, 11.6], ["beach_hut_c", 30.6, 12.8], ["stall_coco", 37.0, 11.6], ["beach_hut_b", 43.0, 12.8],
	["cabana_b", 49.4, 11.2], ["surf_rack", 66.5, 13.2], ["stall_paletas", 71.4, 12.4], ["beach_hut_a", 83.0, 12.8], ["cabana_a", 88.2, 11.4], ["beach_hut_c", 97.4, 12.9],
	["stall_coco", 103.6, 12.0], ["beach_hut_b", 108.4, 12.8], ["cabana_b", 115.0, 11.2], ["beach_hut_a", 134.0, 12.8], ["cabana_a", 139.6, 11.4], ["beach_hut_b", 149.0, 12.8],
	["beach_hut_c", 155.0, 12.9], ["stall_paletas", 166.0, 12.2], ["cabana_b", 171.0, 11.2], ["beach_hut_a", 181.5, 12.8], ["beach_hut_c", 198.0, 12.9], ["cabana_a", 234.0, 11.4],
	["beach_hut_b", 246.0, 12.8], ["beach_hut_a", 258.0, 12.8], ["cabana_b", 264.0, 11.2], ["beach_hut_c", 276.0, 12.9],
]
## Little scenes lower on the sand: [kit stem, along the bay, up from the waterline, turn (degrees off the sea)].
const SAND_SCENES := [
	["beach_castle", 13.4, 6.0, -30.0], ["beach_panga_a", 20.6, 5.4, 62.0], ["beach_panga_b", 26.4, 6.0, 74.0], ["beach_towels_a", 34.6, 7.2, -20.0],
	["beach_towels_b", 47.4, 5.8, -35.0], ["beach_towels_a", 76.0, 7.4, -10.0], ["beach_panga_b", 95.0, 5.6, 66.0], ["beach_towels_b", 106.0, 7.0, -25.0],
	["beach_panga_a", 136.0, 5.6, 70.0], ["beach_panga_b", 142.0, 5.8, 60.0], ["beach_towels_a", 158.0, 7.0, -15.0], ["beach_panga_a", 196.0, 5.6, 68.0], ["beach_panga_b", 240.0, 5.6, 64.0],
]
## Umbrellas with a chair beside each: [along the bay, up from the waterline, which colours].
const SAND_UMBRELLAS := [[38.6, 6.6, 0], [44.0, 8.4, 1], [67.0, 7.0, 2], [72.4, 5.6, 3], [80.4, 7.6, 4], [86.6, 6.0, 0], [100.6, 7.4, 1], [112.0, 6.4, 2],
	[129.0, 6.6, 3], [146.6, 7.4, 4], [152.6, 6.0, 0], [164.0, 7.2, 1], [174.0, 6.2, 2], [186.0, 7.0, 3]]
const VOLLEY := Vector2(86.7, -57.0)  # the painted court's middle (x, z); its net runs across it
## The town's houses, on the lots painted for them: along the bay, then the turn of styles. The front street looks over
## the road to the sea, the second stands behind it.
const HOUSE_ROW_1 := [52.8, 62.4, 72.0, 81.4, 91.1, 100.7, 110.0, 138.4, 148.1, 157.9, 167.3, 176.5, 185.6, 194.9, 233.1, 242.2, 251.9, 262.2, 272.0, 281.7]
const HOUSE_ROW_2 := [72.5, 83.0, 92.7, 102.3, 112.6, 134.0, 144.9, 155.6, 165.8, 187.2, 238.6, 258.5, 268.9, 279.2]
const HOUSES_1 := ["beach_house_a", "plaza_house_b", "beach_house_b", "plaza_house_e", "plaza_house_a", "plaza_house_d_tan", "plaza_house_c"]
const HOUSES_2 := ["plaza_house_d", "plaza_house_c", "plaza_house_b", "plaza_house_d_tan", "plaza_house_a"]
## Inland: [kit stem, x, z, turn (degrees), scale].
const LANDMARKS := [["delmar_arena", 26.0, -163.0, 14.0, 1.0], ["delmar_chapel", 92.0, -252.0, 10.0, 1.5], ["delmar_fountain", 89.6, -125.0, 0.0, 1.0],
	["delmar_hacienda", -38.0, -176.0, 22.0, 1.15], ["delmar_hacienda", -128.0, -214.0, -8.0, 1.2]]
## Stand-in sizes [w, h, d] and colours for pieces that haven't landed.
const STAND_IN := {
	"lifeguard_tower": [2.9, 5.7, 2.9, "#F2E6C8"], "beach_bar": [7.0, 3.75, 3.6, "#1FB8AE"], "beach_house_a": [5.0, 7.8, 4.4, "#F2EEE4"],
	"beach_house_b": [4.8, 7.5, 4.4, "#E86A6A"], "beach_hut_a": [2.6, 3.6, 2.4, "#E86A9A"], "beach_hut_b": [2.8, 3.4, 2.4, "#1FB8AE"],
	"beach_hut_c": [2.9, 3.6, 2.6, "#A8D05A"], "cabana_a": [3.2, 3.2, 3.0, "#F2E6C8"], "cabana_b": [3.1, 4.0, 3.0, "#1FB8AE"],
	"stall_coco": [3.5, 3.0, 1.8, "#A8D05A"], "stall_paletas": [3.2, 2.9, 1.8, "#9DC3E6"], "lighthouse_spit": [4.0, 14.0, 4.0, "#F2EEE4"],
	"el_faro": [3.2, 17.0, 3.2, "#F2EEE4"], "surf_rack": [2.0, 2.0, 0.8, "#E8B14A"],
}
const PALMS := [Vector2(62.0, -3.0), Vector2(56.0, -16.0)]  # by the boardwalk; the rest grow along the bay (_palms)
const UMBRELLAS := [Vector3(70, 2, 0), Vector3(74, 9, 1), Vector3(82, 15, 2), Vector3(66, 10, 3), Vector3(60, 4, 4)]
const POSTS := [45.0, 52.0, 59.0, 66.0, 73.0]  # on the boardwalk's back edge
const PIER_ROOT := 74.0  # Stage.PIER_ROOT
const PIER_END := 104.0  # Stage.PIER_END
const BOARD_Y := -0.6  # the boardwalk's top
## The ships: [kit stem, x0, x1 (the drift), z, length, colour, flip]. They drift slowly
## between x0 and x1, bobbing.
## SPREAD OUT TO THE RIGHT (Parker 11-10: "the ships are too close to eachother, they
## should all be more spread to the right so some are not visible until you climb to the
## right a bit").
## NOTHING IN FRONT OF ANYTHING (Parker 11-11: "right now there is an island in front of
## a boat, make all the background stuff in the water spread out more so it's not in
## front of eachother"; asked, he picked "no overlaps, the rest to the right"). From the
## match camera the open water is a narrow strip (the beach curves in behind it), and
## only four pieces fit side by side there. So each piece has its own slice of the view,
## drift included, from every camera the match uses (measured: x 103 to 115, pulled back
## 13 to 31 m), and nearer pieces stand left of farther ones, so the camera moving out
## only opens the gaps. From the start: the band raft, the yellow sloop, the palm island,
## the red brigantine nosing in at the edge; the rest wait further right. Every piece is
## at least 12 m out from the shore. Keep a new piece's slice clear of the others.
const SHIPS := [
	["ship_brigantine", 228.0, 233.0, -190.0, 24.0, "#B8202C", false], ["ship_brigantine", 497.5, 502.5, -300.0, 24.0, "#2659D8", true],
	["ship_sloop", 121.5, 125.5, -75.0, 12.0, "#FFC928", false], ["ship_sloop", 340.5, 344.5, -200.0, 12.0, "#1FB8AE", true],
	["ship_party_boat", 263.0, 266.0, -150.0, 11.0, "#E0287A", false],
]
## The islands and the raft: [kit stem, x, z, width, colour].
const ISLES := [["isle_palm_hammock", 165.6, -125.0, 10.0, "#7CC83A"], ["isle_lighthouse", 307.8, -240.0, 14.0, "#F2EEE4"],
	["isle_pinata_tree", 516.0, -280.0, 12.0, "#E0287A"], ["delmar_ring_raft", 106.3, -46.0, 7.6, "#E8B14A"]]
const CAM := Vector2(102.5, 13.1)  # the Del Mar camera (x, z): cut-outs and fronts turn to it
## The clouds stand far out past the hills (12-17): nearer in they hung in front of the land as soon as the camera climbed.
## [x, y, z, width].
const CLOUDS := [Vector4(-260, 172, -790, 130), Vector4(-30, 232, -820, 165), Vector4(215, 168, -780, 120), Vector4(395, 222, -840, 180),
	Vector4(590, 150, -800, 120), Vector4(800, 205, -860, 170), Vector4(90, 312, -840, 70), Vector4(300, 298, -850, 85), Vector4(520, 305, -820, 60), Vector4(-170, 318, -820, 75)]

var water: MeshInstance3D = null  # the sea, for the game's splashes
var _foam: MeshInstance3D = null
var _piece_at: Array = []  # each placed piece: Vector3(x, its footprint's half-diagonal, z), for clearances
var _ships: Array = []  # [node, x0, x1, phase, speed]
var _clouds: Array = []  # [node, base x, half width]
var _bobbers: Array = []  # [node, base y, phase]
var _t := 0.0
var _rng := RandomNumberGenerator.new()


# ---------------------------------------------------------------- the plan's lines

## The district line: Del Mar owns everything right of it (d is the depth behind the plane).
static func district_line(d: float) -> float:
	return 36.0 + 0.62 * maxf(d, 0.0)


## The waterline's x at depth z (z from +60 to -300).
static func coast_x(z: float) -> float:
	# The plan's polyline, its corners rounded (a 24 m average), so the shore curves.
	var sum := 0.0
	for k in 5:
		sum += _coast_lin(z + (k - 2) * 6.0)
	return sum / 5.0


static func _coast_lin(z: float) -> float:
	z = clampf(z, FAR_SHORE_Z, 60.0)
	for i in COAST.size() - 1:
		var a: Vector2 = COAST[i]
		var b: Vector2 = COAST[i + 1]
		if z <= a.y and z >= b.y:
			return lerpf(a.x, b.x, (z - a.y) / (b.y - a.y))
	return (COAST[COAST.size() - 1] as Vector2).x


## The plaza's land, left of the district line and in front of the far shore, for
## LuchaUI to use in place of its 4000 m box (so the sea can show right of the line;
## no plaza camera sees the change).
static func plaza_land_outline() -> PackedVector2Array:
	var pts := PackedVector2Array([Vector2(-HORIZON, 80.0), Vector2(district_line(0.0), 80.0)])
	var d := 0.0
	while d <= -FAR_SHORE_Z:
		pts.append(Vector2(district_line(d), -d))
		d += 10.0
	pts.append(Vector2(-HORIZON, FAR_SHORE_Z))
	return pts


## The shore's profile: the ground's height `u` metres in from the waterline (minus is
## under the water): under the water it shelves away, the wet sand rises from the
## waterline, then the dry sand rises evenly to the seaside walk. (The painted sheet was
## built to these sums: Top Dog Kit\source\delmar_plan.py. Keep the two in step.)
static func shore_y(u: float, z := 0.0) -> float:
	var wet := wet_w(z)
	if u <= 0.0:
		return lerpf(WATER_Y, WATER_Y - 0.7, clampf(-u / 4.0, 0.0, 1.0)) - 5.0 * maxf(-u - 4.0, 0.0) / 9.0
	if u <= wet:
		return lerpf(WATER_Y, WET_TOP, u / wet)
	return lerpf(WET_TOP, LAND_Y, clampf((u - wet) / (BEACH_W - wet), 0.0, 1.0))


## The wet band's width, wider and narrower along the shore.
static func wet_w(z: float) -> float:
	return WET_W * (1.0 + 0.32 * sin(z * 0.17) + 0.18 * sin(z * 0.41 + 0.8))


## The ground's height at (x, z).
static func ground_y(x: float, z: float) -> float:
	return shore_y(coast_x(z) - x, z)


## A place by the shore: `along` the bay (-z), `up` from the waterline.
static func shore_at(along: float, up: float) -> Vector3:
	var x := coast_x(-along) - up
	return Vector3(x, shore_y(up, -along), -along)


## The turn that faces straight out to sea across the shore at depth z.
static func sea_yaw(z: float) -> float:
	var t := Vector2(coast_x(z - 2.0) - coast_x(z + 2.0), -4.0).normalized()
	return atan2(-t.y, t.x)


# ---------------------------------------------------------------- build and tick

func build() -> void:
	name = "DelMarScenery"
	_rng.seed = 2611
	_build_ground()
	_build_far_shore()
	_build_headland()
	_build_boardwalk()
	_build_town()
	_build_shore_dressing()
	_build_sea_life()
	_build_clouds()


func tick(delta: float) -> void:
	_t += delta
	for s in _ships:
		var n: Node3D = s[0]
		var span: float = float(s[2]) - float(s[1])
		# A slow ping-pong across the drift box (a cosine, so it eases at each end).
		n.position.x = float(s[1]) + span * (0.5 - 0.5 * cos(_t * float(s[4]) + float(s[3])))
		n.position.y = WATER_Y + sin(_t * 0.7 + float(s[3])) * 0.12
		n.rotation.z = sin(_t * 0.55 + float(s[3]) * 1.7) * 0.025
	for b in _bobbers:
		var n2: Node3D = b[0]
		n2.position.y = float(b[1]) + sin(_t * 0.9 + float(b[2])) * 0.08
	for c in _clouds:
		var cn: Node3D = c[0]
		# Drift right 300 m, then back to where the plan placed it, only ever off screen
		# (it jumped back 60 m in plain view every 100 s).
		LuchaKit.drift_cloud(cn, 3.0 * delta, float(c[2]), float(c[1]), float(c[1]) + 300.0)
	if _foam != null:
		# The foam line breathes in and out a little with the swell.
		_foam.position.x = sin(_t * 0.8) * 0.18


## The water node, for the game's splashes.
func water_node() -> Node3D:
	return water


# ---------------------------------------------------------------- the ground and the sea

func _build_ground() -> void:
	# The land and the beach: one painted sheet, in the world's own place.
	var land := LuchaKit.kit_model("delmar_land")
	if land != null:
		land.name = "Ground"
		_no_shadow(land)
		add_child(land)
	# The foam line: a thin wavy band lying on the water just off the waterline.
	var fst := SurfaceTool.new()
	fst.begin(Mesh.PRIMITIVE_TRIANGLES)
	var fz := 60.0
	var prev_in := Vector3.ZERO
	var prev_out := Vector3.ZERO
	var first := true
	while fz >= FAR_SHORE_Z - 0.01:
		var cx := coast_x(fz)
		var wob := 0.3 + 0.75 * absf(sin(fz * 0.42)) + 0.2 * sin(fz * 1.9 + 0.6)  # scallops
		var pin := Vector3(cx + 0.15, WATER_Y + 0.012, fz)
		var pout := Vector3(cx + 0.15 + wob, WATER_Y + 0.012, fz)
		if not first:
			_face(fst, prev_in, prev_out, pout)
			_face(fst, prev_in, pout, pin)
		prev_in = pin
		prev_out = pout
		first = false
		fz -= 1.5
	_foam = MeshInstance3D.new()
	_foam.name = "Foam"
	_foam.mesh = fst.commit()
	CelPass.paint(_foam, FOAM)
	_foam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_foam)
	# The sea, one flat mesh in two tones that share their edge exactly (so no ink
	# between them): the shallows, a paler band along the shore from under the sand's
	# toe out about 9 m, and the deep beyond, round behind the far shore to the horizon.
	var sh := SurfaceTool.new()
	sh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mid_st := SurfaceTool.new()
	mid_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pc := Vector3.ZERO
	var edge := PackedVector2Array()  # the shallows' outer edge, front to back
	var sz := 60.0
	var have_prev := false
	var pa := Vector3.ZERO
	var pb := Vector3.ZERO
	while sz >= FAR_SHORE_Z - 0.01:
		var cx := coast_x(sz)
		var out := cx + 5.5 + 2.2 * sin(sz * 0.11) + 1.0 * sin(sz * 0.31 + 0.9)
		var out2 := out + 7.0 + 3.0 * sin(sz * 0.07 + 2.0) + 1.5 * sin(sz * 0.23)
		var a3 := Vector3(cx - 5.0, WATER_Y, sz)
		var b3 := Vector3(out, WATER_Y, sz)
		var c3 := Vector3(out2, WATER_Y, sz)
		edge.append(Vector2(out2, sz))
		if have_prev:
			_tri(sh, pa, pb, b3, Vector3.UP)
			_tri(sh, pa, b3, a3, Vector3.UP)
			_tri(mid_st, pb, pc, c3, Vector3.UP)
			_tri(mid_st, pb, c3, b3, Vector3.UP)
		pa = a3
		pb = b3
		pc = c3
		have_prev = true
		sz -= 5.0
	var deep := PackedVector2Array()
	for p in edge:
		deep.append(p)
	deep.append(Vector2(-HORIZON, FAR_SHORE_Z - 6.0))
	deep.append(Vector2(-HORIZON, -HORIZON))
	deep.append(Vector2(HORIZON, -HORIZON))
	deep.append(Vector2(HORIZON, 60.0))
	var dp := SurfaceTool.new()
	dp.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tris := Geometry2D.triangulate_polygon(deep)
	for k in range(0, tris.size(), 3):
		_tri(dp, Vector3(deep[tris[k]].x, WATER_Y, deep[tris[k]].y), Vector3(deep[tris[k + 1]].x, WATER_Y, deep[tris[k + 1]].y),
			Vector3(deep[tris[k + 2]].x, WATER_Y, deep[tris[k + 2]].y), Vector3.UP)
	var sea_mesh := ArrayMesh.new()
	dp.commit(sea_mesh)
	sea_mesh.surface_set_material(0, LuchaKit.mat(SEA))
	sh.commit(sea_mesh)
	sea_mesh.surface_set_material(1, LuchaKit.mat(SHALLOWS))
	mid_st.commit(sea_mesh)
	sea_mesh.surface_set_material(2, LuchaKit.mat(SEA_MID))
	water = MeshInstance3D.new()
	water.name = "Sea"
	water.mesh = sea_mesh
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)


## Where the far hills' painted card stands (the kit's `delmar_far_hills`: 404 m wide,
## to 22 m tall, its origin at the middle of its foot): over the run the modelled hills
## stand on (x -170 to the rocky point), on their ground, behind the strip of scrub and
## palms along their foot. Its rows end one after another toward the spit and come down
## to the point, so nothing of it stands over the bay.
const FAR_HILLS_AT := Vector3(32.1, GROUND_Y - 0.4, FAR_SHORE_Z + 2.0)
## The kit's cards: the hills', and the three far isles' in the order the isles are
## built. (Vars so the battery can try the card path with models that have landed.)
static var far_hills_card := "delmar_far_hills"
static var far_isle_cards: Array = ["delmar_far_isle_a", "delmar_far_isle_b", "delmar_far_isle_c"]


## The far shore at z -300 (where the plaza's land ends, behind the lowered mountains):
## a beach shelving into the sea along it, and hills just inland, so the far side of the
## bay reads as a coast, not a cut.
## FAR BACKGROUNDS ARE FLAT FACADE PIECES (Parker 11-13): the hills are ONE painted card
## (`delmar_far_hills`) and each far isle is its own (`delmar_far_isle_a` to `_c`) once
## they have landed; until then, the modelled hills and isles. The beach, the rocky point,
## the sea stacks and the strip of scrub stay as they are either way.
## THE SHARED RANDOM STREAM: every builder after this one draws from `_rng`, so the hills'
## and isles' draws are made whether or not they are built: nothing else in Del Mar moves.
func _build_far_shore() -> void:
	var root := Node3D.new()
	root.name = "FarShore"
	add_child(root)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wst := SurfaceTool.new()
	wst.begin(Mesh.PRIMITIVE_TRIANGLES)
	var x := -600.0
	while x < coast_x(FAR_SHORE_Z) - 0.01:
		var x2 := minf(x + 20.0, coast_x(FAR_SHORE_Z))
		var zs := [FAR_SHORE_Z, FAR_SHORE_Z - 3.5, FAR_SHORE_Z - 5.0, FAR_SHORE_Z - 9.0]
		var ys := [GROUND_Y, WET_TOP, WATER_Y, WATER_Y - 0.7]
		for k in 3:
			var target: SurfaceTool = st if k == 0 else wst
			var a := Vector3(x, ys[k], zs[k])
			var b := Vector3(x2, ys[k], zs[k])
			var c := Vector3(x2, ys[k + 1], zs[k + 1])
			var d := Vector3(x, ys[k + 1], zs[k + 1])
			_face(target, a, b, c)
			_face(target, a, c, d)
		x = x2
	var mesh := ArrayMesh.new()
	st.commit(mesh)
	mesh.surface_set_material(0, LuchaKit.mat(SAND))
	wst.commit(mesh)
	mesh.surface_set_material(1, LuchaKit.mat(WET_SAND))
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	CelPass.unify(mi)  # its two tones as atlas UVs, on the one material
	root.add_child(mi)
	# The high range inland, behind the hills: the sea no longer shows over the land from high up.
	var range_card := LuchaKit.kit_model("delmar_range")
	if range_card != null:
		range_card.name = "RangeCard"
		range_card.position = Vector3(-60.0, GROUND_Y - 0.4, FAR_SHORE_Z - 30.0)
		range_card.scale = Vector3(1.0, 0.62, 1.0)
		_no_shadow(range_card)
		root.add_child(range_card)
	var hills_card := LuchaKit.kit_model(far_hills_card)
	if hills_card != null:
		hills_card.name = "FarHillsCard"
		hills_card.position = FAR_HILLS_AT
		_no_shadow(hills_card)
		root.add_child(hills_card)
	# The hills behind the far shore, in rows that step back by colour (no fog in the
	# look): low sandy dunes, then faceted green hills, then paler blue-green ones, then a
	# hazy blue ridge. Each green row is PlazaMountains' faceted massif (big planes in
	# three tones), so the ridgelines and their shadow sides read; toward the spit the
	# rows come down and end in a rocky point.
	var end_x := coast_x(FAR_SHORE_Z) - 4.0
	for rowi in 4:
		var hx := -170.0 + rowi * 11.0
		while hx < end_x - 6.0:
			var w := _rng.randf_range(22.0, 40.0) * (1.0 + 0.45 * rowi)
			var taper := clampf((end_x - (hx + w * 0.5)) / 60.0, 0.25, 1.0)  # lower toward the spit
			var h: float = [_rng.randf_range(3.0, 5.0), _rng.randf_range(9.0, 14.0), _rng.randf_range(13.0, 18.0), _rng.randf_range(16.0, 22.0)][rowi] * taper
			var hz: float = FAR_SHORE_Z + [9.0, 21.0, 36.0, 52.0][rowi] + _rng.randf_range(0.0, 5.0)
			# Never out over the bay: a hill ends a little inland of the waterline at its depth.
			w = minf(w, maxf((coast_x(hz) - 6.0 - hx) * 1.6, 0.0))
			if w < 12.0:
				break
			if rowi == 0:
				if hills_card == null:
					var dn := _mound(Vector3(hx + w * 0.5, GROUND_Y, hz), Vector3(w, h, 12.0), DUNE, 9)
					dn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					root.add_child(dn)
			else:
				# (the two draws are made even when the card stands in the hills' place)
				var hill_seed := _rng.randi()
				var hill_yaw := _rng.randf_range(-0.12, 0.12)
				if hills_card == null:
					var tones: Array = HILL_ROWS[rowi - 1]
					var hill := PlazaMountains.massif(w, h, 22.0 + rowi * 6.0, hill_seed, tones[0], tones[1], tones[2])
					hill.position = Vector3(hx + w * 0.5, GROUND_Y - 0.4, hz)
					hill.rotation.y = hill_yaw
					root.add_child(hill)
			hx += w * _rng.randf_range(0.5, 0.72)
	# The rocky point the hills end in, and two sea stacks off it (well clear of the
	# play strip, 300 m out).
	for k in 6:
		var s := lerpf(5.5, 2.0, float(k) / 5.0) * _rng.randf_range(0.85, 1.15)
		_rock(root, Vector3(end_x + float(k) * 3.2, WATER_Y, FAR_SHORE_Z + 6.0 - float(k) * 1.6), Vector3(s * 1.4, s * 1.3, s * 1.2), k)
	# The sea arch off the point, where two plain stacks stood (12-17).
	for k in 2:
		_rng.randf()  # (the stacks' two draws: nothing after them moves)
	var arch := LuchaKit.kit_model("delmar_arch")
	if arch != null:
		arch.position = Vector3(end_x + 22.0, WATER_Y, FAR_SHORE_Z - 4.0)
		arch.rotation.y = deg_to_rad(-12.0)
		_no_shadow(arch)
		root.add_child(arch)
	# A broken strip of scrub, dune bumps and palms along the foot of the hills, so the
	# far beach doesn't meet them on a ruler line.
	var fx := -150.0
	while fx < end_x:
		var at := Vector3(fx + _rng.randf_range(-2.0, 2.0), GROUND_Y - 0.1, FAR_SHORE_Z + _rng.randf_range(3.0, 7.0))
		var pick := _rng.randf()
		if pick < 0.45:
			var dune := _mound(at, Vector3(_rng.randf_range(4.0, 8.0), _rng.randf_range(0.8, 1.8), 3.0), DUNE, 7)
			dune.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(dune)
		elif pick < 0.8:
			_bush(root, at, _rng.randf_range(0.9, 1.6))
		else:
			var palm := _any_palm()
			palm.position = at
			palm.rotation.y = _rng.randf() * TAU
			palm.scale = Vector3.ONE * _rng.randf_range(1.2, 1.6)
			root.add_child(palm)
		fx += _rng.randf_range(4.0, 9.0)
	# Far islands on the horizon, pale and low, out past the bay to the right (beyond
	# the plaza cameras' reach at their depth: x - half width > 31.4 + 0.5436 d).
	var isles := [[580.0, -880.0, 70.0, 13.0], [705.0, -1100.0, 62.0, 18.0], [640.0, -1010.0, 30.0, 8.0]]
	for i in isles.size():
		var isle: Array = isles[i]
		var isle_seed := _rng.randi()  # (drawn even when the card stands in the isle's place)
		var far: Node3D = LuchaKit.kit_model(str(far_isle_cards[i]))
		if far != null:
			_no_shadow(far)  # a painted card made at the isle's own size, origin at the middle of its foot
		else:
			far = PlazaMountains.massif(float(isle[2]), float(isle[3]), float(isle[2]) * 0.4, isle_seed, HAZE_ISLE[0], HAZE_ISLE[1], HAZE_ISLE[2])
		far.position = Vector3(float(isle[0]), WATER_Y - 0.6, float(isle[1]))
		root.add_child(far)


## Far things cast no shadows here.
static func _no_shadow(n: Node) -> void:
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## The shore's dressing: low dunes on the near sand, a rocky point at the bay's bend, rocks in the surf, boulders
## at the headland's foot and round the spit's lighthouse. Nothing stands in the pier's
## strip (z -2 to +2 right of x 74) or the bridge's open water.
func _build_shore_dressing() -> void:
	var root := Node3D.new()
	root.name = "ShoreDressing"
	add_child(root)
	# Front dunes on the near beach, left of the pier's root (seen in the pan).
	for p in [Vector3(58, 0, 14), Vector3(66, 0, 22), Vector3(54, 0, 28), Vector3(72, 0, 34)]:
		var at := Vector3(p.x, ground_y(p.x, p.z) - 0.15, p.z)
		var sz := Vector3(_rng.randf_range(4.0, 6.0), _rng.randf_range(0.8, 1.4), _rng.randf_range(2.5, 3.5))
		var dn := _mound(at, sz, DUNE, 7)
		dn.rotation.y = _rng.randf_range(-0.6, 0.6)
		root.add_child(dn)
		_grass(root, at + Vector3(0, sz.y * 0.8, 0), sz.x * 0.32, 5)
	# The rocky point at the bay's bend: big boulders stepping out into the sea.
	var bend := Vector2(coast_x(-100.0), -100.0)
	for k in 9:
		var out := float(k) * 1.2 + _rng.randf_range(-0.4, 0.4)
		var s := lerpf(3.4, 1.0, float(k) / 8.0) * _rng.randf_range(0.8, 1.15)
		_rock(root, Vector3(bend.x + 0.5 + out, WATER_Y, bend.y + _rng.randf_range(-2.6, 2.6) - out * 0.35), Vector3(s * 1.5, s, s * 1.2), k)
	# Rocks in the surf, in clusters along the shore.
	for rz in [-24.0, -47.0, -72.0, -128.0, -163.0, -206.0, -246.0, -284.0]:
		var cx := coast_x(rz)
		for k in 3 + _rng.randi() % 3:
			var u := _rng.randf_range(-2.2, 0.8)
			var zz: float = rz + _rng.randf_range(-2.4, 2.4)
			var s := _rng.randf_range(0.5, 1.2)
			_rock(root, Vector3(cx - u, WATER_Y - 0.05, zz), Vector3(s * 1.6, s * 0.8, s * 1.2), k)
	# Boulders at the headland's foot, where its rocks meet the sand.
	for p in [Vector3(66.5, 0, -7.0), Vector3(67.5, 0, -11.5), Vector3(70.5, 0, -17.0), Vector3(43.0, 0, -15.5), Vector3(71.5, 0, -26.0), Vector3(72.0, 0, -36.0)]:
		var s := _rng.randf_range(0.9, 1.6)
		_rock(root, Vector3(p.x, ground_y(p.x, p.z), p.z), Vector3(s * 1.5, s, s * 1.2), int(p.z))
	# A rocky knoll round the spit lighthouse's foot.
	for k in 7:
		var a := float(k) / 7.0 * TAU
		var s := _rng.randf_range(1.2, 2.2)
		var px := 222.0 + cos(a) * 3.6
		var pz := -268.0 + sin(a) * 3.6
		_rock(root, Vector3(px, ground_y(px, pz), pz), Vector3(s * 1.5, s, s * 1.2), k)


func _clear_of_pieces(x: float, z: float, r: float) -> bool:
	for at in _piece_at:
		if Vector2((at as Vector3).x - x, (at as Vector3).z - z).length() < r + (at as Vector3).y:
			return false
	for q in PALMS:
		if (q as Vector2).distance_to(Vector2(x, z)) < r:
			return false
	return true


## A low faceted mound (a dune, a hill) `size` across and `size.y` tall, flat shaded.
func _mound(at: Vector3, size: Vector3, c: Color, segs: int) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.5
	sm.height = 0.5  # a regular hemisphere, 0.5 tall
	sm.radial_segments = segs
	sm.rings = 3
	sm.is_hemisphere = true
	mi.mesh = sm
	CelPass.paint(mi, c)
	mi.scale = Vector3(size.x, size.y * 2.0, size.z)
	mi.position = at
	return mi


## A boulder: a squashed low-poly ball, a third of it sunk in the ground, turned every
## which way so no two read alike.
func _rock(parent: Node3D, at: Vector3, size: Vector3, i: int) -> void:
	# Never against a building (Parker 11-10: "rocks clipping a house"): a rock keeps
	# its own half-width plus a metre off every piece's footprint, or it isn't placed.
	if not _clear_of_pieces(at.x, at.z, maxf(size.x, size.z) * 0.5 + 1.0):
		return
	var mi := LuchaKit.kit_model("beach_rock")  # one faceted boulder, a metre across
	if mi == null:
		return
	mi.scale = size
	mi.rotation = Vector3(_rng.randf_range(-0.2, 0.2), _rng.randf() * TAU, _rng.randf_range(-0.2, 0.2))
	mi.position = at + Vector3(0, size.y * 0.18, 0)
	parent.add_child(mi)


## One of the kit's palms, or a stand-in.
func _any_palm() -> Node3D:
	var styles := []
	for nm in ["palm", "palm_b", "palm_c"]:
		if LuchaKit.kit_model_exists(nm):
			styles.append(nm)
	if not styles.is_empty():
		return LuchaKit.kit_model(str(styles[_rng.randi() % styles.size()]))
	var palm := Node3D.new()
	palm.add_child(LuchaKit.cyl(0.18, 4.6, Color("#8E5A2C"), Vector3(0, 2.3, 0)))
	palm.add_child(LuchaKit.ball(1.3, Color("#48892B"), Vector3(0, 4.8, 0)))
	return palm


## Beach grass: tufts of thin blades on a dune.
func _grass(parent: Node3D, at: Vector3, spread: float, n: int) -> void:
	for i in n:
		var tuft := Node3D.new()
		tuft.position = at + Vector3(_rng.randf_range(-spread, spread), _rng.randf_range(-0.12, 0.0), _rng.randf_range(-0.5, 0.5))
		for b in 3:
			var blade := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.0
			cm.bottom_radius = 0.06
			cm.height = _rng.randf_range(0.5, 0.9)
			cm.radial_segments = 3
			blade.mesh = cm
			CelPass.paint(blade, BEACH_GRASS if b != 1 else BEACH_GRASS_DARK)
			blade.position = Vector3(0, cm.height * 0.45, 0)
			blade.rotation = Vector3(_rng.randf_range(-0.35, 0.35), _rng.randf() * TAU, _rng.randf_range(-0.35, 0.35))
			tuft.add_child(blade)
		parent.add_child(tuft)


## One triangle into st, facing up out of the ground (flat shaded: the house look).
static func _face(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	var n := (b - a).cross(c - a)
	if n.length() < 0.000001:
		return
	n = n.normalized()
	if n.y < 0.0:
		n = -n
	_tri(st, a, b, c, n)


## A beach piece's turn (Parker 11-10: "face the water a little more, not just the
## camera directly"): part-way from facing the Del Mar camera toward facing the sea
## across the shore, a little different each piece, never more than 55 degrees off
## the camera so its front still reads from the pier.
func _face_yaw(x: float, z: float, max_deg := 55.0) -> float:
	var t := Vector2(coast_x(z - 1.0) - coast_x(z), -1.0).normalized()
	var sea := Vector2(-t.y, t.x)  # the shore's normal...
	if sea.x < 0.0:
		sea = -sea  # ...pointing out to sea (toward +x)
	var to_sea := atan2(sea.x, sea.y)
	var to_cam := atan2(CAM.x - x, CAM.y - z)
	var d := wrapf(to_sea - to_cam, -PI, PI)
	var blend := _rng.randf_range(0.42, 0.88)  # some nearly face the sea, some still half to the lens
	d = clampf(d * blend, deg_to_rad(-max_deg), deg_to_rad(max_deg))
	return to_cam + d + deg_to_rad(_rng.randf_range(-12.0, 12.0))


## A palm's place, slid along the shore if it would stand between the pier's camera and
## a building's front (a trunk across a door reads as a mistake).
func _unblock(q: Vector2) -> Vector2:
	for tries in 5:
		var blocked := false
		for at in _piece_at:
			var c := Vector2((at as Vector3).x, (at as Vector3).z)
			var to_c := c - CAM
			var along := (q - CAM).dot(to_c.normalized())
			if along > 0.0 and along < to_c.length() and absf((q - CAM).cross(to_c.normalized())) < (at as Vector3).y * 0.7:
				blocked = true
		if not blocked:
			return q
		q += Vector2(0.9, -4.0)
	return q


# ---------------------------------------------------------------- the headland

## The plaza's terraces end against the headland: low rocks in front, then the
## terraces' brick walls closing and stepping up behind, a parapet on each step, El
## Faro on the top, and a stone stair cut into the rocks from the boardwalk.
func _build_headland() -> void:
	var root := Node3D.new()
	root.name = "Headland"
	add_child(root)
	root.add_child(_prism([Vector2(40, -4.5), Vector2(64, -4.5), Vector2(66, -14), Vector2(44, -14)], GROUND_Y, 0.65, STONE))
	var lots: Array = [[], [], [], []]
	# The rocks' front and right faces in big stone blocks, the brick steps in brick.
	_lay_wall(lots, Vector2(40, -4.5), Vector2(64, -4.5), GROUND_Y, 0.65, 1.1, 0.5)
	_lay_wall(lots, Vector2(64, -4.5), Vector2(66, -14), GROUND_Y, 0.65, 1.1, 0.5)
	var steps := [[-14.0, -23.0, 3.1], [-23.0, -32.0, 5.7], [-32.0, -42.0, 7.6]]
	for s in steps:
		var z0: float = s[0]
		var z1: float = s[1]
		var top: float = s[2]
		var xl0 := lerpf(46.0, 56.0, (-z0 - 14.0) / 28.0)
		var xl1 := lerpf(46.0, 56.0, (-z1 - 14.0) / 28.0)
		var xr0 := lerpf(66.0, 70.0, (-z0 - 14.0) / 28.0)
		var xr1 := lerpf(66.0, 70.0, (-z1 - 14.0) / 28.0)
		root.add_child(_prism([Vector2(xl0, z0), Vector2(xr0, z0), Vector2(xr1, z1), Vector2(xl1, z1)], GROUND_Y, top, BRICK))
		_lay_wall(lots, Vector2(xl0, z0), Vector2(xr0, z0), GROUND_Y if s == steps[0] else float(steps[steps.find(s) - 1][2]), top, 0.62, 0.26)
		_lay_wall(lots, Vector2(xr0, z0), Vector2(xr1, z1), GROUND_Y, top, 0.62, 0.26)
		root.add_child(_prism([Vector2(xl0, z0), Vector2(xr0, z0), Vector2(xr0, z0 - 0.3), Vector2(xl0, z0 - 0.3)], top, top + 0.55, PARAPET))
		root.add_child(_prism([Vector2(xl0 + 0.2, z0 - 0.3), Vector2(xr0 - 0.2, z0 - 0.3), Vector2(xr1 - 0.2, z1), Vector2(xl1 + 0.2, z1)], top, top + 0.01, GRASS))
	# The plaza's terraces end in raw mortar faces along the lens's cut (no plaza camera
	# sees them; the pan to Del Mar does): brick them and cap each with a parapet.
	var offs: Array = []
	for t in LuchaUI.TERRACES:
		offs.append(float(t[0]))
	offs.append(float(offs[offs.size() - 1]) + LuchaUI.TERRACE_BACK)
	for k in LuchaUI.TERRACES.size():
		var ea: Vector2 = LuchaUI._lens(LuchaUI.LENS_T1, float(offs[k]))
		var eb: Vector2 = LuchaUI._lens(LuchaUI.LENS_T1, float(offs[k + 1]))
		var etop: float = Stage.PLAZA_GROUND + float(LuchaUI.TERRACES[k][1])
		var fwd := Vector2(-(eb - ea).y, (eb - ea).x).normalized()
		if fwd.y < 0.0:
			fwd = -fwd  # out of the face, toward the camera
		_lay_wall(lots, ea + fwd * 0.01, eb + fwd * 0.01, GROUND_Y, etop, 0.62, 0.26, fwd)
		root.add_child(_prism([ea + fwd * 0.12, eb + fwd * 0.12, eb - fwd * 0.2, ea - fwd * 0.2], etop, etop + 0.55, PARAPET))
	_commit_walls(root, lots)
	# A few bushes along the rock top and the steps.
	for p in [Vector3(48, 0.65, -9), Vector3(58, 0.65, -11), Vector3(52, 3.1, -19), Vector3(63, 5.7, -27), Vector3(58, 7.6, -37)]:
		_bush(root, p, 0.55)
	# The stair: seven stone steps from the boardwalk (y -0.6) up onto the rocks (+0.65).
	var rise := (0.65 - -0.6) / 7.0
	for i in 7:
		var zc := -4.1 - 0.29 * (i + 0.5)
		var h := (-0.6 + rise * (i + 1)) - GROUND_Y
		root.add_child(LuchaKit.box(Vector3(4.0, h, 0.29), KERB, Vector3(47.0, GROUND_Y + h * 0.5, zc)))
	# The mural on the side that looks over the beach (12-17), 3 cm off the bricks.
	var mural := LuchaKit.kit_model("delmar_mural")
	if mural != null:
		var along := Vector3(4.0, 0.0, -28.0).normalized()
		var out := Vector3(28.0, 0.0, 4.0).normalized()
		mural.transform = Transform3D(Basis(along, Vector3.UP, out), Vector3(68.65, GROUND_Y + 1.1, -32.6) + out * 0.06)
		_no_shadow(mural)
		root.add_child(mural)
	# El Faro on the top step.
	_place(root, "el_faro", Vector3(61.0, 7.6, -24.0), 0.0)


# ---------------------------------------------------------------- the boardwalk and the beach

func _build_boardwalk() -> void:
	var root := Node3D.new()
	root.name = "Boardwalk"
	add_child(root)
	var bw := LuchaKit.kit_model("boardwalk")  # the Carpenter's: 30 m from its left end, top at its origin
	if bw != null:
		bw.position = Vector3(PIER_ROOT - 30.0, BOARD_Y, 0.0)
		root.add_child(bw)
	else:
		root.add_child(LuchaKit.box(Vector3(30.0, 0.32, 3.6), BOARD, Vector3(PIER_ROOT - 15.0, GROUND_Y + 0.16, -2.3)))
	# The pier (the Carpenter's: origin at its end, x -30.65 to 0, its steps down to
	# the boardwalk's landing at the root). Its collision is Stage's; this is the look.
	var pier := LuchaKit.kit_model("pier")
	if pier != null:
		pier.position = Vector3(PIER_END, 0.0, 0.0)
		root.add_child(pier)
	else:
		for i in 3:
			var h := 0.2 * (i + 1) + 0.32
			root.add_child(LuchaKit.box(Vector3(0.35, h, 3.2), BOARD, Vector3(73.2 + 0.35 * i - 0.7, GROUND_Y + h * 0.5, 0.0)))
	# Light posts and festoons between them.
	var ends: Array = []  # [left hang, right hang] per post
	for px in POSTS:
		var at := Vector3(px, BOARD_Y, -3.9)
		var post := LuchaKit.kit_model("light_post")  # the Carpenter's, with hang_l / hang_r
		if post != null:
			post.position = at
			root.add_child(post)
			var hl := post.find_child("hang_l", true, false) as Node3D
			var hr := post.find_child("hang_r", true, false) as Node3D
			if hl != null and hr != null:
				ends.append([at + _local_of(post, hl), at + _local_of(post, hr)])
				continue
		else:
			root.add_child(LuchaKit.cyl(0.09, 4.5, POST, at + Vector3(0, 2.25, 0)))
			root.add_child(LuchaKit.ball(0.14, LuchaKit.GOLD, at + Vector3(0, 4.55, 0)))
		ends.append([at + Vector3(0, 4.3, 0), at + Vector3(0, 4.3, 0)])
	for i in ends.size() - 1:
		_festoon(root, ends[i][1], ends[i + 1][0], 0.7)
	# Umbrellas and chairs on the sand.
	for u in UMBRELLAS:
		_umbrella(root, Vector3(u.x, ground_y(u.x, u.y), u.y), int(u.z))


# ---------------------------------------------------------------- the beach town

func _build_town() -> void:
	var root := Node3D.new()
	root.name = "BeachTown"
	add_child(root)
	for p in PIECES:
		var at := Vector3(float(p[1]), 0.0, float(p[2]))
		at.y = minf(ground_y(at.x, at.z), ground_y(at.x + 1.2, at.z))
		var stem := str(p[0])
		_stand(root, stem, at, _face_yaw(at.x, at.z, 24.0) if stem != "lighthouse_spit" else 0.0)
	for p in SAND_ROW:
		var stem := str(p[0])
		var at := shore_at(p[1], p[2])
		at.y = shore_y(float(p[2]) - 1.2, at.z)  # at its lower, seaward side: no corner floats over the slope
		var yaw := _face_yaw(at.x, at.z, 24.0 if stem == "beach_bar" else 55.0)
		var k := _stand(root, stem, at, yaw)
		# What's in them: a day bed, coconuts, lollies.
		var inside: Array = {"cabana_a": ["cabana_lounge", Vector3.ZERO], "cabana_b": ["cabana_lounge", Vector3.ZERO],
			"stall_coco": ["stall_coco_set", Vector3(0, 1.08, 0.42)], "stall_paletas": ["stall_paletas_set", Vector3(0, 1.08, 0.42)]}.get(stem, [])
		if not inside.is_empty():
			var fill := LuchaKit.kit_model(inside[0])
			if fill != null:
				fill.position = inside[1]
				k.add_child(fill)
	for p in SAND_SCENES:
		var at := shore_at(p[1], p[2])
		var k := LuchaKit.kit_model(str(p[0]))
		if k != null:
			k.position = at
			# (the sand slopes to the water: lie along it)
			k.basis = _on_slope(p[2], at.z) * Basis(Vector3.UP, sea_yaw(at.z) + deg_to_rad(float(p[3])) - PI * 0.5)
			root.add_child(k)
			_piece_at.append(Vector3(at.x, 2.4, at.z))
	for p in SAND_UMBRELLAS:
		_umbrella(root, shore_at(p[0], p[1]), int(p[2]))
	var net := LuchaKit.kit_model("beach_volley")
	if net != null:
		net.position = Vector3(VOLLEY.x, ground_y(VOLLEY.x, VOLLEY.y), VOLLEY.y)
		net.rotation.y = atan2(-0.956, -0.292)
		root.add_child(net)
	_town(root)
	for i in PALMS.size():
		var q: Vector2 = _unblock(PALMS[i])
		var styles := []
		for nm in ["palm", "palm_b", "palm_c"]:
			if LuchaKit.kit_model_exists(nm):
				styles.append(nm)
		var palm: Node3D = LuchaKit.kit_model(str(styles[i % styles.size()])) if not styles.is_empty() else null
		if palm == null:
			palm = Node3D.new()
			palm.add_child(LuchaKit.cyl(0.18, 4.6, Color("#8E5A2C"), Vector3(0, 2.3, 0)))
			palm.add_child(LuchaKit.ball(1.3, Color("#48892B"), Vector3(0, 4.8, 0)))
		palm.position = Vector3(q.x, ground_y(q.x, q.y), q.y)
		palm.rotation = Vector3(_rng.randf_range(-0.06, 0.06), _rng.randf() * TAU, _rng.randf_range(-0.06, 0.06))
		palm.scale = Vector3.ONE * _rng.randf_range(0.85, 1.15)
		root.add_child(palm)


## A piece on the sand, its footprint kept for the rocks to stay clear of.
func _stand(root: Node3D, stem: String, at: Vector3, yaw: float) -> Node3D:
	var k := _place(root, stem, at, yaw)
	var fp: Array = STAND_IN.get(stem, [3.0, 3.5, 3.0, ""])
	_piece_at.append(Vector3(at.x, Vector2(float(fp[0]), float(fp[2])).length() * 0.5, at.z))
	return k


## The turn that lays a piece along the sand's slope, `up` metres from the waterline.
static func _on_slope(up: float, z: float) -> Basis:
	var fall := atan2(shore_y(up + 0.8, z) - shore_y(up - 0.8, z), 1.6)
	var out := Vector3(sin(sea_yaw(z)), 0.0, cos(sea_yaw(z)))  # toward the sea
	return Basis(Vector3.UP.cross(out).normalized(), fall)


## An umbrella and the chair beside it.
func _umbrella(root: Node3D, p: Vector3, which: int) -> void:
	var um := LuchaKit.kit_model("beach_umbrella_" + "abcde"[which % 5])
	if um != null:
		um.position = p
		um.rotation.y = _face_yaw(p.x, p.z) + _rng.randf_range(-0.4, 0.4)
		root.add_child(um)
	var chair := LuchaKit.kit_model("beach_chair_" + ("a" if which % 2 == 0 else "b"))
	if chair != null:
		chair.rotation.y = _face_yaw(p.x, p.z)
		var off := Vector3(0.9, 0.0, 0.6).rotated(Vector3.UP, chair.rotation.y)
		chair.position = Vector3(p.x + off.x, ground_y(p.x + off.x, p.z + off.z), p.z + off.z)
		root.add_child(chair)


## THE TOWN ACROSS THE ROAD (12-17): the seaside walk's wall, two streets of houses on their painted lots, the landmarks
## inland, palms down the road and groves in the country. What repeats is drawn as one batch.
func _town(root: Node3D) -> void:
	var walls: Array = []
	var along := 47.0
	while along < 288.0:
		var mid := along + 3.9
		var gap := false
		for g in [60.0, 92.0, 125.0, 160.0, 190.0, 216.0, 240.0, 270.0]:  # the steps down to the sand, the river
			gap = gap or absf(mid - g) < (9.5 if g == 216.0 else 4.2)
		if not gap:
			var at := shore_at(mid, BEACH_W - 0.1)
			walls.append(Transform3D(Basis(Vector3.UP, sea_yaw(at.z)), at))
		along += 7.9
	_many(root, "malecon_wall", walls)
	for row in [[HOUSE_ROW_1, HOUSES_1, 34.2], [HOUSE_ROW_2, HOUSES_2, 52.0]]:
		for i in (row[0] as Array).size():
			var at := shore_at(row[0][i], row[2])
			at.y = LAND_Y
			var yaw := lerp_angle(sea_yaw(at.z), atan2(CAM.x - at.x, CAM.y - at.z), 0.35)
			_place(root, str(row[1][i % (row[1] as Array).size()]), at, yaw)
	for l in LANDMARKS:
		var k := LuchaKit.kit_model(str(l[0]))
		if k != null:
			k.position = Vector3(float(l[1]), LAND_Y, float(l[2]))
			k.rotation.y = deg_to_rad(float(l[3]))
			k.scale = Vector3.ONE * float(l[4])
			root.add_child(k)
	_palms(root)


## Palms down the road's inland side, round the arena, along the river and in groves between the fields.
func _palms(root: Node3D) -> void:
	var rng := RandomNumberGenerator.new()  # (its own stream: nothing else moves when these change)
	rng.seed = 77
	var spots: Array = []
	var along := 50.0
	while along < 290.0:
		if absf(along - 216.0) > 12.0 and absf(along - 125.0) > 5.0:
			spots.append(shore_at(along, BEACH_W + 9.3))
		along += rng.randf_range(11.0, 15.0)
	for k in 12:
		var a := TAU * (k + 0.5) / 12.0
		spots.append(Vector3(26.0 + cos(a) * 23.0, 0, -163.0 + sin(a) * 23.0))
	for g in [Vector3(-20, 7, -238), Vector3(48, 8, -236), Vector3(84, 7, -206), Vector3(-70, 9, -196), Vector3(0, 8, -120), Vector3(-110, 9, -160), Vector3(66, 6, -150),
			Vector3(112, 7, -268), Vector3(20, 9, -276), Vector3(-160, 10, -250), Vector3(60, 8, -272), Vector3(150, 6, -262), Vector3(-60, 8, -262), Vector3(96, 6, -232)]:
		for k in rng.randi_range(4, 7):
			var a := rng.randf() * TAU
			spots.append(Vector3(g.x + cos(a) * g.y * rng.randf(), 0, g.z + sin(a) * g.y * 0.6 * rng.randf()))
	var lots := {"palm": [], "palm_b": [], "palm_c": []}
	for p: Vector3 in spots:
		var s := rng.randf_range(1.0, 1.35)
		var b := Basis.from_euler(Vector3(rng.randf_range(-0.06, 0.06), rng.randf() * TAU, rng.randf_range(-0.06, 0.06))).scaled(Vector3.ONE * s)
		(lots[lots.keys()[rng.randi() % 3]] as Array).append(Transform3D(b, Vector3(p.x, LAND_Y - 0.1, p.z)))
	for stem in lots:
		_many(root, stem, lots[stem])


## Many of one kit model as one batch each mesh of it.
static func _many(root: Node3D, stem: String, at: Array) -> void:
	var k := LuchaKit.kit_model(stem)
	if k == null or at.is_empty():
		return
	for mi: MeshInstance3D in ([k] if k is MeshInstance3D else []) + k.find_children("*", "MeshInstance3D", true, false):
		var local := Transform3D.IDENTITY
		var n: Node = mi
		while n != null and n != k:
			local = (n as Node3D).transform * local
			n = n.get_parent()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mi.mesh
		mm.instance_count = at.size()
		for i in at.size():
			mm.set_instance_transform(i, (at[i] as Transform3D) * local)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = stem + "_many"
		mmi.multimesh = mm
		mmi.material_override = mi.get_active_material(0)
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # (all past the sun's 60 m of shadow)
		root.add_child(mmi)
	k.free()


## A kit piece at `at`, turned by yaw, with its hang_* festoons and plant_pot_* pots,
## or a stand-in block if the piece hasn't landed.
func _place(parent: Node3D, stem: String, at: Vector3, yaw: float) -> Node3D:
	var k := LuchaKit.kit_model(stem)
	if k == null:
		var s: Array = STAND_IN.get(stem, [3.0, 3.5, 3.0, "#F2E6C8"])
		k = Node3D.new()
		k.add_child(LuchaKit.box(Vector3(s[0], s[1], s[2]), Color(str(s[3])), Vector3(0, float(s[1]) * 0.5, 0)))
		k.add_child(LuchaKit.box(Vector3(float(s[0]) + 0.4, 0.35, float(s[2]) + 0.4), Color("#D2643A"), Vector3(0, float(s[1]) + 0.17, 0)))
	k.position = at
	k.rotation.y = yaw
	parent.add_child(k)
	# Festoons between the piece's hang markers, in its own frame.
	var hangs: Array = []
	for n in k.find_children("hang_*", "Node3D", true, false):
		hangs.append(n)
	hangs.sort_custom(func(a, b): return str(a.name) < str(b.name))
	# (Festoons only on the near pieces: past 100 m a bulb is under a pixel.)
	for i in range(0, hangs.size() - 1 if at.z > -100.0 else 0, 2):
		_festoon(k, k.to_local((hangs[i] as Node3D).global_position) if k.is_inside_tree() else _local_of(k, hangs[i]),
			k.to_local((hangs[i + 1] as Node3D).global_position) if k.is_inside_tree() else _local_of(k, hangs[i + 1]), 0.25)
	# The life ring on the lifeguard tower's spot (the UI creator's).
	var ring_spot := k.find_child("ring_spot", true, false) as Node3D
	if ring_spot != null:
		var ring := LuchaKit.kit_model("life_ring")
		if ring != null:
			ring_spot.add_child(ring)
		if ring_spot is MeshInstance3D:
			(ring_spot as MeshInstance3D).mesh = null
	# Pots on its plant_pot markers (the UI creator's, each carrying its own pot).
	var turn := 0
	for n in k.find_children("plant_pot_*", "Node3D", true, false):
		if at.z < -80.0:
			if n is MeshInstance3D:
				(n as MeshInstance3D).mesh = null
			continue  # (a pot is a pixel or two out there)
		var pot := LuchaKit.kit_model("plant_pot_" + "abc"[turn % 3])
		turn += 1
		if pot != null:
			(n as Node3D).add_child(pot)
		if n is MeshInstance3D:
			(n as MeshInstance3D).mesh = null
	return k


static func _local_of(root: Node3D, n: Node3D) -> Vector3:
	var xf := Transform3D.IDENTITY
	var cur: Node = n
	while cur != null and cur != root:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf.origin


## A string of festoon bulbs (the UI creator's `festoon_bulb`, or little balls) hung
## between a and b with a sag, in `parent`'s frame.
func _festoon(parent: Node3D, a: Vector3, b: Vector3, sag: float) -> void:
	var n := maxi(3, int(a.distance_to(b) / 0.6))
	var prev := a
	for i in n + 1:
		var f := float(i) / n
		var p := a.lerp(b, f) + Vector3(0, -sag * 4.0 * f * (1.0 - f), 0)
		if i > 0:
			# The wire between two bulbs, in the parent's own frame: a thin cylinder
			# whose axis (its Y) runs from prev to p.
			var seg := LuchaKit.cyl(0.012, prev.distance_to(p), LuchaKit.INK)
			var yax := (p - prev).normalized()
			var xax := yax.cross(Vector3.BACK)
			if xax.length() < 0.01:
				xax = yax.cross(Vector3.RIGHT)
			xax = xax.normalized()
			seg.transform = Transform3D(Basis(xax, yax, xax.cross(yax)), (prev + p) * 0.5)
			parent.add_child(seg)
		if i > 0 and i < n:
			var bulb := LuchaKit.kit_model("festoon_bulb")
			if bulb != null:
				bulb.position = p
				LuchaKit.tint_part(bulb, "bulb_globe", BULBS[i % BULBS.size()])
				parent.add_child(bulb)
			else:
				parent.add_child(LuchaKit.ball(0.07, BULBS[i % BULBS.size()], p - Vector3(0, 0.08, 0)))
		prev = p


# ---------------------------------------------------------------- the sea's life

func _build_sea_life() -> void:
	var root := Node3D.new()
	root.name = "SeaLife"
	add_child(root)
	for i in SHIPS.size():
		var s: Array = SHIPS[i]
		var ship := LuchaKit.kit_model(str(s[0]))
		if ship == null:
			ship = _ship_stand_in(float(s[4]), Color(str(s[5])))
		if bool(s[6]):
			ship.rotation.y = PI
		ship.position = Vector3(float(s[1]), WATER_Y, float(s[3]))
		root.add_child(ship)
		# About a minute end to end for the big ones, a little quicker for the small.
		_ships.append([ship, s[1], s[2], _rng.randf() * TAU, 0.05 + 0.02 * (i % 3)])
	for isle in ISLES:
		var k := LuchaKit.kit_model(str(isle[0]))
		var w: float = isle[3]
		if k == null:
			k = Node3D.new()
			if str(isle[0]) == "delmar_ring_raft":
				k.add_child(LuchaKit.box(Vector3(w, 0.4, w), BOARD, Vector3(0, 0.2, 0)))
				k.add_child(LuchaKit.box(Vector3(w * 0.6, 2.6, w * 0.6), Color(str(isle[4])), Vector3(0, 1.7, 0)))
			else:
				var disc := LuchaKit.cyl(w * 0.5, 0.9, SAND, Vector3(0, 0.3, 0))
				(disc.mesh as CylinderMesh).radial_segments = 24
				k.add_child(disc)
				var palm := LuchaKit.kit_model("palm")
				if palm != null:
					palm.position = Vector3(-w * 0.15, 0.75, 0)
					k.add_child(palm)
				k.add_child(LuchaKit.box(Vector3(1.4, w * 0.5, 1.4), Color(str(isle[4])), Vector3(w * 0.18, 0.75 + w * 0.25, 0)))
		k.position = Vector3(float(isle[1]), WATER_Y, float(isle[2]))
		# The Building Maker's islands are fully modelled (Parker 11-11: "we dont want
		# cardboard cut outs in the water"), staged to read from the pier: no turning
		# them to the camera.
		root.add_child(k)
		if str(isle[0]) == "delmar_ring_raft":
			_bobbers.append([k, WATER_Y, _rng.randf() * TAU])


func _ship_stand_in(length: float, sail: Color) -> Node3D:
	var root := Node3D.new()
	root.add_child(LuchaKit.box(Vector3(length, 1.6, length * 0.25), Color("#6A4128"), Vector3(0, 0.6, 0)))
	root.add_child(LuchaKit.box(Vector3(length * 0.9, 0.3, length * 0.25), Color("#F2E6C8"), Vector3(0, 1.5, 0)))
	var masts := 2 if length > 15.0 else 1
	for m in masts:
		var mx := (m - (masts - 1) * 0.5) * length * 0.35
		root.add_child(LuchaKit.cyl(0.12, length * 0.6, POST, Vector3(mx, 1.6 + length * 0.3, 0)))
		root.add_child(LuchaKit.box(Vector3(length * 0.28, length * 0.36, 0.08), sail, Vector3(mx, 1.6 + length * 0.36, 0.1)))
	return root


func _build_clouds() -> void:
	var root := Node3D.new()
	root.name = "SeaClouds"
	add_child(root)
	for i in CLOUDS.size():
		var c: Vector4 = CLOUDS[i]
		var cloud := LuchaKit.swirl_cloud(c.w, i + 3)
		cloud.position = Vector3(c.x, c.y, c.z)
		cloud.rotation.y = deg_to_rad(_rng.randf_range(-12.0, 12.0))
		root.add_child(cloud)
		_clouds.append([cloud, c.x, c.w * 0.5])


# ---------------------------------------------------------------- mesh helpers

## A flat polygon (x, z points) at height y, facing up.
func _flat(pts: PackedVector2Array, y: float, c: Color, nm := "") -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tris := Geometry2D.triangulate_polygon(pts)
	for k in range(0, tris.size(), 3):
		_tri(st, Vector3(pts[tris[k]].x, y, pts[tris[k]].y), Vector3(pts[tris[k + 1]].x, y, pts[tris[k + 1]].y), Vector3(pts[tris[k + 2]].x, y, pts[tris[k + 2]].y), Vector3.UP)
	var mi := MeshInstance3D.new()
	if nm != "":
		mi.name = nm
	mi.mesh = st.commit()
	CelPass.paint(mi, c)
	return mi


## A solid standing on its floor-plan outline (x, z points), from y0 up to y1: its top
## and every side, flat per face (no bottom: it stands on the ground).
func _prism(outline: Array, y0: float, y1: float, c: Color) -> MeshInstance3D:
	var pts := PackedVector2Array()
	for p in outline:
		pts.append(p)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tris := Geometry2D.triangulate_polygon(pts)
	for k in range(0, tris.size(), 3):
		_tri(st, Vector3(pts[tris[k]].x, y1, pts[tris[k]].y), Vector3(pts[tris[k + 1]].x, y1, pts[tris[k + 1]].y), Vector3(pts[tris[k + 2]].x, y1, pts[tris[k + 2]].y), Vector3.UP)
	var centre := Vector2.ZERO
	for p in pts:
		centre += p
	centre /= pts.size()
	for i in pts.size():
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % pts.size()]
		var e := b - a
		var n := Vector3(e.y, 0, -e.x).normalized()
		var mid := (a + b) * 0.5
		if Vector2(n.x, n.z).dot(mid - centre) < 0.0:
			n = -n
		_quad(st, Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), n)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	CelPass.paint(mi, c)
	return mi


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void:
	_tri(st, a, b, c, n)
	_tri(st, a, c, d, n)


## One triangle facing n (Godot's front faces wind clockwise seen from the front).
static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, n: Vector3) -> void:
	if (b - a).cross(c - a).dot(n) > 0.0:
		var t := b
		b = c
		c = t
	st.set_normal(n)
	st.add_vertex(a)
	st.set_normal(n)
	st.add_vertex(b)
	st.set_normal(n)
	st.add_vertex(c)


## Bricks (or stone blocks) laid on a wall face from a to b (floor plan), y0 to y1:
## flat quads 4 mm proud of the face, in running bond, so the joints are colour and
## the ink leaves them alone (the paving law). Each goes into one of four tone lots.
const WALL_TONES := [Color("#C49A70"), Color("#B5885E"), Color("#CFA97F"), Color("#A97B55")]
func _lay_wall(lots: Array, a: Vector2, b: Vector2, y0: float, y1: float, bl: float, course: float, facing := Vector2.ZERO) -> void:
	var run := a.distance_to(b)
	var tan2 := (b - a) / run
	var n := Vector3(tan2.y, 0, -tan2.x)
	var mid := (a + b) * 0.5
	var want := facing if facing != Vector2.ZERO else mid - Vector2(58, -24)  # outward from the headland's middle
	if Vector2(n.x, n.z).dot(want) < 0.0:
		n = -n
	var tan := Vector3(tan2.x, 0, tan2.y)
	var y := y0 + 0.04
	var row := 0
	while y + course <= y1 - 0.02:
		var d := (bl * 0.5 if row % 2 == 1 else 0.0) + 0.04
		while d + bl < run:
			var c2 := a + tan2 * (d + bl * 0.5)
			var pos := Vector3(c2.x, y + course * 0.5, c2.y) + n * 0.004
			var bx := tan * (bl - 0.06)
			var bz := Vector3.UP * (course - 0.06)
			if bx.cross(n).dot(bz) < 0.0:
				bz = -bz
			(lots[_rng.randi() % 4] as Array).append(Transform3D(Basis(bx, n, bz), pos))
			d += bl
		y += course
		row += 1


func _commit_walls(parent: Node3D, lots: Array) -> void:
	for i in WALL_TONES.size():
		var xs: Array = lots[i]
		if xs.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var pm := PlaneMesh.new()
		pm.size = Vector2.ONE
		mm.mesh = pm
		mm.instance_count = xs.size()
		for k in xs.size():
			mm.set_instance_transform(k, xs[k])
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		CelPass.paint(mmi, WALL_TONES[i])
		parent.add_child(mmi)


## A bush: the kit's `bush` if delivered, else a cluster of green balls.
func _bush(parent: Node3D, at: Vector3, size: float) -> void:
	var k := LuchaKit.kit_model("bush")
	if k != null:
		k.position = at
		k.scale = Vector3.ONE * size / 0.6
		parent.add_child(k)
		return
	for i in 3:
		var r := size * _rng.randf_range(0.7, 1.0)
		parent.add_child(LuchaKit.ball(r, [Color("#4E8A34"), Color("#5E9C3C"), Color("#3F7A2E")][i], at + Vector3(_rng.randf_range(-size, size) * 0.6, r * 0.8, _rng.randf_range(-size, size) * 0.4)))
