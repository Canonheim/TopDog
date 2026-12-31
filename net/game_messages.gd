extends RefCounted
## Inbound game data only. Build fresh records before changing the scene,
## selecting a model, displaying a reward or touching a progression file.
const XP := preload("res://game/match_xp.gd")
const NOTICES := ["Knockout", "Stuck the landing", "Lock-in", "First lock-in", "Score", "Bird dropping", "Upward airtime"]
const STAT_KEYS := ["knockouts","locks","landings","landing_xp","first_locks","head_hits","boost"]
const MAX_SERIAL := 0x7fffffff
const WAITING_ID_FIRST := 1000000  # a waiting climber's id starts here, far past any match's (Game._waiting_id)
const WORLD := 600.0


static func integer(value: Variant, low: int, high: int) -> bool:
	return value is int and value >= low and value <= high


static func number(value: Variant, low: float, high: float) -> bool:
	return (value is int or value is float) and is_finite(value) and value >= low and value <= high


static func identifier(value: Variant) -> bool:
	return value is String and value.length() == 32 and value.is_valid_hex_number(false) and value[0] not in ["+", "-"]


static func vector(v: Vector3, limit: float = WORLD) -> bool:
	return v.is_finite() and v.length_squared() <= limit * limit


static func rotation(b: Basis) -> bool:
	return b.is_finite() and absf(b.determinant() - 1.0) < .04 and absf(b.x.length_squared()-1.0) < .04 and absf(b.y.length_squared()-1.0) < .04 and absf(b.z.length_squared()-1.0) < .04


static func game_settings(s: Dictionary) -> Dictionary:
	if s.size() > 16 or not identifier(s.get("xp_match_id")): return {}
	if not integer(s.get("seed"),0,0xffffffff): return {}
	if not s.get("state_sync",false) is bool or not s.get("pinata_contacts",false) is bool: return {}
	var out := Modes.default_settings()
	for field in out:
		if s.has(field): out[field] = s[field]
	if out.mode not in ["tower","scramble","delmar"] or out.stage not in ["plaza","dock"]: return {}
	if not number(out.timer,1,180) or out.spawn not in Modes.SPAWNS or out.base not in Modes.BASES: return {}
	if Net.online and out.timer not in Modes.TIMERS: return {}
	if s.get("resolved_base") not in Modes.STARTING_BASES: return {}
	for field in ["seed","xp_match_id","state_sync","pinata_contacts","resolved_base"]:
		if s.has(field): out[field] = s[field]
	return out


static func roster(rows: Array, lobby: bool) -> Array:
	if rows.size() > Net.MAX_CLIMBERS: return []
	var seats := {}
	var pids := {}
	var out := []
	for r in rows:
		if not r is Dictionary or r.size() > 12 or not integer(r.get("peer"),1,MAX_SERIAL): return []
		if not integer(r.get("slot"),0,Players.MAX_LOCAL-1) or not r.get("pid") is int: return []
		var seat: int = r.peer * 16 + r.slot
		if seats.has(seat) or pids.has(r.pid): return []
		if lobby:
			# (its id is the host's own number, not made from the machine's: checked against the seat, every guest threw
			# every waiting room away. The code review, 12-30)
			if r.peer == 1 or not integer(r.pid,WAITING_ID_FIRST,MAX_SERIAL): return []
		elif not integer(r.pid,0,Net.MAX_CLIMBERS-1):
			return []
		if Net.online:
			var member: Dictionary = Net.members.get(r.peer,{})
			if not member.get("players",[]).any(func(p): return p.slot == r.slot): return []
		seats[seat] = true
		pids[r.pid] = true
		var players := Net._clean_players([r])
		if players.is_empty(): return []
		var row: Dictionary = players[0]
		row.peer = r.peer
		row.pid = r.pid
		row.random = r.get("random", false)
		out.append(row)
	return out


static func _stats(s: Dictionary, seconds: float, turns: int) -> bool:
	if s.size() != STAT_KEYS.size()+2: return false
	if not number(s.get("active"),0,minf(300.0,seconds)) or not number(s.get("air"),0,seconds): return false
	for key in STAT_KEYS:
		if not integer(s.get(key),0,1000000): return false
	if s.knockouts > 1 or s.locks > turns or s.first_locks > s.locks: return false
	if s.head_hits > turns * Net.MAX_CLIMBERS or s.landings > 1 + seconds * 2: return false
	var landing := 0
	for n in mini(s.landings,11): landing += 2000 >> n
	if landing != s.landing_xp: return false
	var earned: int = landing + s.knockouts*1500 + s.locks*200 + s.head_hits*50 + floori(s.air)*25
	return s.boost <= (earned >> 1) and (s.first_locks > 0 or s.boost == 0)


# Recompute totals, row names, ties and victory bonuses with the same local
# XP catalog as the host. This is a consistency check for casual progression.
static func result(res: Dictionary, players: Array, match_id: String, seconds: float, turns: int) -> Dictionary:
	if res.size() > 8 or not identifier(match_id) or not res.get("xp_match_id") is String or res.xp_match_id != match_id: return {}
	if not integer(res.get("winner"),-1,Net.MAX_CLIMBERS-1) or not integer(res.get("tower"),0,100000): return {}
	if not number(res.get("top"),-WORLD,WORLD) or not res.get("best") is Dictionary or not res.get("xp") is Dictionary: return {}
	if res.xp.size() != players.size() or res.best.size() != players.size() or (res.winner != -1 and not res.xp.has(res.winner)): return {}
	var tracker := XP.new()
	tracker.eligible = true
	tracker.elapsed = 20.0
	var best := {}
	var pay := {}
	for p in players:
		var pid: int = p.pid
		if not number(res.best.get(pid),-WORLD,WORLD): return {}
		best[pid] = res.best[pid]
		var x: Variant = res.xp.get(pid)
		if not x is Dictionary or x.size() != 4 or not x.get("eligible") is bool: return {}
		if not x.get("rows") is Dictionary or x.rows.size() > 10 or not integer(x.get("total"),0,1000000): return {}
		if not x.get("stats") is Dictionary or not _stats(x.stats, seconds, turns): return {}
		if x.eligible:
			if players.size() < 2: return {}
			tracker.stats[pid] = x.stats
		else:
			if x.total != 0: return {}
			pay[pid] = {"eligible":false,"total":0,"rows":{},"stats":{}}
	var computed := tracker.payouts(res.winner)
	for pid in computed:
		if not computed[pid].eligible or res.xp[pid].total != computed[pid].total or res.xp[pid].rows != computed[pid].rows: return {}
		pay[pid] = computed[pid]
	return {"winner":res.winner,"tower":res.tower,"top":res.top,"best":best,"xp":pay,"xp_match_id":match_id}
