from pathlib import Path
import sys, math, subprocess, json
import numpy as np
from PIL import Image, ImageDraw, ImageFont
sys.path.insert(0, str(Path(__file__).resolve().parents[2]/'tools'/'video_deps'))
import imageio_ffmpeg
OUT=Path(__file__).resolve().parent
W,H=720,1280
FPS=24
BG='#0B0B1A'; WHITE='#F5F5FA'; MUTED='#B9B7CF'; ORANGE='#FF6B35'; PURPLE='#7B6CF6'; GREEN='#06D6A0'; SURFACE='#1C1C38'
font_path='C:/Windows/Fonts/'
def font(n,bold=True): return ImageFont.truetype(font_path+('segoeuib.ttf' if bold else 'segoeui.ttf'),n)
F={n:font(n) for n in [18,20,22,24,26,28,30,32,36,40,44,48,52,56,60,64,70,76]}
def txt(d,xy,s,n=30,fill=WHITE,anchor='la'):
 d.text(xy,s,font=F.get(n) or font(n),fill=fill,anchor=anchor)
def center(d,y,s,n=48,fill=WHITE): txt(d,(360,y),s,n,fill,'ma')
def rr(d,box,fill,r=25,outline=None,width=2): d.rounded_rectangle(box,r,fill=fill,outline=outline,width=width)
def ease(x): x=max(0,min(1,x));return 1-(1-x)**3
def pill(d,box,label,color=GREEN):
 rr(d,box,color,22); txt(d,((box[0]+box[2])/2,(box[1]+box[3])/2),label,22,BG,'mm')
def brand(d):
 for i,h in enumerate([18,30,22]): rr(d,(54+i*13,105-h/2,62+i*13,105+h/2),ORANGE,4)
 txt(d,(105,104),'wiggle',32,WHITE,'lm')
 txt(d,(650,104),'LA PAUSE QUI BOUGE',18,MUTED,'rm')
def desk(d,t):
 # desk, laptop and a very relatable worker
 rr(d,(115,735,605,758),PURPLE,10)
 d.line((165,758,155,935),fill=MUTED,width=12);d.line((560,758,572,935),fill=MUTED,width=12)
 rr(d,(390,621,550,725),'#34345B',14,outline='#8C83D8');d.line((375,731,565,731),fill=WHITE,width=8)
 rr(d,(196,757,318,790),ORANGE,16);d.line((220,789,210,931),fill=ORANGE,width=12)
 d.ellipse((235,511,313,589),fill='#FFC7A7');d.arc((238,502,312,550),170,350,fill=PURPLE,width=18)
 d.line((269,599,294,702,367,716),fill=GREEN,width=30)
 d.line((289,696,285,795,355,864,399,866),fill=PURPLE,width=22)
 d.line((285,795,261,873,286,904),fill=PURPLE,width=22)
 d.ellipse((291,548,299,556),fill=BG)
 for i in range(3):
  x=170+i*72; y=450+int(math.sin(t*2+i)*8)
  rr(d,(x,y,x+55,y+32),SURFACE,10);txt(d,(x+27,y+16),'...',24,MUTED,'mm')
 pill(d,(190,954,530,998),'RÉUNION N° 4',ORANGE)
def walker(d,t):
 x=350+math.sin(t*2)*15;y=620
 d.ellipse((x-37,y-105,x+37,y-31),fill='#FFC7A7')
 d.line((x,y-15,x,y+120),fill=GREEN,width=40)
 phase=math.sin(t*5)
 d.line((x,y+110,x-55*phase,y+205,x-80*phase,y+280),fill=PURPLE,width=24)
 d.line((x,y+110,x+55*phase,y+205,x+80*phase,y+280),fill=PURPLE,width=24)
 d.line((x,y+15,x-65*phase,y+90),fill=ORANGE,width=20)
 d.line((x,y+15,x+65*phase,y+90),fill=ORANGE,width=20)
 d.ellipse((x+12,y-77,x+20,y-69),fill=BG)
 d.arc((x-4,y-69,x+21,y-48),0,90,fill=BG,width=3)
 d.line((170,935,550,935),fill='#34345B',width=3)
 for i in range(3):
  rr(d,(125+i*35,580+i*45,150+i*35,586+i*45),PURPLE,3)
