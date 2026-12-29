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
def climb(q,n=8):
    h,w=q.shape[:2]; mid=78.0
    left=[(47,140),(45,152),(42,170),(39,186),(33,200),(30,222),(27,240),(29,276),(-9,276),(-9,140)]; right=[(2*mid-x,y) for x,y in left]
    yy,xx=np.mgrid[:h,:w]; arms=[poly(q.shape,left),poly(q.shape,right)]; legs=yy>=300; solid=biggest(q,~arms[0]&~arms[1])
    tight=[(x-(4 if 165<y<235 else 0),y) for x,y in left]; arms=[biggest(q,poly(q.shape,p)) for p in(tight,[(2*mid-x,y) for x,y in tight])]
    cuff=[yy-(198+(xx-38)*.52),yy-(198+((2*mid-xx)-38)*.52)]                    # below the white hem of the sleeve
    out=[]
    for i in range(n):
        cv=Image.new("RGBA",(W*K,H*K)); hand=[cycle(i/n),cycle(i/n+.5)]; foot=[hand[1],hand[0]]
        lean=(hand[1]-hand[0])*math.radians(3.0); body=np.vstack([turn((mid,250),(X+mid,Y+250),lean),[0,0,1]])
        for s in(0,1):
            sg=-1 if s==0 else 1; e=1-abs(2*hand[s]-1)
            sh=np.array([mid+sg*37,160.0]); el=np.array([mid+sg*53,197.0]); ha=np.array([mid+sg*62,252.0])
            at=(body@np.append(sh,1))[:2]; to=np.array([X+mid+sg*(80+6*e),Y+148-80*hand[s]])                      # where the fist holds
            a,b=np.linalg.norm(el-sh),np.linalg.norm(ha-el); d=to-at; L=min(np.linalg.norm(d),a+b-.5); base=math.atan2(d[1],d[0])
            k=math.acos(np.clip((a*a+L*L-b*b)/(2*a*L),-1,1)); u=base-sg*-1*k                                   # the elbow points outwards and down
            elbow=at+a*np.array([math.cos(u),math.sin(u)]); v=math.atan2(*(to-elbow)[::-1])
            fore=part(q,arms[s]&(cuff[s]>-7)); up=part(q,arms[s]&(cuff[s]<=0))
            put(cv,fore,turn(el,elbow,v-math.atan2(*(ha-el)[::-1]))); put(cv,up,turn(sh,at,u-math.atan2(*(el-sh)[::-1])))
        for s in(0,1):
            sg=-1 if s==0 else 1; side=(xx<79) if s==0 else (xx>=79); f=foot[s]
            put(cv,part(q,legs&side),turn((mid,300),(X+mid+sg*7*f,Y+300-44*f),0))
        for s in(0,1):
            side=(xx<79) if s==0 else (xx>=79); f=foot[s]; m=turn((mid,262),(X+mid,Y+262),0,1+.07*f,1-.30*f)
            put(cv,part(q,solid&side&(yy>=258)&(yy<312)&~((yy>=309)&legs)),m)
        put(cv,part(q,solid&(yy<264)),body[:2])
        out.append(resize(np.asarray(cv),1/K))
    return out
CELLS=[4,5,6,7,20,21,22,23]              # free places in maze/bimo.png (8 x 3 cells of 272 x 256, feet on 244)
def into_atlas(q,scale):
    p=os.path.join(OUT,"maze/bimo.png"); A=np.asarray(Image.open(p).convert("RGBA")).copy()
    if A.shape[0]<768: raise SystemExit("bimo.png needs 3 rows")
    heads=[]
    for i,(c,f) in enumerate(zip(CELLS,climb(q))):
        f=resize(f,scale); y,x=c//8*256,c%8*272; A[y:y+256,x:x+272]=0; h,w=f.shape[:2]; x0=round(136-(X+78)*scale); A[y+244-h:y+244,x+x0:x+x0+w]=f
        lean=(cycle(i/8+.5)-cycle(i/8))*math.radians(3.0); b=turn((78,250),(X+78,Y+250),lean)@np.array([78,88,1])
        heads.append(f"{c}: [{x0+b[0]*scale:.0f}, {244-(H-b[1])*scale+6:.0f}, {math.degrees(lean):.1f}]")
    save(A,"maze/bimo.png"); print("HEADS:",", ".join(heads))
if __name__=="__main__":                       # only the ladder pictures again, then the mask of the clothes
    from prepare_maze import mask
    b=cut("r4_top_walk*",4,2)[5]; into_atlas(b,212/b.shape[0]); mask()
