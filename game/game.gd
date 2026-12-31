class_name Game
extends Node
## THE GAME: one machine's match. The same node runs offline, as the host, and as
## a client; only the HOST (or the offline machine) makes rule decisions.
##
## Who decides what:
## - The host owns the match: who's live, the clocks, the line, lock-ins (ordered
##   by arrival), who's out, and the results.
## - Each live climber is simulated by the machine its player sits at, and streams
##   its 16 piece poses at 30 Hz. Everyone else shows it as a solid puppet.
## - A freeze is decided by the host, posed by the owner, and broadcast as one pose
##   that every machine builds the same static body from: towers match everywhere.
## - Grabbing a rival on another machine: you ride their puppet at once, and your
##   pull is sent to their machine and applied to their real body (capped).
## - Chair hits are judged by the host and applied to the struck piece on its owner's machine.
##
## Offline, Godot's OfflineMultiplayerPeer makes us peer 1 and the authority, and
## every rpc() with call_local just runs here: one code path for both.

const Wire := preload("res://net/game_messages.gd")
var _match_started_ms := 0
var progress_profile := ""  # local only, never supplied by another peer
var _seen_matches := {}
var _turns_received := 0

const MatchEffectPreloader=preload("res://game/match_effect_preloader.gd")
var effect_load_token: String=""
var effect_load_pending: Dictionary={}
var effect_load_job: Node
var effect_load_wait:=0.0
var effect_load_report: Dictionary={}

signal announce(text: String, big: bool)
signal lock_effect(effect: String)
## Where the lock-in effect being fired bursts: the climber's centre, world metres
## (THE WORLD BURST, lucha_ui.play_lock_effect). INF when none is firing.
var lock_effect_at := Vector3.INF
## Available to presentation listeners during the synchronous lock-effect signals.
var effect_camera_subject: Climber
signal attached_lock_effect(effect: String, climber: Climber)
signal phase_changed(phase: String)
## THE VS CARD (docs/VS_CARD.md): a round is about to start. left / right: Arrays of {pid, name}.
signal versus(round_n: int, left: Array, right: Array)
signal match_over(results: Dictionary)
signal xp_achievement(title: String, amount: int, player: String)
signal climber_spawned(c: Climber)
signal host_left

const ChairScript := preload("res://game/arena_chair.gd")
const PartnerScript := preload("res://climber/practice_partner.gd")
var pinata_director: Node
var chair: ChairScript
var _chair_serial := 0
var _chair_sent: Array = []  # [state, transform, time] of the last chair pose sent (host)
var _chair_loose_at := -INF  # when this machine's copy of the chair was last let go of
var chair_debris: Node3D
var dev_network_npc: Node
var dev_npc_cid := -1
var partner: PartnerScript
var partner_last_lock := Vector2(INF, INF)
var partner_attempt := 0
var chair_generation := 0
var chair_spawn_top := Vector2.ZERO
var remote_chair_limbs := {}

const FartVoice := preload("res://audio/fart_voice.gd")
const ClimberScript := preload("res://climber/climber.gd")
const Drivers := preload("res://climber/drivers.gd")
const Layout := preload("res://climber/body_layout.gd")
const PRACTICE_PARTNER_MODEL := preload("res://models/practice_spiral_dog.glb")
const KNIGHT := preload("res://models/character_cufinalt.glb")  # the climber everyone wears (Parker 11-18: it replaces Defaultio)

const LOCK_MARGIN := 0.02  # metres above the line a lock-in must clear
## THE LOCK BUFFER (Parker 11-11: "make sure there is no delay that prevents you from
## locking in once you are over"): a Lock In pressed a moment before you cross stays
## wanted this long, and locks the first tick you're over.
const LOCK_BUFFER_S := 0.3
var _lock_want := {}  # climber id -> seconds the press is still wanted
const STREAM_HZ := 30.0
const CLOCK_HZ := 4.0
const CHAIR_FLIGHT_S := 1.5  # a thrown chair's copies stay hitless this long after it's let go
const FREEZE_TRIES := 3  # final-pose asks at time-up before a held-up claim is judged "in the air"
const TIME_UP_HZ := 10.0  # the time-up pass runs this often (it ran every physics tick)
const PAUSE_BETWEEN := 3.0  # seconds between turns / rounds (Dan, 0.3.147: was 1.6)
## THE LAST LOCK-IN LINGERS (Parker 11-22: "have the last person to lock in have the camera linger on
## them for one second longer before it starts the next round and snaps to the next camera angle"):
## through a pause a lock-in ended, the camera holds on that climber. The extra second he asked for
## (over the 1.6 s he was playing) is inside Dan's 3.0 s break of the same day: none is added on top.
const LOCK_LINGER_S := 0.0
const FREEZE_REPLY_S := 1.5  # how long the host waits for an owner's final pose
const RING_OUT_S := 3.0  # down on the plaza: back in the ring after this long (Parker 11-08)
const PULL_STALE_S := 0.25

var world: Node3D
var dress := true  # build the 3D knights and stage dressing
var stage: Stage
var settings := {}
var mode := {}
var roster: Array = []  # [{pid, name, tint, peer, slot}] slot = local Players slot (on the owning machine)
var alive := {}  # pid -> bool
var climbers := {}  # cid -> Climber
var live := {}  # pid -> cid of that player's live climber
var tower: Array = []  # frozen cids in freeze order
var line := 0.0
var _shown_line := 0.0  # Del Mar: the rope glides out to `line` after each lock
var _shown_line_v := 0.0  # ...on a spring: it picks up speed, slows, nudges past and settles
var clock := 0.0
var phase := "idle"  # idle | turn | round | between | over
var turn_order: Array = []
var turn_i := -1
var _round_reset_spawns: Dictionary={}
var _reset_used_at: Dictionary={}
var _reset_bursts: Dictionary={}
var round_n := 0
var round_players: Array = []
var _pairings: Array = []
var _pair_i := 0
var locked := {}  # scramble: pid -> true once locked this round
var best := {}  # pid -> best locked height
var results := {}
var xp_tracker = preload("res://game/match_xp.gd").new()
var _pending_drops := {}
var _xp_airborne := {}
var _xp_pending_ko := {}
var _xp_tick := 0.0
var _landing_trackers := {}
var _landing_seq := {}
var _landing_received := {}
var _landing_received_at := {}
var bot_drivers := {}  # pid -> driver (batteries, bots)
var practice := false
var peak: Peak = null  # the solo climb's mountain (stages/peak), built the first time it's played
var peak_on := false

var _cid_next := 1
var _spawn_n := 0
var _last_spawn_sides := {}  # pid -> actual side of their most recent spawn
var _between_t := 0.0
var _vs_t := 0.0  # host: the VS card is up; the round starts when this runs out
var _vs_pair: Array = []
var _vs_sides: Array = []
var _next_names := {}  # pid -> the made name the VS card showed (the spawn uses it)
var _last_lock_cid := -1  # the last climber to lock in (every machine), and when
var _last_lock_at := -INF
## The climber the camera stays on through this between-turns pause, or -1 (LOCK_LINGER_S).
var lock_linger_cid := -1
var _clock_t := 0.0
var _sync_enabled := false
var _phase_id := 0
var _clock_serial := 0
var _stream_t := 0.0
var _seq := 0
var _freeze_tries := {}  # cid -> how many times the host asked its owner for a final pose at time-up
var _time_up_t := 0.0
var _spam := {}  # sender -> message type -> [window start, count]
var _pending_freeze := {}  # cid -> {"t": float, "verdict_hint": String}
## THE GROW-IN (Parker 11-10): every spawn grows from nothing over Climber.GROW_S,
## pushing whatever is in the way. Batteries that pose climbers the instant they
## spawn turn it off.
static var grow_spawns := true
const LINE_SPRING := 5.0  # Del Mar's buoy glide: stiffness (1/s^2)...
const LINE_DAMP := 3.6  # ...and damping (1/s): a little under critical (4.47), one soft overshoot
var _puppet_buf := {}  # cid -> Array of [time, PackedFloat32Array]
var _last_seq := {}  # cid -> int
var _ring_out := {}  # cid -> seconds until the RING OUT respawn
var _partner_out := 0.0  # the practice partner's ring-out countdown
## DEL MAR'S SINKING (Parker 11-11): the host's clock on each climber gone in the water
## (cid -> seconds); out once it's under (Stage.submerged) or after SINK_MAX_S.
var _sinking := {}
const SINK_MAX_S := 3.5
var _partner_sink := -1.0
var _chair_wet := false  # the chair's splash, once a dunk
var _pulls := {}  # cid -> {piece: [Vector2, time]}
var _remote_grabs := {}  # "cid:limb" -> [target_cid, piece, last acknowledged stream tick]
var _round_fail_tops := {}  # pid -> top (scramble: who failed this round, how high)
var _fart_fuel := {}  # Seconds remaining, by player across respawns.
var _fart_down := {}
var _now := 0.0


func _ready() -> void:
	Net.mute_changed.connect(_on_local_mute)
	xp_tracker.achievement.connect(_on_xp_achievement)
	pinata_director = preload("res://game/pinata_director.gd").new()
	pinata_director.name = "PinataDirector"
	add_child(pinata_director)
	Players.device_changed.connect(func(slot: int) -> void:
		for c in climbers.values():
			var cl: Climber = c
			if cl.local_slot == slot and cl.state == Climber.State.LIVE and dress:
				cl.set_glyphs(Glyphs.limb_glyphs(slot)))
	multiplayer.peer_disconnected.connect(_on_peer_left)
	multiplayer.server_disconnected.connect(func(): host_left.emit())


func is_host() -> bool:
	return multiplayer.multiplayer_peer == null or multiplayer.is_server()


func me() -> int:
	return multiplayer.get_unique_id() if multiplayer.multiplayer_peer != null else 1


# ================================================================ setup

## Host / offline: start a match. roster entries: {pid, name, tint, peer, slot}.
## True when the match started (false: not enough players for the mode).
func host_start(p_settings: Dictionary, p_roster: Array) -> bool:
	if p_roster.size() < int(Modes.row(str(p_settings.get("mode", "scramble"))).min_players):
		announce.emit("Classic needs at least two players. Use Practice to climb alone.", false)
		return false
	if Net.online and multiplayer == Net.multiplayer:
		if not Net.is_host(): return false
		# The roster is verified against each guest's copy of the lobby. Deliver
		# any pending joins/leaves on the reliable channel before starting.
		Net._flush_members(true)
	var match_settings := p_settings.duplicate(true)
	match_settings.xp_match_id = Crypto.new().generate_random_bytes(16).hex_encode()
	# Use optional snapshot fields only when the whole lobby supports them.
	match_settings.state_sync = not Net.online or lobby_syncs(Net.members)
	match_settings.pinata_contacts = true
	match_settings.seed = randi()  # one seed per match: Del Mar's floaties drift the same everywhere
	var choice := str(match_settings.get("base", "random"))
	match_settings.resolved_base = Modes.STARTING_BASES.pick_random() if choice == "random" else choice
	_rpc_start.rpc(match_settings, p_roster)
	return true


## Whether every guest IN the lobby can read the state sync's extra fields. Only members count (12-17): a machine still
## connecting, or turned away, is in no roster, and one of those used to switch the sync off for the whole match.
static func lobby_syncs(members: Dictionary) -> bool:
	for peer in members:
		if int(peer) != 1 and not bool(members[peer].get("state_sync", false)):
			return false
	return true


## The solo climb's mountain built ahead of its start, a slice a frame (peak.gd setup), so the loading star
## keeps turning behind the star wipe. main.start_peak_wiped awaits this before host_start, which then finds
## it built. It is only handed to `peak` once whole, so nothing reads a half-built mountain.
func prebuild_peak(progress := Callable()) -> void:
	if peak != null:
		return
	var p := Peak.new()
	world.add_child(p)
	if progress.is_valid():p.build_progress.connect(progress)
	await p.setup(self, true)
	peak = p


@rpc("authority", "call_local", "reliable")
func _rpc_start(p_settings: Dictionary, p_roster: Array) -> void:
	if not is_host():
		var clean := Wire.game_settings(p_settings)
		var players := Wire.roster(p_roster, false)
		if clean.is_empty() or players.is_empty() or players.size() < Modes.row(clean.mode).min_players or _seen_matches.has(clean.xp_match_id):
			Net.record_rejection("match_start")
			return
		# (a match still going here is one whose result this machine refused: the host's next start or its waiting room ends
		# it. Refusing those too, this machine was stuck in it and held everybody up at the next load.)
		if Net.online and (phase == "loading" or players.size() != Net._climber_count()):
			Net.record_rejection("match_transition")
			return
		if Net.online and multiplayer == Net.multiplayer: Net.set_in_match(true)
		p_settings = clean
		p_roster = players
		_seen_matches[clean.xp_match_id] = true
		if _seen_matches.size() > 64: _seen_matches.erase(_seen_matches.keys()[0])
	progress_profile = preload("res://core/progress_vault.gd").instance().owner
	_match_started_ms = Time.get_ticks_msec()
	_turns_received = 0
	Net._apply_session_policy()
	_clear_arena_props()
	# A different host may start back at generation one. A match seed keeps
	# delayed snapshots from the previous match out of the new generation.
	chair_generation = 0
	_chair_serial = 0
	settings = p_settings
	_sync_enabled = settings.get("state_sync", false)
	_phase_id = 0
	_clock_serial = 0
	partner_last_lock = Vector2(INF, INF)
	partner_attempt = 0
	# Nothing of the last match carries over (the code review, 11-23: a Classic match's failed tops
	# picked the winner of a later solo Tower game).
	_round_fail_tops.clear()
	_sinking.clear()
	_lock_want.clear()
	_freeze_tries.clear()
	_spam.clear()
	mode = Modes.practice_row(str(settings.get("practice_mode", "scramble"))) if settings.get("mode") == "practice" else Modes.row(str(settings.get("mode", "scramble")))
	practice = bool(mode.get("practice", false))
	peak_on = str(mode.get("arena", "")) == "peak"
	if peak_on and peak == null:
		peak = Peak.new()
		world.add_child(peak)
		peak.setup(self)
	elif not peak_on and peak != null:
		peak.leave()
	_fart_fuel.clear()
	_fart_down.clear()
	roster = p_roster
	_filter_online_roster()
	_clear_climbers()
	alive.clear()
	best.clear()
	locked.clear()
	results.clear()
	xp_tracker.begin(roster,not practice and not peak_on and bot_drivers.is_empty())
	_pending_drops.clear()
	_xp_airborne.clear()
	_xp_pending_ko.clear()
	_xp_tick=0.0
	_landing_trackers.clear()
	_landing_seq.clear()
	_landing_received.clear()
	_landing_received_at.clear()
	for r in roster:
		alive[int(r.pid)] = true
		best[int(r.pid)] = 0.0
	if stage == null:
		stage = Stage.new(str(settings.get("stage", "dock")))
		stage.build(world, dress)
	stage.set_delmar(world, str(mode.get("arena", "")) == "delmar", int(settings.get("seed", 1)))
	stage.set_base(world, str(settings.get("resolved_base", settings.get("base", "barrel"))))
	stage.place_base()
	_shown_line = stage.first_line
	_shown_line_v = 0.0
	Climber.rope_x = stage.ring_half() if str(stage.row.get("dress", "")) == "plaza" and not peak_on else 0.0
	_ring_out.clear()
	if practice and bool(settings.get("practice_npc", false)) and multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		_spawn_partner()
	line = 1.0e9 if peak_on else stage.first_line  # (the Peak has no line and no lock-in)
	turn_order = roster.map(func(r): return int(r.pid))
	_pairings = Modes.round_robin(turn_order)
	_pair_i = 0
	round_players.clear()
	turn_i = -1
	round_n = 0
	_spawn_n = 0
	_last_spawn_sides.clear()
	phase = "loading"
	_between_t = 0.8
	_vs_t = 0.0
	_next_names.clear()
	phase_changed.emit(phase)
	effect_load_token=str(settings.get("xp_match_id",""))
	effect_load_pending.clear()
	effect_load_pending[me()]=true
	for row in roster: effect_load_pending[int(row.get("peer",1))]=true
	effect_load_wait=0.0
	if is_instance_valid(effect_load_job): effect_load_job.queue_free()
	effect_load_job=MatchEffectPreloader.new()
	add_child(effect_load_job)
	var token:=effect_load_token
	effect_load_job.completed.connect(func(report: Dictionary):
		if phase!="loading" or token!=effect_load_token:return
		effect_load_report=report
		_rpc_effects_ready.rpc_id(1,token,report.errors.is_empty()))
	effect_load_job.start(roster,dress)


@rpc("any_peer","call_local","reliable")
func _rpc_effects_ready(token: String,ok: bool) -> void:
	if token.length() > 64 or not _spam_ok("ready",8): return
	if not is_host() or phase!="loading" or token!=effect_load_token:return
	var peer:=multiplayer.get_remote_sender_id()
	if peer==0:peer=me()
	if not effect_load_pending.has(peer):return
	if not ok:
		_rpc_effects_failed.rpc(token)
		return
	effect_load_pending.erase(peer)
	_try_effects_ready()

func _try_effects_ready() -> void:
	if is_host() and phase=="loading" and effect_load_pending.is_empty():
		_rpc_effects_begin.rpc(effect_load_token)

@rpc("authority","call_local","reliable")
func _rpc_effects_begin(token: String) -> void:
	if phase!="loading" or token!=effect_load_token:return
	if is_instance_valid(effect_load_job) and is_instance_valid(effect_load_job.card):
		if effect_load_job.card.completing:return
		await effect_load_job.card.finish_load()
		if token!=effect_load_token:return
	# (the code review, 12-17: the card is freed before the phase is asked. A guest whose host had already moved on while
	# the card finished kept the full-screen loading card for the whole match.)
	if is_instance_valid(effect_load_job):effect_load_job.queue_free()
	effect_load_job=null
	if phase!="loading":return
	phase="between";_between_t=.8
	phase_changed.emit(phase)
	if peak == null or peak.get_script() != preload("res://stages/peak/rope_room.gd"):
		announce.emit(str(mode.name),true)

@rpc("authority","call_local","reliable")
func _rpc_effects_failed(token: String) -> void:
	if phase!="loading" or token!=effect_load_token:return
	phase="load_failed"
	if Net.online and not is_host() and multiplayer == Net.multiplayer: Net.set_in_match(false)
	if is_instance_valid(effect_load_job):
		effect_load_job.cancelled=true
		effect_load_job.fail()
	phase_changed.emit(phase)

func roster_entry(pid: int) -> Dictionary:
	for r in roster:
		if int(r.pid) == pid:
			return r
	return {}


# Apply this viewer's preferences only at display boundaries. Lobby data
# remains independent of the host's friend exemptions and custom word list.
func _filter_online_roster() -> void:
	if Net.online:
		for row in roster:
			if is_host():
				row.wire_name = str(row.name)
			row.name = Net.display_name(str(row.name), int(row.peer))


func player_name(pid: int) -> String:
	return str(roster_entry(pid).get("name", "?"))


# ================================================================ the host's rules

## Del Mar's drawn things once a frame, not once a physics tick (120 a second): the
## rope and its streamers, the buoy rocking, the mast, the ships and clouds.
func _process(delta: float) -> void:
	if stage != null and stage.delmar:
		stage.draw_delmar_line(_shown_line, _shown_line_v, delta)
		if stage.scenery != null:
			stage.scenery.tick(delta)


