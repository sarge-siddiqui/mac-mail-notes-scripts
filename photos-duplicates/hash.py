import csv,os,sys
from multiprocessing import Pool
from PIL import Image
L=os.path.expanduser('~/Pictures/Photos Library.photoslibrary/resources/derivatives')
def find(u):
    c=u[0]
    for p in (f'{L}/masters/{c}/{u}_4_5005_c.jpeg',f'{L}/{c}/{u}_1_105_c.jpeg',f'{L}/{c}/{u}_1_102_o.jpeg'):
        if os.path.exists(p): return p
def h(u):
    p=find(u)
    if not p: return (u,'','')
    try:
        im=Image.open(p); im.draft('L',(64,64)); im=im.convert('L')
        a=im.resize((17,16),Image.LANCZOS).load()
        bits=0
        for y in range(16):
            for x in range(16): bits=(bits<<1)|(a[x,y]>a[x+1,y])
        b=im.resize((16,17),Image.LANCZOS).load()
        v=0
        for y in range(16):
            for x in range(16): v=(v<<1)|(b[x,y]>b[x,y+1])
        return (u,'%064x'%bits,'%064x'%v)
    except Exception as e: return (u,'','ERR')
if __name__=='__main__':
    us=[r['uuid'] for r in csv.DictReader(open('assets.csv'))]
    done=set()
    if os.path.exists('hashes.csv'): done={l.split(',')[0] for l in open('hashes.csv')}
    us=[u for u in us if u not in done]
    with open('hashes.csv','a') as f, Pool(4) as p:
        for i,r in enumerate(p.imap_unordered(h,us,chunksize=200)):
            f.write(','.join(r)+'\n')
            if i%5000==0: f.flush(); print(i,flush=True)
    print('DONE',flush=True)
