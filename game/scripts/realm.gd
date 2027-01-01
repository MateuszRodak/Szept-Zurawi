extends "res://scripts/trades.gd"
const NPC = ["Elder","Smith","Trader","Scout","Healer","SnowKeeper"]
const POS = [Vector3(1,0,1),Vector3(-5,0,-8),Vector3(5,0,-1),Vector3(2,0,-12),Vector3(-5,0,2),Vector3(19,1,121)]
static var FOES = Book.SPECIES
static var NAMES = Book.NAMES
static var BASE_HP=Book.KINDS.map(func(k): return k.base_hp)
const HP_PER_LEVEL_PERCENT=10
static func level_hp_bonus(base,monster_level,player_level):
	return roundi(base*maxi(0,monster_level-player_level)*HP_PER_LEVEL_PERCENT/100.0)

static func monster_hp(mob,level_bonus=0):
	var total=BASE_HP[mob.kind]+C.innate_stat(mob.effect_profiles,4)+level_bonus
	return total+roundi(total*mob.get("pack_peers",0)*Threat.PACK_HP_PERCENT/100.)
const Threat=preload("res://scripts/threat.gd")
static var PERIOD=Book.KINDS.map(func(k): return k.period)
static var CHASE=Book.KINDS.map(func(k): return k.chase)
static var RESPAWN=Book.KINDS.map(func(k): return k.respawn)
static var POWER=Book.KINDS.map(func(k): return k.power)
static var LEVEL=Book.KINDS.map(func(k): return k.level)
var routes=preload("res://scripts/routes.gd").new()
var mobs=[]
var assists=[]
var senses=[]
var squads={}
const SQUAD_SPAWNS={
	"frost_patrol":{"center":Hex.FROST_PATROL,"members":{Book.SNOW_WOLF:3},"radius":5.2,"pace":.22},
	"landing":{"center":Hex.BOG_CAMPS[0],"members":{Book.PORTER:2},"legs":Vector2(4,0)},
	"tally":{"center":Hex.BOG_CAMPS[0]+Vector2(1,5),"members":{Book.PORTER:1},"legs":Vector2(3,0)},
	"wagons":{"center":Hex.BOG_CAMPS[1],"members":{Book.PORTER:2},"legs":Vector2(5,0)},
	"cart":{"center":Hex.BOG_CAMPS[1]+Vector2(-2,6),"members":{Book.PORTER:2},"legs":Vector2(4,0)},
	"stock":{"center":Hex.BOG_CAMPS[2],"members":{Book.PORTER:3},"legs":Vector2(5,0)},
	"palisade":{"center":Hex.BOG_CAMPS[2]+Vector2(0,-6),"members":{Book.PORTER:2},"legs":Vector2(5,0)},
	"causeway":{"center":Hex.BOG_TRAILS[0][3],"members":{Book.PORTER:1},"legs":Vector2(8,-8)},
	"cargo":{"center":Hex.BOG_TRAILS[0][5],"members":{Book.PORTER:2},"legs":Vector2(8,7)},
	"shortcut":{"center":Vector2(-101,31),"members":{Book.PORTER:1},"legs":Vector2(10,1)},
	"bank":{"center":Vector2(-131,91),"members":{Book.PORTER:2},"legs":Vector2(9,3.6)},
	"mail":{"center":Vector2(7,-224),"height":4.06,"members":{Book.POSTMAN:1},"legs":Vector2(6,0)}
}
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
static var DETECTION=Book.KINDS.map(func(k): return k.detection)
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
	for i in homes.size():
		var k=courts[i-old_count][0] if i>=old_count else 6 if i==old_count-1 else (i/5 if i<12 else mini(5,i-9))
		var point=homes[i]
		var p=Vector3(point.x,0,point.y)
		if k==3 and i<old_count: p+=Hex.SHIFT
		if i>=old_count: p.y=preload("res://scripts/terrain.gd").elevation(p.x,p.z)
		var mob={"kind":k}
		if k==1 and Hex.region(p)==2:
			mob.miner=true
			mob.working=false
		if k==3 and i>=old_count: mob.west=true
		spawn_member(mob,p)
	for id in SQUAD_SPAWNS: spawn_squad(id,SQUAD_SPAWNS[id])

	generator.configure(mobs,LEVEL,RESPAWN,POS)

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

func spawn_member(mob,p):
	var effects=C.combat_profiles(Book.identify(mob))
	var hp=BASE_HP[mob.kind]+C.innate_stat(effects,4)
	mob.merge({"effect_profiles":effects,"p":p,"home":p,"hp":hp,"max":hp,"yaw":0.,"walk":false,"wind":0.,"recover":0.,"move_id":-1,"serial":0,"zone":[],"guard":false,"hit":0.,"fade":0.})
	mobs.append(mob)
	assists.append({})
	senses.append({"lost":0.,"heal":0.,"timer":0.,"target":0,"return":false,"respawn":0.,"retreat":0.,"used":false,"holds":0.,"idle":0.})
	return mobs.size()-1

