"""Cuts the advertising videos from the films (tests/film/film.sh). python tools/make_video.py <name> en,id
The list of cuts is in tools/videos.py. Lengths are in beats of the music, so every cut falls on the beat."""
import os,sys,json,math,subprocess,wave
import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from videos import VIDEOS
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); FF="G:/Godot-Proj/JkacClaudeVersion/Jkacau/.build-tools/ffmpeg/ffmpeg.exe"; FILM=R+"/builds/film/"; SR=48000; FPS=60
BPM={"seluncur":156,"malam":108,"boss":158,"kampung":124,"pasar":138,"menu":96,"hutan":100}
FONT="C:/Windows/Fonts/ARLRDBD.TTF"
def pcm(path,t0=0,d=None):
    a=[FF,"-v","error","-ss",str(t0)]+(["-t",str(d)] if d else [])+["-i",path,"-f","f32le","-ac","2","-ar",str(SR),"-"]; return np.frombuffer(subprocess.run(a,capture_output=True,check=True).stdout,np.float32).reshape(-1,2).copy()
def words(s,px,wide,fill=(255,214,74),edge=(74,36,16)):                  # a caption: lines, thick edge, soft shadow
    while True:
        f=ImageFont.truetype(FONT,px); lines=s.split("\n"); w=max(f.getlength(l) for l in lines)
        if w<=wide: break
        px-=4
    st=max(6,px//9); lh=int(px*1.16); m=Image.new("RGBA",(int(w)+st*4+40,lh*len(lines)+st*4+30)); d=ImageDraw.Draw(m)
    def put(dy,fi,st_,c):
        for i,l in enumerate(lines): d.text((m.width/2,st*2+10+lh*i+lh/2+dy),l,font=f,anchor="mm",fill=fi,stroke_width=st_,stroke_fill=c)
    put(px//10,(40,18,30,150),st+2,(40,18,30,150)); m=m.filter(ImageFilter.GaussianBlur(5)); d=ImageDraw.Draw(m); put(0,fill,st,edge); return m
def back_out(k): k=min(max(k,0),1)-1; return 1+2.7*k**3+1.7*k*k
def paste(im,p,cx,cy,s=1.0,a=1.0,turn=0.0):
    if s<=.02 or a<=0: return
    if turn: p=p.rotate(turn,Image.BICUBIC,expand=True)
    if abs(s-1)>.004: p=p.resize((max(1,int(p.width*s)),max(1,int(p.height*s))),Image.BILINEAR)
    al=p.getchannel("A") if a>=1 else p.getchannel("A").point(lambda v:int(v*a)); im.paste(p,(int(cx-p.width/2),int(cy-p.height/2)),al)
def art(p,cols=1,rows=1,f=0,h=None):
    m=Image.open(R+"/"+p).convert("RGBA"); w,v=m.width//cols,m.height//rows; m=m.crop((f%cols*w,f//cols*v,f%cols*w+w,f//cols*v+v)); m=m.crop(m.getbbox()); return m.resize((int(m.width*h/m.height),h),Image.LANCZOS) if h else m
class End:                                                               # turning sun rays, the logo, Bimo and whoever is after him
    def __init__(s,W,H,line,chase):
        s.W,s.H=W,H; q=2; y,x=np.mgrid[0:H//q,0:W//q].astype(np.float32); s.cy=(.36 if H>W else .40)*H; dx=x-W/2/q; dy=y-s.cy/q; s.r=np.hypot(dx,dy)/(.62*max(W,H)/q); s.a=np.arctan2(dy,dx)
        k=np.clip(s.r,0,1)[...,None]; c=[np.array(v,np.float32) for v in ((255,250,205),(255,214,92),(255,140,50),(214,44,84))]; s.base=np.where(k<.2,c[0]+(c[1]-c[0])*k/.2,np.where(k<.6,c[1]+(c[2]-c[1])*(k-.2)/.4,c[2]+(c[3]-c[2])*(k-.6)/.4))
        l=art("assets/ui/logo.png"); lw=int(W*(.90 if H>W else .46)); s.logo=l.resize((lw,int(lw*l.height/l.width)),Image.LANCZOS); s.line=words(line,int(W*.066 if H>W else 72),W*.86)
        hero=Image.open(R+"/art_source/icon_bimo.png").convert("RGBA"); hero=hero.crop(hero.getbbox()); hh=int(H*(.27 if H>W else .46)); s.hero=hero.resize((int(hero.width*hh/hero.height),hh),Image.LANCZOS)
        size=int(H*(.115 if H>W else .20)); s.who=[art("assets/chars/%s.png"%n,c_,r_,0 if n!="durian" else 1,size) for n,c_,r_ in chase]
    def frame(s,t):
        W,H=s.W,s.H; ray=(np.sin(s.a*9+t*1.1)>0).astype(np.float32)*np.clip(1-s.r,0,1)*.42; im=Image.fromarray(np.uint8(np.clip(s.base+(np.array([255,250,215],np.float32)-s.base)*ray[...,None],0,255))).resize((W,H),Image.BILINEAR)
        tall=H>W; bob=abs(math.sin(t*5.2))
        if tall:
            n=len(s.who)
            for i,w in enumerate(s.who): paste(im,w,W*(.15+.235*i)-(1-back_out((t-.45-.1*i)/.45))*W,H*.80-abs(math.sin(t*7+i*1.3))*26)
            paste(im,s.hero,W*.62+(1-back_out((t-.3)/.45))*-W,H*.615-bob*34); paste(im,s.logo,W/2,H*.285,back_out(t/.4)*(1+.012*math.sin(t*4))); paste(im,s.line,W/2,H*.115,back_out((t-.6)/.35))
        else:
            for i,w in enumerate(s.who): paste(im,w,W*(.09+.115*i)-(1-back_out((t-.4-.1*i)/.45))*W*.7,H*.84-abs(math.sin(t*7+i*1.3))*26)
            paste(im,s.hero,W*.80+(1-back_out((t-.25)/.45))*-W*1.1,H*.60-bob*34); paste(im,s.logo,W*.36,H*.36,back_out(t/.4)*(1+.012*math.sin(t*4))); paste(im,s.line,W*.36,H*.655,back_out((t-.6)/.35))
        return im
def main(name,langs,prev=False):
    v=VIDEOS[name]; W,H=v["size"]; b=60/BPM[v["music"]]; out={l:R+f"/store_listing/videos/{name}_{l}.mp4" for l in langs}; os.makedirs(R+"/store_listing/videos",exist_ok=True); tall=H>W
    total=sum(c["beats"] for c in v["cuts"])+v["end_beats"]; N=round(total*b*FPS); mix=np.zeros((int(N/FPS*SR)+SR,2),np.float32); start=0.0; plan=[]
    for c in v["cuts"]: plan.append((round(start*b*FPS),round((start+c["beats"])*b*FPS),c)); start+=c["beats"]
    end_at=round(start*b*FPS)
    for a,z,c in plan:                                                    # the game's own sounds
        s=c.get("speed",1); x=pcm(FILM+c["film"]+".mp4",c["at"],(z-a)/FPS*s)
        if s!=1: i=np.arange(int(len(x)/s))*s; x=x[np.minimum(i.astype(int),len(x)-1)]
        f=min(len(x)//2,int(.012*SR)); x[:f]*=np.linspace(0,1,f)[:,None]; x[-f:]*=np.linspace(1,0,f)[:,None]; i=int(a/FPS*SR); x=x[:len(mix)-i]; mix[i:i+len(x)]+=x*c.get("sound",1.0)*1.0
    for t,n,g in v.get("extra",[]): x=pcm(R+"/assets/audio/%s.wav"%n); i=int(t*b*SR); x=x[:len(mix)-i]; mix[i:i+len(x)]+=x*g
    for n,g in (("slam",.5),("fanfare",.55)): x=pcm(R+"/assets/audio/%s.wav"%n); i=int(end_at/FPS*SR)+(0 if n=="slam" else int(.25*SR)); x=x[:len(mix)-i]; mix[i:i+len(x)]+=x*g
    m=pcm(R+"/assets/audio/music_%s.ogg"%v["music"]); m=np.concatenate([m,m]); i=int(v.get("music_from",0)*b*SR); m=m[i:i+len(mix)]; mix[:len(m)]+=m*v.get("music_gain",.75)
    L=int(N/FPS*SR); mix=mix[:L]; f=int(.9*SR); mix[-f:]*=np.linspace(1,0,f)[:,None]**1.3; loud=np.sqrt((mix**2).mean()); mix=np.tanh(mix*(.17/loud)*1.15)/1.15*.97
    wav=FILM+f"{name}.wav"; w=wave.open(wav,"wb"); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(mix,-1,1)*32767).astype("<i2").tobytes()); w.close()
    enc={l:subprocess.Popen([FF,"-y","-v","error","-f","rawvideo","-pix_fmt","rgb24","-s",f"{W}x{H}","-r",str(FPS),"-i","-","-i",wav,"-c:v","libx264","-preset","veryfast" if prev else "medium","-threads","2","-crf","20" if prev else "17","-pix_fmt","yuv420p","-colorspace","bt709","-color_primaries","bt709","-color_trc","bt709","-vf","scale=out_color_matrix=bt709","-c:a","aac","-b:a","192k","-movflags","+faststart","-shortest",out[l]],stdin=subprocess.PIPE) for l in langs}
    caps={l:[(round(t0*b*FPS),round(t1*b*FPS),words(s[l=="id"],112,W*.92),k) for t0,t1,s,k in v["words"]] for l in langs}; end={l:End(W,H,v["end"][l=="id"],v["chase"]) for l in langs}; small=art("assets/ui/logo.png"); small=small.resize((290,int(290*small.height/small.width)),Image.LANCZOS)
    GY,GH=(360,1140) if tall else (0,H)
    for a,z,c in plan:                                                    # the camera stays close to Bimo; the top of the glass (hearts, hints) is left out
        s=c.get("speed",1); dec=subprocess.Popen([FF,"-v","error","-ss",str(c["at"]),"-i",FILM+c["film"]+".mp4","-vf","eq=saturation=1.2:contrast=1.05","-f","rawvideo","-pix_fmt","rgb24","-"],stdout=subprocess.PIPE,bufsize=1920*1080*3*2); at=np.array(json.load(open(FILM+c["film"]+".json"))["at"],float)*1.5
        k=np.exp(-.5*(np.arange(-90,91)/24)**2); k/=k.sum(); px,py=[np.convolve(np.pad(at[:,q],90,mode="edge"),k,mode="valid") for q in (0,1)]; base=int(c["at"]*FPS); have=-1; fr=None; h0=1080/c.get("z",1.34)
        for i in range(a,z):
            j=i-a; want=int(j*s)
            while have<want:
                q=dec.stdout.read(1920*1080*3)
                if len(q)<1920*1080*3: break
                fr=q; have+=1
            src=Image.frombuffer("RGB",(1920,1080),fr); punch=1+.10*math.exp(-j/5)+c.get("push",.03)*j/max(1,z-a); n=min(base+want,len(px)-1); h_=h0/punch; w_=h_*W/GH
            cx=min(max(c["look"] if "look" in c else px[n]+c.get("lead",60)*1.5,w_/2),1920-w_/2); y0=min(max(py[n]-h_*c.get("foot",.66),c.get("top",236)),1080-h_); g=src.resize((W,GH),Image.BICUBIC,box=(cx-w_/2,y0,cx+w_/2,y0+h_))
            if tall: im=g.resize((27,30),Image.BOX).resize((90,160),Image.BICUBIC).point(lambda q:int(q*.45)).resize((W,H),Image.BILINEAR); im.paste(g,(0,GY)); d=ImageDraw.Draw(im); d.rectangle((0,GY-8,W,GY-1),fill=(255,205,70)); d.rectangle((0,GY+GH,W,GY+GH+7),fill=(255,205,70)); paste(im,small,W/2,GY+GH+100)
            else: im=g
            if j<5 and a>0: im=Image.blend(im,Image.new("RGB",im.size,(255,240,190)),.55*(1-j/5))
            for l in langs[1:]: q=im.copy(); draw(q,caps[l],i,W,H,tall); enc[l].stdin.write(q.tobytes())
            draw(im,caps[langs[0]],i,W,H,tall); enc[langs[0]].stdin.write(im.tobytes())
        dec.kill()
    for i in range(end_at,N):
        t=(i-end_at)/FPS
        for l in langs:
            im=end[l].frame(t)
            if t<.12: im=Image.blend(im,Image.new("RGB",im.size,(255,248,215)),1-t/.12)
            enc[l].stdin.write(im.tobytes())
    for l in langs: enc[l].stdin.close(); assert enc[l].wait()==0; print(name,l,"%.1f s"%(N/FPS),"%.1f MB"%(os.path.getsize(out[l])/1e6),"loudest %.2f"%np.abs(mix).max())
def draw(im,caps,i,W,H,tall):
    for a,z,p,k in caps:
        if a<=i<z:
            t=(i-a)/FPS; o=min(1,(z-i)/6); s=back_out(t/.22)*(1+.015*math.sin(t*6)); paste(im,p,W/2,222 if tall else H*.86,s,o,k)
if __name__=="__main__": main(sys.argv[1],sys.argv[2].split(","))
