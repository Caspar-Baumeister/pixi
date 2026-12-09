"""App icon proposals for Pixi, round 2.

    python3 tool/icon/v2/make_icons.py            -> icon_01.png ... icon_10.png (1024 px) and overview.png
    python3 tool/icon/v2/make_icons.py 02 05      -> only these, then the overview

Every icon is written as SVG and rasterised with headless Chrome at 2x, then scaled down.
Nothing here touches the real icon in assets/icon or ios/Runner.
"""
import math, os, random, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
CHROME = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
FONT = os.path.join(ROOT, 'assets', 'fonts', 'Manrope-Variable.ttf')
CURRENT = os.path.join(ROOT, 'assets', 'icon', 'icon.png')
S = 1024
C = S / 2

YELLOW = '#FFCB47'      # the sunflower yellow of the store screenshots
YELLOW_HI = '#FFE6A3'
YELLOW_LO = '#F6B92B'
INK = '#231F1C'
CREAM = '#F7F3EA'
SAND = '#E9DEC9'
AMBER = '#E9A13B'
CORAL = '#E56B52'
PINK = '#D7739A'
PLUM = '#8E5A7E'
PLUM_DEEP = '#4B2A48'
WHITE = '#FFFFFF'


# ---------------------------------------------------------------- geometry

def pt(r, a, cx=C, cy=C):
    """Point at radius r, a degrees clockwise from twelve o'clock."""
    t = math.radians(a)
    return cx + r * math.sin(t), cy - r * math.cos(t)


def f(v):
    return f'{v:.2f}'


def sector(r0, r1, a0, a1, fill, gap=0.0, rr=0.0, cx=C, cy=C, push=0.0):
    """Ring segment from a0 to a1 with a gap of constant width to its neighbours and corners rounded by rr.
    push moves it outwards along its middle."""
    if push:
        mx, my = pt(push, (a0 + a1) / 2, 0, 0)
        cx, cy = cx + mx, cy + my
    ri, ro = r0 + rr, r1 - rr
    di = math.degrees(math.asin(min(1, (gap / 2 + rr) / ri)))
    do = math.degrees(math.asin(min(1, (gap / 2 + rr) / ro)))
    p1, p2 = pt(ri, a0 + di, cx, cy), pt(ri, a1 - di, cx, cy)
    p3, p4 = pt(ro, a1 - do, cx, cy), pt(ro, a0 + do, cx, cy)
    big_i = 1 if (a1 - a0 - 2 * di) > 180 else 0
    big_o = 1 if (a1 - a0 - 2 * do) > 180 else 0
    d = (f'M{f(p1[0])} {f(p1[1])} A{f(ri)} {f(ri)} 0 {big_i} 1 {f(p2[0])} {f(p2[1])} '
         f'L{f(p3[0])} {f(p3[1])} A{f(ro)} {f(ro)} 0 {big_o} 0 {f(p4[0])} {f(p4[1])} Z')
    return f'<path d="{d}" fill="{fill}" stroke="{fill}" stroke-width="{f(2 * rr)}" stroke-linejoin="round"/>'


def area(p):
    return sum(p[i][0] * p[(i + 1) % len(p)][1] - p[(i + 1) % len(p)][0] * p[i][1] for i in range(len(p))) / 2


def inset(p, d):
    """Moves every edge of a simple polygon inwards by d."""
    sgn = 1 if area(p) > 0 else -1
    n = len(p)
    lines = []
    for i in range(n):
        (x1, y1), (x2, y2) = p[i], p[(i + 1) % n]
        l = math.hypot(x2 - x1, y2 - y1) or 1
        nx, ny = -(y2 - y1) / l * sgn, (x2 - x1) / l * sgn
        lines.append((x1 + nx * d, y1 + ny * d, x2 - x1, y2 - y1))
    out = []
    for i in range(n):
        x1, y1, dx1, dy1 = lines[i - 1]
        x2, y2, dx2, dy2 = lines[i]
        den = dx1 * dy2 - dy1 * dx2
        if abs(den) < 1e-6:
            out.append((x2, y2))
        else:
            t = ((x2 - x1) * dy2 - (y2 - y1) * dx2) / den
            out.append((x1 + dx1 * t, y1 + dy1 * t))
    return out


