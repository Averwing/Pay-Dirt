import json,re,heapq,math,base64,cbor2
from collections import defaultdict
from lupa.lua51 import LuaRuntime
import numpy as np
L=LuaRuntime(); L.execute('pfDB=setmetatable({},{__index=function(t,k) local v={} rawset(t,k,v) return v end})')
for f in('units','objects','minimap','enUS/units','enUS/objects','enUS/zones'):
    s=open(f'/tmp/ref/pf/db/{f}.lua').read(); L.globals().src=s; L.execute('assert(loadstring(src))()')
db=L.globals().pfDB
def coords(kind):
    o=defaultdict(lambda:defaultdict(list))
    for i,e in db[kind]['data'].items():
        if e['coords']:
            for c in e['coords'].values(): o[c[3]][i].append((c[1],c[2]))
    return o
U,O=coords('units'),coords('objects')
un={i:n for i,n in db['units']['enUS'].items()}; zn={n:i for i,n in db['zones']['enUS'].items()}
size={z:(v[1],v[2]) for z,v in db['minimap'].items()}
HERB=lambda *n:[i for i,m in db['objects']['enUS'].items() if m in n]
import importlib.util
# Hyjal ground: Questie creature positions, used here only to see where one can walk
raw=open('/mnt/user-data/uploads/AddOns/QuestieDB/QuestieDB_Forever.toc',encoding='utf8',errors='replace').read()
kv=dict(re.findall(r'^## (X-Npc-[^:]+): (.*)$',raw,re.M))
hy=[]
npckey=None
for k in kv:
    m=re.fullmatch(r'X-Npc-(\d+)-(\d+)',k)
    if not m: continue
    v=kv[k]
    if v[0]=='~': v=''.join(kv[f'{k}-{i}'] for i in range(1,int(re.search(r'\d+',v).group())+1))
    try:t=cbor2.loads(base64.b64decode(v+'=='))
    except Exception: continue
    if isinstance(t,dict) and isinstance(t.get(616),list):
        for p in t[616]:
            if isinstance(p,list) and len(p)>=2 and all(isinstance(q,(int,float)) for q in p[:2]) and p[0]>0: hy.append(tuple(p[:2]))
            elif isinstance(p,list): hy+= [tuple(q[:2]) for q in p if isinstance(q,list) and q[0]>0]
print('Hyjal ground points',len(hy))
N=json.load(open('nodes.json')); hv=[tuple(p[:2]) for p in N['566779'][1]['616']]; hh=[tuple(p[:2]) for i in('566788','566786') for p in N[i][1]['616']]
print('hyjal size?',size.get(616))
QN=defaultdict(lambda:defaultdict(list))  # Forever creature positions by zone
for k in kv:
    m=re.fullmatch(r'X-Npc-(\d+)-(\d+)',k)
    if not m: continue
    v=kv[k]
    if v[0]=='~': v=''.join(kv[f'{k}-{i}'] for i in range(1,int(re.search(r'\d+',v).group())+1))
    try:t=cbor2.loads(base64.b64decode(v+'=='))
    except Exception: continue
    if isinstance(t,dict):
        for z,ps in t.items():
            if isinstance(z,int) and isinstance(ps,list) and ps and all(isinstance(p,list) and len(p)>=2 and isinstance(p[0],(int,float)) for p in ps): QN[z][int(m[1])]+=[tuple(p[:2]) for p in ps if p[0]>0]
def shift(z):
    a=[];b=[]
    for i,ps in U[z].items():
        q=QN[z].get(i)
        if q and len(ps)==1 and len(q)==1:a.append(ps[0]);b.append(q[0])
    if len(a)<6:return None
    a=np.array(a);b=np.array(b);keep=np.ones(len(a),bool);R=[]
    for ax in(0,1):
        # robust line: median of pair slopes
        dx=a[:,ax][:,None]-a[:,ax];dy=b[:,ax][:,None]-b[:,ax];w=np.abs(dx)>8
        k=np.median(dy[w]/dx[w]);c=np.median(b[:,ax]-k*a[:,ax]);R+= [k,c]
    e=np.hypot(R[0]*a[:,0]+R[1]-b[:,0],R[2]*a[:,1]+R[3]-b[:,1])
    return R,len(a),float(np.median(e)),float((e<1).mean())
def rdp(p,e):
    if len(p)<3:return p
    A,B=np.array(p[0],float),np.array(p[-1],float);v=B-A;Ln=np.hypot(*v) or 1
    d=[abs(v[0]*(q[1]-A[1])-v[1]*(q[0]-A[0]))/Ln if np.hypot(*v)>1 else np.hypot(q[0]-A[0],q[1]-A[1]) for q in p]; i=int(np.argmax(d))
    return rdp(p[:i+1],e)[:-1]+rdp(p[i:],e) if d[i]>e else [p[0],p[-1]]
