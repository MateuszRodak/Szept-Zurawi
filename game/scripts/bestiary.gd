extends RefCounted

# Kind -> family. Variants reuse the same stable family index.
const FAMILY=[0,1,2,2,3,4,3,2,2]
const SPECIES=["Wolf","Goblin","Bones","Foreman","Bear","Snowman","RimeBear","Bulwark","Pikeman"]
const NAMES=["Wilki","Gobliny","Nieumarli","Niedźwiedzie","Bałwany","Wojownicy","Tarczownicy","Włócznicy","Górnicy"]
const SPECIALTY=["Silny na wilki","Silny na gobliny","Silny na nieumarłych","Silny na niedźwiedzie","Silny na bałwany","Silny na wojowników","Silny na tarczowników","Silny na włóczników","Silny na górników"]
const PORTRAITS=["Wolf","Goblin","Bones","Bear","Snowman","Bones","Bulwark","Pikeman","Foreman"]
const STYLE={2:5,7:6,8:7,3:8}

static func style(kind,miner=false):
	return 8 if kind==1 and miner else STYLE.get(kind,-1)

const STYLE_START=5
const XP=10
const CAP=31
const UNLOCK=[3,6,11]
const ZONES=["podstawowe","średnie","mocne"]

static func empty():
	var counts=[]
	counts.resize(NAMES.size())
	counts.fill(0)
	return counts

# Fixed award per qualifying defeat. One counter is sufficient to reconstruct XP.
static func threshold(level):
	return XP*2*(level-1)*(level-1)

static func level(kills):
	return mini(CAP,1+floori(sqrt(kills/2.)))

static func bonus(rank):
	return mini(rank,CAP)-1

static func award(counts,kind,miner=false):
	var result=award_group(counts,FAMILY[kind])
	if style(kind,miner)>=0: result+="\n"+award_group(counts,style(kind,miner))
	return result

static func percent(f,rank):
	return bonus(rank)/(3. if f>=STYLE_START else 1.)

static func award_group(counts,f):
	var before=level(counts[f])
	counts[f]+=1
	var rank=level(counts[f])
	if rank==before:
		return NAMES[f]+("  +%d PD"%XP if rank<CAP else "  •  %d zwycięstw"%counts[f])
	var msg="%s  •  poz. %d  •  +%.2f%% obrażeń"%[NAMES[f],rank,percent(f,rank)]
	if f<STYLE_START and rank in UNLOCK: msg+="  •  Strefy "+ZONES[UNLOCK.find(rank)]
	return msg

static func damage(base,counts,kind,miner=false):
	# Stochastic rounding preserves small bonuses on low-damage attacks.
	var points=3*bonus(level(counts[FAMILY[kind]]))
	if style(kind,miner)>=0: points+=bonus(level(counts[style(kind,miner)]))
	var units=base*points
	return base+units/300+int(units%300>0 and randi_range(1,300)<=units%300)
