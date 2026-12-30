extends RefCounted
## THE SPEEDO DESIGNS (Parker 12-30): fifty patterned speedos beside the plain colours. The speedo's shape is never
## touched: a design is only a picture on the cloth. All fifty are layers of ONE sheet (palette/speedo_sheet.png, drawn
## by Top Dog Kit\speedos\make_sheet.py) on one shared material; the flat-out pattern of the cloth is
## palette/speedo_map.tres (make_uv.py). SOLID GOLD alone wears its own shader, for its moving shine.
##
## A speedo is saved and sent as a NUMBER: 0 to 10 the plain colours (Wardrobe.SUITS), then FIRST onward this table in
## its order. So never reorder or remove a row, here or there; new designs go at the end of this table.
##
## "unlock": empty on every one for now. DAN assigns the unlocks. While it is empty nobody can pick the design in the
## customise screen; Wardrobe.open_speedo(id) is the one way in.
## "base" is the cloth's main colour (its fallback on the atlas), "trim" the piping round the legs and the waist.
const FIRST := 11
const DESIGNS: Array[Dictionary] = [
	{"id": "classic_hearts", "name": "Classic Hearts", "base": "fff0d4", "trim": "b63149", "unlock": ""},
	{"id": "solid_gold", "name": "Solid Gold", "base": "ff9d2a", "trim": "8e6314", "unlock": ""},
	{"id": "leopard", "name": "Leopard", "base": "e49a5f", "trim": "533421", "unlock": ""},
	{"id": "el_enmascarado", "name": "El Enmascarado", "base": "1a8e8b", "trim": "e79e43", "unlock": ""},
	{"id": "polka_party", "name": "Polka Party", "base": "4151a1", "trim": "ffb453", "unlock": ""},
	{"id": "big_top", "name": "Big Top", "base": "fff0d4", "trim": "d9932a", "unlock": ""},
	{"id": "sailor", "name": "Ahoy", "base": "fff0d4", "trim": "b63149", "unlock": ""},
	{"id": "finish_line", "name": "Finish Line", "base": "fff0d4", "trim": "b63149", "unlock": ""},
	{"id": "lumberjack", "name": "Lumberjack", "base": "ae3046", "trim": "31232e", "unlock": ""},
	{"id": "argyle", "name": "Country Club", "base": "315a7f", "trim": "f3dcb3", "unlock": ""},
	{"id": "zebra", "name": "Zebra", "base": "fff0d4", "trim": "302634", "unlock": ""},
	{"id": "tiger", "name": "Tiger", "base": "ff8534", "trim": "302634", "unlock": ""},
	{"id": "cow", "name": "Holy Cow", "base": "fff0d4", "trim": "b63149", "unlock": ""},
	{"id": "hot_pants", "name": "Hot Pants", "base": "31233a", "trim": "ff492a", "unlock": ""},
	{"id": "thunder_thighs", "name": "Thunder Thighs", "base": "493a88", "trim": "ffb62a", "unlock": ""},
	{"id": "superstar", "name": "Superstar", "base": "ff5789", "trim": "ffa849", "unlock": ""},
	{"id": "papel_picado", "name": "Papel Picado", "base": "ffdcb1", "trim": "b43275", "unlock": ""},
	{"id": "serape", "name": "Serape", "base": "aa2d4c", "trim": "18857f", "unlock": ""},
	{"id": "sugar_skull", "name": "Sugar Skull", "base": "442b60", "trim": "ff7c2a", "unlock": ""},
	{"id": "prickly", "name": "Prickly", "base": "ffad82", "trim": "2e8b5a", "unlock": ""},
	{"id": "hot_stuff", "name": "Hot Stuff", "base": "ffbe85", "trim": "c42b43", "unlock": ""},
	{"id": "holy_guacamole", "name": "Holy Guacamole", "base": "ff949e", "trim": "3c6b44", "unlock": ""},
	{"id": "taco_tuesday", "name": "Taco Tuesday", "base": "417ab4", "trim": "ff9b53", "unlock": ""},
	{"id": "pineapple", "name": "Pineapple", "base": "ff9e3f", "trim": "418851", "unlock": ""},
	{"id": "going_bananas", "name": "Going Bananas", "base": "4ca697", "trim": "ffb43f", "unlock": ""},
	{"id": "watermelon", "name": "Watermelon", "base": "ff4b5a", "trim": "2a7c4a", "unlock": ""},
	{"id": "flamingo", "name": "Flamingo", "base": "7fd4b6", "trim": "ff577f", "unlock": ""},
	{"id": "palm_sunset", "name": "Playa Sunset", "base": "ff7c53", "trim": "442b60", "unlock": ""},
	{"id": "big_waves", "name": "Big Waves", "base": "2a5a97", "trim": "fff0d4", "unlock": ""},
	{"id": "shark_attack", "name": "Shark Attack", "base": "6c7f92", "trim": "3c4e62", "unlock": ""},
	{"id": "goldfish", "name": "Goldfish", "base": "52a0d4", "trim": "ff682a", "unlock": ""},
	{"id": "rubber_ducky", "name": "Rubber Ducky", "base": "5387d4", "trim": "ffb43f", "unlock": ""},
	{"id": "x_ray", "name": "X-Ray", "base": "233052", "trim": "7fbeff", "unlock": ""},
	{"id": "good_boy", "name": "Good Boy", "base": "ad4f49", "trim": "fff0d4", "unlock": ""},
	{"id": "full_breakfast", "name": "Full Breakfast", "base": "7faae1", "trim": "ff972a", "unlock": ""},
	{"id": "pepperoni", "name": "Pepperoni", "base": "ffa953", "trim": "956527", "unlock": ""},
	{"id": "sprinkles", "name": "Sprinkles", "base": "ff7695", "trim": "9e7249", "unlock": ""},
	{"id": "camo", "name": "Hide and Seek", "base": "7f915e", "trim": "534931", "unlock": ""},
	{"id": "tuxedo", "name": "Black Tie", "base": "3a3445", "trim": "fff0d4", "unlock": ""},
	{"id": "denim", "name": "Double Denim", "base": "4c6f9e", "trim": "344f73", "unlock": ""},
	{"id": "galaxy", "name": "Out of This World", "base": "3a2360", "trim": "61b4ff", "unlock": ""},
	{"id": "high_roller", "name": "High Roller", "base": "2a855e", "trim": "ffa849", "unlock": ""},
	{"id": "full_house", "name": "Full House", "base": "732a4c", "trim": "ffa849", "unlock": ""},
	{"id": "caution", "name": "Caution", "base": "ffac2a", "trim": "302634", "unlock": ""},
	{"id": "brick_house", "name": "Brick House", "base": "a65345", "trim": "7f7c7c", "unlock": ""},
	{"id": "barrel", "name": "Over a Barrel", "base": "a1784e", "trim": "5e4521", "unlock": ""},
	{"id": "frog", "name": "Ribbit", "base": "579e53", "trim": "2a7349", "unlock": ""},
	{"id": "honeycomb", "name": "Honeycomb", "base": "ff972a", "trim": "493121", "unlock": ""},
	{"id": "ugly_sweater", "name": "Ugly Sweater", "base": "a83a49", "trim": "2a7353", "unlock": ""},
	{"id": "bullseye", "name": "Bullseye", "base": "ffc19e", "trim": "b63149", "unlock": ""},
]
const GOLD_ID := "solid_gold"
const SHEET := "res://palette/speedo_sheet.png"
const MAP := "res://palette/speedo_map.tres"
const SUIT_SHADER := "res://shaders/cel/cel-shader-suit.gdshader"
const GOLD_SHADER := "res://shaders/cel/cel-shader-suit-gold.gdshader"

