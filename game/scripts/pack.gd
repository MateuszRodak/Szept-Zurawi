extends RefCounted
const C=preload("res://scripts/catalog.gd")
const Forge=preload("res://scripts/forge.gd")
const Book=preload("res://scripts/bestiary.gd")
const SAVE_FIELDS=["imprints","toll","echo_job","records","eggs","support","support_ready","seal_quest","style_lore","charges","orb_xp","passive","orb_open","orb","special","special_ready","fervor_end","species","knowledge","quality","requests","goals","payouts","tallies","tickets","mastered","stock","stock_seq","bestiary","ranks","smith_seq","dispatch","skills","kit","orders","offer","locks","revision","xp","gold","bag","qty","gear","quests","title","chapter","look","pathway","delivery","trained","satiety","ready_at","hp","harvest","herbal"]
var users={}
var events=[]
var persistent=true
var next_drop=0
var now=0.
const QUEST=["Ostatni lot poczty","Ślady na trakcie","Złamana klamra","Zasadzka tarniny","Sygnał z ruin","Ostatnia pieczęć","Szlak otwarty"]
# One sequence across chapters. Its entries are stable save keys, not display numbers.
const STORY_ORDER=[0,1,2,3,4,5]
const STORY_END=6
const STORY_HUNTS={1:0,3:1,4:2}

static func story_title(id,order=STORY_ORDER):
	var index=order.find(id)
	return "%d. %s"%[index+1,QUEST[id]] if index>=0 else QUEST[id]

static func next_story_step(id,quests,order=STORY_ORDER):
	for index in range(order.find(id)+1,order.size()):
		var step=order[index]
		if quests[step]<NEED[step]: return step
	return STORY_END

const HINT=["Odszukaj Mirosta na placu","Północ • pokonaj dwa wilki","Odwiedź Rutę na pn. zachodzie","Południe • pokonaj 3 gobliny","Pokonaj strażnika na północy","Oddaj pióro Mirostowi","Wróć do ruin lub handluj"]
const STORY=["Pierwsza służba w Dolinie Mgieł. Zamiast stada żurawi nadleciał jeden ptak z listem. Dostarcz go na północny posterunek. Mirost zna adresata.","W liście jest szkic rozbitego wozu pocztowego. Dwa wilki odcięły drogę do porzuconych sakw. Otwórz trakt dla Żelisa.","Na klamrze z sakwy widnieje znak Ruty. Pokaż ślad kowalce i wybierz wyposażenie.","Gobliny przejęły pocztę. Odbij południową drogę, aby ustalić, dokąd niosły pieczęć.","Pieczęć przyciąga mgłę. Za północnym łukiem strażnicy ukrywają ostatnie pióro. Obchodź ich gardę.","Pióro drży jak igła kompasu. Starszy wie, dokąd prowadzi szlak.","Pióro wskazuje przełęcz. Pierwszy odcinek szlaku żurawi jest znów bezpieczny."]
const NEED=[1,2,1,3,1,1]
const REWARD=[50,60,100,100,210,90]
const COINS=[7,12,16,24,32,28]

func note(id,msg):
	events.append([id,msg])

