class_name PeakZones
extends RefCounted
## The Peak's zones: water (float, current, and the swim), wind and gusts, geysers,
## bounce lines, puffballs, lightning, the dark, the finish; and the drawn effects
## (waterfalls, mist, spores, snow...). Data: docs/peak/AUTHORING.md.

const WATER_DRAG := 1.1  # 1/s: how fast the water takes a floating body to its own speed
const HAND_DRAG := 7.5  # N per (m/s)^2 on a hand or foot moving under the surface: the swim
const FLOAT_DEPTH := 0.16  # a piece rides this far under the surface
const BOUNCE_COOL := 0.3

var peak: Peak
var waters: Array = []
var locks: Array = []  # water rows whose surface rises and falls on a clock (note 146: La Esclusa)
var pipes: Array = []  # whirlpools that take a body down a pipe and out at its mouth (note 146)
var winds: Array = []
var geysers: Array = []
var bounces: Array = []
var puffs: Array = []
var strikes: Array = []
var darks: Array = []
var opens: Array = []  # {def, area, poly}: open air by an area that is inside the mountain (the chutes down its face)
var finishes: Array = []
var jets: Array = []
var sounds: Array = []  # sound zones (E7): loops and one-shots placed by an area, near, on entering, now and then
var gated_fx: Array = []  # [particles, effect def]: effects that wait on a mover ("while", note 227)  # timed jets of steam or sparks from a nozzle (note 262)
var hold_zones: Array = []   # while the climber is in one, a named timed mover's timer waits (note 279)
var cross_zones: Array = []  # entering one sends named movers home, with a slam (note 279)
var rides: Array = []  # (a drop through one of these is a ride, not a fall: peak.gd _tick_fall)
var drip_lines: Array = []  # {def, area, nodes}: fat drips running down a line (La Cortina)
var flash := 0.0  # lightning's light, 0..1, read by the look
var _tags := {}  # tag -> Array of bodies
var _bounce_wait := 0.0
var _wet := false
var _wet_zone: Dictionary = {}  # the water the climber is in (or was last in)
var _paddle_wait := 0.0
var _churns: Array = []  # [the water's row, x0, x1, the next second it sprays]: a waterfall's foot
var water_bodies: Array = []  # the DRAWN water: one per connected stretch (see _build_bodies)
var _sheds: Array = []  # wheels that lift water and drop it
var _drip_until := 0.0  # the climber, just out of the water, drips until this second
var _drip_next := 0.0
var _torn_seen := 0  # the climber the torn-body guard was switched on for (its instance id)


func _init(p: Peak) -> void:
	peak = p


func tag(name: String, body: Object) -> void:
	if not _tags.has(name):
		_tags[name] = []
	(_tags[name] as Array).append(body)


## LATE EFFECTS: an effect marked `late` is built after every area, so it can find what the areas built after its own
## lay (st's great falls, note 142: built first, it found no water at its foot in the Sump, a1's, and had no churn).
var _late_fx: Array = []


func build_late() -> void:
	if _late_fx.is_empty():
		return
	for row: Array in _late_fx:
		_effect(row[0], row[1], row[2])
	_late_fx.clear()
	var done := {}
	for body: Dictionary in water_bodies:  # (a late fall's foam goes to bodies already finished: hand them their lists again)
		if not done.has(str(body.area)):
			done[str(body.area)] = true
			_finish_bodies(str(body.area))


func build_area(a: Dictionary, root: Node3D) -> void:
	var body_of := _build_bodies(a, root)
	_streamers_in(a, root)  # (wind or none: note 302)
	var zi := -1
	for z in a.get("zones", []):
		zi += 1
		var row: Dictionary = {"def": z, "area": str(a.id)}
		match str(z.type):
			"water":
				if z.has("lock"):
					row["lock_vis"] = _lock_vis(a, z, root)
					locks.append(row)
				if body_of.has(zi):
					row["body"] = body_of[zi]
					row["sea"] = (body_of[zi] as Dictionary).sea
				waters.append(row)
			"pipe":
				row["next"] = 0.0
				pipes.append(row)
			"wind":
				row["fx"] = _wind_fx(a, z, root)
				row["was"] = false
				winds.append(row)
			"geyser":
				row["fx"] = _geyser_fx(a, z, root)
				row["was"] = false
				row["warned"] = -1
				geysers.append(row)
			"bounce":
				if z.has("model"):
					_bounce_vis(a, z, root, row)
				elif z.has("squash_tag"):
					_bounce_squash(z, root, row)
				elif str(z.get("look", "")) == "rope":
					_rope_band(z, root, row)
				bounces.append(row)
			"drips":
				_drips_vis(z, root, row)
				drip_lines.append(row)
			"puff":
				var ball: Node3D = LuchaKit.kit_model("puffball")
				if ball == null:
					ball = LuchaKit.ball(float(z.r), peak.tone(a, "gill"))
				else:
					ball.scale = Vector3.ONE * (float(z.r) / 0.6)
				ball.position = Vector3(float(z.at[0]), float(z.at[1]), 0)
				root.add_child(ball)
				row["vis"] = ball
				row["back"] = -1.0
				row["popped"] = -99.0  # (when it last burst: its pop and its regrowing are drawn from this: note 197)
				row["rest_scale"] = ball.scale
				row["rest_pos"] = ball.position
				# IN A DARK PLACE THE PUFFBALLS ARE THE LIGHT (they are "the eyes"): each
				# casts a pale pool, so the route is drawn in light, and one that has burst
				# is dark until it grows back.
				for dz in a.get("zones", []):
					if str(dz.type) == "dark" and Peak.rect_has(dz.rect, Peak.v2(z.at), 1.0):
						var glow := OmniLight3D.new()
						glow.light_color = Color("#FFF0C8")
						glow.omni_range = 5.5
						glow.light_energy = 1.3
						glow.shadow_enabled = false
						glow.position = Vector3(float(z.at[0]), float(z.at[1]), 1.6)
						root.add_child(glow)
						row["glow"] = glow
						break
				puffs.append(row)
			"strike":
				row["n"] = -1
				row["warned"] = -1
				strikes.append(row)
			"dark":
				darks.append(row)
			"open":
				var ring := PackedVector2Array()
				for q in z.poly:
					ring.append(Vector2(float(q[0]), float(q[1])))
				row["poly"] = ring
				opens.append(row)
			"hold":
				hold_zones.append(row)
			"jet":
				row["next"] = 0.0
				row["was_on"] = false
				jets.append(row)
			"sound":
				row["armed"] = true
				row["was_in"] = false
				row["n"] = null  # (an "every" sound starts counting at its first tick: none is played as the course is built)
				if str(z.get("mode", "loop")) == "loop":
					row["p3"] = peak.audio.emitter(str(z.name), Peak.v2(z.get("at", [0.0, 0.0])), float(z.get("db", -6.0)), float(z.get("reach", 30.0)))
				sounds.append(row)
			"cross":
				row["in"] = false
				cross_zones.append(row)
			"finish":
				finishes.append(row)
			"ride":
				rides.append(row)
	for e in a.get("fx", []):
		if bool(e.get("late", false)):
			_late_fx.append([a, e, root])  # (built once every area is: build_late)
			continue
		_effect(a, e, root)
	_finish_bodies(str(a.id))
	_find_sheds(a, root)


# ================================================================ queries

func in_water(c: Climber) -> bool:
	return c != null and c.float_mode


## The water zone a point is in (the last one laid wins, as for a climber), or null.
func water_at(p: Vector2):
	var zone = null
	for row in waters:
		var z: Dictionary = row.def
		if Peak.rect_has(z.rect, p) and p.y < float(z.surface):
			zone = z
	return zone


## The drawn water (its row) whose surface is nearest a point over or in it, or {}.
func _water_row(p: Vector2) -> Dictionary:
	var best := {}
	var best_d := 2.5
	for row in waters:
		if not row.has("sea"):
			continue
		var z: Dictionary = row.def
		if p.x < float(z.rect[0]) - 0.3 or p.x > float(z.rect[2]) + 0.3:
			continue
		var d := absf(p.y - float(z.surface))
		if d < best_d:
			best_d = d
			best = row
	return best


## SPLASH (Del Mar's own: a fan of pale blobs thrown up and pulled back, two rings on the
## surface, and its sound). Something went into, or came out of, the water at `p`. size 1
## is a climber falling in. Small ones crowding one pool are thinned (a plank breaks into
## two dozen chunks).
func splash_at(p: Vector2, size: float, _speed := 3.0) -> void:
	var row := _water_row(p)
	if row.is_empty():
		Sound.play_at("splash" if size >= 0.7 else "splash_small", Vector3(p.x + Peak.ORIGIN.x, p.y + Peak.ORIGIN.y, 0), 0.0)
		return
	var gap := 0.05 if size >= 0.7 else 0.22
	if peak.clock - float(row.get("splashed", -9.0)) < gap:
		return
	row["splashed"] = peak.clock
	var sea: DelMarSea = row.sea
	if str((row.def as Dictionary).get("splash", "")) == "flat":
		# (a water whose splash is flat (`splash: "flat"`): its rings on the surface and its sound, no thrown blobs: the
		# flume's kicks and barrels threw pale balls under its front face, the floating-balls fault: the reviewer, 11-18)
		var at := Vector3(p.x + Peak.ORIGIN.x, sea.water_y + 0.02, 0.0)
		sea.ripple(at, size * 1.2)
		sea.ripple(at + Vector3(0.3, 0, 0), size * 0.7)
		Sound.play_at("splash" if size >= 0.7 else "splash_small", at, 0.0)
		return
	sea.splash(p.x + Peak.ORIGIN.x, size, 0.0)
	_pale(sea)


## IN THE DARK THE SPRAY STAYS PALE. Del Mar's blobs are lit by the scene: in its sun they
## are white, in a cave's lamp light their shaded side went smoke grey. The Peak's wear a
## copy of the same blob whose shade is only a little under its light.
static var _pale_blob: SphereMesh = null


func _pale(sea: DelMarSea) -> void:
	if _pale_blob == null:
		_pale_blob = DelMarSea._blob_mesh().duplicate() as SphereMesh
		var m := (_pale_blob.material as ShaderMaterial).duplicate() as ShaderMaterial
		m.set_shader_parameter("shadow_color", DelMarSea.SPLASH_TINT.darkened(0.14))
		_pale_blob.material = m
	for ch in sea.get_children():
		if ch is GPUParticles3D and (ch as GPUParticles3D).draw_pass_1 != _pale_blob:
			(ch as GPUParticles3D).draw_pass_1 = _pale_blob


## THE DARK FADES, AND HAS A FLOOR (Parker 11-12, the garden's Los Ojos: "its way too dark
## in here, it can be a little dim but not this and the lighting needs to fade between the
## places"). A dark box used to apply its whole strength in one frame the moment the
## climber came within 2 m of it, and its strength could be anything up to black. Now it
## deepens over DARK_FADE_M as you come up to the box, any change is eased in time, and no
## dark place on the mountain is stronger than DARK_MAX: the climber and the holds have to
## be readable everywhere.
const DARK_FADE_M := 7.0
const DARK_MAX := 0.55
const DARK_EASE := 3.0  # 1/s
var _dark := 0.0  # the darkness at the climber, eased


## How dark it is at the climber (eased; `frame` keeps it).
## Is p inside a ride (a drop that is the course's reward, not a fall)?
func in_ride(p: Vector2) -> bool:
	for row in rides:
		if Peak.rect_has(row.def.rect, p, 0.0):
			return true
	return false


func darkness(_p: Vector2) -> float:
	return _dark


## How far a point is out in the open air, 0 .. 1 (12-16: a fall down the mountain's outside passes the caves' heights, and
## their black sky stood over the valley at midday). It comes on over OPEN_FADE_M inside the outline, so it never jumps.
const OPEN_FADE_M := 5.0

func open_at(p: Vector2) -> float:
	var best := 0.0
	for row in opens:
		var ring: PackedVector2Array = row.poly
		if not Geometry2D.is_point_in_polygon(p, ring):
			continue
		var d := INF
		for i in ring.size():
			d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, ring[i], ring[(i + 1) % ring.size()])))
		best = maxf(best, smoothstep(0.0, OPEN_FADE_M, d))
	return best


## How dark a point is by the boxes alone, before easing.
func dark_at(p: Vector2) -> float:
	var d := 0.0
	for row in darks:
		var z: Dictionary = row.def
		var r: Array = z.rect
		var out := Vector2(maxf(maxf(float(r[0]) - p.x, p.x - float(r[2])), 0.0), maxf(maxf(float(r[1]) - p.y, p.y - float(r[3])), 0.0)).length()
		var near := clampf(1.0 - out / DARK_FADE_M, 0.0, 1.0)
		if near <= 0.0 or not _zone_on(z):
			continue
		var level := minf(float(z.level), DARK_MAX) * near * near * (3.0 - 2.0 * near)
		if z.has("flash"):
			var fl: Dictionary = z.flash
			if fposmod(peak.clock, float(fl.period)) < float(fl.on):
				level *= 0.15
		d = maxf(d, level)
	return d


# ================================================================ tick (physics)

func tick(delta: float) -> void:
	_bounce_wait = maxf(0.0, _bounce_wait - delta)
	_paddle_wait = maxf(0.0, _paddle_wait - delta)
	flash = maxf(0.0, flash - delta * 3.5)
	var c := peak.player
	_tick_free_drips(delta)
	_tick_jets(delta)
	_tick_sounds()
	_tick_wind_ropes()
	for g: Array in gated_fx:
		if is_instance_valid(g[0]):
			(g[0] as CPUParticles3D).emitting = _zone_on(g[1])
	_tick_strikes(c)
	_tick_puffs()
	_tick_locks()
	if c == null or c.state != Climber.State.LIVE:
		_clear_through()
		if not _pipe_run.is_empty():
			_pipe_abort()
		return
	if c.get_instance_id() != _torn_seen:
		_torn_seen = c.get_instance_id()
		c.torn_guard = true  # THE TORN-BODY GUARD, the whole mountain (note 219: climber.gd; a battery may turn it off after)
	var crunch_t = peak.things.get("_crunch_t")  # (the crunch timing a squeeze has first claim: CODE-THINGS's)
	c.torn_hold = crunch_t != null and float(crunch_t) > 0.0
	_tick_pipes(c)
	_tick_cross(c)
	if c.carried:
		return  # (a pipe has it: nothing else of the water, the wind or a bounce takes it on the way)
	# Sample after pipe travel. The following zones change velocity and forces,
	# but the physics step has not moved the body between them.
	var com := peak.local_of(c.centre_of_mass())
	_tick_ride_through(c, com)
	_tick_funnel(c, com)
	_tick_water(c, delta, com)
	_tick_wind(c, com)
	_tick_geysers(c, com)
	_tick_bounce(c, com)
	if not peak.finished:
		for row in finishes:
			for i in [0, 1]:
				if Peak.rect_has(row.def.rect, peak.local_of(c.limb_end(i))):
					peak.finish()


## A LOCK (note 146, La Esclusa; Parker: "keep it 14 s"): its water rises from `low` to `high` in `rise` s,
## holds `hold` s, drains in `drain` s, and at once rises again (`low_hold` s at the bottom, 0 here). The
## zone's rect reaches its highest water; its surface is moved every tick, so swimming, floating and the
## drain taking you down are the water's own.
func lock_level(lk: Dictionary, t: float) -> float:
	var lo := float(lk.low)
	var hi := float(lk.high)
	var r := float(lk.get("rise", 6.0))
	var h := float(lk.get("hold", 3.0))
	var d := float(lk.get("drain", 5.0))
	var b := float(lk.get("low_hold", 0.0))
	var cyc := fposmod(t + float(lk.get("phase", 0.0)), r + h + d + b)
	if cyc < r:
		return lerpf(lo, hi, cyc / r)
	if cyc < r + h:
		return hi
	if cyc < r + h + d:
		return lerpf(hi, lo, (cyc - r - h) / d)
	return lo


func _tick_locks() -> void:
	for row in locks:
		var z: Dictionary = row.def
		_lock_warn(row, z.lock)
		var level := lock_level(z.lock, peak.clock)
		z.surface = level
		z["vy"] = (lock_level(z.lock, peak.clock + 0.05) - level) / 0.05  # its speed, up or down
		if peak.player != null and not Peak.rect_has(z.rect, peak.near_p, 150.0):
			continue  # (the code review, 12-17: its water, falls and wheel were redrawn every tick from anywhere on the mountain)
		_lock_falls(row, z, level)
		var vis: Node3D = row.get("lock_vis")
		if vis != null and is_instance_valid(vis) and vis.has_meta("front"):
			var floor_y := float(z.rect[1])
			(vis.get_meta("front") as Node3D).scale.y = maxf(0.02, level + 0.16 - floor_y)  # (its top 0.16 over, as a body's: the waterline's wave)
			(vis.get_meta("top") as Node3D).position.y = level
			(vis.get_meta("mat") as ShaderMaterial).set_shader_parameter("surface_y", level + Peak.ORIGIN.y)
			(vis.get_meta("sea") as DelMarSea).water_y = level + Peak.ORIGIN.y
			if vis.has_meta("float"):
				(vis.get_meta("float") as Node3D).position.y = level
			if vis.has_meta("wheel"):
				var wd: Dictionary = z.lock.wheel
				var m: Dictionary = peak.things.movers.get(str(wd.mover), {})
				var f := clampf(float(m.get("zoff", 0.0)) / float(wd.get("travel", -3.0)), 0.0, 1.0)  # (the flap's travel, already eased)
				(vis.get_meta("wheel") as Node3D).rotation.z = -f * float(wd.get("turns", 2.0)) * TAU  # (clockwise as it opens)


## A FALL INTO A LOCK ENDS AT ITS SURFACE (the reviewer's q26, 11-18: the fill's white sheet was drawn on down through
## the deep water under it). Every fall drawn inside the lock's chamber is clipped at the level each tick, broken white
## where it meets it, with rings on the surface where it lands; once the level is over its mouth it is drowned: it
## shows only a faint boil, a slow ring now and then on the surface over the mouth.
var fall_sheets: Array = []  # every fall drawn: {area, x, top, foot, mat, node}


func _lock_falls(row: Dictionary, z: Dictionary, level: float) -> void:
	if not row.has("falls"):
		var r: Array = z.rect
		var mine: Array = []
		for f: Dictionary in fall_sheets:
			if str(f.area) == str(row.area) and float(f.x) >= float(r[0]) and float(f.x) <= float(r[2]) \
					and float(f.foot) >= float(r[1]) - 0.5 and float(f.foot) <= float(r[3]):
				mine.append(f)
		row["falls"] = mine
		row["ring_t"] = 0.0
		# A NEIGHBOUR'S FALL AT ITS RIM (note 161, the a1/a2 seam: a2's curl is `through`, its end on the flap's top
		# at 89.4, just over the chamber's top): a fall from another area that carries on (`through`) and ends at or
		# up to LOCK_RIM_ABOVE over the chamber's top is the lock's too. Under its end hangs a short spill of the same
		# water, LOCK_RIM_M long, cut at the lock's level like any fall in it, so it breaks white and rings at the
		# water whenever the water comes within reach; while the flap's own sheet takes it on (a `while` fall starting
		# at its end, open), nothing is drawn at the handover.
		var rims: Array = []
		for f: Dictionary in fall_sheets:
			if str(f.area) != str(row.area) and bool(f.get("through", false)) and is_instance_valid(f.node) 					and float(f.x) >= float(r[0]) - 0.3 and float(f.x) <= float(r[2]) + 0.3 					and float(f.foot) >= float(r[3]) - 0.5 and float(f.foot) <= float(r[3]) + LOCK_RIM_ABOVE:
				rims.append(_rim_spill(f))
		row["rims"] = rims
	var vis: Node3D = row.get("lock_vis")
	var sea: DelMarSea = vis.get_meta("sea") if vis != null and is_instance_valid(vis) and vis.has_meta("sea") else null
	for f: Dictionary in row.falls:
		var drowned := level >= float(f.top) - 0.05
		(f.mat as ShaderMaterial).set_shader_parameter("clip_y", level + Peak.ORIGIN.y)
		(f.node as Node3D).visible = not drowned
		if not f.has("steam"):
			f.steam = _impact_mist(f.node.get_parent(), float(f.x), level, maxf(0.45, float(f.w) * 0.5), WATER_DEPTH * 0.5)
		f.steam.position.y = level + 0.12
		f.steam.visible = not drowned and float(f.get("gate", {}).get("k", 1.0)) > 0.1
		if sea != null and peak.clock >= float(row.ring_t):
			# where it lands, a ring as each slug of water hits; drowned, a slow faint boil over the mouth
			row.ring_t = peak.clock + (1.1 if drowned else 0.35)
			sea.ripple(Vector3(float(f.x) + Peak.ORIGIN.x, level + Peak.ORIGIN.y, 0.0), 0.45 if drowned else 0.8)
	for rim: Dictionary in row.rims:
		var rf: Dictionary = rim.f
		var reach := clampf((level - (float(rf.foot) - LOCK_RIM_M)) / 0.3, 0.0, 1.0)  # (the water within its reach)
		var handed := float((rim.gate as Dictionary).get("k", 0.0)) if not (rim.gate as Dictionary).is_empty() else 0.0
		var show := reach * (1.0 - handed)
		rim.shown = show
		(rim.mat as ShaderMaterial).set_shader_parameter("clip_y", level + Peak.ORIGIN.y)
		var sp: MeshInstance3D = rim.node
		if is_instance_valid(sp):
			sp.visible = show > 0.001
			sp.transparency = 1.0 - show
		if show > 0.5 and sea != null and peak.clock >= float(rim.ring_t):
			rim.ring_t = peak.clock + 0.35
			rim.rings = int(rim.rings) + 1
			sea.ripple(Vector3(float(rf.x) + Peak.ORIGIN.x, level + Peak.ORIGIN.y, 0.0), 0.8)


const LOCK_RIM_ABOVE := 1.5  # m: a neighbour's fall ending this far over a lock's top is the lock's (note 161)
const LOCK_RIM_M := 1.4  # m: the spill under its end, down toward the water


## The spill under a neighbour's fall at a lock's rim: the same ribbon's water carried on LOCK_RIM_M down from its
## end (its own material, no white of its own: the lock's clip draws the white where it meets the water), and the
## flap's sheet that takes it on, if any. {f, node, mat, gate, ring_t, rings, shown}
func _rim_spill(f: Dictionary) -> Dictionary:
	var src: MeshInstance3D = f.node
	var x := float(f.x)
	var w := float(f.get("w", 0.5))
	var y0 := float(f.foot)
	var y1 := y0 - LOCK_RIM_M
	var l0 := float(f.get("len", 0.0))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v: Array in [[x - w * 0.5, y0, 0.0, l0], [x + w * 0.5, y0, 1.0, l0], [x + w * 0.5, y1, 1.0, l0 + LOCK_RIM_M],
			[x - w * 0.5, y0, 0.0, l0], [x + w * 0.5, y1, 1.0, l0 + LOCK_RIM_M], [x - w * 0.5, y1, 0.0, l0 + LOCK_RIM_M]]:
		st.set_uv(Vector2(float(v[2]), float(v[3])))
		st.add_vertex(Vector3(float(v[0]), float(v[1]), 0.0))
	var sp := MeshInstance3D.new()
	sp.name = "RimSpill"
	sp.mesh = st.commit()
	var m := (f.mat as ShaderMaterial).duplicate() as ShaderMaterial
	m.set_shader_parameter("top_white", 0.0)
	m.set_shader_parameter("foot_white", 0.0)
	m.set_shader_parameter("length_m", l0 + LOCK_RIM_M)
	sp.material_override = m
	sp.position = src.position
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sp.extra_cull_margin = 1.0
	sp.visible = false
	sp.transparency = 1.0
	if src.get_parent() != null:
		src.get_parent().add_child(sp)
	var gate := {}
	for g: Dictionary in _gated_falls:
		if g.has("x") and absf(float(g.x) - x) <= w * 0.5 + 1.0 and absf(float(g.top) - y0) <= 0.6:
			gate = g
			break
	return {"f": f, "node": sp, "mat": m, "gate": gate, "ring_t": 0.0, "rings": 0, "shown": 0.0}


