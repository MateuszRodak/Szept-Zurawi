extends RefCounted
const JOBS=["Górnictwo","Drwalstwo","Zielarstwo","Skórowanie","Rybołówstwo"]
const DIRECTIONS=["Wychodnie na zachodzie","Powalone pnie przy przecince","Brzegi stawu i leśne polany","Pokonany wilk na północy","Staw na wschodzie"]
const XP=[0,30,80,150]
const UNLOCK=["Żelazo • Srebro","Dąb • Trzonki dębowe","Borowiki • Jagody","Futro • Lepszy uzysk","Pstrąg • Lepszy uzysk"]
# Profession, required rank, seconds per action, replenishment seconds, world asset
const TYPES={
	40:[0,1,3.8,245,72],41:[0,1,3.4,240,73],42:[0,2,4.4,320,74],43:[0,3,5.,680,75],
	44:[1,1,4.1,200,76],45:[1,2,5.2,320,77],
	46:[2,1,1.6,125,46],47:[2,2,2.,185,47],48:[2,3,2.4,605,48],
	19:[3,1,3.1,0,0],49:[4,1,5.,95,0],50:[4,2,6.,160,0]}
const POINTS={
	40:[[-15,1],[-18,4],[-22,0],[-27,3],[-31,-2],[-39,1],[-45,-4],[-50,-3]],
	41:[[-19,-3],[-25,-4],[-35,3],[-41,-2],[-48,1],[-54,-5]],
	42:[[-31,5],[-38,-4],[-43,-5],[-51,-9],[-51,-14],[-46,-18]],
	43:[[-51,-20],[-46,-23],[-52,-19]],
	44:[[-14,8],[-17,11],[-20,8],[-24,14],[-28,11],[-35,10],[-39,16],[-48,14],[14,12],[19,15],[27,12]],
	45:[[-43,12],[-49,18],[-54,12],[-46,23]],
	46:[[13,1],[16,8],[21,8],[25,5],[25,0],[22,-3],[17,-3],[22,13],[25,17]],
	47:[[-22,10],[-32,14],[-39,12],[-44,19],[-52,15],[19,18],[26,22]],
	48:[[-54,27],[-47,33],[-50,35],[6,-39]],
	49:[[14,3],[19,6],[24,3],[19,0],[21,5],[16,1]],
	50:[[22,11],[24,16],[22,22],[24,29]]}
const BENCH=Vector3(-4,0,-5.7)
const HEARTH=Vector3(-5,0,2)
const ORDERS=[
	[1,54,2,10,"Okucia do sakw","Ruta potrzebuje dwóch sztabek miedzi."],
	[3,53,2,10,"Naprawa przeprawy","Żelis czeka na dwie deski na północy."],
	[4,46,3,8,"Mięta dla Malwy","Zbierz trzy gałązki przy stawie."],
	[1,51,1,9,"Skórzane mocowania","Wypraw wilczą skórę dla Ruty."],
	[2,49,2,8,"Połów dla Iwa","Dostarcz dwa okonie kupcowi."]]
# Output, input units, gold, yield, profession, rank
const MILL=[
	[54,[40],0,1,0,1],[55,[42,41],0,1,0,2],[56,[43,41],0,1,0,3],
	[52,[44],0,1,1,1],[53,[44],0,1,1,1],[52,[45],0,2,1,2],
	[51,[19],0,1,3,1],[51,[22],1,2,3,2],
	[1,[54,52,51],2,1,0,1]]
const KITCHEN=[
	[30,[21],0,1,3,1],[31,[21,38],0,1,2,1],[57,[49,46],0,1,4,1],
	[58,[47,46],0,1,2,2],[59,[48,47,18],0,1,2,3],[60,[50,46],0,1,4,2],
	[29,[21,46],0,1,2,1]]
static func rank(xp):
	var result=1
	while result<XP.size() and xp>=XP[result]: result+=1
	return result

static func sites():
	var list=[]
	for k in POINTS:
		for pos in POINTS[k]: list.append([k,Vector3(pos[0],0,pos[1])])
	return list

static func tools():
	var plans=[]
	for j in 5: plans.append([61+j,[],0,1,j,1])
	for j in 5: plans.append([66+j,[[55,52],[55,52],[54,52],[55,51],[52,51,54]][j],5,1,j,3])
	return plans

static func recipe(index):
	return (MILL+KITCHEN+tools())[index]

static func reach(job):
	return 2.7 if job>=4 else (1.85 if job in [0,1] else 1.55)
