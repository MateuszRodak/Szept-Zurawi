extends "res://scripts/campaign.gd"
const C=preload("res://scripts/catalog.gd")
const Forge=preload("res://scripts/forge.gd")
const Book=preload("res://scripts/bestiary.gd")
const Orders=preload("res://scripts/commissions.gd")
var generator=Orders.new()
const SAVE_FIELDS=["barnaba","clues","origins","level","completed","orb_used","trust","errands","imprints","toll","echo_job","records","eggs","support","support_ready","seal_quest","style_lore","charges","orb_xp","passive","orb_open","orb","special","special_ready","fervor_end","brake_end","judgment_end","judgment_ready","species","knowledge","quality","regions","materials","wanted","mastered","stock","stock_seq","bestiary","ranks","smith_seq","dispatch","skills","kit","offer","locks","revision","xp","gold","bag","qty","gear","quests","title","chapter","look","pathway","delivery","trained","satiety","ready_at","hp","harvest","herbal"]
var characters=preload("res://scripts/character_profiles.gd").new()
var users={}
var events=[]
var persistent=true
var next_drop=0
var now=0.
func note(id,msg):
	events.append([id,msg])

func add(id,key,title):
	var path=characters.hero_path(key)
	var u={"barnaba":0,"clues":0,"trust":[0,0,0,0,0],"errands":[-1,-1,-1,-1,-1,-1,-1,-1,-1,-1],"toll":0,"echo_job":0,"records":0,"eggs":[0,0],"support":-1,"support_ready":0.,"aura":0.,"riposte":0.,"claw":0.,"evaded":false,"seal_quest":0,"style_lore":{},"passive":0,"orb_open":0,"orb":0,"special":0,"special_ready":0.,"fervor_end":0.,"brake_end":0.,"brake":0.,"slow":0.,"fervor":0.,"stock":[],"stock_seq":0,"bestiary":Book.empty(),"dispatch":0,"skills":[-1,-1,-1,-1,-1],"kit":[0,0,0,0,0],"regions":[0],"order_book":Orders.Journal.new(),"order_delta":{},"materials":{},"wanted":[],"task":{},"locks":0,"offer":[],"revision":0,"queued":-1,"satiety":100.,"ready_at":0.,"herbal":0,"harvest":0.,"bandage":0.,"peace":5.,"fraction":0.,"focus":-1,"auto_enabled":false,"delivery":0,"trained":0,"practice":0.,"outside":0.,"pathway":0,"look":-1,"path":path,"title":title,"hp":120,"maxhp":120,"sp":100.,"xp":0,"gold":0,"bag":[],"qty":[],"gear":[],"quests":[],"chapter":0,"cd":[0.,0.,0.,0.,0.],"lock":0.,"combo":0,"chain":0.,"block":false,"roll":0.,"dead":0.,"pose":0,"flash":0.,"loot":[],"rest":0.,"guard":false,"broken":0.,"dash":Vector2.ZERO,"attack":{},"armor":0,"power":0,"level":1,"stance":0.}
	for extra in EXTRA_ERRANDS.values():
		while u.errands.size()<=extra.slot: u.errands.append(-1)
	u.origins={}
	u.completed=[]
	u.orb_used=0
	u.quests.resize(MAIN.size())
	u.quests.fill(0)
	for field in ["bag","qty","gear"]:
		u[field].resize(C.SLOTS.size() if field=="gear" else 30)
		u[field].fill(0)
	u.quality=[]
	u.quality.resize(u.bag.size()+u.gear.size())
	u.quality.fill(0)
	u.charges=[]
	u.charges.resize(30)
	u.charges.fill(0)
	u.orb_xp=0
	u.imprints=0
	u.species=[]
	u.species.resize(Book.VARIANTS.size())
	u.species.fill(0)
	u.knowledge={}
	u.cd_span={}
	u.cd.resize(C.JUDGMENT_SLOT+1)
	u.judgment=0.
	u.judgment_end=0.
	u.judgment_ready=0.
	u.critical_serial=0
	u.swing_wind=0.
	u.casting=""
	u.location={}
	u.mastered=[]
	u.mastered.resize(C.D.size())
	u.mastered.fill(0)
	u.stock.resize(C.D.size())
	u.stock.fill(0)
	u.ranks=[]
	u.ranks.resize(u.bag.size()+u.gear.size())
	u.ranks.fill(0)
	u.smith_seq=0
	u.gear[0]=1
	var old_orders=null
	var migrate=false
	var resumed=false
	var old_route=false
	var old_errands=false
	var old_training=false
	if persistent and FileAccess.file_exists(path):
		var saved=JSON.parse_string(FileAccess.get_file_as_string(path))
		if not saved is Dictionary or not saved.has_all(["xp","gold","bag","gear","quests","title"]): return false
		if not saved.bag is Array or not saved.gear is Array or not saved.quests is Array: return false
		if saved.get("location") is Dictionary: u.location=saved.location
		if saved.get("cd_span") is Dictionary:
			for clock in C.CAST_CLOCKS.values():
				var duration=saved.cd_span.get(str(clock.slot))
				if duration is float and duration>0: u.cd_span[clock.slot]=duration
		var size=saved.bag.size()
		if size<30 or size>42 or (saved.gear.size()!=2 and (saved.gear.size()<11 or saved.gear.size()>C.SLOTS.size())): return false
		resize_pack(u,size)
		var version=int(saved.get("version",0))
		if saved.has("version") and version not in [4,5,6,7,8,9,10]: return false
		if version==10:
			if not generator.restore(u.order_book,saved.get("commissions")): return false
		else:
			migrate=true
			old_orders={}
			if version==9:
				if not saved.get("commissions") is Dictionary: return false
				old_orders=saved.commissions
			var region=int(u.location.get("region",0))
			if region>0 and region<Orders.Hex.CELLS.size(): u.regions.append(region)
		old_route=version<6
		old_errands=version<7
		old_training=version<8
		if not old_training and not saved.has_all(["skills","kit"]): return false
		if old_training: u.skills.fill(0)
		if saved.has("chapter"):
			if version==0 or not saved.get("qty") is Array or saved.qty.size()!=size: return false
			if old_route and saved.quests.size()!=6: return false
			if not old_route and not (16<=saved.quests.size() and saved.quests.size()<=MAIN.size()): return false
		if not old_route and not saved.has_all(["chapter","trust","errands"]): return false
		resumed=version>=5
		if not resumed and not FileAccess.file_exists(path+".pre_survival") and DirAccess.copy_absolute(path,path+".pre_survival")!=OK: return false
		for field in SAVE_FIELDS:
			if not saved.has(field): continue
			if field in ["regions","completed"]:
				if not saved[field] is Array: return false
				for region in saved[field]:
					if int(region) not in range(Orders.Hex.CELLS.size()): return false
					if int(region) not in u[field]: u[field].append(int(region))
				continue
			if field=="origins":
				if not saved.origins is Dictionary: return false
				for key_id in saved.origins:
					if not saved.origins[key_id] is Array: return false
					u.origins[key_id]=[]
					for region in saved.origins[key_id]:
						if int(region) in range(Orders.Hex.CELLS.size()): u.origins[key_id].append(int(region))
				continue
			if field=="materials":
				if not saved.materials is Dictionary: return false
				for key_id in saved.materials:
					var sources=saved.materials[key_id]
					if not sources is Array or not sources.all(func(x): return x is String): return false
					if not C.material(int(key_id)): continue
					u.materials[key_id]=[]
					for source in sources: learn_material(u,int(key_id),source)
					if u.materials[key_id]!=sources: migrate=true
				continue
			if field=="wanted":
				if not saved.wanted is Array: return false
				for value in saved.wanted:
					var item=int(value)
					if u.materials.has(str(item)) and item not in u.wanted: u.wanted.append(item)
				continue
			if field=="errands":
				var minimum=5 if old_errands else 6 if old_training else PICK_SLOT+LESSONS.size()
				if not saved[field] is Array or saved[field].size()<minimum or saved[field].size()>u.errands.size(): return false
			if field in ["trust","skills","kit"] and (not saved[field] is Array or saved[field].size()!=5): return false
			if field=="imprints":
				var mask=saved.imprints
				if mask is Dictionary:
					u.imprints=0
					for item in C.effect_owner:
						var page=str((item-Book.FIRST_IMPRINT)/53)
						if typeof(mask.get(page,0)) not in [TYPE_INT,TYPE_FLOAT]: return false
						if Book.knows(mask,item): u.imprints=Book.learn(u.imprints,item)
					continue
				if typeof(mask) not in [TYPE_INT,TYPE_FLOAT] or mask<0 or (int(mask) & ~(C.imprint_mask|C.retired_mask))!=0 or mask!=int(mask): return false
			if field=="eggs" and (not saved.eggs is Array or saved.eggs.size()!=C.MAX_EGG_SLOTS): return false
			if field=="style_lore":
				if not saved.style_lore is Dictionary: return false
				for key_id in saved.style_lore:
					var v=saved.style_lore[key_id]
					if typeof(v) not in [TYPE_INT,TYPE_FLOAT] or v!=int(v) or v< -1: return false
					u.style_lore[key_id]=int(v)
				continue
			if field=="knowledge":
				if not saved.knowledge is Dictionary: return false
				u.knowledge=saved.knowledge
				continue
			if field=="quality" and (not saved.quality is Array or saved.quality.size()!=size+maxi(11,saved.gear.size())): return false
			if field=="ranks" and (not saved.ranks is Array or saved.ranks.size()!=size+maxi(11,saved.gear.size())): return false
			if field=="mastered":
				if not saved.mastered is Array or saved.mastered.size()>u.mastered.size(): return false
				for value in saved.mastered:
					if typeof(value) not in [TYPE_INT,TYPE_FLOAT] or value!=int(value) or value<0 or value>C.CHANCES.size(): return false
			if field=="stock":
				if not saved.stock is Array or saved.stock.size()>u.stock.size(): return false
				for k in saved.stock.size():
					var q=saved.stock[k]
					if typeof(q) not in [TYPE_INT,TYPE_FLOAT] or q<0 or int(q)!=q or q>9007199254740991 or (q>0 and not C.material(k)): return false
			if field in ["bestiary","species"]:
				if not saved[field] is Array or saved[field].size()>u[field].size(): return false
				for count in saved[field]:
					if typeof(count) not in [TYPE_INT,TYPE_FLOAT] or count<0 or int(count)!=count: return false
			if field=="offer":
				if not saved.offer is Array or saved.offer.size() not in [0,Forge.COUNT]: return false
				for value in saved.offer:
					var item=int(value)
					if not Forge.RECIPES.has(item) or item in u.offer: return false
					u.offer.append(item)
			elif u[field] is Array:
				for i in mini(u[field].size(),saved[field].size()):
					u[field][i]=int(saved[field][i])
			elif field in ["support_ready","special_ready","fervor_end","brake_end","judgment_end","judgment_ready","satiety","ready_at","harvest"]: u[field]=float(saved[field])
			else: u[field]=str(saved[field]) if field=="title" else int(saved[field])
		if u.barnaba<0 or u.barnaba>Barnaba.DONE or u.clues & ~Barnaba.all_clues: return false
		if not saved.has("completed"):
			u.level=C.saved_level(saved)
			migrate=true
		if u.level<1 or u.level>C.level(u.xp): return false
		if not saved.has("hex_map"): migrate_surveys(u)
		if not saved.has("chapter"):
			# Preserve legacy possessions and progress. Start the new story at the first missing step.
			if not FileAccess.file_exists(path+".v03") and DirAccess.copy_absolute(path,path+".v03")!=OK: return false
			var old=saved.quests
			if old.size()!=5: return false
			for i in 6: u.quests[i]=[int(old[0]),mini(2,int(old[1])),int(old[4]),mini(3,int(old[2])),0,0][i]
			while u.chapter<6 and u.quests[u.chapter]>=MAIN[u.chapter][2]: u.chapter+=1
			for i in u.bag.size(): u.qty[i]=int(u.bag[i]!=0)
			if u.gear[1]==4:
				u.gear[10]=4
				u.gear[1]=0
			if u.chapter==0: give(u,26)
		if not resumed:
			var kept=false
			for i in u.bag.size():
				if u.bag[i]!=17: continue
				if u.qty[i]<1 or u.qty[i]>20: return false
				u.gold+=7*(u.qty[i]-int(not kept))
				u.qty[i]=int(not kept)
				if kept: u.bag[i]=0
				kept=true
			if u.chapter and not kept: give(u,17)
		for j in 5:
			if u.kit[j] not in [0,61+j,66+j] or u.skills[j]<(0 if old_training else -1): return false
		for k in u.bag+u.gear:
			if k<0 or k>=C.D.size(): return false
		if saved.get("bestiary",[]).size()==3:
			var total=u.bestiary[0]
			if u.species[0]+u.species[4]==total:
				u.bestiary[0]=u.species[0]
				u.bestiary[3]=u.species[4]
		# Older saves combined regular and mining goblins in slot 1. The miner
		# style also counts foremen. Split only when both counters are available.
		var recorded=saved.get("species",[]).size()
		for kind in [0,1,5,2,7,8]:
			if kind>=recorded:
				# Without a species history we cannot attribute mixed goblin wins.
				if kind==1 and u.bestiary[Book.Attribute.MINER]>0: continue
				# This historical roster predates multi-style variants.
				var legacy={2:Book.Attribute.WARRIOR,7:Book.Attribute.SHIELD,8:Book.Attribute.SPEAR}
				u.species[kind]=u.bestiary[legacy.get(kind,Book.family(kind))]
		if recorded<=Book.MINING_GOBLIN and recorded>3 and saved.get("bestiary",[]).size()>Book.Attribute.MINER:
			var miners=u.bestiary[Book.Attribute.MINER]-u.species[3]
			if miners>0 and miners<=u.species[1]:
				u.species[Book.MINING_GOBLIN]=miners
				u.species[1]-=miners
		if saved.get("bestiary",[]).size()<=Book.Attribute.MINER+1:
			u.bestiary[Book.Attribute.CLAWS]=maxi(u.bestiary[Book.Attribute.BEAR],u.species[4]+u.species[6])
		if not saved.has("egg_lore") and not saved.has("style_lore"):
			# Only the three historically rank-gated abilities are grandfathered.
			for legacy in [[5,3,"guard"],[6,11,"riposte"],[7,6,"trip"]]:
				if Book.level(u.bestiary[legacy[0]])>=legacy[1]: u.style_lore[legacy[2]]=-1
		if not saved.has("egg_lore"): C.migrate_style_lore(u)
		migrate=not saved.has("mastered")
		# Only an unclaimed reward has provenance. Bag and belt entries have none.
		if u.echo_job in C.EGGS or C.retired_price(u.echo_job):
			u.echo_job=2
			migrate=true
		if u.imprints is int and u.imprints & C.retired_mask:
			u.imprints&=~C.retired_mask
			migrate=true
		# Redeem bag and belt items in the same save, even with no free slots.
		for i in u.eggs.size():
			var item=u.eggs[i]
			if item not in C.RETIRED_ECHO: continue
			if u.eggs.count(item)>1: return false
			u.gold+=C.retired_price(item)
			u.eggs[i]=0
			migrate=true
		for i in u.bag.size():
			var refund=C.retired_price(u.bag[i])
			if not refund: continue
			if u.qty[i]!=1 or u.quality[i] or u.ranks[i] or u.charges[i]: return false
			u.gold+=refund
			u.bag[i]=0
			u.qty[i]=0
			migrate=true
		var equipment=u.bag+u.gear
		for i in equipment.size():
			if absi(u.quality[i])>100 or (u.quality[i]!=0 and equipment[i] not in C.WEAPONS): return false
			if u.ranks[i]<0 or u.ranks[i]>C.CHANCES.size(): return false
			if u.ranks[i] and C.D[equipment[i]][1]<0: return false
			# Before direct crafting, only successful merges produced ranked gear.
			if not saved.has("mastered") and u.ranks[i]>0:
				u.mastered[equipment[i]]=maxi(u.mastered[equipment[i]],u.ranks[i])
		if capacity(u)!=size: return false
		if not MAIN.has(u.chapter) or u.gold<0 or u.xp<0: return false
		if version<9:
			for field in ["tickets","requests","orders","tallies"]:
				if saved.has(field) and (not saved[field] is Array or saved[field].size()<5): return false
			# Only hunts used counters. Deliveries are evaluated from the bag.
			if saved.has_all(["orders","requests","tallies"]) and saved.orders[1]==1:
				var hunt=int(-saved.requests[1])
				if hunt in [1,2,3]: old_orders[str(400+hunt)]=[maxi(0,int(saved.tallies[1])),0]
			migrate=true
		if old_route:
			if u.chapter>6: return false
			migrate_campaign(u,saved)
		if old_errands and u.chapter==8 and u.kit[0]:
			u.quests[8]=MAIN[8][2]
			u.chapter=next_story_step(8,u.quests)
		for job in MENTORS.size():
			var owner=MENTORS[job]
			var slot=PICK_SLOT+job
			if old_training:
				# Preserve old implicit rank 1, tools, XP and requests already in progress.
				var advanced=u.trust[owner]>1 or (u.trust[owner]>0 and u.errands[owner]>=0)
				if job==0: advanced=passed(u,8)
				if job==2:
					advanced=u.herbal>0 or u.trust[owner]>0 or u.errands[owner]>=0
					# The old yarrow request was accepted without a sickle.
					if advanced and not u.kit[job]: u.kit[job]=61+job
				if u.kit[job] or u.skills[job]>0 or advanced: u.errands[slot]=TRAINED
			if u.errands[slot]<TRAINED or (u.errands[slot]==TRAINED and u.skills[job]<0): return false
		for j in LINES.size():
			if u.trust[j]<0 or u.trust[j]>LINES[j].size() or u.errands[j]< -1: return false
		for i in u.gear.size():
			if u.gear[i] and C.D[u.gear[i]][1]!=i: return false
		for i in u.bag.size():
			if (u.bag[i]==0)!=(u.qty[i]==0) or u.qty[i]<0 or u.qty[i]>C.bag_stack(u,u.bag[i]): return false
		if reconcile_story_items(u): migrate=true
		var silver=u.knowledge.get(str(C.SILVER_FUR),{})
		if silver is Dictionary:
			for source in silver.keys():
				if source.begins_with("skin:"):
					silver.erase(source)
					migrate=true
			if not silver: u.knowledge.erase(str(C.SILVER_FUR))
		# Inventory confirms possession, never how an item was obtained.
		for item in u.bag: learn_material(u,item)
		for item in u.stock.size():
			if u.stock[item]>0: learn_material(u,item)
		if version<9:
			# Surveys and potential drops did not prove receipt. Skinning and
			# workshop discoveries were recorded only after successful work.
			for key_id in u.knowledge:
				if not str(key_id).is_valid_int(): continue
				for source in u.knowledge[key_id]:
					if source in ["bench","foundry"] or source.begins_with("skin:"):
						learn_material(u,int(key_id),source)
					elif source.begins_with("job:"):
						# Nearby surveys could add a base resource, never its rare variant.
						var item=int(key_id)
						var variant=(item in C.WOODS and item!=C.WOOD) or (item in C.FISHES and item!=C.FISH)
						if variant or u.materials.has(key_id): learn_material(u,item,source)
	else:
		u.quality[30]=C.roll_quality()
		give(u,26)
	if u.orb_xp<0 or u.orb_xp>C.GEM_XP.back() or (u.orb_xp and not u.orb): return false
	for j in u.bag.size():
		if u.charges[j]<0 or u.charges[j]>C.GEM_XP.back() or (u.charges[j] and u.bag[j] not in C.ORBS): return false
	if u.orb_open not in [0,1] or (u.orb and (not u.orb_open or u.orb not in C.ORBS)): return false
	if u.passive<0 or u.passive>=C.PASSIVES.size() or (u.passive and u.level<C.PASSIVE_LEVEL): return false
	for egg in u.eggs:
		if egg and (not C.belt_egg(egg) or u.eggs.count(egg)>1): return false
	# Recover legacy eggs placed in unavailable pockets. With a full bag the
	# original item stays in a locked pocket and can be retrieved later.
	var moved_eggs=false
	var restored=u.duplicate(true)
	if return_inactive_eggs(restored) and restored.eggs!=u.eggs:
		u=restored
		moved_eggs=true
	if u.orb or u.charges.any(func(q): return q>0): u.orb_used=1
	if unlock_regions(u): migrate=true
	users[id]=u
	var stamp=Time.get_unix_time_from_system()
	if u.hp>0:
		u.brake=clampf(u.brake_end-stamp,0.,C.Skills.BRAKE.duration)
		u.judgment=clampf(u.judgment_end-stamp,0.,C.Skills.JUDGMENT.duration)
	u.cd[C.JUDGMENT_SLOT]=clampf(u.judgment_ready-stamp,0.,C.Skills.JUDGMENT.cooldown)
	recalc(u)
	if not resumed: u.hp=u.maxhp
	elif u.hp<=0: u.dead=4.
	if u.special<0 or u.special>=C.SPECIALS.size() or u.level<C.REQUIRED_LEVEL[C.SPECIALS[u.special].id]: u.special=0
	if u.support not in range(C.SUPPORT.size()) or u.level<C.REQUIRED_LEVEL[C.SUPPORT[u.support].id]: u.support=-1
	u.cd[4]=maxf(0,u.support_ready-stamp)
	u.cd[1]=maxf(0,u.special_ready-stamp)
	u.fervor=maxf(0,u.fervor_end-stamp)
	u.cd[3]=maxf(0,u.ready_at-Time.get_unix_time_from_system())
	u.satiety=clampf(u.satiety,0.,100.)
	var issued=issue_offer(u)
	if old_orders!=null: generator.migrate(u,old_orders)
	if generator.fill(u): migrate=true
	if not persistent: u.order_book.apply_changes(u)
	if persistent and (not resumed or issued or migrate or old_training or moved_eggs) and not save_user(id):
		users.erase(id)
		return false
	return true

