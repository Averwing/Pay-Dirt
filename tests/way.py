# compass, prices in the list, dungeon counter, new spots
src=open('/home/claude/t/run.py').read(); exec(src[:src.index('import json,math')])
import math
X=L.execute;E=L.eval; X(open('/home/claude/t/mock2.lua').read())
X('''fire("ADDON_LOADED","PayDirt") fire("PLAYER_LOGIN") PayDirtDB.toured=true SIDE="Horde" lvl=7 prof={{"Mining",12,186}} PackRatDB=nil LongOverdueDB=nil Auctionator=nil
PN,PW,PC,FACE=0,0,1,0 UnitPosition=function() return PN,PW,0,PC end GetPlayerFacing=function() return FACE end TAXI=false UnitOnTaxi=function() return TAXI end
INS=false IsInInstance=function() return INS,INS and "party" or "none" end
function tick() for _,f in ipairs(TICK) do f() end local c=PayDirtCompass if c and c._shown then c._s.OnUpdate(c,.2) end end
S=ns.Find("durotar-ore") assert(S)
assert(ns.ShowTrail(S)) tick() assert(PayDirtCompass._shown)
T=ns.TrailsFor(S)[1].lists[1] MAP=ns.MapID("Durotar") LIST={} for i,p in ipairs(T) do local c,n,w=ns.World(MAP,p[1],p[2]) LIST[i]={n,w} CONT=c end''')
g=L.globals(); X('PC=CONT')
c=lambda:E('{a=PayDirtCompass.arrow._shown,t=PayDirtCompass.far._text,c=PayDirtCompass.arrow._c,v=PayDirtCompass.arrow._vc,n=PayDirtCompass.name._text}')
# far away: points at the closest part, straight line, and the arrow turns the right way
X('PN,PW=LIST[1][1]+3000,LIST[1][2] tick()'); r=c(); print('far:',r.n,'|',r.t,'| arrow',r.a)
def cell(): q=list(c().c.values()); return round(q[0]*8)+round(q[2]*8)*8
for face,deg in((0,None),(math.pi/2,None),(math.pi,None)):
    g.FACE=face; X('tick() P,_,_=ns.Heading()'); P=(g.P[1]-g.PN,g.P[2]-g.PW); want=round(((math.atan2(P[1],P[0])-face)/(2*math.pi)*64))%64; assert cell()==want,(cell(),want)
# walk the whole loop along the arrow
X('FACE=0 PN,PW=LIST[1][1],LIST[1][2] tick()'); done=0; seen=set(); steps=0; near=set()
n=len(g.LIST)
while steps<6000:
    X('P,W,F=ns.Heading()'); assert g.P,(g.W,steps); d=math.hypot(g.P[1]-g.PN,g.P[2]-g.PW); s=min(12,d); X('PN,PW=PN+(%r),PW+(%r)'%((g.P[1]-g.PN)/d*s,(g.P[2]-g.PW)/d*s)); steps+=1
    for i in range(1,n+1):
        if math.hypot(g.LIST[i][1]-g.PN,g.LIST[i][2]-g.PW)<45: near.add(i)
    if len(near)==n: break
