"""Final App Store screenshot sets for the concepts 02, 04 and 08, built from the real app captures.

    python3 final.py                 everything: 3 concepts x 2 languages x 6 screenshots, plus final.html
    python3 final.py 04              one concept
    python3 final.py 08 de-DE        one concept, one language

Writes final/<02|04|08>/<en-US|de-DE>/01.png .. 06.png (1290 x 2796, RGB, no alpha).
The phone screens are the captures in _shots/raw_tusche/{en,de}_{home,checkin,circle,stats,maps,templates}.png.
"""
import sys
import lib
from common import *
from render import WC
from concepts2 import NEON, LIME, CREAM

# ---------------------------------------------------------------------------
# All texts, both languages.            en-US                                    de-DE
# hN = headline of screenshot N (at most two lines), sN = its one short sub line.
# ---------------------------------------------------------------------------
T = {
    'h1': ('Your year\nin pixels.',                  'Dein Jahr\nin Pixeln.'),
    's1': ('One colour for every day.',              'Jeder Tag bekommt eine Farbe.'),
    'h2': ('One tap\na day.',                        'Ein Fingertipp\nam Tag.'),
    's2': ('Pick a colour. Done.',                   'Farbe wählen. Fertig.'),
    'h3': ('The whole year\non one wheel.',          'Das ganze Jahr\nals Rad.'),
    's3': ('All 365 days at a glance.',              'Alle 365 Tage auf einen Blick.'),
    'h4': ('See what\ngoes together.',               'Sieh, was\nzusammengehört.'),
    's4': ('Colours that show up on the same days.', 'Farben, die oft am selben Tag auftauchen.'),
    'h5': ('Track\nanything.',                       'Halte fest,\nwas du willst.'),
    's5': ('Ready-made maps, or make your own.',     'Fertige Maps. Oder bau deine eigene.'),
    'h6': ('All your maps\nin one place.',           'Alle deine Maps\nan einem Ort.'),
    's6': ('Mood, sleep, dreams, training and more.', 'Stimmung, Schlaf, Träume, Training und mehr.'),
    # callout on screenshot 4, matches the pairs on the statistics capture
    'found': ('Restful nights and radiant\ndays show up together.',
              'Erholsame Nächte und strahlende\nTage gehören zusammen.'),
    # concept 08, day strip
    'weekdays': ('WTFSSMT', 'MDFSSMD'),              # starting Wednesday 8 July 2026
    'months': (('July', 'August', 'September'), ('Juli', 'August', 'September')),
    # concept 08, month names around the wheel on screenshot 1
    'wheel': ('JANUARY FEBRUARY MARCH APRIL MAY JUNE JULY AUGUST SEPTEMBER OCTOBER NOVEMBER DECEMBER',
              'JANUAR FEBRUAR MÄRZ APRIL MAI JUNI JULI AUGUST SEPTEMBER OKTOBER NOVEMBER DEZEMBER'),
}
LANGS = {'en-US': ('en', 0), 'de-DE': ('de', 1)}
LANG, CODE, LI = 'en-US', 'en', 0
RAW = f'{ROOT}/_shots/raw_tusche'
OUT = f'{HERE}/final'
WH = (255, 255, 255)


def t(key):
    return T[key][LI]


def set_lang(lang):
    global LANG, CODE, LI
    LANG = lang
    CODE, LI = LANGS[lang]
    lib.MONTHS = t('wheel').split()  # draw_wheel reads the month names from lib


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

def capture(name):
    return Image.open(f'{RAW}/{CODE}_{name}.png').convert('RGB')