func _physics_process(delta: float) -> void:
	# A disconnected ENet peer can remain installed until the next frame.
	# There is no match or lobby state to replicate after end_match().
	if phase == "idle" and climbers.is_empty():
		return
	if phase in ["loading","load_failed"]:
		effect_load_wait+=delta/maxf(.001,Engine.time_scale)
		if phase=="loading" and is_host() and effect_load_wait>120.0:_rpc_effects_failed.rpc(effect_load_token)
		return
	if peak_on and peak != null:
		peak.tick(delta)
	if stage != null and stage.delmar:
		# THE BUOY'S GLIDE (Parker 11-10: "make the buoy have some acceleration or
		# deceleration"): a spring, a touch under-damped, so it eases off, slows into
		# place and settles with a small overshoot.
		_shown_line_v += ((line - _shown_line) * LINE_SPRING - _shown_line_v * LINE_DAMP) * delta
		_shown_line += _shown_line_v * delta
		stage.move_buoy(_shown_line)  # the collider; the rope, mast and scenery are drawn in _process
		if stage.floaties != null:
			stage.floaties.tick(delta)
			# Each machine bounces its own climbers (their physics runs here), and
			# tells the others so the floatie squashes there too.
			for c: Climber in climbers.values():
				if c.state == Climber.State.LIVE and c.owner_peer == me():
					var hit := stage.floaties.bounce(c)
					if hit >= 0:
						var com := c.centre_of_mass()
						_rpc_floatie.rpc(hit, Vector3(com.x, com.y, 0.0))
			if is_instance_valid(partner):
				var hit := stage.floaties.bounce(partner)
				if hit >= 0:
					var com := partner.centre_of_mass()
					_rpc_floatie.rpc(hit, Vector3(com.x, com.y, 0.0))
		# In the drink: each machine's own climbers go limp and sink (their physics runs here).
		for c: Climber in climbers.values():
			if c.state == Climber.State.LIVE and c.owner_peer == me() and not c.sinking and stage.in_sea(c):
				c.sink(Stage.WATER_Y)
	var real_delta := delta / Engine.time_scale
	_now += real_delta
	_tick_fart_meters(real_delta)
	_tick_owned(real_delta)
	_tick_puppets()
	_tick_chair(delta)
	_tick_match_xp(real_delta)
	if partner != null and stage.in_sea(partner):
		# The practice partner sinks like anyone, then comes back.
		if _partner_sink < 0.0:
			_partner_sink = 0.0
			partner.sink(Stage.WATER_Y)
			_sea_splash(stage.sea_entry_x(partner), 1.6)
		_partner_sink += real_delta
		if stage.submerged(partner) or _partner_sink > SINK_MAX_S or stage.out_of_bounds(partner.centre_of_mass()):
			_partner_sink = -1.0
			_spawn_partner()
	elif partner != null and stage.out_of_bounds(partner.centre_of_mass()):
		_spawn_partner()
	elif partner != null and stage.ring_out(partner):
		# The partner rings out too: back in the ring after RING_OUT_S.
		_partner_out = (_partner_out if _partner_out > 0.0 else RING_OUT_S) - real_delta
		if _partner_out <= 0.0:
			_partner_out = 0.0
			_spawn_partner()
	else:
		_partner_out = 0.0
	if not is_host():
		# Guests count the clock down between the host's packets (it stalled when they dropped).
		if phase in ["turn", "round"] and not practice:
			clock = maxf(0.0, clock - real_delta)
		return
	match phase:
		"lobby":
			_check_bounds()
		"between":
			if _vs_t > 0.0:
				_vs_t -= real_delta
				if _vs_t <= 0.0:
					_start_round(_vs_pair, _vs_sides)
			else:
				_between_t -= real_delta
				if _between_t <= 0.0:
					_next()
		"turn", "round":
			if not practice:
				clock -= real_delta
			_clock_t -= real_delta
			if _clock_t <= 0.0:
				_clock_t = 1.0 / CLOCK_HZ
				_send_clock()
			_check_bounds()
			if clock <= 0.0:
				_overtime += real_delta
				_time_up_t -= real_delta
				if _time_up_t <= 0.0:
					_time_up_t = 1.0 / TIME_UP_HZ
					_time_up()
			else:
				_overtime = 0.0
				_time_up_t = 0.0
			_tick_pending(real_delta)


func _next() -> void:
	var still := alive_pids()
	if _game_decided(still):
		_finish()
		return
	if stage.row.get("dress", "") == "plaza" and not peak_on:
		_rpc_spawn_chair.rpc(chair_generation + 1, _delmar_chair_spot() if stage.delmar else tower_peak(), Vector2i(randi_range(8, 10), randi_range(11, 13)), settings.seed)
	if mode.live == "turns":
		# Next player still in, in order.
		for k in turn_order.size():
			turn_i = (turn_i + 1) % turn_order.size()
			if turn_i == 0: xp_tracker.current_round += 1
			if alive.get(turn_order[turn_i], false):
				break
		var pid: int = turn_order[turn_i]
		_rpc_phase.rpc("turn", float(settings.get("timer", 60.0)), 1.0e9 if peak_on else (tower_top() if mode.line == "tower" else line), round_n, pid)
		_spawn(pid)
		if practice and bool(settings.get("practice_npc", false)):
			if not is_instance_valid(partner) or partner.state == Climber.State.FROZEN:
				_spawn_partner()
	else:
		var pair := _next_pair() if mode.get("round_robin", false) else still
		var sides := _classic_spawn_sides(pair) if mode.get("round_robin", false) and pair.size() >= 2 else []
		# (No card with nothing to show it: a test's bare Game starts its rounds at once.)
		if pair.size() >= 2 and not practice and not peak_on and not versus.get_connections().is_empty():
			# THE VS CARD first (Parker 11-22): the round starts as its halves fly off.
			_vs_pair = pair
			_vs_sides = sides
			_vs_t = VsCard.ROUND_STARTS_AT
			var left: Array = []
			var right: Array = []
			for i in pair.size():
				var pid: int = pair[i]
				var r := roster_entry(pid)
				var nm := str(r.get("wire_name", r.get("name", "?")))
				if bool(r.get("random", false)):
					nm = NameGen.make()  # (every round's climber is a new one: the spawn takes this name)
					_next_names[pid] = nm
				# Left of the card: who spawns on the left; with no sides, the first half of the list.
				var on_left: bool = int(sides[i]) < 0 if not sides.is_empty() else i < (pair.size() + 1) / 2
				(left if on_left else right).append({"pid": pid, "name": nm})
			_rpc_versus.rpc(round_n + 1, left, right)
			return
		_start_round(pair, sides)


func _start_round(pair: Array, sides: Array) -> void:
	_vs_t = 0.0
	# Nobody who has left since the card was shown is spawned.
	var kept: Array = []
	var kept_sides: Array = []
	for i in pair.size():
		if alive.get(int(pair[i]), false):
			kept.append(pair[i])
			if not sides.is_empty():
				kept_sides.append(sides[i])
	if kept.size() < mini(2, pair.size()):
		_next()
		return
	pair = kept
	sides = kept_sides
	round_n += 1
	xp_tracker.current_round=round_n
	locked.clear()
	_round_fail_tops.clear()
	_rpc_phase.rpc("round", float(settings.get("timer", 60.0)), line if round_n > 1 else stage.first_line, round_n, -1)
	_rpc_round_players.rpc(pair)
	for i in pair.size():
		_spawn(pair[i], sides[i] if not sides.is_empty() else 0)


@rpc("authority", "call_local", "reliable")
func _rpc_versus_cancel() -> void:
	versus.emit(-1, [], [])  # (round -1: take the card down)


@rpc("authority", "call_local", "reliable")
func _rpc_versus(p_round: int, left: Array, right: Array) -> void:
	if not is_host():
		if not _spam_ok("versus",6) or left.size()+right.size() > roster.size() or p_round < 0 or p_round > 100000: return
		for row in left + right:
			if not row is Dictionary or row.size() != 2 or not row.get("pid") is int or roster_entry(row.pid).is_empty(): return
			if not row.get("name") is String or row.name.length() > 160: return
	lock_linger_cid = -1  # the camera leaves the last lock-in for the card
	if Net.online:
		for row in left + right:
			row.name = Net.display_name(str(row.name), int(roster_entry(int(row.pid)).get("peer", 0)))
	versus.emit(p_round, left, right)


func round_matchup() -> String:
	if round_players.size() != 2:
		return ""
	return "%s vs %s" % [player_name(round_players[0]).split(" the ")[0], player_name(round_players[1]).split(" the ")[0]]


func _next_pair() -> Array:
	for attempt in _pairings.size():
		var pair: Array = _pairings[_pair_i]
		_pair_i = (_pair_i + 1) % _pairings.size()
		if alive.get(pair[0], false) and alive.get(pair[1], false):
			return pair
	return []


@rpc("authority", "call_local", "reliable")
func _rpc_round_players(players: Array) -> void:
	if not is_host():
		if phase != "round" or players.size() > roster.size() or not _spam_ok("round_players",8): return
		var seen := {}
		for pid in players:
			if not pid is int or seen.has(pid) or roster_entry(pid).is_empty(): return
			seen[pid] = true
	round_players = players.duplicate()
	# Frozen bodies remain in climbers/tower, but only this pair is active.
	live.clear()
	locked.clear()


func _game_decided(still: Array) -> bool:
	if practice:
		return false
	if roster.size() >= 2:
		return still.size() <= 1
	return still.is_empty()


@rpc("authority", "call_local", "reliable")
func _rpc_phase(p: String, p_clock: float, p_line: float, p_round: int, pid: int) -> void:
	if not is_host():
		if phase not in ["between","turn","round","loading"] or p not in ["turn","round","between"] or not _spam_ok("phase",12): return
		if not Wire.number(p_clock,0,180) or not Wire.number(p_line,-Wire.WORLD,Wire.WORLD) or not Wire.integer(p_round,0,100000): return
		if p == "turn" and roster_entry(pid).is_empty(): return
		if p != "between": _turns_received += 1
	_phase_id += 1
	phase = p
	clock = p_clock
	line = p_line
	round_n = p_round
	# A pause that a lock-in just ended (its freeze came first, on the same reliable channel)
	# keeps the camera on that climber (LOCK_LINGER_S).
	lock_linger_cid = _last_lock_cid if p == "between" and _now - _last_lock_at < 0.5 else -1
	phase_changed.emit(phase)
	if p == "turn":
		# (announced by _rpc_spawn, with the name the new climber gets.) Guests learn
		# whose turn it is here: only the host's _next() moved turn_i, so they read "?".
		if not is_host() and turn_order.has(pid):
			turn_i = turn_order.find(pid)
	elif p == "round":
		announce.emit("Round %d" % p_round, true)


func _send_clock() -> void:
	if _sync_enabled and multiplayer.get_peers().size() > 0:
		_clock_serial += 1
		var water := PackedFloat64Array()
		if stage.floaties != null:
			water = stage.floaties.drift_snapshot()
		# Congested connections can lose several consecutive datagrams, especially
		# just after a full lobby loads. Send one of the normal 4 Hz updates
		# reliably each second, with no extra packets or catch-up bursts.
		if _clock_serial % int(CLOCK_HZ) == 1:
			_rpc_clock_baseline.rpc(clock, line, settings.seed, _phase_id, _clock_serial, water)
		else:
			_rpc_clock.rpc(clock, line, settings.seed, _phase_id, _clock_serial, water)
	elif not _sync_enabled:
		_rpc_clock.rpc(clock, line)


@rpc("authority", "call_remote", "reliable")
func _rpc_clock_baseline(p_clock: float, p_line: float, match_seed: int, phase_id: int, serial: int, water: PackedFloat64Array) -> void:
	if _sync_enabled:
		_rpc_clock(p_clock,p_line,match_seed,phase_id,serial,water)


@rpc("authority", "call_local", "unreliable")
func _rpc_clock(p_clock: float, p_line: float, match_seed := -1, phase_id := -1, serial := -1, water := PackedFloat64Array()) -> void:
	if is_host() or phase not in ["turn", "round"]:
		return
	if not Wire.number(p_clock,-2,180) or not Wire.number(p_line,-Wire.WORLD,Wire.WORLD) or not _spam_ok("clock",24): return
	if _sync_enabled:
		if match_seed != settings.seed or phase_id != _phase_id or serial <= _clock_serial:
			return
		if not Wire.integer(serial,0,Wire.MAX_SERIAL): return
		if stage != null and stage.floaties != null:
			if not stage.floaties.valid_drift(water):
				Net.record_rejection("water")
				return
		elif not water.is_empty(): return
		_clock_serial = serial
		if stage != null and stage.floaties != null:
			stage.floaties.apply_drift(water)
	clock = p_clock
	line = maxf(line, p_line)


## Resolve on the host before broadcasting. Read body poses directly so a climber
## created earlier in this same physics tick already occupies its space.
const SPAWN_TRIES := 64
const SPAWN_MAX_RISE := 200.0  # m: no spawn is searched for higher than this above its spot


func _open_spawn(preferred: Vector2,ignored_id: int = -999999) -> Vector2:
	if stage.delmar:
		return preferred  # the pier's two spawns, 3 m apart (Stage.spawn_point)
	var scale_factor := Feel.get_k("body_scale")
	# Shoulder offset, an outward-folded upper arm, and its capsule radius.
	var half_width := (0.73 + Feel.get_k("shoulder_flare")) * scale_factor
	var height := 2.05 * scale_factor
	var edge := stage.ring_half() - half_width - 0.16
	var inside := stage.barrel_half + half_width + 0.16
	var blocked: Array[Rect2] = []
	var actors := climbers.values()
	if is_instance_valid(partner) and not partner.removed:
		actors.append(partner)
	for c: Climber in actors:
		if c.climber_id==ignored_id:continue
		var bounds := c.pose_bounds(c.pose())
		var buffer: Array = _puppet_buf.get(c.climber_id, [])
		if not buffer.is_empty():
			bounds = bounds.merge(c.pose_bounds(buffer.back()[1]))
		blocked.append(bounds.grow(0.16))
	var y := preferred.y
	# A bounded search (the code review, 11-23: a blocking box with a huge top, from a forged lock-in
	# pose, never let y move on and hung the host forever).
	for attempt in SPAWN_TRIES:
		var candidates := [clampf(preferred.x, -edge, edge), -edge, edge, -inside, inside]
		var spans: Array[Vector2] = []
		var next_y := INF
		for b in blocked:
			if b.end.y < y or b.position.y > y + height:
				continue
			var span := Vector2(b.position.x - half_width, b.end.x + half_width)
			spans.append(span)
			candidates.append(span.x - 0.001)
			candidates.append(span.y + 0.001)
			next_y = minf(next_y, b.end.y + 0.01)
		var distance := INF
		var best := 0.0
		for x: float in candidates:
			if absf(x) < inside or absf(x) > edge or absf(x - preferred.x) >= distance:
				continue
			var free := true
			for span in spans:
				if x >= span.x and x <= span.y:
					free = false
					break
			if free:
				best = x
				distance = absf(x - preferred.x)
		if is_finite(distance):
			return Vector2(best, y)
		# A completely packed floor can still accept a separated spawn above it.
		if not is_finite(next_y) or next_y <= y or next_y > preferred.y + SPAWN_MAX_RISE:
			break
		y = next_y
	return preferred


## Resolve both preferences together so a same-side history becomes a fair coin toss.
func _classic_spawn_sides(pair: Array) -> Array:
	var first := int(_last_spawn_sides.get(pair[0], 0))
	var second := int(_last_spawn_sides.get(pair[1], 0))
	var side: int
	if first != 0 and first != second:
		side = -first
	elif second != 0 and first == 0:
		side = second
	else:
		side = -1 if randf() < 0.5 else 1
	return [side, -side]


func _spawn(pid: int, preferred_side := 0) -> void:
	if phase == "lobby":
		_rpc_spawn.rpc(pid, pid, _open_spawn(stage.spawn_point(_spawn_side())), str(roster_entry(pid).get("wire_name", player_name(pid))))
		return
	var side := preferred_side
	if side == 0:
		if mode.get("round_robin", false) and _last_spawn_sides.has(pid):
			side = -int(_last_spawn_sides[pid])
		else:
			side = _spawn_side()
	if practice and stage.delmar and is_instance_valid(partner):
		side = 1  # The NPC uses the other pier spawn.
	var feet := peak.begin() if peak_on else _open_spawn(stage.spawn_point(side))
	var cid := _cid_next
	_cid_next += 1
	# A NEW NAME FOR EVERY CLIMBER (Parker 11-08): a player with a random name gets
	# a fresh one each time they climb; a typed name stays. Online players go by their
	# Steam name but are flagged random, so their climbers get made names too
	# (Parker 11-09). The host picks, so every machine shows the same.
	var r := roster_entry(pid)
	var nm := str(r.get("wire_name", r.get("name", "?")))
	if bool(r.get("random", false)) and _is_new_character(pid):
		nm = str(_next_names[pid]) if _next_names.has(pid) else NameGen.make()  # (the VS card's, if it showed one)
	_next_names.erase(pid)
	_rpc_spawn.rpc(pid, cid, feet, nm)


## A new character climbs (first spawn, or after the last one locked in and froze);
## a respawn after a fall is the same character, keeping the name.
func _is_new_character(pid: int) -> bool:
	if not live.has(pid) or not climbers.has(live[pid]):
		return true
	return (climbers[live[pid]] as Climber).state == Climber.State.FROZEN


func _spawn_side() -> int:
	var how := str(settings.get("spawn", "alternate"))
	_spawn_n += 1
	match how:
		"left":
			return -1
		"right":
			return 1
		"random":
			return 1 if randf() < 0.5 else -1
	return 1 if _spawn_n % 2 == 1 else -1


