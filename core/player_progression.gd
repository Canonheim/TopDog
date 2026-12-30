extends RefCounted
## Account-wide local progression. Version 2 scales the original curve by 20.
const Vault = preload("res://core/progress_vault.gd")
const SavePaths = preload("res://core/save_paths.gd")
const MAX_LEVEL := 100
const MAX_TOTAL := 5841000

static func required_xp(level: int) -> int:
	return 0 if level >= MAX_LEVEL else 10000 + 1000 * (maxi(level, 1) - 1)

static func snapshot(total_xp: int) -> Dictionary:
	var remaining := clampi(total_xp, 0, MAX_TOTAL)
	var level := 1
	while level < MAX_LEVEL and remaining >= required_xp(level):
		remaining -= required_xp(level)
		level += 1
	var needed := required_xp(level)
	return {"level":level,"xp":remaining if level < MAX_LEVEL else 0,
		"needed":needed,"fraction":float(remaining)/needed if needed > 0 else 1.0}

static func number(value: int) -> String:
	var s := str(maxi(value,0))
	var i := s.length()-3
	while i>0:
		s=s.insert(i,",")
		i-=3
	return s

static func read_save(path: String) -> Dictionary:
	var cfg := ConfigFile.new()
	var err := cfg.load(path)
	if err != OK and err != ERR_FILE_NOT_FOUND:
		return {"ok":false,"total":0,"claims":[]}
	var value: Variant = cfg.get_value("progression","total_xp",0)
	if not value is int or value<0:
		return {"ok":false,"total":0,"claims":[]}
	var total: int = mini(value,MAX_TOTAL)
	var version: Variant = cfg.get_value("progression","version",1)
	if not version is int or version < 1 or version > 2:
		return {"ok":false,"total":0,"claims":[]}
	if version < 2:
		total=mini(value,292050)*20
	var claims: Variant = cfg.get_value("progression","claims",[])
	if not claims is Array: return {"ok":false,"total":0,"claims":[]}
	for claim in claims:
		if not claim is String: return {"ok":false,"total":0,"claims":[]}
	var imported: Variant = cfg.get_value("progression","shared_import",false)
	if not imported is bool: return {"ok":false,"total":0,"claims":[]}
	return {"ok":true,"total":total,"claims":claims,"imported":imported}

static func load_snapshot(path := "") -> Dictionary:
	if path.is_empty(): return snapshot(Vault.instance().balance().total)
	return snapshot(int(read_save(path).total))

static func grant(match_id: String, amount: int, path: String = "") -> Dictionary:
	if path.is_empty(): return Vault.instance().grant(Vault.instance().owner,match_id,amount)
	var saved := read_save(path)
	if not saved.ok: return {"ok":false,"awarded":0}
	if match_id.is_empty() or amount<=0 or match_id in saved.claims:
		return {"ok":true,"awarded":0,"total":saved.total}
	var total := mini(MAX_TOTAL,int(saved.total)+mini(amount,MAX_TOTAL))
	var claims: Array = saved.claims.duplicate()
	claims.append(match_id)
	while claims.size()>256: claims.pop_front()
	var ok := write_save(path,total,claims,saved.imported)
	return {"ok":ok,"awarded":total-int(saved.total) if ok else 0,"total":total if ok else saved.total}


static func write_save(path: String, total: int, claims: Array, imported: bool) -> bool:
	var cfg := ConfigFile.new()
	if imported: cfg.set_value("progression","shared_import",true)
	cfg.set_value("progression","version",2)
	cfg.set_value("progression","total_xp",total)
	cfg.set_value("progression","claims",claims)
	var err := cfg.save(path+".tmp")
	if err==OK:
		err=DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".tmp"),ProjectSettings.globalize_path(path))
	return err == OK
