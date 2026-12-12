extends Control
## Shared loading card. Progress is completed work, never an elapsed-time estimate.
const GOLD = LuchaKit.GOLD
const INK = LuchaKit.INK
const MIN_DISPLAY_MS := 2500
var progress := 0.0
var target := 0.0
var shown_at := 0
var completing := false
var status := "Preparing game…"
var peak_mode := false
var font: Font = ThemeDB.fallback_font
var title_font: Font = ThemeDB.fallback_font

func _ready() -> void:
 mouse_filter = Control.MOUSE_FILTER_STOP
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 begin_load()
 process_mode = Node.PROCESS_MODE_ALWAYS
 if ResourceLoader.exists(LuchaKit.TITLE_FONT):title_font = load(LuchaKit.TITLE_FONT)

func set_progress(value: float, message: String) -> void:
 target = clampf(value, 0.0, 1.0)
 status = message
 queue_redraw()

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
 if not visible:return
 var elapsed := (Time.get_ticks_msec() - shown_at) / 1000.0
 var t := clampf(elapsed * 1000.0 / MIN_DISPLAY_MS, 0.0, 1.0)
 var pace := t * (0.4 + 0.6 * t)
 var work := 0.82 * target + 0.10 * (1.0 - exp(-elapsed / 4.0))
 var ceiling := pace if completing else minf(pace, work)
 progress = move_toward(progress, maxf(progress, ceiling), minf(delta / maxf(Engine.time_scale,0.001),0.1) * (1.0 + progress))
 queue_redraw()

func binding(action: String, scheme: String) -> String:
 var names: Array[String] = []
 for b in Players.binds.get(scheme, {}).get(action, []):
  if not b.is_empty():names.append(Players.bind_label(b))
 return " / ".join(names) if not names.is_empty() else "Unbound"

func text_at(value: String, point: Vector2, size_px: int, color := Color.WHITE, heading := false) -> void:
 var face := title_font if heading else font
 if heading:draw_string_outline(face, point, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px, 5, INK)
 draw_string(face, point, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px, color)

func centered(value: String, x: float, y: float, size_px: int, color: Color, heading := false) -> void:
 var face := title_font if heading else font
 text_at(value, Vector2(x-face.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px).x/2.0,y),size_px,color,heading)

func plate(rect: Rect2, color: Color, radius := 15.0, border := 4) -> void:
 var style := StyleBoxFlat.new()
 style.bg_color=color
 style.border_color=INK
 style.set_border_width_all(border)
 style.set_corner_radius_all(int(radius))
 draw_style_box(style,rect)

func star(center: Vector2, radius: float, color: Color) -> void:
 var points := PackedVector2Array()
 for i in 10:
  var a := -PI/2.0+i*TAU/10.0
  points.append(center+Vector2(cos(a),sin(a))*(radius if i%2==0 else radius*0.46))
 draw_colored_polygon(points,color)
 points.append(points[0])
 draw_polyline(points,INK,3,true)

func pad_target(bind: Dictionary) -> Vector2:
 if bind.has("axis"):
  return {JOY_AXIS_TRIGGER_LEFT:Vector2(684,272),JOY_AXIS_TRIGGER_RIGHT:Vector2(916,272)}.get(int(bind.axis),Vector2.INF)
 return {JOY_BUTTON_A:Vector2(916,427),JOY_BUTTON_B:Vector2(950,393),JOY_BUTTON_X:Vector2(882,393),JOY_BUTTON_Y:Vector2(916,359),JOY_BUTTON_LEFT_SHOULDER:Vector2(684,306),JOY_BUTTON_RIGHT_SHOULDER:Vector2(916,306),JOY_BUTTON_BACK:Vector2(773,384),JOY_BUTTON_START:Vector2(826,384),JOY_BUTTON_LEFT_STICK:Vector2(685,388),JOY_BUTTON_RIGHT_STICK:Vector2(843,446),JOY_BUTTON_DPAD_UP:Vector2(738,425),JOY_BUTTON_DPAD_DOWN:Vector2(738,475),JOY_BUTTON_DPAD_LEFT:Vector2(713,450),JOY_BUTTON_DPAD_RIGHT:Vector2(763,450)}.get(int(bind.get("pad",-1)),Vector2.INF)

