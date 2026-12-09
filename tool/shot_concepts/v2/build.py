#!/usr/bin/env python3
"""Pixi 2.0 App Store screenshot concepts, round 2 (habit tracker, no cat).

Ten concepts, three frames each, 1284 x 2778. Every frame is an HTML page that is
rendered with headless Chrome. The app screens are read by path from build/shots
(rendered by the picture tests), the widgets are cut from the simulator screenshot
tool/habitkit/sim/widgets_home.png. Nothing is copied, so a re-run picks up new pictures.

    python3 build.py            all concepts + overview sheets
    python3 build.py 3 7        only concepts 3 and 7 (+ overview)

Output: c01_1.png ... c10_3.png, overview.png, overview_a.png, overview_b.png
"""
import os
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from urllib.parse import quote, unquote

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
SHOTS = os.path.join(ROOT, 'build', 'shots')
FONTS = os.path.join(ROOT, 'assets', 'fonts')
CHROME = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
HTML_DIR = os.path.join(HERE, 'html')
W, H = 1284, 2778


def url(p):
    return 'file://' + quote(p)


def shot(name):
    return url(os.path.join(SHOTS, name + '.png'))


SIM = url(os.path.join(ROOT, 'tool', 'habitkit', 'sim', 'widgets_home.png'))
ICON = url(os.path.join(ROOT, 'assets', 'icon', 'icon.png'))

# ---------------------------------------------------------------- colours
INK = '#26221E'
MUTED = '#857A6E'
CREAM = '#FAF6F0'      # app background
PAGE = '#F3ECE1'       # page background of the cream concepts
ORANGE = '#E9A13B'
TEAL = '#2A9D94'
PLUM = '#8E5A7E'
CORAL = '#E56B52'
GREEN = '#7FA36B'
PINK = '#D7739A'
YELLOW = '#FFC945'
YEL_BG = 'radial-gradient(ellipse 85% 60% at 42% 58%, #FFE391 0%, #FFD463 45%, #FFC945 100%)'

