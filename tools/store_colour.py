"""Livelier colours for the store pictures. grade(picture, strength): 0 = as in the game, 1 = fresh, 2 = vivid"""
import numpy as np
from PIL import Image,ImageFilter
def grade(m,s):
    if not s: return m
    a=np.asarray(m.convert("RGB")).astype(np.float32)/255; w=np.array([.299,.587,.114],np.float32)
    y=a@w; lo,hi=np.percentile(y[::4,::4],[.5,99.5]); lo=min(lo,.10); hi=max(hi,.90) if y.mean()>.42 else hi; k=.55*s/2+.2; a=a*(1-k)+np.clip((a-lo)/(hi-lo),0,1)*k           # use the whole range from dark to light
    y=a@w; soft=np.asarray(Image.fromarray((np.clip(y,0,1)*255).astype(np.uint8)).resize((480,270)).filter(ImageFilter.GaussianBlur(14)).resize(m.size,Image.BICUBIC)).astype(np.float32)/255
    d=(y-soft)*.16*s; d=np.where(d<0,d*.25,d); c=y+d; m0=np.clip(y.mean(),.3,.62); c=c+(c-m0*.72)*(1-np.abs(2*c-1))*.16*s*np.where(c>m0,.45,1)                                                             # depth between near and far, gentle contrast
    a=a*(np.clip(c,0,1)/np.maximum(y,1e-3))[...,None]
    y=(a@w)[...,None]; sat=a.max(-1,keepdims=True)-a.min(-1,keepdims=True); skin=np.clip(1-np.abs(a[...,:1]-a[...,2:]-.33)/.2,0,1)*(a[...,:1]>a[...,1:2])*(a[...,1:2]>a[...,2:])
    a=y+(a-y)*(1+.26*s*(1-.55*np.clip(sat,0,1))*(1-.45*skin)*(1+.7*np.clip((a[...,2:]-a[...,:1])*6,0,1)))                                                              # pale colours gain most, skin least
    a*=1+np.array([.012,.004,-.012],np.float32)*s
    return Image.fromarray((np.clip(a,0,1)*255+.5).astype(np.uint8))
