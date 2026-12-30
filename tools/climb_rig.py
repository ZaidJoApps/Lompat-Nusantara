"""Bimo on a ladder, made from the one painting of his back: the arms are taken off, bent at the elbow and reach up in turn,
the legs step. Eight pictures = one full cycle (both hands pulled once). Used by prepare_maze.py."""
from prepare_art import *
from PIL import ImageDraw
import math
K=2; W,H=320,412; X,Y=81,44               # works twice as big; where the painting lies on the canvas
def poly(shape,pts):
    m=Image.new("L",(shape[1],shape[0]),0); ImageDraw.Draw(m).polygon(pts,fill=255); return np.asarray(m)>0
def part(q,m): o=q.copy(); o[...,3]=np.where(m,o[...,3],0); return o
def biggest(q,m):
    """Only the largest piece of the cut: no crumbs of the backpack or of the old edge."""
    L=label(m&(q[...,3]>90)); ids,c=np.unique(L[L>0],return_counts=True); return dilate(L==ids[c.argmax()],2)&m
def put(cv,q,m):
    """Lays q on the canvas; m = 2x3 matrix, painting -> canvas pixels."""
    a=np.vstack([np.array(m,float)*K,[0,0,1]]); inv=np.linalg.inv(a)
    cv.alpha_composite(Image.fromarray(q).convert("RGBa").transform(cv.size,Image.AFFINE,tuple(inv[:2].ravel()),Image.BICUBIC).convert("RGBA"))
def turn(pivot,to,ang,sx=1.0,sy=1.0):
    c,s=math.cos(ang),math.sin(ang); a=np.array([[c*sx,-s*sy],[s*sx,c*sy]]); t=np.array(to)-a@np.array(pivot); return np.column_stack([a,t])
def ease(t): return t*t*(3-2*t)
def cycle(p):                                 # 1 = high, 0 = low: pulls evenly, then reaches up quicker
    p%=1.0; return 1-p/.6 if p<.6 else ease((p-.6)/.4)
# Where the joints lie in each painting (left side; the right one is its mirror about `mid`), in its own pixels. k = to Bimo's size.
# cuff: x, y, slope of the line where the lower arm begins; legs = below the trousers; waist = top of the trousers; shrink = lifted trouser leg
FIG={"bimo":{"k":1.0,"mid":78.0,"sh":(37,160),"el":(53,197),"ha":(62,252),"arm":[(47,140),(45,152),(42,170),(39,186),(33,200),(30,222),(27,240),(29,276),(-9,276),(-9,140)],
        "tight":[(47,140),(45,152),(38,170),(35,186),(29,200),(26,222),(27,240),(29,276),(-9,276),(-9,140)],"cuff":(38,198,.52),"legs":300,"waist":262,"shrink":.30,"lift":44,"head":88},
    "golden":{"k":.52,"mid":158.0,"sh":(76,297),"el":(105,364),"ha":(120,480),"arm":[(102,258),(92,285),(78,310),(72,345),(74,380),(76,392),(72,420),(65,450),(62,515),(-9,515),(-9,258)],
        "cuff":(35,347,.5),"round":(23,(214,134,92,255)),"legs":583,"waist":462,"shrink":.24,"lift":42,"head":160},
    "guardian":{"k":.52,"mid":161.0,"sh":(86,292),"el":(113,366),"ha":(125,470),"arm":[(78,264),(77,300),(76,380),(76,450),(62,458),(62,510),(-9,510),(-9,264)],
        "cuff":(48,362,.35),"round":(25,(37,112,62,255)),"out":0,"legs":560,"waist":452,"shrink":0.0,"lift":38,"head":140},
    "garuda":{"k":.52,"mid":217.0,"sh":(66,318),"el":(105,408),"ha":(122,500),"arm":[(60,356),(95,372),(128,392),(154,386),(150,402),(132,425),(120,475),(118,532),(50,532),(50,356)],
        "cuff":(100,404,.35),"legs":592,"waist":470,"shrink":.24,"lift":42,"head":190,
        "wing":[(0,175),(40,195),(136,272),(140,300),(152,318),(180,322),(203,345),(196,372),(180,392),(150,388),(120,390),(60,358),(0,330)]},
    # villains (r4_top_*): one good arm and one straight leg are painted, both are mirrored. frame, leg = which picture / which side of it
    "guard":{"k":1.5625,"mid":82.0,"sh":(48,94),"el":(65,129),"ha":(67,172),"arm":[(33,74),(28,90),(33,115),(35,132),(33,142),(30,150),(30,188),(-9,188),(-9,74)],"cuff":(18,131,.4),"round":(16,(232,214,170,255)),
        "legs":222,"waist":178,"shrink":.35,"lift":36,"frame":3,"leg":1,"drop":[(121,147),(170,147),(170,196),(121,196)],"W":440,"hx":92,"up":112},
    "thief":{"k":1.507,"mid":62.0,"sh":(29,108),"el":(41,130),"ha":(52,171),"arm":[(40,96),(38,118),(34,135),(30,150),(25,186),(-9,186),(-9,96)],"cuff":(22,129,.7),
        "legs":203,"waist":168,"shrink":.24,"lift":40,"frame":0,"leg":0,"drop":[(88,96),(90,118),(103,134),(109,136),(113,150),(112,160),(108,170),(100,176),(100,190),(135,190),(135,90)],"keep":[(76,164),(113,164),(108,172),(100,177),(76,179)],"W":440,"hx":82,"up":82},
    "chaser":{"k":1.523,"mid":94.0,"sh":(57,82),"el":(77,123),"ha":(76,163),"arm":[(46,60),(47,85),(46,105),(42,118),(37,145),(35,184),(-9,184),(-9,60)],"cuff":(16,122,.25),"round":(19,(229,162,122,255)),
        "legs":220,"waist":158,"shrink":.35,"lift":36,"frame":0,"leg":1,"W":440,"hx":96,"up":112}}
