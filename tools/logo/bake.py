"""Makes the pieces and the motion table ui/studio_logo.gd plays when the game opens: the Polite Giant logo comes in, the
Master's hands drag it under, and another hand takes the hat. Python with Pillow and numpy; needs only this folder.
    python tools/logo/bake.py      -> assets/logo/*.png and assets/logo/motion.json
The motion is Ben's settled clip of 2026-12-28 ("Looks good. Let's use it"), number for number: change it here, never in
the files it writes. hat_tip.wav is the opening's rough stand-in sound, kept for the audio pass; nothing plays it.
Units: the logo's (see logo.py). A row is a 2 x 3 matrix that carries a piece from its own place to where it is at that
frame, plus, for a piece that comes in from off screen, how much of that way is still ahead (1: all of it, 0: there), so
it starts outside any screen."""
import json,os
from logo import *
import hatfall as HF, bones as BN, arm as RM
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','assets','logo')
DENSE=3.                                   # picture px per logo unit: the largest screens (open Duo, 13 inch iPad, sideways) draw the logo at almost 3
HANDS=2.2                                  # the same for the painted hands: larger, their detail blurs when a phone draws them small
PAD=6                                      # empty px round each picture, so its edge stays soft when it is drawn smaller
P,HALO=build(); FPS=60; BASE=686.; HAT=('crown','brim'); TIE=('bow_left','bow_right','knot'); SMALL=('s_p','s_o','s_l','s_i','s_T','s_e')
b_=box(P['brim']); C=(b_[0]+b_[2])/2; BRIM=b_[3]-12*.8; k_=box(P['knot']); TIE_Y=(k_[1]+k_[3])/2
all_=np.array([box(c) for c in P.values()]); X0,Y0=all_[:,:2].min(0); X1,Y1=all_[:,2:].max(0)
# ---- the opening: the words come in, the hat lands
SLOW=((0,0),(.2,.2),(.55,.5),(.70,.5),(1.24,1.0),(1.32,1.0),(1.67,1.3))   # clip seconds, pose seconds
FIRST,LAST,STILL=9,100,18                  # the clip's frames used from the opening, then how long the finished logo stands
pt=lambda t:float(np.interp(t,*zip(*SLOW)))
cl=lambda u:min(1.,max(0.,u)); seg=lambda t,a,b:cl((t-a)/(b-a))
out3=lambda u:1-(1-u)**3; smooth=lambda u:u*u*(3-2*u)
def back(u,s=1.4): u-=1; return 1+(s+1)*u**3+s*u*u
def dip(t,a,b): return math.sin(math.pi*seg(t,a,b))      # 0 -> 1 -> 0
UP0=lambda k:.5+.03*k                      # when GIANT's letter k starts to rise; POLITE is in place by .5
OVER,HOP,HOPT=.9,22.,.19                   # GIANT's overshoot; how high and how long POLITE is bumped (starts as fast as GIANT is moving)
def hop(n,t):
    """POLITE's letter n is knocked up when the first GIANT letter under it reaches its place."""
    b=box(P[n]); k=min(k for k,g in enumerate('GIANT') if box(P[g])[0]<b[2] and box(P[g])[2]>b[0])
    u=seg(t,UP0(k)+.3/(OVER+1),UP0(k)+.3/(OVER+1)+HOPT)  # back(u,s) first passes 1 at u=1/(s+1)
    return -HOP*4*u*(1-u)