func unlock_regions(u):
	var added=[]
	for i in Orders.Hex.CELLS.size():
		if i in u.completed: continue
		var cell=Orders.Hex.CELLS[i]
		var steps=cell.get("finale",{}).get("steps",[])
		if not cell.get("start",false) and (not steps or not steps.all(func(step): return finale_step(u,step))): continue
		u.completed.append(i)
		if i not in u.regions: u.regions.append(i)
		added.append(i)
	return added

func recalc(u):
	C.Equipment.reconcile(u)
	u.level=maxi(u.level,mini(u.completed.size(),C.level(u.xp)))
	var bonuses=C.build_stats(u.gear,u.ranks.slice(u.bag.size()),u.level,u.orb,u.passive,u.orb_xp,u.eggs,u.brake,u)
	u.passive_hit=bonuses.extra
	u.armor=bonuses.armor
	u.maxhp=bonuses.health
	u.hp=mini(u.hp,u.maxhp)
	u.power=bonuses.damage
	u.speed_bonus=bonuses.speed
	u.movement_bonus=bonuses.movement
	u.crit=bonuses.crit
	u.reduction=bonuses.block
	u.sprint_cost=11-bonuses.sprint

func return_inactive_eggs(draft):
	for pocket in range(C.egg_slots(draft.gear),draft.eggs.size()):
		var egg=draft.eggs[pocket]
		if not egg: continue
		if not give(draft,egg): return false
		draft.eggs[pocket]=0
	return true

