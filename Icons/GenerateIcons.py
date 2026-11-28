"""Generate monochrome glyph-style commodity icons (64x64, white fill, negative-space gaps)."""
import math, os, random, sys

OUT = sys.argv[1]
GAP = 2.4  # width of the negative-space separation between overlapping parts
os.makedirs(OUT, exist_ok=True)


def f(v):
    return f"{v:.2f}".rstrip("0").rstrip(".")


def layered(name, shapes, extra_defs=""):
    """shapes: list of SVG element strings (no fill attr), back to front.
    Each shape is masked by every shape in front of it, grown by GAP."""
    defs, body = [], []
    for i, s in enumerate(shapes):
        front = shapes[i + 1:]
        if front:
            cut = "".join(
                s2.replace("/>", f' fill="#000" stroke="#000" stroke-width="{f(GAP * 2)}" stroke-linejoin="round"/>')
                for s2 in front)
            defs.append(f'<mask id="m{i}" maskUnits="userSpaceOnUse" x="0" y="0" width="64" height="64">'
                        f'<rect width="64" height="64" fill="#fff"/>{cut}</mask>')
            body.append(f'<g mask="url(#m{i})">{s}</g>')
        else:
            body.append(s)
    svg = ('<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">\n'
           f'<defs>{"".join(defs)}{extra_defs}</defs>\n'
           f'<g fill="#fff" fill-rule="evenodd">\n' + "\n".join(body) + '\n</g>\n</svg>\n')
    with open(os.path.join(OUT, name), "w") as fh:
        fh.write(svg)


def ring_path(cx, cy, radii):
    """evenodd path of concentric circles."""
    d = ""
    for r in radii:
        d += (f"M{f(cx - r)} {f(cy)}a{f(r)} {f(r)} 0 1 0 {f(2 * r)} 0a{f(r)} {f(r)} 0 1 0 {f(-2 * r)} 0Z")
    return f'<path d="{d}"/>'


def poly(pts):
    return '<polygon points="' + " ".join(f"{f(x)},{f(y)}" for x, y in pts) + '"/>'


# ---------- Flat coin with G ----------
g_mask = ('<mask id="g" maskUnits="userSpaceOnUse" x="0" y="0" width="64" height="64">'
          '<rect width="64" height="64" fill="#fff"/>'
          '<path d="M40.5 23.5A12 12 0 1 0 44 32H33" fill="none" stroke="#000" stroke-width="5.5" '
          'stroke-linecap="butt" stroke-linejoin="miter"/></mask>')
with open(os.path.join(OUT, "CoinG.svg"), "w") as fh:
    fh.write('<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">\n'
             f'<defs>{g_mask}</defs>\n'
             f'<g fill="#fff" fill-rule="evenodd" mask="url(#g)">{ring_path(32, 32, [28, 23.5, 21])}</g>\n</svg>\n')

# ---------- Wheat ----------
def grain(cx, cy, ang, rx=4.6, ry=8.2):
    return f'<ellipse cx="{f(cx)}" cy="{f(cy)}" rx="{f(rx)}" ry="{f(ry)}" transform="rotate({f(ang)} {f(cx)} {f(cy)})"/>'


stem = '<rect x="30.5" y="20" width="3" height="41" rx="1.5"/>'
leaf = '<path d="M32 60C25 58 19 53 16 45C23 46 29 50 32 55Z"/>'
wheat = [stem, leaf]
for y in (43, 33.5, 24):
    wheat += [grain(26.6, y, -38, 3.9, 7.6), grain(37.4, y, 38, 3.9, 7.6)]
wheat.append(grain(32, 13, 0, 3.9, 7.8))
layered("Wheat.svg", wheat)

# ---------- Iron ingot ----------
# Built as a real 3D tapered block, rotated so its long axis runs diagonally ('/'),
# then fitted to the 64x64 canvas. Only camera-facing faces are drawn.
ING_LEN, ING_WID, ING_HGT, ING_INSET = 44, 20, 14, 5  # base length/width, height, top inset
ING_YAW, ING_PITCH, ING_ROLL = 30, 40, -12             # degrees: turn, look-down, screen rotation
ING_MARGIN_X, ING_MARGIN_Y = 0, 4  # fills the full width; height capped to match the other icons


