extends SceneTree
const R=preload("res://scripts/realm.gd")
const B=R.Book
func _initialize():
	var server=R.new()
	var key=Crypto.new().generate_random_bytes(24).hex_encode()
	var path="user://hero-"+key.sha256_text()+".json"
	assert(not FileAccess.file_exists(path))
	assert(server.add(1,key,"Próba"))
	var old=JSON.parse_string(FileAccess.get_file_as_string(path))
	old.erase("bestiary")
	var file=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	assert(server.add(1,key,"Próba"))
	var u=server.users[1]
	assert(u.bestiary==[0,0,0,0,0,0,0,0])
	server.persistent=false
	assert(server.add(2,"other","B") and server.add(3,"late","C"))
	var m=server.mobs[0]
	for k in 3:
		for t in 3:
			var j=k*5
			var mob=server.mobs[j]
			mob.move_id=R.Threat.BY_FAMILY[k][t]
			assert(R.Threat.TIER[mob.move_id]==t)
			mob.zone=R.Threat.area(mob.move_id,mob.p,0.,server.routes)
			var n=B.threshold(B.UNLOCK[t])/B.XP
			u.bestiary[R.Threat.knowledge(k,mob.move_id)]=n-1
			assert(server.observed_mobs(1)[j].zone.is_empty())
			u.bestiary[R.Threat.knowledge(k,mob.move_id)]+=1
			assert(not server.observed_mobs(1)[j].zone.is_empty())
			assert(server.observed_mobs(2)[j].zone.is_empty())
			assert(not mob.zone.is_empty())
	u.bestiary=[7,0,0,0,0,0,0,0]
	server.assists[0]={1:0.,2:-11.,3:-13.}
	m.hp=0
	server.defeat(0)
	assert(u.bestiary==[8,0,0,0,0,0,0,0] and server.users[2].bestiary==[1,0,0,0,0,0,0,0])
	assert(server.users[3].bestiary==[0,0,0,0,0,0,0,0])
	assert(B.damage(100,u.bestiary,0)==102 and B.damage(100,u.bestiary,1)==100)
	server.persistent=true
	assert(server.save_user(1))
	assert(server.add(1,key,"Próba") and server.users[1].bestiary==[8,0,0,0,0,0,0,0])
	DirAccess.remove_absolute(path)
	for kills in [0,10,100,500,1000,1800,9999]: print(kills," -> ",B.level(kills))
	print("PASS migration, participation, persistence, independent zones and damage")
	quit()
