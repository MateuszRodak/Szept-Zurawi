extends "res://scripts/trades.gd"
const NPC = ["Elder","Smith","Trader","Scout","Healer","SnowKeeper"]
const POS = [Vector3(1,0,1),Vector3(-5,0,-8),Vector3(5,0,-1),Vector3(2,0,-12),Vector3(-5,0,2),Vector3(19,1,121)]
const FOES = Book.SPECIES
const NAMES = Book.NAMES
const BASE_HP=[145,210,320,350,285,265,365,335,285,510]
const HP_PER_LEVEL_PERCENT=10
static func level_hp_bonus(base,monster_level,player_level):
	return roundi(base*maxi(0,monster_level-player_level)*HP_PER_LEVEL_PERCENT/100.0)

static func monster_hp(mob):
	return BASE_HP[mob.kind]+C.innate_stat(mob.effect_profiles,4)
const Threat=preload("res://scripts/threat.gd")
const PERIOD=[2.1,2.4,2.8,2.65,2.85,2.65,2.7,2.85,2.95,2.8]
const CHASE=[4.8,3.8,3.1,3.35,4.05,3.2,4.25,2.86,3.32,4.35]
const RESPAWN=[[60,90],[90,150],[120,180],[240,300],[135,185],[110,160],[175,230],[135,180],[125,175],[330,510]]
const POWER=[13,17,23,25,21,20,25,24,26,34]
const LEVEL=[1,3,5,6,4,4,6,6,6,14]
var routes=preload("res://scripts/routes.gd").new()
var mobs=[]
var assists=[]
var senses=[]
const COLD_ROUTE=[Vector3(-130,0,-65),Vector3(-114,0,-65),Vector3(-130,0,-65),Vector3(-132,0,-60)]
func foreman_range(m,p):
	if m.get("west",false):
		return Threat.WEST.has_point(Vector2(p.x,p.z))
	return Threat.deep(p)

# Walk both faces via the timber-framed junction, returning by the haul road.
const Hex=preload("res://scripts/hex.gd")
var sleeping={}
const UNICORN_KIND=9
const UNICORN_ROAM=7.
const DETECTION=[7.,7.8,8.,8.5,8.,8.6,9.,7.6,9.2,0.]
const PATROL=[Vector3(-49,0,-22.6),Vector3(-49,0,-37),Vector3(-69,0,-37),
	Vector3(-49,0,-37),Vector3(-49,0,-22.6),Vector3(-49,0,-15),Vector3(-42,0,-15),
	Vector3(-34.8,0,-15),Vector3(-42,0,-15),Vector3(-49,0,-15),Vector3(-49,0,-12.1),Vector3(-49,0,-15)]

func _init():
	var homes=[Vector2(0,-25),Vector2(-10,-24),Vector2(10,-25),Vector2(-15,-34),Vector2(13,-35),Vector2(0,20),Vector2(-10,26),Vector2(11,26),Vector2(-5,36),Vector2(7,39),Vector2(-4,-42),Vector2(6,-43),Vector2(-49,-16),Vector2(-26,31),Vector2(-6,64),Vector2(7,74)]+Hex.SNOW_CLEARINGS
	var old_count=homes.size()
	var courts=[[2,0,-83],[7,-3,-98],[8,3,-113],[2,-4,-127],[7,-3,-145],[8,4,-149],
		[2,-121,-65],[8,-117,-42],
		[2,2,-205],[8,-13,-221],[7,15,-237],[2,-22,-248],[7,-5,-261],[8,6,-265],
		[1,-128,-25],[1,-123,-29],[1,-120,-23],[8,-124,-24],
		[2,-99,-19],[1,-83,-17],[7,-78,-20],
		[1,-145,-34],[1,-150,-37],[8,-146,-39],[3,-130,-65],[UNICORN_KIND,Hex.UNICORN_GROVE.x,Hex.UNICORN_GROVE.y]]
	for post in courts: homes.append(Vector2(post[1],post[2]))
	var kind_slots={}
	for i in homes.size():
		var k=courts[i-old_count][0] if i>=old_count else 6 if i==old_count-1 else (i/5 if i<12 else mini(5,i-9))
		var point=homes[i]
		var p=Vector3(point.x,0,point.y)
		if k==3 and i<old_count: p+=Hex.SHIFT
		if i>=old_count: p.y=preload("res://scripts/terrain.gd").elevation(p.x,p.z)
		# Cycle the same family profiles through the spawn slots of every combat kind.
		var slot=kind_slots.get(k,0)
		kind_slots[k]=slot+1
		var effects=C.combat_profiles(Book.family(k),slot)
		var hp=BASE_HP[k]+C.innate_stat(effects,4)
		mobs.append({"kind":k,"effect_profiles":effects,"p":p,"home":p,"hp":hp,"max":hp,"yaw":0.,"walk":false,"wind":0.,"recover":0.,"move_id":-1,"serial":0,"zone":[],"guard":false,"hit":0.,"fade":0.})
		if k==3 and i>=old_count: mobs.back().west=true
		if k==1 and Hex.region(p)==2:
			mobs.back().miner=true
			mobs.back().working=false
		assists.append({})
		senses.append({"lost":0.,"heal":0.,"timer":0.,"target":0,"return":false,"respawn":0.,"alert":0.,"retreat":0.,"used":false,"holds":0.,"idle":0.})

	# Assign each crew to the closest undead post, independent of patrol movement.
	for i in mobs.size():
		if not mobs[i].has("miner"): continue
		var distance=INF
		for j in mobs.size():
			if mobs[j].kind not in [2,7,8] or Hex.region(mobs[j].home)!=2: continue
			var d=mobs[i].home.distance_squared_to(mobs[j].home)
			if d<distance:
				distance=d
				senses[i].overseer=j

func setup():
	for m in mobs:
		var c=routes.free_cell(m.home)
		m.home=Vector3(c.x,0,c.y)
		if Hex.region(m.home) in [2,3,4]: m.home.y=preload("res://scripts/terrain.gd").elevation(c.x,c.y)
		m.p=m.home

func forward(angle):
	return Vector3(sin(angle),0,cos(angle))

func facing(angle,v,threshold):
	return forward(angle).dot(Vector3(v.x,0,v.z).normalized())>=threshold

# Only an actual manual hit can arm a series. Never accept a target from the client.
func stop_series(u):
	u.focus=-1
	u.queued=-1
	if not u.attack.is_empty():
		u.attack.arm_series=false
		if u.attack.get("automatic",false): u.attack.clear()

func set_auto(u,enabled):
	u.auto_enabled=enabled
	if not enabled: stop_series(u)

func can_hit(body,angle,m,k):
	if m.kind==3 and not foreman_range(m,body.position): return false
	var offset=m.p-body.position
	return m.hp>0 and offset.length()<=C.WEAPONS[k][1] and not routes.safe(body.position) and facing(angle,offset,.65 if k==7 else .36) and routes.clear(body.position,m.p)

