"""
Referência independente (Python) da matemática do ModCore.
Replica as funções Swift linha a linha e confere os valores esperados
usados em Tests/ModCoreTests. NÃO substitui `swift test`: valida os números
dos testes e a lógica do algoritmo, não a sintaxe/compilação do Swift.
"""
import math, sys

M64 = (1 << 64) - 1
fails = 0
def check(name, cond, detail=""):
    global fails
    if not cond:
        fails += 1
    print(("PASS " if cond else "FAIL ") + name + (f"  [{detail}]" if detail and not cond else ""))

def close(a, b, tol=1e-9): return abs(a - b) <= tol

# ---- Vec2 ----
def add(a,b): return (a[0]+b[0], a[1]+b[1])
def sub(a,b): return (a[0]-b[0], a[1]-b[1])
def mul(a,k): return (a[0]*k, a[1]*k)
def dot(a,b): return a[0]*b[0]+a[1]*b[1]
def cross(a,b): return a[0]*b[1]-a[1]*b[0]
def length(a): return math.sqrt(a[0]*a[0]+a[1]*a[1])
def normalized(a, eps=1e-12):
    l = length(a)
    return (0.0,0.0) if not l > eps else (a[0]/l, a[1]/l)
def clamped(a, mx):
    lim = max(0.0, mx); l = length(a)
    return a if not l > lim else mul(a, lim/l)
def rotated(a, r):
    c, s = math.cos(r), math.sin(r)
    return (a[0]*c - a[1]*s, a[0]*s + a[1]*c)
def lerp(a,b,t): return add(a, mul(sub(b,a), t))
def veq(a,b,tol=1e-9): return close(a[0],b[0],tol) and close(a[1],b[1],tol)

check("add", add((1,2),(3,4)) == (4,6))
check("sub", sub((5,5),(2,3)) == (3,2))
check("mul", mul((1,2),3) == (3,6))
check("div", (4/2, 6/2) == (2,3))
check("dot ortho", dot((1,0),(0,1)) == 0)
check("dot", dot((2,3),(4,5)) == 23)
check("cross xy", cross((1,0),(0,1)) == 1)
check("cross yx", cross((0,1),(1,0)) == -1)
check("cross", cross((2,3),(4,5)) == -2)
check("length 3-4-5", length((3,4)) == 5.0)
check("distance", length(sub((4,5),(1,1))) == 5.0)
check("normalized (0,5)", normalized((0,5)) == (0,1))
check("normalized zero", normalized((0,0)) == (0,0))
check("normalized tiny", normalized((1e-15,0)) == (0,0))
check("normalized unit len", close(length(normalized((3,4))), 1.0, 1e-12))
check("clamp (6,8)->5", veq(clamped((6,8),5), (3,4)))
check("clamp inside", clamped((0.3,0.4),5) == (0.3,0.4))
check("clamp negative max", clamped((3,4),-1) == (0.0,0.0))
check("rotate 90", veq(rotated((1,0), math.pi/2), (0,1)))
check("rotate 180", veq(rotated((1,0), math.pi), (-1,0)))
check("fromAngle 90 len2", veq((math.cos(math.pi/2)*2, math.sin(math.pi/2)*2), (0,2)))
check("angle (0,1)", close(math.atan2(1,0), math.pi/2))
check("angle (-1,0)", close(math.atan2(0,-1), math.pi))
perp = lambda v: (-v[1], v[0])
check("perp (1,0)", perp((1,0)) == (0,1) and dot(perp((3,4)),(3,4)) == 0)
check("lerp .5", veq(lerp((0,0),(10,20),0.5), (5,10)))
check("lerp 0", veq(lerp((3,4),(10,20),0.0), (3,4)))
check("lerp 1", veq(lerp((3,4),(10,20),1.0), (10,20)))

# ---- wrapAngle ----
def wrap(a):
    r = math.fmod(a, 2*math.pi)
    if r > math.pi: r -= 2*math.pi
    elif r <= -math.pi: r += 2*math.pi
    return r
check("wrap 0", wrap(0) == 0)
check("wrap 2pi+0.5", close(wrap(2*math.pi+0.5), 0.5))
check("wrap -2pi-0.5", close(wrap(-2*math.pi-0.5), -0.5))
check("wrap 3pi/2", close(wrap(1.5*math.pi), -0.5*math.pi))
check("wrap -3pi/2", close(wrap(-1.5*math.pi), 0.5*math.pi))
check("wrap pi", close(wrap(math.pi), math.pi))
check("wrap -pi", close(wrap(-math.pi), math.pi))
check("wrap 100 rad in range", all(-math.pi < wrap(x*0.37) <= math.pi + 1e-12 for x in range(-1000,1000)))

# ---- smallestPositiveRoot ----
def spr(a,b,c,eps=1e-9):
    if not all(map(math.isfinite,(a,b,c))): return None
    if abs(a) < 1e-12:
        if not abs(b) >= 1e-12: return None
        t = -c/b
        return t if t > eps else None
    d = b*b - 4*a*c
    if not d >= 0: return None
    sq = math.sqrt(d)
    q = -0.5*(b + (sq if b >= 0 else -sq))
    r1 = q/a
    r2 = c/q if q != 0 else r1
    cand = [r for r in (r1,r2) if r > eps]
    return min(cand) if cand else None

check("roots 1,2 -> 1", close(spr(1,-3,2), 1))
check("roots 2,3 -> 2", close(spr(1,-5,6), 2))
check("roots -1,3 -> 3", close(spr(1,-2,-3), 3))
check("no real roots", spr(1,0,1) is None)
check("both negative", spr(1,3,2) is None)
check("linear 2t-4", close(spr(0,2,-4), 2))
check("linear degenerate", spr(0,0,5) is None)
check("linear negative root", spr(0,2,4) is None)
check("double root", close(spr(1,-2,1), 1))
check("a=-1 (t-1)(t-2)*-1", close(spr(-1,3,-2), 1))
r = spr(1,-1e8,1)
check("stable small root ~1e-8", r is not None and abs(r-1e-8) < 1e-14, str(r))
check("nan input", spr(float('nan'),1,1) is None)
check("root at zero ignored", spr(1,-1,0) == 1.0)  # raízes 0 e 1 -> 1
check("all zero", spr(0,0,0) is None)

# ---- SplitMix64 ----
def splitmix(seed, n):
    s = seed & M64; out = []
    for _ in range(n):
        s = (s + 0x9E3779B97F4A7C15) & M64
        z = s
        z = ((z ^ (z >> 30)) * 0xBF58476D1CE4E5B9) & M64
        z = ((z ^ (z >> 27)) * 0x94D049BB133111EB) & M64
        out.append(z ^ (z >> 31))
    return out
seq0 = splitmix(0, 3)
print("splitmix seed=0:", [hex(v) for v in seq0])
check("splitmix seed 0 matches published vector", seq0[0] == 0xE220A8397B1DCDAF)
print("splitmix seed=42 first:", hex(splitmix(42,1)[0]))
check("seeds differ", splitmix(1,1) != splitmix(2,1))

print(f"\n{'TODOS OS CHECKS PASSARAM' if fails == 0 else str(fails)+' FALHA(S)'}")
sys.exit(1 if fails else 0)
