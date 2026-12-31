class_name LuchaOnline
extends RefCounted
## THE 3D ONLINE SCREENS (Parker 2026-11-07: "have the UI guy re design the Online
## UI with our new 3d UI. Also Make a Join Friends button."). Owned by LuchaUI; the
## same championship belts as every menu, so pad (ui_* actions, Steam Input
## included), keyboard and mouse all work.
##
## The host picks privacy on the host belt. The waiting ring stays live
## during player selection. Back exposes local mute and leave in the lobby.

const PAGE := 4  # rows per page (friends, games): they fit above REFRESH and BACK
const SIGN_SCALE := 2.05  # the kit sign (2.4 m) at board size
const RIBBON_SCALE := 1.45
const SIGN_W := 2.4 * SIGN_SCALE
const LobbyChat := preload("res://ui/lobby_chat.gd")

var _mode_card: Node3D = null  # the Del Mar card (LuchaUI._build_mode_card)
var ui: LuchaUI
var main: Node
var status_text := ""
var chat := LobbyChat.new()
var _friends_page := 0
var _browse_page := 0
var _browse_rows: Array = []
var _lobby_ready_item := -1
var _mute_list := false
var _kick_screen := ""
var _kick_page := 0
var _kick_id := 0
var _kick_member: Dictionary = {}
var _status_node: Node3D
var _board: Node3D  # hidden legacy card board
## Tests only: stand-in friends rows ([{id, name, lobby}]) in place of Steam's.
var test_friends = null


func _init(p_ui: LuchaUI) -> void:
	ui = p_ui
	main = p_ui.main


func _fill_online() -> void:
	var o: Menu3D = ui.menus.online
	var privacy := 0 if o.items.is_empty() else int(o.items[0].index)
	o.clear_items()
	o.add_choice_button("HOST", Net.VISIBILITY_LABELS, privacy, func(i):
		main._ensure_player()
		Net.host_steam(Net.VISIBILITIES[i]))
	o.add_button("JOIN A FRIEND", func(): main.show_screen("friends"))
	o.add_button("BROWSE GAMES", func(): main.show_screen("browse"))
	o.add_button("BACK", func(): main.show_screen("title"))
	o.refresh()


func build() -> void:
	# ONLINE
	var o := ui._menu()
	o.set_header(LuchaKit.banner("PLAY ONLINE"), Vector3(0, 3.2, 0))
	o.column_x = Menu3D.MENU_COLUMN_X
	o.top_y = Menu3D.MENU_TOP_Y
	ui.menus.online = o
	_fill_online()
	# FRIENDS
	var f := ui._menu()
	f.set_header(LuchaKit.banner("JOIN A FRIEND"), Vector3(0, 3.2, 0))
	f.column_x = Menu3D.MENU_COLUMN_X
	f.top_y = Menu3D.MENU_TOP_Y
	ui.menus.friends = f
	# BROWSE
	var b := ui._menu()
	b.set_header(LuchaKit.banner("BROWSE GAMES"), Vector3(0, 3.2, 0))
	b.column_x = Menu3D.MENU_COLUMN_X
	b.top_y = Menu3D.MENU_TOP_Y
	ui.menus.browse = b
	# LOBBY
	var l := ui._menu()
	l.set_header(LuchaKit.banner("LOBBY"), Vector3(0, 3.2, 0))
	l.column_x = Menu3D.MENU_COLUMN_X
	l.top_y = Menu3D.MENU_TOP_Y
	ui.menus.lobby = l
	# The Del Mar card beside the host's MODE belt (the lobby's second row).
	_mode_card = ui._build_mode_card(Menu3D.MENU_TOP_Y - Menu3D.STEP)
	if _mode_card != null:
		l.add_child(_mode_card)
	# The status poster, shared by every online screen, and the lobby's boards.
	_status_node = Node3D.new()
	for n in [_status_node]:
		n.add_to_group(LuchaUI.UI_ROOT)
		n.set_meta("follow_column", true)
	ui.cam.add_child(_status_node)
	_status_node.position = Vector3(0.0, 1.0, -LuchaUI.MENU_DIST)
	_status_node.scale = Vector3.ONE * LuchaUI.UI_SCALE
	_board = Node3D.new()
	_board.add_to_group(LuchaUI.UI_ROOT)
	_board.set_meta("follow_column", true)
	ui.cam.add_child(_board)
	_board.position = Vector3(0.35, 0.9, -LuchaUI.MENU_DIST)
	_board.scale = Vector3.ONE * LuchaUI.UI_SCALE
	main.ui.add_child(chat)
	Net.status.connect(func(t): set_status(t))
	Net.members_changed.connect(_on_members)
	Net.settings_changed.connect(_on_settings)
	Net.lobby_list.connect(_on_lobby_list)
	Net.session_reset.connect(_on_session_reset)


