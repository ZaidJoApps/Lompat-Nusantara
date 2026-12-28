"""App icon from the game's own art. python tools/make_icon.py [design] [preview folder]
Master 1296 px = 108 dp, the size of an Android adaptive icon; the phone shows the middle 72 dp (864 px) in its own shape."""
import sys,os
import numpy as np
from PIL import Image,ImageDraw,ImageFilter
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); N=1296; C=N/2
yy,xx=np.mgrid[0:N,0:N].astype(float)
def rgb(h): return np.array([int(h[i:i+2],16) for i in(0,2,4)],float)
def grad(t,stops):
    o=np.zeros(t.shape+(3,))
    for i in range(3): o[...,i]=np.interp(t,[s[0] for s in stops],[rgb(s[1])[i] for s in stops])
    return o
def burst(cx,cy,stops,ray,n=11,power=.5,turn=.12):
    r=np.hypot(xx-cx,yy-cy); a=np.arctan2(yy-cy,xx-cx)+turn; im=grad(r/760,stops)
    w=np.clip(np.sin(a*n)*r/26*1.0,-1,1)*.5+.5; k=(w*power*np.clip(r/240,0,1))[...,None]
    return im*(1-k)+rgb(ray)*k
def img(a): return Image.fromarray(np.clip(a,0,255).astype(np.uint8)).convert("RGBA")
def shape(im,f,blur=0):
    l=Image.new("RGBA",(N*2,N*2)); f(ImageDraw.Draw(l)); l=l.resize((N,N),Image.LANCZOS)
    im.alpha_composite(l.filter(ImageFilter.GaussianBlur(blur)) if blur else l)
def P(p): return [(x*2,y*2) for x,y in p]
def coin(px):
    a=Image.open(R+"/art_source/r1_items.jpg").convert("RGB") if os.path.exists(R+"/art_source/r1_items.jpg") else None
    c=Image.open(R+"/assets/ui/coin.png").convert("RGBA"); c=c.crop(c.getbbox()); return c.resize((px,int(px*c.height/c.width)),Image.LANCZOS)
