"""Generate item/inventory UI icon variations (64x64, white fill, negative-space gaps).
Usage: python GenerateItemIcons.py <output folder>

Shapes are plain absolute SVG paths (M L C Z). Each icon is rotated, then scaled to fit the canvas.
Weapons are drawn upright and rotated 45 degrees, so tips point to the top right."""
import math, os, re, sys

OUT = sys.argv[1]
GAP = 2.4     # width of the gap between overlapping parts, same as the commodity icons
MARGIN = 3
os.makedirs(OUT, exist_ok=True)


def n(v):
    return f"{v:.2f}".rstrip("0").rstrip(".").replace("-0", "0") if abs(v) < 0.005 else f"{v:.2f}".rstrip("0").rstrip(".")


# ---------- Shape helpers: a shape is (path, strokeWidth), strokeWidth 0 means filled ----------
def fill(d):
    return (d, 0)


def line(d, width):
    return (d, width)


def rect(x0, y0, x1, y1, r=0):
    if not r:
        return fill(f"M{x0} {y0}L{x1} {y0}L{x1} {y1}L{x0} {y1}Z")
    k = r * 0.448
    return fill(f"M{x0+r} {y0}L{x1-r} {y0}C{x1-k} {y0} {x1} {y0+k} {x1} {y0+r}L{x1} {y1-r}C{x1} {y1-k} {x1-k} {y1} {x1-r} {y1}"
                f"L{x0+r} {y1}C{x0+k} {y1} {x0} {y1-k} {x0} {y1-r}L{x0} {y0+r}C{x0} {y0+k} {x0+k} {y0} {x0+r} {y0}Z")


def ovalPath(cx, cy, rx, ry=None):
    ry = rx if ry is None else ry
    a, b = rx * 0.5523, ry * 0.5523
    return (f"M{cx-rx} {cy}C{cx-rx} {cy-b} {cx-a} {cy-ry} {cx} {cy-ry}C{cx+a} {cy-ry} {cx+rx} {cy-b} {cx+rx} {cy}"
            f"C{cx+rx} {cy+b} {cx+a} {cy+ry} {cx} {cy+ry}C{cx-a} {cy+ry} {cx-rx} {cy+b} {cx-rx} {cy}Z")


def oval(cx, cy, rx, ry=None):
    return fill(ovalPath(cx, cy, rx, ry))


def mirrorX(shape):
    d = re.sub(r"(-?[\d.]+(?:e-?\d+)?) (-?[\d.]+(?:e-?\d+)?)", lambda m: f"{-float(m[1])} {m[2]}", shape[0])
    return (d, shape[1])


def parse(d):
    return [(m[0], [float(v) for v in re.findall(r"-?[\d.]+(?:e-?\d+)?", m[1])]) for m in re.findall(r"([MLCZ])([^MLCZ]*)", d)]


def extent(shape):
    pts, cur = [], (0, 0)
    for c, v in parse(shape[0]):
        p = list(zip(v[::2], v[1::2]))
        if c == "C":
            for i in range(0, len(p), 3):
                q = [cur] + p[i:i + 3]
                for s in range(1, 17):
                    t = s / 16
                    w = ((1-t)**3, 3*t*(1-t)**2, 3*t*t*(1-t), t**3)
                    pts.append((sum(a*b[0] for a, b in zip(w, q)), sum(a*b[1] for a, b in zip(w, q))))
                cur = q[3]
        elif p:
            pts += p
            cur = p[-1]
    h = shape[1] / 2
    return [(x + sx*h, y + sy*h) for x, y in pts for sx in (-1, 1) for sy in (-1, 1)]


def mapped(d, fn):
    out = ""
    for c, v in parse(d):
        out += c + " ".join(f"{n(x)} {n(y)}" for x, y in (fn(a, b) for a, b in zip(v[::2], v[1::2])))
    return out


