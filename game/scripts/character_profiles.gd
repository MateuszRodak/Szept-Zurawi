extends RefCounted

const C=preload("res://scripts/catalog.gd")
const SAVE_SUFFIXES=[".tmp",".v03",".pre_survival",""]
var folder="user://"
var pending={}

func registry():
	return folder+"display.cfg"

func hero_path(key):
	return folder+"hero-"+key.sha256_text()+".json"

func revision(config):
	return config.get_value("game","roster_revision",0)

# Client preferences and server deletions share the same local registry.
func update_registry(operation):
	var lock=registry()+".lock"
	if DirAccess.make_dir_absolute(lock)!=OK: return false
	var result=operation.call()
	DirAccess.remove_absolute(lock)
	return result

func write(config):
	return update_registry(write_locked.bind(config))

func write_locked(config):
	var current=ConfigFile.new()
	if FileAccess.file_exists(registry()):
		if current.load(registry())!=OK or revision(current)!=revision(config): return false
	var previous=revision(config)
	if current.get_value("game","profiles",{})!=config.get_value("game","profiles",{}):
		config.set_value("game","roster_revision",previous+1)
	var temp=registry()+".new"
	if config.save(temp)==OK and DirAccess.rename_absolute(temp,registry())==OK: return true
	config.set_value("game","roster_revision",previous)
	return false

func registered(config,key,title):
	if key.is_empty() or key.length()>64 or title.is_empty() or title.length()>14: return false
	var roster=config.get_value("game","profiles",{})
	return roster is Dictionary and roster.get(title)==key and roster.values().count(key)==1

func inspect(id,users,key,title,config):
	if users.has(id) or config.load(registry())!=OK or not registered(config,key,title): return 0
	var path=hero_path(key)
	for actor in users.values():
		if actor.path==path: return 0
	# A freshly created character has no server file until first login.
	if not FileAccess.file_exists(path): return 1
	var data=JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary or data.get("title")!=title or not data.has("xp"): return 0
	return C.level(int(data.xp))

func preview(id,users,key,title):
	pending.erase(id)
	var level=inspect(id,users,key,title,ConfigFile.new())
	if level:
		pending[id]={"key":key,"title":title,"level":level,"until":Time.get_ticks_msec()+120000}
	return level

func remove(id,users,typed):
	var request=pending.get(id)
	pending.erase(id)
	if not request or typed!=request.title or Time.get_ticks_msec()>request.until: return false
	return update_registry(remove_locked.bind(id,users,request))

func remove_locked(id,users,request):
	var config=ConfigFile.new()
	var key=request.key
	var typed=request.title
	if inspect(id,users,key,typed,config)!=request.level: return false
	var roster=config.get_value("game","profiles")
	var records=config.get_value("game","records",{})
	if not records is Dictionary: return false
	roster.erase(typed)
	records.erase(typed)
	config.set_value("game","profiles",roster)
	config.set_value("game","records",records)
	if not roster.has(config.get_value("game","selected","")):
		config.set_value("game","selected",roster.keys().front() if roster else "")
	for section in ["plans","tracking","blueprints","variants","quick","guides","knowledge"]:
		var index=key if section in ["quick","guides","knowledge"] else typed
		if config.has_section_key(section,index): config.erase_section_key(section,index)
	config.set_value("game","roster_revision",revision(config)+1)
	var temp=registry()+".new"
	if config.save(temp)!=OK: return false
	# Stage only files belonging to this key. Restore them if the registry cannot be replaced.
	var staged=[]
	var path=hero_path(key)
	for suffix in SAVE_SUFFIXES:
		var file=path+suffix
		if not FileAccess.file_exists(file): continue
		if FileAccess.file_exists(file+".removing") or DirAccess.rename_absolute(file,file+".removing")!=OK:
			restore(staged,temp)
			return false
		staged.append(file)
	if DirAccess.rename_absolute(temp,registry())!=OK:
		restore(staged,temp)
		return false
	for file in staged:
		if DirAccess.remove_absolute(file+".removing")!=OK:
			push_error("Nie udało się usunąć pliku wycofanej postaci")
			return false
	return true

func restore(staged,temp):
	for file in staged: DirAccess.rename_absolute(file+".removing",file)
	DirAccess.remove_absolute(temp)