func spawn_squad(id,spec):
	assert(not squads.has(id))
	var center=Vector3(spec.center.x,spec.get("height",0.),spec.center.y)
	var group={"members":[],"center":center,"route":spec}
	if spec.has("legs"):
		group.delta=Vector3(spec.legs.x,0,spec.legs.y)
		group.duration=2.*group.delta.length()/1.24
		group.phase=squads.size()*2.13
	squads[id]=group
	var size=0
	for count in spec.members.values(): size+=count
	for variant in spec.members:
		var row=Book.VARIANTS[variant]
		for n in spec.members[variant]:
			var angle=TAU*group.members.size()/size
			var mob={"kind":row.kind}
			if row.has("tag"): mob[row.tag]=true
			if size>1:
				assert(Book.compatible(Book.encounter(variant,true)))
				mob.group_id=id
			var offset=forward(angle)*maxf(1.85,size*.36) if size>1 else Vector3.ZERO
			if spec.has("legs") and size==2:
				offset=group.delta.cross(Vector3.UP).normalized()*(1.15 if n==0 else -1.15)
			var loads=Book.KINDS[mob.kind].get("loads",[])
			if loads: mob.load_id=mobs.size()%loads.size()
			var i=spawn_member(mob,center+offset)
			group.members.append(i)
			senses[i].patrol=id
			senses[i].angle=angle
			senses[i].offset=offset
	refresh_squad(id)

# Only membership changes affect this bonus. The level term stays locked.
func refresh_squad(id):
	var members=squads[id].members
	var living=members.filter(func(j): return mobs[j].hp>0)
	for j in living:
		var m=mobs[j]
		if not Book.has_style(m,Book.Attribute.PACK): continue
		var ratio=float(m.hp)/m.max
		m.pack_peers=living.size()-1
		m.max=monster_hp(m,senses[j].get("level_bonus",0))
		m.hp=clampi(roundi(ratio*m.max),1,m.max)

func alert_squad(i,target):
	if not mobs[i].has("group_id"): return
	for j in squads[mobs[i].group_id].members:
		if mobs[j].hp<=0: continue
		var ai=senses[j]
		ai.target=target
		ai.lost=0.
		ai["return"]=false
		ai.idle=0.
		scale_health(j,target,true)

func patrol_goal(ai):
	var group=squads[ai.patrol]
	if group.has("delta"):
		var leg=group.duration+group.route.get("pause",2.4)
		var elapsed=fposmod(now+group.phase,2.*leg)
		var along=minf(1.,fmod(elapsed,leg)/group.duration)*2.-1.
		return group.center+group.delta*(along if elapsed<leg else -along)+ai.offset
	var t=now*group.route.pace
	var path=Vector3(sin(t),0,.72*cos(t))*group.route.radius
	return group.center+path+ai.offset.rotated(Vector3.UP,.24*sin(t+ai.angle))

func separate(i,goal):
	var ai=senses[i]
	var p=mobs[i].p
	var push=Vector3.ZERO
	for j in squads[mobs[i].group_id].members:
		if i==j or not mobs[j].hp: continue
		var away=p-mobs[j].p
		away.y=0
		var d=away.length()
		if d<1.6: push+=(away/d if d>.001 else forward(ai.angle))*(1.6-d)
	if push.is_zero_approx(): return goal
	return p+(goal-p).limit_length(1.)+push*1.8

func setup():
	for i in mobs.size():
		var m=mobs[i]
		var c=routes.free_cell(m.home)
		m.home=Vector3(c.x,0,c.y)
		if Hex.region(m.home) in [2,3,4] or senses[i].has("patrol"): m.home.y=preload("res://scripts/terrain.gd").elevation(c.x,c.y)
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

const MEALS=T.MEALS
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
	var extra=extra_errand(u,owner)
	if extra:
		var rewards=[extra.item]
		if extra.compare not in d.bag and extra.compare not in d.gear: rewards.append(extra.compare)
		for item in rewards:
			if not give(d,item):
				note(id,"Zwolnij miejsce na obuwie • %d"%rewards.size())
				return
	if row[0]=="practice":
		for item in [2,17,18]:
			if item==17 and item in d.bag: continue
			if not give(d,item):
				note(id,"Zwolnij miejsce na kaftan, opatrunek i chleb")
				return
	commit_event(id,d,"hand_in",owner)