def icon(name, layers, cuts=(), rot=0, gap=GAP, margin=MARGIN, cap="round"):
    """layers: shapes, back to front; each one is trimmed around those in front of it.
    A layer can be a list of shapes that belong together (no gap between them). cuts: shapes erased from everything."""
    layers = [l if isinstance(l, list) else [l] for l in layers]
    a = math.radians(rot)
    turn = lambda x, y: (x*math.cos(a) - y*math.sin(a), x*math.sin(a) + y*math.cos(a))
    pts = [p for l in layers for s in l for p in extent((mapped(s[0], turn), s[1]))]
    x0, x1 = min(p[0] for p in pts), max(p[0] for p in pts)
    y0, y1 = min(p[1] for p in pts), max(p[1] for p in pts)
    sc = (64 - 2*margin) / max(x1 - x0, y1 - y0)
    def place(x, y):
        x, y = turn(x, y)
        return 32 + (x - (x0+x1)/2)*sc, 32 + (y - (y0+y1)/2)*sc

    def tag(s, colour, grow=0):
        d = mapped(s[0], place)
        if s[1]:
            return f'<path d="{d}" fill="none" stroke="{colour}" stroke-width="{n(s[1]*sc + 2*grow)}" stroke-linecap="{cap}" stroke-linejoin="round"/>'
        edge = f' stroke="{colour}" stroke-width="{n(2*grow)}" stroke-linejoin="round"' if grow else ""
        rule = "evenodd" if colour == "#fff" else "nonzero"  # masks stay solid, so nothing shows through a hole
        return f'<path d="{d}" fill="{colour}" fill-rule="{rule}"{edge}/>'

    defs, body = "", ""
    for i, l in enumerate(layers):
        black = "".join(tag(s, "#000", gap) for f in layers[i+1:] for s in f) + "".join(tag(s, "#000") for s in cuts)
        art = "".join(tag(s, "#fff") for s in l)
        if black:
            defs += f'<mask id="m{i}" maskUnits="userSpaceOnUse" x="0" y="0" width="64" height="64"><rect width="64" height="64" fill="#fff"/>{black}</mask>\n'
            art = f'<g mask="url(#m{i})">{art}</g>'
        body += art + "\n"
    with open(os.path.join(OUT, name + ".svg"), "w") as fh:
        fh.write('<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">\n'
                 + (f"<defs>{defs}</defs>\n" if defs else "") + body + "</svg>\n")


# ---------- Sword ----------
icon("Sword1", [fill("M-5.5 15L-5.5 -31L0 -40L5.5 -31L5.5 15Z"), rect(-2.8, 20, 2.8, 34), rect(-15, 16, 15, 22, 2), oval(0, 37, 5)], rot=45)
icon("Sword2", [fill("M-7 18L-7 -28L0 -40L7 -28L7 18Z"), rect(-3, 20, 3, 33),
                fill("M-18 8C-12 14 -6 15.5 0 15.5C6 15.5 12 14 18 8L18 15C12 21 6 22.5 0 22.5C-6 22.5 -12 21 -18 15Z"),
                fill("M0 31L5.5 37L0 43L-5.5 37Z")], cuts=[line("M0 11L0 -27", 2)], rot=45)
icon("Sword3", [fill("M-5 18C-5 8 -3.5 2 -5 -4C-9 -16 -9.5 -26 0 -40C9.5 -26 9 -16 5 -4C3.5 2 5 8 5 18Z"), rect(-3, 18, 3, 31),
                rect(-11.5, 15, 11.5, 20.5, 2.7), fill("M-7 30L7 30L4 36L-4 36Z")], rot=45)
icon("Sword4", [fill("M-4.5 15L-4.5 -38L0 -46L4.5 -38L4.5 15Z"), rect(-2.6, 18, 2.6, 38),
                fill("M0 14L16 7L18.5 12L3.5 21L-3.5 21L-18.5 12L-16 7Z"), oval(0, 41, 4.5)], rot=45)
icon("Sword5", [fill("M-4.5 18C-6 -6 -3 -24 11 -42C13 -22 11 -2 5.5 18Z"), [rect(-3, 18, 3, 36, 2), line("M9 19C15 26 12 35 1 35", 3.4)],
                rect(-10, 14, 11, 19.5, 2.5)], rot=45)
icon("Sword6", [fill("M-8 18L-8 -26L0 -40L8 -26L8 18Z"), rect(-3, 20, 3, 34), fill("M-17 13L17 13L13 20.5L-13 20.5Z"), rect(-5, 32, 5, 39, 2)],
     cuts=[fill("M0 9L0 -33L5 -24.5L5 9Z")], rot=45)

