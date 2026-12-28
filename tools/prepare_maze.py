"""The night market maze (art_source/r4_top_*.jpg). Run: python tools/prepare_maze.py   Everything is twice as big as shown."""
from prepare_art import *
def step(q,left):
    """Standing from the front -> one foot lifted: that leg gets shorter below the shorts and a little darker."""
    h,w=q.shape[:2]; y=int(h*.70); o=q.copy(); xs=np.where((q[int(h*.9):,:,3]>60).any(0))[0]; m=(xs.min()+xs.max())//2; a,b=(0,m) if left else (m,w)
    leg=q[y:,a:b]; n=int((h-y)*.80); s=np.dstack([np.asarray(Image.fromarray(leg[...,i]).resize((b-a,n),Image.LANCZOS)) for i in range(4)]).copy()
    k=np.linspace(1,.80,n)[:,None,None]; s[...,:3]=(s[...,:3]*k).astype(np.uint8); o[y:,a:b]=0; o[y:y+n,a:b]=s; return o
def fit(qs,px): s=px/np.median([q.shape[0] for q in qs]); return [resize(q,s) for q in qs]
def unglow(q):
    """The painted halo of the torch: soft orange-pink pixels go, flame and wood stay."""
    c=q[...,:3].astype(int); r,g,b=c[...,0],c[...,1],c[...,2]; halo=(r>200)&(b>95)&(g>70)&(r-g>50)&(np.abs(g-b)<75)
    h,w=q.shape[:2]; lab=label(halo); ids,cnt=np.unique(lab[halo],return_counts=True)
    keep=np.zeros((h,w),bool)
    for i,n in zip(ids,cnt):
        if n>250: keep|=lab==i
    X=np.arange(w)[None,:]; keep=dilate(keep,2)&(X>w*.55); o=q.copy(); o[...,3]=np.where(keep&((r>170)&(b>60)),0,o[...,3]); return o
def chars():
    side=fit(cut("r4_top_side*",4,2)[4:],212); w=cut("r4_top_walk*",4,2); f=resize(w[1],212/w[1].shape[0]); back=[resize(q,212/w[5].shape[0]) for q in w[4:]]
    act=[resize(q,212/w[1].shape[0]*w[1].shape[0]/cut("r4_top_act*",4,2)[0].shape[0]) for q in cut("r4_top_act*",4,2)]
    atlas([f,step(f,True),f,step(f,False),back[1],back[0],back[3],back[2]]+side+act,272,256,8,"maze/bimo.png",244)
    poses=cut("r4_top_villains*",4,3)
    for r,n in enumerate(["guard","thief","chaser"]):
        q=cut(f"r4_top_{n}*",4,3); 
        if n=="guard": q=[unglow(x) for x in q]; q[3]=q[1]
        px={"guard":226,"thief":224,"chaser":222}[n]
        atlas(fit(q[:4],px)+fit(q[4:8],px)+fit(q[8:],px)+fit(poses[r*4:r*4+4],px),272,256,8,f"maze/{n}.png",244)
def things():
    for n,q in zip(["fruit","satay","batik","noodle","crates","sacks","bricks","pots"],cut("r4_top_stalls*",4,2,40)): save(resize(q,{"crates":.80,"sacks":.80,"bricks":.80,"pots":.80}.get(n,1.14)),f"maze/{n}.png")
    big={"table":1.0,"barrel":.85,"laundry":1.0,"gate":1.35,"gate_open":1.35,"lantern":1.0,"map":.55,"tube":.45,"gong":.95,"cat":.65,"puddle":.85,"clay":.75}
    for n,q in zip(big,cut("r4_top_props*",4,3,40)):
        if n=="map": c=q[...,:3].astype(int); glow=((c[...,0]>225)&(c[...,2]>c[...,1]-40)&(c[...,0]-c[...,1]>45)); q=q.copy(); q[...,3]=np.where(dilate(glow,2)&(c[...,0]>200)&(c[...,0]-c[...,1]>25),0,q[...,3])
        save(resize(q,big[n]),f"maze/{n}.png")
    f=np.asarray(Image.open(src("r4_top_floor*")).convert("RGB")).astype(np.float32); h,w=f.shape[:2]; m=110      # seam: fade the edge over the opposite one
    k=np.linspace(0,1,m)[None,:,None]; g=f[:,:w-m].copy(); g[:,:m]=g[:,:m]*k+f[:,w-m:]*(1-k); k=np.linspace(0,1,m)[:,None,None]; o=g[:h-m].copy(); o[:m]=o[:m]*k+g[h-m:]*(1-k)
    Image.fromarray(o.clip(0,255).astype(np.uint8)).resize((768,512),Image.LANCZOS).save(os.path.join(OUT,"maze/floor.png")); print("floor")
def mask():
    a=np.asarray(Image.open(os.path.join(OUT,"maze/bimo.png"))).astype(np.float32); r,g,b,al=[a[...,i] for i in range(4)]; M=np.zeros(a.shape[:2]+(3,),np.uint8)
    red=(al>60)&(r>58)&(g<r*.46)&(b<r*.46); cream=(al>60)&(r>120)&(g>r*.76)&(b>r*.50)&(b<r*.90)
    for f in range(20):
        y0,x0=f//8*256,f%8*272; s=np.s_[y0:y0+256,x0:x0+272]; ys=np.where((al[s]>60).any(1))[0]; t,h=ys.min(),ys.max()-ys.min()
        for ch,m in((0,red[s]),(1,cream[s])):
            L=label(m); ids,n=np.unique(L[L>0],return_counts=True)
            for i,c in zip(ids,n):
                yy=(np.where(L==i)[0].mean()-t)/h
                if c<60 or (ch==0 and c<260 and .26<yy<.42 and f in(16,17,18,15)) or (ch==1 and (yy<(.60 if f!=17 else .70) or c<150)): continue
                M[s][...,ch][L==i]=255
    Image.fromarray(M).save(os.path.join(OUT,"maze/bimo_mask.png"))
if __name__=="__main__": chars(); mask(); things()
