extends PanelContainer
## A lobby-only view of already filtered lines. Rendering uses plain text,
## and opening or closing the panel never sends chat.
const KEEP := 36
var history: Array[String] = []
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
	var frame := StyleBoxFlat.new()
	frame.bg_color = Color("#221632f6")
	frame.border_color = Color("#ffce25")
	frame.set_border_width_all(7)
	frame.set_corner_radius_all(24)
	frame.set_content_margin_all(28)
	frame.shadow_color = Color("#15091b")
	frame.shadow_size = 6
	frame.shadow_offset = Vector2(0,6)
	add_theme_stylebox_override("panel",frame)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",16)
	add_child(stack)
	var title := Label.new()
	title.text = "LOBBY CHAT"
	title.add_theme_font_override("font",load(LuchaKit.TITLE_FONT))
	title.add_theme_font_size_override("font_size",42)
	title.add_theme_color_override("font_color",Color("#ffce25"))
	stack.add_child(title)
	log_view.bbcode_enabled = false
	log_view.scroll_following = true
	log_view.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log_view.add_theme_font_size_override("normal_font_size",30)
	log_view.add_theme_constant_override("line_separation",9)
	stack.add_child(log_view)
	hint.add_theme_font_size_override("font_size",23)
	hint.add_theme_color_override("font_color", Color("#69ecf6"))
	stack.add_child(hint)
	entry.placeholder_text = "Type a message and press Enter"
	entry.max_length = Net.CHAT_INPUT_CAP
	entry.custom_minimum_size.y = 62
	entry.add_theme_font_size_override("font_size",30)
	entry.text_submitted.connect(func(t):
		if send(t): entry.clear())
	stack.add_child(entry)
	Net.chat_line.connect(_receive)
	Net.session_reset.connect(reset)


func _receive(who: String, line: String) -> void:
	var prefix := Net.unescape_chat(who) + "   " if not who.is_empty() else ""
	history.append(prefix + Net.unescape_chat(line))
	while history.size() > KEEP: history.pop_front()
	if visible: _refresh()


func _refresh() -> void:
	log_view.text = "\n".join(history) if not history.is_empty() else "No messages yet."
	hint.text = "Choose a preset on the left or type below."


func open(m: Menu3D) -> void:
	menu = m
	show()
	entry.editable = false
	_refresh()
	set_process(true)


func _process(_dt: float) -> void:
	if not visible or menu == null: return
	if not menu._dropping():
		entry.editable = true
		set_process(false)


func close() -> void:
	entry.release_focus()
	entry.clear()
	hide()
	menu = null
	set_process(false)


func reset() -> void:
	history.clear()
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