@rpc("authority", "call_local", "reliable")
func _rpc_spawn(pid: int, cid: int, feet: Vector2, nm: String) -> void:
	if not is_host():
		if phase not in ["turn","round","lobby"] or not _spam_ok("spawn",64): return
		if not feet.is_finite() or feet.abs().x > Wire.WORLD or feet.abs().y > Wire.WORLD or nm.length() > 160: return
		if phase == "lobby":
			if cid != pid: return
		elif not Wire.integer(cid,1,Wire.MAX_SERIAL) or climbers.has(cid): return
	xp_tracker.samples.erase(pid)
	_landing_trackers.erase(cid)
	_xp_airborne.erase(cid)
	_xp_pending_ko.erase(cid)
	var r := roster_entry(pid)
	if r.is_empty():
		return
	if not _round_reset_spawns.has(pid) or _round_reset_spawns[pid].round!=round_n or _is_new_character(pid):
		_round_reset_spawns[pid]={"round":round_n,"feet":feet}
	if dress and not _reset_bursts.has(pid):
		var burst=preload("res://game/reset_confetti.gd").new()
		world.add_child(burst);_reset_bursts[pid]=burst
	_last_spawn_sides[pid] = -1 if feet.x < 0.0 else 1
	if Net.online:
		if is_host():
			r.wire_name = nm
		nm = Net.display_name(nm, int(r.peer))
	r.name = nm  # banners, tags and results follow the climber now climbing
	if phase == "turn" and _is_new_character(pid) and not peak_on:
		announce.emit("%s's turn" % nm, true)
	if live.has(pid) and climbers.has(live[pid]):
		var old: Climber = climbers[live[pid]]
		if old.state != Climber.State.FROZEN:
			_drop_climber(live[pid])
	var c: Climber = ClimberScript.new()
	c.climber_id = cid
	c.player_id = pid
	c.owner_peer = int(r.peer)
	c.display_name = nm
	c.tint = r.tint if r.tint is Color else Color.WHITE
	add_child(c)
	var appearance: Dictionary = Wardrobe.clean(r.get("appearance", {}))
	c.build(feet, world, Wardrobe.model(appearance) if dress else null)
	if dress:
		for body in c.bodies.values():
			Wardrobe.apply(body, appearance)
	var voice := FartVoice.new()
	c.bodies["pelvis"].add_child(voice)
	c.froze.connect(func(_cl): voice.release())
	climbers[cid] = c
	live[pid] = cid
	if c.owner_peer == me():
		if bot_drivers.has(pid):
			c.driver = bot_drivers[pid]
		else:
			# THE DRIVER'S SLOT (the input law, 6): the roster's slot if this machine
			# has it, else this climber's place among the machine's own entries. A
			# climber this machine owns is never left without a driver.
			var ordinal := 0
			for other in roster:
				if int(other.peer) == me() and int(other.pid) < pid:
					ordinal += 1
			c.local_slot = Players.resolve_slot(int(r.get("slot", 0)), ordinal)
			c.driver = Drivers.LocalDriver.new(c.local_slot)
			Players.lock_pressed(c.local_slot)  # drop a Lock In pressed while sitting out
			if dress:
				c.set_glyphs(Glyphs.limb_glyphs(c.local_slot))
		c.exerted.connect(func(): _rpc_exertion.rpc(cid, Sound.SFX["strain"].pick_random()))
		c.knockout_changed.connect(func(active: bool): _rpc_knockout_visual.rpc(cid, active))
		c.knocked_out.connect(func(): _rpc_knockout.rpc(cid, Sound.SFX["knockout"].pick_random()))
		c.release_contact.connect(func(at: Vector3):
			_rpc_slap.rpc(cid, at, Sound.pick_grab(), randf_range(0.92, 1.08)))
		c.grab_made.connect(_on_grab_made)
		c.grip_anchor_changed.connect(_send_grip_anchor)
		c.grab_made.connect(func(_c: Climber, limb: int, other: Object):
			# THE BELL (Parker 11-10): a hand or foot sticking to the metal bell rings it.
			if other is Node and (other as Node).has_meta("bell_ring") and _bell_wait.get("%d:%d" % [cid, limb], 0) <= Time.get_ticks_msec():
				_bell_wait["%d:%d" % [cid, limb]] = Time.get_ticks_msec() + BELL_COOLDOWN_MS
				var end: RigidBody3D = c.bodies[c.limbs[limb].def.end]
				_rpc_bell.rpc(cid, end.global_position, Sound.SFX["church_bell"].pick_random()))
		c.grab_made.connect(func(_c: Climber, limb: int, other: Object):
			if other is Node and (other as Node).has_meta("donkey_voice") and _donkey_contact_ready("%d:%d" % [cid, limb]):
				if randf() < DONKEY_CHANCE:
					_rpc_donkey.rpc_id(1, cid, Sound.SFX["donkey"].pick_random()))
		c.grab_lost.connect(_on_grab_lost)
		c.push_load_requested.connect(func(source_id: int, limb: int, pressure: float):
			var source: Climber = climbers.get(source_id)
			if source != null and source.owner_peer != me():
				_rpc_push_load.rpc_id(source.owner_peer, source_id, cid, limb, pressure))
		c.rope_bounced.connect(func(at: Vector3, speed: float): _rpc_rope.rpc(cid, at, speed))
		c.limb_selected.connect(func(i: int, velocity: Vector3): _chair_selection_changed(c, i, velocity))
	else:
		c.driver = Drivers.NullDriver.new()
		c.make_puppet()
	if grow_spawns and not peak_on:
		c.grow_in()  # from nothing at the feet (glyphs and all), pushing what stands there aside
	if peak_on and c.owner_peer == me():
		peak.on_player(c, bool(settings.get("peak_fresh", false)))  # where the climb was left, pose and all
	climber_spawned.emit(c)


# A reset or freeze from the host can arrive before the owner's release.
# Remove both directions of each remote grip while its bodies still exist.
func _clear_network_grips(c: Climber) -> void:
	var cid := c.climber_id
	for other: Climber in climbers.values():
		for limb in other.remote_grip_targets.keys():
			if other == c or other.remote_grip_targets[limb] == c:
				other.set_remote_grip(limb, null, "")
		for limb in other.visual_grips.keys():
			var body = other.visual_grips[limb].body
			if other == c or not is_instance_valid(body) or Climber.climber_of(body) == c:
				other.visual_grips.erase(limb)
	for target_id in _pulls.keys():
		var target: Climber = climbers.get(target_id)
		var pulls: Dictionary = _pulls[target_id]
		for key: Vector2i in pulls.keys():
			if key.x == cid or target_id == cid:
				pulls.erase(key)
				if target != null:
					target.remote_pulls.erase(key)
		if target != null:
			target.remote_grabbed = pulls.size()
			if pulls.is_empty():
				target.remote_support = false
		if pulls.is_empty():
			_pulls.erase(target_id)


func _drop_climber(cid: int) -> void:
	_sinking.erase(cid)
	_lock_want.erase(cid)
	if not climbers.has(cid):
		return
	var c: Climber = climbers[cid]
	remote_chair_limbs.erase(cid)
	_clear_network_grips(c)
	climbers.erase(cid)
	_landing_trackers.erase(cid)
	# Anyone holding it lets go first: never leave a joint on a freed body.
	for o in climbers.values():
		var oc: Climber = o
		for i in oc.limbs.size():
			if oc.limbs[i].grab_climber == c:
				oc.release(i)
	_puppet_buf.erase(cid)
	_scratch_poses.erase(cid)
	_last_seq.erase(cid)
	_clock_off.erase(cid)
	_late.erase(cid)
	_clock_step.erase(cid)
	_extra.erase(cid)
	_pulls.erase(cid)
	_last_sent.erase(cid)
	_puppet_at.erase(cid)
	# Never leave the chair's grip joint on a freed hand.
	if chair != null and is_instance_valid(chair) and chair.holder == cid:
		chair.clear_grip()
	c.remove()


# ---------------------------------------------------------------- out of bounds

func _check_bounds() -> void:
	for pid in live.keys():  # (a copy: the sea verdict erases from live inside the loop)
		if not live.has(pid):
			continue
		var cid: int = live[pid]
		if not climbers.has(cid) or _pending_freeze.has(cid):
			continue
		var c: Climber = climbers[cid]
		if c.state == Climber.State.FROZEN:
			continue
		if peak_on:
			# The Peak has no out of bounds: a fall lands somewhere lower. Only a climber
			# that has left the world itself (a bug) is put back on its last firm hold.
			if peak.out_of_world(c.centre_of_mass()):
				peak.rescue()
			continue
		if _ring_out.has(cid):
			_ring_out[cid] = float(_ring_out[cid]) - get_physics_process_delta_time() / maxf(Engine.time_scale, 0.01)  # real seconds, as the partner's count
			if float(_ring_out[cid]) <= 0.0:
				_ring_out.erase(cid)
				_spawn(pid)
			continue
		if stage.in_sea(c) or _sinking.has(cid):
			# Del Mar: "your counted as Out if you fall off the tower into the water". In
			# goes the body with a splash; it's out once it has gone right under.
			if not _sinking.has(cid):
				_sinking[cid] = 0.0
				_rpc_note.rpc("%s fell in the sea!" % c.display_name)
				_rpc_sea_splash.rpc(stage.sea_entry_x(c), 1.6)  # bigger than Golemheim's 1: this camera sits far back
			_sinking[cid] = float(_sinking[cid]) + get_physics_process_delta_time() / maxf(Engine.time_scale, 0.01)
			if stage.submerged(c) or float(_sinking[cid]) > SINK_MAX_S or stage.out_of_bounds(c.centre_of_mass()):
				_sinking.erase(cid)
				# BACK ON THE DOCK (Parker 11-12: "If you fall in the water, you should respawn
				# back on the dock, instead of being out of the game"). It was out, before.
				_spawn(pid)
			continue
		if stage.ring_out(c):
			_ring_out[cid] = RING_OUT_S
			_rpc_note.rpc("RING OUT!")  # every machine: the banner and its sound
			continue
		if stage.out_of_bounds(c.centre_of_mass()):
			# To every machine (its banner carries the fall sound): Parker 11-08, "All
			# people should hear all noises". This runs on the host only.
			_rpc_note.rpc("%s fell off!" % c.display_name)
			_spawn(pid)


# ---------------------------------------------------------------- lock-ins

## Owners: Lock In pressed above the line. The host decides.
func _tick_fart_meters(seconds: float) -> void:
	for player in roster:
		if int(player.peer) != me():
			continue
		var pid := int(player.pid)
		var c: Climber = climbers.get(live.get(pid, -1))
		var can_play := c != null and c.state == Climber.State.LIVE and c.local_slot >= 0
		var slot := c.local_slot if can_play else int(player.get("slot", -1))
		var held := Players.fart_held(slot)
		var fuel: float = _fart_fuel.get(pid, FartVoice.CAPACITY)
		var pressed := held and not _fart_down.has(pid)
		if not held:
			if can_play and fuel > 0.0 and _fart_down.get(pid, -1) == c.climber_id:
				_rpc_fart.rpc(c.climber_id, 0, 1.0, 0.0)
			_fart_down.erase(pid)
			_fart_fuel[pid] = minf(FartVoice.CAPACITY, fuel + seconds * 0.5)
			continue
		if pressed:
			_fart_down[pid] = c.climber_id if can_play else -1
		if not can_play or fuel <= 0.0 or _fart_down[pid] != c.climber_id:
			continue
		if pressed:
			var voice: FartVoice = c.bodies["pelvis"].get_node("FartVoice")
			_rpc_fart.rpc(c.climber_id, voice.next_take(), randf_range(0.84, 1.18), fuel)
		_fart_fuel[pid] = 0.0 if fuel <= seconds + 0.000001 else fuel - seconds


## THE STREAM RATE (20-player lobbies, 11-10): every moving climber's owner streams
## its pose to everyone through the host. Up to four moving climbers stream at the
## full STREAM_HZ; past that the rate falls so the total stays the same (twenty in the
## waiting room stream at STREAM_MIN_HZ), and the puppets' buffer widens to match. A
## match has one or two live climbers, so play itself is always at the full rate.
const STREAM_MIN_HZ := 10.0
const STREAM_KEEPALIVE_S := 0.5
var _last_sent := {}  # cid -> [pose, time, on_support]: the last pose streamed
var _clock_off := {}  # cid -> (this clock - its owner's clock), smoothed (_owner_clock)
var _puppet_at := {}  # cid -> the newest sample's time once it has been applied in full


const PoseWire := preload("res://net/pose_wire.gd")
const GripWire := preload("res://net/grip_wire.gd")


static func _same_pose(a: PackedFloat32Array, b: PackedFloat32Array) -> bool:
	if a.size() != b.size():
		return false
	for i in a.size():
		if absf(a[i] - b[i]) > 0.001:
			return false
	return true

var _hz_frame := -1
var _hz := 0.0


func stream_hz() -> float:
	# Once a physics frame (the code review, 11-23: it walked every climber, the frozen tower
	# too, twice a tick).
	var frame := Engine.get_physics_frames()
	if frame != _hz_frame:
		_hz_frame = frame
		var moving := 0
		for c: Climber in climbers.values():
			if c.state != Climber.State.FROZEN:
				moving += 1
		_hz = clampf(STREAM_HZ * 4.0 / maxf(float(moving), 4.0), STREAM_MIN_HZ, STREAM_HZ)
	return _hz


func _tick_owned(real_delta: float) -> void:
	_stream_t -= real_delta
	var send := _stream_t <= 0.0
	if send:
		_stream_t += 1.0 / stream_hz()
		_seq += 1
	for cid in climbers.keys():
		var c: Climber = climbers[cid]
		if c.state != Climber.State.LIVE or c.owner_peer != me():
			continue
		if xp_tracker.eligible and phase in ["turn","round"]:
			if not _landing_trackers.has(cid):
				_landing_trackers[cid]=preload("res://game/landing_tracker.gd").new()
			if _landing_trackers[cid].observe(c,real_delta):
				_landing_seq[cid]=int(_landing_seq.get(cid,0))+1
				_rpc_stuck_landing.rpc_id(1,cid,int(_landing_seq[cid]))
		var can_lock: bool = c.knockout_left <= 0 and not c.sinking and (phase == "turn" or phase == "round") and not peak_on
		if c.driver != null and c.driver.lock_pressed() and can_lock:
			_lock_want[cid] = LOCK_BUFFER_S
		if _lock_want.has(cid):
			if not can_lock:
				_lock_want.erase(cid)
			elif live_gap(c) > LOCK_MARGIN:
				_lock_want.erase(cid)
				if is_host():
					_judge_lock(cid, c.pose(), c.welded_to_support())
					if climbers.get(cid) != c or c.state != Climber.State.LIVE:
						continue  # (locked in: stone now, nothing of it to stream)
				else:
					_rpc_lock_request.rpc_id(1, cid, c.pose(), c.welded_to_support())
			else:
				_lock_want[cid] = float(_lock_want[cid]) - real_delta
				if float(_lock_want[cid]) <= 0.0:
					_lock_want.erase(cid)
					announce.emit("Get above the line to lock in!", false)
		if send:
			_send_contact_loads(c)
		# (the grow-in plays on every machine by itself: nothing is streamed during it)
		if send and not c.growing() and multiplayer.multiplayer_peer != null and not (multiplayer.multiplayer_peer is OfflineMultiplayerPeer):
			# Still bodies send just two snapshots per second. Include all 16 pieces:
			# losing the last moving packet must not strand a limb until it moves again.
			var now_pose := c.pose()
			var on_support := c.touches_solid()
			var airborne := not c.is_attached()
			var last: Array = _last_sent.get(cid, [])
			var unchanged := not last.is_empty() and bool(last[2]) == on_support and bool(last[3]) == airborne and _same_pose(last[0], now_pose)
			if unchanged and _now - float(last[1]) < STREAM_KEEPALIVE_S:
				continue
			var flags := (1 if on_support else 0) | (2 if airborne else 0)
			var t_ms := int(_now * 1000.0)
			_last_sent[cid] = [now_pose, _now, on_support, airborne]
			_rpc_pose_q.rpc(cid, t_ms, PoseWire.pack(now_pose), flags)
	_refresh_remote_pulls()
	if send and chair != null and is_host() and multiplayer.get_peers().size() > 0:
		# STILL CHAIRS SEND LITTLE (the code review, 11-23: its pose went to every peer on every
		# stream tick, sitting in its bubble or not): unchanged, a keepalive twice a second.
		var state := [chair_generation, chair.holder, chair.limb, chair.hit_count, chair.in_bubble]
		var xf: Transform3D = chair.global_transform
		var same: bool = _chair_sent.size() == 3 and _chair_sent[0] == state and (_chair_sent[1] as Transform3D).is_equal_approx(xf)
		if not same or _now - float(_chair_sent[2]) >= STREAM_KEEPALIVE_S:
			_send_chair_transition(_chair_sent.is_empty() or _chair_sent[0] != state)
@rpc("any_peer", "call_remote", "reliable")
func _rpc_lock_request(cid: int, pose: PackedFloat32Array, welded: bool) -> void:
	if not _spam_ok("lock", 32) or phase not in ["turn","round"]: return
	if not is_host() or not climbers.has(cid):
		return
	if climbers[cid].owner_peer != multiplayer.get_remote_sender_id():
		return  # only a climber's own machine may lock it in
	# (the pose is looked at before the shape tests get it: one that isn't numbers never reaches the physics)
	_judge_lock(cid, pose, welded and _valid_lock_pose(pose, climbers[cid]) and _weld_possible(climbers[cid], pose))


## THE HOST CHECKS A WELD'S WORD (12-17): a guest's "I'm welded" used to be taken as it came, so a changed client could lock in
## from mid-air. A weld's hand or foot hangs at most a little off what it holds, so one of them must be within this of a
## support in the pose it sent. (The pose test alone is tighter: it misses a strained weld.)
const WELD_SLACK := 0.3  # m


func _weld_possible(c: Climber, pose: PackedFloat32Array) -> bool:
	return _pose_on_support(c, pose, WELD_SLACK, Climber.END_PIECES)


## Test the submitted pose against this match's permanent supports. A remote
## puppet's displayed transform lags its owner, and welded ends ignore collisions
## with their anchor, so neither puppet position nor contact-monitor lists suffice.
func _pose_on_support(c: Climber, pose: PackedFloat32Array, slack := 0.022, only: Array = []) -> bool:
	if stage == null or pose.size() != Layout.ORDER.size() * 3:
		return false
	var space := world.get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	query.collision_mask = Climber.LAYER_WORLD | Climber.LAYER_FROZEN
	query.margin = slack  # (by default: the solver's separation at resting and welded contacts)
	for i in Layout.ORDER.size():
		if not only.is_empty() and not Layout.ORDER[i] in only:
			continue
		var body: RigidBody3D = c.bodies[Layout.ORDER[i]]
		var col := body.get_child(0) as CollisionShape3D
		var k := i * 3
		var xf := Transform3D(Basis(Vector3.BACK, pose[k + 2]), Vector3(pose[k], pose[k + 1], 0))
		query.shape = col.shape
		query.transform = xf * col.transform
		for hit in space.intersect_shape(query):
			var other: CollisionObject3D = hit.collider
			if stage.bodies.has(other):
				return true
			if not other.has_meta("climber"):
				continue
			var support := Climber.climber_of(other)
			if support != null and climbers.get(support.climber_id) == support and tower.has(support.climber_id):
				return true
	return false


## A pose a machine sends to be frozen into the tower (the code review, 11-23: only its size and
## finiteness were checked, so a forged pose with a piece 1e20 m up froze into everyone's tower,
## sent the line there and hung the host's next spawn). It must be in the arena, a whole body
## (every piece near the pelvis), and, for a climber another machine runs, near where its stream
## last showed it.
const POSE_LIMIT := 500.0  # m from the origin
const POSE_BODY_SPAN := 3.0  # m: no piece further than this from the pelvis (body_scale 1)
const POSE_STREAM_SLACK := 2.5  # m: how far a sent pose may be from the last streamed one


func _valid_lock_pose(pose: PackedFloat32Array, c: Climber = null) -> bool:
	if pose.size() != Layout.ORDER.size() * 3:
		return false
	for value in pose:
		if not is_finite(value) or absf(value) > POSE_LIMIT:
			return false
	var k := Layout.ORDER.find("pelvis") * 3
	var pelvis := Vector2(pose[k], pose[k + 1])
	var span := POSE_BODY_SPAN * maxf(1.0, Feel.get_k("body_scale"))
	for i in range(0, pose.size(), 3):
		if Vector2(pose[i], pose[i + 1]).distance_to(pelvis) > span:
			return false
	if c != null and c.owner_peer != me():
		var buffer: Array = _puppet_buf.get(c.climber_id, [])
		if not buffer.is_empty():
			var last: PackedFloat32Array = buffer.back()[1]
			if last.size() == pose.size() and Vector2(last[k], last[k + 1]).distance_to(pelvis) > POSE_STREAM_SLACK:
				return false
	return true

