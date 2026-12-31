class_name LuchaHudBottom
extends Node3D
## THE HUD'S BOTTOM: TWO FIGHT TAGS (Parker 12-05: "have a mirrored version of the current name/lockin
## display that shows the enemy name and instead of the lock in notification toaster it shows a constant
## round number. remove the current round number display that is in the right corner as this enemy name
## will be there instead. reduce the size of the name/lock in display to 60 percent of the current size
## before the mirroring. Also re design it from scratch"). The UI creator's kit parts (PARTS.md D4):
##
## YOURS, bottom left  hud_tag_l: a red fight-card bar, a star medallion at the outer end (red; lime
##                     while you can lock in), your climber's made name on the cream face, and the tab
##                     behind the top edge that pops up LOCK IN! (the old toaster, still held steady).
## THE ENEMY'S, right  hud_tag_r, the mirror in blue: the enemy's made name, and the tab always up with
##                     ROUND n (no tab in practice).
## Each at the old plate's 2.4 x 0.6 (KIT_SCALE). The Steam name stays top right, over the clock.
## THE FLAG GROWS WITH ITS NAME (Parker 12-05: "make the flags get longer if the names are longer, that
## way the names dont get too small"): a long name stretches the bar and its cream face toward the
## screen's middle (the medallion and the swallowtail keep their shape), so the letters stay NAME_SIZE
## tall; only when the two flags would meet do the letters shrink (_stretch, GAP_MIN).
##
## THE ENEMY: the other climber climbing now (in a round, the other fighter of the pair; in turns, the
## one whose turn it is; on your own turn, who climbs next). Between, the last enemy stays; before there
## was one, GET READY... (between) or PRACTICE (practice alone). Not on the Peak: the solo climb has its
## own HUD (PeakHud), and these tags never show there (Parker 12-05: "not for the solo mode of course").

const HUD_HALF_H := 3.8
const CORNER_MARGIN := 0.35
const KIT_SCALE := 1.44  # the old plate's 2.4, at 60%
const PLATE_HALF_W := 1.48 * KIT_SCALE  # the tag's half-width (2.96 wide) in HUD units
const PLATE_AT := Vector3(-1.4, -2.8, 0.0)  # HUD units; x and y are set each frame (_to_corners)
const LOCK_TEXT := "LOCK IN!"
const TAB_UP_Y := 0.19  # the tag's tab, up: its origin on the bar's top edge (the UI creator's numbers)
const TAB_DOWN_Y := TAB_UP_Y - 0.25  # down behind the bar, and hidden
const MY_INK := Color("#B8202C")  # your name: label red
const ENEMY_INK := Color("#2F5FB8")  # the enemy's name: the tag's blue
const TAB_NAVY := Color("#26124A")
const LAMP_RED := Color("#D8262E")
const LAMP_LIME := Color("#7CC83A")
## The Steam name of your player (online only, else ""), which LuchaUI shows top right, over the clock.
var steam_shown := ""
## THE STEADY TAB (Parker 11-09: the lock-in "was flashing oddly"): your climber must be above the line
## this long before the tab pops, and off it this long before it drops.
const LOCK_UP_S := 0.12
const LOCK_DOWN_S := 0.35
var _lock_hold := 0.0
## The stretch: on yours, model x from FACE_U0 (the face's outer end, by the medallion) to FACE_U1 (its
## inner end, where the swallowtail starts) grows; past FACE_U1 everything moves along; the enemy's is
## the mirror. GAP_MIN: the HUD units the two flags always leave between them.
const FACE_U0 := -0.90
const FACE_U1 := 1.27
const GAP_MIN := 0.6
const NAME_FILL := 0.95  # the line's height (the font's line box: capitals are about two thirds of it), of the face's
## [root, side, {MeshInstance3D: its first mesh}, the face's centre, the face's width, the stretch now]
var _tags: Array = []
var _half_w_seen := 0.0

var main: Node
var _plate: Node3D  # yours (tests read it)
var _enemy: Node3D
var _name_node: Node3D
var _enemy_name_node: Node3D
var _name_shown := ""  # what your tag says (tests read it)
var enemy_shown := ""  # what the enemy's tag says
var _face_w := 2.0
var _face_h := 0.26
var _gems: MeshInstance3D  # your star lamp
var _gems_lit := false
var _lock: Node3D  # your tab (and its face): pops up LOCK IN!
var _round_tab: Node3D  # the enemy's tab: ROUND n
var _round_text: Node3D
var _round_shown := -1
var _pop_tween: Tween
## True while the LOCK IN tab is up (tests read it).
var popped := false
var _mine_last := ""
var _enemy_last := ""
var _bf := Vector2.ZERO
var _bf_valid := false
var _bf_tab_y := 0.0
var _bf_tab_vis := false


