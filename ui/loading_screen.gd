extends Control
## THE LOADING SCREEN (Parker 12-17: "re make that using our better process so it looks nicer"): a lucha
## poster of real kit pieces under the game's own ink, in its own small world. The pad in the middle plays
## through the controls: a button goes down, the stick aims, the tag that says what it does lifts up. The bar
## is a championship belt, the pug riding it as far as the work has got.
## Shared by the star wipe (game/main.gd) and the match's own load (game/match_effect_preloader.gd).
## Progress is completed work, never an elapsed-time estimate.
## The set is built when the card shows and freed when it hides, so it costs nothing in play.
const MIN_DISPLAY_MS := 2500
const NAVY := Color("#1B1857")
const FOV := 30.0
const HALF_H := 4.5  # the picture is 16 x 9 of these; a narrower window sees more above and below
const LIMB_S := 1.9  # a limb's turn in the demonstration: down, aim, let go
const EXTRA_S := 1.0
const LIMBS := [["arm_l", "LEFT HAND", "icon_glove"], ["leg_l", "LEFT FOOT", "icon_boot"], ["arm_r", "RIGHT HAND", "icon_glove"], ["leg_r", "RIGHT FOOT", "icon_boot"]]
const FACE_TINTS := {JOY_BUTTON_A: Color("#38B347"), JOY_BUTTON_B: Color("#E6292E"), JOY_BUTTON_X: Color("#2979F2"), JOY_BUTTON_Y: Color("#F2B41E")}
const PAD_PARTS := {JOY_BUTTON_A: "a", JOY_BUTTON_B: "b", JOY_BUTTON_X: "x", JOY_BUTTON_Y: "y", JOY_BUTTON_LEFT_SHOULDER: "lb", JOY_BUTTON_RIGHT_SHOULDER: "rb",
	JOY_BUTTON_BACK: "back", JOY_BUTTON_START: "start", JOY_BUTTON_LEFT_STICK: "ls", JOY_BUTTON_RIGHT_STICK: "rs",
	JOY_BUTTON_DPAD_UP: "dpad", JOY_BUTTON_DPAD_DOWN: "dpad", JOY_BUTTON_DPAD_LEFT: "dpad", JOY_BUTTON_DPAD_RIGHT: "dpad"}
const TRACK_X := -6.3  # the belt's trough, in the belt's own space
const TRACK_W := 11.05
const STRIPE := 0.5

var progress := 0.0
var target := 0.0
var shown_at := 0
var completing := false
var status := "Preparing game…"
## The solo climb's card: ZOOM OUT and LOOK in place of the match's camera.
var peak_mode := false:
	set(v):
		if v != peak_mode:
			peak_mode = v
			if _stage != null:
				_build_small_tags()
				_build_mountain()

var _view: SubViewportContainer
var _vp: SubViewport
var _cam: Camera3D
var _stage: Node3D
var _burst: Node3D
var _clouds: Array = []  # [node, home x, speed]
var _strings: Array = []
var _banner: Node3D
var _pad: Node3D
var _parts := {}  # "a", "ls", ... -> [node, home position]
var _tags: Array = []  # {node, home, part, hold, t}: the four limbs, then the small ones
var _small: Node3D
var _mountain: Node3D
var _steps: Array = []  # the three numbered discs
var _rider: Node3D
var _rider_cog: Node3D
var _rider_head: Node3D
var _stripes: Array = []
var _percent: Node3D
var _percent_shown := -1
var _status: Node3D
var _status_shown := ""
var _t := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	begin_load()
	if visible:
		_build()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and is_node_ready():
		if visible and _stage == null:
			_build()
		elif not visible and _stage != null:
			_drop()


func set_progress(value: float, message: String) -> void:
	target = clampf(value, 0.0, 1.0)
	status = message


func begin_load() -> void:
	shown_at = Time.get_ticks_msec()
	progress = 0.0
	target = 0.0
	completing = false


func finish_load() -> void:
	completing = true
	status = "Ready"
	while progress < 1.0 and is_inside_tree():
		await get_tree().process_frame
	await get_tree().process_frame


func _process(delta: float) -> void:
	if not visible:
		return
	var elapsed := (Time.get_ticks_msec() - shown_at) / 1000.0
	var t := clampf(elapsed * 1000.0 / MIN_DISPLAY_MS, 0.0, 1.0)
	var pace := t * (0.4 + 0.6 * t)
	var work := 0.82 * target + 0.10 * (1.0 - exp(-elapsed / 4.0))
	var ceiling := pace if completing else minf(pace, work)
	var real := minf(delta / maxf(Engine.time_scale, 0.001), 0.1)
	progress = move_toward(progress, maxf(progress, ceiling), real * (1.0 + progress))
	if _stage != null:
		_t += real
		_pose(real)


