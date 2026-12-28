import sys,glob
from PIL import Image
d,o,names=sys.argv[1],sys.argv[2],sys.argv[3].split(",")
W=900; ims=[Image.open(f"{d}/{n}.png").convert("RGB") for n in names]; H=int(W*ims[0].height/ims[0].width)
c=Image.new("RGB",(W*2+8,(H+8)*((len(ims)+1)//2)))
for i,m in enumerate(ims): c.paste(m.resize((W,H),Image.LANCZOS),((i%2)*(W+8),(i//2)*(H+8)))
c.save(o,quality=90)
