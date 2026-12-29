"""Cuts the painted source sheets (art_source/*.jpg, magenta background) into game pictures.
Run: python tools/prepare_art.py   (needs Pillow + numpy)"""
import glob, os
import numpy as np
from PIL import Image
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC=os.path.join(ROOT,"art_source"); OUT=os.path.join(ROOT,"assets")

def src(key):
    hits=glob.glob(os.path.join(SRC,key)); assert len(hits)==1,(key,hits); return hits[0]
def smooth(a,b,x):
    t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def dilate(m,n=1):
    for _ in range(n):
        p=np.pad(m,1); m=p[1:-1,1:-1]|p[:-2,1:-1]|p[2:,1:-1]|p[1:-1,:-2]|p[1:-1,2:]
    return m
def key(img):
    """Magenta -> alpha; edge pixels take the colour of the solid paint beside them (no pink fringe)."""
    a=np.asarray(img.convert("RGB")).astype(np.float32)
    mag=np.minimum(a[...,0],a[...,2])-a[...,1]
    bg=np.median(mag[:6]); k=mag/bg
    alpha=1-smooth(.10,.62,k)
    solid=alpha>.97
    solid&=~dilate(~solid,1)
    col=a.copy(); known=solid.copy()
    for _ in range(7):                       # grow solid colours outwards over the soft edge
        acc=np.zeros_like(col); n=np.zeros(known.shape,np.float32)
        for dy,dx in((0,1),(0,-1),(1,0),(-1,0),(1,1),(-1,-1),(1,-1),(-1,1)):
            kk=np.roll(known,(dy,dx),(0,1)); acc+=np.roll(col,(dy,dx),(0,1))*kk[...,None]; n+=kk
        new=(~known)&(n>0); col[new]=(acc[new]/n[new][:,None]); known|=new
    spill=np.maximum(0,np.minimum(col[...,0],col[...,2])-col[...,1]-8)*(~solid)
    col[...,0]-=spill; col[...,2]-=spill
    return np.dstack([np.clip(col,0,255),alpha*255]).astype(np.uint8)
def label(m):
    h,w=m.shape; lab=np.zeros((h,w),np.int32); par=[0]
    def find(x):
        while par[x]!=x: par[x]=par[par[x]]; x=par[x]
        return x
    prev=[]
    for y in range(h):
        d=np.diff(np.concatenate(([0],m[y].astype(np.int8),[0]))); s=np.where(d==1)[0]; e=np.where(d==-1)[0]; cur=[]
        for a,b in zip(s,e):
            l=0
            for (pa,pb,pl) in prev:
                if pa<b+1 and pb>a-1:
                    r=find(pl)
                    if l==0: l=r
                    elif r!=l: par[max(r,l)]=min(r,l); l=min(r,l)
            if l==0: l=len(par); par.append(l)
            lab[y,a:b]=l; cur.append((a,b,l))
        prev=cur
    root=np.array([find(i) for i in range(len(par))]); return root[lab]
def cut(name,cols,rows,min_px=130,box=None):
    """Every painted shape goes to the grid cell its centre is in. Returns trimmed RGBA pictures."""
    im=Image.open(src(name)); im=key(im.crop(box) if box else im); h,w=im.shape[:2]; lab=label(im[...,3]>40)
    cells=[np.zeros((h,w),bool) for _ in range(cols*rows)]
    ids,cnt=np.unique(lab,return_counts=True)
    for i,c in zip(ids,cnt):
        if i==0 or c<min_px: continue
        m=lab==i; ys,xs=np.where(m)
        cx,cy=(xs.min()+xs.max())/2,(ys.min()+ys.max())/2
        cells[min(rows-1,int(cy*rows/h))*cols+min(cols-1,int(cx*cols/w))]|=m
    out=[]
    for m in cells:
        q=im.copy(); q[...,3]=np.where(dilate(m,2),q[...,3],0)
        ys,xs=np.where(q[...,3]>20); assert len(ys),name
        out.append(q[ys.min():ys.max()+1,xs.min():xs.max()+1])
    return out