func capacity(u):
	var slot=C.Equipment.SATCHEL
	return 30+(C.attributes(78,u.ranks[u.bag.size()+slot]).capacity if u.gear[slot]==78 else 0)

func resize_pack(u,size):
	var old=u.bag.size()
	if old-u.bag.count(0)>size: return false
	for i in range(size,old):
		if not u.bag[i]: continue
		var j=u.bag.find(0)
		for field in ["bag","qty","quality","ranks","charges"]:
			u[field][j]=u[field][i]
			u[field][i]=0
	for field in ["bag","qty","quality","ranks","charges"]:
		var tail=u[field].slice(old)
		u[field].resize(size)
		for i in range(old,size): u[field][i]=0
		u[field].append_array(tail)
	return true

func roll_upgrade(chance):
	return randi_range(1,100)<=chance

func upgrade(id,selection,sequence):
	var u=users[id]
	if sequence!=u.smith_seq or selection<0 or u.task or u.lock>0 or u.block: return
	var n=u.bag.size()
	var secondary=selection%n
	var main=selection/n%u.ranks.size()
	var k=selection/(n*u.ranks.size())
	var all=u.bag+u.gear
	if main==secondary or k<=0 or all[main]!=k or all[secondary]!=k: return
	var rank=u.ranks[main]
	if rank>=C.CHANCES.size() or rank!=u.ranks[secondary] or C.D[k][1]<0: return
	if u.qty[secondary]!=1 or (main<n and u.qty[main]!=1): return
	var draft=u.duplicate(true)
	var needs=Forge.costs(k,rank)
	for item in needs:
		for unit in needs[item]:
			if not consume(draft,item):
				note(id,"Brakuje • "+C.D[item][0])
				return
	var success=roll_upgrade(C.upgrade_chance(rank))
	take(draft,secondary)
	if success:
		draft.ranks[main]+=1
		draft.mastered[k]=maxi(draft.mastered[k],rank+1)
	if k==78 and not resize_pack(draft,capacity(draft)): return
	recalc(draft)
	if commit_event(id,draft,"upgrade",0):
		note(id,("Sukces • " if success else "Niepowodzenie • pozostaje ")+C.title(k,rank+int(success)))