def poly(p, fill, rr=0.0):
    """Polygon with corners rounded by rr (drawn smaller, then given a round stroke)."""
    q = inset(p, rr) if rr else p
    d = 'M' + ' L'.join(f'{f(x)} {f(y)}' for x, y in q) + ' Z'
    return f'<path d="{d}" fill="{fill}" stroke="{fill}" stroke-width="{f(2 * rr)}" stroke-linejoin="round"/>'


def clip(p, a, b, g):
    """Part of polygon p nearer to a than to b, pulled back by g (as in lib/widgets/year_mosaic.dart)."""
    mx, my, nx, ny = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2, b[0] - a[0], b[1] - a[1]
    nl = math.hypot(nx, ny)
    side = lambda q: ((q[0] - mx) * nx + (q[1] - my) * ny) / nl + g
    out = []
    for i in range(len(p)):
        cur, prev = p[i], p[i - 1]
        sc, sp = side(cur), side(prev)
        if sc <= 0:
            if sp > 0:
                t = sp / (sp - sc)
                out.append((prev[0] + (cur[0] - prev[0]) * t, prev[1] + (cur[1] - prev[1]) * t))
            out.append(cur)
        elif sp <= 0:
            t = sp / (sp - sc)
            out.append((prev[0] + (cur[0] - prev[0]) * t, prev[1] + (cur[1] - prev[1]) * t))
    return out


def voronoi(seeds, gap, box=(-200, -200, S + 200, S + 200)):
    x0, y0, x1, y1 = box
    cells = []
    for i, s in enumerate(seeds):
        p = [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]
        for j, o in enumerate(seeds):
            if j != i and len(p) >= 3:
                p = clip(p, s, o, gap / 2)
        cells.append(p)
    return cells


def ring_tile(r0, r1, a0, a1, gap, rr, cx=C, cy=C, s0=0.0, s1=0.0, n=48):
    """Ring segment as a polygon, already pulled in by rr on every side (draw it with blob).
    s0 and s1 tilt the two cuts off the radius, in degrees."""
    ri, ro = r0 + rr, r1 - rr
    gi, go = math.degrees(math.asin((gap / 2 + rr) / ri)), math.degrees(math.asin((gap / 2 + rr) / ro))
    i0, i1, o0, o1 = a0 - s0 + gi, a1 - s1 - gi, a0 + s0 + go, a1 + s1 - go
    inner = [pt(ri, i0 + (i1 - i0) * k / n, cx, cy) for k in range(n + 1)]
    outer = [pt(ro, o0 + (o1 - o0) * k / n, cx, cy) for k in range(n + 1)]
    return inner + outer[::-1]


def blob(p, fill, rr):
    return poly(p, fill, 0).replace('stroke-width="0.00"', f'stroke-width="{f(2 * rr)}"')


def clip_x(p, xm):
    """Part of polygon p right of x = xm."""
    out = []
    for i in range(len(p)):
        cur, prev = p[i], p[i - 1]
        ci, pi = cur[0] >= xm, prev[0] >= xm
        if ci != pi:
            t = (xm - prev[0]) / (cur[0] - prev[0])
            out.append((xm, prev[1] + (cur[1] - prev[1]) * t))
        if ci:
            out.append(cur)
    return out


def check(cx, cy, w, color, sw=None):
    """The tick of the app's centre button, w is the size of the button it would sit in."""
    sw = sw or w * 0.115
    p = [(cx + (x - 0.505) * w, cy + (y - 0.515) * w) for x, y in ((0.30, 0.52), (0.44, 0.66), (0.71, 0.37))]
    d = 'M' + ' L'.join(f'{f(x)} {f(y)}' for x, y in p)
    return f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{f(sw)}" stroke-linecap="round" stroke-linejoin="round"/>'


