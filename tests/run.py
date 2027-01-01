import re,sys
from lupa.lua51 import LuaRuntime
from PIL import Image,ImageDraw,ImageFont
import os
L=LuaRuntime(); D=os.environ.get('PD','/home/claude/repo/Pay-Dirt/')
L.execute(r'''
now=0 frames={} out={} print=function(s) out[#out+1]=s end LEVEL={BACKGROUND=0,BORDER=1,ARTWORK=2,OVERLAY=3,HIGHLIGHT=9}
local M={}
local function obj(t,name,parent) local o=setmetatable({_t=t,_s={},_shown=true,_p={},_parent=parent,_kids={}},{__index=M[t]})
 if parent then parent._kids[#parent._kids+1]=o end if name then _G[name]=o end frames[#frames+1]=o return o end
local R={} M.region=R
function R:SetSize(w,h) self._w,self._h=w,h end function R:SetWidth(w) self._w=w end function R:SetHeight(h) self._h=h end
function R:GetWidth() return self._w or 0 end function R:GetHeight() return self._h or 0 end
function R:SetPoint(p,a,b,c,d) local rel,rp,x,y=self._parent,p,0,0
 if type(a)=="table" then rel=a if type(b)=="string" then rp=b x,y=c or 0,d or 0 else x,y=b or 0,c or 0 end elseif type(a)=="number" then x,y=a,b end self._p[p]={rel,rp,x,y} end
function R:SetAllPoints() self._p={TOPLEFT={self._parent,"TOPLEFT",0,0},BOTTOMRIGHT={self._parent,"BOTTOMRIGHT",0,0}} end
function R:ClearAllPoints() self._p={} end function R:SetAlpha(a) self._a=a end
function R:Show() if not self._shown then self._shown=true if self._s.OnShow then self._s.OnShow(self) end end end
function R:Hide() self._shown=false end function R:SetShown(v) assert(type(v)=="boolean") if v then self:Show() else self:Hide() end end function R:IsShown() return self._shown end
local function sub(t) local c={} for k,v in pairs(R) do c[k]=v end M[t]=c return c end
local T=sub"tx" function T:SetTexture(f) self._f=f self._col=nil end function T:SetTexCoord(a,b,c,d) self._c={a,b,c,d} end function T:SetColorTexture(r,g,b,a) self._col={r,g,b,a or 1} end function T:SetBlendMode() end
function T:SetVertexColor(r,g,b) self._vc={r,g,b} end function T:SetRotation(a) self._rot=a end function T:SetDrawLayer(l,n) self._lv=n end
local LN=sub"ln" function LN:SetColorTexture(r,g,b) self._col={r,g,b} end function LN:SetThickness(t) self._th=t end function LN:SetStartPoint(p,rel,x,y) assert(x==x and y==y) self._a={x,y} end function LN:SetEndPoint(p,rel,x,y) self._b={x,y} end
local F=sub"fs"  function F:SetSpacing() end function F:SetFont(f,s) self._font,self._size=f,s end function F:SetText(v) assert(self._font or true) self._text=v and tostring(v) or "" end function F:SetTextColor(r,g,b) self._tc={r,g,b} end
function F:SetShadowColor() end function F:SetShadowOffset() end function F:SetJustifyH(j) self._j=j end function F:SetJustifyV(j) self._jv=j end function F:SetWordWrap(b) self._nowrap=not b end
local W=sub"fr" function W:CreateTexture(_,l) local o=obj("tx",nil,self) o._l=l or "ARTWORK" return o end function W:CreateFontString(_,l,tmpl) local o=obj("fs",nil,self) o._l=l if tmpl then o._size=12 end return o end
function W:CreateLine(_,l) local o=obj('ln',nil,self) o._l=l return o end function W:IsVisible() return true end function W:SetScript(k,f) self._s[k]=f end function W:RegisterEvent(e) self._e=self._e or {} self._e[e]=true end
function W:GetFrameLevel() return self._lv or 1 end function W:SetFrameLevel(n) self._lv=n end function W:SetBackdrop(b) self._bd=b end function W:SetBackdropColor(r,g,b,a) self._bc={r,g,b,a} end function W:SetBackdropBorderColor(r,g,b) self._bb={r,g,b} end
function W:GetCenter() return 100,100 end function W:GetEffectiveScale() return 1 end function W:GetTop() return 800 end function W:GetLeft() return 5 end
for m in ("SetFrameStrata SetClampedToScreen SetMovable EnableMouse RegisterForDrag RegisterForClicks StartMoving StopMovingOrSizing EnableMouseWheel"):gmatch"%S+" do W[m]=function()end end
local G=sub"tip" G.SetOwner=function(s) s.lines={} end G.SetText=function(s,t) assert(t) s.lines[1]=t end G.AddLine=function(s,t) assert(t) s.lines[#s.lines+1]=t end
CreateFrame=function(k,n,p) return obj("fr",n,p) end
UIParent=obj"fr" UIParent:SetSize(1000,800) UIParent._root=true Minimap=obj("fr",nil,UIParent) Minimap:SetSize(140,140) GameTooltip=obj"tip" UISpecialFrames={} SlashCmdList={}
GetLocale=function() return "enUS" end GetTime=function()return now end GetCursorPosition=function()return 1,1 end InCombatLockdown=function()return false end UnitName=function() return "Bramble" end UnitIsAFK=function() return afk end
C_AddOns={GetAddOnMetadata=function() return "1.0.1" end}
lvl,cls,prof=60,"PALADIN",{} UnitLevel=function()return lvl end UnitClass=function()return cls,cls end
GetProfessions=function()return prof[1] and 1,prof[2] and 2 end GetProfessionInfo=function(i)local p=prof[i]return p[1],0,p[2],300,0,0,p[3]end
Enum={UIMapType={Zone=3}} C_Map={GetMapChildrenInfo=function()local t,seen={},{} for i,s in ipairs(ns.spots) do t[#t+1]={name=s.zone,mapID=i} end return t end,GetMapInfo=function()end,OpenWorldMap=function(i)opened=i end,CanSetUserWaypointOnMap=function()return true end,SetUserWaypoint=function(p)way=p return true end}
C_Item={GetItemInfoInstant=function(i) return i,"","","",1,0,0 end,RequestLoadItemDataByID=function() end,GetItemInfo=function() return "x",1,1,1,1,1,1,1,1,1,50 end} TICK={} C_Timer={After=function(_,f)f()end,NewTicker=function(s,f) TICK[#TICK+1]=f return {Cancel=function() end} end} IsInInstance=IsInInstance or function() return false end UnitOnTaxi=UnitOnTaxi or function() return false end GetPlayerFacing=GetPlayerFacing or function() return 0 end Auctionator={API={v1={GetAuctionPriceByItemID=function()return 1000 end}}}
ns={} function fire(e,...) for _,f in ipairs(frames) do if f._e and f._e[e] then f._s.OnEvent(f,e,...) end end end
function click(text) for _,f in ipairs(frames) do if f._t=="fs" and f._text==text and f._parent._shown and f._parent._s.OnClick then f._parent._s.OnClick(f._parent,"LeftButton") return end end error("no button "..text) end
''')
files=[l.strip() for l in open(D+'PayDirt.toc') if l.strip().endswith('.lua')]
for f in files:
    L.globals().src=open(D+f).read(); L.execute("assert(loadstring(src,'%s'))('PayDirt',ns)"%f)
