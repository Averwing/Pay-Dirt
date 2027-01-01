# Pay Dirt against a price list written by Pack Rat's own code rules.
src=open('/home/claude/t/run.py').read(); exec(src[:src.index('import json,math')])
X=L.execute;E=L.eval; X(open('/home/claude/t/mock2.lua').read())
X('''fire("ADDON_LOADED","PayDirt") fire("PLAYER_LOGIN") PayDirtDB.toured=true
Enum=Enum or {} GetNormalizedRealmName=function() return "Dawn" end GetRealmName=function() return "Dawn" end
REAL=20800 time=function() return REAL*86400+500 end
function P(c,age) return c*1000+(REAL-age)%1000 end
AP,AA=nil,nil local A={API={v1={GetAuctionPriceByItemID=function(who,i) assert(who=="PayDirt") return AP end,GetAuctionAgeByItemID=function() return AA end}}}
C_Item.GetItemInfo=function() return "x",1,1,1,1,1,1,1,1,1,50 end
local function is(w,want,age) local p,a=ns.AuctionPrice(5) assert(p==want and a==age,w..": "..tostring(p).." "..tostring(a)) end
Auctionator=nil PackRatDB=nil is("neither",nil) assert(ns.ItemValue(5)==50)
PackRatDB={} is("empty") PackRatDB={auctions={["Dawn Alliance"]={list={[5]=P(1000,0)}},["Dawn Horde"]={list={[5]=P(7,0)}}}}
is("today",1000,0) assert(ns.ItemValue(5)==950)
SIDE="Horde" is("other side",7,0) assert(ns.ItemValue(5)==50) SIDE="Alliance"
local m=PackRatDB.auctions["Dawn Alliance"]
m.list[5]=P(1000,60) is("60 days",1000,60) m.list[5]=P(1000,61) is("too old")
m.list[5]=P(9000,0) m.usual={[5]=1000*1000+3} is("silly price",1000,0) m.usual[5]=1000*1000+2 is("two days seen",9000,0)
m.list[5]=P(1500,8) is("old: usual",1000,8) m.usual=nil
for d=0,999 do REAL=20800+d m.list[5]=P(300,4) is("day rollover",300,4) end REAL=20800
Auctionator=A m.list[5]=P(1000,3) AP,AA=2000,1 is("auctionator newer",2000,1) AA=3 is("tie",1000,3) AA=9 is("pack rat newer",1000,3) AA=nil is("no age",1000,3)
m.list[5]=nil is("only auctionator",2000,nil) AP=nil is("none")
AP=2000 PackRatDB.canAuction={[5]=false} is("refused") assert(ns.ItemValue(5)==50) PackRatDB.canAuction[5]=true is("taken",2000)
Auctionator={API={v1={GetAuctionPriceByItemID=function() error("x") end}}} is("broken auctionator") Auctionator=nil
RegionalUniqueNamesEnabled=function() return true end Enum.GameRule={PvPRuleset=1,RPRuleset=2,HardcoreRuleset=3} C_GameRules={IsGameRuleActive=function(r) return r~=2 end}
PackRatDB.auctions["Alliance PvPRuleset HardcoreRuleset"]={list={[5]=P(77,0)}} is("shared house",77,0)
for _,bad in ipairs({1,"x",true}) do PackRatDB={auctions=bad} is("odd data") PackRatDB={auctions={["Alliance PvPRuleset HardcoreRuleset"]=bad}} is("odd data") PackRatDB={auctions={["Alliance PvPRuleset HardcoreRuleset"]={list=bad,usual=bad}}} is("odd data") end
''')
# the market name must come out the same as in Pack Rat's own function
pr=open('/tmp/pr/Pack-Rat/PackRat/Prices.lua').read(); f=pr[pr.index('local function market()'):pr.index('local function own(create)')]
X(f+' PRM=market'); core=open('Core.lua' if os.path.exists('Core.lua') else '/home/claude/repo/Pay-Dirt/Core.lua').read() if 'os' in globals() else open('/home/claude/repo/Pay-Dirt/Core.lua').read()
g=core[core.index('local function market()'):core.index('local function packRat(id)')]; X(g+' PDM=market')
X('assert(PRM()==PDM()) RegionalUniqueNamesEnabled=nil assert(PRM()==PDM() and PDM()=="Dawn Alliance")')
print('prices ALL OK')
