"""Survival Rush: the giant durian (2 faces, from the enemy sheet at full size) and his rolling sound. python tools/prepare_run.py"""
import os,sys
import numpy as np
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from prepare_art import cut,save
from prepare_art3 import no_pink
import make_audio as A
d=[no_pink(q) for q in cut("Durian_fruit*",2,2)][:2]; c=360; o=np.zeros((c,c*2,4),np.uint8)
for i,q in enumerate(d): h,w=q.shape[:2]; o[(c-h)//2:(c-h)//2+h,i*c+(c-w)//2:i*c+(c-w)//2+w]=q
save(o,"chars/durian_giant.png")
A.rng=np.random.default_rng(3); x=A.t(4.); beat=x%.5; b=A.lp(A.lp(A.noise(len(x)),30),30)*3*(.7+.3*np.sin(2*np.pi*4*x))+np.sin(2*np.pi*(46*beat+3*(1-np.exp(-beat*30))))*np.exp(-beat*9)*.9+.06*A.lp(A.noise(len(x)),5)*np.exp(-beat*14)*6
f=A.SR//2; b[:f]=b[:f]*np.linspace(0,1,f)+b[-f:]*np.linspace(1,0,f); A.write("amb_roll",b[:-f],.8)
