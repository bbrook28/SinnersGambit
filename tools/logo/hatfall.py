"""rock: how fast the rocking dies (the bowler's curved brim rocks, the flat one did not).
The hat as a rigid body: steady gravity, spin, and contact with the ground along its real outline. Units: the logo's; y grows downward.
fall(P,HAT,start,ground,...) -> list of 2x3 matrices, one per 1/240 s, that carry the hat from its place in the logo."""
import math, numpy as np
from shapes import *
RATE=240; SUB=10
def fall(P,HAT,start,ground,hop=30.,spin=-60.,G=2600.,secs=1.4,bounce=.34,grip=.45,rock=3.):
    """start: matrix that holds the hat when it is let go; hop: how high the jolt throws it; spin: degrees a second at that moment."""
    q=np.vstack([dense(P[n],2.) for n in HAT]); f=lambda M,p:p@M[:,:2].T+M[:,2]
    c0=np.array([(q[:,0].min()+q[:,0].max())/2,(q[:,1].min()+q[:,1].max())/2+4]); r0=q-c0          # weight sits a little toward the brim
    k2=float((r0**2).sum(1).mean())*.8                                                          # inertia over mass
    a0=math.atan2(start[1,0],start[0,0]); c=f(start,c0[None])[0]; a=a0; v=np.array([0.,-math.sqrt(2*G*hop)]); w=math.radians(spin)
    dt=1/(RATE*SUB); out=[]; hits=[]; last=-1.
    for i in range(int(secs*RATE*SUB)+1):
        if i%SUB==0:
            R=np.array([[math.cos(a),-math.sin(a)],[math.sin(a),math.cos(a)]]); out.append(np.column_stack([R,c-R@c0]))
        v[1]+=G*dt; c=c+v*dt; a+=w*dt
        r=r0@np.array([[math.cos(a),math.sin(a)],[-math.sin(a),math.cos(a)]]); y=c[1]+r[:,1]; deep=y.max()-ground
        if deep>0:
            for _ in range(6):                                                                  # a few rounds, so two ends of the brim can carry it together
                t=np.nonzero(y>ground-.4)[0]; vn=v[1]+w*r[t,0]; j=int(vn.argmax())
                if vn[j]<=0: break
                p=r[t[j]]; e=bounce if vn[j]>140 else 0.
                if vn[j]>140 and i*dt-last>.04: hits.append((round(i*dt,3),round(float(vn[j])))); last=i*dt
                jn=(1+e)*vn[j]/(1+p[0]**2/k2); v[1]-=jn; w-=jn*p[0]/k2
                vt=v[0]-w*p[1]; jt=max(-grip*jn,min(grip*jn,vt/(1+p[1]**2/k2))); v[0]-=jt; w+=jt*p[1]/k2
            c[1]-=deep; w*=1-rock*dt                                                               # felt: a little of the rocking dies on the ground
    return out,hits