static var _materials := {}  # is it the gold one -> the shared material
static var _cloth := {}  # a pelvis mesh -> its arrays with the cloth laid out (UV2)


## The row for a saved number, or an empty dictionary for a plain colour.
static func design(number: int) -> Dictionary:
	var i := number - FIRST
	return DESIGNS[i] if i >= 0 and i < DESIGNS.size() else {}


## The saved number of a design, -1 if there is no such id.
static func number(id: String) -> int:
	for i in DESIGNS.size():
		if DESIGNS[i].id == id:
			return FIRST + i
	return -1


## One material for the whole sheet, a second for SOLID GOLD: made the first time somebody wears one, then shared.
static func material(row: Dictionary) -> ShaderMaterial:
	var gold: bool = row.id == GOLD_ID
	if not _materials.has(gold):
		var m := CelPass.one().duplicate() as ShaderMaterial
		m.shader = load(GOLD_SHADER if gold else SUIT_SHADER)
		m.resource_name = "SPEEDO_GOLD" if gold else "SPEEDO"
		if not gold:
			m.set_shader_parameter("suit_sheet", load(SHEET))
		_materials[gold] = m
	return _materials[gold]


## The surface's arrays with the cloth laid out for layer 0: UV2 on the suit's faces, y below 0 everywhere else.
## A corner where the layout is cut (the hidden crotch, one line down a hip) is given twice at the same place: no face
## moves. `classes` is the wardrobe's sort of the vertices, 2 the suit.
static func cloth(src: Mesh, surface: int, classes: PackedInt32Array) -> Array:
	var key := "%d:%d" % [src.get_instance_id(), surface]
	if not _cloth.has(key):
		_cloth[key] = _lay_out(src, surface, classes)
	var arrays: Array = (_cloth[key] as Array).duplicate()
	for slot in [Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2]:  # the two the wardrobe writes on: each look its own
		arrays[slot] = arrays[slot].duplicate()
	return arrays