def circle(cx, cy, r, fill, stroke=None, sw=0):
    s = f' stroke="{stroke}" stroke-width="{f(sw)}"' if stroke else ''
    return f'<circle cx="{f(cx)}" cy="{f(cy)}" r="{f(r)}" fill="{fill}"{s}/>'


def arc(r, a0, a1, color, sw, cx=C, cy=C, cap='round'):
    p1, p2 = pt(r, a0, cx, cy), pt(r, a1, cx, cy)
    big = 1 if (a1 - a0) % 360 > 180 else 0
    return (f'<path d="M{f(p1[0])} {f(p1[1])} A{f(r)} {f(r)} 0 {big} 1 {f(p2[0])} {f(p2[1])}" fill="none" '
            f'stroke="{color}" stroke-width="{f(sw)}" stroke-linecap="{cap}"/>')


def bg(color):
    return f'<rect width="{S}" height="{S}" fill="{color}"/>'


# ---------------------------------------------------------------- the attempts

def ring12(r0, r1, colors, gap, rr, cx=C, cy=C, push=None):
    """Twelve month segments, January centred at the top, like the year circle."""
    out = ''
    for m in range(12):
        out += sector(r0, r1, m * 30 - 15, m * 30 + 15, colors[m], gap, rr, cx, cy, (push or {}).get(m, 0))
    return out


def i_ring_check():
    """Yellow: the year as twelve chunky month tiles, nine done, tick in the middle."""
    cols = [INK] * 9 + [YELLOW_HI] * 3
    return bg(YELLOW) + ring12(268, 418, cols, 30, 16) + check(C, C, 520, INK, 64)


def tile_check(A, B, Cc, W, cuts1, cuts2, gap, rr, colors):
    """A tick laid from tiles. cuts are (distance along the arm, slant) pairs."""
    def unit(p, q):
        l = math.hypot(q[0] - p[0], q[1] - p[1])
        return (q[0] - p[0]) / l, (q[1] - p[1]) / l, l
    u1x, u1y, l1 = unit(A, B)
    u2x, u2y, l2 = unit(B, Cc)
    h = W / 2
    P1 = lambda s, t: (A[0] + u1x * s + u2x * t, A[1] + u1y * s + u2y * t)      # +t is the inner side
    P2 = lambda s, t: (B[0] + u2x * s + u1x * t, B[1] + u2y * s + u1y * t)      # +t is the outer side
    tiles = []
    edges = [(-h, 0)] + cuts1
    for i in range(len(edges) - 1):
        (sa, ka), (sb, kb) = edges[i], edges[i + 1]
        ga = 0 if i == 0 else gap / 2
        tiles.append([P1(sa + ga - ka, -h), P1(sb - gap / 2 - kb, -h), P1(sb - gap / 2 + kb, h), P1(sa + ga + ka, h)])
    (se, ke), (s2, k2) = cuts1[-1], cuts2[0]
    tiles.append([P1(se + gap / 2 - ke, -h), P1(l1 + h, -h), P2(s2 - gap / 2 + k2, h), P2(s2 - gap / 2 - k2, -h), P2(h, -h),
                  P1(se + gap / 2 + ke, h)])
    edges = cuts2 + [(l2 + h, 0)]
    for i in range(len(edges) - 1):
        (sa, ka), (sb, kb) = edges[i], edges[i + 1]
        gb = 0 if i == len(edges) - 2 else gap / 2
        tiles.append([P2(sa + gap / 2 - ka, -h), P2(sb - gb - kb, -h), P2(sb - gb + kb, h), P2(sa + gap / 2 + ka, h)])
    return ''.join(poly(t, colors[i % len(colors)], rr) for i, t in enumerate(tiles))


def i_tile_check():
    """Yellow: a big tick laid from mosaic tiles, the newest one white."""
    A, B, Cc = (222, 512), (416, 706), (802, 320)
    return bg(YELLOW) + tile_check(A, B, Cc, 168, [(110, 14)], [(196, -16), (352, 12), (470, -10)], 26, 16,
                                   [INK, INK, INK, INK, WHITE])