SC=2
AN={'TOPLEFT':(0,0),'TOP':(.5,0),'TOPRIGHT':(1,0),'LEFT':(0,.5),'CENTER':(.5,.5),'RIGHT':(1,.5),'BOTTOMLEFT':(0,1),'BOTTOM':(.5,1),'BOTTOMRIGHT':(1,1)}
fonts={}
def font(p,s):
    p=D+p.split('PayDirt\\')[1].replace('\\','/') if p else D+'Fonts/Body.ttf'
    return fonts.setdefault((p,s),ImageFont.truetype(p,int(s*SC)))
strip=lambda t:re.sub(r'\|c[0-9a-f]{8}|\|r','',t)
def rect(o):
    if o is None or o._root: return (0,0,1000,800)
    P=dict(o._p.items()); w,h=o._w,o._h
    if o._t=='fs':
        f=font(o._font,o._size or 12)
        if not w and len(P)<2: w=max(f.getlength(strip(q)) for q in (o._text or '').split('\n'))/SC
        if not h: h=(o._size or 12)*1.2*(1+(o._text or '').count('\n'))
    pts=[(k,(lambda r,a:(r[0]+a[0]*(r[2]-r[0])+v[3],r[1]+a[1]*(r[3]-r[1])-v[4]))(rect(v[1]),AN[v[2]])) for k,v in P.items()]
    X={};Y={}
    for k,(x,y) in pts: X[AN[k][0]]=x; Y[AN[k][1]]=y
    def ax(V,s):
        if 0 in V and 1 in V: return V[0],V[1]
        assert V and (s or o._text==''),(o._text,o._f,V,s); a=min(V); 
        return V[a]-a*s,V[a]-a*s+s
    a=ax(X,w);b=ax(Y,h); return (a[0],b[0],a[1],b[1])