func moving(body):
	return body.jump or body.command.length_squared()>.0001 or (body.is_inside_tree() and not body.is_on_floor())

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
	if op=="barnaba":
		visit_wreck(id,body.position,a,b)
		return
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
		if a not in INSPECTIONS or not doing(u,a,"inspect") or u.task: return
		if a==0 and not T.within(body.position,T.WOOD_SAMPLE,1): return
		if a==4 and not T.within(body.position,C.PATCH,2): return
		if a==1 and not station_access("bench",body.position,routes): return
		if a==2 and not T.at_depot(body.position): return
		commit_event(id,u.duplicate(true),"inspect",a)
		return
	if op=="seal_quest":
		if a!=u.seal_quest: return
		if body.position.distance_to(POS[5])>2.9 or not reachable(routes,body.position,POS[5]): return
		if seal_ready(u):
			var draft=u.duplicate(true)
			if u.seal_quest==1: take(draft,draft.bag.find(C.SEAL))
			draft.seal_quest=2
			draft.orb_open=1
			recalc(draft)
			if save_milestone(id,draft):
				u.merge(draft,true)
				note(id,"Serce ze śniegu • Odblokowano miejsce na Żurawit")
			return
		if u.seal_quest!=0: return
		var copy=u.duplicate(true)
		copy.seal_quest=2 if u.orb_open else 1
		if save_milestone(id,copy):
			u.merge(copy,true)
			note(id,"Serce ze śniegu • "+("Ukończono" if u.orb_open else READY if seal_ready(u) else "Przynieś pieczęć Witoszowi"))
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
		if a<0 or a>=group.choices.size() or u.level<C.REQUIRED_LEVEL[group.choices[a].id] or a==u[group.field]: return
		if u.peace>0 or u.lock>0 or u.focus>=0 or u.attack or u.queued>=0: return
		if group.field=="support" and u.aura>0: return
		var draft=u.duplicate()
		draft[group.field]=a
		if save_user(id,draft): u[group.field]=a
		return
	if op=="judgment":
		var ability=C.Skills.JUDGMENT
		var required=C.Equipment.requirement(ability.id)
		if not C.Equipment.compatible(u.gear,required):
			note(id,required.message)
			return
		if u.cd[C.JUDGMENT_SLOT]>0 or u.broken>0: return
		var draft=u.duplicate(true)
		var stamp=Time.get_unix_time_from_system()
		draft.judgment=ability.duration
		draft.judgment_end=stamp+ability.duration
		draft.cd[C.JUDGMENT_SLOT]=ability.cooldown
		draft.judgment_ready=stamp+ability.cooldown
		recalc(draft)
		if save_user(id,draft): u.merge(draft,true)
		return
	if op=="support":
		if u.support<0 or u.cd[4]>0 or u.lock>0 or u.broken>0 or u.aura>0 or u.bandage>0 or u.task: return
		var ability=C.SUPPORT[u.support]
		if u.level<C.REQUIRED_LEVEL[ability.id] or u.sp<ability.cost or routes.safe(body.position): return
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
			var message="Mira • Pokonaj nieumarłego w Ruinach. Gdy wrócisz, nauczę cię nosić jaja na pasie."
			match u.echo_job:
				0: copy.echo_job=1
				1: pass
				3:
					if not C.active_eggs(u.gear,u.eggs).any(func(k): return k!=0):
						note(id,"Załóż jajo w jednej z dwóch kieszeni pasa")
						return
					copy.echo_job=4
					copy.gold+=18
					message="Mira • Teraz wypatruj jaj z cechami w łupach pokonanych stworzeń. +18 [coin]"
				2:
					if not give(copy,C.EMPTY_EGG):
						note(id,"Zwolnij miejsce na Puste jajo")
						return
					copy.echo_job=3
					message="Puste jajo • +%d maks. HP na pasie. Załóż pas, kliknij jajo dwa razy i wróć do listu."%C.EMPTY_EGG_HP
				_: return
			if save_user(id,copy):
				u.merge(copy,true)
				if copy.echo_job==3: item_notice(id,C.EMPTY_EGG,1)
				note(id,message)
			return
		copy.records|=1<<a
		if a==2 and not give(copy,56,2,null,"cache"):
			note(id,"Zwolnij miejsce na dwie sztabki srebra")
			return
		var reward=0 if a==2 else 8
		copy.gold+=reward
		if save_user(id,copy):
			u.merge(copy,true)
			if a==2:
				item_notice(id,56,2)
				return
			var text="Księga szybu • Sprawdź spis we wschodnich arkadach Placu Zamkowego" if a==0 else "Spis dostaw • Sprawdź księgę w zachodniej maszynowni kopalni"
			if u.records==3: text="Ostatni transport • Szukaj skrzyni u stóp żurawia na Placu"
			note(id,text+" • +%d [coin]"%reward)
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
			note(id,"List spod skał • "+(READY+" • Ruta" if a==0 else "+12 [coin]"))
		return
	if op in ["gather","process"]:
		start_work(id,body,op,a,b,routes)
		return
	if op=="material" and b in [0,1]:
		search_material(id,a,b==1)
		return
	if op=="order":
		commission(id,body,a,b,POS,routes)
		return
	if op=="training" and a in [0,1]:
		u.practice=0.
		u.trained=a
		save_user(id)
		return
	if op=="cook" and a>=0 and a<MEALS.size() and station_access("hearth",body.position,routes):
		if not service(u,"kitchen"): return
		produce(id,MEALS[a],1,"Malwa")
		return
	if op=="upgrade":
		if service(u,"upgrade") and smith_access(body.position,"anvil"): upgrade(id,a,b)
		return
	if op in ["craft","reroll","pin_design"] and smith_access(body.position,"workshop"):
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
	if op in ["swap","use","discard","split"]: inventory(id,op,a,b)
	if op=="pickup" and a>=0: collect(id,body.position,a)
	if op!="skill" or a<0 or a>2 or u.cd[a]>0 or u.broken>0: return
	var special=C.SPECIALS[u.special]
	if not from_queue and u.focus>=0 and a==1 and u.level>=C.REQUIRED_LEVEL[special.id]:
		u.queued=1
		return
	if u.pose==4 and a in [0,2]: interrupt_cast(id,"action")
	if u.lock>0:
		if a!=2 or u.focus<0 or u.pose!=1 or u.sp<C.Skills.dodge_cost(u.pathway): return
		u.attack={}
		u.chain=0.
	if a==2:
		u.queued=-1
		u.evaded=false
	if a==1 and special.get("movement",false) and moving(body): return
	if a==1 and (u.level<C.REQUIRED_LEVEL[special.id] or u.fervor>0 or u.brake>0): return
	var k=u.gear[0]
	var practice=a==0 and (doing(u,3,"practice") or (service(u,"practice") and not u.trained)) and u.practice<=0 and body.position.distance_to(POS[3])<=2.4 and routes.safe(body.position)
	if not k and a!=2:
		note(id,"Załóż broń w torbie • I")
		return
	var spec=C.WEAPONS.get(k,C.WEAPONS[1])
	var cost=[spec[4],special.cost,C.Skills.dodge_cost(u.pathway)][a]
	if u.sp<cost:
		note(id,"Odpocznij • za mało wytrzymałości")
		return
	stop_work(id)
	interrupt_cast(id,"action")
	u.sp-=cost
	u.rest=.62 if a else .36
	u.stance=2.
	u.pose=a+1
	u.block=false
	var cadence=spec[2]*100./(100+u.speed_bonus)
	if a==1 and special.id in C.CASTS:
		u.pose=4
		begin_cast(u,special.id)
		save_user(id)
		return
	u.cd[a]=[cadence,special.cooldown,C.Skills.DODGE.cooldown][a]
	u.cd_span[a]=u.cd[a]
	if a==1: u.special_ready=Time.get_unix_time_from_system()+special.cooldown
	u.lock=[cadence-.1,C.heavy_lock(k),.44][a]
	if a==2:
		if u.practice>0 and u.practice<.47:
			u.trained=1
			u.practice=0.
			save_user(id)
			note(id,"Żelis • W samą porę. Możesz ruszać na trakt.")
		u.roll=C.Skills.DODGE.duration
		u.dash=body.command.normalized() if body.command.length()>.1 else -Vector2(sin(body.facing),cos(body.facing))
		return
	u.combo=(u.combo%3+1) if a==0 and u.chain>0 else 1
	u.chain=maxf(1.65,spec[2]+.38) if a==0 else 0.
	var automatic=from_queue and a==0
	# Freeze the timing of the current swing even if a buff changes mid-strike.
	u.swing_wind=C.heavy_wind(k) if a else spec[3]
	if not a and u.judgment>0: u.swing_wind*=cadence/spec[2]
	u.attack={"practice":practice,"automatic":automatic,"arm_series":u.auto_enabled and not from_queue and a==0,
		"harmless":routes.safe(body.position) or u.outside>0,
		"wind":u.swing_wind,"target":u.focus if automatic else -1,"dir":body.facing,"weapon":k,"heavy":a==1}
	body.heading=body.facing