## welded: the owner's word that a hand or foot is welded to the arena or the tower
## (Climber.welded_to_support), which counts as touching.
func _judge_lock(cid: int, pose: PackedFloat32Array, welded := false) -> void:
	var c: Climber = climbers.get(cid)
	if c == null or c.state == Climber.State.FROZEN or _pending_freeze.has(cid) or _sinking.has(cid):
		return  # (in the sea: nobody locks in from the water)
	if not (phase == "turn" or phase == "round") or not _valid_lock_pose(pose, c):
		return
	if pose_gap(c, pose) <= LOCK_MARGIN - _slack(c):
		if c.owner_peer != me():
			_rpc_note.rpc_id(c.owner_peer, "The line moved! Climb higher.")
		else:
			announce.emit("The line moved! Climb higher.", false)
		return
	_broadcast_freeze(cid, pose, "locked", welded)


@rpc("authority", "call_local", "reliable")
func _rpc_note(text: String) -> void:
	if text.length() > 400 or not _spam_ok("note",16): return
	announce.emit(Net.filtered_message(text) if Net.online else text, false)


# ---------------------------------------------------------------- time up and freezes

const OVERTIME_CAP_S := 8.0  # past the clock, how long an airborne climber may take to touch down
var _overtime := 0.0


func _time_up() -> void:
	clock = 0.0
	for pid in live.keys():
		var cid: int = live[pid]
		if not climbers.has(cid) or _pending_freeze.has(cid):
			continue
		var c: Climber = climbers[cid]
		if c.state == Climber.State.FROZEN:
			continue
		# On a support: the pose test, or a weld it can miss (a strained one hangs a
		# few centimetres off), or the owner's own word for a puppet.
		var held_up := (c.owner_peer == me() and c.welded_to_support()) or (c.state == Climber.State.PUPPET and c.puppet_on_support)
		if _overtime > OVERTIME_CAP_S * 2.0 or (not held_up and not _pose_on_support(c, c.pose())):
			if _overtime > OVERTIME_CAP_S:
				# Still in the air (hanging off the loose chair, spinning on a rope) long
				# after the clock: out, so the round can end. It waited for ever before.
				_rpc_note.rpc("%s ran out of time in the air!" % c.display_name)
				_broadcast_freeze(cid, c.pose(), "air")
			continue
		if c.owner_peer == me():
			_broadcast_freeze(cid, c.pose(), "time")
		elif int(_freeze_tries.get(cid, 0)) >= FREEZE_TRIES:
			# Its owner says it's held up, the host finds no support under its final pose (the
			# chair, a live rival), asked three times: out now (the code review, 11-23: it asked
			# every tick for up to 16 s, then said "in the air" anyway).
			_rpc_note.rpc("%s ran out of time in the air!" % c.display_name)
			_broadcast_freeze(cid, c.pose(), "air")
		else:
			_freeze_tries[cid] = int(_freeze_tries.get(cid, 0)) + 1
			_pending_freeze[cid] = {"t": FREEZE_REPLY_S}
			_rpc_freeze_now.rpc_id(c.owner_peer, cid)
	_finish_timeout_if_settled()


@rpc("authority", "call_remote", "reliable")
func _rpc_freeze_now(cid: int) -> void:
	if phase not in ["turn","round"] or not _spam_ok("request_pose",48): return
	var c: Climber = climbers.get(cid)
	if c == null or c.owner_peer != me():
		return
	var p := c.pose()
	_rpc_final_pose.rpc_id(1, cid, p, c.welded_to_support())


@rpc("any_peer", "call_remote", "reliable")
func _rpc_final_pose(cid: int, pose: PackedFloat32Array, welded := false) -> void:
	if not _spam_ok("final",16) or phase not in ["turn","round"] or not climbers.has(cid): return
	if not is_host() or not _pending_freeze.has(cid):
		return
	if climbers.has(cid) and climbers[cid].owner_peer != multiplayer.get_remote_sender_id():
		return
	if not _valid_lock_pose(pose, climbers.get(cid)):
		return
	_pending_freeze.erase(cid)
	_broadcast_freeze(cid, pose, "time", welded and climbers.has(cid) and _weld_possible(climbers[cid], pose))
	_finish_timeout_if_settled()


func _tick_pending(delta: float) -> void:
	for cid in _pending_freeze.keys():
		_pending_freeze[cid].t -= delta
		if _pending_freeze[cid].t <= 0.0:
			# The owner never answered: judge only a supported last-known pose.
			_pending_freeze.erase(cid)
			if climbers.has(cid):
				_broadcast_freeze(cid, climbers[cid].pose(), "time")
	_finish_timeout_if_settled()


## Timeout waits for every airborne player to touch solid stage/tower geometry.
func _finish_timeout_if_settled() -> void:
	if clock > 0.0 or not _pending_freeze.is_empty():
		return
	for cid in live.values():
		var c: Climber = climbers.get(cid)
		if c != null and c.state != Climber.State.FROZEN:
			return
	_end_of_play()


## Host: judge a freeze and tell everyone. verdict in: "locked" | "time" | "left".
func _broadcast_freeze(cid: int, pose: PackedFloat32Array, why: String, welded := false) -> void:
	var c: Climber = climbers.get(cid)
	if c == null:
		return
	var top := pose_measure(c, pose)
	# We can inspect a local weld directly. A network weld is a hint for
	# the host's end-piece tolerance, never proof of a valid support.
	var local := c.owner_peer == me()
	var grounded := (local and (welded or c.welded_to_support())) or _pose_on_support(c, pose) or (not local and welded and _pose_on_support(c, pose, 0.09, Climber.END_PIECES))
	if why == "sea" or why == "air":
		grounded = false  # in the water (Del Mar), or never came down after the clock: out, the body leaves
	if why == "time" and not grounded:
		return
	if why == "locked" and not grounded:
		var note := "Touch the stage or the stack to lock in!"
		if c.owner_peer == me():
			announce.emit(note, false)
		else:
			_rpc_note.rpc_id(c.owner_peer, note)
		return
	# Failed dock-side players leave instead of becoming reusable supports.
	if stage != null and stage.delmar and top <= stage.first_line:
		grounded = false
	var made := grounded and pose_gap(c, pose) > LOCK_MARGIN - _slack(c)
	var verdict := "made" if made else "out"
	if why == "left":
		verdict = "out"
	if practice:
		verdict = "made" if made else "short"
	var new_line := line
	if why == "locked" and mode.line == "raise":
		new_line = maxf(line, top + float(mode.get("line_gap", 0.0)))
	_rpc_freeze.rpc(cid, pose, verdict, why, top, new_line, grounded)
	# The host's rule follow-ups.
	var pid := c.player_id
	if verdict == "out":
		alive[pid] = false
		_round_fail_tops[pid] = top if grounded else 0.0
	if verdict == "made":
		xp_tracker.lock_in(pid,xp_tracker.current_round)
		locked[pid] = true
		best[pid] = maxf(float(best.get(pid, 0.0)), top)
	if mode.live == "turns":
		if why == "locked":
			_end_of_play()
	else:
		if why == "sea" or why == "air":
			# Out in the water: the round ends once everyone still in has locked in.
			var all_done := true
			for p in round_players:
				if alive.get(p, false) and not locked.has(p):
					all_done = false
			if all_done:
				_end_of_play()
		if why == "locked":
			locked[pid] = true
			var all_in := true
			for p in round_players:
				if alive.get(p, false) and not locked.has(p):
					all_in = false
			if all_in:
				_end_of_play()


@rpc("authority", "call_local", "reliable")
func _rpc_freeze(cid: int, pose: PackedFloat32Array, verdict: String, why: String, top: float, new_line: float, grounded: bool) -> void:
	if not is_host():
		if (phase not in ["turn","round","between"] and not (phase == "over" and why == "left")) or not _spam_ok("freeze",64) or tower.has(cid): return
		if verdict not in ["made","out"] or why not in ["locked","time","left","air","sea"]: return
		if not Wire.number(top,-Wire.WORLD,Wire.WORLD) or not Wire.number(new_line,-Wire.WORLD,Wire.WORLD) or not _valid_lock_pose(pose): return
	var c: Climber = climbers.get(cid)
	if c == null:
		return
	var who := c.display_name
	if why == "locked" and grounded:
		_last_lock_cid = cid
		_last_lock_at = _now
	if grounded:
		if c.state == Climber.State.FROZEN:
			c.state = Climber.State.LIVE  # re-pose a body its owner froze early
		_clear_network_grips(c)
		c.apply_pose(pose)
		c.freeze()
		_snap_static(c)
		_free_locked_overlaps(c)
		tower.append(cid)
		_puppet_buf.erase(cid)
		_scratch_poses.erase(cid)
		_puppet_at.erase(cid)
		_clock_off.erase(cid)
		_late.erase(cid)
		_clock_step.erase(cid)
		_extra.erase(cid)
		_last_seq.erase(cid)
		_last_sent.erase(cid)
		_landing_trackers.erase(cid)
		remote_chair_limbs.erase(cid)
	else:
		if why == "sea" and stage != null and stage.sea != null:
			# Del Mar: the splash was its going in; gone under, a last bubble.
			var at := Vector3(c.centre_of_mass().x, Stage.WATER_Y, 0.0)
			stage.sea.ripple(at, 0.6)
			Sound.play_at("bubble_pop", at, -6.0, world)
		live.erase(c.player_id)
		_drop_climber(cid)
	line = maxf(line, new_line)
	# Del Mar's measure is along the rope: say how far out past the pier's end.
	var shown := top - Stage.PIER_END if stage != null and stage.delmar else top
	match verdict:
		"made":
			var cosmetic: String = Wardrobe.clean(roster_entry(c.player_id).get("appearance", {})).effect
			if grounded and why == "locked":
				effect_camera_subject = c
			if cosmetic in Wardrobe.ATTACHED_EFFECTS:
				if grounded and not c.removed:
					if cosmetic=="condor":
						c.set_meta("condor_seed",hash([settings.get("xp_match_id",""),cid]))
					attached_lock_effect.emit(cosmetic,c)
					if cosmetic=="condor" and is_host() and xp_tracker.eligible:
						var bird := c.get_node_or_null("Condor")
						if bird:
							_pending_drops[cid]=_now+6.0
							bird.drop_released.connect(_watch_drop.bind(cid,xp_tracker.current_round),CONNECT_ONE_SHOT)
			else:
				if is_instance_valid(c) and not c.removed:
					var com := c.centre_of_mass()
					lock_effect_at = Vector3(com.x, com.y, 0.0)
				lock_effect.emit(cosmetic)
				lock_effect_at = Vector3.INF
			effect_camera_subject = null
			if stage != null and stage.delmar:
				announce.emit("%s locked in %.2f m out!" % [who, shown] if why == "locked" else "%s made it: %.2f m out" % [who, shown], false)
			else:
				announce.emit("%s locked in at %.2f m!" % [who, top] if why == "locked" else "%s made it: %.2f m" % [who, top], false)
		"out":
			announce.emit("%s is out!" % who if why != "left" else "%s left" % who, false)
		"short":
			announce.emit("%s froze at %.2f m" % [who, top], false)


## Recover locally simulated pieces from the newly static tower. Owners stream
## the corrected pose normally, so remote puppets are never moved independently.
func _free_locked_overlaps(locked: Climber) -> void:
	if not is_instance_valid(locked):
		return
	for actor: Climber in climbers.values():
		if actor == locked or actor.state != Climber.State.LIVE or actor.owner_peer != me():
			continue
		actor.free_from(locked)  # a nudge, then the whole climber out if still sunk (Climber.IMPALE_DEPTH)
	if is_instance_valid(partner) and partner != locked and partner.state == Climber.State.LIVE:
		partner.free_from(locked)

## Frozen pieces were static already; push their final transforms to the server.
func _snap_static(c: Climber) -> void:
	for b in c.bodies.values():
		Climber.sync_server(b)


func _end_of_play() -> void:
	if phase != "turn" and phase != "round":
		return
	# Freeze anyone still live whose round just ended without them (turns: none).
	if mode.live == "all" and clock > 0.0:
		pass
	_rpc_phase.rpc("between", 0.0, maxf(line, tower_top()) if mode.line == "tower" else line, round_n, -1)
	_between_t = PAUSE_BETWEEN + (LOCK_LINGER_S if lock_linger_cid >= 0 else 0.0)


func _watch_drop(drop: Node, cid: int, scoring_round: int) -> void:
	drop.settled.connect(_resolve_drop.bind(cid,scoring_round),CONNECT_ONE_SHOT)

func _resolve_drop(body: Node, cid: int, scoring_round: int) -> void:
	if not is_host() or not _pending_drops.has(cid) or phase not in ["round","turn","between"]: return
	_pending_drops.erase(cid)
	var hit := body.get_meta("climber",null) as Climber if body.has_meta("climber") else null
	if not is_instance_valid(hit) or hit.removed or hit.climber_id==cid: return
	if climbers.get(hit.climber_id)!=hit or hit.bodies.get("head")!=body: return
	xp_tracker.condor_hit(hit.player_id,scoring_round)

func _finish() -> void:
	# A final bird releases just after the normal three-second pause.
	if phase=="between":
		for cid in _pending_drops:
			if climbers.has(cid) and _now < float(_pending_drops[cid]):
				_between_t=.05
				return
	var still := alive_pids()
	var winner := -1
	if still.size() == 1:
		winner = still[0]
	elif still.is_empty() and not _round_fail_tops.is_empty():
		var top := -INF
		for pid in _round_fail_tops:
			if _round_fail_tops[pid] > top:
				top = _round_fail_tops[pid]
				winner = pid
	var res := {"winner": winner, "best": best.duplicate(), "tower": tower.size(), "top": tower_top()}
	res.xp = xp_tracker.payouts(winner)
	res.xp_match_id = str(settings.get("xp_match_id",""))
	_rpc_over.rpc(res)


@rpc("authority", "call_local", "reliable")
func _rpc_over(res: Dictionary) -> void:
	if phase == "over": return
	if not is_host():
		# ("loading" too: somebody leaving can decide a match this machine is still loading)
		if phase not in ["loading","between","turn","round"] or not _spam_ok("result",4): return
		# (real time: the game's own clock loses what a frozen window or a long frame takes, and an honest result failed)
		res = Wire.result(res, roster, settings.get("xp_match_id",""), maxf(30.0,(Time.get_ticks_msec()-_match_started_ms)*0.001+10.0), maxi(1,_turns_received))
		if res.is_empty():
			Net.record_rejection("invalid_result")
			return
	phase = "over"
	results = res
	phase_changed.emit(phase)
	var w := int(res.get("winner", -1))
	announce.emit(("%s tops their pals!" % player_name(w)) if w >= 0 else "Game over", true)
	match_over.emit(res)


func alive_pids() -> Array:
	var out: Array = []
	for r in roster:
		if alive.get(int(r.pid), false):
			out.append(int(r.pid))
	return out


var _top_key: Array = []
var _top := 0.0


func tower_top() -> float:
	# Kept until the tower changes (the code review, 11-23: main asked for it every frame between
	# turns, every frozen piece measured each time). A frozen tower doesn't move; a removal or a
	# new piece changes the list or the climbers.
	var key := [tower.size(), climbers.size(), stage, tower.back() if not tower.is_empty() else -1]
	if key == _top_key:
		return _top
	var top := stage.first_line if stage != null else 0.0  # the first line until the tower passes it
	for cid in tower:
		if climbers.has(cid):
			top = maxf(top, measure(climbers[cid]))
	_top_key = key
	_top = top
	return top


## THE LINE YOU CAN SEE (Parker 11-11): what a lock-in must clear. Del Mar's rope glides
## out to `line` on its spring after each lock (Parker asked for the glide); while it
## glides, a lock is judged by the rope as drawn, never by where it's heading. (The
## plaza's bar shows the line itself: it snaps.)
func lock_line() -> float:
	if stage != null and stage.delmar:
		return minf(line, _shown_line)
	return line


## THE LINE WHERE IT HANGS (Parker 11-23: "the line should not be camera dependant, I just wanted
## the line moved to be more in line with where it looked like it should be based on the camera, but
## it should not actually be dependant on the camera. Originally it was just not close"). Since 11-11
## a lock-in was judged by what THIS machine's camera showed (the string carried onto the play plane
## along its sight lines), so two machines could judge one pose differently and the host judged a
## guest by the host's own camera. Now the line a lock-in must clear is the drawn line's own shape on
## the play plane, the same on every machine: the plaza's flag string at the line with its sag
## (lowest at the middle), Del Mar's rope through its eyes with its sag. No camera, no glide.
var view_from := Vector3.INF  # (no longer read: kept for old tests)
var shown_bar_y := NAN  # (no longer read)
var shown_bar_z := 0.0  # (no longer read)
var shown_bar_sag := 0.0  # the plaza: the flag string's sag at its middle (main sets it; 0 with no flags)
var judge_by_view := false  # (no longer read)
## A climber owned by another machine: the host judges the pose its owner sent, by the same
## arithmetic, so this only covers float rounding over the wire.
const REMOTE_SLACK := 0.01


func _slack(c: Climber) -> float:
	return REMOTE_SLACK if c.owner_peer != me() else 0.0


func live_gap(c: Climber) -> float:
	return lock_gap(c.reach_points(stage.line_dir()) if stage != null else c.reach_points(Vector2(0, 1)))


func pose_gap(c: Climber, pose: PackedFloat32Array) -> float:
	return lock_gap(c.pose_reach_points(pose, stage.line_dir()) if stage != null else c.pose_reach_points(pose, Vector2(0, 1)))


## How far the furthest of `points` (z = 0) is past the line (> 0: over).
func lock_gap(points: Array) -> float:
	var delmar := stage != null and stage.delmar
	var best := -INF
	if delmar:
		var rope := _rope_line()
		var world_front := -INF
		for p: Vector2 in points:
			best = maxf(best, p.x + p.y - _seen_w(rope, p.x - p.y))
			world_front = maxf(world_front, p.x + p.y - stage.first_line)
		# The launch dock is never a tower-building area.
		best = minf(best, world_front)
	else:
		for p: Vector2 in points:
			best = maxf(best, p.y - bar_y(p.x))
	return best


## The plaza: the line's height over x, the flag string's sag in it (none past its poles).
func bar_y(x: float) -> float:
	var f := clampf((x + LuchaUI.LINE_HALF_W) / (2.0 * LuchaUI.LINE_HALF_W), 0.0, 1.0)
	return lock_line() - shown_bar_sag * 4.0 * f * (1.0 - f)


## Del Mar: the rope as it hangs (its eyes, its sag) laid on the plane: points as
## (u, w) = (x - y, x + y), along the line and across it, in order of u.
var _rope_line_height := NAN
var _rope_line_points := PackedVector2Array()


func _rope_line() -> PackedVector2Array:
	# Both eyes and the sag depend only on this height and Stage constants.
	var height := lock_line()
	if height == _rope_line_height:
		return _rope_line_points
	var ends: Array = stage.rope_ends(height)
	var a: Vector3 = ends[0]
	var b: Vector3 = ends[1]
	var sag := Stage.ROPE_SAG * (b - a).length()
	var out := PackedVector2Array()
	for i in Stage.ROPE_POINTS + 1:
		var s := float(i) / Stage.ROPE_POINTS
		var q := a + (b - a) * s
		q.y -= sag * 4.0 * s * (1.0 - s)
		out.append(Vector2(q.x - q.y, q.x + q.y))
	if out[0].x > out[out.size() - 1].x:
		out.reverse()
	_rope_line_height = height
	_rope_line_points = out
	return out


## The rope's w at u (past its ends, its end stretches on straight).
func _seen_w(seen: PackedVector2Array, u: float) -> float:
	var n := seen.size()
	var i := 0
	while i < n - 2 and seen[i + 1].x < u:
		i += 1
	var p := seen[i]
	var q := seen[i + 1]
	var f := (u - p.x) / (q.x - p.x) if absf(q.x - p.x) > 0.0001 else 0.0
	return p.y + (q.y - p.y) * f