def plan(nodes,ground,W,H,cell=170,most=20,hop=95,ringlen=9000):
    Y=lambda p:(p[0]*W/100,p[1]*H/100)
    G=list({(round(x),round(y)) for x,y in map(Y,list(ground)+list(nodes))}); A=np.array(G,float)
    buck=defaultdict(list)
    for i,(x,y) in enumerate(G): buck[int(x//hop),int(y//hop)].append(i)
    adj=[[] for _ in G]
    for i,(x,y) in enumerate(G):
        for a in(-1,0,1):
            for b in(-1,0,1):
                for j in buck[int(x//hop)+a,int(y//hop)+b]:
                    d=math.hypot(G[j][0]-x,G[j][1]-y)
                    if j!=i and d<=hop: adj[i].append((j,d*(1+(d/60)**2)))
    comp=[-1]*len(G);best=[];bk=(-1,0); ix={g:i for i,g in enumerate(G)}; NI={ix[(round(x),round(y))] for x,y in map(Y,nodes)}
    for i in range(len(G)):
        if comp[i]<0:
            st=[i];comp[i]=i;c=[]
            while st:
                k=st.pop();c.append(k)
                for j,_ in adj[k]:
                    if comp[j]<0: comp[j]=i;st.append(j)
            nod=sum(k in NI for k in c)
            if (nod,len(c))>bk:best,bk=c,(nod,len(c))
    ok=set(best); idx={g:i for i,g in enumerate(G)}
    ny=[Y(p) for p in nodes]; ni=[idx[(round(x),round(y))] for x,y in ny]
    inn=[k for k in range(len(nodes)) if ni[k] in ok]
    # stops: greedy densest circles
    left=set(inn); stops=[]
    while left and len(stops)<most:
        k=max(left,key=lambda a:(sum(math.dist(ny[a],ny[b])<cell/2 for b in left),-a)); near=[b for b in left if math.dist(ny[k],ny[b])<cell/2]
        if stops and len(near)<2 and len(stops)>=12: break
        stops.append(ni[k]); left-=set(near)|{b for b in left if math.dist(ny[k],ny[b])<cell*.8}
    def dij(s):
        D={s:0};F={};h=[(0,s)]
        while h:
            d,c=heapq.heappop(h)
            if d>D[c]:continue
            for j,w in adj[c]:
                if d+w<D.get(j,1e18):D[j]=d+w;F[j]=c;heapq.heappush(h,(d+w,j))
        return D,F
    dj=[dij(s) for s in stops]; n=len(stops); M=[[dj[a][0].get(stops[b],1e9) for b in range(n)] for a in range(n)]
    def tour(ids):
        t=[ids[0]];r=set(ids[1:])
        while r: k=min(r,key=lambda b:M[t[-1]][b]);t.append(k);r.remove(k)
        imp=True
        while imp:
            imp=False
            for i in range(1,len(t)-1):
                for j in range(i+1,len(t)):
                    a,b,c,d=t[i-1],t[i],t[j],t[(j+1)%len(t)]
                    if M[a][c]+M[b][d]+1e-6<M[a][b]+M[c][d]: t[i:j+1]=t[i:j+1][::-1];imp=True
        return t
    def walk(t):
        o=[]
        for a,b in zip(t,t[1:]+t[:1]):
            F=dj[a][1];p=[stops[b]]
            while p[-1]!=stops[a]:p.append(F[p[-1]])
            o+=p[::-1][:-1]
        return [G[i] for i in o]+[G[stops[t[0]]]]
    ids=list(range(n)); t=tour(ids)
    leng=lambda p:sum(math.dist(a,b) for a,b in zip(p,p[1:]))
    while len(t)>5 and leng(walk(t))>ringlen:   # drop the stop that costs most
        c=max(range(len(t)),key=lambda i:M[t[i-1]][t[i]]+M[t[i]][t[(i+1)%len(t)]]-M[t[i-1]][t[(i+1)%len(t)]]); ids=[x for j,x in enumerate(t) if j!=c]; t=tour(ids)
    p=walk(t); Ly=leng(p); hopm=max(math.dist(a,b) for a,b in zip(p,p[1:])) if len(p)>1 else 0
    P=np.array(p); 
    def dseg(q):
        a,b=P[:-1],P[1:];v=b-a;l=(v**2).sum(1);u=np.clip(((q-a)*v).sum(1)/np.maximum(l,1),0,1);return np.hypot(*(a+u[:,None]*v-q).T).min()
    cov=sum(dseg(np.array(q))<70 for q in ny); s=[]
    # simplify by halves: a ring starts and ends on one spot
    m=len(p)//2; s=rdp(p[:m+1],14)[:-1]+rdp(p[m:],14)
    return [(round(x/W*100,1),round(y/H*100,1)) for x,y in s],Ly,cov,len(nodes),len(t),hopm