func issue_offer(u):
	if not service(u,"forge") or not u.offer.is_empty(): return false
	u.offer=Forge.draw(u)
	return not u.offer.is_empty()

# Check milestones on transactions, never on a frame or map load.
func save_milestone(id,draft):
	var added=unlock_regions(draft)
	if added: recalc(draft)
	if not save_user(id,draft): return false
	for region in added: events.append([id,"region",[region,draft.completed.size()]])
	return true

func save_user(id,draft=null):
	var u=users[id] if draft==null else draft
	if not persistent:
		u.order_book.apply_changes(u)
		return true
	var data={"version":10,"hex_map":1,"egg_lore":1}
	data.commissions=u.order_book.rows if not u.order_delta else u.order_book.rows.merged(u.order_delta,true)
	if u.hp>0 and u.location: data.location=u.location
	for clock in C.CAST_CLOCKS.values():
		if u.cd[clock.slot]>0 and u.cd_span.has(clock.slot):
			if not data.has("cd_span"): data.cd_span={}
			data.cd_span[str(clock.slot)]=u.cd_span[clock.slot]
	for field in SAVE_FIELDS: data[field]=u[field]
	var file=FileAccess.open(u.path+".tmp",FileAccess.WRITE)
	if not file:
		note(id,"Błąd zapisu profilu")
		return false
	var bytes=JSON.stringify(data).to_utf8_buffer()
	var written=file.store_buffer(bytes)
	file.flush()
	var complete=written and file.get_error()==OK and file.get_length()==bytes.size()
	file.close()
	if not complete or DirAccess.rename_absolute(u.path+".tmp",u.path)!=OK:
		note(id,"Nie zapisano postępu")
		return false
	u.order_book.apply_changes(u)
	return true

