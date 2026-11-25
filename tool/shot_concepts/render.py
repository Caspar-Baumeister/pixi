"""Renders the App Store screenshot concepts into this folder.

    python3 render.py            all concepts
    python3 render.py 1 4 7      only these

Each concept writes cNN_1.png .. cNN_3.png (1290 x 2796).
"""
import sys
from common import *

# ---------------------------------------------------------------------------
# C01  Riesenrad: one giant wheel across screenshots 1 and 2, paper and lilac
# ---------------------------------------------------------------------------

def c01():
    pal = MOOD
    cv = Cv(W * 2, H, PAPER)
    cx, cy, size = 905, 1950, 2560
    glow = Cv(W * 2, H, None)
    glow.circle(cx, cy, 1330, fill=with_a(hx('B9A2FA'), 0.5))
    cv.comp(glow, blur=110)
    draw_wheel(cv, cx, cy, size, lambda m, d, doy: pal['levels'][MOOD_DATA[doy]], gap=PAPER, gap_w=4.5,
               band=dict(bg=PAPER, ink=INK), numbers=dict(light=(255, 255, 255), dark=hx('3F3B6E')))
    cv.circle(cx, cy, size * 0.135, fill=PAPER, outline=INK, width=3)
    cv.circle(cx, cy, size * 0.135 - 26, fill=mix(PAPER, hx('CBC2EC'), 0.45))
    cv.paste(cat('stretch'), cx - 10, cy + 235, h=470, anchor='mb')
    headline(cv, 90, 170, 'This is\nyour year.')
    sub(cv, 94, 548, 'One colour a day. 365 make the picture.')
    headline(cv, W * 2 - 90, 170, '365 days.\nOne wheel.', align='r')
    sub(cv, W * 2 - 94, 548, 'Mood, sleep, energy, training.\nAnything you want to track.', align='r')
    lx = W * 2 - 330
    for i in range(5):
        yy = 2262 + i * 92
        cv.rect(lx, yy, lx + 60, yy + 60, fill=pal['levels'][4 - i], r=16)
        cv.text(lx + 84, yy + 30, pal['labels'][4 - i], cv.M(40, 600), INK, anchor='lm')
    cv.save('c01', 2)

    cv = Cv(W, H, PAPER)
    glow = Cv(W, H, None)
    glow.circle(1100, 1700, 760, fill=with_a(hx('B9A2FA'), 0.42))
    cv.comp(glow, blur=140)
    headline(cv, 90, 170, 'See what\ngoes together.')
    sub(cv, 94, 548, 'Pixi finds which colours belong together.')
    x0, y0, x1, y1 = 70, 1010, 1220, 2250
    cv.shadow(x0, y0, x1, y1, 70, blur=50, dy=30, alpha=0.16)
    cv.rect(x0, y0, x1, y1, fill=(255, 255, 255), r=70)
    for i, p in enumerate(PAIRS[:5]):
        pair_row(cv, 645, y0 + 100 + i * 200, 1.5, p[0], p[1], p[2], p[3], p[4], p[5], dots=p[6], chip_outline=hx('E6E4EC'))
    cv.paste(cat('neutral'), 830, y0 + 14, w=560, anchor='mb')
    sx0, sy0, sx1, sy1 = 130, 2150, 1290 - 60, 2560
    cv.shadow(sx0, sy0, sx1, sy1, 56, blur=40, dy=24, alpha=0.25)
    cv.rect(sx0, sy0, sx1, sy1, fill=INK, r=56)
    cv.text(sx0 + 70, sy0 + 104, 'WHAT GOES TOGETHER', cv.M(32, 750), hx('C9B8F5'), anchor='ls', tracking=3)
    cv.mtext(sx0 + 70, sy0 + 140, 'Restful nights and radiant\ndays show up together.', cv.F(70, 600), PAPER, lh=1.2)
    cv.save('c01', 1, start=3)


# ---------------------------------------------------------------------------
# C02  Ein Handy über zwei Bilder: tilted phone across the seam, sunflower yellow
# ---------------------------------------------------------------------------