def opening(t):
    """{piece: (matrix, share of its way in still ahead)} at pose time t"""
    o={}
    for k,n in enumerate('GIANT'):
        t0=UP0(k); r=(1-back(seg(t,t0,t0+.3),OVER))*320; q=.09*dip(t,t0+.27,t0+.38)+(.05*dip(t,1.17,1.30) if n=='A' else 0)
        b=box(P[n]); o[n]=(about((b[0]+b[2])/2,BASE,1+q*.3,1-q,dy=r),0.)
    for k,n in enumerate(SMALL):
        u=seg(t,.2+.015*k,.42+.015*k)
        if u>0: o[n]=(T(0,hop(n,t)),1-back(u,0.))
    b=seg(t,1.12,1.30)
    if b>0: s=max(.01,back(b,.45)); o['tie']=(about(C,TIE_Y,s,s),0.)
    if t>1.: sq=.13*dip(t,1.17,1.27); o['hat']=(about(C,BRIM+9.6,1+sq*.6,1-sq),1-seg(t,1.,1.17)**2)
    return o
# ---- dragged under: hands up in one motion, the logo resists, gives way, the hat hops and falls, another hand takes it
HOLD,YANK,GONE=.60,.87,1.08                # the hands pull from HOLD, the logo resists until YANK, then goes under by GONE
RISE,UP,GRAB,PULL,DOWN=1.96,2.50,2.74,2.92,3.58   # the hat lies still for about .2 s before the hand shows (Ben, 2026-12-28)
END=219                                    # frames; all black at DOWN
def kf(t,*K):
    """K: (time, value). Eased between keys; a 3rd item names that step's own easing."""
    if t<=K[0][0]: return float(K[0][1])
    for a,b in zip(K,K[1:]):
        if t<=b[0]: f=b[2] if len(b)>2 else smooth; return a[1]+(b[1]-a[1])*f((t-a[0])/(b[0]-a[0]))
    return float(K[-1][1])
fast=lambda u:u*u*u; one=lambda u:1-(1-u)**2.4*(1+1.4*u)          # one: a single smooth motion up, slowing into the grip
def strain(t):
    """0 at rest, 1 when the logo is about to give; it trembles more the harder it is pulled."""
    u=seg(t,HOLD,YANK); return (1-(1-u)**2)+.10*u*math.sin(2*math.pi*13*(t-HOLD)) if t<YANK else 1-seg(t,YANK,YANK+.06)
def logo_at(t):
    """How the whole logo is squashed, tipped, and sunk at t."""
    k=strain(t); sink=kf(t,(YANK,0),(GONE,400,lambda u:u*u)); go=seg(t,YANK,GONE)
    return mul(T(0,sink),about(130,BASE,1+.04*k,1-.15*k+.06*go,deg=2.6*k+3*go))
def riding(A):
    """The hat on the logo: it goes where the top of the A goes, but is never squashed itself."""
    p=A@np.array([C,BRIM,1.]); return about(C,BRIM,deg=math.degrees(math.atan2(A[1,0],A[0,0])),dx=p[0]-C,dy=p[1]-BRIM)
THROW=dict(hop=62.,spin=99.,G=2400.,bounce=.62,rock=25.)          # searched for: it lands upright
FALL,HITS=HF.fall(P,HAT,riding(logo_at(YANK)),BASE,**THROW)
assert abs(math.degrees(math.atan2(FALL[-1][1,0],FALL[-1][0,0])))<1.5,'the hat does not end upright: search THROW again'
REST=(FALL[-1][:,:2]@np.array([C,BRIM])+FALL[-1][:,2])[0]-C      # how far the hat ends up to the side
def shake(t):
    """The jolt as the logo gives way. Only the logo and the hands shake: on the hat, alone on black, it reads as jitter."""
    u=t-YANK
    if not 0<=u<.30: return 0.,0.
    e=22*(1-u/.30)**1.5; return e*math.sin(2*math.pi*12*u),.5*e*math.sin(2*math.pi*9*u)
