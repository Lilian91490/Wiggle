from pathlib import Path
import importlib.util,sys,json,math,subprocess,wave,textwrap
import numpy as np
from PIL import Image,ImageDraw
ROOT=Path(__file__).resolve().parents[2];OUT=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('old',ROOT/'marketing/chenille_video/render_chenille.py');old=importlib.util.module_from_spec(spec);spec.loader.exec_module(old)
b=old.b; ff=old.ff;WHITE=old.WHITE;LIME=old.LIME;MUTED=old.MUTED;FPS=24
SC=json.loads((OUT/'scenes.json').read_text(encoding='utf-8-sig'))
# Reuse the approved original mascot asset. No image regeneration.
def sprite(im,state,x,y,w,u=0):old.sprite(im,state,x,y,w,squish=1+.025*math.sin(u*5))
def line(d,y,text,n=42,color=WHITE):old.line(d,y,text,n,color)
def stage(d,home=True):
 color='#173A2B' if home else '#25203E'
 b.rr(d,(73,405,647,1007),color,36)
 if home:
  b.rr(d,(432,451,596,565),'#29543C',15,outline='#4D7656')
  d.line((514,451,514,565),fill='#4D7656',width=4)
  b.rr(d,(410,818,612,934),'#2D5943',20)
  b.rr(d,(430,790,592,864),'#3B6E51',20)
  d.line((450,930,450,954),fill=MUTED,width=7);d.line((575,930,575,954),fill=MUTED,width=7)
  d.ellipse((119,940,553,979),fill='#4A5A3D')
 else:
  b.rr(d,(437,453,601,566),'#373151',12)
  for r in range(4):
   for c in range(3):b.rr(d,(451+c*46,471+r*20,489+c*46,483+r*20),'#594D76',3)
def person(d,u,kind):
 x=305
 if kind=='squat':
  q=(1-math.cos(u*2.7))/2
  hip=(x-35*q,745+65*q);neck=(x-8*q,605+65*q)
  knees=[(x-65-10*q,845),(x+65+12*q,845)]
  feet=[(x-70,946),(x+70,946)]
 elif kind=='stretch':
  q=math.sin(u*1.9)*.5+.5
  hip=(x,765);neck=(x+25*q,615)
  knees=[(x-45,855),(x+45,855)];feet=[(x-65,946),(x+65,946)]
 else:
  q=math.sin(u*4.5)
  hip=(x,755);neck=(x,605)
  knees=[(x-40,852-55*max(q,0)),(x+40,852-55*max(-q,0))]
  feet=[(x-57,946-50*max(q,0)),(x+57,946-50*max(-q,0))]
 for knee,foot in zip(knees,feet):
  d.line((hip,knee,foot),fill='#7B6CF6',width=23);d.line((foot,(foot[0]+30,foot[1])),fill=WHITE,width=14)
 d.line((neck,hip),fill='#06D6A0',width=42)
 if kind=='stretch':
  d.line((neck,(neck[0]+25,neck[1]-70),(neck[0]+5,neck[1]-105)),fill='#06D6A0',width=21)
  d.line((neck,(neck[0]-65,neck[1]+48),(neck[0]-65,neck[1]+95)),fill='#06D6A0',width=21)
 elif kind=='squat':
  d.line((neck,(neck[0]+64,neck[1]+35),(neck[0]+115,neck[1]+20)),fill='#06D6A0',width=22)
 else:
  d.line((neck,(neck[0]-55,neck[1]+58-20*q)),fill='#06D6A0',width=22)
  d.line((neck,(neck[0]+55,neck[1]+58+20*q)),fill='#06D6A0',width=22)
 hx,hy=neck[0],neck[1]-64;d.ellipse((hx-35,hy-38,hx+35,hy+32),fill='#FFC7A7')
 d.arc((hx-38,hy-45,hx+34,hy),165,350,fill='#7B6CF6',width=14)
 d.ellipse((hx+13,hy-8,hx+20,hy-1),fill='#10131C')
