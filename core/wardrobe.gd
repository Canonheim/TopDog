extends Node
## Saved cosmetic presets. Collision shapes and gameplay stats never change.
const Vault = preload("res://core/progress_vault.gd")
const SavePaths = preload("res://core/save_paths.gd")
## THE NEW CLIMBER (Parker 11-18: "the new character model that will replace
## defaultio"): the body every player wears.
const CLIMBER = preload("res://models/character_cufinalt.glb")
## The two old whole-body models. Their heads were stand-ins on the new climber until 12-30 (Parker: "remove the place
## holder dog heads"); the lightning lock-in still reads both models here, and SPIRAL is the practice partner.
const PUG = preload("res://models/defaultio.glb")
const SPIRAL = preload("res://models/practice_spiral_dog.glb")
## HEAD: his own first, then the masked luchador dogs (Parker 12-23), each modelled on his neck and landed by
## tools/land_head.py. A head's neck must run on into his chest at the collar bones: BOOK.md, "the heads fit".
## A head is saved and sent online as its NUMBER here. New heads go at the end; taking one out or moving one needs a
## new row in HEAD_MOVES, or every saved climber changes heads.
const HEAD_NAMES = ["MOUSTACHE", "SHAR-PEI", "GREYHOUND", "DACHSHUND", "BOXER", "GOLDEN", "XOLO", "BORZOI",
	"FOX", "HUSKY", "DONKEY", "BULLDOG", "CAT", "RAT KING", "ALLEY RAT"]
const HEAD_SCENES = [null, preload("res://models/dog_head_1.glb"), preload("res://models/dog_head_2.glb"),
	preload("res://models/dog_head_3.glb"), preload("res://models/dog_head_4.glb"), preload("res://models/dog_head_5.glb"),
	preload("res://models/dog_head_6.glb"), preload("res://models/dog_head_7.glb"),
	preload("res://models/head_fox.glb"), preload("res://models/head_husky.glb"), preload("res://models/head_donkey.glb"),
	preload("res://models/head_bulldog.glb"), preload("res://models/head_cat.glb"),
	preload("res://models/head_rat_king.glb"), preload("res://models/head_alley_rat.glb")]
