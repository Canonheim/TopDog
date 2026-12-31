extends PanelContainer
## A lobby-only view of already filtered lines. Rendering uses plain text,
## and opening or closing the panel never sends chat.
const KEEP := 36
const NAMES := [Color("#ffc928"), Color("#4fe0ee"), Color("#ff8ac0"), Color("#9be86a")]  # each player's own colour
var history: Array[String] = []
var _who: Array[int] = []  # how many of each line's first letters are the name (beside `history`)
var _board: Node3D
var log_view := RichTextLabel.new()
var entry := LineEdit.new()
var hint := Label.new()
var menu: Menu3D
var _last_sent := -10000


func _ready() -> void:
	name = "LobbyChat"
	visible = false
	set_anchors_preset(Control.PRESET_CENTER)
	offset_left = -235
	offset_right = 775
	offset_top = -303
	offset_bottom = 303
	# THE KIT BOARD (the UI pass, 12-30: it was a flat purple panel in the engine's own font). The kit's chat_board hangs
	# on the camera exactly behind this panel (`_place_board`); the words lie on its faces, in the house font.
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var face := Control.new()
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(face)
	var house := FontVariation.new()
	house.base_font = load(LuchaKit.TITLE_FONT)
	house.spacing_glyph = 1
	var title := Label.new()
	title.text = "LOBBY CHAT"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", house)
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color("#fff2d0"))
	title.add_theme_color_override("font_shadow_color", Color("#1f140f"))
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 3)
	_put(face, title, Rect2(100, 21, 810, 82))
	log_view.bbcode_enabled = false
	log_view.scroll_following = true
	log_view.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_view.add_theme_font_override("normal_font", house)
	log_view.add_theme_font_size_override("normal_font_size", 27)
	log_view.add_theme_color_override("default_color", Color("#fff6e4"))
	log_view.add_theme_constant_override("line_separation", 11)
	_put(face, log_view, Rect2(46, 124, 918, 318))
	hint.add_theme_font_override("font", house)
	hint.add_theme_font_size_override("font_size", 20)
	hint.add_theme_color_override("font_color", Color("#69ecf6"))
	_put(face, hint, Rect2(46, 452, 918, 34))
	entry.placeholder_text = "Type a message and press Enter"
	entry.max_length = Net.CHAT_INPUT_CAP
	entry.add_theme_font_override("font", house)
	entry.add_theme_font_size_override("font_size", 27)
	entry.add_theme_color_override("font_color", Color("#26124a"))
	entry.add_theme_color_override("font_uneditable_color", Color("#26124a"))
	entry.add_theme_color_override("font_placeholder_color", Color("#8a6a52"))
	entry.add_theme_color_override("caret_color", Color("#b8202c"))
	for box in ["normal", "focus", "read_only"]:
		entry.add_theme_stylebox_override(box, StyleBoxEmpty.new())
	_put(face, entry, Rect2(56, 500, 898, 74))
	entry.text_submitted.connect(func(t):
		if send(t): entry.clear())
	# Up and down leave the box for the belts (it kept the keyboard, and Enter only ever went back into it).
	entry.gui_input.connect(func(e: InputEvent) -> void:
		if menu != null and (e.is_action_pressed("ui_up") or e.is_action_pressed("ui_down")):
			entry.release_focus()
			entry.accept_event())
	Net.chat_line.connect(_receive)
	Net.session_reset.connect(reset)


func _receive(who: String, line: String) -> void:
	var prefix := Net.unescape_chat(who) + "   " if not who.is_empty() else ""
	history.append(prefix + Net.unescape_chat(line))
	_who.append(prefix.length())
	while history.size() > KEEP:
		history.pop_front()
		_who.pop_front()
	if visible: _refresh()


func _refresh() -> void:
	log_view.text = "\n".join(history) if not history.is_empty() else "No messages yet."
	if not history.is_empty() and _who.size() == history.size():
		# The same words drawn again with the names coloured (plain text still: nothing a player types is markup).
		log_view.clear()
		for i in history.size():
			var who := history[i].left(_who[i])
			if i > 0: log_view.add_text("\n")
			if not who.is_empty():
				log_view.push_color(NAMES[absi(who.hash()) % NAMES.size()])
				log_view.add_text(who)
				log_view.pop()
			log_view.add_text(history[i].substr(_who[i]))
	hint.text = "Choose a preset on the left or type below."


func _put(into: Control, what: Control, at: Rect2) -> void:
	into.add_child(what)
	what.position = at.position
	what.size = at.size


## The kit board behind the panel, at the panel's own place and size on the screen.
func _place_board() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or not LuchaKit.kit_model_exists("chat_board"): return
	if _board == null or not is_instance_valid(_board):
		_board = LuchaKit.kit_model("chat_board")
		cam.add_child(_board)
		LuchaUI.no_shadows(_board)
	_board.visible = visible
	var screen_size := get_viewport_rect().size
	var d := LuchaUI.MENU_DIST - 0.35  # (just nearer than the menu's belts)
	var px := 2.0 * tan(deg_to_rad(cam.fov * 0.5)) * d / screen_size.y  # metres a pixel, there
	var mid := get_global_rect().get_center() - screen_size * 0.5
	_board.position = Vector3(mid.x * px, -mid.y * px, -d)
	_board.scale = Vector3.ONE * size.x * px / 7.14


func open(m: Menu3D) -> void:
	menu = m
	show()
	_place_board()
	entry.editable = false
	_refresh()
	set_process(true)


func _process(_dt: float) -> void:
	if not visible or menu == null: return
	_place_board()  # (the window may change shape while it is open)
	if not entry.editable and not menu._dropping():
		entry.editable = true


func close() -> void:
	entry.release_focus()
	entry.clear()
	hide()
	if _board != null and is_instance_valid(_board): _board.visible = false
	menu = null
	set_process(false)


func reset() -> void:
	history.clear()
	_who.clear()
	log_view.clear()
	_last_sent = -10000
	close()


func send(text: String) -> bool:
	if not visible or not Net.online or menu == null or menu._dropping(): return false
	if Net.clean_text(text,Net.CHAT_INPUT_CAP).is_empty(): return false
	var now := Time.get_ticks_msec()
	if now - _last_sent < Net.CHAT_GAP_MS:
		hint.text = "Give it a moment before sending again."
		return false
	_last_sent = now
	Net.send_chat(text)
	return true