def mirror(q,mid):
    """The other half of the figure: column x -> 2 * mid - x (the picture is first made 2 * mid + 1 wide)."""
    n=int(2*mid)+1; o=np.zeros((q.shape[0],n,4),np.uint8); k=min(n,q.shape[1]); o[:,:k]=q[:,:k]; return o,o[:,::-1].copy()
def villain(q,who):
    """-> body with two straight legs and no arms, and a picture with the good arm on both sides."""
    F=FIG[who]; mid=F["mid"]; q,m=mirror(q,mid); yy,xx=np.mgrid[:q.shape[0],:q.shape[1]]; hand=poly(q.shape,F["arm"]); other=hand[:,::-1]
    arm=np.where(hand[...,None],q,0)+np.where((other&~hand)[...,None],m,0)
    off=hand|(other if "keep" not in F else False); body=q.copy(); body[...,3][off]=0
    if "drop" in F: body[...,3][poly(q.shape,F["drop"])]=0
    good=xx>=mid if F["leg"] else xx<=mid; low=yy>=F["waist"]-2; keep=poly(q.shape,F["keep"]) if "keep" in F else np.zeros(low.shape,bool); src=body.copy(); src[...,3][keep]=0; back=src[:,::-1]
    body=np.where((low&~keep)[...,None],np.where(good[...,None],src,back),body); return body.astype(np.uint8),arm.astype(np.uint8)
def capsule(cv,a,b,r,col,ink,lw):
    d=ImageDraw.Draw(cv)
    for R,c in((r+lw,ink),(r,col)):
        d.line((*(a*K),*(b*K)),fill=c,width=round(2*R*K))
        for p in(a,b): d.ellipse((*((p-R)*K),*((p+R)*K)),fill=c)
