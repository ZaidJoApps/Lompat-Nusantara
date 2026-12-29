"""Google Play banner (feature graphic, 1024x500) from the game's own art. python tools/make_banner.py"""
import os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image,ImageDraw,ImageFilter
import make_icon as I
R=I.R; W,H=2048,1000; I.N=W                       # drawn at double size on a square, cut to the banner
I.yy,I.xx=np.mgrid[0:W,0:W].astype(float)
def pic(p,cols=1,rows=1,f=0,h=None,flip=False):
    m=Image.open(R+"/"+p).convert("RGBA"); w,v=m.width//cols,m.height//rows; m=m.crop((f%cols*w,f//cols*v,f%cols*w+w,f//cols*v+v)); m=m.crop(m.getbbox())
    if h: m=m.resize((int(m.width*h/m.height),h),Image.LANCZOS)
    return m.transpose(Image.FLIP_LEFT_RIGHT) if flip else m
def flat(m,c,a=1.0):
    o=Image.new("RGBA",m.size,I.h2(c)); o.putalpha(m.getchannel("A").point(lambda v:int(v*a))); return o
def tone(m,c,k):                                  # push a picture towards one colour, so layers sit apart
    a=np.array(m).astype(float); a[...,:3]=a[...,:3]*(1-k)+I.rgb(c)*k; return Image.fromarray(a.astype(np.uint8))
bg=I.img(I.burst(1390,470,[(0,"fffbd0"),(.30,"ffe25a"),(.95,"ff8a2a"),(1.7,"d42a4c")],"ffe98a",14,.40))
I.shape(bg,lambda d:d.polygon(I.P(I.smooth([(-60,1000),(150,760),(330,520),(372,470),(440,482),(500,468),(550,540),(760,790),(1000,1000)])),fill=I.h2("c14a5c")))
I.shape(bg,lambda d:d.ellipse([362*2,452*2,510*2,496*2],fill=I.h2("ff9a3a")))
# the thing in the jungle: only a shadow and its eyes
b=pic("assets/chars/boss.png",4,3,10,h=640); x,y=1530,60
glow=flat(b,"ffb347",.75); g=Image.new("RGBA",(W,W)); g.paste(glow,(x,y)); bg.alpha_composite(g.filter(ImageFilter.GaussianBlur(26)))
g=Image.new("RGBA",(W,W)); g.paste(flat(b,"4d1840"),(x,y)); bg.alpha_composite(g)
q=np.array(b).astype(int); hh=b.height; e=(q[...,:3].min(-1)>150)&(q[...,3]>200); e[:int(hh*.25)]=False; e[int(hh*.50):]=False
e=Image.fromarray((e*255).astype(np.uint8)).filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.GaussianBlur(1.2)); g=Image.new("RGBA",(W,W)); eye=Image.new("RGBA",b.size,I.h2("fff27a")); eye.putalpha(e); g.paste(eye,(x,y))
halo=Image.new("RGBA",(W,W)); eye2=Image.new("RGBA",b.size,I.h2("ff9a2a")); eye2.putalpha(e.filter(ImageFilter.MaxFilter(15))); halo.paste(eye2,(x,y)); bg.alpha_composite(halo.filter(ImageFilter.GaussianBlur(14))); bg.alpha_composite(g)
# jungle: a dark row behind, a coloured one in front
m=pic("assets/world/bg_hutan_mid.png"); m=tone(m.resize((int(m.width*1.02),int(m.height*1.02)),Image.LANCZOS),"5e1f49",.66)
for i in range(-1,3):
    l=Image.new("RGBA",(W,W)); l.paste(m if i%2 else m.transpose(Image.FLIP_LEFT_RIGHT),(i*m.width-300,920-m.height)); bg.alpha_composite(l)
m=pic("assets/world/ground_hutan.png"); m=m.resize((int(m.width*1.1),int(m.height*1.1)),Image.LANCZOS)
l=Image.new("RGBA",(W,W)); l.paste(m,(-40,860)); bg.alpha_composite(l)
def clean(m):                                     # only the biggest piece: no loose marks beside the hero
    a=np.array(m); s=m.getchannel("A").point(lambda v:255*(v>40)); t=s.copy(); ImageDraw.floodfill(t,(m.width//2,m.height//2),128); k=t.point(lambda v:255*(v==128)).filter(ImageFilter.MaxFilter(5))
    a[...,3]=np.where(np.array(k)>0,a[...,3],0); return Image.fromarray(a)
fg=Image.new("RGBA",(W,W))
I.stamp(fg,pic("assets/chars/durian.png",4,1,1,h=190).rotate(12,Image.BICUBIC,expand=True),1812,672,6,8)
I.stamp(fg,pic("assets/chars/monkey.png",4,2,0,h=275,flip=True),1606,612,6,8)
I.stamp(fg,clean(I.hero(780,0)),962,90,10,12); I.stamp(fg,I.coin(150),868,112,8,8); I.star(fg,1036,114,30); I.star(fg,860,272,22)
l=pic("assets/ui/logo.png"); l=l.resize((820,int(820*l.height/l.width)),Image.LANCZOS); I.stamp(fg,l,120,300,0,12)
bg.alpha_composite(fg); o=bg.crop((0,0,W,H)).resize((1024,500),Image.LANCZOS).convert("RGB"); o.save(R+"/store_listing/feature-graphic-1024x500.png")
