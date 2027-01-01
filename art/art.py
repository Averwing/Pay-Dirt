import random,subprocess,math,sys
from PIL import Image
H=subprocess.check_output(['fc-scan','--format','%{family[0]}','/tmp/own/PrettyFast/PrettyFast/Fonts/Heading.ttf']).decode()
T='../PayDirt/Textures/'
K='#24130f'
def render(name,body,w,h,vw,vh,tga=None):
    open(name+'.svg','w').write(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {vw} {vh}">{DEFS}{body}</svg>')
    subprocess.check_call(['rsvg-convert','-w',str(w),'-h',str(h),name+'.svg','-o',name+'.png'])
    im=Image.open(name+'.png').convert('RGBA')
    if tga: im.save(T+tga+'.tga')
    return im
DEFS=f'''<defs>
<linearGradient id="gold" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#ffe89a"/><stop offset=".5" stop-color="#e9a93a"/><stop offset="1" stop-color="#b8741c"/></linearGradient>
<linearGradient id="goldv" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffe89a"/><stop offset="1" stop-color="#d8912a"/></linearGradient>
<linearGradient id="wood" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#a5693a"/><stop offset="1" stop-color="#6d3f20"/></linearGradient>
<linearGradient id="woodh" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#a5693a"/><stop offset="1" stop-color="#6d3f20"/></linearGradient>
<linearGradient id="rock" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4b3a3a"/><stop offset="1" stop-color="#2b2022"/></linearGradient>
<linearGradient id="panel" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#2c1f1d"/><stop offset="1" stop-color="#1a1214"/></linearGradient>
<linearGradient id="hat" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#b07a45"/><stop offset="1" stop-color="#7d4f28"/></linearGradient>
<linearGradient id="skin" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffd0a0"/><stop offset="1" stop-color="#f0ab78"/></linearGradient>
<linearGradient id="beard" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffffff"/><stop offset="1" stop-color="#d5d9e2"/></linearGradient>
<linearGradient id="denim" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4d84c4"/><stop offset="1" stop-color="#2d5791"/></linearGradient>
<linearGradient id="iron" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#d4dbe6"/><stop offset="1" stop-color="#7f8a9c"/></linearGradient>
<linearGradient id="teal" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#35b79a"/><stop offset="1" stop-color="#157565"/></linearGradient>
<radialGradient id="glow"><stop offset="0" stop-color="#ffd873" stop-opacity=".75"/><stop offset=".45" stop-color="#ffab3d" stop-opacity=".28"/><stop offset="1" stop-color="#ff9a2e" stop-opacity="0"/></radialGradient>
<radialGradient id="deep"><stop offset="0" stop-color="#0a0608"/><stop offset=".7" stop-color="#140c0f"/><stop offset="1" stop-color="#2a1c1c"/></radialGradient></defs>'''
def g(t,s): return f'<g transform="{t}">{s}</g>'
def nug(x,y,s=1,rot=0):
    return g(f'translate({x} {y}) rotate({rot}) scale({s})',f'<path d="M-14 4 L-9 -9 L3 -12 L13 -5 L14 6 L4 12 L-9 11Z" fill="url(#gold)" stroke="{K}" stroke-width="4" stroke-linejoin="round"/><path d="M-6 -4 L2 -7" stroke="#fff6cf" stroke-width="3" stroke-linecap="round"/>')
def spark(x,y,s=1,c='#fff2b0'):
    return g(f'translate({x} {y}) scale({s})',f'<path d="M0 -14 Q2 -2 13 0 Q2 2 0 14 Q-2 2 -13 0 Q-2 -2 0 -14Z" fill="{c}" stroke="{K}" stroke-width="3" stroke-linejoin="round"/>')
def pick(x,y,rot,s=1):
    return g(f'translate({x} {y}) rotate({rot}) scale({s})',f'<rect x="-6" y="-52" width="12" height="112" rx="5" fill="url(#woodh)" stroke="{K}" stroke-width="6"/><path d="M-56 -30 Q-30 -64 0 -62 Q30 -64 56 -30 Q28 -46 0 -44 Q-28 -46 -56 -30Z" fill="url(#iron)" stroke="{K}" stroke-width="6" stroke-linejoin="round"/><rect x="-10" y="-66" width="20" height="25" rx="4" fill="#8b95a6" stroke="{K}" stroke-width="5"/>')
def lantern(x,y,s=1,glow=60):
    return g(f'translate({x} {y}) scale({s})',f'<circle cy="6" r="{glow}" fill="url(#glow)"/><path d="M-6 -12 Q0 -24 6 -12" fill="none" stroke="{K}" stroke-width="3"/><rect x="-8" y="-13" width="16" height="6" rx="2" fill="url(#gold)" stroke="{K}" stroke-width="2.5"/><rect x="-9" y="-7" width="18" height="22" rx="4" fill="#ffe28a" stroke="{K}" stroke-width="2.5"/><path d="M0 11 Q-6 5 0 -3 Q6 5 0 11Z" fill="#ff8a2a"/><rect x="-10" y="14" width="20" height="6" rx="2" fill="url(#gold)" stroke="{K}" stroke-width="2.5"/>')
def arm(d,hx,hy,hand=True):
    s=f'<path d="{d}" fill="none" stroke="{K}" stroke-width="31" stroke-linecap="round"/><path d="{d}" fill="none" stroke="#cf3a30" stroke-width="18" stroke-linecap="round"/>'
    return s+(f'<circle cx="{hx}" cy="{hy}" r="13" fill="url(#skin)" stroke="{K}" stroke-width="6"/>' if hand else '')
def pan(x,y,full=True,rot=0):
    s=''.join(nug(a,b,.55,r) for a,b,r in((-14,-7,10),(1,-11,50),(15,-6,90))) if full else ''
    return g(f'translate({x} {y}) rotate({rot})',s+f'<path d="M-34 -5 L34 -5 L23 15 L-23 15Z" fill="url(#iron)" stroke="{K}" stroke-width="6" stroke-linejoin="round"/>')
def dusty(pose):
    S=f'stroke="{K}" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"'
    back=front=''
    if pose=='stand':
        back=pick(196,136,28); front=arm('M168 172 Q190 178 190 168',188,162)+arm('M88 172 Q64 184 74 200',80,204)+pan(62,200)
    if pose=='dig':
        front=pick(204,84,38)+arm('M168 172 Q200 160 194 118',192,112)+arm('M88 172 Q70 182 62 192',56,196)+nug(28,226,.9)+nug(222,230,.8,40)+spark(228,176,.8)+spark(30,170,.6)
    if pose=='cheer':
        back=arm('M168 172 Q214 140 206 76',206,72)+arm('M88 172 Q42 140 50 76',50,72)
        front=nug(50,42,1.5,-10)+nug(206,42,1.5,60)+spark(20,84,.7)+spark(238,88,.7)+spark(236,20,.6)
    if pose=='map':
        front=g('translate(128 204)',f'<path d="M-62 -22 L-22 -30 L20 -20 L62 -30 L62 20 L20 30 L-22 20 L-62 28Z" fill="#f3dfb0" {S}/><path d="M-22 -28 V18 M20 -20 V28" stroke="#c9a368" stroke-width="3"/><path d="M-50 10 Q-34 -14 -12 0 T34 -4" fill="none" stroke="#a5562c" stroke-width="4" stroke-dasharray="7 6"/><path d="M38 -12 l12 12 m0 -12 l-12 12" stroke="#cf2a20" stroke-width="6" stroke-linecap="round"/>')+f'<circle cx="64" cy="206" r="13" fill="url(#skin)" {S}/><circle cx="192" cy="204" r="13" fill="url(#skin)" {S}/>'
        back=arm('M88 172 Q56 180 62 200',62,204,False)+arm('M168 172 Q200 180 194 200',194,204,False)
    if pose=='shrug':
        back=arm('M168 176 Q206 182 214 158',216,152)+arm('M88 176 Q50 182 42 158',40,152); front=pan(34,136,False,24)+f'<path d="M44 176 q4 8 0 12 q-6 0 0 -12" fill="#8fd4ff"/>'
    if pose=='sleep':
        front=arm('M168 174 Q180 196 150 206',142,206)+arm('M88 174 Q76 196 106 206',114,206)
        front+=''.join(f'<path d="M{x} {y} h{a} l-{a} {a} h{a}" fill="none" stroke="{K}" stroke-width="{w+5}" stroke-linejoin="round" stroke-linecap="round"/><path d="M{x} {y} h{a} l-{a} {a} h{a}" fill="none" stroke="#bfe6ff" stroke-width="{w}" stroke-linejoin="round" stroke-linecap="round"/>' for x,y,a,w in((196,64,16,5),(218,26,22,6)))
    eye=lambda x:f'<ellipse cx="{x}" cy="113" rx="11.5" ry="15" fill="{K}"/><circle cx="{x-3.5}" cy="107" r="5" fill="#fff"/><circle cx="{x+4}" cy="119" r="2.6" fill="#fff"/>'
    if pose=='cheer': eyes=f'<path d="M93 117 Q105 100 117 117 M139 117 Q151 100 163 117" fill="none" stroke="{K}" stroke-width="7" stroke-linecap="round"/>'
    elif pose=='sleep': eyes=f'<path d="M94 112 Q105 122 116 112 M140 112 Q151 122 162 112" fill="none" stroke="{K}" stroke-width="6" stroke-linecap="round"/>'
    else: eyes=eye(105)+eye(151)
    br={'shrug':'M90 97 L114 88 M166 97 L142 88','dig':'M90 88 L116 97 M166 88 L140 97'}.get(pose,'M90 95 Q102 85 116 93 M140 93 Q154 85 166 95')
    brows=f'<path d="{br}" fill="none" stroke="{K}" stroke-width="14" stroke-linecap="round"/><path d="{br}" fill="none" stroke="#fff" stroke-width="7.5" stroke-linecap="round"/>'
    mouth=f'<path d="M116 153 Q128 172 140 153Z" fill="#a52434" stroke="{K}" stroke-width="5" stroke-linejoin="round"/>' if pose not in('sleep','shrug') else f'<ellipse cx="128" cy="157" rx="6" ry="5" fill="#a52434" stroke="{K}" stroke-width="4"/>'
    body=f'''<ellipse cx="103" cy="238" rx="23" ry="11" fill="#6d3f20" {S}/><ellipse cx="153" cy="238" rx="23" ry="11" fill="#6d3f20" {S}/>
<path d="M84 168 Q128 150 172 168 L174 228 Q152 238 128 231 Q104 238 82 228Z" fill="#cf3a30" {S}/><path d="M92 190 H164 L173 228 Q152 238 128 231 Q104 238 83 228Z" fill="url(#denim)" {S}/><path d="M128 212 V230" stroke="{K}" stroke-width="5"/>'''
    head=f'''<circle cx="78" cy="122" r="13" fill="url(#skin)" {S}/><circle cx="178" cy="122" r="13" fill="url(#skin)" {S}/><path d="M78 108 Q78 74 128 74 Q178 74 178 108 V130 Q176 168 128 168 Q80 168 78 130Z" fill="url(#skin)" {S}/>
<path d="M78 126 Q66 142 74 156 Q68 172 86 180 Q92 198 110 196 Q122 214 136 200 Q152 206 160 190 Q180 184 180 166 Q190 150 178 126 Q172 144 154 143 Q140 136 128 142 Q116 136 102 143 Q84 144 78 126Z" fill="url(#beard)" {S}/>
<path d="M100 172 Q108 184 104 188 M128 178 Q131 188 127 193 M154 172 Q149 180 152 186" fill="none" stroke="#a9b0be" stroke-width="4" stroke-linecap="round"/>{mouth}
<path d="M128 140 Q112 130 98 142 Q90 150 80 145 Q88 162 108 156 Q122 153 128 146 Q134 153 148 156 Q168 162 176 145 Q166 150 158 142 Q144 130 128 140Z" fill="#fff" stroke="{K}" stroke-width="6" stroke-linejoin="round"/>
<ellipse cx="90" cy="132" rx="9" ry="6" fill="#ff8f8f" opacity=".75"/><ellipse cx="166" cy="132" rx="9" ry="6" fill="#ff8f8f" opacity=".75"/>{eyes}{brows}<ellipse cx="128" cy="129" rx="13" ry="11" fill="#f28d72" stroke="{K}" stroke-width="6"/><ellipse cx="124" cy="125" rx="4" ry="3" fill="#ffd2bd"/>
<path d="M84 74 Q80 26 108 22 Q128 34 146 20 Q178 26 172 74Z" fill="url(#hat)" {S}/><path d="M83 60 Q128 74 173 60 L173 76 Q128 88 83 76Z" fill="#8c2a24" stroke="{K}" stroke-width="5"/>
<path d="M44 74 Q60 66 84 74 Q128 88 172 74 Q198 64 214 76 Q206 96 170 93 Q128 101 86 93 Q50 98 44 74Z" fill="url(#hat)" {S}/><path d="M60 80 Q80 80 92 85" fill="none" stroke="#d9a468" stroke-width="4" stroke-linecap="round"/>
<circle cx="128" cy="64" r="26" fill="url(#glow)"/><circle cx="128" cy="62" r="13" fill="url(#gold)" stroke="{K}" stroke-width="5"/><circle cx="128" cy="62" r="6.5" fill="#fffbe0"/>'''
    return back+body+(head+front if pose!='x' else '')
P=['stand','dig','cheer','map','shrug','sleep']
# keep every pose inside its cell
sheet=''.join(g(f'translate({(i%4)*256+10} {(i//4)*256+8}) scale(.925)',dusty(p)) for i,p in enumerate(P))
render('Dusty',sheet,1024,512,1024,512,'Dusty')

# window 620 x 580 -------------------------------------------------------------
random.seed(11)
def rocks(x0,y0,x1,y1,n,smin,smax,cols):
    o=''
    for _ in range(n):
        x,y,s=random.uniform(x0,x1),random.uniform(y0,y1),random.uniform(smin,smax); k=random.randint(5,7)
        pts=[(x+s*random.uniform(.75,1.1)*math.cos(2*math.pi*i/k),y+s*.72*random.uniform(.75,1.1)*math.sin(2*math.pi*i/k)) for i in range(k)]
        o+='<path d="M'+' L'.join(f'{a:.1f} {b:.1f}' for a,b in pts)+f'Z" fill="{random.choice(cols)}" stroke="#1d1315" stroke-width="1.6" stroke-linejoin="round"/>'
    return o
def grain(x,y,w,h,vert):
    o=''
    for i in range(3):
        if vert: a=x+w*(i+1)/4; o+=f'<path d="M{a} {y+4} V{y+h-4}" stroke="#4f2b14" stroke-width="1.1" opacity=".55" stroke-dasharray="{random.randint(30,70)} {random.randint(6,14)}"/>'
        else: a=y+h*(i+1)/4; o+=f'<path d="M{x+4} {a} H{x+w-4}" stroke="#4f2b14" stroke-width="1.1" opacity=".55" stroke-dasharray="{random.randint(40,90)} {random.randint(6,14)}"/>'
    return o
def beam(x,y,w,h):
    v=h>w
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="3" fill="url(#{"woodh" if v else "wood"})" stroke="{K}" stroke-width="2.6"/>'+grain(x,y,w,h,v)
def bolt(x,y): return f'<circle cx="{x}" cy="{y}" r="3.4" fill="url(#gold)" stroke="{K}" stroke-width="1.5"/>'
def tunnel(cx,base):
    o=f'<path d="M{cx-74} {base} V{base-62} Q{cx-70} {base-104} {cx} {base-106} Q{cx+70} {base-104} {cx+74} {base-62} V{base}Z" fill="url(#deep)" stroke="{K}" stroke-width="2"/>'
    for s in(1,.68,.44):
        w,h=66*s,84*s; b=base-(1-s)*26; op=.35+.65*s
        o+=g('',f'<g opacity="{op}">'+beam(cx-w,b-h,9*s,h)+beam(cx+w-9*s,b-h,9*s,h)+beam(cx-w-6*s,b-h-8*s,2*w+12*s,10*s)+'</g>')
    o+=lantern(cx,base-52,.55,46)
    for i in range(7):
        t=i/6; y=base-(1-t)**1.0*22+4; hw=10+34*t; o+=f'<rect x="{cx-hw}" y="{y-1.5}" width="{2*hw}" height="{1.5+2.5*t}" fill="#6d3f20" stroke="{K}" stroke-width=".8"/>'
    return o+f'<path d="M{cx-7} {base-20} L{cx-32} {base+7} M{cx+7} {base-20} L{cx+32} {base+7}" stroke="{K}" stroke-width="5"/><path d="M{cx-7} {base-20} L{cx-32} {base+7} M{cx+7} {base-20} L{cx+32} {base+7}" stroke="#aeb7c6" stroke-width="2.6"/>'
def cart(x,y,s=1):
    return g(f'translate({x} {y}) scale({s})',''.join(nug(a,b,c,r) for a,b,c,r in((-18,-34,.9,0),(16,-34,.9,60),(0,-41,1.05,20),(-6,-31,.8,80)))+f'<path d="M-38 -30 H38 L28 2 H-28Z" fill="#7f8a9c" stroke="{K}" stroke-width="4" stroke-linejoin="round"/><path d="M-36 -22 H36" stroke="{K}" stroke-width="2.5"/><path d="M-33 -27 H33" stroke="#d4dbe6" stroke-width="3"/>'+''.join(f'<circle cx="{a}" cy="5" r="8.5" fill="#4a4f5c" stroke="{K}" stroke-width="3.5"/><circle cx="{a}" cy="5" r="2.6" fill="url(#gold)"/>' for a in(-17,17)))
RC=['#4a3938','#54413e','#3f3032','#5d4943']
HB=158
hdr=f'<clipPath id="h"><rect x="12" y="12" width="596" height="{HB-12}"/></clipPath><g clip-path="url(#h)"><rect x="12" y="12" width="596" height="150" fill="url(#rock)"/>'+rocks(10,10,610,150,150,11,24,RC)
hdr+=''.join(nug(x,y,s,r) for x,y,s,r in((178,34,.42,10),(590,96,.4,0),(33,60,.36,20)))
hdr+=lantern(428,42,1,64)+tunnel(520,HB-8)+f'<rect x="12" y="{HB-10}" width="596" height="12" fill="#3a2823"/><path d="M12 {HB-10} H608" stroke="{K}" stroke-width="2"/>'+f'<ellipse cx="92" cy="{HB-6}" rx="66" ry="7" fill="#1a1012" opacity=".6"/>'
hdr+=f'<circle cx="92" cy="80" r="110" fill="url(#glow)" opacity=".7"/></g>'
body=f'<rect x="4" y="4" width="612" height="572" rx="8" fill="#1a1214"/>'+f'<rect x="12" y="{HB}" width="596" height="410" fill="url(#panel)"/>'
body+=f'<g opacity=".5">'+rocks(20,HB+10,600,560,110,12,28,['#3a2b2b','#443332','#2e2224'])+'</g>'
body+=hdr
body+=beam(12,HB-3,596,9)
# list tray
body+=f'<rect x="18" y="200" width="584" height="308" rx="5" fill="#120b0d" fill-opacity=".62" stroke="#8a5a2c" stroke-width="1.6"/>'
# timber frame
body+=beam(2,2,14,576)+beam(604,2,14,576)+beam(2,2,616,14)+beam(2,564,616,14)
for x,y in((2,2),(588,2),(2,548),(588,548)):
    body+=f'<rect x="{x}" y="{y}" width="30" height="30" rx="4" fill="url(#gold)" stroke="{K}" stroke-width="2.4"/><rect x="{x+4}" y="{y+4}" width="22" height="22" rx="2" fill="none" stroke="#8f5a18" stroke-width="1.3"/>'+f'<circle cx="{x+15}" cy="{y+15}" r="5" fill="#fff0b8" stroke="{K}" stroke-width="1.8"/>'
for y in(130,230,340,450): body+=bolt(9,y)+bolt(611,y)
body+=lantern(610,186,.0)+cart(0,0,0)
# painted title
body+=f'<g font-family="{H}" font-size="46"><text x="176" y="62" fill="none" stroke="{K}" stroke-width="10" stroke-linejoin="round">Pay Dirt!</text><text x="176" y="62" fill="url(#goldv)">Pay Dirt!</text></g>'
render('Window',body,1024,1024,620,620,'Window')

# buttons 256 x 256, 4 rows: resting, over, chosen, main -------------------------
b=''
for i,(f,e) in enumerate((('url(#wood)','#d99a3c'),('#b87a48','#ffd873'),('url(#goldv)','#fff3c0'),('url(#teal)','#ffd873'))):
    y=i*64
    b+=f'<rect x="3" y="{y+4}" width="250" height="56" rx="13" fill="{K}"/><rect x="7" y="{y+8}" width="242" height="48" rx="10" fill="{f}" stroke="{e}" stroke-width="3"/><path d="M20 {y+15} H236" stroke="#fff" stroke-opacity=".3" stroke-width="3" stroke-linecap="round"/>'
render('Buttons',b,256,256,256,256,'Buttons')

# kind icons, 4 x 2 cells of 64 --------------------------------------------------
def ic(s): return f'<circle cx="32" cy="32" r="28" fill="#4a3029" stroke="{K}" stroke-width="4"/><circle cx="32" cy="32" r="25" fill="none" stroke="url(#gold)" stroke-width="3"/>'+s
Q=f'stroke="{K}" stroke-width="3" stroke-linejoin="round" stroke-linecap="round"'
I=[ic(f'<path d="M32 50 Q30 36 32 26" fill="none" stroke="{K}" stroke-width="6"/><path d="M32 50 Q30 36 32 26" fill="none" stroke="#4aa552" stroke-width="3"/><path d="M32 40 Q14 40 15 25 Q31 25 32 40Z" fill="#5fc268" {Q}/><path d="M32 34 Q50 34 49 17 Q32 17 32 34Z" fill="#8be08a" {Q}/>'),
 ic(g('translate(32 34) scale(1.15)',f'<path d="M-15 6 L-9 -9 L3 -13 L14 -5 L15 7 L4 12 L-9 11Z" fill="#8792a5" {Q}/><path d="M-6 -2 l5 -5 l5 4 l-4 5z" fill="#ffd45e" stroke="{K}" stroke-width="2"/><path d="M4 7 l4 -4 l3 3 l-3 3z" fill="#ffd45e" stroke="{K}" stroke-width="2"/>')),
 ic(f'<path d="M22 15 L27 20 H37 L42 15 L46 20 L43 28 L48 40 L42 46 L36 42 L32 50 L28 42 L22 46 L16 40 L21 28 L18 20Z" fill="#c98a50" {Q}/><path d="M32 24 V38" stroke="#8c5527" stroke-width="3" stroke-linecap="round"/>'),
 ic(''.join(g(f'translate(32 32) rotate({r})',f'<path d="M-3 12 V-18 L0 -23 L3 -18 V12Z" fill="url(#iron)" {Q}/><rect x="-8" y="10" width="16" height="5" rx="2" fill="url(#gold)" {Q}/><rect x="-2.5" y="15" width="5" height="8" fill="#6d3f20" {Q}/>') for r in(-42,42))),
 ic(f'<path d="M16 48 V32 Q16 16 32 16 Q48 16 48 32 V48Z" fill="#8b95a6" {Q}/><path d="M22 48 V33 Q22 23 32 23 Q42 23 42 33 V48Z" fill="#120b0d" {Q}/><path d="M28 24 V48 M36 24 V48 M22 36 H42" stroke="#c9d0dc" stroke-width="2.6"/>')]
render('Icons',''.join(g(f'translate({(i%4)*64} {(i//4)*64})',s) for i,s in enumerate(I)),256,128,256,128,'Icons')
# addon icon, minimap button, CurseForge logo ------------------------------------
def bust(bg): return f'<rect width="256" height="256" fill="url(#rock)"/>'+rocks(0,0,256,256,60,16,34,RC)+f'<circle cx="128" cy="120" r="150" fill="url(#glow)"/>'+g('translate(-38 -14) scale(1.3)',dusty('x' if 0 else 'stand'))
random.seed(5)
render('Icon',bust(1),128,128,256,256,'Icon')
im=render('Button',f'<circle cx="32" cy="32" r="32" fill="#4a3029"/><circle cx="32" cy="32" r="30" fill="url(#glow)"/>'+g('translate(32 33) scale(1.62)',f'<path d="M-15 6 L-9 -9 L3 -13 L14 -5 L15 7 L4 12 L-9 11Z" fill="#8792a5" stroke="{K}" stroke-width="2.6" stroke-linejoin="round"/><path d="M-10 -7 L3 -11 L8 -7" fill="none" stroke="#c3cad8" stroke-width="2" stroke-linecap="round"/><path d="M-7 -2 l5.5 -5.5 l5.5 4.5 l-4.5 5.5z" fill="#ffd45e" stroke="{K}" stroke-width="1.8" stroke-linejoin="round"/><path d="M4 7.5 l4.5 -4.5 l3.5 3.5 l-3.5 3.5z" fill="#ffd45e" stroke="{K}" stroke-width="1.8" stroke-linejoin="round"/>'),64,64,64,64,'Button')
render('Arrow',f'<path d="M20 10 L48 32 L20 54 L27 32Z" fill="#fff3c0" stroke="{K}" stroke-width="6" stroke-linejoin="round"/>',64,64,64,64,'Arrow')
render('Dot',f'<circle cx="16" cy="16" r="12" fill="#fff" stroke="{K}" stroke-width="5"/>',32,32,32,32,'Dot')
random.seed(8)
L=f'<clipPath id="c"><rect x="18" y="18" width="476" height="476" rx="26"/></clipPath><g clip-path="url(#c)"><rect width="512" height="512" fill="url(#rock)"/>'+rocks(0,0,512,512,190,18,38,RC)+f'<path d="M96 512 V230 Q100 96 256 92 Q412 96 416 230 V512Z" fill="url(#deep)" stroke="{K}" stroke-width="5"/>'+beam(84,170,26,330)+beam(402,170,26,330)+beam(62,146,388,30)+f'<circle cx="256" cy="260" r="230" fill="url(#glow)"/>'+lantern(97,224,1.4)+lantern(415,224,1.4)
L+=''.join(nug(x,y,s,r) for x,y,s,r in((48,330,1,20),(468,310,1.1,50),(50,90,.9,0),(462,96,1,70)))+g('translate(104 82) scale(1.2)',dusty('stand'))
L+=cart(424,414,1.35)+'</g>'+f'<rect x="18" y="18" width="476" height="476" rx="26" fill="none" stroke="{K}" stroke-width="22"/><rect x="18" y="18" width="476" height="476" rx="26" fill="none" stroke="url(#gold)" stroke-width="13"/>'
L+=f'<g font-family="{H}" font-size="104" text-anchor="middle"><text x="256" y="458" fill="none" stroke="{K}" stroke-width="24" stroke-linejoin="round">Pay Dirt!</text><text x="256" y="458" fill="url(#goldv)">Pay Dirt!</text></g>'
render('Logo',L,1024,1024,512,512)