## Row n: what each old number becomes when a save goes from list n to list n + 1. The save carries its list's number
## ("heads"; a save without one is list 0), so each row is applied once.
## Row 0 (12-30): PUG (1) and SPIRAL (2) came out, their wearers get MOUSTACHE; the dogs move up two.
const HEAD_MOVES = [[0, 0, 0, 1, 2, 3, 4, 5, 6, 7]]
## THE NEW CLIMBER'S COLOURS (Parker 11-18: "make the skin customization tuned for
## this model"): SKIN recolours his skin and its darker muscle lines, SPEEDO his trunks
## and their shade, each shade kept at the model's own ratio to its colour. His hair and
## moustache keep their browns. These are the four atlas colours the model is painted in.
const CLIMBER_SKIN := Color("cdaf7e")
const CLIMBER_SKIN_SHADE := Color("af9069")
const CLIMBER_SUIT := Color("423c38")
const CLIMBER_SUIT_SHADE := Color("2d2826")
const _RECOLOUR := {"cdaf7e": 0, "af9069": 1, "423c38": 2, "2d2826": 3}
## THE CHAMPION'S BELT (Parker 12-24: "if you have beaten the peak, you can equip the belt to a climber, which is just a
## cosmetic"): the summit's own belt bent round his waist (tools/make_worn_belt.py), riding on his pelvis.
const PeakUnlocks = preload("res://core/peak_unlocks.gd")
var unlocks := PeakUnlocks.new()
const BELT = preload("res://models/champion_belt_worn.glb")
const BELT_NAMES = ["NONE", "TOP DOG"]
const SKIN_NAMES = ["Porcelain", "Sand", "Honey", "Tan", "Copper", "Brown", "Deep", "Blue", "Green", "Pink"]
const SKINS = ["f6dfd1", "e5bb98", "c9905d", "af754a", "965936", "70432e", "422b25", "70cbe0", "99d06c", "ed9bc1"]
## SPEEDO: these plain colours are everyone's from the start; the numbers after them are the designs (core/speedos.gd).
## Speedos go by number in saves and online: a new plain colour can't go on the end here, it would shift every design.
const SUIT_NAMES = ["Red", "Gold", "Blue", "Turquoise", "Pink", "Purple", "Green", "Orange", "Black", "White", "Yellow"]
const SUITS = ["f52236", "ffce28", "3264e8", "19c6bd", "ef398e", "8c47c7", "74bb35", "f58125", "252333", "f7f0dc", "ffe21f"]
const SUIT_YELLOW := 10  # (the atlas has no swatch near it, "Gold" is its amber: this one takes the matte block)
const Speedos = preload("res://core/speedos.gd")
const EFFECTS = ["pickles", "confetti", "roses", "bills", "treasure", "treats", "underwear", "bullets", "pan", "food", "dog_toys", "watermelon", "luck", "autumn_leaves", "math", "sodas", "chocolates", "lipsticks", "space", "railroad_spikes", "lightning", "grass", "salt", "onions", "trash", "popcorn", "fries", "pizza_party", "sushi_roll", "breakfast_club", "pancakes", "pretzel_twist", "cheese_please", "candies", "gummy_bears", "ice_cream_social", "strawberry_fields", "citrus_splash", "banana_bonanza", "pineapple_express", "mushroom_mix", "coffee_break", "tea_time", "nuts_acorns", "game_night", "love_letters", "music_notes", "pencil_case", "playing_cards", "puzzle_pieces", "sewing_kit", "toolbox", "bats", "assorted_bugs", "pinecone_shower", "flower_power", "seashell_shuffle", "autumn_harvest", "birthday_bash", "bees", "vines", "spiders", "gold", "absolute_zero", "petrified", "ruby", "sapphire", "emerald", "quartz", "rose_quartz", "topaz", "amethyst", "crystal_caverns", "magma", "miner", "fungal", "condor", "jolly_plunder", "happy_camper", "reef_ruckus", "dusty_spurs", "boo_crew", "knight_time", "magic_trick", "reel_deal", "coin_op", "cast_party", "stage_dive", "pit_stop", "rush_hour", "fresh_fade", "jet_set", "bun_voyage", "send_noods", "hot_stuff", "you_got_crabs", "green_thumbs", "times_up", "tropic_flock", "book_worm", "solar_regent", "abyssal", "dragonhide", "midnight_bloom", "gravity_well", "hive_mind", "kintsugi", "monarch", "pow", "disco_fever", "phoenix_king", "frog_burst"]
const EFFECT_NAMES = ["Pickles", "Confetti", "Roses", "Money", "Treasure", "Treats", "Underwear", "Bullets", "Pan", "Food", "Dog Toys", "Watermelon", "Luck", "Leaves", "Math", "Sodas", "Death by Chocolate", "Lipsticks", "Space", "Railroad Spikes", "Lightning", "Grass", "Salt", "Onions", "Trash", "Popcorn", "French Fries", "Pizza Party", "Sushi Roll", "Breakfast Club", "Pancakes", "Pretzel Twist", "Cheese Please", "Candies", "Gummy Bears", "Ice Cream Social", "Strawberry Fields", "Citrus Splash", "Banana Bonanza", "Pineapple Express", "Mushroom Mix", "Coffee Break", "Tea Time", "Nuts & Acorns", "Game Night", "Love Letters", "Music Notes", "Pencil Case", "Playing Cards", "Puzzle Pieces", "Sewing Kit", "Toolbox", "Bats", "Assorted Bugs", "Pinecone Shower", "Flower Power", "Seashell Shuffle", "Autumn Harvest", "Birthday Bash", "Bees", "Vines", "Spiders", "Gold", "Absolute Zero", "Ruined", "Ruby", "Sapphire", "Emerald", "Quartz", "Rose Quartz", "Topaz", "Amethyst", "Crystaline", "Forged", "Miner", "Forest", "Condor", "Jolly Plunder", "Happy Camper", "Reef Ruckus", "Dusty Spurs", "Boo Crew", "Knight Time", "Magic Trick", "Reel Deal", "Coin Op", "Cast Party", "Stage Dive", "Pit Stop", "Rush Hour", "Fresh Fade", "Jet Set", "Bun Voyage", "Send Noods", "Hot Stuff", "You Got Crabs", "Green Thumbs", "Times Up", "Tropic Flock", "Book Worm", "Solar Regent", "Abyssal", "Dragonhide", "Midnight Bloom", "Gravity Well", "Hive Mind", "Kintsugi", "Monarch", "Pow", "Disco Fever", "Phoenix King", "Frog Burst"]
# Cosmetic tier metadata only. What must be won is core/peak_unlocks.gd's (the frogs' burst: the solo climb's).
const EFFECT_METADATA := {
	"frog_burst":{"rarity":"rare","available":true,"unlock":"peak"},
	"jolly_plunder":{"rarity":"common","available":true},
	"happy_camper":{"rarity":"common","available":true},
	"reef_ruckus":{"rarity":"common","available":true},
	"dusty_spurs":{"rarity":"common","available":true},
	"boo_crew":{"rarity":"common","available":true},
	"knight_time":{"rarity":"common","available":true},
	"magic_trick":{"rarity":"common","available":true},
	"reel_deal":{"rarity":"common","available":true},
	"coin_op":{"rarity":"common","available":true},
	"cast_party":{"rarity":"common","available":true},
	"stage_dive":{"rarity":"common","available":true},
	"pit_stop":{"rarity":"common","available":true},
	"rush_hour":{"rarity":"common","available":true},
	"fresh_fade":{"rarity":"common","available":true},
	"jet_set":{"rarity":"common","available":true},
	"bun_voyage":{"rarity":"common","available":true},
	"send_noods":{"rarity":"common","available":true},
	"hot_stuff":{"rarity":"common","available":true},
	"you_got_crabs":{"rarity":"common","available":true},
	"green_thumbs":{"rarity":"common","available":true},
	"times_up":{"rarity":"common","available":true},
	"tropic_flock":{"rarity":"common","available":true},
	"book_worm":{"rarity":"common","available":true},
	"solar_regent":{"rarity":"legendary","available":true,"attachment":"body_surface","lifetime":"persistent"},
	"abyssal":{"rarity":"legendary","available":true,"attachment":"body_surface","lifetime":"persistent"},
	"dragonhide":{"rarity":"legendary","available":true,"attachment":"body_surface","lifetime":"persistent"},
	"midnight_bloom":{"rarity":"legendary","available":true,"attachment":"body_surface","lifetime":"persistent"},
	"gravity_well":{"rarity":"legendary","available":true,"attachment":"body_surface","lifetime":"persistent"},
	"hive_mind":{"rarity":"legendary","available":true,"attachment":"body_surface","lifetime":"persistent"},
	"kintsugi":{"rarity":"legendary","available":true,"attachment":"body_surface","lifetime":"persistent"},
	"monarch":{"rarity":"legendary","available":true,"attachment":"body_surface","lifetime":"persistent"},
	"pow":{"rarity":"legendary","available":true,"attachment":"body_surface","lifetime":"persistent"},
	"disco_fever":{"rarity":"legendary","available":true,"attachment":"body_surface","lifetime":"persistent"},
	"phoenix_king":{"rarity":"legendary","available":true,"attachment":"body_surface","lifetime":"persistent"},
	"miner":{"rarity":"common","available":true},"fungal":{"rarity":"legendary","available":true,"attachment":"body_surface","lifetime":"persistent"},"condor":{"rarity":"legendary","available":true,"attachment":"body_and_tower","lifetime":"transient"},"crystal_caverns":{"rarity":"legendary","available":true,"attachment":"body_surface","lifetime":"persistent"},"magma":{"rarity":"legendary","available":true,"attachment":"body_surface","lifetime":"persistent"},"ruby":{"rarity":"legendary","available":true,"attachment":"body_surface","lifetime":"persistent"},"sapphire":{"rarity":"legendary","available":true,"attachment":"body_surface","lifetime":"persistent"},"emerald":{"rarity":"legendary","available":true,"attachment":"body_surface","lifetime":"persistent"},"quartz":{"rarity":"legendary","available":true,"attachment":"body_surface","lifetime":"persistent"},"rose_quartz":{"rarity":"legendary","available":true,"attachment":"body_surface","lifetime":"persistent"},"topaz":{"rarity":"legendary","available":true,"attachment":"body_surface","lifetime":"persistent"},"amethyst":{"rarity":"legendary","available":true,"attachment":"body_surface","lifetime":"persistent"},"petrified":{"rarity":"legendary","available":true,"attachment":"body_surface","lifetime":"persistent"},"gold":{"rarity":"legendary","available":true,"attachment":"body_surface","lifetime":"persistent"},"absolute_zero":{"rarity":"legendary","available":true,"attachment":"body_surface","lifetime":"persistent"},"spiders":{"rarity":"legendary","available":true,"attachment":"body_and_tower","lifetime":"persistent"}, "vines":{"available":true,"attachment":"body_surface","lifetime":"persistent"}, "bees":{"rarity":"common","available":true}, "popcorn":{"rarity":"common","available":true}, "fries":{"rarity":"common","available":true}, "pizza_party":{"rarity":"common","available":true}, "sushi_roll":{"rarity":"common","available":true}, "breakfast_club":{"rarity":"common","available":true}, "pancakes":{"rarity":"common","available":true}, "pretzel_twist":{"rarity":"common","available":true}, "cheese_please":{"rarity":"common","available":true}, "candies":{"rarity":"common","available":true}, "gummy_bears":{"rarity":"common","available":true}, "ice_cream_social":{"rarity":"common","available":true}, "strawberry_fields":{"rarity":"common","available":true}, "citrus_splash":{"rarity":"common","available":true}, "banana_bonanza":{"rarity":"common","available":true}, "pineapple_express":{"rarity":"common","available":true}, "mushroom_mix":{"rarity":"common","available":true}, "coffee_break":{"rarity":"common","available":true}, "tea_time":{"rarity":"common","available":true}, "nuts_acorns":{"rarity":"common","available":true}, "game_night":{"rarity":"common","available":true}, "love_letters":{"rarity":"common","available":true}, "music_notes":{"rarity":"common","available":true}, "pencil_case":{"rarity":"common","available":true}, "playing_cards":{"rarity":"common","available":true}, "puzzle_pieces":{"rarity":"common","available":true}, "sewing_kit":{"rarity":"common","available":true}, "toolbox":{"rarity":"common","available":true}, "bats":{"rarity":"common","available":true}, "assorted_bugs":{"rarity":"common","available":true}, "pinecone_shower":{"rarity":"common","available":true}, "flower_power":{"rarity":"common","available":true}, "seashell_shuffle":{"rarity":"common","available":true}, "autumn_harvest":{"rarity":"common","available":true}, "birthday_bash":{"rarity":"common","available":true}, "railroad_spikes":{"rarity":"rare","available":true,"attachment":"limbs"}, "lightning":{"available":true,"attachment":"highest_body_surface","lifetime":"transient"}}