print('walked the loop: turns reached',len(near),'of',n,'in',steps*12,'yards'); assert len(near)==n
# knocked off the trail: picks up again at the closest part
X('tick()'); print(c().t)
X('PC=PC==1 and 0 or 1 tick()'); print('other land:',c().t,c().a); assert not c().a; X('PC=CONT TAXI=true tick()'); print('flying:',c().t); X('TAXI=false')
X('PN=nil PW=nil tick()'); print('position hidden:',c().t); X('PN,PW=0,0')
X('GetPlayerFacing=function() return nil end tick()'); assert not c().a; X('GetPlayerFacing=function() return FACE end')
X('INS=true tick() assert(not PayDirtCompass._shown) INS=false tick() assert(PayDirtCompass._shown)')
X('EarLickerFinder={IsShown=function() return true end} tick() assert(not PayDirtCompass._shown) EarLickerFinder=nil tick() assert(PayDirtCompass._shown)')
X('SlashCmdList.PAYDIRT("compass") assert(not PayDirtCompass._shown) SlashCmdList.PAYDIRT("compass") assert(PayDirtCompass._shown)')
X('SlashCmdList.PAYDIRT("hide") tick() assert(not PayDirtCompass._shown and not ns.Guided())')
X('ns.ShowTrail(S) ns.ShowTrail(S) tick() assert(not ns.ActiveTrail() and not PayDirtCompass._shown)') # second press puts it away
X('C_Map.CanSetUserWaypointOnMap=function() return true end C_Map.SetUserWaypoint=function() return true end ns.Pin(ns.Find("darkshore-cultists")) tick()'); print('pin:',c().n,'|',c().t)
X('PayDirtCompass.x=nil for _,f in ipairs(frames) do if f._t=="fs" and f._text=="x" and f._parent._parent==PayDirtCompass then f._parent._s.OnClick() end end assert(not PayDirtCompass._shown) tick() assert(not PayDirtCompass._shown)')
# along learned ground
X('''SlashCmdList.PAYDIRT("hide") PN,PW=LIST[1][1]+800,LIST[1][2]+40 LongOverdueDB={trails={[CONT]={}}} local t=LongOverdueDB.trails[CONT] local x0,y0,x1=math.floor(LIST[1][1]/40),math.floor(LIST[1][2]/40),math.floor(PN/40)
for x=x0-1,x1+1 do t[x*100000+y0]={} end for x=x0-1,x1 do t[x*100000+y0][(x+1)*100000+y0]=true t[(x+1)*100000+y0][x*100000+y0]=true end now=now+100 ns.ShowTrail(S) tick()'''); print('learned ground:',c().t); X('FACE=math.pi P=ns.Heading() tick()'); print('ahead by',round(math.hypot(g.P[1]-g.PN,g.P[2]-g.PW)))
shot('/tmp/compass.png','PayDirtCompass',(196,46))
# prices
X('''LongOverdueDB=nil ns.HideTrail() local day=math.floor(time()/86400) PackRatDB={auctions={}} GetNormalizedRealmName=function() return "R" end
function SET(t) local l={} for id,p in pairs(t) do l[id]=p*1000+day%1000 end PackRatDB.auctions["R "..SIDE]={list=l} end
F=ns.Find("felwood-herb") SET{} assert(ns.Market(F)==nil and ns.Pay(F)==51)
SET{[8846]=3210,[13463]=3585} assert(math.abs(ns.Pay(F)-51)<.1)
SET{[8846]=6420,[13463]=7170} assert(math.abs(ns.Pay(F)-102)<.1) SET{[8846]=6420} assert(math.abs(ns.Market(F)-(1+2/3))<.01)
SET{[8846]=1} assert(ns.Market(F)>.4) SET{[8846]=99999999,[13463]=99999999} assert(math.abs(ns.Market(F)-5)<.01)
SET{[2592]=316} W=ns.Find("stonetalon-venture") assert(math.abs(ns.Market(W)-1.6)<.01) assert(ns.Market(ns.Find("zulfarrak"))==nil)
SIDE="Horde" lvl=60 prof={{"Herbalism",300,182},{"Mining",300,186}} SET{[13463]=9000,[8846]=9000,[10620]=900,[2592]=316,[7069]=40000} ns.Toggle()''')
shot('/tmp/prices.png'); print([ (e.spot.id,round(E('ns.Score')(e.spot)/1e4,1)) for e in list(E('ns.Rank()').values())[:6]])
# dungeon counter
X('''PackRatDB=nil n0=#out CLOCK=5000000 time=function(t) return CLOCK end DN,DI="Wailing Caverns",43 GetInstanceInfo=function() return DN,"party",1,"",5,0,false,DI end
local ev for _,f in ipairs(frames) do if f._s.OnEvent and f._ev==nil then end end
function GO(x) INS=x fire("PLAYER_ENTERING_WORLD") end function RESET(n) fire("CHAT_MSG_SYSTEM",n.." has been reset.") end''')
X('GO(true) GO(false) CLOCK=CLOCK+300 GO(true) assert(ns.DungeonRuns(43)==1) GO(false)')
X('for i=2,5 do RESET("Wailing Caverns") CLOCK=CLOCK+300 GO(true) GO(false) end'); print([g.out[i] for i in range(g.n0+1,E('#out')+1)]); assert E('(ns.DungeonRuns(43))')==5
X('DN,DI="Deadmines",36 GO(true) assert(ns.DungeonRuns(36)==1) GO(false) CLOCK=CLOCK+3600 assert(ns.DungeonRuns(43)==0)')
# every spot: a map, sane numbers, trail inside the map, unique id
ids=set()
for s in E('ns.spots').values():
    assert s.id not in ids; ids.add(s.id); assert s.lo>0 and (not s.hi or s.hi>=s.lo) and 1<=s.level<=60,s.id
    t=E('ns.trails')[s.id]
    for l_ in (t.values() if t else []): v=list(l_.values()); assert len(v)%2==0 and all(0<=q<=100 for q in v),s.id
print(len(ids),'spots'); print('way ALL OK')