# ================================================================ the set

func _build() -> void:
	if DisplayServer.get_name() == "headless":
		return
	_view = SubViewportContainer.new()
	_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view.stretch = true
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_view)
	_vp = SubViewport.new()
	_vp.own_world_3d = true
	_vp.msaa_3d = Viewport.MSAA_DISABLED  # the game's own AA: the ink is built for it
	_vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	_view.add_child(_vp)
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = LuchaKit.BLUE
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.86, 0.86, 0.92)
	e.ambient_light_energy = 0.5
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	we.environment = e
	_vp.add_child(we)
	var key := DirectionalLight3D.new()
	key.light_energy = 0.68
	key.rotation_degrees = Vector3(-34, -24, 0)
	_vp.add_child(key)
	_cam = Camera3D.new()
	_cam.fov = FOV
	_cam.current = true
	_vp.add_child(_cam)
	CelPass.add_viewport_outlines(_cam)
	_stage = Node3D.new()
	_vp.add_child(_stage)
	_t = 0.0
	_percent_shown = -1
	_status_shown = ""
	_build_backdrop()
	_build_pad()
	for i in LIMBS.size():
		var l: Array = LIMBS[i]
		_limb_tag(l[0], l[1], l[2], Vector3(-5.3 if i < 2 else 5.3, 1.78 if i % 2 == 0 else 0.22, 0))
	_build_steps()
	_small = Node3D.new()
	_stage.add_child(_small)
	_build_small_tags()
	_build_belt()
	_frame_camera()
	_pose(0.0)


func _drop() -> void:
	_view.queue_free()
	_view = null
	_stage = null
	_small = null
	_mountain = null
	_clouds = []
	_strings = []
	_parts = {}
	_tags = []
	_steps = []
	_stripes = []


func _kit(name_s: String, at: Vector3, s := 1.0, under: Node3D = null) -> Node3D:
	var n := LuchaKit.kit_model(name_s)
	if n == null:
		n = Node3D.new()
	n.position = at
	n.scale = Vector3.ONE * s
	(under if under != null else _stage).add_child(n)
	return n


func _words(s: String, w: float, size_m: float, at: Vector3, under: Node3D, face := LuchaKit.CREAM, back := LuchaKit.INK) -> Node3D:
	var t := LuchaKit.fit_words(s, w, size_m, face, back)
	LuchaKit.center_digits(t)
	t.position = at
	under.add_child(t)
	return t


func _build_backdrop() -> void:
	_burst = _kit("load_burst", Vector3(0, 0.5, -3.2), 1.25)
	for c: Array in [["cloud_a", -7.2, -3.6, 0.72, 0.05], ["cloud_d", 7.4, -3.4, 0.76, -0.04], ["cloud_c", -7.0, 3.0, 0.42, -0.05], ["cloud_e", 7.2, 3.15, 0.3, 0.04]]:
		_clouds.append([_kit(c[0], Vector3(c[1], c[2], -1.9), c[3]), c[1], c[4]])
	_build_mountain()
	for i in 4:  # (two fill 16:9; the outer two are for wider windows)
		_strings.append(_kit("papel_string", Vector3(-13.05 + 8.7 * i, 4.5, -0.5), 1.09))
	_banner = LuchaKit.banner("KNOW YOUR CONTROLS", 1.5)
	_banner.position = Vector3(0, 3.42, 0.1)
	_stage.add_child(_banner)


## The mountain stands behind the pad on the solo climb's card.
func _build_mountain() -> void:
	if _mountain != null:
		_mountain.queue_free()
		_mountain = null
	if peak_mode:
		_mountain = _kit("plaza_peak", Vector3(0, -4.6, -2.6), 0.052)
		_mountain.add_child(PlazaMountains.CableCars.new())


func _build_pad() -> void:
	_pad = _kit("load_pad", Vector3(0, 0.8, 0.2), 0.97)
	for p in ["a", "b", "x", "y", "ls", "rs", "dpad", "back", "start", "lb", "rb", "lt", "rt"]:
		var n := _pad.find_child("load_pad_" + p, true, false) as Node3D
		if n != null:
			_parts[p] = [n, n.position, 0.0]
	for b in [["a", "A"], ["b", "B"], ["x", "X"], ["y", "Y"]]:
		if _parts.has(b[0]):
			_words(b[1], 0.3, 0.27, Vector3(0, 0, 0.475), _parts[b[0]][0], Color.WHITE)
	for b in [["lb", "LB", 0.23, Vector3(-0.02, -0.03, 0.225)], ["rb", "RB", 0.23, Vector3(0.02, -0.03, 0.225)], ["lt", "LT", 0.2, Vector3(-0.0, 0.215, 0.115)], ["rt", "RT", 0.2, Vector3(0.0, 0.215, 0.115)]]:
		if _parts.has(b[0]):
			_words(b[1], 0.6, b[2], b[3], _parts[b[0]][0], Color.WHITE)


