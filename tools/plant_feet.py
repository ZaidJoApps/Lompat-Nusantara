"""The drawings of Bimo are cut with his head in the middle, so his feet stood somewhere else in every pose. This moves the
standing drawings sideways inside their cells until the feet are where they are in the first drawing. Safe to run again.
Prints the moves: HEAD in scripts/outfits.gd (the hats) has to move by the same number of pixels.
Run: python tools/plant_feet.py   (after prepare_art.py, outfit_mask.py or prepare_art3.py)"""
import os, numpy as np
from PIL import Image
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),"..","assets","chars")
STAND=11.5                                        # middle of the feet, from the middle of the cell (drawing 0)
GOAL={2:STAND,7:STAND,11:STAND,13:STAND,14:STAND,15:STAND,12:1.5,10:2.0}      # 12: one foot is up, the other stays; 10: in the air
def feet(c):
    a=c[...,3]>128; b=np.where(a.any(1))[0].max(); x=np.where(a[b-14:b+1].any(0))[0]; return (x.min()+x.max())/2-c.shape[1]/2
def plant(names,W,H):
    pics=[np.array(Image.open(os.path.join(D,n+".png"))) for n in names]; moves={}
    for f,goal in GOAL.items():
        r,c=divmod(f,8); box=np.s_[r*H:(r+1)*H,c*W:(c+1)*W]; d=int(round(goal-feet(pics[0][box]))); moves[f]=d
        if d==0: continue
        for i,p in enumerate(pics):
            q=p[box].copy(); edge=q[:,-d:] if d>0 else q[:,:-d]; assert i>0 or edge[...,3].max()<40,(names[0],f,d)
            n=np.zeros_like(q)
            if d>0: n[:,d:]=q[:,:-d]
            else: n[:,:d]=q[:,-d:]
            p[box]=n
    for n,p in zip(names,pics): Image.fromarray(p).save(os.path.join(D,n+".png"))
    print(names[0],moves)
if __name__=="__main__":
    plant(["bimo","bimo_mask"],272,256)
    for k in ("garuda","golden","guardian"): plant(["skin_"+k],320,304)