def climb(q,n=8,who="bimo",arm=None):
    F=FIG[who]; z=F["k"]; h,w=q.shape[:2]; mid=F["mid"]; W=F.get("W",320); ox,oy=(X+78 if W==320 else W/2),H-h*z          # the middle and the soles stay in one place for everybody
    P=lambda x,y: np.array([ox+(x-mid)*z,oy+y*z]); mir=lambda pts: [(2*mid-x,y) for x,y in pts]
    yy,xx=np.mgrid[:h,:w]; rough=[poly(q.shape,F["arm"]),poly(q.shape,mir(F["arm"]))]; legs=yy>=F["legs"]; rest=~rough[0]&~rough[1]; wings=[]
    if "wing" in F:                                        # folded down on the ladder, else they hide the hands
        wings=[poly(q.shape,F["wing"]),poly(q.shape,mir(F["wing"]))]; rest&=~wings[0]&~wings[1]; wings=[part(q,biggest(q,m)) for m in wings]
        c=q[...,:3].astype(int); skin=(c[...,0]>185)&(c[...,2]>75)&(yy>330)&(yy<430); rest&=~dilate(skin,3)
    solid=biggest(q,rest if arm is None else q[...,3]>0); keep=poly(q.shape,F["keep"]) if "keep" in F else False; aq=q if arm is None else arm; t=F.get("tight",F["arm"]); arms=[biggest(aq,poly(q.shape,t)),biggest(aq,poly(q.shape,mir(t)))]
    cx,cy,sl=F["cuff"]; cuff=[yy-(cy+(xx-cx)*sl),yy-(cy+((2*mid-xx)-cx)*sl)]; R=F.get("round")
    out=[]
    for i in range(n):
        cv=Image.new("RGBA",(W*K,H*K)); hand=[cycle(i/n),cycle(i/n+.5)]; foot=[hand[1],hand[0]]; hip=(mid,F["waist"]-12/z)
        lean=(hand[1]-hand[0])*math.radians(3.0); body=np.vstack([turn(hip,P(*hip),lean,z,z),[0,0,1]])
        for s in(0,1):
            sg=-1 if s==0 else 1; e=1-abs(2*hand[s]-1); J=lambda k: np.array([mid+sg*F[k][0],float(F[k][1])]); sh,el,ha=J("sh"),J("el"),J("ha")
            at=(body@np.append(sh,1))[:2]; to=np.array([ox+sg*(F.get("hx",80)+6*e),P(*sh)[1]-12-F.get("up",80)*hand[s]])                      # where the fist holds
            a,b=np.linalg.norm(el-sh)*z,np.linalg.norm(ha-el)*z; d=to-at; L=min(np.linalg.norm(d),a+b-.5); base=math.atan2(d[1],d[0])
            k=math.acos(np.clip((a*a+L*L-b*b)/(2*a*L),-1,1)); u=base+sg*k                                     # the elbow points outwards and down
            elbow=at+a*np.array([math.cos(u),math.sin(u)]); v=math.atan2(*(to-elbow)[::-1])
            fore=part(aq,arms[s]&(cuff[s]>(-1 if R else -7/z**.5))); up=part(aq,arms[s]&(cuff[s]<=(1 if R else 0)))
            if R: capsule(cv,elbow,elbow+.1,R[0]*z,R[1],(70,30,20,255),1.4)
            if wings: capsule(cv,at,elbow,11.5,(222,140,98,255),(92,38,24,255),1.6)
            put(cv,fore,turn(el,elbow,v-math.atan2(*(ha-el)[::-1]),z,z))
            if not wings: put(cv,up,turn(sh,at,u-math.atan2(*(el-sh)[::-1]),z,z))
        for s in(0,1):
            sg=-1 if s==0 else 1; side=(xx<mid+1) if s==0 else (xx>=mid+1); f=foot[s]
            put(cv,part(q,legs&side),turn((mid,F["legs"]),P(mid,F["legs"])+np.array([sg*F.get("out",7)*f,-F["lift"]*f]),0,z,z))
        for s in(0,1):
            side=(xx<mid+1) if s==0 else (xx>=mid+1); f=foot[s]; y=F["waist"]; m=turn((mid,y),P(mid,y),0,z*(1+(.07*f if F["shrink"] else 0)),z*(1-F["shrink"]*f))
            put(cv,part(q,solid&side&(yy>=y-4/z)&(yy<F["legs"]+9/z**.5)),m)
        if wings:                                          # the back under the wings
            c=[tuple((body@np.array([x,y,1]))[:2]*K) for x,y in((158,302),(276,302),(292,436),(146,436))]; d=ImageDraw.Draw(cv); d.polygon(c,fill=(152,44,42,255)); d.line(c+c[:1],fill=(80,26,24,255),width=4)
        put(cv,part(q,solid&((yy<F["waist"]+2/z)|keep)),body[:2])
        for s,m in enumerate(wings):
            sg=-1 if s==0 else 1; pv=(mid+sg*30,345); put(cv,m,turn(pv,(body@np.array([*pv,1]))[:2],lean+sg*math.radians(44+5*math.sin(i/n*2*math.pi*2)),z*.92,z*.92))
        out.append(resize(np.asarray(cv),1/K))
    return out
