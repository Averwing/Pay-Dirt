import math
src=open('/home/claude/t/run.py').read(); exec(src[:src.index('import json,math')])
X=L.execute; E=L.eval; X(open('/home/claude/t/mock2.lua').read())
X(r'''date=function() return "30 Dec" end
MAPS={} C_Map.GetMapInfo=function(i) for k,s in ipairs(ns.spots) do if k==i then return {name=s.zone,mapID=i,mapType=3,parentMapID=1414} end end if i==5000 then return {name="A Cave",mapType=4,parentMapID=SIL} end if i==1414 then return {name="Kalimdor",mapType=2} end end
C_Map.GetBestMapForUnit=function() return HERE end
VAL={[1]=5000,[2]=3000,[3]=9990000,[7]=20000} CLS={[7]={7,7}}
C_Item.GetItemInfo=function(i) return ({[1]="Runecloth",[2]="Felcloth",[3]="Lucky Sword",[7]="Thorium Ore"})[i],1,1,1,1,1,1,1,1,1,VAL[i] end
C_Item.GetItemInfoInstant=function(i) local c=CLS[i] or {0,0} return i,"","","",1,c[1],c[2] end Auctionator=nil
INS=false IsInInstance=function() return INS,INS and "party" or "none" end IsInGroup=function() return GRP end
fire("ADDON_LOADED","PayDirt") PayDirtDB.toured=true SIL=ns.MapID("Silithus") HERE=SIL PX,PY=30,30 fire("PLAYER_LOGIN") prof={{"Mining",300,186}}
function loot(i) fire("CHAT_MSG_LOOT",("You receive loot: |Hitem:%d::|h[x]|h."):format(i)) end''')
def tick(s=2): X("now=now+%s for i=1,#frames do local f=frames[i] if f._s.OnUpdate and f._shown then f._s.OnUpdate(f,%s) end end"%(s,s))
def farm(secs,cx,cy,item=1,every=10,r=8,coin=0):
    for t in range(0,secs,2):
        X('PX,PY=%.2f,%.2f'%(cx+r*math.cos(t/40),cy+r*math.sin(t/40)))
        if t%every==0:
            X('loot(%d)'%item)
            if coin: X('fire("CHAT_MSG_MONEY","You loot %d Silver")'%coin)
        tick()
def idle(s=200):
    for _ in range(0,s,2): tick()