## THE KEEPER HAULS HIS LEVER (note 146, page 1.13: "one second before each fill he hauls it over: that is the
## warning, as every danger on the mountain warns before it acts"): `warn` s before each rise the lever by his
## booth swings over with an iron clank; it eases back as the water comes.
func _lock_warn(row: Dictionary, lk: Dictionary) -> void:
	var warn := float(lk.get("warn", 0.0))
	if warn <= 0.0:
		return
	var period := float(lk.get("rise", 6.0)) + float(lk.get("hold", 3.0)) + float(lk.get("drain", 5.0)) + float(lk.get("low_hold", 0.0))
	var cyc := fposmod(peak.clock + float(lk.get("phase", 0.0)), period)
	var prev := float(row.get("prev_cyc", cyc))
	row["prev_cyc"] = cyc
	var at := period - warn
	if not (prev < at and cyc >= at):
		return
	var vis: Node3D = row.get("lock_vis")
	var lever: Node3D = vis.get_meta("lever") if vis != null and is_instance_valid(vis) and vis.has_meta("lever") else null
	var p := Peak.v2(lk.get("lever", [0, 0]))
	peak.audio.play("hammer_clang", p, -2.0, 0.7)
	peak.audio.play("plank_creak", p, -6.0, 0.8)
	if lever != null:
		# (MINE_PASS F-C1: 25 degrees back in 0.4 s; held through the rise; forward in 0.4 s as the flap shuts, 5.6 .. 6.0 s)
		var shut_at := float(lk.get("rise", 6.0)) - 0.4
		var tw := lever.create_tween()
		tw.tween_property(lever, "rotation:z", deg_to_rad(25.0), 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_interval(maxf(0.1, warn + shut_at - 0.4))
		tw.tween_property(lever, "rotation:z", 0.0, 0.4).set_trans(Tween.TRANS_SINE)


## The lock's water, drawn as the rest of the mountain's water is (a body's: _body_vis): Del Mar's surface on top
## and one front across the play space carrying the waterline, the depth (shallow and see-through near the top,
## darker down) and the still water's ripple. Its level moves: every tick the front is stretched to it and the
## surface set on it (_tick_locks). (Till 11-18 a flat panel of the river's colour behind the climb with a pale line
## on top: it read as a painted card, not deep water: the reviewer's q25.)
func _lock_vis(a: Dictionary, z: Dictionary, root: Node3D) -> Node3D:
	var x0 := float(z.rect[0])
	var x1 := float(z.rect[2])
	var floor_y := float(z.rect[1])
	var level := float(z.surface)
	var cols: Array = water_colors(a)
	# (A lock may take a body's `dark`, `murk` and `fade` (_body_vis), and `rings: false`: no still-water rings drawn on
	# its front. The black waters' first look, 11-20: seen from 2.1 the lock read as a glass tank, its tiled floor at
	# full depth and round "bubble" rings on it.)
	if z.has("dark"):
		var dk := float(z.dark)
		cols = [Color((cols[0] as Color).darkened(dk), (cols[0] as Color).a), Color((cols[1] as Color).darkened(dk), (cols[1] as Color).a)]
	if z.has("murk"):
		cols[1] = Color((cols[1] as Color).r, (cols[1] as Color).g, (cols[1] as Color).b, float(z.murk))
	if z.has("deep_dark"):
		cols[1] = _deep_darkened(cols[1], float(z.deep_dark))
	var front_z := minf(WATER_DEPTH * 0.5, float(z.get("front", WATER_DEPTH * 0.5)))
	var n := Node3D.new()
	# the front: x0 .. x1, 0 .. 1 high, stretched to the level every tick
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var still := Color(0.5, 1.0 if bool(z.get("rings", false)) else 0.0, 0.0, 1.0)  # (no current, a still patch: the body shader's vertex colour; its rings are gone, note 170)
	var steps := maxi(1, int(ceil((x1 - x0) / 0.5)))
	for i in steps:
		var xl := lerpf(x0, x1, float(i) / steps)
		var xr := lerpf(x0, x1, float(i + 1) / steps)
		for v: Vector3 in [Vector3(xl, 1, 0), Vector3(xr, 1, 0), Vector3(xr, 0, 0), Vector3(xl, 1, 0), Vector3(xr, 0, 0), Vector3(xl, 0, 0)]:
			st.set_color(still)
			st.add_vertex(v)
	var front := MeshInstance3D.new()
	front.mesh = st.commit()
	var fm := ShaderMaterial.new()
	fm.shader = WATER_BODY
	fm.set_shader_parameter("shallow_color", cols[0])
	fm.set_shader_parameter("deep_color", cols[1])
	fm.set_shader_parameter("surface_y", level + Peak.ORIGIN.y)
	fm.set_shader_parameter("mean_flow", 0.0)
	if z.has("fade"):
		fm.set_shader_parameter("fade_m", float(z.fade))
	fm.render_priority = 1
	front.material_override = fm
	front.position = Vector3(0, floor_y, front_z)
	front.scale.y = maxf(0.02, level + 0.16 - floor_y)
	front.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	front.extra_cull_margin = 16.0  # (stretched every tick: never culled by its first size)
	n.add_child(front)
	# the top: Del Mar's surface, riding the level
	var top := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(x1 - x0, front_z + WATER_DEPTH * 0.5)
	top.mesh = pm
	top.position = Vector3((x0 + x1) * 0.5, level, (front_z - WATER_DEPTH * 0.5) * 0.5)
	n.add_child(top)
	var sea := DelMarSea.new()
	n.add_child(sea)
	sea.dress(top, level + Peak.ORIGIN.y)
	var tm := top.material_override as ShaderMaterial
	if tm != null:
		tm.set_shader_parameter("shallow_color", cols[0])
		tm.set_shader_parameter("deep_color", cols[1])
		tm.set_shader_parameter("foam_tile_m", 7.0)
		tm.set_shader_parameter("foam_edge_m", 0.3)
		tm.set_shader_parameter("murk_min", 0.8)
		tm.set_shader_parameter("murk_max", 0.97)
	n.set_meta("front", front)
	n.set_meta("top", top)
	n.set_meta("mat", fm)
	n.set_meta("sea", sea)
	root.add_child(n)
	if (z.lock as Dictionary).has("lever"):
		# the keeper's lever by his booth (a stand-in until the booth is made): an iron arm with a brass knob
		var at := Peak.v2(z.lock.lever)
		var pivot := Node3D.new()
		pivot.position = Vector3(at.x, at.y, -1.5)
		var made: Node3D = Peak.kit("esclusa_keeper_lever")  # (frog and lever, one model, its origin the pivot)
		if made != null:
			pivot.add_child(made)
		else:
			var lean := Node3D.new()
			lean.rotation.z = -0.3  # (at rest it leans toward the chamber; hauled, it comes back past upright)
			var arm := LuchaKit.box(Vector3(0.08, 1.3, 0.08), Color("#3A3532"), Vector3(0, 0.65, 0))
			arm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			lean.add_child(arm)
			lean.add_child(LuchaKit.ball(0.11, Color("#C9A24A"), Vector3(0, 1.32, 0)))
			pivot.add_child(lean)
			root.add_child(LuchaKit.box(Vector3(0.5, 0.25, 0.3), Color("#3A3532"), Vector3(at.x, at.y + 0.12, -1.5)))
		root.add_child(pivot)
		n.set_meta("lever", pivot)
	var lk: Dictionary = z.lock
	if lk.has("wheel"):
		# THE GATE WHEEL (MINE_PASS F22): turned on the flap's own travel (_tick_locks). Its model's origin is the hub.
		var wd: Dictionary = lk.wheel
		var hub := Node3D.new()
		hub.name = "GateWheel"
		var wat := Peak.v2(wd.at)
		hub.position = Vector3(wat.x, wat.y, float(wd.z))
		var wheel: Node3D = Peak.kit("esclusa_gate_wheel")
		if wheel != null:
			hub.add_child(wheel)
		else:
			# (a stand-in: an iron rim of twelve lengths, two spokes across, the boss)
			var r := float(wd.get("d", 1.4)) * 0.5
			var iron := Color("#3A3532")
			for k in 12:
				var ang := TAU * k / 12.0
				var seg := LuchaKit.box(Vector3(TAU * r / 12.0 + 0.02, 0.07, 0.07), iron, Vector3(cos(ang) * r, sin(ang) * r, 0))
				seg.rotation.z = ang + PI * 0.5
				seg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				hub.add_child(seg)
			for ang: float in [0.0, PI * 0.5]:
				var spoke := LuchaKit.box(Vector3(r * 2.0, 0.05, 0.05), iron, Vector3.ZERO)
				spoke.rotation.z = ang
				spoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				hub.add_child(spoke)
			hub.add_child(LuchaKit.ball(0.09, Color("#C9A24A"), Vector3(0, 0, 0.04)))
		root.add_child(hub)
		n.set_meta("wheel", hub)
	if lk.has("gauge"):
		# THE GAUGE BOARD'S FLOAT (MINE_PASS F23): it rides the water (_tick_locks). Its model's origin is its waterline.
		var gd: Dictionary = lk.gauge
		var fl := Node3D.new()
		fl.name = "GaugeFloat"
		fl.position = Vector3(float(gd.x), float(z.surface), float(gd.z))
		var made_f: Node3D = Peak.kit("esclusa_gauge_float")
		if made_f != null:
			fl.add_child(made_f)
		else:
			var cork := LuchaKit.box(Vector3(0.7, 0.22, 0.18), Color("#C9B48E"), Vector3(0, 0.03, 0))  # (a stand-in: a pale float, a third under)
			cork.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			fl.add_child(cork)
		root.add_child(fl)
		n.set_meta("float", fl)
	return n


## A FAST RIDE PASSES THROUGH (note 147): the great falls' riders come down their shaft into the well's top at 15 to
## 25 m/s, where 5.11's two censers swing across the column; one rider in three landed on a bowl and lay there (the
## drop probes, 11-19). A ride zone may name movers (`through`): a climber falling faster than THROUGH_V into it
## passes through them for as long as he is in it. A slower one (5.11's own climbers, a miss off a censer) meets
## them as ever.
const THROUGH_V := 8.0
var _through: Array = []  # [climber body, mover node] pairs that do not collide now


func _tick_ride_through(c: Climber, com: Vector2) -> void:
	var nodes: Array = []
	for row in rides:
		var z: Dictionary = row.def
		if not z.has("through") or not Peak.rect_has(z.rect, com):
			continue
		for id in z.through:
			var m = peak.things.movers.get(str(id))
			if m != null:
				nodes.append_array((m as Dictionary).nodes)
	if nodes.is_empty():
		_clear_through()
		return
	if not _through.is_empty() or c.velocity().y > -THROUGH_V:
		return  # (passing already, or too slow to start)
	for b: RigidBody3D in c.bodies.values():
		for n in nodes:
			if n is PhysicsBody3D and is_instance_valid(n):
				b.add_collision_exception_with(n)
				_through.append([b, n])


## THE FALLS' FUNNEL (note 290, Parker 12-07: "make the funnel just spit you straight down the center, so you would
## miss the censers no matter what. No teleport"): a ride zone with `"funnel": {"x": x, "v": v}` steers whoever is in
## it to the line x and sets them falling at v (m/s, down), all while they keep moving and are seen the whole way.
const FUNNEL_STEER := 9.0  # 1/s: how hard it pulls the body's middle onto the line


## ...AND LETS YOU GO STRAIGHT (E19, note 290, Parker 12-07: "make the funnel just spit you straight down the center"):
## the tick the rider's middle leaves the funnel (it was in it a moment ago), every piece's sideways speed is put to
## nothing, so the steer that brought them onto the line never carries them off it below.
var funnel_exits := 0  # (for the probes)


func _tick_funnel(c: Climber, com: Vector2) -> void:
	var steered := false
	for row in rides:
		var z: Dictionary = row.def
		if not z.has("funnel"):
			continue
		if not Peak.rect_has(z.rect, com):
			if peak.clock - float(row.get("funnel_t", -99.0)) < 0.1:
				row["funnel_t"] = -99.0
				funnel_exits += 1
				for b: RigidBody3D in c.bodies.values():
					b.linear_velocity.x = 0.0
			continue
		row["funnel_t"] = peak.clock
		if steered:
			continue
		steered = true
		var fn: Dictionary = z.funnel
		var vx := clampf((float(fn.get("x", com.x)) - com.x) * FUNNEL_STEER, -8.0, 8.0)
		var vy := float(fn.get("v", -16.0))
		for b: RigidBody3D in c.bodies.values():
			b.linear_velocity = Vector3(vx, minf(vy, b.linear_velocity.y) if vy < 0.0 else vy, 0.0)
			b.angular_velocity = b.angular_velocity * 0.5


func _clear_through() -> void:
	for pair: Array in _through:
		if is_instance_valid(pair[0]) and is_instance_valid(pair[1]):
			(pair[0] as PhysicsBody3D).remove_collision_exception_with(pair[1])
	_through.clear()


## A WHIRLPOOL AND ITS PIPE (note 146; Parker 11-14: "Put a little whirl pool that goes to a pipe. If you get
## sucked in, you go in the pipe and get popped out in the little alcove"): a body whose middle is under the
## water in `rect` is taken: it lets go of everything and comes out of the pipe's mouth at `to`, moving at
## `vel`, with a splash at each end. (A ride zone round both, in the area file, keeps it from counting as
## a fall.)
## OVER A SECOND, ANIMATED (notes 159 and 202, Parker 11-28: "have it take a second and have an animation when
## you get sucked into the tube instead of an instant teleport"; of the void: "some kind of animation to voiding
## out when you fall"). One pipe code, each pipe its own `look`:
## - the waterworks' (the default): caught limp, swung once round the eye with the swirl (`eye` [x, y], default
##   the rect's middle at its top; `spin` +1 counter-clockwise, -1 clockwise), drawn down and squashed into it with
##   a gurgle and bubbles, a beat gone in the pipe (its sound running off under the floor), then spat out of the
##   mouth with a gush, on at `vel`;
## - "void" (the temple's lower hall): drawn down limp while the dark closes over you from the edges of the
##   screen, a deep rush falling away, a beat of black, then out at the dog's mouth (note 203: its jaw opens as
##   you come and shuts after: `jaw`, below).
## Every fall in still comes out at `to`. PIPE_TIMES are the steps (s from caught), one row per look.
const PIPE_TIMES := {
	"": {"swirl": 0.5, "down": 0.75, "out": 1.0},
	"void": {"swirl": 0.0, "down": 0.6, "out": 1.0},
}
## THE MOUTH THAT SPITS YOU OUT (note 203, Parker 11-28: "the mouth should open to spit you out"): a void pipe's
## `jaw` names the part that opens: {"deco": a deco's model id in the pipe's area (default "mask_first_dog"),
## "node": a part inside that model to move, or "" to move the whole deco (default "mask_jaw", the part the head
## is made with), "hinge": [y, z] in the moved node's parent's units, about which it tips (default its own origin),
## "open": the tip in degrees, its front edge down and out (default 14), "drop": metres it drops (default 0.5)}.
## It opens over JAW_OPEN_S just before you come out, holds while you leave, and shuts over JAW_SHUT_S.
## `"jaw": {}` turns the defaults on for any pipe; `"jaw": false` keeps a void's mouth still.
const JAW_OPEN_S := 0.22
const JAW_HOLD_S := 0.55
const JAW_SHUT_S := 0.5
var _pipe_run: Dictionary = {}  # the pipe taking the climber now: {row, c, t, look, from, eye, ...}
var _jaws: Array = []  # [row, node, rest transform, seconds since it began to open, spec]
var _void_dark := 0.0  # 0..1: how far the dark has closed over the screen (the void's look)
var _void_layer: CanvasLayer = null
var _void_rect: ColorRect = null
var cam_cut := false  # set every tick a pipe holds the climber unseen far away: main's camera is put there (it clears it)
const VOID_SHADER := preload("res://stages/peak/peak_void_dark.gdshader")


## True while a pipe has the climber (probes read it).
func pipe_busy() -> bool:
	return not _pipe_run.is_empty()


## A ZONE THAT WAITS ON A MOVER (the summit's machine room, Parker 11-28: its dark, and the spit out of the door when
## the light dies): `"while": {"mover": id, "home": true}` is on only while that mover is at home (`false`: only while
## it is away). Every zone without "while" is always on.
func _zone_on(z: Dictionary) -> bool:
	if not z.has("while"):
		return true
	var w: Dictionary = z["while"]
	return peak.things.mover_home(str(w.get("mover", ""))) == bool(w.get("home", true))


## A NOZZLE'S JET (note 262, Parker 12-05: "this little nozzle should be spraying a jet of steam"): a "jet" zone at `at`
## blows `kind` (steam, sparks, smoke) along `dir` in a burst for `on` s of every `per` s (from `ph`), timed to the
## drive it belongs to, and a thin `trickle` between; a hiss at each burst. Only while its area is near.
func _tick_jets(delta: float) -> void:
	for row in jets:
		var z: Dictionary = row.def
		if not bool(peak._area_active.get(row.area, true)):
			continue
		var at := Peak.v2(z.at)
		if peak.player != null and peak.near_p.distance_to(at) > 45.0:
			continue
		var per := maxf(0.2, float(z.get("per", 4.0)))
		var on := fposmod(peak.clock - float(z.get("ph", 0.0)), per) < float(z.get("on", 0.6))
		var dir := Peak.v2(z.get("dir", [1.0, 0.0]))
		if on and not bool(row.was_on):
			peak.audio.play(str(z.get("sound", "steam_hiss")), at, float(z.get("db", -6.0)))
		row.was_on = on
		row.next = float(row.next) - delta
		if row.next <= 0.0:
			var sc := float(z.get("scale", 1.0))
			var jz := float(z.get("z", 0.5))  # (the nozzle's own depth: COURSE-a6, 12-08)
			var jt := tone_of(str(row.area), str(z.get("tone", "")))  # (E3: its own colour, a hex or an area tone)
			if on:
				burst(at + dir * 0.2, str(z.get("kind", "steam")), sc, dir, jz, jt)
				row.next = float(z.get("every", 0.09))  # (E3: a sparse kind, a leaf or a feather, puffs less often)
			elif float(z.get("trickle", 0.0)) > 0.0:
				burst(at, str(z.get("kind", "steam")), sc * float(z.trickle), dir, jz, jt)
				row.next = 0.7
			else:
				row.next = 0.2


## A SOUND ZONE (E7, the never-built rows of 12-09: the frogs' croaks, a4.3's rush in the lift's column, a8's hum under
## the grating and before a car comes, a10.5's kites' rattle). `name` (a file of audio/sfx/peak, its variants picked
## at random), `db`, `pitch`, and a `mode`:
##   loop   always sounding at `at`, heard within `reach` m; silent while its `while` is off (as an effect's) and while
##          its area is far. `mover`: with `ride`, it is carried at `off` [dx, dy] from that mover; with `swell` [from,
##          to], it comes up from silence (and its pitch a little) as the path mover's share of its road goes from
##          `from` to `to` (a car coming: [0.6, 0.9]; a car going: [0.4, 0.1]).
##   near   once as the climber comes within `r` m of `at` (again after they have gone 1.5 r away).
##   enter  once as the climber's middle comes into `rect`.
##   every  every `per` s, `ph` s into it, while the climber is within `reach` m (and its `while` is on).
const SOUND_GLIDE := 0.15  # a loop's loudness glides this share of the way each tick (never a jump)


func _tick_sounds() -> void:
	var c := peak.player
	var have := c != null and c.state == Climber.State.LIVE
	var com := peak.near_p if have else Vector2.INF
	for row in sounds:
		var z: Dictionary = row.def
		var near_area := bool(peak._area_active.get(row.area, true))
		var at := Peak.v2(z.get("at", [0.0, 0.0]))
		var db := float(z.get("db", -6.0))
		var pitch := float(z.get("pitch", 1.0))
		match str(z.get("mode", "loop")):
			"loop":
				var p3: AudioStreamPlayer3D = row.get("p3")
				if p3 == null:
					continue
				if not near_area and p3.volume_db < -79.0:
					continue  # (the code review, 12-17: far and already silent)
				var on := near_area and _zone_on(z)
				if z.has("mover"):
					var mv: Dictionary = peak.things.movers.get(str(z.mover), {})
					if not mv.is_empty():
						if bool(z.get("ride", false)):
							var q := peak.things._mover_at(mv) + Peak.v2(z.get("off", [0.0, 0.0]))
							p3.position = Vector3(q.x, q.y, 0.0)
						if z.has("swell"):
							var sw: Array = z.swell
							var k := clampf(inverse_lerp(float(sw[0]), float(sw[1]), peak.things.mover_share(str(z.mover))), 0.0, 1.0)
							db += lerpf(-30.0, 0.0, k)
							pitch *= lerpf(0.85, 1.1, k)
							on = on and k > 0.0
				p3.volume_db = lerpf(p3.volume_db, db + 4.0 if on else -80.0, SOUND_GLIDE)
				p3.pitch_scale = maxf(0.05, pitch)
			"near":
				if not have or not near_area:
					continue
				var d := com.distance_to(at)
				var r := float(z.get("r", 8.0))
				if bool(row.armed) and d < r:
					row.armed = false
					peak.audio.play(str(z.name), at, db, pitch)
				elif d > r * 1.5:
					row.armed = true
			"enter":
				if not have or not z.has("rect"):
					continue
				var inside := Peak.rect_has(z.rect, com)
				if inside and not bool(row.was_in):
					peak.audio.play(str(z.name), at if z.has("at") else com, db, pitch)
				row.was_in = inside
			"every":
				var per := maxf(0.2, float(z.get("per", 8.0)))
				var n := int(floor((peak.clock - float(z.get("ph", 0.0))) / per))
				if row.n == null:
					row.n = n
				if n == int(row.n):
					continue
				row.n = n
				if have and near_area and _zone_on(z) and com.distance_to(at) < float(z.get("reach", 30.0)):
					peak.audio.play(str(z.name), at, db, pitch)


## THE SUMMIT'S WAY OUT (note 279): a "hold" zone keeps the timed mover `mover` from running out while the climber
## is in it; a "cross" zone, entered, sends every mover in `resets` home at once with a slam and dust at `at`.
func holding(mover_id: String) -> bool:
	var c := peak.player
	if c == null or c.state != Climber.State.LIVE:
		return false
	var com := peak.local_of(c.centre_of_mass())
	for row in hold_zones:
		if str(row.def.get("mover", "")) == mover_id and Peak.rect_has(row.def.rect, com):
			return true
	return false


func _tick_cross(c: Climber) -> void:
	var com := peak.local_of(c.centre_of_mass())
	for row in cross_zones:
		var inside := Peak.rect_has(row.def.rect, com)
		if inside and not bool(row["in"]):
			var any := false
			for id in row.def.get("resets", []):
				if not peak.things.mover_home(str(id)):
					any = true
				peak.things.mover_reset(str(id))
			if any:
				var at := Peak.v2(row.def.at) if row.def.has("at") else com
				burst(at, "dust", 1.4, Vector2.LEFT)
				peak.audio.play("cart_crash", at, -2.0, 0.8)
		row["in"] = inside


func _tick_pipes(c: Climber) -> void:
	if not _pipe_run.is_empty():
		_tick_pipe_run(c)
		return
	var com := peak.local_of(c.centre_of_mass())
	for row in pipes:
		var z: Dictionary = row.def
		if peak.clock < float(row.next) or not Peak.rect_has(z.rect, com) or not _zone_on(z):
			continue
		var look := "void" if str(z.get("look", "")) == "void" else ""
		var rect: Array = z.rect
		var eye := Peak.v2(z.eye) if z.has("eye") else Vector2((float(rect[0]) + float(rect[2])) * 0.5, float(rect[3]) - 0.3)
		if look == "void":
			eye = Vector2(com.x, com.y - 1.6)  # (the void takes you straight down where you fell)
			burst(com, "void", 1.6, Vector2.DOWN)
			peak.audio.play("wind_gust", com, -1.0, 0.55)  # the deep rush, falling away
			peak.audio.play("fall_wind_loop", com, -4.0, 0.5)
		else:
			splash_at(com, 1.0)
			peak.audio.play("water_paddle", com, 0.0, 0.6)
		c.carry_begin()
		for id in z.get("resets", []):  # (note 272: the void's spit-out leaves the machine room as you found it)
			peak.things.mover_reset(str(id))
		var off := com - eye
		var sp := float(z.get("spin", 1.0))
		_pipe_run = {"row": row, "c": c, "t": 0.0, "look": look, "from": com, "eye": eye,
			"r0": clampf(off.length(), 0.25, 1.0), "a0": off.angle() if off.length() > 0.05 else PI * 0.5,
			"spin": -1.0 if sp < 0.0 else 1.0, "gone": false, "jaw": false, "gurgled": false}
		return


## One tick of the pipe that has the climber (the steps: PIPE_TIMES).
func _tick_pipe_run(c: Climber) -> void:
	var run := _pipe_run
	if run.c != c or not c.carried:
		_pipe_abort()
		return
	run.t = float(run.t) + 1.0 / Engine.physics_ticks_per_second
	var t := float(run.t)
	var z: Dictionary = (run.row as Dictionary).def
	var tm: Dictionary = PIPE_TIMES[run.look]
	var to := Peak.v2(z.to)
	var vel := Peak.v2(z.get("vel", [0, 0]))
	var eye: Vector2 = run.eye
	var from: Vector2 = run.from
	if t >= float(tm.out):
		_pipe_out(c, to, vel)
		return
	if run.look == "void":
		# drawn down limp, turning a little, the dark closing over the screen from its edges
		var down := float(tm.down)
		if t < down:
			var e := pow(t / down, 2.0)
			_void_dark = smoothstep(0.0, 1.0, t / down)
			c.carry_to(peak.world_of(from.lerp(eye, e)), 0.6 * e * float(run.spin), Vector2.ONE * lerpf(1.0, 0.75, e), lerpf(1.0, 0.8, e))
		else:
			_void_dark = 1.0
			run.gone = true
			cam_cut = true  # (every tick while black: the camera waits at the mouth)
			c.carry_to(peak.world_of(to), 0.0, Vector2.ONE * 0.6, 0.6, false)  # (gone: waiting in the mouth, unseen)
			if not bool(run.get("slotted", false)) and t >= float(tm.out) - JAW_OPEN_S - JAW_SLOTS_LEAD:
				run["slotted"] = true
				_jaw_slots(run.row)
			if not bool(run.jaw) and t >= float(tm.out) - JAW_OPEN_S:
				run.jaw = true
				_jaw_open(run.row)
		return
	# the waterworks': once round the eye with the swirl, the circle tightening, then down and squashed into it
	var swirl := float(tm.swirl)
	var sink := float(tm.down)
	if t < swirl:
		var k := t / swirl
		var a := float(run.a0) + float(run.spin) * TAU * k  # (once round, the circle tightening)
		var r := lerpf(float(run.r0), 0.3, k)
		var at := eye + Vector2(cos(a) * r, 0.0)  # (the swirl lies in the water: seen edge-on, it swings side to side)
		at.y = lerpf(from.y, eye.y + 0.15, k) + sin(a) * r * 0.12
		at = from.lerp(at, smoothstep(0.0, 0.2, k))  # (taken from where it was: no snap onto the circle)
		c.carry_to(peak.world_of(at), float(run.spin) * TAU * k * 1.2, Vector2.ONE, 1.0)
		if randf() < 0.25:
			burst(at + Vector2(randf_range(-0.4, 0.4), 0.1), "drops", 0.35, Vector2.UP, 0.4)
	elif t < sink:
		var k := (t - swirl) / (sink - swirl)
		if not bool(run.gurgled):
			run.gurgled = true
			peak.audio.play("water_paddle", eye, 2.0, 0.45)  # the gurgle
			peak.audio.play("drip", eye, 0.0, 0.6)
			burst(eye + Vector2(0, 0.1), "drops", 1.0, Vector2.UP, 0.4)
		var at := eye + Vector2(cos(float(run.a0)) * 0.3 * (1.0 - k), 0.15 - 0.9 * k * k)  # (on from where the swirl left it)
		var sq := Vector2(lerpf(1.0, 0.35, k), lerpf(1.0, 0.12, k))  # squashed into the eye: narrowed, then flattened
		c.carry_to(peak.world_of(at), float(run.spin) * TAU * (1.2 + k * 0.8), sq, lerpf(1.0, 0.25, k))
		if randf() < 0.5:
			burst(eye + Vector2(randf_range(-0.3, 0.3), 0.05), "drops", 0.4, Vector2.UP, 0.3)  # bubbles
	else:
		if not bool(run.gone):
			run.gone = true
			peak.audio.play("water_paddle", eye.lerp(to, 0.5) + Vector2(0, -1.0), -2.0, 0.5)  # the pipe running off under the floor
		if eye.distance_to(to) > 20.0:
			cam_cut = true  # (a long pipe: the camera cuts to its mouth; a short one follows you along it)
		c.carry_to(peak.world_of(to), 0.0, Vector2.ONE * 0.5, 0.5, false)  # (in the pipe: unseen)


func _pipe_out(c: Climber, to: Vector2, vel: Vector2) -> void:
	var run := _pipe_run
	_pipe_run = {}
	var row: Dictionary = run.row
	row.next = peak.clock + 1.5
	if run.look == "void" and not bool(run.jaw):
		_jaw_open(row)
	c.carry_to(peak.world_of(to), 0.0, Vector2.ONE, 1.0, true)
	c.carry_end(vel)
	var d := vel.normalized() if vel.length() > 0.01 else Vector2.UP
	if run.look == "void":
		burst(to, "void", 1.2, d)
		burst(to, "dust", 1.0, d)
		peak.audio.play("puffball_pop", to, 3.0, 0.8)
		return
	burst(to, "drops", 1.6, d)
	burst(to, "drops", 1.0, d.rotated(0.3))
	splash_at(to, 0.9)
	peak.audio.play("water_paddle", to, 3.0, 0.8)  # the gush


## The climb is left (the code review, 12-17): a pipe ride and the void's dark over the screen end with it. The dark is a
## canvas layer that hiding the Peak does not hide, and only the tick and frame, now stopped, ever cleared it.
## The mountain's clock goes back by `by` seconds (a continue): what is stamped with it goes back too, or a burst puff stayed
## gone and a pipe stayed shut for as long again.
func clock_back(by: float) -> void:
	for row: Dictionary in puffs + pipes + strikes + geysers + bounces + waters:
		for key in ["back", "popped", "next", "struck", "seep_at", "touch_t", "splashed", "funnel_t", "ring_t"]:
			if not row.has(key):
				continue
			if key == "back":
				if float(row.back) >= 0.0:  # (under 0 it is whole)
					row.back = maxf(0.0, float(row.back) - by)
			else:
				row[key] = float(row[key]) - by
	for row in strikes:
		row.n = -1  # (each takes its place in the rhythm again at its next tick)
	for row in sounds:
		row.n = null
	for ch in _churns:
		ch[3] = float(ch[3]) - by
	_drip_until -= by
	_drip_next -= by


func leave() -> void:
	if not _pipe_run.is_empty():
		_pipe_abort()
	_clear_through()
	_void_dark = 0.0
	if _void_layer != null:
		_void_layer.visible = false


func _pipe_abort() -> void:
	var run := _pipe_run
	_pipe_run = {}
	_void_dark = 0.0
	var c = run.get("c")
	if c != null and is_instance_valid(c) and (c as Climber).carried:
		(c as Climber).carry_end()


## The jaw's part (note 203), found once: [the node, its rest transform, the spec], or [] when there is none.
func _jaw_of(row: Dictionary) -> Array:
	if row.has("jaw_node"):
		return row.jaw_node
	row["jaw_node"] = []
	var z: Dictionary = row.def
	var spec = z.get("jaw", {} if str(z.get("look", "")) == "void" else null)
	if not spec is Dictionary:
		return row.jaw_node
	var root: Node = peak._roots.get(row.area)
	if root == null:
		return row.jaw_node
	var want := str((spec as Dictionary).get("deco", "mask_first_dog"))
	var part := str((spec as Dictionary).get("node", "mask_jaw"))
	for n in root.find_children("*", "Node3D", true, false):
		if str(n.get_meta("deco", "")) != want:
			continue
		var target: Node3D = n
		if part != "":
			target = n.find_child(part, true, false) as Node3D
		if target != null:
			row["jaw_node"] = [target, target.transform, spec]
		break
	return row.jaw_node


## THE JAW'S SLOTS BREATHE DUST FIRST (E14, a5.2: "dust from the jaw's slots before it starts up"): a jaw whose spec
## names `slots` [[x, y(, z)], ...] puffs dust from each, a grit's trickle with it, JAW_SLOTS_LEAD s before it opens
## (the camera waits at the mouth then, so it is seen). `slot_scale`: how big each puff is (0.8).
const JAW_SLOTS_LEAD := 0.5
var slot_puffs := 0  # (for the probes)


func _jaw_slots(row: Dictionary) -> void:
	var spec = row.def.get("jaw", null)
	if not spec is Dictionary or not (spec as Dictionary).has("slots"):
		return
	var sc := float((spec as Dictionary).get("slot_scale", 0.8))
	var first := true
	for q in (spec as Dictionary).slots:
		var at := Vector2(float(q[0]), float(q[1]))
		burst(at, "dust", sc, Vector2.DOWN, float(q[2]) if (q as Array).size() > 2 else 0.5)
		slot_puffs += 1
		if first:
			first = false
			peak.audio.play("dust_trickle", at, -4.0, 0.8)


func _jaw_open(row: Dictionary) -> void:
	var j := _jaw_of(row)
	if j.is_empty():
		return
	for e in _jaws:
		if e[1] == j[0]:
			e[3] = 0.0
			return
	_jaws.append([row, j[0], j[1], 0.0, j[2]])
	peak.audio.play("stone_grind_loop", Peak.v2(row.def.to), -3.0, 0.6)  # the grind of stone


func _frame_jaws(delta: float) -> void:
	for i in range(_jaws.size() - 1, -1, -1):
		var e: Array = _jaws[i]
		var n: Node3D = e[1]
		if not is_instance_valid(n):
			_jaws.remove_at(i)
			continue
		e[3] = float(e[3]) + delta
		var t := float(e[3])
		var rest: Transform3D = e[2]
		if t >= JAW_OPEN_S + JAW_HOLD_S + JAW_SHUT_S:
			n.transform = rest
			_jaws.remove_at(i)
			continue
		var k := 1.0
		if t < JAW_OPEN_S:
			k = smoothstep(0.0, 1.0, t / JAW_OPEN_S)
		elif t > JAW_OPEN_S + JAW_HOLD_S:
			k = 1.0 - smoothstep(0.0, 1.0, (t - JAW_OPEN_S - JAW_HOLD_S) / JAW_SHUT_S)
		n.transform = jaw_pose(rest, e[4], k, n)


## The jaw `k` of the way open (0 shut at rest, 1 open), in its parent's frame.
static func jaw_pose(rest: Transform3D, spec: Dictionary, k: float, n: Node3D) -> Transform3D:
	var hinge := rest.origin
	if spec.has("hinge"):
		hinge = Vector3(rest.origin.x, float(spec.hinge[0]), float(spec.hinge[1]))
	var tip := Transform3D(Basis(Vector3.RIGHT, deg_to_rad(float(spec.get("open", 14.0))) * k), Vector3.ZERO)
	var moved := Transform3D(Basis(), hinge) * tip * Transform3D(Basis(), -hinge) * rest
	var sc := 1.0
	var par := n.get_parent() as Node3D
	if par != null:
		sc = maxf(par.global_basis.get_scale().y, 0.01)
	moved.origin.y -= float(spec.get("drop", 0.5)) * k / sc
	return moved


## The void's dark over the screen: a ring closing in from the edges on the climber, then black; it opens
## again as you come out.
func _frame_void(delta: float, cam: Camera3D) -> void:
	if _pipe_run.is_empty() or str(_pipe_run.look) != "void":
		_void_dark = maxf(0.0, _void_dark - delta / 0.3)
	if _void_dark <= 0.0 and _void_layer == null:
		return
	if _void_layer == null:
		_void_layer = CanvasLayer.new()
		_void_layer.layer = 0  # (over the world and its 3D HUD, under main's menus)
		_void_rect = ColorRect.new()
		_void_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		_void_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var m := ShaderMaterial.new()
		m.shader = VOID_SHADER
		_void_rect.material = m
		_void_layer.add_child(_void_rect)
		peak.add_child(_void_layer)
	_void_layer.visible = _void_dark > 0.0
	if not _void_layer.visible:
		return
	var vs := _void_rect.get_viewport_rect().size
	var mid := Vector2(0.5, 0.5)
	if cam != null and peak.player != null and is_instance_valid(peak.player) and not bool(_pipe_run.get("gone", false)):
		var com := peak.player.centre_of_mass()
		var sp := cam.unproject_position(Vector3(com.x, com.y, 0.0))
		mid = Vector2(clampf(sp.x / maxf(vs.x, 1.0), 0.0, 1.0), clampf(sp.y / maxf(vs.y, 1.0), 0.0, 1.0))
	var mat := _void_rect.material as ShaderMaterial
	if bool(_pipe_run.get("gone", false)) or _pipe_run.is_empty():
		mid = Vector2(0.5, 0.5) if _void_dark >= 0.99 else (mat.get_shader_parameter("centre") as Vector2)
	mat.set_shader_parameter("centre", mid)
	mat.set_shader_parameter("aspect", vs.x / maxf(vs.y, 1.0))
	mat.set_shader_parameter("close", _void_dark)


func _tick_water(c: Climber, _delta: float, com: Vector2) -> void:
	var zone: Dictionary = {}
	for row in waters:
		var z: Dictionary = row.def
		if Peak.rect_has(z.rect, com, 0.6) and com.y < float(z.surface) + 0.7:
			zone = z  # (the last one you're in wins: an eddy laid over the river)
	var wet := not zone.is_empty()
	if wet != _wet:
		_wet = wet
		if wet:
			# In: the faster you hit it, the bigger.
			_wet_zone = zone
			splash_at(Vector2(com.x, float(zone.surface)), clampf(0.75 + c.linear_speed() * 0.07, 0.75, 1.5))
		elif not _wet_zone.is_empty():
			# Out: a smaller one, where you left it. And the body drips for a moment.
			splash_at(Vector2(clampf(com.x, float(_wet_zone.rect[0]), float(_wet_zone.rect[2])), float(_wet_zone.surface)), 0.5)
			_drip_until = peak.clock + 1.6
	if wet:
		_wet_zone = zone
	c.float_mode = wet
	if not wet:
		return
	var surface := float(zone.surface)
	var flow := Peak.v2(zone.flow)
	var g := 9.8 * Feel.climber_gravity(false)
	for pname in c.bodies:
		var b: RigidBody3D = c.bodies[pname]
		var p := peak.local_of(Climber.pos2(b))
		var depth := surface - p.y
		if depth <= -0.05:
			continue
		var v := Vector2(b.linear_velocity.x, b.linear_velocity.y)
		# Buoyancy: weightless at FLOAT_DEPTH, pushed back toward it either side.
		var lift := b.mass * g * clampf(depth / FLOAT_DEPTH, 0.0, 2.2)
		var drag := (flow - v) * b.mass * WATER_DRAG
		drag.y = (float(zone.get("vy", 0.0)) - v.y) * b.mass * 3.0  # (a lock's water carries you up and down with it)
		if Climber._is_end(pname) and depth > 0.0:
			# THE SWIM: a hand or foot moving through the water is pushed back by it,
			# hard (quadratic). Circle an arm and the stroke under the surface drives you.
			var rel := v - flow
			var push := -rel * rel.length() * HAND_DRAG
			drag += push.limit_length(420.0)
			if rel.length() > 3.5 and _paddle_wait <= 0.0:
				_paddle_wait = 0.28
				peak.audio.play("water_paddle", p, -6.0)
		b.apply_central_force(Vector3(drag.x, lift + drag.y, 0))


func _gust(z: Dictionary) -> float:
	if not _zone_on(z):
		return 0.0  # (a wind that waits on a mover: a4's spore lift blows only while its mushroom button is pressed, note 227)
	if not z.has("gust"):
		return 1.0
	var gu: Dictionary = z.gust
	var on := float(gu.get("on", 2.0))
	var off := float(gu.get("off", 3.0))
	var cyc := fposmod(peak.clock + float(gu.get("phase", 0.0)), on + off)
	if cyc >= on:
		return 0.0
	return clampf(minf(cyc, on - cyc) / 0.35, 0.0, 1.0)


func _gust_warn(z: Dictionary) -> bool:
	if not z.has("gust"):
		return false
	var gu: Dictionary = z.gust
	var on := float(gu.get("on", 2.0))
	var off := float(gu.get("off", 3.0))
	var cyc := fposmod(peak.clock + float(gu.get("phase", 0.0)), on + off)
	return cyc > on + off - float(gu.get("warn", 0.8))


func _tick_wind(c: Climber, com: Vector2) -> void:
	for row in winds:
		var z: Dictionary = row.def
		if str(z.get("look", "")) == "flags":
			continue  # (E4: a look, not a push: no push, no gust's sound)
		var near := Peak.rect_has(z.rect, com, 30.0)
		if not near:
			continue  # (the code review, 12-17: the push's own box lies inside this one, so a far wind does nothing)
		var k := _gust(z)
		if near:
			var warn := _gust_warn(z)
			if warn and not bool(row.get("warned", false)):
				peak.audio.play("wind_warn", com, -2.0)
			row["warned"] = warn
			if k > 0.5 and not bool(row.was):
				peak.audio.play("wind_gust", com, 0.0)
			row.was = k > 0.5
		if k <= 0.0 or not Peak.rect_has(z.rect, com, 0.4):
			continue
		var acc := Peak.v2(z.accel) * k
		for b: RigidBody3D in c.bodies.values():
			b.apply_central_force(Vector3(acc.x, acc.y, 0) * b.mass)


## THE PAPERS IN THE WIND (E12, a10: "the papers snapping and lifting 0.8 s before a gust"). A wind with `ropes` (a share
## of its push) pushes the banner ropes hanging in its box: in its warning more and more (to half), through the gust
## in full, with a flutter across it, so they lift and snap before the climber feels it. Without `ropes`, as before.
func _tick_wind_ropes() -> void:
	for row in winds:
		var z: Dictionary = row.def
		if not z.has("ropes") or not bool(peak._area_active.get(row.area, true)):
			continue
		if not row.has("segs"):
			var segs: Array = []
			for r: Dictionary in peak.things.ropes:
				if str(r.kind) != "banner" or str(r.area) != str(row.area):
					continue
				for sg: RigidBody3D in r.segs:
					if Peak.rect_has(z.rect, Vector2(sg.position.x, sg.position.y), 0.3):
						segs.append(sg)
			row["segs"] = segs
		var k := _gust(z)
		if _gust_warn(z) and z.has("gust"):
			var gu: Dictionary = z.gust
			var cyc := fposmod(peak.clock + float(gu.get("phase", 0.0)), float(gu.get("on", 2.0)) + float(gu.get("off", 3.0)))
			var into := cyc - (float(gu.get("on", 2.0)) + float(gu.get("off", 3.0)) - float(gu.get("warn", 0.8)))
			k = maxf(k, 0.5 * clampf(into / maxf(0.05, float(gu.get("warn", 0.8))), 0.0, 1.0))
		if k <= 0.0:
			continue
		var acc := Peak.v2(z.accel) * k * float(z.ropes)
		var across := Vector2(-acc.y, acc.x).normalized() if acc.length() > 0.01 else Vector2.UP
		var i := 0
		for sg: RigidBody3D in row.segs:
			if not is_instance_valid(sg) or sg.freeze:
				continue
			var fl := across * acc.length() * 0.35 * sin(peak.clock * 13.0 + float(i) * 1.3)
			sg.apply_central_force(Vector3(acc.x + fl.x, acc.y + fl.y, 0.0) * sg.mass)
			i += 1


func _geyser_on(z: Dictionary) -> bool:
	return fposmod(peak.clock + float(z.get("phase", 0.0)), maxf(0.5, float(z.period))) < float(z.on)


func _tick_geysers(c: Climber, com: Vector2) -> void:
	for row in geysers:
		var z: Dictionary = row.def
		var at := Peak.v2(z.at)
		if at.distance_to(com) > 60.0:
			continue
		var period := maxf(0.5, float(z.period))
		var ph := peak.clock + float(z.get("phase", 0.0))
		var on := _geyser_on(z)
		var n := int(floor(ph / period))
		if int(row.warned) != n and fposmod(ph, period) > period - float(z.get("warn", 1.0)):
			row.warned = n
			peak.audio.play("geyser_warn", at, 2.0)
		if on and not bool(row.was):
			peak.audio.play("geyser_burst", at, 4.0)
		row.was = on
		if not on:
			continue
		var half := float(z.w) * 0.5
		var speed := float(z.speed)
		# The blast tears you off whatever you hold inside its column (feet stuck to the
		# grate would hold the whole body down: you ride a geyser, you don't resist it).
		for i in c.limbs.size():
			if c.limbs[i].grab_other == null:
				continue
			var e := peak.local_of(c.limb_end(i))
			if absf(e.x - at.x) <= half + 0.25 and e.y >= at.y - 0.6 and e.y <= at.y + float(z.height):
				c.release(i)
				c.limbs[i].regrip = 0.6
		for b: RigidBody3D in c.bodies.values():
			var p := peak.local_of(Climber.pos2(b))
			if absf(p.x - at.x) > half or p.y < at.y - 0.3 or p.y > at.y + float(z.height):
				continue
			var vy := b.linear_velocity.y
			if vy < speed:
				b.apply_central_force(Vector3(-b.linear_velocity.x * b.mass * 1.5, b.mass * ((speed - vy) * 7.0 + 2.79), 0))


## A springy line: the whole climber is thrown off along its normal, as the ring ropes throw.
## THE CAPS TIRE (note 237, Parker 12-05: "you can only bounce on any one mushroom top 3 times in a row before it turns
## the greenish of the mushroom to the right and becomes non bouncy and grabbable instead. It doesn't turn orange again
## until you dont touch it for 5 seconds"): a bounce zone with `"tire": {"after": 3, "rest": 5.0, "tint": "#..."}`.
## Bouncing on another zone starts the count again. Tired, it throws no one; its tagged solid (`squash_tag`) can be
## held (its no-weld mark lifted) and its drawn cap is tinted; untouched for `rest` s it springs back.
var _last_bounce_row = null


func _tick_tire(c: Climber) -> void:
	for row in bounces:
		var z: Dictionary = row.def
		if not z.has("tire") or not bool(row.get("tired", false)):
			continue
		var a := Peak.v2(z.a)
		var b2 := Peak.v2(z.b)
		var near := false
		for body: RigidBody3D in c.bodies.values():
			var p := peak.local_of(Climber.pos2(body))
			var along := (b2 - a).normalized()
			var s2 := (p - a).dot(along)
			var d := absf((p - a).dot(Vector2(-along.y, along.x)))
			if s2 >= -0.3 and s2 <= a.distance_to(b2) + 0.3 and d < 0.8:
				near = true
				break
		if near:
			row["touch_t"] = peak.clock
		elif peak.clock - float(row.get("touch_t", 0.0)) > float((z.tire as Dictionary).get("rest", 5.0)):
			_set_tired(row, false)


func _set_tired(row: Dictionary, on: bool) -> void:
	var z: Dictionary = row.def
	row["tired"] = on
	row["count"] = 0
	row["touch_t"] = peak.clock
	for body in _tags.get(str(z.get("squash_tag", "")), []):
		if not is_instance_valid(body):
			continue
		if on:
			row["had_no_weld"] = (body as Node).has_meta("no_weld")
			(body as Node).remove_meta("no_weld")
		elif bool(row.get("had_no_weld", false)):
			(body as Node).set_meta("no_weld", true)
	var vis: Node3D = row.get("vis")
	if vis != null and is_instance_valid(vis):
		var tc := Color(str((z.tire as Dictionary).get("tint", "#9DBA5A"))) if on else Color(1, 1, 1)
		for g in vis.find_children("*", "GeometryInstance3D", true, false):
			(g as GeometryInstance3D).set_instance_shader_parameter(&"tint", tc)
	peak.audio.play("mushroom_boing", Peak.v2(z.a).lerp(Peak.v2(z.b), 0.5), -6.0, 0.6 if on else 1.3)


func _tick_bounce(c: Climber, com: Vector2) -> void:
	_tick_tire(c)
	if _bounce_wait > 0.0:
		return
	var com_v := Vector2.INF
	for row in bounces:
		var z: Dictionary = row.def
		if bool(row.get("tired", false)):
			continue  # (tired: no throw, it can be held: note 237)
		var a := Peak.v2(z.a)
		var b2 := Peak.v2(z.b)
		if com.distance_to((a + b2) * 0.5) > a.distance_to(b2) * 0.5 + 3.0:
			continue
		var along := (b2 - a).normalized()
		var n := Vector2(-along.y, along.x)
		if com_v == Vector2.INF:
			com_v = c.velocity()
		var vin := -com_v.dot(n)
		if vin < float(z.get("min_in", 0.6)):
			continue
		var hit := false
		var touch := float(z.get("touch", -1.0))
		for pname in c.bodies:
			var body: RigidBody3D = c.bodies[pname]
			var p := peak.local_of(Climber.pos2(body))
			var s := (p - a).dot(along)
			var d := (p - a).dot(n)
			if touch >= 0.0:
				# THE REAL SURFACE (12-02 solo test, Parker of a6's slag pan: "you get bounced before you even touch it"):
				# a piece's own shape's nearest point to the line, not its centre 0.42 m out.
				d = -c.reach_of(pname, Climber.xf2(body), -n) - peak.world_of(a).dot(n)
				if s >= -0.15 and s <= a.distance_to(b2) + 0.15 and d > -0.5 and d < touch:
					hit = true
					break
				continue
			if s >= -0.15 and s <= a.distance_to(b2) + 0.15 and d > -0.35 and d < 0.42:
				hit = true
				break
		if not hit:
			continue
		var out := float(z.power) + float(z.get("gain", 0.0)) * vin
		var want := com_v - n * com_v.dot(n) + n * out
		if z.has("throw"):
			want = Peak.v2(z.throw)  # (a pad that puts you somewhere: the same throw however you arrive)
			out = want.length()
		row["squash_t"] = 0.0
		if z.has("tire"):
			row["count"] = (int(row.get("count", 0)) + 1) if _last_bounce_row == row else 1
			if int(row["count"]) >= int((z.tire as Dictionary).get("after", 3)):
				_set_tired(row, true)
		_last_bounce_row = row
		c.release_all()
		for l in c.limbs:
			l.regrip = 0.25
		for body: RigidBody3D in c.bodies.values():
			body.linear_velocity += Vector3(want.x - com_v.x, want.y - com_v.y, 0)
		_bounce_wait = BOUNCE_COOL
		var look := str(z.get("look", "cap"))
		if look == "cap":
			# a puff of spores from under the cap's rim as it throws (a4_dress item 9)
			burst((a + b2) * 0.5 - n * 0.35, "spores", clampf(out / 6.0, 0.6, 1.6), -n)
		if look == "ring":
			Sound.play_at("floatie", Vector3(com.x + Peak.ORIGIN.x, com.y + Peak.ORIGIN.y, 0), 2.0)  # (Del Mar's own boing)
		else:
			peak.audio.play("bounce_rope" if look == "rope" else ("sizzle" if look == "lava" else "mushroom_boing"), com, 3.0, clampf(1.25 - out * 0.035, 0.7, 1.3))
		if bool(z.get("ko", false)):
			c.knock_out()
			Sound.play_at("hurt", Vector3(c.centre_of_mass().x, c.centre_of_mass().y, 0), 0.0)
		return


func _tick_puffs() -> void:
	var c := peak.player
	var com := Vector2.INF
	for row in puffs:
		var z: Dictionary = row.def
		if float(row.back) >= 0.0:
			if peak.clock >= float(row.back):
				row.back = -1.0  # (whole again: it throws once more; the regrowing was drawn over its last PUFF_GROW_S)
			continue
		if c == null or c.state != Climber.State.LIVE:
			continue
		var at := Peak.v2(z.at)
		if com == Vector2.INF:
			com = peak.local_of(c.centre_of_mass())
		if com.distance_to(at) > float(z.r) + 2.5:
			continue
		for b: RigidBody3D in c.bodies.values():
			if peak.local_of(Climber.pos2(b)).distance_to(at) < float(z.r) + 0.12:
				var dir := (com - at).normalized() if com.distance_to(at) > 0.05 else Vector2.UP
				c.release_all()
				for l in c.limbs:
					l.regrip = 0.3
				for body: RigidBody3D in c.bodies.values():
					body.linear_velocity = Vector3(dir.x, dir.y, 0) * float(z.power)
				row.back = peak.clock + float(z.get("respawn", 4.0))
				row.popped = peak.clock
				row["dir"] = dir
				peak.audio.play("puffball_pop", at, 3.0)
				break


## A PUFFBALL BURSTS AND GROWS BACK (note 197, Parker 11-28: "these eye things need animations for popping and coming
## back"; note 139 asked the same of the orange ones). THE POP, over PUFF_POP_S: it swells a touch, its eye shuts
## (the model's own lid, puffball_lid, snaps down), and it bursts to a collapsed skin on its neck, a puff of spores
## blowing out the way it threw you, its light flaring and going out. COMING BACK, over the last PUFF_GROW_S of its
## respawn: small and wrinkled, swelling round, its light coming back with it, the eye opening last (a blink as it's
## ready). It throws only once whole, on the same clock as before (row.back).
const PUFF_POP_S := 0.2
const PUFF_GROW_S := 1.2
const PUFF_SKIN := Vector3(0.86, 0.24, 0.62)  # the burst skin's size against the whole ball's (it slumps too: _frame_puffs)
const PUFF_LIGHT := 1.3


func _frame_puffs() -> void:
	for row in puffs:
		var ball: Node3D = row.get("vis")
		if ball == null or not is_instance_valid(ball) or not ball.is_visible_in_tree():
			continue
		if not row.has("lid"):
			row["lid"] = ball.find_child("puffball_lid", true, false) as Node3D  # (the eyelid: its origin is its hinge)
			row["rest_rot"] = ball.rotation
			var at0 := Peak.v2(row.def.at)
			row["slump"] = 1.0 if fposmod(at0.x * 7.31 + at0.y * 3.17, 2.0) < 1.0 else -1.0  # (which way its skin falls)
			var pore := ball.find_child("puffball_pore", true, false)
			if pore == null:
				pore = ball.find_child("puffball_pore2", true, false)  # (Godot renames a child named like its file)
			row["turns"] = pore != null or bool(row.def.get("turn", false))
			row["pore"] = pore as Node3D
			if pore != null:
				row["pore_rest"] = (pore as Node3D).transform
			row["yaw"] = 0.0
			row["pitch"] = 0.0
		# (the code review, 12-17: a whole ball far from the climber whose eye has come to rest is left as it is)
		var whole_now := float(row.back) < 0.0 and peak.clock - float(row.popped) > PUFF_POP_S
		if whole_now and bool(row.get("settled", false)) and peak.player != null and peak.near_p.distance_squared_to(Peak.v2(row.def.at)) > 14.0 * 14.0:
			continue
		var yaw_was := float(row.yaw)
		var pitch_was := float(row.pitch)
		var rest_s: Vector3 = row.rest_scale
		var rest_p: Vector3 = row.rest_pos
		var r := float(row.def.r)
		var t := peak.clock - float(row.popped)
		var back := float(row.back)
		var sc := Vector3.ONE
		var light := 1.0
		var shut := 0.0  # the eyelid: 0 open, 1 shut
		if back < 0.0 and t > PUFF_POP_S:
			sc = Vector3.ONE  # whole
		elif t >= 0.0 and t < PUFF_POP_S:
			var k := t / PUFF_POP_S
			if k < 0.6:
				sc = Vector3.ONE * lerpf(1.0, 1.14, minf(k / 0.4, 1.0))  # swells
				light = lerpf(1.0, 1.6, minf(k / 0.4, 1.0))
				shut = smoothstep(0.4, 0.5, k)  # the eye snaps shut
				if k >= 0.4:
					light = 2.4
			else:
				if not bool(row.get("burst", false)):
					row["burst"] = true
					var d: Vector2 = row.get("dir", Vector2.UP)
					# (an eye puffball: one in the dark, or the kit's puffball with its eyelid; the others puff orange)
					var eye: bool = row.has("glow") or (row.get("lid") != null and is_instance_valid(row.get("lid")))
					burst(Peak.v2(row.def.at) + d * r * 0.6, "eye_spores" if eye else "puff_spores", 1.1, d, 0.6)
				var e := (k - 0.6) / 0.4
				sc = (Vector3.ONE * 1.14).lerp(PUFF_SKIN, sqrt(e))  # bursts and slumps onto its neck
				light = lerpf(2.6, 0.0, e)  # the light flares and goes out
				shut = 1.0
		elif back >= 0.0 and peak.clock < back - PUFF_GROW_S:
			sc = PUFF_SKIN  # a collapsed skin in the hollow
			light = 0.0
			shut = 1.0
			row["burst"] = false
		elif back >= 0.0:
			var g := clampf(1.0 - (back - peak.clock) / PUFF_GROW_S, 0.0, 1.0)
			var grow := smoothstep(0.0, 1.0, minf(g / 0.85, 1.0))
			var wr := (1.0 - grow) * 0.12  # wrinkled while small: lumps that settle as it swells
			sc = PUFF_SKIN.lerp(Vector3.ONE, grow) * 0.55 + Vector3.ONE * 0.45 * grow
			sc += Vector3(sin(g * 31.0), sin(g * 23.0 + 1.0), sin(g * 17.0 + 2.0)) * wr
			shut = 1.0 - smoothstep(0.85, 1.0, g)  # the eye opens last, as it's ready
			light = grow
		# THE SKIN SLUMPS (the reviewer, 11-29: at 2x the flat skin read as a plate with the cord's knob on it): the
		# flatter it is, the more it lolls to one side and forward, lopsided, so it reads as a collapsed bag
		var flat := clampf((1.0 - sc.y) / (1.0 - PUFF_SKIN.y), 0.0, 1.0)
		var side := float(row.slump)
		sc.x *= 1.0 - 0.12 * flat * flat
		var rest_r: Vector3 = row.rest_rot
		var look := Vector3.ZERO
		var pore_node: Node3D = row.get("pore")
		if pore_node != null and is_instance_valid(pore_node):
			# THE PORE ALONE TURNS (puffball re-landed 12-09 with `puffball_pore`): the iris and its pupil slide over the
			# ball like an eye turning, about the ball's own middle, at most 8 degrees across and 3 up or down (beyond that
			# the old pupil's dent shows or it reaches the lower lid), back to rest as the lid shuts.
			var pyaw := 0.0
			var ppitch := 0.0
			if peak.player != null:
				var dp := peak.near_p - Peak.v2(row.def.at)
				pyaw = deg_to_rad(8.0) * clampf(dp.x / 3.0, -1.0, 1.0)
				ppitch = deg_to_rad(-3.0) * clampf(dp.y / 3.0, -1.0, 1.0)
				if absf(pyaw) > deg_to_rad(6.0):
					ppitch = minf(ppitch, deg_to_rad(2.5))
			row.yaw = lerpf(float(row.yaw), pyaw, 0.025)
			row.pitch = lerpf(float(row.pitch), ppitch, 0.025)
			var open := 1.0 - shut
			pore_node.transform = Transform3D(Basis.from_euler(Vector3(float(row.pitch) * open, float(row.yaw) * open, 0.0)), Vector3.ZERO) * (row.pore_rest as Transform3D)
		elif bool(row.turns):
			# THE PORE TURNS TO FACE YOU (E15, a4.9: "each puffball's pore turning slowly to face you"): a ball whose model
			# has its pore (`puffball_pore`), or whose zone says `turn`, turns its front slowly toward the climber, so
			# much and no more (40 degrees across, 20 up or down); with no climber it settles back.
			var yaw := 0.0
			var pitch := 0.0
			if peak.player != null:
				var d := peak.near_p - Peak.v2(row.def.at)
				yaw = clampf(atan2(d.x, 3.0), -0.7, 0.7)
				pitch = clampf(-atan2(d.y, 3.0), -0.35, 0.35)
			row.yaw = lerpf(float(row.yaw), yaw, 0.025)
			row.pitch = lerpf(float(row.pitch), pitch, 0.025)
			look = Vector3(float(row.pitch), float(row.yaw), 0.0)
		ball.rotation = rest_r + Vector3(0.35 * flat, 0.0, 0.42 * flat * side) + look
		ball.scale = Vector3(rest_s.x * sc.x, rest_s.y * sc.y, rest_s.z * sc.z)
		ball.position = rest_p + Vector3(r * 0.22 * flat * side, -r * (1.0 - sc.y) * 0.62, 0.0)  # (it sinks onto its neck as it goes flat)
		var lid: Node3D = row.lid
		if lid != null and is_instance_valid(lid):
			lid.rotation.x = deg_to_rad(40.0) * shut
		if row.has("glow"):
			var glow: OmniLight3D = row.glow
			glow.visible = light > 0.01
			glow.light_energy = PUFF_LIGHT * light
		row["settled"] = whole_now and absf(float(row.yaw) - yaw_was) < 0.0004 and absf(float(row.pitch) - pitch_was) < 0.0004


func _tick_strikes(c: Climber) -> void:
	for row in strikes:
		var z: Dictionary = row.def
		var period := maxf(1.0, float(z.period))
		var warn := float(z.get("warn", 1.5))
		var ph := peak.clock + float(z.get("phase", 0.0))
		var n := int(floor(ph / period))
		var bodies: Array = _tags.get(str(z.tag), [])
		if bodies.is_empty():
			continue
		var at := Vector2((bodies[0] as Node3D).position.x, (bodies[0] as Node3D).position.y)
		if z.has("at"):
			at = Peak.v2(z.at)
		elif bodies[0] is StaticBody3D:
			at = peak.things._body_centre(bodies[0])
		var near := c != null and peak.near_p.distance_to(at) < 70.0
		row["at"] = at
		row["humming"] = near and fposmod(ph, period) > period - warn
		row["hum_f"] = clampf((fposmod(ph, period) - (period - warn)) / maxf(warn, 0.01), 0.0, 1.0)
		if near and int(row.warned) != n and fposmod(ph, period) > period - warn:
			row.warned = n
			peak.audio.play("lightning_hum", at, 2.0)
		# The hand on the metal buzzes through the hum (note 95).
		if c != null:
			for i in c.limbs.size():
				var o = c.limbs[i].grab_other
				peak.things.buzz[i] = bool(row.humming) and o != null and bodies.has(o)
		if n == int(row.n):
			continue
		var first := int(row.n) < 0  # (just come to the climb: the one before was no strike of ours, so none now)
		row.n = n
		if first or not near:
			continue
		flash = 1.0
		row["struck"] = peak.clock
		_frame_strikes(0.0)  # (finds the metal's tip, the first time)
		_bolt(row, row.get("tip", at))
		peak.audio.play("lightning_zap", at, 6.0)
		peak.audio.play("thunder", Vector2.INF, 0.0)
		if c == null or c.state != Climber.State.LIVE:
			continue
		for l in c.limbs:
			if l.grab_other != null and bodies.has(l.grab_other):
				c.knock_out()
				for b: RigidBody3D in c.bodies.values():
					b.linear_velocity += Vector3(randf_range(-2.0, 2.0), 2.5, 0)
				break


## LIGHTNING SAYS WHAT IT IS (playtest note 95; Parker 11-13: "what is happenin here? We
## keep getting konocked out"). Through the hum, sparks crawl up the mast's metal from its
## foot to the tip, faster and thicker toward the strike. Then a drawn bolt hits the tip
## and the metal is lit (the house tint, not a glow) for the strike's `on` seconds. The
## button mark of a limb on the metal buzzes through the hum (peak_things' glyphs).
const BOLT_COL := Color("#FFE600")
const METAL_LIT := Color(1.9, 2.0, 2.4)


func _frame_strikes(_delta: float) -> void:
	var t := peak.clock
	for row in strikes:
		var bodies: Array = _tags.get(str(row.def.tag), [])
		if bodies.is_empty() or not row.has("at"):
			continue
		if not row.has("foot"):
			# The metal's own reach: its lowest point and its highest (the tip the bolt takes).
			var lo := Vector2(0, INF)
			var hi := Vector2(0, -INF)
			for b in bodies:
				if b is StaticBody3D:
					for ch in (b as Node).get_children():
						if ch is CollisionShape3D and (ch as CollisionShape3D).shape is ConvexPolygonShape3D:
							for q in ((ch as CollisionShape3D).shape as ConvexPolygonShape3D).points:
								var w := Vector2(q.x + (b as Node3D).position.x, q.y + (b as Node3D).position.y)
								if w.y < lo.y:
									lo = w
								if w.y > hi.y:
									hi = w
			row["foot"] = lo if lo.y < INF else (row.at as Vector2) - Vector2(0, 10)
			row["tip"] = hi if hi.y > -INF else (row.at as Vector2)
		var tip: Vector2 = row.tip
		var foot := Vector2(tip.x, (row.foot as Vector2).y)
		if bool(row.get("humming", false)) and t >= float(row.get("spark_next", 0.0)):
			var f := float(row.get("hum_f", 0.0))
			row["spark_next"] = t + lerpf(0.09, 0.03, f)
			# a crawl that climbs the mast faster as the strike comes, and a few on the metal
			var climb := fposmod(t * lerpf(0.8, 3.0, f), 1.0)
			burst(foot.lerp(tip, climb) + Vector2(randf_range(-0.25, 0.25), 0.0), "sparks", lerpf(0.35, 0.9, f))
			if randf() < f:
				burst(foot.lerp(tip, randf()) + Vector2(randf_range(-0.3, 0.3), 0.0), "sparks", 0.4)
		var lit := t - float(row.get("struck", -9.0)) < float(row.def.get("on", 0.4))
		if lit != bool(row.get("lit", false)):
			row["lit"] = lit
			for b in bodies:
				# (every mesh of the piece: a worn skin is the piece's child, a10_dress item 5)
				for ch in (b as Node).find_children("*", "GeometryInstance3D", true, false):
					(ch as GeometryInstance3D).set_instance_shader_parameter(&"tint", METAL_LIT if lit else Color(1, 1, 1))
		var bolt: Node3D = row.get("bolt")
		if bolt != null and is_instance_valid(bolt):
			bolt.visible = t - float(row.get("struck", -9.0)) < 0.28


## The bolt: a jagged fork from the cloud down onto the tip, drawn in the bolt's yellow.
func _bolt(row: Dictionary, tip: Vector2) -> void:
	var old: Node3D = row.get("bolt")
	if old != null and is_instance_valid(old):
		old.queue_free()
	var root := Node3D.new()
	var pts := PackedVector2Array([tip])
	var p := tip
	for i in 9:
		p += Vector2(randf_range(-1.6, 1.6), randf_range(2.6, 4.2))
		pts.append(p)
	# THE BOLT COMES FROM BEHIND (a10_dress 6d): from `bolt_z` back it comes forward as it comes down,
	# and reaches the play space only in its last 3 m at the tip.
	var back := float(row.def.get("bolt_z", 0.0))
	var zs := PackedFloat32Array([0.0])
	var run := 0.0
	var total := 0.0
	for i in pts.size() - 1:
		total += pts[i].distance_to(pts[i + 1])
	for i in range(1, pts.size()):
		run += pts[i - 1].distance_to(pts[i])
		zs.append(lerpf(0.0, back, clampf((run - 3.0) / maxf(total - 3.0, 0.1), 0.0, 1.0)))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3(0, 0, 1))
	for i in pts.size() - 1:
		var a := pts[i]
		var b := pts[i + 1]
		var side := Vector2(-(b - a).y, (b - a).x).normalized() * lerpf(0.12, 0.3, float(i) / pts.size())
		var za := zs[i]
		var zb := zs[i + 1]
		for k in 12:
			var v: Vector2 = [a - side, b - side, b + side, a - side, b + side, a + side, a - side, b + side, b - side, a - side, a + side, b + side][k]
			st.add_vertex(Vector3(v.x, v.y, za if k in [0, 3, 5, 6, 9, 10] else zb))  # (both windings: it is seen from the front, whichever way it zigzags)
	# a fork off its middle
	var fork := pts[4]
	var fz := zs[4]
	var fp := fork
	for i in 3:
		var nxt := fp + Vector2(randf_range(0.8, 2.0) * (1.0 if tip.x < fork.x else -1.0), randf_range(-0.6, 1.4))
		var side2 := Vector2(-(nxt - fp).y, (nxt - fp).x).normalized() * 0.1
		for v in [fp - side2, nxt - side2, nxt + side2, fp - side2, nxt + side2, fp + side2, fp - side2, nxt + side2, nxt - side2, fp - side2, fp + side2, nxt + side2]:
			st.add_vertex(Vector3(v.x, v.y, fz))
		fp = nxt
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	CelPass.paint(mi, BOLT_COL)
	root.add_child(mi)
	root.position = Vector3(0, 0, -0.35)
	var body: Node3D = (_tags.get(str(row.def.tag), []) as Array)[0]
	body.get_parent().add_child(root)
	row["bolt"] = root
	burst(tip, "sparks", 2.0)


