"""Screenshots for the Google Play page: real pictures of the game (tests/store_shots.gd) with one short line at the bottom.
python tools/make_store_pictures.py <folder with the pictures> <en|id> [extra]"""
import os,sys,glob
import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from store_colour import grade
VIVID=2                                           # the owner's choice, 29 Dec; the temple is softer (1 = fresh)
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); src,lang=sys.argv[1:3]
PICK=[("boss_4","Something big is waiting...","Ada yang besar menunggu..."),("jungle_1","The jungle keeps its secrets","Hutan menyimpan rahasia"),("ride_roller_0","Hold on tight!","Pegangan yang erat!"),
 ("maze_a","Shh... don't get caught!","Sst... jangan sampai ketahuan!"),("volcano_1","Dare to go deeper?","Berani masuk lebih dalam?"),("beach2_0","Every island hides something","Setiap pulau punya rahasia"),
 ("temple_a","Can you find the way out?","Bisakah kamu keluar lagi?"),("village_3","It starts with a quiet morning","Berawal dari pagi yang tenang")]
font=ImageFont.truetype("C:/Windows/Fonts/ARLRDBD.TTF",92)
EXTRA=[("shoot0_1","Pop! Right on target!","Plop! Tepat sasaran!"),("shoot3_1","Aim well, then run!","Bidik yang tepat, lalu lari!"),("sambal2_10","Sambal power!","Kekuatan sambal!"),("sambal1_11","Too spicy to stop!","Pedasnya bikin ngebut!"),("spring1_07","Higher than the rooftops!","Lebih tinggi dari atap!")]
extra=len(sys.argv)>3
if extra: PICK=EXTRA
out=f"{R}/store_listing/{'extra' if extra else 'phone'}_{lang}"; os.makedirs(out,exist_ok=True)
for i,q in enumerate(PICK):
    m=Image.open(f"{src}/{q[0]}.png").convert("RGB"); assert m.size==(1920,1080); a=np.array(grade(m,1 if q[0]=="temple_a" else VIVID)).astype(float)
    k=np.clip((np.arange(1080)-820)/150,0,1)[:,None,None]*.62; a=a*(1-k)+np.array([38,14,42])*k; m=Image.fromarray(a.astype(np.uint8)).convert("RGBA")
    t=q[1 if lang=="en" else 2]; l=Image.new("RGBA",m.size,(20,6,24,0)); ImageDraw.Draw(l).text((960,1000),t,font=font,anchor="mm",fill=(20,6,24,230),stroke_width=16,stroke_fill=(20,6,24,230)); m.alpha_composite(l.filter(ImageFilter.GaussianBlur(9)))
    ImageDraw.Draw(m).text((960,994),t,font=font,anchor="mm",fill=(255,214,74),stroke_width=9,stroke_fill=(74,24,20)); m.convert("RGB").save(f"{out}/{'ABCDE'[i] if extra else i+1}_{q[0].split('_')[0].rstrip('2')}.png")
