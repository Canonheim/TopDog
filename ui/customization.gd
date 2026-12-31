extends Control
## The wardrobe shares the ring, lighting, atlas and Menu3D controls.
const MAX_CLIMBERS := 10
const BELT_ROW := 5
const NEW_ROW := 6
const DELETE_ROW := 7

var main: Node
var menu: Menu3D
var stage: Node3D
const EFFECT_PREVIEW_SECONDS := 3.0
var effect_timer: Timer
var preview_burst: Node3D
var preview: Node3D
var hidden_base: Node3D
var base_was_visible := true
var active := false
var turn: Tween
var status: Node3D
var confirmation: Menu3D
var confirming := false

func _init(owner_main: Node) -> void:
	main = owner_main
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func on_screen(id: String) -> void:
	if id != "customize":
		confirming = false
		if confirmation != null:
			confirmation.close()
		if active:
			_stop_effect_preview()
			if is_instance_valid(preview):
				_discard_preview(preview)
				preview = null
			active = false
			stage.visible = false
			if is_instance_valid(hidden_base):
				hidden_base.visible = base_was_visible
		return
	if menu == null:
		_build()
	var entering := not active
	if entering:
		locked_show = ""
		belt_show = false
	active = true
	stage.visible = true
	if is_instance_valid(main.game.stage.base_root):
		hidden_base = main.game.stage.base_root
		if entering:
			base_was_visible = hidden_base.visible
		hidden_base.hide()
	_refresh()
	menu.open()
	main._tick_camera(0.0)

func _build() -> void:
	effect_timer = Timer.new()
	effect_timer.one_shot = true
	effect_timer.ignore_time_scale = true
	add_child(effect_timer)
	effect_timer.timeout.connect(_expire_effect_preview)
	menu = main.lucha._menu()
	main.lucha.menus.customize = menu
	menu.scale = Vector3.ONE * 0.43
	# The column where every column menu stands, the banner where every name goes (the
	# UI pass, 1f): this menu is drawn at 0.43, so the shared numbers are scaled to it.
	var k := LuchaUI.UI_SCALE / 0.43
	menu.column_x = Menu3D.MENU_COLUMN_X * k
	menu.top_y = Menu3D.MENU_TOP_Y * k
	menu.item_spacing = 0.76  # (nine rows since the belt, 12-24)
	var banner := LuchaKit.banner("CREATE YOUR CLIMBERS", 1.1 * k)
	menu.set_header(banner, Vector3(0, 3.2 * k, 0))
	menu.add_choice("CLIMBER", _climber_names(), Wardrobe.selected, _select_climber)
	menu.add_choice("HEAD", Wardrobe.HEAD_NAMES, 0, func(i): _set_choice("head", i))
	menu.add_choice("SKIN", Wardrobe.SKIN_NAMES, 0, func(i): _set_choice("skin", i))
	menu.add_choice("SPEEDO", _speedo_names(), 0, func(i): _set_choice("speedo", Wardrobe.speedo_choices()[i]))
	menu.add_choice("EFFECT", Wardrobe.EFFECT_NAMES, 0, func(i): _set_choice("effect", Wardrobe.EFFECTS[i]))
	menu.add_choice("BELT", Wardrobe.BELT_NAMES, 0, _set_belt)
	for i in [1, 2, 3, 4]:
		menu.items[i].value_only = true  # the value alone: the climber beside them shows what each changes
	menu.add_button("NEW CLIMBER", _add_climber)
	menu.add_button("DELETE", _ask_delete)
	menu.add_button("BACK", func(): main.show_screen("title"))
	# NEW and DELETE side by side (12-24: with the belt's row the column ran off the bottom of the screen).
	menu.items[NEW_ROW].side = -1.0
	menu.items[DELETE_ROW].side = 1.0
	menu.refresh()
	stage = Node3D.new()
	stage.name = "CustomizationDisplay"
	main.world.add_child(stage)
	var platform := LuchaKit.kit_model("customization_platform")
	platform.name = "DisplayPlatform"
	platform.scale = Vector3(1.0, 1.0, 1.0)  # (12-23: the circus drum is modelled at its size)
	stage.add_child(platform)

func _climber_names() -> Array:
	var names: Array = []
	for i in Wardrobe.profiles.size():
		# A selector label only; no counter floats above the character.
		names.append(str(i+1))
	return names

func _speedo_names() -> Array:
	return Wardrobe.speedo_choices().map(Wardrobe.speedo_name)

func _select_climber(index: int) -> void:
	locked_show = ""
	belt_show = false
	var direction := 1 if index > Wardrobe.selected else -1
	Wardrobe.selected = index
	Wardrobe.save()
	_refresh(direction)