# ================================================================ drawn

func frame(_delta: float, _cam: Camera3D) -> void:
	_frame_bounces(_delta)
	_frame_puffs()
	_frame_jaws(_delta)
	_frame_void(_delta, _cam)
	_frame_drips()
	_frame_sheds()
	if peak.clock < _drip_until and peak.clock >= _drip_next and peak.player != null and not _wet:
		_drip_next = peak.clock + 0.11
		var parts: Array = peak.player.bodies.values()
		var part: RigidBody3D = parts[randi() % parts.size()]
		burst(peak.local_of(Climber.pos2(part)), "drops", 0.45, Vector2.DOWN, 0.4)
	var dark_want := dark_at(peak.near_p) if peak.player != null else 0.0
	_dark = lerpf(_dark, dark_want, 1.0 - exp(-_delta * DARK_EASE))
	if absf(_dark - dark_want) < 0.002:
		_dark = dark_want
	_frame_gated_falls(_delta)
	for ch in _churns:
		if peak.clock < float(ch[3]) or not bool(peak._area_active.get(ch[4], true)):
			continue
		if ch.size() > 5 and not (ch[5] as Dictionary).is_empty() and float((ch[5] as Dictionary).k) < 0.5:
			continue  # (its fall is shut off)
		ch[3] = peak.clock + randf_range(0.12, 0.22) / clampf((float(ch[2]) - float(ch[1])) / 0.9, 1.0, 4.0)  # (a broad foot sprays more often)
		var z: Dictionary = (ch[0] as Dictionary).def
		var at := Vector2(randf_range(float(ch[1]), float(ch[2])), float(z.surface))
		if peak.player == null or peak.near_p.distance_to(at) > 40.0:
			continue
		var sea: DelMarSea = (ch[0] as Dictionary).sea
		var world := Vector3(at.x + Peak.ORIGIN.x, at.y + Peak.ORIGIN.y, randf_range(-0.9, 0.9))
		if str(z.get("splash", "")) != "flat":  # (a flat water churns in rings only)
			sea.spray(world, randf_range(0.9, 1.5))
			_pale(sea)
		if randf() < (0.6 if str(z.get("splash", "")) == "flat" else 0.35):
			sea.ripple(world, randf_range(0.6, 1.1))
	for row in winds:
		var fx: MeshInstance3D = row.get("fx")
		if fx != null:
			var on := bool(peak._area_active.get(row.area, true))
			fx.visible = on
			if on:
				var gk := _gust(row.def)
				var gw := 1.0 if _gust_warn(row.def) else 0.0
				if gk != row.get("g_set") or gw != row.get("w_set"):
					row["g_set"] = gk
					row["w_set"] = gw
					var mat := fx.material_override as ShaderMaterial
					mat.set_shader_parameter("gust", gk)
					mat.set_shader_parameter("warn", gw)
	_frame_streamers()
	_frame_strikes(_delta)
	for row in geysers:
		var fx: CPUParticles3D = row.get("fx")
		if fx != null:
			fx.emitting = _geyser_on(row.def) and bool(peak._area_active.get(row.area, true))
		# Between blasts a vent seeps a little steam (note 62: a grate looks like a vent).
		if not _geyser_on(row.def) and bool(peak._area_active.get(row.area, true)) and peak.clock >= float(row.get("seep_at", 0.0)):
			row["seep_at"] = peak.clock + randf_range(0.35, 0.7)
			var at := Peak.v2(row.def.at)
			if peak.player != null and peak.near_p.distance_to(at) < 30.0:
				if (row.def as Dictionary).has("mouth"):
					# (a vent with a drawn mouth seeps from the mouth, at its depth: 12-02 solo test, a6's quench pipe puffed in
					# front of the pipe, not out of it)
					var mo: Array = row.def.mouth
					burst(Vector2(float(mo[0]), float(mo[1])) + Vector2(randf_range(-0.25, 0.25) * float(row.def.w), 0.1), "steam", 0.3, Vector2.UP, float(mo[2]))
				else:
					burst(at + Vector2(randf_range(-0.3, 0.3) * float(row.def.w), 0.15), "steam", 0.3)


