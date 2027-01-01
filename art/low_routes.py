exec(open('plan.py').read())
T=lambda *n:('o',n); P=lambda *pre:('p',pre)   # P: every creature whose name starts with one of these
HB=('Peacebloom','Silverleaf','Earthroot')
S={
'durotar-ore':('Durotar',T('Copper Vein')),'mulgore-ore':('Mulgore',T('Copper Vein')),'tirisfal-ore':('Tirisfal Glades',T('Copper Vein')),'elwynn-ore':('Elwynn Forest',T('Copper Vein')),'dunmorogh-ore':('Dun Morogh',T('Copper Vein')),
'barrens-ore':('The Barrens',T('Copper Vein','Tin Vein','Silver Vein')),'redridge-ore':('Redridge Mountains',T('Tin Vein','Silver Vein','Copper Vein')),
'durotar-herb':('Durotar',T(*HB)),'mulgore-herb':('Mulgore',T(*HB)),'elwynn-herb':('Elwynn Forest',T(*HB)),'dunmorogh-herb':('Dun Morogh',T(*HB)),'teldrassil-herb':('Teldrassil',T(*HB)),
'durotar-quilboars':('Durotar',P('Razormane Quilboar','Razormane Scout')),'durotar-harpies':('Durotar',P('Dustwind')),'durotar-blades':('Durotar',P('Burning Blade Fanatic','Burning Blade Apprentice','Razormane Battleguard','Razormane Dustrunner')),
'mulgore-harpies':('Mulgore',P('Windfury')),'tirisfal-scarlets':('Tirisfal Glades',P('Scarlet Warrior','Scarlet Missionary','Scarlet Zealot')),'tirisfal-friars':('Tirisfal Glades',P('Scarlet Friar','Scarlet Vanguard')),
'barrens-pirates':('The Barrens',P('Southsea')),'barrens-venture':('The Barrens',P('Venture Co.')),'silverpine-dalaran':('Silverpine Forest',P('Dalaran')),
'stonetalon-venture':('Stonetalon Mountains',P('Venture Co.')),'stonetalon-harpies':('Stonetalon Mountains',P('Bloodfury')),'needles-galak':('Thousand Needles',P('Galak')),'needles-harpies':('Thousand Needles',P('Screeching')),
'desolace-centaurs':('Desolace',P('Kolkar')),'hillsbrad-murlocs':('Hillsbrad Foothills',P('Torn Fin')),'hillsbrad-naga':('Hillsbrad Foothills',P('Daggerspine')),
'wetlands-raptors':('Wetlands',P('Mottled','Highland')),'wetlands-gnolls':('Wetlands',P('Mosshide')),'wetlands-dragonmaw':('Wetlands',P('Dragonmaw')),
'westfall-defias':('Westfall',P('Defias Digger','Defias Worker','Defias Highwayman','Defias Knuckleduster','Defias Pillager')),'westfall-murlocs':('Westfall',P('Murloc Raider','Murloc Coastrunner','Murloc Minor Oracle')),
'loch-troggs':('Loch Modan',P('Stonesplinter')),'loch-boars':('Loch Modan',P('Mountain Boar','Mangy Mountain Boar')),'redridge-goretusks':('Redridge Mountains',P('Great Goretusk')),'redridge-gnolls':('Redridge Mountains',P('Redridge')),'redridge-shadowhide':('Redridge Mountains',P('Shadowhide')),
'darkshore-cultists':('Darkshore',P('Dark Strand','Twilight')),'dunmorogh-trolls':('Dun Morogh',P('Frostmane')),'teldrassil-gnarlpine':('Teldrassil',P('Gnarlpine')),'elwynn-boars':('Elwynn Forest',P('Stonetusk Boar','Rockhide Boar')),
'duskwood-worgen':('Duskwood',P('Nightbane')),'duskwood-undead':('Duskwood',P('Flesh Eater','Bone Chewer','Rotted One','Plague Spreader','Brain Eater')),
}
LV={'durotar-quilboars':(6,8),'durotar-harpies':(7,11),'mulgore-harpies':(7,11),'barrens-pirates':(12,15),'barrens-venture':(14,18),'silverpine-dalaran':(13,17),'stonetalon-venture':(18,21),'stonetalon-harpies':(23,27),'needles-galak':(24,27),'desolace-centaurs':(30,33),'loch-troggs':(13,19),'redridge-gnolls':(15,20),'redridge-shadowhide':(21,26),'darkshore-cultists':(16,18),'dunmorogh-trolls':(7,11),'teldrassil-gnarlpine':(5,10),'duskwood-worgen':(26,30),'wetlands-gnolls':(20,24),'wetlands-dragonmaw':(20,28),'wetlands-raptors':(22,28),'hillsbrad-naga':(27,32)}
D=db['units']['data']; out={}; SH={}
lv=lambda i:[int(x) for x in str(D[i]['lvl']).split('-')]
for k,(z,(kind,names)) in S.items():
    ids=[i for i,n in db['zones']['enUS'].items() if n==z or n==z.replace('The ','')]; zi=max(ids,key=lambda i:sum(map(len,U[i].values())))
    if zi not in SH: SH[zi]=shift(zi); r=SH[zi]; print('##',z,zi,r and ([round(x,3) for x in r[0]],r[1:]))
    R=(SH[zi] and SH[zi][2]<1 and SH[zi][0]) or [1,0,1,0]; fx=lambda p:(R[0]*p[0]+R[1],R[2]*p[1]+R[3])
    a,b=LV.get(k,(1,60))
    if kind=='o': use=[i for i in O[zi] if db['objects']['enUS'][i] in names]; src=O
    else: use=[i for i in U[zi] if un[i] and any(un[i].startswith(n) for n in names) and a<=min(lv(i)) and max(lv(i))<=b and not D[i]['rnk']]; src=U
    nodes=[fx(p) for i in use for p in src[zi][i]]
    nodes=[p for p in nodes if 0<p[0]<100 and 0<p[1]<100]
    ground=[fx(p) for ps in U[zi].values() for p in ps]+[p for ps in QN[zi].values() for p in ps]
    W,H=size[zi][0]/R[0],size[zi][1]/R[2]
    try: r=plan(nodes,ground,W,H,most=18 if kind=='o' else 12,ringlen=8000 if kind=='o' else 4500)
    except ValueError:
        c=max(nodes,key=lambda a:sum(math.hypot((a[0]-b[0])*W/100,(a[1]-b[1])*H/100)<150 for b in nodes)); print('ONE CAMP',k,c); out[k]=dict(path=None,pts=[(round(c[0],1),round(c[1],1))],nodes=nodes,zone=zi,kind=kind,names=list(names)); continue
    out[k]=dict(path=r[0],nodes=nodes,zone=zi,kind=kind,names=list(names))
    print(f'{k:22} nodes {r[3]:4} stops {r[4]:2} yards {r[1]:6.0f} near {r[2]:4} hop {r[5]:3.0f} pts {len(r[0]):3}', '' if kind=='o' else sorted({(un[i],min(lv(i)),max(lv(i))) for i in use},key=lambda q:q[1]))
json.dump(out,open('lowroutes.json','w'))
