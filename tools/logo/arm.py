"""The hand that takes the hat: the claw hand on a forearm made of the other arm's two bones, long enough to reach the ground."""
import bones as BN
from PIL import Image
import numpy as np
K=BN.U; Z=BN.Z                              # picture px per master_fiddle.png px
HAND=BN.hand(BN.CLAW); OX,OY=BN.old(BN.CLAW,'claw')
def fore():
    """The two bones stood upright; from CUT down, their straight shafts are drawn out long."""
    d=dict(BN.GRIP,box=(1400,1030,1760,1300)); im,m=BN.fills(d|dict(seeds=BN.GRIP['seeds'][23:])); b=Image.new('L',im.size)
    for q in m: b=BN.ImageChops.lighter(b,q)
    im.putalpha(b.filter(BN.ImageFilter.MaxFilter(5)).filter(BN.ImageFilter.MinFilter(5)))
    p=Image.new('RGBA',(1000,1000),(0,0,0,0)); p.paste(im,(140,200)); p=p.rotate(TURN,center=(500,300),resample=Image.BICUBIC); p=p.crop(p.getbbox())
    top=p.crop((0,0,p.width,CUT)); row=p.crop((0,CUT-6,p.width,CUT)).resize((p.width,1),Image.BOX).resize((p.width,LONG))
    q=Image.new('RGBA',(p.width+60,CUT+LONG+30)); q.paste(row,(30,30+CUT)); q.paste(top,(30,30))
    for y in range(FADE): w=y/FADE; r_=Image.blend(p.crop((0,CUT-FADE+y,p.width,CUT-FADE+y+1)),row.crop((0,0,p.width,1)),w*w*(3-2*w)); q.paste(r_,(30,30+CUT-FADE+y))   # no seam
    a=q.getchannel('A').point(lambda v:255 if v>127 else 0)
    o=Image.new('RGB',q.size,BN.INK); o.paste(q.convert('RGB'),(0,0),BN.ramp(a,1.2,90,200)); o.putalpha(BN.ramp(BN.grow(a,5*Z),3,95,160)); return o
TURN,CUT,LONG,FADE=24,250,1150,90
FORE=fore()
WR=(272,583)                                # the wrist, in master_fiddle.png px
SEAT=(FORE.width//2-2,34)                     # the spot of the forearm picture that sits under the wrist
def claw(bend=0.):
    """The whole arm. bend: the hand's own turn at the wrist. Returns the picture (K px per old px) and where the pinching fingertips are in it."""
    q=Image.new('RGBA',(1500,2000)); wx,wy=450,450
    q.alpha_composite(FORE,(wx-SEAT[0],wy-SEAT[1]))
    ox,oy=round(wx-K*(WR[0]-OX)),round(wy-K*(WR[1]-OY)); h=Image.new('RGBA',q.size); h.alpha_composite(HAND,(ox,oy)); h=h.rotate(bend,center=(wx,wy),resample=Image.BICUBIC); q.alpha_composite(h)
    a=np.radians(-bend); d=K*np.array([389-WR[0],646-WR[1]]); return q,np.array([wx+d[0]*np.cos(a)-d[1]*np.sin(a),wy+d[0]*np.sin(a)+d[1]*np.cos(a)])