over=[]
def shot(name,which='PayDirtWindow',size=(620,580)):
    win=L.globals()[which]; wr=rect(win); im=Image.new('RGBA',(size[0]*SC,size[1]*SC)); 
    def draw(o,al):
        if not o._shown: return
        al*=o._a or 1; kids=list(o._kids.values())
        if o._bd:
            r=rect(o); d=Image.new('RGBA',im.size); c=[int(v*255) for v in o._bc.values()]; b=[int(v*255) for v in o._bb.values()]
            ImageDraw.Draw(d).rounded_rectangle([ (r[i]-wr[i%2])*SC for i in range(4)],10,tuple(c),tuple(b)+(255,),4); im.alpha_composite(d)
        for k in sorted([k for k in kids if k._t!='fr' and k._l!='HIGHLIGHT'],key=lambda k:L.globals().LEVEL[k._l]):
            if not k._shown: continue
            r=rect(k); x0,y0,x1,y1=[int(round((r[i]-wr[i%2])*SC)) for i in range(4)]
            if k._t=='tx':
                if x1<=x0 or y1<=y0: continue
                if k._col: t=Image.new('RGBA',(x1-x0,y1-y0),tuple(int(v*255) for v in k._col.values()))
                elif k._f and 'PayDirt' in k._f and True:
                    s=Image.open(D+'Textures/'+k._f.split('\\')[-1]+'.tga').convert('RGBA'); c=list(k._c.values()) if k._c else [0,1,0,1]
                    t=s.resize((x1-x0,y1-y0),Image.LANCZOS,box=(c[0]*s.width,c[2]*s.height,c[1]*s.width,c[3]*s.height))
                else: continue
                if k._vc and list(k._vc.values())!=[1,1,1]:
                    ch=t.split(); t=Image.merge('RGBA',[a.point(lambda p,m=m:int(p*m)) for a,m in zip(ch[:3],k._vc.values())]+[ch[3]])
                if al<1: t.putalpha(t.getchannel('A').point(lambda v:int(v*al)))
                im.alpha_composite(t,(max(0,x0),max(0,y0)))
            elif k._text:
                f=font(k._font,k._size); txt=k._text; lines=txt.split('\n')
                if k._jv:
                    lines=[]; cur=''
                    for w in txt.split():
                        if f.getlength(strip(cur+' '+w))>x1-x0: lines.append(cur);cur=w
                        else: cur=(cur+' '+w).strip()
                    lines.append(cur); assert len(lines)*k._size*1.2*SC<=y1-y0+4,('bubble overflow',txt)
                elif max(f.getlength(strip(q)) for q in lines)>x1-x0+1:
                    over.append(strip(txt))
                d=Image.new('RGBA',im.size); dr=ImageDraw.Draw(d); base=tuple(int(v*255) for v in k._tc.values())
                y=y0 if k._jv=='TOP' else (y0+y1)/2-len(lines)*k._size*1.2*SC/2; carrycol=None
                for ln in lines:
                    x=x0; col=carrycol or base
                    for part in re.split(r'(\|c[0-9a-f]{8}|\|r)',ln):
                        if part.startswith('|c'): col=tuple(int(part[4+i*2:6+i*2],16) for i in range(3)); carrycol=col; continue
                        if part=='|r': col=base; carrycol=None; continue
                        while part and x+f.getlength(part)>x1+2 and not k._jv: part=part[:-1]
                        dr.text((x+2,y+2),part,(0,0,0,150),f); dr.text((x,y),part,col+(255,),f); x+=f.getlength(part)
                    y+=k._size*1.2*SC
                if al<1: d.putalpha(d.getchannel('A').point(lambda v:int(v*al)))
                im.alpha_composite(d)
        for k in kids:
            if k._t=='fr': draw(k,al)
    draw(win,1); im.save(name)
