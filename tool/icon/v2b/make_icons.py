"""App icon proposals for Pixi, round 2b: ten variants of the current icon (the mosaic year circle).

    python3 tool/icon/v2b/make_icons.py            -> icon_01.png ... icon_10.png (1024 px) and overview.png
    python3 tool/icon/v2b/make_icons.py 02 05      -> only these, then the overview

The mosaic is the geometry of lib/widgets/year_mosaic.dart (twelve month wedges, uneven cells around jittered
seeds, January centred at the top), ported to Python, with one addition: the number of tiles per month can be
lowered so the circle still reads at 60 px. Colours follow the app: an open day is the habit colour thinned on
the ground, a done day is light, medium or full (PixiColors.levelStrength).
Rendering, the tick and the contact sheet come from ../v2/make_icons.py. Nothing here touches the real icon.
"""
import math, os, random, sys
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'v2'))
import make_icons as base                                    # noqa: E402
from make_icons import S, C, f, bg, circle, check, clip      # noqa: E402

CREAM = '#FAF6F0'       # PixiColors.paper
WHITE = '#FFFFFF'
YELLOW = '#FFCB47'      # the sunflower yellow of the store screenshots
INK = '#231F1C'
NIGHT = '#2A1B2D'       # dark plum
AMBER = '#E9A13B'
CORAL = '#E56B52'
PINK = '#D7739A'
PLUM = '#8E5A7E'
SAGE = '#7FA36B'
TEAL = '#2A9D94'

DAYS = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]     # 2026
STRENGTH = [.42, .68, 1]                                     # PixiColors.levelStrength
WEDGE = math.pi / 6
START = -math.pi / 2 - math.pi / 12


def rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))


def mix(a, b, t):
    """Colour a moved towards b by t."""
    x, y = rgb(a), rgb(b)
    return '#%02X%02X%02X' % tuple(round(x[i] + (y[i] - x[i]) * t) for i in range(3))


class Rng:
    """The generator of year_mosaic.dart, so a 365 tile circle is laid like the one in the app."""

    def __init__(self, seed):
        self.s = seed & 0x7fffffff

    def next(self):
        self.s = (self.s * 1103515245 + 12345) & 0x7fffffff
        return self.s / 0x7fffffff


def mosaic(per_month, r0, r1, gap, rr, seed=2026):
    """Cells per month, in units (the circle has radius 100). Every cell is already pulled in by rr on all
    sides, so drawing it with a round stroke of 2 rr gives rounded tiles with gap between them."""
    g = gap / 2 + rr
    months = []
    for m in range(1, 13):
        a0, n, rnd = START + (m - 1) * WEDGE, per_month[m - 1], Rng(seed * 31 + m * 7)
        side = math.sqrt(WEDGE / 2 * (r1 * r1 - r0 * r0) / n)
        rows = max(2, int((r1 - r0) / side + .5))
        rh = (r1 - r0) / rows
        rad = [r0 + rh * (r + .5) for r in range(rows)]
        tot = sum(rad)
        cnt, frac, left = [], [], n
        for r in range(rows):
            v = n * rad[r] / tot
            cnt.append(int(v))
            frac.append((v - cnt[r], r))
            left -= cnt[r]
        frac.sort(key=lambda x: (-x[0], x[1]))
        for k in range(left):
            cnt[frac[k][1]] += 1
        seeds = []
        for r in range(rows):
            for k in range(cnt[r]):
                ang = a0 + WEDGE * (k + .5) / cnt[r]
                jr, ja = (rnd.next() - .5) * rh * .55, (rnd.next() - .5) * WEDGE / cnt[r] * .55
                seeds.append(((rad[r] + jr) * math.cos(ang + ja), (rad[r] + jr) * math.sin(ang + ja)))
        seg, ri, ro, w = 14, r0 + g, r1 - g, []
        for i in range(seg + 1):
            a = a0 + g / ri + (WEDGE - 2 * g / ri) * i / seg
            w.append((ri * math.cos(a), ri * math.sin(a)))
        for i in range(seg, -1, -1):
            a = a0 + g / ro + (WEDGE - 2 * g / ro) * i / seg
            w.append((ro * math.cos(a), ro * math.sin(a)))
        cells = []
        for i, s in enumerate(seeds):
            p = w
            for j, o in enumerate(seeds):
                if j != i and len(p) >= 3:
                    p = clip(p, s, o, g)
            cells.append(p)
        months.append(cells)
    return months


