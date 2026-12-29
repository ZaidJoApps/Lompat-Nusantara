"""The very first picture (Godot's own start image): the gold coin glowing in the dark. scripts/splash.gd starts with exactly this. python tools/make_boot.py"""
import os
import numpy as np
from PIL import Image
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); W,H=1280,720; NIGHT=np.array([27,20,64.])
y,x=np.mgrid[0:H,0:W]; d=np.hypot(x+.5-W/2,y+.5-H/2)/300; k=(np.clip(1-d,0,1)**2*.55)[...,None]
im=Image.fromarray(np.uint8(np.round(NIGHT*(1-k)+np.array([255,190,80.])*k))).convert("RGBA")
c=Image.open(R+"/assets/ui/coin.png").convert("RGBA").resize((112,112),Image.LANCZOS); im.alpha_composite(c,(W//2-56,H//2-56)); im.convert("RGB").save(R+"/assets/ui/boot.png",optimize=True)
