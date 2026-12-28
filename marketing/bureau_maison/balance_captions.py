from pathlib import Path
import importlib.util,subprocess,cv2,numpy as np,textwrap
from PIL import Image,ImageDraw
root=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('r',root/'render_video.py');r=importlib.util.module_from_spec(spec);spec.loader.exec_module(r)
# Rebalance captions so no final word is left alone for half a scene.
c=cv2.VideoCapture(str(root/'picture.mp4'))
p=subprocess.Popen([r.ff,'-y','-v','error','-f','rawvideo','-pix_fmt','bgr24','-s','1080x1920','-r','24','-i','-','-an','-c:v','libx264','-preset','fast','-crf','20','-pix_fmt','yuv420p','-movflags','+faststart',str(root/'picture_balanced.mp4')],stdin=subprocess.PIPE)
cache={};n=0
while True:
 ok,f=c.read()
 if not ok:break
 t=n/24;idx=next((i for i,s in enumerate(r.SC) if t<s['end']),8);s=r.SC[idx];u=t-s['start'];cs=r.chunks(s['voice']);k=min(len(cs)-1,int(u/(s['end']-s['start'])*len(cs)))
 key=(idx,k)
 if key not in cache:
  im=r.b.BASE.crop((0,1070,720,1156));d=ImageDraw.Draw(im);ls=textwrap.wrap(cs[k],40)
  if idx==8:ls=['Bureau ou maison : télécharge Wiggle.','Ta première pause t’attend.']
  for j,tx in enumerate(ls[:2]):r.line(d,11+j*35,tx,25)
  cache[key]=cv2.cvtColor(np.array(im.resize((1080,129),Image.Resampling.LANCZOS)),cv2.COLOR_RGB2BGR)
 f[1605:1734,:,:]=cache[key]
 p.stdin.write(f.tobytes());n+=1
p.stdin.close();c.release()
assert p.wait()==0
for v in ['social','linkedin']:
 subprocess.run([r.ff,'-y','-v','error','-i',str(root/'picture_balanced.mp4'),'-i',str(root/f'audio_{v}.wav'),'-c:v','copy','-c:a','aac','-b:a','160k','-t','40','-movflags','+faststart',str(root/f'Wiggle_bureau_maison_40s_{v}.mp4')],check=True)
 subs=[]
 for s in r.SC:
  words=s['voice'].replace('dans la bio','dans la publication') if v=='linkedin' else s['voice'];cs=r.chunks(words)
  for j,tx in enumerate(cs):
   a=s['start']+(s['end']-s['start'])*j/len(cs);b=s['start']+(s['end']-s['start'])*(j+1)/len(cs)
   subs.append(f'{len(subs)+1}\n{r.stamp(a)} --> {r.stamp(b)}\n'+ '\n'.join(textwrap.wrap(tx,40))+'\n')
 (root/f'sous_titres_{v}.srt').write_text('\n'.join(subs),encoding='utf-8')
thumbs=Image.new('RGB',(810,1440))
for i,s in enumerate(r.SC):thumbs.paste(r.frame((s['start']+s['end'])/2).resize((270,480)),((i%3)*270,(i//3)*480))
thumbs.save(root/'storyboard.jpg',quality=95)
print('Caption pass finished',flush=True)