static func _lay_out(src: Mesh, surface: int, classes: PackedInt32Array) -> Array:
	var arrays := src.surface_get_arrays(surface)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var tris: PackedFloat32Array = load(MAP).get_meta("tris")
	var count := tris.size() / 15
	var own := verts.size()
	var uv2 := PackedVector2Array()
	uv2.resize(verts.size())
	uv2.fill(Vector2(0.0, -1.0))
	var copy_of := PackedInt32Array()  # the vertices added, each the number of the one it repeats
	var placed := {}  # vertex -> [[its place on the cloth, the number to use], ...]
	var guess := 0
	for f in range(0, index.size(), 3):
		if classes[index[f]] != 2:
			continue
		var centre := (verts[index[f]] + verts[index[f + 1]] + verts[index[f + 2]]) / 3.0
		var row := -1
		var nearest := 0.001
		for k in count:  # (the map is in the model's own order: the first try is nearly always it)
			var t := (guess + k) % count
			var o := t * 15
			var d := centre.distance_to(Vector3(tris[o] + tris[o + 5] + tris[o + 10], tris[o + 1] + tris[o + 6] + tris[o + 11], tris[o + 2] + tris[o + 7] + tris[o + 12]) / 3.0)
			if d < nearest:
				nearest = d
				row = t
				if d < 0.00005:
					break
		if row < 0:
			push_warning("Speedo cloth: a face of the suit is not on the map; run make_uv.py")
			continue
		guess = (row + 1) % count
		for c in 3:
			var v := index[f + c]
			var at := Vector2.ZERO
			var best := INF
			for q in 3:
				var o := row * 15 + q * 5
				var d := verts[v].distance_squared_to(Vector3(tris[o], tris[o + 1], tris[o + 2]))
				if d < best:
					best = d
					at = Vector2(tris[o + 3], tris[o + 4])
			var use := -1
			for p in placed.get(v, []):
				if (p[0] as Vector2).distance_squared_to(at) < 1e-8:
					use = p[1]
			if use < 0:
				if placed.has(v):
					use = own + copy_of.size()
					copy_of.append(v)
					uv2.append(at)
				else:
					use = v
					placed[v] = []
					uv2[v] = at
				placed[v].append([at, use])
			index[f + c] = use
	for slot in Mesh.ARRAY_MAX:
		if slot == Mesh.ARRAY_INDEX or slot == Mesh.ARRAY_TEX_UV2 or arrays[slot] == null:
			continue
		var data = arrays[slot]
		var width: int = data.size() / own
		for v in copy_of:
			for w in width:
				data.append(data[v * width + w])
		arrays[slot] = data
	arrays[Mesh.ARRAY_INDEX] = index
	arrays[Mesh.ARRAY_TEX_UV2] = uv2
	return arrays
