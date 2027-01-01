import re,os
src=open('/home/claude/art/art.py').read()
exec(src[:src.index("P=['stand'")])
OUT='/home/claude/repo/Pay-Dirt/Textures/'
base_dusty,gold_nug=dusty,nug
S=f'stroke="{K}" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"'
s5=f'stroke="{K}" stroke-width="5" stroke-linejoin="round" stroke-linecap="round"'
s4=f'stroke="{K}" stroke-width="4" stroke-linejoin="round" stroke-linecap="round"'
LAMP='<circle cx="128" cy="64" r="26" fill="url(#glow)"/>'+f'<circle cx="128" cy="62" r="13" fill="url(#gold)" stroke="{K}" stroke-width="5"/><circle cx="128" cy="62" r="6.5" fill="#fffbe0"/>'
def grad(a,b): return lambda i:f'<linearGradient id="{i}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{a}"/><stop offset="1" stop-color="{b}"/></linearGradient>'
def heart(x,y,s=1,c='#ff5d86',r=0): return g(f'translate({x} {y}) rotate({r}) scale({s})',f'<path d="M0 13 Q-17 1 -13 -8 Q-7 -15 0 -6 Q7 -15 13 -8 Q17 1 0 13Z" fill="{c}" {s4}/><path d="M-7 -6 q-2 2 -1 5" fill="none" stroke="#fff" stroke-width="3" stroke-linecap="round"/>')
def egg(x,y,s=1,rot=0,n=[0]):
    n[0]+=1; c,d=(('#8fd6ff','#fff'),('#ffb3d1','#fff6a8'),('#c8f09a','#ff9fc4'))[n[0]%3]
    return g(f'translate({x} {y}) rotate({rot/4}) scale({s})',f'<path d="M0 -15 Q12 -8 12 3 Q11 13 0 13 Q-11 13 -12 3 Q-12 -8 0 -15Z" fill="{c}" {s4}/><path d="M-10 0 l5 -4 l5 4 l5 -4 l5 4" fill="none" stroke="{d}" stroke-width="3.5" stroke-linejoin="round"/>')
def gift(x,y,s=1,rot=0,n=[0]):
    n[0]+=1; c,d=(('#3fa35a','#ffd45e'),('#d23b3b','#fff'),('#4d84c4','#ffd45e'))[n[0]%3]
    return g(f'translate({x} {y}) rotate({rot/5}) scale({s})',f'<rect x="-12" y="-8" width="24" height="20" rx="2" fill="{c}" {s4}/><path d="M0 -8 V12 M-12 1 H12" stroke="{d}" stroke-width="4"/><path d="M0 -9 Q-11 -18 -8 -8 M0 -9 Q11 -18 8 -8" fill="none" stroke="{d}" stroke-width="3.5"/>')
def pumpkin(x,y,s=1,rot=0): return g(f'translate({x} {y}) scale({s})',f'<path d="M0 -10 q1 -8 6 -8" fill="none" stroke="#4a7a32" stroke-width="5" stroke-linecap="round"/><ellipse rx="16" ry="12" cy="1" fill="#ff8b2a" {s4}/><path d="M-9 -2 l4 -5 l3 5z M9 -2 l-4 -5 l-3 5z M-9 4 q9 7 18 0 q-9 2 -18 0z" fill="{K}"/>')
def apple(x,y,s=1,rot=0): return g(f'translate({x} {y}) scale({s})',f'<path d="M0 -7 Q-14 -13 -13 2 Q-10 14 0 11 Q10 14 13 2 Q14 -13 0 -7Z" fill="#d8392f" {s4}/><path d="M0 -8 q0 -6 4 -8" fill="none" stroke="{K}" stroke-width="4"/><path d="M3 -12 q8 -6 10 1 q-6 3 -10 -1z" fill="#6bbf59" stroke="{K}" stroke-width="2"/>')
def envelope(x,y,s=1,rot=0): return g(f'translate({x} {y}) rotate({rot/5}) scale({s})',f'<rect x="-10" y="-13" width="20" height="26" rx="2" fill="#d8302a" {s4}/><circle r="5" fill="url(#gold)"/>')
def leaf(x,y,r,c,s=1): return g(f'translate({x} {y}) rotate({r}) scale({s})',f'<path d="M0 12 Q-13 2 0 -14 Q13 2 0 12Z" fill="{c}" {s4}/><path d="M0 10 V-6" stroke="{K}" stroke-width="2"/>')
def flower(x,y,c,s=1): return g(f'translate({x} {y}) scale({s})',''.join(f'<circle cx="{7*math.cos(a*1.257):.1f}" cy="{7*math.sin(a*1.257):.1f}" r="6" fill="{c}" stroke="{K}" stroke-width="2.5"/>' for a in range(5))+f'<circle r="5" fill="#ffd45e" stroke="{K}" stroke-width="2"/>')
# the prospector hat in other colours, with the brim
def hat(fill,band,lamp=LAMP): return f'''<path d="M84 74 Q80 26 108 22 Q128 34 146 20 Q178 26 172 74Z" fill="{fill}" {S}/><path d="M83 60 Q128 74 173 60 L173 76 Q128 88 83 76Z" fill="{band}" stroke="{K}" stroke-width="5"/>
<path d="M44 74 Q60 66 84 74 Q128 88 172 74 Q198 64 214 76 Q206 96 170 93 Q128 101 86 93 Q50 98 44 74Z" fill="{fill}" {S}/>{lamp}'''
C={}
C['Winter']=dict(shirt='#2f8f4c',nug=gift,defs=grad('#ea4a40','#b3211f')('h1'),
  hat=f'<path d="M78 84 Q84 20 142 14 Q196 14 214 62 Q190 46 170 56 Q178 70 178 84Z" fill="url(#h1)" {S}/><path d="M168 56 Q160 40 146 34" fill="none" stroke="#8c1715" stroke-width="4" stroke-linecap="round"/><path d="M70 76 Q128 60 186 76 Q196 92 182 98 Q128 84 74 98 Q60 92 70 76Z" fill="#fff" {S}/><circle cx="216" cy="68" r="15" fill="#fff" {S}/>')