def grow(a,px):
    for _ in range(px//6): a=a.filter(ImageFilter.MaxFilter(13))
    return a.filter(ImageFilter.GaussianBlur(5)).point(lambda v:max(0,min(255,(v-100)*5)))
def stamp(layer,im,x,y,line=12,rim=20,rimc=(255,255,255),linec=(58,24,14)):
    a=Image.new("L",(N,N)); a.paste(im.getchannel("A"),(int(x),int(y)))
    big=grow(a,line+rim); sh=Image.new("RGBA",(N,N),(20,8,40,0)); s=Image.new("L",(N,N)); s.paste(big,(8,22)); sh.putalpha(s.filter(ImageFilter.GaussianBlur(20)).point(lambda v:v*.55)); layer.alpha_composite(sh)
    if rim and RIM: q=Image.new("RGBA",(N,N),rimc+(255,)); q.putalpha(big); layer.alpha_composite(q)
    if line: q=Image.new("RGBA",(N,N),linec+(255,)); q.putalpha(grow(a,line)); layer.alpha_composite(q)
    t=Image.new("RGBA",(N,N)); t.paste(im,(int(x),int(y))); layer.alpha_composite(t)
def star(im,x,y,r,c=(255,250,215,255)):
    p=[]
    for i in range(8): a=i*np.pi/4-np.pi/2; q=r if i%2==0 else r*.26; p.append((x+q*np.cos(a),y+q*np.sin(a)))
    shape(im,lambda d:d.ellipse([(x-r*.6)*2,(y-r*.6)*2,(x+r*.6)*2,(y+r*.6)*2],fill=c[:3]+(150,)),14); shape(im,lambda d:d.polygon(P(p),fill=c))
def volcano(im,dx,dy,dark,light,lava):
    top=560; q=Image.new("RGBA",(N,N)); _volcano(q,top,dark,light,lava); im.alpha_composite(q.transform((N,N),Image.AFFINE,(1,0,-dx,0,1,-dy)))
def _volcano(im,top,dark,light,lava):
    shape(im,lambda d:d.ellipse([(C+190-150)*2,(top-190)*2,(C+190+150)*2,(top+110)*2],fill=lava+(190,)),46)
    shape(im,lambda d:d.polygon(P([(300,N),(560,850),(735,top),(790,top+16),(845,top-4),(935,top),(1130,850),(N+80,N)]),fill=dark))
    shape(im,lambda d:d.polygon(P([(735,top),(790,top+16),(800,760),(740,980),(560,N),(300,N),(560,850)]),fill=light))
    shape(im,lambda d:d.polygon(P([(752,top+2),(790,top+16),(845,top-4),(915,top),(900,660),(880,620),(862,760),(838,650),(815,700),(790,640),(775,680)]),fill=lava+(255,)))
def hills(im,a,b):
    x=np.arange(-20,N+40,20); shape(im,lambda d:d.polygon(P([(q,930+40*np.sin(q/170)) for q in x]+[(N+40,N),(-20,N)]),fill=a)); shape(im,lambda d:d.polygon(P([(q,1010+34*np.sin(q/140+2)) for q in x]+[(N+40,N),(-20,N)]),fill=b))
def hero(h,turn=0):
    b=Image.open(R+"/art_source/icon_bimo.png").convert("RGBA"); b=b.resize((int(b.width*h/b.height),h),Image.LANCZOS); a=np.array(b).astype(float); m=a[...,:3].mean(-1,keepdims=True)
    a[...,:3]=np.clip((a[...,:3]-m)*1.16+m,0,255); a[...,:3]=np.clip((a[...,:3]-128)*1.06+134,0,255); b=Image.fromarray(a.astype(np.uint8)); return b.rotate(turn,Image.BICUBIC,expand=True) if turn else b
TEAL=[(0,"fff6b0"),(.26,"ffd84a"),(.44,"3ed3d6"),(1,"0a77b8")]; SUN=[(0,"fff9c8"),(.25,"ffd633"),(.6,"ff7a1c"),(1,"c9184a")]; NIGHT=[(0,"fff3a8"),(.22,"ffc531"),(.42,"c23bd0"),(1,"3a1580")]
def logo(fg,w,y):
    l=Image.open(R+"/assets/ui/logo.png").convert("RGBA"); l=l.crop(l.getbbox()); l=l.resize((w,int(w*l.height/l.width)),Image.LANCZOS); stamp(fg,l,(N-w)/2,y,0,12)
def h2(c,a=255): return tuple(int(v) for v in rgb(c))+(a,)
def kawung(im,c,dot,size=132,a=255):              # batik kawung: four palm-fruit ovals round a small cross
    for y in range(-1,int(N/size)+2):
        for x in range(-1,int(N/size)+2):
            for q in range(4):
                g=np.pi/4+q*np.pi/2; ex=[]; ix=[]
                for t in np.linspace(0,2*np.pi,26):
                    u,v=np.cos(t)*size*.30+size*.355,np.sin(t)*size*.175; ex.append((x*size+u*np.cos(g)-v*np.sin(g),y*size+u*np.sin(g)+v*np.cos(g)))
                    u,v=np.cos(t)*size*.13+size*.355,np.sin(t)*size*.035; ix.append((x*size+u*np.cos(g)-v*np.sin(g),y*size+u*np.sin(g)+v*np.cos(g)))
                KA.append((ex,ix))
    def f(d):
        for e,n in KA: d.polygon(P(e),fill=h2(c,a)); d.polygon(P(n),fill=h2(dot,a))
    shape(im,f); KA.clear()
KA=[]
def smooth(p,n=14):                               # closed Catmull-Rom curve
    p=np.array(p,float); o=[]
    for i in range(len(p)):
        a,b,c,d=p[i-1],p[i],p[(i+1)%len(p)],p[(i+2)%len(p)]
        for t in np.arange(n)/n: o.append(tuple(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3)))
    return o