const ATTACHED_EFFECTS := ["railroad_spikes", "lightning", "vines", "spiders", "gold", "absolute_zero", "petrified", "ruby", "sapphire", "emerald", "quartz", "rose_quartz", "topaz", "amethyst", "crystal_caverns", "magma", "fungal", "condor", "solar_regent", "abyssal", "dragonhide", "midnight_bloom", "gravity_well", "hive_mind", "kintsugi", "monarch", "pow", "disco_fever", "phoenix_king"]
var profiles: Array = []
var selected := 0
var save_error := ""

func _ready() -> void:
	load_profiles()

func clean(value: Variant) -> Dictionary:
	var p: Dictionary = value if value is Dictionary else {}
	# Standalone Cherry Bomb was retired into the ice-cream collection.
	var effect: Variant = p.get("effect", "confetti")
	if effect == "cherry_bomb": effect = "ice_cream_social"
	if effect == "rainbow_quartz": effect = "quartz"
	return {"head": clampi(int(p.get("head", 0)), 0, HEAD_NAMES.size()-1), "skin": clampi(int(p.get("skin", 1)), 0, SKINS.size()-1), "speedo": clampi(int(p.get("speedo", 0)), 0, SUITS.size() + Speedos.DESIGNS.size() - 1), "effect": effect if effect in EFFECTS else "confetti", "belt": clampi(int(p.get("belt", 0)), 0, BELT_NAMES.size()-1)}