## A limb's big tag: its glove or boot, its name, its button and its key.
func _limb_tag(action: String, name_s: String, icon: String, at: Vector3) -> void:
	var tag := _kit("load_tag", at)
	LuchaKit.tint_part(tag, "load_tag_face", NAVY)
	var badge := _kit(icon, Vector3(-1.24, 0, 0.1), 1.95, tag)
	if action.ends_with("_r"):
		badge.scale.x *= -1.0
	_words(name_s, 2.2, 0.36, Vector3(0.42, 0.24, 0.13), tag)
	_binds_row(action, tag, Vector3(0.42, -0.25, 0.1), 0.94, 2.2)
	_tags.append({"node": tag, "home": at, "part": _part_of(action), "limb": true, "face": "load_tag_face", "lit": 0.0})


func _build_small_tags() -> void:
	for c in _small.get_children():
		c.queue_free()
	_tags = _tags.filter(func(d: Dictionary) -> bool: return d.limb)
	var rows := [["lock", "LOCK IN"], ["fart", "TAUNT"]]
	if peak_mode:
		rows += [["zoom", "ZOOM OUT"], ["look", "LOOK AROUND"]]
	else:
		rows += [["camera_players", "CHANGE CAMERA"]]
	rows += [["pause", "PAUSE"], ["reset", "RESET"]]
	var step := 15.3 / rows.size()
	for i in rows.size():
		var at := Vector3((i - (rows.size() - 1) * 0.5) * step, -2.1, 0)
		var tag := _kit("load_tag_small", at, minf(1.0, step / 2.98), _small)
		LuchaKit.tint_part(tag, "load_tag_small_face", NAVY)
		_words(rows[i][1], 2.3, 0.235, Vector3(0, 0.165, 0.13), tag)
		_binds_row(rows[i][0], tag, Vector3(0, -0.165, 0.1), 0.74, 2.45, 1)
		_tags.append({"node": tag, "home": at, "part": _part_of(rows[i][0]), "limb": false, "face": "load_tag_small_face", "lit": 0.0})


## The pad's button and the keyboard's key for `action`, side by side, centred on `at`; `most` binds of each.
func _binds_row(action: String, under: Node3D, at: Vector3, s: float, fit: float, most := 2) -> void:
	var row := Node3D.new()
	row.position = at
	under.add_child(row)
	var bits: Array = []  # [node, width]
	if action == "reset":
		# (core/reset_hold.gd: the left bumper, held; not a bind)
		bits = [_chip({"pad": JOY_BUTTON_LEFT_SHOULDER}), _line("HOLD 3 SECONDS")]
	else:
		var pads := _binds_of("pad", action).slice(0, most)
		if action == "look":
			bits.append(_pill("R STICK", LuchaKit.TURQUOISE))
		for b in pads:
			bits.append(_chip(b))
		var keys := _binds_of("kbm", action).slice(0, most)
		if not bits.is_empty() and not keys.is_empty():
			bits.append(_line("OR"))
		for b in keys:
			bits.append(_chip(b))
		if bits.is_empty():
			bits.append(_line("NOT SET"))
	var gap := 0.12
	var w := -gap
	for b in bits:
		w += float(b[1]) + gap
	row.scale = Vector3.ONE * minf(s, fit / maxf(w, 0.01))
	var x := -w * 0.5
	for b in bits:
		(b[0] as Node3D).position.x = x + float(b[1]) * 0.5
		row.add_child(b[0])
		x += float(b[1]) + gap


func _binds_of(scheme: String, action: String) -> Array:
	return Players.binds.get(scheme, {}).get(action, []).filter(func(b: Dictionary) -> bool: return not b.is_empty())


func _line(s: String) -> Array:
	var t := LuchaKit.poster_text(s, 0.27, LuchaKit.CREAM, LuchaKit.INK, 0.02)
	LuchaKit.center_digits(t)
	t.position.z = 0.03
	return [t, LuchaKit.text_width(s, 0.27)]


