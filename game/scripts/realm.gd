extends RefCounted

const NPC = ["Elder","Smith","Trader","Scout","Healer"]
const PEOPLE = ["Mirost • Starszy","Ruta • Kowalka","Iwo • Kupiec","Żelis • Strażnik","Malwa • Uzdrowicielka"]
const POS = [Vector3(1,0,1),Vector3(-5,0,-8),Vector3(5,0,-1),Vector3(2,0,-12),Vector3(-5,0,2)]
const TEXT = ["Żurawie omijają północny trakt. Sprawdź, co spłoszyło ptaki.","Hartuję stal w wodzie spod ruin. Ostrze świtu kosztuje 20 sztuk złota.","Za pierwszy przedmiot z torby dam 4 złota. Mam też skórzane kaftany za 12.","Wilki polują na północy, gobliny na południu. Ruin szukaj na końcu północnej drogi.","Usiądź przy ogniu. Pozwól, że opatrzę twoje rany."]
const FOES = ["Wolf","Goblin","Bones"]
const NAMES = ["Wilk mgielny","Goblin tarniny","Strażnik ruin"]
const QUEST = ["Witaj w wiosce","Zagrożenie w lesie","Goblińska plaga","Zapomniane ruiny","Pierwsza broń"]
const HINT = ["Porozmawiaj z Mirostem","Pokonaj wilki na północy","Pokonaj gobliny na południu","Idź na północ do łuku","Odwiedź Rutę przy kuźni"]
const ITEMS = ["","Kord kuriera","Kaftan","Ostrze świtu","Płaszcz mgły","Kieł żurawia"]
const VALUE = [0,4,3,10,7,17]
const SKILLS = ["Cięcie","Ciężki cios","Odskok","Odnowa","Łuk stali","Iskra","Rozdarcie","Puls","Rozbłysk","Sąd"]
const CD = [.42,1.3,1.1,9.,2.,2.8,3.2,4.,5.,8.]
const COST = [4,18,16,24,10,12,15,17,20,30]
var users = {}
var mobs = []
var events = []
var persistent = true

func _init():
	for i in 12:
		var k = i/5
		var p = Vector3([0,-4,4,-1,1][i%5],0,(-19-i%5*5) if k==0 else (18+i%5*5 if k==1 else -43))
		if k==2: p.x = -3 if i==10 else 3
		var hp = [55,76,110][k]
		mobs.append({"kind":k,"p":p,"home":p,"hp":hp,"max":hp,"timer":0.0,"yaw":0.,"walk":false,"swing":0.})

func add(id,key,title):
	var path = "user://hero-"+key.sha256_text()+".json"
	var bag = []
	bag.resize(30)
	bag.fill(0)
	var u = {"path":path,"title":title,"hp":100,"mp":100.,"sp":100.,"xp":0,"gold":0,"bag":bag,"gear":[1,0],"quests":[0,0,0,0,0],"cd":[0.,0.,0.,0.,0.,0.,0.,0.,0.,0.],"lock":0.,"combo":0,"chain":0.,"block":false,"roll":0.,"dead":0.,"pose":0,"flash":0.,"loot":[]}
	if persistent and FileAccess.file_exists(path):
		var saved = JSON.parse_string(FileAccess.get_file_as_string(path))
		if saved is Dictionary:
			for field in ["xp","gold","bag","gear","quests","title"]:
				u[field] = saved[field]
			for field in ["bag","gear","quests"]:
				for i in u[field].size(): u[field][i] = int(u[field][i])
	users[id] = u

func save_user(id):
	if not persistent: return
	var u = users[id]
	var f = FileAccess.open(u.path+".tmp",FileAccess.WRITE)
	if not f: return
	f.store_string(JSON.stringify({"xp":u.xp,"gold":u.gold,"gear":u.gear,"bag":u.bag,"quests":u.quests,"title":u.title}))
	f.close()
	DirAccess.rename_absolute(u.path+".tmp",u.path)

func give(u,item):
	var slot = u.bag.find(0)
	if slot<0: return false
	u.bag[slot] = item
	return true

func progress(id,index):
	var u = users[id]
	var cap = 5 if index in [1,2] else 1
	if u.quests[index]>=cap: return
	u.quests[index]+=1
	if u.quests[index]==cap:
		u.gold+=12
		u.xp+=50
		var item = [2,3,4,5,1][index]
		var bonus = ITEMS[item] if give(u,item) else "pełna torba • +4 złota"
		if bonus.begins_with("pełna"): u.gold+=4
		events.append([id,QUEST[index]+" • +50 PD • +12 zł • "+bonus])
	save_user(id)

