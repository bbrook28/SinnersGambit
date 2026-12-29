"""The settled Polite Giant logo (Ben, 2026-12-28): the A is the giant, in a red bowler hat and a bow tie.
build() gives each part's outline by name, in logo units (y grows downward; the letters stand on y = 686)."""
from shapes import *
GAP=12
def kern(prev,c,want=GAP):
    """dx for c so its narrowest gap to every shape in prev is `want` (searches as far as needed)."""
    Q=np.vstack([dense([p],2) for p in prev]); B=dense([c],2)   # prev: outlines, c: one outline
    lo=Q[:,0].min()-B[:,0].min(); hi=Q[:,0].max()-B[:,0].min()+want+5
    for _ in range(16):
        m=(lo+hi)/2
        if gap(Q,B,m)<want: lo=m
        else: hi=m
    return hi
def bowtie(cx,cy,s,ring=5):
    w=lambda q:rounded([(q*6,-9,2),(q*47,-31,15),(q*47,31,15),(q*6,9,2)][::q],bow=.05)
    M=mul(T(cx,cy),about(0,0,s,s)); return [[move(w(-1),M)],[move(w(1),M)],[move(oval(0,0,13.5,15),M)]],ring*s
def bowler(cx,cy,s):
    M=mul(T(cx,cy),about(0,0,s,s))
    dome=svgpath('M-42,-4 L-43,-30 C-43,-64 -24,-80 0,-80 C24,-80 43,-64 43,-30 L42,-4 Z')
    brim=svgpath('M-60,-22 C-67,-27.8 -76,-15 -68,-6 C-56,8 -28,12 0,12 C28,12 56,8 68,-6 C76,-15 67,-27.8 60,-22 C48,-12 24,-9 0,-9 C-24,-9 -48,-12 -60,-22 Z')
    return [[move(dome,M)],[move(brim,M)]],5*s
def polite(left,right,base,gap_=8.5,maxs=2):
    lo,hi=.4,maxs
    for _ in range(14):
        s=(lo+hi)/2; row=[]
        for c in (p_,o_,l_,i_,t_,e_):
            c=put(c,about(414,474,s,s,dy=base-474)); row.append(put(c,T(left-box(c)[0] if not row else kern([row[-1][0]],c[0],gap_))))
        if box(row[-1])[2]<right: lo=s
        else: hi=s
    return row
def build():
    """-> outlines by name, and HALO: the clear gap cut around the brim and the knot."""
    body=[rounded([(413,552,30),(485,552,30),(549,686,30),(478,686,24),(470,656,9),(428,656,9),(420,686,24),(349,686,30)])]
    (dome,brim),h1=bowler(449,549,.80); tie,h2=bowtie(449,606,.60)
    i=put(I,T(kern([G[0]],I[0]))); dx=kern([i[0]],body[0])
    while min(gap([i[0]],[c],dx) for c in (body[0],brim[0],dome[0]))<GAP: dx+=.5
    M=T(dx); body,dome,brim=(put(c,M) for c in (body,dome,brim)); tie=[put(c,M) for c in tie]
    n=put(N,T(kern([body[0],brim[0],dome[0]],N[0]))); t=put(TT,T(kern([n[0]],TT[0])))
    pol=polite(box(G)[0]+8,box(t)[2]-8,472)
    P=dict(G=G,I=i,A=body,N=n,T=t); P.update(zip(('s_p','s_o','s_l','s_i','s_T','s_e'),pol)); P.update(crown=dome,brim=brim,bow_left=tie[0],bow_right=tie[1],knot=tie[2])
    return P,dict(brim=h1,knot=h2)