func _cycle(direction: int) -> void:
	_select_climber(posmod(Wardrobe.selected + direction, Wardrobe.profiles.size()))

## NOT WON YET (12-24): a locked lock-in still shows its name and bursts, so you see what the climb would give you, with
## where to win it on the board; it is never put on the climber.
var locked_show := ""  # the locked effect on show, "" when what is shown is worn
var belt_show := false  # the belt asked for before it was won

func _set_belt(i: int) -> void:
	if i > 0 and not Wardrobe.unlocks.has_belt():
		belt_show = true
		locked_show = ""
		_refresh()
		Sound.play("tick", -4.0)
		return
	belt_show = false
	_set_choice("belt", i)

func _set_choice(field: String, value: Variant) -> void:
	belt_show = false
	if field == "effect":
		var was := locked_show
		locked_show = "" if Wardrobe.unlocks.has_effect(value) else str(value)
		if locked_show != "":
			_refresh()
			_play_effect(value)
			return
		if was != "" and Wardrobe.profiles[Wardrobe.selected].effect == value:
			_refresh()
			_play_effect(value)
			return
	else:
		locked_show = ""
	if Wardrobe.profiles[Wardrobe.selected][field] == value:
		return
	Wardrobe.profiles[Wardrobe.selected][field] = value
	Wardrobe.save()
	_refresh()
	if field == "effect":
		_play_effect(value)

func _play_effect(value: String) -> void:
	var prep = preload("res://ui3d/lock_effect_preparation.gd")
	if prep.is_attached(value):
		prep.preview_attached(value, preview, main.cam)
	else:
		preview_burst = prep.burst(value, main.cam)
		Sound.play("clap", -4.0)
	effect_timer.start(5.25 if value == "condor" else EFFECT_PREVIEW_SECONDS)

func _stop_effect_preview() -> void:
	if effect_timer != null:
		effect_timer.stop()
	if is_instance_valid(preview_burst):
		preview_burst.hide()
		preview_burst.queue_free()
	preview_burst = null

func _expire_effect_preview() -> void:
	if active:
		# Attached cosmetics can replace materials or leave decoration on the limbs.
		# Restore the dressed model as well as removing the temporary burst.
		_rebuild_preview(0)

func _add_climber() -> void:
	if Wardrobe.profiles.size() >= MAX_CLIMBERS:
		return
	locked_show = ""
	belt_show = false
	Wardrobe.profiles.append(Wardrobe.clean({}))
	Wardrobe.selected = Wardrobe.profiles.size()-1
	Wardrobe.save()
	_refresh(1)

func _ask_delete() -> void:
	if confirmation == null:
		confirmation = main.lucha._menu()
		main.lucha.menus.customize_delete = confirmation
		confirmation.column_x = -2.0
		confirmation.top_y = 0.4
		confirmation.add_button("YES, DELETE", _confirm_delete)
		confirmation.add_button("CANCEL", _cancel_delete)
	var question := "DELETE CLIMBER %d?\nARE YOU SURE?" % (Wardrobe.selected+1)
	if Wardrobe.profiles.size() == 1:
		question += "\nA NEW DEFAULT CLIMBER WILL REPLACE IT."
	# The question on the house's sign board, like the locked item's note (the UI pass, 12-30: loose words over the town).
	var ask := Node3D.new()
	var board := LuchaKit.sign_board()
	board.scale = Vector3.ONE * 2.0
	ask.add_child(board)
	var lines := question.split("\n")
	for i in lines.size():
		var words := LuchaKit.fit_words(lines[i], 3.5, 0.25, LuchaKit.RED if i == 0 else LuchaKit.INK, LuchaKit.CREAM)
		LuchaKit.center_digits(words)
		words.position = Vector3(0, ((lines.size() - 1) * 0.5 - i) * 0.27 - 0.03, 0.18)
		ask.add_child(words)
	confirmation.set_header(ask, Vector3(-1.75, 2.05, 0))
	AtlasPalette.theme_tree(confirmation)
	confirming = true
	menu.close()
	confirmation.open()
	confirmation.focus = 1

func _cancel_delete() -> void:
	confirming = false
	confirmation.close()
	menu.open()
	menu.focus = DELETE_ROW

func _confirm_delete() -> void:
	if not confirming:
		return
	locked_show = ""
	belt_show = false
	Wardrobe.profiles.remove_at(Wardrobe.selected)
	if Wardrobe.profiles.is_empty():
		Wardrobe.profiles.append(Wardrobe.clean({}))
	Wardrobe.selected = mini(Wardrobe.selected, Wardrobe.profiles.size()-1)
	Wardrobe.save()
	_refresh()  # (before the menu opens: after, it set the falling belts down at once)
	_cancel_delete()