def i_arc_knob():
    """Cream: the year as one thick amber arc, the tick button rides at its end."""
    r, sw, end = 296, 128, 262
    kx, ky = pt(r, end)
    return (bg(CREAM) + circle(C + 14, C, r, 'none', SAND, sw) + arc(r, 0, end, AMBER, sw, C + 14, C)
            + circle(kx + 14, ky, 150, INK, CREAM, 30) + check(kx + 14, ky, 300, WHITE, 42))


def centroid(p):
    a = area(p)
    x = sum((p[i][0] + p[(i + 1) % len(p)][0]) * (p[i][0] * p[(i + 1) % len(p)][1] - p[(i + 1) % len(p)][0] * p[i][1]) for i in range(len(p)))
    y = sum((p[i][1] + p[(i + 1) % len(p)][1]) * (p[i][0] * p[(i + 1) % len(p)][1] - p[(i + 1) % len(p)][0] * p[i][1]) for i in range(len(p)))
    return x / (6 * a), y / (6 * a)


def i_one_tile(ground=PLUM_DEEP, tile=YELLOW, others='#5C3658', mark=PLUM_DEEP):
    """Plum: zoomed far into the mosaic, one day tile is yellow and ticked off."""
    seeds = [(520, 512)] + [(520 + d * math.cos(math.radians(a)), 512 + d * math.sin(math.radians(a)))
                              for a, d in ((-85, 620), (-15, 760), (75, 600), (150, 800), (205, 600))]
    cells = voronoi(seeds, 36)
    out = bg(ground)
    for i, c in enumerate(cells):
        out += poly(c, tile if i == 0 else others, 36)
    mx, my = centroid(cells[0])
    return out + check(mx, my + 6, 660, mark, 80)


def i_pop():
    """Coral: the year ring in cream, today's tile lifts out in yellow."""
    cols = [CREAM] * 12
    cols[1] = YELLOW
    return bg(CORAL) + ring12(196, 352, cols, 28, 16, 486, 540, {1: 86})


def i_letter_p():
    """Cream: a small p laid from tiles, its bowl is the year ring, one tile amber."""
    cx, cy, r0, r1, gap, rr = 512, 438, 138, 282, 26, 15
    x0, x1, top, bottom = cx - r1, cx - r0, cy - r1, cy - r1 + 712
    out = bg(CREAM)
    # stem: four tiles, cuts a little off the horizontal
    cuts = [(top, 0), (top + 190, 10), (top + 372, -12), (top + 548, 8), (bottom, 0)]
    for i in range(4):
        (ya, ka), (yb, kb) = cuts[i], cuts[i + 1]
        ga, gb = (0 if i == 0 else gap / 2), (0 if i == 3 else gap / 2)
        out += poly([(x0, ya + ga - ka), (x1, ya + ga + ka), (x1, yb - gb + kb), (x0, yb - gb - kb)], INK, rr)
    # bowl: ring tiles, cut off where the stem stands
    edges = [-60, 20, 60, 102, 142, 180, 240]
    for i in range(len(edges) - 1):
        q = clip_x(ring_tile(r0, r1, edges[i], edges[i + 1], gap, rr, cx, cy), x1 + gap + rr)
        out += blob(q, AMBER if i == 2 else INK, rr)
    return out


def uneven_ring(cx, cy, r0, r1, cuts, fills, gap, rr, slant=0.0, seed=1):
    """One row of ring tiles between uneven cuts (degrees), each cut slightly off the radius."""
    rnd = random.Random(seed)
    sk = [rnd.uniform(-slant, slant) for _ in cuts]
    out = ''
    for i in range(len(cuts) - 1):
        out += blob(ring_tile(r0, r1, cuts[i], cuts[i + 1], gap, rr, cx, cy, sk[i], sk[i + 1]), fills[i % len(fills)], rr)
    return out


def i_corner():
    """Cream: the year circle seen from one corner, a mosaic sun in three warm tones."""
    cx, cy = 96, 928
    out = bg(CREAM)
    out += circle(cx, cy, 250, CORAL)
    out += uneven_ring(cx, cy, 290, 530, [-40, 24, 60, 130], [AMBER], 30, 18, 4, 3)
    out += uneven_ring(cx, cy, 566, 806, [-30, 19, 45, 71, 130], [YELLOW], 30, 18, 3, 5)
    return out


