from pathlib import Path
exec((Path(__file__).parent/'galleries.py').read_text().split('\nstart()')[0])
start()
# Abandoned water gauge, mooring platform, cross bracing, worn copper depth bands.
for j in range(11):
    box((0,j*.26,.03+random.uniform(-.012,.012)),(random.uniform(2.12,2.25),.245,.15),random.choice(['684837','84634a','735146']))
    for x in (-.81,.81): loft((x,j*.26,.104),[(0,.025,.025),(.018,.021,.021)],'413837')
for x in (-.93,.93):
    box((x,1.3,-.13),(.18,3,.24),'3b3031')
    for y in (0,2.57):
        loft((x,y,0),[(-2,.13,.14),(.48,.12,.12),(.54,.09,.09)],'513832')
        for z in (.21,.4): loft((x,y,z),[(0,.133,.133),(.068,.134,.134)],'956644',12)
    beam((x,1,-1),(x,2.6,-.12),.12,.13,'483225')
box((-.94,2.56,.81),(.13,.14,2.3),'42605c')
for j in range(13): box((-.94,2.48,.57+j*.105),(.22 if j%3==0 else .1,.03,.044),'f5cb83')
export('GaugePier')
