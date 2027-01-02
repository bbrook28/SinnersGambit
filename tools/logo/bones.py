"""The Master's hands, bone by bone, from the 2048 px painting: each bone is filled out to its own black outline, then the hand gets one even outline.
Positions: master_a.png = 2.052 x master_fiddle.png + a small offset (align.py)."""
import os
import numpy as np
from PIL import Image,ImageDraw,ImageFilter,ImageChops
CORNER=(500,740)   # master_hands.png is this corner of the 2048 px painting (master_a.png), cut to the hands
SRC=Image.open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'master_hands.png')).convert('RGBA'); Z=2; TH=78
CLAW=dict(box=(500,1100,880,1400),seeds=[(582,1142),(580,1160),(550,1164),(570,1186),(534,1196),(550,1200),(680,1142),(660,1162),(652,1192),(620,1216),(780,1154),(836,1198),(844,1250),(760,1198),(806,1260),(800,1314),(730,1240),(766,1306),(776,1346),(686,1280),(720,1320),(742,1354)],cuts=[[(742.5,1123),(753.5,1123.4)]])   # a break in the painted outline, closed by hand
GRIP=dict(box=(1440,740,1760,1300),seeds=[(1561,800),(1572,835),(1587,890),(1585,787),(1607,815),(1627,880),(1617,789),(1650,797),(1670,872),(1672,789),(1705,807),(1715,877),(1580,960),(1612,975),(1647,967),(1682,962),(1545,1020),(1577,1035),(1607,1035),(1632,1027),(1550,1047),(1582,1065),(1617,1052),(1527,1067),(1590,1087)],cuts=[])
def big(d):
    x0,y0,x1,y1=d['box']; c=SRC.crop((x0-CORNER[0],y0-CORNER[1],x1-CORNER[0],y1-CORNER[1])); b=Image.new('RGBA',c.size,'black'); b.alpha_composite(c); return b.convert('RGB').resize(((x1-x0)*Z,(y1-y0)*Z),3)
def fills(d):
    """One mask a seed: the bright area round it, stopped by the dark outline."""
    im=big(d); r=im.getchannel('R').filter(ImageFilter.GaussianBlur(.8)).point(lambda v:255 if v>TH else 0); dr=ImageDraw.Draw(r)
    for c in d['cuts']: dr.line([((x-d['box'][0])*Z,(y-d['box'][1])*Z) for x,y in c],fill=0,width=4)
    out=[]
    for x,y in d['seeds']:
        p=((x-d['box'][0])*Z,(y-d['box'][1])*Z); p=max(((p[0]+i,p[1]+j) for i in range(-8,9) for j in range(-8,9)),key=lambda u:im.getpixel(u)[0]); q=r.copy(); assert q.getpixel(p)==255,('seed on dark',x,y); ImageDraw.floodfill(q,p,128); out.append(q.point(lambda v:255 if v==128 else 0))
    return im,out
def grow(m,r):
    a=np.array(m)>127; o=np.zeros_like(a); p=np.pad(a,r)
    for dy in range(-r,r+1):
        for dx in range(-r,r+1):
            if dx*dx+dy*dy<=r*r: o|=p[r+dy:r+dy+a.shape[0],r+dx:r+dx+a.shape[1]]
    return Image.fromarray((o*255).astype(np.uint8))
def ramp(m,s,lo,hi): return m.filter(ImageFilter.GaussianBlur(s)).point(lambda v:max(0,min(255,int((v-lo)*255/(hi-lo)))))
INK=(13,6,4); U=Z*2.052; OFF=dict(claw=(-.4,-3.792),grip=(-.194,2.286))
def hand(d,only=None,skip=(),line=5):
    """Picture (Z x the painting) of the chosen bones: painted colors inside, one even dark line of `line` painting px round them, nothing else."""
    im,m=fills(d); b=Image.new('L',im.size,0)
    for k,q in enumerate(m):
        if (only is None or k in only) and k not in skip: b=ImageChops.lighter(b,q)
    b=b.filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.MinFilter(5))      # pinholes in the shading
    o=Image.new('RGB',im.size,INK); o.paste(im,(0,0),ramp(grow(b,2),1.5,60,200)); o.putalpha(ramp(grow(b,line*Z),3,95,160)); return o
def old(d,name):
    """Where the picture's corner is in master_fiddle.png px, the unit arm.py and bake.py place hands in; one such px is U px here."""
    return tuple((d['box'][i]-OFF[name][i])/2.052 for i in (0,1))