def head_at(i,who,scale,x0,n=8):
    F=FIG[who]; z=F["k"]; h={"bimo":368,"golden":681,"guardian":684,"garuda":706}[who]; oy=H-h*z; hip=(F["mid"],F["waist"]-12/z); lean=(cycle(i/n+.5)-cycle(i/n))*math.radians(3.0)
    b=turn(hip,(X+78,oy+hip[1]*z),lean,z,z)@np.array([F["mid"],F["head"],1]); return f"[{x0+b[0]*scale:.0f}, {244-(H-b[1])*scale+6:.0f}, {math.degrees(lean):.1f}]"
def skins():                                  # art_source/r6_skins_back.jpg -> maze/climb_<skin>.png, 8 cells in a row
    from prepare_art3 import no_pink
    k=212/368; x0=round(136-(X+78)*k)
    for who,q in zip(("garuda","golden","guardian"),cut("r6_skins_back*",3,1)):
        A=np.zeros((256,272*8,4),np.uint8)
        for i,f in enumerate(climb(no_pink(q),8,who)): f=resize(f,k); h,w=f.shape[:2]; A[244-h:244,i*272+x0:i*272+x0+w]=f
        save(A,f"maze/climb_{who}.png"); print(who,"HEADS:",", ".join(head_at(i,who,k,x0) for i in range(8)))
def villains():                               # art_source/r4_top_<villain>.jpg -> maze/climb_<villain>.png
    from prepare_maze import unglow
    from prepare_art3 import no_pink
    k=212/368
    for who in("guard","thief","chaser"):
        q=cut(f"r4_top_{who}*",4,3)[4+FIG[who]["frame"]]; b,a=villain(no_pink(q),who); A=np.zeros((256,272*8,4),np.uint8)
        for i,f in enumerate(climb(b,8,who,a)): f=resize(f,k); h,w=f.shape[:2]; x=136-w//2; A[244-h:244,i*272+x:i*272+x+w]=f
        save(A,f"maze/climb_{who}.png")
CELLS=[4,5,6,7,20,21,22,23]              # free places in maze/bimo.png (8 x 3 cells of 272 x 256, feet on 244)
def into_atlas(q,scale):
    p=os.path.join(OUT,"maze/bimo.png"); A=np.asarray(Image.open(p).convert("RGBA")).copy()
    if A.shape[0]<768: raise SystemExit("bimo.png needs 3 rows")
    heads=[]
    for i,(c,f) in enumerate(zip(CELLS,climb(q))):
        f=resize(f,scale); y,x=c//8*256,c%8*272; A[y:y+256,x:x+272]=0; h,w=f.shape[:2]; x0=round(136-(X+78)*scale); A[y+244-h:y+244,x+x0:x+x0+w]=f
        heads.append(f"{c}: "+head_at(i,"bimo",scale,x0))
    save(A,"maze/bimo.png"); print("HEADS:",", ".join(heads))
if __name__=="__main__":                       # only the ladder pictures again, then the mask of the clothes
    import sys; from prepare_maze import mask
    if "skins" in sys.argv or "villains" in sys.argv: (skins if "skins" in sys.argv else villains)(); sys.exit()
    b=cut("r4_top_walk*",4,2)[5]; into_atlas(b,212/b.shape[0]); mask()
