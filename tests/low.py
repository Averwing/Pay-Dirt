src=open('/home/claude/t/run.py').read(); exec(src[:src.index('import json,math')])
X=L.execute;E=L.eval; X(open('/home/claude/t/mock2.lua').read())
X('fire("ADDON_LOADED","PayDirt") fire("PLAYER_LOGIN") PayDirtDB.toured=true SIDE="Horde" lvl=7 prof={{"Mining",12,186}} ns.Toggle()')
def empty(): 
    return [f._text for f in E('frames').values() if f._t=='fs' and f._shown is not False and f._text and ('Opening up' in f._text or 'Nothing' in f._text)]
shot('/tmp/l1.png'); print('\n'.join(empty()))
for t in ("This week","Mobs","Ore","Dungeons","Finds"):
    X('click("%s")'%t); print('==',t); print('\n'.join(empty()) or E('ns.bubble._text')); print('  Dusty:',E('ns.bubble._text'))
    if t=="Ore": shot('/tmp/l2.png')
X('click("All") lvl=11 prof={{"Mining",70,186}} ns.Refresh()'); print('== 11'); print(empty()); shot('/tmp/l3.png')
X('ns.Toggle() lvl=7 prof={{"Herbalism",12,182},{"Skinning",5,393}} ns.Toggle()'); print('== two'); print('\n'.join(empty())); shot('/tmp/l4.png')
n=0
for side in ('Horde','Alliance'):
  for p in ('{}','{{"Mining",1,186}}','{{"Mining",300,186}}','{{"Herbalism",300,182},{"Skinning",300,393}}'):
    X('SIDE="%s" prof=%s'%(side,p))
    for l in range(1,61):
        X('lvl=%d'%l)
        for k in ('All','This week','Mobs','Dungeons','Finds'):
            X('click("%s")'%k); n+=1
            # the promise must be true: reaching what it says opens the spot
            X('''local k=({All=0,["This week"]="week",Mobs="mob",Dungeons="dungeon",Finds="finds"})["%s"] if k==0 then k=nil end if k~="finds" then for _,e in ipairs(ns.Next(k)) do local _,c=UnitClass("player")
 local s={herb=300,ore=300,skin=300} local b=ns.Blocked(e.spot,math.max(lvl,e.spot.level),c,s) assert(not b or b=="Needs a group",b) assert(ns.Blocked(e.spot,lvl,c,ns.Skills())) end end'''%k)
print(n,'screens, low ALL OK')
X('SIDE="Horde" lvl=7 prof={{"Mining",12,186}} ns.ShowAll() for _,f in ipairs(frames) do if f._t=="fs" and f._text=="Show locked" then local p=f._parent if p._s and p._s.OnClick then p._s.OnClick(p) end end end ns.ShowAll()')
fn=font('Interface\\AddOns\\PayDirt\\Fonts\\Body.ttf',14); w=0
X('click("Ore")'); shot('/tmp/l5.png')
for s in E('ns.spots').values():
    for have in (0,1): 
        m=E('ns.Missing')(s,7,L.table_from({}))
        if m: w=max(w,fn.getlength(s.zone+': '+m.replace(' and ',', '))/SC)
print('widest',w); assert w<=262