## A left session's chat and the host's last settings don't follow us into the next one.
func _on_session_reset() -> void:
	Players.lobby_controls_blocked = false
	leave_shown = false
	var picker: Menu3D = ui.menus.online
	if not picker.items.is_empty() and picker.items[0].index != 0:
		picker.items[0].index = 0
		picker._relabel(0)
	_reset_kick()
	_guest_shown = []


func _on_settings() -> void:
	if str(Net.settings.get("mode", "")) == "delmar":
		Stage.warm_delmar()
	if ui.current != "lobby" or _kick_screen != "" or chat.visible:
		return
	_fill_lobby()  # (a guest's locked pickers show the host's settings too)


var _guest_shown: Array = []  # the host's settings as this guest last saw them
## THE LEAVE BELT WAITS FOR THE BACK BUTTON (Parker 11-12: "make the leave button not show
## unless someone presses the back button to open their pause menu. It should not be on
## their screen when they are just flopping around the ring"): back, or pause, brings it
## up (and puts the cursor on it); back again puts it away.
var leave_shown := false
var _leave_toggled_at := 0


func toggle_leave() -> void:
	# (Escape is both "back" and a pause key: one press, one toggle)
	if Time.get_ticks_msec() - _leave_toggled_at < 250:
		return
	_leave_toggled_at = Time.get_ticks_msec()
	if chat.visible:
		_close_chat()
		return
	if kick_back():
		return
	leave_shown = not leave_shown
	if ui.current == "lobby":
		_fill_lobby()
		var m: Menu3D = ui.menus.lobby
		if leave_shown:
			m.focus = m.items.size() - 1
		Sound.play("ui_open" if leave_shown else "ui_close", -10.0)


func _update_guest_settings() -> void:
	# Parker 11-10: guests aren't told to ready up; they're told who they wait for. The
	# settings are on the locked pickers now (the UI pass, 4b).
	# NOT A SIGN OVER THE RING (Parker 11-12: "most of their screen was covered by the
	# 'waiting for host to start' message. Make that at the top of the screen and not on
	# 3d UI, just the colored text we use"): a line of words (main's label; bottom left
	# since 11-13).
	var host_name := Net.member_name(1, "the host")
	set_status("")
	main.set_lobby_wait("WAITING FOR %s TO START" % host_name.to_upper())


func _on_members() -> void:
	if _kick_screen != "":
		_fill_kick(false)
	elif ui.current == "lobby" and not chat.visible:
		_fill_lobby()
	elif ui.current == "pause" and Net.online:
		var m: Menu3D = ui.menus.pause
		var showing := m.items.any(func(it): return it.get("label") == "KICK PLAYER")
		var muting := m.items.any(func(it): return it.get("label") == "MUTE PLAYER")
		if showing != Net.members.keys().any(Net.can_kick) or muting != Net.members.keys().any(Net.can_mute):
			ui._fill_pause()
			m.refresh()


func _on_lobby_list(rows: Array) -> void:
	_browse_rows = rows
	_browse_page = 0
	if rows.is_empty() and status_text == "Looking for games...":
		set_status("No games found. Host one!")  # (it stayed on "Looking for games..." for ever)
	if ui.current == "browse":
		_fill_browse()