func room_for(u,k):
	var free=0
	var limit=C.bag_stack(u,k)
	for i in u.bag.size():
		if u.bag[i] in [0,k]: free+=maxi(0,limit-u.qty[i])
	return free

static func learn_material(u,k,source="",point=null):
	if not C.material(k): return
	var key=str(k)
	if not u.materials.has(key): u.materials[key]=[]
	if source.begins_with("site:"): source=Orders.T.site_source(int(source.get_slice(":",1)))
	if source and source not in u.materials[key]: u.materials[key].append(source)
	if point!=null and source:
		var receipt=key+":"+source
		var region=Orders.Hex.region(point)
		if not u.origins.has(receipt): u.origins[receipt]=[]
		if region not in u.origins[receipt]: u.origins[receipt].append(region)

func search_material(id,k,enabled):
	var u=users[id]
	if not u.materials.has(str(k)) or (k in u.wanted)==enabled: return
	var d=u.duplicate(true)
	if enabled: d.wanted.append(k)
	else: d.wanted.erase(k)
	if save_user(id,d): u.merge(d,true)

func give(u,k,qty=1,rolled=null,source=""):
	if qty<=0 or k<=0 or k>=C.D.size() or C.retired_price(k): return false
	if room_for(u,k)<qty: return false
	var limit=C.bag_stack(u,k)
	for pass_id in [k,0]:
		for i in u.bag.size():
			if u.bag[i]!=pass_id: continue
			var n=mini(qty,limit-u.qty[i])
			if n<=0: continue
			if k in C.WEAPONS: u.quality[i]=C.roll_quality() if rolled==null else rolled
			u.bag[i]=k
			u.qty[i]+=n
			qty-=n
			if qty==0:
				learn_material(u,k,source)
				return true
	return false

func take(u,i):
	if u.bag[i] in C.ORBS:
		u.charges[i]=0
		u.smith_seq+=1
	u.qty[i]-=1
	if not u.qty[i]:
		if C.D[u.bag[i]][1]>=0 and u.has("ranks"):
			u.quality[i]=0
			u.ranks[i]=0
			u.smith_seq+=1
		u.bag[i]=0

func gain(id,xp,gold):
	var u=users[id]
	var old=u.level
	var earned=credit(u,xp,gold)
	if earned and u.xp>=C.threshold(u.level+1): note(id,"Pasek PD pełny • Ukończ kolejną krainę, by awansować")
	if u.level>old:
		note(id,"Poziom %d • +8 HP%s"%[u.level," • 1  Ciężki cios" if u.level==2 else " • nowe towary u Ruty"])

	return earned

# Apply events to the same draft as the underlying transaction.
func credit(d,xp,gold):
	var ceiling=C.threshold(maxi(d.level,d.completed.size())+1)
	var earned=clampi(ceiling-d.xp,0,xp)
	d.xp+=earned
	d.gold+=gold
	recalc(d)
	return earned

func clear_quest_item(u,item):
	var removed=false
	for i in u.bag.size():
		if u.bag[i]==item:
			take(u,i)
			removed=true
	return removed

# A full bag at the guardian report keeps the feather in the journal.
# Readiness belongs to the current step. Earlier steps must not skip it.
func reconcile_story_items(u):
	var changed=false
	if u.trust[0]>0 or u.errands[0]>0 or passed(u,7):
		changed=clear_quest_item(u,26)
	if passed(u,5) or u.chapter==STORY_END:
		if clear_quest_item(u,MAIN[5][1]): changed=true
	elif MAIN[u.chapter][0]=="handover" and u.quests[u.chapter]<MAIN[u.chapter][2]:
		u.quests[u.chapter]=MAIN[u.chapter][2]
		changed=true
	return changed

func advance_story(d,event,target,messages):
	var step=d.chapter
	var row=MAIN[step]
	if step==STORY_END: return
	if event=="report":
		if reporter(d)!=target or target<0: return
	else:
		if row[0]!=event or row[1]!=target or reporter(d)>=0: return
		if event=="help": d.quests[step]=d.trust.filter(func(n): return n>0).size()
		else: d.quests[step]+=1
		if d.quests[step]<row[2]: return
		if reporter(d)>=0:
			messages.append(READY+" • "+resident_name(reporter(d)))
			return
	var earned=credit(d,row[3],row[4])
	messages.append("%s • +%d PD • +%d [coin]"%[story_title(step),earned,row[4]])
	if step==0:
		d.delivery=1
		d.errands[0]=0
		if d.herbal==1: d.errands[4]=0
	if step==4 and not passed(d,5) and MAIN[5][1] not in d.bag:
		if give(d,MAIN[5][1]): messages.append("Zachowaj pióro do powrotu po sygnale dzwonu")
		else: messages.append("Torba pełna • pióro zabezpieczono w dzienniku")
	if step==15 and passed(d,5): d.toll=3
	if step==5:
		d.toll=3
	d.chapter=next_story_step(step,d.quests)
	reconcile_story_items(d)
	if story_target(d,"bell")==4: d.toll=1
	if MILESTONES.has(step): messages.append("Odblokowano • "+MILESTONES[step])
	issue_offer(d)

func finish_side(d,owner,messages):
	var row=side(d,owner)
	var slot=side_slot(d,owner)
	var level=side_stage(d,owner)
	var extra=extra_errand(d,owner)
	d.errands[slot]=-1
	if extra:
		d.errands[slot]=TRAINED
		messages.append(extra.report)
	elif slot>=PICK_SLOT:
		var job=slot-PICK_SLOT
		d.errands[slot]=TRAINED
		d.skills[job]=maxi(0,d.skills[job])
		if not d.kit[job]: d.kit[job]=61+job
		messages.append("Odblokowano • "+preload("res://scripts/resources.gd").JOBS[job]+" • "+C.D[d.kit[job]][0])
	else:
		d.trust[owner]+=1
		if owner==4 and level==0: d.herbal=2
		if not level: messages.append("Odblokowano • "+FIRST_SERVICE[owner])
		if contracts(d,owner): messages.append("Odblokowano zlecenia • "+resident_name(owner))
	var earned=credit(d,SIDE_XP[level],SIDE_GOLD[level])
	messages.append("%s • +%d PD • +%d [coin]"%[row[4],earned,SIDE_GOLD[level]])

func campaign_event(d,event,target):
	var messages=[]
	if event=="hand_in":
		finish_side(d,target,messages)
	else:
		for owner in LINES.size():
			if not doing(d,owner,event): continue
			var row=side(d,owner)
			if row[1]!=target: continue
			d.errands[side_slot(d,owner)]+=1
			if ready_side(d,owner):
				if owner==0 and event=="talk": clear_quest_item(d,26)
				messages.append(READY+" • "+resident_name(owner))
	advance_story(d,event,target,messages)
	if d.chapter==7: advance_story(d,"help",0,messages)
	if d.chapter==8 and trained_for(d,0) and d.kit[0]: advance_story(d,"kit",61,messages)
	return messages