func load_profiles() -> void:
	profiles.clear()
	var record: Dictionary = Vault.instance().data.get("wardrobe",{}).duplicate(true)
	_move_heads(record)
	var saved = record.get("profiles",[])
	if saved is Array:
		for p in saved.slice(0,100): profiles.append(clean(p))
	selected = int(record.get("selected",0))
	if profiles.is_empty():
		profiles.append(clean({}))
	selected = clampi(selected, 0, profiles.size()-1)

## An older save's head numbers brought up to today's list, and nothing else touched. Written straight back with the list's
## number; if that write fails the save is still the old one, and the next start does it again.
func _move_heads(record: Dictionary) -> void:
	var list: Variant = record.get("heads", 0)
	var at: int = maxi(0, list) if list is int else 0
	if at >= HEAD_MOVES.size() or not record.get("profiles") is Array:
		return
	var moved: Array = record.profiles.duplicate(true)
	for p in moved:
		if p is Dictionary and p.has("head"):
			var head := int(p.head)
			for i in range(at, HEAD_MOVES.size()):
				head = HEAD_MOVES[i][clampi(head, 0, HEAD_MOVES[i].size() - 1)]
			p.head = head
	record.profiles = moved
	record.heads = HEAD_MOVES.size()
	Vault.instance().save_section("wardrobe", "", record)

