"""App icon drafts that match screenshot concepts 02, 04 and 08.

    python3 icons.py      -> icons/icon_<id>.png (1024 x 1024, square, no transparency) and icons.html
"""
import math, random
from PIL import ImageFilter
from common import *
from screens import MOOD
from render import WC
from concepts2 import NEON, LIME, CREAM

S = 1024


def stars(cv, seed, n=90):
    rnd = random.Random(seed)
    for _ in range(n):
        cv.circle(rnd.uniform(0, S), rnd.uniform(0, S), rnd.choice([1.6, 2.2, 2.8, 3.4]), fill=(255, 255, 255, rnd.randint(70, 220)))


def spark(cv, x, y, s, c):
    cv.poly([(x, y - s), (x + s * 0.22, y - s * 0.22), (x + s, y), (x + s * 0.22, y + s * 0.22), (x, y + s),
             (x - s * 0.22, y + s * 0.22), (x - s, y), (x - s * 0.22, y - s * 0.22)], fill=c)


# ---- 02  sunflower yellow, lilac pixels ------------------------------------------------

def i02a():
    """Cat in front of tumbling lilac pixels."""
    cv = Cv(S, S, hx('FFCB47'))
    sun = Cv(S, S, None)
    sun.circle(560, 600, 430, fill=with_a(hx('FFE08A'), 0.95))
    cv.comp(sun, blur=60)
    L = MOOD['levels']
    for x, y, s, deg, li in [(700, 230, 190, 14, 3), (880, 420, 130, -18, 4), (610, 440, 110, 26, 2), (860, 640, 170, 10, 0),
                             (690, 700, 120, -22, 4), (900, 850, 120, 20, 3), (540, 210, 80, -14, 4), (930, 230, 90, 30, 2)]:
        rot_square(cv, x, y, s, deg, L[li])
    cv.paste(cat('stretch'), 400, 960, h=700, anchor='mb')
    return cv


def i02b():
    """A block of year pixels, the cat sits in front of it."""
    cv = Cv(S, S, hx('FFCB47'))
    L = MOOD['levels']
    rnd = random.Random(5)
    n, cell, gap = 4, 178, 26
    x0 = (S - (n * cell + (n - 1) * gap)) / 2
    y0 = 96
    pick = [3, 4, 2, 3, 0, 3, 4, 2, 3, 2, 3, 4, 4, 1, 3, 0]
    for r in range(n):
        for c in range(n):
            x, y = x0 + c * (cell + gap), y0 + r * (cell + gap)
            cv.rect(x, y, x + cell, y + cell, fill=L[pick[r * n + c]], r=44)
    cv.paste(cat('stretch'), 560, 990, h=640, anchor='mb')
    return cv


# ---- 04  ink and watercolour -------------------------------------------------------------

def i04a():
    """Ink cat with paint in its fur, among watercolour splotches."""
    cv = Cv(S, S, hx('FCFBF7'))
    splotch(cv, 300, 380, 300, WC['rose'], 1)
    splotch(cv, 740, 330, 280, WC['ochre'], 2)
    splotch(cv, 760, 760, 300, WC['indigo'], 3)
    splotch(cv, 270, 790, 250, WC['sage'], 4)
    splotch(cv, 520, 200, 150, WC['violet'], 5)
    splatter(cv, 300, 380, 320, WC['rose'], 11, n=8, rmax=16)
    splatter(cv, 760, 760, 330, WC['indigo'], 13, n=8, rmax=16)
    cv.img = cv.img.filter(ImageFilter.GaussianBlur(7))      # the wash is coarse at icon size, soften it
    pc = painted_cat('stretch', [(0.33, 0.62, 0.075, WC['ochre'], 3), (0.52, 0.82, 0.05, WC['rose'], 5),
                                 (0.12, 0.74, 0.04, WC['coral'], 8), (0.6, 0.45, 0.035, hx('9FD0AE'), 9)])
    cv.paste(pc, 510, 950, h=720, anchor='mb')
    paper_grain(cv)
    return cv


def i04b():
    """The year as a ring of paint dabs around the cat."""
    cv = Cv(S, S, hx('FCFBF7'))
    cols = [WC['rose'], WC['coral'], WC['ochre'], WC['sage'], WC['teal'], WC['indigo'], WC['violet']]
    rnd = random.Random(4)
    n = 12
    for i in range(n):
        a = i / n * 2 * math.pi - math.pi / 2
        splotch(cv, 512 + 372 * math.cos(a), 512 + 372 * math.sin(a), 104 * rnd.uniform(0.92, 1.08), cols[(i * 3) % len(cols)], 20 + i,
                rough=0.13, layers=3, strength=0.42, edge=False)
    cv.img = cv.img.filter(ImageFilter.GaussianBlur(5))
    cv.paste(cat('stretch'), 500, 742, h=440, anchor='mb')
    paper_grain(cv)
    return cv


# ---- 08  night sky, neon wheel ------------------------------------------------------------

def night():
    cv = Cv(S, S, hx('120D3B'))
    cv.img.paste(vgrad(cv.img.size, hx('120D3B'), hx('2B1A6E')))
    return cv