def phone(d,t,mode='timer'):
 rr(d,(170,427,550,1017),'#05050C',44,outline='#4D4774',width=3)
 rr(d,(183,441,537,1003),SURFACE,34)
 rr(d,(300,454,420,472),'#05050C',9)
 txt(d,(210,508),'wiggle',28)
 if mode=='timer':
  txt(d,(210,567),'Marche tranquille',30)
  txt(d,(210,611),'À ton rythme.',24,MUTED)
  d.arc((255,670,465,880),-90,270,fill='#34345B',width=12)
  d.arc((255,670,465,880),-90,-90+290*ease(t/3),fill=GREEN,width=12)
  txt(d,(360,775),'2 min',44,WHITE,'mm')
  pill(d,(221,919,499,969),'C’EST PARTI',ORANGE)
 elif mode=='goals':
  txt(d,(210,570),'Tes petites victoires',26)
  for i,(label,emoji) in enumerate([('Une pause le matin','01'),('Une pause après midi','02'),('Un peu chaque jour','03')]):
   y=635+i*100;rr(d,(205,y,515,y+78),'#292948',16)
   txt(d,(224,y+17),emoji,22,GREEN);txt(d,(270,y+20),label,18)
  pill(d,(221,949,499,987),'ON GARDE LE RYTHME',GREEN)
 else:
  center(d,570,'Bien joué !',36)
  for i in range(12):
   a=i*math.pi/6+t; xx=360+math.cos(a)*105;yy=750+math.sin(a)*105
   rr(d,(xx,yy,xx+8,yy+14),[GREEN,ORANGE,PURPLE][i%3],3)
  txt(d,(360,755),'+10 XP',48,GREEN,'mm')
  txt(d,(360,860),'Une pause pour toi.',24,WHITE,'mm')
  pill(d,(221,919,499,969),'BIEN JOUÉ',ORANGE)
 center(d,1035,'Écran illustré',18,MUTED)
def stealth(d,t):
 rr(d,(122,523,598,917),SURFACE,32,outline='#34345B')
 for i,(a,b) in enumerate([('TENUE DE SPORT','Pas nécessaire.'),('SPECTACLE AU BUREAU','Pas nécessaire.'),('UNE PETITE PAUSE','Ça, oui.')]):
  y=567+i*112;txt(d,(154,y),a,20,MUTED);txt(d,(154,y+36),b,32,GREEN if i==2 else WHITE)
def outro(d,t):
 rr(d,(130,483,590,947),SURFACE,40,outline='#4D4774')
 for i,h in enumerate([75,140,105]):rr(d,(275+i*58,652-h/2,309+i*58,652+h/2),[ORANGE,PURPLE,GREEN][i],17)
 center(d,760,'wiggle',70)
 center(d,860,'Bouge plus, à ton rythme.',24,MUTED)
SCENES=[
 {'file':'01_reunions','title':'La réunion de trop','caption':'Ton agenda est plein. Ta pause mérite aussi sa place. Découvre Wiggle. #Wiggle #VieDeBureau #Teletravail #PauseActive',
 'scenes':[
 (['Ton agenda bouge.','Toi… pas trop.'],['On connaît la quatrième','réunion de la journée.'],'desk'),
 (['Et si tu changeais','de position ?'],['Deux minutes de marche.','À ton rythme.'],'walker'),
 (['Une petite pause.','Une vraie victoire.'],['Wiggle te guide.','Tu fais le premier pas.'],'timer'),
 (['Fais une place','au mouvement.'],['Découvre Wiggle.','Et envoie ça à ton binôme de réunion.'],'outro')]},
 {'file':'02_open_space','title':'Le ninja de l’open space','caption':'Bouger au bureau sans transformer l’open space en salle de sport ? C’est l’idée de Wiggle. #Wiggle #OpenSpace #VieDeBureau #Pause',
 'scenes':[
 (['Pause active.','Pas spectacle.'],['Les burpees entre deux bureaux ?','On va éviter.'],'stealth'),
 (['Ton bureau.','Ton rythme.'],['Des mouvements discrets,','avec des consignes simples.'],'desk'),
 (['Quand tu peux,','quelques pas aussi.'],['Une pause de marche','complète les mouvements assis.'],'walker'),
 (['Ton prochain réflexe :','une petite pause.'],['Découvre Wiggle.','Partage avec ton collègue préféré.'],'outro')]},
 {'file':'03_petites_victoires','title':'La collection de petites victoires','caption':'Et si ton prochain défi était simplement de faire une place au mouvement ? Une pause, puis une autre. #Wiggle #PetitesVictoires #Habitudes #Teletravail',
 'scenes':[
 (['Ta to-do déborde ?','Ajoute une pause.'],['Oui, on vient de te donner','une bonne raison de souffler.'],'desk'),
 (['Un petit défi.','À ta portée.'],['Une pause le matin.','Une autre l’après-midi.'],'goals'),
 (['Pas besoin','d’une journée parfaite.'],['Chaque pause réalisée','est une petite victoire.'],'success'),
 (['Une pause aujourd’hui.','Un rendez-vous demain.'],['Découvre Wiggle.','Qui relève le défi avec toi ?'],'outro')]}
]
base=np.zeros((H,W,3),dtype=np.uint8)
for y in range(H):
 for c,(a,b) in enumerate(zip((11,11,26),(24,20,48))):base[y,:,c]=int(a+(b-a)*y/H)
