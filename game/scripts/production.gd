extends RefCounted

const T=preload("res://scripts/resources.gd")
const C=T.GOODS
const Campaign=preload("res://scripts/campaign.gd")
var recipes=[]
var meal_start=T.REMELT+1
var hero={}
var allocated={}
var reserved={}
var substitutes={}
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
	for index in meal_start: recipes.append(T.recipe(index))
	for meal in T.MEALS: recipes.append([meal[0],meal[2],meal[1],1,-1,0])
	for i in recipes.size():
		if not recipes[i][1]: continue # Recovery of an apprentice tool has no input cost.
		var k=recipes[i][0]
		if not choices.has(k): choices[k]=[]
		choices[k].append(i)

func unlock(index):
	var plan=recipes[index]
	var kitchen=index>=meal_start or (index>=T.MILL.size() and index<T.MILL.size()+T.KITCHEN.size())
	if hero and not Campaign.service(hero,"kitchen" if kitchen else "mill"):
		return "Odblokuj kuchnię Malwy" if kitchen else "Odblokuj obróbkę Ruty"
	if plan[4]>=0 and levels and T.rank(levels[plan[4]],plan[4])<plan[5]:
		return "Odblokuj • %s %d"%[T.JOBS[plan[4]],plan[5]]
	return ""

func variant(k):
	if not choices.has(k): return -1
	var candidates=choices[k]
	var preferred=preferences.get(k,-1)
	if preferred in candidates: return preferred
	var first=-1
	for i in candidates:
		var plan=recipes[i]
		if unlock(i): continue
		if first<0: first=i
		if plan[1].all(func(m): return remaining(m)>=plan[1].count(m)): return i
	return first if first>=0 else candidates.front()

# One physical pool for family alternatives and strict requirements.
func remaining(k):
	var total=surplus.get(k,0)
	for item in C.ingredients(k):
		if not pool.has(item): pool[item]=C.exact_supply(hero,item) if hero else supply.call(item)
		total+=pool[item]
	return total

func allocate(k,amount):
	remaining(k)
	var used=0
	for item in C.ingredients(k):
		var keep=reserved.get(item,0) if item!=k else 0
		var units=mini(amount-used,maxi(0,pool[item]-keep))
		pool[item]-=units
		if item!=k and units: substitutes[item]=true
		used+=units
	reserved[k]=maxi(0,reserved.get(k,0)-amount)
	allocated[k]=allocated.get(k,0)+used
	return used

func expand(needs,path):
	var rows=[]
	for k in needs:
		var amount=needs[k]
		var used=allocate(k,amount)
		var extra=mini(amount-used,surplus.get(k,0))
		surplus[k]=surplus.get(k,0)-extra
		var missing=amount-used-extra
		if not selected.has(k): selected[k]=variant(k)
		var index=-1 if k in path else selected[k]
		var row={"k":k,"required":amount,"have":used,"extra":extra,"index":index,"children":[],"runs":0,"locked":"","ready":false}
		rows.append(row)
		totals[k]=totals.get(k,0)+amount
		if missing<=0 or index<0: continue
		row.locked=unlock(index)
		var recipe=recipes[index]
		row.runs=ceili(float(missing)/recipe[3])
		surplus[k]+=row.runs*recipe[3]-missing
		runs[index]=runs.get(index,0)+row.runs
		var inputs={}
		for m in recipe[1]: inputs[m]=inputs.get(m,0)+row.runs
		row.children=expand(inputs,path+[k])
		row.ready=not row.locked and row.children.all(func(child): return child.have==child.required)
	return rows

func build(needs,inventory,skills,prefs,state={}):
	return build_many([needs],inventory,skills,prefs,state)

# All active recipe bookmarks share inventory and excess batch output.
func build_many(groups,inventory,skills,prefs,state):
	supply=inventory
	levels=skills
	hero=state
	preferences=prefs
	selected.clear()
	var plan=allocate_groups(groups,{})
	# A later branch may require an exact variant already used by a family.
	# Keep the selected recipes and reserve those units before reallocating.
	for item in substitutes:
		if totals.get(item,0)>allocated.get(item,0):
			return allocate_groups(groups,totals.duplicate())
	return plan

func allocate_groups(groups,exact_needs):
	pool.clear()
	surplus.clear()
	substitutes.clear()
	reserved=exact_needs
	totals={}
	runs={}
	allocated={}
	var trees=[]
	for group in groups: trees.append(expand(group,[]))
	var rows=trees.back() if trees else []
	return {"rows":rows,"trees":trees,"totals":totals,"allocated":allocated,"runs":runs}
