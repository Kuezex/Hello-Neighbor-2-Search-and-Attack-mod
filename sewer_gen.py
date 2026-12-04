# Gera os túneis dos bueiros do EstilingueMod:
#   <mod>/boeiros.lua            (salas, túneis, escadas, lâmpadas, colisão, placas)
#   <mod>/texturas/boeiro_*.png  (metal, lâmpada, tampa vista de baixo e reservas)
#   prévia vista de cima (png)
# uso: python sewer_gen.py <pasta EstilingueMod> <previa.png>
import math, os, sys, random
from PIL import Image, ImageDraw, ImageFilter
import numpy as np

MOD = sys.argv[1]
PREVIEW = sys.argv[2]

CELL = 100.0          # grade dos túneis (cm)
ZF = -2000.0          # chão das calçadas
CEIL_H = 300.0        # altura do teto
ZC = ZF + CEIL_H
CHAN_D = 30.0         # fundo do canal de água, abaixo da calçada
WATER_Z = ZF - 12.0   # nível da água
SHAFT_H = 500.0       # poço acima de cada sala (até a tampa)
TOP = ZC + SHAFT_H
CH_R = 2              # sala de 5x5 células debaixo de cada bueiro
LAMP_EVERY = 6        # lâmpada a cada 6 células de túnel

# Tampas de bueiro do mapa (decalques MI_RoadsAsset_0X dos níveis Decals_Main_New e Decals_Barn_New)
MANHOLES = [
    (646, 3356, -1), (-2345, -4999, 4), (-2050, -5925, -11), (-3095, -4392, 29),
    (2712, 2783, 2), (2053, 2301, 0), (5410, 2209, 30), (8581, 1564, 140),
    (5161, 2767, 27), (7914, 1320, 142), (11462, -1946, 47), (-1444, 7384, -7),
    (-675, 1099, -4), (-2416, -1405, -13), (-2454, -257, -7), (119, -6701, -82),
    (-853, -6579, -52), (4306, -6295, -148), (6402, -5525, -156), (10006, -2349, 56),
    (8984, -2569, 34), (-3630, 11752, 3),
    (-5913, -7879, 390), (-6633, -6615, 397),
    (4827, -7153, -152), (4671, -6776, -149),
]
HOUSES = [("NEIGHBOR'S HOUSE", 1473, -9442), ("BAKER'S HOUSE", 3495, 4981), ("MAYOR'S HOUSE", -6650, 8500),
          ("TAXIDERMIST'S HOUSE", 3751, -17514), ("TREEHOUSE", 393, -4536), ("BARN", 7150, -8950)]

# materiais (índice no Lua = posição + 1)
MATS = ["wall", "floor", "chan", "water", "ceil", "metal", "lamp", "cover"]
M = {n: i + 1 for i, n in enumerate(MATS)}

random.seed(7)


def cell_of(x, y):
    return (int(math.floor(x / CELL)), int(math.floor(y / CELL)))


# ---------------- grafo: árvore mínima + atalhos ----------------
pts = [(float(x), float(y)) for x, y, z in MANHOLES]
N = len(pts)


def dist(a, b):
    return math.hypot(pts[a][0] - pts[b][0], pts[a][1] - pts[b][1])


inside = {0}
edges = []
while len(inside) < N:
    best = min((dist(a, b), a, b) for a in inside for b in range(N) if b not in inside)
    edges.append((best[1], best[2]))
    inside.add(best[2])


def path_len(a, b, E):
    adj = {i: [] for i in range(N)}
    for u, v in E:
        adj[u].append((v, dist(u, v)))
        adj[v].append((u, dist(u, v)))
    import heapq
    D = {a: 0.0}
    q = [(0.0, a)]
    while q:
        d0, u = heapq.heappop(q)
        if u == b:
            return d0
        if d0 > D.get(u, 1e18):
            continue
        for v, w in adj[u]:
            if d0 + w < D.get(v, 1e18):
                D[v] = d0 + w
                heapq.heappush(q, (d0 + w, v))
    return 1e18


extra = []
for a in range(N):
    near = sorted((dist(a, b), b) for b in range(N) if b != a)[:3]
    for dd, b in near:
        e = (min(a, b), max(a, b))
        if e in [(min(u, v), max(u, v)) for u, v in edges + extra]:
            continue
        if dd < 4200 and path_len(a, b, edges + extra) > 1.8 * dd:
            extra.append(e)