## How far a climber gets toward the line: its top (the plaza), or its reach along the
## 45 degree rope's normal, x + y (Del Mar). A pose's too, as the host judges it.
func measure(c: Climber) -> float:
	return c.reach(stage.line_dir()) if stage != null else c.top_height()


func pose_measure(c: Climber, pose: PackedFloat32Array) -> float:
	return c.pose_reach(pose, stage.line_dir()) if stage != null else c.pose_top(pose)


## Del Mar: where the chair floats, to the right of the tower's furthest point ("The
## Chair bubble will float to the right of the right most point").
func _delmar_chair_spot() -> Vector2:
	var d := stage.line_dir()
	var best := Vector2(Stage.PIER_END, Stage.DECK_Y + stage.barrel_top)
	var best_r := -INF
	for cid in tower:
		var climber: Climber = climbers.get(cid)
		if climber == null:
			continue
		for piece in climber.bodies:
			var p := Climber.pos2(climber.bodies[piece])
			if p.dot(d) > best_r:
				best_r = p.dot(d)
				best = p
	return Vector2(maxf(best.x, line - best.y) + 1.6, best.y - ChairScript.PICKUP_HEIGHT + 0.4)


## The climber the camera stays on between turns (the last to lock in), or null.
func lock_linger_climber() -> Climber:
	if phase != "between" or lock_linger_cid < 0 or not climbers.has(lock_linger_cid):
		return null
	var c: Climber = climbers[lock_linger_cid]
	return c if is_instance_valid(c) and not c.removed else null


func live_climbers() -> Array:
	var out: Array = []
	for pid in live:
		var cid: int = live[pid]
		if climbers.has(cid) and climbers[cid].state != Climber.State.FROZEN:
			out.append(climbers[cid])
	if is_instance_valid(partner) and partner.state == Climber.State.LIVE and not partner.removed:
		out.append(partner)
	if climbers.has(dev_npc_cid): out.append(climbers[dev_npc_cid])
	return out


# ================================================================ the stream and puppets

@rpc("any_peer", "call_remote", "unreliable")
func _rpc_pose(cid: int, seq: int, pose: PackedFloat32Array, on_support: bool, airborne: bool = false) -> void:
	if not _stream_ok("pose") or not Wire.integer(seq,0,Wire.MAX_SERIAL): return
	# (the old full-float pose: kept for tests; the stream sends _rpc_pose_q)
	_take_pose(cid, seq, pose, on_support, airborne, -1)


## THE POSE ON THE WIRE (the code review, 11-23): 100 bytes, not 200 (net/pose_wire.gd), stamped
## with the owner's own clock, so puppets play back evenly however the packets arrive.
@rpc("any_peer", "call_remote", "unreliable")
func _rpc_pose_q(cid: int, t_ms: int, data: PackedByteArray, flags: int) -> void:
	if not _stream_ok("pose") or not Wire.integer(t_ms,0,Wire.MAX_SERIAL) or flags < 0 or flags > 3 or data.size() != PoseWire.SIZE: return
	var actor: Climber = climbers.get(cid)
	if actor == null or actor.state != Climber.State.PUPPET or actor.owner_peer != multiplayer.get_remote_sender_id():
		Net.record_rejection("pose_owner")
		return
	var pose := PoseWire.unpack(data)
	if pose.is_empty():
		return
	_take_pose(cid, t_ms, pose, flags & 1 != 0, flags & 2 != 0, t_ms)


## Older peers send flags only when idle.
@rpc("any_peer", "call_remote", "unreliable")
func _rpc_still(cid: int, t_ms: int, flags: int) -> void:
	if not _stream_ok("pose") or not Wire.integer(t_ms,0,Wire.MAX_SERIAL) or flags < 0 or flags > 3: return
	var c: Climber = climbers.get(cid)
	if c == null or c.state != Climber.State.PUPPET or c.owner_peer != multiplayer.get_remote_sender_id():
		return
	if _sync_enabled or t_ms <= int(_last_seq.get(cid, -1)):
		return
	_last_seq[cid] = t_ms
	c.puppet_on_support = flags & 1 != 0
	_xp_airborne[cid] = flags & 2 != 0
	_owner_clock(cid, t_ms)


## The owner's clock against this one: the smallest (local - owner) seen lately, so the network's
## delay is taken out and the samples land as evenly as they were sent.
func _owner_clock(cid: int, t_ms: int) -> float:
	var off := _now - float(t_ms) / 1000.0
	var est: float = _clock_off.get(cid, INF)
	if off < est:
		est = off  # a quicker packet: the true offset is at most this
	else:
		est = minf(off, est + 0.002)  # drift up slowly (clocks drift; a slow patch passes)
	# THE OWNER'S CLOCK STEPPED BACK (the code review, 12-30): a frame longer than a tenth of a second loses the rest of its time
	# from the owner's clock for good. At 2 ms a packet the estimate took many seconds to find that, and his climber jumped
	# from packet to packet all the while. Every packet late by this much, over a fifth of a second (not one burst after a
	# stall, which lands all at once), is the clock and not the line.
	if off - est > CLOCK_STEP_S:
		var run: Array = _clock_step.get(cid, [_now, 0, INF])  # [since, packets, the quickest of them]
		run[1] = int(run[1]) + 1
		run[2] = minf(float(run[2]), off)
		_clock_step[cid] = run
		if int(run[1]) >= CLOCK_STEP_PACKETS and _now - float(run[0]) >= 0.2:
			est = float(run[2])
			_late.erase(cid)
			_clock_step.erase(cid)
	else:
		_clock_step.erase(cid)
	_clock_off[cid] = est
	# How late this one came against the quickest: the worst lately, fading by half in about two seconds.
	_late[cid] = maxf(off - est, float(_late.get(cid, 0.0)) * 0.988)
	return float(t_ms) / 1000.0 + est


## THE BUFFER FITS THE LINE (12-24, the shipping pass): on a good connection a remote climber plays back "puppet_delay"
## behind, as it always did. When its packets come unevenly (wifi, a busy relay) that ran dry and the climber froze and
## jumped; now the buffer grows by what the packets are late, up to PUPPET_EXTRA_MAX, and shrinks back when the line
## clears. It changes slowly, so he only ever moves a few hundredths faster or slower for it.
const PUPPET_EXTRA_MAX := 0.15
const CLOCK_STEP_S := 0.12
const CLOCK_STEP_PACKETS := 6
var _clock_step := {}  # cid -> a run of packets all late by more than CLOCK_STEP_S (_owner_clock)
var _late := {}  # cid -> seconds its packets have come late
var _extra := {}  # cid -> seconds of buffer added for it now


func puppet_delay_of(cid: int) -> float:
	return maxf(Feel.get_k("puppet_delay"), 1.25 / stream_hz()) + float(_extra.get(cid, 0.0))


func _tick_extra(cid: int, dt: float) -> void:
	var base := maxf(Feel.get_k("puppet_delay"), 1.25 / stream_hz())
	var want := clampf(1.25 / stream_hz() + float(_late.get(cid, 0.0)) - base, 0.0, PUPPET_EXTRA_MAX)
	var now := float(_extra.get(cid, 0.0))
	if want != now:
		_extra[cid] = move_toward(now, want, dt * (0.25 if want > now else 0.06))


## seq: the owner's clock in ms (_rpc_pose_q), or a plain counter (the old _rpc_pose, t_ms < 0:
## stamped on arrival).
func _take_pose(cid: int, seq: int, pose: PackedFloat32Array, on_support: bool, airborne: bool, t_ms: int) -> void:
	var c: Climber = climbers.get(cid)
	if c == null or c.state != Climber.State.PUPPET:
		return
	if c.owner_peer != multiplayer.get_remote_sender_id():
		return  # only the owner streams a climber
	_store_pose(cid,seq,pose,on_support,airborne,t_ms)

func _store_pose(cid: int,seq: int,pose: PackedFloat32Array,on_support: bool,airborne: bool,t_ms: int) -> void:
	var c: Climber=climbers.get(cid)
	if c==null or c.state!=Climber.State.PUPPET:return
	if c.growing():
		return  # still growing in: a pose in flight is the fallen body's (a respawn keeps its id)
	if seq <= int(_last_seq.get(cid, -1)) or not _valid_lock_pose(pose):
		return  # stale or duplicate: unreliable lanes arrive out of order
	c.puppet_on_support = on_support
	_xp_airborne[cid] = airborne
	_last_seq[cid] = seq
	var at := _owner_clock(cid, t_ms) if t_ms >= 0 else _now
	if not _puppet_buf.has(cid):
		_puppet_buf[cid] = []
	var buf: Array = _puppet_buf[cid]
	# The same pose again (a pause, an older keepalive): nothing new to play (the code review,
	# 11-23: identical samples kept idle puppets re-posed every tick).
	if not buf.is_empty():
		if _same_pose(buf.back()[1], pose):
			return
		# Preserve the idle interval instead of stretching the first motion over it.
		# A clock correction may also map two samples onto the same local tick.
		var step := 1.0 / stream_hz()
		at = maxf(at, float(buf.back()[0]) + 0.000001)
		if at - float(buf.back()[0]) > 3.0 * step:
			buf.append([at - step, buf.back()[1]])
	buf.append([at, pose])
	while buf.size() > 12:
		buf.pop_front()


## Puppets play back the stream Feel "puppet_delay" seconds behind, interpolated.
func _tick_puppets() -> void:
	if _puppet_buf.is_empty():
		return
	var dt := get_physics_process_delta_time()
	for cid in _puppet_buf.keys():
		var c: Climber = climbers.get(cid)
		if c == null or c.state != Climber.State.PUPPET or c.growing():
			continue  # a growing puppet grows here on its own clock
		var buf: Array = _puppet_buf[cid]
		if buf.is_empty():
			continue
		_tick_extra(cid, dt)
		var t := _now - puppet_delay_of(cid)  # (never less than a sample and a bit)
		var at_newest := t >= float(buf[-1][0])
		if at_newest and float(_puppet_at.get(cid, -1.0)) == float(buf[-1][0]):
			continue  # Idle puppet: no need to search the interpolation history.
		# Keep the last crossed interval even if a slow frame passed its end.
		# A teleport still needs to release grips and reset interpolation in that case.
		var jumped := false
		while buf.size() > 2 and float(buf[1][0]) < t:
			jumped = jumped or _pose_jump(buf[0][1], buf[1][1])
			buf.pop_front()
		var a: Array = buf[0]
		var b: Array = buf[1] if buf.size() > 1 else a
		var span := float(b[0]) - float(a[0])
		var f := 0.0 if span <= 0.0 else clampf((t - float(a[0])) / span, 0.0, 1.0)
		# A JUMP IS A JUMP (the code review, 11-23): a big correction by its owner (a respawn, a shove
		# out of a frozen climber) was blended over one sample, sweeping the kinematic puppet through
		# everything at 90 m/s and flinging whoever held it. Over PUPPET_JUMP_M it is placed outright
		# and anything this machine runs lets go of it.
		var pa: PackedFloat32Array = a[1]
		var pb: PackedFloat32Array = b[1]
		if f > 0.0 and _pose_jump(pa, pb):
			jumped = true
			f = 1.0
			buf.pop_front()
		if jumped:
			_let_go_of(c)
		c.apply_pose(_lerp_pose(pa, pb, f, _scratch(cid)))
		if jumped:
			for body: RigidBody3D in c.bodies.values():
				body.reset_physics_interpolation()
				Climber.sync_server(body)
		if at_newest:
			_puppet_at[cid] = float(buf[-1][0])
		else:
			_puppet_at.erase(cid)


func _pose_jump(a: PackedFloat32Array, b: PackedFloat32Array) -> bool:
	var k := _pelvis_i * 3
	return Vector2(b[k] - a[k], b[k + 1] - a[k + 1]).length_squared() > PUPPET_JUMP_M * PUPPET_JUMP_M


const PUPPET_JUMP_M := 0.6
var _pelvis_i: int = Layout.ORDER.find("pelvis")
var _scratch_poses := {}  # cid -> the array each blended pose is written into (no copy a tick)


func _scratch(cid: int) -> PackedFloat32Array:
	if not _scratch_poses.has(cid):
		var p := PackedFloat32Array()
		p.resize(Layout.ORDER.size() * 3)
		_scratch_poses[cid] = p
	return _scratch_poses[cid]


## Every climber this machine runs lets go of `c`'s pieces.
func _let_go_of(c: Climber) -> void:
	for other: Climber in climbers.values():
		if other == c or other.state != Climber.State.LIVE or other.owner_peer != me():
			continue
		for i in other.limbs.size():
			if Climber.climber_of(other.limbs[i].grab_other) == c:
				other.release(i)


static func _lerp_pose(a: PackedFloat32Array, b: PackedFloat32Array, f: float, into := PackedFloat32Array()) -> PackedFloat32Array:
	if f <= 0.0:
		return a
	if f >= 1.0:
		return b
	var out := into if into.size() == a.size() else a.duplicate()
	for i in range(0, out.size(), 3):
		out[i] = lerpf(a[i], b[i], f)
		out[i + 1] = lerpf(a[i + 1], b[i + 1], f)
		out[i + 2] = lerp_angle(a[i + 2], b[i + 2], f)
	return out


# The owner selects the take and pitch once for every listener.
func _audio_climber(cid: int) -> Climber:
	var c: Climber = climbers.get(cid)
	if c == null or c.removed or c.state == Climber.State.FROZEN:
		return null
	var sender := multiplayer.get_remote_sender_id()
	return c if c.owner_peer == (sender if sender != 0 else me()) else null


@rpc("any_peer", "call_remote", "reliable")
func _rpc_knockout_visual(cid: int, active: bool) -> void:
	if not _spam_ok("knockout_visual",40): return
	var c := _audio_climber(cid)
	if c != null and c.state == Climber.State.PUPPET:
		c.set_knockout_visual(active)


@rpc("any_peer", "call_local", "reliable")
func _rpc_knockout(cid: int, clip: String) -> void:
	if not _spam_ok("knockout",20) or clip.length() > 80: return
	var c := _audio_climber(cid)
	if c != null and clip in Sound.SFX["knockout"]:
		if is_host() and phase in ["turn","round"] and _xp_pending_ko.has(cid):
			var hit: Dictionary = _xp_pending_ko[cid]
			_xp_pending_ko.erase(cid)
			if _now-float(hit.at)<=2.0:
				xp_tracker.knockout(int(hit.pid),c.player_id)
		if not _spam_ok("knockout", 30):
			return  # (its sound only: the credit above still counts)
		Sound.stop_exertion(c.bodies["head"])
		Sound.play_at("knockout", c.bodies["head"].global_position, 0.0, world, clip)


@rpc("any_peer", "call_local", "reliable")
func _rpc_exertion(cid: int, clip: String) -> void:
	if clip.length() > 80: return
	if not _spam_ok("exertion", 30):
		return
	var c := _audio_climber(cid)
	if c != null:
		Sound.play_exertion(clip, c.bodies["head"])


## A rope bounce, on every machine: the placeholder boing at the rope, and the
## rope's spring (Parker 11-08).
@rpc("any_peer", "call_local", "reliable")
func _rpc_rope(cid: int, at: Vector3, speed: float) -> void:
	if not _spam_ok("rope",60) or (multiplayer.get_remote_sender_id() not in [0, me()] and not Wire.vector(at)): return
	if _audio_climber(cid) == null or not at.is_finite() or not is_finite(speed):
		return
	_play_rope(at, speed)


@rpc("authority", "call_local", "reliable")
func _rpc_chair_rope(at: Vector3, speed: float) -> void:
	if not _spam_ok("chair_rope",40) or not Wire.vector(at) or not is_finite(speed): return
	_play_rope(at, speed)


func _play_rope(at: Vector3, speed: float) -> void:
	if stage != null:
		stage.bounce_rope(signf(at.x), clampf(speed, 0.0, 20.0))


## The bell broadcasts one of the 13 approved strikes, at its authored pitch,
## to every listener alongside the existing visual pulse.
## Something went into Del Mar's sea at x: the splash and its sound on every machine.
@rpc("authority", "call_local", "reliable")
func _rpc_sea_splash(x: float, size: float) -> void:
	if not _spam_ok("splash",60) or not Wire.number(x,-Wire.WORLD,Wire.WORLD) or not is_finite(size): return
	_sea_splash(x, size)


func _sea_splash(x: float, size: float) -> void:
	if stage != null and stage.sea != null and is_finite(x):
		stage.sea.splash(x, clampf(size, 0.3, 2.5))


## Only fixed call-site labels become bucket keys. Streams may burst at
## twice the usual rate; all eight local seats can send in the same frame.
func _spam_ok(kind: String, per_s: int) -> bool:
	var sender := multiplayer.get_remote_sender_id()
	if sender == 0 or sender == me(): return true
	if Net.online and multiplayer == Net.multiplayer and not Net.members.has(sender):
		Net.record_rejection("nonmember")
		return false
	var buckets: Dictionary = _spam.get(sender, {})
	var now := Time.get_ticks_msec()
	var w: Array = buckets.get(kind, [now, 0])
	if now - w[0] >= 1000: w = [now, 0]
	if w[1] >= per_s:
		Net.record_rejection("game_rate")
		return false
	w[1] += 1
	buckets[kind] = w
	_spam[sender] = buckets
	return true


func _stream_ok(kind: String, multiplier := 1) -> bool:
	if phase not in ["lobby","between","turn","round","over"]: return false  # (over: the last climbers still move behind the results)
	var sender := multiplayer.get_remote_sender_id()
	var seats := Players.MAX_LOCAL
	if Net.online and multiplayer == Net.multiplayer and Net.members.has(sender):
		seats = maxi(1,Net.members[sender].players.size())
	return _spam_ok(kind, 75 * multiplier * seats)


@rpc("any_peer", "call_local", "reliable")
func _rpc_floatie(i: int, at: Vector3) -> void:
	if i < 0 or i >= DelMarFloaties.COUNT or not Wire.vector(at): return
	var sender := multiplayer.get_remote_sender_id()
	if sender not in [0,me()]:
		var owned := false
		for id in live.values():
			var c: Climber = climbers.get(id)
			if c != null and c.owner_peer == sender and c.state == Climber.State.PUPPET:
				owned = true
				break
		if not owned: return
	if stage == null or stage.floaties == null or not at.is_finite() or not _spam_ok("floatie", 30):
		return
	if multiplayer.get_remote_sender_id() != me():
		stage.floaties.squash(i)
	# The rubber boing (Parker 11-11: "a sound effect when you hit them"), pitched to the
	# floatie's size, and the water it shoves.
	var boing := Sound.play_at("floatie", at, 2.0, world)
	if boing != null:
		boing.pitch_scale *= stage.floaties.pitch_of(i)
	if stage.sea != null:
		var fx := Vector3(stage.floaties.x_of(i), Stage.WATER_Y, 0.0)
		stage.sea.ripple(fx, 1.0)
		stage.sea.ripple(fx + Vector3(0.25, 0, 0), 0.6)
		stage.sea.spray(fx + Vector3(0.5, 0.0, 0.2), 0.45)
		stage.sea.spray(fx + Vector3(-0.5, 0.0, 0.2), 0.45)


const BELL_COOLDOWN_MS := 300  # per limb: a grip flickering on and off doesn't peal
var _bell_wait := {}
var bell_rings := 0  # rings heard on this machine (the batteries count them)