func action(id,body,op,a,b):
	var u = users[id]
	if u.dead>0: return
	if op=="talk" and a>=0 and a<5 and body.position.distance_to(POS[a])<3:
		if a==0: progress(id,0)
		if a==1: progress(id,4)
		if a==4: u.hp=100
		if b==1 and a in [1,2]:
			var cost = 20 if a==1 else 12
			if u.gold>=cost and give(u,3 if a==1 else 2):
				u.gold-=cost
				events.append([id,"Zakupiono • "+ITEMS[3 if a==1 else 2]])
			else: events.append([id,"Brak złota lub miejsca"])
		if b==2 and a==2:
			for i in 30:
				if u.bag[i]:
					u.bag[i]=0
					u.gold+=4
					events.append([id,"Sprzedano • +4 zł"])
					break
		save_user(id)
	if op=="swap" and a>=0 and b>=0 and a<32 and b<32:
		var all = u.bag+u.gear
		var tmp = all[a]
		all[a]=all[b]
		all[b]=tmp
		if all[30] in [0,1,3,5] and all[31] in [0,2,4]:
			u.bag=all.slice(0,30)
			u.gear=all.slice(30)
			save_user(id)
	if op=="pickup":
		for drop in u.loot:
			if body.position.distance_to(drop[0])<3 and give(u,drop[1]):
				events.append([id,"Zdobyto • "+ITEMS[drop[1]]])
				u.loot.erase(drop)
				save_user(id)
				break
	if op!="skill" or a<0 or a>=10 or u.lock>0 or u.cd[a]>0: return
	var pool = "sp" if a<3 else "mp"
	if u[pool]<COST[a]: return
	u[pool]-=COST[a]
	u.cd[a]=CD[a]
	u.lock=.35 if a!=1 else .8
	u.pose=a+1
	u.block=false
	if a==2:
		u.roll=.32
		return
	if a==3:
		u.hp=mini(100,u.hp+35)
		return
	u.combo = (u.combo%3+1) if a==0 and u.chain>0 else 1
	u.chain=1.35
	var reach = 2.9 if a<2 else 4.5
	var target = -1
	for i in mobs.size():
		var d = body.position.distance_to(mobs[i].p)
		if mobs[i].hp>0 and d<reach:
			target=i
			reach=d
	if b>=0 and b<mobs.size() and mobs[b].hp>0 and body.position.distance_to(mobs[b].p)<(2.9 if a<2 else 4.5):
		target=b
	if target<0: return
	var m = mobs[target]
	var v = m.p-body.position
	body.heading=atan2(v.x,v.z)
	var crit = randf()<.18
	var dmg = (10+VALUE[u.gear[0]]+int(u.xp/100)+[0,20,0,0,10,12,14,18,22,32][a]+u.combo*3)*(2 if crit else 1)
	m.hp=maxi(0,m.hp-dmg)
	events.append([id,"",target,dmg,crit])
	if m.hp==0:
		m.timer=12.
		u.xp+=20
		u.gold+=5
		if u.loot.size()<30: u.loot.append([m.p,1+m.kind+randi_range(0,2)])
		events.append([id,"+20 PD   •   +5 zł   •   F  Zbierz łup"])
		if m.kind<2: progress(id,m.kind+1)
		save_user(id)

func tick(dt,actors):
	for id in users:
		var u = users[id]
		var body = actors[id]
		for key in ["lock","chain","roll","flash","dead"]: u[key]=maxf(0,u[key]-dt)
		for i in 10: u.cd[i]=maxf(0,u.cd[i]-dt)
		if u.hp<=0:
			body.command=Vector2.ZERO
			body.jump=false
			if u.dead<=0:
				u.hp=100
				body.position=Vector3(0,.1,4)
			continue
		if u.lock<=0: u.pose=0
		if u.sp<1 or Time.get_ticks_msec()-body.last_input>350: u.block=false
		if u.sp<2: body.sprint=false
		u.mp=minf(100,u.mp+dt*4)
		u.sp=clampf(u.sp+dt*(-6 if u.block else (-11 if body.sprint and body.command.length()>0 else 13)),0,100)
		if u.roll>0:
			if body.command.length()<.1: body.command=-Vector2(sin(body.heading),cos(body.heading))
			body.sprint=true
		if body.position.distance_to(Vector3(0,0,-41))<4: progress(id,3)
	for i in mobs.size():
		var m = mobs[i]
		m.timer-=dt
		m.swing=maxf(0,m.swing-dt)
		if m.hp==0:
			if m.timer<=0:
				m.p=m.home
				m.hp=m.max
			continue
		var goal = m.home+Vector3(sin(Time.get_ticks_msec()*.0007+i)*1.8,0,0)
		var nearest = 7.+m.kind
		var victim = null
		for id in users:
			var p = actors[id].position
			var d = m.p.distance_to(p)
			if abs(p.z)>14 and users[id].hp>0 and p.distance_to(m.home)<11 and d<nearest:
				nearest=d
				goal=p
				victim=users[id]
		var v = goal-m.p
		v.y=0
		m.walk=v.length()>(1.45 if victim else .12)
		if v.length()>.1: m.yaw=atan2(v.x,v.z)
		if victim and v.length()<1.25:
			m.p-=(v.normalized() if v.length()>.01 else Vector3.FORWARD)*minf(1.25-v.length(),dt*10)
		if m.walk: m.p+=v.normalized()*minf(v.length(),dt*(2.65 if victim else .85))
		elif victim and m.timer<=0:
			m.timer=1.45
			m.swing=.44
			if victim.roll>0: continue
			victim.flash=.22
			victim.hp=maxi(0,victim.hp-maxi(1,(11+5*m.kind)/(4 if victim.block else 1)-VALUE[victim.gear[1]]))
			if victim.hp==0: victim.dead=4.