def ingot_faces():
    hl, hw = ING_LEN / 2, ING_WID / 2
    tl, tw = hl - ING_INSET, hw - ING_INSET * 0.6
    base = [(-hl, -hw, 0), (hl, -hw, 0), (hl, hw, 0), (-hl, hw, 0)]
    top_ = [(-tl, -tw, ING_HGT), (tl, -tw, ING_HGT), (tl, tw, ING_HGT), (-tl, tw, ING_HGT)]
    v = base + top_
    # quads, wound counter-clockwise when seen from outside
    quads = [(4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]
    y, p, r = (math.radians(a) for a in (ING_YAW, ING_PITCH, ING_ROLL))
    pts = []
    for x, yy, z in v:
        x, yy = x * math.cos(y) - yy * math.sin(y), x * math.sin(y) + yy * math.cos(y)  # yaw
        yy, z = yy * math.cos(p) - z * math.sin(p), yy * math.sin(p) + z * math.cos(p)  # pitch
        sx, sy = x, -z  # orthographic: view along +y, screen y down
        sx, sy = sx * math.cos(r) - sy * math.sin(r), sx * math.sin(r) + sy * math.cos(r)  # roll
        pts.append((sx, sy))
    xs, ys = [q[0] for q in pts], [q[1] for q in pts]
    scale = min((64 - 2 * ING_MARGIN_X) / (max(xs) - min(xs)), (64 - 2 * ING_MARGIN_Y) / (max(ys) - min(ys)))
    cx, cy = (max(xs) + min(xs)) / 2, (max(ys) + min(ys)) / 2
    pts = [(32 + (a - cx) * scale, 32 + (b - cy) * scale) for a, b in pts]
    faces = []
    for q in quads:
        a, b, c = pts[q[0]], pts[q[1]], pts[q[2]]
        cross = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])
        if cross < 0:  # facing the camera (screen y is flipped)
            faces.append(poly([pts[k] for k in q]))
    return faces


layered("IronIngot.svg", ingot_faces())


# ---------- Shared helpers for Wood / Stone / Bronze ----------
# These icons are built from point lists, auto-fitted to the canvas, then optional "cuts"
# (thin negative-space lines like rings, bark and cracks) are masked out of the result.
def lerp(a, b, t):
    return (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)


def pathd(kind, pts, t=0.3, closed=True):
    """kind 'poly' = straight segments; 'smooth' = corners rounded by fraction t (open paths: through midpoints)."""
    P = lambda p: f"{f(p[0])} {f(p[1])}"
    if kind == "poly":
        return "M" + "L".join(P(p) for p in pts) + ("Z" if closed else "")
    n = len(pts)
    if closed:
        d = ""
        for i in range(n):
            v, p, nx = pts[i], pts[i - 1], pts[(i + 1) % n]
            a, b = lerp(v, p, t), lerp(v, nx, t)
            d += ("M" if i == 0 else "L") + P(a) + "Q" + P(v) + " " + P(b)
        return d + "Z"
    d = "M" + P(pts[0])
    for i in range(1, n - 1):
        d += "Q" + P(pts[i]) + " " + P(lerp(pts[i], pts[i + 1], 0.5))
    return d + "L" + P(pts[-1])


def render(name, layers, cuts=(), mx=4, my=4):
    """layers: back->front list of (kind, pts, t). cuts: list of (kind, pts, width, closed).
    Everything is scaled to fit inside the canvas minus margins mx/my."""
    allp = [p for _, pts, _ in layers for p in pts]
    xs, ys = [p[0] for p in allp], [p[1] for p in allp]
    sc = min((64 - 2 * mx) / (max(xs) - min(xs)), (64 - 2 * my) / (max(ys) - min(ys)))
    cx, cy = (max(xs) + min(xs)) / 2, (max(ys) + min(ys)) / 2
    T = lambda pts: [(32 + (x - cx) * sc, 32 + (y - cy) * sc) for x, y in pts]
    ds = [pathd(k, T(pts), t) for k, pts, t in layers]
    defs, body = [], []
    for i, d in enumerate(ds):
        front = ds[i + 1:]
        if front:
            cut = "".join(f'<path d="{d2}" fill="#000" stroke="#000" stroke-width="{f(GAP * 2)}" stroke-linejoin="round"/>' for d2 in front)
            defs.append(f'<mask id="m{i}" maskUnits="userSpaceOnUse" x="0" y="0" width="64" height="64"><rect width="64" height="64" fill="#fff"/>{cut}</mask>')
            body.append(f'<path d="{d}" mask="url(#m{i})"/>')
        else:
            body.append(f'<path d="{d}"/>')
    g = f'<g fill="#fff">{"".join(body)}</g>'
    if cuts:
        c = "".join(f'<path d="{pathd(k, T(pts), 0.5, cl)}" fill="none" stroke="#000" stroke-width="{f(w)}" '
                    f'stroke-linecap="round" stroke-linejoin="round"/>' for k, pts, w, cl in cuts)
        defs.append(f'<mask id="cut" maskUnits="userSpaceOnUse" x="0" y="0" width="64" height="64"><rect width="64" height="64" fill="#fff"/>{c}</mask>')
        g = f'<g mask="url(#cut)">{g}</g>'
    with open(os.path.join(OUT, name), "w") as fh:
        fh.write(f'<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64"><defs>{"".join(defs)}</defs>{g}</svg>')


# ---------- Wood (log at the same camera angle as the iron ingot) ----------
CAM = (ING_YAW, ING_PITCH, ING_ROLL)
LOG_LEN, LOG_RADIUS = 44, 10
LOG_RINGS = (0.62, 0.28)    # growth rings on the cut end, as fractions of the radius
LOG_BARK = (60, 100, 140)   # angles around the log where bark lines run (only camera-facing ones show)