def c02():
    BG = hx('FFCB47')
    DARK = hx('2A1F00')
    cv = Cv(W * 2, H, BG)
    sun = Cv(W * 2, H, None)
    sun.circle(1290, 1750, 1150, fill=with_a(hx('FFE08A'), 0.9))
    cv.comp(sun, blur=90)
    scr = screen_home(990, MOOD, MOOD_DATA)
    cv.paste(phone_img(scr), 1290, 1720, anchor='mm', rot=8, shadow=(60, 50, 0.38, (120, 70, 0)))
    headline(cv, 90, 170, 'Your year\nin pixels.')
    sub(cv, 94, 548, 'Mood, habits, sleep. All in colour.', fill=hx('6B5200'), wght=600)
    headline(cv, W * 2 - 90, 170, 'One tap\na day.', align='r')
    sub(cv, W * 2 - 94, 548, 'Pick a colour. Done.', fill=hx('6B5200'), align='r', wght=600)
    cv.paste(cat('stretch'), 300, 2690, h=560, anchor='mb')
    L = MOOD['levels']
    loose = [(2130, 1010, 150, 14, 3), (2330, 1190, 110, -18, 4), (2470, 980, 80, 30, 2), (2210, 1400, 90, 8, 1),
             (2420, 1500, 160, -10, 3), (2260, 1730, 120, 22, 0), (2480, 1820, 90, -30, 4), (2350, 2050, 150, 12, 2),
             (2200, 2260, 100, -14, 3), (2460, 2330, 120, 26, 1), (2330, 2540, 140, -8, 4), (2130, 2590, 80, 34, 3),
             (2500, 2640, 90, 10, 0), (2050, 1180, 70, -24, 4)]
    for x, y, s, deg, li in loose:
        rot_square(cv, x, y, s, deg, L[li])
    cv.save('c02', 2)

    cv = Cv(W, H, BG)
    sun = Cv(W, H, None)
    sun.circle(645, 1700, 760, fill=with_a(hx('FFE08A'), 0.9))
    cv.comp(sun, blur=90)
    headline(cv, 90, 170, 'Then the\npatterns show.')
    sub(cv, 94, 548, 'Which days belong together, and why.', fill=hx('6B5200'), wght=600)
    ys = [1150, 1500, 1850]
    rots = [-4, 3, -2.5]
    xs = [620, 680, 630]
    for i, (yy, rr, xx) in enumerate(zip(ys, rots, xs)):
        p = PAIRS[i]
        card = Cv(1040, 270, (255, 255, 255))
        pair_row(card, 520, 84, 1.7, p[0], p[1], p[2], p[3], p[4], p[5], dots=p[6], chip_outline=hx('E6E4EC'))
        cv.paste(card_img(card, 60), xx, yy, anchor='mm', rot=rr, shadow=(30, 22, 0.3, (120, 70, 0)))
    cv.paste(cat('neutral'), 800, 1026, w=520, anchor='mb', rot=-4)
    sx0, sy0, sx1, sy1 = 90, 2130, 1200, 2540
    cv.shadow(sx0, sy0, sx1, sy1, 56, blur=40, dy=24, alpha=0.3, col=(120, 70, 0))
    cv.rect(sx0, sy0, sx1, sy1, fill=INK, r=56)
    cv.text(sx0 + 70, sy0 + 104, 'WHAT GOES TOGETHER', cv.M(32, 750), BG, anchor='ls', tracking=3)
    cv.mtext(sx0 + 70, sy0 + 140, 'Restful nights and radiant\ndays show up together.', cv.F(70, 600), PAPER, lh=1.2)
    cv.save('c02', 1, start=3)


# ---------------------------------------------------------------------------
# C03  Größer als das Handy: the phone is a lens on something bigger. Sand, sage, terracotta
# ---------------------------------------------------------------------------