def tiles(n):
    """Tiles per month for a circle of about n tiles; 365 gives the real days."""
    return DAYS if n >= 365 else [max(2, round(n / 12))] * 12


# ---- which tile is done, and how strongly: 0 open, 1 light, 2 medium, 3 full

def levels(rnd):
    """Strength of a done day; days of one kind tend to follow each other, as in real life."""
    last = [3]

    def one():
        if rnd.random() < .45:
            return last[0]
        last[0] = rnd.choices([1, 2, 3], [.2, .3, .5])[0]
        return last[0]
    return one


def st_full(months, seed):
    """Every day done, in three strengths."""
    rnd = random.Random(seed)
    lv = levels(rnd)
    return [[lv() for _ in m] for m in months]


def st_until(months, seed, upto, miss=0.0):
    """Done up to 'today' (upto = share of the year), the rest still open; miss = share of skipped days before."""
    rnd = random.Random(seed)
    lv = levels(rnd)
    total, out, i = sum(len(m) for m in months), [], 0
    for m in months:
        row = []
        for _ in m:
            row.append(0 if i >= upto * total or rnd.random() < miss else lv())
            i += 1
        out.append(row)
    return out


def st_lived(months, seed, rate=.8, run=.72):
    """A lived-in year: mostly done, with gaps that come in little runs."""
    rnd = random.Random(seed)
    lv = levels(rnd)
    out, on = [], True
    for m in months:
        row = []
        for _ in m:
            if rnd.random() > run:
                on = rnd.random() < rate
            row.append(lv() if on else 0)
        out.append(row)
    return out


def st_solid(months, seed=0):
    return [[3] * len(m) for m in months]


# ---- drawing

def circle_svg(months, states, colors, ground, R, r1, rr, cx=C, cy=C, open_tint=.24):
    """colors: one colour (single habit) or several that repeat month by month.
    open_tint: how much of the colour an open day keeps (the app uses .17, a little more reads better at 60 px)."""
    k = R / r1
    groups = {}
    for mi, cells in enumerate(months):
        col = colors[mi % len(colors)]
        off = mix(ground, col, open_tint)
        for ci, p in enumerate(cells):
            if len(p) < 3:
                continue
            s = states[mi][ci]
            c = off if s == 0 else mix(off, col, STRENGTH[s - 1])
            d = 'M' + ' L'.join(f'{f(cx + x * k)} {f(cy + y * k)}' for x, y in p) + ' Z'
            groups.setdefault(c, []).append(d)
    return ''.join(f'<path d="{" ".join(ds)}" fill="{c}" stroke="{c}" stroke-width="{f(2 * rr * k)}" stroke-linejoin="round"/>'
                   for c, ds in groups.items())


def icon(ground, colors, n, R, state, seed=1, r0=42, r1=98, gap=None, rr=None, button=None, mark=WHITE, btn=.76, open_tint=.24,
         cx=C, cy=C, layout=2026):
    """One variant. R = radius of the circle in px (512 touches the edges), n = number of tiles,
    state = one of the st_ functions with its arguments bound."""
    gap = gap if gap is not None else (1.7 if n >= 365 else 2.3 if n >= 140 else 2.9 if n >= 90 else 3.5)
    rr = rr if rr is not None else (.35 if n >= 365 else .7 if n >= 140 else .95 if n >= 90 else 1.25)
    months = mosaic(tiles(n), r0, r1, gap, rr, layout)
    out = bg(ground) + circle_svg(months, state(months, seed), colors, ground, R, r1, rr, cx, cy, open_tint)
    rb = R * r0 / r1 * btn
    return out + circle(cx, cy, rb, button or colors[0]) + check(cx, cy, 2 * rb, mark, 2 * rb * .125)