X=L.execute
import json,math
X(open('/home/claude/t/mock2.lua').read())
X('fire("ADDON_LOADED","PayDirt") fire("PLAYER_LOGIN") prof={{"Mining",300,186}} math.randomseed(3) HY=ns.MapID("Mount Hyjal") SHOWN=HY')
X("""LongOverdueDB={trails={size=0,[1]={}}} PackRatDB={trails={[1]={}}}
local n,w=UnitPosition("player") local x,y=math.floor(n/40),math.floor(w/40)
for i=0,3 do local a,b=(x+i)*100000+y,(x+i+1)*100000+y LongOverdueDB.trails[1][a]=LongOverdueDB.trails[1][a] or {} LongOverdueDB.trails[1][b]={[a]=true} LongOverdueDB.trails[1][a][b]=true end
local function k(a,b) return (a+1000)*2000+b+1000 end for i=0,3 do PackRatDB.trails[1][k(x+4,y-i)]=64+4 end
PayDirtDB.toured=true PayDirtMinimapButton._s.OnClick(nil,"LeftButton") click("Trail") assert(ns.ActiveTrail()=="hyjal-ore") assert(opened==HY)""")
def tick(sec): X("now=now+%s for _,f in ipairs(frames) do if f._s.OnUpdate and f._shown then f._s.OnUpdate(f,%s) end end"%(sec,sec))
tick(4); tick(2)
print('way there',L.eval('(function() local a,b=ns.WayThere() return a and #a,b end)()'))
base=Image.open('/home/claude/map.png').convert('RGBA')
def drawmap(name):
    im=base.copy(); k=2040/1002; o=(-2,85); n=0
    lay=max((f for f in L.eval('frames').values() if f._t=='fr'),key=lambda f:sum(c._t=='ln' and c._th!=3 for c in f._kids.values()))
    d=ImageDraw.Draw(im)
    for lvl in('BORDER','ARTWORK'):
        for c in lay._kids.values():
            if c._t=='ln' and c._shown and c._l==lvl:
                a,b=c._a,c._b; n+=1; d.line([o[0]+a[1]*k,o[1]-a[2]*k,o[0]+b[1]*k,o[1]-b[2]*k],tuple(int(v*255) for v in c._col.values())+(255,),int(c._th*k))
    for c in sorted([c for c in lay._kids.values() if c._t=='tx' and c._shown],key=lambda c:c._lv):
        s=Image.open(D+'Textures/'+c._f.split('\\')[-1]+'.tga').convert('RGBA'); q=list(c._c.values()); z=int(c._w*k)
        s=s.crop([int(q[0]*s.width),int(q[2]*s.height),int(q[1]*s.width),int(q[3]*s.height)]).resize((z,z),Image.LANCZOS); v=list(c._vc.values())
        if v!=[1,1,1]:
            ch=s.split(); s=Image.merge('RGBA',[a.point(lambda p,m=m:int(p*m)) for a,m in zip(ch[:3],v)]+[ch[3]])
        if c._rot: s=s.rotate(c._rot*57.2958,Image.BICUBIC)
        p=c._p['CENTER']; im.alpha_composite(s,(max(0,int(o[0]+p[3]*k-z/2)),max(0,int(o[1]-p[4]*k-z/2))))
    im.crop((0,250,2050,1420)).convert('RGB').save(name); return n