static func _flat(c: Color, alpha: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(c.r, c.g, c.b, alpha)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## THE WATER'S COLOUR, IN ONE PLACE. Parker's call is open (11-12): Del Mar's own bright
## day blue in the caves, or that blue tinted dark to fit each cave (Las Aguas Negras is
## the black waters). Built TINTED. To see Del Mar's blue everywhere, make this false.
const WATER_TINTED := true
const WATER_BODY := preload("res://stages/peak/peak_water_body.gdshader")
const WATER_FALL := preload("res://stages/peak/peak_water_fall.gdshader")
const WHIRL_SHADER := preload("res://stages/peak/peak_whirl.gdshader")
const FALL_G := 7.0  # m/s2: the pull a fall is DRAWN under (a look, not a rule)
const WATER_DEPTH := Peak.HALF * 2.4  # how far through the play plane a pool reaches


## [shallow, deep] for an area's water: Del Mar's two blues, pulled toward the area's own
## dark when tinted. (The alphas are how much the front hides what is in the water.)
## `deep_dark`: only the deep colour darkened, so the body sinks to the murky dark a metre down while its shallow
## band, the waterline and the foam keep their light (a body's `dark` darkens both and takes the waterline with it:
## the reviewer's w2 at the lock). The black waters' w5 re-score, 11-20: 2.1's view of the lock, a lit glass tank.
static func _deep_darkened(c: Color, k: float) -> Color:
	return Color(c.darkened(k).r, c.darkened(k).g, c.darkened(k).b, c.a)


func water_colors(a: Dictionary) -> Array:
	var shallow := DelMarSea.SHALLOW
	var deep := DelMarSea.DEEP
	if WATER_TINTED:
		var dark: Color = peak.tone(a, "back2")
		shallow = shallow.lerp(dark, 0.5)
		deep = deep.lerp(dark, 0.72)
	return [Color(shallow.r, shallow.g, shallow.b, 0.42), Color(deep.r, deep.g, deep.b, 0.74)]


## ONE BODY OF WATER PER CONNECTED STRETCH (playtest note 22, Parker 11-12: "water will
## need a full visual overhaul, it is in weird cubes and it doesn't pour off things or look
## like water"). The RULES are boxes and stay boxes (a river, its quick end, the still
## patch behind each pillar: every one its own current) and are never drawn. What is drawn
## is one body for every run of rules that touch at one surface: the joined outline, so
## there is no seam between two currents, no darker box where a still patch lies over a
## river, and no glass wall where a pool ends. Each body has Del Mar's own surface on top
## (DelMarSea: its foam circles, the rings a splash stamps in, its ink), and one front
## (peak_water_body.gdshader) that carries the waterline, the depth, the current and the
## foam. Returns {index of a water rule in the area's zones -> its body}.
func _build_bodies(a: Dictionary, root: Node3D) -> Dictionary:
	var all: Array = a.get("zones", [])
	var groups: Array = []
	for i in all.size():
		if str(all[i].type) != "water" or (all[i] as Dictionary).has("lock"):
			continue  # (a lock's water is drawn by _lock_vis: its surface moves)
		var mine: Array = [i]
		var keep: Array = []
		for g: Array in groups:
			var touches := false
			for j: int in g:
				if _water_touch(all[i], all[j]):
					touches = true
					break
			if touches:
				mine.append_array(g)
			else:
				keep.append(g)
		keep.append(mine)
		groups = keep
	var out := {}
	for g: Array in groups:
		g.sort()
		var zs: Array = []
		for i: int in g:
			zs.append(all[i])
		var body := _body_vis(a, zs, root)
		if body.is_empty():
			continue
		for i: int in g:
			out[i] = body
	return out


## The flat surface of a body as a grid of 0.25 m cells, those whose middle lies within `r` of `c` (the plane's own
## x, z) left out: the hole the whirlpool's funnel fills (its collar reaches 0.3 past `r`, just under the surface).
static func _surface_with_hole(w: float, d: float, c: Vector2, r: float) -> ArrayMesh:
	var cell := 0.25
	var nx := maxi(1, int(ceil(w / cell)))
	var nz := maxi(1, int(ceil(d / cell)))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	for ix in nx:
		for iz in nz:
			var x0 := -w * 0.5 + w * ix / nx
			var x1 := -w * 0.5 + w * (ix + 1) / nx
			var z0 := -d * 0.5 + d * iz / nz
			var z1 := -d * 0.5 + d * (iz + 1) / nz
			if Vector2((x0 + x1) * 0.5, (z0 + z1) * 0.5).distance_to(c) < r:
				continue
			for p: Vector2 in [Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z0), Vector2(x1, z1), Vector2(x0, z1)]:
				st.set_uv(Vector2((p.x + w * 0.5) / w, (p.y + d * 0.5) / d))
				st.add_vertex(Vector3(p.x, 0.0, p.y))
	return st.commit()


