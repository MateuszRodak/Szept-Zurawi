extends RefCounted
const C=preload("res://scripts/catalog.gd")
const Campaign=preload("res://scripts/campaign.gd")
const COUNT=3
const ALL_LOCKED=(1<<COUNT)-1
const FEES=[3,3,3,4,4,5]
# Relative weight per design. Legendary equipment is never eligible.
const WEIGHTS=[100,44,12,1,0]
# Item -> gold, ingredients (one entry per unit), earliest chapter.
const RECIPES={
	78:[7,[51,51,22,20],3], 11:[4,[19],3], 14:[3,[19,20],3], 12:[5,[19,33],3],
	13:[5,[19,34],3], 2:[5,[19,19],3], 7:[6,[54,52],3],
	9:[6,[54,53,51],3], 8:[11,[55,52],3], C.LONG_AXE:[14,[55,55,52,51],3],
	6:[16,[55,55,52,51],4], 10:[11,[55,35],4], 15:[9,[56,24],4],
	3:[21,[55,52,51],4], 16:[12,[25,24],4], 4:[22,[22,51,54],4],
	71:[26,[55,55,51],4], 39:[32,[25,25,37,37],6]
}

# Keep offer IDs stable across equipment changes, including locked rows.
static func plan(u,k):
	var base=RECIPES[k]
	var slot=C.D[k][1]
	var worn=u.ranks[u.bag.size()+slot] if u.gear[slot]==k else 0
	var rank=worn-1 if worn>=2 and u.mastered[k]>=worn else 0
	return [base[0],base[1],rank,1<<rank]

static func fee(level):
	return FEES[clampi(level-1,0,FEES.size()-1)]

static func draw(u):
	var locks=u.get("locks",0)
	if locks==ALL_LOCKED: return []
	var pinned={}
	for i in u.offer.size():
		if locks & (1<<i): pinned[i]=u.offer[i]
	var pool=[]
	for k in RECIPES:
		var item=C.D[k]
		if item[2]>u.level or RECIPES[k][2]>Campaign.smith_tier(u) or item[3]>=4: continue
		if WEIGHTS[item[3]]>0: pool.append(k)
	# Enumerate unordered sets so reordering alone cannot cost gold.
	var chosen=[]
	var total=0
	for i in pool.size():
		var a=pool[i]
		for j in range(i+1,pool.size()):
			var b=pool[j]
			if C.D[a][1]==C.D[b][1]: continue
			for n in range(j+1,pool.size()):
				var c=pool[n]
				if C.D[c][1] in [C.D[a][1],C.D[b][1]]: continue
				if a in u.offer and b in u.offer and c in u.offer: continue
				if not pinned.values().all(func(k): return k in [a,b,c]): continue
				var weight=WEIGHTS[C.D[a][3]]*WEIGHTS[C.D[b][3]]*WEIGHTS[C.D[c][3]]
				total+=weight
				if randi_range(1,total)<=weight: chosen=[a,b,c]
	if chosen.is_empty(): return []
	for i in pinned:
		var j=chosen.find(pinned[i])
		chosen[j]=chosen[i]
		chosen[i]=pinned[i]
	return chosen

# Success-only finishing materials keyed by equipment slot and target rank.
# The same table drives the transaction, tracker, opportunity notice and preview.
# Columns are target ranks +4 through +9, rows follow Catalog.SLOTS.
const FINISH=[
	[35,55,36,73,56,25], # weapon
	[35,55,22,36,43,56], # chest
	[45,35,55,22,36,56], # shield
	[35,55,36,37,56,25], # helm
	[35,22,55,73,36,25], # gloves
	[45,22,35,55,73,56], # boots
	[22,35,55,36,73,56], # legs
	[35,22,37,55,36,56], # belt
	[55,37,43,73,56,25], # ring
	[37,55,43,36,56,25], # pendant
	[22,37,73,36,56,25], # cloak
	[45,22,35,37,73,25]] # satchel

static func finish(k,rank):
	var slot=C.D[k][1]
	return FINISH[slot][rank-3] if slot>=0 and slot<FINISH.size() and rank>=3 and rank<9 else 0

static func supply(u,k):
	var amount=u.stock[k]
	for i in u.bag.size():
		if u.bag[i]==k: amount+=u.qty[i]
	return amount

# A transfer within the player's own stock must never trigger a notice.
static func opportunity(before,after):
	if not before or not Campaign.service(after,"upgrade"): return ""
	var seen={}
	var items=after.bag+after.gear
	for i in items.size():
		var k=items[i]
		var rank=after.ranks[i]
		if not k or rank<3: continue
		var m=finish(k,rank)
		if not m: continue
		var key=k*10+rank
		if seen.has(key) and seen[key]<after.bag.size() and supply(before,m)==0 and supply(after,m)>0:
			return "%s • Możesz ulepszyć: %s"%[C.D[m][0],C.title(k,rank+1)]
		seen[key]=i
	return ""