static func modified_damage(base,crit,fervor,brake=0.,judgment=0.):
	var multiplier=1.+C.SPECIALS[C.FERVOR].bonus*.01 if fervor>0 else 1.
	if brake>0: multiplier*=1.+C.Skills.BRAKE.bonus*.01
	if crit and judgment>0: multiplier*=1.+C.Skills.JUDGMENT.critical_damage*.01
	return roundi(base*(1.5 if crit else 1.)*multiplier)

# Only the server picks a reference player. Keep one pool until the encounter ends.
func scale_health(i,id,engaged):
	var m=mobs[i]
	var ai=senses[i]
	if ai.has("hp_locked") or m.hp!=m.max: return
	var k=m.kind
	ai.level_bonus=level_hp_bonus(BASE_HP[k],LEVEL[k],users[id].level) if id else 0
	m.max=monster_hp(m,ai.level_bonus)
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
	alert_squad(target,id)
	var crit=randf()<u.crit*.01
	var bounds=C.damage_range(k,u.power,u.combo,swing.heavy,u.quality[u.bag.size()])
	var base=randi_range(bounds.x,bounds.y)
	# Unbiased fractional carry keeps a dagger and a heavy axe on the same bonus per second.
	if u.passive_hit>0:
		base+=floori(u.passive_hit)+int(randf()<fposmod(u.passive_hit,1.))
	var regain=echo_power(u,82) if crit else 0
	u.sp=minf(100,u.sp+regain)
	if crit and u.judgment>0: u.critical_serial+=1
	var dmg=modified_damage(base,crit,u.fervor,u.brake,u.judgment)
	var bonus=echo_strike(u,crit)
	bonus+=strike_traits(u,swing.heavy)
	if bonus: dmg=roundi(dmg*(100+bonus)*.01)
	if m.guard and m.get("counter",false):
		dmg=maxi(1,roundi(dmg*.2))
		m.guard=false
		var ai=senses[target]
		ai.holds=0.
		ai.timer=PERIOD[m.kind]*100./(100+C.innate_stat(m.effect_profiles,3))
		m.move_id=Threat.RIPOSTE
		m.serial+=1
		m.zone=Threat.area(m.move_id,m.p,m.yaw,routes)
		m.wind=Threat.duration(m.move_id)
	elif m.guard and facing(m.yaw,body.position-m.p,.1):
		if k==8 or swing.heavy:
			senses[target].holds=0.
			m.guard=false
			if Threat.known(u,Threat.GUARD): note(id,"Garda przełamana")
		else:
			dmg=maxi(1,dmg/4)
			if Threat.known(u,Threat.GUARD): note(id,"Garda • obejdź cel lub użyj ciężkiego ciosu")
	dmg=Book.damage(dmg,u.bestiary,Book.identify(m),m.has("group_id"))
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

func strike_traits(actor,heavy):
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
	if heavy and has_trait(actor,9): bonus+=15
	if has_trait(actor,4) and actor.hp*2<max_health(actor): bonus+=18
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
	if state: actor.instinct=state
	damage=maxi(1,roundi(damage-armor))
	if has_trait(actor,5) and actor.hp*4>max_health(actor)*3:
		damage=maxi(1,roundi(damage*.8))
	return damage

func equipped_eggs(u):
	return C.active_eggs(u.gear,u.eggs)