func commit_event(id,d,event,target):
	# A craft or purchase can also earn a quest reward in this transaction.
	var paid=users[id].gold-d.gold
	var messages=campaign_event(d,event,target)
	if paid>0: messages.append("Wydano • −%d [coin]"%paid)
	if event=="hand_in" and contracts(d,target) and not d.order_book.rows.has(target):
		d.order_delta[target]=generator.draw(generator.options(generator.pool(d)),1)
	if not save_milestone(id,d): return false
	var u=users[id]
	var previous=u.level
	if d.xp>u.xp and d.xp>=C.threshold(d.level+1): messages.append("Pasek PD pełny • Ukończ kolejną krainę, by awansować")
	# Dialogue and shop rewards may arrive in several slots in one transaction.
	if event in ["buy","hand_in","talk","report"]:
		for i in d.bag.size():
			var item=d.bag[i]
			if not item: continue
			var gained=d.qty[i]-(u.qty[i] if u.bag[i]==item else 0)
			if gained>0: item_notice(id,item,gained,d.ranks[i])
		for job in d.kit.size():
			if d.kit[job] and not u.kit[job]: item_notice(id,d.kit[job],1)
	u.merge(d,true)
	for message in messages: note(id,message)
	if u.level>previous: note(id,"Poziom %d • +8 HP"%u.level)
	return true

# Per material and source, retain only surveyed 12 m sectors. Never store an exact spawn.
func survey_sector(point):
	return "%d,%d"%[roundi(point.x/12.),roundi(point.z/12.)]

func discover(u,items,source,point):
	var sector=survey_sector(point)
	var options=[]
	for k in items:
		if not C.material(k) and k not in C.FOOD: continue
		var known=u.knowledge.get(str(k),{})
		if known.has(source):
			if sector not in known[source]: known[source].append(sector)
		elif k not in options: options.append(k)
	if not options: return []
	var item=options.pick_random()
	if not u.knowledge.has(str(item)): u.knowledge[str(item)]={}
	u.knowledge[str(item)][source]=[sector]
	return [item,source]

func announce(id,discovery):
	if discovery: events.append([id,"discovery",discovery])

func eligible_loot(u,item,amount,reserve_ground=false):
	if not QUEST_DROPS.has(item): return amount
	var missing=quest_demand(u,item)-C.exact_supply(u,item,true)
	if reserve_ground:
		# A full bag must not create another copy at each kill.
		for pending in u.loot:
			if pending[1]==item and pending[4]>now: missing-=pending[2]
	return clampi(missing,0,amount)

func spawn_loot(id,p,items,source_variant=-1,grouped=false):
	var u=users[id]
	for entry in items:
		if C.retired_price(entry[0]): continue
		var item=entry[0]
		var amount=eligible_loot(u,item,entry[1],true)
		if not amount: continue
		next_drop+=1
		var quality=C.roll_quality() if item in C.WEAPONS else 0
		u.loot.append([p,item,amount,next_drop,now+120.,quality,source_variant,grouped])

func item_notice(id,k,amount,rank=0):
	events.append([id,"item",[k,amount,C.visible_title(users[id].imprints,k,rank)]])

# A kill claims only the newly rolled private tail. Manual pickup still requires
# proximity and a valid token. Commit the inventory, remainder and lore together.
func collect(id,p,token,fresh_start=-1):
	var u=users[id]
	var automatic=fresh_start>=0
	var draft=u.duplicate(true)
	var received={}
	var effects=[]
	var discoveries=[]
	var full=false
	var left=[]
	for i in draft.loot.size():
		var d=draft.loot[i]
		var skip=i<fresh_start if automatic else (token!=0 and d[3]!=token) or p.distance_to(d[0])>2.5
		if skip or d[4]<=now:
			left.append(d)
			continue
		var item=d[1]
		d[2]=eligible_loot(draft,item,d[2])
		if not d[2]: continue
		var amount=mini(d[2],room_for(draft,item))
		if amount<=0 or not give(draft,item,amount,d[5]):
			left.append(d)
			full=true
			continue
		if amount<d[2]:
			d[2]-=amount
			left.append(d)
			full=true
		if d[6]>=0:
			var variant=d[6]
			learn_material(draft,item,"enemy:"+str(variant),d[0])
			# Source hints must agree with the catalogue even when pickup is delayed.
			var discovery=discover(draft,[item],"mob:"+str(Book.VARIANTS[variant].kind),d[0])
			if discovery: discoveries.append(discovery)
			draft.order_book.record(draft,"loot",item,amount,"",d[3])
		elif item==38 and d[0]==C.PATCH:
			learn_material(draft,item,"meadow")
			draft.order_book.record(draft,"gather",item,amount,"",d[3])
		received[item]=received.get(item,0)+amount
		if C.sealed(draft.imprints,item) and C.imprint_matches_variant(item,d[6],d.size()>7 and d[7]):
			draft.imprints=Book.learn(draft.imprints,item)
			var effect=C.imprint_type(item)
			var label="Nowa cecha" if effect=="Cecha" else "Nowy "+effect.to_lower()
			effects.append(label+" • "+C.imprint_name(item))
	draft.loot=left
	if automatic or received:
		if not save_user(id,draft):
			note(id,"Nie zapisano odbioru • łup pozostaje na ziemi")
			return false
		u.merge(draft,true)
		for item in received: item_notice(id,item,received[item])
		for discovery in discoveries: announce(id,discovery)
		for label in effects: events.append([id,"bestiary",label])
	else:
		u.loot=left
		if not full: note(id,"Łup wygasł lub jest za daleko")
	if full: note(id,"Brak miejsca • reszta pozostaje na ziemi")
	return true

# The destination is empty or contains the same stackable item.
func move_stack(id,u,source,dest,amount):
	if amount<=0: return
	var draft=u.duplicate(true)
	draft.bag[dest]=draft.bag[source]
	draft.qty[dest]+=amount
	draft.qty[source]-=amount
	if not draft.qty[source]: draft.bag[source]=0
	draft.smith_seq+=1
	if save_user(id,draft): u.merge(draft,true)