func continue_series(id,body,u):
	var i=u.focus
	if not u.auto_enabled or i>=mobs.size() or not C.WEAPONS.has(u.gear[0]):
		stop_series(u)
		return
	var m=mobs[i]
	if m.hp<=0 or senses[i]["return"] or m.home.distance_to(body.position)>14. or Time.get_ticks_msec()-body.last_input>350:
		stop_series(u)
		return
	if u.lock>0 or u.roll>0 or u.broken>0 or u.block or (u.guard and u.gear[2]==9) or u.outside>0 or not u.attack.is_empty(): return
	var spec=C.WEAPONS[u.gear[0]]
	if u.queued==1:
		u.queued=-1
		action(id,body,"skill",1,-1,true)
		return
	if u.cd[0]>0 or u.sp<spec[4] or not can_hit(body,body.facing,m,u.gear[0]): return
	action(id,body,"skill",0,-1,true)

const MEALS=[[30,0,[21]],[31,0,[21,38]],[32,0,[38,38]]]
const HERBAL_MEAL=2
const HERB=MEALS[HERBAL_MEAL][2][0]
const HERBAL_REWARD=MEALS[HERBAL_MEAL][0]

static func herbs_required():
	return MEALS[HERBAL_MEAL][2].size()

static func dispatch_stage(u):
	return u.dispatch if u.dispatch or service(u,"dispatch") else -1

func errand(id,body,owner,token):
	var u=users[id]
	var row=side(u,owner)
	if not row or u.task or body.position.distance_to(POS[owner])>=2.9: return
	if not reachable(routes,body.position,POS[owner]): return
	var accepting=progress(u,owner)<0
	if token!=side_token(u,owner): return
	var d=u.duplicate(true)
	if accepting:
		d.errands[side_slot(u,owner)]=0
		if row[1]==HERB and row[0]=="deliver": d.herbal=1
		if save_user(id,d):
			u.merge(d,true)
			note(id,row[4]+" • "+row[5])
		return
	if not ready_side(u,owner): return
	if row[0]=="deliver":
		for i in row[2]:
			if not consume(d,row[1]): return
		if row[1]==HERB and not give(d,HERBAL_REWARD):
			note(id,"Zwolnij miejsce na posiłek")
			return
	if row[0]=="practice":
		for item in [2,17,18]:
			if item==17 and item in d.bag: continue
			if not give(d,item):
				note(id,"Zwolnij miejsce na kaftan, opatrunek i chleb")
				return
	if commit_event(id,d,"hand_in",owner) and row[0]=="deliver" and row[1]==HERB:
		note(id,"Malwa • "+C.named(HERBAL_REWARD,1))

func interrupt_cast(u):
	if u.pose!=4: return
	u.pose=0
	u.lock=0.

func near_record(u,point):
	if story_target(u,"bell")==4 and point.distance_to(Hex.MEMORIAL+Vector3.BACK*1.1)<1.9 and point.z>Hex.MEMORIAL.z+.96 and reachable(routes,point,Hex.MEMORIAL+Vector3.BACK*1.1): return 4
	if (u.echo_job or service(u,"echo")) and u.echo_job!=4 and point.distance_to(Hex.LETTER)<1.85 and reachable(routes,point,Hex.LETTER): return 3
	if not u.records and not service(u,"records"): return -1
	for i in Hex.RECORDS.size():
		if i==2 and u.records!=3: continue
		if u.records & (1<<i): continue
		var p=Hex.RECORDS[i]
		if point.distance_to(p)<2.35 and reachable(routes,point,p): return i
	return -1

