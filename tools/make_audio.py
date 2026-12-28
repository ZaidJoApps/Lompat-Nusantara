"""Original music and sounds, made from scratch with numpy (no samples). Run: python tools/make_audio.py <ffmpeg.exe>"""
import os,sys,wave,subprocess
import numpy as np
SR=32000; ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); OUT=os.path.join(ROOT,"assets/audio"); rng=np.random.default_rng(7)
def t(d): return np.arange(int(SR*d))/SR
def hz(n): return 440*2**((n-69)/12)
def noise(n): return rng.uniform(-1,1,n)
def lp(x,k):
    k=max(1,int(k)); return np.convolve(x,np.ones(k)/k,"same")
def angklung(n,d=.9):
    x=t(d); f=hz(n); w=sum(a*np.sin(2*np.pi*f*m*x+i) for i,(m,a) in enumerate(((1,1),(2,.42),(3.0,.12),(4.1,.08))))
    trem=.55+.45*np.sin(2*np.pi*12.5*x-1.2); return w*trem*np.minimum(1,x*60)*np.exp(-x*3.2)*.5
def metal(n,d=1.6,b=1.):
    x=t(d); f=hz(n); return sum(a*np.sin(2*np.pi*f*m*x)*np.exp(-x*k) for m,a,k in((1,1,2.6),(2.01,.45*b,4),(2.76,.35*b,6),(5.4,.16*b,11)))*np.minimum(1,x*400)*.45
def pluck(n,d=.6):
    x=t(d); f=hz(n); return (np.sin(2*np.pi*f*x)+.35*np.sin(4*np.pi*f*x)+.12*np.sin(6*np.pi*f*x))*np.exp(-x*6)*np.minimum(1,x*200)*.7
def flute(n,d):
    x=t(d); f=hz(n)*(1+.006*np.sin(2*np.pi*5.2*x)*np.minimum(1,x*3)); ph=2*np.pi*np.cumsum(f)/SR; e=np.minimum(1,x*14)*np.minimum(1,(d-x)*10)
    return (np.sin(ph)+.22*np.sin(2*ph)+.05*lp(noise(len(x)),4))*e*.42
def drum(kind):
    if kind=="k": x=t(.32); return np.sin(2*np.pi*(58*x+22*(1-np.exp(-x*26))/6))*np.exp(-x*10)*1.0
    if kind=="t": x=t(.16); return (np.sin(2*np.pi*(240*x+20*(1-np.exp(-x*40))/6))*np.exp(-x*24)+.3*noise(len(x))*np.exp(-x*70))*.6
    if kind=="s": x=t(.07); h=noise(len(x)); return (h-lp(h,4))*np.exp(-x*55)*.4
    x=t(4.); return sum(a*np.sin(2*np.pi*62*m*x)*np.exp(-x*k) for m,a,k in((1,1,1.1),(1.52,.4,1.8),(2.1,.3,2.6)))*np.minimum(1,x*90)*.8
class Song:
    def __init__(s,bpm,bars): s.b=60/bpm; s.n=int(SR*s.b*4*bars); s.a=np.zeros(s.n+SR*5)
    def put(s,beat,w,g):
        i=int(SR*s.b*beat); s.a[i:i+len(w)]+=w[:len(s.a)-i]*g
    def done(s):
        o=s.a[:s.n].copy(); tail=s.a[s.n:]; o[:len(tail)]+=tail; return o       # the tail rings into the start: no gap in the loop