## The whirlpool's funnel: rings from the eye out to `r` + 0.3, its surface going down from the flat (at `r`) to
## `depth` at the middle (eased), a collar 4 mm under the surface beyond `r` (it shows only in the grid's hole).
static func _whirl_mesh(r: float, depth: float, eye: float) -> ArrayMesh:
	var rings: Array = []
	var k := 0
	while k <= 16:
		rings.append(r * float(k) / 16.0)
		k += 1
	rings.append(r + 0.3)
	var seg := 32
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var height := func(rr: float) -> float:
		var s := clampf(rr / r, 0.0, 1.0)
		return minf(-0.004, -depth * pow(1.0 - s, 2.0)) if rr <= r else -0.004
	for i in rings.size() - 1:
		var ra: float = rings[i]
		var rb: float = rings[i + 1]
		for j in seg:
			var a0 := TAU * j / seg
			var a1 := TAU * (j + 1) / seg
			var p00 := Vector3(cos(a0) * ra, height.call(ra), sin(a0) * ra)
			var p01 := Vector3(cos(a1) * ra, height.call(ra), sin(a1) * ra)
			var p10 := Vector3(cos(a0) * rb, height.call(rb), sin(a0) * rb)
			var p11 := Vector3(cos(a1) * rb, height.call(rb), sin(a1) * rb)
			for p: Vector3 in [p00, p11, p10, p00, p01, p11]:
				st.add_vertex(p)
	st.generate_normals()
	return st.commit()


static func _water_touch(p: Dictionary, q: Dictionary) -> bool:
	return is_equal_approx(float(p.surface), float(q.surface)) and float(p.rect[0]) <= float(q.rect[2]) + 0.05 and float(q.rect[0]) <= float(p.rect[2]) + 0.05


## The current at x in a body: [m/s along x, how still a patch it is 0..1]. The rule laid
## last wins, as it does for a climber.
static func _flow_at(zs: Array, x: float, fast: float) -> Vector2:
	var flow := 0.0
	var still := 0.0
	for z: Dictionary in zs:
		if x >= float(z.rect[0]) and x <= float(z.rect[2]):
			flow = float(z.flow[0])
			still = 1.0 if (str(z.get("look", "")) == "eddy" or (absf(flow) < 0.45 and fast >= 1.0)) else 0.0
	return Vector2(flow, still)


func _in_rock(area: String, p: Vector2) -> bool:
	for row: Array in peak.things._rock.get(area, []):
		if (row[0] as Rect2).has_point(p) and Geometry2D.is_point_in_polygon(p, row[1]):
			return true
	return false


func _body_vis(a: Dictionary, zs: Array, root: Node3D) -> Dictionary:
	var surface := float(zs[0].surface)
	var x0 := INF
	var x1 := -INF
	var low := INF
	var fast := 0.0
	var edges: Array = []
	for z: Dictionary in zs:
		x0 = minf(x0, float(z.rect[0]))
		x1 = maxf(x1, float(z.rect[2]))
		low = minf(low, float(z.rect[1]))
		fast = maxf(fast, absf(float(z.flow[0])))
		edges.append(float(z.rect[0]))
		edges.append(float(z.rect[2]))
	var w := x1 - x0
	if w <= 0.0 or surface - low <= 0.0:
		return {}
	edges.sort()
	var n := Node3D.new()
	var mid_x := (x0 + x1) * 0.5
	var cols: Array = water_colors(a)
	# the top: Del Mar's surface, once for the whole body
	var top := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	# (its back edge at the play space's depth, or further back where a rule says: the flume's surface runs into its
	# tunnel's mouth, on the wall's face, so its edge is not drawn in the mouth: the reviewer's q20)
	var back := -WATER_DEPTH * 0.5
	var whirl: Dictionary = {}
	# (`front`: its front face set back from the play space's front, behind the solids' faces (z 1.2), so a pool
	# in a channel reads as in it, not as a glass tank before it; `fade`: the metres over which it turns deep, for a
	# shallow pool to darken with depth as a deep one does: the reviewer's q35 at 2.7)
	var front_z := WATER_DEPTH * 0.5
	var fade := 2.4
	for z: Dictionary in zs:
		if z.has("back"):
			back = minf(back, float(z.back))
		if z.has("whirl"):
			whirl = z.whirl
		if z.has("front"):
			front_z = minf(front_z, float(z.front))
		if z.has("fade"):
			fade = minf(fade, float(z.fade))
		if z.has("dark"):
			# (`dark`: its two colours darkened, so a pool in a lit channel is no brighter than its neighbours: q36)
			var dk := float(z.dark)
			cols = [Color((cols[0] as Color).darkened(dk), (cols[0] as Color).a), Color((cols[1] as Color).darkened(dk), (cols[1] as Color).a)]
		if z.has("murk"):
			# (`murk`: the deep colour's alpha (0.74 by default), so what stands in deep water sinks into it and only
			# the part near the surface shows: the Sump's piles and sunk ladder, the reviewer's q45)
			cols[1] = Color((cols[1] as Color).r, (cols[1] as Color).g, (cols[1] as Color).b, float(z.murk))
		if z.has("deep_dark"):
			cols[1] = _deep_darkened(cols[1], float(z.deep_dark))
		if z.has("colors"):
			# (`colors`: [shallow, deep], a pool with its own water: the frogs' oasis is turquoise, 12-16)
			cols = [Color(Color(str(z.colors[0])), 0.5), Color(Color(str(z.colors[1])), 0.62)]
	pm.size = Vector2(w, front_z - back)
	top.mesh = pm
	top.position = Vector3(mid_x, surface, (front_z + back) * 0.5)
	if not whirl.is_empty():
		# A WHIRLPOOL (MINE_PASS F-C11): the surface with a hole at its eye, and a funnel turning down in it.
		var wc := Vector2(float(whirl.x) - mid_x, float(whirl.get("z", 0.0)) - top.position.z)
		top.mesh = _surface_with_hole(w, front_z - back, wc, float(whirl.r))
		var fn := MeshInstance3D.new()
		fn.mesh = _whirl_mesh(float(whirl.r), float(whirl.get("depth", 0.35)), float(whirl.get("eye", 0.44)))
		var wm := ShaderMaterial.new()
		wm.shader = WHIRL_SHADER
		wm.set_shader_parameter("shallow_color", Color(cols[0].r, cols[0].g, cols[0].b, 1.0))
		wm.set_shader_parameter("deep_color", Color(cols[1].r, cols[1].g, cols[1].b, 1.0))
		wm.set_shader_parameter("radius", float(whirl.r))
		wm.set_shader_parameter("eye", float(whirl.get("eye", 0.44)))
		wm.set_shader_parameter("spin", float(whirl.get("spin", 0.25)))
		fn.material_override = wm
		fn.position = Vector3(float(whirl.x), surface, float(whirl.get("z", 0.0)))
		fn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(fn)
	n.add_child(top)
	var sea := DelMarSea.new()
	n.add_child(sea)
	sea.dress(top, surface + Peak.ORIGIN.y)
	var tm := top.material_override as ShaderMaterial
	if tm != null:
		tm.set_shader_parameter("shallow_color", cols[0])
		tm.set_shader_parameter("deep_color", cols[1])
		tm.set_shader_parameter("foam_tile_m", 7.0)  # (a strip 3 m deep, seen edge on: smaller marks than a sea's)
		tm.set_shader_parameter("foam_edge_m", 0.3)
		tm.set_shader_parameter("murk_min", 0.8)
		tm.set_shader_parameter("murk_max", 0.97)
	# the front: one mesh along the joined outline, the bed stepping where the rules' beds do
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sum_flow := 0.0
	var sum_w := 0.0
	for k in edges.size() - 1:
		var xa: float = edges[k]
		var xb: float = edges[k + 1]
		if xb - xa < 0.01:
			continue
		var bed := low
		var covered := false
		var here := INF
		for z: Dictionary in zs:
			if (xa + xb) * 0.5 >= float(z.rect[0]) and (xa + xb) * 0.5 <= float(z.rect[2]):
				here = minf(here, float(z.rect[1]))
				covered = true
		if not covered:
			continue
		bed = here
		var f_mid := _flow_at(zs, (xa + xb) * 0.5, fast)
		sum_flow += f_mid.x * (xb - xa) * (1.0 - f_mid.y)
		sum_w += (xb - xa) * (1.0 - f_mid.y)
		var steps := maxi(1, int(ceil((xb - xa) / 0.5)))
		for i in steps:
			var xl := lerpf(xa, xb, float(i) / steps)
			var xr := lerpf(xa, xb, float(i + 1) / steps)
			var cl := _body_color(zs, xl, x0, x1, fast)
			var cr := _body_color(zs, xr, x0, x1, fast)
			var tl := Vector3(xl, surface + 0.16, 0)
			var tr := Vector3(xr, surface + 0.16, 0)
			var bl := Vector3(xl, bed, 0)
			var br := Vector3(xr, bed, 0)
			for row: Array in [[tl, cl], [tr, cr], [br, cr], [tl, cl], [br, cr], [bl, cl]]:
				st.set_color(row[1])
				st.add_vertex(row[0])
	var front := MeshInstance3D.new()
	front.mesh = st.commit()
	var fm := ShaderMaterial.new()
	fm.shader = WATER_BODY
	fm.set_shader_parameter("shallow_color", cols[0])
	fm.set_shader_parameter("deep_color", cols[1])
	fm.set_shader_parameter("surface_y", surface + Peak.ORIGIN.y)
	fm.set_shader_parameter("mean_flow", sum_flow / maxf(sum_w, 0.01))
	fm.set_shader_parameter("fade_m", fade)
	fm.render_priority = 1  # (over the surface's underside, seen from below the waterline)
	front.material_override = fm
	front.position = Vector3(0, 0, front_z)
	front.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	front.extra_cull_margin = 1.0
	n.add_child(front)
	root.add_child(n)
	var body := {"area": str(a.id), "x0": x0, "x1": x1, "surface": surface, "zs": zs, "sea": sea, "mat": fm, "node": n, "foams": [], "first": [], "face": front, "impacts": [], "front": front_z, "back": back}
	# FOAM WHERE THE WATER MEETS SOMETHING: its two ends, and every pile or pillar that
	# stands through the waterline. (A lip and the foot of a fall add theirs: _fall_vis.)
	var area := str(a.id)
	# (`foam_ends`: [west, east] on any of the body's water rules, false at an end to lay no foam there: a pool fed
	# over a modelled weir lip, whose round end foam read as pale blobs, note 166)
	var foam_w := true
	var foam_e := true
	for z: Dictionary in zs:
		if z.has("foam_ends"):
			foam_w = foam_w and bool(z.foam_ends[0])
			foam_e = foam_e and bool(z.foam_ends[1])
	if foam_w:
		body.foams.append(Vector3(x0, 0.55, 1.0))
	if foam_e:
		body.foams.append(Vector3(x1, 0.55, 1.0))
	var was := false
	var x := x0 + 0.15
	while x < x1 - 0.15:
		var now := _in_rock(area, Vector2(x, surface - 0.08))
		if now != was:
			body.foams.append(Vector3(x - 0.05 if now else x, 0.45, 0.9))
			was = now
		x += 0.1
	water_bodies.append(body)
	return body


## A vertex's colour for the body's shader: r the flow (smoothed over a metre, so a quick
## end and a still patch run into the river with no line), g how still.
static func _body_color(zs: Array, x: float, x0: float, x1: float, fast: float) -> Color:
	var acc := Vector2.ZERO
	for d: float in [-0.6, -0.3, 0.0, 0.3, 0.6]:
		acc += _flow_at(zs, clampf(x + d, x0 + 0.01, x1 - 0.01), fast)
	acc /= 5.0
	return Color(clampf(acc.x / 8.0 + 0.5, 0.0, 1.0), acc.y, 0.0, 1.0)


## The foam is known only once the area's falls are (a lip, a foot): hand each body its list.
func _finish_bodies(area: String) -> void:
	for body: Dictionary in water_bodies:
		if str(body.area) != area:
			continue
		var list: Array = (body.first as Array) + (body.foams as Array)
		var packed := PackedVector3Array()
		for i in mini(list.size(), 12):
			var f: Vector3 = list[i]
			packed.append(Vector3(f.x + Peak.ORIGIN.x, f.y, f.z))
		var count := packed.size()
		while packed.size() < 12:
			packed.append(Vector3.ZERO)
		(body.mat as ShaderMaterial).set_shader_parameter("foam_count", count)
		(body.mat as ShaderMaterial).set_shader_parameter("foams", packed)
		var impacts := PackedVector2Array(body.impacts)
		body.mat.set_shader_parameter("impact_count", mini(6, impacts.size()))
		impacts.resize(6)
		body.mat.set_shader_parameter("impacts", impacts)


## The water rule in this area that pours into a fall's box: {x the lip, dir +1 east / -1
## west, surface, flow m/s, depth m, body}, or {} (a fall that comes out of the rock, or
## carries on from the area above).
func _fall_lip(a: Dictionary, r: Array) -> Dictionary:
	var top := float(r[3])
	var all: Array = a.get("zones", [])
	for i in all.size():
		var z: Dictionary = all[i]
		if str(z.type) != "water":
			continue
		var s := float(z.surface)
		if s < top - 0.3 or s > top + 1.6:
			continue
		var f := float(z.flow[0])
		var hit := {}
		if f >= 0.0 and absf(float(z.rect[2]) - float(r[0])) <= 0.8:
			hit = {"x": float(z.rect[2]), "dir": 1.0}
		elif f <= 0.0 and absf(float(z.rect[0]) - float(r[2])) <= 0.8:
			hit = {"x": float(z.rect[0]), "dir": -1.0}
		if hit.is_empty():
			continue
		hit["surface"] = s
		hit["flow"] = absf(f)
		hit["depth"] = s - float(z.rect[1])
		for row in waters:
			if row.def == z and row.has("body"):
				hit["body"] = row.body
		return hit
	return {}