func _pill(s: String, tint: Color) -> Array:
	var n := LuchaKit.kit_model("bind_col_tab")
	if n == null:
		return _line(s)
	LuchaKit.tint_part(n, "bind_col_face", tint)
	_words(s, 0.95, 0.25, Vector3(0, 0, 0.09), n)
	return [n, 1.22]


## One bind as a thing to press: a round pad button, a pad tab, or a key cap.
func _chip(b: Dictionary) -> Array:
	var s := Players.bind_label(b).to_upper()
	if FACE_TINTS.has(b.get("pad", -1)):
		var g := LuchaKit.kit_model("pad_glyph")
		if g == null:
			return _line(s)
		LuchaKit.tint_part(g, "pad_glyph_face", FACE_TINTS[b.pad])
		_words(s, 0.2, 0.16, Vector3(0, 0, 0.05), g, Color.WHITE)
		g.scale = Vector3.ONE * 1.8
		return [g, 0.5]
	if b.has("pad") or b.has("axis"):
		return _pill(s, LuchaKit.RED)
	var k := LuchaKit.kit_model("load_key" if s.length() == 1 else "bind_cell")
	if k == null:
		return _line(s)
	var focus := k.find_child("cell_focus", true, false) as Node3D
	if focus != null:
		focus.visible = false
	_words(s, 0.3 if s.length() == 1 else 0.95, 0.27 if s.length() == 1 else 0.27, Vector3(0, 0.01, 0.12), k, LuchaKit.RED, LuchaKit.CREAM)
	return [k, 0.5 if s.length() == 1 else 1.22]


## Which of the model pad's controls `action` is on ("" for none).
func _part_of(action: String) -> String:
	if action == "reset":
		return "lb"
	if action == "look":
		return "rs"
	for b in _binds_of("pad", action):
		if b.has("axis"):
			return "lt" if int(b.axis) == JOY_AXIS_TRIGGER_LEFT else "rt"
		if PAD_PARTS.has(b.get("pad", -1)):
			return PAD_PARTS[b.pad]
	return ""


## How a limb is worked, in three: the discs light as the pad does each.
func _build_steps() -> void:
	var strip := _kit("load_steps", Vector3(0, -1.22, 0))
	LuchaKit.tint_part(strip, "load_steps_face", LuchaKit.CREAM)
	var line := Node3D.new()
	line.position.z = 0.1
	strip.add_child(line)
	var x := 0.0
	for i in 3:
		var s: String = ["HOLD A LIMB", "AIM: LEFT STICK OR MOUSE", "LET GO TO GRAB"][i]
		var g := _kit("pad_glyph", Vector3(x + 0.2, 0, 0), 1.45, line)
		_words(str(i + 1), 0.2, 0.17, Vector3(0, 0, 0.05), g)
		_steps.append(g)
		x += 0.52
		var w := LuchaKit.text_width(s, 0.29)
		_words(s, 99.0, 0.29, Vector3(x + w * 0.5, 0, 0.03), line, LuchaKit.INK, LuchaKit.CREAM)
		x += w + 0.4
	line.position.x = -(x - 0.4) * 0.5


func _build_belt() -> void:
	var belt := _kit("load_belt", Vector3(0, -3.62, 0))
	for i in int(TRACK_W / STRIPE) + 2:
		_stripes.append(_kit("load_fill", Vector3(0, 0, 0.022), 1.0, belt))
	_rider = Node3D.new()
	belt.add_child(_rider)
	_rider_cog = _kit("load_rider", Vector3(0, 0, 0.3), 0.95, _rider)
	_rider_head = LuchaKit.mask_icon()
	_rider_head.position = Vector3(0, 0, 0.46)
	_rider.add_child(_rider_head)
	_percent = Node3D.new()
	_percent.position = Vector3(6.3, 0, 0.3)
	belt.add_child(_percent)
	_status = Node3D.new()
	_status.position = Vector3(0, 0.69, 0.08)
	belt.add_child(_status)


# ================================================================ moving it

func _frame_camera() -> void:
	var aspect := size.x / maxf(1.0, size.y)
	var half_h := HALF_H * maxf(1.0, (16.0 / 9.0) / maxf(0.1, aspect))
	_cam.position = Vector3(0, 0, half_h / tan(deg_to_rad(FOV * 0.5)))
	_cam.far = _cam.position.z + 20.0
	_burst.scale = Vector3.ONE * 1.25 * maxf(1.0, half_h * maxf(aspect, 1.0) / 8.0)
	for s: Node3D in _strings:
		s.position.y = half_h - 0.5