# ---------------------------------------------------------------- crops (780 px wide app pictures)
def white_cards(name):
    """Bounding boxes of the white cards in an app picture, sorted top to bottom, left to right.
    Found from the picture itself, so the crops follow when the layout of a screen moves."""
    im = Image.open(os.path.join(SHOTS, name + '.png')).convert('RGB')
    th = [ch.point(lambda v: 255 if v >= 253 else 0) for ch in im.split()]
    mask = ImageChops.darker(ImageChops.darker(th[0], th[1]), th[2])
    k = 4
    small = mask.resize((im.width // k, im.height // k), Image.BOX).point(lambda v: 255 if v >= 128 else 0)
    px, out = small.load(), []
    for y in range(small.height):
        for x in range(small.width):
            if px[x, y] != 255:
                continue
            ImageDraw.floodfill(small, (x, y), 100)
            bb = small.point(lambda v: 255 if v == 100 else 0).getbbox()
            small = small.point(lambda v: 0 if v == 100 else v)
            px = small.load()
            if bb[2] - bb[0] < 40 or bb[3] - bb[1] < 20:
                continue
            x0, y0 = max(0, bb[0] * k - 6), max(0, bb[1] * k - 6)
            fb = mask.crop((x0, y0, min(im.width, bb[2] * k + 6), min(im.height, bb[3] * k + 6))).getbbox()
            out.append((x0 + fb[0], y0 + fb[1], x0 + fb[2], y0 + fb[3]))
    return sorted(out, key=lambda b: (round(b[1] / 30), b[0]))


def pick(name, fallback, test):
    """The detected cards that pass the test, or the measured fallback boxes if the count does not match."""
    try:
        got = [b for b in white_cards(name) if test(b[2] - b[0], b[3] - b[1], b)]
    except Exception as e:      # picture missing or unreadable: keep the measured boxes
        print('  crop detection failed for', name, e)
        return fallback
    if len(got) != len(fallback):
        print(f'  {name}: found {len(got)} cards, expected {len(fallback)}; using measured boxes')
        return fallback
    return got


wide = lambda w, h, b: w > 600 and h > 120
stat = lambda w, h, b: 180 < w < 300 and 100 < h < 200 and b[1] > 600

# measured boxes (fallback), replaced by detection where the picture has white cards
HOME_CARDS = pick('home', [(32, 358 + 268 * i, 748, 606 + 268 * i) for i in range(5)], wide)   # walk, read, yoga, journal, meditate
HABIT_RING = (76, 220, 704, 848)        # habit.png, with "23 days"
HABIT_STATS = pick('habit', [(32, 874, 257, 1010), (278, 874, 502, 1010), (523, 874, 748, 1010)], stat)
HABIT_CAL = pick('habit', [(32, 1037, 748, 1553)], wide)[0]
CIRCLE_RING = (76, 292, 704, 920)       # circle.png, with "23"
CIRCLE_TILE = pick('circle', [(263, 989, 518, 1243)], lambda w, h, b: 200 < w < 320 and abs(w - h) < 12 and b[1] > 930)[0]
OV_RING = (181, 213, 599, 631)
OV_STATS = pick('overview', [(32, 654, 257, 790), (278, 654, 502, 790), (523, 654, 748, 790)], stat)
OV_WEEK, OV_BARS = pick('overview', [(32, 817, 748, 1057), (32, 1087, 748, 1449)], wide)
OB_RING = (68, 368, 712, 1012)          # flow_ob1_welcome*_en.png
EMPTY_RING = (204, 541, 576, 913)       # home_empty.png
TICK_CARDS = {n: pick(n, [(23, 549, 757, 803)], wide)[0]
              for n in ('flow_ob5_tick_en', 'flow_ob5_tick_pop_en', 'flow_ob5_tick_done_en')}
TICK_CARD = TICK_CARDS['flow_ob5_tick_en']
SHARE_CARD = (45, 372, 735, 1064)
# simulator screenshot, 1206 px wide
SIM_MED = (90, 274, 1116, 758)
SIM_SMALL = (88, 878, 566, 1358)

SH_CARD = '0 30px 70px -22px rgba(88,58,20,.34), 0 3px 8px rgba(88,58,20,.08)'
SH_SOFT = '0 18px 44px -16px rgba(88,58,20,.26), 0 2px 5px rgba(88,58,20,.06)'
SH_PHONE = '0 70px 120px -40px rgba(60,38,10,.50), 0 10px 24px rgba(60,38,10,.12)'

CSS = f'''
@font-face{{font-family:Manrope;src:url({url(os.path.join(FONTS, 'Manrope-Variable.ttf'))});font-weight:200 800}}
@font-face{{font-family:Fraunces;src:url({url(os.path.join(FONTS, 'Fraunces-Variable.ttf'))});font-weight:100 900}}
*{{box-sizing:border-box;margin:0;padding:0}}
html,body{{height:{H}px;overflow:hidden}}
body{{font-family:Manrope,sans-serif;color:{INK};-webkit-font-smoothing:antialiased;position:relative}}
.abs{{position:absolute}}
.title{{position:absolute;display:flex;flex-direction:column}}
.hl{{display:inline-block;white-space:nowrap;align-self:flex-start}}
.title.c{{align-items:center;text-align:center}} .title.c .hl{{align-self:center}}
.title.r{{align-items:flex-end;text-align:right}} .title.r .hl{{align-self:flex-end}}
.sub{{font-weight:600;line-height:1.3;letter-spacing:-.012em;text-wrap:balance}}
.phone{{width:820px;height:1728px;border-radius:120px;padding:20px;transform-origin:0 0;position:relative}}
.scr{{width:780px;height:1688px;border-radius:100px;overflow:hidden;position:relative;background-size:780px 1688px;background-color:{CREAM}}}
.isl{{position:absolute;left:267px;top:26px;width:246px;height:70px;border-radius:35px;background:#0b0b0c}}
.sbt{{position:absolute;left:0;top:32px;width:267px;text-align:center;font:700 33px Manrope;letter-spacing:-.01em;padding-left:22px}}
.sbi{{position:absolute;right:0;top:40px;width:267px;display:flex;justify-content:center;padding-right:22px}}
.lab{{position:absolute;font:600 24px Manrope;text-align:center;letter-spacing:-.005em}}
.ph-ic{{position:absolute;border-radius:28px}}
'''

FIT_JS = '''
document.fonts.ready.then(()=>{document.querySelectorAll('.hl').forEach(e=>{const max=+e.dataset.fit;let fs=parseFloat(getComputedStyle(e).fontSize);
while(e.offsetWidth>max&&fs>30){fs-=2;e.style.fontSize=fs+'px';}});
document.querySelectorAll('.dot').forEach(e=>{const [x,y,d]=e.dataset.box.split(',').map(Number),k=e.offsetWidth/d;
e.style.backgroundSize=(780*k)+'px auto';e.style.backgroundPosition=(-x*k)+'px '+(-y*k)+'px';});});
'''


def page(body, bg, width=W):
    return (f'<!doctype html><html><head><meta charset="utf-8"><style>{CSS}html,body{{width:{width}px}}'
            f'body{{background:{bg}}}</style></head><body>{body}<script>{FIT_JS}</script></body></html>')


# ---------------------------------------------------------------- building blocks
def title(lines, sub=None, x=96, y=150, w=1092, size=150, color=INK, subcolor=MUTED, font='Manrope', weight=800,
          align='l', subsize=54, ls='-.038em', lh=1.04, gap=34, subw=None, bottom=None, subweight=600):
    """Headline (max two lines, shrinks until it fits w) with an optional sub line below."""
    cls = {'l': '', 'c': ' c', 'r': ' r'}[align]
    pos = f'bottom:{H - bottom}px' if bottom is not None else f'top:{y}px'
    fam = 'Fraunces,serif' if font == 'Fraunces' else 'Manrope,sans-serif'
    h = (f'<div class="hl" data-fit="{w}" style="font:{weight} {size}px/{lh} {fam};letter-spacing:{ls};color:{color}">'
         + '<br>'.join(lines) + '</div>')
    s = ''
    if sub:
        s = (f'<div class="sub" style="font-size:{subsize}px;color:{subcolor};margin-top:{gap}px;max-width:{subw or w}px;'
             f'font-weight:{subweight}">{sub}</div>')
    return f'<div class="title{cls}" style="left:{x}px;{pos};width:{w}px">{h}{s}</div>'


def crop(src, box, x, y, w=None, r=0, rot=0, shadow='none', srcw=780, circle=False, style='', inner=''):
    """A piece cut from a real picture, scaled to width w. r is the corner radius in source pixels."""
    bx0, by0, bx1, by1 = box
    bw, bh = bx1 - bx0, by1 - by0
    s = (w / bw) if w else 1
    rad = '50%' if circle else f'{r * s:.1f}px'
    if s > 1.5:
        # Strong enlargement: scale the piece up front with Lanczos and sharpen a little, that stays crisper
        # than the browser's own scaling. For the final set the picture tests should render these larger.
        path = unquote(src[len('file://'):])
        full = Image.open(path)
        f = srcw / full.width
        cache = os.path.join(HTML_DIR, 'cache')
        os.makedirs(cache, exist_ok=True)
        cp = os.path.join(cache, f'{os.path.basename(path)[:-4]}_{bx0}_{by0}_{bx1}_{by1}_{round(bw * s)}.png')
        if not os.path.exists(cp) or os.path.getmtime(cp) < os.path.getmtime(path):
            piece = full.convert('RGB').crop(tuple(round(v / f) for v in box))
            piece = piece.resize((round(bw * s), round(bh * s)), Image.LANCZOS)
            piece.filter(ImageFilter.UnsharpMask(radius=max(1.2, s * 0.9), percent=70, threshold=2)).save(cp)
        return (f'<div class="abs" style="left:{x:.1f}px;top:{y:.1f}px;width:{bw * s:.1f}px;height:{bh * s:.1f}px;'
                f'background:url({url(cp)}) 0 0 / 100% 100% no-repeat;'
                f'border-radius:{rad};box-shadow:{shadow};transform:rotate({rot}deg);{style}">{inner}</div>')
    return (f'<div class="abs" style="left:{x:.1f}px;top:{y:.1f}px;width:{bw * s:.1f}px;height:{bh * s:.1f}px;'
            f'background:url({src}) {-bx0 * s:.1f}px {-by0 * s:.1f}px / {srcw * s:.1f}px auto no-repeat;'
            f'border-radius:{rad};box-shadow:{shadow};transform:rotate({rot}deg);{style}">{inner}</div>')


def ccrop(src, box, cx, cy, d, **kw):
    """Round crop with centre and diameter."""
    return crop(src, box, cx - d / 2, cy - d / 2, w=d, circle=True, **kw)


STATUS_SVG = ('<svg width="150" height="34" viewBox="0 0 150 34" fill="{c}"><rect x="0" y="20" width="7" height="12" rx="2"/>'
              '<rect x="11" y="15" width="7" height="17" rx="2"/><rect x="22" y="9" width="7" height="23" rx="2"/>'
              '<rect x="33" y="3" width="7" height="29" rx="2"/>'
              '<path d="M68 12.5c-6 0-11.300 2.300-15.300 6.100l3.700 3.900c3-2.900 7.100-4.600 11.600-4.600s8.600 1.700 11.600 4.600l3.700-3.900c-4-3.800-9.300-6.100-15.300-6.100z'
              'm0 9.500c-3.300 0-6.300 1.300-8.500 3.400l8.500 8.600 8.500-8.600c-2.200-2.100-5.200-3.400-8.500-3.400z" transform="translate(0,-4)"/>'
              '<rect x="96" y="5" width="46" height="25" rx="8" fill="none" stroke="{c}" stroke-opacity=".45" stroke-width="2.500"/>'
              '<rect x="99.500" y="8.500" width="39" height="18" rx="5"/><rect x="144.500" y="13" width="4" height="9" rx="2" fill-opacity=".5"/></svg>')


def status(color=INK):
    return (f'<div class="sbt" style="color:{color}">9:41</div><div class="isl"></div>'
            f'<div class="sbi">{STATUS_SVG.format(c=color)}</div>')


def phone(x, y, w, screen=None, html='', rot=0, bezel='#1B1917', rim='rgba(255,255,255,.16)', shadow=SH_PHONE,
          sb=INK, style=''):
    """iPhone mockup. screen = name in build/shots, or html = own content (780 x 1688). The picture is only
    scaled and rotated, never distorted."""
    s = w / 820
    bg = f'background-image:url({shot(screen)})' if screen else ''
    return (f'<div class="abs" style="left:{x}px;top:{y}px;width:{w}px;height:{1728 * s:.1f}px;transform:rotate({rot}deg);{style}">'
            f'<div class="phone" style="transform:scale({s:.5f});background:{bezel};box-shadow:{shadow},inset 0 0 0 3px {rim}">'
            f'<div class="scr" style="{bg}">{html}{status(sb)}</div></div></div>')


def scr_xy(px, py, pw, nx, ny):
    """Frame position of the native screen point (nx, ny) of an unrotated phone at (px, py) with width pw."""
    s = pw / 820
    return px + (20 + nx) * s, py + (20 + ny) * s


TILE_SHAPES = ['12,16 86,4 96,80 24,96', '4,24 60,4 96,42 78,96 16,84', '18,4 96,18 84,96 4,70',
               '6,8 88,12 96,88 32,96 4,58', '10,30 70,6 94,60 40,94']


def tile(x, y, size, color, rot=0, shape=0, opacity=1):
    """A single mosaic tile as decoration."""
    return (f'<svg class="abs" style="left:{x}px;top:{y}px;transform:rotate({rot}deg);opacity:{opacity}" width="{size}" height="{size}" '
            f'viewBox="-8 -8 116 116"><polygon points="{TILE_SHAPES[shape % len(TILE_SHAPES)]}" fill="{color}" stroke="{color}" '
            f'stroke-width="14" stroke-linejoin="round"/></svg>')


def ripple(cx, cy, r, color='rgba(38,34,30,.5)', n=3, step=None, wdt=6):
    """Tap rings around a point."""
    step = step or r * 0.32
    out = ''
    for i in range(n):
        rr = r + i * step
        out += (f'<div class="abs" style="left:{cx - rr}px;top:{cy - rr}px;width:{2 * rr}px;height:{2 * rr}px;border-radius:50%;'
                f'border:{wdt}px solid {color};opacity:{1 - i * 0.3:.2f}"></div>')
    return out


def pill(x, y, text, bg=INK, fg='#fff', size=40, pad='18px 34px', rot=0, shadow='none', weight=700):
    return (f'<div class="abs" style="left:{x}px;top:{y}px;background:{bg};color:{fg};font:{weight} {size}px Manrope;'
            f'padding:{pad};border-radius:999px;white-space:nowrap;transform:rotate({rot}deg);box-shadow:{shadow};'
            f'letter-spacing:-.01em">{text}</div>')


K = 780 / 1206


def simbox(b):
    return tuple(round(v * K) for v in b)


def homescreen(wall, label='#fff', ph='rgba(255,255,255,.34)', dock='rgba(255,255,255,.26)', dock_y=1440, shadow=True,
               rows=4):
    """A neutral home screen (780 x 1688) with the two real Pixi widgets, the Pixi icon and blank placeholder icons
    in the iOS grid. No other apps."""
    sh = '0 14px 34px -14px rgba(40,25,10,.35)' if shadow else 'none'
    o = [f'<div class="abs" style="inset:0;background:{wall}"></div>']
    m, sm = simbox(SIM_MED), simbox(SIM_SMALL)
    o.append(crop(SIM, m, m[0], m[1], r=52, shadow=sh))
    o.append(f'<div class="lab" style="left:{m[0]}px;top:{m[3] + 9}px;width:{m[2] - m[0]}px;color:{label}">Pixi</div>')
    o.append(crop(SIM, sm, sm[0], sm[1], r=52, shadow=sh))
    o.append(f'<div class="lab" style="left:{sm[0]}px;top:{sm[3] + 9}px;width:{sm[2] - sm[0]}px;color:{label}">Pixi</div>')
    xs, ys = [59, 236, 412, 588], [556, 746, 938, 1129]

    def icon(x, y, real=False):
        if real:
            return (f'<div class="ph-ic" style="left:{x}px;top:{y}px;width:122px;height:122px;background:url({ICON}) center/cover;'
                    f'box-shadow:{sh}"></div><div class="lab" style="left:{x - 20}px;top:{y + 131}px;width:162px;color:{label}">Pixi</div>')
        return (f'<div class="ph-ic" style="left:{x}px;top:{y}px;width:122px;height:122px;background:{ph}"></div>'
                f'<div class="abs" style="left:{x + 26}px;top:{y + 140}px;width:70px;height:12px;border-radius:6px;background:{ph}"></div>')
    for r in range(rows):
        for c in range(4):
            if r < 2 and c < 2:
                continue
            if r == 3:
                if c == 0:
                    o.append(icon(xs[c], ys[r], real=True))
                continue
            o.append(icon(xs[c], ys[r]))
    if dock_y is not None:
        o.append(f'<div class="abs" style="left:34px;top:{dock_y}px;width:712px;height:190px;border-radius:62px;background:{dock}"></div>')
        for c in range(4):
            o.append(f'<div class="ph-ic" style="left:{xs[c] + 5}px;top:{dock_y + 34}px;width:122px;height:122px;background:{ph}"></div>')
    return ''.join(o)


def box(x, y, w, h, bg, r=0, style='', inner=''):
    return (f'<div class="abs" style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;background:{bg};border-radius:{r}px;{style}">'
            f'{inner}</div>')


def text(x, y, s, size=40, color=INK, weight=600, w=None, align='left', font='Manrope', style='', lh=1.25):
    fam = 'Fraunces,serif' if font == 'Fraunces' else 'Manrope,sans-serif'
    ww = f'width:{w}px;' if w else 'white-space:nowrap;'
    return (f'<div class="abs" style="left:{x}px;top:{y}px;{ww}font:{weight} {size}px/{lh} {fam};color:{color};text-align:{align};'
            f'letter-spacing:-.012em;{style}">{s}</div>')


def acc(s, color):
    return f'<span style="color:{color}">{s}</span>'


# ================================================================ concepts
# Each concept returns three (html, background) pairs, or one wide page for a panorama.

def tick(n, x, y, w, **kw):
    """The habit card from the onboarding tick pictures (open, pop, done)."""
    name = {'open': 'flow_ob5_tick_en', 'pop': 'flow_ob5_tick_pop_en', 'done': 'flow_ob5_tick_done_en'}[n]
    return crop(shot(name), TICK_CARDS[name], x, y, w=w, r=44, **kw)


def c01():
    """Klar und luftig: cream, bold Manrope on top, straight phones as in the design previews."""
    ring = ('<div class="abs" style="left:-220px;top:1050px;width:1724px;height:1724px;border-radius:50%;'
            'background:radial-gradient(circle,#FBF7F1 0%,#FBF7F1 60%,rgba(251,247,241,0) 61%)"></div>')
    px, py, pw = 137, 800, 1010
    o = '#DC8E1E'
    f1 = ring + title(['Track habits.', acc('See your year.', o)],
                      'A habit tracker with one circle per habit and one tile per day.', size=160)
    f1 += phone(520, 800, 790, 'habit') + phone(-30, 960, 790, 'home')
    f2 = ring + title(['One tap.', acc('One more tile.', o)],
                      'Tick today off and watch your year circle fill.', size=160) + phone(px, py, pw, 'habit')
    f2 += tick('pop', 72, 2270, 1140, rot=-2.5, shadow=SH_CARD)
    wall = 'linear-gradient(165deg,#F3CDB0 0%,#EDB3A6 55%,#E29AAE 100%)'
    f3 = ring + title(['Tick it off', acc('from a widget.', o)],
                      'Home screen widgets for your daily habits and streaks.', size=160)
    f3 += phone(52, 800, 1180, html=homescreen(wall), sb='#fff')
    return [(f, PAGE) for f in (f1, f2, f3)]


def c02():
    """Schwebende Karten: no phone, real cards float on cream."""
    bg = '#F6F0E7'
    home = shot('home')
    f1 = title(['Every habit gets', 'its own colour.'], 'Walk, read, meditate. One calm list for all your habits.')
    lay = [(60, -3), (176, 2), (84, -1.5), (186, 2.5), (104, -2)]
    for i, (x, rot) in enumerate(lay):
        f1 += crop(home, HOME_CARDS[i], x, 800 + i * 392, w=1040, r=40, rot=rot, shadow=SH_CARD)

    f2 = title(['Tap the circle.', 'Day done.'], 'One tap a day keeps your streak going.')
    f2 += ccrop(shot('circle'), CIRCLE_RING, 642, 2640, 1500, shadow=SH_CARD)
    f2 += tick('open', 60, 810, 900, rot=-4, shadow=SH_SOFT)
    f2 += ripple(826, 944, 84, n=2, step=34)        # tap rings on the open circle of the first card
    f2 += tick('pop', 96, 1240, 1130, rot=3, shadow=SH_CARD)
    f2 += pill(700, 1085, 'tap', rot=-4, size=46) + pill(835, 1690, 'done', bg=ORANGE, rot=3, size=46)

    ov = shot('overview')
    f3 = title(['Honest stats.', 'No guilt.'], 'Best streak, perfect days and your strongest weekday.')
    f3 += ccrop(ov, OV_RING, 1010, 2640, 860, shadow=SH_CARD)
    for i, (x, y, rot) in enumerate([(70, 790, -3), (462, 830, 2), (850, 780, -2)]):
        f3 += crop(ov, OV_STATS[i], x, y, w=366, r=36, rot=rot, shadow=SH_SOFT)
    f3 += crop(ov, OV_WEEK, 120, 1130, w=1080, r=40, rot=1.5, shadow=SH_CARD)
    f3 += crop(ov, OV_BARS, 70, 1600, w=1080, r=40, rot=-2, shadow=SH_CARD)
    return [(f, bg) for f in (f1, f2, f3)]


def c03():
    """Riesenkreis: one giant year circle runs through all three frames (panorama)."""
    d, cx, cy = 2360, 1926, 1930
    o = ccrop(shot('circle'), CIRCLE_RING, cx, cy, d, shadow='0 60px 140px -40px rgba(88,58,20,.40)')
    # frame 1
    o += title(['365 days.', 'One circle.'], 'The habit tracker for your whole year.', size=170)
    o += crop(shot('home'), HOME_CARDS[0], 56, 1850, w=840, r=40, rot=-3, shadow=SH_CARD)
    o += crop(shot('home'), HOME_CARDS[1], 110, 2210, w=840, r=40, rot=2, shadow=SH_CARD)
    # frame 2
    o += title(['Every tick', 'fills a tile.'], 'Tap today and the year takes shape.', x=W + 96, size=170)
    o += pill(W + 642 - 330, 2500, 'Your streak sits in the middle', bg='#fff', fg=INK, shadow=SH_CARD, size=44, pad='24px 40px')
    # frame 3
    o += title(['Widgets keep', 'it in sight.'], 'Tick habits off right from your home screen.', x=2 * W + 96, size=170)
    o += crop(SIM, SIM_MED, 2 * W + 330, 1560, w=900, r=76, rot=3, shadow=SH_CARD, srcw=1206)
    o += crop(SIM, SIM_SMALL, 2 * W + 720, 2100, w=470, r=76, rot=-4, shadow=SH_CARD, srcw=1206)
    return ('pano', o, PAGE)


def c04():
    """Leeres Jahr, volles Jahr: before and after in one split circle."""
    bg = '#F6F0E7'
    d, cx, cy = 1100, 642, 1330
    f1 = title(['Empty today.', acc('Full by December.', PINK)], 'Start a habit and watch 365 tiles fill with colour.')
    f1 += ccrop(shot('home_empty'), EMPTY_RING, cx, cy, d, style='clip-path:inset(0 50% 0 0);filter:brightness(.723) contrast(2.35)')
    f1 += ccrop(shot('flow_ob1_welcome_full_en'), OB_RING, cx, cy, d, style='clip-path:inset(0 0 0 50%)')
    f1 += box(cx - 4, cy - d / 2 - 50, 8, d + 100, INK, 4)
    f1 += box(cx - 120, cy - 120, 240, 240, '#fff', 120, style=f'box-shadow:{SH_SOFT};border:8px solid {INK}',
              inner=f'<svg width="224" height="224" viewBox="0 0 224 224" fill="none" stroke="{INK}" stroke-width="12" '
                    'stroke-linecap="round" stroke-linejoin="round"><path d="M88 82l-30 30 30 30M136 82l30 30-30 30"/></svg>')
    f1 += text(cx - d / 2, cy + d / 2 + 70, 'Day 1', 52, MUTED, 700, w=d / 2 - 40, align='center')
    f1 += text(cx + 40, cy + d / 2 + 70, 'Day 365', 52, PINK, 800, w=d / 2 - 40, align='center')
    f1 += phone(212, 2190, 860, 'home')

    f2 = title(['Tap once.', 'That is it.'], 'No timers, no forms. Just one tap a day.')
    steps = [('open', 'Today is still open.'), ('pop', 'Tap the circle.'), ('done', 'Done. Today has its tile.')]
    f2 += box(104, 960, 6, 1340, 'rgba(38,34,30,.16)', 3)
    for i, (n, cap) in enumerate(steps):
        y = 800 + i * 640
        f2 += box(62, y + 140, 90, 90, INK if i != 1 else ORANGE, 45,
                  inner=f'<div style="font:800 46px/90px Manrope;color:#fff;text-align:center">{i + 1}</div>')
        f2 += tick(n, 190, y, 1030, shadow=SH_CARD)
        f2 += text(196, y + 398, cap, 50, MUTED, 600)

    f3 = title(['A year you can', 'count on.'], 'Check marks, perfect days, best streak.')
    f3 += box(0, 1330, W, H - 1330, PINK, 0, style='border-radius:110px 110px 0 0')
    f3 += phone(142, 790, 1000, 'overview')
    return [(f, bg) for f in (f1, f2, f3)]


def c05():
    """Typo-Plakat: oversized type, small phone."""
    bg = CREAM

    def dot(n, em):
        """A habit circle from the home screen as the full stop of the headline."""
        b = HOME_CARDS[n]
        cxn, cyn, rn = b[2] - 112.5, (b[1] + b[3]) / 2, 99
        return (f'<span class="dot" data-box="{cxn - rn},{cyn - rn},{2 * rn}" style="display:inline-block;width:{em}em;height:{em}em;'
                f'border-radius:50%;margin-left:.05em;background-image:url({shot("home")});background-repeat:no-repeat"></span>')
    wm = ccrop(shot('home_empty'), EMPTY_RING, 642, 2000, 1700)
    big = dict(y=120, w=1100, ls='-.055em', lh=.98)
    f1 = wm + title(['Habits,', 'all year' + dot(0, .3)], 'The habit tracker with a year circle.', size=310, subsize=58, gap=50, **big)
    f1 += phone(292, 1010, 700, 'home')

    f2 = wm + title(['Tap.', 'Done' + dot(1, .3)], 'One tap ticks today off.', size=400, subsize=58, gap=50, **big)
    f2 += phone(292, 1170, 700, 'habit')

    f3 = wm + title(['Widgets,', 'too' + dot(4, .3)], 'Tick habits off from your home screen.', size=310, subsize=58, gap=50, **big)
    f3 += crop(SIM, SIM_MED, 120, 1180, w=1044, r=76, rot=-3, shadow=SH_CARD, srcw=1206)
    f3 += crop(SIM, SIM_SMALL, 560, 1760, w=560, r=76, rot=4, shadow=SH_CARD, srcw=1206)
    f3 += crop(shot('circle'), CIRCLE_TILE, 150, 1850, w=330, r=56, rot=-6, shadow=SH_CARD)
    return [(f, bg) for f in (f1, f2, f3)]


def ytitle(lines, sub, **kw):
    a = dict(font='Fraunces', weight=640, size=176, color='#1B1B1F', subcolor='#6E5400', ls='-.022em', lh=1.0, subsize=58,
             subweight=560, gap=30, y=170)
    a.update(kw)
    return title(lines, sub, **a)


def c06():
    """Gelb klassisch: the look of the live store set with the new app."""
    def tiles(spec):
        return ''.join(tile(*t) for t in spec)
    f1 = ytitle(['Your year', 'in habits.'], 'One circle per habit. One tile per day.')
    f1 += tiles([(110, 900, 130, PLUM, -14, 0), (360, 1120, 150, PINK, 10, 1), (96, 1400, 110, '#fff', 24, 2),
                 (420, 1500, 100, TEAL, -20, 3), (240, 1700, 130, CORAL, 8, 4), (70, 1960, 90, GREEN, -30, 1)])
    f1 += phone(560, 800, 1080, 'home', rot=8)
    f1 += crop(shot('circle'), CIRCLE_TILE, 110, 2240, w=380, r=56, rot=-9, shadow=SH_CARD)

    f2 = ytitle(['Tick today off', 'with one tap.'], 'Every day you show up colours a tile.')
    f2 += tiles([(20, 1000, 140, PLUM, -14, 0), (1130, 900, 130, PINK, 12, 1), (1150, 1500, 120, TEAL, -20, 3),
                 (10, 1720, 110, '#fff', 20, 2), (1120, 2180, 140, CORAL, 14, 4), (30, 2380, 120, GREEN, -24, 1)])
    f2 += phone(150, 790, 990, 'habit', rot=-5)

    wall = 'linear-gradient(170deg,#CFC6F2 0%,#A995E6 60%,#9A7FDD 100%)'
    f3 = ytitle(['Widgets for', 'your streak.'], 'Tick habits off from the home screen.')
    f3 += tiles([(30, 1050, 130, PINK, -14, 1), (1120, 960, 140, '#fff', 12, 0), (1140, 1640, 120, CORAL, -20, 3),
                 (10, 1800, 120, TEAL, 20, 2), (1110, 2300, 140, PLUM, 14, 4)])
    f3 += phone(150, 790, 990, html=homescreen(wall), rot=5, sb='#fff')
    return [(f, YEL_BG) for f in (f1, f2, f3)]


def c07():
    """Gelbe Sonne: the year circle as a rising sun, cards instead of phones."""
    bg = 'radial-gradient(circle 1500px at 50% 84%, #FFEBA8 0%, #FFD768 45%, #FFC945 100%)'
    t = dict(color='#1B1B1F', subcolor='#6E5400')
    f1 = title(['Small habits.', 'A bright year.'], 'A warm, simple habit tracker.', **t)
    f1 += ccrop(shot('circle'), CIRCLE_RING, 642, 2420, 1760, shadow='0 0 160px 40px rgba(255,255,255,.55)')
    f1 += crop(shot('home'), HOME_CARDS[0], 150, 800, w=1040, r=40, rot=-3, shadow=SH_CARD)
    f1 += crop(shot('home'), HOME_CARDS[1], 60, 1170, w=1040, r=40, rot=2, shadow=SH_CARD)

    bg2 = 'radial-gradient(circle 1300px at 50% 58%, #FFEBA8 0%, #FFD768 50%, #FFC945 100%)'
    f2 = title(['Done today?', 'Tap the middle.'], 'The circle fills one tile at a time.', **t)
    cx, cy, d = 642, 1560, 1180
    f2 += ccrop(shot('flow_ob1_welcome_full_en'), OB_RING, cx, cy, d, shadow='0 40px 100px -30px rgba(120,70,0,.45)')
    f2 += ripple(cx, cy, 150, color='rgba(215,115,154,.75)', n=2, step=44, wdt=8)
    for tl in [(120, 880, 100, PINK, -20, 0), (1080, 960, 80, PINK, 14, 1), (1150, 2060, 90, '#fff', 30, 2), (60, 2080, 70, PINK, 10, 3)]:
        f2 += tile(*tl)
    f2 += tick('done', 132, 2290, 1020, rot=-2, shadow=SH_CARD)

    f3 = title(['Right on your', 'home screen.'], 'Tick habits off without opening the app.', **t)
    s = W / 780
    y0 = 760 - 177 * s
    hs = homescreen('transparent', label='rgba(27,27,31,.75)', ph='rgba(255,255,255,.5)', dock='rgba(255,255,255,.4)',
                    dock_y=1335, rows=4)
    f3 += f'<div class="abs" style="left:0;top:{y0:.0f}px;width:780px;height:1688px;transform:scale({s:.4f});transform-origin:0 0">{hs}</div>'
    return [(f1, bg), (f2, bg2), (f3, YEL_BG)]


def c08():
    """Gelber Sockel: cream on top, yellow dome below, cards jump out of the phone."""
    dome = (f'<div class="abs" style="left:-1158px;top:1180px;width:3600px;height:3600px;border-radius:50%;background:{YELLOW}"></div>')
    px, py, pw = 172, 780, 940
    s = pw / 820
    t = dict(font='Fraunces', weight=640, size=170, color='#1B1B1F', ls='-.022em', lh=1.0, subsize=54, gap=28)

    def pop(src, bx, k, dx=0, dy=0, rot=0, r=40, **kw):
        """Enlarge a piece of the screen in place (factor k) and let it stick out of the phone."""
        cxn, cyn = (bx[0] + bx[2]) / 2, (bx[1] + bx[3]) / 2
        fx, fy = scr_xy(px, py, pw, cxn, cyn)
        w = (bx[2] - bx[0]) * s * k
        h = (bx[3] - bx[1]) * s * k
        return crop(shot(src), bx, fx - w / 2 + dx, fy - h / 2 + dy, w=w, r=r, rot=rot, shadow=SH_CARD, **kw)

    f1 = dome + title(['Build habits', 'you can see.'], 'A calm habit tracker for your whole year.', **t)
    f1 += phone(px, py, pw, 'home')
    f1 += pop('home', HOME_CARDS[1], 1.28, dx=-60, rot=-3) + pop('home', HOME_CARDS[3], 1.28, dx=64, rot=2.5)

    f2 = dome + title(['Every tick', 'colours a day.'], 'Open days stay light. Nothing turns red.', **t)
    f2 += phone(px, py, pw, 'habit')
    f2 += pop('habit', HABIT_RING, 1.13, dy=12, circle=True)
    f2 += pop('habit', HABIT_STATS[0], 1.45, dx=-66, dy=30, rot=-4, r=36) + pop('habit', HABIT_STATS[2], 1.45, dx=66, dy=50, rot=3, r=36)

    f3 = dome + title(['Your whole year', 'in numbers.'], 'Check marks, perfect days, your best weekday.', **t)
    f3 += phone(px, py, pw, 'overview')
    f3 += pop('overview', OV_WEEK, 1.27, dx=-50, rot=-2.5) + pop('overview', OV_STATS[2], 1.5, dx=70, dy=-30, rot=4, r=36)
    return [(f, CREAM) for f in (f1, f2, f3)]


def c09():
    """Farbwelten: one full habit colour per frame, white type at the bottom, phone hangs in from the top."""
    def world(col, deep, lines, sub, ph):
        arcs = (f'<div class="abs" style="left:-500px;top:1300px;width:2284px;height:2284px;border-radius:50%;background:{deep}"></div>')
        return arcs + ph + title(lines, sub, bottom=2640, size=178, color='#fff', subcolor='rgba(255,255,255,.86)', subsize=56)
    bz = dict(bezel='#FFFDF8', rim='rgba(0,0,0,.08)', shadow='0 80px 130px -40px rgba(40,20,0,.55)')
    f1 = world('#E8982B', '#DF8A1B', ['Habits in', 'full colour.'], 'Pick a habit, pick a colour, start your year.',
               phone(170, -330, 1000, 'home', rot=-7, **bz))
    f2 = world('#259088', '#1D7F78', ['One tap', 'a day.'], 'That is all your streak needs.',
               phone(130, -190, 1000, 'habit', rot=6, **bz))
    wall = 'linear-gradient(170deg,#E9C9D8 0%,#C792B4 60%,#A9719A 100%)'
    f3 = world('#8A557A', '#7A486B', ['Glance. Tap.', 'Done.'], 'Home screen widgets for your daily habits.',
               phone(150, -170, 1000, html=homescreen(wall), rot=-5, sb='#fff', **bz))
    return [(f1, '#E8982B'), (f2, '#259088'), (f3, '#8A557A')]


def c10():
    """Galerie: the year as a framed print on a wall, serif type, museum labels."""
    wall = 'radial-gradient(ellipse 120% 70% at 50% 36%, #F4EEE4 0%, #E7DECF 60%, #DBD0BE 100%)'
    t = dict(font='Fraunces', weight=560, size=160, color='#2A2420', ls='-.02em', lh=1.02, align='c', subsize=52, gap=30)

    def label(x, y, a, b, w=560):
        return box(x, y, w, 170, '#FFFDF8', 6, style='box-shadow:0 10px 24px -10px rgba(60,40,20,.4);padding:30px 36px',
                   inner=f'<div style="font:600 42px/1.15 Fraunces,serif;color:#2A2420">{a}</div>'
                         f'<div style="font:500 30px/1.3 Manrope;color:{MUTED};margin-top:8px">{b}</div>')

    def frame(x, y, inner_w, inner_h, inner, mat=84, bar=26):
        w, h = inner_w + 2 * (mat + bar), inner_h + 2 * (mat + bar)
        return box(x, y, w, h, '#FFFDF8', 6,
                   style=f'border:{bar}px solid #2B2420;box-shadow:0 70px 110px -40px rgba(50,32,14,.6),0 8px 18px rgba(50,32,14,.18),'
                         f'inset 0 0 0 2px rgba(0,0,0,.06),inset 0 8px 18px rgba(60,40,20,.14)',
                   inner=inner)
    cw = 760
    f1 = title(['A year of habits,', 'worth framing.'], None, **t)
    f1 += frame(642 - (cw + 220) / 2, 760, cw, cw, crop(shot('share'), SHARE_CARD, 84, 84, w=cw, r=0))
    f1 += label(362, 1830, 'Morning walk, 2026', '292 days. Mosaic on phone.')
    f1 += phone(282, 2260, 720, 'share', shadow='0 40px 90px -30px rgba(50,32,14,.5)')

    f2 = title(['Every day adds', 'one tile.'], 'Tick it off and it stays in the picture.', **t)
    d = 1380
    f2 += frame(120, 900, d + 140, d + 140, ccrop(shot('circle'), CIRCLE_RING, 84 + 70 + d / 2, 84 + 70 + d / 2, d), mat=84, bar=30)
    f2 += label(60, 2380, 'Tuesday, 8 December', 'Done. Tile no. 292 this year.', w=600)

    hs = homescreen('linear-gradient(170deg,#E3D3BD 0%,#CDB597 60%,#B99C7C 100%)')
    f3 = title(['Small prints for', 'your home screen.'], None, **t)
    f3 += phone(212, 730, 860, html=hs, sb='#fff', shadow='0 70px 110px -40px rgba(50,32,14,.6)')
    f3 += label(362, 2584, 'Widgets, two sizes', 'Tap to tick. No app needed.')
    return [(f, wall) for f in (f1, f2, f3)]


CONCEPTS = [
    (c01, 'Klar und luftig'), (c02, 'Schwebende Karten'), (c03, 'Riesenkreis (Panorama)'), (c04, 'Leeres Jahr, volles Jahr'),
    (c05, 'Typo-Plakat'), (c06, 'Gelb klassisch'), (c07, 'Gelbe Sonne'), (c08, 'Gelber Sockel'),
    (c09, 'Farbwelten'), (c10, 'Galerie'),
]


# ================================================================ rendering
def render(html, out, width=W):
    os.makedirs(HTML_DIR, exist_ok=True)
    hp = os.path.join(HTML_DIR, os.path.basename(out).replace('.png', '.html'))
    with open(hp, 'w') as f:
        f.write(html)
    for attempt in range(4):    # headless Chrome sometimes fails when several run at once
        if os.path.exists(out):
            os.remove(out)
        with tempfile.TemporaryDirectory() as prof:
            try:
                subprocess.run([CHROME, '--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1',
                                f'--user-data-dir={prof}', f'--window-size={width},{H + 200}', '--virtual-time-budget=4000',
                                f'--screenshot={out}', url(hp)],
                               stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=180)
            except subprocess.TimeoutExpired:
                pass
        if os.path.exists(out) and os.path.getsize(out) > 10000:    # the exit code is not reliable
            break
    else:
        raise RuntimeError('Chrome could not render ' + hp)
    im = Image.open(out).convert('RGB').crop((0, 0, width, H))
    return im


def build(n):
    fn, _ = CONCEPTS[n - 1]
    res = fn()
    outs = [os.path.join(HERE, f'c{n:02d}_{j}.png') for j in (1, 2, 3)]
    if isinstance(res, tuple) and res[0] == 'pano':
        tmp = os.path.join(HERE, f'c{n:02d}_pano.png')
        im = render(page(res[1], res[2], 3 * W), tmp, 3 * W)
        for j in range(3):
            im.crop((j * W, 0, (j + 1) * W, H)).save(outs[j])
        os.remove(tmp)
    else:
        for (body, bg), out in zip(res, outs):
            render(page(body, bg), out).save(out)
    print('concept', n, 'ok')


def overview(nums, out, scale=0.3):
    fw, fh = round(W * scale), round(H * scale)
    gap, pad, lab = round(40 * scale), round(120 * scale), round(190 * scale)
    wd = pad * 2 + 3 * fw + 2 * gap
    ht = pad + len(nums) * (lab + fh) + pad
    sheet = Image.new('RGB', (wd, ht), '#ECE9E4')
    dr = ImageDraw.Draw(sheet)
    f1 = ImageFont.truetype(os.path.join(FONTS, 'Manrope-Variable.ttf'), round(92 * scale))
    f1.set_variation_by_axes([800])
    f2 = ImageFont.truetype(os.path.join(FONTS, 'Manrope-Variable.ttf'), round(92 * scale))
    f2.set_variation_by_axes([500])
    y = pad
    for n in nums:
        dr.text((pad, y + round(30 * scale)), f'{n:02d}', font=f1, fill='#C7583A')
        dr.text((pad + round(160 * scale), y + round(30 * scale)), CONCEPTS[n - 1][1], font=f2, fill=INK)
        y += lab
        for j in (1, 2, 3):
            p = os.path.join(HERE, f'c{n:02d}_{j}.png')
            if os.path.exists(p):
                im = Image.open(p).convert('RGB').resize((fw, fh), Image.LANCZOS)
                mask = Image.new('L', (fw, fh), 0)
                ImageDraw.Draw(mask).rounded_rectangle((0, 0, fw - 1, fh - 1), round(70 * scale), fill=255)
                sheet.paste(im, (pad + (j - 1) * (fw + gap), y), mask)
        y += fh
    sheet.save(out)
    print('wrote', out, sheet.size)


if __name__ == '__main__':
    nums = [int(a) for a in sys.argv[1:]] or list(range(1, len(CONCEPTS) + 1))
    with ThreadPoolExecutor(3) as ex:
        list(ex.map(build, nums))
    allc = list(range(1, len(CONCEPTS) + 1))
    overview(allc, os.path.join(HERE, 'overview.png'), 0.3)
    overview(allc[:5], os.path.join(HERE, 'overview_a.png'), 0.42)
    overview(allc[5:], os.path.join(HERE, 'overview_b.png'), 0.42)