## LuchaUI calls this on every screen change.
func on_screen(id: String) -> void:
	Players.lobby_controls_blocked = false
	_reset_kick()
	var online_ids := ["online", "friends", "browse", "lobby"]
	# (not the lobby: a guest's "waiting for the host" is a line of words at the top)
	_status_node.visible = id in ["friends", "browse"]
	if id != "lobby":
		main.set_lobby_wait("")
	leave_shown = false
	_board.visible = false
	chat.close()
	_place_boards(id)
	match id:
		"online":
			_fill_online()
			if status_text == "":
				set_status("Steam ready. Host a game or join a friend." if Net.steam_ok else "Start Steam to play online.")
		"friends":
			_friends_page = 0
			_fill_friends()
		"browse":
			_browse_rows = []
			_fill_browse()
			set_status("Looking for games...")
			Net.request_lobby_list()
		"lobby":
			ui.menus.lobby.set_header(_lobby_header(), Vector3(0, 3.2, 0))
			status_text = ""
			_fill_lobby()
		"online_flat":
			# Typing an IP: the flat page, for now.
			main.screens.online.visible = true
			if main.pad_nav != null:
				main.pad_nav.screen_root = main.screens.online
	_redraw_status()


func set_status(t: String) -> void:
	status_text = t
	_redraw_status()


func _redraw_status() -> void:
	if _status_node == null:
		return
	for ch in _status_node.get_children():
		ch.queue_free()
	if status_text == "" or not _status_node.visible:
		return
	# A short line rides the kit's ribbon; longer news goes on the sign board,
	# wrapped onto its cream face (never cut off).
	var sign := Node3D.new()
	var lines := wrap_words(status_text, 30, 3)
	if lines.size() == 1 and status_text.length() <= 26:
		var rb := LuchaKit.status_ribbon()
		rb.scale = Vector3.ONE * RIBBON_SCALE
		rb.position = Vector3(SIGN_W * 0.5, -0.32, 0)
		sign.add_child(rb)
		var t := LuchaKit.fit_text(lines[0], 2.5 * RIBBON_SCALE, 0.2, LuchaKit.RED, LuchaKit.INK)
		t.position = Vector3(SIGN_W * 0.5, -0.32, 0.04 * RIBBON_SCALE + 0.03)
		LuchaKit.center_digits(t)
		sign.add_child(t)
	else:
		# Lines of even length (12-30: a full first line left one word alone on the last).
		for w in range(29, 13, -1):
			var even := wrap_words(status_text, w, 3)
			if even.size() > lines.size() or even[even.size() - 1].ends_with("..."):
				break
			lines = even
		var sb := LuchaKit.sign_board()
		sb.scale = Vector3.ONE * SIGN_SCALE
		sb.position = Vector3(SIGN_W * 0.5, -0.3 * SIGN_SCALE, 0)
		sign.add_child(sb)
		var step := 0.25
		var top := -0.3 * SIGN_SCALE + (lines.size() - 1) * step * 0.5
		for i in lines.size():
			var t := LuchaKit.fit_text(lines[i], 1.9 * SIGN_SCALE, 0.19, LuchaKit.RED, LuchaKit.INK)
			t.position = Vector3(SIGN_W * 0.5, top - i * step, 0.05 * SIGN_SCALE + 0.03)
			LuchaKit.center_digits(t)  # (the letters' own middle on the line: they rode up into the sign's edge)
			sign.add_child(t)
	_status_node.add_child(sign)
	LuchaUI.no_shadows(sign)


## Words onto lines of at most `width` letters; past `max_lines` the last ends "...".
static func wrap_words(text: String, width: int, max_lines: int) -> PackedStringArray:
	var out := PackedStringArray()
	var line := ""
	for w in text.to_upper().split(" ", false):
		if line != "" and line.length() + 1 + w.length() > width:
			out.append(line)
			line = w
		else:
			line = w if line == "" else line + " " + w
	if line != "":
		out.append(line)
	if out.size() > max_lines:
		out.resize(max_lines)
		out[max_lines - 1] = out[max_lines - 1].left(width - 3) + "..."
	return out


## Position the status sign beside the belts.
## The lobby's cards: four to a row up to twelve players, five to a row past that
## (twenty players, Parker 11-10: four rows of five, the cards smaller to fit).
func _card_cols() -> int:
	return 4 if _card_count() <= 12 else 5


