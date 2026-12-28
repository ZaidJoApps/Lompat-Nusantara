"""The tea bush of the first slide, painted by code (until an own picture exists). Run: python tools/make_ride_art.py"""
import os,random
from PIL import Image,ImageDraw
K=8; W=96; H=72; im=Image.new("RGBA",(W*K,H*K)); d=ImageDraw.Draw(im); random.seed(4)
def e(x,y,rx,ry,c): d.ellipse([(x-rx)*K,(y-ry)*K,(x+rx)*K,(y+ry)*K],fill=c)
blobs=[(18,44,16,18),(78,44,16,18),(32,30,19,20),(64,30,19,20),(48,24,20,19),(48,46,34,22)]
for x,y,a,b in blobs: e(x,y,a+2.6,b+2.6,(22,58,34,255))
for x,y,a,b in blobs: e(x,y,a,b,(58,138,58,255))
for x,y,a,b in blobs[:5]: e(x-1,y-4,a*.78,b*.66,(88,172,70,255))
for i in range(30):                                                      # young leaves
    x,y,a,b=random.choice(blobs[:5]); x+=random.uniform(-a,a)*.6; y+=random.uniform(-b,.1*b)*.7
    e(x,y,3.4,1.9,(150,214,96,255) if i%3 else (190,234,120,255))
os.makedirs("assets/ride",exist_ok=True); im.resize((W,H),Image.LANCZOS).save("assets/ride/teh_tea.png")