func add(id,key,title):
	var path="user://hero-"+key.sha256_text()+".json"
	var u={"toll":0,"echo_job":0,"records":0,"eggs":[0,0],"support":-1,"support_ready":0.,"aura":0.,"riposte":0.,"claw":0.,"evaded":false,"seal_quest":0,"style_lore":{},"passive":0,"orb_open":0,"orb":0,"special":0,"special_ready":0.,"fervor_end":0.,"slow":0.,"fervor":0.,"stock":[],"stock_seq":0,"bestiary":Book.empty(),"dispatch":0,"skills":[0,0,0,0,0],"kit":[0,0,0,0,0],"orders":[0,0,0,0,0],"task":{},"locks":0,"offer":[],"revision":0,"queued":-1,"satiety":100.,"ready_at":0.,"herbal":0,"harvest":0.,"bandage":0.,"peace":5.,"fraction":0.,"focus":-1,"auto_enabled":false,"delivery":0,"trained":0,"practice":0.,"outside":0.,"pathway":0,"look":-1,"path":path,"title":title,"hp":120,"maxhp":120,"sp":100.,"xp":0,"gold":0,"bag":[],"qty":[],"gear":[],"quests":[0,0,0,0,0,0],"chapter":0,"cd":[0.,0.,0.,0.,0.],"lock":0.,"combo":0,"chain":0.,"block":false,"roll":0.,"dead":0.,"pose":0,"flash":0.,"loot":[],"rest":0.,"guard":false,"broken":0.,"dash":Vector2.ZERO,"attack":{},"armor":0,"power":0,"level":1,"stance":0.}
	for field in ["bag","qty","gear"]:
		u[field].resize(C.SLOTS.size() if field=="gear" else 30)
		u[field].fill(0)
	for field in ["quality","requests","goals","payouts","tallies","tickets"]:
		u[field]=[]
		u[field].resize(42 if field=="quality" else 5)
		u[field].fill(0)
	u.charges=[]
	u.charges.resize(30)
	u.charges.fill(0)
	u.orb_xp=0
	u.imprints=0
	u.species=[]
	u.species.resize(Book.SPECIES.size())
	u.species.fill(0)
	u.knowledge={}
	u.mastered=[]
	u.mastered.resize(C.D.size())
	u.mastered.fill(0)
	u.stock.resize(C.D.size())
	u.stock.fill(0)
	u.ranks=[]
	u.ranks.resize(42)
	u.ranks.fill(0)
	u.smith_seq=0
	u.gear[0]=1
	var migrate=false
	var resumed=false
	if persistent and FileAccess.file_exists(path):
		var saved=JSON.parse_string(FileAccess.get_file_as_string(path))
		if not saved is Dictionary or not saved.has_all(["xp","gold","bag","gear","quests","title"]): return false
		if not saved.bag is Array or not saved.gear is Array or not saved.quests is Array: return false
		var size=saved.bag.size()
		if size<30 or size>42 or saved.gear.size() not in [2,11,C.SLOTS.size()]: return false
		resize_pack(u,size)
		if saved.has("chapter") and (int(saved.get("version",0)) not in [4,5] or not saved.get("qty") is Array or saved.qty.size()!=size or saved.quests.size()!=6): return false
		if saved.has("version") and int(saved.version) not in [4,5]: return false
		resumed=saved.get("version",0)==5
		if not resumed and not FileAccess.file_exists(path+".pre_survival") and DirAccess.copy_absolute(path,path+".pre_survival")!=OK: return false
		for field in SAVE_FIELDS:
			if not saved.has(field): continue
			if field in ["requests","goals","payouts","tallies","tickets","skills","kit","orders"] and (not saved[field] is Array or saved[field].size()!=5): return false
			if field=="imprints":
				var mask=saved.imprints
				if typeof(mask) not in [TYPE_INT,TYPE_FLOAT] or mask<0 or mask>=(1<<(2*C.TRAITS.size())) or mask!=int(mask): return false
			if field=="eggs" and (not saved.eggs is Array or saved.eggs.size()!=2): return false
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
			elif field in ["support_ready","special_ready","fervor_end","satiety","ready_at","harvest"]: u[field]=float(saved[field])
			else: u[field]=str(saved[field]) if field=="title" else int(saved[field])
		if not saved.has("hex_map"): migrate_surveys(u)
		if not saved.has("chapter"):
			# Preserve legacy possessions and progress. Start the new story at the first missing step.
			if not FileAccess.file_exists(path+".v03") and DirAccess.copy_absolute(path,path+".v03")!=OK: return false
			var old=saved.quests
			if old.size()!=5: return false
			u.quests=[int(old[0]),mini(2,int(old[1])),int(old[4]),mini(3,int(old[2])),0,0]
			while u.chapter<6 and u.quests[u.chapter]>=NEED[u.chapter]: u.chapter+=1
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
			if u.kit[j] not in [0,61+j,66+j] or u.skills[j]<0 or u.orders[j] not in [0,1,2]: return false
		for k in u.bag+u.gear:
			if k<0 or k>=C.D.size(): return false
		if saved.get("bestiary",[]).size()==3:
			var total=u.bestiary[0]
			if u.species[0]+u.species[4]==total:
				u.bestiary[0]=u.species[0]
				u.bestiary[3]=u.species[4]
		# Only unique family/style counters can reconstruct missing species.
		# Bears, undead and miners share counters across different enemies.
		var recorded=saved.get("species",[]).size()
		for kind in [0,1,5,2,7,8]:
			if kind>=recorded: u.species[kind]=u.bestiary[Book.STYLE.get(kind,Book.FAMILY[kind])]
		if not saved.has("style_lore"):
			# Only the three historically rank-gated abilities are grandfathered.
			for legacy in [[5,3,"guard"],[6,11,"riposte"],[7,6,"trip"]]:
				if Book.level(u.bestiary[legacy[0]])>=legacy[1]: u.style_lore[legacy[2]]=-1
		migrate=not saved.has("mastered")
		var equipment=u.bag+u.gear
		for i in equipment.size():
			if absi(u.quality[i])>100 or (u.quality[i]!=0 and equipment[i] not in C.WEAPONS): return false
			if u.ranks[i]<0 or u.ranks[i]>C.CHANCES.size(): return false
			if u.ranks[i] and C.D[equipment[i]][1]<0: return false
			# Before direct crafting, only successful merges produced ranked gear.
			if migrate and u.ranks[i]>0:
				u.mastered[equipment[i]]=maxi(u.mastered[equipment[i]],u.ranks[i])
		if capacity(u)!=size: return false
		if u.chapter<0 or u.chapter>6 or u.gold<0 or u.xp<0: return false
		for i in u.gear.size():
			if u.gear[i] and C.D[u.gear[i]][1]!=i: return false
		for i in u.bag.size():
			if (u.bag[i]==0)!=(u.qty[i]==0) or u.qty[i]<0 or u.qty[i]>C.stack(u.bag[i]): return false
	else:
		u.quality[30]=C.roll_quality()
		give(u,26)
	if u.orb_xp<0 or u.orb_xp>C.GEM_XP.back() or (u.orb_xp and not u.orb): return false
	for j in u.bag.size():
		if u.charges[j]<0 or u.charges[j]>C.GEM_XP.back() or (u.charges[j] and u.bag[j] not in C.ORBS): return false
	if u.orb_open not in [0,1] or (u.orb and (not u.orb_open or u.orb not in C.ORBS)): return false
	if u.passive<0 or u.passive>=C.PASSIVES.size() or (u.passive and C.level(u.xp)<C.PASSIVE_LEVEL): return false
	for egg in u.eggs:
		if egg and (egg not in C.EGGS or u.eggs.count(egg)>1): return false
	users[id]=u
	recalc(u)
	if not resumed: u.hp=u.maxhp
	elif u.hp<=0: u.dead=4.
	if u.special<0 or u.special>=C.SPECIALS.size() or u.level<C.SPECIALS[u.special].level: u.special=0
	var stamp=Time.get_unix_time_from_system()
	if u.support not in range(C.SUPPORT.size()) or u.level<C.SUPPORT[u.support].level: u.support=-1
	u.cd[4]=maxf(0,u.support_ready-stamp)
	u.cd[1]=maxf(0,u.special_ready-stamp)
	u.fervor=maxf(0,u.fervor_end-stamp)
	u.cd[3]=maxf(0,u.ready_at-Time.get_unix_time_from_system())
	u.satiety=clampf(u.satiety,0.,100.)
	var issued=issue_offer(u)
	if persistent and (not resumed or issued or migrate) and not save_user(id):
		users.erase(id)
		return false
	return true