EARTH = dict(name='Mood', levels=[hx('24443A'), hx('7FA37A'), hx('EAD9A6'), hx('E9A15C'), hx('D9623A')],
             labels=['Stormy', 'Grey', 'Calm', 'Good', 'Radiant'])


def c03():
    BG = hx('EFE7D6')
    SCR = hx('FBF8F1')
    L = EARTH['levels']
    ghost = lambda c: mix(c, BG, 0.74)

    # 1: wheel
    cv = Cv(W, H, BG)
    inner = Cv(W, H, SCR)
    cx, cy, size = 645, 1790, 1960
    draw_wheel(cv, cx, cy, size, lambda m, d, doy: ghost(L[MOOD_DATA[doy]]), gap=BG, gap_w=4,
               band=dict(bg=None, ink=mix(INK, BG, 0.55), border=True))
    draw_wheel(inner, cx, cy, size, lambda m, d, doy: L[MOOD_DATA[doy]], gap=SCR, gap_w=4,
               band=dict(bg=None, ink=INK), numbers=dict(light=(255, 255, 255), dark=hx('24443A')))
    inner.circle(cx, cy, size * 0.135, fill=SCR, outline=INK, width=2.5)
    inner.paste(cat('stretch'), cx - 8, cy + 175, h=350, anchor='mb')
    top = 1790 - 720 * 932 / 430 / 2
    inner.rect(0, top - 10, W, top + 215, fill=SCR)
    inner.text(cx, top + 150, 'Mood 2026', inner.F(40, 600), INK, anchor='mm')
    lens_phone(cv, inner, 645, 1790, 720)
    headline(cv, 645, 170, 'Your year is\nbigger than a list.', size=140, align='m')
    sub(cv, 645, 490, 'See all 365 days on one wheel.', align='m', fill=hx('6E6654'))
    cv.save('c03', 1, start=1)

    # 2: pixels
    cv = Cv(W, H, BG)
    inner = Cv(W, H, SCR)
    pitch, cell = 103, 86
    x0 = 645 - (13 * pitch - (pitch - cell)) / 2
    rnd = random.Random(4)
    for row in range(20):
        for col in range(13):
            v = MOOD_DATA[(row * 13 + col + 40) % 365]
            x, y = x0 + col * pitch, 820 + row * pitch
            cv.rect(x, y, x + cell, y + cell, fill=ghost(L[v]), r=22)
            inner.rect(x, y, x + cell, y + cell, fill=L[v], r=22)
    top = 1830 - 720 * 932 / 430 / 2
    inner.rect(0, top - 10, W, top + 212, fill=SCR)
    inner.text(645, top + 150, 'Mood 2026', inner.F(40, 600), INK, anchor='mm')
    box = lens_phone(cv, inner, 645, 1830, 720)
    cv.paste(cat('stretch'), 800, box[1] - 18, h=430, anchor='mb')
    headline(cv, 645, 170, 'Every day\ngets a colour.', size=140, align='m')
    sub(cv, 645, 490, 'One tap in the morning. That is all.', align='m', fill=hx('6E6654'))
    cv.save('c03', 1, start=2)

    # 3: two lines that move together
    cv = Cv(W, H, BG)
    inner = Cv(W, H, SCR)
    n = 17
    base = [0.35, 0.6, 0.8, 0.55, 0.25, 0.15, 0.4, 0.7, 0.9, 0.75, 0.5, 0.3, 0.45, 0.7, 0.85, 0.6, 0.4]
    other = [0.3, 0.5, 0.85, 0.65, 0.3, 0.2, 0.3, 0.6, 0.95, 0.8, 0.4, 0.35, 0.5, 0.6, 0.9, 0.7, 0.35]
    xs = [-70 + i * 90 for i in range(n)]
    A = [(xs[i], 1720 - base[i] * 360) for i in range(n)]
    B = [(xs[i], 2140 - other[i] * 360) for i in range(n)]
    for c_, g in ((cv, True), (inner, False)):
        ca, cb = (ghost(L[0]), ghost(L[4])) if g else (L[0], L[4])
        for i in range(n):
            c_.line([A[i], B[i]], mix(BG if g else SCR, INK, 0.07 if g else 0.12), 3)
        c_.line(smooth(A), ca, 14)
        c_.line(smooth(B), cb, 14)
        for i in range(n):
            c_.circle(*A[i], 24, fill=ca, outline=BG if g else SCR, width=6)
            c_.circle(*B[i], 24, fill=cb, outline=BG if g else SCR, width=6)
    hpx = 720 * 932 / 430
    top = 1830 - hpx / 2
    inner.text(645, top + 140, 'Sleep and mood', inner.F(40, 600), INK, anchor='mm')
    for i, (lab, c_) in enumerate((('Sleep', L[0]), ('Mood', L[4]))):
        xx = 480 + i * 220
        inner.circle(xx, top + 205, 13, fill=c_)
        inner.text(xx + 26, top + 205, lab, inner.M(28, 600), mix(INK, SCR, 0.25), anchor='lm')
    y0 = top + hpx - 420
    inner.shadow(325, y0, 965, y0 + 320, 40, blur=22, dy=10, alpha=0.14)
    inner.rect(325, y0, 965, y0 + 320, fill=(255, 255, 255), r=40)
    inner.text(365, y0 + 70, 'WHAT GOES TOGETHER', inner.M(22, 750), L[4], anchor='ls', tracking=2)
    inner.mtext(365, y0 + 96, 'Restful nights and\nradiant days show up\ntogether.', inner.F(46, 600), INK, lh=1.2)
    box = lens_phone(cv, inner, 645, 1830, 720)
    cv.paste(cat('neutral', flip=True), 470, box[1] - 10, w=470, anchor='mb')
    headline(cv, 645, 170, 'See how your\ndays connect.', size=140, align='m')
    sub(cv, 645, 490, 'Sleep, training, mood. Pixi links them.', align='m', fill=hx('6E6654'))
    cv.save('c03', 1, start=3)