func action(id,body,op,a,b,from_queue=false):
	var u=users[id]
	if u.hp<=0: return
	if op in ["seal_quest","infuse"] and not service(u,"gems"): return
	if op=="report":
		if u.task or b!=u.chapter or a<0 or a!=reporter(u): return
		if body.position.distance_to(POS[a])>=2.9 or not reachable(routes,body.position,POS[a]): return
		commit_event(id,u.duplicate(true),"report",a)
		return
	if op=="errand":
		errand(id,body,a,b)
		return
	if op=="inspect":
		if a not in [1,2] or not doing(u,a,"inspect") or u.task: return
		if a==1 and (not T.within(body.position,T.BENCH,5) or not reachable(routes,body.position,T.BENCH)): return
		if a==2 and not T.at_depot(body.position): return
		commit_event(id,u.duplicate(true),"inspect",a)
		return
	if op=="seal_quest":
		if a!=u.seal_quest: return
		if body.position.distance_to(POS[5])>2.9 or not reachable(routes,body.position,POS[5]): return
		if u.seal_quest==3:
			var draft=u.duplicate(true)
			draft.seal_quest=2
			draft.orb_open=1
			recalc(draft)
			if save_user(id,draft):
				u.merge(draft,true)
				note(id,"Serce ze śniegu • Odblokowano miejsce na Żurawit")
			return
		if u.seal_quest!=0: return
		var copy=u.duplicate()
		copy.seal_quest=2 if u.orb_open else 1
		if save_user(id,copy):
			u.seal_quest=copy.seal_quest
			note(id,"Serce ze śniegu • "+("Ukończono" if u.orb_open else "Otwórz pieczęć z bałwana"))
		return
	if op=="infuse":
		if body.position.distance_to(POS[5])>2.9 or b!=u.smith_seq or a<0 or u.lock>0: return
		var main=a&63
		var mask=a>>6
		var n=u.bag.size()
		if main!=n or not mask or mask>>n or not u.orb_open: return
		if u.orb not in C.ORBS: return
		var xp=u.orb_xp
		if xp>=C.GEM_XP.back(): return
		var draft=u.duplicate(true)
		var total=xp
		for feed in n:
			if not (mask&(1<<feed)): continue
			if u.bag[feed] not in C.ORBS or u.qty[feed]!=1: return
			total+=10+u.charges[feed]
			take(draft,feed)
		total=mini(total,C.GEM_XP.back())
		draft.orb_xp=total
		recalc(draft)
		if save_user(id,draft):
			u.merge(draft,true)
			note(id,"Żurawit • +%d PD"%(total-xp))
		return
	if op=="assign_passive":
		if u.level<C.PASSIVE_LEVEL or a<0 or a>=C.PASSIVES.size() or a==u.passive: return
		if u.peace>0 or u.lock>0 or u.focus>=0 or u.attack or u.queued>=0: return
		var draft=u.duplicate()
		draft.passive=a
		recalc(draft)
		if save_user(id,draft): u.merge(draft,true)
		return
	if op in C.ACTIVE_GROUPS:
		var group=C.ACTIVE_GROUPS[op]
		if a<0 or a>=group.choices.size() or u.level<group.choices[a].level or a==u[group.field]: return
		if u.peace>0 or u.lock>0 or u.focus>=0 or u.attack or u.queued>=0: return
		if group.field=="support" and u.aura>0: return
		var draft=u.duplicate()
		draft[group.field]=a
		if save_user(id,draft): u[group.field]=a
		return
	if op=="support":
		if u.support<0 or u.cd[4]>0 or u.lock>0 or u.broken>0 or u.aura>0 or u.bandage>0 or u.task: return
		var ability=C.SUPPORT[u.support]
		if u.level<ability.level or u.sp<ability.cost or routes.safe(body.position): return
		var draft=u.duplicate(true)
		draft.sp-=ability.cost
		if u.support==1: draft.sp=minf(100,draft.sp+ability.bonus)
		draft.aura=float(ability.duration)
		draft.cd[4]=ability.cooldown
		draft.support_ready=Time.get_unix_time_from_system()+ability.cooldown
		if save_user(id,draft): u.merge(draft,true)
		return
	if op=="stop_mining":
		if u.task and u.task.job==0 and u.task.node==a: stop_work(id)
		return
	if op=="ledger":
		if u.task or a!=near_record(u,body.position) or a<0: return
		var copy=u.duplicate(true)
		if a==4:
			copy.toll=2
			if commit_event(id,copy,"bell",a):
				var message="Zanieś wieść Mirostowi"
				events.append([id,"toll","Dzwon powrotu • "+message])
			return
		if a==3:
			var message="Mira • Pokonaj nieumarłego w Ruinach. Wróć do listu, a zamknę jego echo w jaju."
			match u.echo_job:
				0: copy.echo_job=1
				1: pass
				3:
					if not C.active_eggs(u.gear,u.eggs).any(func(k): return k!=0):
						note(id,"Załóż jajo w jednej z dwóch kieszeni pasa")
						return
					copy.echo_job=4
					copy.gold+=18
					message="Mira • Echo działa samo. Dziedziczy cechę albo stałą premię. +18 zł"
				_:
					var egg=u.echo_job
					if egg not in C.EGGS or not give(copy,egg):
						note(id,"Zwolnij miejsce na jajo echa")
						return
					copy.echo_job=3
					message=C.visible_title(u.imprints,egg)+" • W torbie kliknij jajo dwa razy i wróć do listu."
			if save_user(id,copy):
				u.merge(copy,true)
				note(id,message)
			return
		copy.records|=1<<a
		if a==2 and not give(copy,56,2):
			note(id,"Zwolnij miejsce na dwie sztabki srebra")
			return
		var reward=0 if a==2 else 8
		copy.gold+=reward
		if save_user(id,copy):
			u.merge(copy,true)
			if a==2:
				note(id,"Ostatni transport • "+C.named(56,2))
				return
			var text="Księga szybu • Sprawdź spis we wschodnich arkadach Placu Zamkowego" if a==0 else "Spis dostaw • Sprawdź księgę w zachodniej maszynowni kopalni"
			if u.records==3: text="Ostatni transport • Szukaj skrzyni u stóp żurawia na Placu"
			note(id,text+" • +%d zł"%reward)
		return
	if op=="dispatch":
		if a not in [0,1] or dispatch_stage(u)!=a or u.task: return
		var point=T.CACHE if a==0 else POS[1]
		var distance=2.1 if a==0 else 2.9
		if body.position.distance_to(point)>distance or not reachable(routes,body.position,point): return
		var copy=u.duplicate(true)
		copy.dispatch=a+1
		if a==1: copy.gold+=12
		if save_user(id,copy):
			u.merge(copy,true)
			note(id,"List spod skał • "+(READY+" • Ruta" if a==0 else "+12 zł"))
		return
	if op in ["gather","process"]:
		start_work(id,body,op,a,b,routes)
		return
	if op=="order":
		commission(id,body,a,b,POS)
		return
	if op=="training" and a in [0,1]:
		u.practice=0.
		u.trained=a
		save_user(id)
		return
	if op=="cook" and a>=0 and a<MEALS.size() and body.position.distance_to(POS[4])<3:
		if not service(u,"kitchen"): return
		produce(id,MEALS[a],1,"Malwa")
		return
	if op=="upgrade":
		if service(u,"upgrade") and (body.position.distance_to(POS[1])<3 or at_smith_station(body.position,T.ANVIL)): upgrade(id,a,b)
		return
	if op in ["craft","reroll","pin_design"] and (body.position.distance_to(POS[1])<3 or at_smith_station(body.position,T.WORKSHOP)):
		forge(id,op,a,b)
		return
	if op=="pathway" and a in [1,2] and u.level>=2 and routes.safe(body.position) and u.lock<=0:
		u.pathway=a
		save_user(id)
		note(id,PATHS[a])
		return
	if op=="talk" and a>=0 and a<POS.size() and body.position.distance_to(POS[a])<2.9:
		var d=u.duplicate(true)
		var changed=story_target(d,"talk")==a or (doing(d,0,"talk") and side(d,0)[1]==a)
		if a==1 and u.chapter==2 and not give(d,2,2):
			note(id,"Zwolnij dwa miejsca na kaftany i porozmawiaj ponownie")
			return
		if a==1 and service(d,"smith") and not d.gear[0] and not d.bag.any(func(k): return k in C.WEAPONS and C.D[k][2]<=d.level):
			d.gear[0]=1
			d.quality[d.bag.size()]=C.roll_quality()
			changed=true
		if a in [3,4] and d.trust[a] and 17 not in d.bag and give(d,17): changed=true
		if changed: commit_event(id,d,"talk",a)
		return
	if op in ["sell","buy"]:
		var shop=2 if op=="sell" else a
		if shop in [1,2,4] and service(u,["","smith","trade","","kitchen"][shop]) and body.position.distance_to(POS[shop])<3: trade(id,op,a,b)
	if op in ["swap","use","discard"]: inventory(id,op,a,b)
	if op=="pickup" and a>=0: collect(id,body.position,a)
	if op!="skill" or a<0 or a>2 or u.cd[a]>0 or u.broken>0: return
	if not from_queue and u.focus>=0 and a==1 and u.level>=2:
		u.queued=1
		return
	if u.pose==4 and a in [0,2]: interrupt_cast(u)
	if u.lock>0:
		if a!=2 or u.focus<0 or u.pose!=1 or u.sp<(16 if u.pathway==2 else 22): return
		u.attack={}
		u.chain=0.
	if a==2:
		u.queued=-1
		u.evaded=false
	var special=C.SPECIALS[u.special]
	if a==1 and u.special==C.FERVOR and (body.jump or body.command.length_squared()>.0001 or (body.is_inside_tree() and not body.is_on_floor())): return
	if a==1 and (u.level<special.level or u.fervor>0): return
	var k=u.gear[0]
	var practice=a==0 and (doing(u,3,"practice") or (service(u,"practice") and not u.trained)) and u.practice<=0 and body.position.distance_to(POS[3])<=2.4 and routes.safe(body.position)
	if not k and a!=2:
		note(id,"Załóż broń w torbie • I")
		return
	var spec=C.WEAPONS.get(k,C.WEAPONS[1])
	var cost=[spec[4],special.cost,16 if u.pathway==2 else 22][a]
	if u.sp<cost:
		note(id,"Odpocznij • za mało wytrzymałości")
		return
	stop_work(id)
	u.bandage=0.
	u.sp-=cost
	u.rest=.62 if a else .36
	u.stance=2.
	u.pose=a+1
	u.block=false
	var cadence=spec[2]*100./(100+u.speed_bonus)
	u.cd[a]=[cadence,special.cooldown,2.3][a]
	if a==1:
		var stamp=Time.get_unix_time_from_system()
		u.special_ready=stamp+special.cooldown
		if u.special==C.FERVOR:
			u.pose=4
			u.lock=C.CAST_TIME
			save_user(id)
			return
	u.lock=[cadence-.1,C.heavy_lock(k),.44][a]
	if a==2:
		if u.practice>0 and u.practice<.47:
			u.trained=1
			u.practice=0.
			save_user(id)
			note(id,"Żelis • W samą porę. Możesz ruszać na trakt.")
		u.roll=.32
		u.dash=body.command.normalized() if body.command.length()>.1 else -Vector2(sin(body.facing),cos(body.facing))
		return
	u.combo=(u.combo%3+1) if a==0 and u.chain>0 else 1
	u.chain=maxf(1.65,spec[2]+.38) if a==0 else 0.
	var automatic=from_queue and a==0
	u.attack={"practice":practice,"automatic":automatic,"arm_series":u.auto_enabled and not from_queue and a==0,
		"harmless":routes.safe(body.position) or u.outside>0,
		"wind":C.heavy_wind(k) if a else spec[3],"target":u.focus if automatic else -1,"dir":body.facing,"weapon":k,"heavy":a==1}
	body.heading=body.facing