func recalc(u):
	u.level=C.level(u.xp)
	var bonuses=C.build_stats(u.gear,u.ranks.slice(u.bag.size()),u.level,u.orb,u.passive,u.orb_xp,u.eggs)
	u.passive_hit=bonuses.extra
	u.armor=bonuses.armor
	u.maxhp=bonuses.health
	u.hp=mini(u.hp,u.maxhp)
	u.power=bonuses.damage
	u.speed_bonus=bonuses.speed
	u.crit=bonuses.crit
	u.reduction=bonuses.block
	u.sprint_cost=11-bonuses.sprint

func capacity(u):
	return 30+(C.attributes(78,u.ranks.back()).capacity if u.gear.back()==78 else 0)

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
	var main=selection/n%(n+12)
	var k=selection/(n*(n+12))
	var all=u.bag+u.gear
	if main==secondary or k<=0 or all[main]!=k or all[secondary]!=k: return
	var rank=u.ranks[main]
	if rank>=C.CHANCES.size() or rank!=u.ranks[secondary] or C.D[k][1]<0: return
	if u.qty[secondary]!=1 or (main<n and u.qty[main]!=1): return
	var draft=u.duplicate(true)
	var material=Forge.finish(k,rank)
	if material and not consume(draft,material): return
	var success=roll_upgrade(C.upgrade_chance(rank))
	take(draft,secondary)
	if success:
		draft.ranks[main]+=1
		draft.mastered[k]=maxi(draft.mastered[k],rank+1)
	if k==78 and not resize_pack(draft,capacity(draft)): return
	recalc(draft)
	if save_user(id,draft):
		u.merge(draft,true)
		note(id,("Sukces • " if success else "Niepowodzenie • pozostaje ")+C.title(k,rank+int(success)))

