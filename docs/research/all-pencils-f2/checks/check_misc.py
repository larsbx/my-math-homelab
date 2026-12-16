import sys, random, itertools
from fractions import Fraction as Fr
sys.argv=[sys.argv[0],'4']
import check_n4 as C
n=C.n
# (1) exponent identity for the generic-pencil union bound
idok=all((pp*(m-pp)+qq*(m-qq)+(pp+qq+1)*(m-pp-qq-1)-(m-pp)*(m-qq)*(pp+qq+1))+m*m-m+1
  ==(1-pp-qq)*pp*qq+(pp+qq)*(-m*m+m*(pp+qq)+3*m-2*(pp+qq)-2) for m in range(-6,7) for pp in range(-6,7) for qq in range(-6,7))
print("exponent identity (integer grid 13^3, degree<=3 polynomial):", idok)
ok=all((pp*(m-pp)+qq*(m-qq)+(pp+qq+1)*(m-pp-qq-1)-(m-pp)*(m-qq)*(pp+qq+1))<=-m*m+m-1
       for m in range(2,40) for pp in range(m) for qq in range(m-pp))
print("E(p,q) <= -n^2+n-1 for 2<=n<40, p+q<n:", ok)
# (2) equality characterisation at n=4
rng=random.Random(11); eq=0; bad=0
def factor(A):
    rows=[r for r in A if r]; v=rows[0]; u=sum((1<<i) for i,r in enumerate(A) if r)
    return u,v
for _ in range(2500):
    d=rng.choice([1,2,3,3]); Sb=[C.rand_mat(rng,rng.choice([1,1,2])) for _ in range(d)]
    if not C.indep(Sb): continue
    r=C.rho(Sb); bz=C.bias(Sb)
    if bz==Fr(3,4)**r:
        eq+=1
        r1=[A for A in C.elems(Sb) if C.mrank(A)==1]
        good=False
        for T in itertools.combinations(r1,d):
            us=[factor(A)[0] for A in T]; vs=[factor(A)[1] for A in T]
            if C.indep(list(T)) and C.rank_rows(us)==d and C.rank_rows(vs)==d: good=True;break
        if not (good and r==d): bad+=1
print(f"equality cases {eq}; not of independent-rank-one-block form: {bad}")
# (3) U V^T = 0  =>  rank U + rank V <= k   (k = 4 summands), random over F_2^4
viol=0;cnt=0
for _ in range(200000):
    us=[rng.randrange(16) for _ in range(4)]; vs=[rng.randrange(16) for _ in range(4)]
    S=tuple([0]*4)
    for u,v in zip(us,vs): S=C.madd(S,C.outer(u,v))
    if any(S): continue
    cnt+=1
    if C.rank_rows(us)+C.rank_rows(vs)>4: viol+=1
print(f"sum u_i v_i^T=0 (4 terms, incl. zero vectors): {cnt} cases, rank U+rank V>4: {viol}")
