"""Independent re-check of the statements being extracted for Lean, at n=4 (the
proofs are general-n; earlier machine checks were n=3 only)."""
import itertools, random, sys
from fractions import Fraction as Fr
n=int(sys.argv[1]) if len(sys.argv)>1 else 4
N=1<<n
def rank_rows(rows):
    basis=[]
    for r in rows:
        for b in basis: r=min(r,r^b)
        if r: basis.append(r)
    return len(basis)
def span(basis):
    s={0}
    for b in basis: s|={x^b for x in s}
    return s
# all subspaces of F_2^n as (dim, list of basis vectors)
subs={}
def gen_subspaces():
    seen={frozenset([0]):[]}
    frontier=[[]]
    while frontier:
        new=[]
        for B in frontier:
            S=span(B)
            for v in range(1,N):
                if v not in S:
                    T=frozenset(span(B+[v]))
                    if T not in seen:
                        seen[T]=B+[v]; new.append(B+[v])
        frontier=new
    return list(seen.values())
SUBS=gen_subspaces()
def matvec(A,z):  # A: tuple of n row-ints ; returns vector Az as int (bit i = row i . z)
    return sum(((bin(A[i]&z).count('1')&1)<<i) for i in range(n))
def bil(A,x,z): return bin(x&matvec(A,z)).count('1')&1
def mrank(A): return rank_rows(list(A))
def restr(A,U,W):  # bit-vector of u^T A w over bases
    v=0;k=0
    for u in U:
        for w in W:
            v|=bil(A,u,w)<<k; k+=1
    return v
def rho(Sb):
    best=len(Sb)
    for U in SUBS:
        cu=n-len(U)
        if cu>=best: continue
        for W in SUBS:
            cw=n-len(W)
            if cu+cw>=best: continue
            r=rank_rows([restr(A,U,W) for A in Sb])
            if cu+cw+r<best: best=cu+cw+r
    return best
def madd(A,B): return tuple(a^b for a,b in zip(A,B))
def elems(Sb):
    out=[]
    for mask in range(1,1<<len(Sb)):
        A=tuple([0]*n)
        for i in range(len(Sb)):
            if mask>>i&1: A=madd(A,Sb[i])
        out.append(A)
    return out
def bias(Sb):
    return (1+sum(Fr(1,2**mrank(A)) for A in elems(Sb)))/2**len(Sb)
def outer(u,v): return tuple((v if (u>>i)&1 else 0) for i in range(n))
def rand_mat(rng,k):
    A=tuple([0]*n)
    for _ in range(k): A=madd(A,outer(rng.randrange(1,N),rng.randrange(1,N)))
    return A
def indep(Sb):
    flat=[sum(r<<(n*i) for i,r in enumerate(A)) for A in Sb]
    return rank_rows(flat)==len(Sb)
if __name__=="__main__":
    rng=random.Random(7); stats={}; tight=0; viol=0; trials=int(sys.argv[2]) if len(sys.argv)>2 else 4000
    # diagonal: rho = n, B=(3/4)^n
    D=[outer(1<<i,1<<i) for i in range(n)]
    for k in range(1,n+1):
        r=rho(D[:k]); b=bias(D[:k]); assert r==k and b==Fr(3,4)**k,(k,r,b)
    print(f"n={n}: diagonal blocks k=1..{n}: rho=k and B=(3/4)^k  OK  ({len(SUBS)} subspaces)")
    for t in range(trials):
        d=rng.choice([1,2,3,3,3]); 
        Sb=[rand_mat(rng,rng.choice([1,1,1,2,2,3])) for _ in range(d)]
        if not indep(Sb): continue
        r=rho(Sb); b=bias(Sb); key=(d,r); stats[key]=stats.get(key,0)+1
        if b>Fr(3,4)**r: viol+=1; print("VIOLATION",Sb,r,b)
        if b==Fr(3,4)**r: tight+=1
    print("samples by (dim,rho):",dict(sorted(stats.items())))
    print(f"violations of B<=(3/4)^rho: {viol};  equality cases: {tight}")