E_ALL = edges + extra

# ---------------- grade: salas e túneis ----------------
mcell = [cell_of(x, y) for x, y in pts]
chamber = set()
for (ci, cj) in mcell:
    for di in range(-CH_R, CH_R + 1):
        for dj in range(-CH_R, CH_R + 1):
            chamber.add((ci + di, cj + dj))
open_ = set(chamber)
centers = []   # caminhos (lista de células do meio) de cada túnel


def route(a, b, first_x):
    (i0, j0), (i1, j1) = mcell[a], mcell[b]
    line = []
    if first_x:
        step = 1 if i1 >= i0 else -1
        for i in range(i0, i1 + step, step):
            line.append((i, j0))
        step = 1 if j1 >= j0 else -1
        for j in range(j0 + step, j1 + step, step):
            line.append((i1, j))
    else:
        step = 1 if j1 >= j0 else -1
        for j in range(j0, j1 + step, step):
            line.append((i0, j))
        step = 1 if i1 >= i0 else -1
        for i in range(i0 + step, i1 + step, step):
            line.append((i, j1))
    band = set()
    for (i, j) in line:
        for di in (-1, 0, 1):
            for dj in (-1, 0, 1):
                band.add((i + di, j + dj))
    return line, band


for a, b in sorted(E_ALL, key=lambda e: dist(*e)):
    la, ba = route(a, b, True)
    lb, bb = route(a, b, False)
    na, nb = len(ba - open_), len(bb - open_)
    line, band = (la, ba) if na <= nb else (lb, bb)
    open_ |= band
    centers.append(line)

channel = set()
for line in centers:
    for c in line:
        if c not in chamber:
            channel.add(c)
# canal só onde a água tem calçada dos dois lados (nada de canal encostado na parede)
def lateral_ok(c):
    i, j = c
    return ((i - 1, j) in open_ and (i + 1, j) in open_) or ((i, j - 1) in open_ and (i, j + 1) in open_)
channel = {c for c in channel if lateral_ok(c)}
shaft = set(mcell)


def fz(c):
    return ZF - CHAN_D if c in channel else ZF


# ---------------- retângulos (junta células) ----------------
def rects(cells):
    cells = set(cells)
    out = []
    for (i, j) in sorted(cells, key=lambda c: (c[1], c[0])):
        if (i, j) not in cells:
            continue
        i1 = i
        while (i1 + 1, j) in cells:
            i1 += 1
        j1 = j
        while all((ii, j1 + 1) in cells for ii in range(i, i1 + 1)):
            j1 += 1
        for ii in range(i, i1 + 1):
            for jj in range(j, j1 + 1):
                cells.discard((ii, jj))
        out.append((i, j, i1, j1))
    return out


def rxy(r):
    i0, j0, i1, j1 = r
    return i0 * CELL, (i1 + 1) * CELL, j0 * CELL, (j1 + 1) * CELL


quads = []   # (mat, ax, sg, c, a0, a1, b0, b1)  ax: 1=X 2=Y 3=Z; sg: lado visível


def quad(m, ax, sg, c, a0, a1, b0, b1):
    if a1 - a0 < 0.01 or b1 - b0 < 0.01:
        return
    quads.append((M[m], ax, sg, c, a0, a1, b0, b1))


walk = open_ - channel
for r in rects(walk):
    x0, x1, y0, y1 = rxy(r)
    quad("floor", 3, 1, ZF, x0, x1, y0, y1)
for r in rects(channel):
    x0, x1, y0, y1 = rxy(r)
    quad("chan", 3, 1, ZF - CHAN_D, x0, x1, y0, y1)
    quad("water", 3, 1, WATER_Z, x0, x1, y0, y1)
for r in rects(open_ - shaft):
    x0, x1, y0, y1 = rxy(r)
    quad("ceil", 3, -1, ZC, x0, x1, y0, y1)

# paredes e degraus (juntando os pedaços em fila)
segs = {}


def seg(m, ax, sg, c, a0, a1, b0, b1):
    segs.setdefault((m, ax, sg, c, b0, b1), []).append((a0, a1))