BASE=Image.fromarray(base)
def render(item,t):
 idx=min(3,int(t//4)); local=t-idx*4; lines,sub,art=item['scenes'][idx]
 im=BASE.copy();d=ImageDraw.Draw(im)
 # understated moving background shapes
 d.ellipse((490+int(12*math.sin(t)),145,800,455),fill='#211B40')
 d.ellipse((-170,940,-170+320,1260),fill='#172C32')
 brand(d)
 rise=int(26*(1-ease(local/.45)))
 for i,line in enumerate(lines):
  size=52
  while d.textlength(line,font=font(size))>610:size-=2
  center(d,192+i*73+rise,line,size,ORANGE if i==1 else WHITE)
 {'desk':desk,'walker':walker,'stealth':stealth,'outro':outro}.get(art,lambda dd,tt:phone(dd,tt,art))(d,local)
 for i,line in enumerate(sub):center(d,1090+i*38,line,26,WHITE if i==0 else MUTED)
 for i in range(4):
  x=260+i*53;rr(d,(x,1210,x+40,1214),GREEN if i<=idx else '#3A3653',2)
 # smooth 150ms dip between scenes, never hides text for long
 if local<.15 and idx>0:
  im=Image.blend(BASE,im,local/.15)
 return im.resize((1080,1920),Image.Resampling.LANCZOS)
if __name__=='__main__':
 for item in SCENES:
  file=OUT/(item['file']+'.mp4')
  ff=imageio_ffmpeg.get_ffmpeg_exe()
  cmd=[ff,'-y','-loglevel','error','-f','rawvideo','-vcodec','rawvideo','-pix_fmt','rgb24','-s','1080x1920','-r',str(FPS),'-i','-','-an','-c:v','libx264','-preset','fast','-crf','20','-pix_fmt','yuv420p','-movflags','+faststart',str(file)]
  p=subprocess.Popen(cmd,stdin=subprocess.PIPE)
  for n in range(16*FPS):p.stdin.write(render(item,n/FPS).tobytes())
  p.stdin.close()
  if p.wait():raise RuntimeError('Encoding failed')
  render(item,1).save(OUT/(item['file']+'_cover.jpg'),quality=95)
  # Burned-in text is authoritative; optional SRT for editing.
  subs=[]
  for i,(headline,sub,_) in enumerate(item['scenes']):
   subs.append(f'{i+1}\n00:00:{i*4:02d},000 --> 00:00:{(i+1)*4:02d},000\n'+ '\n'.join(headline+sub)+'\n')
  (OUT/(item['file']+'.srt')).write_text('\n'.join(subs),encoding='utf-8')
  print(file,flush=True)
 thumbs=[]
 for item in SCENES:
  for i in range(4):thumbs.append(render(item,4*i+1).resize((270,480)))
 sheet=Image.new('RGB',(1080,1440))
 for i,im in enumerate(thumbs):sheet.paste(im,((i%4)*270,(i//4)*480))
 sheet.save(OUT/'planche_controle.jpg',quality=93)
 (OUT/'PUBLICATION.md').write_text('# Wiggle — trois vidéos sociales\n\n3 MP4 verticaux 1080 × 1920, 24 i/s, H.264, 16 secondes chacun. Français, ton complice, sans voix ni musique ; texte incrusté. Illustrations originales et écrans simplifiés, pas de captation réelle. Aucun badge de disponibilité App Store.\n\nAjoute si souhaité une musique autorisée dans chaque plateforme. Vérifie le rendu des zones de texte dans son aperçu avant publication. Renseigne ton lien réel dans ta bio une fois disponible.\n\n'+ '\n\n'.join('## '+x['title']+'\n\n'+x['file']+'.mp4\n\n'+x['caption'] for x in SCENES)+'\n\nLes SRT servent à la modification ; le MP4 contient déjà les textes. Le script render_videos.py permet de réexporter les scènes.\n',encoding='utf-8')
