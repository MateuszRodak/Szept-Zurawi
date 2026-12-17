extends RefCounted

# Kind -> family. Variants reuse the same stable family index.
const FAMILY=[0,1,2,2,3,4,3]
const SPECIES=["Wolf","Goblin","Bones","Foreman","Bear","Snowman","RimeBear"]
const NAMES=["Wilki","Gobliny","Nieumarli","Niedźwiedzie","Bałwany"]
const SPECIALTY=["Silny na wilki","Silny na gobliny","Silny na nieumarłych","Silny na niedźwiedzie","Silny na bałwany"]
const PORTRAITS=["Wolf","Goblin","Bones","Bear","Snowman"]
const XP=10
const CAP=31
const UNLOCK=[3,6,11]
const ZONES=["podstawowe","zaawansowane","mocne"]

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

static func award(counts,kind):
	var f=FAMILY[kind]
	var before=level(counts[f])
	counts[f]+=1
	var rank=level(counts[f])
	if rank==before:
		return NAMES[f]+("  +%d PD"%XP if rank<CAP else "  •  %d zwycięstw"%counts[f])
	var msg="%s  •  poz. %d  •  +%d%% obrażeń"%[NAMES[f],rank,bonus(rank)]
	if rank in UNLOCK: msg+="  •  Strefy "+ZONES[UNLOCK.find(rank)]
	return msg

static func damage(base,counts,kind):
	# Stochastic rounding preserves small bonuses on low-damage attacks.
	var hundredths=base*bonus(level(counts[FAMILY[kind]]))
	return base+hundredths/100+int(hundredths%100>0 and randi_range(1,100)<=hundredths%100)