func _place_boards(id: String) -> void:
	var cols := _card_cols()
	var rows := clampi(ceili(_card_count() / float(cols)), 1, 4)
	_board.scale = Vector3.ONE * LuchaUI.UI_SCALE * ([1.0, 0.62, 0.46, 0.46][rows - 1]) * (4.0 / cols)
	if id == "lobby":
		_status_node.position = Vector3(0.1, [0.35, 0.05, -0.6, -0.72][rows - 1], -LuchaUI.MENU_DIST)
	else:
		_status_node.position = Vector3(0.1, 1.0, -LuchaUI.MENU_DIST)


func _card_count() -> int:
	var n := 0
	for id in Net.members:
		n += (Net.members[id].get("players", []) as Array).size()
	return n


# ---------------------------------------------------------------- friends

func _fill_friends() -> void:
	var m: Menu3D = ui.menus.friends
	m.clear_items()
	var rows: Array = test_friends if test_friends != null else Net.friends_in_game()
	if rows.is_empty() and not Net.steam_ok:
		set_status("Steam isn't running: start Steam and restart to play with friends.")
	elif rows.is_empty():
		set_status("No friends playing Top Dog right now. Invite one from Steam!")
	else:
		set_status("%d friend%s playing. Pick one to join their game." % [rows.size(), "" if rows.size() == 1 else "s"])
	var start := _friends_page * PAGE
	for k in range(start, mini(rows.size(), start + PAGE)):
		var fr: Dictionary = rows[k]
		var nm := str(fr.get("name", "?")).to_upper().left(16)
		var lobby := int(fr.get("lobby", 0))
		var plate := LuchaKit.friend_row(nm, "IN A GAME" if lobby != 0 else "PLAYING, NOT IN A GAME", lobby != 0)
		_load_avatar(plate, int(fr.get("id", 0)))
		var ri := m.add_row(plate, func(_stop):
			if lobby == 0:
				set_status("%s is playing, but not in a game yet." % str(fr.get("name", "")))
				return
			main._ensure_player()
			set_status("Joining %s..." % str(fr.get("name", "")))
			Net.join_steam(lobby))
		m.items[ri].label = "FRIEND %s" % nm
	if rows.size() > start + PAGE:
		m.add_button("MORE FRIENDS", func(): _friends_page += 1; _fill_friends())
	if Net.steam_ok:
		m.add_button("INVITE FROM STEAM", func():
			if Steam.isOverlayEnabled():
				Steam.activateGameOverlay("Friends")
			else:
				set_status("The Steam overlay isn't up here: launch through Steam to invite."))
	m.add_button("REFRESH", func(): _friends_page = 0; _fill_friends())
	m.add_button("BACK", func(): main.show_screen("online"))
	m.refresh()
	ui.reanchor()


# ---------------------------------------------------------------- browse

func _fill_browse() -> void:
	var m: Menu3D = ui.menus.browse
	m.clear_items()
	if not _browse_rows.is_empty():
		set_status("")
	elif ui.current == "browse" and status_text != "Looking for games...":
		set_status("No games found. Host one!")
	var start := _browse_page * PAGE
	for k in range(start, mini(_browse_rows.size(), start + PAGE)):
		var r: Dictionary = _browse_rows[k]
		var ok := bool(r.get("joinable", false))
		var plate := LuchaKit.lobby_row(str(r.get("name", "?")).to_upper().left(20), str(r.get("mode_line", "")).to_upper(),
			str(r.get("count_text", "")), "JOIN" if ok else str(r.get("short", "NO")).to_upper().left(6), ok)
		var ri := m.add_row(plate, func(_stop):
			if not ok:
				set_status(str(r.get("reason", r.get("short", "Can't join"))))
				return
			main._ensure_player()
			set_status("Joining %s..." % str(r.get("name", "")))
			Net.join_steam(int(r.get("id", 0))))
		m.items[ri].label = "GAME %s" % str(r.get("name", "?"))
		m.items[ri].layout_position = Vector3(2.4, Menu3D.MENU_TOP_Y - (k - start) * 0.95, 0)
	if _browse_rows.size() > start + PAGE:
		m.add_button("MORE GAMES", func(): _browse_page += 1; _fill_browse())
	m.add_button("REFRESH", func():
		set_status("Looking for games...")
		Net.request_lobby_list())
	m.add_button("BACK", func(): main.show_screen("online"))
	m.refresh()


