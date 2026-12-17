extends RefCounted

const T=preload("res://scripts/resources.gd")
var recipes=T.MILL+T.KITCHEN
var choices={}
var pool={}
var surplus={}
var totals={}
var runs={}
var preferences={}
var levels=[]
var selected={}
var supply

func _init():
	for i in recipes.size():
		var k=recipes[i][0]
		if not choices.has(k): choices[k]=[]
		choices[k].append(i)

func variant(k):
	if not choices.has(k): return -1
	var candidates=choices[k]
	var preferred=preferences.get(k,-1)
	if preferred in candidates: return preferred
	for i in candidates:
		var plan=recipes[i]
		if levels and T.rank(levels[plan[4]],plan[4])<plan[5]: continue
		if plan[1].all(func(m): return remaining(m)>=plan[1].count(m)): return i
	return candidates.front()

func remaining(k):
	if not pool.has(k): pool[k]=supply.call(k)
	return pool[k]+surplus.get(k,0)

func expand(needs,path):
	var rows=[]
	for k in needs:
		var amount=needs[k]
		remaining(k)
		var allocated=mini(amount,pool[k])
		pool[k]-=allocated
		var extra=mini(amount-allocated,surplus.get(k,0))
		surplus[k]=surplus.get(k,0)-extra
		var missing=amount-allocated-extra
		if not selected.has(k): selected[k]=variant(k)
		var index=-1 if k in path else selected[k]
		var row={"k":k,"required":amount,"have":allocated,"extra":extra,"index":index,"children":[],"runs":0}
		rows.append(row)
		totals[k]=totals.get(k,0)+amount
		if missing<=0 or index<0: continue
		var recipe=recipes[index]
		row.runs=ceili(float(missing)/recipe[3])
		surplus[k]+=row.runs*recipe[3]-missing
		runs[index]=runs.get(index,0)+row.runs
		var inputs={}
		for m in recipe[1]: inputs[m]=inputs.get(m,0)+row.runs
		row.children=expand(inputs,path+[k])
	return rows

func build(needs,inventory,skills,prefs):
	selected.clear()
	pool.clear()
	surplus.clear()
	totals={}
	runs={}
	supply=inventory
	levels=skills
	preferences=prefs
	var rows=expand(needs,[])
	return {"rows":rows,"totals":totals,"runs":runs}
