extends SceneTree
# Fixed-step server balance test. Same command cadence as a 20 Hz client.
const Realm=preload("res://scripts/realm.gd")
var body=preload("res://scripts/motor.gd").new()
var failed=false

func duel(kind,weapon,trial):
	var r=Realm.new()
	r.persistent=false
	r.add(7,"test","Kurier")
	var u=r.users[7]
	u.xp=[50,260,755][kind]
	u.gear[0]=weapon
	u.gear[1]=2
	r.recalc(u)
	u.hp=u.maxhp
	var index=[0,5,10][kind]
	var m=r.mobs[index]
	for j in r.mobs.size():
		if j!=index: r.mobs[j].home=Vector3(38,0,38); r.mobs[j].p=r.mobs[j].home
	body.position=m.home+Vector3.BACK*2
	var start=-1
	var actors={7:body}
	for tick in 2400:
		var v=m.p-body.position
		body.facing=atan2(v.x,v.z)
		body.command=Vector2(v.x,v.z).normalized() if v.length()>r.C.WEAPONS[weapon][1]-.28 else Vector2.ZERO
		body.last_input=Time.get_ticks_msec()
		if tick%3==0:
			u.guard=m.wind>.03 and m.wind<.28 and u.lock<=0 and trial%2==1
			if u.lock<=0 and not u.guard and body.command==Vector2.ZERO:
				var skill=1 if kind>0 and u.cd[1]<=0 and u.sp>=36 and (m.guard or kind==1) else 0
				r.action(7,body,"skill",skill,index)
				if start<0: start=tick
		r.tick(1./60.,actors)
		var motion=body.override_move if body.override_move!=null else body.command*4.
		body.position+=Vector3(motion.x,0,motion.y)/60.
		if m.hp<=0: return [(tick-start)/60.,u.hp]
		if u.hp<=0: break
	return [40.,0]

func _initialize():
	root.add_child(body)
	for pair in [[0,1],[1,1],[1,8],[1,7],[2,3],[2,6],[2,8]]:
		var times=[]
		var hp=0
		var deaths=0
		for i in 12:
			seed(176+i)
			var score=duel(pair[0],pair[1],i)
			times.append(score[0])
			hp+=score[1]
			if not score[1]: deaths+=1
		times.sort()
		print("DUEL ",pair," median ",snappedf((times[5]+times[6])/2,.01)," hp ",hp/12," failed ",deaths)
		if deaths>6: failed=true
	quit(1 if failed else 0)