DIRS = [(1, 0), (-1, 0), (0, 1), (0, -1)]
for (i, j) in open_:
    for di, dj in DIRS:
        nb = (i + di, j + dj)
        if di == 1:
            ax, sg, c, a0, a1 = 1, -1, (i + 1) * CELL, j * CELL, (j + 1) * CELL
        elif di == -1:
            ax, sg, c, a0, a1 = 1, 1, i * CELL, j * CELL, (j + 1) * CELL
        elif dj == 1:
            ax, sg, c, a0, a1 = 2, -1, (j + 1) * CELL, i * CELL, (i + 1) * CELL
        else:
            ax, sg, c, a0, a1 = 2, 1, j * CELL, i * CELL, (i + 1) * CELL
        if nb not in open_:
            seg("wall", ax, sg, c, a0, a1, fz((i, j)), ZC)
        elif (i, j) not in channel and nb in channel:
            # degrau: lateral da calçada, vista de dentro do canal (lado do vizinho)
            seg("chan", ax, -sg, c, a0, a1, ZF - CHAN_D, ZF)
for (m, ax, sg, c, b0, b1), lst in segs.items():
    lst.sort()
    cur = None
    for a0, a1 in lst:
        if cur and abs(cur[1] - a0) < 0.01:
            cur[1] = a1
        else:
            if cur:
                quad(MATS[m - 1] if isinstance(m, int) else m, ax, sg, c, cur[0], cur[1], b0, b1)
            cur = [a0, a1]
    if cur:
        quad(MATS[m - 1] if isinstance(m, int) else m, ax, sg, c, cur[0], cur[1], b0, b1)


# caixas vistas de fora (escada, lâmpadas)
def box(m, x0, x1, y0, y1, z0, z1, faces="xXyYzZ", mz=None):
    if "x" in faces: quad(m, 1, -1, x0, y0, y1, z0, z1)
    if "X" in faces: quad(m, 1, 1, x1, y0, y1, z0, z1)
    if "y" in faces: quad(m, 2, -1, y0, x0, x1, z0, z1)
    if "Y" in faces: quad(m, 2, 1, y1, x0, x1, z0, z1)
    if "z" in faces: quad(mz or m, 3, -1, z0, x0, x1, y0, y1)
    if "Z" in faces: quad(m, 3, 1, z1, x0, x1, y0, y1)


# poço, tampa e escada de cada bueiro
for (ci, cj) in sorted(shaft):
    x0, x1, y0, y1 = ci * CELL, (ci + 1) * CELL, cj * CELL, (cj + 1) * CELL
    yc = (y0 + y1) / 2
    quad("wall", 1, 1, x0, y0, y1, ZC, TOP)
    quad("wall", 1, -1, x1, y0, y1, ZC, TOP)
    quad("wall", 2, 1, y0, x0, x1, ZC, TOP)
    quad("wall", 2, -1, y1, x0, x1, ZC, TOP)
    quad("cover", 3, -1, TOP, x0, x1, y0, y1)
    # escada encostada no lado -X do poço, descendo até o chão da sala
    for yy in (yc - 24, yc + 24):
        box("metal", x0 + 8, x0 + 14, yy - 3, yy + 3, ZF, TOP - 4, faces="Xy Y".replace(" ", ""))
    z = ZF + 28
    while z < TOP - 20:
        box("metal", x0 + 9, x0 + 13, yc - 21, yc + 21, z - 2, z + 2, faces="XzZ")
        z += 30

# lâmpadas: uma em cada sala e ao longo dos túneis
lamps = []


def try_lamp(x, y, mind=380.0):
    for lx, ly in lamps:
        if math.hypot(lx - x, ly - y) < mind:
            return False
    lamps.append((x, y))
    return True


for (ci, cj) in mcell:
    try_lamp((ci + 2) * CELL, (cj - 1) * CELL, 250.0)   # canto da sala (longe do poço)
for line in centers:
    k = 0
    for c in line:
        k += 1
        if c in chamber:
            k = 0
            continue
        if k % LAMP_EVERY == 0:
            try_lamp((c[0] + 0.5) * CELL, (c[1] + 0.5) * CELL)