func lead(points: PackedVector2Array, color: Color) -> void:
 draw_polyline(points,INK,7,true)
 draw_polyline(points,color,3,true)
 draw_circle(points[-1],5,INK,true,-1,true)
 draw_circle(points[-1],3,color,true,-1,true)

func row_leads(action: String, point: Vector2) -> void:
 var right := point.x>800
 var start := point+Vector2(-18 if right else 402,5)
 var targets: Array[Vector2] = []
 for bind in Players.binds.get("pad",{}).get(action,[]):
  var target := pad_target(bind)
  if target==Vector2.INF or targets.has(target):continue
  targets.append(target)
  # Stop at the button edge so its glyph remains readable.
  var radius := 26.0 if target in [Vector2(916,427),Vector2(950,393),Vector2(882,393),Vector2(916,359)] else 18.0
  var end := target+target.direction_to(start)*radius
  var color := GOLD
  if bind.get("pad",-1)==JOY_BUTTON_X:color=Color("39baff")
  elif bind.get("pad",-1)==JOY_BUTTON_A:color=Color("77dc68")
  elif bind.get("pad",-1)==JOY_BUTTON_B:color=Color("ff5e6b")
  lead(PackedVector2Array([start,end]),color)

func row(action: String, caption: String, point: Vector2) -> void:
 var extra := 23 if action=="camera_players" else 0
 plate(Rect2(point+Vector2(-18,-34),Vector2(420,79+extra)),GOLD,13)
 plate(Rect2(point+Vector2(-8,-25),Vector2(400,58+extra)),LuchaKit.CREAM,9,2)
 text_at(binding(action,"pad")+"  ·  "+caption,point,23,LuchaKit.RED,true)
 text_at("Keyboard: "+binding(action,"kbm"),point+Vector2(0,25),18,INK)
 if action=="camera_players":text_at("Players → Personal → Piñata",point+Vector2(0,47),18,INK)

func controller() -> void:
 # Vector silhouette stays crisp at every window size; physical buttons remain labeled.
 var points := PackedVector2Array([Vector2(626,339),Vector2(653,316),Vector2(704,306),Vector2(738,322),Vector2(862,322),Vector2(896,306),Vector2(947,316),Vector2(974,339),Vector2(1021,512),Vector2(1010,555),Vector2(980,570),Vector2(950,562),Vector2(891,488),Vector2(709,488),Vector2(650,562),Vector2(620,570),Vector2(590,555),Vector2(579,512)])
 draw_colored_polygon(points,Color("fff7df"))
 points.append(points[0]);draw_polyline(points,INK,7,true)
 plate(Rect2(653,253,62,36),LuchaKit.RED,9)
 plate(Rect2(885,253,62,36),LuchaKit.RED,9)
 centered("LT",684,279,18,Color.WHITE,true)
 centered("RT",916,279,18,Color.WHITE,true)
 plate(Rect2(635,293,98,26),LuchaKit.RED,9)
 plate(Rect2(867,293,98,26),LuchaKit.RED,9)
 centered("LB",684,312,18,Color.WHITE,true)
 centered("RB",916,312,18,Color.WHITE,true)
 for pos in [Vector2(685,388),Vector2(843,446)]:
  draw_circle(pos,33,INK,true,-1,true)
  draw_circle(pos,25,LuchaKit.STRAP_BLUE,true,-1,true)
  draw_arc(pos,19,PI,TAU,24,LuchaKit.TURQUOISE,3,true)
 plate(Rect2(727,418,22,64),INK,3,0)
 plate(Rect2(706,439,64,22),INK,3,0)
 for button in [["Y",Vector2(916,359),GOLD],["X",Vector2(882,393),Color("39baff")],["B",Vector2(950,393),Color("ff5e6b")],["A",Vector2(916,427),Color("77dc68")]]:
  draw_circle(button[1],24,INK,true,-1,true)
  draw_circle(button[1],20,button[2],true,-1,true)
  centered(button[0],button[1].x,button[1].y+8,24,INK)
 plate(Rect2(757,375,32,18),INK,8,0)
 plate(Rect2(810,375,32,18),INK,8,0)
 star(Vector2(800,345),16,GOLD)