func _init(p_main: Node) -> void:
	main = p_main
	name = "HudBottom"


func _ready() -> void:
	var mine := _build_tag("hud_tag_l", -1)
	_tags.append(mine[4])
	_plate = mine[0]
	_name_node = mine[1]
	_lock = mine[2]
	_gems = mine[3]
	var theirs := _build_tag("hud_tag_r", 1)
	_tags.append(theirs[4])
	_enemy = theirs[0]
	_enemy_name_node = theirs[1]
	_round_tab = theirs[2]
	_bf_valid = false
	# Your tab says LOCK IN! and is hidden until it pops; the enemy's says ROUND n, always up.
	var lf: Array = _tab_face(_lock)
	var lt := LuchaKit.fit_text(LOCK_TEXT, lf[1] * 1.05, lf[2] * 0.95, TAB_NAVY, LuchaKit.CREAM)
	LuchaKit.center_digits(lt)
	lt.position = lf[0]
	_lock.add_child(lt)
	_lock.position.y = TAB_DOWN_Y
	_lock.visible = false
	if _gems != null:
		CelPass.paint(_gems, LAMP_RED)
	LuchaUI.no_shadows(self)


## One tag from the kit: [root, name node, tab holder (the tab and its face, moved together), lamp].
## side -1 is yours (left), +1 the enemy's (right). A stand-in bar when the kit's part is missing.
func _build_tag(stem: String, side: int) -> Array:
	var tag := LuchaKit.kit_model(stem)
	var face: MeshInstance3D = null
	var lamp: MeshInstance3D = null
	var tab := Node3D.new()
	tab.name = "TabHold"
	tab.position = Vector3(0.30 * side, TAB_UP_Y, 0.0)
	if tag != null:
		face = tag.find_child("tag_face", true, false) as MeshInstance3D
		lamp = tag.find_child("tag_lamp", true, false) as MeshInstance3D
		tag.add_child(tab)
		for part in ["tag_tab", "tag_tab_face"]:
			var n := tag.find_child(part, true, false) as Node3D
			if n != null:
				n.owner = null  # runtime kit part, detached from its imported scene
				n.reparent(tab, false)
				n.position = Vector3.ZERO
	else:
		tag = Node3D.new()
		tag.add_child(LuchaKit.box(Vector3(2.96, 0.46, 0.06), LuchaKit.GOLD, Vector3(0, 0, -0.02)))
		face = LuchaKit.box(Vector3(2.2, 0.27, 0.04), LuchaKit.CREAM, Vector3(0.185 * -side, 0, 0.03))
		tag.add_child(face)
		tag.add_child(tab)
		tab.add_child(LuchaKit.box(Vector3(1.0, 0.18, 0.03), LuchaKit.GOLD, Vector3(0, 0.1, -0.02)))
	tag.scale = Vector3.ONE * KIT_SCALE
	tag.position = PLATE_AT * Vector3(side * -1.0, 1, 1)
	add_child(tag)
	var name_node := Node3D.new()
	var face_c := Vector3.ZERO
	var face_full := 2.16
	if face != null:
		var box := _local_aabb(face, tag)
		face_full = box.size.x
		_face_w = box.size.x * 0.92
		_face_h = box.size.y
		face_c = box.get_center() + Vector3(0, 0, box.size.z * 0.5 + 0.012)  # (the capitals centred on it: center_digits)
		name_node.position = face_c
	tag.add_child(name_node)
	var originals := {}
	for mi in tag.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh is ArrayMesh and not tab.is_ancestor_of(m):
			originals[m] = m.mesh
			_arrays_of(m.mesh)
	# Faded (a climber behind it) the tag draws in the alpha pass, sorted by centres: the face, lamp and
	# words always after the body they sit on (Parker 11-09: "why the background keep turing orange").
	for g in tag.find_children("*", "GeometryInstance3D", true, false):
		if not (g.name in [stem, "tag_tab"]):
			(g as GeometryInstance3D).sorting_offset = 0.5
	return [tag, name_node, tab, lamp, [tag, side, originals, face_c, face_full, 0.0, name_node]]


## The tab face's [centre, width, height] in the tab holder's space.
func _tab_face(tab: Node3D) -> Array:
	var tf := tab.find_child("tag_tab_face", true, false) as MeshInstance3D
	if tf == null:
		return [Vector3(0, 0.1, 0.02), 0.95, 0.15]
	var fb := _rel(tf, tab) * tf.get_aabb()
	return [fb.get_center() + Vector3(0, 0, fb.size.z * 0.5 + 0.006), fb.size.x * 0.92, fb.size.y]


