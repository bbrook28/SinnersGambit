"""Polite Giant logo as clean curves: one path per letter and part, in the pixels of the picture Ben picked."""
import math,re
import numpy as np
from PIL import Image,ImageDraw
CREAM,RED,BLACK,INK='#FCF4E3','#EE412A','#000000','#1C1417'
def corners(s):
    out=[]
    for c in s.split():
        out.append(tuple(float(v) for v in c.split(',')))
    return out
BOW=.01
def edge(a,b,bow):
    """A long edge with a slight outward curve, as if cut by hand."""
    v=b-a
    if not bow or np.linalg.norm(v)<14: return ('L',a,b)
    out=np.array([v[1],-v[0]])*bow*4/3
    return ('C',a,a+v/3+out,a+v*2/3+out,b)
def rounded(pts,k=.6,bow=None):
    bow=BOW if bow is None else bow
    """Polygon with soft corners -> list of cubic/line segments. (x,y,d): rounding starts d from the corner."""
    n=len(pts); seg=[]; first=None; cur=None
    for i in range(n):
        p=np.array(pts[i][:2]); a=np.array(pts[i-1][:2]); b=np.array(pts[(i+1)%n][:2]); d=pts[i][2]
        la,lb=np.linalg.norm(a-p),np.linalg.norm(b-p)
        # two neighbors must fit on their shared edge
        da=min(d,la*d/max(d+pts[i-1][2],1e-9)) if d+pts[i-1][2]>la else d
        db=min(d,lb*d/max(d+pts[(i+1)%n][2],1e-9)) if d+pts[(i+1)%n][2]>lb else d
        s,e=p+(a-p)/la*da,p+(b-p)/lb*db
        if cur is None: first=s
        else: seg.append(edge(cur,s,bow))
        seg.append(('C',s,s+(p-s)*k,e+(p-e)*k,e)); cur=e
    seg.append(edge(cur,first,bow)); return seg
def svgpath(d):
    seg=[];cur=None;t=re.findall(r'[MCLZ]|-?[\d.]+',d);i=0;start=None;cmd=None
    while i<len(t):
        if t[i] in 'MCLZ':
            cmd=t[i];i+=1
            if cmd=='Z':
                seg.append(('L',cur,start)); continue
        g=lambda j:np.array([float(t[i+2*j]),float(t[i+2*j+1])])
        if cmd=='M': cur=start=g(0);i+=2;cmd='L'
        elif cmd=='L': seg.append(('L',cur,g(0)));cur=g(0);i+=2
        else: seg.append(('C',cur,g(0),g(1),g(2)));cur=g(2);i+=6
    return seg
def oval(cx,cy,rx,ry):
    k=.5523; P=lambda x,y:np.array([cx+x*rx,cy+y*ry])
    q=[((1,0),(1,k),(k,1),(0,1)),((0,1),(-k,1),(-1,k),(-1,0)),((-1,0),(-1,-k),(-k,-1),(0,-1)),((0,-1),(k,-1),(1,-k),(1,0))]
    return [('C',*[P(*v) for v in s]) for s in q]
def move(segs,M):
    """M: 2x3 matrix"""
    f=lambda p:M[:,:2]@p+M[:,2]
    return [(s[0],*[f(p) for p in s[1:]]) for s in segs]
def T(dx=0,dy=0): return np.array([[1,0,dx],[0,1,dy]],float)
def mul(A,B): return (np.vstack([A,[0,0,1]])@np.vstack([B,[0,0,1]]))[:2]
def about(cx,cy,sx=1,sy=1,deg=0,dx=0,dy=0):
    a=math.radians(deg);c,s=math.cos(a),math.sin(a)
    R=np.array([[c*sx,-s*sy,0],[s*sx,c*sy,0]],float)
    return mul(T(cx+dx,cy+dy),mul(R,T(-cx,-cy)))
def poly(segs,n=30):
    o=[]
    for s in segs:
        if s[0]=='L': o.append(s[1])
        else:
            for u in np.arange(n)/n: o.append((1-u)**3*s[1]+3*(1-u)**2*u*s[2]+3*(1-u)*u*u*s[3]+u**3*s[4])
    return np.array(o)
def dstr(contours):
    f=lambda p:f'{p[0]:.2f},{p[1]:.2f}'; o=''
    for c in contours:
        o+='M'+f(c[0][1])
        for s in c: o+=('L' if s[0]=='L' else 'C')+' '.join(f(p) for p in (s[2:]))
        o+='Z'
    return o