func _pose(delta: float) -> void:
	_frame_camera()
	_burst.rotation.z = _t * 0.05
	for c: Array in _clouds:
		(c[0] as Node3D).position.x = float(c[1]) + sin(_t * 0.35 + float(c[1])) * float(c[2]) * 6.0
	for i in _strings.size():
		(_strings[i] as Node3D).rotation.x = sin(_t * 1.7 + i) * 0.12
	_banner.rotation.z = sin(_t * 1.3) * 0.008
	_pad.rotation = Vector3(sin(_t * 0.9) * 0.05, sin(_t * 1.15) * 0.10, sin(_t * 0.7) * 0.015)
	_pad.position.y = 0.8 + sin(_t * 1.4) * 0.04
	_play(delta)
	# the belt
	var x := TRACK_X + TRACK_W * progress
	for i in _stripes.size():
		var s: Node3D = _stripes[i]
		s.position.x = TRACK_X - 0.25 + i * STRIPE + fposmod(_t * 0.35, STRIPE) - STRIPE * 0.5
		s.visible = s.position.x + 0.15 < x
	_rider.position.x = x
	_rider_cog.rotation.z = -x / 0.6
	_rider_head.rotation.z = sin(_t * 5.0) * 0.10
	_rider_head.position.y = absf(sin(_t * 5.0)) * 0.05
	var pct := floori(progress * 100.0)
	if pct != _percent_shown:
		_percent_shown = pct
		_say(_percent, "%d%%" % pct, 0.92, 0.4, LuchaKit.RED, LuchaKit.CREAM)
	if status != _status_shown:
		_status_shown = status
		_say(_status, status.to_upper().replace("…", "...").replace(" · ", ": "), 4.5, 0.24, LuchaKit.CREAM, LuchaKit.INK)


func _say(holder: Node3D, s: String, w: float, size_m: float, face: Color, back: Color) -> void:
	for c in holder.get_children():
		c.queue_free()
	_words(s, w, size_m, Vector3.ZERO, holder, face, back)


## The demonstration: each limb's turn, then the other buttons', round and round.
func _play(delta: float) -> void:
	var limbs := _tags.filter(func(d: Dictionary) -> bool: return d.limb)
	var total := limbs.size() * LIMB_S + (_tags.size() - limbs.size()) * EXTRA_S
	var t := fposmod(maxf(0.0, _t - 0.3), total)
	var on := 0
	var u := 0.0  # how far through its turn, 0 to 1
	for i in _tags.size():
		var span := LIMB_S if _tags[i].limb else EXTRA_S
		if t < span:
			on = i
			u = t / span
			break
		t -= span
	var limb: bool = _tags[on].limb
	var down := u < 0.74 if limb else u < 0.6
	var aim := smoothstep(0.2, 0.34, u) * (1.0 - smoothstep(0.66, 0.78, u)) if limb else 0.0
	var step := (0 if u < 0.24 else (1 if u < 0.74 else 2)) if limb else -1
	var ease_k := 1.0 - exp(-delta * 16.0)
	for i in _tags.size():
		var d: Dictionary = _tags[i]
		d.lit = lerpf(d.lit, 1.0 if i == on else 0.0, ease_k)
		var n: Node3D = d.node
		n.position = (d.home as Vector3) + Vector3(0, 0, 0.5 * d.lit)
		n.rotation.z = sin(_t * 6.0) * 0.012 * d.lit
		LuchaKit.tint_part(n, d.face, NAVY.lerp(LuchaKit.MAGENTA, d.lit))
	for k in _steps.size():
		LuchaKit.tint_part(_steps[k], "pad_glyph_face", LuchaKit.RED if k == step else Color("#8C86A8"))
	for p in _parts:
		var r: Array = _parts[p]
		r[2] = lerpf(r[2], 1.0 if down and p == _tags[on].part else 0.0, 1.0 - exp(-delta * 26.0))
		var n: Node3D = r[0]
		var home: Vector3 = r[1]
		var k: float = r[2]
		match p:
			"ls":
				var a := lerpf(-0.4, TAU * 0.75, smoothstep(0.25, 0.72, u)) + on * 1.7
				n.rotation = Vector3(-sin(a), cos(a), 0) * 0.42 * aim
				n.position = home - Vector3(0, 0, 0.1) * k
			"rs":
				n.rotation = Vector3(-sin(_t * 5.0), cos(_t * 5.0), 0) * 0.42 * k
			"lb", "rb", "lt", "rt":
				n.position = home + Vector3(0, -0.10, 0) * k
			_:
				n.position = home - Vector3(0, 0, 0.10) * k