for (lx, ly) in lamps:
    box("metal", lx - 16, lx + 16, ly - 16, ly + 16, ZC - 9, ZC, faces="xXyYz", mz="lamp")

# ---------------- colisão (caixas invisíveis) ----------------
cols = []   # centro e meia-medida


def col(x0, x1, y0, y1, z0, z1):
    cols.append(((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2, (x1 - x0) / 2, (y1 - y0) / 2, (z1 - z0) / 2))


for r in rects(walk):
    x0, x1, y0, y1 = rxy(r)
    col(x0, x1, y0, y1, ZF - 50, ZF)
for r in rects(channel):
    x0, x1, y0, y1 = rxy(r)
    col(x0, x1, y0, y1, ZF - CHAN_D - 50, ZF - CHAN_D)
for r in rects(open_ - shaft):
    x0, x1, y0, y1 = rxy(r)
    col(x0, x1, y0, y1, ZC, ZC + 50)
solid = set()
for (i, j) in open_:
    for di in (-1, 0, 1):
        for dj in (-1, 0, 1):
            nb = (i + di, j + dj)
            if nb not in open_:
                solid.add(nb)
for r in rects(solid):
    x0, x1, y0, y1 = rxy(r)
    col(x0, x1, y0, y1, ZF - CHAN_D - 90, ZC + 60)
for (ci, cj) in sorted(shaft):
    x0, x1, y0, y1 = ci * CELL, (ci + 1) * CELL, cj * CELL, (cj + 1) * CELL
    col(x0 - 30, x0, y0 - 30, y1 + 30, ZC, TOP + 40)
    col(x1, x1 + 30, y0 - 30, y1 + 30, ZC, TOP + 40)
    col(x0, x1, y0 - 30, y0, ZC, TOP + 40)
    col(x0, x1, y1, y1 + 30, ZC, TOP + 40)
    col(x0, x1, y0, y1, TOP, TOP + 40)


# ---------------- nomes dos lugares ----------------
def label_for(x, y):
    best = min((math.hypot(x - hx, y - hy), n) for n, hx, hy in HOUSES)
    d, n = best
    if d < 2600:
        return "NEAR THE " + n, d
    return "%d M FROM THE %s" % (int(round(d / 1000.0)) * 10, n), d


# ---------------- seções da malha (por material e por região) ----------------
TILE = 10000.0
MAXQ = 1200
groups = {}
for q in quads:
    m, ax, sg, c, a0, a1, b0, b1 = q
    if ax == 3:
        cx, cy = (a0 + a1) / 2, (b0 + b1) / 2
    elif ax == 1:
        cx, cy = c, (a0 + a1) / 2
    else:
        cx, cy = (a0 + a1) / 2, c
    key = (m, int(math.floor(cx / TILE)), int(math.floor(cy / TILE)))
    groups.setdefault(key, []).append(q)
sections = []
for key in sorted(groups):
    lst = groups[key]
    for k in range(0, len(lst), MAXQ):
        sections.append((key[0], lst[k:k + MAXQ]))


def check_winding():
    bad = 0
    for m, ax, sg, c, a0, a1, b0, b1 in quads:
        def P(a, b):
            return (a, b, c) if ax == 3 else ((c, a, b) if ax == 1 else (a, c, b))
        v = [P(a0, b0), P(a1, b0), P(a1, b1), P(a0, b1)]
        n = [0, 0, 0]
        n[ax - 1] = sg
        A, B, C = v[0], v[1], v[2]
        u = [B[k] - A[k] for k in range(3)]
        w = [C[k] - A[k] for k in range(3)]
        cr = (u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0])
        d = sum(cr[k] * n[k] for k in range(3))
        rev = d > 0                      # Lua: mesma conta, inverte se apontar para o lado visível
        expect = (ax != 2 and sg > 0) or (ax == 2 and sg < 0)
        if rev != expect:
            bad += 1
    print("winding: %d quads conferidos, %d diferentes da regra" % (len(quads), bad))


check_winding()


def num(v):
    s = ("%.1f" % v).rstrip("0").rstrip(".")
    return s if s not in ("-0", "") else "0"