## Pop the LOCK IN tab up (above the line) or drop it back behind the bar.
func _set_popped(up: bool) -> void:
	if up == popped:
		return
	popped = up
	if _pop_tween != null and _pop_tween.is_valid():
		_pop_tween.kill()
	_pop_tween = create_tween()
	_bf_valid = false
	if up:
		_lock.visible = true
		_pop_tween.tween_property(_lock, "position:y", TAB_UP_Y, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		Sound.play("lock", -10.0, 1.8)  # a little spring ding
	else:
		_pop_tween.tween_property(_lock, "position:y", TAB_DOWN_Y, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		_pop_tween.tween_callback(func() -> void: _lock.visible = false)


## The VS card's fighters go on the two tags at once: yours was blank behind the card until your first climb.
func name_fight(fighters: Array) -> void:
	var g: Game = main.game
	var mine := -1
	for i in fighters.size():
		if int(g.roster_entry(int(fighters[i].pid)).get("peer", 0)) == g.me():
			mine = i
			break
	if mine < 0:
		return  # (watching: the tags follow the climbers)
	_mine_last = str(fighters[mine].name)
	for i in fighters.size():
		if i != mine:
			_enemy_last = str(fighters[i].name)
			break


func set_name_text(s: String) -> void:
	s = s.to_upper()
	if s == _name_shown:
		return
	_name_shown = s
	_fill(0, s, MY_INK)


func set_enemy_text(s: String) -> void:
	s = s.to_upper()
	if s == enemy_shown:
		return
	enemy_shown = s
	_fill(1, s, ENEMY_INK)


## A name on its flag: the flag stretched to hold it at full height (as far as the room allows), then
## the words fitted to the face (they shrink only past that, never clipped).
func _fill(i: int, s: String, ink: Color) -> void:
	if i >= _tags.size():
		return
	var e: Array = _tags[i]
	var holder: Node3D = e[6]
	for ch in holder.get_children():
		ch.queue_free()
	var size := _face_h * NAME_FILL
	# THE WORDS' REAL WIDTH, from the font (Parker 12-05, the longest names: "there is tons of room in the
	# flags"; a guess of 0.62 of the height a letter came out a third too wide for this font).
	var per := _text_width(s, 1.0)
	var want := maxf(0.0, per * size / 0.92 - float(e[4]))
	_stretch(e, minf(want, _room()))
	if s == "":
		return
	var room_w := (float(e[4]) + float(e[5])) * 0.92
	var t := LuchaKit.poster_text(s, minf(size, room_w / maxf(per, 0.001)), ink, LuchaKit.INK, 0.02)
	LuchaKit.center_digits(t)  # (capitals on the face's middle: a label centres its whole line box)
	holder.add_child(t)
	LuchaUI.no_shadows(t)


## The width `s` takes in the kit's title font at line height `size` (HUD model units).
static var _measure_font: Font = null
static func _text_width(s: String, size: float) -> float:
	if _measure_font == null:
		_measure_font = load(LuchaKit.TITLE_FONT) if ResourceLoader.exists(LuchaKit.TITLE_FONT) else ThemeDB.fallback_font
	return _measure_font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 96).x * size / 96.0


## How far each flag may grow (model units): the two always GAP_MIN apart in the HUD's width now.
func _room() -> float:
	var half_w := _half_w_now()
	var gap := 2.0 * half_w - 2.0 * (CORNER_MARGIN + 2.0 * PLATE_HALF_W)
	return maxf(0.0, (gap - GAP_MIN) * 0.5 / KIT_SCALE)


func _half_w_now() -> float:
	var vp := get_viewport()
	if vp == null:
		return HUD_HALF_H * 16.0 / 9.0
	if main != null and main.lucha != null:
		return main.lucha.virtual_half_w  # (the HUD's own space: narrower than 16:10 it shrinks, and its edge is not the window's 1:1)
	var size := vp.get_visible_rect().size
	return HUD_HALF_H * size.x / maxf(size.y, 1.0)


## A flag mesh's own arrays, read back from the graphics card once, as the HUD is built (12-17: every new name read them
## again, in the middle of play, and each read waits for the card).
static var _flag_arrays := {}  # ArrayMesh -> [each surface's arrays]


static func _arrays_of(src: ArrayMesh) -> Array:
	if not _flag_arrays.has(src):
		var out: Array = []
		for si in src.get_surface_count():
			out.append(src.surface_get_arrays(si))
		_flag_arrays[src] = out
	return _flag_arrays[src]


## Stretch a flag by `extra` model units: its meshes rebuilt from the originals, the face's middle x
## stretched, everything past the face's inner end moved along; the name follows the face's centre.
func _stretch(e: Array, extra: float) -> void:
	if absf(extra - float(e[5])) < 0.005:
		return
	e[5] = extra
	var side: int = e[1]
	var k := 1.0 + extra / (FACE_U1 - FACE_U0)
	for mi: MeshInstance3D in (e[2] as Dictionary).keys():
		if not is_instance_valid(mi):
			continue
		var src: ArrayMesh = e[2][mi]
		if extra <= 0.0:
			mi.mesh = src
			continue
		var out := ArrayMesh.new()
		var off := mi.position.x
		for si in src.get_surface_count():
			var arrays: Array = _arrays_of(src)[si].duplicate()
			var verts: PackedVector3Array = (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
			for vi in verts.size():
				var u := -side * (verts[vi].x + off)  # (along the flag, the medallion at low u)
				if u > FACE_U1:
					u += extra
				elif u > FACE_U0:
					u = FACE_U0 + (u - FACE_U0) * k
				verts[vi].x = -side * u - off
			arrays[Mesh.ARRAY_VERTEX] = verts
			out.add_surface_from_arrays(src.surface_get_primitive_type(si), arrays)
			out.surface_set_material(si, src.surface_get_material(si))
		mi.mesh = out
	var holder: Node3D = e[6]
	holder.position = (e[3] as Vector3) + Vector3(-side * extra * 0.5, 0, 0)
	_bf_valid = false


func _set_round(n: int) -> void:
	_round_tab.visible = n > 0
	if n == _round_shown:
		return
	_round_shown = n
	if is_instance_valid(_round_text):
		_round_text.queue_free()
	_round_text = null
	if n <= 0:
		return
	var rf: Array = _tab_face(_round_tab)
	_round_text = LuchaKit.fit_text("ROUND %d" % n, rf[1], rf[2] * 0.9, LuchaKit.CREAM, LuchaKit.INK)
	LuchaKit.center_digits(_round_text)
	_round_text.position = rf[0]
	_round_tab.add_child(_round_text)
	LuchaUI.no_shadows(_round_text)


# ---------------------------------------------------------------- the tick

## LuchaUI calls this every frame the HUD shows.
func tick(delta: float) -> void:
	var g: Game = main.game
	visible = g.phase in ["turn", "round", "between"] and not g.peak_on  # (the Peak has its own HUD: PeakHud)
	if g.phase == "loading":
		_mine_last = ""  # a new match: not the last one's fighters
		_enemy_last = ""
	if not visible:
		return
	_to_corners()
	var me := g.me()
	var turns: bool = g.mode.get("live", "turns") == "turns"
	var live: Array = g.live_climbers()
	# Yours: your live climber (in turns, the one climbing if it is yours; else your highest).
	var mine: Climber = null
	for c: Climber in live:
		if c.owner_peer != me:
			continue
		if mine == null or (not turns and c.top_height() > mine.top_height()):
			mine = c
		if turns:
			break
	if mine != null:
		if mine.display_name == _enemy_last and _mine_last != "":
			_enemy_last = _mine_last  # (two on one machine: when the first locks in, the tags trade, never both the same name)
		_mine_last = mine.display_name
	elif _mine_last == "" and main.has_method("spectate_target"):
		var watched: Climber = main.spectate_target()  # (a machine with no climber of its own)
		if watched != null:
			_mine_last = watched.display_name
	set_name_text(_mine_last)
	steam_shown = steam_name(me)
	# The enemy: the highest other climber climbing now (with a climber of yours on, any other one, so a
	# couch pal on this machine counts; without, only another machine's).
	var enemy: Climber = null
	for c: Climber in live:
		if c == mine or (mine == null and c.owner_peer == me):
			continue
		if enemy == null or c.top_height() > enemy.top_height():
			enemy = c
	if enemy != null:
		_enemy_last = enemy.display_name
	elif turns and g.phase == "turn" and g.turn_i >= 0 and not g.turn_order.is_empty():
		# (your own turn in Tower: the enemy is who climbs next)
		var n: int = g.turn_order.size()
		for k in range(1, n):
			var pid: int = g.turn_order[(g.turn_i + k) % n]
			if pid != int(g.turn_order[g.turn_i]) and g.alive.get(pid, true):
				_enemy_last = str(g.player_name(pid))
				break
	var shown := _enemy_last
	if shown == "":
		shown = "PRACTICE" if g.practice else ("GET READY..." if g.phase == "between" else "")
	set_enemy_text(shown)
	# Before the VS card has named the fighters there is nothing to say: no empty tag.
	var named := g.practice or _mine_last != "" or _enemy_last != "" or g.phase != "between"
	for e: Array in _tags:
		(e[0] as Node3D).visible = named
	_set_round(0 if g.practice else maxi(g.round_n, 1))
	# The LOCK IN tab, held steady.
	var raw := mine != null and g.measure(mine) > g.line + Game.LOCK_MARGIN and mine.touches_solid()
	if raw == popped:
		_lock_hold = 0.0
	else:
		_lock_hold += delta
		if _lock_hold >= (LOCK_UP_S if raw else LOCK_DOWN_S):
			_lock_hold = 0.0
			_set_popped(raw)
	if _gems != null and popped != _gems_lit:
		_gems_lit = popped
		CelPass.paint(_gems, LAMP_LIME if popped else LAMP_RED)


## A machine's Steam name, from the lobby's member list: online only. Offline (practice,
## local play) there's none to show (Parker 11-09: practice cycled "part of the email
## address", the Windows user name the offline fallback used).
static func steam_name(peer: int) -> String:
	if Net.online and Net.members.has(peer):
		return Net.member_name(peer)
	return ""


## A mesh's box in another node's space (both may be scaled kit pieces).
static func _local_aabb(mi: Node3D, space: Node3D) -> AABB:
	var vi := mi as VisualInstance3D
	var box := vi.get_aabb() if vi != null else AABB(Vector3(-0.5, -0.5, 0), Vector3(1, 1, 0.05))
	var xf := space.global_transform.affine_inverse() * mi.global_transform if mi.is_inside_tree() and space.is_inside_tree() else _rel(mi, space)
	return xf * box


static func _rel(n: Node3D, space: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var p: Node = n
	while p != null and p != space:
		if p is Node3D:
			xf = (p as Node3D).transform * xf
		p = p.get_parent()
	return xf


func _to_corners() -> void:
	var vp := get_viewport()
	if vp == null or _plate == null:
		return
	var size := vp.get_visible_rect().size
	var half_w := _half_w_now()
	if absf(half_w - _half_w_seen) > 0.05:
		# (the window changed: the flags fit their names again in the room there is now)
		_half_w_seen = half_w
		var mine_s := _name_shown
		var theirs_s := enemy_shown
		_name_shown = "\u0001"
		enemy_shown = "\u0001"
		set_name_text(mine_s)
		set_enemy_text(theirs_s)
	_plate.position.x = -half_w + CORNER_MARGIN + PLATE_HALF_W
	# Both tags low, an eight-pixel bottom margin at any resolution (measured on yours; the enemy's is
	# its mirror, the same height).
	if main != null and main.cam != null:
		var cam: Camera3D = main.cam
		var inv := cam.global_transform.affine_inverse()
		var pb := _plate_bottom_front()
		var pp := inv * (_plate.global_transform * Vector3(0.0, pb.x, pb.y))
		if pp.z < -0.01:
			var target := inv * cam.project_position(Vector2(size.x * 0.5, size.y - 8.0), -pp.z)
			var parent_scale := (_plate.get_parent() as Node3D).global_transform.basis.get_scale().y
			_plate.position.y += (target.y - pp.y) / maxf(parent_scale, 0.0001)
	if _enemy != null:
		_enemy.position = Vector3(half_w - CORNER_MARGIN - PLATE_HALF_W, _plate.position.y, _plate.position.z)


## _bottom_front(_plate), re-measured only when the plate is rebuilt or its toaster tab moves.
func _plate_bottom_front() -> Vector2:
	var tab_y := 0.0
	var tab_vis := false
	if _lock != null and _lock.get_parent() == _plate:
		tab_y = _lock.position.y
		tab_vis = _lock.visible
	if not _bf_valid or tab_y != _bf_tab_y or tab_vis != _bf_tab_vis:
		_bf = _bottom_front(_plate)
		_bf_valid = true
		_bf_tab_y = tab_y
		_bf_tab_vis = tab_vis
	return _bf


## The bottom-front edge of a model's meshes, local to it (before its own
## transform): Vector2(lowest y, front z).
static func _bottom_front(root: Node3D) -> Vector2:
	var low := INF
	var front := -INF
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null or not m.visible:
			continue
		var xf := Transform3D.IDENTITY
		var cur: Node = m
		while cur != null and cur != root:
			if cur is Node3D:
				xf = (cur as Node3D).transform * xf
			cur = cur.get_parent()
		var bb: AABB = xf * m.mesh.get_aabb()
		low = minf(low, bb.position.y)
		front = maxf(front, bb.end.z)
	return Vector2(low if low < INF else 0.0, front if front > -INF else 0.0)
