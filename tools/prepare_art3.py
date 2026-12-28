"""Third round of pictures (art_source/r3_*.jpg): the three premium skins, reef / fishing village / lava cave, platforms.
Run: python tools/prepare_art3.py [skins] [world]"""
import sys, os
from prepare_art import *
CW,CH=320,304                      # a skin cell = Bimo's 272 x 256 cell with 24 more on every side (helmet, wings)
def skin_px(q):
    c=q[...,:3].astype(int); r,g,b=c[...,0],c[...,1],c[...,2]
    return (q[...,3]>200)&(r>165)&(r<245)&(g>r*.52)&(g<r*.72)&(b>r*.30)&(b<g*.80)
def place(q,ref):
    """The spot in the cell where the face and hands of this drawing lie on those of Bimo's own drawing."""
    R=np.zeros((CH,CW),np.float32); R[24:-24,24:-24]=skin_px(ref); h,w=q.shape[:2]; S=skin_px(q).astype(np.float32)
    big=np.zeros((CH*2,CW*2),np.float32); big[:h,:w]=S
    F=np.fft.irfft2(np.fft.rfft2(R,big.shape)*np.conj(np.fft.rfft2(big)),big.shape)
    F=np.roll(F,(60,60),(0,1))[:CH,:CW]; y,x=np.unravel_index(F.argmax(),F.shape); return x-60,y-60,F.max()/max(1,S.sum())
def no_pink(q):
    """The background shines into the thin outlines (JPEG): pink paint near the edge gets a wood-brown tone of the same light."""
    q=np.pad(q,((6,6),(6,6),(0,0))); a=q[...,3]>20; ring=dilate(~(q[...,3]>225),6)&a; c=q[...,:3].astype(np.float32); r,g,b=c[...,0],c[...,1],c[...,2]
    pink=ring&(r>g+14)&(b>g*.90)&~((b<72)&(r>105)); l=(c@np.array([.3,.59,.11]))[...,None]
    tan=np.array([1.22,.98,.60])*l*.86; k=np.clip((b-g*.90)/18,0,1)[...,None]*pink[...,None]
    q[...,:3]=np.clip(c*(1-k)+tan*k,0,255).astype(np.uint8); return q[6:-6,6:-6]
def far_leg(q,side,top,f=.68):
    """Shades the far leg from the knee down (skin and shoe; trousers stay)."""
    q=q.copy(); h,w=q.shape[:2]; c=q[...,:3].astype(np.float32); r,g,b=c[...,0],c[...,1],c[...,2]
    cloth=(b>r*.92)|((r>150)&(r-b<85))                     # blue or white trousers
    m=np.zeros((h,w),bool); m[top:]=True; m&=~cloth
    xs=np.where((q[int(h*.45):int(h*.6),:,3]>60).any(0))[0]; body=q[int(h*.62):int(h*.7),:,3]>60; mid=np.where(body.any(0))[0].mean()
    X=np.arange(w)[None,:]; m&=(X>mid) if side=="front" else (X<=mid)
    q[...,:3]=np.where(m[...,None],c*f,c).astype(np.uint8); return q
def skins():
    own=np.asarray(Image.open(os.path.join(OUT,"chars/bimo.png")).convert("RGBA")); H=212.0
    s_idle=H/cut("Boy_character_pose_sprite_sheet_31967825*",4,2)[0].shape[0]; s_act=H/cut("*c53c2e9e*",4,2)[7].shape[0]; s_run=H/392.0
    for k in ("garuda","golden","guardian"):
        idle=[resize(no_pink(q),s_idle) for q in cut(f"r3_{k}_idle*",4,2)]; act=[resize(no_pink(q),s_act) for q in cut(f"r3_{k}_act*",4,2)]; r=[resize(no_pink(q),s_run) for q in cut(f"r3_{k}_run*",4,2)[:4]]
        f=[idle[0],idle[2],idle[3],idle[4],idle[5],idle[6],idle[7]]+act[:6]+[act[6][:,::-1],act[7],idle[1]]
        t=int(r[0].shape[0]*.80); L=lambda i,side,m=.68: far_leg(r[i],side,t,m)
        f+=[r[0],L(1,"back"),L(2,"front"),L(3,"front"),L(0,"front"),r[1],L(2,"back"),L(3,"back",.85)]
        A=np.zeros((CH*3,CW*8,4),np.uint8)
        for i,q in enumerate(f):
            R,C=divmod(i,8); ref=own[R*256:R*256+256,C*272:C*272+272]; x,y,good=place(q,ref); h,w=q.shape[:2]
            foot=np.where((ref[...,3]>60).any(1))[0].max()+24+1           # the soles exactly where Bimo's are
            if i not in (4,5,6,8,10): y=foot-h
            clip=max(0,-y,-x,x+w-CW,y+h-CH); print(k,i,(x,y),(w,h),"match %.2f"%good,"CUT %d"%clip if clip else "")
            x=min(max(x,0),CW-w); y=min(max(y,0),CH-h); A[R*CH+y:R*CH+y+h,C*CW+x:C*CW+x+w]=q
        save(A,f"chars/skin_{k}.png")
def world3():
    for n in ("karang_far","gua_far"): Image.open(src(f"r3_{n}*")).convert("RGB").save(os.path.join(OUT,"world",f"bg_{n}.png"))
    for n in ("karang_mid","desa_mid","gua_mid"):
        q=key(Image.open(src(f"r3_{n}*"))); q=q[:,3:-3]; q[-6:]=q[-7]; ys=np.where((q[...,3]>20).any(1))[0]; save(q[ys.min():],f"world/bg_{n}.png")
    for sheet,names in {"sea_props":["fishrack","fishtrap","waterjar","mooring","coralfan","braincoral","tubecoral","starrock"],"gua_props":["vent","lavacolumn","spire","stalactite","crystals","ruinpillar","minelamp","rubble"]}.items():
        for n,q in zip(names,cut(f"r3_{sheet}*",4,2,40)): save(resize(q,.8),f"world/{n}.png")
    for n,q in zip(["p_raft","p_dock","p_reef","p_table","p_magma","p_hex","p_mine","p_ash"],cut("r3_platforms3*",2,4,40)): save(resize(q,.62),f"world/{n}.png")
if __name__=="__main__":
    a=sys.argv[1:] or ["skins","world"]
    if "skins" in a: skins()
    if "world" in a: world3()