def resize(q,s):
    p=q.astype(np.float32); p[...,:3]*=p[...,3:]/255      # premultiplied: no dark or pink rim
    size=(max(1,round(q.shape[1]*s)),max(1,round(q.shape[0]*s)))
    r=np.dstack([np.asarray(Image.fromarray(p[...,i]).resize(size,Image.LANCZOS)) for i in range(4)])
    a=np.clip(r[...,3:],0,255); r[...,:3]=np.where(a>0,r[...,:3]*255/np.maximum(a,1),0)
    return np.dstack([np.clip(r[...,:3],0,255),a]).astype(np.uint8)
def save(q,path):
    p=os.path.join(OUT,path); os.makedirs(os.path.dirname(p),exist_ok=True)
    Image.fromarray(q).save(p); print(path,q.shape[1],"x",q.shape[0])
def head_x(q):
    h=q.shape[0]; xs=np.where((q[:int(h*.36),:,3]>60).any(0))[0]; return (xs.min()+xs.max())/2
def atlas(frames,cw,ch,cols,path,base,anchor="head"):
    rows=-(-len(frames)//cols); A=np.zeros((ch*rows,cw*cols,4),np.uint8)
    for i,q in enumerate(frames):
        h,w=q.shape[:2]
        ax={"head":head_x(q),"mid":w/2}[anchor] if isinstance(anchor,str) else anchor[i]
        x=int(round(cw/2-ax)); y=(ch-h)//2 if base is None else base-h
        x=min(max(x,0),cw-w); assert w<=cw and y>=0,(path,i,w,h)
        r,c=divmod(i,cols); A[r*ch+y:r*ch+y+h,c*cw+x:c*cw+x+w]=q
    save(A,path)
def darken_leg(q,side,top=.70,f=.66):
    """The far leg is the darker one: shades one leg (skin + sandal, not the cream shorts)."""
    q=q.copy(); h,w=q.shape[:2]; c=q[...,:3].astype(np.float32)
    cream=(c[...,2]>125)&(c[...,0]-c[...,2]<85)
    red=(c[...,0]>150)&(c[...,1]<85)
    m=np.zeros((h,w),bool); m[int(h*top):]=True
    m&=~cream&~red&(q[...,3]>0)
    xs=np.arange(w)[None,:]; body=np.where((q[int(h*.45):int(h*.6),:,3]>60).any(0))[0]
    mid=head_x(q)
    m&=(xs>mid) if side=="front" else (xs<=mid)
    q[...,:3]=np.where(m[...,None],c*f,c).astype(np.uint8); return q

def bimo():
    idle=cut("Boy_character_pose_sprite_sheet_31967825*",4,2); act=cut("*c53c2e9e*",4,2); act2=cut("*fd0f513f*",4,2)
    run=cut("*8e8d6a41*",4,2)
    H=212.0
    s=H/idle[0].shape[0]; sr=H/392.0*1.0
    sa=H/act[7].shape[0]
    f=[idle[0],idle[2],idle[3],idle[4],idle[5],idle[6],idle[7]]; f=[resize(q,s) for q in f]
    f+=[resize(act[i],sa) for i in(0,1,2,3,4,5)]
    f+=[resize(act2[6],sa),resize(act[7],sa),resize(idle[1],s)]
    r=[resize(q,sr) for q in run[:4]]
    # one half of the run is the painted one (near leg reaches), the other half shades the front leg = far leg reaches
    half1=[r[0],darken_leg(r[1],"back",.72),darken_leg(r[2],"front",.66),darken_leg(r[3],"front",.68)]
    half2=[darken_leg(r[0],"front",.68),r[1],darken_leg(r[2],"back",.72),darken_leg(r[3],"back",.72,.85)]
    f+=half1+half2
    atlas(f,272,256,8,"chars/bimo.png",248)          # then outfit_mask.py and plant_feet.py
def enemies():
    c=cut("Rooster_enemy*",4,2); w=cut("Rooster_walking*",4,1); s=.52; sw=s*.64
    w=[resize(q,sw) for q in w]
    def leg(q,side,f=.62):
        q=q.copy(); h,wd=q.shape[:2]; k=q[...,:3].astype(np.float32); m=np.zeros((h,wd),bool); m[int(h*.74):]=True
        yel=(k[...,0]>130)&(k[...,1]>95)&(k[...,2]<110); m&=yel; x=np.arange(wd)[None,:]; m&=(x>wd*.56) if side=="front" else (x<=wd*.56)
        q[...,:3]=np.where(m[...,None],k*f,k).astype(np.uint8); return q
    seq=[leg(w[0],"front"),leg(w[3],"back"),leg(w[2],"back"),w[1]]
    atlas(seq+[resize(q,s) for q in c[4:]],208,200,4,"chars/chicken.png",192,"mid")
    m=cut("Macaque*",4,2); n=[resize(q,.56*.62) for q in cut("Monkey_running*",4,1)]
    def mleg(q):
        q=q.copy(); h,wd=q.shape[:2]; k=q[...,:3].astype(np.float32); mm=np.zeros((h,wd),bool); mm[int(h*.8):]=True; mm&=np.arange(wd)[None,:]>wd*.62
        q[...,:3]=np.where(mm[...,None],k*.72,k).astype(np.uint8); return q
    atlas([n[0],n[1],mleg(n[2]),n[3]]+[resize(q,.56) for q in m[4:]],208,200,4,"chars/monkey.png",192,"mid")
    d=[resize(q,.5) for q in cut("Durian_fruit*",2,2)]
    atlas(d,212,180,4,"chars/durian.png",None,"mid")
    b=cut("*461d39c9*",3,2)+cut("*b746b5e4*",3,2)
    atlas([resize(q,.92) for q in b],400,360,4,"chars/boss.png",350,"mid")
def no_glow(q):
    """Removes a painted glow: everything outside the dark outline that is connected to the picture edge."""
    q=q.copy(); p=np.pad(q,((2,2),(2,2),(0,0))); c=p[...,:3].astype(int); dark=(c.max(-1)<120)&(p[...,3]>120)
    out=np.zeros(dark.shape,bool); out[0]=out[-1]=True; out[:,0]=out[:,-1]=True; free=~dark
    while True:
        n=dilate(out,1)&free|out
        if (n==out).all(): break
        out=n
    pink=(np.minimum(c[...,0],c[...,2])-c[...,1]>4)&(c.max(-1)>120)
    p[...,3]=np.where(out|pink,0,p[...,3]); return p[2:-2,2:-2]
def world():
    names={"Platform_game_sprite_sheet_layout_1ccd30de*":["raft","planks","palm","banana","bush","fence","jar","sign"],
     "Platform_game_sprite_sheet_layout_6417b536*":["awning_old","crate","cart","fruit","sacks","lantern","flags","stool"],
     "Sprite_sheet_for_platform_game*":["isle","ropebridge","pillar","fern","bamboo","guardian","mushroom","spikes"]}
    skip={"raft","planks","awning_old","isle","ropebridge"}
    for k,ns in names.items():
        for n,q in zip(ns,cut(k,4,2)):
            if n=="mushroom": q=no_glow(q)
            if n not in skip: save(resize(q,.8 if n not in("palm","banana","pillar","guardian","cart","bamboo") else 1.0),f"world/{n}.png")
    for n,q in zip(["p_bamboo","p_wood","p_awning","p_shelf","p_moss","p_stone","p_grass","p_stone2"],cut("Floating_game*",2,4)): save(resize(q,.62),f"world/{n}.png")
    for n,q in zip(["coin","chest","chest_open","sambal","spring","angklung","heart","gem"],cut("Collectible*",4,2)): save(resize(no_glow(q) if n=="gem" else q,.5),f"ui/{n}.png")
    im=key(Image.open(src("Platform_game_objects*"))); H,W=im.shape[:2]; top=int(H*(545-24)/600)
    im[top:,:,3]=0
    for n,a,b in(("pole",90,190),("pole_flag",255,434),("gate",440,870)):
        q=im[:,int(a*W/894):int(b*W/894)]; ys,xs=np.where(q[...,3]>20); save(resize(q[ys.min():ys.max()+1,xs.min():xs.max()+1],.62 if n!="gate" else .72),f"world/{n}.png")
    q=key(Image.open(src("Game_logo*"))); ys,xs=np.where(q[...,3]>20); save(resize(q[ys.min():ys.max()+1,xs.min():xs.max()+1],.75),"ui/logo.png")
def ground():
    im=key(Image.open(src("Three_layered*"))); solid=(im[...,3]>200).mean(1)>.93
    d=np.diff(np.concatenate(([0],solid.astype(int),[0]))); s=np.where(d==1)[0]; e=np.where(d==-1)[0]
    rows=[(a,b) for a,b in zip(s,e) if b-a>60]; assert len(rows)==3,rows
    for (a,b),n,band in zip(rows,("kampung","pasar","hutan"),(.46,.42,.40)):
        up=26; q=im[a-up:b-6].copy(); q=q[:,4:-4]
        q=resize(q,.8); up=int(up*.8); h=q.shape[0]; start=up+int((h-up)*band); body=q[start:].copy(); body[...,3]=255; q[up+3:,:,3]=255
        parts=[q]; flip=True; tot=h
        while tot<460: parts.append(body[::-1] if flip else body); tot+=body.shape[0]; flip=not flip
        t=np.concatenate(parts)[:448].astype(np.float32)
        y=np.arange(448)[:,None,None]; t[...,:3]*=1-.55*np.clip((y-110)/330,0,1)
        t=np.concatenate([t,t[:,::-1]],1).astype(np.uint8); t=t[:,:t.shape[1]//4*4]
        save(t,f"world/ground_{n}.png"); print("  surface y",up)
def back():
    for k,n in(("Indonesian_countryside*","kampung_far"),("Indonesian_town*","pasar_far"),("Tropical_jungle*","hutan_far")):
        Image.open(src(k)).convert("RGB").save(os.path.join(OUT,"world",f"bg_{n}.png"))
    for k,n in(("Traditional*","kampung_mid"),("Indonesian_market*","pasar_mid"),("Jungle_game*","hutan_mid")):
        q=key(Image.open(src(k))); q=q[:, 3:-3]; q[-6:]=q[-7]; ys=np.where((q[...,3]>20).any(1))[0]; save(q[ys.min():],f"world/bg_{n}.png")
    Image.open(src("Illustrated*")).convert("RGB").save(os.path.join(OUT,"ui/map.png")); Image.open(src("Boy_leaping*")).convert("RGB").save(os.path.join(OUT,"ui/menu.png"))
def icon():
    # app icon: Bimo's happy face on a sunny round
    im=Image.open(os.path.join(OUT,"chars/bimo.png")).crop((272*2+0,256,272*3,512)); ic=Image.new("RGBA",(512,512),(36,168,190,255))
    from PIL import ImageDraw
    d=ImageDraw.Draw(ic); d.ellipse((46,46,466,466),fill=(255,205,70,255)); d.ellipse((70,70,442,442),fill=(255,226,120,255))
    b=im.resize((int(272*2.5),int(256*2.5)),Image.LANCZOS); bb=b.getbbox(); b=b.crop(bb); ic.alpha_composite(b,((512-b.width)//2,30),(0,0,b.width,min(b.height,482))); ic.save(os.path.join(OUT,"ui/icon.png"))
if __name__=="__main__": bimo(); enemies(); world(); ground(); back(); icon()