func inventory(id,op,a,b):
	var u=users[id]
	var n=u.bag.size()
	if op in ["discard","split"]:
		# Bind confirmation to the original slot, item, stack size and equipment revision.
		if a<0 or b!=u.smith_seq or u.lock>0 or u.task: return
		var slot=a&63
		if slot>=n: return
		var amount=u.qty[slot]
		var k=u.bag[slot]
		if amount<1 or a!=C.stack_token(slot,k,amount): return
		if op=="split":
			if amount<2 or C.bag_stack(u,k)==1: return
			var empty=u.bag.find(0)
			if empty<0:
				note(id,"Zwolnij miejsce na drugi stos")
				return
			move_stack(id,u,slot,empty,amount/2)
			return
		if not C.discardable(k): return
		if k in C.WEAPONS and not u.gear[0] and C.D[k][2]<=u.level:
			var spare=false
			for i in n:
				if i!=slot and u.bag[i] in C.WEAPONS and C.D[u.bag[i]][2]<=u.level: spare=true
			if not spare:
				note(id,"Zachowaj ostatnią broń na szlak")
				return
		var draft=u.duplicate(true)
		var title=C.visible_title(u.imprints,k,u.ranks[slot])+C.quantity(amount)
		for j in amount: take(draft,slot)
		draft.smith_seq=u.smith_seq+1
		if save_user(id,draft):
			u.merge(draft,true)
			note(id,"Wyrzucono • "+title)
		return
	if op=="use" and b==C.SEAL:
		if a<0 or a>=n or u.bag[a]!=b or u.qty[a]!=1 or u.orb_open or u.seal_quest==3 or u.lock>0: return
		var draft=u.duplicate(true)
		take(draft,a)
		draft.orb_open=1
		if draft.seal_quest==1:
			draft.orb_open=0
			draft.seal_quest=3
		recalc(draft)
		if save_user(id,draft):
			u.merge(draft,true)
			note(id,READY+" • Witosz" if draft.seal_quest==3 else "Odblokowano miejsce na Żurawit")
		return
	var orb_slot=u.ranks.size()
	if op=="swap" and maxi(a,b)>orb_slot:
		var pocket=maxi(a,b)-orb_slot-1
		var slot=mini(a,b)
		if pocket>=u.eggs.size() or slot<0 or slot>=n or u.lock>0 or u.block: return
		var item=u.bag[slot]
		if item and pocket>=C.egg_slots(u.gear):
			note(id,"Załóż pas z wolną kieszenią na jajo")
			return
		if item and (not C.belt_egg(item) or item in u.eggs or u.qty[slot]!=1): return
		if not item and not u.eggs[pocket]: return
		var draft=u.duplicate(true)
		draft.bag[slot]=u.eggs[pocket]
		draft.qty[slot]=int(draft.bag[slot]!=0)
		draft.eggs[pocket]=item
		draft.instinct={"opening":u.get("instinct",{}).get("opening",0.)}
		recalc(draft)
		if 86 not in draft.eggs: draft.riposte=0.
		draft.smith_seq+=1
		if save_user(id,draft): u.merge(draft,true)
		return
	if op=="swap" and orb_slot in [a,b]:
		var slot=b if a==orb_slot else a
		if slot<0 or slot>=n or not u.orb_open or u.lock>0 or u.block: return
		var item=u.bag[slot]
		if item and (item not in C.ORBS or u.qty[slot]!=1): return
		if not item and not u.orb: return
		var draft=u.duplicate(true)
		draft.bag[slot]=u.orb
		draft.qty[slot]=int(u.orb!=0)
		draft.orb=item
		if item: draft.orb_used=1
		draft.orb_xp=u.charges[slot]
		draft.charges[slot]=u.orb_xp
		draft.smith_seq+=1
		recalc(draft)
		if save_milestone(id,draft): u.merge(draft,true)
		return
	if op=="swap" and a>=0 and b>=0 and a<orb_slot and b<orb_slot and a!=b:
		if u.lock>0 or (u.block and n+2 not in [a,b]): return
		if a<n and b<n and u.bag[a]==u.bag[b] and C.bag_stack(u,u.bag[a])>1:
			move_stack(id,u,a,b,mini(u.qty[a],C.bag_stack(u,u.bag[b])-u.qty[b]))
			return
		if n+2 in [a,b] and u.gear[0] in C.TWO_HANDED:
			note(id,"Najpierw zdejmij broń dwuręczną")
			return
		var all=u.bag+u.gear
		var qty=u.qty.duplicate()
		for item in u.gear: qty.append(int(item!=0))
		for pair in [[a,b],[b,a]]:
			var k=all[pair[0]]
			if k and pair[1]>=n:
				if C.D[k][1]!=pair[1]-n: return
				if u.level<C.D[k][2]:
					note(id,"Wymagany poziom %d"%C.D[k][2])
					return
		var tmp=all[a]
		all[a]=all[b]
		all[b]=tmp
		tmp=qty[a]
		qty[a]=qty[b]
		qty[b]=tmp
		var quality=u.quality.duplicate()
		quality[a]=u.quality[b]
		quality[b]=u.quality[a]
		var ranks=u.ranks.duplicate()
		tmp=ranks[a]
		ranks[a]=ranks[b]
		ranks[b]=tmp
		if all[n] in C.TWO_HANDED and all[n+2]:
			var free=all.slice(0,n).find(0)
			if free<0:
				note(id,"Zwolnij miejsce na tarczę lub broń dwuręczną")
				return
			var other=n+2 if n in [a,b] else n
			all[free]=all[other]
			quality[free]=quality[other]
			quality[other]=0
			ranks[free]=ranks[other]
			ranks[other]=0
			qty[free]=1
			all[other]=0
			qty[other]=0
		var old_gear=u.gear
		u=u.duplicate(true)
		if a<n and b<n:
			var charge=u.charges[a]
			u.charges[a]=u.charges[b]
			u.charges[b]=charge
		u.quality=quality
		u.ranks=ranks
		u.smith_seq+=1
		u.bag=all.slice(0,n)
		u.qty=qty.slice(0,n)
		u.gear=all.slice(n)
		if u.gear[2]!=9:
			u.block=false
			u.guard=false
		if not resize_pack(u,capacity(u)):
			note(id,"Za mało miejsca w mniejszej torbie")
			return
		if u.gear[C.BELT_SLOT]!=old_gear[C.BELT_SLOT]:
			if not return_inactive_eggs(u):
				note(id,"Zwolnij miejsce w torbie na jaja z pasa")
				return
			u.instinct={"opening":u.get("instinct",{}).get("opening",0.)}
			if 86 not in C.active_eggs(u.gear,u.eggs): u.riposte=0.
		recalc(u)
		if save_user(id,u): users[id].merge(u,true)
		return
	if op=="use" and a>=0 and a<n and u.bag[a]==b:
		if b==17:
			if u.casting or u.cd[3]>0 or u.lock>0 or u.block or u.hp<=0 or u.hp>=u.maxhp:
				note(id,"Odnowienie • %d s"%ceili(u.cd[3]) if u.cd[3]>0 else "Pełne zdrowie lub trwa inna akcja")
				return
			begin_cast(u,"bandage")
		elif b in C.FOOD:
			var meal=C.meal(b,u.satiety)
			if meal[0]<=0:
				note(id,"Nie czujesz głodu")
				return
			var draft=u.duplicate(true)
			draft.satiety=meal[1]
			take(draft,a)
			if save_user(id,draft):
				u.merge(draft,true)
				note(id,"+"+C.points(meal[0])+" najedzenia" if meal[0]>=.5 else "Pełne najedzenie")
			return
		else: return
		save_user(id)