def rot(p):
    y, pi, r = (math.radians(a) for a in CAM)
    x, yy, z = p
    x, yy = x * math.cos(y) - yy * math.sin(y), x * math.sin(y) + yy * math.cos(y)
    yy, z = yy * math.cos(pi) - z * math.sin(pi), yy * math.sin(pi) + z * math.cos(pi)
    sx, sy = x, -z
    return (sx * math.cos(r) - sy * math.sin(r), sx * math.sin(r) + sy * math.cos(r)), yy


def proj(p):
    return rot(p)[0]


def facing(n):
    return rot(n)[1] < -0.12


def hull(pts):
    pts = sorted(set(pts))

    def build(seq):
        h = []
        for p in seq:
            while len(h) >= 2 and (h[-1][0] - h[-2][0]) * (p[1] - h[-2][1]) - (h[-1][1] - h[-2][1]) * (p[0] - h[-2][0]) <= 0:
                h.pop()
            h.append(p)
        return h
    lo, up = build(pts), build(reversed(pts))
    return lo[:-1] + up[:-1]


def circle3(xc, r, n=72):
    return [(xc, r * math.cos(2 * math.pi * i / n), r * math.sin(2 * math.pi * i / n)) for i in range(n)]


def log():
    L, r = LOG_LEN, LOG_RADIUS
    near = [proj(p) for p in circle3(-L / 2, r)]
    far = [proj(p) for p in circle3(L / 2, r)]
    layers = [("poly", hull(near + far), 0), ("poly", near, 0)]  # body, then the cut end in front
    cuts = [("poly", [proj(p) for p in circle3(-L / 2, r * k, 48)], 1.8, True) for k in LOG_RINGS]
    for th in LOG_BARK:
        a = math.radians(th)
        if facing((0, math.cos(a), math.sin(a))):
            p0 = proj((-L / 2 + L * 0.12, r * math.cos(a), r * math.sin(a)))
            p1 = proj((-L / 2 + L * 0.9, r * math.cos(a), r * math.sin(a)))
            cuts.append(("poly", [p0, p1], 1.8, False))
    render("Wood.svg", layers, cuts, mx=ING_MARGIN_X, my=ING_MARGIN_Y)


log()


# ---------- Stone (side-on pile of 3 stones) ----------
# Each stone: (centre x, centre y, radius x, radius y, random seed). Back to front.
STONES = [(31, 30, 20, 17, 1), (15, 44, 13, 11, 2), (47, 46, 11, 9, 3)]
STONE_ROUNDING = 0.28


def rock(cx, cy, rx, ry, seed, n=7, flat=0.72, jitter=0.2):
    """Irregular polygon around an ellipse, with the bottom flattened so it sits on the ground."""
    rnd = random.Random(seed)
    pts = []
    off = rnd.uniform(0, 2 * math.pi / n)
    for i in range(n):
        a = off + 2 * math.pi * i / n + rnd.uniform(-0.25, 0.25)
        k = 1 - rnd.uniform(0, jitter)
        x, y = cx + rx * k * math.cos(a), cy + ry * k * math.sin(a)
        if flat:
            y = min(y, cy + ry * flat)
        pts.append((x, y))
    return pts


render("Stone.svg", [("smooth", rock(*s), STONE_ROUNDING) for s in STONES])


# ---------- Bronze (jagged lump with jagged partial-arc lines) ----------
BRONZE_POINTS, BRONZE_JAG, BRONZE_SEED = 16, 0.13, 3
BRONZE_ARCS = ((0.62, 200, 320), (0.36, 20, 140))  # (radius fraction, start angle, end angle)


def jagged_circle(cx, cy, r, n, jit, seed):
    rnd = random.Random(seed)
    pts = []
    for i in range(n):
        a = 2 * math.pi * i / n + rnd.uniform(-0.08, 0.08)
        k = (1 - jit * rnd.uniform(0.5, 1)) if i % 2 else (1 - jit * rnd.uniform(0, 0.35))
        pts.append((cx + r * k * math.cos(a), cy + r * k * math.sin(a)))
    return pts


def jag_arc(cx, cy, r, a0, a1, seed, step=30, jit=0.1):
    rnd = random.Random(seed)
    pts = []
    a, i = a0, 0
    while a <= a1 + 1e-6:
        k = 1 + (jit if i % 2 else -jit) * rnd.uniform(0.4, 1)
        pts.append((cx + r * k * math.cos(math.radians(a)), cy + r * k * math.sin(math.radians(a))))
        a += step
        i += 1
    return pts


render("Bronze.svg", [("poly", jagged_circle(32, 32, 28, BRONZE_POINTS, BRONZE_JAG, BRONZE_SEED), 0)],
       [("poly", jag_arc(32, 32, 28 * r, a0, a1, BRONZE_SEED + i), 2.0, False) for i, (r, a0, a1) in enumerate(BRONZE_ARCS)])

print("done")