HOLDS=(800,384); PINCH=(389,646)           # where each hand takes hold, in master_fiddle.png px
FLIP=np.array([[-1,0,0],[0,1,0]],float); GRIP_K=BN.U/1.25; ARM_K=RM.K/1.75     # the hands' own picture px per logo unit
def under(t):
    A=mul(T(*shake(t)),logo_at(t)); o=dict(logo=(A,0.))
    if t<GONE+.02:
        for n,x,t0,t1,dg,f in (('hand_left',205,0,.54,4,True),('hand_right',735,.05,HOLD,-4,False)):
            g=A@np.array([x,505.,1.]); R_=mul(T(g[0],g[1]+kf(t,(t0,215),(t1,0,one))),about(0,0,deg=-dg)); o[n]=(mul(R_,FLIP) if f else R_,0.)
    hat=riding(A) if t<YANK else FALL[min(len(FALL)-1,round((t-YANK)*HF.RATE))]
    tx,ty=C-14+REST,618.                   # the other hand: up beside and above the hat, a pause, down on the hat, a tug, under
    hx=kf(t,(RISE,tx+175),(UP,tx+70),(GRAB-.16,tx+66),(GRAB,tx,fast))
    hy=kf(t,(RISE,1010),(UP,498),(GRAB-.24,498),(GRAB-.12,484),(GRAB,ty,fast),(PULL,ty),(PULL+.50,ty+125,lambda u:u**1.25),(DOWN,ty+345,lambda u:u**1.3))
    turn=kf(t,(UP,8),(GRAB-.12,12),(GRAB,-6,fast),(GRAB+.1,-2))
    pull=hy-ty if t>=PULL else 0.; sq=kf(t,(GRAB,1),(GRAB+.05,.88),(GRAB+.16,.97),(PULL,.97))
    o['hat']=(mul(T(0,pull),mul(about(C+REST,BASE,2-sq,sq),hat)),0.)
    if RISE<t<DOWN+.05:
        d=(np.array(PINCH)-np.array(RM.WR))*1.75; a=math.radians(turn)          # wrist to fingertips; the picture is flipped
        wx,wy=hx+d[0]*math.cos(a)+d[1]*math.sin(a),hy+d[0]*math.sin(a)-d[1]*math.cos(a)
        o['forearm']=(T(wx,wy),0.); o['last_hand']=(mul(T(wx,wy),about(0,0,deg=turn)),0.)
    return o
# ---- the pictures
def flat(names,color):
    """One picture of flat-colored parts; round a part with a gap, what lies under it is cut away. -> picture, its place"""
    ss=4; b=np.array([box(P[n]) for n in names]); x0,y0=b[:,:2].min(0)-PAD/DENSE; w,h=(np.ceil((b[:,2:].max(0)-b[:,:2].min(0))*DENSE)+2*PAD).astype(int)
    k=DENSE*ss; f=lambda c:[((x-x0)*k,(y-y0)*k) for x,y in poly(c)]; a=Image.new('L',(w*ss,h*ss),0); d=ImageDraw.Draw(a)
    for n in names:
        q=f(P[n][0]); r=HALO.get(n,0)*k
        if r:
            for u,v in zip(q,q[1:]+q[:1]): d.line((*u,*v),fill=0,width=round(2*r))
            for x,y in q[::2]: d.ellipse((x-r,y-r,x+r,y+r),fill=0)
        d.polygon(q,fill=255)
        for c in P[n][1:]: d.polygon(f(c),fill=0)
    im=Image.new('RGB',(w,h),color); im.putalpha(a.resize((w,h),Image.LANCZOS)); return im,[x0,y0,w/DENSE,h/DENSE]
def shrunk(im,k,at,flip=False):
    """A hand at HANDS; at: the spot of the picture that is its own place (0, 0); k: its px per logo unit."""
    if flip: im=im.transpose(Image.FLIP_LEFT_RIGHT); at=(im.width-at[0],at[1])
    p=round(PAD*k/HANDS)+1; q=Image.new('RGBA',(im.width+2*p,im.height+2*p),(*BN.INK,0)); q.paste(im,(p,p)); w,h=round(q.width*HANDS/k),round(q.height*HANDS/k)
    q=q.convert('RGBa').resize((w,h),Image.LANCZOS).convert('RGBA')          # premultiplied, so no color bleeds in from the empty part
    return q,[-(at[0]+p)/k,-(at[1]+p)/k,(im.width+2*p)/k,(im.height+2*p)/k]