def i08a():
    """The neon year wheel as a glowing moon, cat in the middle."""
    cv = night()
    stars(cv, 3, 60)
    g = Cv(S, S, None)
    g.circle(512, 512, 430, fill=hx('8A6BFF') + (200,))
    cv.comp(g, blur=60)
    size = 1130
    cv.circle(512, 512, size * 0.405, fill=hx('1D1352'))
    draw_wheel(cv, 512, 512, size, lambda m, d, doy: NEON[MOOD_DATA[doy]], gap=hx('1D1352'), gap_w=5, band=None, r_in=0.205)
    cv.circle(512, 512, size * 0.205 - 4, fill=CREAM)
    cv.paste(cat('stretch'), 504, 512 + 178, h=350, anchor='mb')
    return cv


def i08b():
    """Cat in a cream moon, a string of neon days arching over it."""
    cv = night()
    stars(cv, 9, 80)
    g = Cv(S, S, None)
    g.circle(512, 580, 360, fill=with_a(CREAM, 0.55))
    cv.comp(g, blur=80)
    cv.circle(512, 580, 300, fill=CREAM)
    cv.paste(cat('stretch'), 500, 800, h=430, anchor='mb')
    seq = [4, 4, 3, 2, 3, 4, 1, 3, 3, 4, 2]
    n = len(seq)
    for i, v in enumerate(seq):
        a = math.radians(-165 + i * (150 / (n - 1)))
        cv.circle(512 + 420 * math.cos(a), 600 + 420 * math.sin(a), 30, fill=NEON[v])
    spark(cv, 150, 820, 22, LIME); spark(cv, 880, 760, 16, (255, 255, 255)); spark(cv, 820, 930, 20, hx('FF9BD0'))
    return cv


ICONS = [('02a', 'Gelb, Pixel purzeln', i02a), ('02b', 'Gelb, Pixelblock', i02b),
         ('04a', 'Farbkleckse', i04a), ('04b', 'Jahr aus Farbtupfern', i04b),
         ('08a', 'Neon-Jahresrad', i08a), ('08b', 'Katze im Mond', i08b)]

if __name__ == '__main__':
    for key, _, fn in ICONS:
        fn().out().convert('RGB').save(f'{HERE}/icons/icon_{key}.png')
    rows = ''
    role = {'02': 'Standardseite im Store', '04': 'Testvariante', '08': 'Testvariante'}
    for c, title in (('02', 'Ein Handy, zwei Bilder'), ('04', 'Tusche und Farbkleckse'), ('08', 'Mondjahr')):
        sets = ''
        for lang, lab in (('en-US', 'Englisch'), ('de-DE', 'Deutsch')):
            imgs = ''.join(f'<a href="final/{c}/{lang}/0{k}.png"><img src="final/{c}/{lang}/0{k}.png" alt=""></a>' for k in range(1, 7))
            sets += f'<div class="lang">{lab}</div><div class="shots">{imgs}</div>'
        others = ''.join(f'<img class="sm" src="icons/icon_{key}.png" alt="" title="{label}">' for key, label, _ in ICONS if key.startswith(c) and not key.endswith('a'))
        rows += f'''<section><div class="head"><img class="big" src="icons/icon_{c}a.png" alt=""><div><h2>{c} {title}</h2><p class="role">{role[c]}. Icon {c}a.</p><p class="alt">Nicht gewählt: {others}</p></div></div>{sets}</section>'''
    html = f'''<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Pixi: Icons und Screenshots</title>
<style>
body{{margin:0;background:#FAF9F6;color:#1B1B1F;font:16px/1.45 -apple-system,"Helvetica Neue",Arial,sans-serif}}
main{{max-width:1120px;margin:0 auto;padding:28px 20px 60px}} h1{{font-size:26px;margin:0 0 6px}} p.lead{{color:#5A5A62;margin:0 0 22px;max-width:72ch}}
section{{padding:24px 0;border-top:1px solid #ECEBE7}} h2{{font-size:20px;margin:0 0 4px}}
.head{{display:flex;gap:20px;align-items:center;margin-bottom:14px}} .role{{margin:0;color:#5A5A62}} .alt{{margin:8px 0 0;color:#8A8A90;font-size:13px;display:flex;gap:8px;align-items:center}}
img.big{{width:120px;height:120px;border-radius:22.4%;box-shadow:0 6px 18px rgba(30,20,60,.16)}} img.sm{{width:36px;height:36px;border-radius:22.4%}}
.lang{{font-size:13px;color:#8A8A90;margin:12px 0 6px}}
.shots{{display:grid;grid-template-columns:repeat(6,1fr);gap:8px}} .shots img{{width:100%;border-radius:14px;display:block}}
</style></head><body><main><h1>Icons und fertige Screenshots zu den Konzepten 02, 04 und 08</h1>
<p class="lead">Je Konzept das gewählte Icon und die sechs Screenshots in Englisch und Deutsch, mit echten App-Aufnahmen. Ein Klick öffnet ein Bild in voller Größe (1290 x 2796).</p>{rows}</main></body></html>'''
    open(f'{HERE}/icons.html', 'w').write(html)
    print('ok')