own=lambda:[(e.kind,e.silver,e.minutes,e.runs,len(list(e.path.values())),e.id) for e in E('PayDirtDB.found').values()]
last=lambda n=1:[E('out[#out-%d]'%i) for i in range(n-1,-1,-1)]
farm(720,20,80); X('assert(#PayDirtDB.found==0)'); idle(); print('1 stretch',own())
exp=5000/100*(3600/10); print(' expected silver/h about',exp)
X('ns.Toggle() click("Finds")'); shot('/tmp/f1.png'); assert E('#ns.Finds()')==1 and not E('ns.FoundSpots()[1].sure')
assert not any(e.spot.found for e in E('ns.Rank()').values())
farm(700,22,79,item=2); idle(); print('poorer run',own(),last()); best=E('PayDirtDB.found[1].best'); assert best>17000 and E('PayDirtDB.found[1].runs')==2
assert any(e.spot.found for e in E('ns.Rank()').values()); X('click("Finds")'); shot('/tmp/f2.png')
X('click("Trail")'); print(E('ns.ActiveTrail()'),E('PayDirtDB.found[1].id')); assert E('(ns.ActiveTrail())')==E('PayDirtDB.found[1].id'); X('ns.HideTrail()')
# too short, luck, cave, taxi
farm(300,60,60); idle(); assert len(own())==1
farm(700,60,60,every=20); X('loot(3)'); idle(); o=own(); print('lucky sword worth 999g:',o[-1]); assert o[-1][1]<12000
X('HERE=5000'); farm(700,85,20); idle(); X('HERE=SIL'); print('in a cave ->',own()[-1][:3], 'map ok', E('PayDirtDB.found[#PayDirtDB.found].map==SIL'))
# quest reward text isn't loot
n=len(own())
X('for i=1,50 do fire("CHAT_MSG_LOOT","You receive item: |Hitem:1::|h[x]|h.") end'); 
# listed farm: thorium near a trail with ore
X('''HY=ns.MapID("Mount Hyjal") HERE=HY T=ns.trails["hyjal-ore"][1]''')
npts=len(list(E('T').values()))//2
for t in range(0,900,2):
    k=(t//4)%npts; X('PX,PY=T[%d],T[%d]'%(k*2+1,k*2+2)); 
    if t%8==0: X('loot(7)')
    tick()
idle(); assert len(own())==n; print('listed farm got the trail:',E('PayDirtDB.paths["hyjal-ore"].silver'),'published',68*100)
print('order:',[t.title for t in E('ns.TrailsFor(ns.Find("hyjal-ore"))').values()][:2])
# update with Dusty worth more
X('sp=ns.Find("hyjal-ore") keep=sp.lo sp.lo=9999 ') ; print('dusty better:',[t.title for t in E('ns.TrailsFor(sp)').values()]); X('sp.lo=keep')
# poorer run doesn't replace
s0=E('PayDirtDB.paths["hyjal-ore"].silver'); 
for t in range(0,700,2):
    k=(t//4)%npts; X('PX,PY=T[%d],T[%d]'%(k*2+1,k*2+2)); 
    if t%30==0: X('loot(7)')
    tick()
idle(); assert E('PayDirtDB.paths["hyjal-ore"].silver')==s0
# dungeon: two runs
X('HERE=ns.MapID("Tanaris") PX,PY=38,20'); tick(4)
for run in range(2):
    X('INS=true INST=209')
    for t in range(0,900,2):
        if t%12==0: X('loot(1)')
        tick()
    X('INS=false'); idle(120)
idle(700); d=own()[-1]; print('dungeon',d,'expected',round(5000/100*150/(1920/3600))); assert d[0]=='dungeon'
X('click("Finds")'); shot('/tmp/f3.png'); print([ (e.spot.name,e.spot.zone,round(e.spot.lo,1),e.blocked) for e in E('ns.Finds()').values()])
X('opened=nil way=nil for _,f in ipairs(ns.Finds()) do if f.spot.kind=="dungeon" then ns.Pin(f.spot) end end assert(way)')
# pass on
for i in range(90): tick(26)
import collections
msgs=[m for m in E('sent').values()]; F=[m[1] for m in msgs if m[1].startswith('F;')]; print('F messages',len(F),'longest',max(map(len,F)))
g=L.globals(); g.MSG=L.table_from(F)
X('''MINE=PayDirtDB PayDirtDB={finds={},paths={},shared={},others={},found={},foundBy={},angle=200,toured=true}
for _,m in ipairs(MSG) do ns.Hear(m,"Ann-Realm") end N1=#PayDirtDB.foundBy S1=0 for _,s in ipairs(ns.FoundSpots()) do if s.sure then S1=S1+1 end end''')
print('other player got',E('N1'),'finds, proven',E('S1'),'| sender had',len([1 for _ in E('MINE.found').values()])); assert E('S1')==0
X('click("Finds")'); shot('/tmp/f4.png')
X('for _,w in ipairs{"Bob","Cid"} do for _,m in ipairs(MSG) do ns.Hear(m,w) end end S3=0 for _,s in ipairs(ns.FoundSpots()) do if s.sure then S3=S3+1 end end'); print('after three miners proven',E('S3')); assert E('S3')>=3
X('B=#PayDirtDB.foundBy for _,b in ipairs{"F;99998;mob;5000;20;60;0;1;1/1;50,50","F;"..SIL..";mob;9999999;20;60;0;1;1/1;50,50","F;"..SIL..";gold;5000;20;60;0;1;1/1;50,50","F;"..SIL..";mob;5000;20;60;0;1;1/1;5000,50","F;"..SIL..";dungeon;5000;20;60;0;1;1/1;50,50","F;"..SIL..";mob;5000;5;60;0;1;1/1;50,50","F;","F;x"} do ns.Hear(b,"Bad") end assert(#PayDirtDB.foundBy==B)')
X('PayDirtDB=MINE')
# other add-ons
X('W=PayDirtAPI.WalkedTrails() assert(#W>=2 and W[1].continent and #W[1][1]==2) W[1][1][1]=0 assert(PayDirtAPI.WalkedTrails()[1][1][1]~=0)'); print('walked trails offered',E('#W'))
# reload mid farm
X('HERE=SIL'); farm(400,14,45); X('fire("PLAYER_LOGOUT") assert(PayDirtCharDB.watch.out) ns.StartLearning() assert(not PayDirtCharDB.watch)'); farm(400,14,45); k=len(own()); idle(); assert len(own())==k+1; print('reload kept it',own()[-1][:3])
# the update drops a farm
X('P=PayDirtDB.paths["hyjal-ore"].silver PayDirtDB.shared["hyjal-herb"]={silver=20000,5,5,6,6,7,7,map=HY,kind="herb",level=57} for i=#ns.spots,1,-1 do if ns.spots[i].id=="hyjal-ore" or ns.spots[i].id=="hyjal-herb" then GONE=GONE or {} ns.spots[i].id="other-"..i end end a=#PayDirtDB.found b=#PayDirtDB.foundBy ns.StartLearning() assert(#PayDirtDB.found==a+1 and PayDirtDB.found[a+1].silver==P and #PayDirtDB.foundBy==b+1 and not PayDirtDB.paths["hyjal-ore"])'); print('dropped farm kept as find')
# Start on a find; learn off; share off
X('F1=ns.FoundSpots()[1] ns.Start(F1)'); farm(700,20,80); X('R=PayDirtDB.found[1].runs ns.Stop() assert(PayDirtDB.found[1].runs==R+1) assert(ns.Own(F1))')
X('SlashCmdList.PAYDIRT("learn")'); c=len(own()); farm(700,70,80); idle(); assert len(own())==c; X('SlashCmdList.PAYDIRT("learn") for _,k in ipairs{"best","hide"} do SlashCmdList.PAYDIRT(k) end')
X('PayDirtDB.share=false sent={}'); farm(700,70,80); idle(); 
for i in range(10): tick(26)
assert E('#sent')==0 and len(own())==c+1
X('prof={} for i=1,60 do ns.KeepFind{map=SIL,kind="mob",path={i*1.6%100,(i*37)%100},items={1},level=60,silver=200+i,minutes=30} end assert(#PayDirtDB.found<=40)')
X('for _,f in ipairs(frames) do if f.spot and f._shown then f._s.OnEnter(f) end end'); print(last(2)); print('ALL OK')