static func modified_damage(base,crit,fervor):
	var multiplier=1.+C.SPECIALS[C.FERVOR].bonus*.01 if fervor>0 else 1.
	return roundi(base*(1.5 if crit else 1.)*multiplier)

# Only the server picks a reference player. Keep one pool until the encounter ends.
func scale_health(i,id,engaged):
	var m=mobs[i]
	var ai=senses[i]
	if ai.has("hp_locked") or m.hp!=m.max: return
	var k=m.kind
	m.max=monster_hp(m)
	if id: m.max+=level_hp_bonus(BASE_HP[k],LEVEL[k],users[id].level)
	m.hp=m.max
	if engaged: ai.hp_locked=true

func strike(id,body):
	var u=users[id]
	var swing=u.attack
	u.attack={}
	if swing.get("practice",false):
		if u.trained and not doing(u,3,"practice"): return
		if body.position.distance_to(POS[3])<=2.5 and facing(swing.dir,POS[3]-body.position,.28):
			if doing(u,3,"practice"): commit_event(id,u.duplicate(true),"practice",3)
			elif not u.trained: u.practice=1.65
		else: note(id,"Stań przodem do Żelisa")
		return
	if swing.get("harmless",false): return
	var k=swing.weapon
	var spec=C.WEAPONS[k]
	var target=-1
	var best=spec[1]
	for i in mobs.size():
		if swing.target>=0 and i!=swing.target: continue
		var m=mobs[i]
		var v=m.p-body.position
		if v.length()>best or not can_hit(body,swing.dir,m,k): continue
		target=i
		best=v.length()
	if target<0:
		u.chain=0.
		return
	var m=mobs[target]
	scale_health(target,id,true)
	var crit=randf()<u.crit*.01
	var bounds=C.damage_range(k,u.power,u.combo,swing.heavy,u.quality[u.bag.size()])
	var base=randi_range(bounds.x,bounds.y)
	# Unbiased fractional carry keeps a dagger and a heavy axe on the same bonus per second.
	if u.passive_hit>0:
		base+=floori(u.passive_hit)+int(randf()<fposmod(u.passive_hit,1.))
	var regain=echo_power(u,82) if crit else 0
	if swing.heavy: regain+=echo_power(u,84)
	if body.position.distance_to(m.p)>2.: regain+=echo_power(u,87)
	u.sp=minf(100,u.sp+regain)
	var dmg=modified_damage(base,crit,u.fervor)
	var bonus=echo_strike(u,crit,swing.heavy,m.hp==m.max,body.position.distance_to(m.p))
	bonus+=strike_traits(u,m,swing.heavy,body.position.distance_to(m.p))
	if bonus: dmg=roundi(dmg*(100+bonus)*.01)
	if m.guard and Book.style(m.kind)==Book.Attribute.SHIELD:
		dmg=maxi(1,roundi(dmg*.2))
		m.guard=false
		var ai=senses[target]
		ai.holds=0.
		ai.timer=PERIOD[m.kind]*100./(100+C.innate_stat(m.effect_profiles,3))
		m.move_id=19
		m.serial+=1
		m.zone=Threat.area(19,m.p,m.yaw,routes)
		m.wind=Threat.duration(19)
	elif m.guard and facing(m.yaw,body.position-m.p,.1):
		if k==8 or swing.heavy:
			senses[target].holds=0.
			m.guard=false
			note(id,"Garda przełamana")
		else:
			dmg=maxi(1,dmg/4)
			note(id,"Garda • obejdź cel lub użyj ciężkiego ciosu")
	dmg=Book.damage(dmg,u.bestiary,Book.identify(m))
	u.peace=5.
	dmg=defend_traits(m,dmg,C.innate_stat(m.effect_profiles,2))
	m.hp=maxi(0,m.hp-dmg)
	m.hit=.16
	if swing.get("arm_series",false) and u.auto_enabled and m.hp>0:
		u.focus=target
	senses[target]["return"]=false
	senses[target].lost=0.
	senses[target].heal=0.
	senses[target].idle=0.
	assists[target][id]=now
	events.append([id,"",target,dmg,crit])
	if m.hp==0: defeat(target)

# Enemies own their full kit. Players only inherit the imprints currently on the belt.
func has_trait(actor,profile):
	if actor.has("effect_profiles"): return profile in actor.effect_profiles
	return C.imprint(profile,false) in equipped_eggs(actor)

