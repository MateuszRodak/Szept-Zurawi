extends RefCounted
const C=preload("res://scripts/catalog.gd")
const FIXED=[11]
const COUNT=3
const FEES=[3,3,3,4,4,5]
# Relative weight per design. Legendary equipment is never eligible.
const WEIGHTS=[100,44,12,1,0]
# Item -> gold, ingredients (one entry per unit), earliest chapter.
const RECIPES={
	11:[4,[19],3], 14:[3,[19,20],3], 12:[5,[19,33],3],
	13:[5,[19,34],3], 2:[5,[19,19],3], 7:[6,[20,23],3],
	9:[6,[23,19],3], 8:[11,[23,35],3],
	6:[16,[23,23,35],4], 10:[11,[35,23],4], 15:[9,[23,24],4],
	3:[21,[36,25,23],4], 16:[12,[25,24],4], 4:[22,[22,25,37],4],
	39:[32,[25,25,37,37],6]
}

static func fee(level):
	return FEES[clampi(level-1,0,FEES.size()-1)]

static func draw(u):
	var pool=[]
	for k in RECIPES:
		var item=C.D[k]
		if k in FIXED or item[2]>u.level or RECIPES[k][2]>u.chapter or item[3]>=4: continue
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
				var weight=WEIGHTS[C.D[a][3]]*WEIGHTS[C.D[b][3]]*WEIGHTS[C.D[c][3]]
				total+=weight
				if randi_range(1,total)<=weight: chosen=[a,b,c]
	return chosen