func issue_offer(u):
	if u.chapter<3 or not u.offer.is_empty(): return false
	u.offer=Forge.draw(u)
	return not u.offer.is_empty()

func save_user(id,draft=null):
	if not persistent: return true
	var u=users[id] if draft==null else draft
	var data={"version":5,"hex_map":1}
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
	return true

func give(u,k,qty=1,rolled=null):
	var free=0
	for i in u.bag.size():
		if u.bag[i] in [0,k]: free+=C.stack(k)-u.qty[i]
	if free<qty: return false
	for pass_id in [k,0]:
		for i in u.bag.size():
			if u.bag[i]!=pass_id: continue
			var n=mini(qty,C.stack(k)-u.qty[i])
			if n==0: continue
			if k in C.WEAPONS: u.quality[i]=C.roll_quality() if rolled==null else rolled
			u.bag[i]=k
			u.qty[i]+=n
			qty-=n
			if qty==0: return true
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
	u.xp+=xp
	u.gold+=gold
	recalc(u)
	if u.level>old:
		note(id,"Poziom %d • +8 HP%s"%[u.level," • 1  Ciężki cios" if u.level==2 else " • nowe towary u Ruty"])

func progress(id,index):
	var u=users[id]
	if u.chapter!=index: return
	u.quests[index]+=1
	if u.quests[index]>=NEED[index]:
		if index==4 and not give(u,27):
			note(id,"Torba pełna • pióro zabezpieczono w dzienniku")
		if index in [0,5]:
			var i=u.bag.find(26 if index==0 else 27)
			if i>=0: take(u,i)
		if index==0:
			if not give(u,2): u.gold+=18
			if 17 not in u.bag: give(u,17)
			if not give(u,18): u.gold+=4
		gain(id,REWARD[index],COINS[index])
		note(id,"%s  •  +%d PD  +%d zł"%[story_title(index),REWARD[index],COINS[index]])
		u.chapter=next_story_step(index,u.quests)
		issue_offer(u)
		if index==0: note(id,"Żelis • zapasy kurierskie w torbie" if 17 in u.bag else "Pełna torba • odbierz zestaw u Malwy")
	save_user(id)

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

func spawn_loot(id,p,items):
	var u=users[id]
	for entry in items:
		next_drop+=1
		u.loot.append([p,entry[0],entry[1],next_drop,now+120.,C.roll_quality() if entry[0] in C.WEAPONS else 0])


func collect(id,p,token):
	var u=users[id]
	var found=false
	var full=false
	for d in u.loot.duplicate():
		if token!=0 and d[3]!=token: continue
		if d[4]<=now or p.distance_to(d[0])>2.5: continue
		found=true
		if not give(u,d[1],d[2],d[5]):
			full=true
			continue
		u.loot.erase(d)
		note(id,"+ "+C.visible_title(u.imprints,d[1])+C.quantity(d[2]))
	if full: note(id,"Brak miejsca • reszta pozostaje na ziemi")
	if not found: note(id,"Łup wygasł lub jest za daleko")
	if found: save_user(id)