func strike_traits(actor,target,heavy,distance):
	var state=actor.get("instinct",{})
	var bonus=0
	if has_trait(actor,0):
		if now>=state.get("opening",0.): bonus+=20
		state.opening=now+5.
	if has_trait(actor,1):
		var stacks=state.hits if now<state.get("rush",0.) else 0
		bonus+=4*stacks
		state.hits=mini(4,stacks+1)
		state.rush=now+4.
	if heavy and has_trait(actor,3): bonus+=20
	if heavy and has_trait(actor,9): bonus+=15
	if has_trait(actor,4) and actor.hp*2<max_health(actor): bonus+=18
	if has_trait(actor,6) and target.hp*5<max_health(target)*2: bonus+=20
	if has_trait(actor,7) and now<state.get("counter",0.):
		bonus+=15
		state.counter=0.
	if distance>2. and has_trait(actor,8): bonus+=12
	if state: actor.instinct=state
	return bonus

func max_health(actor):
	return actor.max if actor.has("kind") else actor.maxhp

func defend_traits(actor,damage,armor):
	var state=actor.get("instinct",{})
	if has_trait(actor,2):
		var plates=state.plates if now<state.get("shell",0.) else 0
		armor+=plates
		state.plates=mini(3,plates+1)
		state.shell=now+5.
	if has_trait(actor,7): state.counter=now+3.
	if state: actor.instinct=state
	damage=maxi(1,damage-armor)
	if has_trait(actor,5) and actor.hp*4>max_health(actor)*3:
		damage=maxi(1,roundi(damage*.8))
	return damage

func equipped_eggs(u):
	return C.active_eggs(u.gear,u.eggs)

func echo_strike(u,crit,heavy,full_target,distance):
	var percent=0
	for egg in equipped_eggs(u):
		match egg:
			80:
				if u.claw>8.: percent+=C.ECHO_TRAITS[egg][2]
			82:
				if crit: percent+=C.ECHO_TRAITS[egg][2]
			84:
				if heavy and full_target: percent+=C.ECHO_TRAITS[egg][2]
			86:
				if u.riposte>0.:
					percent+=C.ECHO_TRAITS[egg][2]
					u.riposte=0.
			87:
				if distance>2.: percent+=C.ECHO_TRAITS[egg][2]
	return percent

func echo_power(u,item):
	if item not in equipped_eggs(u): return 0
	var spec=C.EGGS[item]
	return spec[2] if Book.level(u.bestiary[spec[0]])>=6 else spec[1]

static func hunt_target(m):
	return Hex.region(m.home)==HUNT_REGIONS.get(m.kind,-1)

static func echo_target(m):
	return Hex.region(m.home)==3 and Book.family(m.kind)==Book.Attribute.UNDEAD and m.kind<C.ECHOES.size()

func roll_loot(kind):
	return C.roll(kind)

func defeat(i):
	var m=mobs[i]
	var ai=senses[i]
	var k=m.kind
	for u in users.values():
		if u.focus==i: stop_series(u)
	ai.target=0
	ai.lost=0.
	ai.idle=0.
	ai.holds=0.
	m.erase("raising")
	ai.respawn=randf_range(RESPAWN[k][0],RESPAWN[k][1])
	m.fade=1.
	m.zone=[]
	m.phase=0
	ai.erase("strike_plan")
	m.recover=0.
	m.move_id=-1
	m.wind=0.
	m.walk=false
	m.guard=false
	var skinner=0
	for id in assists[i]:
		if not users.has(id) or now-assists[i][id]>12.: continue
		var xp=[25,40,65,85,54,55,78,78,76,180][k]
		var gold=[0,randi_range(2,6) if randf()<.65 else 0,randi_range(4,9),randi_range(6,10),0,0,0,randi_range(4,9),randi_range(4,9),randi_range(12,21)][k]
		var participant=users[id]
		if participant.echo_job==1 and echo_target(m):
			participant.echo_job=C.roll_egg(k)
			note(id,"Schwytano echo • Wróć do księgi Miry w leśnym archiwum")
		participant.sp=minf(100,participant.sp+echo_power(participant,83))
		var refund=echo_power(participant,81)
		if refund and participant.cd[4]>0:
			participant.cd[4]=maxf(participant.aura,participant.cd[4]-refund)
			participant.support_ready=Time.get_unix_time_from_system()+participant.cd[4]
		count_hunt(users[id],k)
		gain(id,xp,gold)
		note(id,"+%d PD"%xp+("   •   +%d zł"%gold if gold else ""))
		if k in C.SKIN and users[id].kit[3] and (skinner==0 or assists[i][id]>assists[i][skinner]): skinner=id
		var drops=roll_loot(k)
		spawn_loot(id,m.p,drops,Book.family(k))
		var messages=[]
		if echo_target(m): messages=campaign_event(participant,"ruins",3)
		elif hunt_target(m): messages=campaign_event(participant,"hunt",k)
		var variant=Book.identify(m)
		participant.species[variant]+=1
		var counts=users[id].bestiary
		for message in Book.award(counts,variant).split("\n"): note(id,message)
		var style=Book.attribute(variant,"style")
		if style>=0:
			for ability in Threat.SPECIALS.get(style,[]):
				if ai.get("demonstrated",{}).has(ability[4]) and Threat.study(users[id],ability):
					note(id,"Poznano • "+ability[0])
		# A hunt records habitat even when the roll produced no item.
		var habitat="habitat:"+str(k)
		var sector=survey_sector(m.home)
		var book=users[id].knowledge
		if not book.has(habitat): book[habitat]=[]
		if sector not in book[habitat]: book[habitat].append(sector)
		var discovery=discover(users[id],C.DROPS[k].keys(),"mob:"+str(k),m.home)
		if save_user(id):
			if participant.species[variant]==1:
				events.append([id,"bestiary","Nowy wpis w bestiariuszu • "+Book.title(variant)])
			announce(id,discovery)
			for message in messages: note(id,message)
	if skinner:
		var ground=m.p
		if k==6: ground.y=preload("res://scripts/terrain.gd").elevation(ground.x,ground.z)
		carcasses[1000+i]=[ground,skinner,now+52.,k]
	ai.erase("demonstrated")
	assists[i].clear()

