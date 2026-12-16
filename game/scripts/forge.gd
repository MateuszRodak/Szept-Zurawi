extends RefCounted
const C=preload("res://scripts/catalog.gd")
const COUNT=3
const ALL_LOCKED=(1<<COUNT)-1
const FEES=[3,3,3,4,4,5]
# Relative weight per design. Legendary equipment is never eligible.
const WEIGHTS=[100,44,12,1,0]
# Item -> gold, ingredients (one entry per unit), earliest chapter.
const RECIPES={
	11:[4,[19],3], 14:[3,[19,20],3], 12:[5,[19,33],3],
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
	var worn=u.ranks[30+slot] if u.gear[slot]==k else 0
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
		if item[2]>u.level or RECIPES[k][2]>u.chapter or item[3]>=4: continue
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