func echo_strike(u,crit):
	var percent=0
	for egg in equipped_eggs(u):
		match egg:
			80:
				if u.claw>8.: percent+=C.ECHO_TRAITS[egg][2]
			82:
				if crit: percent+=C.ECHO_TRAITS[egg][2]
			86:
				if u.riposte>0.:
					percent+=C.ECHO_TRAITS[egg][2]
					u.riposte=0.
	return percent

func echo_power(u,item):
	if item not in equipped_eggs(u): return 0
	var spec=C.EGGS[item]
	return spec[2] if Book.level(u.bestiary[spec[0]])>=6 else spec[1]

static func hunt_target(m):
	return Hex.region(m.home)==HUNT_REGIONS.get(m.kind,-1)

static func echo_target(m):
	return Hex.region(m.home)==3 and Book.family(m.kind)==Book.Attribute.UNDEAD and C.EGG_ODDS[m.kind]>0.

func roll_loot(variant,grouped=false):
	return C.roll(variant,grouped)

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
	m.erase("counter")
	if m.has("group_id"): refresh_squad(m.group_id)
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
	var variant=Book.identify(m)
	var skinner=0
	for id in assists[i]:
		if not users.has(id) or now-assists[i][id]>12.: continue
		var spec=Book.KINDS[k]
		var xp=spec.xp
		var gold=randi_range(spec.gold[0],spec.gold[1]) if not spec.has("coin_chance") or randf()<spec.coin_chance else 0
		var participant=users[id]
		if participant.echo_job==1 and echo_target(m):
			participant.echo_job=2
			note(id,"Wróć do księgi Miry w leśnym archiwum po Puste jajo")
		participant.sp=minf(100,participant.sp+echo_power(participant,83))
		var refund=echo_power(participant,81)
		if refund and participant.cd[4]>0:
			participant.cd[4]=maxf(participant.aura,participant.cd[4]-refund)
			participant.support_ready=Time.get_unix_time_from_system()+participant.cd[4]
		participant.order_book.record(participant,"family",Book.family(k))
		participant.order_book.record(participant,"variant",variant)
		var earned=gain(id,xp,gold)
		if earned or gold: note(id,("+%d PD"%earned if earned else "")+("   •   " if earned and gold else "")+("+%d [coin]"%gold if gold else ""))
		if k in C.SKIN and trained_for(users[id],3) and users[id].kit[3] and (skinner==0 or assists[i][id]>assists[i][skinner]): skinner=id
		var fresh_start=participant.loot.size()
		var grouped=m.has("group_id")
		var drops=roll_loot(variant,grouped)
		spawn_loot(id,m.p,drops,variant,grouped)
		var messages=[]
		if echo_target(m): messages=campaign_event(participant,"ruins",3)
		elif hunt_target(m): messages=campaign_event(participant,"hunt",k)
		participant.species[variant]+=1
		var counts=users[id].bestiary
		for message in Book.award(counts,variant,grouped).split("\n"): note(id,message)
		# A hunt records habitat even when the roll produced no item.
		var habitat="habitat:"+str(k)
		var sector=survey_sector(m.home)
		var book=users[id].knowledge
		if not book.has(habitat): book[habitat]=[]
		if sector not in book[habitat]: book[habitat].append(sector)
		var formation="formation:"+str(variant)
		if formation not in book: book[formation]=[]
		if grouped not in book[formation]: book[formation].append(grouped)
		var location="range:"+str(variant)
		var region=Hex.region(m.home)
		if not book.has(location): book[location]=[]
		if region not in book[location]: book[location].append(region)
		if collect(id,m.p,0,fresh_start):
			if participant.species[variant]==1:
				events.append([id,"bestiary","Katalog potworów • "+Book.title(variant)])
			for message in messages: note(id,message)
	if skinner:
		var ground=m.p
		if Hex.region(ground)==1: ground.y=preload("res://scripts/terrain.gd").elevation(ground.x,ground.z)
		carcasses[1000+i]=[ground,skinner,now+52.,k]
	assists[i].clear()

const AUTOSAVE_SECONDS=5.