## WATER THAT POURS. A fall is a ribbon along the water's own path, seen from the side as
## everything here is: out of its pool over the lip in a bend, then down to whatever it
## lands on, with broken white over the lip, streaks that speed up as they fall, and
## white, mist and churn at its foot. (It was a pale slab the width of its whole shaft,
## standing beside the pool it came from.) The box in the data is the shaft it falls in.
## In the data: "x" places a fall that no pool in this area feeds, "head" (0..1) is how
## white its top is then, "through" says it carries on into the area below (no foot),
## "density" under 1 is a thinner one.
const FALL_GATE_S := 0.25
var _gated_falls: Array = []  # {mover, m, deg, node, k}: falls that run only while their mover is open (note 161)


func _frame_gated_falls(delta: float) -> void:
	for g: Dictionary in _gated_falls:
		var m: Dictionary = peak.things.movers.get(str(g.mover), {})
		var open := false
		if not m.is_empty():
			open = (m.get("offset", Vector2.ZERO) as Vector2).length() > float(g.m) or absf(float(m.get("zoff", 0.0))) > float(g.m) 					or absf(rad_to_deg(float(m.get("angle", 0.0)))) > float(g.deg)  # (a flap may open in depth only: zoff)
		g.k = move_toward(float(g.k), 1.0 if open else 0.0, delta / FALL_GATE_S)
		if g.has("steam"):
			g.steam.emitting = float(g.k) > 0.1
		var n = g.node  # (untyped: a fall drawn without its ribbon has freed it)
		if is_instance_valid(n):
			n.transparency = 1.0 - float(g.k)  # (its visible is a lock's, when it stands in one: _lock_falls)


# Bevel the four corners of a full-depth cross section.
const FALL_SECTION := [
	Vector2(0.09, 0), Vector2(0.91, 0), Vector2(1, 0.09), Vector2(1, 0.91),
	Vector2(0.91, 1), Vector2(0.09, 1), Vector2(0, 0.91), Vector2(0, 0.09)
]

func _impact_mist(root: Node, xr: float, surface: float, hw: float, lip_front: float) -> CPUParticles3D:
	var steam := _particles(Color("#E3F6FF"), 7.6, clampi(ceili(hw * 32.0), 20, 54), 1.42)
	(steam.material_override as StandardMaterial3D).albedo_color.a = 0.50
	(steam.material_override as StandardMaterial3D).render_priority = 3
	_fade_motes(steam, true)
	steam.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	steam.emission_box_extents = Vector3(hw * 1.12, 0.08, 0.25)
	steam.direction = Vector3.UP
	steam.spread = 53.0
	steam.initial_velocity_min = 0.32
	steam.initial_velocity_max = 0.94
	steam.gravity = Vector3(0, 0.12, 0)
	steam.position = Vector3(xr, surface + 0.12, lip_front + 0.23)
	root.add_child(steam)
	return steam


func _fall_vis(a: Dictionary, e: Dictionary, root: Node3D) -> void:
	var r: Array = e.rect
	var density := float(e.get("density", 1.0))
	var w := float(r[2]) - float(r[0])
	var top_y := float(r[3])
	var foot_y := float(e.get("landing", r[1]))
	var lip := _fall_lip(a, r)
	# The great falls belong to the always-visible shaft, fed by a different area.
	var shaft := bool(e.get("late", false)) and str(a.id) == "st"
	if shaft:
		for body in water_bodies:
			if is_equal_approx(body.surface, top_y) and is_equal_approx(body.x1, float(r[0])):
				var source: Dictionary = body.zs.back()
				lip = {"body": body, "x": body.x1, "surface": top_y, "depth": top_y - float(source.rect[1]), "flow": absf(float(source.flow[0])), "dir": 1.0}
				break
	var floor_hit := not bool(e.get("through", false))
	var width := float(e.get("width", clampf(0.42 * density + 0.14, 0.2, 0.6)))
	var xr := float(e.get("x", (float(r[0]) + float(r[2])) * 0.5))
	var v0 := 1.4
	var mid: Array = []  # the ribbon's middle line, and at each point its normal and width
	var path: Array = e.get("path", [])
	if lip.is_empty() and path.size() >= 2:
		# WATER ALONG A PATH (E11, a0.4: "water over the door's sill, running from the trough's spout towards the mud
		# pit"): `path` [[x, y], ...] is the ribbon's middle line, in order (it runs from the first point), `width` wide
		# all the way, at `speed` m/s (1.2), its streaks not speeding up as a fall's do.
		for i in path.size():
			var c := Vector2(float(path[i][0]), float(path[i][1]))
			var a0 := Vector2(float(path[maxi(i - 1, 0)][0]), float(path[maxi(i - 1, 0)][1]))
			var a1 := Vector2(float(path[mini(i + 1, path.size() - 1)][0]), float(path[mini(i + 1, path.size() - 1)][1]))
			var tan := (a1 - a0).normalized()
			mid.append([c, Vector2(-tan.y, tan.x), width])
		v0 = float(e.get("speed", 1.2))
	elif lip.is_empty():
		mid.append([Vector2(xr, top_y), Vector2(1, 0), width])
		mid.append([Vector2(xr, foot_y), Vector2(1, 0), width * 0.8])
	else:
		# THE WHOLE DEPTH OF THE POOL GOES OVER: the ribbon starts as thick as the pool is
		# deep, its top the waterline and its bottom the bed's corner, and thins as it
		# speeds up, as falling water does (thickness x speed stays the same). So the
		# pool has no end wall: its end IS the fall.
		var dir := float(lip.dir)
		# (`lip_depth`: only the water's top pours over the lip, as over a weir, not the pool's whole depth: a 2 m ribbon
		# curled off the east basin's corner like a sheet of glass: the reviewer's q36)
		var depth := minf(float(lip.depth), float(e.get("lip_depth", 1000.0)))
		v0 = maxf(float(lip.flow), 1.0)
		var out := clampf(v0 * 0.9, 0.5, maxf(0.5, w - 0.3))  # how far out from the lip it ends up
		# Ease the full channel into a vertical stream. Curving the two edges
		# independently keeps the inside of a deep spill from folding back on itself.
		var rim := Vector2(float(lip.x), float(lip.surface))
		var fall := maxf(0.1, rim.y - foot_y)
		var turn := minf(fall * 0.78, depth + maxf(0.65, out * 0.64))
		var neck := maxf(float(e.get("width", 0.0)), clampf(depth * v0 / sqrt(v0 * v0 + 2.0 * FALL_G * turn), 0.13, depth))
		var scale_width := float(e.get("width_scale", 1.0))
		neck *= scale_width
		var flush := bool(e.get("flush", false))
		out = (xr - rim.x) if shaft else maxf(out, neck * 0.6)
		if flush:
			out = neck * 0.5
			turn = minf(fall * 0.95, depth + 0.15)
		var lead := Vector2(dir, 0)
		var end := rim + lead * out - Vector2(0, turn)
		for i in 21:
			var t := float(i) / 20.0
			var outer := rim.bezier_interpolate(rim + lead * (out + neck * 0.5) * 0.72, end + lead * neck * 0.5 + Vector2(0, turn * 0.66), end + lead * neck * 0.5, t)
			var bed := rim - Vector2(0, minf(depth, turn if flush else turn * 0.92))
			var inner := bed.bezier_interpolate(bed + lead * (out - neck * 0.5) * 0.52, end - lead * neck * 0.5 + Vector2(0, (bed.y - end.y) * 0.65), end - lead * neck * 0.5, t)
			mid.append([(outer + inner) * 0.5, (outer - inner).normalized(), outer.distance_to(inner)])
		var thin := maxf(float(e.get("width", 0.0)), clampf(depth * v0 / sqrt(v0 * v0 + 2.0 * FALL_G * fall), 0.13, depth))
		mid.append([Vector2(end.x, foot_y), lead, thin * scale_width])
		xr = (mid[mid.size() - 1][0] as Vector2).x
		width = float(mid[mid.size() - 1][2])
	# Join the running channel directly. Widen the contact patch where
	# the flow hits a pool, leaving through-falls continuous across area seams.
	var joined := lip.has("body") and bool(e.get("ribbon", true)) and not e.has("while") and not bool(e.get("through", false))
	var start: Vector2 = mid[0][0]
	var finish: Vector2 = mid.back()[0]
	var incoming := (start - (mid[1][0] as Vector2)).normalized()
	var outgoing := (finish - (mid[-2][0] as Vector2)).normalized()
	if not lip.is_empty():
		incoming = Vector2(-float(lip.dir), 0)
	if not joined:
		mid.push_front([start + incoming * (0.52 if not lip.is_empty() else 0.12), mid[0][1], mid[0][2]])
	var landed := false
	var plunge := false
	for pool in waters:
		var zone: Dictionary = pool.def
		if absf(float(zone.surface) - finish.y) <= 0.4 and finish.x >= float(zone.rect[0]) - 0.1 and finish.x <= float(zone.rect[2]) + 0.1:
			finish.y = float(zone.surface)
			landed = true
			if pool.has("body") and not bool(e.get("through", false)) and outgoing.y < -0.9:
				plunge = true
				pool.body.impacts.append(Vector2(finish.x + Peak.ORIGIN.x, maxf(0.58, width * 0.92)))
			break
	floor_hit = floor_hit and not landed
	if (landed or floor_hit) and outgoing.y < -0.9:
		var lip_end: Array = mid.pop_back()
		var flare := minf(0.82, finish.distance_to(mid.back()[0]) * 0.7)
		for t: float in [0.0, 0.4, 0.7, 0.9, 1.0]:
			mid.append([finish - outgoing * flare * (1.0 - t), lip_end[1], float(lip_end[2]) * (1.0 + (0.33 if plunge else 0.64) * t * t * t)])
	mid.append([finish + outgoing * 0.18, mid.back()[1], float(mid.back()[2]) * (1.2 if landed else 1.0)])
	var depth_z := clampf(width * 0.85, 0.16, WATER_DEPTH)
	if lip.has("body"):
		depth_z = maxf(0.1, float(lip.body.front) - float(lip.body.back))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var along := 0.0
	# Reuse the channel triangles in this surface. Its last two vertices
	# are also the front edge of the bend, with no end cap or overlay.
	var inlet := Color.WHITE
	var lip_depth := 0.0
	if joined:
		var face: MeshInstance3D = lip.body.face
		var arrays := face.mesh.surface_get_arrays(0)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		lip_depth = float(lip.surface) - (start.y - float(mid[0][2]) * 0.5)
		for j in points.size():
			var v := points[j]
			if is_equal_approx(v.x, float(lip.x)):
				inlet = colors[j]
			st.set_color(colors[j])
			st.set_uv(Vector2(clampf((float(lip.surface) + 0.16 - v.y) / (lip_depth + 0.16), 0.0, 1.0), 0.0))
			st.add_vertex(v)
	var previous := PackedVector3Array()
	for i in mid.size():
		var c: Vector2 = mid[i][0]
		var across: Vector2 = mid[i][1] * float(mid[i][2])
		var ring := PackedVector3Array()
		var distance := along if i == 0 else along + c.distance_to(mid[i - 1][0])
		for uv: Vector2 in FALL_SECTION:
			var point: Vector2 = c + across * (0.5 - uv.x)
			if joined and uv.y == 0.0:
				var edge := 0.0 if uv.x < 0.5 else 1.0
				var reach := 1.0 - smoothstep(0.0, 1.25, distance)
				point += (across * (uv.x - edge) + Vector2(0, 0.16 * (1.0 - edge))) * reach
			var zpos := -depth_z * uv.y
			if shaft:
				# Move behind the climbing plane as the water turns into the well.
				zpos -= (float(lip.body.front) - float(e.z)) * smoothstep(0.0, 4.0, distance)
			ring.append(Vector3(point.x, point.y, zpos))
		if i > 0:
			var next := along + c.distance_to(mid[i - 1][0])
			for k in ring.size():
				var k1 := (k + 1) % ring.size()
				for index in [k, k1, k1 + 8, k, k1 + 8, k + 8]:
					var side: int = index % 8
					var across_uv: float = FALL_SECTION[side].y if k == 2 or k == 6 else FALL_SECTION[side].x
					if joined:
						var color := inlet
						color.b = 0.0 if k == 0 else 1.0
						st.set_color(color)
						if k == 0:
							across_uv = float(side)
					st.set_uv(Vector2(across_uv, along if index < 8 else next))
					st.add_vertex(previous[side] if index < 8 else ring[side])
			along = next
		if (i == 0 and not joined) or (i == mid.size() - 1 and not plunge and not floor_hit):
			for k in range(1, ring.size() - 1):
				for index in [0, k, k + 1]:
					st.set_uv(Vector2(FALL_SECTION[index].x, along))
					st.add_vertex(ring[index])
		previous = ring
	var sheet: MeshInstance3D = lip.body.face if joined else MeshInstance3D.new()
	if joined:
		st.index()
	sheet.mesh = st.commit()
	var cols: Array = water_colors(a)
	var fm := ShaderMaterial.new()
	fm.shader = WATER_FALL
	fm.set_shader_parameter("web_tex", DelMarSea.WEB)
	fm.set_shader_parameter("front_wound", (mid.back()[1] as Vector2).x < 0.0)
	if joined:
		var body_mat: ShaderMaterial = lip.body.mat
		for key in ["shallow_color", "deep_color", "surface_y", "mean_flow", "fade_m"]:
			fm.set_shader_parameter(key, body_mat.get_shader_parameter(key))
		fm.set_shader_parameter("joined", true)
		fm.set_shader_parameter("flush_lip", bool(e.get("flush", false)))
		fm.set_shader_parameter("lip_x", float(lip.x) + Peak.ORIGIN.x)
		fm.set_shader_parameter("lip_dir", float(lip.dir))
		fm.set_shader_parameter("lip_depth", lip_depth)
		lip.body.mat = fm
	if shaft and joined:
		# Keep the shared surface visible below the snow area's streaming range.
		sheet.reparent(root, false)
	if plunge or floor_hit:
		fm.set_shader_parameter("landing_y", finish.y + Peak.ORIGIN.y)
	if floor_hit and lip.is_empty():
		fm.set_shader_parameter("seep", true)
	var wc: Color = (cols[0] as Color).lerp(Color("#DDF2FB"), 0.62)
	fm.set_shader_parameter("water_color", Color(wc.r, wc.g, wc.b, 0.66))
	fm.set_shader_parameter("head_color", (cols[0] as Color).lerp(cols[1], 0.35) if not lip.is_empty() else Color(wc.r, wc.g, wc.b, 0.66))
	fm.set_shader_parameter("length_m", along)
	fm.set_shader_parameter("feed_m", 0.0 if lip.is_empty() else 0.52)
	if not lip.is_empty():
		fm.render_priority = 1 if joined else 2
	fm.set_shader_parameter("width_m", width)
	fm.set_shader_parameter("v0", v0)
	if lip.is_empty() and path.size() >= 2:
		fm.set_shader_parameter("fall_g", 0.0)  # (E11: along a path it runs; it does not fall)
	fm.set_shader_parameter("top_white", 1.0 if not lip.is_empty() else float(e.get("head", 0.5)))
	var through := bool(e.get("through", false))  # it carries on into the area below: no foot here
	fm.set_shader_parameter("foot_white", 0.0 if through and not landed else 1.0)
	sheet.material_override = fm
	fall_sheets.append({"area": str(a.id), "x": xr, "top": top_y, "foot": foot_y, "mat": fm, "node": sheet,
		"through": through, "w": float(mid[mid.size() - 1][2]), "len": along})
	# A fall that leaves a pool is drawn where the pool's front is, so the two are one
	# piece of water (and it is in front of the climber, as the pool is). One that comes
	# out of the rock stays behind the climb unless the data says "front".
	var in_front := not lip.is_empty() or bool(e.get("front", false))
	var lip_front := float((lip.body as Dictionary).get("front", WATER_DEPTH * 0.5)) if lip.has("body") else WATER_DEPTH * 0.5
	if not joined:
		sheet.position = Vector3(0, 0, lip_front - 0.01 if in_front else float(e.get("z", -0.4)))
	sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sheet.extra_cull_margin = 1.0
	var gate := {}
	if e.has("while"):
		# A FALL THAT RUNS ONLY WHILE A MOVER IS OPEN (note 161, La Esclusa's slot flap): `while` names the mover;
		# the sheet shows (fading over FALL_GATE_S) while it is more than `while_m` (default 0.05 m, across or in depth) or `while_deg`
		# (default 3) away from home, and its foot churns only then. Without `while` it runs always, as before.
		gate = {"mover": str(e["while"]), "m": float(e.get("while_m", 0.05)), "deg": float(e.get("while_deg", 3.0)), "node": sheet, "k": 0.0,
			"x": xr, "top": top_y}
		_gated_falls.append(gate)
		sheet.transparency = 1.0
	if bool(e.get("ribbon", true)):
		if not joined:
			root.add_child(sheet)
	else:
		# (`ribbon: false`: a modelled lip draws the falling water (note 166, the works' weir); the fall keeps its
		# foot's churn, its mist and its sound, and the lip's end foam goes as for any lip)
		fall_sheets.pop_back()
		sheet.free()
	if not bool(e.get("quiet", false)):  # (`quiet`: a thin trickle, or the slide's running water, has no fall's roar)
		peak.audio.emitter("waterfall_loop", Vector2(xr, foot_y + minf((top_y - foot_y) * 0.3, 12.0)), 1.0, 40.0)
	if lip.has("body"):
		# (no foam piled against a wall at this end: there is no wall, it goes over)
		var kept: Array = []
		for f: Vector3 in (lip.body as Dictionary).foams:
			if absf(f.x - float(lip.x)) > 0.3:
				kept.append(f)
		(lip.body as Dictionary).foams = kept
	if through:
		if not gate.is_empty():
			fall_sheets.back()["gate"] = gate
		return
	# Where it lands in a pool it churns it: foam on the waterline, Del Mar's spray and
	# rings for as long as the climber is near enough to see, and a mist over it.
	# (THE WHOLE WIDTH CHURNS, Parker 11-20: "make it foam like that all over where the waterfall is landing, not just at
	# one spot": a broad fall, the great falls' 6 m, sprays at random all along its landing, more often the broader it
	# is, and lays a row of foam on the waterline, a broken band and not one blob.)
	var hw := maxf(0.45, width * 0.5)
	var foot := _water_row(Vector2(xr, foot_y))
	if not foot.is_empty():
		# The shallow sill has its own low spray. Full-size sea splashes
		# would reach back over its crest.
		if top_y - foot_y >= 2.0 or not bool(e.get("flush", false)):
			_churns.append([foot, xr - hw, xr + hw, 0.0, str(a.id), gate])
		if foot.has("body"):
			var n_foam := clampi(int(round(hw / 0.9)), 1, 4)
			for k in n_foam:
				var fx := xr - hw + (float(k) + 0.5) * (2.0 * hw / float(n_foam))
				((foot.body as Dictionary).first as Array).append(Vector3(fx, maxf(1.3, hw / float(n_foam) * 1.3), 1.6))
	if landed or not foot.is_empty():
		var surface := float(foot.def.surface) if not foot.is_empty() else finish.y
		var steam := _impact_mist(root, xr, surface, hw, lip_front)
		if top_y - surface < 2.0:
			# A short weir should throw a low spray, clear of the inlet.
			steam.amount = 7
			steam.lifetime = 0.72
			steam.preprocess = steam.lifetime
			steam.scale_amount_min = 0.38
			steam.scale_amount_max = 0.48
			(steam.material_override as StandardMaterial3D).albedo_color.a = 0.31
			steam.initial_velocity_max = 0.55
		if bool(e.get("ribbon", true)):
			fall_sheets.back()["steam"] = steam
		if not gate.is_empty():
			gate["steam"] = steam
			steam.emitting = false
	elif floor_hit:
		var spray_node := _impact_mist(root, xr, foot_y, hw, 1.26)
		spray_node.scale_amount_min = 0.45
		spray_node.scale_amount_max = 0.72
		spray_node.position.y = foot_y + 0.2
		spray_node.amount = 14
		spray_node.lifetime = 0.95
		spray_node.preprocess = 0.95
	if floor_hit:
		# it lands on a floor: it spatters
		var sp := _drops(int(clampf(10.0 * density, 5.0, 14.0)), 0.32)
		sp.direction = Vector3.UP
		sp.spread = 52.0
		sp.initial_velocity_min = 1.8
		sp.initial_velocity_max = 2.4
		sp.position = Vector3(xr, foot_y + 0.14, 1.42)
		root.add_child(sp)


## Round water drops under the game's slow gravity (never a square speck).
func _drops(amount: int, life: float) -> CPUParticles3D:
	var p := _particles(Color("#D6EEF9"), 0.55, amount, life)
	(p.material_override as StandardMaterial3D).albedo_texture = _dot()
	p.gravity = Vector3(0, -7.0, 0)
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.3
	return p


static var _dot_tex: GradientTexture2D = null


static func _dot() -> GradientTexture2D:
	if _dot_tex == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.82, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
		_dot_tex = GradientTexture2D.new()
		_dot_tex.gradient = g
		_dot_tex.fill = GradientTexture2D.FILL_RADIAL
		_dot_tex.fill_from = Vector2(0.5, 0.5)
		_dot_tex.fill_to = Vector2(1.0, 0.5)
		_dot_tex.width = 32
		_dot_tex.height = 32
	return _dot_tex


## THINGS SHED WATER: a wheel that turns over a body of water lifts it and drops it. Each
## paddle carries a little emitter; it runs while that paddle is on its way up out of the
## water, for the first couple of metres.
func _find_sheds(a: Dictionary, root: Node3D) -> void:
	for m: Dictionary in a.get("movers", []):
		var mo: Dictionary = m.get("motion", {})
		if str(mo.get("type", "")) != "spin" or not str(m.get("model", "")).contains("wheel"):
			continue
		var c := Peak.v2(m.at)
		var r := 0.0
		for sh: Dictionary in m.get("shapes", []):
			for pt in sh.pts:
				r = maxf(r, Vector2(float(pt[0]), float(pt[1])).length())
		for body: Dictionary in water_bodies:
			if str(body.area) != str(a.id) or c.x < float(body.x0) or c.x > float(body.x1):
				continue
			var surface := float(body.surface)
			if c.y < surface or c.y - r > surface + 0.9:
				continue
			var ems: Array = []
			for k in 6:
				var e := _drops(7, 0.75)
				e.local_coords = false
				e.direction = Vector3.DOWN
				e.spread = 25.0
				e.initial_velocity_min = 0.1
				e.initial_velocity_max = 0.7
				e.emitting = false
				root.add_child(e)
				ems.append(e)
			_sheds.append({"id": str(m.id), "c": c, "r": r, "surface": surface, "area": str(a.id), "em": ems})
			break


func _frame_sheds() -> void:
	for sh: Dictionary in _sheds:
		var on_area := bool(peak._area_active.get(sh.area, true))
		var mv: Dictionary = peak.things.movers.get(sh.id, {})
		var ems: Array = sh.em
		if mv.is_empty() or not on_area:
			for e: CPUParticles3D in ems:
				e.emitting = false
			continue
		var turn := float((mv.mo as Dictionary).get("rpm", 0.0))
		var c: Vector2 = sh.c
		for k in ems.size():
			var ang := float(mv.angle) + float(k) * TAU / ems.size()
			var tip := c + Vector2(cos(ang), sin(ang)) * float(sh.r)
			var rising := turn * cos(ang) > 0.0
			var e: CPUParticles3D = ems[k]
			e.position = Vector3(tip.x, tip.y, 0.3)
			e.emitting = rising and tip.y < float(sh.surface) + 2.6