@rpc("any_peer", "call_local", "reliable")
func _rpc_bell(cid: int, at: Vector3, clip: String) -> void:
	if clip.length() > 80 or not Wire.vector(at): return
	if not _spam_ok("bell", 30) or _audio_climber(cid) == null or not at.is_finite() or not clip in Sound.SFX["church_bell"]:
		return
	_play_bell(at, clip)


const DONKEY_CHANCE := 0.10
var _donkey_wait := {}
var _donkey_voice: AudioStreamPlayer3D


func _donkey_contact_ready(key: String) -> bool:
	if _donkey_busy() or stage == null or stage.base_id != "donkey" or _donkey_wait.get(key, 0) > Time.get_ticks_msec():
		return false
	_donkey_wait[key] = Time.get_ticks_msec() + BELL_COOLDOWN_MS
	return true


func _donkey_busy() -> bool:
	return is_instance_valid(_donkey_voice) and _donkey_voice.playing


@rpc("any_peer", "call_local", "reliable")
func _rpc_donkey(cid: int, clip: String) -> void:
	if not _spam_ok("donkey",12) or clip.length() > 80: return
	# Only the host accepts requests, so simultaneous peers cannot start two brays.
	if is_host() and _audio_climber(cid) != null and not _donkey_busy() and clip in Sound.SFX["donkey"]:
		_rpc_donkey_play.rpc(clip, false)


func _on_chair_donkey() -> void:
	if is_host() and _donkey_contact_ready("chair") and randf() < DONKEY_CHANCE:
		_rpc_donkey_play.rpc(Sound.SFX["donkey"].pick_random(), true)


@rpc("authority", "call_local", "reliable")
func _rpc_donkey_play(clip: String, chair_hit: bool) -> void:
	if not _spam_ok("donkey_play",12) or clip.length() > 80: return
	_play_donkey(clip, chair_hit)


func _play_donkey(clip: String, chair_hit := false) -> void:
	if not _donkey_busy() and stage != null and stage.base_id == "donkey" and clip in Sound.SFX["donkey"]:
		_donkey_voice = Sound.play_at("donkey", stage.base_root.to_global(stage.donkey_head), linear_to_db(2.0) if chair_hit else 0.0, stage.base_root, clip)


func _on_chair_bell(at: Vector3) -> void:
	if not is_host() or _bell_wait.get("chair", 0) > Time.get_ticks_msec():
		return
	_bell_wait["chair"] = Time.get_ticks_msec() + BELL_COOLDOWN_MS
	_rpc_chair_bell.rpc(at, Sound.SFX["church_bell"].pick_random())


@rpc("authority", "call_local", "reliable")
func _rpc_chair_bell(at: Vector3, clip: String) -> void:
	if not _spam_ok("chair_bell",30) or clip.length() > 80 or not Wire.vector(at): return
	if not at.is_finite() or clip not in Sound.SFX["church_bell"]:
		return
	_play_bell(at, clip, linear_to_db(2.0))


func _play_bell(at: Vector3, clip: String, extra_gain_db := 0.0) -> void:
	Sound.play_at("church_bell", at, extra_gain_db, world, clip)
	bell_rings += 1
	if stage != null:
		stage.pulse_bell()


@rpc("any_peer", "call_local", "reliable")
func _rpc_slap(cid: int, at: Vector3, clip: String, pitch: float) -> void:
	if clip.length() > 80 or (multiplayer.get_remote_sender_id() not in [0, me()] and not Wire.vector(at)): return
	if _spam_ok("slap", 30) and _audio_climber(cid) != null and at.is_finite() and pitch >= 0.92 and pitch <= 1.08:
		Sound.play_grab(clip, at, pitch, world)


func _on_local_mute(peer: int, muted: bool) -> void:
	if not muted: return
	for c: Climber in climbers.values():
		if c.owner_peer != peer or not c.bodies.has("pelvis"): continue
		var voice: FartVoice = c.bodies.pelvis.get_node_or_null("FartVoice")
		if voice != null: voice.silence()


@rpc("any_peer", "call_local", "reliable")
func _rpc_fart(cid: int, take: int, pitch: float, budget: float) -> void:
	if not _spam_ok("fart", 60):
		return
	var c := _audio_climber(cid)
	if c == null:
		return
	var voice: FartVoice = c.bodies["pelvis"].get_node("FartVoice")
	if Net.is_muted(c.owner_peer):
		voice.silence()
		return
	if take == 0:
		voice.release()
	elif take >= 1 and take <= FartVoice.COUNT and pitch >= 0.84 and pitch <= 1.18:
		if budget > 0.0 and budget <= FartVoice.CAPACITY:
			voice.start(take, pitch, budget)


# ================================================================ grabbing across machines

# A reciprocal grip can move to its own anchor without releasing the limb.
func _send_grip_anchor(c: Climber, limb: int, target: Climber) -> void:
	var grip: Dictionary = c.limbs[limb]
	_rpc_grip_visual.rpc(c.climber_id, limb, target.climber_id, grip.grab_piece, grip.end_offset, grip.contact_offset)


func _on_grab_made(c: Climber, limb: int, other: Object) -> void:
	if not (other is RigidBody3D and other.has_meta("climber")):
		return
	var oc := Climber.climber_of(other)
	if oc != null and oc.state != Climber.State.FROZEN:
		_send_grip_anchor(c, limb, oc)
	if is_instance_valid(dev_network_npc) and oc != null and oc.climber_id==dev_npc_cid:
		_remote_grabs["%d:%d" % [c.climber_id,limb]]=[oc.climber_id,str(other.get_meta("piece"))]
		dev_network_npc.load_from(c,limb,true)
		return
	if oc == null or oc.state != Climber.State.PUPPET or oc.owner_peer not in multiplayer.get_peers():
		return
	# First valid sample is the next stream tick. Regrabbing the same body
	# must not allow a delayed pull or reply from the old contact.
	_remote_grabs["%d:%d" % [c.climber_id, limb]] = [oc.climber_id, str(other.get_meta("piece")), _seq]
	if _sync_enabled:
		_rpc_grabbed.rpc_id(oc.owner_peer, oc.climber_id, c.climber_id, limb, true, str(other.get_meta("piece")), _seq)
	else:
		_rpc_grabbed.rpc_id(oc.owner_peer, oc.climber_id, c.climber_id, limb, true, str(other.get_meta("piece")))


func _on_grab_lost(c: Climber, limb: int) -> void:
	_rpc_grip_visual.rpc(c.climber_id,limb,-1,"",Vector3.ZERO,Vector3.ZERO)
	var key := "%d:%d" % [c.climber_id, limb]
	if not _remote_grabs.has(key):
		return
	var g: Array = _remote_grabs[key]
	_remote_grabs.erase(key)
	var oc: Climber = climbers.get(g[0])
	if int(g[0])==dev_npc_cid and is_host():
		if is_instance_valid(dev_network_npc): dev_network_npc.load_from(c,limb,false)
		return
	# Local teardown still releases the limb after Net has closed its socket.
	if oc != null and oc.owner_peer in multiplayer.get_peers():
		_rpc_grabbed.rpc_id(oc.owner_peer, g[0], c.climber_id, limb, false)


@rpc("any_peer", "call_remote", "reliable")
func _rpc_grabbed(cid: int, source_id: int, limb: int, connected: bool, piece: String = "", after_seq := -1) -> void:
	if not _stream_ok("grip",4) or piece.length() > 40 or not Wire.integer(after_seq,-1,Wire.MAX_SERIAL): return
	var c: Climber = climbers.get(cid)
	var source: Climber = climbers.get(source_id)
	if c == null or source == null or c.owner_peer != me() or source.owner_peer != multiplayer.get_remote_sender_id() or limb < 0 or limb >= 4:
		return
	var key := Vector2i(source_id, limb)
	if not _pulls.has(cid):
		_pulls[cid] = {}
	if connected:
		if source.state != Climber.State.PUPPET or c.state == Climber.State.FROZEN or not c.bodies.has(piece):
			return
		source.set_remote_grip(limb,c,piece)
		_pulls[cid][key] = {"seq": after_seq, "piece": piece}
	else:
		source.set_remote_grip(limb,null,"")
		if cid==dev_npc_cid and is_instance_valid(dev_network_npc):dev_network_npc.enqueue("load",{"key":key,"connected":false},true)
		_pulls[cid].erase(key)
		c.remote_pulls.erase(key)
	c.remote_grabbed = _pulls[cid].size()


## A machine left: its climbers' holds on mine are gone (the code review, 11-23: the counts
## stayed up for the rest of the match).
func _forget_peer_grabs(peer: int) -> void:
	for cid in _pulls.keys():
		var c: Climber = climbers.get(cid)
		for key: Vector2i in (_pulls[cid] as Dictionary).keys():
			var source: Climber = climbers.get(key.x)
			if source == null or source.owner_peer == peer:
				if source != null:source.set_remote_grip(key.y,null,"")
				if cid==dev_npc_cid and is_instance_valid(dev_network_npc):dev_network_npc.enqueue("load",{"key":key,"connected":false},true)
				_pulls[cid].erase(key)
				if c != null: c.remote_pulls.erase(key)
		if c != null:
			c.remote_grabbed = (_pulls[cid] as Dictionary).size()


func _refresh_remote_pulls() -> void:
	for cid in _pulls.keys():
		if not climbers.has(cid):
			_pulls.erase(cid)
			continue
		var pc: Climber = climbers[cid]
		pc.remote_pulls.clear()
		pc.remote_support = false
		for key in _pulls[cid]:
			var sample: Dictionary = _pulls[cid][key]
			if sample.has("time") and _now - float(sample.time) < PULL_STALE_S:
				pc.remote_pulls[key] = sample
				pc.remote_support = pc.remote_support or sample.supported


static var NO_STRAIN := PackedByteArray([0, 0, 0, 0])
const STRAIN_END_SENDS := 3
var _strain_ends := {}  # climber id -> how many more zeros to send


func _send_contact_loads(c: Climber) -> void:
	if multiplayer.multiplayer_peer != null and not (multiplayer.multiplayer_peer is OfflineMultiplayerPeer):
		# Only while a grip has something to show, and a few times as it ends (12-17: it went out every send tick, all zeros,
		# for every climber). A lost last one costs nothing: the glow goes out by itself after 0.35 s without word.
		var strain := c.grip_strain_bytes()
		if strain != NO_STRAIN:
			_strain_ends[c.climber_id] = STRAIN_END_SENDS
		if int(_strain_ends.get(c.climber_id, 0)) > 0:
			if strain == NO_STRAIN:
				_strain_ends[c.climber_id] -= 1
			_rpc_grip_strain.rpc(c.climber_id, Time.get_ticks_msec(), strain)
	for i in c.limbs.size():
		var l: Dictionary = c.limbs[i]
		var target: Climber = l.grab_climber
		if is_instance_valid(dev_network_npc) and target != null and target.climber_id==dev_npc_cid:
			dev_network_npc.load_from(c,i,true)
			continue
		if is_instance_valid(target) and target.state == Climber.State.PUPPET:
			if _sync_enabled:
				var pull := GripWire.pack_pull(target.climber_id, c.climber_id, i, l.grab_piece, l.contact_offset, l.contact_force, c.grounded_locally(), c.touches_solid(), l.contact_lead, l.load_hanging, l.load_mode, l.end_offset, _seq)
				if not pull.is_empty():
					_rpc_pull_q.rpc_id(target.owner_peer, pull)
			else:
				_rpc_pull.rpc_id(target.owner_peer, target.climber_id, c.climber_id, i, l.grab_piece, l.contact_offset, l.contact_force, c.grounded_locally(), c.touches_solid(), l.contact_lead, l.load_hanging, l.load_mode, l.end_offset)
	# My word on each grip another machine has on this climber (Climber.hold_out): whether it hangs by it,
	# and, where its piece follows the hand there, what is left of its pull.
	for key: Vector2i in c.hold_out:
		var holder: Climber = climbers.get(key.x)
		var word: Dictionary = c.hold_out[key]
		if holder == null:
			continue
		if is_instance_valid(dev_network_npc) and key.x == dev_npc_cid:
			dev_network_npc.hold_from(key.y, c.climber_id, word)
		elif holder.state == Climber.State.PUPPET and holder.owner_peer != me():
			if _sync_enabled:
				var ack: int = _pulls.get(c.climber_id, {}).get(key, {}).get("seq", -1)
				var answer := GripWire.pack_hold(key.x, key.y, c.climber_id, word.force, word.lead, word.hanging, word.following, word.strain, ack)
				if not answer.is_empty():
					_rpc_hold_q.rpc_id(holder.owner_peer, answer)
			else:
				_rpc_hold.rpc_id(holder.owner_peer, key.x, key.y, c.climber_id, word.force, word.lead, word.hanging, word.following, word.strain)



## THE GRIPS ON THE WIRE (net/grip_wire.gd): the pull and its answer, packed. The plain ones below do the work, with the
## same sender: they check who sent it.
@rpc("any_peer", "call_remote", "unreliable")
func _rpc_pull_q(data: PackedByteArray) -> void:
	var a := GripWire.unpack_pull(data)
	if not a.is_empty():
		_rpc_pull(a[0], a[1], a[2], a[3], a[4], a[5], a[6], a[7], a[8], a[9], a[10], a[11], a[12])


@rpc("any_peer", "call_remote", "unreliable")
func _rpc_hold_q(data: PackedByteArray) -> void:
	var a := GripWire.unpack_hold(data)
	if not a.is_empty():
		_rpc_hold(a[0], a[1], a[2], a[3], a[4], a[5], a[6], a[7], a[8])


@rpc("any_peer", "call_remote", "unreliable")
func _rpc_pull(cid: int, source_id: int, limb: int, piece: String, offset: Vector3, force: Vector3, supported: bool, directly_supported: bool = false, lead: Vector3 = Vector3.INF, hanging: bool = false, mode: int = Climber.GRIP_SOFT, end: Vector3 = Vector3.INF, seq := -1) -> void:
	if not _stream_ok("pull",4) or limb < 0 or limb >= 4 or piece.length() > 40 or not Wire.integer(seq,-1,Wire.MAX_SERIAL): return
	if not Wire.vector(offset, 3) or not Wire.vector(force,1000000.0) or (lead != Vector3.INF and not Wire.vector(lead)) or (end != Vector3.INF and not Wire.vector(end, 3)):
		Net.record_rejection("grip_vector")
		return
	var c: Climber = climbers.get(cid)
	var source: Climber = climbers.get(source_id)
	var key := Vector2i(source_id, limb)
	if c == null or source == null or c.owner_peer != me() or source.owner_peer != multiplayer.get_remote_sender_id() or (c.state != Climber.State.LIVE and cid != dev_npc_cid):
		return
	if not _pulls.has(cid) or not _pulls[cid].has(key) or not c.bodies.has(piece) or not offset.is_finite() or not force.is_finite():
		return
	var previous: Dictionary = _pulls[cid][key]
	if source.state != Climber.State.PUPPET or previous.get("piece") != piece:
		return
	if _sync_enabled and seq <= int(previous.get("seq", -1)):
		return
	source.set_remote_grip(limb,c,piece)
	var cap := Feel.get_k("pull_cap") * c.total_mass * 9.8
	if cid==dev_npc_cid and is_instance_valid(dev_network_npc):
		previous.seq = seq
		var npc_load := {"key":key,"piece":piece,"offset":offset,"force":force.limit_length(cap),"supported":supported,"directly_supported":directly_supported,"connected":true,"hanging":hanging,"mode":clampi(mode,Climber.GRIP_TIGHT,Climber.GRIP_IDLE)}
		if end.is_finite():npc_load["end"]=end
		if lead.is_finite():npc_load["lead"]=lead
		dev_network_npc.enqueue("load",npc_load)
		return
	var sample := {"seq": seq, "piece": piece, "offset": offset, "force": force.limit_length(cap), "supported": supported, "directly_supported": directly_supported, "time": _now, "hanging": hanging, "mode": clampi(mode, Climber.GRIP_TIGHT, Climber.GRIP_IDLE)}
	if end.is_finite() and end.length() < 3.0:
		sample["end"] = end  # (where on its hand the grip is: a piece that follows it needs both ends)
	if lead.is_finite():
		sample["lead"] = lead  # (the point the pull leads to: Climber's remote_pulls loop)
	_pulls[cid][key] = sample


@rpc("any_peer", "call_remote", "unreliable")
func _rpc_push_load(source_id: int, defender_id: int, limb: int, pressure: float) -> void:
	if not _stream_ok("push",4) or limb < 0 or limb >= 4 or not Wire.number(pressure,0,1000000.0): return
	var source: Climber = climbers.get(source_id)
	var defender: Climber = climbers.get(defender_id)
	if source == null or defender == null or source.owner_peer != me() or defender.owner_peer != multiplayer.get_remote_sender_id():
		return
	if source.state != Climber.State.LIVE or defender.removed:
		return
	source.set_push_load(limb, defender, pressure)

# ================================================================ leaving

func _on_peer_left(id: int) -> void:
	_spam.erase(id)
	_forget_peer_grabs(id)  # (every machine: each counts the holds on its own climbers)
	# A waiting-room snapshot may trail the disconnect. Release live rivals
	# now, while retaining every previous lock-in as part of the tower.
	for actor: Climber in climbers.values():
		if actor.owner_peer == id and actor.state == Climber.State.PUPPET:
			_let_go_of(actor)
	if phase=="loading":
		if is_host():
			effect_load_pending.erase(id)
			for row in roster:
				if int(row.peer)==id:alive[int(row.pid)]=false
			_try_effects_ready()
		return
	if phase not in ["turn", "round", "between", "over"]:
		return  # (the lobby's waiting room follows the member list; idle has no match)
	if not is_host():
		return
	for r in roster:
		if int(r.peer) != id:
			continue
		var pid := int(r.pid)
		alive[pid] = false
		if live.has(pid) and climbers.has(live[pid]):
			var cid: int = live[pid]
			var c: Climber = climbers[cid]
			_pending_freeze.erase(cid)
			if is_instance_valid(chair) and chair.holder == cid:
				chair.drop(c, get_physics_process_delta_time())
				_send_chair_transition()
			if c.state != Climber.State.FROZEN:
				_broadcast_freeze(cid, c.pose(), "left")
	if mode.get("live", "") == "turns" and phase == "turn":
		var cur: int = turn_order[turn_i] if turn_i >= 0 else -1
		if not alive.get(cur, true):
			_end_of_play()
	if phase != "over" and _game_decided(alive_pids()):
		_vs_t = 0.0
		_finish()
	elif phase == "between" and _vs_t > 0.0 and _vs_pair.any(func(p): return not alive.get(int(p), false)):
		# Gone during the VS card (the code review, 11-23: the round still spawned them, a ghost
		# puppet nobody runs): the card goes, and the next pair is picked.
		_vs_t = 0.0
		_rpc_versus_cancel.rpc()
		_between_t = 0.3
	elif phase == "round":
		var settled := true
		for pid in round_players:
			if alive.get(pid, false) and not locked.has(pid):
				settled = false
		if settled:
			_end_of_play()