func save() -> bool:
	var ok: bool = Vault.instance().save_section("wardrobe","",{"profiles":profiles,"selected":selected,"heads":HEAD_MOVES.size()})
	save_error = "" if ok else "Could not verify or save climbers."
	return ok

func for_slot(slot: int) -> Dictionary:
	var p: Dictionary = profiles[posmod(selected + slot, profiles.size())].duplicate(true)
	# (a save carried over from another machine: only what this player has won goes into a match)
	if not unlocks.has_effect(str(p.effect)):
		p.effect = "confetti"
	if int(p.belt) > 0 and not unlocks.has_belt():
		p.belt = 0
	if not speedo_open(int(p.speedo)):
		p.speedo = 0
	return p


## THE DESIGNS' DOOR. DAN: call open_speedo("classic_hearts") (an id from core/speedos.gd) for each design a player has
## won, at the start of the game and when it is won; it then shows in the customise screen and goes into matches. Nothing
## calls it yet, and nothing here is saved: where a win is kept, and what wins it, is yours ("unlock" in the table).
var _open_speedos := {}


func open_speedo(id: String) -> void:
	if Speedos.number(id) >= 0:
		_open_speedos[id] = true


## May this player pick this speedo? The plain colours always; a design once it has been opened.
func speedo_open(number: int) -> bool:
	var row: Dictionary = Speedos.design(number)
	return number < SUITS.size() if row.is_empty() else _open_speedos.has(row.id)


## The numbers the customise screen offers, in order.
func speedo_choices() -> Array:
	return range(SUITS.size() + Speedos.DESIGNS.size()).filter(speedo_open)


func speedo_name(number: int) -> String:
	var row: Dictionary = Speedos.design(number)
	return SUIT_NAMES[number] if row.is_empty() else str(row.name)

func model(_p: Dictionary) -> PackedScene:
	return CLIMBER