func tick(dt,actors):
	now+=dt
	expire_resources(routes)
	for id in users:
		var u=users[id]
		var body=actors[id]
		body.override_move=null
		if u.pose==4 and (body.jump or body.command.length_squared()>.0001 or (body.is_inside_tree() and not body.is_on_floor())): interrupt_cast(u)
		body.stance=false
		u.outside=.6 if routes.safe(body.position) else maxf(0,u.outside-dt)
		if u.practice>0:
			u.practice=maxf(0,u.practice-dt)
			if u.practice<=0: note(id,"Żelis • Spróbuj ponownie. Unik na złoty sygnał.")
		for field in ["aura","riposte","claw","slow","fervor","lock","chain","roll","flash","dead","rest","broken","stance"]: u[field]=maxf(0,u[field]-dt)
		for j in u.cd.size(): u.cd[j]=maxf(0,u.cd[j]-dt)
		while u.loot.size() and u.loot[0][4]<=now: u.loot.pop_front()
		if u.hp<=0:
			stop_series(u)
			body.command=Vector2.ZERO
			body.jump=false
			if u.dead<=0:
				u.hp=u.maxhp
				u.sp=100.
				body.position=Vector3(0,.1,4)
			continue
		if u.lock<=0:
			if u.pose==4:
				u.fervor=float(C.SPECIALS[C.FERVOR].duration)
				u.fervor_end=Time.get_unix_time_from_system()+u.fervor
				save_user(id)
			u.pose=0
		if u.attack.size():
			u.attack.wind-=dt
			body.facing=u.attack.dir
			if u.attack.wind<=0: strike(id,body)
		u.block=u.gear[2]==9 and u.guard and u.lock<=0 and u.broken<=0 and u.sp>=2 and Time.get_ticks_msec()-body.last_input<=350
		body.stance=u.block or u.stance>0
		if u.focus>=0 and u.bandage<=0: continue_series(id,body,u)
		if u.sp<2 or u.block: body.sprint=false
		if u.roll>0: body.override_move=u.dash*(10. if u.pathway==2 else 8.)
		elif u.block: body.override_move=body.command*1.4
		if u.slow>0 and u.roll<=0:
			var pace=body.override_move if u.block else body.command.limit_length()*(7 if body.sprint else 4)
			body.override_move=pace*Threat.SLOW_FACTOR
		if u.block: u.sp-=dt*4
		elif body.sprint and body.command.length()>.1:
			u.sp-=dt*u.sprint_cost
			u.rest=.35
		elif u.rest<=0: u.sp+=dt*(22 if u.aura>0 and u.support==1 else 11)
		u.sp=clampf(u.sp,0,100)
	var awake={}
	for actor in actors.values():
		for region in Hex.nearby(actor.position,12.): awake[region]=true
	for i in mobs.size():
		if not awake.has(Hex.region(mobs[i].home)):
			if not sleeping.has(i): sleeping[i]=now
			continue
		if sleeping.has(i):
			var elapsed=now-sleeping[i]
			sleeping.erase(i)
			var ai=senses[i]
			ai.respawn-=elapsed
			ai.target=0
			mobs[i].fade=maxf(0,mobs[i].fade-elapsed)
			mobs[i].recover=maxf(0,mobs[i].recover-elapsed)
			if mobs[i].wind>0 and elapsed>=mobs[i].wind:
				mobs[i].zone=[]
				mobs[i].wind=0.
		brain(i,dt,actors)
		var target=senses[i].target
		if users.has(target): users[target].peace=5.+dt
	for id in users:
		var u=users[id]
		if u.block: u.bandage=0.
		work_tick(id,actors[id],routes)
		sustain(id,dt)
		if u.hp>0 and actors[id].position.distance_to(C.PATCH)<2.4 and u.harvest<=Time.get_unix_time_from_system():
			spawn_loot(id,C.PATCH,[[38,2],[28,1]])
			u.harvest=Time.get_unix_time_from_system()+300.
			var discovery=discover(u,[38,28],"job:2",C.PATCH)
			if save_user(id): announce(id,discovery)
		elif floori(now/30.)!=floori((now-dt)/30.): save_user(id)

func hurt(m,victim,body):
	if m.kind==3 and not foreman_range(m,body.position): return
	var v=body.position-m.p
	var zone=m.zone if m.move_id>=0 else [Threat.outline([0,2,4,9,12,15,12,18,20,0][m.kind],Vector2(m.p.x,m.p.z),m.yaw)]
	if victim.hp<=0 or routes.safe(body.position) or not Threat.inside(zone,body.position) or (not Threat.DAMAGE_SCALE.has(m.move_id) and not routes.clear(m.p,body.position)): return
	if victim.roll>.075:
		if not victim.evaded:
			victim.sp=minf(100,victim.sp+echo_power(victim,79))
			victim.cd[2]=maxf(0,victim.cd[2]-echo_power(victim,85)*.1)
			victim.evaded=true
		return
	var damage=POWER[m.kind]+C.innate_stat(m.effect_profiles,1)
	var strong=m.move_id>=0 and Threat.TIER[m.move_id]==2
	if Threat.DAMAGE_SCALE.has(m.move_id):
		damage=roundi(damage*Threat.DAMAGE_SCALE[m.move_id])
	elif strong: damage=roundi(damage*1.35)
	var bonus=strike_traits(m,victim,strong,v.length())
	damage=roundi(damage*(100+bonus)*.01)
	if victim.gear[2]==9 and victim.block and facing(body.facing,-v,.35):
		victim.sp=maxf(0,victim.sp-(6 if victim.pathway==1 else 10)+echo_power(victim,86))
		victim.rest=.65
		if 86 in equipped_eggs(victim) and victim.sp>0: victim.riposte=3.
		if victim.pathway==1 and 9 in victim.gear:
			var index=mobs.find(m)
			senses[index].timer+=.85
			senses[index].retreat=.54
		if victim.sp==0: victim.broken=1.1
		damage=ceili(damage*(100-victim.reduction)/100.)
	if m.move_id==Threat.SHATTER:
		victim.sp=maxf(0,victim.sp-15.)
		victim.rest=maxf(victim.rest,.65)
		if victim.block and victim.sp==0: victim.broken=1.1
	if m.move_id==21: victim.slow=Threat.SLOW_TIME
	interrupt_cast(victim)
	if victim.task: stop_work(users.find_key(victim))
	victim.peace=5.
	victim.bandage=0.
	damage=defend_traits(victim,damage,victim.armor)
	if victim.aura>0 and victim.support==0: damage=maxi(1,roundi(damage*(100-C.SUPPORT[0].bonus)/100.))
	victim.hp=maxi(0,victim.hp-damage)
	if victim.hp>0 and victim.hp*2<victim.maxhp and victim.claw<=0 and 80 in equipped_eggs(victim):
		victim.sp=minf(100,victim.sp+echo_power(victim,80))
		victim.claw=12.
	victim.flash=.2
	if victim.hp==0:
		victim.erase("instinct")
		stop_series(victim)
		victim.aura=0.
		victim.dead=4.
		victim.attack={}
		victim.pose=0
		victim.block=false

func demonstrate(ai,kind,move):
	var entry=Threat.special(kind,move)
	if entry:
		if not ai.has("demonstrated"): ai.demonstrated={}
		ai.demonstrated[entry[4]]=true

func begin_enemy_attack(i,move):
	var m=mobs[i]
	var ai=senses[i]
	m.phase=0
	m.move_id=move
	m.zone=Threat.area(move,m.p,m.yaw,routes,m.get("west",false))
	m.serial+=1
	m.wind=Threat.duration(move)
	var interval=PERIOD[m.kind]*100./(100+C.innate_stat(m.effect_profiles,3))
	ai.timer=Threat.COOLDOWN.get(move,interval)
	if Threat.DAMAGE_SCALE.has(move):
		ai.strike_plan={"origin":m.p,"yaw":m.yaw,"move":move,"contacted":{}}

