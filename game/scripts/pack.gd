extends RefCounted
const C=preload("res://scripts/catalog.gd")
const SAVE_FIELDS=["xp","gold","bag","qty","gear","quests","title","chapter","look","pathway","delivery","trained","tonic_known"]
var users={}
var events=[]
var persistent=true
var next_drop=0
var now=0.
const QUEST=["Ostatni lot poczty","Ślady na trakcie","Złamana klamra","Zasadzka tarniny","Sygnał z ruin","Ostatnia pieczęć","Szlak otwarty"]
const HINT=["Odszukaj Mirosta na placu","Północ • pokonaj dwa wilki","Odwiedź Rutę na pn. zachodzie","Południe • pokonaj 3 gobliny","Pokonaj strażnika na północy","Oddaj pióro Mirostowi","Wróć do ruin lub handluj"]
const STORY=["Pierwsza służba w Dolinie Mgieł. Zamiast stada żurawi nadleciał jeden ptak z listem. Dostarcz go na północny posterunek. Mirost zna adresata.","W liście jest szkic rozbitego wozu pocztowego. Dwa wilki odcięły drogę do porzuconych sakw. Otwórz trakt dla Żelisa.","Na klamrze z sakwy widnieje znak Ruty. Pokaż ślad kowalce i wybierz wyposażenie.","Gobliny przejęły pocztę. Odbij południową drogę, aby ustalić, dokąd niosły pieczęć.","Pieczęć przyciąga mgłę. Za północnym łukiem strażnicy ukrywają ostatnie pióro. Obchodź ich gardę.","Pióro drży jak igła kompasu. Starszy wie, dokąd prowadzi szlak.","Pióro wskazuje przełęcz. Pierwszy odcinek szlaku żurawi jest znów bezpieczny."]
const NEED=[1,2,1,3,1,1]
const REWARD=[50,60,100,100,210,90]
const COINS=[7,12,16,24,32,28]

func note(id,msg):
	events.append([id,msg])

func add(id,key,title):
	var path="user://hero-"+key.sha256_text()+".json"
	var u={"queued":-1,"tonic_known":0,"focus":-1,"auto_enabled":false,"delivery":0,"trained":0,"practice":0.,"outside":0.,"pathway":0,"look":-1,"path":path,"title":title,"hp":120,"maxhp":120,"sp":100.,"xp":0,"gold":0,"bag":[],"qty":[],"gear":[],"quests":[0,0,0,0,0,0],"chapter":0,"cd":[0.,0.,0.,0.],"lock":0.,"combo":0,"chain":0.,"block":false,"roll":0.,"dead":0.,"pose":0,"flash":0.,"loot":[],"rest":0.,"guard":false,"broken":0.,"dash":Vector2.ZERO,"attack":{},"armor":0,"power":0,"level":1,"stance":0.}
	for field in ["bag","qty","gear"]:
		u[field].resize(C.SLOTS.size() if field=="gear" else 30)
		u[field].fill(0)
	u.gear[0]=1
	if persistent and FileAccess.file_exists(path):
		var saved=JSON.parse_string(FileAccess.get_file_as_string(path))
		if not saved is Dictionary or not saved.has_all(["xp","gold","bag","gear","quests","title"]): return false
		if not saved.bag is Array or not saved.gear is Array or not saved.quests is Array: return false
		if saved.bag.size()!=30 or saved.gear.size() not in [2,C.SLOTS.size()]: return false
		if saved.has("chapter") and (saved.get("version")!=4 or not saved.get("qty") is Array or saved.qty.size()!=30 or saved.quests.size()!=6): return false
		if saved.has("version") and saved.version!=4: return false
		for field in SAVE_FIELDS:
			if not saved.has(field): continue
			if u[field] is Array:
				for i in mini(u[field].size(),saved[field].size()):
					u[field][i]=int(saved[field][i])
			else: u[field]=str(saved[field]) if field=="title" else int(saved[field])
		if not saved.has("chapter"):
			# Preserve legacy possessions and progress. Start the new story at the first missing step.
			if not FileAccess.file_exists(path+".v03") and DirAccess.copy_absolute(path,path+".v03")!=OK: return false
			var old=saved.quests
			if old.size()!=5: return false
			u.quests=[int(old[0]),mini(2,int(old[1])),int(old[4]),mini(3,int(old[2])),0,0]
			while u.chapter<6 and u.quests[u.chapter]>=NEED[u.chapter]: u.chapter+=1
			for i in 30: u.qty[i]=int(u.bag[i]!=0)
			if u.gear[1]==4:
				u.gear[10]=4
				u.gear[1]=0
			if u.chapter==0: give(u,26)
		for k in u.bag+u.gear:
			if k<0 or k>=C.D.size(): return false
		if u.chapter<0 or u.chapter>6 or u.gold<0 or u.xp<0: return false
		for i in u.gear.size():
			if u.gear[i] and C.D[u.gear[i]][1]!=i: return false
		for i in 30:
			if (u.bag[i]==0)!=(u.qty[i]==0) or u.qty[i]<0 or u.qty[i]>C.stack(u.bag[i]): return false
	else:
		give(u,26)
	users[id]=u
	recalc(u)
	u.hp=u.maxhp
	return true