def exercise(im,d,u,kind):
 home=kind in ['squat','stretch','march'];stage(d,home)
 if home:person(d,u,kind)
 else:
  old.office(d,u,18*max(0,math.sin(u*2.1)) if kind=='shoulders' else 0)
  if kind=='glute':
   pulse=4+5*max(0,math.sin(u*2));d.ellipse((241-pulse,721-pulse,298+pulse,780+pulse),outline=LIME,width=3)
  if kind=='calf':
   d.arc((250,892,325,953),180,330,fill=LIME,width=4)
 label={'squat':'SQUATS CONTRÔLÉS','stretch':'ÉTIREMENTS CONFORTABLES','march':'CARDIO ADAPTÉ','glute':'CONTRACTE, PUIS RELÂCHE','shoulders':'ÉPAULES : MONTE ET RELÂCHE','calf':'MOLLETS : AVEC APPUI'}[kind]
 b.pill(d,(105,365,615,416),label,LIME if home else '#B4A1FF')
 sprite(im,3 if home else 2,520,900,195,u)
 return home

def chunks(s):
 words=s.split(); count=max(1,math.ceil(len(s)/64));out=[]
 for i in range(count):
  if i==count-1:out.append(' '.join(words));break
  target=len(' '.join(words))/(count-i);part=[]
  while words and (not part or len(' '.join(part))+len(words[0])+1<=target):part.append(words.pop(0))
  out.append(' '.join(part))
 return out