## A BOUNCE PAD YOU CAN SEE WORK (Parker 11-12: "add a bouncy lifesaver here", "these
## mushrooms need to have bounce animations"). A pad that names a model is drawn lying
## along its line and squashes when it throws someone, by Del Mar's floats' own recipe:
## flat in 0.07 s, then a spring that rings down (tall and thin, flat again, smaller each
## time) over a second.
const SQUASH_S := 1.1
const SQUASH_DEEP := 0.42


func _bounce_vis(_a: Dictionary, z: Dictionary, root: Node3D, row: Dictionary) -> void:
	var n := Peak.kit(str(z.model))
	if n == null:
		return
	var a := Peak.v2(z.a)
	var b := Peak.v2(z.b)
	var pivot := Node3D.new()
	pivot.position = Vector3((a.x + b.x) * 0.5, (a.y + b.y) * 0.5, 0)
	pivot.rotation.z = (b - a).angle()
	n.scale = Vector3.ONE * float(z.get("model_scale", 1.0))
	pivot.add_child(n)
	root.add_child(pivot)
	row["vis"] = pivot
	row["squash_t"] = 9.0


## A CAP THAT SQUASHES (note 36: "squash and spring, the stalk rocking"): a bounce that names
## the tagged solid it lies on (`squash_tag`) takes that solid's own drawn piece under a pivot
## at the bounce line's middle, turned along it, so the squash flattens the cap about its face.
func _bounce_squash(z: Dictionary, root: Node3D, row: Dictionary) -> void:
	var bodies: Array = _tags.get(str(z.squash_tag), [])
	if bodies.is_empty():
		return
	var sb: Node = bodies[0]
	var piece: Node3D = null
	for ch in sb.get_children():
		if ch is Node3D and not (ch is CollisionShape3D):
			piece = ch
			break
	if piece == null:
		return
	var a := Peak.v2(z.a)
	var b := Peak.v2(z.b)
	var pivot := Node3D.new()
	pivot.position = Vector3((a.x + b.x) * 0.5, (a.y + b.y) * 0.5, 0)
	pivot.rotation.z = (b - a).angle()
	root.add_child(pivot)
	piece.reparent(pivot, true)
	row["vis"] = pivot
	row["squash_t"] = 9.0


## A RING ROPE THAT HAS NO MODEL IS STILL DRAWN (playtest note 98; Parker 11-13: "oh there
## is invisible bouncy stuff"): a thick band lying exactly along its bouncing line, a
## padded cushion at each end, in the ring's colours by turn (red, cream, jade), standing
## proud of the rock. It squashes and springs when it throws you, as a cap does. The real
## rope model replaces it later.
const ROPE_COLS := [Color("#D8262E"), Color("#EFE3C6"), Color("#2FA37C")]
const ROPE_THICK := 0.2
const ROPE_PAD := 0.42
var _ropes_drawn := 0


func _rope_band(z: Dictionary, root: Node3D, row: Dictionary) -> void:
	var a := Peak.v2(z.a)
	var b := Peak.v2(z.b)
	var len := a.distance_to(b)
	var pivot := Node3D.new()
	pivot.position = Vector3((a.x + b.x) * 0.5, (a.y + b.y) * 0.5, 0.0)
	pivot.rotation.z = (b - a).angle()
	var col: Color = ROPE_COLS[_ropes_drawn % ROPE_COLS.size()]
	_ropes_drawn += 1
	var band := LuchaKit.box(Vector3(len, ROPE_THICK, ROPE_THICK * 1.4), col)
	band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pivot.add_child(band)
	for e in [-1.0, 1.0]:
		var pad := LuchaKit.box(Vector3(ROPE_PAD * 0.8, ROPE_PAD, ROPE_PAD), Color("#2E2A2C"))
		pad.position = Vector3(e * len * 0.5, 0.0, 0.0)
		pivot.add_child(pad)
	root.add_child(pivot)
	row["vis"] = pivot
	row["squash_t"] = 9.0


static func squash_curve(st: float) -> float:
	if st < 0.07:
		return st / 0.07
	if st < SQUASH_S:
		var u := st - 0.07
		return exp(-u * 4.2) * cos(u * 15.0)
	return 0.0


func _frame_bounces(delta: float) -> void:
	for row in bounces:
		if not row.has("vis") or float(row.get("squash_t", 9.0)) > SQUASH_S + 0.1:
			continue
		row.squash_t = float(row.squash_t) + delta
		var sq := squash_curve(float(row.squash_t))  # 1 = squashed flat, -1 = stretched tall
		var wide := 1.0 + (0.28 if sq > 0.0 else 0.16) * sq
		var tall := 1.0 - (SQUASH_DEEP if sq > 0.0 else 0.3) * sq
		(row.vis as Node3D).scale = Vector3(wide, tall, wide)


## FAT DRIPS RUNNING DOWN A LINE (La Cortina's two columns of holds; Parker 11-12: "maybe
## like a slow moving water drip you can watch fall down and get them wet"). The drip is
## the tell AND the cause: a hold on the line turns wet as a drip reaches it (its own
## `wet` clock is set to this line's by the course: peaklib's drip_phase).
## THE METABALL DRIP (note 157, Parker 11-28: "these water drops look awful. Lets use some metaballs like the fire but
## to make it a water ball dripping down"): each drip is a small raymarched volume (stages/peak/peak_drip_metaball:
## the fire's way, its own shader), three lobes set here every frame. Its clock is the line's as before: a drip is
## at s = speed x (clock + phase) mod gap + gap x i along the line, so the holds' wet (peaklib.drip_phase) still
## goes off as it arrives. With `stops` (the staples on the line, [[x, y], ...], top to bottom, from the area file)
## it lives a real drop's life between each two: it gathers as a bead under the staple, swells, necks and pinches off,
## falls stretched into a teardrop with a small satellite that catches it up and merges, and splats over the next
## bar the moment it reaches it, then gathers again underneath. Without `stops` it falls the line as a teardrop.
const DRIP_BOX := Vector3(0.5, 0.9, 0.4)  # the volume each drip is drawn in (m)
const DRIP_R := 0.08  # a full drop's radius (0.16 m across)
const DRIP_HANG := 0.55  # of each staple-to-staple run spent gathering under the staple
const DRIP_SPLAT := 0.12  # ... and the first part of it splatted over the bar
const DRIP_SHADER := preload("res://stages/peak/peak_drip_metaball.gdshader")
static var _drip_mat: ShaderMaterial = null


func _drips_vis(z: Dictionary, root: Node3D, row: Dictionary) -> void:
	var a := Peak.v2(z.a)
	var b := Peak.v2(z.b)
	var length := a.distance_to(b)
	var count := int(ceil(length / maxf(1.0, float(z.gap)))) + 1
	row["nodes"] = make_beads(root, count)
	_drip_stops(z, row, a, b, length)


func make_beads(root: Node3D, count: int) -> Array:
	if _drip_mat == null:
		_drip_mat = ShaderMaterial.new()
		_drip_mat.shader = DRIP_SHADER
		_drip_mat.set_shader_parameter("half_box", DRIP_BOX * 0.5)
	var box := BoxMesh.new()
	box.size = DRIP_BOX
	var nodes: Array = []
	for i in count:
		var drop := MeshInstance3D.new()
		drop.mesh = box
		drop.material_override = _drip_mat
		drop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		drop.custom_aabb = AABB(-DRIP_BOX * 0.5, DRIP_BOX)
		drop.visible = false
		root.add_child(drop)
		nodes.append(drop)
	return nodes


func _drip_stops(z: Dictionary, row: Dictionary, a: Vector2, b: Vector2, length: float) -> void:
	# the staples' distances down the line
	var stops := PackedFloat32Array()
	for st in z.get("stops", []):
		var p := Peak.v2(st)
		var d := clampf((p - a).dot((b - a) / maxf(length, 0.001)), 0.0, length)
		stops.append(d)
	stops.sort()
	row["stops"] = stops


## Where a drip whose clock puts it `s` down the line is drawn, and its three lobes: [s shown, lobe0, shape0,
## lobe1, lobe2] (lobes: Vector4 x, y, z, radius in the drip's frame, +y up the line; shape0: the drop's stretch).
static func drip_shape(s: float, stops: PackedFloat32Array, length: float) -> Array:
	var r := DRIP_R
	if stops.is_empty():
		# no staples: a teardrop falling the line, its satellite just behind it
		return [s, Vector4(0, 0, 0, r * 0.9), Vector2(1.0, 1.5), Vector4.ZERO, Vector4(0, r * 1.9, 0, r * 0.35)]
	var top := 0.0
	var bot := stops[0]
	for i in stops.size():
		if stops[i] <= s:
			top = stops[i]
			bot = stops[i + 1] if i + 1 < stops.size() else length
	var run := maxf(bot - top, 0.01)
	var u := clampf((s - top) / run, 0.0, 1.0)
	var under := 0.07  # a bead hangs this far under its bar
	if u < DRIP_HANG:
		var g := u / DRIP_HANG
		var at := top + under
		if u < DRIP_SPLAT and top > 0.0:
			# splatted over the bar: flattened and spread, gathering back in
			var k := u / DRIP_SPLAT
			return [top + 0.02, Vector4(0, 0, 0, r * lerpf(0.95, 0.55, k)), Vector2(lerpf(1.9, 1.1, k), lerpf(0.35, 0.9, k)),
				Vector4(0, -under * k, 0, r * 0.4 * k), Vector4.ZERO]
		# gathering: the bead swells under the bar; near the end it necks (the drop sags away from what stays)
		var neck := smoothstep(0.7, 1.0, g)
		var drop_r := r * lerpf(0.45, 1.0, smoothstep(0.0, 0.8, g))
		return [at + neck * 0.09, Vector4(0, 0, 0, drop_r), Vector2(1.0, lerpf(1.0, 1.25, neck)),
			Vector4(0, neck * 0.09, 0, r * 0.45 * neck), Vector4.ZERO]
	# falling: pinched off, stretched into a teardrop, the bead left under the bar shrinking back, the satellite
	# behind it catching up and merging
	var f := (u - DRIP_HANG) / (1.0 - DRIP_HANG)
	var fall := f * f
	var shown := top + under + 0.09 + (bot - top - under - 0.09) * fall
	var behind := shown - (top + under)
	var bead := Vector4(0, behind, 0, r * 0.45 * (1.0 - smoothstep(0.0, 0.25, f)))
	var sat := Vector4(0, lerpf(r * 2.2, r * 0.6, smoothstep(0.1, 0.7, f)), 0, r * 0.38 * (1.0 - smoothstep(0.6, 0.75, f)))
	if behind > DRIP_BOX.y * 0.5 - 0.05:
		bead.w = 0.0
	return [shown, Vector4(0, 0, 0, r), Vector2(lerpf(1.0, 0.85, fall), lerpf(1.3, 1.7, fall)), bead, sat]


# Continue a bead from the end of its authored run. Sweep every step so thin
# boards and moving platforms catch it even at full falling speed.
func _tick_free_drips(dt: float) -> void:
	for row in drip_lines:
		var z: Dictionary = row.def
		var end := Peak.v2(z.b)
		if not peak._area_active.get(row.area, false) or peak.near_p.distance_to(end) > 90.0:
			if row.has("drop"):
				row.drop.queue_free()
				row.erase("drop")
			row.erase("cycle")
			continue
		var gap := maxf(1.0, float(z.gap))
		var length := Peak.v2(z.a).distance_to(end)
		var cycle := floori((float(z.speed) * (peak.clock + float(z.get("phase", 0.0))) - length) / gap)
		if cycle != int(row.get("cycle", cycle)) and not row.has("drop"):
			var drop := (row.nodes[0] as MeshInstance3D).duplicate() as MeshInstance3D
			drop.position = Vector3(end.x, end.y, -0.25)
			drop.visible = true
			drop.rotation.z = 0.0
			(row.nodes[0] as Node).get_parent().add_child(drop)
			drop.set_instance_shader_parameter("lobe0", Vector4(0, 0, 0, DRIP_R))
			drop.set_instance_shader_parameter("lobe1", Vector4.ZERO)
			drop.set_instance_shader_parameter("lobe2", Vector4.ZERO)
			drop.set_instance_shader_parameter("shape0", Vector2(0.8, 1.6))
			row.drop = drop
			row.speed = 3.5
		row.cycle = cycle
		if not row.has("drop"):
			continue
		var bead: MeshInstance3D = row.drop
		row.speed += 9.8 * dt
		var next := bead.global_position + Vector3.DOWN * float(row.speed) * dt
		var ray := PhysicsRayQueryParameters3D.create(bead.global_position, next, Climber.LAYER_WORLD)
		var hit := bead.get_world_3d().direct_space_state.intersect_ray(ray)
		if not hit.is_empty() or bead.position.y < -50.0:
			if not hit.is_empty():
				var at: Vector3 = hit.position - Peak.ORIGIN
				# Lift the spray clear of the rock face so sloping lips don't hide it.
				var normal := Vector2(hit.normal.x, hit.normal.y).normalized()
				burst(Vector2(at.x, at.y) + normal * DRIP_R, "drops", 1.25, normal, 0.4)
			bead.queue_free()
			row.erase("drop")
		else:
			bead.global_position = next


func _frame_drips() -> void:
	var player_at := Vector2.INF
	for row in drip_lines:
		var on: bool = bool(peak._area_active.get(row.area, true)) and peak.player != null
		var z: Dictionary = row.def
		var a := Peak.v2(z.a)
		var b := Peak.v2(z.b)
		if on:
			if player_at == Vector2.INF:
				player_at = peak.near_p
			on = Geometry2D.get_closest_point_to_segment(player_at, a, b).distance_to(player_at) < 40.0
		var length := a.distance_to(b)
		var gap := maxf(1.0, float(z.gap))
		var head := fposmod(float(z.speed) * (peak.clock + float(z.get("phase", 0.0))), gap)
		var nodes: Array = row.nodes
		var stops: PackedFloat32Array = row.get("stops", PackedFloat32Array())
		for i in nodes.size():
			var s := head + gap * i
			var n: MeshInstance3D = nodes[i]
			n.visible = on and s <= length
			if n.visible:
				var sh := drip_shape(s, stops, length)
				var p := a.lerp(b, clampf(float(sh[0]) / length, 0.0, 1.0))
				n.position = Vector3(p.x, p.y, -0.25)  # (behind the climber's plane, in front of the staples' wall)
				n.rotation.z = (b - a).angle() + PI * 0.5
				n.set_instance_shader_parameter("lobe0", sh[1])
				n.set_instance_shader_parameter("shape0", sh[2])
				n.set_instance_shader_parameter("lobe1", sh[3])
				n.set_instance_shader_parameter("lobe2", sh[4])


static var _puff_tex: GradientTexture2D


## A soft round blob, bright in the middle and gone at the rim.
static func _puff() -> GradientTexture2D:
	if _puff_tex == null:
		var g := Gradient.new()
		# (a long soft shoulder to nothing at the rim, so a puff never shows an edge: note 190's frames read the old
		# falloff as a grey coin)
		g.offsets = PackedFloat32Array([0.0, 0.35, 0.7, 0.9, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.82), Color(1, 1, 1, 0.38), Color(1, 1, 1, 0.08), Color(1, 1, 1, 0)])
		g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CUBIC
		_puff_tex = GradientTexture2D.new()
		_puff_tex.gradient = g
		_puff_tex.fill = GradientTexture2D.FILL_RADIAL
		_puff_tex.fill_from = Vector2(0.5, 0.5)
		_puff_tex.fill_to = Vector2(1.0, 0.5)
		_puff_tex.width = 128
		_puff_tex.height = 128
	return _puff_tex


func _particles(c: Color, size: float, amount: int, life: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.12, 0.12) * size
	p.mesh = q
	var m := _flat(c, 0.8)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.vertex_color_use_as_albedo = true  # (a mote's colour ramp is its fade: note 190; white, its colour's own, with none)
	if size >= 2.0:
		m.albedo_texture = _puff()  # (mist, steam, cloud: a soft round puff, not a grey square)
	p.material_override = m
	p.amount = maxi(1, amount)
	p.lifetime = life
	p.preprocess = life
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p


## EVERY DRIFTING MOTE FADES IN AND OUT (note 190, Parker 11-28: "these white puffs in the air need to fade in and
## out, not spawn in and out with no animation"): a mote comes in over the first MOTE_IN of its life and goes over
## the last MOTE_OUT, at its kind's own strength in between (the colour ramp multiplies its colour: white there);
## the big soft ones (mist, steam, clouds) also swell as they come and shrink a little as they go. A burst is born
## whole and thins away at its end.
const MOTE_IN := 0.2
const MOTE_OUT := 0.3
static var _ramps := {}


static func _ramp(fade_in: bool) -> Gradient:
	if not _ramps.has(fade_in):
		var g := Gradient.new()
		if fade_in:
			g.offsets = PackedFloat32Array([0.0, MOTE_IN, 1.0 - MOTE_OUT, 1.0])
			g.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
		else:
			g.offsets = PackedFloat32Array([0.0, 1.0 - MOTE_OUT, 1.0])
			g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
		_ramps[fade_in] = g
	return _ramps[fade_in]


static var _swell: Curve = null


func _fade_motes(p: CPUParticles3D, big: bool) -> void:
	p.color_ramp = _ramp(true)
	if big:
		if _swell == null:
			_swell = Curve.new()
			_swell.add_point(Vector2(0.0, 0.6))
			_swell.add_point(Vector2(MOTE_IN, 1.0))
			_swell.add_point(Vector2(1.0 - MOTE_OUT, 1.0))
			_swell.add_point(Vector2(1.0, 0.8))
		p.scale_amount_curve = _swell


## A BURST: a puff of something at a point, once. One table for every kind the mountain
## uses, so they speak the same language (the playtest of 11-12 asked again and again for
## "obvious effects": Parker, "we can use particle effects if we need it").
##   colour, size, how many, life s, speed lo, speed hi, gravity, spread deg, soft blob?[, fades in too?]
const BURSTS := {
	"dust": [Color("#E9DCC0"), 2.6, 14, 0.9, 0.5, 1.6, Vector3(0, -0.6, 0), 60.0, true],
	"steam": [Color("#F4F8FF"), 3.6, 16, 0.9, 0.8, 2.4, Vector3(0, 1.6, 0), 40.0, true],
	"smoke": [Color("#5A5048"), 3.0, 10, 1.1, 0.4, 1.2, Vector3(0, 1.2, 0), 35.0, true],
	"sparks": [Color("#FFB03A"), 0.55, 22, 0.55, 2.0, 5.5, Vector3(0, -7.0, 0), 75.0, false],
	"embers": [Color("#FF7A2A"), 0.5, 6, 0.8, 0.5, 1.6, Vector3(0, 1.0, 0), 50.0, false],
	"glitter": [Color("#F2E8FF"), 0.5, 26, 0.7, 1.2, 4.0, Vector3(0, -5.0, 0), 80.0, false],
	"spores": [Color("#F2A040"), 0.8, 22, 1.1, 1.0, 3.2, Vector3(0, 0.8, 0), 70.0, false],
	"drops": [Color("#BFE4F6"), 0.5, 8, 0.6, 0.6, 2.0, Vector3(0, -6.0, 0), 50.0, false],
	"frost": [Color("#DFF4FF"), 0.5, 18, 0.7, 0.8, 2.6, Vector3(0, -2.0, 0), 80.0, false],
	"void": [Color("#160C20"), 3.4, 18, 1.0, 0.6, 2.2, Vector3(0, -2.5, 0), 70.0, true],  # (the temple's void: a dark gulp)
	"eye_spores": [Color("#C9C45A"), 1.4, 18, 1.1, 1.0, 3.0, Vector3(0, 0.6, 0), 60.0, true, true],  # (an eye puffball's: soft round green-gold motes, note 197)
	"puff_spores": [Color("#F2A040"), 1.4, 18, 1.1, 1.0, 3.0, Vector3(0, 0.6, 0), 60.0, true, true],  # (an orange puffball's: the same, orange)
	"gold_puff": [Color("#E8C66A"), 2.0, 14, 1.0, 3.0, 4.0, Vector3(0, -0.4, 0), 12.0, true, true],  # (the garden's pod bed breathing, note 191: soft, fading in and out)
	# (E3, the never-built rows of 12-09: a7's chalk off the holds, a9's snow off the serac's cap, and the tumblers below:
	# a7's kick straw, a8's red paint flakes off the sheave and the dead car, a4's creeper leaves, a7's feathers)
	"chalk": [Color("#F4F1EA"), 2.2, 12, 1.0, 0.4, 1.3, Vector3(0, -0.5, 0), 60.0, true],
	"snow": [Color("#FFFFFF"), 0.5, 24, 1.4, 0.6, 2.0, Vector3(0, -2.2, 0), 50.0, false],
	"straw": [Color("#D9B860"), 1.0, 8, 1.6, 1.0, 2.6, Vector3(0, -2.6, 0), 70.0, false],
	"flakes": [Color("#B5532A"), 1.0, 9, 1.8, 0.6, 1.8, Vector3(0, -1.6, 0), 60.0, false],
	"leaf": [Color("#7E8F3E"), 1.0, 3, 3.2, 0.3, 0.9, Vector3(0, -0.7, 0), 50.0, false],
	"feather": [Color("#EEE8DC"), 1.0, 2, 4.0, 0.2, 0.6, Vector3(0, -0.35, 0), 60.0, false],
}


## THE THINGS THAT TUMBLE (E3, 12-09: a4.2's leaves "turning as they fall", a7.2's feather "turning in the still air",
## a8.4's paint flakes, a7.7's straw). Not a round mote: a small flat card in its own shape (a leaf and a feather pointed
## at both ends, a flake a crooked chip, a straw a thin stick), cut on a slant and spun about its upright (CPUParticles'
## rotate-y), so it shows its face, turns edge on and shows it again as it drifts down. Each shape is made once.
##   kind -> [width m, length m, slant deg, points: 0 a pointed card, 1 a crooked chip, 2 a stick]
const TUMBLERS := {
	"leaf": [0.16, 0.26, 35.0, 0], "leaves": [0.16, 0.26, 35.0, 0], "feather": [0.07, 0.34, 20.0, 0],
	"feathers": [0.07, 0.34, 20.0, 0], "flakes": [0.07, 0.09, 40.0, 1], "straw": [0.025, 0.3, 50.0, 2],
}
static var _tumble_meshes := {}


static func _tumble_mesh(kind: String) -> ArrayMesh:
	if _tumble_meshes.has(kind):
		return _tumble_meshes[kind]
	var t: Array = TUMBLERS[kind]
	var w := float(t[0]) * 0.5
	var l := float(t[1]) * 0.5
	var pts: Array = []
	match int(t[3]):
		0:
			pts = [Vector2(0, -l), Vector2(w, -l * 0.1), Vector2(0, l), Vector2(-w, l * 0.15)]
		1:
			pts = [Vector2(-w, -l), Vector2(w * 0.8, -l * 0.7), Vector2(w, l * 0.6), Vector2(-w * 0.6, l)]
		_:
			pts = [Vector2(-w, -l), Vector2(w, -l), Vector2(w, l), Vector2(-w, l)]
	var slant := deg_to_rad(float(t[2]))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.BACK)
	st.set_color(Color.WHITE)
	for i in [0, 1, 2, 0, 2, 3]:
		var q: Vector2 = (pts[i] as Vector2).rotated(slant)
		st.add_vertex(Vector3(q.x, q.y, 0.0))
	var mesh := st.commit()
	_tumble_meshes[kind] = mesh
	return mesh


