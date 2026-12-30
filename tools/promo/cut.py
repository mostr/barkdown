# cut.py <take> [ffmpeg options]: writes out/<take>.mp4 in $PROMO_DIR
import json,subprocess,sys,re
import os
os.chdir(os.environ.get('PROMO_DIR','/private/tmp/barkdown-promo'))
take,out=f'out/{sys.argv[1]}',f'out/{sys.argv[1]}.mp4'
caps=json.load(open(f'{take}/caps.json')); dur=float(subprocess.check_output(['ffprobe','-v','error','-show_entries','format=duration','-of','csv=p=0',f'{take}/raw.mov']))
start=caps[0]['at']-0.7
# when the theme turns light: first frame whose page is bright
p=subprocess.run(['ffmpeg','-v','error','-ss',str([c['at'] for c in caps if c['id']=='looks'][0]),'-t','2','-i',f'{take}/raw.mov','-vf','fps=60,crop=300:150:1100:850,signalstats,metadata=print:key=lavfi.signalstats.YAVG:file=-','-f','null','-'],capture_output=True,text=True).stdout
base=[c['at'] for c in caps if c['id']=='looks'][0]
ys=[float(x) for x in re.findall(r'YAVG=([\d.]+)',p)]; light=base+next(i for i,y in enumerate(ys) if y>120)/60-start
print('light at',light,'body',dur-start)
hot=json.load(open('cap/hot.json')); lines=[]; prev=None
for t,x,y,k in json.load(open(f'{take}/trail.json')):
    t-=start; v=(round(x),round(y),k)
    if t<0 or v==prev: continue
    prev=v; k=int(k)
    pos=[(x-hot[0][0],y-hot[0][1]) if k==0 else (-200,-200),(x-hot[1][0],y-hot[1][1]) if k==1 else (-200,-200)]
    lines.append(f"{t:.4f} "+", ".join(f"overlay@{n} {a} {b:.0f}" for n,p in zip(('arrow','beam'),pos) for a,b in zip('xy',p))+";")
open('cap/trail.cmd','w').write("\n".join(lines))
INTRO,OUTRO,X=2.6,3.4,0.5
body=dur-start
inp=['-ss',str(start),'-i',f'{take}/raw.mov','-i','cap/buttons-dark.png','-i','cap/buttons-light.png','-loop','1','-t',str(INTRO),'-r','60','-i','cap/intro.png','-loop','1','-t',str(OUTRO),'-r','60','-i','cap/outro.png','-loop','1','-r','60','-i','cap/arrow.png','-loop','1','-r','60','-i','cap/beam.png']
f=[f"[0:v]fps=60,setpts=PTS-STARTPTS[r]",f"[r][1:v]overlay=3:7:enable='lt(t,{light:.3f})'[r1]",f"[r1][2:v]overlay=3:7:enable='gte(t,{light:.3f})'[r2]","[r2]null[p0];[p0][5:v]overlay@arrow=x=-200:y=-200:eval=frame[p1];[p1][6:v]overlay@beam=x=-200:y=-200:eval=frame,sendcmd=f=cap/trail.cmd,pad=2560:1440:320:52:color=0x0E0E10,setsar=1[v0]"]
n=7
for i,c in enumerate(caps):
    a=c['at']-start; b=(caps[i+1]['at']-start) if i+1<len(caps) else body
    L=b-a
    inp+=['-loop','1','-t',f'{L:.3f}','-r','60','-i',f"cap/{c['id']}.png"]
    f.append(f"[{n}:v]format=rgba,fade=in:st=0:d=0.25:alpha=1,fade=out:st={L-0.22:.3f}:d=0.22:alpha=1,setpts=PTS+{a:.3f}/TB[c{i}]")
    f.append(f"[v{i}][c{i}]overlay=0:1262:eof_action=pass[v{i+1}]"); n+=1
k=len(caps)
f+=[f"[v{k}]trim=0:{body:.3f},setpts=PTS-STARTPTS,format=yuv420p,settb=1/60[b]","[3:v]format=yuv420p,setsar=1,settb=1/60[i]","[4:v]format=yuv420p,setsar=1,settb=1/60[o]",f"[i][b]xfade=transition=fade:duration={X}:offset={INTRO-X}[x]",f"[x][o]xfade=transition=fade:duration={X}:offset={INTRO-X+body-X:.3f},fade=out:st={INTRO+body+OUTRO-2*X-0.5:.3f}:d=0.5[z]"]
q=sys.argv[2:] or ['-preset','medium','-crf','17']
subprocess.check_call(['ffmpeg','-v','error','-y',*inp,'-filter_complex',';'.join(f),'-map','[z]','-r','60','-c:v','libx264',*q,'-pix_fmt','yuv420p','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-movflags','+faststart',out])