func move_attacker(m,plan):
	var stride=0.
	if plan.move==Threat.CLAW_LEAP:
		stride=Threat.LEAP_DISTANCE*clampf(1.-m.wind/Threat.MOVES[plan.move][2],0.,1.)
	elif plan.move==Threat.HOOF_CHARGE:
		var release=Threat.MOVES[plan.move][2] if m.phase==0 else Threat.PHASE_DELAY
		stride=Threat.CHARGE_STEP*(m.phase+clampf(1.-m.wind/release,0.,1.))
	if stride<=0.: return
	var target=plan.origin+forward(plan.yaw)*stride
	if routes.safe(target) or not routes.clear(plan.origin,target,.43): return
	target.y=preload("res://scripts/terrain.gd").elevation(target.x,target.z)
	m.p=target

func resolve_enemy_attack(i,actors):
	var m=mobs[i]
	var ai=senses[i]
	var plan=ai.get("strike_plan",{})
	demonstrate(ai,m.kind,m.move_id)
	for id in actors:
		if not users.has(id): continue
		if plan:
			# One contact per victim for a whole attack, including overlap and later pulses.
			if plan.contacted.has(id) or not Threat.inside(m.zone,actors[id].position): continue
			plan.contacted[id]=true
		hurt(m,users[id],actors[id])
	if plan and m.phase+1<Threat.PHASES.get(plan.move,1):
		m.phase+=1
		if plan.move==Threat.HOOF_BUCK: m.move_id=Threat.HOOF_BUCK_RIGHT
		m.zone=Threat.area(m.move_id,plan.origin,plan.yaw,routes,false,m.phase)
		m.wind=Threat.PHASE_DELAY
		return
	ai.erase("strike_plan")
	m.recover=Threat.MOVES[m.move_id][3]
	m.zone=[]
	if Book.style(m.kind)==Book.Attribute.WARRIOR: ai.holds=1.15+m.recover

func brain(i,dt,actors):
	var m=mobs[i]
	var ai=senses[i]
	var k=m.kind
	var style=Book.style(k,m.has("miner"))
	for field in ["timer","alert","retreat","holds"]: ai[field]=maxf(0,ai[field]-dt)
	m.hit=maxf(0,m.hit-dt)
	m.walk=false
	if m.has("miner"): m.working=false
	if m.hp<=0:
		m.fade=maxf(0,m.fade-dt)
		ai.respawn-=dt
		if ai.respawn<=0:
			m.p=m.home
			ai.erase("hp_locked")
			m.max=monster_hp(m)
			m.hp=m.max
			m.erase("instinct")
			ai.used=false
			ai.target=0
			ai["return"]=false
		return
	if m.recover>0:
		m.recover=maxf(0,m.recover-dt)
		return
	if m.wind>0:
		m.wind=maxf(0,m.wind-dt)
		if ai.has("strike_plan"): move_attacker(m,ai.strike_plan)
		if m.wind<=0 and m.move_id>=0: resolve_enemy_attack(i,actors)
		return
	if style==Book.Attribute.WARRIOR and ai.holds>0 and not m.guard: demonstrate(ai,k,-1)
	m.guard=ai.holds>0
	if style==Book.Attribute.SHIELD and m.has("raising"):
		m.raising-=dt
		if m.raising<=0:
			m.erase("raising")
			demonstrate(ai,k,19)
			ai.holds=1.72
			m.guard=true
		return
	if style==Book.Attribute.SHIELD and m.guard: return
	var supervised=not ai.has("overseer") or mobs[ai.overseer].hp>0
	var previous=ai.target
	ai.target=0
	var best=0.
	var nearest=0
	var distance=19.0
	if not ai["return"] or m.p.distance_to(m.home)<12.:
		for id in users:
			var p=actors[id].position
			var d=p.distance_to(m.p)
			if users[id].hp>0 and d<=distance:
				distance=d
				nearest=id
			if k==3 and not foreman_range(m,p): continue
			if k==UNICORN_KIND and id!=previous and now-assists[i].get(id,-100.)>12.: continue
			if not supervised and now-assists[i].get(id,-100.)>5.: continue
			if users[id].hp<=0 or routes.safe(p) or (k!=3 and p.distance_to(m.home)>14): continue
			var seen=id==previous or now-assists[i].get(id,-100.)<4. or ai.alert>0
			if m.has("miner") and not seen and d>3.2: continue
			if not seen and (d>DETECTION[k] or not routes.clear(m.p,p)): continue
			var score=18-d+(3 if id==previous else 0)+(5 if assists[i].has(id) else 0)
			if score>best:
				best=score
				ai.target=id
	if ai.target:
		scale_health(i,ai.target,true)
		ai.lost=0.
		ai.idle=0.
		ai.heal=0.
		ai["return"]=false
	elif previous:
		ai.lost=2.4
	if ai.lost>0:
		ai.lost=maxf(0.,ai.lost-dt)
		if ai.lost<=0:
			ai["return"]=true
			for courier in users.values():
				if courier.focus==i: stop_series(courier)
		return
	var goal=m.home
	var speed=3.
	if not ai.target:
		if ai["return"]:
			if m.p.distance_to(m.home)<.45:
				ai["return"]=false
				ai.used=false
				ai.idle=0.
				ai.heal=0.
				ai.erase("demonstrated")
				assists[i].clear()
		else:
			ai.idle+=dt
			if ai.idle>=4. and m.hp<m.max:
				ai.heal+=dt*m.max*.065
				m.hp=mini(m.max,m.hp+int(ai.heal))
				ai.heal-=int(ai.heal)
			if m.hp==m.max:
				ai.erase("hp_locked")
				scale_health(i,nearest,false)
			if k==UNICORN_KIND:
				if not ai.has("wander") or now>=ai.get("wander_until",0.):
					ai.wander_until=now+randf_range(4.5,8.5)
					var angle=randf_range(0.,TAU)
					var spot=m.home+forward(angle)*randf_range(1.7,UNICORN_ROAM)
					var cell=routes.free_cell(spot)
					ai.wander=Vector3(cell.x,m.home.y,cell.y)
				if m.p.distance_to(ai.wander)<.65: return
				goal=ai.wander
				speed=1.04
			elif k==3:
				var path=COLD_ROUTE if m.get("west",false) else PATROL
				var offset=Vector3.ZERO if m.get("west",false) else Hex.SHIFT
				var leg=ai.get("leg",0)
				if m.p.distance_to(path[leg]+offset)<.36: leg=(leg+1)%path.size()
				ai.leg=leg
				goal=path[leg]+offset
				speed=1.64
			elif m.has("miner"):
				if m.p.distance_to(m.home)<.35:
					m.working=supervised
					m.yaw=PI if m.home.z in [-29.,-37.] else 0.
					return
			elif k==5:
				goal=m.home+Vector3(3.2*sin(now*.34+i),0,2.8*cos(now*.34+i))
				speed=1.28
			elif style==Book.Attribute.SPEAR:
				goal=m.home+Vector3(1.37*sin(now*.32),0,3.8*cos(now*.32))
				speed=1.36
			elif k in [4,6]:
				goal=m.home+Vector3(3.5*sin(now*.25),0,3.*cos(now*.25))
				speed=1.12
			else:
				goal.x+=1.2*sin(now*.56+i)
				speed=.85
	elif actors.has(ai.target):
		goal=actors[ai.target].position
		var v=goal-m.p
		var d=v.length()
		var at_rear=style==Book.Attribute.HOOVES and d<2.34 and facing(m.yaw,-v,.78)
		if not at_rear: m.yaw=atan2(v.x,v.z)
		var move=Threat.choose(k,d,m.move_id,m.serial,m.has("miner"),at_rear)
		speed=CHASE[k]
		if style==Book.Attribute.SHIELD and d<3.65 and ai.get("ward",0.)<=now and routes.clear(m.p,goal):
			ai.ward=now+8.5
			m.raising=.64
			return
		if k==1 and m.hp<m.max*.48 and not ai.used:
			ai.used=true
			ai.retreat=.78
			for j in mobs.size():
				if mobs[j].kind==1 and j!=i and mobs[j].p.distance_to(m.p)<13: senses[j].alert=2.
		if ai.retreat>0:
			goal=m.p-v.normalized()*2+Vector3(v.z,0,-v.x).normalized()*1.5
		elif style==Book.Attribute.SPEAR and d<2.8 and ai.timer>.42:
			goal=m.p-v.normalized()*1.7
			speed=2.1
		elif k==5 and ai.timer>.42 and d<4.4:
			# Slide sideways after impact to set up a new firing angle.
			goal=m.p+Vector3(v.z,0,-v.x).normalized()*(1. if m.serial%2 else -1.)-v.normalized()*.4
			speed=2.15
		elif d<1.38 and ai.timer>0:
			goal=m.p-v.normalized()*.58
			speed=2.
		elif d<Threat.ENGAGE[move]-.14 and routes.clear(m.p,goal):
			if ai.timer<=0 and not m.guard:
				if k in [7,8]:
					for other in mobs:
						if other.wind>.5 and other.p.distance_to(m.p)<9.: return
				begin_enemy_attack(i,move)
			elif k==1 and ai.timer>.6:
				goal=m.p+Vector3(v.z,0,-v.x).normalized()
				speed=1.4
			else: return
			if m.wind>0: return
	if goal.distance_to(m.p)<.09: return
	var next=routes.step(Vector3(m.p.x,0,m.p.z),goal,dt*speed)
	if k in [1,2,7,8] and Hex.region(m.home)!=0:
		if Hex.region(next)!=Hex.region(m.home): return
		next.y=preload("res://scripts/terrain.gd").elevation(next.x,next.z)
	if k in [5,6] and Hex.region(next)!=1: return
	if k==3 and not foreman_range(m,next):
		ai["return"]=true
		return
	if k!=3 and next.distance_to(m.home)>15: ai["return"]=true
	if not ai.target: m.yaw=atan2(next.x-m.p.x,next.z-m.p.z)
	m.walk=next.distance_to(m.p)>.001
	if k==3 or next.distance_to(m.home)<=15: m.p=next

