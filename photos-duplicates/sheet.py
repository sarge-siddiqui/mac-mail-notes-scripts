import json,random,os,csv
from PIL import Image,ImageDraw
from hash import find
A={r['uuid']:r for r in csv.DictReader(open('assets.csv'))}
E=json.load(open('edges.json')); random.seed(1)
for lo,hi in [(0,12),(13,24),(25,32),(33,40)]:
    s=[e for e in E if lo<=e[0]<=hi]; s=random.sample(s,min(12,len(s)))
    W=Image.new('RGB',(4*260,3*150),'white'); d=ImageDraw.Draw(W)
    for i,(dd,x,y) in enumerate(s):
        ox,oy=(i%4)*260,(i//4)*150
        for k,u in enumerate((x,y)):
            try:
                im=Image.open(find(u)).convert('RGB'); im.thumbnail((125,120)); W.paste(im,(ox+k*128,oy))
            except: pass
            r=A[u]; d.text((ox+k*128,oy+122),f"{r['w']}x{r['h']} {int(r['size'] or 0)//1024}K",fill='black')
        d.text((ox,oy+136),f"d={dd}",fill='red')
    W.save(f'sheet_{lo}_{hi}.jpg',quality=80)
    print(lo,hi,len([e for e in E if lo<=e[0]<=hi]))
