import subprocess,os,json,time,sys,glob
W=os.path.dirname(os.path.abspath(__file__));B=os.path.dirname(W);V=os.path.join(B,'Blog videos')
F='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
t0=time.time()
rows=[l.rstrip('\n').split('\t') for l in open(os.path.join(W,'manifest.tsv'),encoding='utf-8') if l.strip()]
for i,(n,lab) in enumerate(rows):
    out=os.path.join(W,'seg','%02d.mp4'%i)
    if os.path.exists(out): continue
    if time.time()-t0>140: print('PAUSE',i); sys.exit(0)
    pr=None
    for src in glob.glob(os.path.join(V,'blog',n+'.mp4'))+glob.glob(os.path.join(V,'blog2',n+'.mp4'))+glob.glob(os.path.join(V,'*',n+'.mov')):
        for _ in range(2):
            j=json.loads(subprocess.run(['ffprobe','-v','error','-show_entries','format=duration:stream=codec_type','-of','json',src],capture_output=True,text=True).stdout or '{}')
            if 'format' in j: pr=j;break
            time.sleep(1)
        if pr: break
    if not pr: print('SKIP',n); continue
    dur=float(pr['format']['duration']);has_a=any(s['codec_type']=='audio' for s in pr['streams'])
    L=min(4.5,dur);ss=max(0,dur/2-L/2)
    tf=os.path.join(W,'seg','%02d.txt'%i);open(tf,'w',encoding='utf-8').write(lab)
    vf=("[0:v]scale=1280:720:force_original_aspect_ratio=increase,crop=1280:720,boxblur=20:2,eq=brightness=-0.12[bg];"
        "[0:v]scale=1280:720:force_original_aspect_ratio=decrease[fg];[bg][fg]overlay=(W-w)/2:(H-h)/2,fps=30,format=yuv420p,"
        "drawtext=fontfile=%s:textfile='%s':fontcolor=white:fontsize=30:box=1:boxcolor=black@0.45:boxborderw=12:x=40:y=h-80,"
        "fade=t=in:st=0:d=0.3,fade=t=out:st=%.2f:d=0.3[v]")%(F,tf.replace("'","\\'").replace(':','\\:'),L-0.3)
    cmd=['ffmpeg','-y','-v','error','-ss','%.2f'%ss,'-t','%.2f'%L,'-i',src]
    if has_a: af='[0:a]volume=0.6,aresample=48000,aformat=channel_layouts=stereo,afade=t=in:st=0:d=0.3,afade=t=out:st=%.2f:d=0.4[a]'%(L-0.4)
    else:
        cmd+=['-f','lavfi','-t','%.2f'%L,'-i','anullsrc=r=48000:cl=stereo'];af='[1:a]anull[a]'
    cmd+=['-filter_complex',vf+';'+af,'-map','[v]','-map','[a]','-c:v','libx264','-preset','veryfast','-crf','21','-c:a','aac','-b:a','160k','-shortest',out+'.tmp.mp4']
    r=subprocess.run(cmd,capture_output=True,text=True)
    if r.returncode: print('ERR',n,r.stderr[-400:]); sys.exit(1)
    os.rename(out+'.tmp.mp4',out); print('ok',i,n)
print('DONE')