v=json.load(open('/home/claude/t/nodes.json'))['566779'][1]['616']
X('VEINS={[566779]={[616]={'+','.join('{%s,%s}'%(p[0],p[1]) for p in v)+'}}} ObjectDB={Get=function(id,key) assert(key=="spawns") return VEINS[id] end} ns.HideTrail() ns.ShowTrail(ns.Find("hyjal-ore"))')
tick(4); tick(2); print('lines',drawmap('/home/claude/art/trail.png')); X('date=function(f,t) return "30 Dec" end local tm=time time=function(t) return t and 1000000 or tm() end click("This week") assert(#ns.Week(true)==#ns.week.picks)'); shot('/home/claude/art/week.png'); X('click("All")')
for side in('Alliance','Horde'):
    for l in(10,15,20,25,30,40):
        X('SIDE="%s" lvl=%d prof={}'%(side,l)); a=[e.spot.name+'/'+e.spot.zone for e in L.eval('ns.Rank()').values()]; X('prof={{"Herbalism",%d,182},{"Mining",%d,186}}'%(l*5,l*5)); b=[e.spot.name for e in L.eval('ns.Rank()').values()]; print(side,l,'no prof',len(a),a[:4],'| with herb+ore',len(b))
X('SIDE="Horde" lvl=22 prof={{"Herbalism",110,182}} ns.Refresh() ns.bubble:SetText("I\'d stake my claim at Wetlands, pardner.")'); shot('/home/claude/art/low_h.png'); X('SIDE="Alliance" lvl=60 click("This week")');  X('prof={{"Herbalism",300,182},{"Skinning",300,393}} ns.Refresh()'); X('ns.bubble:SetText("Word \'round camp is, Mount Hyjal\'s payin\' best this week!")'); shot('/home/claude/art/week2.png'); X('local tm=time time=function(t) return t and 1000000 or 1000000+11*86400 end ns.Refresh() assert(PayDirtWindow.status._text:find("Update")) time=tm prof={{"Mining",300,186}} click("Mobs") click("All") PayDirtWindow._s.OnUpdate(nil,2)'); X('ns.bubble:SetText("Howdy, Bramble! Reckon there\'s gold in them hills.")'); shot('/home/claude/art/key.png','PayDirtMapKey',(236,126)); X('ns.HideTrail() ns.Refresh()'); shot('/home/claude/art/s1.png'); X('ns.ShowTrail(ns.Find("hyjal-ore"))')
X('click("Start")')
for i in range(700):
    X('PX,PY=%.3f,%.3f'%(50+15*math.cos(i/60),55+12*math.sin(i/60)))
    if i%50==0: X('GUID="GameObject-0-1-1-1-566779-00%d" fire("LOOT_READY") fire("LOOT_READY")'%i)
    tick(2.1)