def gunungan(im,cx,top,h):                        # the "kayon" of the wayang theatre: tree of life
    half=[(.0,.0),(.035,.06),(.10,.15),(.20,.27),(.33,.42),(.42,.57),(.43,.68),(.37,.78),(.27,.86),(.25,.93),(.27,1.0)]
    r=[(x*h,y*h) for x,y in half]
    def outline(k):
        c=.60*h; pts=[(cx+x*k,top+c+(y-c)*k) for x,y in r]+[(cx-x*k,top+c+(y-c)*k) for x,y in r[:0:-1]]; return smooth(pts)
    o=outline(1.0)
    shape(im,lambda d:d.polygon(P(outline(1.06)),fill=h2("ffdf6a",210)),40)
    def f(d):
        d.polygon(P(outline(1.035)),fill=h2("4a1408")); d.polygon(P(o),fill=h2("ffcf3f")); d.polygon(P(outline(.945)),fill=h2("7a1518")); d.polygon(P(outline(.90)),fill=h2("ffb92e")); d.polygon(P(outline(.80)),fill=h2("ffd65c")); d.polygon(P(outline(.62)),fill=h2("ffe894"))
        for q in outline(.972)[::5]: d.ellipse([q[0]*2-13,q[1]*2-13,q[0]*2+13,q[1]*2+13],fill=h2("8f1d12"))
        W=h2("a8321a"); y0=top+h
        d.polygon(P([(cx-24,y0),(cx-9,top+.20*h),(cx,top+.13*h),(cx+9,top+.20*h),(cx+24,y0)]),fill=W)
        for y,w in((.25,.05),(.33,.10),(.43,.15),(.54,.20),(.66,.215)):       # branches that curl, with leaves
            for s_ in(-1,1):
                b=[]; 
                for t in np.linspace(0,1,30): a=-np.pi/2+t*np.pi*1.75; q=w*h*(.62-.30*t); b.append(((cx+s_*(w*h*.62+q*np.sin(a)*1.0))*2,(top+y*h-q*np.cos(a)*.62+w*h*.10)*2))
                d.line(b,fill=W,width=int(15+w*60),joint="curve"); e=b[-1]; d.ellipse([e[0]-20,e[1]-20,e[0]+20,e[1]+20],fill=W)
    shape(im,f)
def mendung(im,x,y,k,cols,flip=1):                # batik mega mendung: a cloud in many bands
    lobes=[(-210,40,64),(-120,6,92),(0,-30,112),(120,2,88),(214,44,60),(60,52,78),(-60,56,76),(300,64,30),(-292,62,30),(360,72,14),(-346,70,14)]
    def f(d):
        for i,c in enumerate(cols):
            z=i*9.5
            for a,b,r in lobes:
                q=r-z
                if q>2: X=x+flip*a*k; Y=y+b*k; d.ellipse([(X-q*k*1.18)*2,(Y-q*k*.86)*2,(X+q*k*1.18)*2,(Y+q*k*.86)*2],fill=h2(c))
    shape(im,f)
