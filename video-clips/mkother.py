import subprocess,os,json,time,sys,datetime,glob
W=os.path.dirname(os.path.abspath(__file__));B=os.path.dirname(W);V=os.path.join(B,'Blog videos')
F='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
rows=json.load(open(os.path.join(W,'others.json')))
t0=time.time();MAX=59.0
OVR=json.load(open(os.path.join(W,'others_override.json')))
FORCE=set(sys.argv[1:])
meta=json.load(open(os.path.join(W,'others_meta.json'))) if os.path.exists(os.path.join(W,'others_meta.json')) else {}
for n,city,dur,cd,f in rows:
    if time.time()-t0>130: print('PAUSE',flush=True); break
    out=os.path.join(W,'clips2',n+'.mp4')
    if FORCE and n not in FORCE: continue
    if not FORCE and (glob.glob(os.path.join(W,'clips2','*-'+n+'.mp4')) or os.path.exists(os.path.join(W,'clips2','_not_used_faces',n+'.mp4'))): continue
    if (os.path.exists(out) and n not in FORCE) or meta.get(n,{}).get('skip') or (meta.get(n,{}).get('unreadable') and not os.environ.get('RETRY')): continue
    src=os.path.join(V,f)
    j=None
    for _ in range(2):
        o=subprocess.run(['ffprobe','-v','error','-show_entries','format=duration:format_tags:stream=codec_type','-of','json',src],capture_output=True,text=True).stdout
        if o.strip(): j=json.loads(o);break
        time.sleep(2)
    if not j: meta[n]={'unreadable':1}; print('UNREADABLE',n,flush=True); continue
    d=float(j['format']['duration']);tg=j['format'].get('tags',{});cd=tg.get('com.apple.quicktime.creationdate','')
    if d<3: meta[n]={'skip':'short'}; print('SKIPSHORT',n,flush=True); continue
    try:
        dt=datetime.datetime.fromisoformat(cd); lab=dt.strftime('%-I:%M')+dt.strftime('%p').lower()+' '+dt.strftime('%A')+', '+city
    except Exception: dt=None; lab=city
    o_=OVR.get(n,{})
    if 'label' in o_: lab=o_['label']
    has_a=any(s['codec_type']=='audio' for s in j['streams'])
    L=min(MAX,d);ss=max(0,d/2-L/2) if d>MAX else 0
    if 'end' in o_: ss=0;L=min(o_['end'],d)
    vk=int(min(3500,(9.0*8*1000/L)-140))
    fs=min(44,int(1000/(0.62*len(lab))))
    tf=os.path.join(W,'clips2',n+'.txt');open(tf,'w',encoding='utf-8').write(lab)
    vf=("[0:v]split[s1][s2];[s1]scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,boxblur=25:2,eq=brightness=-0.15[bg];"
        "[s2]scale=1080:1920:force_original_aspect_ratio=decrease[fg];[bg][fg]overlay=(W-w)/2:(H-h)/2,fps=30,format=yuv420p,"
        "drawtext=fontfile=%s:textfile='%s':fontcolor=white:fontsize=%d:box=1:boxcolor=black@0.45:boxborderw=18:x=(w-tw)/2:y=260,"
        "fade=t=in:st=0:d=0.3,fade=t=out:st=%.2f:d=0.4[v]")%(F,tf.replace("'","\\'").replace(':','\\:'),fs,L-0.4)
    cmd=['ffmpeg','-y','-v','error','-ss','%.2f'%ss,'-t','%.2f'%L,'-i',src]
    if has_a: af='[0:a]aresample=48000,aformat=channel_layouts=stereo,afade=t=in:st=0:d=0.3,afade=t=out:st=%.2f:d=0.5[a]'%(L-0.5)
    else: cmd+=['-f','lavfi','-t','%.2f'%L,'-i','anullsrc=r=48000:cl=stereo'];af='[1:a]anull[a]'
    cmd+=['-filter_complex',vf+';'+af,'-map','[v]','-map','[a]','-c:v','libx264','-preset','veryfast','-b:v','%dk'%vk,'-maxrate','%dk'%int(vk*1.3),'-bufsize','%dk'%(vk*2),'-c:a','aac','-b:a','128k','-movflags','+faststart','-shortest',out+'.tmp.mp4']
    r=subprocess.run(cmd,capture_output=True,text=True)
    if r.returncode: print('ERR',n,r.stderr[-200:],flush=True); continue
    os.rename(out+'.tmp.mp4',out); meta[n]={'label':lab,'city':city,'dt':cd,'len':round(L,1),'ss':round(ss,1)}; print('ok',n,lab,round(L,1),flush=True)
    json.dump(meta,open(os.path.join(W,'others_meta.json'),'w'))
json.dump(meta,open(os.path.join(W,'others_meta.json'),'w'))
print('END',flush=True)