# ---------------------------------------------------------------------------
# C04  Tusche und Farbkleckse: ink cat, watercolour splotches, white paper
# ---------------------------------------------------------------------------

WC = dict(indigo=hx('4658B8'), violet=hx('8C6FDB'), rose=hx('E889AE'), coral=hx('F0836A'), ochre=hx('EDB447'),
          sage=hx('7DB58E'), teal=hx('3E9E9A'))
WC_SCALE = [WC['indigo'], WC['violet'], WC['sage'], WC['ochre'], WC['coral']]


def c04():
    BG = hx('FCFBF7')
    # 1
    cv = Cv(W, H, BG)
    splotch(cv, 330, 1560, 400, WC['rose'], 1)
    splotch(cv, 900, 1330, 370, WC['ochre'], 2)
    splotch(cv, 980, 2060, 420, WC['indigo'], 3)
    splotch(cv, 300, 2280, 330, WC['sage'], 4)
    splotch(cv, 640, 1080, 210, WC['violet'], 5)
    splotch(cv, 1120, 1640, 170, WC['coral'], 6)
    splatter(cv, 330, 1560, 430, WC['rose'], 11, n=12)
    splatter(cv, 900, 1330, 400, WC['ochre'], 12, n=10)
    splatter(cv, 980, 2060, 450, WC['indigo'], 13, n=12)
    splatter(cv, 300, 2280, 350, WC['sage'], 14, n=9)
    pc = painted_cat('stretch', [(0.33, 0.62, 0.075, WC['ochre'], 3), (0.52, 0.82, 0.05, WC['rose'], 5),
                                 (0.12, 0.74, 0.04, WC['coral'], 8), (0.6, 0.45, 0.035, hx('9FD0AE'), 9)])
    cv.paste(pc, 590, 2500, h=1200, anchor='mb')
    paper_grain(cv)
    headline(cv, 90, 170, 'Give every day\na colour.')
    sub(cv, 94, 548, 'Pixi paints your moods and habits\ninto one picture of your year.')
    cv.save('c04', 1, start=1)

    # 2
    cv = Cv(W, H, BG)
    rnd = random.Random(8)
    cols, rows, pitch = 7, 10, 148
    gx = 645 - (cols - 1) * pitch / 2
    gy = 860
    for r in range(rows):
        for c in range(cols):
            i = r * cols + c
            x, y = gx + c * pitch + rnd.uniform(-7, 7), gy + r * pitch + rnd.uniform(-7, 7)
            if i >= rows * cols - 4:
                pts = noise_blob(x, y, 56, i, rough=0.05)
                for j in range(0, len(pts), 6):
                    cv.line(pts[j:j + 4], mix(INK, BG, 0.55), 3.5)
                continue
            v = MOOD_DATA[(i * 3 + 150) % 365]
            splotch(cv, x, y, 62, WC_SCALE[v], 100 + i, rough=0.09, layers=4, strength=0.32)
    splatter(cv, 400, 1300, 560, WC['coral'], 31, n=8, rmax=14)
    splatter(cv, 880, 1900, 560, WC['indigo'], 32, n=8, rmax=14)
    splotch(cv, 870, 2640, 300, WC['ochre'], 40, squash=0.34)
    cv.paste(painted_cat('sleep', [(0.3, 0.45, 0.06, WC['violet'], 4), (0.62, 0.7, 0.04, WC['ochre'], 6)]), 860, 2680, w=600, anchor='mb')
    paper_grain(cv)
    headline(cv, 90, 170, 'Watch your\nyear fill in.')
    sub(cv, 94, 548, 'One dab of paint for every day.')
    cv.save('c04', 1, start=2)

    # 3
    cv = Cv(W, H, BG)
    splotch(cv, 450, 1420, 440, WC['indigo'], 51, strength=0.24)
    splotch(cv, 850, 1760, 440, WC['coral'], 52, strength=0.24)
    splatter(cv, 450, 1420, 470, WC['indigo'], 53, n=10)
    splatter(cv, 850, 1760, 470, WC['coral'], 54, n=10)
    splotch(cv, 420, 2560, 330, WC['ochre'], 55, squash=0.34)
    cv.paste(painted_cat('neutral', [(0.42, 0.66, 0.05, WC['coral'], 2), (0.25, 0.8, 0.04, WC['indigo'], 3)]), 430, 2620, w=660, anchor='mb')
    paper_grain(cv)
    cv.text(250, 1230, 'Sleep', cv.F(84, 560), (255, 255, 255), anchor='lm')
    cv.text(1040, 1960, 'Training', cv.F(84, 560), (255, 255, 255), anchor='rm')
    cv.line([(660, 1590), (980, 1300)], INK, 4)
    cv.circle(660, 1590, 13, fill=INK)
    cv.mtext(1000, 1180, 'the days\nthey meet', cv.F(56, 500), INK, align='l', lh=1.08)
    headline(cv, 90, 170, 'You sleep better\non days you train.', size=150)
    sub(cv, 94, 520, 'Pixi shows you which days belong together.')
    cv.save('c04', 1, start=3)