# ---------- Spear ----------
leaf = fill("M0 -44C8 -34 10 -26 4 -15L-4 -15C-10 -26 -8 -34 0 -44Z")
icon("Spear1", [line("M0 38L0 -12", 5.6), fill("M0 -46C9 -35 12 -24 4.5 -12L-4.5 -12C-12 -24 -9 -35 0 -46Z")], rot=45)
icon("Spear2", [line("M0 42L0 -12", 4.6), fill("M0 -46L9 -27L4 -12L-4 -12L-9 -27Z"), rect(-11, -8.5, 11, -4, 2)], cuts=[line("M0 -17L0 -35", 2)], rot=45)
wing = "C8 -14 14 -18 15 -28C20 -16 14 -5 4 -4"
icon("Spear3", [line("M0 42L0 -6", 5), fill("M0 -46L7.5 -29L4 -15" + wing + "L-4 -4C-14 -5 -20 -16 -15 -28C-14 -18 -8 -14 -4 -15L-7.5 -29Z")], rot=45)
icon("Spear4", [fill("M0 -46L7 16L-7 16Z"), rect(-3.2, 18, 3.2, 38, 2), fill("M-14 11L14 11C13 18 9 22 4 23L-4 23C-9 22 -13 18 -14 11Z")], rot=45)
icon("Spear5", [line("M0 38L0 -12", 5), fill("M0 -46C8 -37 9 -28 4 -17L-4 -17C-9 -28 -8 -37 0 -46Z"),
                fill("M2.5 -12L26 -7L19 0L26 8L2.5 9Z")], rot=45, gap=2)
icon("Spear6", [line("M0 38L0 -12", 5), fill("M0 -46L10 -24L4 -11L-4 -11L-10 -24Z")], rot=45)

# ---------- Axe ----------
icon("Axe1", [line("M0 38L0 -41", 5.8), fill("M-7 -35L5 -35C13 -36 21 -40 25 -46C33 -32 33 -10 25 4C21 -4 13 -10 5 -12L-7 -12Z")], rot=45)
half = fill("M4.6 -31C12 -32 17 -36 20 -42C28 -31 28 -11 20 0C17 -6 12 -10 4.6 -11Z")
icon("Axe2", [[half, mirrorX(half)], line("M0 42L0 -38", 5.4)], rot=45)
icon("Axe3", [line("M0 38L0 -41", 5.8), fill("M-7 -35L6 -35L26 -43C32 -27 31 -5 24 12C20 -2 14 -11 6 -16L-7 -16Z")], rot=45)
icon("Axe4", [line("M0 38L0 -42", 5.6), fill("M-22 -24L-6 -34L6 -34C14 -35 21 -40 24 -46C33 -32 33 -12 24 2C21 -6 14 -12 6 -14L-6 -14Z")], rot=45)
crescent = fill("M9 -22C17 -23 21 -32 18 -44C33 -33 33 -9 18 2C21 -10 17 -19 9 -20Z")
icon("Axe5", [[crescent, mirrorX(crescent), rect(-10, -24, 10, -18)], line("M0 38L0 -42", 5.4)], rot=45)
icon("Axe6", [line("M0 30L0 -40", 7), fill("M-9 -35L7 -35L24 -42C29 -28 29 -14 24 0L7 -9L-9 -9Z")], rot=45)

# ---------- Bow (drawn aiming up, then rotated) ----------
def arrow(tip, tail, w=3.2, head=7):
    return [line(f"M0 {tip+6}L0 {tail}", w), fill(f"M0 {tip}L{head} {tip+12}L0 {tip+9.5}L{-head} {tip+12}Z"),
            fill(f"M0 {tail-9}L5.5 {tail-4}L5.5 {tail+4}L0 {tail}L-5.5 {tail+4}L-5.5 {tail-4}Z")]