func tower_peak() -> Vector2:
	if stage != null and stage.delmar:
		# Del Mar's tower reaches out along the rope: its furthest piece along (1, 1).
		var far := Vector2(stage.base_root.position.x, 1.5)
		var best_d := -INF
		var dir := stage.line_dir()
		for cid in tower:
			var cl: Climber = climbers[cid]
			for piece in cl.bodies:
				var p3: Vector3 = (cl.bodies[piece] as RigidBody3D).global_position
				var d := Vector2(p3.x, p3.y).dot(dir)
				if d > best_d:
					best_d = d
					far = Vector2(p3.x, p3.y)
		return far
	var highest := Vector2(0, -INF)
	for cid in tower:
		var climber: Climber = climbers[cid]
		for piece in climber.bodies:
			var height := climber.piece_top(piece)
			if height > highest.y:
				var body: RigidBody3D = climber.bodies[piece]
				highest = Vector2(body.global_position.x, height)
	return Vector2(0, stage.first_line) if tower.is_empty() else highest


@rpc("authority", "call_local", "reliable")
func _rpc_spawn_chair(generation: int, top: Vector2, dent_hits: Vector2i, match_seed := -1) -> void:
	if not is_host():
		if not _current_chair_match(match_seed): return
		if phase not in ["loading","turn","round","between"] or not _spam_ok("chair_spawn",5): return
		if generation <= chair_generation or generation > Wire.MAX_SERIAL or not top.is_finite() or top.length() > Wire.WORLD: return
		if dent_hits.x < 8 or dent_hits.x > 10 or dent_hits.y < 11 or dent_hits.y > 13: return
	_clear_chair()
	_chair_wet = false
	chair_generation = generation
	_chair_serial = 0
	_chair_sent.clear()
	_chair_loose_at = -INF
	chair_spawn_top = top
	chair = ChairScript.new()
	if is_host():
		chair.terrain_struck.connect(_play_chair_impact_sound)
		chair.bell_struck.connect(_on_chair_bell)
		chair.donkey_struck.connect(_on_chair_donkey)
		chair.rope_struck.connect(func(at: Vector3, speed: float): _rpc_chair_rope.rpc(at, speed))
	chair.setup(dress, dent_hits)
	world.add_child(chair)
	chair.float_above(top)


func _current_chair_match(match_seed: int) -> bool:
	if match_seed == -1: return not Net.online
	return match_seed == settings.get("seed")


func _clear_chair() -> void:
	if is_instance_valid(chair_debris):
		chair_debris.queue_free()
	chair_debris = null
	if is_instance_valid(chair):
		chair.queue_free()
		chair = null
	remote_chair_limbs.clear()


func _clear_arena_props() -> void:
	if is_instance_valid(pinata_director): pinata_director.reset()
	_clear_chair()
	if is_instance_valid(partner):
		_remove_partner()


func _remove_partner() -> void:
	_partner_sink = -1.0  # (a new partner has its whole time in the water)
	# Locked NPCs are permanent tower pieces, just like locked human climbers.
	# Retire the active reference without removing their geometry or grips.
	if partner.state == Climber.State.FROZEN and tower.has(partner.climber_id):
		partner = null
		return
	# Anyone holding the partner lets go first: never leave a joint on a freed body.
	for o in climbers.values():
		var oc: Climber = o
		for i in oc.limbs.size():
			if oc.limbs[i].grab_climber == partner:
				oc.release(i)
	if is_instance_valid(chair) and chair.holder == -2:
		chair.drop(partner, get_physics_process_delta_time())
	climbers.erase(-2)
	tower.erase(-2)
	partner.remove()
	partner = null


func set_practice_ai(level: String) -> void:
	if not practice or level not in ["none", "stationary", "easy", "hard"]:
		return
	settings["practice_ai"] = level
	settings["practice_npc"] = level != "none"
	if level == "none":
		if is_instance_valid(partner):
			_remove_partner()
		_partner_out = 0.0
		return
	if not is_instance_valid(partner) or partner.state != Climber.State.LIVE:
		_spawn_partner()
	else:
		partner.configure(self, level)

func partner_can_lock() -> bool:
	return practice and is_instance_valid(partner) and partner.state == Climber.State.LIVE and partner.knockout_left <= 0 and phase in ["turn", "round"] and live_gap(partner) > LOCK_MARGIN and (partner.welded_to_support() or _pose_on_support(partner, partner.pose()))

func lock_partner() -> void:
	if not partner_can_lock():
		return
	if is_instance_valid(chair) and chair.holder == -2:
		chair.drop(partner, get_physics_process_delta_time())
	partner.freeze()
	_snap_static(partner)
	_free_locked_overlaps(partner)
	partner.climber_id = _cid_next
	_cid_next += 1
	climbers[partner.climber_id] = partner
	tower.append(partner.climber_id)
	partner_last_lock = partner.centre_of_mass()
	if mode.line == "raise":
		line = maxf(line, measure(partner) + float(mode.get("line_gap", 0.0)))
	announce.emit("Practice partner locked in!", false)

func _spawn_partner() -> void:
	if is_instance_valid(partner):
		_remove_partner()
	partner_attempt += 1
	var side := 1.0
	if str(settings.get("practice_ai", "stationary")) == "easy" and partner_attempt > 1:
		side = -1.0 if randf() < 0.5 else 1.0
	var feet := _open_spawn(stage.spawn_point(-1) if stage.delmar else Vector2(side * 3.2, 0.05))
	partner = PartnerScript.new()
	partner.climber_id = -2
	partner.player_id = -2
	partner.owner_peer = me()
	partner.display_name = "Practice partner"
	add_child(partner)
	partner.build(feet, world, PRACTICE_PARTNER_MODEL if dress else null)
	partner.configure(self, str(settings.get("practice_ai", "stationary")))
	var npc := partner
	npc.limb_selected.connect(func(i: int, velocity: Vector3): _chair_selection_changed(npc, i, velocity))
	partner.rope_bounced.connect(_play_rope)
	partner.release_contact.connect(func(at: Vector3): Sound.play_grab(Sound.pick_grab(), at, randf_range(0.92, 1.08), world))
	# The pause menu cannot advance a physics-driven grow animation. Build at
	# full size there; live respawns keep the normal animated entrance.
	if grow_spawns and not get_tree().paused:
		partner.grow_in()
	partner.knocked_out.connect(func():
		Sound.stop_exertion(partner.bodies["head"])
		Sound.play_at("knockout", partner.bodies["head"].global_position, 0.0, world, Sound.SFX["knockout"].pick_random()))


# Handle release during the input-selection tick, not next tick's chair polling.
func _chair_selection_changed(c: Climber, selected: int, hand_velocity: Vector3) -> void:
	if chair == null: return
	var releasing := chair.holder == c.climber_id and selected != chair.limb
	if not is_host():
		_rpc_chair_limb.rpc_id(1,c.climber_id,selected,hand_velocity,chair.linear_velocity,chair.angular_velocity,releasing,chair_generation,settings.seed)
		return
	if not releasing: return
	chair.drop(c,get_physics_process_delta_time())
	if selected >= 0 and chair.can_reach(c,selected): chair.pick_up(c,selected)
	_send_chair_transition()

func _chair_grip_basis() -> Basis:
	var carrier: Climber = partner if chair.holder == -2 else climbers.get(chair.holder)
	if carrier == null or chair.limb < 0: return Basis.IDENTITY
	var end: RigidBody3D = carrier.bodies[carrier.limbs[chair.limb].def.end]
	return end.global_basis.inverse() * chair.global_basis


# Grip changes, bubble pops and hits are infrequent, discrete events. Keep
# moving transforms on the normal unreliable stream. Both paths share a
# serial so a delayed transition cannot undo newer motion or a throw.
func _send_chair_transition(transition := true) -> void:
	if chair == null or multiplayer.get_peers().is_empty():
		return
	_chair_sent = [[chair_generation, chair.holder, chair.limb, chair.hit_count, chair.in_bubble], chair.global_transform, _now]
	if _sync_enabled:
		_chair_serial += 1
		if transition:
			_rpc_chair_transition.rpc(chair_generation, chair.holder, chair.limb, chair.grip_point, chair.global_transform, chair.hit_count, chair.in_bubble, _chair_grip_basis(), _chair_serial, chair.float_time, settings.seed)
		else:
			_rpc_chair_pose.rpc(chair_generation, chair.holder, chair.limb, chair.grip_point, chair.global_transform, chair.hit_count, chair.in_bubble, _chair_grip_basis(), _chair_serial, chair.float_time, settings.seed)
	else:
		_rpc_chair_pose.rpc(chair_generation, chair.holder, chair.limb, chair.grip_point, chair.global_transform, chair.hit_count, chair.in_bubble, _chair_grip_basis(), -1, 0.0, settings.seed)

@rpc("any_peer", "call_remote", "reliable")
func _rpc_chair_limb(cid: int, selected: int, release_velocity: Vector3, flight := Vector3.ZERO, spin := Vector3.ZERO, has_motion := false, generation := -1, match_seed := -1) -> void:
	if not _current_chair_match(match_seed) or not _stream_ok("chair_select") or chair == null: return
	if not Wire.vector(release_velocity,1000) or not Wire.vector(flight,1000) or not Wire.vector(spin,1000):
		Net.record_rejection("chair_motion")
		return
	if (Net.online or _sync_enabled or generation != -1) and generation != chair_generation:
		return
	var c: Climber = climbers.get(cid)
	if not is_host() or c == null or c.state != Climber.State.PUPPET or c.owner_peer != multiplayer.get_remote_sender_id() or selected < -1 or selected >= 4 or not release_velocity.is_finite():
		return
	remote_chair_limbs[cid] = selected
	if chair != null and chair.holder == cid and selected != chair.limb:
		if has_motion and flight.is_finite() and spin.is_finite():
			chair.linear_velocity = Vector3(flight.x,flight.y,0).limit_length(8)
			chair.angular_velocity = spin.limit_length(10)
			chair.drop(c, get_physics_process_delta_time())
		else:
			chair.drop(c, get_physics_process_delta_time(), release_velocity)
		if selected >= 0 and chair.can_reach(c,selected): chair.pick_up(c,selected)
		_send_chair_transition()


func _tick_chair(dt: float) -> void:
	if chair == null or phase not in ["turn", "round", "between"]:
		return
	var carrier: Climber = partner if chair.holder == -2 else climbers.get(chair.holder)
	if not is_host():
		# A COPY DOESN'T HIT (the code review, 11-23: every machine's copy of a swung or thrown
		# chair struck the climbers it met, then the host's judged hit landed too): held, or in
		# the air after a throw, a copy touches only the arena and the tower. The host judges
		# every hit and sends its nudge. Loose and settled, it's solid again (to stand on).
		var flying: bool = chair.holder != -1 or _now - _chair_loose_at < CHAIR_FLIGHT_S
		if not chair.in_bubble:
			var layer: int = 0 if flying else Climber.LAYER_PROP
			var mask: int = (Climber.LAYER_WORLD | Climber.LAYER_FROZEN) if flying else Climber.SOLID_MASK
			if chair.collision_layer != layer or chair.collision_mask != mask:
				chair.collision_layer = layer
				chair.collision_mask = mask
		if carrier != null and chair.limb >= 0:
			var end: RigidBody3D = carrier.bodies[carrier.limbs[chair.limb].def.end]
			chair.follow_replica(end, dt)
			return
		if not chair.in_bubble and chair.global_transform != chair.loose_target:
			# Finish exactly at the host transform instead of stalling a few ULPs short.
			var next := chair.global_transform.interpolate_with(chair.loose_target, 1.0 - exp(-30.0 * dt))
			if next.origin.distance_squared_to(chair.loose_target.origin) < 0.000001 and next.basis.is_equal_approx(chair.loose_target.basis):
				next = chair.loose_target
			chair.global_transform = next
		return
	if chair.holder != -1:
		if carrier == null or carrier.state == Climber.State.FROZEN or _chair_limb(carrier) != chair.limb:
			chair.drop(carrier, dt)
		else:
			chair.follow(carrier, dt)
			chair.tick_ropes(dt)
			_apply_chair_hits(chair.sweep_hits(dt, carrier.climber_id))
	elif stage.out_of_bounds(Climber.pos2(chair)):
		_rpc_retire_chair.rpc(chair_generation, settings.seed)
	elif stage.delmar and not chair.in_bubble and chair.global_position.y < Stage.WATER_Y:
		# The chair in the sea (Parker 11-11: "chairs all create splashes"): a splash going
		# in, then it sinks slowly away; out of bounds under the water, it's retired.
		if not _chair_wet:
			_chair_wet = true
			_rpc_sea_splash.rpc(chair.global_position.x, 1.1)
		var k := 1.0 - exp(-10.0 * dt)  # water stops a chair fast
		var v := chair.linear_velocity
		v.y += 9.8 * chair.gravity_scale * dt * 0.85  # the water bears most of its weight
		chair.linear_velocity = v.lerp(Vector3(v.x * 0.25, -1.4, 0.0), k)
		chair.angular_velocity *= 1.0 - k * 0.5
	else:
		if not chair.in_bubble:
			chair.release_carrier_when_clear()
			chair.tick_ropes(dt)
		if chair.thrower != -1 or not chair.pending_body_hits.is_empty():
			_apply_chair_hits(chair.sweep_hits(dt, chair.thrower))
			if chair == null:
				return
		if not chair.in_bubble:chair.settle()
		for c: Climber in live_climbers():
			var selected := _chair_limb(c)
			if selected >= 0 and chair.can_reach(c, selected):
				chair.pick_up(c, selected)
				_send_chair_transition()
				break


@rpc("authority", "call_local", "reliable")
func _rpc_retire_chair(generation: int, match_seed := -1) -> void:
	if _current_chair_match(match_seed) and generation == chair_generation:
		_clear_chair()

func _chair_limb(c: Climber) -> int:
	return c.active_limb() if c.owner_peer == me() else int(remote_chair_limbs.get(c.climber_id, -1))


func _apply_chair_hits(hits: Dictionary) -> void:
	for id in hits:
		var victim: Climber = partner if id == -2 else climbers.get(id)
		if victim == null:
			continue
		var hit: Dictionary = hits[id]
		var source: Climber = climbers.get(chair.holder if chair.holder>=0 else chair.thrower)
		if source != null and source != victim and hit.piece == "head" and hit.impulse.length()/victim.bodies["head"].mass>=4.5:
			_xp_pending_ko[id]={"pid":source.player_id,"at":_now}
		var heavy: bool = hit.speed > ChairScript.LIGHT_HIT_MAX_SPEED
		if heavy:
			chair.set_hit_count(chair.hit_count + 1)
		if victim == partner or victim.owner_peer == me():
			_chair_impact(victim, hit.piece, hit.offset, hit.impulse)
		else:
			_rpc_chair_impact.rpc_id(victim.owner_peer, id, hit.piece, hit.offset, hit.impulse)
		var at: Vector3 = victim.bodies[hit.piece].to_global(hit.offset)
		_play_chair_impact_sound(at, hit.speed)
		if chair.hit_count == ChairScript.BREAK_HITS:
			_rpc_chair_broke.rpc(chair.global_transform, hit.impulse, Sound.SFX["chair_break"].pick_random())
			return


func _play_chair_impact_sound(at: Vector3, speed: float) -> void:
	var kind := "chair_heavy" if speed > ChairScript.LIGHT_HIT_MAX_SPEED else "chair_light"
	_rpc_chair_sound.rpc(kind, Sound.SFX[kind].pick_random(), at)


@rpc("authority", "call_local", "reliable")
func _rpc_chair_sound(kind: String, clip: String, at: Vector3) -> void:
	if not _spam_ok("chair_sound",50) or kind not in ["chair_heavy","chair_light"] or not Wire.vector(at) or clip.length() > 80 or clip not in Sound.SFX[kind]: return
	Sound.play_at(kind, at, 0.0, world, clip)


@rpc("authority", "call_local", "reliable")
func _rpc_chair_broke(pose: Transform3D, impact: Vector3, clip: String) -> void:
	if not Wire.vector(pose.origin) or not Wire.rotation(pose.basis) or not Wire.vector(impact,100000.0) or clip not in Sound.SFX["chair_break"]: return
	if chair == null:
		return
	chair_debris = chair.break_apart(pose, impact)
	Sound.play_at("chair_break", pose.origin, 0.0, world, clip)
	chair.hide()
	chair.queue_free()
	chair = null


func _chair_impact(victim: Climber, piece_name: String, local_offset: Vector3, impulse: Vector3) -> void:
	var piece: RigidBody3D = victim.bodies.get(piece_name)
	if piece == null:
		return
	if piece_name == "head" and victim.knockout_left <= 0 and impulse.length() / piece.mass >= 4.5:
		victim.knock_out()
	var offset := piece.global_basis * local_offset
	if piece_name != "head":
		# An intact limb shares a hit through its joints. Budgeting only a tiny
		# hand's mass made the nudge disappear into those constraints and motors.
		var reaction_mass:=piece.mass
		if not victim.joints.is_empty():
			for limb in victim.limbs:
				var names: Array=[limb.def.up,limb.def.lo,limb.def.end]
				if piece_name in names:
					reaction_mass=0.0
					for name in names:reaction_mass+=victim.bodies[name].mass
					break
		impulse=impulse.limit_length(reaction_mass*Feel.get_k("chair_body_nudge"))
	piece.apply_impulse(impulse, offset)


@rpc("authority", "call_remote", "reliable")
func _rpc_chair_impact(cid: int, piece: String, local_offset: Vector3, impulse: Vector3) -> void:
	if phase not in ["turn","round","between"] or not _spam_ok("chair_impact",64) or piece.length() > 40: return
	if not Wire.vector(local_offset,3) or not Wire.vector(impulse,100000.0): return
	var victim: Climber = climbers.get(cid)
	if victim != null and victim.owner_peer == me() and victim.state == Climber.State.LIVE:
		_chair_impact(victim, piece, local_offset, impulse)


@rpc("authority", "call_remote", "reliable")
func _rpc_chair_transition(generation: int, cid: int, limb: int, point: Vector3, pose: Transform3D, hit_count: int, in_bubble: bool, grip_basis: Basis, serial: int, bubble_time: float, match_seed := -1) -> void:
	if not _sync_enabled: return
	_rpc_chair_pose(generation, cid, limb, point, pose, hit_count, in_bubble, grip_basis, serial, bubble_time, match_seed)


