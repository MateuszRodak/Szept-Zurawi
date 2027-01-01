extends "res://scripts/pack.gd"
const T=preload("res://scripts/resources.gd")
var world_path="user://valley-resources-v1.json"
var deposits=T.sites()
var depleted={}
var patches={}
var beds=T.sites()

func regrow(n,nav):
	var bed=beds[n]
	var origin=bed[1]
	var start=randi_range(0,11)
	for j in 12:
		var angle=(start+j)*TAU/12
		var candidate=origin+Vector3(1.24,0,0).rotated(Vector3.UP,angle)
		if candidate.distance_to(deposits[n][1])<.95 or not nav.clear(candidate,candidate,.48): continue
		if bed[0]==46:
			if origin.z<9:
				var radius=Vector2(candidate.x-19,(candidate.z-3)/.72).length()
				if radius<6.26 or radius>8.5: continue
			else:
				var bank=absf(candidate.x-23.-sin(candidate.z*.46))
				if bank<1.6 or bank>3.1: continue
		if T.Hex.region(candidate)!=T.Hex.region(origin): continue
		if T.Hex.region(origin)==T.Hex.BOG: candidate.y=T.Marsh.height(Vector2(candidate.x,candidate.z))
		if deposits.any(func(pair): return pair[1].distance_to(candidate)<.92): continue
		patches[n]=candidate
		deposits[n][1]=candidate
		return

var leases={}
var carcasses={}
var work_epoch=0

var veins={}
var hidden_ore={}
var groups=T.veins()

func renew(group,old=-1):
	var choices=[]
	for site in group:
		hidden_ore[site]=true
		if not depleted.has(site): choices.append(site)
	if choices.is_empty(): return
	if choices.size()>1: choices.erase(old)
	var n=choices.pick_random()
	var bounds=T.YIELDS[deposits[n][0]]
	var amount=randi_range(bounds[0],bounds[1])
	veins[n]=[amount,amount]
	hidden_ore.erase(n)

func load_world():
	var times={}
	if persistent and FileAccess.file_exists(world_path):
		times=JSON.parse_string(FileAccess.get_file_as_string(world_path))
	if times is Dictionary:
		for key in times.get("patches",{}):
			var n=int(key)
			var coords=times.patches[key]
			if n<0 or n>=beds.size() or beds[n][0] not in [46,47,48]: continue
			var point=Vector3(coords[0],0,coords[1])
			if T.Hex.region(point)!=T.Hex.region(beds[n][1]): continue
			if Vector2(point.x,point.z).distance_to(Vector2(beds[n][1].x,beds[n][1].z))<=1.26:
				if T.Hex.region(point)==T.Hex.BOG: point.y=T.Marsh.height(Vector2(point.x,point.z))
				patches[n]=point
				deposits[n][1]=point
		for key in times:
			if key in ["patches","veins"]: continue
			var left=times[key]-Time.get_unix_time_from_system()
			if left>0: depleted[int(key)]=now+left

		var saved=times.get("veins",{})
		for group in groups:
			var restored=false
			for n in group: hidden_ore[n]=true
			for n in group:
				var entry=saved.get(str(n),[])
				if entry.size()!=2: continue
				var left=int(entry[0])
				var total=int(entry[1])
				if left<0 or left>total or total<=0: continue
				restored=true
				if left==0 and not depleted.has(n):
					renew(group,n)
				else:
					veins[n]=[left,total]
					if left>0: hidden_ore.erase(n)
				break
			if not restored: renew(group)
		store_world()

func store_world():
	if not persistent: return true
	var times={"patches":{},"veins":veins}
	for n in patches: times.patches[str(n)]=[patches[n].x,patches[n].z]
	for k in depleted: times[str(k)]=Time.get_unix_time_from_system()+depleted[k]-now
	var f=FileAccess.open(world_path+".tmp",FileAccess.WRITE)
	if not f: return false
	var ok=f.store_buffer(JSON.stringify(times).to_utf8_buffer())
	f.flush()
	ok=ok and f.get_error()==OK
	f.close()
	return ok and DirAccess.rename_absolute(world_path+".tmp",world_path)==OK

func stop_work(id):
	var u=users[id]
	if u.task.is_empty(): return
	var n=u.task.node
	if leases.get(n)==id: leases.erase(n)
	u.task={}