def quad(cx, cy, size, deg, jit, fill, rr):
    """An uneven four-sided tile: a square with its corners nudged by jit (four dx, dy pairs), turned by deg."""
    h, t = size / 2, math.radians(deg)
    pts = []
    for (sx, sy), (jx, jy) in zip(((-1, -1), (1, -1), (1, 1), (-1, 1)), jit):
        x, y = sx * h + jx * size, sy * h + jy * size
        pts.append((cx + x * math.cos(t) - y * math.sin(t), cy + x * math.sin(t) + y * math.cos(t)))
    return poly(pts, fill, rr)


def i_tumble():
    """Yellow: day tiles tumble in like in the store pictures, the big one is ticked off."""
    out = bg(YELLOW)
    out += quad(770, 250, 210, 20, ((0, 0), (.06, .04), (0, -.05), (-.05, 0)), '#9B7EDE', 34)
    out += quad(812, 560, 128, -24, ((0, .05), (0, 0), (.06, 0), (0, 0)), WHITE, 24)
    out += quad(418, 592, 520, -11, ((0, .05), (.07, -.05), (-.05, .03), (.05, -.02)), INK, 60)
    return out + check(418, 600, 640, YELLOW, 78)


def i_sun():
    """Dark: a yellow sun, its rays are the twelve months, tick in the disc."""
    out = bg(INK)
    for m in range(12):
        out += sector(300, 430, m * 30 - 15, m * 30 + 15, YELLOW, 74, 20)
    return out + circle(C, C, 214, YELLOW) + check(C, C, 430, INK, 58)


def i_colour_ring():
    """Dark: the current idea made simple, twelve month tiles from yellow through coral to plum, cream tick."""
    cols = ['#FFCB47', '#FBBB42', '#F4A83F', '#EE9442', '#EA8248', '#E56B52', '#E0685F', '#DC6E7D', '#D7739A', '#C56E95', '#B0688E',
            '#9C6187']
    return bg(INK) + ring12(262, 432, cols, 28, 17) + check(C, C, 500, CREAM, 62)


ATTEMPTS = [
    ('01', 'Ring aus 12 Monaten + Haken', i_ring_check),
    ('02', 'Haken aus Kacheln', i_tile_check),
    ('03', 'Jahresbogen mit Knopf', i_arc_knob),
    ('04', 'Eine Kachel abgehakt', i_one_tile),
    ('05', 'Heute springt heraus', i_pop),
    ('06', 'Buchstabe p aus Kacheln', i_letter_p),
    ('07', 'Mosaik aus der Ecke', i_corner),
    ('08', 'Purzelnde Kacheln', i_tumble),
    ('09', 'Sonne', i_sun),
    ('10', 'Farbring mit Haken', i_colour_ring),
]


# ---------------------------------------------------------------- rendering

def render(key, body, out_dir=HERE, prefix='icon_'):
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" width="{S}" height="{S}" viewBox="0 0 {S} {S}">{body}</svg>'
    html = f'<!doctype html><html><body style="margin:0;background:#fff;overflow:hidden">{svg}</body></html>'
    with tempfile.TemporaryDirectory() as tmp:
        page, shot = os.path.join(tmp, 'i.html'), os.path.join(tmp, 'i.png')
        with open(page, 'w') as fh:
            fh.write(html)
        cmd = [CHROME, '--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=2',
               f'--user-data-dir={os.path.join(tmp, "p")}', f'--window-size={S},{S}', f'--screenshot={shot}', 'file://' + page]
        err = ''
        for attempt in range(4):        # Chrome now and then fails to start, or hangs on exit, when several run at once
            try:
                r = subprocess.run(cmd, capture_output=True, timeout=45)
                err = r.stderr.decode()[-400:]
            except subprocess.TimeoutExpired:
                err = 'timeout'
            if os.path.exists(shot) and os.path.getsize(shot) > 0:
                break
        else:
            raise RuntimeError(f'Chrome could not render {key}: {err}')
        img = Image.open(shot).convert('RGB').crop((0, 0, 2 * S, 2 * S)).resize((S, S), Image.LANCZOS)
    path = os.path.join(out_dir, f'{prefix}{key}.png')
    img.save(path)
    return path


