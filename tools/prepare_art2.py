"""Second art round (art_source/r2_*.jpg) -> game pictures. Run: python tools/prepare_art2.py [part ...]   (Pillow + numpy)"""
import os,sys
import numpy as np
from PIL import Image
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from prepare_art import cut,resize,save,atlas,key,src,label,OUT
def warp(q,dx,dy):
    """Moves paint by (dx,dy) (arrays); premultiplied bilinear sampling."""
    h,w=q.shape[:2]; p=q.astype(np.float32); p[...,:3]*=p[...,3:]/255
    yy,xx=np.mgrid[0:h,0:w].astype(np.float32); x=xx-dx; y=yy-dy; x0=np.floor(x).astype(int); y0=np.floor(y).astype(int); fx=(x-x0)[...,None]; fy=(y-y0)[...,None]
    def g(a,b): ok=(a>=0)&(a<w)&(b>=0)&(b<h); return p[np.clip(b,0,h-1),np.clip(a,0,w-1)]*ok[...,None]
    r=(g(x0,y0)*(1-fx)+g(x0+1,y0)*fx)*(1-fy)+(g(x0,y0+1)*(1-fx)+g(x0+1,y0+1)*fx)*fy
    a=r[...,3:]; r[...,:3]=np.where(a>0,r[...,:3]*255/np.maximum(a,1),0); return np.clip(r,0,255).astype(np.uint8)
def stride(q,legs,top,lift,n=8):
    """The generator drew the same legs in every walking cell. legs=[(x,far x)]: over the loop each foot slides to its
    `far x` and back (all in fractions of the width); the foot that moves forward is lifted."""
    pad=12; q=np.pad(q,((0,0),(pad,pad),(0,0))); h,w=q.shape[:2]; W=w-2*pad; out=[]
    xs=(np.arange(w)-pad)/W; ys=np.arange(h)/h; g=np.clip((ys-top)/(1-top),0,1)[:,None]; g=g*g*(3-2*g)*.35+g*.65
    c=np.array([l[0] for l in legs]); wt=np.exp(-((xs[:,None]-c)/.075)**2)+1e-6; wt/=wt.sum(1,keepdims=True)
    for k in range(n):
        a=2*np.pi*k/n; s=(1-np.cos(a))/2; v=np.sin(a)
        dx=np.array([(l[1]-l[0])*W*s for l in legs]); up=np.array([-lift*max(0,v*np.sign(l[1]-l[0])) for l in legs])
        out.append(warp(q,(wt@dx)[None,:]*g,(wt@up)[None,:]*g))
    return out
def pad_bottom(q,n): return np.pad(q,((0,n),(0,0),(0,0)))
def enemies():
    s=.6
    c=[resize(q,s) for q in cut("r2_goose*",4,2)]
    atlas(stride(c[0],[(.27,.50),(.84,.58)],.80,9)+c[4:],248,220,4,"chars/goose.png",212,"mid")
    c=[resize(q,s) for q in cut("r2_cat*",4,2)]
    atlas(stride(c[0],[(.13,.21),(.49,.42),(.66,.71),(.87,.90)],.72,7)+c[4:],248,220,4,"chars/cat.png",212,"mid")
    c=[resize(q,s) for q in cut("r2_crab*",4,2)]
    atlas(stride(c[0],[(.03,.08),(.12,.07),(.22,.27),(.64,.69),(.78,.73),(.92,.96)],.70,6)+c[4:],248,220,4,"chars/crab.png",212,"mid")
    c=[resize(q,s) for q in cut("r2_lizard*",4,2)]
    atlas(c[:4]+c[:4]+c[4:],248,220,4,"chars/lizard.png",212,"mid")
    c=[resize(q,.5) for q in cut("r2_bat.jpg",4,2)]; A=np.zeros((400,880,4),np.uint8)
    for i,q in enumerate(c):                                   # the furry body (not the dark wings) stays at one place
        r,g,b,al=[q[...,k].astype(int) for k in range(4)]; m=(al>200)&(r>150)&(r-b>70); ys,xs=np.where(m); h,w=q.shape[:2]
        x=int(110-np.median(xs)); y=int(105-np.median(ys)); x=min(max(x,0),220-w); y=min(max(y,0),200-h); r0,c0=divmod(i,4); A[r0*200+y:r0*200+y+h,c0*220+x:c0*220+x+w]=q
    save(A,"chars/bat.png")
    atlas([resize(q,.42) for q in cut("r2_fish*",2,2)],212,180,4,"chars/fish.png",None,"mid")
    atlas([resize(q,.42) for q in cut("r2_rock*",2,2)],212,196,4,"chars/rock.png",None,"mid")
def bosses():
    for n,s in(("crab",.90),("giant",.86)):
        atlas([resize(q,s) for q in cut(f"r2_boss{n}_move*" if n=="crab" else "r2_giant_move*",3,2)+cut(f"r2_boss{n}_hurt*" if n=="crab" else "r2_giant_hurt*",3,2)],400,360,4,f"chars/boss_{n}.png",350,"mid")
