from pathlib import Path
import sys,json,math,subprocess,wave,importlib.util
import numpy as np
from PIL import Image,ImageDraw,ImageFont
ROOT=Path(__file__).resolve().parents[2]; OUT=Path(__file__).resolve().parent
sys.path.insert(0,str(ROOT/'tools/video_deps'))
import imageio_ffmpeg
ff=imageio_ffmpeg.get_ffmpeg_exe()
spec=importlib.util.spec_from_file_location('base',ROOT/'marketing/videos/render_videos.py');b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)
SC=json.loads((OUT/'scenes.json').read_text(encoding='utf-8-sig'))
LIME='#C8FF45';DARK='#0C1510';MUTED='#B5C3B3';WHITE='#F5F5FA'
sheet=Image.open(OUT/'chenille_states.png').convert('RGBA')
sprites=[]
for row in range(2):
 for col in range(2):
  cell=sheet.crop((col*sheet.width//2,row*sheet.height//2,(col+1)*sheet.width//2,(row+1)*sheet.height//2))
  sprites.append(cell.crop(cell.getbbox()))
logo=Image.open(ROOT/'assets/icon/logo.png').convert('RGB')
def sprite(im,state,x,y,width,t=0,squish=1):
 sp=sprites[state];h=int(width*sp.height/sp.width*squish)
 im.paste(sp.resize((int(width),h),Image.Resampling.LANCZOS),(int(x-width/2),int(y-h/2)),sp.resize((int(width),h),Image.Resampling.LANCZOS))
def line(d,y,s,n=40,color=WHITE):
 while d.textlength(s,font=b.font(n))>610:n-=1
 b.center(d,y,s,n,color)
def office(d,t,shoulder=0):
 # Perspective-free instructional illustration, seated with feet grounded.
 b.rr(d,(95,737,620,759),'#6555A4',10)
 d.line((125,758,125,940),fill='#77778C',width=10);d.line((590,758,590,940),fill='#77778C',width=10)
 b.rr(d,(412,617,559,722),'#30314A',12,outline='#9994B8');d.line((392,730,575,730),fill=WHITE,width=7)
 b.rr(d,(187,750,308,780),'#FF6B35',15)
 d.line((210,780,210,932),fill='#FF6B35',width=9)
 d.ellipse((228,515,302,589),fill='#FFC7A7')
 d.arc((227,506,301,549),160,350,fill='#7B6CF6',width=15)
 d.ellipse((280,549,288,557),fill=DARK)
 sy=615-shoulder
 d.line((260,606,273,739),fill='#06D6A0',width=38)
 d.line((261,sy,317,690,388,710),fill='#06D6A0',width=21)
 d.line((271,742,345,804,344,926,391,926),fill='#7B6CF6',width=23)
 d.line((260,746,281,817,280,932,323,932),fill='#5E50B3',width=21)
 d.line((175,946,440,946),fill='#5A665C',width=2)
def bubble(d,text):
 b.rr(d,(105,380,615,440),LIME,22);b.txt(d,(360,410),text,26,DARK,'mm')
def frame(t):
 idx=next((i for i,s in enumerate(SC) if t<s['end']),7);s=SC[idx];u=t-s['start']
 im=b.BASE.copy();d=ImageDraw.Draw(im)
 d.ellipse((470,80,840,460),fill='#1E3121');d.ellipse((-170,900,180,1250),fill='#172C29')
 sprite(im,1,74,108,90);b.txt(d,(130,105),'Wiggle',32,WHITE,'lm');b.txt(d,(655,105),'BOUGE À TON RYTHME',18,MUTED,'rm')
 for i,text in enumerate(s['title']):line(d,185+i*68+int(20*(1-b.ease(u/.35))),text,52,LIME if i else WHITE)
 if idx==0:
  office(d,u);sprite(im,0,500,580,135,squish=1+.025*math.sin(u*3))
  for i in range(3):b.pill(d,(120+i*170,375,275+i*170,425),f'{9+int(u)*2+i}:00','#7B6CF6')
  line(d,1000,'TA CHAISE FAIT DES HEURES SUP’.',26,LIME)
 elif idx==1:
  office(d,u)
  b.rr(d,(94,375,626,495),'#22283A',22)
  line(d,393,'Risques cardiovasculaires',28);line(d,438,'Diabète de type 2',28,LIME)
  sprite(im,0,520,585,140,squish=1+.025*math.sin(u*3))
  line(d,985,'Plus de temps sédentaire, plus de risques associés.',21)
  line(d,1022,'Source : OMS · Activité physique',20,MUTED)
 elif idx==2:
  b.rr(d,(230,450,490,850),'#06080E',34,outline='#64657C');b.rr(d,(244,467,476,831),'#253027',25)
  scale=b.ease(u/1.2);sprite(im,1,360,650,140+380*scale,squish=1+.025*math.sin(u*8))
  bubble(d,'STOP, ON BOUGE !')
  line(d,940,'Pas de burpees entre collègues.',29)
 elif idx==3:
  office(d,u)
  active=u<3
  a=9+int(4*math.sin(u*6)) if active else 3
  d.ellipse((240-a,720-a,300+a,779+a),outline=LIME,width=4)
  bubble(d,'CONTRACTE · 3 s' if active else 'RELÂCHE · 3 s')
  sprite(im,2 if active else 1,520,920,200,squish=.94 if active else 1)
  line(d,1002,'Doucement. En respirant normalement.',25)
 elif idx==4:
  q=math.sin(min(u,4)/4*math.pi)*22
  office(d,u,q)
  d.line((211,661,211,620-q),fill=LIME,width=5);d.polygon([(202,629-q),(220,629-q),(211,614-q)],fill=LIME)
  sprite(im,1,520,920,190,squish=1+.04*math.sin(u*2))
  bubble(d,'MONTE LÉGÈREMENT… RELÂCHE.')
  line(d,1002,'Ton collègue continue son tableur.',25)
 elif idx==5:
  b.walker(d,u);sprite(im,1,180+u*45,962,150,squish=1+.035*math.sin(u*6))
  bubble(d,'2 MINUTES DE MARCHE')
  line(d,1010,'Les mouvements assis ne remplacent pas la marche.',22)
 elif idx==6:
  b.rr(d,(142,379,578,930),'#080A12',34,outline='#5A5A76')
  b.rr(d,(157,395,563,914),'#1C1C38',25)
  line(d,433,'Bien joué !',36)
  line(d,509,'+10 XP',60,LIME)
  b.rr(d,(193,611,527,674),'#2B2948',16);line(d,624,'Défi du jour : 2 / 2',27)
  b.rr(d,(193,697,527,760),'#2B2948',16);line(d,710,'Série : 3 jours actifs',27)
  line(d,817,'Chaque pause compte.',24)
  sprite(im,3,480,930+math.sin(u*6)*8,270,squish=1+.03*math.sin(u*5))
  for i in range(14):
   x=100+(i*47)%530;y=400+(i*61+int(u*70))%530
   b.rr(d,(x,y,x+5,y+10),[LIME,'#FF6B35','#7B6CF6'][i%3],2)
  line(d,1040,'Interface illustrée · séance complète requise',18,MUTED)
 else:
  if u<1.2:
   sprite(im,3,360,675,470,squish=1+.04*math.sin(u*5))
  else:
   # Original official logo, unmodified, composited as a brand card.
   im.paste(logo.resize((470,470),Image.Resampling.LANCZOS),(125,410))
  b.pill(d,(150,906,570,972),'TÉLÉCHARGE WIGGLE',LIME)
  line(d,1005,'Ta première pause t’attend.',27)
 if idx in [3,4]:
  line(d,1080,'Démonstration abrégée.',23,LIME)
  line(d,1118,'Mouvement confortable. Arrête si douleur.',23)
 elif idx==0:
  line(d,1100,'Quatrième réunion. Toujours sur la même chaise.',24)
 elif idx==1:
  line(d,1100,'Le bon réflexe : faire une place au mouvement.',24)
 elif idx==2:
  line(d,1100,'La chenille Wiggle passe à l’action.',24)
 elif idx==5:
  line(d,1100,'Une allure confortable, dès que tu peux.',24)
 elif idx==6:
  line(d,1100,'Des défis. Une série. Des petites victoires.',24)
 else:
  line(d,1100,'Une pause aujourd’hui. Un rendez-vous demain.',24)
 for i in range(8):b.rr(d,(208+i*39,1195,236+i*39,1199),LIME if i<=idx else '#3F4750',2)
 return im.resize((1080,1920),Image.Resampling.LANCZOS)
def audio(version):
 rate=48000;mix=np.zeros(rate*43,dtype=np.float32);checks=[]
 for i,s in enumerate(SC):
  path=OUT/(f'voice_{i}.wav' if not(i==7 and version=='linkedin') else 'voice_linkedin.wav')
  with wave.open(str(path)) as w:dur=w.getnframes()/w.getframerate()
  room=s['end']-s['start']-.25; speed=max(1,dur/room)
  raw=subprocess.check_output([ff,'-v','error','-i',str(path),'-af',f'atempo={speed:.5f}', '-f','f32le','-ar',str(rate),'-ac','1','-'])
  samples=np.frombuffer(raw,dtype=np.float32)
  pos=int((s['start']+.10)*rate); mix[pos:pos+len(samples)]+=samples[:len(mix)-pos]*.9
  checks.append({'scene':i,'original_duration':dur,'speed':speed})
 # Quiet original synthetic pop/chime cues, no third-party music.
 for time,freq in [(10,660),(14,440),(20,440),(30,660),(30.17,830),(30.34,990),(37,660)]:
  n=int(.14*rate);tt=np.arange(n)/rate;cue=.065*np.sin(2*np.pi*freq*tt)*np.exp(-tt*35);pos=int(time*rate);mix[pos:pos+n]+=cue
 mix=np.clip(mix,-.98,.98)
 with wave.open(str(OUT/f'audio_{version}.wav'),'wb') as w:w.setnchannels(1);w.setsampwidth(2);w.setframerate(rate);w.writeframes((mix*32767).astype('<i2').tobytes())
 return checks
if __name__=='__main__':
 thumbs=Image.new('RGB',(1080,960))
 for i,s in enumerate(SC):thumbs.paste(frame((s['start']+s['end'])/2).resize((270,480)),((i%4)*270,(i//4)*480))
 thumbs.save(OUT/'storyboard.jpg',quality=95)
 frame(11.7).save(OUT/'couverture.jpg',quality=95)
 print('Assets and storyboard ready',flush=True)
 checks=audio('social');audio('linkedin');(OUT/'audio_checks.json').write_text(json.dumps(checks,indent=2))
 print('Voice mixed',flush=True)
 cmd=[ff,'-y','-v','error','-f','rawvideo','-pix_fmt','rgb24','-s','1080x1920','-r','24','-i','-','-an','-c:v','libx264','-preset','fast','-crf','20','-pix_fmt','yuv420p','-movflags','+faststart',str(OUT/'picture.mp4')]
 p=subprocess.Popen(cmd,stdin=subprocess.PIPE)
 for n in range(43*24):
  p.stdin.write(frame(n/24).tobytes())
  if n%240==0:print(f'Render {n/24:.0f}/43s',flush=True)
 p.stdin.close()
 if p.wait():raise RuntimeError('Encoding failed')
 for v in ['social','linkedin']:
  out=OUT/f'Wiggle_chenille_43s_{v}.mp4'
  subprocess.run([ff,'-y','-v','error','-i',str(OUT/'picture.mp4'),'-i',str(OUT/f'audio_{v}.wav'),'-c:v','copy','-c:a','aac','-b:a','160k','-t','43','-movflags','+faststart',str(out)],check=True)
  captions=[]
  for i,s in enumerate(SC):
   text=s['voice'].replace('dans la bio','dans la publication') if v=='linkedin' else s['voice']
   captions.append(f"{i+1}\n00:00:{s['start']:02},000 --> 00:00:{s['end']:02},000\n{text}\n")
  (OUT/f'sous_titres_{v}.srt').write_text('\n'.join(captions),encoding='utf-8')
  print(out,flush=True)