LOGO=(610,656); RIM=True
BLUE=["ffffff","123a86","1d5cb8","2f86dc","5fb4f0","9fdcfa","e8fbff"]; RED=["fff3d0","8c1020","c4242a","ea4a35","ff8347","ffbc6b","fff0c0"]
def stupa(d,x,base,w,c,hole,lit):                 # bell stupa of Borobudur with its diamond holes
    q=lambda p,f:d.polygon(P(p),fill=f); h=w*.98; b=base
    q([(x-w*.62,b),(x-w*.62,b-w*.09),(x+w*.62,b-w*.09),(x+w*.62,b)],c); q([(x-w*.55,b-w*.09),(x-w*.55,b-w*.17),(x+w*.55,b-w*.17),(x+w*.55,b-w*.09)],lit); b-=w*.17
    bell=[(x-w*.5,b)]+[(x-w*.5*np.cos(t)**.62,b-h*.72*np.sin(t)) for t in np.linspace(.0,np.pi/2-.12,16)]; bell+=[(2*x-a,z) for a,z in bell[::-1]]; q(bell,c)
    q([(a if a<x else x+(a-x)*-.45,z) for a,z in bell],lit)
    for r,n in((.10,5),(.27,5),(.44,4)):
        for i in range(n): X=x+(i-(n-1)/2)*w*.175; Y=b-h*r; q([(X,Y-w*.07),(X+w*.052,Y),(X,Y+w*.07),(X-w*.052,Y)],hole)
    t=b-h*.72; q([(x-w*.15,t+w*.02),(x-w*.15,t-w*.10),(x+w*.15,t-w*.10),(x+w*.15,t+w*.02)],c); q([(x-w*.075,t-w*.10),(x-w*.03,t-w*.42),(x+w*.03,t-w*.42),(x+w*.075,t-w*.10)],c)
def logo(fg,w,y):
    l=Image.open(R+"/assets/ui/logo.png").convert("RGBA"); l=l.crop(l.getbbox()); l=l.resize((w,int(w*l.height/l.width)),Image.LANCZOS); stamp(fg,l,(N-w)/2,y,0,11)
def design(k):
    fg=Image.new("RGBA",(N,N)); n=(int(k)-1)%3; named=int(k)>3
    if n==0:                                      # gunungan on batik kawung
        bg=img(burst(648,560,[(0,"c9392a"),(.5,"8e1a1c"),(1,"4a0c18")],"c9392a",10,.0)); kawung(bg,"e0912a","7a1518",128,120)
        shape(bg,lambda d:d.ellipse([(C-430)*2,170*2,(C+430)*2,1040*2],fill=h2("ffb52e",150)),90); gunungan(bg,648,212 if not named else 206,900)
        size=(890,352,402) if not named else (800,376,335); c=(170,318,420) if not named else (150,338,372)
    if n==1:                                      # mega mendung clouds, golden sun
        bg=img(burst(648,520,[(0,"fff9c8"),(.22,"ffe05a"),(.34,"ffc02e"),(.40,"ff9d3a"),(1,"e8402a")],"fff0a0",12,.30))
        for x,y,z,f in((300,470,.80,1),(1010,400,.74,-1),(1060,700,.95,1),(250,790,.95,-1),(640,960,1.15,1),(1010,1040,1.0,-1),(270,1080,1.05,1)): mendung(bg,x,y,z,BLUE,f)
        size=(960,325,332) if not named else (860,348,262); c=(180,322,350) if not named else (160,345,300)
    if n==2:                                      # Borobudur and a volcano at sunrise
        bg=img(burst(560,640,[(0,"fffbd0"),(.24,"ffe25a"),(.55,"ff8a2a"),(1,"d42a4c")],"ffe98a",12,.45))
        shape(bg,lambda d:(d.polygon(P(smooth([(560,1000),(760,860),(900,640),(940,590),(1010,600),(1060,590),(1110,660),(1240,860),(1420,1000)])),fill=h2("a3365e")),d.ellipse([(925)*2,570*2,1075*2,615*2],fill=h2("ff7a2a"))))
        def f(d):
            for x,b,w in((960,930,150),(740,900,120)): stupa(d,x,b,w,h2("7c2a52"),h2("ffb04a"),h2("94385f"))
            stupa(d,370,960,300,h2("4d1840"),h2("ffc04a"),h2("7a2c56"))
            for y,x0,c1 in((940,-20,"5e1f49"),(990,-20,"4d1840"),(1050,-20,"3a1133")): d.rectangle([x0*2,y*2,(N+20)*2,N*2],fill=h2(c1)); d.rectangle([x0*2,y*2,(N+20)*2,(y+9)*2],fill=h2("a0476a"))
        shape(bg,f); size=(800,392,262,6) if not named else (800,398,238); c=(160,352,318) if not named else (140,384,316)
    him=hero(size[0],size[3] if len(size)>3 else 0)
    if named: q=np.array(him); q[max(0,(800 if n==2 else 900)-size[2]):,:,3]=0; him=Image.fromarray(q)      # nothing peeps out under the name
    stamp(fg,him,size[1],size[2],11,12); stamp(fg,coin(c[0]),c[1],c[2],9,8); star(fg,c[1]+c[0]*1.02,c[2]+8,28); star(fg,c[1]-4,c[2]+c[0]+4,20)
    if named: logo(fg,650,738) if n!=2 else logo(fg,LOGO[0],LOGO[1])
    return bg,fg