arc = line("M-34 8C-28 -9 -15 -18 0 -18C15 -18 28 -9 34 8", 6)
icon("Bow1", [line("M-34 8L0 24L34 8", 2.2), arc, arrow(-40, 27)], rot=45)
limbs = fill("M-38 10C-32 -12 -16 -23 0 -23C16 -23 32 -12 38 10C28 -6 16 -14.5 0 -14.5C-16 -14.5 -28 -6 -38 10Z")
icon("Bow2", [line("M-36 8L36 8", 2.2), limbs, rect(-6, -25, 6, -12.5, 2)], rot=45)
recurve = fill("M-40 2C-36 5 -33 4 -31 0C-26 -12 -14 -24 0 -19C14 -24 26 -12 31 0C33 4 36 5 40 2C38 11 30 12 26 4C20 -9 12 -15 0 -12C-12 -15 -20 -9 -26 4C-30 12 -38 11 -40 2Z")
icon("Bow3", [line("M-32 8L0 24L32 8", 2.2), recurve, arrow(-40, 27)], rot=45)
icon("Bow4", [line("M-36 8L36 8", 2.2), limbs, arrow(-42, 26)], rot=45)
icon("Bow5", [line("M-32 8L32 8", 2.2), recurve], rot=45)
icon("Bow6", [line("M-33 8L0 20L33 8", 2.8), line("M-33 8C-26 -8 -14 -16 0 -16C14 -16 26 -8 33 8", 7.5), arrow(-40, 26, 4.2, 9)], rot=45)

# ---------- Fire ----------
flame = "M34 3C36 15 52 23 52 41C52 53 43 61 32 61C21 61 12 53 12 41C12 32 17 26 21 18C22 24 24 27 27 28C32 21 35 13 34 3Z"
icon("Fire1", [fill(flame)], cuts=[fill("M33 33C34 39 42 43 42 50C42 56 37 58 32 58C27 58 22 55 22 49C22 45 25 42 26 39C27 41 28 42 29 42C31 40 33 37 33 33Z")])
icon("Fire2", [fill("M27 2C40 9 45 20 42 30C45 28 47 24 47 18C54 26 56 35 55 42C53 54 44 62 32 62C20 62 10 54 9 42C8 32 14 26 18 19C18 25 19 29 23 31C29 24 32 13 27 2Z")])
icon("Fire3", [fill("M32 2C37 13 45 19 46 28C48 26 49 23 49 19C55 27 57 35 56 42C54 54 44 62 32 62C20 62 10 54 8 42C7 35 9 27 15 19C15 23 16 26 18 28C19 19 27 13 32 2Z")],
     cuts=[fill("M32 27C35 34 43 39 43 47C43 54 38 57 32 57C26 57 21 54 21 47C21 39 29 34 32 27Z")])
icon("Fire4", [fill("M34 2C35 13 54 22 54 39C54 49 43 54 32 63C21 54 10 49 10 39C10 29 18 24 21 15C23 20 24 23 26 24C31 18 34 11 34 2Z")],
     cuts=[fill("M34 24C34 33 44 34 44 42C44 48 37 50 32 55C27 50 20 48 20 42C20 38 23 36 24 33C26 39 33 41 32 36C31 32 33 28 34 24Z")])
icon("Fire5", [fill("M62 3C56 11 53 15 52 20C55 19 58 19 61 20C56 24 53 29 52 34C51 49 39 60 25 60C12 60 3 51 3 39C3 25 14 13 29 11C35 10 39 8 43 3C44 6 44 9 44 12C49 10 55 7 62 3Z")],
     cuts=[fill("M39 24C37 29 40 33 39 38C38 46 32 51 25 51C17 51 12 46 12 39C12 31 18 25 26 25C31 25 35 26 39 24Z")])
icon("Fire6", [fill("M27 2C40 9 45 20 42 30C45 28 47 24 47 18C54 26 56 35 55 42C53 54 44 62 32 62C20 62 10 54 9 42C8 32 14 26 18 19C18 25 19 29 23 31C29 24 32 13 27 2Z")],
     cuts=[line("M33 30C35 38 43 41 42 48C41 54 36 55 32 54", 3)])

# ---------- Potion ----------
flask = "M25 18L39 18L39 27C48 30 54 37 54 45C54 55 45 62 32 62C19 62 10 55 10 45C10 37 16 30 25 27Z"
icon("Potion1", [fill(flask), rect(21, 12.5, 43, 19, 2), rect(26, 1, 38, 12, 2)], cuts=[fill("M17 43C22 39 27 39 32 42C37 45 42 45 47 42C46 37 42 34 34 32L34 24L30 24L30 32C22 34 18 37 17 43Z")])
icon("Potion2", [fill("M25 14L39 14L39 28L54 53C57 58 54 62 49 62L15 62C10 62 7 58 10 53L25 28Z"), rect(21, 4, 43, 11, 2)],
     cuts=[fill("M22 42C27 39 30 40 33 42C36 44 39 44 42 42L34.5 29.5L34.5 19L29.5 19L29.5 29.5Z"), oval(27, 52, 3), oval(37, 54, 2.2)])
