extends RefCounted
## One of these, the wardrobe's own: Wardrobe.unlocks.
## WHAT THE CLIMB GIVES YOU (Parker 12-24: "add unlocks for getting to each area in the solo mode, so like if you get to
## the frog oasis, you unlock a frog burst lock in, that sort of thing. Oh and make it so in the customizations screen,
## if you have beaten the peak, you can equip the belt to a climber, which is just a cosmetic").
## Every area can have its own lock-in, won for good by getting there. Ours came out 12-30 but for the frogs' (Parker: "dan
## made some of his own, other than the frog one, take ours out"). DAN: put your effect's id in an area's first field. Every
## place reached is still saved, so whoever has been there has it at once. "" gives nothing. And the summit's belt is won by beating
## it. A climb made before there were unlocks counts: the best height says which areas it reached.
const SavePaths = preload("res://core/save_paths.gd")
const PEAK_SAVE := "user://peak.cfg"  # (Peak.SAVE_PATH; not preloaded: the wardrobe loads before the mountain)
## the place -> [its lock-in ("" for none), the place's name as the player knows it, metres up where it starts]
const REWARDS := {
	"a0": ["", "LA ESTACIÓN", -INF],
	"a1": ["", "LA MINA VIEJA", 12.0],
	"a2": ["", "LAS AGUAS NEGRAS", 92.0],
	"a3": ["", "LA GRUTA DE CRISTAL", 178.0],
	"a4": ["", "EL JARDÍN DE HONGOS", 278.0],
	"a5": ["", "EL TEMPLO DEL PRIMER PERRO", 378.0],
	"a6": ["", "LA CHIMENEA", 486.0],
	"a7": ["", "LOS RISCOS DEL VIENTO", 590.0],
	"a8": ["", "EL TELEFÉRICO", 692.0],
	"a9": ["", "EL GLACIAR", 792.0],
	"a10": ["", "LA CRESTA DE LA TORMENTA", 892.0],
	"a11": ["", "LA CUMBRE", 968.0],
	"oasis": ["frog_burst", "LOS BAÑOS DE LAS RANAS", INF],
}
var _path := ""
var _peak_path := PEAK_SAVE
var _earned := {}
var _belt := false
var _loaded := false


func _file() -> String:
	return _path if _path != "" else "user://peak_unlocks.cfg"  # (beside the climb's own save: a new build folder lost the frogs' burst)


## A test's own files, never the player's ("" puts his back).
func use_files(unlocks: String, climb: String) -> void:
	_path = unlocks
	_peak_path = climb if climb != "" else PEAK_SAVE
	_loaded = false


func reload() -> void:
	_loaded = false


func earned() -> Dictionary:
	if _loaded:
		return _earned
	_loaded = true
	_earned = {}
	_belt = false
	var cf := ConfigFile.new()
	if cf.load(_file()) == OK or (_path == "" and cf.load(SavePaths.settings("peak_unlocks.cfg")) == OK):  # (an older build kept it by the exe)
		var saved: Variant = cf.get_value("unlocks", "places", [])
		if saved is Array:
			for id in saved:
				if REWARDS.has(str(id)):
					_earned[str(id)] = true
	# The climbs from before the unlocks.
	var climb := ConfigFile.new()
	if climb.load(_peak_path) == OK:
		var best := float(climb.get_value("peak", "best_m", 0.0))
		if int(climb.get_value("peak", "summits", 0)) > 0:
			best = 5000.0
			_belt = true
		for id in REWARDS:
			if best >= float(REWARDS[id][2]):
				_earned[id] = true
	return _earned


## Getting there: true the first time (so the game can say so).
func earn(place: String) -> bool:
	if not REWARDS.has(place) or earned().has(place):
		return false
	_earned[place] = true
	var cf := ConfigFile.new()
	cf.set_value("unlocks", "places", _earned.keys())
	SavePaths.write(cf, _file())
	return true


## The place that gives a lock-in, "" for one everybody has.
func place_of(effect: String) -> String:
	for id in REWARDS:
		if effect != "" and REWARDS[id][0] == effect:
			return id
	return ""


func has_effect(effect: String) -> bool:
	var place := place_of(effect)
	return place == "" or earned().has(place)


## The belt: the Peak beaten at least once.
func has_belt() -> bool:
	earned()  # (read with the places, once: it opened the climb's save from the disk at every ask)
	return _belt


## THE NEXT REWARD (Parker 12-30, of the title card's "coming soon": "put in the next reward thing"): the lowest place not
## yet won, then the belt, then the frogs' baths. [its lock-in ("" = the belt), how it is won], or [] with everything won.
func next_reward() -> Array:
	for id in REWARDS:
		var from := float(REWARDS[id][2])
		if earned().has(id) or from == INF or REWARDS[id][0] == "":
			continue
		return [REWARDS[id][0], "START THE SOLO CLIMB" if from == -INF else "REACH %d M IN SOLO" % int(from)]
	if not has_belt():
		return ["", "BEAT THE PEAK IN SOLO"]
	return [] if earned().has("oasis") else [REWARDS.oasis[0], "FIND THE FROGS IN SOLO"]