## Make a set of particles tumble (a burst's or an effect's): its card's own shape, facing the camera, turning over.
func _tumble(p: CPUParticles3D, kind: String, size: float) -> void:
	p.mesh = _tumble_mesh(kind)
	var m := p.material_override as StandardMaterial3D
	m.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED
	m.albedo_texture = null
	m.albedo_color.a = 0.92
	p.particle_flag_rotate_y = true
	p.angle_min = 0.0
	p.angle_max = 360.0
	p.angular_velocity_min = -320.0
	p.angular_velocity_max = 320.0
	p.scale_amount_min = size * 0.75
	p.scale_amount_max = size * 1.2
	p.scale_amount_curve = null  # (it does not shrink away: it thins, by its colour ramp)


## The colour a key names in an area (a hex, or one of the area's tones), or a clear colour when it names none.
func tone_of(area_id: String, t: String) -> Color:
	if t == "":
		return Color(0, 0, 0, 0)
	if t.begins_with("#"):
		return Color(t)
	for a: Dictionary in peak.areas:
		if str(a.id) == area_id:
			return peak.tone(a, t)
	return Color(0, 0, 0, 0)


## `tone` (E3): its own colour in place of its kind's (white chalk, red paint flakes); a clear colour keeps the kind's.
var _burst_tpl := {}  # [kind, size, way, tone] -> a burst made once, never shown, copied for each burst
var _burst_holder: Node = null


func burst(at: Vector2, kind: String, scale := 1.0, dir := Vector2.UP, z := 0.5, tone := Color(0, 0, 0, 0)) -> void:
	if not BURSTS.has(kind) or DisplayServer.get_name() == "headless":
		return
	# (the code review, 12-17: a burst is copied from one made before of the same kind, size, way and tone. Each used to
	# build its node, mesh, material and curves from nothing, and the jets alone ask for dozens a second.)
	var key := [kind, snappedf(scale, 0.05), dir.snapped(Vector2(0.05, 0.05)), tone]
	var tpl: CPUParticles3D = _burst_tpl.get(key)
	if tpl == null:
		tpl = burst_node(Vector2.ZERO, kind, scale, dir, 0.0, tone)
		if _burst_tpl.size() >= 256:
			_burst_tpl.clear()  # (the copies made from them keep their own shared parts)
			for old_tpl in _burst_holder.get_children():
				old_tpl.queue_free()
		if _burst_holder == null:
			_burst_holder = Node.new()
			_burst_holder.name = "BurstTemplates"
			peak.add_child(_burst_holder)
		tpl.emitting = false
		tpl.visible = false
		_burst_holder.add_child(tpl)
		_burst_tpl[key] = tpl
	var p := tpl.duplicate() as CPUParticles3D
	p.visible = true
	p.position = Vector3(at.x, at.y, z)
	peak.add_child(p)
	p.emitting = true
	peak.get_tree().create_timer(float((BURSTS[kind] as Array)[3]) + 0.4).timeout.connect(p.queue_free)


## A burst's particles, made but not yet placed in the world (burst() places them; a probe reads them headless).
func burst_node(at: Vector2, kind: String, scale := 1.0, dir := Vector2.UP, z := 0.5, tone := Color(0, 0, 0, 0)) -> CPUParticles3D:
	var b: Array = BURSTS[kind]
	var p := _particles(tone if tone.a > 0.0 else b[0], float(b[1]) * (0.75 + 0.25 * scale), int(round(float(b[2]) * scale)), float(b[3]))
	if not bool(b[8]):
		(p.material_override as StandardMaterial3D).albedo_texture = _dot() if kind in ["drops", "snow"] else null
	else:
		(p.material_override as StandardMaterial3D).albedo_texture = _puff()  # (soft: a round puff at any size, never a square: note 197's frame)
	p.one_shot = true
	p.explosiveness = 0.92
	p.preprocess = 0.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.12 * scale
	p.direction = Vector3(dir.x, dir.y, 0).normalized()
	p.spread = float(b[7])
	p.initial_velocity_min = float(b[4])
	p.initial_velocity_max = float(b[5]) * (0.7 + 0.3 * scale)
	p.gravity = b[6]
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.3
	var fade := Curve.new()
	fade.add_point(Vector2(0.0, 0.6))
	fade.add_point(Vector2(0.25, 1.0))
	fade.add_point(Vector2(1.0, 0.0))
	p.scale_amount_curve = fade
	p.color_ramp = _ramp(b.size() > 9 and bool(b[9]))  # (and it thins away at its end, note 190; a 10th `true`: it comes in soft too)
	if TUMBLERS.has(kind):
		_tumble(p, kind, float(b[1]) * (0.75 + 0.25 * scale))
		p.damping_min = 0.4  # (a leaf or a feather is held up by the air: it drifts, it does not drop)
		p.damping_max = 0.9
	p.position = Vector3(at.x, at.y, z)
	return p


## A TRAIL (E1, a5.6's censer: "its swing drawn in the air"): a few of a kind's motes let go at a point, drifting gently
## along `dir`, each living `life` s and left in the world where it was let go; its owner lets one go every so often at
## the point as it moves, so the point draws its path. (One emitter moved along the path drew a hard dark disc at its
## head, the engine watch's frames of 12-09: each puff is its own short burst instead, as every burst is.)
func trail_puff(at: Vector2, kind: String, scale := 1.0, tone := Color(0, 0, 0, 0), z := 0.5, life := 2.0, dir := Vector2.UP) -> void:
	if not BURSTS.has(kind) or DisplayServer.get_name() == "headless":
		return
	var p := burst_node(at, kind, scale * 0.5, dir, z, tone)
	p.amount = 2
	p.explosiveness = 0.5
	p.lifetime = maxf(0.2, life)
	p.emission_sphere_radius = 0.1 * scale
	p.color_ramp = _ramp(true)
	(p.material_override as StandardMaterial3D).albedo_color.a *= 0.6
	p.initial_velocity_min *= 0.2  # (a trail drifts off its point; a burst is thrown)
	p.initial_velocity_max *= 0.2
	p.gravity = (p.gravity as Vector3) * 0.3
	peak.add_child(p)
	p.emitting = true
	peak.get_tree().create_timer(p.lifetime + 0.4).timeout.connect(p.queue_free)


const WIND_LOOK := preload("res://stages/peak/peak_wind.gdshader")
var _wind_seed := 0.0


func _wind_fx(a: Dictionary, z: Dictionary, root: Node3D) -> MeshInstance3D:
	var r: Array = z.rect
	var w := float(r[2]) - float(r[0])
	var h := float(r[3]) - float(r[1])
	var acc := Peak.v2(z.accel)
	if str(z.get("look", "wind")) == "flags":
		# A WIND YOU SEE ONLY IN WHAT IT BLOWS (E4, 12-09: a7-8 "the station's sock and the pennants pointing east without a
		# break, no wavy lines"; a8 "pennants and wind socks streaming east"): `look: "flags"` draws no lines and pushes no
		# one; its poles' streamers stream in it, and decos following it (how "wind") still move with it.
		return null
	if acc.length() < 0.1 or str(z.get("look", "wind")) == "none":
		return null  # (`look: "none"`: a pull you feel and don't see, the temple void's draw)
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(w, h)
	mi.mesh = q
	var mat := ShaderMaterial.new()
	mat.shader = WIND_LOOK
	mat.set_shader_parameter("size", Vector2(w, h))
	mat.set_shader_parameter("dir", acc.normalized())
	mat.set_shader_parameter("speed", 3.0 + acc.length() * 1.6)
	mat.set_shader_parameter("seed", _wind_seed)
	mat.set_shader_parameter("gust", 0.0)
	_wind_seed += 1.37
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3((float(r[0]) + float(r[2])) * 0.5, (float(r[1]) + float(r[3])) * 0.5, 0.6)
	root.add_child(mi)
	return mi


## ...AND THE WORLD STREAMS IN IT (note 89, "the flag"): every pole flies one streamer from its top. In a wind's box it
## streams the wind's way while it blows and hangs slack between gusts. ONE MOVING FLAG A POLE, ANYWHERE (note 302, Parker
## 12-14: "Fix the flags so there is only the windsock that moves instead of one doesnt move and one that does"): a pole in
## no wind flies the same streamer in a still-air drift, mostly slack, lifting and falling slowly with a small flutter; a
## pole in two winds' boxes flies one, in whichever blows harder; and the pole's own modelled streamer is never drawn
## (peak.gd _deco hides it as the pole is placed). A chain of short painted pieces on the one material, laid out every
## frame (frame()). A wind sock turns by its own follower (how "wind", mode "sock"): no streamer on top of it, note 270.
const STREAMER_POLES := ["streamer_pole", "flag_pole", "pole_flag", "cane_flag"]
const STREAMER_COLS := [Color("#D8262E"), Color("#FFD23F"), Color("#2FA37C"), Color("#EFE3C6")]
const STREAMER_N := 6
const STREAMER_SEG := 0.26  # m a piece, on a pole at 0.75 or more; a smaller pole's is shorter with it (it never lies on the ground)
var streamers: Array = []  # {"at": Vector2, "z", "seg", "side", "pieces": [Node3D], "area", "phase", "winds": [zone defs], once known}


func _streamers_in(a: Dictionary, root: Node3D) -> void:
	for d in a.get("decos", []):
		if not STREAMER_POLES.has(str(d.get("model", ""))):
			continue
		# (note 270, Parker 12-06: "floating flags above prop flags": the pole's real height is its size times its scale)
		var s := float(d.get("scale", 1.0))
		var top := Vector2(float(d.at[0]), float(d.at[1]) + float((d.get("size", [0, 2.0]) as Array)[1]) * s * 0.96)
		var seg := STREAMER_SEG * minf(1.0, s / 0.75)
		var pieces: Array = []
		var col: Color = STREAMER_COLS[streamers.size() % STREAMER_COLS.size()]
		for i in STREAMER_N:
			var p := LuchaKit.box(Vector3(seg * 1.08, lerpf(0.16, 0.08, float(i) / STREAMER_N), 0.02), col)
			p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(p)
			pieces.append(p)
		streamers.append({"at": top, "z": float(d.at[2]) if (d.at as Array).size() > 2 else 0.0, "pieces": pieces, "seg": seg,
			"side": -1.0 if bool(d.get("flip", false)) else 1.0, "area": str(a.id), "phase": randf() * TAU})


func _frame_streamers() -> void:
	var t := peak.clock
	for st: Dictionary in streamers:
		if not bool(peak._area_active.get(st.area, true)):
			continue
		if peak.player != null and (st.at as Vector2).distance_squared_to(peak.near_p) > 70.0 * 70.0:
			continue  # (the code review, 12-17: a flag this far is off any view, zoomed out too)
		if not st.has("winds"):
			# the winds whose box its top stands in (any area's), but for those felt and never seen
			var on: Array = []
			for row: Dictionary in winds:
				var w: Dictionary = row.def
				if str(w.get("look", "wind")) != "none" and Peak.v2(w.accel).length() >= 0.1 and Peak.rect_has(w.rect, st.at):
					on.append(w)
			st["winds"] = on
		var ph := float(st.phase)
		var k := 0.0
		var base := 0.0
		var still: bool = (st.winds as Array).is_empty()
		var lift := 0.0
		if still:
			lift = float(st.side) * (0.28 + 0.2 * sin(t * 0.45 + ph) + 0.1 * sin(t * 0.83 + ph * 1.7))
		else:
			var z: Dictionary = st.winds[0]
			k = _gust(z)
			for w: Dictionary in st.winds:
				if _gust(w) > k:
					z = w
					k = _gust(w)
			var acc := Peak.v2(z.accel)
			base = lerp_angle(-PI * 0.5 + 0.25 * signf(acc.x), acc.angle(), clampf(k, 0.0, 1.0))
		var p: Vector2 = st.at
		for i in (st.pieces as Array).size():
			var u := float(i) / STREAMER_N
			var ang := 0.0
			if still:
				ang = -PI * 0.5 + lift * (0.5 + 0.8 * u) + (sin(t * 1.9 - float(i) * 0.8 + ph) * 0.12 + sin(t * 4.7 - float(i) * 1.3 + ph) * 0.04) * (0.3 + u)
			else:
				ang = base + (sin(t * 11.0 - float(i) * 0.95 + ph) * 0.32 * k + sin(t * 2.1 + float(i) + ph) * 0.07) * (0.3 + u)
			var step := Vector2(cos(ang), sin(ang)) * float(st.seg)
			var piece: Node3D = st.pieces[i]
			piece.position = Vector3(p.x + step.x * 0.5, p.y + step.y * 0.5, float(st.z) + 0.05)
			piece.rotation = Vector3(0, 0, ang)
			p += step


func _geyser_fx(_a: Dictionary, z: Dictionary, root: Node3D) -> CPUParticles3D:
	var p := _particles(Color("#F4F8FF"), 3.0, 70, maxf(0.4, float(z.height) / maxf(1.0, float(z.speed))))
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(float(z.w) * 0.4, 0.1, 0.5)
	p.direction = Vector3.UP
	p.spread = 6.0
	p.initial_velocity_min = float(z.speed) * 0.8
	p.initial_velocity_max = float(z.speed) * 1.1
	p.gravity = Vector3(0, -1.5, 0)
	p.preprocess = 0.0
	p.position = Vector3(float(z.at[0]), float(z.at[1]), 0.2)
	if z.has("mouth"):
		# THE VENT'S DRAWN MOUTH (12-02 solo test, Parker: "the steam ... should be coming out of the pipe, not from in front
		# of it"): the blast rises from the pipe's own mouth at its depth; the column you ride is unchanged.
		p.position = Vector3(float(z.mouth[0]), float(z.mouth[1]), float(z.mouth[2]))
		p.emission_box_extents.z = 0.3
	root.add_child(p)
	return p


## LIT MOTES (E13, 12-09: a4.9 "a few spores lit as they pass a puffball", a4.10 "drips down the well lit as they pass
## each door"). An effect's motes are drawn flat, untouched by any light (they are unshaded, so none reaches them), so
## `lit_at` [[x, y, r, "#colour"(, strength)], ...] (up to 8) names where they are lit: a mote within r m of one of
## those points comes up toward that light's colour, the more the nearer, and shows a little more, and is its own
## again past it. The same mote, the same fade, drawn by a small shader in place of its flat material; still matte.
const LIT_MAX := 8
const LIT_MOTE := """shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix;
uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D tex : source_color, filter_linear, hint_default_white;
uniform bool face = true;
uniform vec4 lit_at[8];
uniform vec4 lit_col[8];
uniform int lit_n = 0;
varying vec3 mote_at;
void vertex() {
	if (face) {
		MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
		MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
	}
	mote_at = MODEL_MATRIX[3].xyz;
}
void fragment() {
	vec4 c = albedo * COLOR * texture(tex, UV);
	vec3 add = vec3(0.0);
	float most = 0.0;
	for (int i = 0; i < lit_n; i++) {
		float k = 1.0 - smoothstep(0.0, lit_at[i].w, distance(mote_at.xy, lit_at[i].xy));
		k *= k * lit_col[i].a;
		add += lit_col[i].rgb * k;
		most = max(most, k);
	}
	ALBEDO = mix(c.rgb, c.rgb * 0.4 + add, clamp(most, 0.0, 1.0) * 0.85);
	ALPHA = clamp(c.a * (1.0 + 0.6 * most), 0.0, 1.0);
}
"""
static var _lit_shader: Shader = null


func _lit_mat(flat: StandardMaterial3D, pts: Array, face: bool) -> ShaderMaterial:
	if _lit_shader == null:
		_lit_shader = Shader.new()
		_lit_shader.code = LIT_MOTE
	var mat := ShaderMaterial.new()
	mat.shader = _lit_shader
	mat.set_shader_parameter("albedo", flat.albedo_color)
	if flat.albedo_texture != null:
		mat.set_shader_parameter("tex", flat.albedo_texture)
	mat.set_shader_parameter("face", face)
	var xf := peak.global_transform if peak.is_inside_tree() else Transform3D(Basis(), Peak.ORIGIN)
	var at := PackedVector4Array()
	var col := PackedVector4Array()
	for q in pts.slice(0, LIT_MAX):
		var w := xf * Vector3(float(q[0]), float(q[1]), 0.0)
		at.append(Vector4(w.x, w.y, w.z, maxf(0.1, float(q[2]))))
		var cc := Color(str(q[3])) if (q as Array).size() > 3 else Color("#FFF0C8")
		col.append(Vector4(cc.r, cc.g, cc.b, float(q[4]) if (q as Array).size() > 4 else 1.0))
	while at.size() < LIT_MAX:
		at.append(Vector4(0, 0, 0, 0.1))
		col.append(Vector4(0, 0, 0, 0))
	mat.set_shader_parameter("lit_at", at)
	mat.set_shader_parameter("lit_col", col)
	mat.set_shader_parameter("lit_n", mini(pts.size(), LIT_MAX))
	return mat


## The drawn effects an area asks for by name.
func _effect(a: Dictionary, e: Dictionary, root: Node3D) -> void:
	var r: Array = e.rect
	var w := float(r[2]) - float(r[0])
	var h := float(r[3]) - float(r[1])
	var mid := Vector3((float(r[0]) + float(r[2])) * 0.5, (float(r[1]) + float(r[3])) * 0.5, float(e.get("z", -0.4)))
	var kind := str(e.type)
	var density := float(e.get("density", 1.0))
	if kind == "waterfall":
		_fall_vis(a, e, root)
		return
	var cfg := {
		"mist": [Color("#DCEFF8"), 5.0, 0.25, Vector3(0.2, 0.5, 0), 4.0, 0.35],
		"drips": [Color("#BFD8E6"), 0.6, 0.05, Vector3(0, -6.0, 0), 1.6, 0.9],
		"spores": [peak.tone(a, "accent"), 0.7, 0.10, Vector3(0.15, 0.45, 0), 7.0, 0.8],
		"snow": [Color("#FFFFFF"), 0.8, 0.14, Vector3(-0.8, -1.6, 0), 6.0, 0.9],
		"steam": [Color("#F2F2F2"), 4.0, 0.12, Vector3(0, 2.2, 0), 2.5, 0.3],
		"embers": [Color("#FF8A2A"), 0.6, 0.10, Vector3(0.1, 1.4, 0), 3.5, 0.9],
		"dust": [Color("#F2E6C8"), 0.6, 0.07, Vector3(0.1, -0.1, 0), 8.0, 0.5],
		"rain": [Color("#C8D4E0"), 0.5, 0.40, Vector3(-3.0, -16.0, 0), 1.2, 0.7],
		"clouds": [Color("#FFFFFF"), 14.0, 0.012, Vector3(0.5, 0, 0), 30.0, 0.5],
		"leaves": [Color("#7E8F3E"), 1.0, 0.02, Vector3(0.15, -0.6, 0), 7.0, 0.92],  # (E3: tumblers, a few at a time)
		"feathers": [Color("#EEE8DC"), 1.0, 0.008, Vector3(0.1, -0.3, 0), 9.0, 0.92],
	}
	if not cfg.has(kind):
		return
	var c: Array = (cfg[kind] as Array).duplicate()
	if e.has("tone"):  # (an effect may name its colour: a hex, or one of the area's tones)
		var t := str(e.tone)
		c[0] = Color(t) if t.begins_with("#") else peak.tone(a, t)
	if e.has("vel"):  # (its own drift, m/s, in place of its kind's: the garden's lift haze rises straight up)
		c[3] = Vector3(float(e.vel[0]), float(e.vel[1]), 0.0)
	if e.has("life"):  # (and how long a mote lives, s: so a rising haze thins out over its column, not above it)
		c[4] = float(e.life)
	if e.has("speed"):  # (and how fast it drifts, as a share of its kind's own)
		c[3] = (c[3] as Vector3) * float(e.speed)
	if e.has("size"):  # (a mote's size, m)
		c[1] = float(e.size)
	if e.has("alpha"):  # (and how solid it is)
		c[5] = float(e.alpha)
	var p := _particles(c[0], float(c[1]), int(clampf(w * h * float(c[2]) * density, 4, 220)), float(c[4]))
	(p.material_override as StandardMaterial3D).albedo_color.a = float(c[5])
	# (round: small motes drawn as a soft round dot, not a hard square: the mushroom garden's pass, 11-26, where
	# the reviewer read its square motes as stray pixels. Big ones already take the soft puff.)
	if bool(e.get("round", false)) and (p.material_override as StandardMaterial3D).albedo_texture == null:
		(p.material_override as StandardMaterial3D).albedo_texture = _dot()
	if kind in ["mist", "steam", "clouds"]:
		# (the big soft ones are always a soft round puff, whatever size an area gives them: at a small size they took
		# no texture, or `round`'s solid dot, and read as flat grey coins with hard edges: note 190's frames)
		(p.material_override as StandardMaterial3D).albedo_texture = _puff()
	if kind == "rain" or kind == "drips":
		(p.mesh as QuadMesh).size = Vector2(0.03, 0.5 if kind == "rain" else 0.16)
	_fade_motes(p, float(c[1]) >= 2.0)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(w * 0.5, h * 0.5, Peak.HALF * 1.5)
	var vel: Vector3 = c[3]
	p.direction = vel.normalized() if vel.length() > 0.01 else Vector3.UP
	p.spread = 25.0 if kind in ["spores", "dust", "mist", "embers", "leaves", "feathers"] else 4.0
	p.initial_velocity_min = vel.length() * 0.6
	p.initial_velocity_max = vel.length() * 1.3
	p.gravity = Vector3.ZERO
	p.position = mid
	if e.has("z"):
		# a thin layer at its own depth (the wisps over La Nube: behind the climb, never in front)
		p.position.z = float(e.z)
		p.emission_box_extents.z = 0.12
	if TUMBLERS.has(kind):
		_tumble(p, kind, float(c[1]))
		(p.material_override as StandardMaterial3D).albedo_color.a = float(c[5])
		if float(e.get("orbit", 0.0)) != 0.0:
			# GOING ROUND AND UP (E3, a4.3: "small leaves going round and up in the lift's column"): each is pushed
			# round the column's upright middle (tangential, about the pull's own axis) and held in to it, its drift
			# carried by the pull, so the air holding it back never stops it rising. `orbit`: m/s2 round (- the other way).
			var o := float(e.orbit)
			p.gravity = vel.normalized() * maxf(0.05, vel.length() * 0.8) if vel.length() > 0.01 else Vector3(0, 0.05, 0)
			p.tangential_accel_min = o * 0.8
			p.tangential_accel_max = o * 1.2
			p.radial_accel_min = -absf(o) * 0.7
			p.radial_accel_max = -absf(o) * 0.5
			p.damping_min = absf(o) * 0.5
			p.damping_max = absf(o) * 0.7
	if e.has("lit_at") and not (e.lit_at as Array).is_empty():
		p.material_override = _lit_mat(p.material_override as StandardMaterial3D, e.lit_at, not TUMBLERS.has(kind))
	root.add_child(p)
	if e.has("while"):
		gated_fx.append([p, e])  # (it emits only while its mover is (or isn't) home: note 227's spores)