func tick(dt,actors):
	now+=dt
	expire_resources(routes)
	for id in users:
		var u=users[id]
		var body=actors[id]
		body.override_move=null
		body.stance=false
		u.outside=.6 if routes.safe(body.position) else maxf(0,u.outside-dt)
		if u.practice>0:
			u.practice=maxf(0,u.practice-dt)
			if u.practice<=0: note(id,"Żelis • Spróbuj ponownie. Unik na złoty sygnał.")
		for buff in ["brake","judgment"]:
			if u[buff]<=0: continue
			u[buff]=maxf(0.,u[buff]-dt)
			if not u[buff]:
				u[buff+"_end"]=0.
				recalc(u)
		for field in ["aura","riposte","claw","slow","fervor","lock","chain","roll","flash","dead","rest","broken","stance"]: u[field]=maxf(0,u[field]-dt)
		for j in u.cd.size(): u.cd[j]=maxf(0,u.cd[j]-dt)
		if u.has("bleed"): tick_bleed(u,dt)
		while u.loot.size() and u.loot[0][4]<=now: u.loot.pop_front()
		if u.hp<=0:
			stop_series(u)
			body.command=Vector2.ZERO
			body.jump=false
			if u.dead<=0:
				u.hp=u.maxhp
				u.sp=100.
				u.location={}
				body.position=Vector3(0,.1,4)
			continue
		if u.casting and moving(body): interrupt_cast(id,"movement")
		if u.lock<=0:
			if u.pose==4: finish_cast(id)
			u.pose=0
		if u.attack.size():
			u.attack.wind-=dt
			body.facing=u.attack.dir
			if u.attack.wind<=0: strike(id,body)
		u.block=u.gear[2]==9 and u.guard and u.lock<=0 and u.broken<=0 and u.sp>=2 and Time.get_ticks_msec()-body.last_input<=350
		body.stance=u.block or u.stance>0
		if u.focus>=0 and u.bandage<=0: continue_series(id,body,u)
		body.movement_scale=(1.+u.movement_bonus*.01)*C.movement_factor(u)
		if u.sp<2 or u.block: body.sprint=false
		if u.roll>0: body.override_move=u.dash*(10. if u.pathway==2 else 8.)
		elif u.block: body.override_move=body.command*1.4
		if u.slow>0 and u.roll<=0:
			var pace=body.override_move if u.block else body.command.limit_length()*(7 if body.sprint else 4)*body.movement_scale
			body.override_move=pace*Threat.SLOW_FACTOR
		if u.block: u.sp-=dt*C.Skills.GUARD.drain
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
		if u.block: interrupt_cast(id,"block")
		work_tick(id,actors[id],routes)
		sustain(id,dt)
		if u.hp>0 and trained_for(u,2) and u.kit[2] and actors[id].position.distance_to(C.PATCH)<2.4 and u.harvest<=Time.get_unix_time_from_system():
			spawn_loot(id,C.PATCH,[[38,2],[28,1]])
			u.harvest=Time.get_unix_time_from_system()+300.
			var discovery=discover(u,[38,28],"job:2",C.PATCH)
			if save_user(id): announce(id,discovery)
		elif floori(now/AUTOSAVE_SECONDS)!=floori((now-dt)/AUTOSAVE_SECONDS): save_user(id)

func hurt(m,victim,body):
	if m.kind==3 and not foreman_range(m,body.position): return
	var v=body.position-m.p
	var zone=m.get("zone",[])
	if m.move_id<0:
		var basic=Threat.ATTACKS[Book.family(m.kind)][0]
		zone=Threat.area(basic,m.p,m.yaw,routes,m.get("west",false))
	if victim.hp<=0 or routes.safe(body.position) or not Threat.inside(zone,body.position) or (not Threat.DAMAGE_SCALE.has(m.move_id) and not routes.clear(m.p,body.position)): return
	if victim.roll>.075:
		if not victim.evaded:
			victim.sp=minf(100,victim.sp+echo_power(victim,79))
			victim.cd[2]=maxf(0,victim.cd[2]-echo_power(victim,85)*.1)
			victim.evaded=true
		return
	var damage=POWER[m.kind]+C.innate_stat(m.effect_profiles,1)
	var strong=m.move_id>=0 and Threat.IMPACT[m.move_id]==2
	if Threat.DAMAGE_SCALE.has(m.move_id):
		damage=roundi(damage*Threat.DAMAGE_SCALE[m.move_id])
	elif m.move_id==Threat.DEEP_BITE: damage=roundi(damage*Threat.BITE_MULTIPLIER)
	elif strong: damage=roundi(damage*1.35)
	var bonus=strike_traits(m,strong)
	damage=roundi(damage*(100+bonus)*.01)
	if victim.gear[2]==9 and victim.block and facing(body.facing,-v,.35):
		victim.sp=maxf(0,victim.sp-C.Skills.block_cost(victim.pathway)+echo_power(victim,86))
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
	if m.move_id==Threat.TRIP: victim.slow=Threat.SLOW_TIME
	if victim.task: stop_work(users.find_key(victim))
	victim.peace=5.
	damage=defend_traits(victim,damage,victim.armor)
	if victim.aura>0 and victim.support==0: damage=maxi(1,roundi(damage*(100-C.SUPPORT[0].bonus)/100.))
	if m.move_id==Threat.DEEP_BITE and damage>0:
		# Refresh the duration without postponing the next tick or stacking bites.
		victim.bleed={"time":victim.get("bleed",{}).get("time",Threat.BLEED_INTERVAL),"left":Threat.BLEED_TICKS}
	enemy_damage(victim,damage)
	if victim.hp>0 and victim.hp*2<victim.maxhp and victim.claw<=0 and 80 in equipped_eggs(victim):
		victim.sp=minf(100,victim.sp+echo_power(victim,80))
		victim.claw=12.

func tick_bleed(victim,dt):
	var wound=victim.bleed
	wound.time-=dt
	while wound.time<=0 and wound.left>0 and victim.hp>0:
		wound.time+=Threat.BLEED_INTERVAL
		wound.left-=1
		if victim.task: stop_work(users.find_key(victim))
		enemy_damage(victim,Threat.BLEED_DAMAGE)
	if wound.left<=0 or victim.hp<=0: victim.erase("bleed")

func enemy_damage(victim,damage):
	apply_damage(victim,damage)
	victim.flash=.2
	if victim.hp==0:
		victim.erase("bleed")
		victim.erase("instinct")
		stop_series(victim)
		victim.aura=0.
		victim.location={}
		victim.dead=4.
		victim.attack={}
		victim.pose=0
		victim.block=false