func recalc(u):
	u.level=C.level(u.xp)
	u.armor=2*int(2 in u.gear)+2*int(10 in u.gear)+int(13 in u.gear)
	u.maxhp=120+8*(u.level-1)+12*int(14 in u.gear)+24*int(16 in u.gear)+18*int(4 in u.gear)
	u.hp=mini(u.hp,u.maxhp)
	u.power=u.level-1+int(11 in u.gear)

func save_user(id):
	if not persistent: return
	var u=users[id]
	var data={"version":4}
	for field in SAVE_FIELDS: data[field]=u[field]
	var file=FileAccess.open(u.path+".tmp",FileAccess.WRITE)
	if not file:
		note(id,"Błąd zapisu profilu")
		return
	file.store_string(JSON.stringify(data))
	file.close()
	if DirAccess.rename_absolute(u.path+".tmp",u.path)!=OK: note(id,"Nie zapisano postępu")

func give(u,k,qty=1):
	var free=0
	for i in 30:
		if u.bag[i] in [0,k]: free+=C.stack(k)-u.qty[i]
	if free<qty: return false
	for pass_id in [k,0]:
		for i in 30:
			if u.bag[i]!=pass_id: continue
			var n=mini(qty,C.stack(k)-u.qty[i])
			u.bag[i]=k
			u.qty[i]+=n
			qty-=n
			if qty==0: return true
	return false

func take(u,i):
	u.qty[i]-=1
	if not u.qty[i]: u.bag[i]=0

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
			if not give(u,17,2): u.gold+=14
		gain(id,REWARD[index],COINS[index])
		note(id,"%s  •  +%d PD  +%d zł"%[QUEST[index],REWARD[index],COINS[index]])
		u.chapter+=1
		while u.chapter<6 and u.quests[u.chapter]>=NEED[u.chapter]: u.chapter+=1
		if index==0: note(id,"Żelis • zapasy kurierskie w torbie" if 17 in u.bag else "Pełna torba • wypłacono równowartość naparów")
	save_user(id)

func spawn_loot(id,p,items):
	var u=users[id]
	for entry in items:
		next_drop+=1
		u.loot.append([p,entry[0],entry[1],next_drop,now+120.])


func collect(id,p,token):
	var u=users[id]
	var found=false
	var full=false
	for d in u.loot.duplicate():
		if token!=0 and d[3]!=token: continue
		if d[4]<=now or p.distance_to(d[0])>2.5: continue
		found=true
		if not give(u,d[1],d[2]):
			full=true
			continue
		u.loot.erase(d)
		note(id,"+ %s ×%d"%[C.D[d[1]][0],d[2]])
	if full: note(id,"Brak miejsca • reszta pozostaje na ziemi")
	if not found: note(id,"Łup wygasł lub jest za daleko")
	if found: save_user(id)

func inventory(id,op,a,b):
	var u=users[id]
	if op=="swap" and a>=0 and b>=0 and a<41 and b<41 and a!=b:
		if u.lock>0 or (u.block and 32 not in [a,b]): return
		var all=u.bag+u.gear
		var qty=u.qty.duplicate()
		for item in u.gear: qty.append(int(item!=0))
		for pair in [[a,b],[b,a]]:
			var k=all[pair[0]]
			if k and pair[1]>=30:
				if C.D[k][1]!=pair[1]-30: return
				if u.level<C.D[k][2]:
					note(id,"Wymagany poziom %d"%C.D[k][2])
					return
		var tmp=all[a]
		all[a]=all[b]
		all[b]=tmp
		if all[30]==6 and all[32]:
			note(id,"Przełom wymaga obu dłoni • zdejmij tarczę")
			return
		tmp=qty[a]
		qty[a]=qty[b]
		qty[b]=tmp
		u.bag=all.slice(0,30)
		u.qty=qty.slice(0,30)
		u.gear=all.slice(30)
		if u.gear[2]!=9:
			u.block=false
			u.guard=false
		recalc(u)
		save_user(id)
	if op=="use" and a>=0 and a<30 and u.bag[a]==b and b in [17,18]:
		if u.cd[3]>0:
			note(id,"Odnowienie zapasów • %d s"%ceili(u.cd[3]))
			return
		if b==17 and u.hp<u.maxhp: u.hp=mini(u.maxhp,u.hp+40)
		elif b==18 and u.sp<100: u.sp=minf(100,u.sp+45)
		else:
			note(id,"Zdrowie jest pełne" if b==17 else "Wytrzymałość jest pełna")
			return
		if b==17: u.tonic_known=1
		take(u,a)
		u.cd[3]=15.
		save_user(id)

func trade(id,op,a,b):
	var u=users[id]
	if op=="sell" and b in C.WEAPONS and not u.gear[0]:
		var remaining=0
		for k in u.bag:
			if k in C.WEAPONS and C.D[k][2]<=u.level: remaining+=1
		if remaining<=1 and C.D[b][2]<=u.level:
			note(id,"Zachowaj ostatnią broń na szlak")
			return
	if op=="sell" and a>=0 and a<30 and u.bag[a]==b and b>0 and C.price(b)>0:
		take(u,a)
		u.gold+=C.price(b)
		note(id,"Sprzedano %s • +%d zł"%[C.D[b][0],C.price(b)])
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