func begin_cast(u,skill):
	u.casting=skill
	var rule=C.CASTS[skill]
	u[rule.timer]=rule.time

func finish_cast(id,interrupted=false):
	var u=users[id]
	var skill=u.casting
	if not skill: return
	var rule=C.CASTS[skill]
	u.casting=""
	u[rule.timer]=0.
	if rule.timer=="lock": u.pose=0
	var stamp=Time.get_unix_time_from_system()
	u.cd[rule.slot]=C.cast_cooldown(u,rule.cooldown,interrupted)
	u[rule.ready]=stamp+u.cd[rule.slot]
	# The HUD needs the actual interval, including interruptions and modifiers.
	u.cd_span[rule.slot]=u.cd[rule.slot]
	if interrupted:
		note(id,rule.message)
	elif skill=="bandage":
		u.hp=mini(u.maxhp,u.hp+roundi(u.maxhp*C.Skills.BANDAGE.heal*.01))
	elif skill=="fervor":
		u.fervor=float(C.SPECIALS[C.FERVOR].duration)
		u.fervor_end=stamp+u.fervor
	elif skill=="brake":
		u.brake=float(rule.duration)
		u.brake_end=stamp+u.brake
		recalc(u)
	save_user(id)

func interrupt_cast(id,reason):
	var u=users[id]
	if u.casting and C.CASTS[u.casting].get(reason,true):
		finish_cast(id,true)

# All damage sources submit the actual HP loss after avoidance and mitigation.
func apply_damage(u,amount):
	if amount<=0 or u.hp<=0: return
	u.hp=maxi(0,u.hp-amount)
	if u.casting: interrupt_cast(users.find_key(u),"death" if u.hp==0 else "damage")
	if u.hp==0 and (u.brake>0 or u.judgment>0):
		u.judgment=0.
		u.judgment_end=0.
		u.brake=0.
		u.brake_end=0.
		recalc(u)
		save_user(users.find_key(u))

func sustain(id,dt):
	var u=users[id]
	if u.hp<=0: return
	u.satiety=maxf(0.,u.satiety-dt/45.)
	if u.bandage>0:
		u.bandage=maxf(0.,u.bandage-dt)
		if u.bandage==0: finish_cast(id)
	var free_time=maxf(0.,dt-u.peace)
	u.peace=maxf(0.,u.peace-dt)
	if u.hp>=u.maxhp:
		u.fraction=0.
		return
	u.fraction+=free_time*u.maxhp*C.regen(u.satiety)/100.
	var recovered=mini(u.maxhp-u.hp,int(u.fraction))
	u.hp+=recovered
	u.satiety=maxf(0.,u.satiety-C.HEAL_COST*recovered/u.maxhp)
	u.fraction-=int(u.fraction)

func trade(id,op,a,b):
	var u=users[id].duplicate(true)
	var message
	if op=="sell" and b in C.WEAPONS and not u.gear[0]:
		var remaining=0
		for k in u.bag:
			if k in C.WEAPONS and C.D[k][2]<=u.level: remaining+=1
		if remaining<=1 and C.D[b][2]<=u.level:
			note(id,"Zachowaj ostatnią broń na szlak")
			return
	if op=="sell" and a>=0 and a<u.bag.size() and u.bag[a]==b and b>0 and C.price(b)>0:
		var sold=C.visible_title(u.imprints,b,u.ranks[a])
		take(u,a)
		u.gold+=C.price(b)
		message="Sprzedano %s • +%d [coin]"%[sold,C.price(b)]
	elif op=="buy" and C.SHOP.has(a) and b in shop_items(u,a):
		if u.level<C.D[b][2]:
			note(id,"Wymagany poziom %d"%C.D[b][2])
			return
		if u.gold<C.D[b][4] or not give(u,b,1,null,"shop:"+str(a)):
			note(id,"Za mało złota lub miejsca")
			return
		u.gold-=C.D[b][4]
	else: return
	if commit_event(id,u,op,0) and message: note(id,message)

# Only call on a draft. Use carried materials first to release bag space.
func consume(d,k,bag_only=false,exact=false):
	var choices=[k] if exact else C.ingredients(k)
	for item in choices:
		var slot=d.bag.find(item)
		if slot>=0:
			take(d,slot)
			return true
	if not bag_only:
		for item in choices:
			if C.material(item) and d.stock[item]>0:
				d.stock[item]-=1
				d.stock_seq+=1
				return true
	return false

func transfer(id,k,amount,seq):
	var u=users[id]
	if u.stock_seq!=seq or u.hp<=0 or u.task: return
	var deposit_all=k==0 and amount==0
	if not deposit_all and (not C.material(k) or amount==0 or amount>u.bag.size()*C.bag_stack(u,k) or amount< -u.bag.size()*C.bag_stack(u,k)): return
	var d=u.duplicate(true)
	var moved=0
	if amount<0:
		if d.stock[k]< -amount: return
		if not give(d,k,-amount):
			note(id,"Brak miejsca w torbie • zmniejsz liczbę sztuk")
			return
		d.stock[k]+=amount
		moved=-amount
	else:
		for i in d.bag.size():
			var item=d.bag[i]
			if not C.material(item) or (not deposit_all and item!=k): continue
			var qty=d.qty[i] if deposit_all else mini(d.qty[i],amount-moved)
			if d.stock[item]>9007199254740991-qty: return
			d.stock[item]+=qty
			moved+=qty
			d.qty[i]-=qty
			if not d.qty[i]: d.bag[i]=0
			if not deposit_all and moved==amount: break
		if not moved or (not deposit_all and moved!=amount): return
	d.stock_seq+=1
	if save_user(id,d):
		u.merge(d,true)
		note(id,("Odebrano • " if amount<0 else "Złożono • ")+(C.named(k,moved) if k else "materiały z torby"))

# Only move already discovered sectors. If two old sites shared one survey
# square, keep the closest match instead of revealing undiscovered deposits.
func migrate_surveys(u):
	var resources=preload("res://scripts/resources.gd")
	var old=resources.sites(true)
	var current=resources.sites()
	for k in [40,41,42,43]:
		var areas=u.knowledge.get(str(k),{}).get("job:0",[])
		for index in areas.size():
			var best=INF
			var match_id=-1
			for i in old.size():
				if old[i][0]!=k or survey_sector(old[i][1])!=areas[index]: continue
				var distance=old[i][1].distance_squared_to(current[i][1])
				if distance<best:
					best=distance
					match_id=i
			if match_id>=0: areas[index]=survey_sector(current[match_id][1])
	for key in u.knowledge:
		var record=u.knowledge[key]
		var areas=record if key=="habitat:3" else record.get("mob:3",[]) if record is Dictionary else []
		for i in areas.size():
			if areas[i]=="-4,-1": areas[i]=survey_sector(Vector3(-49,0,-16)+resources.Hex.SHIFT)