# ------------------------------------------------------------ player controls

# Reuse the current screen. The lobby keeps updating the waiting ring and an
# online match keeps running under the host's pause menu.
func _lobby_header() -> Node3D:
	return LuchaKit.banner("INVITE ONLY" if Net.lobby_visibility == Net.VIS_INVITE else Net.visibility_label() + " LOBBY")


func add_mute_button(m: Menu3D) -> void:
	if Net.members.keys().any(Net.can_mute):
		m.add_button("MUTE PLAYER", func(): _open_kick(true))


func add_kick_button(m: Menu3D) -> void:
	if Net.members.keys().any(Net.can_kick):
		m.add_button("KICK PLAYER", _open_kick)


func _open_kick(mute := false) -> void:
	if ui.current not in ["pause", "lobby"] or not Net.members.keys().any(Net.can_mute if mute else Net.can_kick):
		return
	_mute_list = mute
	_kick_screen = ui.current
	_kick_page = 0
	if _mode_card != null:
		_mode_card.visible = false
	var m: Menu3D = ui.menus[_kick_screen]
	m.set_header(LuchaKit.banner("MUTE PLAYER" if _mute_list else "KICK PLAYER"), Vector3(0, 3.2, 0))
	_fill_kick()


func _reset_kick() -> void:
	if _kick_screen == "":
		return
	var m: Menu3D = ui.menus[_kick_screen]
	m.set_header(_lobby_header() if _kick_screen == "lobby" else LuchaKit.banner("TIME OUT!"), Vector3(0, 3.2, 0))
	_kick_screen = ""
	_mute_list = false
	_kick_id = 0
	_kick_member = {}


func _close_kick() -> void:
	var previous := "MUTE PLAYER" if _mute_list else "KICK PLAYER"
	var m: Menu3D = ui.menus[_kick_screen]
	_reset_kick()
	if ui.current == "lobby":
		_fill_lobby()
	else:
		ui._fill_pause()
	m.refresh()
	m.open()
	for i in m.items.size():
		if m.items[i].get("label") == previous:
			m.focus = i


func kick_back() -> bool:
	if _kick_screen == "":
		return false
	if _kick_id != 0:
		_kick_id = 0
		_kick_member = {}
		_fill_kick()
	else:
		_close_kick()
	return true


func _kick_select(id: int, member: Dictionary) -> void:
	if _mute_list:
		var m: Menu3D = ui.menus[_kick_screen]
		var keep := m.focus
		if Net.toggle_mute(id, member):
			_fill_kick(false)
			m.focus = keep
		return
	if _kick_screen == "" or not Net.can_kick(id) or not is_same(Net.members[id], member):
		return
	_kick_id = id
	_kick_member = member
	_fill_kick()


func _confirm_kick() -> void:
	if _kick_screen == "" or _kick_id == 0:
		return
	var id := _kick_id
	var member := _kick_member
	# Disconnect can synchronously change menus or even end a match.
	_close_kick()
	Net.kick_peer(id, member)


func _kick_description(id: int) -> String:
	var count: int = Net.members[id].players.size()
	if count > 1:
		return "%d PLAYERS ON ONE PC" % count
	for row in main.game.roster:
		if int(row.peer) == id:
			return str(row.name).to_upper().left(28)
	return "1 PLAYER"


