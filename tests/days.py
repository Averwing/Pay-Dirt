import datetime,collections
src=open('/home/claude/t/run.py').read(); exec(src[:src.index('import json,math')])
X=L.execute;E=L.eval; X(open('/home/claude/t/mock2.lua').read())
import calendar
g=L.globals(); 
def ptime(t=None):
    return E('1000000+now') if t is None else calendar.timegm((int(t.year),int(t.month),int(t.day),12,0,0))
g.time=ptime
D_=[2027,1,1]; g.date=lambda f=None:L.table_from(dict(zip(('year','month','day'),D_))) if f=='*t' else '2027' if f=='%Y' else '30 Dec'
X('fire("ADDON_LOADED","PayDirt") fire("PLAYER_LOGIN") PayDirtDB.toured=true')
for y in (2027,2028,2035):
    r=[];d=datetime.date(y,1,1)
    while d.year==y:
        h=E('ns.HolidayOn')(y,d.month,d.day); n=h and h.name
        if not r or r[-1][0]!=n: r.append([n,d,d])
        r[-1][2]=d; d+=datetime.timedelta(1)
    print(y,[(n,a.strftime('%b %d'),b.strftime('%b %d')) for n,a,b in r if n])
# every line fits the bubble with a 12 letter name
import re
f=font(E('ns.BODY') if E('ns.BODY') else list(E('frames').values())[0]._font or 'Body',16) if 0 else None
X('ns.Toggle()'); seen=E('ns.bubble._text'); print('open on Jan 1:',seen)
shot('/tmp/h0.png')
long=[]
for h in ['newyear','winter','love','lunar','egg','summer','harvest','hallow']:
    X('SlashCmdList.PAYDIRT("costume %s")'%h)
    for _ in range(12): X('click=click')
    shot('/tmp/h_%s.png'%h)
print('cut off',CUT if 'CUT' in globals() else 'n/a')
X('SlashCmdList.PAYDIRT("costume plain")'); shot('/tmp/hp.png')
# midnight: holiday ends with the window open
X('SlashCmdList.PAYDIRT("costume") SlashCmdList.PAYDIRT("costume")')
tx=lambda:[k._f for k in E('frames').values() if k._t=='tx' and k._f and 'Dusty' in str(k._f)]
D_[:]=[2027,1,2]; X('now=now+10 ns.Mood()'); a=tx(); D_[:]=[2027,1,3]; X('ns.Mood()'); b=tx(); print(a,b)
X('for i=1,20 do assert(not ns.Line("hello","Bob"):find("Winter")) end'); D_[:]=[2027,10,31]; X('ns.Mood() for i=1,20 do ns.Line("hello","Bob") ns.Line("poke") ns.Line("best","X") end'); print(tx()); X('SlashCmdList.PAYDIRT("costume")'); print(tx(), E('PayDirtDB.costumes')); print(E('out[#out]')); print('ALL OK')
from PIL import ImageFont
fnt=ImageFont.truetype('/home/claude/repo/Pay-Dirt/Fonts/Body.ttf',16)
txt=open('/home/claude/repo/Pay-Dirt/Holidays.lua').read().split('local ANIMALS')[0]
for m in re.findall(r'"((?:[^"\\]|\\.)*)"',txt):
    s=m.replace('%s','Bramblethorn').replace('ANIMAL','Rooster'); n=1;w=''
    for word in s.split():
        t=(w+' '+word).strip()
        if fnt.getlength(t)>234: n+=1;w=word
        else: w=t
    if n>2: print('3 lines:',n,m)
X('C=ns.HolidayOn(2027,2,6)'); print(E('C.hello[4]')); 
# he keeps talking about the holiday while the window is open
X('UnitIsAFK=function() return AWAY end PayDirtDB.costumes=nil'); H=E('ns.Holiday')
def run(n):
    s=[]
    for _ in range(n):
        X('now=now+1 ns.Mood()'); t=E('ns.bubble._text')
        if not s or s[-1]!=t: s.append(t)
    return s
day=lambda *d: D_.__setitem__(slice(None),list(d))
day(2027,1,1); X('ns.Say("empty",nil,"shrug")'); r=run(60); print(r); assert len(r)>=5
X('AWAY=true'); X('ns.Say("empty")'); assert len(run(60))==1; X('AWAY=false')
X('PayDirtCharDB.session={id="x",copper=0,seconds=0} ns.Say("empty")') if 0 else None
day(2027,5,20); X('ns.Say("empty")'); assert len(run(60))==1
day(2027,1,1)
for _ in range(20):
    X('ns.Toggle() ns.Toggle()') if E('PayDirtWindow._shown') else X('ns.Toggle()')
    assert any(w in E('ns.bubble._text') for w in ('New Year','New year','resolve')),E('ns.bubble._text')
print('chatter ALL OK')