# ---- measured outlines (contours: outside first, then holes)
G=[svgpath('M222,490 C250,490 272,503 272,523 C272,541 261,551 246,551 C236,551 228,547 218,547 C199,547 186,564 186,583 C186,607 195,624 214,624 C222,624 227,619 227,611 C227,608 225,607 221,607 L218,607 C211,607 208,602 208,593 C208,576 214,568 232,567.5 L246,567.5 C274,567.5 283,580 283,612 C283,660 262,684.5 219,684.5 C150,684.5 114,648 114,584 C114,525 155,490 222,490 Z')]
R=lambda s:rounded(corners(s))
I=[R('294,489,24 381,489,24 385,545,30 380,640,30 380,684,20 293,684,20 290,560,40')]
A=[R('446,490,36 515,490,36 577,682,30 504,682,26 498,647,8 452,648,10 440,682,26 382,682,30 397,605,40'),R('475.5,554,12 495,597,9 455,598,9')]
N=[R('574,492,26 615,492,30 687,552,6 683,495,20 744,495,24 744,682,28 693,682,30 633,621,6 636,682,24 576,682,24 576,610,40 571,540,40')]
TT=[R('752,494,28 909,494,30 906,558,30 860,558,7 869,630,50 869,685,28 779,685,28 780,625,50 789,559,7 750,559,28')]
p_=[R('414,388,22 499,385,33 501,451,32 459,453,4 459,474,18 424,474,20 414,430,30'),R('455,413,5 472,412,8 472,430,8 456,430,5')]
o_=[oval(551,431,47.5,43),oval(552,431.5,13,12)]
l_=[R('606,389,16 645,389,16 644,440,5 678,438,18 680,473,15 609,474,18')]
i_=[R('686,389,17 726,389,17 727,474,17 687,474,17')]
t_=[R('737,389,16 812,388,16 812,421,15 791,421,4 795,473,18 753,474,18 753,422,4 734,422,15')]
e_=[R('822,389,18 889,389,11 889,412,10 860,412,4 860,423,4 883,423,8 883,438.5,7 859,439,3.5 859,449,3.5 893,447,14 895,474,13 819,475,20 816,430,30')]
def hat(cx=337.5,cy=485.5,s=1.0,thick=21,deg=-10.4,ln=126):
    """Upright hat about (0,0) = brim center, then scaled, tilted, placed."""
    h=thick/2
    crown=svgpath('M-37,-9 L-43.5,-70 C-44.5,-79 -41,-82 -34,-83 C-12,-87 12,-87 34,-83 C41,-82 44.5,-79 43.5,-70 L37,-9 Z')
    band=svgpath('M-37,-6 L-39.4,-30 C-14,-34 14,-34 39.4,-30 L37,-6 Z')
    brim=rounded([(-ln/2,-h,h*.98),(ln/2,-h,h*.98),(ln/2,h,h*.98),(-ln/2,h,h*.98)],.5523,0)
    M=mul(T(cx,cy),about(0,0,s,s,deg))
    return {'crown':[move(crown,M)],'band':[move(band,M)],'brim':[move(brim,M)]}
def bow(cx=337.5,cy=539,s=1.0):
    wing=lambda q:rounded([(q*5,-6,1),(q*39,-21.5,9),(q*39,21.5,9),(q*5,6,1)][::q],bow=0)
    M=mul(T(cx,cy),about(0,0,s,s))
    return {'bow_left':[move(wing(-1),M)],'bow_right':[move(wing(1),M)],'ring':[move(oval(0,0,11.7,11.7),M)],'knot':[move(oval(0,0,9.5,9.5),M)]}
def put(cs,M): return [move(c,M) for c in cs]
def box(cs):
    q=np.vstack([poly(c) for c in cs]); return (*q.min(0),*q.max(0))
def dense(cs,step=1.0):
    """Points about 1 pixel apart along the outer outline."""
    q=poly(cs[0]); m=np.roll(q,-1,0); L=np.linalg.norm(m-q,axis=1); o=[]
    for p,r,l in zip(q,m,L):
        k=max(1,int(np.ceil(l/step))); o.append(p+(r-p)*(np.arange(k)/k)[:,None])
    return np.vstack(o)
def gap(a,b,dx=0):
    A_,B_=a if isinstance(a,np.ndarray) else dense(a),b if isinstance(b,np.ndarray) else dense(b)
    return np.sqrt(((A_[:,None]-B_[None]-[dx,0])**2).sum(2).min())
def shift_to(a,b,want):
    """dx for b so the narrowest place between a and b is `want`."""
    A_,B_=dense(a),dense(b); lo=max(-40,box(a)[0]+20-box(b)[0]); hi=80
    for _ in range(14):
        m=(lo+hi)/2
        if gap(A_,B_,m)<want: lo=m
        else: hi=m
    return hi
# ---- drawing
def raster(parts,w,h,M,bg=BLACK,ss=4):
    """parts: list of (contours, fill or None=background)."""
    im=Image.new('RGB',(w*ss,h*ss),bg); d=ImageDraw.Draw(im)
    S=np.array([[ss,0,0],[0,ss,0]],float); MM=mul(S,M)
    for cs,fill in parts:
        if len(cs)==1: d.polygon([tuple(p) for p in poly(move(cs[0],MM))],fill=fill or bg)
        else:
            m=Image.new('L',im.size,0); dm=ImageDraw.Draw(m)
            dm.polygon([tuple(p) for p in poly(move(cs[0],MM))],fill=255)
            for c in cs[1:]: dm.polygon([tuple(p) for p in poly(move(c,MM))],fill=0)
            im.paste(Image.new('RGB',im.size,fill or bg),(0,0),m)
    return im.resize((w,h),Image.LANCZOS)