## Dress a built climber (each of its bodies in turn) or a whole model (the wardrobe's
## preview, the podium) in a look: the chosen head, and the skin and suit recoloured.
## Only mesh resources change: pieces, poses and collision stay the body's.
func apply(root: Node, value: Dictionary) -> void:
	var p := clean(value)
	var skin: Dictionary = AtlasPalette.swatch(Color(SKINS[p.skin]))
	var design: Dictionary = Speedos.design(p.speedo)
	var suit: Dictionary
	if design.is_empty() and p.speedo != SUIT_YELLOW:
		suit = AtlasPalette.swatch(Color(SUITS[p.speedo]))
	else:
		var plain := Color(str(design.base) if not design.is_empty() else str(SUITS[SUIT_YELLOW]))
		suit = {"color": plain, "uv": AtlasPalette.matte_uv(plain)}
	var uvs: Array = [
		skin.uv,
		AtlasPalette.matte_uv(_shade(skin.color, CLIMBER_SKIN, CLIMBER_SKIN_SHADE)),
		suit.uv,
		AtlasPalette.matte_uv(_shade(suit.color, CLIMBER_SUIT, CLIMBER_SUIT_SHADE) if design.is_empty() else Color(str(design.trim))),
	]
	_dress(root, p, uvs, "%d:%d" % [p.skin, p.speedo])


## base darkened the way the model darkens `own` into `own_shade`, channel by channel.
static func _shade(base: Color, own: Color, own_shade: Color) -> Color:
	return Color(base.r * own_shade.r / own.r, base.g * own_shade.g / own.g, base.b * own_shade.b / own.b)


func _dress(node: Node, p: Dictionary, uvs: Array, key: String) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		# The piece's own mesh, kept the first time, so a second dressing starts from it.
		if not mi.has_meta("dress_src"):
			mi.set_meta("dress_src", mi.mesh)
		var src: Mesh = mi.get_meta("dress_src")
		var head: int = p.head
		if mi.name == "Head" and head > 0:
			mi.mesh = _head_mesh(head)  # a worn head keeps its own colours
		elif src != null:
			mi.mesh = _recoloured(src, uvs, key, int(p.speedo) - Speedos.FIRST)
		for si in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(si)
			if m is StandardMaterial3D:
				mi.set_surface_override_material(si, CelPass.material_for(m, mi.mesh, si))
			if mi.mesh.has_meta("speedo_design"):
				mi.set_surface_override_material(si, Speedos.material(Speedos.DESIGNS[mi.mesh.get_meta("speedo_design")]))
		if mi.name == "Pelvis":
			_belt(mi, int(p.belt) > 0)
	for child in node.get_children():
		if not child.has_meta("champion_belt"):
			_dress(child, p, uvs, key)


## THE BENDING NECK (12-30): a dog head's mesh carries two shapes, neck_a and neck_b (Top Dog Kit/head_fit/src/neck_bend.py),
## which together turn its neck's foot back to the chest by the head's tilt, and less and less up to the mask. His own
## head has none and is left alone. Written only when the tilt has changed.
static func bend_neck(head: MeshInstance3D, chest: Node3D) -> void:
	if head.mesh == null or head.get_blend_shape_count() < 2:
		return
	var across := (chest.global_basis.inverse() * head.global_basis).x
	var tilt := atan2(across.y, across.x)
	const SMALL := 100.0  # the shapes are kept this many times too small, so they add nothing to the mesh's box
	if absf(head.get_blend_shape_value(0) / SMALL + sin(tilt)) > 0.002:
		head.set_blend_shape_value(0, -sin(tilt) * SMALL)
		head.set_blend_shape_value(1, (cos(tilt) - 1.0) * SMALL)


static var _belt_mesh: Mesh = null
static var _belt_at := Transform3D.IDENTITY  # in the model's own metres
static var _pelvis_at := Transform3D.IDENTITY


