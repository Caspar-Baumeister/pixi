"""Concepts 6 to 10."""
from common import *

WH = (255, 255, 255)


# ---------------------------------------------------------------------------
# C06  Farbfluss (Mobbin: How We Feel): one fluid colour field across all three
# ---------------------------------------------------------------------------

def fluid_bg(cv, base, blobs, swirls, seed=1):
    """Soft colour field: heavily blurred blobs plus a few sharper swirls."""
    full = cv.img.size
    lw, lh = full[0] // 12, full[1] // 12
    k = lw / cv.w
    im = Image.new('RGB', (lw, lh), base)
    d = ImageDraw.Draw(im)
    for x, y, r, c in blobs:
        d.ellipse([(x - r) * k, (y - r) * k, (x + r) * k, (y + r) * k], fill=c)
    im = im.filter(ImageFilter.GaussianBlur(210 * k))
    lay = Image.new('RGBA', (lw, lh), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    for i, (x, y, r, c, a, sq) in enumerate(swirls):
        one = Image.new('RGBA', (lw, lh), tuple(c) + (0,))
        ImageDraw.Draw(one).polygon([(px * k, py * k) for px, py in noise_blob(x, y, r, seed * 31 + i, rough=0.28, squash=sq)],
                                    fill=tuple(c) + (int(255 * a),))
        lay = Image.alpha_composite(lay, one)
    lay = lay.convert('RGBa').filter(ImageFilter.GaussianBlur(46 * k)).convert('RGBA')
    im.paste(lay, (0, 0), lay)
    cv.img.paste(im.resize(full, Image.BICUBIC))


def c06():
    cv = Cv(W * 3, H, (0, 0, 0))
    Y, PERI, GREEN, PINK, ORANGE, DEEP, VIO = (hx('F8C62A'), hx('8FA6FF'), hx('23B37C'), hx('FF86B3'), hx('FF9440'),
                                               hx('2A2A9E'), hx('6A3FE0'))
    blobs = [(650, 250, 900, DEEP), (150, 2350, 900, Y), (950, 1500, 650, PERI), (1250, 2750, 600, GREEN),
             (1935, 250, 850, hx('4B2BB0')), (1900, 1850, 760, PINK), (2550, 2700, 620, ORANGE), (1450, 1100, 420, PERI),
             (3225, 250, 850, hx('1F3FA8')), (3350, 1800, 720, GREEN), (3750, 2650, 650, Y), (2850, 1350, 480, PERI)]
    swirls = [(300, 1900, 520, Y, 0.85, 0.7), (1000, 2300, 420, GREEN, 0.7, 1.2), (900, 1250, 380, hx('B9C6FF'), 0.6, 0.6),
              (1750, 2350, 460, hx('FFB0CC'), 0.7, 0.8), (2350, 1500, 380, hx('FF6FA5'), 0.6, 1.3), (2600, 2500, 400, hx('FFC06A'), 0.75, 0.7),
              (3150, 2250, 480, hx('5FD6A0'), 0.7, 0.9), (3700, 1500, 360, PERI, 0.6, 1.2), (3550, 2550, 380, hx('FFE07A'), 0.8, 0.6)]
    fluid_bg(cv, hx('3A2AA0'), blobs, swirls)
    # darken the top a little so the white headlines read
    top = Image.linear_gradient('L').resize((cv.img.width, int(900 * cv.k))).point(lambda v: int((255 - v) * 0.42))
    cv.img.paste(Image.new('RGB', top.size, hx('14104A')), (0, 0), top)
    cv.line([(140, 820), (3730, 2660)], (255, 255, 255, 150), 2.5, caps=False)

    # 1: the wheel in white glass
    cx, cy, size = 645, 1760, 1290
    lay = Cv(W * 3, H, None)
    alphas = [0.2, 0.36, 0.54, 0.76, 0.97]
    draw_wheel(lay, cx, cy, size, lambda m, d, doy: (255, 255, 255, int(255 * alphas[MOOD_DATA[doy]])), gap=(255, 255, 255, 0), gap_w=4.5)
    cv.comp(lay)
    draw_wheel(cv, cx, cy, size, lambda m, d, doy: None, band=dict(bg=None, ink=WH, border=True))
    cv.circle(cx, cy, size * 0.135 - 6, fill=WH)
    cv.paste(cat('stretch'), cx - 5, cy + 114, h=228, anchor='mb')
    headline(cv, W - 90, 170, 'How was\nyour year?', fill=WH, align='r')
    sub(cv, W - 94, 548, 'Look back at all 365 days at once.', fill=(240, 240, 255), align='r', wght=600)

    # 2: correlations on frosted glass
    ox = W
    headline(cv, ox + W - 90, 170, 'Find what\nlifts you.', fill=WH, align='r')
    sub(cv, ox + W - 94, 548, 'Pixi links sleep, training and mood.', fill=(240, 240, 255), align='r', wght=600)
    x0, y0, x1, y1 = ox + 80, 1000, ox + W - 80, 2400
    cv.frost(x0, y0, x1, y1, 70)
    caps(cv, x0 + 70, y0 + 70, 'What goes together', 30, WH, wght=750)
    for i, p in enumerate(PAIRS[:5]):
        pair_row(cv, ox + 645, y0 + 190 + i * 178, 1.42, p[0], p[1], p[2], p[3], p[4], p[5], ink=WH, muted=(232, 232, 250),
                 dots=p[6], dot_off=(255, 255, 255, 90), chip_outline=(255, 255, 255, 160))
    cv.line([(x0 + 70, y1 - 300), (x1 - 70, y1 - 300)], (255, 255, 255, 120), 2)
    cv.mtext(x0 + 70, y1 - 250, 'Restful nights and radiant\ndays show up together.', cv.F(66, 560), WH, lh=1.2)

    # 3: check-in on frosted glass, cat on top
    ox = W * 2
    headline(cv, ox + W - 90, 170, 'One tap\na day.', fill=WH, align='r')
    sub(cv, ox + W - 94, 548, 'Pick a colour. See you tomorrow.', fill=(240, 240, 255), align='r', wght=600)
    x0, y0, x1, y1 = ox + 80, 1560, ox + W - 80, 2330
    cv.frost(x0, y0, x1, y1, 70)
    cv.paste(cat('stretch'), x0 + 300, y0 + 12, h=600, anchor='mb')
    cv.text(x0 + 70, y0 + 120, 'Good morning.', cv.M(40, 600), (240, 240, 255), anchor='ls')
    cv.text(x0 + 70, y0 + 232, 'How was your mood?', cv.F(88, 600), WH, anchor='ls')
    for i in range(5):
        x = x0 + 150 + i * 207.5
        if i == 3:
            cv.circle(x, y0 + 440, 100, outline=WH, width=6)
        cv.circle(x, y0 + 440, 80, fill=MOOD['levels'][i], outline=(255, 255, 255, 200), width=3)
        cv.text(x, y0 + 590, MOOD['labels'][i], cv.M(36, 750 if i == 3 else 560), WH, anchor='mm')
    cv.save('c06', 3)


# ---------------------------------------------------------------------------
# C07  Große Zahl (Mobbin: BitePal): cream, sun rays, a drop, one huge number
# ---------------------------------------------------------------------------

WARM = dict(name='Mood', levels=[hx('24345C'), hx('2F9E8F'), hx('F3C6AE'), hx('F6B93B'), hx('E8553A')],
            labels=['Stormy', 'Grey', 'Calm', 'Good', 'Radiant'])


def drop(cv, cx, cy, R, tip_deg, fill, reach=1.5):
    t = math.radians(tip_deg)
    tip = (cx + R * reach * math.cos(t), cy + R * reach * math.sin(t))
    da = math.acos(1 / reach)
    p1 = (cx + R * math.cos(t - da), cy + R * math.sin(t - da))
    p2 = (cx + R * math.cos(t + da), cy + R * math.sin(t + da))
    cv.circle(cx, cy, R, fill=fill)
    cv.poly([tip, p1, p2], fill=fill)
    cv.circle(tip[0] - 14 * math.cos(t), tip[1] - 14 * math.sin(t), 14, fill=fill)


def rays(cv, cx, cy, color, n=22, radius=1900):
    lay = Cv(cv.w, cv.h, None)
    for i in range(n):
        a0 = (i + 0.0) / n * 2 * math.pi
        a1 = (i + 0.5) / n * 2 * math.pi
        lay.poly([(cx, cy), (cx + radius * math.cos(a0), cy + radius * math.sin(a0)), (cx + radius * math.cos(a1), cy + radius * math.sin(a1))],
                 fill=tuple(color) + (255,))
    k = cv.k
    rg = ImageOps.invert(Image.radial_gradient('L')).resize((int(radius * 2 * k), int(radius * 2 * k)), Image.BICUBIC)
    m = Image.new('L', lay.img.size, 0)
    m.paste(rg, (int((cx - radius) * k), int((cy - radius) * k)))
    lay.img.putalpha(ImageChops.multiply(lay.img.getchannel('A'), m))
    cv.comp(lay)


def big_number(cv, y, s, fill=INK, maxw=1090, size=620):
    f = cv.M(size, 800)
    wd = cv.tw(s, f)
    if wd > maxw:
        size = size * maxw / wd
        f = cv.M(size, 800)
    cv.text(645, y, s, f, fill, anchor='ms')


def c07():
    BG = hx('FBF1DC')
    RAY = hx('F5E4BC')
    L = WARM['levels']

    def base(drop_col, catname, tip, num, label, top):
        cv = Cv(W, H, BG)
        rays(cv, 645, 830, RAY)
        caps(cv, 645, 150, top, 30, mix(INK, BG, 0.35), anchor='ma', wght=750)
        drop(cv, 645, 830, 370, tip, drop_col)
        sh = Cv(W, H, None)
        sh.ellipse(445, 1075, 845, 1125, fill=(0, 0, 0, 60))
        cv.comp(sh, blur=14)
        cv.paste(cat(catname), 645, 1100, h=640 if catname != 'neutral' else None, w=640 if catname == 'neutral' else None, anchor='mb')
        big_number(cv, 1880, num)
        cv.mtext(645, 1930, label, cv.M(104, 800), INK, align='m', lh=1.08)
        return cv

    cv = base(L[3], 'happy', -128, '365', 'days. One picture.', 'Pixi: your year in pixels')
    cell, pitch = 68, 82
    x0 = 645 - (12 * pitch - (pitch - cell)) / 2
    for r in range(4):
        for c in range(12):
            v = MOOD_DATA[(r * 12 + c + 170) % 365]
            cv.rect(x0 + c * pitch, 2200 + r * pitch, x0 + c * pitch + cell, 2200 + r * pitch + cell, fill=L[v], r=18)
    cv.save('c07', 1, start=1)

    cv = base(L[1], 'stretch', -52, '1', 'tap a day.', 'One question every morning')
    for i in range(5):
        x = 645 + (i - 2) * 212
        if i == 4:
            cv.circle(x, 2300, 104, outline=INK, width=7)
        cv.circle(x, 2300, 84, fill=L[i])
        cv.text(x, 2450, WARM['labels'][i], cv.M(38, 800 if i == 4 else 600), INK if i == 4 else mix(INK, BG, 0.35), anchor='mm')
    cv.save('c07', 1, start=2)

    cv = base(L[4], 'neutral', -128, '+1.3', 'levels better mood\nafter good nights.', 'Pixi finds what goes together')
    x0, y0, x1, y1 = 120, 2290, 1170, 2560
    cv.shadow(x0, y0, x1, y1, 60, blur=30, dy=18, alpha=0.2, col=(120, 80, 20))
    cv.rect(x0, y0, x1, y1, fill=WH, r=60)
    pair_row(cv, 645, y0 + 86, 1.75, 'Restful', 'Sleep', L[0], 'Radiant', 'Mood', L[4], chip_outline=None)
    cv.save('c07', 1, start=3)


# ---------------------------------------------------------------------------
# C08  Mondjahr (Mobbin: Stardust): indigo night sky, neon colours, chunky pills
# ---------------------------------------------------------------------------

NEON = [hx('4B3FC0'), hx('8A6BFF'), hx('4FC8F5'), hx('FF5FA8'), hx('FFC84A')]
LIME = hx('E4F59A')
CREAM = hx('F4F0DC')


def c08():
    TOP, BOT = hx('120D3B'), hx('2B1A6E')
    MID = hx('1D1352')
    cv = Cv(W * 3, H, TOP)
    cv.img.paste(vgrad(cv.img.size, TOP, BOT))
    rnd = random.Random(21)
    for i in range(520):
        x, y = rnd.uniform(0, W * 3), rnd.uniform(0, H)
        r = rnd.choice([1.4, 1.8, 2, 2.4, 2.8])
        cv.circle(x, y, r, fill=(255, 255, 255, rnd.randint(60, 220)))
    spark = [(1130, 950, 16), (150, 1010, 12), (1185, 2390, 14), (110, 2400, 10), (1000, 2690, 18), (300, 2700, 12),
             (W + 1190, 900, 14), (W + 100, 2650, 16), (W + 900, 2690, 12), (W + 250, 2010, 18), (W + 480, 1960, 10),
             (W * 2 + 1205, 880, 16), (W * 2 + 85, 905, 12), (W * 2 + 150, 2350, 14), (W * 2 + 760, 2370, 18), (W * 2 + 640, 2700, 12)]
    for i, (x, y, s) in enumerate(spark):
        c = [LIME, (255, 255, 255), hx('FF9BD0')][i % 3]
        cv.poly([(x, y - s), (x + s * 0.22, y - s * 0.22), (x + s, y), (x + s * 0.22, y + s * 0.22), (x, y + s),
                 (x - s * 0.22, y + s * 0.22), (x - s, y), (x - s * 0.22, y - s * 0.22)], fill=c)

    # day strip across all three
    days = 'WTFSSMT'
    for i in range(36):
        x = 54 + i * 107.5
        v = MOOD_DATA[190 + i]
        hi = i in (5, 17, 29)
        caps(cv, x, 132, days[i % 7], 24, WH if hi else (170, 165, 220), anchor='ma', wght=700, tr=0)
        if hi:
            cv.circle(x, 232, 50, outline=CREAM, width=5)
        cv.circle(x, 232, 36, fill=NEON[v])
        cv.text(x, 322, str((i + 8 - 1) % 31 + 1), cv.M(26, 700), WH if hi else (170, 165, 220), anchor='mm')
    split = 54 + 23.5 * 107.5
    cv.rect(-60, 366, split - 8, 408, fill=hx('FF5FA8'), r=21)
    cv.rect(split + 8, 366, W * 3 + 60, 408, fill=hx('8A6BFF'), r=21)
    for x, t in ((645, 'July'), (W + 400, 'July'), (W * 2 - 100, 'August'), (W * 2 + 645, 'August')):
        caps(cv, x, 373, t, 24, hx('1A1040'), anchor='ma', wght=800)

    def title(ox, label, text):
        caps(cv, ox + 645, 500, label, 30, LIME, anchor='ma', wght=750)
        cv.mtext(ox + 645, 560, text, cv.M(150, 800), WH, align='m', lh=1.06)

    # 1 wheel moon
    title(0, 'Year in pixels', 'Your year,\nlit up.')
    cx, cy, size = 645, 1760, 1230
    g = Cv(W * 3, H, None)
    g.circle(cx, cy, size * 0.42, fill=hx('8A6BFF') + (190,))
    cv.comp(g, blur=90)
    cv.circle(cx, cy, size * 0.487, fill=MID)
    draw_wheel(cv, cx, cy, size, lambda m, d, doy: NEON[MOOD_DATA[doy]], gap=MID, gap_w=4.5, band=dict(bg=None, ink=CREAM))
    cv.circle(cx, cy, size * 0.135 - 4, fill=CREAM)
    cv.paste(cat('stretch'), cx - 5, cy + 112, h=222, anchor='mb')
    f = cv.M(34, 700)
    tot = sum(cv.tw(l, f) + 96 for l in MOOD['labels']) + 16 * 4
    x = 645 - tot / 2
    for i, lab in enumerate(MOOD['labels']):
        wd = cv.tw(lab, f) + 96
        cv.rect(x, 2480, x + wd, 2560, fill=(255, 255, 255, 26), outline=(255, 255, 255, 60), width=2, r=40)
        cv.circle(x + 40, 2520, 17, fill=NEON[i])
        cv.text(x + 68, 2520, lab, f, WH, anchor='lm')
        x += wd + 16

    # 2 pill pairs
    ox = W
    title(ox, 'Correlations', 'What goes\ntogether.')
    rows = [('Radiant', 'Mood', NEON[4], 'Like a rock', 'Sleep', hx('4FC8F5')),
            ('Like a rock', 'Sleep', hx('4FC8F5'), 'Beast mode', 'Training', hx('7CF0A0')),
            ('Good', 'Mood', NEON[3], 'Restful', 'Sleep', hx('8A6BFF')),
            ('Stormy', 'Mood', hx('6A5AD8'), 'Lay awake', 'Sleep', hx('B9B6E8'))]
    for i, (a, asub, ac, b, bsub, bc) in enumerate(rows):
        y = 990 + i * 232
        for (px0, px1, lab, sb, col) in ((ox + 60, ox + 606, a, asub, ac), (ox + 684, ox + 1230, b, bsub, bc)):
            cv.rect(px0, y, px1, y + 176, fill=(255, 255, 255, 24), outline=(255, 255, 255, 64), width=2.5, r=88)
            cv.circle(px0 + 92, y + 88, 52, fill=col)
            cv.text(px0 + 172, y + 68, lab, cv.M(46, 750), WH, anchor='lm')
            cv.text(px0 + 172, y + 122, sb, cv.M(32, 600), hx('B9B4E8'), anchor='lm')
        cv.circle(ox + 645, y + 88, 30, fill=LIME)
        cv.line([(ox + 632, y + 88), (ox + 658, y + 88)], hx('1A1040'), 5)
        cv.line([(ox + 645, y + 75), (ox + 645, y + 101)], hx('1A1040'), 5)
    x0, y0, x1, y1 = ox + 60, 2130, ox + 1230, 2530
    cv.rect(x0, y0, x1, y1, fill=CREAM, r=80)
    caps(cv, x0 + 70, y0 + 66, 'Pixi found', 28, hx('6A4BE0'), wght=800)
    cv.mtext(x0 + 70, y0 + 128, 'Restful nights and radiant\ndays show up together.', cv.M(66, 800), hx('1A1040'), lh=1.16)
    cv.paste(cat('neutral'), x1 - 300, y0 + 12, w=440, anchor='mb')

    # 3 maps
    ox = W * 2
    title(ox, 'Your maps', 'Track\nanything.')
    maps = [('Mood', [hx('4B3FC0'), hx('8A6BFF'), hx('FF5FA8'), hx('FFC84A')]), ('Sleep', [hx('2B2A7A'), hx('3F5FD0'), hx('4FC8F5'), hx('BDEBFF')]),
            ('Energy', [hx('5A2A50'), hx('C0503A'), hx('FF8A4A'), hx('FFD08A')]), ('Training', [hx('1F4A55'), hx('2F9A7A'), hx('7CF0A0'), hx('D8FFC0')]),
            ('Social', [hx('4A2A6A'), hx('A04A9A'), hx('FF7FC0'), hx('FFC6E6')]), ('Dreams', [hx('2A2A70'), hx('5A60D0'), hx('A090FF'), hx('E0C0FF')]),
            ('Grateful', [hx('4A3A40'), hx('B07A30'), hx('FFC84A'), hx('FFEBA8')]), ('Anxiety', [hx('2A2560'), hx('4A48A8'), hx('7A80E0'), hx('B8C0FF')]),
            ('Pain', [hx('4A2540'), hx('B04A50'), hx('FF7A6A'), hx('FFC0B0')])]
    k = cv.k
    for i, (name, cols) in enumerate(maps):
        mx, my = ox + 255 + (i % 3) * 390, 1130 + (i // 3) * 430
        R = 138
        ts = int(R * 2 * k)
        tile = Image.new('RGB', (ts, ts), hx('241866'))
        td = ImageDraw.Draw(tile)
        pitch, cell = 46 * k, 38 * k
        rr = random.Random(i * 5 + 2)
        v = 2.6
        for gy in range(7):
            for gx in range(7):
                v = max(0.7, min(3.99, v + rr.uniform(-1.3, 1.3)))
                px, py = gx * pitch - 0.5 * pitch + 12 * k, gy * pitch - 0.5 * pitch + 12 * k
                td.rounded_rectangle([px, py, px + cell, py + cell], radius=10 * k, fill=cols[int(v)])
        m = Image.new('L', (ts, ts), 0)
        ImageDraw.Draw(m).ellipse([0, 0, ts - 1, ts - 1], fill=255)
        tile.putalpha(m)
        cv.paste(tile, mx, my, anchor='mm')
        cv.circle(mx, my, R, outline=(255, 255, 255, 90), width=3)
        cv.text(mx, my + R + 52, name, cv.M(42, 750), WH, anchor='mm')
    cv.rect(ox + 90, 2440, ox + 700, 2580, fill=LIME, r=70)
    cv.text(ox + 395, 2510, 'Or make your own', cv.M(46, 800), hx('1A1040'), anchor='mm')
    g = Cv(W * 3, H, None)
    g.circle(ox + 1010, 2520, 230, fill=CREAM + (120,))
    cv.comp(g, blur=50)
    cv.circle(ox + 1010, 2520, 185, fill=CREAM)
    cv.paste(cat('stretch'), ox + 1004, 2636, h=236, anchor='mb')
    cv.save('c08', 3)


# ---------------------------------------------------------------------------
# C09  Jahresband: one striped ribbon through all three screenshots, poster colours
# ---------------------------------------------------------------------------

def c09():
    BG = hx('F5F0E6')
    PAL = [hx('1E2A4A'), hx('2F5FD0'), hx('DDD3BD'), hx('F5BC1C'), hx('E4412B')]
    SL = [hx('E6DFCE'), hx('BCC4DA'), hx('8493C9'), hx('3F56A8'), hx('1E2A4A')]
    sleep = gen_linked(MOOD_DATA, 5, levels=5, strength=0.86)
    cv = Cv(W * 3, H, BG)
    A, base, per, ph = 300, 1650, 2580, 200
    T1, T2, off = 300, 150, 310

    def P(x):
        return (x, base + A * math.sin(2 * math.pi * (x - ph) / per))

    def N(x):
        d = A * 2 * math.pi / per * math.cos(2 * math.pi * (x - ph) / per)
        l = math.hypot(1, d)
        return (-d / l, 1 / l)

    def at(x, o):
        p, n = P(x), N(x)
        return (p[0] + n[0] * o, p[1] + n[1] * o)

    cv.circle(1050, 930, 170, fill=PAL[3])
    cv.circle(W + 1100, 2560, 150, fill=PAL[4])
    cv.circle(W * 2 + 1090, 930, 150, fill=PAL[1])

    x_start, x_end = -70, W * 3 + 70
    step = (x_end - x_start) / 365
    for i in range(365):
        xa, xb = x_start + i * step, x_start + (i + 1) * step + 0.6
        cv.poly([at(xa, -T1 / 2), at(xb, -T1 / 2), at(xb, T1 / 2), at(xa, T1 / 2)], fill=PAL[MOOD_DATA[i]])
        cv.poly([at(xa, off - T2 / 2), at(xb, off - T2 / 2), at(xb, off + T2 / 2), at(xa, off + T2 / 2)], fill=SL[sleep[i]])
        if MOOD_DATA[i] == 4 and sleep[i] >= 3:
            cv.circle(*at((xa + xb) / 2, (T1 / 2 + off - T2 / 2) / 2), 5, fill=INK)
    doy = 0
    for m in range(12):
        x = x_start + doy * step
        o = off + T2 / 2
        cv.line([at(x, o + 14), at(x, o + 44)], INK, 3)
        lx, ly = at(x, o + 74)
        if not (75 < lx % W < W - 75) or lx < 0:
            doy += MONTH_DAYS[m]
            continue
        caps(cv, lx + 4, ly - 14, MONTHS[m][:3], 26, INK, wght=750, anchor='ma')
        doy += MONTH_DAYS[m]

    cv.paste(cat('stretch'), 845, base + A - T1 / 2 + 8, h=440, anchor='mb')
    cv.paste(cat('happy'), 2135, base - A - T1 / 2 + 8, h=440, anchor='mb')
    cv.paste(cat('sleep'), 3425, base + A - T1 / 2 + 22, w=470, anchor='mb')

    headline(cv, 90, 170, 'A year,\nstripe by stripe.')
    sub(cv, 94, 548, 'Every day adds one colour.', fill=hx('6B665A'), wght=600)
    headline(cv, W + 90, 170, 'Mood on top,\nsleep below.')
    sub(cv, W + 94, 548, 'Track as many maps as you like.', fill=hx('6B665A'), wght=600)
    headline(cv, W * 2 + 90, 170, 'Watch them\nmove together.')
    sub(cv, W * 2 + 94, 548, 'Pixi finds which colours belong together.', fill=hx('6B665A'), wght=600)

    def legend(ox, y, title, cols, labels):
        caps(cv, ox + 90, y - 62, title, 26, hx('6B665A'), wght=750)
        x = ox + 90
        for c, l in zip(cols, labels):
            cv.rect(x, y, x + 50, y + 50, fill=c, r=13, outline=hx('CFC6B2'), width=1.5)
            x += 62 + cv.text(x + 62, y + 25, l, cv.M(32, 650), INK, anchor='lm') + 26

    legend(0, 2600, 'Mood', PAL, MOOD['labels'])
    legend(W, 2420, 'Sleep', SL, ['Lay awake', 'Restless', 'Okay'])
    x = W + 90
    for c, l in zip(SL[3:], ['Restful', 'Like a rock']):
        cv.rect(x, 2500, x + 50, 2550, fill=c, r=13)
        x += 62 + cv.text(x + 62, 2525, l, cv.M(32, 650), INK, anchor='lm') + 26
    caps(cv, W * 2 + 90, 2424, 'What goes together', 26, PAL[4], wght=800)
    cv.mtext(W * 2 + 90, 2470, 'Restful nights and radiant\ndays show up together.', cv.F(72, 600), INK, lh=1.16)
    cv.save('c09', 3)


# ---------------------------------------------------------------------------
# C10  Zwei Kreise: correlations as the hero. Deep green, pink, mint, cream
# ---------------------------------------------------------------------------

def pix_disc(cv, cx, cy, R, bgc, cols, seed, other=None, pitch=62, cell=50):
    """A circle filled with pixels. other=(cx, cy, R): only draw the part that also lies in that circle."""
    k = cv.k
    ts = int(R * 2 * k)
    tile = Image.new('RGB', (ts, ts), bgc)
    d = ImageDraw.Draw(tile)
    rnd = random.Random(seed)
    n = int(R * 2 / pitch) + 2
    for gy in range(n):
        for gx in range(n):
            c = rnd.choice(cols)
            if c is None:
                continue
            x, y = (gx * pitch + ((cx - R) % pitch) * -1 + pitch) * k, (gy * pitch + ((cy - R) % pitch) * -1 + pitch) * k
            d.rounded_rectangle([x - pitch * k, y - pitch * k, x - pitch * k + cell * k, y - pitch * k + cell * k], radius=cell * 0.26 * k, fill=c)
    m = Image.new('L', (ts, ts), 0)
    ImageDraw.Draw(m).ellipse([0, 0, ts - 1, ts - 1], fill=255)
    if other:
        m2 = Image.new('L', (ts, ts), 0)
        ox, oy, oR = other
        ImageDraw.Draw(m2).ellipse([(ox - oR - cx + R) * k, (oy - oR - cy + R) * k, (ox + oR - cx + R) * k, (oy + oR - cy + R) * k], fill=255)
        m = ImageChops.multiply(m, m2)
    tile.putalpha(m)
    cv.paste(tile, cx, cy, anchor='mm')


def c10():
    BG = hx('0F3D36')
    CR, PINK, ORANGE, LIME_, MINT = hx('FFF3DC'), hx('F7A8C4'), hx('FF8A4C'), hx('D4E86A'), hx('86D6BE')
    SOFT = hx('A9D2C6')
    # 1
    cv = Cv(W, H, BG)
    a, b, R = (430, 1470), (860, 1880), 470
    pix_disc(cv, *a, R, MINT, [hx('6CC7AD'), hx('A6E3D0'), hx('55B79B'), hx('C4EEE0'), None], 1)
    pix_disc(cv, *b, R, PINK, [hx('F590B4'), hx('FBC3D6'), hx('EE7BA4'), hx('FDD6E3'), None], 2)
    pix_disc(cv, *a, R, CR, [LIME_, hx('FFE3A8'), ORANGE, LIME_, None, None], 3, other=(b[0], b[1], R))
    for (tx, ty, t) in ((300, 1240, 'Sleep'), (930, 2140, 'Training')):
        wd = cv.tw(t, cv.F(76, 600))
        cv.rect(tx - wd / 2 - 44, ty - 66, tx + wd / 2 + 44, ty + 66, fill=CR, r=66)
        cv.text(tx, ty - 4, t, cv.F(76, 600), BG, anchor='mm')
    cv.paste(cat('stretch'), 650, 1850, h=330, anchor='mb')
    headline(cv, 90, 170, 'What makes\na good day?', fill=CR)
    sub(cv, 94, 548, 'Pixi compares your maps and finds out.', fill=SOFT, wght=600)
    caps(cv, 90, 2452, 'Pixi found', 28, LIME_, wght=800)
    cv.mtext(90, 2500, 'You sleep better\non days you train.', cv.F(78, 560), CR, lh=1.14)
    cv.save('c10', 1, start=1)

    # 2
    cv = Cv(W, H, BG)
    cv.circle(645, 1820, 640, fill=PINK)
    cv.circle(1180, 1000, 150, fill=LIME_)
    scr = screen_links(800, accent=hx('D9578A'))
    cv.paste(phone_img(scr), 645, 1730, anchor='mm', shadow=(50, 40, 0.35, (60, 10, 30)))
    cv.paste(cat('stretch'), 1040, 2720, h=430, anchor='mb')
    headline(cv, 90, 170, 'Pixi finds\nthe patterns.', fill=CR)
    sub(cv, 94, 548, 'Colours that show up on the same days.', fill=SOFT, wght=600)
    cv.save('c10', 1, start=2)

    # 3
    cv = Cv(W, H, BG)
    L = [hx('1F6B5C'), MINT, CR, PINK, ORANGE]
    cx, cy, size = 645, 1690, 1300
    draw_wheel(cv, cx, cy, size, lambda m, d, doy: L[MOOD_DATA[doy]], gap=BG, gap_w=4.5, band=dict(bg=None, ink=CR),
               numbers=dict(light=CR, dark=BG))
    cv.circle(cx, cy, size * 0.135 - 5, fill=CR)
    cv.paste(cat('stretch'), cx - 6, cy + 116, h=232, anchor='mb')
    headline(cv, 90, 170, 'And paints\nyour year.', fill=CR)
    sub(cv, 94, 548, 'One colour a day. The wheel does the rest.', fill=SOFT, wght=600)
    f = cv.M(34, 650)
    tot = sum(cv.tw(l, f) + 60 for l in MOOD['labels']) + 34 * 4
    x = 645 - tot / 2
    for i, lab in enumerate(MOOD['labels']):
        cv.rect(x, 2476, x + 44, 2520, fill=L[i], r=12, outline=(255, 243, 220, 90), width=1.5)
        x += 60 + cv.text(x + 60, 2498, lab, f, CR, anchor='lm') + 34
    cv.save('c10', 1, start=3)