func _draw() -> void:
 draw_rect(Rect2(Vector2.ZERO,size),LuchaKit.BLUE)
 var k := minf(size.x/1600.0,size.y/900.0)
 draw_set_transform((size-Vector2(1600,900)*k)*0.5,0.0,Vector2.ONE*k)
 for i in 16:
  var a := i*TAU/16.0
  draw_colored_polygon(PackedVector2Array([Vector2(800,430),Vector2(800,430)+Vector2(cos(a),sin(a))*1800,Vector2(800,430)+Vector2(cos(a+0.15),sin(a+0.15))*1800]),Color("326de6"))
 # Poster borders and colorful bunting echo the arena and menu belts.
 plate(Rect2(-8,-12,1616,41),GOLD,0)
 for i in 25:
  var x := float(i)*66
  draw_colored_polygon(PackedVector2Array([Vector2(x,30),Vector2(x+58,30),Vector2(x+29,68)]),[LuchaKit.MAGENTA,LuchaKit.TURQUOISE,GOLD][i%3])
  draw_polyline(PackedVector2Array([Vector2(x,30),Vector2(x+29,68),Vector2(x+58,30)]),INK,3,true)
 plate(Rect2(295,64,1010,117),GOLD,23,5)
 plate(Rect2(310,77,980,90),Color("ff183c"),17,4)
 centered("KNOW YOUR CONTROLS",800,130,47,GOLD,true)
 star(Vector2(345,120),22,LuchaKit.TURQUOISE)
 star(Vector2(1255,120),22,LuchaKit.TURQUOISE)
 centered("Hold a limb button, then aim to reach and swing.",800,214,24,Color.WHITE)
 plate(Rect2(553,257,494,353),GOLD,35,5)
 plate(Rect2(564,268,472,331),LuchaKit.TURQUOISE,28,4)
 controller()
 var cards := [["zoom" if peak_mode else "camera_players","ZOOM OUT" if peak_mode else "CYCLE CAMERA",Vector2(75,285)],["pause","PAUSE",Vector2(75,480)],["lock","LOCK IN",Vector2(75,575)],["fart","TAUNT",Vector2(75,670)],["leg_l","LEFT FOOT",Vector2(1120,300)],["arm_l","LEFT HAND",Vector2(1120,395)],["leg_r","RIGHT FOOT",Vector2(1120,490)],["arm_r","RIGHT HAND",Vector2(1120,585)]]
 for card in cards:row_leads(card[0],card[2])
 var reset_start := Vector2(477,390)
 var reset_target := Vector2(684,306)
 lead(PackedVector2Array([reset_start,reset_target+reset_target.direction_to(reset_start)*48]),GOLD)
 lead(PackedVector2Array([Vector2(800,625),Vector2(700,418)]),GOLD)
 if peak_mode:lead(PackedVector2Array([Vector2(1320,642),Vector2(874,459)]),GOLD)
 for card in cards:row(card[0],card[1],card[2])
 centered("LEFT STICK · AIM LIMB",800,651,25,GOLD,true)
 centered("Mouse · Aim limb on keyboard",800,681,20,Color.WHITE)
 plate(Rect2(57,351,420,79),GOLD,13)
 plate(Rect2(67,360,400,58),LuchaKit.CREAM,9,2)
 text_at("LB · RESET",Vector2(75,385),23,LuchaKit.RED,true)
 text_at("Hold for 3 seconds",Vector2(75,410),18,INK)
 if peak_mode:centered("RIGHT STICK · LOOK",1320,668,20,GOLD,true)
 # A championship-belt loading bar, with a readable completed-work counter.
 plate(Rect2(53,732,1494,140),GOLD,22,5)
 plate(Rect2(66,744,1468,116),Color("ff183c"),15,3)
 centered(status,800,778,23,Color.WHITE,true)
 plate(Rect2(144,795,1240,42),LuchaKit.CREAM,12,3)
 if progress>0.0:
  draw_rect(Rect2(149,800,1230*progress,32),LuchaKit.TURQUOISE)
  for i in 24:
   var x := 149.0+i*51.25
   if x<149+1230*progress:draw_line(Vector2(x,800),Vector2(x,832),Color("178a85"),2,true)
 star(Vector2(105,810),27,LuchaKit.TURQUOISE)
 centered("%d%%" % floori(progress*100),1450,825,31,GOLD,true)
 plate(Rect2(-8,891,1616,20),GOLD,0)