## Put the belt on his pelvis, or take it off.
static func _belt(pelvis: MeshInstance3D, on: bool) -> void:
	var worn: MeshInstance3D = null
	for ch in pelvis.get_children():
		if ch.has_meta("champion_belt"):
			worn = ch
	if not on:
		if worn != null:
			pelvis.remove_child(worn)
			worn.queue_free()
		return
	if worn != null:
		return
	if _belt_mesh == null:
		var scene: Node = BELT.instantiate()
		var piece := scene.find_child("ChampionBelt", true, false) as MeshInstance3D
		_belt_mesh = piece.mesh
		_belt_at = _in_model(piece, scene)
		scene.free()
		var body: Node = CLIMBER.instantiate()
		_pelvis_at = _in_model(body.find_child("Pelvis", true, false), body)
		body.free()
	worn = MeshInstance3D.new()
	worn.name = "ChampionBelt"
	worn.set_meta("champion_belt", true)
	worn.mesh = _belt_mesh
	worn.material_override = CelPass.one()
	worn.transform = _pelvis_at.affine_inverse() * _belt_at
	pelvis.add_child(worn)


static func _in_model(node: Node3D, root: Node) -> Transform3D:
	var t := node.transform
	var up := node.get_parent()
	while up != null and up != root:
		if up is Node3D:
			t = (up as Node3D).transform * t
		up = up.get_parent()
	return t


static var _heads := {}


static func _head_mesh(i: int) -> Mesh:
	if not _heads.has(i):
		var scene: Node = (HEAD_SCENES[i] as PackedScene).instantiate()
		var piece := scene.find_child("Head", true, false) as MeshInstance3D
		_heads[i] = piece.mesh if piece != null else null
		scene.free()
	return _heads[i]


## Each source mesh's vertices sorted once by the atlas colour under them (-1: keep),
## then one recoloured copy per look, shared by everyone wearing it.
static var _classes := {}
static var _looks := {}
static var _atlas: Image = null


## layer: the design worn, below 0 for a plain colour.
static func _recoloured(src: Mesh, uvs: Array, key: String, layer: int) -> Mesh:
	var look_key := "%d|%s" % [src.get_instance_id(), key]
	if _looks.has(look_key):
		return _looks[look_key]
	var classes: Array = _classes_of(src)
	var out: Mesh = src
	if not classes.is_empty():
		var made := ArrayMesh.new()
		# UV recolouring preserves geometry: let fitted cosmetics use its CPU bake.
		made.set_meta("lock_geometry_source",src.resource_path)
		for si in src.get_surface_count():
			var cls: PackedInt32Array = classes[si]
			var patterned := layer >= 0 and cls.has(2)  # (only the pelvis has any suit)
			var arrays := Speedos.cloth(src, si, cls) if patterned else src.surface_get_arrays(si)
			var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
			if patterned:
				made.set_meta("speedo_design", layer)
				var uv2: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2]
				for i in uv2.size():
					if uv2[i].y >= 0.0:
						uv2[i].y += layer
						uv[i] = uvs[2]
				arrays[Mesh.ARRAY_TEX_UV2] = uv2
			for i in cls.size():  # (a corner the cloth repeats comes after these, already done)
				if cls[i] >= 0:
					uv[i] = uvs[cls[i]]
			arrays[Mesh.ARRAY_TEX_UV] = uv
			made.add_surface_from_arrays(src.surface_get_primitive_type(si), arrays)
			made.surface_set_material(si, src.surface_get_material(si))
		out = made
	_looks[look_key] = out
	return out


static func _classes_of(src: Mesh) -> Array:
	var id := src.get_instance_id()
	if _classes.has(id):
		return _classes[id]
	if _atlas == null:
		_atlas = CelPass.ATLAS.get_image()
		if _atlas.is_compressed():
			_atlas.decompress()
	var w := _atlas.get_width()
	var h := _atlas.get_height()
	var out: Array = []
	var any := false
	for si in src.get_surface_count():
		var arrays := src.surface_get_arrays(si)
		var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] if arrays[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
		var cls := PackedInt32Array()
		cls.resize(uv.size())
		for i in uv.size():
			var px := _atlas.get_pixel(clampi(int(uv[i].x * w), 0, w - 1), clampi(int(uv[i].y * h), 0, h - 1))
			cls[i] = int(_RECOLOUR.get(px.to_html(false), -1))
			any = any or cls[i] >= 0
		out.append(cls)
	if not any:
		out = []
	_classes[id] = out
	return out
