from PIL import Image
import glob,sys
S=sys.argv[1]+"/"
def on(p,c=(90,170,220)):
    i=Image.open(p).convert("RGBA");b=Image.new("RGBA",i.size,c+(255,));b.alpha_composite(i);return b.convert("RGB")
on("assets/chars/bimo.png").save(S+"a1.png")
fs=["assets/chars/chicken.png","assets/chars/monkey.png","assets/chars/durian.png"]
ims=[on(f) for f in fs];o=Image.new("RGB",(850,sum(i.height for i in ims)));y=0
for i in ims:o.paste(i,(0,y));y+=i.height
o.save(S+"a2.png")
o=Image.new("RGB",(1900,1500),(90,170,220));x=y=h=0
for f in sorted(glob.glob("assets/world/*.png"))+sorted(glob.glob("assets/ui/*.png")):
    if any(k in f for k in("ground","map","menu","bg_")): continue
    i=on(f)
    if x+i.width>1900:x=0;y+=h+6;h=0
    o.paste(i,(x,y));x+=i.width+6;h=max(h,i.height)
o.save(S+"a3.png")
