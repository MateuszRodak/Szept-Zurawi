extends RefCounted

# Fixtures for probes which start partway through the route.
const R=preload("res://scripts/realm.gd")

static func at_step(u,step,trust=1):
	u.chapter=step
	u.quests.fill(0)
	for id in R.STORY_ORDER:
		if id==step: break
		u.quests[id]=R.MAIN[id][2]
	u.trust.fill(trust)
	u.errands.fill(-1)
	for job in R.MENTORS.size():
		if (R.passed(u,7) and (step!=8 or job!=0)) or (job==2 and trust):
			u.errands[R.PICK_SLOT+job]=R.TRAINED
			u.skills[job]=maxi(0,u.skills[job])
	u.delivery=int(step!=0)
	u.herbal=2 if trust else 0
	if step==7: u.errands[0]=0
	if step==15: u.toll=1

static func learn(u,job):
	u.errands[R.PICK_SLOT+job]=R.TRAINED
	u.skills[job]=maxi(0,u.skills[job])
	u.kit[job]=61+job

static func as_v5(data):
	data.version=5
	for j in data.skills.size(): data.skills[j]=maxi(0,data.skills[j])
	data.erase("trust")
	data.erase("errands")
	data.quests=data.quests.slice(0,6)
	for key in ["orders","goals","tallies","requests","payouts","tickets"]:
		data[key]=data[key].slice(0,5)
