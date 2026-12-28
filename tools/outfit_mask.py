"""assets/chars/bimo_mask.png: red = shirt + headband cloth, green = shorts. The game recolours these parts for the outfits."""
import os,sys
import numpy as np
from PIL import Image
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from prepare_art import label,OUT
a=np.asarray(Image.open(os.path.join(OUT,"chars/bimo.png"))).astype(np.float32); r,g,b,al=[a[...,i] for i in range(4)]
CW,CH=272,256; M=np.zeros(a.shape[:2]+(3,),np.uint8)
red=(al>60)&(r>58)&(g<r*.46)&(b<r*.46)
cream=(al>60)&(r>120)&(g>r*.76)&(b>r*.50)&(b<r*.90)
for cy in range(3):
    for cx in range(8):
        s=np.s_[cy*CH:(cy+1)*CH,cx*CW:(cx+1)*CW]
        for ch,m in((0,red[s]),(1,cream[s])):
            L=label(m); ids,n=np.unique(L,return_counts=True); big=[(i,c) for i,c in zip(ids,n) if i and c>=(70 if ch==0 else 60)]
            top=np.where((al[s]>60).any(1))[0]; t,bt=top.min(),top.max(); hgt=bt-t
            for i,c in big:
                ys,xs=np.where(L==i); y=(ys.mean()-t)/hgt
                if ch==0 and c<260 and xs.mean()>CW*.47 and .28<y<.62 and cy*8+cx not in(3,7): continue        # the open mouth
                if ch==1 and (y<(.40 if cy*8+cx in(8,9,3,7) else .50) or c<150): continue                          # white trims, teeth, gem
                M[s][...,ch][L==i]=255
im=Image.fromarray(M); im.save(os.path.join(OUT,"chars/bimo_mask.png"))
if len(sys.argv)>1:
    v=a[...,:3]*.35+M*.65; Image.fromarray(np.where(al[...,None]>40,v,255).astype(np.uint8)).save(sys.argv[1])