def world():
    big={"net","basalt","burnt","torch","arch","boat"}
    for f,ns in(("r2_beach_props*",["boat","coconuts","clam","coral","barrel","net","urchin","hibiscus"]),("r2_fire_props*",["basalt","burnt","torch","boulder","crystal","arch","lavaspikes","ashfern"])):
        for n,q in zip(ns,cut(f,4,2)):
            if n=="net":                                          # pink light on the thin threads -> rope colour
                c=q[...,:3].astype(np.float32); m=np.minimum(c[...,0],c[...,2])-c[...,1]>-14; l=c.mean(-1)[...,None]/190; q[...,:3]=np.where(m[...,None],np.clip(np.array([214,178,120])*l,0,255),c)
            if n=="coconuts":                                     # the front coconut alone = what the crab throws
                h,w=q.shape[:2]; yy,xx=np.mgrid[0:h,0:w]; k=h/160; e=np.hypot(xx-49*k,yy-107*k)/k; o=q.copy(); o[...,3]=np.where(e<50,o[...,3],0); o[...,:3]=np.where((e>45)[...,None],[58,28,14],o[...,:3]); x1,y0,y1=int(100*k),int(56*k),h; save(resize(o[y0:y1,:x1],.42),"world/coconut.png")
            save(resize(q,.9 if n in big else .75),f"world/{n}.png")
    for n,q in zip(["p_boat","p_basalt","p_drift","p_lava","p_sand","p_carved","p_leaf","p_grate"],cut("r2_platforms2*",2,4)): save(resize(q,.62),f"world/{n}.png")
def ground():
    im=key(Image.open(src("r2_ground2*"))); solid=(im[...,3]>200).mean(1)>.93
    d=np.diff(np.concatenate(([0],solid.astype(int),[0]))); st=np.where(d==1)[0]; e=np.where(d==-1)[0]
    rows=[(a,b) for a,b in zip(st,e) if b-a>60]; assert len(rows)==3,rows
    for (a,b),n,band in((rows[0],"pulau",.45),(rows[2],"gunung",.42)):
        up=26; q=im[a-up:b-6].copy()[:,4:-4]; q[:up-6,:,3]=0; q=resize(q,.8); up=int(up*.8); h=q.shape[0]; start=up+int((h-up)*band); body=q[start:].copy(); body[...,3]=255; q[up+3:,:,3]=255
        parts=[q]; flip=True; tot=h
        while tot<460: parts.append(body[::-1] if flip else body); tot+=body.shape[0]; flip=not flip
        t=np.concatenate(parts)[:448].astype(np.float32); y=np.arange(448)[:,None,None]; t[...,:3]*=1-.55*np.clip((y-110)/330,0,1)
        t=np.concatenate([t,t[:,::-1]],1).astype(np.uint8); save(t[:,:t.shape[1]//4*4],f"world/ground_{n}.png")
def back():
    for k,n in(("r2_beach","pulau"),("r2_fire","gunung")):
        Image.open(src(k+"_far*")).convert("RGB").save(os.path.join(OUT,"world",f"bg_{n}_far.png"))
        q=key(Image.open(src(k+"_mid*")))[:,3:-3]; q[-6:]=q[-7]; ys=np.where((q[...,3]>20).any(1))[0]; save(q[ys.min():],f"world/bg_{n}_mid.png")
# hats: the opening (centre, half axes, tilt) measured on the sheet; `fit` = half width of the opening on Bimo's head
HATS=[("caping",194,195,148,28,-13.9,66),("blangkon",517,195,95,39,-12.6,43),("peci",800,187,102,21,-11.9,43),("pancing",1091,205,128,30,-11,55),
 ("koki",203,477,80,16,-13,43),("helm",507,453,97,31,-18,47),("pantai",799,444,87,22,-13,43),("mahkota",1111,457,91,18,-12,43)]
HW,HH,HX,HY=200,160,100,112
def hats():
    im=key(Image.open(src("r2_hats*"))); H,W=im.shape[:2]; lab=label(im[...,3]>40); A=np.zeros((HH*2,HW*8,4),np.uint8)
    for i,(n,cx,cy,a,b,deg,fit) in enumerate(HATS):
        x0,x1=i%4*316,i%4*316+316; y0,y1=(20,250) if i<4 else (250,520); keep=np.zeros((H,W),bool)
        for l in np.unique(lab[y0:y1,x0:x1]):
            if l==0: continue
            ys,xs=np.where(lab==l)
            if len(ys)>130 and x0<=(xs.min()+xs.max())/2<x1 and y0<=(ys.min()+ys.max())/2<y1: keep|=lab==l
        q=im.copy(); q[...,3]=np.where(keep,q[...,3],0)
        yy,xx=np.mgrid[0:H,0:W].astype(np.float32); t=np.radians(deg); u=(xx-cx)*np.cos(t)+(yy-cy)*np.sin(t); v=-(xx-cx)*np.sin(t)+(yy-cy)*np.cos(t)
        front=v<-b*np.sqrt(np.clip(1-(u/a)**2,0,1))            # we look at the hat from below: the upper rim is the near one
        for row,m in((0,front),(1,~front)):
            f=q.copy(); f[...,3]=np.where(m,f[...,3],0); p=f.astype(np.float32); p[...,:3]*=p[...,3:]/255; k=a/fit; t2=np.radians(deg+3)
            pim=[Image.fromarray(p[...,c]) for c in range(4)]; big=4; M=(np.cos(t2)*k/big,-np.sin(t2)*k/big,cx-(HX*np.cos(t2)-HY*np.sin(t2))*k,np.sin(t2)*k/big,np.cos(t2)*k/big,cy-(HX*np.sin(t2)+HY*np.cos(t2))*k)
            r=np.dstack([np.asarray(c.transform((HW*big,HH*big),Image.AFFINE,M,Image.BICUBIC).resize((HW,HH),Image.BOX)) for c in pim]); al=np.clip(r[...,3:],0,255)
            r=np.dstack([np.clip(np.where(al>0,r[...,:3]*255/np.maximum(al,1),0),0,255),al]).astype(np.uint8); A[row*HH:row*HH+HH,i*HW:i*HW+HW]=r
    save(A,"chars/hats.png")
if __name__=="__main__":
    for f in(sys.argv[1:] or ["enemies","bosses","world","ground","back","hats"]): globals()[f]()
