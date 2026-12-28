"""The buildings, things and people of the night market (art_source/r5_*.jpg). Run: python tools/prepare_market.py
Buildings keep their picture size and place, because maze_data.gd holds floors measured on the pictures."""
from prepare_art import *
def halo(q):
    """The painted glow of lanterns on magenta became pink: such soft pixels at the edge of the figure go."""
    c=q[...,:3].astype(int); r,g,b,a=c[...,0],c[...,1],c[...,2],q[...,3]; pink=(a>0)&(r>150)&(b>g+18)&(r>g+45); out=dilate(a<8,14); o=q.copy(); o[...,3]=np.where(pink&out,0,a)
    rim=dilate(o[...,3]<250,3); R,G,B=(o[...,i].astype(int) for i in range(3)); o[...,2]=np.where(rim,np.minimum(B,G*.86),B); o[...,0]=np.where(rim&(R<120),np.minimum(R,G*1.45+6),R); return o      # wood has no pink in its outline
def trim(q):
    ys,xs=np.where(q[...,3]>40); return q[ys.min():ys.max()+1,xs.min():xs.max()+1]
def tree():
    """The leaves touch the picture's edge: key with a magenta frame, then give the cut leaves a wavy, outlined rim."""
    p=Image.open(src("r5_tree*")).convert("RGB"); f=Image.new("RGB",(p.width+16,p.height+16),(254,0,254)); f.paste(p,(8,8)); q=halo(key(f))[8:-8,8:-8].copy(); h,w=q.shape[:2]
    Y,X=np.mgrid[0:h,0:w]; m=np.minimum(np.minimum(X-(4+9*np.abs(np.sin(Y/17))),(w-1-X)-(4+9*np.abs(np.sin(Y/19+1)))),Y-(3+9*np.abs(np.sin(X/18)))); leaf=Y<460; a=q[...,3]>0
    q[leaf&a&(m<4),:3]=(24,40,22); q[...,3]=np.where(leaf&(m<0),0,q[...,3]); return q
def main():
    save(tree(),"maze/b_tree.png")
    for n in("batik","tea","fruit","frame","tower"): save(halo(key(Image.open(src(f"r5_{n}*")))),f"maze/b_{n}.png")
    # the bicycle is purple, too near to the magenta: it becomes teal before the cutting
    a=np.asarray(Image.open(src("r5_things*")).convert("RGB")).copy(); q=a[565:,316:632]; c=q.astype(int); m=(c[...,0]<165)&(np.minimum(c[...,0],c[...,2])-c[...,1]>16); t=np.dstack([c[...,1],np.minimum(255,c[...,0]*1.05),np.minimum(255,c[...,2]*1.0)]); q[m]=t[m]
    Image.fromarray(a).save(os.path.join(os.path.dirname(src("r5_things*")),"r5_street_teal.png"))
    H=dict(satay=200,fruit=125,noodle=190,table=96,barrel=108,laundry=132,basket=104,gong=124,sacks=92,bike=112,plants=112,crates=118)
    for n,q in zip(H,cut("r5_street_teal*",4,3)): save(resize(q,H[n]*1.6/q.shape[0]),f"maze/{n}.png")
    P=dict(grandma=100,seller=128,woman=88,tea_man=100,boy=96,sleeper=88,batik_lady=98,girls=108)
    for n,q in zip(P,cut("r5_people*",4,2)): save(resize(q,P[n]*1.6/q.shape[0]),f"maze/p_{n}.png")
    for n,q in zip(("ladder_bamboo","ladder_wood","ladder_rope","lamp","penjor","palm"),cut("r5_poles*",6,1)): save(halo(q),f"maze/{n}.png")
    for n,q in zip(("bridge_rope","bridge_bamboo","lanterns"),cut("r5_bridges*",1,3)): save(q,f"maze/{n}.png")
    save(np.dstack([np.asarray(Image.open(src("r5_town*")).convert("RGB")),np.full((848,1264),255,np.uint8)]),"maze/town.png")
if __name__=="__main__": main()