# ---------------------------------------------------------------------------
# C05  Nachtorbit (Mobbin: Open): black, hairlines, glowing dots, thin numerals
# ---------------------------------------------------------------------------

NIGHT = [hx('3A3F78'), hx('6F7BD9'), hx('B9A7FF'), hx('FF9EC4'), hx('FFD77A')]


def c05():
    BG = hx('0A0A0E')
    WH = (255, 255, 255)
    GREY = (150, 150, 160)
    HAIR = (60, 60, 68)
    # 1
    cv = Cv(W, H, BG)
    caps(cv, 90, 170, 'Mood 2026', 28, GREY)
    caps(cv, W - 90, 170, 'One dot a day', 28, GREY, anchor='ra')
    cv.mtext(90, 250, 'Your year,\nin orbit.', cv.F(160, 360, soft=0), WH, lh=1.02)
    cx, cy = 645, 1500
    dots = Cv(W, H, None)
    for m in range(12):
        r = 250 + m * 32
        cv.circle(cx, cy, r, outline=(38, 38, 46), width=1.5)
        n = MONTH_DAYS[m]
        for d in range(n):
            a = -math.pi / 2 + (d + 0.5) / n * 2 * math.pi + m * 0.21
            v = MOOD_DATA[doy_of(m + 1, d + 1)]
            dots.circle(cx + r * math.cos(a), cy + r * math.sin(a), 5.5 + v * 1.5, fill=NIGHT[v] + (255,))
    glow_layer(cv, dots, blur=10, strength=0.7)
    moon(cv, cx, cy, 185)
    cv.line([(90, 2160), (W - 90, 2160)], HAIR, 2)
    caps(cv, 90, 2190, 'This year', 26, GREY)
    stat(cv, 90, 2420, '350', 'Days logged')
    stat(cv, 700, 2420, '20', 'Day streak')
    cv.line([(90, 2520), (W - 90, 2520)], HAIR, 2)
    x = 90
    for i, lab in enumerate(MOOD['labels']):
        cv.circle(x + 12, 2590, 12, fill=NIGHT[i])
        x += 40 + caps(cv, x + 36, 2573, lab, 24, GREY) + 44
    cv.save('c05', 1, start=1)

    # 2
    cv = Cv(W, H, BG)
    caps(cv, 90, 170, 'Sleep × Mood', 28, GREY)
    caps(cv, W - 90, 170, 'Correlations', 28, GREY, anchor='ra')
    cv.mtext(90, 250, 'Good nights,\nbrighter days.', cv.F(160, 360, soft=0), WH, lh=1.02)
    cy = 1420
    A, B = (450, cy), (840, cy)
    R = 400
    dots = Cv(W, H, None)
    cv.circle(*A, R, outline=(52, 52, 62), width=2)
    cv.circle(*B, R, outline=(52, 52, 62), width=2)
    n = 44
    rnd = random.Random(3)
    for i in range(n):
        a = i / n * 2 * math.pi + 0.07
        pa = (A[0] + R * math.cos(a), A[1] + R * math.sin(a))
        pb = (B[0] + R * math.cos(math.pi - a), B[1] + R * math.sin(math.pi - a))
        v = rnd.choice([0, 1, 1, 2, 2, 3])
        dots.circle(*pa, 6 + v * 1.6, fill=hx('7C8CFF') + (int(110 + v * 45),))
        dots.circle(*pb, 6 + v * 1.6, fill=hx('FF9EC4') + (int(110 + v * 45),))
    for j in range(7):
        y = cy - 255 + j * 85
        hw = math.sqrt(max(0, R * R - (y - cy) ** 2)) - (B[0] - A[0]) / 2
        x0, x1 = 645 - hw * 0.62, 645 + hw * 0.62
        dots.line([(x0, y), (x1, y)], (255, 255, 255, 90), 2.5)
        dots.circle(x0, y, 15, fill=hx('9DAAFF') + (255,))
        dots.circle(x1, y, 15, fill=hx('FFB5D2') + (255,))
    glow_layer(cv, dots, blur=12, strength=0.75)
    caps(cv, A[0] - 190, cy - 30, 'Sleep', 30, hx('9DAAFF'), anchor='ma')
    caps(cv, B[0] + 190, cy - 30, 'Mood', 30, hx('FFB5D2'), anchor='ma')
    caps(cv, 645, cy + R + 50, 'Days they line up', 26, GREY, anchor='ma')
    cv.line([(90, 2010), (W - 90, 2010)], HAIR, 2)
    cv.mtext(90, 2060, 'Restful nights and radiant\ndays show up together.', cv.F(78, 380, soft=0), WH, lh=1.18)
    cv.line([(90, 2300), (W - 90, 2300)], HAIR, 2)
    for r_, (lab, col, ser) in enumerate((('Sleep', hx('7C8CFF'), [3, 1, 4, 4, 2, 0, 3, 4, 1, 3, 4, 2, 4, 3]), ('Mood', hx('FF9EC4'), [3, 1, 4, 3, 2, 1, 3, 4, 1, 2, 4, 2, 4, 4]))):
        y = 2400 + r_ * 120
        caps(cv, 90, y - 15, lab, 26, GREY)
        cv.line([(300, y), (W - 100, y)], HAIR, 2)
        for i, v in enumerate(ser):
            x = 310 + i * 67.5
            c_ = mix(BG, col, 0.2 + v * 0.2)
            cv.circle(x, y, 9 + v * 4, fill=c_)
            if r_ == 0 and v >= 3 and [3, 1, 4, 3, 2, 1, 3, 4, 1, 2, 4, 2, 4, 4][i] >= 3:
                cv.line([(x, y + 30), (x, y + 90)], (120, 120, 132), 2)
    cv.save('c05', 1, start=2)

    # 3
    cv = Cv(W, H, BG)
    caps(cv, 90, 170, 'Your maps', 28, GREY)
    caps(cv, W - 90, 170, 'Track anything', 28, GREY, anchor='ra')
    cv.mtext(90, 250, 'One orbit\nfor every habit.', cv.F(160, 360, soft=0), WH, lh=1.02)
    cx, cy = 645, 1480
    orbits = [('Mood', hx('B9A7FF'), 300, 200), ('Sleep', hx('7C8CFF'), 420, 25), ('Energy', hx('FFB26B'), 540, 150),
              ('Training', hx('8FE0A8'), 660, 330), ('Social', hx('FF9EC4'), 780, 95)]
    dots = Cv(W, H, None)
    labels = []
    for name, col, rx, ang in orbits:
        pts = rot_ellipse(cx, cy, rx, rx * 0.5, -22)
        cv.line(pts, mix(BG, col, 0.34), 2.5, caps=False)
        for j in range(26):
            p = rot_ellipse(cx, cy, rx, rx * 0.5, -22, n=1, a0=ang + j * 13.8, a1=ang + j * 13.8)[0]
            dots.circle(*p, 4.5, fill=col + (150,))
        p = rot_ellipse(cx, cy, rx, rx * 0.5, -22, n=1, a0=ang, a1=ang)[0]
        dots.circle(*p, 26, fill=col + (255,))
        labels.append((name, col, p))
    glow_layer(cv, dots, blur=14, strength=0.8)
    for name, col, p in labels:
        right = p[0] < 900 and name != 'Mood'
        caps(cv, p[0] + (44 if right else -44), p[1] - 16, name, 28, WH, anchor='la' if right else 'ra')
    moon(cv, cx, cy, 150, 'sleep', ch=110)
    cv.line([(90, 2160), (W - 90, 2160)], HAIR, 2)
    caps(cv, 90, 2190, 'Mood 2026', 26, GREY)
    stat(cv, 90, 2420, 'AUG', 'Best month')
    stat(cv, 700, 2420, 'FRI', 'Best weekday')
    cv.line([(90, 2520), (W - 90, 2520)], HAIR, 2)
    caps(cv, 90, 2573, 'Mood, sleep, energy, training, social and more', 24, GREY)
    cv.save('c05', 1, start=3)


from concepts2 import *  # c06 .. c10

import re
CONCEPTS = {int(k[1:]): v for k, v in list(globals().items()) if re.fullmatch(r'c\d\d', k)}


def preview(n):
    ims = [Image.open(f'{HERE}/c{n:02d}_{i}.png') for i in (1, 2, 3)]
    s = Image.new('RGB', (W * 3 + 80, H), (190, 190, 190))
    for i, im in enumerate(ims):
        s.paste(im, (i * (W + 40), 0))
    s.thumbnail((1800, 1800))
    os.makedirs(f'{HERE}/research', exist_ok=True)
    s.save(f'{HERE}/research/_prev{n:02d}.png')

if __name__ == '__main__':
    todo = [int(a) for a in sys.argv[1:]] or sorted(CONCEPTS)
    for n in todo:
        CONCEPTS[n]()
        preview(n)
        print('done', n, flush=True)