func _refresh(direction := 0) -> void:
	var p: Dictionary = Wardrobe.profiles[Wardrobe.selected]
	menu.items[0].options = _climber_names()
	menu.items[0].index = Wardrobe.selected
	menu.items[1].index = p.head
	menu.items[2].index = p.skin
	menu.items[3].options = _speedo_names()  # (the plain colours, and the designs this player has open)
	menu.items[3].index = maxi(0, Wardrobe.speedo_choices().find(int(p.speedo)))
	menu.items[4].index = Wardrobe.EFFECTS.find(p.effect if locked_show == "" else locked_show)
	menu.items[BELT_ROW].index = int(p.belt)
	for i in 6:
		menu._relabel(i)
	menu.set_label(NEW_ROW, "NEW CLIMBER" if Wardrobe.profiles.size() < MAX_CLIMBERS else "10 CLIMBER LIMIT")
	menu.refresh()
	if status != null:
		status.free()
	var message := "" if Wardrobe.save_error.is_empty() else Wardrobe.save_error.to_upper()
	if message.is_empty() and locked_show != "":
		message = "LOCKED!\nREACH %s\nIN SOLO MODE" % Wardrobe.unlocks.REWARDS[Wardrobe.unlocks.place_of(locked_show)][1]
	elif message.is_empty() and belt_show:
		message = "LOCKED!\nBEAT THE PEAK\nIN SOLO MODE"
	status = Node3D.new()
	if message != "":
		# On the house's sign board, right of the climber's stand, where nothing else is.
		var board := LuchaKit.sign_board()
		board.scale = Vector3.ONE * 2.0
		status.add_child(board)
		var lines := message.split("\n")
		for i in lines.size():
			var words := LuchaKit.fit_words(lines[i], 3.5, 0.25, LuchaKit.RED if i == 0 else LuchaKit.INK, LuchaKit.CREAM)
			LuchaKit.center_digits(words)
			words.position = Vector3(0, ((lines.size() - 1) * 0.5 - i) * 0.29 + 0.07, 0.18)
			status.add_child(words)
	status.position = Vector3(5.2, -1.9, 0)
	menu.add_child(status)
	AtlasPalette.theme_tree(menu)
	_rebuild_preview(direction)

func _rebuild_preview(direction: int) -> void:
	_stop_effect_preview()
	if turn != null:
		turn.kill()
	if preview != null:
		_discard_preview(preview)
	var p: Dictionary = Wardrobe.profiles[Wardrobe.selected]
	preview = Wardrobe.model(p).instantiate()
	preview.name = "EditedClimber"
	preview.rotation.y = PI
	preview.scale = Vector3.ONE * Feel.get_k("body_scale")
	preview.position.y = 0.5
	# The same relaxed hands-on-hips display pose as the podium finishers.
	for side in [1, -1]:
		var pivot: Vector3 = preload("res://climber/body_layout.gd").model_at("shoulder_l" if side == 1 else "shoulder_r")
		var rotation := Basis(Vector3.BACK, side * deg_to_rad(-42.0))
		var shoulder := Transform3D(rotation, pivot - rotation * pivot)
		var elbow: Vector3 = preload("res://climber/body_layout.gd").model_at("elbow_l" if side == 1 else "elbow_r")
		var fold := Basis(Vector3.BACK, side * deg_to_rad(-138.0))
		var forearm := Transform3D(fold, shoulder * elbow - fold * elbow)
		for limb_name in ["Shoulder", "Wrist", "Hand"]:
			var limb := preview.find_child(("" if side == 1 else "L_") + limb_name, true, false) as Node3D
			if limb != null:
				limb.transform = (shoulder if limb_name == "Shoulder" else forearm) * limb.transform
	stage.add_child(preview)
	CelPass.celify(preview)
	Wardrobe.apply(preview, p)
	if direction != 0:
		preview.rotation.y += direction * 0.35
		turn = create_tween()
		turn.tween_property(preview, "rotation:y", PI, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _discard_preview(model: Node3D) -> void:
	model.hide()
	var draining:=false
	for child in model.get_children():
		if child.has_method("cancel_preview"):
			child.cancel_preview();draining=true
	if draining:
		# Let bounded async fitting unwind before freeing its script instance.
		await get_tree().process_frame
		if is_instance_valid(model):model.queue_free()
	elif is_instance_valid(model):
		model.free()

func _exit_tree() -> void:
	if is_instance_valid(stage):
		stage.queue_free()
	if is_instance_valid(menu):
		menu.queue_free()
