import subprocess,glob,os,json,time,sys
from PIL import Image,ImageDraw
fs=sorted(f for f in glob.glob('clips/*.mp4') if 'tmp' not in f)
t0=time.time()
for f in fs:
    o='check/'+os.path.basename(f)[:-4]+'.png'
    if os.path.exists(o): continue
    if time.time()-t0>140: print('PAUSE');sys.exit()
    d=float(json.loads(subprocess.run(['ffprobe','-v','error','-show_entries','format=duration','-of','json',f],capture_output=True,text=True).stdout)['format']['duration'])
    n=20; r=n/d
    subprocess.run(['ffmpeg','-y','-v','error','-i',f,'-vf','fps=%f,scale=160:284,tile=10x2'%r,'-frames:v','1',o])
print('sheets done')
ps=sorted(glob.glob('check/[0-9]*.png'))
for i in range(0,len(ps),4):
    ims=[Image.open(p) for p in ps[i:i+4]]
    H=sum(im.height+30 for im in ims); C=Image.new('RGB',(1600,H),'white'); y=0; dr=ImageDraw.Draw(C)
    for p,im in zip(ps[i:i+4],ims):
        dr.text((5,y+8),os.path.basename(p),fill='black'); C.paste(im,(0,y+30)); y+=im.height+30
    C.save('check/page%02d.jpg'%(i//4+1),quality=80)
print('pages',len(range(0,len(ps),4)))
