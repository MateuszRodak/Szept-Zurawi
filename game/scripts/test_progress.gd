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
	u.delivery=int(step!=0)
	u.herbal=2 if trust else 0
	if step==7: u.errands[0]=0
	if step==15: u.toll=1

static func as_v5(data):
	data.version=5
	data.erase("trust")
	data.erase("errands")
	data.quests=data.quests.slice(0,6)
	for key in ["orders","goals","tallies","requests","payouts","tickets"]:
		data[key]=data[key].slice(0,5)