def pictures():
    o={n:flat((n,),CREAM) for n in ('G','I','A','N','T',*SMALL)}; o['hat']=flat(HAT,RED); o['tie']=flat(TIE,RED)
    cx,cy=BN.old(BN.GRIP,'grip'); o['hand']=shrunk(BN.hand(BN.GRIP),GRIP_K,((HOLDS[0]-cx)*BN.U,(HOLDS[1]-cy)*BN.U))
    o['forearm']=shrunk(RM.FORE,ARM_K,RM.SEAT,True); o['last_hand']=shrunk(RM.HAND,ARM_K,(RM.K*(RM.WR[0]-RM.OX),RM.K*(RM.WR[1]-RM.OY)),True); return o
# ---- the table
def table(pics):
    row=lambda m,s,way:[round(float(v),5) for v in m[:,:2].ravel()]+[round(float(v),3) for v in m[:,2]]+([round(float(s),5)] if way else [])
    frames=[opening(pt(i/FPS)) for i in range(FIRST,LAST)]+[under(0.)]*STILL+[under(i/FPS) for i in range(END)]; split=LAST-FIRST
    order=[(n,n,'letters') for n in ('G','I','A','N','T',*SMALL)]+[('tie','tie','letters'),('hat','hat',''),('hand_left','hand',''),('hand_right','hand',''),('forearm','forearm',''),('last_hand','last_hand','')]
    S=1080*.84/(X1-X0); hat_low=box(P['brim'])[3]; pieces=[]
    for n,f,on in order:
        got=[(i,fr[n]) for i,fr in enumerate(frames[:split] if on else frames) if n in fr]; a=got[0][0]; assert [i for i,_ in got]==list(range(a,a+len(got))),n
        way='right' if n in SMALL else 'top' if n=='hat' else ''
        r=[row(m,s,way) for _,(m,s) in got]
        while on and len(r)>1 and r[-1]==r[-2]: r.pop()               # a letter stays in its last place
        pieces.append(dict(name=n,file=f+'.png',rect=[round(float(v),4) for v in pics[f][1]],on_logo=bool(on),way=way,first=a,rows=r))
    # how high the action reaches once the hat has landed: a low screen makes the logo smaller to leave room for it
    ends=lambda x,y,w,h:((x,y),(x+w,y),(x,y+h),(x+w,y+h))
    top=min((fr[n][0]@np.array([x,y,1.]))[1] for fr in frames[split:] for n,f,on in order if n in fr and not on for x,y in ends(*pics[f][1]))
    return dict(fps=FPS,frames=len(frames),bounds=[round(float(v),3) for v in (X0,Y0,X1,Y1)],ground=BASE,top=round(float(top),1),
        right=dict(edge=round(float(box(P['s_p'])[0]),3),spare=40.),above=dict(edge=round(float(hat_low),3),spare=round(float(950-(hat_low-((Y0+Y1)/2-960/S))),3)),
        logo=dict(first=split,rows=[row(*fr['logo'],'') for fr in frames[split:]]),pieces=pieces)
if __name__=='__main__':
    os.makedirs(OUT,exist_ok=True); pics=pictures()
    for n,(im,_) in pics.items(): im.save(os.path.join(OUT,n.lower()+'.png'),optimize=True)
    t=table(pics)
    for p in t['pieces']: p['file']=p['file'].lower()
    open(os.path.join(OUT,'motion.json'),'w',newline='\n').write(json.dumps(t,separators=(',',':'))+'\n')
    print({k:v for k,v in t.items() if k not in ('logo','pieces')}); print({n:im.size for n,(im,_) in pics.items()})
