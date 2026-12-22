import csv,collections,json
A={r['uuid']:r for r in csv.DictReader(open('assets.csv'))}
H={}
for l in open('hashes.csv'):
    u,a,b=l.strip().split(',')
    if a: H[u]=(int(a,16),int(b,16))
par={u:u for u in A}
def f(x):
    while par[x]!=x: par[x]=par[par[x]]; x=par[x]
    return x
def un(a,b): par[f(a)]=f(b)
why=collections.Counter()
# exact
g=collections.defaultdict(list)
for u,r in A.items():
    if r['stablehash']: g[r['stablehash']].append(u)
for v in g.values():
    for u in v[1:]: un(v[0],u); why['exact']+=1
# perceptual
def px(r): return int(r['ow'] or r['w'] or 0)*int(r['oh'] or r['h'] or 0)
def ar(r):
    w,h=int(r['w'] or 0),int(r['h'] or 0)
    return w/h if h else 0
bands=collections.defaultdict(list)
for u,(a,b) in H.items():
    for i in range(8): bands[(i,(a>>(32*i))&0xffffffff)].append(u)
    for i in range(8): bands[(8+i,(b>>(32*i))&0xffffffff)].append(u)
E=[]
from PIL import Image, ImageStat
from hash import find
_fc={}
def flat(u):
    if u not in _fc:
        try:
            im=Image.open(find(u)); im.draft('L',(64,64)); st=ImageStat.Stat(im.convert('L').resize((32,32)))
            _fc[u]=st.stddev[0]<15 or st.mean[0]<40
        except Exception: _fc[u]=True
    return _fc[u]
_cc={}
def col(u):
    if u not in _cc:
        im=Image.open(find(u)); im.draft('RGB',(64,64)); t=im.convert('RGB').resize((8,8)); _cc[u]=(list(t.get_flattened_data()), ImageStat.Stat(t.convert('HSV')).mean[1])
    return _cc[u]
def colordiff(x,y):
    try:
        (a,sa),(b,sb)=col(x),col(y)
        if min(sa,sb)<8 and max(sa,sb)>20: return 999
        cells=sorted(sum(abs(p[i]-q[i]) for i in range(3))/3 for p,q in zip(a,b))
        return cells[-1]
    except Exception: return 999
seen=set(); T=int(__import__('sys').argv[1]) if len(__import__('sys').argv)>1 else 24
for k,v in bands.items():
    if len(v)<2 or len(v)>300: continue
    for i in range(len(v)):
        for j in range(i+1,len(v)):
            x,y=v[i],v[j]
            if (x,y) in seen: continue
            seen.add((x,y))
            if f(x)==f(y): continue
            rx,ry=A[x],A[y]
            if rx['kind']!=ry['kind']: continue
            d=bin(H[x][0]^H[y][0]).count('1')+bin(H[x][1]^H[y][1]).count('1')
            if d>T: continue
            a1,a2=ar(rx),ar(ry)
            if not a1 or not a2: continue
            if abs(a1-a2)/max(a1,a2)>0.02 and abs(a1-1/a2)/max(a1,1/a2)>0.02: continue
            if rx['kind']=='1' and abs(float(rx['duration'] or 0)-float(ry['duration'] or 0))>1: continue
            samecreated=abs(float(rx['created'] or 0)-float(ry['created'] or 0))<2
            sameres=px(rx)==px(ry)
            if sameres: why['skip_same_res']+=1; continue
            if not sameres and d>28: why['skip_far']+=1; continue
            if rx['kind']=='1' and d>8: why['skip_vid']+=1; continue
            if not sameres and px(rx)>=6e6 and px(ry)>=6e6 and not samecreated: why['skip_two_cameras']+=1; continue
            if max(a1,1/a1)>2.5: why['skip_strip']+=1; continue
            if colordiff(x,y)>40: why['skip_colour']+=1; continue
            if flat(x) or flat(y): why['skip_flat']+=1; continue
            un(x,y); why["visual"]+=1; E.append((d,x,y))
ALB={k:int(v) for k,v in csv.reader(open('albums.csv'))}
G=collections.defaultdict(list)
for u in A: G[f(u)].append(u)
G=[v for v in G.values() if len(v)>1]
out=[]
for v in G:
    rs=sorted((A[u] for u in v),key=lambda r:(-px(r),-ALB.get(r['pk'],0),-int(r['size'] or 0),-int(r['adj'] or 0),-int(r['fav'] or 0),int(r['hidden'] or 0),float(r['added'] or 0)))
    k=rs[0]; keepu=[k['uuid']]
    for r in rs[1:]:
        u=r['uuid']
        if r['stablehash'] and r['stablehash']==k['stablehash']: keepu.append(u); continue
        if u in H and k['uuid'] in H:
            dd=bin(H[u][0]^H[k['uuid']][0]).count('1')+bin(H[u][1]^H[k['uuid']][1]).count('1')
            if dd<=28 and px(r)<px(k) and colordiff(u,k['uuid'])<=40: keepu.append(u); continue
        why['dropped_not_direct']+=1
    if len(keepu)>1: out.append(keepu)
json.dump(out,open('groups.json','w'))
print(why,'groups',len(out),'to remove',sum(len(v)-1 for v in out))
json.dump(E,open("edges.json","w"))
