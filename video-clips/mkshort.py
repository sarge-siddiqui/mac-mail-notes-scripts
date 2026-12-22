import subprocess,os,json,time,sys,glob
W=os.path.dirname(os.path.abspath(__file__));B=os.path.dirname(W);V=os.path.join(B,'Blog videos')
F='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
rows=[l.rstrip('\n').split('\t') for l in open(os.path.join(B,'YouTube film','manifest.tsv'),encoding='utf-8') if l.strip()]
MAX=59.0
OV={}   # per-clip trims, e.g. {'IMG_0001':(0,4.6)}
ROT={}  # per-clip rotation, e.g. {'IMG_0002':'transpose=2,'}
FORCE=set(sys.argv[1:])
k=0
t0=time.time()
for n,lab in rows:
    k+=1
    out=os.path.join(W,'clips','%02d-%s.mp4'%(k,n))
    if n not in FORCE and glob.glob(os.path.join(W,'clips','*-%s.mp4'%n)): continue
    if FORCE and n not in FORCE: continue
    if time.time()-t0>120: print('PAUSE',k,flush=True); sys.exit(0)
    pr=None;src=None
    for s in glob.glob(os.path.join(V,'blog',n+'.mp4'))+glob.glob(os.path.join(V,'blog2',n+'.mp4'))+glob.glob(os.path.join(V,'*',n+'.mov')):
        for _ in range(4):
            j=json.loads(subprocess.run(['ffprobe','-v','error','-show_entries','format=duration:stream=codec_type','-of','json',s],capture_output=True,text=True).stdout or '{}')
            if 'format' in j: pr=j;src=s;break
            time.sleep(2)
        if pr: break
    if not pr: print('SKIP',n,flush=True); k-=1; continue
    dur=float(pr['format']['duration']);has_a=any(x['codec_type']=='audio' for x in pr['streams'])
    L=min(MAX,dur);ss=max(0,dur/2-L/2) if dur>MAX else 0
    if n in OV:
        a,b=OV[n];b=dur if b is None else min(b,dur);ss=a;L=b-a
    fs=min(44,int(1000/(0.62*len(lab))))
    rot=ROT.get(n,'')
    vk=int(min(3500,(9.0*8*1000/L)-140))
    tf=os.path.join(W,'clips','%s.txt'%n);open(tf,'w',encoding='utf-8').write(lab)
    vf=("[0:v]"+rot+"split[s1][s2];[s1]scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,boxblur=25:2,eq=brightness=-0.15[bg];"
        "[s2]scale=1080:1920:force_original_aspect_ratio=decrease[fg];[bg][fg]overlay=(W-w)/2:(H-h)/2,fps=30,format=yuv420p,"
        "drawtext=fontfile=%s:textfile='%s':fontcolor=white:fontsize=%d:box=1:boxcolor=black@0.45:boxborderw=18:x=(w-tw)/2:y=260,"
        "fade=t=in:st=0:d=0.3,fade=t=out:st=%.2f:d=0.4[v]")%(F,tf.replace("'","\\'").replace(':','\\:'),fs,L-0.4)
    cmd=['ffmpeg','-y','-v','error','-ss','%.2f'%ss,'-t','%.2f'%L,'-i',src]
    if has_a: af='[0:a]aresample=48000,aformat=channel_layouts=stereo,afade=t=in:st=0:d=0.3,afade=t=out:st=%.2f:d=0.5[a]'%(L-0.5)
    else:
        cmd+=['-f','lavfi','-t','%.2f'%L,'-i','anullsrc=r=48000:cl=stereo'];af='[1:a]anull[a]'
    cmd+=['-filter_complex',vf+';'+af,'-map','[v]','-map','[a]','-c:v','libx264','-preset','veryfast','-b:v','%dk'%vk,'-maxrate','%dk'%int(vk*1.3),'-bufsize','%dk'%(vk*2),'-c:a','aac','-b:a','128k','-movflags','+faststart','-shortest',out+'.tmp.mp4']
    r=subprocess.run(cmd,capture_output=True,text=True)
    if r.returncode: print('ERR',n,r.stderr[-300:],flush=True); continue
    os.rename(out+'.tmp.mp4',out); print('ok',k,n,round(L,1),os.path.getsize(out)//1024,'KB',flush=True)
print('DONE',flush=True)