func _fill_kick(animate := true) -> void:
	var all_ids := Net.members.keys()
	all_ids.sort()
	var ids: Array = all_ids.filter(Net.can_mute if _mute_list else Net.can_kick)
	if ids.is_empty():
		_close_kick()
		return
	var m: Menu3D = ui.menus[_kick_screen]
	var on_member: int = m.items[m.focus].get("member", 0) if m.focus >= 0 and m.focus < m.items.size() else 0
	if _kick_id != 0 and (not ids.has(_kick_id) or not is_same(Net.members[_kick_id], _kick_member)):
		_kick_id = 0
		_kick_member = {}
		animate = true
	m.clear_items()
	if _kick_id != 0:
		m.add_button("CANCEL", kick_back)
		m.add_button("YES, KICK", _confirm_kick)
		var card := Node3D.new()
		var sign := LuchaKit.sign_board()
		sign.scale = Vector3.ONE * SIGN_SCALE
		card.add_child(sign)
		var count: int = _kick_member.players.size()
		var lines := ["KICK P%d - %s?" % [all_ids.find(_kick_id) + 1, Net.member_name(_kick_id).to_upper()],
			"ALL %d PLAYERS ON THEIR PC" % count if count > 1 else _kick_description(_kick_id),
			"NO REJOINING THIS LOBBY"]
		for i in lines.size():
			# (fitted by the words' true width: guessed by the letter, a long name came out tiny. The UI pass, 12-30)
			var t := LuchaKit.fit_words(lines[i], SIGN_SCALE * 1.92, 0.22, LuchaKit.RED if i == 0 else LuchaKit.INK, LuchaKit.CREAM)
			LuchaKit.center_digits(t)
			t.position = Vector3(0, (1 - i) * 0.245, 0.05 * SIGN_SCALE + 0.03)
			card.add_child(t)
		var row := m.add_row(card, Callable())
		m.items[row].layout_position = Vector3(1.6, Menu3D.MENU_TOP_Y - 0.38, 0)
		m.items[row].locked = true
		m.items[row].label = " ".join(lines)
	else:
		_kick_page = mini(_kick_page, (ids.size() - 1) / PAGE)
		var start := PAGE * _kick_page
		for k in range(start, mini(ids.size(), start + PAGE)):
			var id: int = ids[k]
			var member: Dictionary = Net.members[id]
			var label := Net.member_name(id).to_upper()
			var number := all_ids.find(id) + 1
			var action := "KICK"
			var detail := _kick_description(id)
			if _mute_list:
				action = "UNMUTE" if Net.is_muted(id) else "MUTE"
				if Net.is_muted(id): detail = "CHAT AND TAUNTS MUTED"
				elif id == 1: detail = "HOST"
			var plate := LuchaKit.lobby_row(label.left(22), detail, "P%d" % number, action, true)
			var row := m.add_row(plate, func(_stop): _kick_select(id, member), 1)
			m.items[row].layout_position = Vector3(1.6, Menu3D.MENU_TOP_Y - (k - start) * 1.05, 0)
			m.items[row].label = "P%d %s" % [number, label]
			m.items[row].action = action
			m.items[row].member = id
		if start + PAGE < ids.size():
			m.add_button("NEXT PAGE", func(): _kick_page += 1; _fill_kick())
		if start > 0:
			m.add_button("PREVIOUS PAGE", func(): _kick_page -= 1; _fill_kick())
		m.add_button("BACK", kick_back)
	m.refresh()
	if animate:
		m.open()
	elif _kick_id == 0 and on_member != 0:
		# Somebody joined or left: the focus stays on the same player; if it was him, on BACK, never on the next one along.
		var at := m.items.find_custom(func(it): return it.get("member", 0) == on_member)
		m.focus = at if at >= 0 else m.items.size() - 1


# ---------------------------------------------------------------- lobby