def confetti(seed):
    random.seed(seed); return ''.join(f'<rect x="{random.choice([random.randint(6,40),random.randint(206,244)])}" y="{random.randint(8,150)}" width="9" height="6" rx="1" transform="rotate({random.randint(-20,20)} 128 90)" fill="{random.choice(["#ff5d86","#ffd45e","#5fd0ff","#7be08a"])}" stroke="{K}" stroke-width="1.5"/>' for _ in range(13))
C['NewYear']=dict(shirt='#7a4bc4',nug=gold_nug,extra=confetti(4),defs=grad('#5fd0ff','#2b7fd0')('h1'),
  hat=f'<path d="M86 86 L126 16 L170 86 Q128 98 86 86Z" fill="url(#h1)" {S}/><path d="M101 60 Q126 72 153 59 M113 39 Q127 47 140 39" fill="none" stroke="#ffd45e" stroke-width="8"/><path d="M86 86 Q128 98 170 86" fill="none" stroke="{K}" stroke-width="16" stroke-linecap="round"/><path d="M86 86 Q128 98 170 86" fill="none" stroke="#ff5d86" stroke-width="8" stroke-linecap="round"/>'+''.join(f'<path d="M126 16 L{126+a} {16+b}" stroke="{K}" stroke-width="9" stroke-linecap="round"/><path d="M126 16 L{126+a} {16+b}" stroke="{c}" stroke-width="5" stroke-linecap="round"/>' for a,b,c in((-14,-5,'#ff5d86'),(-5,-13,'#ffd45e'),(7,-13,'#7be08a'),(15,-4,'#ff5d86'))))
def redlantern(x,y): return f'<path d="M{x} {y-16} V{y-6}" stroke="{K}" stroke-width="4"/><ellipse cx="{x}" cy="{y+4}" rx="13" ry="11" fill="#e0352c" {s4}/><path d="M{x-5} {y-6} Q{x-9} {y+4} {x-5} {y+14} M{x+5} {y-6} Q{x+9} {y+4} {x+5} {y+14}" fill="none" stroke="#ffb347" stroke-width="2.5"/><rect x="{x-6}" y="{y-9}" width="12" height="5" fill="url(#gold)" stroke="{K}" stroke-width="2"/><path d="M{x} {y+15} V{y+25}" stroke="#ffd45e" stroke-width="4"/>'
C['Lunar']=dict(shirt='#d99a2b',nug=envelope,defs=grad('#e2463a','#a81d1c')('h1'),hat=redlantern(54,108)+redlantern(204,108)+hat('url(#h1)','#e9a93a'))
C['Love']=dict(shirt='#e8588a',nug=lambda x,y,s=1,rot=0:heart(x,y,s,'#ff5d86',rot/5),defs=grad('#ffb0cb','#e0648f')('h1'),extra=heart(30,60,.7,'#ff8fb0',-12)+heart(228,40,.8,'#ff5d86',12)+heart(18,112,.5,'#ff5d86',8),hat=hat('url(#h1)','#b52e5c',heart(128,62,1.25,'#ff3f6e')))
ear=lambda x,r:g(f'translate({x} 48) rotate({r})',f'<path d="M-13 10 Q-19 -36 0 -46 Q19 -36 13 10Z" fill="#fff" {S}/><path d="M-5 4 Q-8 -26 0 -32 Q8 -26 5 4Z" fill="#ffb3c8"/>')
C['Egg']=dict(shirt='#5fbfa8',nug=egg,defs=grad('#ffe7a6','#e8bb5d')('h1'),hat=ear(98,-14)+ear(158,14)+f'<path d="M86 78 Q86 44 128 42 Q170 44 170 78Z" fill="url(#h1)" {S}/><path d="M85 64 Q128 76 171 64 L171 78 Q128 88 85 78Z" fill="#b48be0" stroke="{K}" stroke-width="5"/><path d="M44 78 Q60 70 84 76 Q128 88 172 76 Q198 68 214 80 Q206 98 170 94 Q128 101 86 94 Q50 100 44 78Z" fill="url(#h1)" {S}/>'+flower(128,68,'#ff9fc4',1.1))
C['Summer']=dict(shirt='#ff8b3d',nug=gold_nug,defs=grad('#ffe49a','#d9a548')('h1'),hat=hat('url(#h1)','#4aa552','')+''.join(flower(x,y,c) for x,y,c in((94,66,'#ff6f91'),(116,72,'#fff'),(139,72,'#ffb347'),(162,66,'#ff6f91'))),
  glasses=f'<path d="M84 103 H172" stroke="{K}" stroke-width="7"/><path d="M87 102 H122 Q122 126 105 126 Q87 126 87 102Z M134 102 H169 Q169 126 151 126 Q134 126 134 102Z" fill="#2b2f45" {s5}/><path d="M94 108 l10 0 M141 108 l10 0" stroke="#8fb7ff" stroke-width="4" stroke-linecap="round"/>')