def v01():
    """Amber auf Creme, 365 Kacheln wie in der App, ganzes Jahr in drei Stärken, Kreis fast bis zum Rand."""
    return icon(CREAM, [AMBER], 365, 496, st_full, 3)


def v02():
    """Amber auf Weiß, 150 Kacheln, gefüllt bis 'heute' (zwei Drittel), Rest leer, Kreis leicht angeschnitten."""
    return icon(WHITE, [AMBER], 150, 548, lambda m, s: st_until(m, s, .67, .08), 5)


def v03():
    """Koralle auf Creme, 100 Kacheln, gelebtes Jahr mit Lücken, drei Stärken."""
    return icon(CREAM, [CORAL], 100, 500, lambda m, s: st_lived(m, s, .87, .8), 4)


def v04():
    """Salbeigrün auf Weiß, 150 Kacheln, stark angeschnitten: der Kreis läuft über alle vier Ränder."""
    return icon(WHITE, [SAGE], 150, 640, lambda m, s: st_lived(m, s, .88, .8), 9)


def v05():
    """Pflaume auf dunklem Grund, 100 Kacheln, ganzes Jahr in drei Stärken."""
    return icon(NIGHT, [mix(PLUM, PINK, .35)], 100, 500, st_full, 2, open_tint=.3)


def v06():
    """Gelbe Welt, dunkel: Sonnengelb auf Tinte, 100 Kacheln, gefüllt bis 'heute', Haken dunkel im gelben Knopf."""
    return icon(INK, [YELLOW], 100, 506, lambda m, s: st_until(m, s, .7, .06), 7, mark=INK, open_tint=.2)


def v07():
    """Gelbe Welt, hell: gelber Grund, Kreis in Koralle mit drei Stärken, 150 Kacheln, leicht angeschnitten."""
    return icon(YELLOW, [CORAL], 150, 560, st_full, 6)


def v08():
    """Mehrfarbig wie heute, aber 150 Kacheln, drei Farben mit klarem Hell-Dunkel-Wechsel, größerer Knopf, Creme."""
    return icon(CREAM, [AMBER, CORAL, PLUM], 150, 500, st_solid, button=INK)


def v09():
    """Mehrfarbig auf dunklem Grund, 100 Kacheln, Gelb, Koralle, Rosa, cremefarbener Knopf."""
    return icon(INK, [YELLOW, CORAL, PINK], 100, 520, st_solid, button=CREAM, mark=INK)


def v10():
    """Mehrfarbig, nur 60 große Kacheln, Weiß, vier Habit-Farben."""
    return icon(WHITE, [AMBER, CORAL, PLUM, SAGE], 60, 506, st_solid, button=INK)


VARIANTS = [
    ('01', 'Amber, 365 Kacheln, 3 Stärken', v01),
    ('02', 'Amber, bis heute gefüllt', v02),
    ('03', 'Koralle, Jahr mit Lücken', v03),
    ('04', 'Salbei, stark angeschnitten', v04),
    ('05', 'Pflaume auf Dunkel', v05),
    ('06', 'Gelb auf Tinte, bis heute', v06),
    ('07', 'Koralle auf Gelb', v07),
    ('08', 'Mehrfarbig, 150 Kacheln', v08),
    ('09', 'Mehrfarbig dunkel, 100', v09),
    ('10', 'Mehrfarbig, 60 Kacheln', v10),
]

if __name__ == '__main__':
    only = set(sys.argv[1:])
    todo = [v for v in VARIANTS if not only or v[0] in only]
    with ThreadPoolExecutor(2) as ex:
        list(ex.map(lambda v: base.render(v[0], v[2](), HERE), todo))
    items = [('0', 'Aktuelles Icon', base.CURRENT)] + [(str(int(k)), label, os.path.join(HERE, f'icon_{k}.png')) for k, label, _ in VARIANTS]
    base.overview(items, os.path.join(HERE, 'overview.png'))
    print('ok', len(todo))