func target_site(id,n):
	if n>=0 and n<deposits.size() and not depleted.has(n) and not hidden_ore.has(n): return deposits[n]
	if carcasses.has(n) and carcasses[n][1]==id and carcasses[n][2]>now: return [C.SKIN[carcasses[n][3] if carcasses[n].size()>3 else 0],carcasses[n][0]]
	return []

static func work_service(n):
	if n>=T.MILL.size() and n<T.MILL.size()+T.KITCHEN.size(): return "kitchen"
	if n>=T.MILL.size()+T.KITCHEN.size() and n<T.REMELT: return "tools"
	return "mill"

func station_access(key,p,nav):
	return T.in_range(key,p) and reachable(nav,p,T.anchor(key,p))

func nearby_stations(p,nav):
	var result=[]
	for key in T.STATIONS:
		if station_access(key,p,nav): result.append(key)
	return result

func start_work(id,body,op,n,amount,nav):
	var u=users[id]
	if u.task or u.lock>0 or u.bandage>0 or u.block or u.focus>=0: return
	if body.command.length()>.05:
		note(id,"Zatrzymaj się na czas pracy")
		return
	var point
	var duration
	var item
	var job
	var tool=0
	if op=="gather":
		var site=target_site(id,n)
		if site.is_empty(): return
		item=site[0]
		point=site[1]
		var spec=T.TYPES[item]
		job=spec[0]
		if job==4:
			var water=T.fishing_water(body.position)
			if T.school(deposits,body.position,water)!=n: return
			point=water[1]
		var level=T.rank(u.skills[job],job)
		var rule=T.gather_rule(site)
		if not trained_for(u,job):
			note(id,T.requirement(job,rule.rank,level)+" • "+lesson_hint(job))
			return
		if level<rule.rank:
			note(id,T.requirement(job,rule.rank,level))
			return
		if not u.kit[job]:
			note(id,"Odzyskaj narzędzie przy stole Ruty")
			return
		if leases.has(n):
			note(id,"Ktoś już tu pracuje")
			return
		tool=u.kit[job]
		duration=rule.seconds*(.82 if tool>=66 else 1.)*T.gather_time(mini(level,4) if job==0 else level)
		amount=1
	else:
		if n<0 or n>T.REMELT or amount<1 or amount>10 or not service(u,work_service(n)): return
		var station=T.station(n)
		if not station_access(station,body.position,nav):
			note(id,"Wymagane stanowisko • "+T.STATIONS[station].title)
			return
		var plan=T.recipe(n)
		point=T.anchor(station,body.position)
		if not manufacture(u,n,amount):
			note(id,"Sprawdź poziom profesji, składniki i miejsce w torbie")
			return
		item=plan[0]
		job=5
		duration=1.25+.21*amount
	if job==0:
		var hint=T.mining_hint(body.position,point)
		if hint!="":
			note(id,hint)
			return
	if job!=5 and not T.within(body.position,point,job): return
	if job!=5 and not reachable(nav,body.position,point):
		note(id,"Podejdź od otwartej strony")
		return
	if job==0:
		var stand=point+T.outward(point)*1.41
		stand.y=body.position.y
		if not nav.clear(body.position,stand,.34):
			note(id,"Przejście do żyły jest zastawione")
			return
	if job!=5: leases[n]=id
	work_epoch+=1
	u.task={"node":n,"item":item,"job":job,"tool":tool,"origin":body.position,"point":point,"amount":amount,"start":now,"duration":duration,"serial":work_epoch}
	var delta=point-body.position
	body.heading=atan2(delta.x,delta.z)

func manufacture(u,n,count):
	var plan=T.recipe(n)
	var result=plan[0]
	if result in range(61,71) and not trained_for(u,plan[4]): return {}
	if result in range(66,71) and not u.kit[plan[4]]: return {}
	if T.rank(u.skills[plan[4]],plan[4])<plan[5] or u.gold<plan[2]*count: return {}
	var d=u.duplicate()
	d.materials=u.materials.duplicate(true)
	for field in ["bag","qty","kit","stock","quality","ranks"]: d[field]=u[field].duplicate()
	if result in range(61,71):
		if count!=1 or d.kit[plan[4]]>=result: return {}
		d.kit[plan[4]]=result
	for k in plan[1]:
		for j in count:
			if not consume(d,k): return {}
	if result not in range(61,71) and not give(d,result,count*plan[3],null,"recipe:"+str(n)): return {}
	d.gold-=plan[2]*count
	return d