func inventory(id,op,a,b):
	var u=users[id]
	var n=u.bag.size()
	if op=="smelt_egg":
		if a<0 or b!=u.smith_seq or u.lock>0 or u.task: return
		var slot=a&63
		var item=a>>6
		if slot>=n or u.bag[slot]!=item or u.qty[slot]!=1 or not C.sealed(u.imprints,item): return
		var draft=u.duplicate(true)
		draft.imprints|=1<<(item-C.FIRST_IMPRINT)
		draft.smith_seq+=1
		if save_user(id,draft):
			u.merge(draft,true)
			var effect=C.EGGS[item]
			var label=C.INNATE[effect[0]][0] if effect[1] else C.TRAITS[effect[0]][0]
			events.append([id,"bestiary","Nowa cecha • "+label])
		return
	if op=="discard":
		# Bind confirmation to the original slot, item, stack size and equipment revision.
		if a<0 or b!=u.smith_seq or u.lock>0 or u.task: return
		var slot=a&63
		var amount=(a>>6)&255
		var k=a>>14
		if slot>=n or not C.discardable(k) or u.bag[slot]!=k or amount!=u.qty[slot] or amount<1: return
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
		if a<0 or a>=n or u.bag[a]!=b or u.qty[a]!=1 or u.orb_open or u.lock>0: return
		var draft=u.duplicate(true)
		take(draft,a)
		draft.orb_open=1
		if draft.seal_quest==1: draft.seal_quest=2
		recalc(draft)
		if save_user(id,draft):
			u.merge(draft,true)
			note(id,("Serce ze śniegu • Ukończono • " if draft.seal_quest==2 else "")+"Odblokowano miejsce na Żurawit")
		return
	if op=="swap" and maxi(a,b)>=n+13:
		var pocket=maxi(a,b)-n-13
		var slot=mini(a,b)
		if pocket>=u.eggs.size() or slot<0 or slot>=n or u.lock>0 or u.block: return
		var item=u.bag[slot]
		if item and (item not in C.EGGS or item in u.eggs or u.qty[slot]!=1): return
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
	if op=="swap" and n+12 in [a,b]:
		var slot=b if a==n+12 else a
		if slot<0 or slot>=n or not u.orb_open or u.lock>0 or u.block: return
		var item=u.bag[slot]
		if item and (item not in C.ORBS or u.qty[slot]!=1): return
		if not item and not u.orb: return
		var draft=u.duplicate(true)
		draft.bag[slot]=u.orb
		draft.qty[slot]=int(u.orb!=0)
		draft.orb=item
		draft.orb_xp=u.charges[slot]
		draft.charges[slot]=u.orb_xp
		draft.smith_seq+=1
		recalc(draft)
		if save_user(id,draft): u.merge(draft,true)
		return
	if op=="swap" and a>=0 and b>=0 and a<n+12 and b<n+12 and a!=b:
		if u.lock>0 or (u.block and n+2 not in [a,b]): return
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
		recalc(u)
		if save_user(id,u): users[id].merge(u,true)
		return
	if op=="use" and a>=0 and a<n and u.bag[a]==b:
		if b==17:
			if u.cd[3]>0 or u.lock>0 or u.block or u.hp>=u.maxhp:
				note(id,"Odnowienie • %d s"%ceili(u.cd[3]) if u.cd[3]>0 else "Pełne zdrowie lub trwa inna akcja")
				return
			u.bandage=2.5
			u.cd[3]=90.
			u.ready_at=Time.get_unix_time_from_system()+90.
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

func sustain(id,dt):
	var u=users[id]
	if u.hp<=0: return
	u.satiety=maxf(0.,u.satiety-dt/45.)
	if u.bandage>0:
		u.bandage=maxf(0.,u.bandage-dt)
		if u.bandage==0:
			u.hp=mini(u.maxhp,u.hp+roundi(u.maxhp*.3))
			save_user(id)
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
	var u=users[id]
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
		note(id,"Sprzedano %s • +%d zł"%[sold,C.price(b)])
	elif op=="buy" and C.SHOP.has(a) and b in C.SHOP[a]:
		if u.level<C.D[b][2]:
			note(id,"Wymagany poziom %d"%C.D[b][2])
			return
		if u.gold<C.D[b][4] or not give(u,b):
			note(id,"Za mało złota lub miejsca")
			return
		u.gold-=C.D[b][4]
		note(id,"Kupiono • "+C.D[b][0])
	else: return
	save_user(id)

# Only call on a draft. Use carried materials first to release bag space.
func consume(d,k):
	var slot=d.bag.find(k)
	if slot>=0:
		take(d,slot)
		return true
	if C.material(k) and d.stock[k]>0:
		d.stock[k]-=1
		d.stock_seq+=1
		return true
	return false

func transfer(id,k,amount,seq):
	var u=users[id]
	if u.stock_seq!=seq or u.hp<=0 or u.task: return
	var deposit_all=k==0 and amount==0
	if not deposit_all and (not C.material(k) or amount==0 or amount>u.bag.size()*C.stack(k) or amount< -u.bag.size()*C.stack(k)): return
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