def squircle(size, n=5.0):
    """iOS style mask (superellipse)."""
    k = 4
    m = Image.new('L', (size * k, size * k), 0)
    a = size * k / 2
    pts = []
    for i in range(720):
        t = 2 * math.pi * i / 720
        ct, st = math.cos(t), math.sin(t)
        pts.append((a + a * math.copysign(abs(ct) ** (2 / n), ct), a + a * math.copysign(abs(st) ** (2 / n), st)))
    ImageDraw.Draw(m).polygon(pts, fill=255)
    return m.resize((size, size), Image.LANCZOS)


def font(size, weight=700):
    ft = ImageFont.truetype(FONT, size)
    try:
        ft.set_variation_by_axes([weight])
    except Exception:
        pass
    return ft


def vgrad(w, h, top, bottom):
    img = Image.new('RGB', (w, h))
    d = ImageDraw.Draw(img)
    for y in range(h):
        t = y / max(1, h - 1)
        d.line([(0, y), (w, y)], fill=tuple(round(top[i] + (bottom[i] - top[i]) * t) for i in range(3)))
    return img


def overview(items, path):
    """items: (number, label, png path)."""
    cols = 4
    cw, ch, pad = 470, 640, 40
    rows = math.ceil(len(items) / cols)
    sheet = Image.new('RGB', (pad + cols * cw, pad + rows * ch + 10), (236, 233, 228))
    d = ImageDraw.Draw(sheet)
    big, mid, sm = 300, 120, 60
    light = vgrad(205, 170, (214, 226, 238), (244, 232, 222))
    dark = vgrad(205, 170, (24, 26, 40), (58, 44, 62))
    for i, (num, label, p) in enumerate(items):
        x, y = pad + (i % cols) * cw, pad + (i // cols) * ch
        card = Image.new('RGB', (cw - pad, ch - pad), (255, 255, 255))
        cm = Image.new('L', card.size, 0)
        ImageDraw.Draw(cm).rounded_rectangle([0, 0, card.size[0] - 1, card.size[1] - 1], 36, fill=255)
        sheet.paste(card, (x, y), cm)
        d.text((x + 28, y + 18), num, font=font(54, 800), fill=(35, 31, 28))
        d.text((x + 28 + d.textlength(num, font=font(54, 800)) + 16, y + 44), label, font=font(22, 600), fill=(120, 110, 100))
        src = Image.open(p).convert('RGB')
        ix = x + (cw - pad - big) // 2
        sheet.paste(src.resize((big, big), Image.LANCZOS), (ix, y + 104), squircle(big))
        for k, wall in enumerate((light, dark)):
            wx, wy = x + 10 + k * 210, y + 424
            wm = Image.new('L', wall.size, 0)
            ImageDraw.Draw(wm).rounded_rectangle([0, 0, wall.size[0] - 1, wall.size[1] - 1], 26, fill=255)
            sheet.paste(wall, (wx, wy), wm)
            sheet.paste(src.resize((mid, mid), Image.LANCZOS), (wx + 14, wy + 25), squircle(mid))
            sheet.paste(src.resize((sm, sm), Image.LANCZOS), (wx + 139, wy + 55), squircle(sm))
    sheet.save(path)


if __name__ == '__main__':
    only = set(sys.argv[1:])
    todo = [a for a in ATTEMPTS if not only or a[0] in only]
    with ThreadPoolExecutor(3) as ex:
        list(ex.map(lambda a: render(a[0], a[2]()), todo))
    items = [('0', 'Aktuelles Icon', CURRENT)] + [(str(int(k)), label, os.path.join(HERE, f'icon_{k}.png')) for k, label, _ in ATTEMPTS]
    overview(items, os.path.join(HERE, 'overview.png'))
    print('ok', len(todo))