L = []
L.append("-- Túneis dos bueiros do EstilingueMod (gerado por sewer_gen.py: não edite à mão)")
L.append("-- quads: material, eixo (1=X 2=Y 3=Z), lado visível, posição no eixo, faixa a, faixa b")
L.append("return {")
L.append("  floorZ = %s, chanZ = %s, ceilZ = %s, shaftTop = %s, cell = %s," % (num(ZF), num(ZF - CHAN_D), num(ZC), num(TOP), num(CELL)))
L.append("  mats = { %s }," % ", ".join('"%s"' % m for m in MATS))
L.append("  manholes = {")
labels = []
for k, ((x, y, z), (ci, cj)) in enumerate(zip(MANHOLES, mcell)):
    lab, d = label_for(x, y)
    labels.append((lab, d))
    sx, sy = (ci + 0.5) * CELL, (cj + 0.5) * CELL
    L.append('    { x = %s, y = %s, z = %s, sx = %s, sy = %s, label = "%s" },' % (num(x), num(y), num(z), num(sx), num(sy), lab))
L.append("  },")
L.append("  sections = {")
for m, lst in sections:
    flat = []
    for q in lst:
        flat.extend([q[1], q[2]] + [num(v) for v in q[3:]])
    L.append("    { m = %d, q = { %s } }," % (m, ", ".join(str(v) for v in flat)))
L.append("  },")
flat = []
for cbox in cols:
    flat.extend(num(v) for v in cbox)
L.append("  boxes = { %s }," % ", ".join(flat))
flat = []
for lx, ly in lamps:
    flat.extend([num(lx), num(ly), num(ZC - 40)])
L.append("  lights = { %s }," % ", ".join(flat))
L.append("}")
open(os.path.join(MOD, "boeiros.lua"), "w", encoding="utf-8", newline="\n").write("\n".join(L) + "\n")

# ---------------- texturas próprias ----------------
tex = os.path.join(MOD, "texturas")
rng = np.random.default_rng(3)


def noise(n, scale, octaves=4):
    out = np.zeros((n, n))
    amp, tot = 1.0, 0.0
    for o in range(octaves):
        s = max(2, int(n / scale * (2 ** o)))
        g = rng.random((s, s))
        im = Image.fromarray((g * 255).astype(np.uint8)).resize((n, n), Image.BICUBIC)
        out += np.asarray(im, dtype=float) / 255.0 * amp
        tot += amp
        amp *= 0.5
    return out / tot


def save(arr, name):
    Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8)).save(os.path.join(tex, name))


# metal enferrujado
n = 64
nz = noise(n, 8)
rust = noise(n, 16) > 0.55
img = np.zeros((n, n, 3))
img[..., 0] = 62 + nz * 30
img[..., 1] = 58 + nz * 24
img[..., 2] = 54 + nz * 20
img[rust] = img[rust] * 0.6 + np.array([120, 62, 30]) * 0.4
save(img, "boeiro_metal.png")

# lâmpada (vidro aceso com grade)
n = 64
yy, xx = np.mgrid[0:n, 0:n]
r = np.hypot(xx - n / 2 + 0.5, yy - n / 2 + 0.5) / (n / 2)
img = np.zeros((n, n, 3))
glow = np.clip(1.15 - r, 0, 1)
img[..., 0] = 150 + 105 * glow
img[..., 1] = 120 + 120 * glow
img[..., 2] = 70 + 120 * glow
grid = ((xx % 16) < 2) | ((yy % 16) < 2) | (xx < 3) | (yy < 3) | (xx > n - 4) | (yy > n - 4)
img[grid] = [40, 38, 35]
save(img, "boeiro_lampada.png")

# tampa do bueiro vista de baixo: ferro escuro com furinhos claros (a luz de fora)
n = 128
yy, xx = np.mgrid[0:n, 0:n]
cx = n / 2 - 0.5
r = np.hypot(xx - cx, yy - cx)
nz = noise(n, 10)
img = np.zeros((n, n, 3))
img[..., 0] = 88 + nz * 30
img[..., 1] = 86 + nz * 28
img[..., 2] = 80 + nz * 25
disc = r < 50
img[disc] = np.stack([38 + nz[disc] * 18, 36 + nz[disc] * 16, 33 + nz[disc] * 14], -1)
ring = (np.abs(r - 50) < 2.2)
img[ring] = [25, 24, 22]
holes = np.zeros((n, n), bool)
for rad, cnt in ((14, 6), (28, 12), (40, 18)):
    for k in range(cnt):
        a = k / cnt * math.pi * 2 + rad
        hx, hy = cx + math.cos(a) * rad, cx + math.sin(a) * rad
        holes |= np.hypot(xx - hx, yy - hy) < 2.6