icon("Potion3", [rect(13, 22, 51, 62, 7), rect(24, 14, 40, 26), rect(20, 12, 44, 18.5, 2), rect(26, 2, 38, 13, 2)],
     cuts=[fill("M32 50C27 46 23 42 23 38C23 33 30 32 32 36C34 32 41 33 41 38C41 42 37 46 32 50Z")])
icon("Potion4", [fill(flask), rect(21, 12.5, 43, 19, 2), rect(26, 1, 38, 12, 2)], cuts=[fill("M29 34L35 34L35 42L43 42L43 48L35 48L35 56L29 56L29 48L21 48L21 42L29 42Z")])
icon("Potion5", [line("M26 16L26 27C18 30 12 37 12 44C12 54 20 60 32 60C44 60 52 54 52 44C52 37 46 30 38 27L38 16", 4.5),
                 fill("M18 43C23 40 27 40 32 42.5C37 45 41 45 46 42C47 50 41 54.5 32 54.5C23 54.5 18 50 18 43Z"), rect(21, 10, 43, 17, 2), rect(27, 1, 37, 8, 2)], gap=2)
icon("Potion6", [fill(flask), rect(22, 5, 42, 15, 3)], cuts=[line("M18 46C18 51 21 54 26 56", 3.2)])

# ---------- Hamburger menu ----------
icon("Menu1", [rect(4, y, 60, y+9, 4.5) for y in (9, 27.5, 46)])
icon("Menu2", [rect(4, y, 60, y+8, 1) for y in (10, 28, 46)])
icon("Menu3", [fill(f"M3 {y}L9 {y-4.5}L55 {y-4.5}L61 {y}L55 {y+4.5}L9 {y+4.5}Z") for y in (13, 32, 51)])
icon("Menu4", [fill(f"M3 {y}C20 {y-6} 44 {y-6} 61 {y}C44 {y+6} 20 {y+6} 3 {y}Z") for y in (13, 32, 51)])

# ---------- Map / focus camera ----------
panels = [fill("M4 14L20 7L20 51L4 58Z"), fill("M22.5 7L41.5 14L41.5 58L22.5 51Z"), fill("M44 14L60 7L60 51L44 58Z")]
def pin(cx, cy, r, tip):
    return fill(f"M{cx} {tip}C{cx-r*0.35} {tip-r*0.8} {cx-r} {cy+r*0.8} {cx-r} {cy}C{cx-r} {cy-r*0.55} {cx-r*0.55} {cy-r} {cx} {cy-r}"
                f"C{cx+r*0.55} {cy-r} {cx+r} {cy-r*0.55} {cx+r} {cy}C{cx+r} {cy+r*0.8} {cx+r*0.35} {tip-r*0.8} {cx} {tip}Z" + ovalPath(cx, cy, r*0.4))
icon("Map1", [panels])
icon("Map2", [[fill("M4 20L20 14L20 54L4 60Z"), fill("M22.5 14L41.5 20L41.5 60L22.5 54Z"), fill("M44 20L60 14L60 54L44 60Z")], pin(32, 17, 14, 45)])
icon("Map3", [fill(ovalPath(32, 52, 25, 9)), pin(32, 20, 17, 54)])
icon("Map4", [fill("M10 10L50 10L50 54L10 54Z"), rect(4, 4, 56, 13, 4.5), rect(4, 51, 56, 60, 4.5)],
     cuts=[line("M17 44C20 34 25 38 28 33", 3), line("M34 22L43 31", 3.4), line("M43 22L34 31", 3.4)])
icon("Map5", [fill("M32 30L60 42L60 47L32 61L4 47L4 42Z"), pin(32, 18, 15, 46)])
br = [f"M{a} {b}L{a} {c}L{d} {c}" for a, b, c, d in ((6, 20, 6, 20), (58, 20, 6, 44), (6, 44, 58, 20), (58, 44, 58, 44))]
icon("Map6", [line(d, 5.5) for d in br] + [pin(32, 26, 12, 50)])
