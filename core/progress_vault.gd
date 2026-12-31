extends RefCounted
## One atomic snapshot per installation. Authenticate the exact bytes before
## decoding plain variants. The key stays outside the game's build folder.
const Paths = preload("res://core/save_paths.gd")
const CAP := 5841000
const EMPTY := {"total":0,"pending":0,"claims":[]}
static var live
var owner := "offline"
var connected := false
var healthy := false
var recovered := false
var data := {}
var filename := ""
var _key := PackedByteArray()
var _mutex := Mutex.new()

static func instance():
	if live == null:
		live = new()
		var directory := ProjectSettings.globalize_path(Paths.settings("progression.cfg")).get_base_dir()
		# Replacing the build folder must never restart legacy migration.
		var storage := ProjectSettings.globalize_path("user://")
		if not OS.has_feature("editor"):
			storage=storage.path_join("player-progress")
			DirAccess.make_dir_recursive_absolute(storage)
		var scope := "editor" if OS.has_feature("editor") else "windows"
		var keyfile := ProjectSettings.globalize_path("user://progress-"+scope+".key")
		if not live.open(storage,keyfile,directory) and live.set_aside(storage,keyfile):
			live.open(storage,keyfile,"-")
	return live

func open(folder: String, keyfile: String, legacy_folder := "") -> bool:
	filename = folder.path_join("topdog.progress")
	# Recover the first-launch key if shutdown interrupted the final rename.
	if not FileAccess.file_exists(keyfile) and FileAccess.file_exists(keyfile+".tmp") and FileAccess.file_exists(filename):
		_key=FileAccess.get_file_as_bytes(keyfile+".tmp")
		if _key.size()!=32 or _load(filename).is_empty(): return false
		if DirAccess.rename_absolute(keyfile+".tmp",keyfile)!=OK: return false
	var created := FileAccess.file_exists(keyfile)
	if created:
		_key = FileAccess.get_file_as_bytes(keyfile)
		if _key.size()!=32: return false
		for suffix in ["",".backup"]:
			var decoded := _load(filename+suffix)
			if decoded.is_empty(): continue
			data = decoded
			owner = data.owner
			recovered = suffix != ""
			healthy = true
			if recovered:
				var restored := FileAccess.get_file_as_bytes(filename+".backup")
				if _write(filename+".tmp",restored):
					DirAccess.rename_absolute(filename+".tmp",filename)
			return true
		# A key without a valid snapshot cannot authorize another import.
		return false
	if FileAccess.file_exists(filename) or FileAccess.file_exists(filename+".backup"): return false
	_key = Crypto.new().generate_random_bytes(32)
	if _key.size()!=32 or not _bootstrap(folder if legacy_folder.is_empty() else legacy_folder): return false
	if not _write(keyfile+".tmp",_key) or not _commit(data,true): return false
	if DirAccess.rename_absolute(keyfile+".tmp",keyfile)!=OK: return false
	healthy = true
	return true

## A store that can never open again (its files edited, or it or its key gone) blocked every save on every launch. Its
## files are kept under another name and an empty one begins, with nothing imported: edited progress still gains nothing.
## A file that is there but can't be read just now (another program has it) is left alone: the next launch tries again.
func set_aside(folder: String, keyfile: String) -> bool:
	filename = folder.path_join("topdog.progress")
	var stamp := ".broken-%d" % int(Time.get_unix_time_from_system())
	var found := []
	for path: String in [filename,filename+".backup",keyfile,keyfile+".tmp"]:
		if not FileAccess.file_exists(path): continue
		if FileAccess.get_file_as_bytes(path).is_empty() and FileAccess.get_open_error()!=OK: return false
		found.append(path)
	if found.is_empty(): return false  # (nothing was wrong with a store: the disk itself won't take one)
	for path: String in found:
		if DirAccess.rename_absolute(path,path+stamp)!=OK: return false
	push_warning("The progress store could not be opened. It was kept as *%s and a new one begun." % stamp)
	return true

func _bootstrap(folder: String) -> bool:
	data = {"owner":"offline","xp":{},"loot":{},"wardrobe":{}}
	if folder=="-": return true  # (after set_aside: no second import)
	var shared := {}
	var imported := false
	for leaf in DirAccess.get_files_at(folder):
		if not leaf.ends_with(".cfg"): continue
		var key := leaf.get_basename()
		var xp := key.begins_with("progression_")
		var loot := key.begins_with("pinata_rewards_")
		if key not in ["climbers","progression"] and not xp and not loot: continue
		var id := key.trim_prefix("progression_").trim_prefix("pinata_rewards_")
		if (xp or loot) and not Paths.valid_profile(id): continue
		var cfg := ConfigFile.new()
		if cfg.load(folder.path_join(leaf))!=OK:
			push_warning("Skipped an old save that can't be read: "+leaf)  # (one bad file must not stop every save for good)
			continue
		if key=="climbers":
			data.wardrobe = {"profiles":cfg.get_value("wardrobe","profiles",[]),"selected":cfg.get_value("wardrobe","selected",0),"heads":cfg.get_value("wardrobe","heads",0)}
		elif loot:
			data.loot[id] = {}
			for field in ["owned","pending","receipts"]:
				data.loot[id][field] = cfg.get_value("rewards",field,{} if field=="owned" else [])
			if not data.loot[id].owned is Dictionary or not data.loot[id].pending is Array or not data.loot[id].receipts is Array: data.loot.erase(id)
		else:
			var total = cfg.get_value("progression","total_xp",0)
			var claims = cfg.get_value("progression","claims",[])
			if not total is int or total<0 or total>CAP or not claims is Array:
				push_warning("Skipped an old save that makes no sense: "+leaf)
				continue
			if cfg.get_value("progression","version",1)==1: total = mini(CAP,total*20)
			var entry := {"total":total,"pending":total if id=="offline" else 0,"claims":claims}
			if key=="progression": shared=entry
			else:
				imported = imported or cfg.get_value("progression","shared_import",false)==true
				data.xp[id]=entry
	if not imported and not shared.is_empty():
		var local: Dictionary = data.xp.get("offline",EMPTY.duplicate(true))
		if not _merge(local,shared): return false
		data.xp.offline=local
	return true