P=[0,2,4,7,9]                        # five-note scale
def deg(root,k): return root+12*(k//5)+P[k%5]
def song(bpm,root,melody,chords,style):
    bars=len(melody); s=Song(bpm,bars)
    for b,(m,c) in enumerate(zip(melody,chords)):
        o=b*4
        for i,k in enumerate(m):                          # 8 eighth notes a bar, None = rest
            if k is None: continue
            n=deg(root+12,k)
            if style in("kampung","menu"): s.put(o+i/2,angklung(n+0,.8),.50); s.put(o+i/2,pluck(n+12,.4),.12)
            elif style=="pasar": s.put(o+i/2,pluck(n+12,.45),.42); s.put(o+i/2,metal(n,.9),.24)
            elif style=="hutan": s.put(o+i/2,flute(n,s.b*.95),.50)
            else: s.put(o+i/2,metal(n,.8,1.5),.55)
        bass=deg(root-12,c)
        for i in((0,2) if style in("menu","hutan") else (0,1.5,2,3)): s.put(o+i,pluck(bass,.7),.62)
        step=.5 if style!="boss" else .25
        for i in range(int(4/step)):                       # gamelan pattern under the tune
            k=c+[0,2,4,2,3,2,4,1][i%8]; s.put(o+i*step,metal(deg(root,k)+(12 if style!="boss" else 0),.7,.7),.115 if style!="boss" else .13)
        if b%4==0: s.put(o,drum("gong"),.5)
        beat={"kampung":"k.t.k.tt","menu":"k...t...","pasar":"k.tkk.t.","hutan":"k..t..t.","boss":"kktkkktt"}[style]
        for i,ch in enumerate(beat):
            if ch!=".": s.put(o+i/2,drum(ch),.5)
        if style!="hutan":
            for i in range(8): s.put(o+i/2+(.0 if i%2==0 else .04),drum("s"),.22 if i%2 else .12)
    return s.done()
_=None
A=[[0,2,4,_,5,4,2,_],[3,_,2,1,0,_,1,_],[0,2,4,_,5,_,7,_],[6,5,4,_,2,_,_,_],[7,_,5,4,5,_,4,_],[4,5,4,2,3,_,2,_],[0,2,3,4,2,_,1,_],[0,_,_,2,0,_,_,_]]
B=[[5,5,7,_,5,4,_,_],[4,4,5,_,4,2,_,_],[3,_,4,5,7,_,5,_],[4,_,_,3,2,_,_,_],[5,5,7,_,8,7,_,_],[5,4,5,7,5,_,4,_],[2,3,4,2,1,_,2,_],[0,_,2,_,0,_,_,_]]
CA=[0,3,0,2,0,4,3,0]; CB=[0,2,3,2,0,4,1,0]
M2=[[4,_,4,5,7,_,5,4],[2,4,5,_,4,2,_,_],[3,_,3,4,5,_,4,2],[1,2,3,_,2,_,_,_],[7,7,5,_,7,8,7,_],[5,_,4,2,4,_,5,_],[4,2,1,2,3,_,1,_],[0,_,0,2,0,_,_,_]]
H=[[4,_,_,5,4,_,2,_],[1,_,_,_,2,_,_,_],[4,_,5,_,7,_,_,5],[4,_,_,_,_,_,_,_],[7,_,_,8,7,_,5,_],[4,_,5,_,3,_,_,_],[2,_,_,1,0,_,1,_],[0,_,_,_,_,_,_,_]]
K=[[0,0,_,0,2,_,1,_],[0,0,_,0,3,_,2,1],[0,0,_,0,4,_,3,_],[5,4,3,2,1,_,_,_],[5,5,_,5,7,_,5,_],[4,4,_,5,4,_,2,_],[3,2,1,3,2,1,0,1],[0,_,0,_,0,0,0,_]]
W1=[[4,_,2,4,5,_,7,_],[8,_,7,5,4,_,_,_],[5,_,4,2,1,_,2,4],[2,_,_,_,0,_,_,_],[4,_,2,4,5,_,7,8],[9,_,8,7,5,_,_,_],[4,5,4,2,1,2,0,_],[0,_,_,2,0,_,_,_]]
G1=[[0,_,0,3,_,2,_,0],[1,_,1,4,_,3,1,_],[0,_,0,3,_,5,_,4],[3,_,1,_,0,_,_,_],[5,_,5,7,_,5,3,_],[4,_,4,6,_,4,2,_],[3,3,2,1,3,_,1,_],[0,_,0,_,0,_,_,_]]
SONGS={"music_menu":(96,60,A+B,CA+CB,"menu"),"music_kampung":(124,60,A+B+A,CA+CB+CA,"kampung"),"music_pasar":(138,62,M2+B+M2,CB+CA+CB,"pasar"),
 "music_hutan":(100,57,H+[r for r in H[4:]+H[:4]],CA+CB,"hutan"),"music_pulau":(116,64,W1+B+W1,CB+CA+CB,"kampung"),"music_gunung":(142,55,G1+G1[4:]+G1[:4],CA+CB,"boss"),"music_seluncur":(156,62,B+W1+B,CB+CA+CB,"kampung"),"music_malam":(108,55,K+H[:4]+W1[4:],CA+CB,"pasar"),"music_boss":(158,52,K+K,CA+CB,"boss")}
def sweep(f0,f1,d,shape=1.): x=t(d); f=f0+(f1-f0)*(x/d)**shape; return np.sin(2*np.pi*np.cumsum(f)/SR)
def seq(notes,step,fn,d): 
    o=np.zeros(int(SR*(step*len(notes)+d+.1)))
    for i,n in enumerate(notes):
        if n is None: continue
        w=fn(n); j=int(SR*step*i); o[j:j+len(w)]+=w[:len(o)-j]
    return o
def sfx():
    x=t(.22); r={}
    r["jump"]=sweep(300,760,.2,.7)*np.exp(-t(.2)*7)*.7
    r["big_jump"]=(sweep(260,1100,.36,.6)+.4*sweep(520,2200,.36,.6))*np.exp(-t(.36)*5)*(.7+.3*np.sin(2*np.pi*24*t(.36)))*.6
    r["land"]=lp(noise(int(SR*.1)),10)*np.exp(-t(.1)*38)*1.2
    r["coin"]=seq([83,88],.07,lambda n:metal(n,.45),.45)
    r["stomp"]=(np.concatenate([sweep(420,120,.13),np.zeros(int(SR*.05))])*np.exp(-t(.18)[:int(SR*.13)+int(SR*.05)]*12)+0)*.9
    r["hurt"]=np.sign(sweep(520,170,.3))*np.exp(-t(.3)*8)*.32
    r["ko"]=seq([67,64,60,55],.14,lambda n:pluck(n,.5),.5)
    r["power"]=seq([72,76,79,84,88],.06,lambda n:metal(n,.6),.6)
    r["chest"]=seq([67,72,76,79,84,_,88],.075,lambda n:angklung(n+0,.8),.8)
    r["heart"]=seq([76,81,85],.09,lambda n:pluck(n+0,.5),.5)
    r["checkpoint"]=seq([72,79,84],.1,lambda n:angklung(n,.8),.8)
    r["angklung"]=np.sum([np.pad(angklung(n,1.3),(int(SR*.03*i),int(SR*.03*(5-i)))) for i,n in enumerate((67,72,76,79,84))],0)*.6
    r["ready"]=metal(91,.5)*.5
    r["splash"]=(lp(noise(int(SR*.5)),6)*np.exp(-t(.5)*7)+.3*sweep(300,90,.5)*np.exp(-t(.5)*9))
    r["roar"]=np.tanh(3*(np.sin(2*np.pi*np.cumsum(95+25*np.sin(2*np.pi*6*t(1.))-30*t(1.))/SR)+.5*lp(noise(SR),8)))*np.minimum(1,t(1.)*15)*np.exp(-t(1.)*2.6)*.6
    r["slam"]=(sweep(120,35,.5,.5)*np.exp(-t(.5)*7)+lp(noise(int(SR*.5)),14)*np.exp(-t(.5)*11)*1.3)
    r["boss_hurt"]=(np.sign(sweep(700,160,.4,.6))*.35+sweep(350,80,.4,.6)*.6)*np.exp(-t(.4)*6)
    r["boing"]=sweep(180,420,.3)*np.sin(2*np.pi*19*t(.3))*np.exp(-t(.3)*7)
    r["click"]=pluck(84,.12)*.7
    r["win"]=seq([72,72,72,76,_,74,76,79,_,84,_,_,84],.115,lambda n:angklung(n,.9)+.5*metal(n+12,.9),1.)
    r["lose"]=seq([67,_,66,_,65,_,60],.17,lambda n:flute(n,.3),.4)
    r["chicken"]=(sweep(700,1100,.16)+.6*np.sign(sweep(705,1090,.16)))*np.sin(np.pi*t(.16)/.16)*.35
    r["monkey"]=np.concatenate([sweep(650,1150,.09)*np.sin(np.pi*t(.09)/.09),np.zeros(1200),sweep(700,1300,.1)*np.sin(np.pi*t(.1)/.1)])*.5
    x=t(.34); h=np.cumsum(330+60*np.sin(np.pi*x/.34))/SR; r["goose"]=np.tanh(2.2*(np.sin(2*np.pi*h)+.7*np.sin(6*np.pi*h)+.4*np.sin(10*np.pi*h)))*np.sin(np.pi*np.minimum(1,x/.34))**.5*.5
    x=t(.45); h=np.cumsum(520+330*np.sin(np.pi*x/.45)**2-120*x)/SR; r["cat"]=(np.sin(2*np.pi*h)+.45*np.sin(4*np.pi*h)+.2*np.sin(6*np.pi*h))*np.minimum(1,x*18)*np.exp(-x*3.4)*.6
    x=t(.2); r["bat"]=(sweep(2300,1500,.2)+.5*sweep(3100,2100,.2))*(.5+.5*np.sign(np.sin(2*np.pi*28*x)))*np.exp(-x*8)*.5
    x=t(.2); r["crab"]=sum(np.pad(pluck(n,.06)*3,(int(SR*d),0))[:len(x)] if int(SR*d)+int(SR*.06)>=len(x) else np.pad(pluck(n,.06)*3,(int(SR*d),len(x)-int(SR*d)-len(pluck(n,.06)))) for n,d in((62,0),(67,.09)))
    x=t(.4); r["fire"]=lp(noise(len(x)),5)*np.minimum(1,x*30)*np.exp(-x*8)*1.3+.3*sweep(420,140,.4)*np.exp(-x*9)
    x=t(1.3); r["tide"]=lp(noise(len(x)),7)*np.sin(np.pi*x/1.3)**2*1.4+.25*np.sin(2*np.pi*np.cumsum(180+120*x)/SR)*np.sin(np.pi*x/1.3)**2
    x=t(.9); r["bubble"]=sum(np.pad(sweep(160+30*i,420+40*i,.08)*np.sin(np.pi*t(.08)/.08),(int(SR*.1*i),0))[:len(x)] if int(SR*.1*i)+int(SR*.08)>=len(x) else np.pad(sweep(160+30*i,420+40*i,.08)*np.sin(np.pi*t(.08)/.08),(int(SR*.1*i),len(x)-int(SR*.1*i)-int(SR*.08))) for i in range(8))*.7
    x=t(.9); r["geyser"]=lp(noise(len(x)),9)*np.minimum(1,x*25)*np.exp(-x*3.2)*1.5+.5*sweep(150,60,.9)*np.exp(-x*4)
    # ambience: loops without a seam (the end is faded over the beginning)
    def loop(a,f): a[:f]=a[:f]*np.linspace(0,1,f)+a[-f:]*np.linspace(1,0,f); return a[:-f]
    x=t(9.); w=.35+.65*np.sin(np.pi*((x%4.)/4.))**2; r["amb_sea"]=loop(lp(noise(len(x)),9)*w,SR)
    x=t(9.); r["amb_volcano"]=loop(lp(lp(noise(len(x)),40),40)*(1+.4*np.sin(2*np.pi*x/4.))*3+.02*lp(noise(len(x)),3)*(rng.random(len(x))>.9995),SR)
    x=t(4.); r["amb_slide"]=loop((lp(noise(len(x)),4)-.7*lp(noise(len(x)),16))*(.8+.2*np.sin(2*np.pi*x*3.)),SR//2)
    x=t(.14); r["pop"]=(sweep(900,240,.14,.5)*np.exp(-x*30)+.6*noise(len(x))*np.exp(-x*90))*.9
    r["notice"]=seq([76,81],.09,lambda n:pluck(n,.25),.25); r["alarm"]=seq([79,85,79,85],.08,lambda n:metal(n,.3,1.4),.3)
    x=t(2.6); r["gong"]=sum(a*np.sin(2*np.pi*98*m*x)*np.exp(-x*k) for m,a,k in((1,1,1.3),(1.51,.5,1.9),(2.03,.4,2.4),(2.9,.2,4)))*np.minimum(1,x*120)
    x=t(.4); r["rattle"]=sum(np.pad(metal(n,.16,2.2),(int(SR*d),0))[:len(x)] if int(SR*d)+int(SR*.16)>=len(x) else np.pad(metal(n,.16,2.2),(int(SR*d),len(x)-int(SR*d)-int(SR*.16))) for n,d in((86,0),(91,.05),(83,.1),(93,.16),(88,.21)))*.6+lp(noise(len(x)),10)*np.exp(-x*22)*.5
    x=t(1.6); r["burst"]=(sweep(150,38,1.6,.4)*np.exp(-x*4.5)+lp(noise(len(x)),5)*np.exp(-x*7)*1.1+.5*np.pad(seq([84,88,91,96,100,103],.055,lambda n:metal(n,1.),1.),(int(SR*.06),SR*2))[:len(x)])
    def lay(*q): a=np.zeros(max(len(z)+int(SR*d) for z,d in q)); [np.add.at(a,slice(int(SR*d),int(SR*d)+len(z)),z) for z,d in q]; return a
    chord=lambda ns,d:sum(angklung(n,d) for n in ns); r["fanfare"]=lay((drum("k"),0),(chord((60,67,72),.5),0),(drum("t"),.16),(chord((60,67,72),.5),.16),(drum("t"),.32),(chord((64,72,76),.5),.32),(drum("k"),.48),(chord((67,76,79),.9),.48),(drum("k"),.88),(chord((69,77,81),.6),.88),(drum("t"),1.06),(chord((71,79,83),.6),1.06),(drum("g"),1.26),(chord((60,72,76,79,84),2.2),1.26),(seq([84,88,91,96,91,96,100,103],.075,lambda n:metal(n,.9),.9)*.5,1.34))
    x=t(.16); r["shoo"]=sweep(300,520,.16)*np.sin(np.pi*x/.16)*.6
    return r
def write(name,a,peak):
    a=a/np.abs(a).max()*peak; p=os.path.join(OUT,name+".wav")
    with wave.open(p,"wb") as f: f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR); f.writeframes((a*32767).astype("<i2").tobytes())
    return p
if __name__=="__main__":
    os.makedirs(OUT,exist_ok=True)
    for n,a in sfx().items():
        if len(sys.argv)<3 or n in sys.argv[2:]: write(n,a,.8)
    for n,v in SONGS.items():
        if len(sys.argv)>2 and n not in sys.argv[2:]: continue
        p=write(n,np.tanh(song(*v)*.8),.8); subprocess.run([sys.argv[1],"-y","-loglevel","error","-i",p,"-c:a","libvorbis","-q:a","4",p[:-3]+"ogg"],check=True); os.remove(p)
    print(sorted(os.listdir(OUT)))