const PATHS=["Bez specjalizacji","Strażnik Szlaku","Tropiciel Mgły"]

func at_smith_station(p,point):
	var anchor=point
	if point==T.WORKSHOP: anchor.x+=clampf(p.x-point.x,-.94,.94)
	return p.distance_to(anchor)<2.2 and reachable(routes,p,anchor)

func forge(id,op,item,revision):
	var u=users[id]
	if not service(u,"forge") or u.offer.is_empty() or revision!=u.revision: return
	if op=="craft":
		if item<0: return
		var expected=item / 1000
		item=item % 1000
		if item not in u.offer: return
		var plan=Forge.plan(u,item)
		if expected!=plan[2]: return
		produce(id,[item,plan[0],plan[1]],1,"Ruta",plan)
		return
	if op=="pin_design":
		var index=u.offer.find(item)
		if index<0: return
		var copy=u.duplicate()
		copy.locks^=1<<index
		copy.revision+=1
		if save_user(id,copy): u.merge(copy,true)
		return
	var cost=Forge.fee(u.level)
	if item!=cost or u.gold<cost: return
	var next=Forge.draw(u)
	if next.is_empty():
		note(id,"Brak innego zestawu • złoto pozostaje w sakwie")
		return
	var draft=u.duplicate()
	draft.gold-=cost
	draft.offer=next
	draft.revision+=1
	if save_user(id,draft):
		u.merge(draft,true)

func produce(id,recipe,amount,owner,plan=[]):
	var u=users[id]
	var item=recipe[0]
	if u.level<C.D[item][2] or u.gold<recipe[1]:
		note(id,"Sprawdź poziom i koszt pracy")
		return
	var draft=u.duplicate(true)
	for ingredient in recipe[2]:
		for unit in (plan[3] if plan else 1):
			if not consume(draft,ingredient):
				note(id,"Brakuje • "+C.D[ingredient][0])
				return
	var slot=draft.bag.find(0)
	if not give(draft,item,amount):
		note(id,"Zwolnij miejsce w torbie")
		return
	if plan:
		if slot<0 or draft.bag[slot]!=item: return
		draft.ranks[slot]=plan[2]
		draft.revision+=1
		draft.smith_seq+=1
	draft.gold-=recipe[1]
	if not commit_event(id,draft,"craft" if plan else "cook",0): return
	note(id,owner+" • "+(C.title(item,plan[2]) if plan else C.named(item,amount)))

# Never alter the shared polygons used by hurt() while tailoring a snapshot.
func observed_mobs(id):
	var result=mobs.duplicate()
	for i in mobs.size():
		var m=mobs[i]
		if Book.style(m.kind)==Book.Attribute.WARRIOR and m.guard and Threat.known(users[id],m.kind,-1):
			result[i]=m.duplicate()
			result[i].read_guard=true
		if m.zone.is_empty() or m.move_id<0: continue
		if not Threat.telegraphed(users[id],m.kind,m.move_id):
			result[i]=m.duplicate()
			result[i].zone=[]
	for i in result.size():
		if result[i].has("instinct"):
			result[i]=result[i].duplicate()
			result[i].erase("instinct")
	return result

func sealed_crossing(before,after):
	# A one-way plane leaves retreat possible even on the respawn tick.
	return before.z>=Hex.SEAL_Z and after.z<Hex.SEAL_Z and absf(after.x)<9. and (mobs[10].hp>0 or mobs[11].hp>0)