func _merge(dest: Dictionary, source: Dictionary) -> bool:
	for claim in source.claims:
		if claim in dest.claims: return false
	dest.claims.append_array(source.claims)
	dest.claims=dest.claims.slice(maxi(0,dest.claims.size()-256))
	dest.total=mini(CAP,dest.total+source.total)
	dest.pending=mini(dest.total,dest.pending+source.pending)
	return true

func _write(path: String, bytes: PackedByteArray) -> bool:
	var f := FileAccess.open(path,FileAccess.WRITE)
	if f==null: return false
	f.store_buffer(bytes)
	f.close()
	return FileAccess.get_file_as_bytes(path)==bytes

func _load(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var raw := FileAccess.get_file_as_bytes(path)
	if raw.size()<=32: return {}
	var payload := raw.slice(32)
	var crypto := Crypto.new()
	if not crypto.constant_time_compare(raw.slice(0,32),crypto.hmac_digest(HashingContext.HASH_SHA256,_key,payload)): return {}
	var value = bytes_to_var(payload)
	return value if value is Dictionary else {}

func _commit(next: Dictionary, initial := false) -> bool:
	if not initial and not healthy: return false
	var payload := var_to_bytes(next)
	var raw := Crypto.new().hmac_digest(HashingContext.HASH_SHA256,_key,payload)
	if raw.size()!=32: return false
	raw.append_array(payload)
	if not _write(filename+".tmp",raw) or DirAccess.rename_absolute(filename+".tmp",filename)!=OK: return false
	data = next
	if _write(filename+".backup.tmp",raw):
		DirAccess.rename_absolute(filename+".backup.tmp",filename+".backup")
	return true

func sync(account: String, online: bool) -> bool:
	_mutex.lock()
	var ok := _sync(account,online)
	_mutex.unlock()
	return ok

func _sync(account: String, online: bool) -> bool:
	if not healthy: return false
	connected=false
	if account=="offline": return true
	if not online:
		# A Steam client in offline mode may still identify an established
		# account. Never send its new earnings to a different cached account.
		if Paths.valid_profile(account) and (owner!="offline" or data.xp.has(account)):
			if owner!=account:
				var offline_state := data.duplicate(true)
				offline_state.owner=account
				if not _commit(offline_state): return false
				owner=account
		return true
	if not Paths.valid_profile(account): return false
	if owner!=account or data.xp.has("offline") or data.loot.has("offline") or data.xp.get(account,EMPTY).pending>0:
		var next := data.duplicate(true)
		var row: Dictionary = next.xp.get(account,EMPTY.duplicate(true))
		if next.xp.has("offline"):
			if not _merge(row,next.xp.offline): return false
			next.xp.erase("offline")
		if next.loot.has("offline"):
			var local: Dictionary=next.loot.offline
			var bag: Dictionary=next.loot.get(account,{"owned":{},"receipts":[],"pending":[]})
			for slot in local.owned:
				var owned: Array=bag.owned.get(slot,[])
				for item in local.owned[slot]:
					if item not in owned: owned.append(item)
				bag.owned[slot]=owned
			for receipt in local.receipts:
				if receipt not in bag.receipts: bag.receipts.append(receipt)
			bag.pending.append_array(local.pending)
			next.loot[account]=bag
			next.loot.erase("offline")
		row.pending=0
		next.xp[account]=row
		next.owner=account
		if not _commit(next): return false
		owner=account
	connected=true
	return true

func balance(id := "") -> Dictionary:
	_mutex.lock()
	var row: Dictionary = data.get("xp",{}).get(owner if id=="" else id,EMPTY).duplicate(true)
	_mutex.unlock()
	return row

func grant(id: String, receipt: String, amount: int) -> Dictionary:
	_mutex.lock()
	var result := _award(id,receipt,amount)
	_mutex.unlock()
	return result

func _award(id: String, receipt: String, amount: int) -> Dictionary:
	if not healthy or not Paths.valid_profile(id): return {"ok":false,"awarded":0}
	var next := data.duplicate(true)
	var row: Dictionary = next.xp.get(id,EMPTY.duplicate(true))
	if receipt.is_empty() or receipt in row.claims or amount<=0:
		return {"ok":true,"total":row.total,"awarded":0}
	var delta := mini(amount,CAP-row.total)
	row.total+=delta
	if not connected or id!=owner: row.pending+=delta
	row.claims.append(receipt)
	if row.claims.size()>256: row.claims.pop_front()
	next.xp[id]=row
	if not _commit(next): return {"ok":false,"awarded":0}
	return {"ok":true,"total":row.total,"awarded":delta}

func inventory(id: String) -> Dictionary:
	_mutex.lock()
	var result: Dictionary = data.get("loot",{}).get(id,{}).duplicate(true)
	_mutex.unlock()
	return result

func save_section(section: String, id: String, contents: Dictionary) -> bool:
	if not healthy: return false
	_mutex.lock()
	var next := data.duplicate(true)
	if section=="wardrobe": next.wardrobe=contents.duplicate(true)
	else: next.loot[id]=contents.duplicate(true)
	var ok := _commit(next)
	_mutex.unlock()
	return ok