C['Harvest']=dict(shirt='#9a5a2a',nug=apple,defs=grad('#f2cf7a','#c08a3a')('h1'),extra=leaf(24,50,-30,'#e07a2a',.8)+leaf(234,110,35,'#c8442c',.7)+leaf(18,128,20,'#e9a93a',.6),hat=hat('url(#h1)','#7a3b1e','')+leaf(106,64,-40,'#e07a2a')+leaf(150,64,40,'#c8442c')+leaf(128,60,0,'#e9a93a',1.15))
C['Hallow']=dict(shirt='#e8792a',nug=pumpkin,defs=grad('#7b4bb0','#43246e')('h1'),extra=''.join(g(f'translate({x} {y}) scale({s})',f'<path d="M0 4 Q-6 -3 -11 2 Q-18 -8 -26 -2 Q-20 -14 -8 -10 Q-4 -12 -4 -14 L0 -10 L4 -14 Q4 -12 8 -10 Q20 -14 26 -2 Q18 -8 11 2 Q6 -3 0 4Z" fill="#3a2352" stroke="{K}" stroke-width="2"/>') for x,y,s in((34,40,1),(226,26,.8))),
  hat=f'<path d="M84 76 Q96 40 128 12 Q150 2 178 16 Q160 20 158 34 Q170 54 172 76Z" fill="url(#h1)" {S}/><path d="M86 62 Q128 76 170 62 L173 77 Q128 89 83 77Z" fill="#e8792a" stroke="{K}" stroke-width="5"/><path d="M34 78 Q60 68 84 76 Q128 88 172 76 Q200 68 224 80 Q206 98 170 93 Q128 101 86 93 Q50 98 34 78Z" fill="url(#h1)" {S}/><rect x="117" y="62" width="23" height="20" rx="3" fill="none" stroke="{K}" stroke-width="10"/><rect x="117" y="62" width="23" height="20" rx="3" fill="none" stroke="url(#gold)" stroke-width="5"/>')
POSES=['stand','dig','cheer','map','shrug','sleep']
def dressed(pose,c):
    global nug
    nug=c['nug']; t=base_dusty(pose); nug=gold_nug
    a=t.index('<path d="M84 74 Q80 26'); m='<circle cx="128" cy="62" r="6.5" fill="#fffbe0"/>'; b=t.index(m,a)+len(m)
    gl=c.get('glasses','') if pose not in('sleep',) else ''
    return (c.get('extra','')+t[:a]+gl+c['hat']+t[b:]).replace('#cf3a30',c['shirt'])
if __name__=='__main__':
    prev=Image.new('RGBA',(1024*2//2,8*256),(70,50,40,255))
    for n,(name,c) in enumerate(C.items()):
        sh=f'<defs>{c["defs"]}'+''.join(f'<clipPath id="k{i}"><rect x="{i%4*256+1}" y="{i//4*256+1}" width="254" height="254"/></clipPath>' for i in range(6))+'</defs>'
        sh+=''.join(f'<g clip-path="url(#k{i})">'+g(f'translate({i%4*256+10} {i//4*256+10}) scale(.925)',dressed(p,c))+'</g>' for i,p in enumerate(POSES))
        im=render('Dusty'+name,sh,1024,512,1024,512); im.save(OUT+'Dusty'+name+'.tga')
        prev.alpha_composite(im.crop((0,0,1024,256)),(0,n*256))
    prev.convert('RGB').resize((768,1536)).save('/tmp/cost.png')