def frame(t):
 idx=next((i for i,s in enumerate(SC) if t<s['end']),len(SC)-1);s=SC[idx];u=t-s['start'];duration=s['end']-s['start']
 im=b.BASE.copy();d=ImageDraw.Draw(im)
 home=idx==4 or idx==6 and int(u/.85)%2==1
 d.ellipse((490,80,820,420),fill='#1D3828' if home else '#2C2248')
 sprite(im,1,73,103,88,u);b.txt(d,(131,105),'Wiggle',32,WHITE,'lm')
 b.txt(d,(652,105),'BOUGE À TON RYTHME',18,MUTED,'rm')
 for j,tx in enumerate(s['title']):line(d,182+j*68+int(14*(1-b.ease(u/.2))),tx,50,LIME if j==1 else WHITE)
 if idx==0:
  stage(d,False);old.office(d,u);sprite(im,0,510,583,135,u)
  for i in range(3):b.pill(d,(110+i*170,365,264+i*170,410),f'{9+i+int(u*2)}:00','#B4A1FF')
  line(d,1022,'TA CHAISE FAIT DES HEURES SUP’.',23,LIME)
 elif idx==1:
  b.rr(d,(80,420,353,987),'#2B2148',30);b.rr(d,(367,420,640,987),'#173A2B',30)
  b.txt(d,(216,462),'BUREAU',28,'#B4A1FF','ma');b.txt(d,(504,462),'MAISON',28,LIME,'ma')
  d.line((130,730,300,730),fill='#B4A1FF',width=8);b.rr(d,(173,630,271,715),'#494062',12)
  b.rr(d,(407,704,589,809),'#366B4F',20)
  sprite(im,1,190+340*b.ease(u/1.2),625,190+150*b.ease(u/.5),u)
  line(d,922,'À TOI DE CHOISIR.',25)
 elif idx==2:exercise(im,d,u,'glute')
 elif idx==3:
  exercise(im,d,u,'shoulders')
  # Mascot playfully hides behind a mug at the end of the cut.
  b.rr(d,(485,886,563,975),'#D6E9D6',14);d.arc((545,900,590,956),-90,90,fill='#D6E9D6',width=9)
 elif idx==4:
  kind=['squat','stretch','march'][min(2,int(u/1.67))];exercise(im,d,u,kind)
 elif idx==5:
  line(d,352,'50+',88,LIME)
  titles=['Marche dans le couloir','Mobilité des épaules','Demi-squats avec appui','Contractions des fessiers','Marche sur place','Mobilité des chevilles','Étirements']
  shift=(u*170)%90 if u<2.6 else 0
  for j in range(5):
   y=488+j*90-shift
   if y<445:continue
   b.rr(d,(112,y,608,y+72),'#27243D',16,outline='#4A4268')
   b.txt(d,(137,y+24),titles[(j+int(u*1.8))%len(titles)] if u<2.6 else titles[j],25)
  sprite(im,1 if int(u*2)%2 else 3,520,953+math.sin(u*5)*8,180,u)
 elif idx==6:
  seq=['shoulders','squat','calf','march','glute','stretch'];kind=seq[min(5,int(u/.85))];exercise(im,d,u,kind)
  line(d,1018,'BUREAU  ↔  MAISON',24,LIME)
 elif idx==7:
  b.rr(d,(127,377,593,998),'#080A12',32,outline='#5C5579')
  b.rr(d,(143,393,577,982),'#1C1C38',24)
  line(d,429,'Séance complète réalisée',24)
  line(d,495,'+10 XP',64,LIME)
  for j,(title,small) in enumerate([('Défi du jour','1 / 2 mouvements'),('Série en cours','3 jours actifs')]):
   y=623+j*112;b.rr(d,(178,y,542,y+91),'#302B4C',16);line(d,y+13,title,25);line(d,y+49,small,23,MUTED)
  sprite(im,3,496,919+math.sin(u*6)*7,240,u)
  for j in range(18):
   x=100+j*29;y=402+(j*47+u*50)%490;b.rr(d,(x,y,x+5,y+10),[LIME,'#FF6B35','#B4A1FF'][j%3],2)
  line(d,1020,'Interface illustrée · récompense d’une séance complète',18,MUTED)
 else:
  if u<.65:sprite(im,3,360,665,440,u)
  else:im.paste(old.logo.resize((450,450),Image.Resampling.LANCZOS),(135,402))
  b.pill(d,(128,897,592,967),'TÉLÉCHARGE WIGGLE',LIME)
  line(d,1002,'Ton prochain mouvement commence ici.',25)
 # Burned-in narration chunks, max two short lines.
 cs=chunks(s['voice']);sub=cs[min(len(cs)-1,int(u/duration*len(cs)))];ls=textwrap.wrap(sub,width=40)
 if idx==8:ls=['Bureau ou maison : télécharge Wiggle.','Ta première pause t’attend.']
 for j,tx in enumerate(ls[:2]):line(d,1081+j*35,tx,25)
 if idx in [2,3,4,6]:line(d,1170,'Extraits abrégés · À ton rythme · Arrête si douleur',17,MUTED)
 # Gentle punch-in on the artwork only; keep titles and captions readable.
 if idx in [1,4,6,7]:
  region=im.crop((70,420,650,1008));phase=u%(.85 if idx==6 else 1.67)
  z=1+.035*math.exp(-phase*7);rw,rh=region.size
  region=region.resize((int(rw*z),int(rh*z)),Image.Resampling.LANCZOS)
  dx=(region.width-rw)//2;dy=(region.height-rh)//2
  im.paste(region.crop((dx,dy,dx+rw,dy+rh)),(70,420))
 for j in range(9):b.rr(d,(189+j*39,1220,217+j*39,1224),LIME if j<=idx else '#3E3A50',2)
 return im.resize((1080,1920),Image.Resampling.LANCZOS)