def phone(name, w, bezel=(20, 20, 24), rim=(74, 74, 82)):
    """The real capture `name` in a phone frame; w = screen width in final pixels. RGBA at SS resolution.
    The island is drawn by the frame and is big enough to cover the one that is baked into de_checkin."""
    im = capture(name)
    sw = int(round(w * SS))
    sh = int(round(sw * im.height / im.width))
    ph = phone_img(im.resize((sw, sh), Image.LANCZOS), bezel=bezel, rim=rim, island=False)
    bez = int(sw * 0.036)
    iw, ih = int(sw * 0.325), int(sw * 0.096)
    ix, iy = (ph.width - iw) // 2, bez + int(sw * 0.031)
    ImageDraw.Draw(ph).rounded_rectangle([ix, iy, ix + iw, iy + ih], radius=ih // 2, fill=(8, 8, 10, 255))
    return ph


def phone_size(w):
    """Outer width and height of phone(…, w) in final pixels."""
    return w * 1.072, w * 2622 / 1206 + w * 0.072


def zoom_row(row, w, h, padx=60, radius=64, outline=None, ow=6):
    """Row `row` (1..10) of 'What goes together', cut out of the real statistics capture and enlarged
    onto a white card of w x h final pixels. RGBA at SS resolution. h is chosen per concept so that the card,
    laid over its own row in the phone, hides the rows above and below completely and leaves the next one free."""
    y0 = 770 + (row - 2) * 135
    band = capture('stats').crop((70, y0, 1136, y0 + 135))
    bb = Image.eval(band.convert('L'), lambda v: 255 if v < 200 else 0).getbbox()
    band = band.crop((max(0, bb[0] - 12), 0, min(band.width, bb[2] + 12), 135))
    s = (w - 2 * padx) * SS / band.width
    band = band.resize((int(band.width * s), int(135 * s)), Image.LANCZOS)
    cw, ch = int(w * SS), int(h * SS)
    card = Image.new('RGBA', (cw, ch), (0, 0, 0, 0))
    d = ImageDraw.Draw(card)
    d.rounded_rectangle([0, 0, cw - 1, ch - 1], radius=radius * SS, fill=(255, 255, 255, 255))
    card.paste(band, ((cw - band.width) // 2, (ch - band.height) // 2))
    if outline:
        d.rounded_rectangle([0, 0, cw - 1, ch - 1], radius=radius * SS, outline=tuple(outline) + (255,), width=ow * SS)
    return card


def fit(cv, s, fontfn, size, maxw, tracking=0.0):
    """Largest size <= size at which every line of s is at most maxw wide."""
    while size > 20 and max(cv.tw(ln, fontfn(size), tracking * size) for ln in s.split('\n')) > maxw:
        size -= 2
    return size


def head(cv, n, x=90, y=170, size=176, fill=INK, subfill=MUTED, align='l', subw=560, maxw=W - 180, sub=True):
    """Serif headline with its sub line (concepts 02 and 04)."""
    s = t(f'h{n}')
    z = fit(cv, s, lambda q: cv.F(q, 620), size, maxw)
    bottom = cv.mtext(x, y, s, cv.F(z, 620), fill, align=align, lh=1.0)
    if sub:
        ss = t(f's{n}')
        q = fit(cv, ss, lambda v: cv.M(v, subw), 52, maxw)
        cv.text(x + (4 if align == 'l' else -4), bottom + 44, ss, cv.M(q, subw), subfill, anchor='la' if align == 'l' else 'ra')
    return bottom


def save(cv, concept, first, n=1):
    im = cv.out().convert('RGB')
    d = f'{OUT}/{concept}/{LANG}'
    os.makedirs(d, exist_ok=True)
    for i in range(n):
        im.crop((i * W, 0, (i + 1) * W, H)).save(f'{d}/{first + i:02d}.png')


def pixels(cv, items):
    """Loose tumbling pixels: (x, y, size, degrees, mood level)."""
    for x, y, s, deg, li in items:
        rot_square(cv, x, y, s, deg, MOOD['levels'][li])


# ---------------------------------------------------------------------------
# 02  One phone across two screenshots: sunflower yellow, lilac pixels
# ---------------------------------------------------------------------------

Y_BG, Y_SUN, Y_SUB, Y_SH = hx('FFCB47'), hx('FFE08A'), hx('6B5200'), (120, 70, 0)


def y_canvas(n=1, sun=(645, 1700, 760)):
    cv = Cv(W * n, H, Y_BG)
    g = Cv(W * n, H, None)
    g.circle(*sun, fill=with_a(Y_SUN, 0.9))
    cv.comp(g, blur=90)
    return cv


def y_head(cv, n, **kw):
    return head(cv, n, subfill=Y_SUB, subw=600, **kw)


def c02():
    # 1 + 2: the home phone sits on the seam, the check-in phone catches the pixels
    cv = y_canvas(2, (1290, 1750, 1150))
    pixels(cv, [(2000, 760, 120, 14, 3), (2200, 900, 150, -12, 4), (2420, 760, 100, 28, 2), (1840, 930, 80, -22, 1),
                (2500, 1010, 130, 10, 3), (2320, 1080, 80, -30, 0), (2030, 1060, 90, 20, 4)])
    cv.paste(phone('home', 950), 1290, 1760, anchor='mm', rot=8, shadow=(60, 50, 0.38, Y_SH))
    cv.paste(phone('checkin', 660), 2130, 1930, anchor='mm', rot=8, shadow=(50, 40, 0.4, Y_SH))
    pixels(cv, [(1800, 1170, 110, -10, 3), (1745, 1010, 70, 24, 4), (2530, 1150, 80, 16, 4),
                (190, 1010, 110, -14, 3), (470, 1260, 140, 12, 4), (170, 1520, 90, 26, 2), (520, 1640, 80, -20, 3),
                (330, 1820, 120, 8, 1), (120, 2010, 70, -28, 4)])
    y_head(cv, 1)
    y_head(cv, 2, x=W * 2 - 90, align='r')
    cv.paste(cat('stretch'), 300, 2700, h=540, anchor='mb')
    save(cv, '02', 1, 2)

    # 3: the wheel
    cv = y_canvas()
    pixels(cv, [(105, 1120, 120, -14, 3), (1200, 1000, 100, 20, 4), (1215, 1520, 140, -10, 2), (80, 1700, 90, 24, 4),
                (1190, 2010, 80, 30, 3), (110, 2200, 110, -8, 1)])
    cv.paste(phone('circle', 890), 645, 1775, anchor='mm', rot=-4, shadow=(55, 44, 0.36, Y_SH))
    cv.paste(cat('happy'), 1040, 2760, h=430, anchor='mb')
    y_head(cv, 3)
    save(cv, '02', 3)

    # 4: what goes together
    cv = y_canvas()
    pixels(cv, [(1180, 1010, 110, 18, 4), (1215, 1790, 90, -16, 3), (70, 1250, 80, 22, 2), (60, 2080, 110, -10, 4)])
    pw, ph_ = phone_size(890)
    cx, cy = 600, 1775
    cv.paste(phone('stats', 890), cx, cy, anchor='mm', rot=2, shadow=(55, 44, 0.36, Y_SH))
    top = cy - ph_ / 2 + 890 * 0.036
    k = 890 / 1206
    cv.paste(zoom_row(2, 1080, 300), 680, top + 836 * k, anchor='mm', rot=3.5, shadow=(34, 26, 0.34, Y_SH))
    sx0, sy0, sx1, sy1 = 90, 2348, 1200, 2740
    cv.shadow(sx0, sy0, sx1, sy1, 56, blur=40, dy=24, alpha=0.3, col=Y_SH)
    cv.rect(sx0, sy0, sx1, sy1, fill=INK, r=56)
    f = t('found')
    z = fit(cv, f, lambda q: cv.F(q, 600), 90, sx1 - sx0 - 300)
    cv.mtext(sx0 + 64, (sy0 + sy1) / 2 - z * 1.2 - 4, f, cv.F(z, 600), PAPER, lh=1.2)
    cv.paste(cat('stretch'), 1080, sy0 + 10, h=300, anchor='mb')
    y_head(cv, 4, sub=False)
    q = fit(cv, t('s4'), lambda v: cv.M(v, 600), 52, W - 180)
    cv.text(94, 566, t('s4'), cv.M(q, 600), Y_SUB, anchor='la')
    save(cv, '02', 4)

    # 5: templates
    cv = y_canvas()
    pixels(cv, [(95, 1050, 110, 16, 4), (1205, 1180, 130, -12, 3), (1210, 1730, 90, 26, 4), (85, 1640, 100, -20, 2),
                (1195, 2330, 110, 10, 1)])
    cv.paste(phone('templates', 890), 645, 1775, anchor='mm', rot=-3, shadow=(55, 44, 0.36, Y_SH))
    cv.paste(cat('curious'), 330, 2760, w=600, anchor='mb')
    y_head(cv, 5)
    save(cv, '02', 5)

    # 6: all maps
    cv = y_canvas()
    pixels(cv, [(1200, 1040, 120, -16, 3), (90, 1210, 100, 22, 4), (1215, 1600, 90, 14, 2), (75, 1850, 120, -12, 3),
                (100, 2420, 90, 28, 4)])
    cv.paste(phone('maps', 890), 620, 1775, anchor='mm', rot=3, shadow=(55, 44, 0.36, Y_SH))
    cv.paste(cat('gym'), 1060, 2745, h=400, anchor='mb')
    y_head(cv, 6)
    save(cv, '02', 6)


# ---------------------------------------------------------------------------
# 04  Ink and watercolour: the Tusche cat, paint splotches, white paper
# ---------------------------------------------------------------------------

P_BG = hx('FCFBF7')
P_SH = (60, 50, 80)


def p_phone(cv, name, w=800, cy=1640, cx=645, rot=0):
    cv.paste(phone(name, w), cx, cy, anchor='mm', rot=rot, shadow=(46, 34, 0.26, P_SH))
    pw, ph_ = phone_size(w)
    return cy - ph_ / 2, cy + ph_ / 2


def c04():
    # 1: the cat among the splotches, looking at the real home screen
    cv = Cv(W, H, P_BG)
    splotch(cv, 300, 1500, 400, WC['rose'], 1)
    splotch(cv, 930, 1250, 400, WC['ochre'], 2)
    splotch(cv, 1010, 2130, 400, WC['indigo'], 3)
    splotch(cv, 270, 2330, 330, WC['sage'], 4)
    splotch(cv, 560, 960, 200, WC['violet'], 5)
    splotch(cv, 1150, 1700, 170, WC['coral'], 6)
    splatter(cv, 300, 1500, 430, WC['rose'], 11, n=12)
    splatter(cv, 930, 1250, 430, WC['ochre'], 12, n=10)
    splatter(cv, 1010, 2130, 430, WC['indigo'], 13, n=12)
    splatter(cv, 270, 2330, 350, WC['sage'], 14, n=9)
    paper_grain(cv)
    cv.paste(phone('home', 580), 925, 1330, anchor='mm', rot=-5, shadow=(46, 34, 0.28, P_SH))
    pc = painted_cat('stretch', [(0.33, 0.62, 0.075, WC['ochre'], 3), (0.52, 0.82, 0.05, WC['rose'], 5),
                                 (0.12, 0.74, 0.04, WC['coral'], 8), (0.6, 0.45, 0.035, hx('9FD0AE'), 9)])
    cv.paste(pc, 385, 2690, h=930, anchor='mb')
    head(cv, 1)
    save(cv, '04', 1)

    # 2: check-in
    cv = Cv(W, H, P_BG)
    splotch(cv, 230, 1150, 330, WC['rose'], 21)
    splotch(cv, 1090, 1560, 340, WC['ochre'], 22)
    splotch(cv, 190, 2150, 300, WC['violet'], 23)
    splatter(cv, 230, 1150, 360, WC['rose'], 24, n=9)
    splatter(cv, 1090, 1560, 370, WC['ochre'], 25, n=9)
    splatter(cv, 190, 2150, 330, WC['violet'], 26, n=8)
    splotch(cv, 880, 2690, 320, WC['ochre'], 40, squash=0.34)
    paper_grain(cv)
    p_phone(cv, 'checkin')
    cv.paste(painted_cat('sleep', [(0.3, 0.45, 0.06, WC['violet'], 4), (0.62, 0.7, 0.04, WC['ochre'], 6)]), 880, 2750, w=560, anchor='mb')
    head(cv, 2)
    save(cv, '04', 2)

    # 3: wheel
    cv = Cv(W, H, P_BG)
    splotch(cv, 1080, 1120, 340, WC['violet'], 31)
    splotch(cv, 200, 1700, 340, WC['indigo'], 32)
    splotch(cv, 1110, 2250, 300, WC['rose'], 33)
    splatter(cv, 1080, 1120, 370, WC['violet'], 34, n=9)
    splatter(cv, 200, 1700, 370, WC['indigo'], 35, n=9)
    splatter(cv, 1110, 2250, 330, WC['rose'], 36, n=8)
    splotch(cv, 270, 2700, 300, WC['sage'], 41, squash=0.34)
    paper_grain(cv)
    p_phone(cv, 'circle')
    cv.paste(painted_cat('happy', [(0.36, 0.6, 0.07, WC['rose'], 3), (0.55, 0.84, 0.05, WC['ochre'], 7)]), 265, 2750, h=440, anchor='mb')
    head(cv, 3)
    save(cv, '04', 3)

    # 4: two colours that meet
    cv = Cv(W, H, P_BG)
    splotch(cv, 330, 1330, 440, WC['indigo'], 51, strength=0.24)
    splotch(cv, 960, 1820, 440, WC['coral'], 52, strength=0.24)
    splatter(cv, 330, 1330, 470, WC['indigo'], 53, n=10)
    splatter(cv, 960, 1820, 470, WC['coral'], 54, n=10)
    paper_grain(cv)
    top, bottom = p_phone(cv, 'stats', cy=1620)
    k = 800 / 1206
    cv.paste(zoom_row(2, 1060, 270, radius=20), 645, top + 800 * 0.036 + 836 * k, anchor='mm', rot=-1.2, shadow=(30, 22, 0.24, P_SH))
    f = t('found')
    note = Cv(1090, 300, (255, 255, 255))
    z = fit(note, f, lambda q: note.F(q, 600), 68, 1090 - 300)
    for (bx, col, sd) in ((96, WC['indigo'], 61), (150, WC['coral'], 62)):
        splotch(note, bx, 150, 52, col, sd, layers=3, strength=0.34)
    note.mtext(240, 150 - z * 1.2, f, note.F(z, 600), INK, lh=1.2)
    cv.paste(card_img(note, 20), 645, 2352, anchor='mm', rot=1, shadow=(30, 22, 0.26, P_SH))
    cv.paste(painted_cat('happy', [(0.36, 0.6, 0.07, WC['coral'], 2), (0.55, 0.84, 0.05, WC['indigo'], 3)]), 1150, 2202, h=250, anchor='mb')
    head(cv, 4, sub=False)
    q = fit(cv, t('s4'), lambda v: cv.M(v, 560), 52, W - 180)
    cv.text(94, 566, t('s4'), cv.M(q, 560), MUTED, anchor='la')
    save(cv, '04', 4)

    # 5: templates
    cv = Cv(W, H, P_BG)
    splotch(cv, 210, 1180, 330, WC['coral'], 71)
    splotch(cv, 1100, 1480, 340, WC['sage'], 72)
    splotch(cv, 180, 2100, 310, WC['ochre'], 73)
    splatter(cv, 210, 1180, 360, WC['coral'], 74, n=9)
    splatter(cv, 1100, 1480, 370, WC['sage'], 75, n=9)
    splatter(cv, 180, 2100, 340, WC['ochre'], 76, n=8)
    splotch(cv, 900, 2700, 320, WC['violet'], 42, squash=0.34)
    paper_grain(cv)
    p_phone(cv, 'templates')
    cv.paste(painted_cat('curious', [(0.4, 0.62, 0.05, WC['sage'], 4), (0.22, 0.78, 0.035, WC['coral'], 6)]), 900, 2750, w=600, anchor='mb')
    head(cv, 5)
    save(cv, '04', 5)

    # 6: all maps
    cv = Cv(W, H, P_BG)
    splotch(cv, 1100, 1190, 330, WC['teal'], 81)
    splotch(cv, 190, 1560, 340, WC['rose'], 82)
    splotch(cv, 1110, 2150, 320, WC['indigo'], 83)
    splatter(cv, 1100, 1190, 360, WC['teal'], 84, n=9)
    splatter(cv, 190, 1560, 370, WC['rose'], 85, n=9)
    splatter(cv, 1110, 2150, 350, WC['indigo'], 86, n=8)
    splotch(cv, 330, 2710, 330, WC['ochre'], 43, squash=0.3)
    paper_grain(cv)
    p_phone(cv, 'maps')
    cv.paste(painted_cat('reading', [(0.36, 0.6, 0.045, WC['teal'], 5), (0.2, 0.8, 0.03, WC['rose'], 8)]), 340, 2760, w=560, anchor='mb')
    head(cv, 6)
    save(cv, '04', 6)


# ---------------------------------------------------------------------------
# 08  Moon year: indigo night sky, neon day strip, the glowing wheel
# ---------------------------------------------------------------------------

N_TOP, N_BOT, N_MID, N_DARK = hx('120D3B'), hx('2B1A6E'), hx('1D1352'), hx('1A1040')
N_GREY = (170, 165, 220)
MONTH_COL = [hx('FF5FA8'), hx('8A6BFF'), hx('4FC8F5')]


def sparkle(cv, x, y, s, c):
    cv.poly([(x, y - s), (x + s * 0.22, y - s * 0.22), (x + s, y), (x + s * 0.22, y + s * 0.22), (x, y + s),
             (x - s * 0.22, y + s * 0.22), (x - s, y), (x - s * 0.22, y - s * 0.22)], fill=c)


def night(n, sparks):
    """Sky, the day strip (it runs on through all six screenshots: 8 July to 17 September) and the headline."""
    cv = Cv(W, H, N_TOP)
    cv.img.paste(vgrad(cv.img.size, N_TOP, N_BOT))
    rnd = random.Random(20 + n)
    for i in range(175):
        x, y = rnd.uniform(0, W), rnd.uniform(0, H)
        cv.circle(x, y, rnd.choice([1.4, 1.8, 2, 2.4, 2.8]), fill=(255, 255, 255, rnd.randint(60, 220)))
    for i, (x, y, s) in enumerate(sparks):
        sparkle(cv, x, y, s, [LIME, WH, hx('FF9BD0')][(i + n) % 3])
    days = t('weekdays')
    month_of = []
    for i in range(12):
        gi = (n - 1) * 12 + i
        dom = 8 + gi
        mi = 0 if dom <= 31 else (1 if dom <= 62 else 2)
        dom = dom if mi == 0 else (dom - 31 if mi == 1 else dom - 62)
        month_of.append(mi)
        x = 54 + i * 107.5
        hi = i == 5
        caps(cv, x, 132, days[gi % 7], 24, WH if hi else N_GREY, anchor='ma', wght=700, tr=0)
        if hi:
            cv.circle(x, 232, 50, outline=CREAM, width=5)
        cv.circle(x, 232, 36, fill=NEON[MOOD_DATA[190 + gi]])
        cv.text(x, 322, str(dom), cv.M(26, 700), WH if hi else N_GREY, anchor='mm')
    seg_start = 0
    for i in range(1, 13):
        if i == 12 or month_of[i] != month_of[seg_start]:
            x0 = -60 if seg_start == 0 else 54 + (seg_start - 0.5) * 107.5 + 8
            x1 = W + 60 if i == 12 else 54 + (i - 0.5) * 107.5 - 8
            cv.rect(x0, 366, x1, 408, fill=MONTH_COL[month_of[seg_start]], r=21)
            caps(cv, (max(x0, 0) + min(x1, W)) / 2, 373, t('months')[month_of[seg_start]], 24, N_DARK, anchor='ma', wght=800)
            seg_start = i
    kick = t(f's{n}')
    ks = fit(cv, kick.upper(), lambda q: cv.M(q, 750), 30, W - 150, tracking=0.22)
    caps(cv, 645, 478, kick, ks, LIME, anchor='ma', wght=750)
    s = t(f'h{n}')
    z = fit(cv, s, lambda q: cv.M(q, 800), 150, W - 130)
    cv.mtext(645, 530, s, cv.M(z, 800), WH, align='m', lh=1.06)
    return cv


def n_glow(cv, cx, cy, r, col=hx('8A6BFF'), a=0.75, blur=100):
    g = Cv(cv.w, cv.h, None)
    g.circle(cx, cy, r, fill=tuple(col) + (int(255 * a),))
    cv.comp(g, blur=blur)


def n_phone(cv, name, w=930, top=980):
    """Phone for the screenshots 2 to 6: it runs off the bottom edge."""
    n_glow(cv, 645, top + 900, 560)
    cv.paste(phone(name, w, bezel=(14, 12, 30), rim=(150, 140, 225)), 645, top, anchor='mt', shadow=(60, 30, 0.5, (8, 4, 30)))
    return top + w * 0.036, w / 1206


def n_moon(cv, cx, cy, r, catname, cw=None, ch=None, dx=0.0):
    g = Cv(cv.w, cv.h, None)
    g.circle(cx, cy, r * 1.25, fill=CREAM + (120,))
    cv.comp(g, blur=50)
    cv.circle(cx, cy, r, fill=CREAM)
    cv.paste(cat(catname), cx + dx * r, cy + r * 0.62, w=cw, h=ch, anchor='mb')


def c08():
    # 1: the glowing wheel as the moon, the real home screen rises below it
    cv = night(1, [(1150, 940, 16), (140, 990, 12), (1215, 2300, 14), (90, 2380, 10), (1180, 2650, 18), (130, 2680, 12)])
    cx, cy, size = 645, 1416, 1080
    n_glow(cv, cx, cy, size * 0.42, a=0.75, blur=90)
    cv.circle(cx, cy, size * 0.487, fill=N_MID)
    draw_wheel(cv, cx, cy, size, lambda m, d, doy: NEON[MOOD_DATA[doy]], gap=N_MID, gap_w=4, band=dict(bg=None, ink=CREAM))
    cv.circle(cx, cy, size * 0.135 - 4, fill=CREAM)
    cv.paste(cat('stretch'), cx - 5, cy + 98, h=196, anchor='mb')
    cv.paste(phone('home', 620, bezel=(14, 12, 30), rim=(150, 140, 225)), 645, 1600, anchor='mt', shadow=(60, 30, 0.55, (8, 4, 30)))
    save(cv, '08', 1)

    margin = [(60, 1080, 14), (1238, 1180, 12), (48, 1760, 10), (1245, 1900, 16), (70, 2420, 12), (1232, 2600, 10)]

    # 2: check-in
    cv = night(2, margin)
    n_phone(cv, 'checkin')
    n_moon(cv, 1030, 2520, 190, 'stretch', ch=236)
    save(cv, '08', 2)

    # 3: wheel
    cv = night(3, [(60, 1010, 14), (1238, 1040, 12), (70, 2560, 12), (1232, 2640, 10)])
    n_glow(cv, 645, 1880, 560)
    lay = Cv(W, H, None)
    draw_wheel(lay, 645, 1790, 1820, lambda m, d, doy: NEON[MOOD_DATA[doy]] + (255,), gap=N_MID + (255,), gap_w=5)
    cv.comp(lay, opacity=0.9)
    cv.paste(phone('circle', 930, bezel=(14, 12, 30), rim=(150, 140, 225)), 645, 980, anchor='mt', shadow=(60, 30, 0.6, (8, 4, 30)))
    save(cv, '08', 3)

    # 4: what goes together
    cv = night(4, margin[:4])
    top, k = n_phone(cv, 'stats')
    g = Cv(W, H, None)
    zr = zoom_row(2, 1180, 320, radius=110, outline=LIME, ow=7)
    zy = top + 836 * k
    g.rect(645 - 590, zy - zr.height / 2 / SS, 645 + 590, zy + zr.height / 2 / SS, fill=LIME + (150,), r=110)
    cv.comp(g, blur=34)
    cv.paste(zr, 645, zy, anchor='mm', rot=-1.2, shadow=(40, 26, 0.5, (8, 4, 30)))
    x0, y0, x1, y1 = 60, 2336, 1230, 2700
    cv.shadow(x0, y0, x1, y1, 80, blur=44, dy=22, alpha=0.5, col=(8, 4, 30))
    cv.rect(x0, y0, x1, y1, fill=CREAM, r=80)
    f = t('found')
    z = fit(cv, f, lambda q: cv.M(q, 800), 66, x1 - x0 - 150)
    cv.mtext(x0 + 70, (y0 + y1) / 2 - z * 1.16 - 2, f, cv.M(z, 800), N_DARK, lh=1.16)
    cv.paste(cat('stretch'), 1130, y0 + 10, h=250, anchor='mb')
    save(cv, '08', 4)

    # 5: templates
    cv = night(5, margin)
    n_phone(cv, 'templates')
    n_moon(cv, 250, 2530, 200, 'curious', cw=300, dx=0.08)
    save(cv, '08', 5)

    # 6: all maps
    cv = night(6, margin)
    n_phone(cv, 'maps')
    n_moon(cv, 1040, 2530, 195, 'sleep', cw=290)
    save(cv, '08', 6)


# ---------------------------------------------------------------------------
# Overview page
# ---------------------------------------------------------------------------

def write_html():
    names = {'02': ('Ein Handy, zwei Bilder', 'Sonnengelb und Flieder. Bild 1 und 2 bilden ein Panorama: das gekippte Handy mit dem Jahresraster liegt genau auf der Naht.'),
             '04': ('Tusche und Farbkleckse', 'Die Tuschekatze zwischen Aquarellklecksen auf weißem Papier. Ab Bild 2 liegen die Handys auf dem Aquarellpapier.'),
             '08': ('Mondjahr', 'Sternenhimmel mit Neonfarben. Der Tagesstreifen läuft oben durch alle sechs Bilder, vom 8. Juli bis zum 17. September.')}
    story = ['Dein Jahr in Pixeln', 'Ein Fingertipp am Tag', 'Das Jahr als Rad', 'Was zusammengehört', 'Halte fest, was du willst', 'Alle deine Maps']
    css = '''
@font-face{font-family:Fraunces;src:url(../../assets/fonts/Fraunces-Variable.ttf);font-weight:100 900}
@font-face{font-family:Manrope;src:url(../../assets/fonts/Manrope-Variable.ttf);font-weight:200 800}
*{box-sizing:border-box}
body{margin:0;background:#FAF9F6;color:#1B1B1F;font-family:Manrope,system-ui,sans-serif;font-size:16px;line-height:1.5}
main{max-width:1120px;margin:0 auto;padding:56px 28px 96px}
h1{font-family:Fraunces,Georgia,serif;font-weight:620;font-size:44px;line-height:1.1;margin:0 0 12px;letter-spacing:-.4px}
h2{font-family:Fraunces,Georgia,serif;font-weight:620;font-size:30px;line-height:1.15;margin:0 0 8px}
h2 span{color:#8A8A90;font-weight:400;margin-right:10px}
h3{font-size:12px;font-weight:800;letter-spacing:.14em;text-transform:uppercase;color:#8A8A90;margin:26px 0 10px}
p{margin:0 0 10px;color:#5A5A62;max-width:72ch}
ol{margin:18px 0 0;padding:0;list-style:none;display:flex;flex-wrap:wrap;gap:6px;counter-reset:n}
ol li{counter-increment:n;font-size:13px;font-weight:700;padding:4px 12px;border-radius:99px;background:#F1EFEA;color:#5A5A62}
ol li:before{content:counter(n) ". "}
section{border-top:1px solid #ECEBE7;margin-top:44px;padding-top:36px}
.row{display:grid;grid-template-columns:repeat(6,minmax(0,1fr));gap:10px}
.row a{display:block}
.row img{width:100%;height:auto;border-radius:14px;display:block;box-shadow:0 0 0 1px rgba(27,27,31,.08)}
footer{margin-top:56px;font-size:14px;color:#8A8A90}
'''
    h = ['<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">',
         '<title>Pixi: finale Screenshot-Sets</title><style>' + css + '</style></head><body><main>',
         '<h1>Pixi: die drei finalen Screenshot-Sets</h1>',
         '<p>Drei Konzepte, je sechs Bilder, auf Englisch und Deutsch. In jedem Handy steckt eine echte Aufnahme aus der App. '
         'Alle Dateien sind 1290 x 2796 Pixel groß. Ein Klick öffnet das Bild in voller Größe.</p>',
         '<p>Die Geschichte ist in allen drei Sets dieselbe:</p><ol>' + ''.join(f'<li>{s}</li>' for s in story) + '</ol>']
    for c in ('02', '04', '08'):
        h.append(f'<section><h2><span>{c}</span>{names[c][0]}</h2><p>{names[c][1]}</p>')
        for lang, label in (('en-US', 'Englisch'), ('de-DE', 'Deutsch')):
            h.append(f'<h3>{label} ({lang})</h3><div class="row">')
            for i in range(1, 7):
                p = f'final/{c}/{lang}/{i:02d}.png'
                h.append(f'<a href="{p}"><img src="{p}" alt="Konzept {c}, {label}, Bild {i}: {story[i - 1]}" loading="lazy"></a>')
            h.append('</div>')
        h.append('</section>')
    h.append('<footer>Neu erzeugen: <code>python3 final.py</code> in tool/shot_concepts. Die Texte beider Sprachen stehen oben in der Tabelle T.</footer>')
    h.append('</main></body></html>')
    open(f'{HERE}/final.html', 'w', encoding='utf-8').write('\n'.join(h))


CONCEPTS = {'02': c02, '04': c04, '08': c08}

if __name__ == '__main__':
    args = sys.argv[1:]
    todo = [a for a in args if a in CONCEPTS] or sorted(CONCEPTS)
    langs = [a for a in args if a in LANGS] or list(LANGS)
    for lang in langs:
        set_lang(lang)
        for c in todo:
            CONCEPTS[c]()
            print('done', c, lang, flush=True)
    write_html()