func commission(id,body,owner,ticket,positions,nav):
	var u=users[id]
	if u.task or not contracts(u,owner) or not u.order_book.rows.has(owner): return
	var row=u.order_book.rows[owner]
	if row.ticket!=ticket or not row.ready or not row.goals.all(func(g): return g.done==g.total): return
	var point=positions[owner]
	if body.position.distance_to(point)>=2.9 or not reachable(nav,body.position,point): return
	var d=u.duplicate(true)
	d.gold+=row.gold
	d.order_delta[owner]=generator.draw(generator.options(generator.pool(d)),ticket+1)
	if save_user(id,d):
		u.merge(d,true)
		note(id,"Zlecenie rozliczone • +%d zł"%row.gold)

func material_roll():
	return randi_range(1,100)

func work_tick(id,body,nav):
	var u=users[id]
	var t=u.task
	if not t: return
	var accessible=station_access(T.station(t.node),body.position,nav) if t.job==5 else T.within(body.position,t.point,t.job) and reachable(nav,body.position,t.point)
	if not accessible or u.hp<=0 or u.lock>0 or u.block or u.bandage>0 or body.command.length()>.05 or body.jump or body.position.distance_to(t.origin)>.32:
		stop_work(id)
		return
	if t.job==0 and body.is_inside_tree():
		var stand=t.point+T.outward(t.point)*1.41
		stand.y=body.position.y
		var step=body.position.move_toward(stand,4./Engine.physics_ticks_per_second)
		body.move_and_collide(step-body.position)
		t.origin=body.position
		body.heading=atan2(t.point.x-body.position.x,t.point.z-body.position.z)
		if now-t.start>.72 and body.position.distance_to(stand)>.14:
			stop_work(id)
			return
	if now<t.start+t.duration: return
	var n=t.node
	var j=t.job
	var valid=leases.get(n)==id and not target_site(id,n).is_empty()
	stop_work(id)
	var d
	var msg=""
	var product=t.item
	var amount=0
	if j==5:
		if not service(u,work_service(n)): return
		d=manufacture(u,n,t.amount)
		if not d:
			note(id,"Sprawdź składniki, złoto i miejsce w torbie")
			return
		amount=t.amount*T.recipe(n)[3]
		var action="cook" if T.station(n)=="hearth" else "smelt" if Orders.is_smelting(T.recipe(n)) else "make"
		d.order_delta=u.order_delta.duplicate(true)
		d.order_book.record(d,action,product,amount)
	else:
		if not valid or not trained_for(u,j) or not t.tool or u.kit[j]!=t.tool: return
		d=u.duplicate(true)
		var rank_before=T.rank(u.skills[j],j)
		var rule=T.gather_rule(target_site(id,n))
		if rank_before<rule.rank: return
		var bonus=randf()<T.extra_chance(rank_before,t.tool)
		amount=rule.get("amount",1)+int(bonus)+int(rank_before>=4 and rule.rank==1)
		if rule.has("variant"): product=T.material_for(rule,rank_before,material_roll())
		var origin="skin:"+str(carcasses[n][3] if carcasses[n].size()>3 else 0) if j==3 else "site:"+str(n)
		if not give(d,product,amount,null,origin):
			note(id,"Brak miejsca w torbie")
			return
		if j==4:
			d.order_book.record(d,"fish",0,amount)
			d.order_book.record(d,"species",rule.species,amount)
		if j==1 and rule.get("tree",false): d.order_book.record(d,"tree")
		if j==3: d.order_book.record(d,"skin")
		var action="mine" if j==0 else "rare" if product==rule.get("variant",-1) else "gather"
		d.order_book.record(d,action,product,amount)
		var xp=T.award(d.skills,j,rule.xp)
		if xp>0:
			msg="+%d PD • "%xp+T.JOBS[j]
			var after=T.rank(d.skills[j],j)
			if after!=rank_before: msg+=" "+str(after)
		if j==0:
			if not veins.has(n) or veins[n][0]<=0: return
			veins[n][0]-=1
			if veins[n][0]==0:
				d.order_book.record(d,"vein")
				# Keep mean supply near the former yield of one cycle per site.
				var bounds=T.YIELDS[t.item]
				var size=1
				for group in groups:
					if n in group: size=group.size()
				depleted[n]=now+rule.regrow*(bounds[0]+bounds[1])/(2.*size)
			if not store_world():
				veins[n][0]+=1
				depleted.erase(n)
				note(id,"Nie zapisano wydobycia")
				return
		elif j!=3:
			depleted[n]=now+rule.regrow
			if not store_world():
				depleted.erase(n)
				note(id,"Nie zapisano zbiorów")
				return
	var discovery=[]
	if j==3:
		var species=carcasses[n][3] if carcasses[n].size()>3 else 0
		learn_material(d,product,"skin:"+str(species),t.point)
		discovery=discover(d,[product],"skin:"+str(species),t.point)
	elif j==5:
		discovery=discover(d,[t.item],T.station(n),t.point)
	else:
		var source="job:"+str(j)
		discovery=discover(d,[product],source,t.point)
		# A second visit can reveal a different, real gathering site in sight.
		if not discovery and randf()<.25:
			var nearby=[]
			for site in deposits:
				if T.TYPES[site[0]][0]!=j or site[1].distance_to(t.point)>6.: continue
				if d.knowledge.get(str(T.outputs(site)[0]),{}).has(source): continue
				if reachable(nav,t.point,site[1]): nearby.append(site)
			if nearby:
				var found=nearby.pick_random()
				discovery=discover(d,[T.outputs(found)[0]],source,found[1])
	var event="gather" if j!=5 else "cook" if T.station(n)=="hearth" else "make"
	if j==5: d=d.duplicate(true)
	if commit_event(id,d,event,0 if event=="cook" else product):
		announce(id,discovery)
		if j==3: carcasses.erase(n)
		item_notice(id,product,amount)
		if msg: note(id,msg)
		if j==0 and veins[n][0]>0 and u.kit[0]==t.tool:
			var minimum=1+int(T.rank(u.skills[0],0)>=4 and T.TYPES[t.item][1]==1)
			if not give(u.duplicate(true),t.item,minimum):
				note(id,"Brak miejsca w torbie")
				return
			start_work(id,body,"gather",n,1,nav)
	elif j!=5 and j!=3:
		if j==0: veins[n][0]+=1
		depleted.erase(n)
		store_world()