X("""ns.Session().copper=300000 ns.Stop() assert(PayDirtDB.paths["hyjal-ore"],"no path") print("path points",#PayDirtDB.paths["hyjal-ore"]/2)""")
for i in range(60): tick(26)
X("""local n={} for _,m in ipairs(sent) do local k=m[1]:sub(1,1)..m[2] n[k]=(n[k] or 0)+1 end for k,v in pairs(n) do print("sent "..k.." "..v) end
PayDirtDB={finds={},paths={},shared={},others={},found={},foundBy={},angle=200,toured=true}
for i,m in ipairs(sent) do ns.Hear(m[1],"Pal-Realm") end
assert(PayDirtDB.shared["hyjal-ore"] and PayDirtDB.others["hyjal-ore"]) local c=0 for _ in pairs(PayDirtDB.finds.ore[HY]) do c=c+1 end print("other miner learned finds "..c)
print("others "..table.concat({ns.Others(ns.Find("hyjal-ore"))}," "))
for _,bad in ipairs{"R;hyjal-ore;99999999;20","R;nope;5000;20","N;gold;5;1,1","P;hyjal-ore;30000;9/9;1,1","P;hyjal-ore;6000;1/1;5000,1","junk",""} do ns.Hear(bad,"Bad") end assert(select(2,ns.Others(ns.Find("hyjal-ore")))==1)
PX,PY=66.7,55.1 ns.HideTrail() assert(#ns.TrailsFor(ns.Find("hyjal-ore"))==2) ns.Refresh() click("Trail") ns.Refresh() click("Next") ns.Refresh() click("Hide") assert(not ns.ActiveTrail())
for _,s in ipairs(ns.spots) do ns.Pin(s) ns.HideTrail() end SHOWN=99
for _,k in ipairs{"best","best","hide","share","share","reset","huh","stop"} do SlashCmdList.PAYDIRT(k) end
OpenMapAPI={IsStitched=function() return true end,CanvasFromWorldPos=function(c,n,w) return (3000-w)/2807,(5000-n)/1871 end} ns.ShowTrail(ns.Find("hyjal-ore")) """)
tick(4); X('PayDirtMapKey._s.OnDragStop(PayDirtMapKey) ns.HideTrail()'); tick(2); X('assert(not PayDirtMapKey._shown) ns.ShowTrail(ns.Find("legashi"))'); tick(2); X('assert(PayDirtMapKey._shown and not PayDirtMapKey.rows[3].text._shown)'); X('fire("PLAYER_LEVEL_UP",60) fire("PLAYER_LOGOUT") for _,f in ipairs(frames) do if f.spot and f._shown then f._s.OnEnter(f) end end')
print('no trail:',[s.id for s in L.eval('ns.spots').values() if not L.eval('ns.trails')[s.id]])
for t in L.globals().out.values():
    if t.startswith(('path','sent','other')): print(t)
X('SHOWN=HY SIDE="Alliance" lvl=60 prof={{"Mining",300,186}} PayDirtWindow:Hide() PayDirtDB.toured=nil sent={} ns.HideTrail() SlashCmdList.PAYDIRT("") assert(PayDirtTour._shown)'); tick(30); assert L.eval('#sent')==0
for i in range(6):
    shot('/home/claude/art/tour%d.png'%(i+1))
    if i<5: X('click("%s")'%('Show me' if i==0 else 'Next'))
X('click("No thanks") assert(PayDirtDB.toured and PayDirtDB.share==false and not PayDirtTour._shown)'); tick(30); assert L.eval('#sent')==0
X('SlashCmdList.PAYDIRT("") SlashCmdList.PAYDIRT("") assert(not PayDirtTour._shown) SlashCmdList.PAYDIRT("tour") assert(PayDirtTour._shown) for i=1,5 do click(i==1 and "Show me" or "Next") end click("Count me in") assert(PayDirtDB.share==true)')
X('lvl=5 prof={} SlashCmdList.PAYDIRT("tour") click("Show me") click("Skip") assert(PayDirtDB.toured and PayDirtDB.share==true)'); X('PayDirtDB.share=nil SlashCmdList.PAYDIRT("tour") click("Skip") assert(PayDirtTour._shown and not PayDirtDB.toured) click("Count me in") assert(PayDirtDB.toured and PayDirtDB.share)'); print('tour ok')
# every line must fit the bubble
src=open(D+'Dusty.lua').read(); f=font('PayDirt\\Fonts/Body.ttf',16)
import textwrap
for ln in re.findall(r'"([^"\n]{12,})"',src[src.index('LINES'):src.index('local face')]):
    t=ln.replace('%s','Eastern Plaguelands').replace('%d','60'); n=1;c=''
    for w in t.split():
        if f.getlength((c+' '+w).strip())>236*SC: n+=1;c=w
        else: c=(c+' '+w).strip()
    if n>2: print(n,'lines:',t)
print('cut off:',set(over)); print(len(list(L.globals().out.values())),'chat lines, ok')