def audio(version):
 rate=48000;total=40;mix=np.zeros(rate*total,dtype=np.float32);checks=[]
 # Original low-volume rhythmic bed, ducked during voice by design.
 tt=np.arange(rate*total)/rate
 beat=60/112
 rng=np.random.default_rng(42)
 for n,start in enumerate(np.arange(0,total,beat)):
  pos=int(start*rate);length=min(int(.22*rate),len(mix)-pos);x=np.arange(length)/rate
  kick=.026*np.sin(2*np.pi*(65*x-75*x*x))*np.exp(-x*22)
  mix[pos:pos+length]+=kick
  if n%2:
   length=min(int(.07*rate),len(mix)-pos);x=np.arange(length)/rate
   mix[pos:pos+length]+=.009*rng.normal(size=length)*np.exp(-x*65)
 for i,s in enumerate(SC):
  path=OUT/('voice_linkedin.wav' if version=='linkedin' and i==8 else f'voice_{i}.wav')
  with wave.open(str(path)) as w:dur=w.getnframes()/w.getframerate()
  room=s['end']-s['start']-.20; speed=max(1,dur/room)
  raw=subprocess.check_output([ff,'-v','error','-i',str(path),'-af',f'atempo={speed:.5f}', '-f','f32le','-ar',str(rate),'-ac','1','-'])
  samples=np.frombuffer(raw,dtype=np.float32);pos=int((s['start']+.08)*rate)
  mix[pos:pos+len(samples)]+=samples[:len(mix)-pos]*.93
  checks.append({'scene':i,'original_seconds':dur,'speed':speed})
 cues=[(3,720),(6,490),(10,830),(13,610),(14.67,720),(16.34,830),(18,1040),(23,610),(23.85,720),(24.7,830),(25.55,610),(26.4,720),(27.25,830),(28,660),(28.15,830),(28.30,990),(34,660)]
 for time,freq in cues:
  n=int(.11*rate);x=np.arange(n)/rate;cue=.05*np.sin(2*np.pi*freq*x)*np.exp(-x*36);pos=int(time*rate);mix[pos:pos+n]+=cue
 mix=np.clip(mix,-.98,.98)
 with wave.open(str(OUT/f'audio_{version}.wav'),'wb') as w:w.setnchannels(1);w.setsampwidth(2);w.setframerate(rate);w.writeframes((mix*32767).astype('<i2').tobytes())
 return checks

def stamp(t):
 ms=round(t*1000);return f'{ms//3600000:02}:{ms//60000%60:02}:{ms//1000%60:02},{ms%1000:03}'
if __name__=='__main__':
 thumbs=Image.new('RGB',(810,1440))
 for i,s in enumerate(SC):thumbs.paste(frame((s['start']+s['end'])/2).resize((270,480)),((i%3)*270,(i//3)*480))
 thumbs.save(OUT/'storyboard.jpg',quality=95);frame(4.5).save(OUT/'couverture.jpg',quality=95)
 checks=audio('social');audio('linkedin');(OUT/'audio_checks.json').write_text(json.dumps(checks,indent=2))
 print('Storyboard and voice ready',flush=True)
 p=subprocess.Popen([ff,'-y','-v','error','-f','rawvideo','-pix_fmt','rgb24','-s','1080x1920','-r',str(FPS),'-i','-','-an','-c:v','libx264','-preset','fast','-crf','20','-pix_fmt','yuv420p','-movflags','+faststart',str(OUT/'picture.mp4')],stdin=subprocess.PIPE)
 for n in range(40*FPS):
  p.stdin.write(frame(n/FPS).tobytes())
  if n%240==0:print(f'Render {n/FPS:.0f}/40s',flush=True)
 p.stdin.close()
 if p.wait():raise RuntimeError('Encoding failed')
 for version in ['social','linkedin']:
  out=OUT/f'Wiggle_bureau_maison_40s_{version}.mp4'
  subprocess.run([ff,'-y','-v','error','-i',str(OUT/'picture.mp4'),'-i',str(OUT/f'audio_{version}.wav'),'-c:v','copy','-c:a','aac','-b:a','160k','-t','40','-movflags','+faststart',str(out)],check=True)
  subs=[]
  for s in SC:
   words=s['voice'].replace('dans la bio','dans la publication') if version=='linkedin' else s['voice'];cs=chunks(words)
   for j,c in enumerate(cs):
    start=s['start']+(s['end']-s['start'])*j/len(cs);end=s['start']+(s['end']-s['start'])*(j+1)/len(cs)
    subs.append(f'{len(subs)+1}\n{stamp(start)} --> {stamp(end)}\n'+ '\n'.join(textwrap.wrap(c,40))+'\n')
  (OUT/f'sous_titres_{version}.srt').write_text('\n'.join(subs),encoding='utf-8')
  print(out,flush=True)