def full(k): b,f=design(k); b=b.copy(); b.alpha_composite(f); return b
def cut(im,kind,px):
    v=im.crop((216,216,1080,1080)); m=Image.new("L",(1728,1728)); d=ImageDraw.Draw(m)
    if kind=="o": d.ellipse([0,0,1727,1727],fill=255)
    elif kind=="r": d.rounded_rectangle([0,0,1727,1727],380,fill=255)
    else: d.rectangle([0,0,1727,1727],fill=255)
    v.putalpha(m.resize(v.size,Image.LANCZOS)); return v.resize((px,px),Image.LANCZOS)
def install(k):                                   # all icons the game and Android need
    global RIM
    b,f=design(k); a=b.copy(); a.alpha_composite(f); z=lambda im,px:im.resize((px,px),Image.LANCZOS)
    U=R+"/assets/ui/"; z(b.convert("RGB"),432).save(U+"icon_back.png"); z(f,432).save(U+"icon_front.png"); cut(a,"s",512).convert("RGB").save(U+"icon.png"); cut(a,"r",192).save(U+"icon_192.png")
    RIM=False; _,m=design(k); RIM=True; q=np.array(m).astype(float); lum=q[...,:3]@[.3,.59,.11]; o=np.full(q.shape,255.); o[...,3]=np.clip((lum-95)*6,0,255)*(q[...,3]>245)      # one-colour icon of Android 13
    z(Image.fromarray(o.astype(np.uint8)),432).save(U+"icon_mono.png")
if __name__=="__main__":
    from PIL import ImageFont
    if sys.argv[1]=="install": install(sys.argv[2]); sys.exit()
    out=sys.argv[1]; W=Image.new("RGB",(1500,1180),(243,245,250)); d=ImageDraw.Draw(W); F=lambda z:ImageFont.truetype(R+"/assets/ui/font.ttf" if os.path.exists(R+"/assets/ui/font.ttf") else "arialbd.ttf",z)
    ph=Image.new("RGB",(1500,330)); a=np.linspace(0,1,1500)[None,:,None]; ph=Image.fromarray(np.broadcast_to(rgb("27406e")*(1-a)+rgb("6a3b7a")*a,(330,1500,3)).astype(np.uint8)); pd=ImageDraw.Draw(ph)
    from multiprocessing import Pool
    with Pool(3) as pool: done=pool.map(full,"123456")
    for i,k in enumerate("123456"):
        f=done[i]; x,y=30+(i%3)*490,20+(i//3)*410; t=cut(f,"r",350); W.paste(t,(x+60,y+10),t); d.ellipse([x,y,x+76,y+76],fill=(214,40,57)); d.text((x+38,y+38),k,fill="white",font=F(46),anchor="mm")
        cut(f,"s",512).convert("RGB").save(f"{out}/icon_{k}.png")
        for j,kind in enumerate("or"): t=cut(f,kind,110); ph.paste(t,(70+i*240,30+j*145),t)
        pd.text((40+i*240,85),k,fill="white",font=F(34),anchor="mm")
    W.paste(ph,(0,850)); W.save(out+"/choose.png")