## PLAIN UNRELIABLE (the code review, 12-30): our Steam add-on has no unreliable-ordered send, it sends that mode RELIABLE, so
## one lost chair packet held up every lock-in and round change behind it. An older one is dropped by its serial below, and
## a lost one is made good by the next (a keepalive twice a second when nothing moves).
@rpc("authority", "call_remote", "unreliable")
func _rpc_chair_pose(generation: int, cid: int, limb: int, point: Vector3, pose: Transform3D, hit_count: int, in_bubble: bool, grip_basis := Basis.IDENTITY, serial := -1, bubble_time := 0.0, match_seed := -1) -> void:
	if not _current_chair_match(match_seed) or not _spam_ok("chair_pose",120): return
	if cid == -2 and not is_instance_valid(partner): return
	if (cid == -1 and limb != -1) or (cid != -1 and (limb < 0 or limb >= 4)) or cid < -2 or (in_bubble and cid != -1): return
	if cid >= 0 and not climbers.has(cid): return
	if hit_count < 0 or hit_count > ChairScript.BREAK_HITS or not Wire.number(bubble_time,0,86400.0) or not Wire.integer(serial,-1,Wire.MAX_SERIAL): return
	if not Wire.vector(point,3) or not Wire.vector(pose.origin) or not Wire.rotation(pose.basis) or not Wire.rotation(grip_basis):
		Net.record_rejection("chair_transform")
		return
	if chair == null or generation != chair_generation:
		return
	if _sync_enabled:
		if serial <= _chair_serial:
			return
		_chair_serial = serial
	# A dropped pickup can leave a replica going directly from bubble to thrown.
	# It must still start hitless and inherit the host's release transform.
	var grip_changed: bool = chair.holder != cid or chair.limb != limb or chair.in_bubble != in_bubble
	chair.in_bubble = in_bubble
	if in_bubble:
		chair.global_transform = pose
		if _sync_enabled and absf(chair.float_time - bubble_time) > 0.04:
			chair.float_time = bubble_time
			chair._pose_pickup()
	if grip_changed:
		var was_mine: bool = chair.holder >= 0 and climbers.has(chair.holder) and (climbers[chair.holder] as Climber).owner_peer == me()
		# My own throw glides on from where my hand let go (the code review, 11-23: the host's
		# pose, a round trip behind, snapped it back about a metre); others' are placed.
		if not (was_mine and cid == -1):
			chair.global_transform = pose
		if cid == -1 and not in_bubble:
			_chair_loose_at = _now
		if cid >= 0 or in_bubble:
			chair.set_carrier(climbers.get(cid))
	if cid < 0 and not in_bubble:
		chair.release_carrier_when_clear()
	chair.holder = cid
	chair.limb = limb
	chair.grip_point = point
	chair.replica_grip_basis = grip_basis
	chair.clear_grip()
	chair.freeze = true  # replicas follow the host snapshots
	var carrier: Climber = partner if cid == -2 else climbers.get(cid)
	if grip_changed and carrier != null and limb >= 0:
		var end: RigidBody3D = carrier.bodies[carrier.limbs[limb].def.end]
		chair.follow_replica(end, 0.0)
	chair.loose_target = pose
	chair.set_hit_count(hit_count)

func add_dev_network_npc() -> bool:
	if not Net.tools_allowed(): return false
	if not is_host() or stage == null or phase not in ["turn","round","between"] or peak_on: return false
	var feet := Vector2(2.0, stage.first_line + .2)
	for player: Climber in live_climbers():
		if player.owner_peer == me(): feet = player.centre_of_mass() + Vector2(2.0,-.8); break
	var id := _cid_next; _cid_next += 1
	_rpc_dev_npc_spawn.rpc(id,feet)
	dev_network_npc=load("res://game/dev_network_npc.gd").new()
	add_child(dev_network_npc);dev_network_npc.setup(self,id,feet)
	announce.emit("Network test NPC: 100 ms RTT, jitter, 1% loss. Numpad * resets.",false)
	return true

@rpc("authority","call_local","reliable")
func _rpc_dev_npc_spawn(id: int,feet: Vector2) -> void:
	if not _spam_ok("npc_spawn",4) or id < 1 or not feet.is_finite() or feet.length() > Wire.WORLD: return
	if climbers.has(id) and id != dev_npc_cid: return
	if not Net.tools_allowed(): return
	_clear_dev_npc()
	dev_npc_cid=id;xp_tracker.eligible=false
	var c:=ClimberScript.new();c.climber_id=id;c.owner_peer=1;c.player_id=-1
	c.display_name="Network test NPC";add_child(c)
	c.build(feet,world,Wardrobe.CLIMBER if dress else null)
	c.driver=Drivers.NullDriver.new();c.make_puppet();climbers[id]=c
	climber_spawned.emit(c)

@rpc("authority","call_local","unreliable")
func _rpc_dev_npc_pose(id: int,stamp: int,data: PackedByteArray,supported: bool,strain:=PackedByteArray()) -> void:
	if not _stream_ok("npc_pose") or data.size() != PoseWire.SIZE or strain.size() > 4: return
	if not Net.tools_allowed(): return
	if id!=dev_npc_cid or not climbers.has(id):return
	_store_pose(id,stamp,PoseWire.unpack(data),supported,false,stamp)
	climbers[id].accept_grip_strain(strain,stamp)

var _dev_force_serial := 0  # the host's own count; Steam cannot send "unreliable_ordered", so a late one is known by it

@rpc("authority","call_local","unreliable")
func _rpc_dev_npc_force(serial: int,id: int,target: int,limb: int,piece: String,offset: Vector3,force: Vector3,supported: bool,connected: bool,lead: Vector3 = Vector3.INF,hanging: bool = false,mode: int = Climber.GRIP_SOFT,end: Vector3 = Vector3.INF) -> void:
	if not _stream_ok("npc_grip",4) or piece.length() > 40 or not Wire.vector(offset,3) or not Wire.vector(force,1000000.0): return
	if lead != Vector3.INF and not Wire.vector(lead): return
	if end != Vector3.INF and not Wire.vector(end,3): return
	if not Net.tools_allowed(): return
	if id!=dev_npc_cid or limb<0 or limb>=4:return
	if serial <= int(_dev_force_seen.get(Vector2i(target,limb),0)): return
	_dev_force_seen[Vector2i(target,limb)] = serial
	var c: Climber=climbers.get(target)
	if c==null or c.owner_peer!=me() or c.state!=Climber.State.LIVE:return
	var key:=Vector2i(id,limb)
	if not _pulls.has(target):_pulls[target]={}
	if not connected:
		if climbers.has(id):climbers[id].set_remote_grip(limb,null,"")
		_pulls[target].erase(key);c.remote_pulls.erase(key)
	elif c.bodies.has(piece) and offset.is_finite() and force.is_finite():
		if climbers.has(id):climbers[id].set_remote_grip(limb,c,piece)
		_pulls[target][key]={"piece":piece,"offset":offset,"force":force.limit_length(Feel.get_k("pull_cap")*c.total_mass*9.8),"supported":supported,"directly_supported":supported,"time":_now,"hanging":hanging,"mode":clampi(mode,Climber.GRIP_TIGHT,Climber.GRIP_IDLE)}
		if end.is_finite():_pulls[target][key]["end"]=end
		if lead.is_finite():_pulls[target][key]["lead"]=lead
	c.remote_grabbed=_pulls[target].size()

var _dev_force_seen := {}  # Vector2i(climber, limb) -> the newest serial taken

func _clear_dev_npc() -> void:
	_dev_force_seen.clear()
	if is_instance_valid(dev_network_npc):dev_network_npc.stop();dev_network_npc.queue_free()
	dev_network_npc=null
	var c: Climber=climbers.get(dev_npc_cid)
	if c!=null:
		_let_go_of(c);climbers.erase(dev_npc_cid);c.remove()
	for target in _pulls:
		for key in _pulls[target].keys():
			if key.x==dev_npc_cid:
				_pulls[target].erase(key)
				if climbers.has(target):climbers[target].remote_pulls.erase(key)
		if climbers.has(target):climbers[target].remote_grabbed=_pulls[target].size()
	_puppet_buf.erase(dev_npc_cid);_last_seq.erase(dev_npc_cid);_pulls.erase(dev_npc_cid)
	dev_npc_cid=-1


func _clear_climbers() -> void:
	if is_inside_tree(): get_tree().call_group("condor_splat", "queue_free")  # (what the bird left on the ring goes with its match)
	_round_reset_spawns.clear();_reset_used_at.clear()
	for burst in _reset_bursts.values():
		if is_instance_valid(burst):burst.queue_free()
	_reset_bursts.clear()
	_clear_dev_npc()
	if is_instance_valid(partner):
		_remove_partner()
	for c in climbers.values():
		c.remove()
	climbers.clear()
	live.clear()
	tower.clear()
	_puppet_buf.clear()
	_last_seq.clear()
	_pulls.clear()
	_remote_grabs.clear()
	_strain_ends.clear()
	_pending_freeze.clear()
	_freeze_tries.clear()
	_last_sent.clear()
	_puppet_at.clear()
	_clock_off.clear()
	_late.clear()
	_clock_step.clear()
	_extra.clear()
	_scratch_poses.clear()
	_overtime = 0.0


func end_match() -> void:
	_pending_drops.clear()
	_waiting_peers.clear()
	effect_load_token=""
	effect_load_pending.clear()
	if is_instance_valid(effect_load_job):effect_load_job.queue_free()
	effect_load_job=null
	if peak != null:
		peak.leave()  # (it saves where the climber is)
	peak_on = false
	if stage != null and stage.delmar:
		stage.set_delmar(world, false)  # the pier, the sea and the rope go with the match
		stage.place_base()
	if phase == "lobby" and stage != null:
		stage.set_base(world, str(Net.settings.get("base", "barrel")))
	_clear_arena_props()
	_clear_climbers()
	_sync_enabled = false
	phase = "idle"
	phase_changed.emit(phase)


## Host sends only authenticated members, after Net's completed handshake.
var _waiting_peers := {}  # the guest machines the waiting room's last snapshot went to
## A waiting climber's id, small and the host's own (12-17). It was the machine's network id x 16 + the player: those ids run
## to 31 bits, and a grip is kept under a Vector2i (32 bits each), so most guests' grips were filed under a wrong number and
## never found their climber.
const WAITING_ID_FIRST := Wire.WAITING_ID_FIRST
var _waiting_ids := {}  # "peer:slot" -> id, kept while this machine runs, so a climber keeps its id through every sync


func _waiting_id(peer: int, slot: int) -> int:
	var key := "%d:%d" % [peer, slot]
	if not _waiting_ids.has(key):
		_waiting_ids[key] = WAITING_ID_FIRST + _waiting_ids.size()
	return _waiting_ids[key]


func sync_waiting_room() -> void:
	if not is_host() or Net.in_match:
		return
	var guests: Array = []
	for entry in Net.build_roster():
		if int(entry.peer) != 1:
			entry.pid = _waiting_id(int(entry.peer), int(entry.slot))
			if bool(entry.get("random", false)):
				entry.name = climbers[live[entry.pid]].display_name if live.has(entry.pid) and climbers.has(live[entry.pid]) else NameGen.make()
			guests.append(entry)
	# Poses only when a machine is new to the room (the code review, 11-23: every ready toggle
	# resent every climber's pose to everyone; the guests only use them for climbers they lack).
	var peers := {}
	for e in guests:
		peers[int(e.peer)] = true
	var new_peer := peers.keys().any(func(p): return not _waiting_peers.has(p))
	_waiting_peers = peers
	var snapshot := {}
	if new_peer:
		for cid in climbers:
			snapshot[cid] = climbers[cid].pose()
	_rpc_waiting_room.rpc(guests, snapshot)


@rpc("authority", "call_local", "reliable")
func _rpc_waiting_room(guests: Array, snapshot: Dictionary) -> void:
	if not is_host():
		var rows := Wire.roster(guests, true)
		if rows.size() != guests.size() or snapshot.size() > Net.MAX_CLIMBERS:
			Net.record_rejection("waiting_room")
			return
		for cid in snapshot:
			if not cid is int or not snapshot[cid] is PackedFloat32Array or not _valid_lock_pose(snapshot[cid]):
				Net.record_rejection("waiting_pose")
				return
		if Net.online and multiplayer == Net.multiplayer: Net.set_in_match(false)
		guests = rows
	if phase != "lobby":
		if is_instance_valid(effect_load_job):
			effect_load_job.queue_free()  # (the code review, 12-17: a failed load's card stayed over the lobby)
		effect_load_job = null
		_sync_enabled = false
		_clear_arena_props()
		_clear_climbers()
		settings = {"mode": "practice", "stage": "plaza", "spawn": "alternate"}
		mode = Modes.row("practice")
		practice = true
		phase = "lobby"
		_ring_out.clear()
		if stage == null:
			stage = Stage.new("plaza")
			stage.build(world, dress)
		Climber.rope_x = stage.ring_half()
		stage.set_delmar(world, false)
		stage.set_base(world, "bell")
		stage.place_base()
	roster = guests
	_filter_online_roster()
	var ids := guests.map(func(r): return int(r.pid))
	for pid in live.keys():
		if pid not in ids:
			_drop_climber(live[pid])
			live.erase(pid)
	for i in guests.size():
		var r: Dictionary = guests[i]
		var pid := int(r.pid)
		if live.has(pid):
			continue
		_rpc_spawn(pid, pid, _open_spawn(Vector2(-6.5 + (i % 6) * 2.6, (i / 6) * 2.5)), str(r.get("wire_name", r.name)))
		if snapshot.has(pid):
			climbers[pid].apply_pose(snapshot[pid])


func _tick_match_xp(dt: float) -> void:
	if not is_host() or not xp_tracker.eligible or phase not in ["turn","round"]: return
	xp_tracker.elapsed+=dt
	_xp_tick+=dt
	if _xp_tick<.1: return
	var step := _xp_tick
	_xp_tick=0.0
	for pid in live:
		var c: Climber = climbers.get(live[pid])
		if c==null or c.state==Climber.State.FROZEN or c.growing() or c.sinking or _ring_out.has(c.climber_id):
			xp_tracker.samples.erase(pid)
			continue
		var airborne: bool = not c.is_attached() if c.owner_peer==me() else bool(_xp_airborne.get(c.climber_id,false))
		xp_tracker.sample(pid,c.climber_id,c.centre_of_mass(),step,airborne)


@rpc("any_peer","call_local","reliable")
func _rpc_stuck_landing(cid: int, sequence: int) -> void:
	if not Wire.integer(sequence,1,Wire.MAX_SERIAL) or not _spam_ok("landing",32): return
	if not is_host() or phase not in ["turn","round"] or not xp_tracker.eligible: return
	var c := _audio_climber(cid) # validates sender against the actual physics owner
	if c==null or c.growing() or live.get(c.player_id,-1)!=cid: return
	if sequence<=int(_landing_received.get(cid,0)): return
	_landing_received[cid]=sequence
	if _now-float(_landing_received_at.get(cid,-100.0))<.65: return
	_landing_received_at[cid]=_now
	xp_tracker.stuck_landing(c.player_id)

func _on_xp_achievement(pid: int, title: String, amount: int) -> void:
	if not is_host(): return
	var entry := roster_entry(pid)
	if entry.is_empty(): return
	if int(entry.peer) == me() or int(entry.peer) in multiplayer.get_peers():
		_rpc_xp_notice.rpc_id(int(entry.peer),pid,title,amount)

@rpc("authority","call_local","reliable")
func _rpc_xp_notice(pid: int, title: String, amount: int) -> void:
	if title not in Wire.NOTICES or amount > 4500 or not _spam_ok("xp_notice",80): return
	if phase not in ["turn", "round", "between"] or int(roster_entry(pid).get("peer",-1))!=me() or amount<=0: return
	xp_achievement.emit(title,amount,player_name(pid))

## The held climber's machine answers a grip (Climber.accept_hold).
@rpc("any_peer", "call_remote", "unreliable")
func _rpc_hold(cid: int, limb: int, holder_id: int, force: Vector3, lead: Vector3, hanging: bool, following: bool, strain: float, ack := -1) -> void:
	if not _stream_ok("hold",4) or not Wire.vector(force,1000000.0) or (lead != Vector3.INF and not Wire.vector(lead)) or not Wire.number(strain,0,1000000.0): return
	var c: Climber = climbers.get(cid)
	var held: Climber = climbers.get(holder_id)
	if c == null or held == null or c.owner_peer != me() or c.state != Climber.State.LIVE or held.owner_peer != multiplayer.get_remote_sender_id() or limb < 0 or limb >= c.limbs.size():
		return
	if c.limbs[limb].grab_climber != held or not force.is_finite() or not is_finite(strain):
		return
	if _sync_enabled:
		var grip: Array = _remote_grabs.get("%d:%d" % [cid, limb], [])
		if grip.size() < 3 or grip[0] != holder_id or ack <= int(grip[2]) or ack > _seq:
			return
		grip[2] = ack
	c.accept_hold(limb, {"force": force.limit_length(Feel.get_k("pull_cap") * c.total_mass * 9.8), "lead": lead, "hanging": hanging, "following": following, "strain": maxf(0.0, strain)})


@rpc("any_peer","call_remote","unreliable")
func _rpc_grip_strain(cid: int,seq: int,data: PackedByteArray) -> void:
	if not _stream_ok("strain") or data.size() != 4 or not Wire.integer(seq,0,Wire.MAX_SERIAL): return
	var c: Climber=climbers.get(cid)
	if c==null or c.state!=Climber.State.PUPPET or c.owner_peer!=multiplayer.get_remote_sender_id():return
	c.accept_grip_strain(data,seq)

func request_round_reset(cid: int) -> void:
	if is_host():_rpc_round_reset(cid)
	else:_rpc_round_reset.rpc_id(1,cid)

@rpc("any_peer","call_remote","reliable")
func _rpc_round_reset(cid: int) -> void:
	if not _spam_ok("reset",16): return
	if not is_host() or phase not in ["turn","round"]:return
	var c: Climber=climbers.get(cid)
	var sender:=multiplayer.get_remote_sender_id()
	if sender==0:sender=me()
	if c==null or c.owner_peer!=sender or c.state==Climber.State.FROZEN or live.get(c.player_id,-1)!=cid:return
	var pid:=c.player_id
	if not _round_reset_spawns.has(pid):return
	var now:=Time.get_ticks_msec()
	if now-int(_reset_used_at.get(pid,-10000))<3000:return
	_reset_used_at[pid]=now
	if chair!=null and chair.holder==cid:
		chair.drop(c,get_physics_process_delta_time());_send_chair_transition()
	_rpc_reset_pop.rpc(pid,c.centre_of_mass())
	var feet: Vector2=_round_reset_spawns[pid].feet
	var next:=_cid_next;_cid_next+=1
	_rpc_spawn.rpc(pid,next,feet if peak_on else _open_spawn(feet,cid),str(roster_entry(pid).get("wire_name",c.display_name)))

@rpc("any_peer","call_remote","reliable")
func _rpc_grip_visual(cid: int, limb: int, target_id: int, piece: String, end: Vector3, contact: Vector3) -> void:
	if not _stream_ok("grip_visual",4) or piece.length() > 40: return
	var c: Climber=climbers.get(cid)
	if c==null or c.owner_peer!=multiplayer.get_remote_sender_id() or limb<0 or limb>=4:return
	if target_id==-1:c.visual_grips.erase(limb);return
	var target: Climber=climbers.get(target_id)
	if c.state != Climber.State.PUPPET or target == null or target.state == Climber.State.FROZEN:
		return
	if not target.bodies.has(piece) or not end.is_finite() or not contact.is_finite() or end.length()>3 or contact.length()>3:return
	c.visual_grips[limb]={"body":target.bodies[piece],"end":end,"contact":contact}

## Plain unreliable, as the chair's pose: `stamp` (the sender's own ms, always climbing) drops one that comes late.
@rpc("any_peer","call_remote","unreliable")
func _rpc_reset_charge(cid: int, amount: float, stamp := -1) -> void:
	if not _stream_ok("charge"): return
	var c: Climber=climbers.get(cid)
	if c==null or c.state!=Climber.State.PUPPET or c.owner_peer!=multiplayer.get_remote_sender_id() or not is_finite(amount):return
	if stamp>=0:
		if stamp<int(c.get_meta("reset_stamp",-1)):return
		c.set_meta("reset_stamp",stamp)
	c.reset_charge=clampf(amount,0,1)
	if is_instance_valid(c.presentation):c.presentation.reset_seen=Time.get_ticks_msec()

@rpc("authority","call_local","reliable")
func _rpc_reset_pop(pid: int, at: Vector2) -> void:
	if not at.is_finite() or at.length() > Wire.WORLD or not _spam_ok("reset_pop",40): return
	if not at.is_finite():return
	var burst: Node3D=_reset_bursts.get(pid)
	if is_instance_valid(burst):burst.pop(Vector3(at.x,at.y,0))
