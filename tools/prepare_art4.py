"""Fourth round (art_source/r4_*.jpg): the two slides, tea hills and sand dunes. Run: python tools/prepare_art4.py
Things of a slide are saved twice as big as they are drawn (ride.gd shows them at 0.5)."""
from prepare_art import *
SIZE={"teh":[("jar","h",60),("crate","h",60),("barrel","h",50),("jar2","h",56),("p_leaf","w",138),("hats","h",150),("scarecrow","h",140),("teabush","h",96)],
	"pasir":[("jar","h",50),("barrel","h",46),("crate","h",56),("jar2","h",54),("p_leaf","w",140),("mushroom","w",150),("flags","h",190),("grass","h",110)]}
def cells(k):
    if k=="teh": return cut("r4_teh_props*",4,2,40)
    a=cut("r4_pasir_props*",4,1,40,(0,0,1264,340)); im=key(Image.open(src("r4_pasir_props*"))); h,w=im.shape[:2]      # lower half: board above ramp, then pole and grass
    lab=label(im[...,3]>40); out=a[:4]; big=[]
    for i,c in zip(*np.unique(lab,return_counts=True)):
        if i==0 or c<900: continue
        ys,xs=np.where(lab==i)
        if (ys.min()+ys.max())/2>h*.40: big.append((xs.min(),ys.min(),xs.max()+1,ys.max()+1,i))
    big.sort(key=lambda b:(b[0]+b[2]>w,(b[1] if b[0]+b[2]<w else b[0]))); assert len(big)==4,[b[:4] for b in big]
    for x0,y0,x1,y1,i in big: q=im.copy(); q[...,3]=np.where(dilate(lab==i,2),q[...,3],0); out.append(q[max(0,y0-2):y1+2,max(0,x0-2):x1+2])
    return out
for k in SIZE:
    Image.open(src(f"r4_{k}_far*")).convert("RGB").save(os.path.join(OUT,"world",f"bg_{k}_far.png"))
    q=key(Image.open(src(f"r4_{k}_mid*")))[:,3:-3]; q[-6:]=q[-7]; ys=np.where((q[...,3]>20).any(1))[0]; save(q[ys.min():],f"world/bg_{k}_mid.png")
    for (n,side,px),q in zip(SIZE[k],cells(k)): save(resize(q,2*px/q.shape[0 if side=="h" else 1]),f"ride/{k}_{n}.png")