func begin_enemy_attack(i,move):
	var m=mobs[i]
	if move<0 or move not in Threat.owners or Threat.owner(move) not in Book.VARIANTS[Book.identify(m)].attributes:
		return
	var ai=senses[i]
	m.phase=0
	m.move_id=move
	var slot=Book.styles[Book.identify(m)].find(Threat.owner(move))
	if slot>=0: ai.priority=slot+1
	m.zone=Threat.area(move,m.p,m.yaw,routes,m.get("west",false))
	m.serial+=1
	m.wind=Threat.duration(move)
	var interval=PERIOD[m.kind]*100./(100+C.innate_stat(m.effect_profiles,3))
	ai.timer=Threat.COOLDOWN.get(move,interval)
	if Threat.DAMAGE_SCALE.has(move):
		ai.strike_plan={"origin":m.p,"yaw":m.yaw,"move":move,"contacted":{}}

func move_attacker(m,plan):
	var stride=0.
	if plan.move==Threat.UNICORN_CHARGE:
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
	for id in actors:
		if not users.has(id): continue
		if plan:
			# One contact per victim for a whole attack, including overlap and later pulses.
			if plan.contacted.has(id) or not Threat.inside(m.zone,actors[id].position): continue
			plan.contacted[id]=true
		hurt(m,users[id],actors[id])
	if plan and m.phase+1<Threat.PHASES.get(plan.move,1):
		m.phase+=1
		if plan.move==Threat.UNICORN_BUCK: m.move_id=Threat.UNICORN_BUCK_RIGHT
		m.zone=Threat.area(m.move_id,plan.origin,plan.yaw,routes,false,m.phase)
		m.wind=Threat.PHASE_DELAY
		return
	ai.erase("strike_plan")
	m.recover=Threat.MOVES[m.move_id][3]
	m.zone=[]
	if Book.has_style(m,Book.Attribute.WARRIOR):
		m.erase("counter")
		ai.holds=1.15+m.recover

func brain(i,dt,actors):
	var m=mobs[i]
	var ai=senses[i]
	var k=m.kind
	var styles=Book.styles[Book.identify(m)]
	for field in ["timer","retreat","holds"]: ai[field]=maxf(0,ai[field]-dt)
	m.hit=maxf(0,m.hit-dt)
	m.walk=false
	if m.has("miner"): m.working=false
	if m.hp<=0:
		m.fade=maxf(0,m.fade-dt)
		ai.respawn-=dt
		if ai.respawn<=0:
			m.p=m.home
			ai.target=0
			ai.lost=0.
			ai.erase("hp_locked")
			ai.level_bonus=0
			m.max=monster_hp(m)
			m.hp=m.max
			if m.has("group_id"):
				refresh_squad(m.group_id)
				for j in squads[m.group_id].members:
					if senses[j].target and users.has(senses[j].target):
						alert_squad(i,senses[j].target)
						break
			m.erase("instinct")
			ai.used=false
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
	m.guard=ai.holds>0
	if Book.Attribute.SHIELD in styles and m.has("raising"):
		m.raising-=dt
		if m.raising<=0:
			m.erase("raising")
			m.counter=true
			ai.holds=1.72
			m.guard=true
		return
	if m.get("counter",false) and m.guard: return
	var supervised=not ai.has("overseer") or mobs[ai.overseer].hp>0
	var previous=ai.target
	var home=squads[ai.patrol].center if ai.has("patrol") else m.home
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
			if users[id].hp<=0 or routes.safe(p) or (k!=3 and p.distance_to(home)>14): continue
			var seen=id==previous or now-assists[i].get(id,-100.)<4.
			if m.has("miner") and not seen and d>3.2: continue
			if not seen and (d>DETECTION[k] or not routes.clear(m.p,p)): continue
			var score=18-d+(3 if id==previous else 0)+(5 if assists[i].has(id) else 0)
			if score>best:
				best=score
				ai.target=id
	if ai.target:
		if previous!=ai.target: alert_squad(i,ai.target)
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
			if Vector2(m.p.x-m.home.x,m.p.z-m.home.z).length()<.45:
				ai["return"]=false
				ai.used=false
				ai.idle=0.
				ai.heal=0.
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
			if ai.has("patrol"):
				goal=patrol_goal(ai)
				speed=1.6
			elif k==UNICORN_KIND:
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
			elif Book.Attribute.SPEAR in styles:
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
		var at_rear=Book.Attribute.HOOVES in styles and d<2.34 and facing(m.yaw,-v,.78)
		if not at_rear: m.yaw=atan2(v.x,v.z)
		var move=Threat.choose(Book.identify(m),d,m.move_id,m.serial,at_rear,ai.get("priority",0))
		speed=CHASE[k]
		if Book.Attribute.SHIELD in styles and d<3.65 and ai.get("ward",0.)<=now and routes.clear(m.p,goal):
			ai.ward=now+8.5
			m.raising=.64
			return
		if k==1 and m.hp<m.max*.48 and not ai.used and not m.has("group_id"):
			ai.used=true
			ai.retreat=.78
		if ai.retreat>0:
			goal=m.p-v.normalized()*2+Vector3(v.z,0,-v.x).normalized()*1.5
		elif Book.Attribute.SPEAR in styles and d<2.8 and ai.timer>.42:
			goal=m.p-v.normalized()*1.7
			speed=2.1
		elif k==5 and ai.timer>.42 and d<4.4:
			# Slide sideways after impact to set up a new firing angle.
			goal=m.p+Vector3(v.z,0,-v.x).normalized()*(1. if m.serial%2 else -1.)-v.normalized()*.4
			speed=2.15
		elif m.has("group_id") and (ai.timer>0 or d>=Threat.ENGAGE[move]-.14):
			# Approach a distinct flank, even while waiting for the next swing.
			var flank=goal+forward(ai.angle)*1.78
			if routes.clear(goal,flank,.35): goal=flank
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
	if m.has("group_id"): goal=separate(i,goal)
	if ai.has("patrol") and squads[ai.patrol].has("delta"): goal.y=m.p.y
	if goal.distance_to(m.p)<.09: return
	var next=routes.step(Vector3(m.p.x,0,m.p.z),goal,dt*speed*C.movement_factor(m))
	if ai.has("patrol") or (k in [1,2,7,8] and Hex.region(m.home)!=0):
		if Hex.region(next)!=Hex.region(home): return
		next.y=preload("res://scripts/terrain.gd").elevation(next.x,next.z)
	if k in [5,6] and Hex.region(next)!=1: return
	if k==3 and not foreman_range(m,next):
		ai["return"]=true
		return
	if k!=3 and next.distance_to(home)>15: ai["return"]=true
	if not ai.target: m.yaw=atan2(next.x-m.p.x,next.z-m.p.z)
	m.walk=next.distance_to(m.p)>.001
	if k==3 or next.distance_to(home)<=15: m.p=next

