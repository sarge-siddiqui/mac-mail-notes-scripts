import sqlite3,csv
c=sqlite3.connect('file:'+__import__('os').path.expanduser('~/db/Photos.sqlite')+'?mode=ro',uri=True)
cols=[r[1] for r in c.execute("pragma table_info(ZASSET)")]
fav='ZFAVORITE' if 'ZFAVORITE' in cols else '0'
adj='ZHASADJUSTMENTS' if 'ZHASADJUSTMENTS' in cols else '0'
q=f"""select a.Z_PK,a.ZUUID,a.ZKIND,a.ZKINDSUBTYPE,a.ZWIDTH,a.ZHEIGHT,b.ZORIGINALWIDTH,b.ZORIGINALHEIGHT,b.ZORIGINALFILESIZE,
a.ZDATECREATED,a.ZADDEDDATE,a.ZFILENAME,b.ZORIGINALFILENAME,b.ZORIGINALSTABLEHASH,a.ZHIDDEN,{fav},{adj},a.ZDURATION
from ZASSET a left join ZADDITIONALASSETATTRIBUTES b on b.ZASSET=a.Z_PK where a.ZTRASHEDSTATE=0"""
w=csv.writer(open('assets.csv','w',newline=''))
w.writerow('pk uuid kind subtype w h ow oh size created added filename origname stablehash hidden fav adj duration'.split())
n=0
for r in c.execute(q): w.writerow(r); n+=1
print(n)