func _fill_lobby() -> void:
	var m: Menu3D = ui.menus.lobby
	var keep := m.focus
	var keep_label := str(m.items[keep].get("label", "")) if keep >= 0 and keep < m.items.size() else ""
	m.clear_items()
	var host := Net.is_host()
	if ui.current == "lobby":
		Players.lobby_controls_blocked = not host and leave_shown
		if main.pad_nav != null: main.pad_nav.active = host or leave_shown
	if leave_shown:
		if _mode_card != null: _mode_card.visible = false
		m.add_button("RESUME",toggle_leave)
		m.add_button("CHAT",_open_chat)
		add_kick_button(m)
		add_mute_button(m)
		m.add_button("LEAVE",main._leave_lobby)
	elif host:
		m.add_button("FIGHT!", _start)
		var mode_ids := ["scramble", "tower", "delmar"]
		m.add_choice("MODE", mode_ids.map(func(id): return str(Modes.row(id).name).to_upper()), maxi(0, mode_ids.find(str(Net.settings.get("mode", "scramble")))), func(i):
			var s: Dictionary = Net.settings.duplicate()
			s.mode = mode_ids[i]
			Net.set_settings(s))
		m.add_choice("CLOCK", Modes.TIMER_NAMES, maxi(0, Modes.TIMERS.find(float(Net.settings.get("timer", 60.0)))), func(i):
			var s: Dictionary = Net.settings.duplicate()
			s.timer = Modes.TIMERS[i]
			Net.set_settings(s))
		m.add_choice("BASE", Modes.BASE_NAMES.map(func(n): return n.to_upper()), maxi(0, Modes.BASES.find(str(Net.settings.get("base", "random")))), func(i):
			var s: Dictionary = Net.settings.duplicate()
			s.base = Modes.BASES[i]
			Net.set_settings(s))

		if _mode_card != null:
			var on := str(Net.settings.get("mode", "scramble")) == "delmar"
			if on and not _mode_card.visible:
				_mode_card.scale = Vector3.ONE * 0.08
				_mode_card.create_tween().tween_property(_mode_card, "scale", Vector3.ONE * 0.8, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_mode_card.visible = on
		m.add_button("INVITE FRIENDS", func(): Net.invite_friends())
		add_kick_button(m)
	else:
		# THE GUEST'S LOBBY (the UI pass, 4b): the host's screen, read-only: the host's
		# settings on locked pickers, and LEAVE, which holds the focus.
		var mode_ids := ["scramble", "tower", "delmar"]
		var vals := [
			["MODE", mode_ids.map(func(id): return str(Modes.row(id).name).to_upper()), maxi(0, mode_ids.find(str(Net.settings.get("mode", "scramble"))))],
			["CLOCK", Modes.TIMER_NAMES, maxi(0, Modes.TIMERS.find(float(Net.settings.get("timer", 60.0))))],
			["BASE", Modes.BASE_NAMES.map(func(n): return n.to_upper()), maxi(0, Modes.BASES.find(str(Net.settings.get("base", "random"))))],
		]
		for k in vals.size():
			var v: Array = vals[k]
			var i := m.add_choice(str(v[0]), v[1], int(v[2]), Callable())
			m.lock_choice(i)
			# The host changed it: a small punch, so the guest sees which.
			if _guest_shown.size() == vals.size() and int(_guest_shown[k]) != int(v[2]):
				var n: Node3D = m.items[i].node
				n.scale = Vector3.ONE * 1.15
				n.create_tween().tween_property(n, "scale", Vector3.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_guest_shown = vals.map(func(v): return int(v[2]))
		if _mode_card != null:
			_mode_card.visible = str(Net.settings.get("mode", "scramble")) == "delmar"
	m.refresh()
	m.focus = clampi(keep, 0, m.items.size() - 1)
	if keep_label != "":
		# By its name, not its place (KICK and MUTE go with the last guest, and LEAVE moved up under the press); gone: the top.
		var at := m.items.find_custom(func(it): return it.get("label") == keep_label)
		m.focus = at if at >= 0 else (m.items.size() - 1 if keep_label == "KICK PLAYER" and not leave_shown else 0)
	if not host and (not leave_shown or not m._live(m.focus)):
		m.focus = m.items.size() - 1
	_place_boards("lobby")
	if not host:
		_update_guest_settings()
	else:
		main.set_lobby_wait("")
	if host and (status_text == "" or status_text.begins_with("Hosting")):
		set_status("You're hosting. Invite friends, then FIGHT! when everyone's ready.")


func _start() -> void:
	if not Net.is_host():
		main._show_net_notice("Only the host can start.")
		return
	if Net._climber_count() < int(Modes.row(str(Net.settings.get("mode", "scramble"))).min_players):
		main._show_net_notice("Classic needs at least two players.")
		return
	main._start_online()


func _fill_cards() -> void:
	for ch in _board.get_children():
		ch.queue_free()
	var ids: Array = Net.members.keys()
	ids.sort()
	var n := 0
	var cols := _card_cols()
	for id in ids:
		var mem: Dictionary = Net.members[id]
		var ready: bool = id == 1 or bool(mem.get("ready", false))
		for p in mem.get("players", []):
			if n >= Net.MAX_CLIMBERS:
				break
			var tint: Color = p.get("tint", Color.WHITE) if p.get("tint") is Color else Color.WHITE
			var card := LuchaKit.card_frame(LuchaKit.CREAM, tint)
			card.position = Vector3((n % cols) * LuchaUI.CARD_DX, -(n / cols) * LuchaUI.CARD_DY, 0)
			var num := LuchaKit.poster_text("HOST" if id == 1 else "P%d" % (n + 1), 0.2, LuchaKit.CREAM, LuchaKit.INK, 0.04)
			num.position = Vector3(0, 0.56, 0.06)
			card.add_child(num)
			var mask := LuchaKit.mask_icon(tint, LuchaKit.GOLD)
			mask.position = Vector3(0, -0.04, 0.12)
			card.add_child(mask)
			var who := LuchaKit.poster_text(Net.display_name(str(p.get("name", "?")), id).split(" the ")[0].to_upper(), 0.13, LuchaKit.INK, LuchaKit.CREAM, 0.02)
			who.position = Vector3(0, -0.4, 0.06)
			card.add_child(who)
			var stamp := LuchaKit.ready_stamp(ready)
			stamp.position = Vector3(0.5, -0.8, 0.12)
			stamp.scale = Vector3.ONE * 0.85
			stamp.rotation.z = -0.18
			card.add_child(stamp)
			_board.add_child(card)
			n += 1
	LuchaUI.no_shadows(_board)


func _open_chat() -> void:
	if ui.current != "lobby" or not Net.online or not leave_shown: return
	Players.lobby_controls_blocked = true  # (the host's too: his typing moved his climber. _fill_lobby lets go)
	var m: Menu3D = ui.menus.lobby
	m.clear_items()
	m.set_header(LuchaKit.banner("CHAT"),Vector3(0,3.2,0))
	m.add_choice_button("SAY",Net.CHAT_PRESETS,0,func(i): chat.send(Net.CHAT_PRESETS[i]))
	m.add_button("TYPE MESSAGE",func(): chat.entry.grab_focus())
	m.add_button("BACK",_close_chat)
	m.refresh()
	m.open()
	chat.open(m)


func _close_chat() -> void:
	chat.close()
	var m: Menu3D = ui.menus.lobby
	m.set_header(_lobby_header(),Vector3(0,3.2,0))
	_fill_lobby()
	m.open()
	m.focus = maxi(0,m.items.find_custom(func(it):return it.get("label")=="CHAT"))


# ---------------------------------------------------------------- avatars

## The friend's Steam picture on the row's avatar disc, when Steam hands it over
## (GodotSteam: getPlayerAvatar -> avatar_loaded). Until then the initial shows.
var _avatar_wait := {}  # steam id -> [plate]


func _load_avatar(plate: Node3D, sid: int) -> void:
	if sid == 0 or not Net.steam_ok or not Steam.has_signal("avatar_loaded") or not Steam.has_method("getPlayerAvatar"):
		return
	if not Steam.is_connected("avatar_loaded", _on_avatar):
		Steam.connect("avatar_loaded", _on_avatar)
	if not _avatar_wait.has(sid):
		_avatar_wait[sid] = []
	_avatar_wait[sid].append(plate)
	Steam.getPlayerAvatar(Steam.AVATAR_MEDIUM, sid)


func _on_avatar(sid: int, size: int, data: PackedByteArray) -> void:
	if not _avatar_wait.has(sid) or size <= 0 or data.size() < size * size * 4:
		return
	var img := Image.create_from_data(size, size, false, Image.FORMAT_RGBA8, data)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = ImageTexture.create_from_image(img)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for plate in _avatar_wait[sid]:
		if not is_instance_valid(plate):
			continue
		var disc = plate.get_meta("avatar") if plate.has_meta("avatar") else null
		if disc is MeshInstance3D:
			(disc as MeshInstance3D).material_override = mat
			var ini := (plate as Node3D).get_node_or_null("initial")
			if ini != null:
				ini.visible = false
	_avatar_wait.erase(sid)