const PATHS=["Bez specjalizacji","Strażnik Szlaku","Tropiciel Mgły"]

# Ruta can also perform smith services in person at the forge.
func by_smith(p):
	return p.distance_to(POS[1])<2.9 and reachable(routes,p,POS[1])

func smith_access(p,key):
	return by_smith(p) or station_access(key,p,routes)

func forge(id,op,item,revision):
	var u=users[id]
	if revision!=u.revision: return
	if op=="craft":
		if item<0: return
		var expected=item / 1000
		item=item % 1000
		if item not in Forge.designs(u): return
		var plan=Forge.plan(u,item)
		if expected!=plan[2]: return
		produce(id,[item,plan[0],plan[1]],1,"Ruta",plan)
		return
	if not service(u,"forge") or u.offer.is_empty(): return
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
		note(id,"Odświeżono projekty • −%d [coin]"%cost)

func produce(id,recipe,amount,_owner,plan=[]):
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
	draft.order_book.record(draft,"make" if plan else "cook",item,amount)
	if not commit_event(id,draft,"craft" if plan else "cook",0): return
	item_notice(id,item,amount,plan[2] if plan else 0)

# Never alter the shared polygons used by hurt() while tailoring a snapshot.
func observed_mobs(id):
	var result=mobs.duplicate()
	for i in mobs.size():
		var m=mobs[i]
		var reaction=Threat.RIPOSTE if m.get("counter",false) else Threat.GUARD
		if m.guard and Book.has_style(m,Threat.owner(reaction)) and Threat.known(users[id],reaction):
			result[i]=m.duplicate()
			result[i].read_guard=true
		if m.zone.is_empty() or m.move_id<0: continue
		if not Threat.known(users[id],m.move_id):
			result[i]=result[i].duplicate()
			result[i].zone=[]
	for i in result.size():
		if result[i].has("instinct"):
			result[i]=result[i].duplicate()
			result[i].erase("instinct")
	return result

func sealed_crossing(before,after):
	# A one-way plane leaves retreat possible even on the respawn tick.
	return before.z>=Hex.SEAL_Z and after.z<Hex.SEAL_Z and absf(after.x)<9. and (mobs[10].hp>0 or mobs[11].hp>0)

# Only the server advances the private encounter. The stage in each request
# also prevents a repeated click from confirming the following conversation.
func visit_wreck(id,point,site,stage):
	var u=users[id]
	if u.task or stage!=u.barnaba or site<0 or site!=Barnaba.near(u,point): return
	if not reachable(routes,point,Barnaba.POINTS[site]): return
	var d=u.duplicate(true)
	var messages=[]
	if site:
		d.clues|=1<<site
		messages.append(Barnaba.CLUES[site])
		if d.clues==Barnaba.all_clues:
			d.barnaba=Barnaba.HUNT
			messages.append("Ślady prowadzą do Martwego Listonosza na południowy wschód od fontanny.")
	else:
		match stage:
			Barnaba.UNSEEN: d.barnaba=Barnaba.INTRO
			Barnaba.INTRO:
				d.barnaba=Barnaba.SEARCH
				messages.append(Barnaba.TITLE+" • "+Barnaba.goal(d))
			Barnaba.HUNT:
				if C.PARCEL not in d.bag: return
				clear_quest_item(d,C.PARCEL)
				d.barnaba=Barnaba.REPAIR
				messages.append("Druga szansa • Sprawdź materiały w dzienniku zadań.")
			Barnaba.REPAIR:
				if not Barnaba.ready(d): return
				for item in Barnaba.NEEDS:
					for unit in Barnaba.NEEDS[item]:
						if not consume(d,item,false,true): return
				if not give(d,C.COURIER):
					note(id,"Zwolnij miejsce w torbie na skrzydła.")
					return
				d.barnaba=Barnaba.DONE
				var xp=credit(d,Barnaba.XP,Barnaba.GOLD)
				messages.append(Barnaba.TITLE+" • +%d PD • +%d [coin]"%[xp,Barnaba.GOLD])
				messages.append(Barnaba.INTRODUCTION)
			_: return
	if not save_user(id,d): return
	u.merge(d,true)
	if d.barnaba==Barnaba.DONE: item_notice(id,C.COURIER,1)
	for message in messages: note(id,message)