func expire_resources(nav=null):
	var changed=false
	for n in depleted.keys():
		if depleted[n]>now: continue
		depleted.erase(n)
		for group in groups:
			if n not in group: continue
			if veins.has(n) or not group.any(func(site): return veins.has(site)):
				veins.erase(n)
				renew(group,n)
			changed=true
			break
		if n>=0 and n<beds.size() and beds[n][0] in [46,47,48]:
			if nav: regrow(n,nav)
			changed=true
	if changed: store_world()
	for n in carcasses.keys():
		if carcasses[n][2]<=now: carcasses.erase(n)

func resource_state(id):
	var remains={}
	for n in carcasses:
		if carcasses[n][1]==id: remains[n]=carcasses[n][0]
	return {"patches":patches,"veins":veins,"spent":depleted.keys()+hidden_ore.keys(),"remains":remains,"busy":leases.keys()}

func reachable(nav,p,point):
	return nav.clear(p,point.move_toward(p,.66))

# Only send inaccessible nearby interactions, using the same clearance as start_work.
func obstructed_sites(id,p,nav):
	var result=[]
	for n in deposits.size():
		var point=deposits[n][1]
		if depleted.has(n) or hidden_ore.has(n): continue
		var job=T.TYPES[deposits[n][0]][0]
		if job==4:
			var water=T.fishing_water(p)
			if T.school(deposits,p,water)!=n: continue
			point=water[1]
		if not T.within(p,point,job): continue
		if not reachable(nav,p,point): result.append(n)
		elif job==0:
			var stand=point+T.outward(point)*1.41
			stand.y=p.y
			if not nav.clear(p,stand,.34): result.append(n)
	for n in carcasses:
		if carcasses[n][1]==id and not reachable(nav,p,carcasses[n][0]): result.append(n)
	return result