holes |= r < 3.0
img[holes] = [255, 246, 214]
save(img, "boeiro_tampa.png")

# reservas (se as texturas do jogo não carregarem)
n = 256
nz = noise(n, 12)
img = np.zeros((n, n, 3))
img[..., 0], img[..., 1], img[..., 2] = 92 + nz * 40, 96 + nz * 40, 84 + nz * 36
save(img, "boeiro_concreto.png")
img = np.zeros((n, n, 3))
nz = noise(n, 24)
img[..., 0], img[..., 1], img[..., 2] = 30 + nz * 25, 52 + nz * 30, 46 + nz * 26
save(img, "boeiro_agua.png")
img = np.zeros((n, n, 3))
nz = noise(n, 32)
img[..., 0], img[..., 1], img[..., 2] = 104 + nz * 40, 46 + nz * 20, 34 + nz * 16
yy, xx = np.mgrid[0:n, 0:n]
row = yy // 16
mort = ((yy % 16) < 2) | (((xx + (row % 2) * 32) % 64) < 2)
img[mort] = [70, 66, 60]
save(img, "boeiro_tijolo.png")

# ---------------- prévia vista de cima ----------------
xs = [c[0] for c in open_]
ys = [c[1] for c in open_]
hx = [h[1] / CELL for h in HOUSES] + xs
hy = [h[2] / CELL for h in HOUSES] + ys
mi, Mi, mj, Mj = min(hx) - 8, max(hx) + 8, min(hy) - 8, max(hy) + 8
S = 4
W, H = int((Mi - mi) * S), int((Mj - mj) * S)
im = Image.new("RGB", (W, H), (28, 30, 26))
dr = ImageDraw.Draw(im)


def P(i, j):
    # X para a direita, Y para cima (como o mapa visto de cima)
    return (i - mi) * S, H - (j - mj) * S


for (i, j) in solid:
    x, y = P(i, j)
    dr.rectangle([x, y - S, x + S - 1, y - 1], fill=(120, 60, 45))
for (i, j) in open_:
    x, y = P(i, j)
    colr = (200, 200, 190) if (i, j) in chamber else (150, 150, 140)
    if (i, j) in channel:
        colr = (60, 110, 160)
    dr.rectangle([x, y - S, x + S - 1, y - 1], fill=colr)
for lx, ly in lamps:
    x, y = P(lx / CELL, ly / CELL)
    dr.ellipse([x - 2, y - 2, x + 2, y + 2], fill=(255, 220, 90))
for k, (ci, cj) in enumerate(mcell):
    x, y = P(ci + 0.5, cj + 0.5)
    dr.ellipse([x - 4, y - 4, x + 4, y + 4], fill=(230, 40, 40))
    dr.text((x + 6, y - 6), str(k + 1), fill=(255, 255, 255))
for nme, hx0, hy0 in HOUSES:
    x, y = P(hx0 / CELL, hy0 / CELL)
    dr.rectangle([x - 6, y - 6, x + 6, y + 6], outline=(90, 230, 90), width=2)
    dr.text((x + 8, y + 4), nme, fill=(90, 230, 90))
im.save(PREVIEW)

tot_len = sum(len(l) for l in centers) * CELL
print("bueiros:", N, "| tuneis:", len(E_ALL), "(arvore %d + atalhos %d)" % (len(edges), len(extra)),
      "| comprimento %.0f m" % (tot_len / 100))
print("celulas abertas:", len(open_), "| canal:", len(channel), "| quads:", len(quads), "| secoes:", len(sections),
      "| caixas de colisao:", len(cols), "| lampadas:", len(lamps))
for k, (lab, d) in enumerate(labels):
    print("  %2d %-34s %.0f" % (k + 1, lab, d))
print("tamanho do boeiros.lua: %.0f KB" % (os.path.getsize(os.path.join(MOD, "boeiros.lua")) / 1024))
