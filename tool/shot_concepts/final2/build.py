#!/usr/bin/env python3
"""Pixi 2.0 App Store screenshots, final set: 8 frames, 1284 x 2778, English and German.

Every frame is an HTML page rendered with headless Chrome; frames 1 to 3 are one wide page
cut into three, so the big year circle runs through them without a seam.

Sources (all real app pictures, nothing drawn by hand):
  src/circle_*, home_*, home_quit_*, habit_*, stats_*, tick_card_*  from pictures_test.dart
  src/widget_*                                                      from widgets/render.sh
  build/shots/review_*.png                                          year in review story cards (app test suite)
  assets/icon/icon.png, assets/fonts

Rerun:
  flutter test tool/shot_concepts/final2/pictures_test.dart    (only when the app's look or demo data changed)
  tool/shot_concepts/final2/widgets/render.sh                  (only when the widgets changed)
  python3 tool/shot_concepts/final2/build.py [en] [de] [frame numbers, e.g. 6]

Output: en-US/01.png ... 08.png, de-DE/01.png ... 08.png, overview_en.png, overview_de.png
"""
import os
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from urllib.parse import quote

from PIL import Image, ImageChops, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
SRC = os.path.join(HERE, 'src')
SHOTS = os.path.join(ROOT, 'build', 'shots')
FONTS = os.path.join(ROOT, 'assets', 'fonts')
CHROME = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
W, H = 1284, 2778
STORE = {'en': 'en-US', 'de': 'de-DE'}

# ---------------------------------------------------------------- texts: one headline per frame, two lines
HEAD = {
    'en': [('Habit tracker', 'for your year.'),
           ('365 days.', 'One circle.'),
           ('Build habits.', 'Break bad ones.'),
           ('Your day.', 'Your year.'),
           ('Tick it off', 'from a widget.'),
           ('One tap.', 'One more tile.'),
           ('Every habit gets', 'its own color.'),
           ('Your year', 'in review.')],
    'de': [('Habit Tracker', 'für dein Jahr.'),
           ('365 Tage.', 'Ein Kreis.'),
           ('Angewöhnen.', 'Oder abgewöhnen.'),
           ('Dein Tag.', 'Dein Jahr.'),
           ('Direkt im Widget', 'abhaken.'),
           ('Ein Tipp.', 'Ein Feld mehr.'),
           ('Jede Gewohnheit', 'in ihrer Farbe.'),
           ('Dein Jahr', 'im Rückblick.')],
}
for _l in HEAD.values():
    for _t in _l:
        assert not any(c in ' '.join(_t) for c in '–—') and ' - ' not in ' '.join(_t)

# ---------------------------------------------------------------- colours
INK = '#26221E'
CREAM = '#FAF6F0'      # app background
PAGE = '#F3ECE1'       # page background
ACCENT = '#DC8E1E'     # second headline line
WALL = 'linear-gradient(165deg,#F3CDB0 0%,#EDB3A6 55%,#E29AAE 100%)'    # home screen wallpaper

SH_CARD = '0 30px 70px -22px rgba(88,58,20,.34), 0 3px 8px rgba(88,58,20,.08)'
SH_PHONE = '0 70px 120px -40px rgba(60,38,10,.50), 0 10px 24px rgba(60,38,10,.12)'

HL_SIZE, HL_W, HL_LS = 140, 1092, -0.038     # headline: Manrope 800, same size on all frames of a language


def url(p):
    return 'file://' + quote(p)


def pic(name, lang):
    return os.path.join(SRC, f'{name}_{lang}.png')


def review(name, lang):
    return os.path.join(SHOTS, f'review_{name}{"_de" if lang == "de" else ""}.png')


ICON = os.path.join(ROOT, 'assets', 'icon', 'icon.png')


def headline_size(lang):
    """The largest size up to HL_SIZE at which every headline line of the language fits the text width."""
    f = ImageFont.truetype(os.path.join(FONTS, 'Manrope-Variable.ttf'), 200)
    f.set_variation_by_axes([800])
    widest = max(f.getlength(line) + HL_LS * 200 * len(line) for pair in HEAD[lang] for line in pair)
    return min(HL_SIZE, int(200 * (HL_W - 8) / widest))


# ---------------------------------------------------------------- crops
# All boxes are in "screen pixels" of a 780 px wide screen (2 px per point), whatever the size of the picture.
def white_cards(path):
    """Bounding boxes of the white cards in an app picture, top to bottom. Found from the picture itself,
    so the crops follow when the layout of a screen moves."""
    im = Image.open(path).convert('RGB')
    f = im.width / 780
    th = [ch.point(lambda v: 255 if v >= 253 else 0) for ch in im.split()]
    mask = ImageChops.darker(ImageChops.darker(th[0], th[1]), th[2])
    k = max(2, round(4 * f))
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
            if (bb[2] - bb[0]) * k / f < 160 or (bb[3] - bb[1]) * k / f < 80:
                continue
            pad = round(6 * f)
            x0, y0 = max(0, bb[0] * k - pad), max(0, bb[1] * k - pad)
            fb = mask.crop((x0, y0, min(im.width, bb[2] * k + pad), min(im.height, bb[3] * k + pad))).getbbox()
            out.append(((x0 + fb[0]) / f, (y0 + fb[1]) / f, (x0 + fb[2]) / f, (y0 + fb[3]) / f))
    return sorted(out, key=lambda b: (round(b[1] / 30), b[0]))


def wide_cards(path, n):
    got = [b for b in white_cards(path) if b[2] - b[0] > 600 and b[3] - b[1] > 120]
    if len(got) != n:
        raise RuntimeError(f'{os.path.basename(path)}: found {len(got)} wide cards, expected {n}. Look at the picture.')
    return got


def css():
    return f'''
@font-face{{font-family:Manrope;src:url({url(os.path.join(FONTS, 'Manrope-Variable.ttf'))});font-weight:200 800}}
*{{box-sizing:border-box;margin:0;padding:0}}
html,body{{height:{H}px;overflow:hidden}}
body{{font-family:Manrope,sans-serif;color:{INK};-webkit-font-smoothing:antialiased;position:relative;background:{PAGE}}}
.abs{{position:absolute}}
.hl{{position:absolute;white-space:nowrap;font-weight:800;line-height:1.04;letter-spacing:{HL_LS}em}}
.phone{{width:820px;height:1728px;border-radius:120px;padding:20px;transform-origin:0 0;position:relative}}
.scr{{width:780px;height:1688px;border-radius:100px;overflow:hidden;position:relative;background-size:780px 1688px;background-color:{CREAM}}}
.isl{{position:absolute;left:267px;top:26px;width:246px;height:70px;border-radius:35px;background:#0b0b0c}}
.sbt{{position:absolute;left:0;top:32px;width:267px;text-align:center;font:700 33px Manrope;letter-spacing:-.01em;padding-left:22px}}
.sbi{{position:absolute;right:0;top:40px;width:267px;display:flex;justify-content:center;padding-right:22px}}
.lab{{position:absolute;font:600 24px Manrope;text-align:center;letter-spacing:-.005em}}
.ph-ic{{position:absolute;border-radius:28px}}
'''


def page(body, width=W):
    return (f'<!doctype html><html><head><meta charset="utf-8"><style>{css()}html,body{{width:{width}px}}</style></head>'
            f'<body>{body}</body></html>')


# ---------------------------------------------------------------- building blocks
def title(lines, size, x=96, y=150):
    """The one text of a frame: two lines, the second in the accent colour."""
    return (f'<div class="hl" style="left:{x}px;top:{y}px;font-size:{size}px">{lines[0]}<br>'
            f'<span style="color:{ACCENT}">{lines[1]}</span></div>')


def crop(path, box, x, y, w, r=0, rot=0, shadow='none', srcw=780):
    """A piece cut from a real picture, scaled to width w. box and r (corner radius) are in screen pixels."""
    bx0, by0, bx1, by1 = box
    s = w / (bx1 - bx0)
    return (f'<div class="abs" style="left:{x:.1f}px;top:{y:.1f}px;width:{w:.1f}px;height:{(by1 - by0) * s:.1f}px;'
            f'background:url({url(path)}) {-bx0 * s:.2f}px {-by0 * s:.2f}px / {srcw * s:.2f}px auto no-repeat;'
            f'border-radius:{r * s:.1f}px;box-shadow:{shadow};transform:rotate({rot}deg)"></div>')


def img(path, x, y, w, h, r=0, rot=0, shadow='none'):
    """A whole picture."""
    return (f'<div class="abs" style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;background:url({url(path)}) 0 0 / 100% 100% '
            f'no-repeat;border-radius:{r}px;box-shadow:{shadow};transform:rotate({rot}deg)"></div>')


STATUS_SVG = ('<svg width="150" height="34" viewBox="0 0 150 34" fill="{c}"><rect x="0" y="20" width="7" height="12" rx="2"/>'
              '<rect x="11" y="15" width="7" height="17" rx="2"/><rect x="22" y="9" width="7" height="23" rx="2"/>'
              '<rect x="33" y="3" width="7" height="29" rx="2"/>'
              '<path d="M68 12.5c-6 0-11.3 2.3-15.3 6.1l3.7 3.9c3-2.9 7.1-4.6 11.6-4.6s8.600 1.7 11.6 4.6l3.7-3.9c-4-3.8-9.3-6.1-15.3-6.1z'
              'm0 9.5c-3.3 0-6.3 1.3-8.500 3.4l8.500 8.600 8.500-8.600c-2.2-2.100-5.200-3.400-8.500-3.400z" transform="translate(0,-4)"/>'
              '<rect x="96" y="5" width="46" height="25" rx="8" fill="none" stroke="{c}" stroke-opacity=".45" stroke-width="2.5"/>'
              '<rect x="99.5" y="8.5" width="39" height="18" rx="5"/><rect x="144.5" y="13" width="4" height="9" rx="2" fill-opacity=".5"/></svg>')


def phone(x, y, w, screen=None, html='', sb=INK):
    """iPhone mockup with the same drawn island and status bar on every phone. screen = picture of a whole app
    screen, or html = own content (780 x 1688). The picture is only scaled, never distorted."""
    s = w / 820
    bg = f'background-image:url({url(screen)})' if screen else ''
    status = (f'<div class="sbt" style="color:{sb}">9:41</div><div class="isl"></div>'
              f'<div class="sbi">{STATUS_SVG.format(c=sb)}</div>')
    return (f'<div class="abs" style="left:{x}px;top:{y}px;width:{w}px;height:{1728 * s:.1f}px">'
            f'<div class="phone" style="transform:scale({s:.5f});background:#1B1917;box-shadow:{SH_PHONE},inset 0 0 0 3px rgba(255,255,255,.16)">'
            f'<div class="scr" style="{bg}">{html}{status}</div></div></div>')


def glow(x=-220, y=900, d=1724):
    """The soft light disc behind the phones."""
    return (f'<div class="abs" style="left:{x}px;top:{y}px;width:{d}px;height:{d}px;border-radius:50%;'
            'background:radial-gradient(circle,#FBF7F1 0%,#FBF7F1 60%,rgba(251,247,241,0) 61%)"></div>')


def homescreen(lang):
    """A neutral home screen (780 x 1688) with the two real Pixi widgets, the Pixi icon and blank placeholder icons
    in the iOS grid. No other apps."""
    label, ph, sh = '#fff;text-shadow:0 1px 4px rgba(120,60,40,.35)', 'rgba(255,255,255,.34)', '0 14px 34px -14px rgba(40,25,10,.35)'
    o = [f'<div class="abs" style="inset:0;background:{WALL}"></div>']
    for name, (x, y, w, h) in (('widget_medium', (52, 178, 676, 316)), ('widget_small', (50, 566, 316, 316))):
        o.append(img(pic(name, lang), x, y, w, h, r=46, shadow=sh))
        o.append(f'<div class="lab" style="left:{x}px;top:{y + h + 9}px;width:{w}px;color:{label}">Pixi</div>')
    xs, ys = [57, 235, 411, 587], [562, 752, 944, 1135]

    def icon(x, y, real=False):
        if real:
            return (f'<div class="ph-ic" style="left:{x}px;top:{y}px;width:122px;height:122px;background:url({url(ICON)}) center/cover;'
                    f'box-shadow:{sh}"></div><div class="lab" style="left:{x - 20}px;top:{y + 131}px;width:162px;color:{label}">Pixi</div>')
        return (f'<div class="ph-ic" style="left:{x}px;top:{y}px;width:122px;height:122px;background:{ph}"></div>'
                f'<div class="abs" style="left:{x + 26}px;top:{y + 140}px;width:70px;height:12px;border-radius:6px;background:{ph}"></div>')
    for r in range(4):
        for c in range(4):
            if r < 2 and c < 2:         # the small widget
                continue
            if r == 3:
                if c == 0:
                    o.append(icon(xs[c], ys[r], real=True))
                continue
            o.append(icon(xs[c], ys[r]))
    return ''.join(o)


# ================================================================ frames
def panorama(lang, size):
    """Frames 1 to 3: one giant year circle through all three."""
    t = HEAD[lang]
    d, cx, cy = 2520, 1926, 1850
    disc = d * 2920 / 3000      # the outer line of the circle in the 3000 px picture
    o = (f'<div class="abs" style="left:{cx - disc / 2:.1f}px;top:{cy - disc / 2:.1f}px;width:{disc:.1f}px;height:{disc:.1f}px;'
         f'border-radius:50%;background:{CREAM};box-shadow:0 60px 140px -40px rgba(88,58,20,.40)"></div>')
    o += img(pic('circle', lang), cx - d / 2, cy - d / 2, d, d)
    home, quit_ = pic('home', lang), pic('home_quit', lang)
    hc, qc = wide_cards(home, 5), wide_cards(quit_, 5)
    # frame 1: the habit of the big circle and one more
    o += title(t[0], size)
    o += crop(home, hc[0], 56, 1880, 840, r=40, rot=-3, shadow=SH_CARD)
    o += crop(home, hc[1], 110, 2240, 840, r=40, rot=2, shadow=SH_CARD)
    # frame 2: only the circle
    o += title(t[1], size, x=W + 96)
    # frame 3: a habit to quit and one to build
    o += title(t[2], size, x=2 * W + 96)
    o += crop(quit_, qc[0], 2 * W + 388, 1880, 840, r=40, rot=3, shadow=SH_CARD)
    o += crop(home, hc[4], 2 * W + 334, 2240, 840, r=40, rot=-2, shadow=SH_CARD)
    return o


def f_phones(lang, size):
    """Frame 4: the list of today and the year of one habit."""
    return (glow() + title(HEAD[lang][3], size) + phone(490, 640, 840, pic('habit', lang))
            + phone(-40, 900, 840, pic('home', lang)))


def f_widgets(lang, size):
    """Frame 5: the home screen widgets."""
    return glow() + title(HEAD[lang][4], size) + phone(52, 640, 1180, html=homescreen(lang))


def f_tap(lang, size):
    """Frame 6: one tap, one more tile."""
    tp = pic('tick_card', lang)     # the home screen with the tick burst on its first card, "Morning walk"
    return (glow() + title(HEAD[lang][5], size) + phone(107, 640, 1070, pic('habit', lang))
            + crop(tp, wide_cards(tp, 5)[0], 72, 2200, 1140, r=40, rot=-2.5, shadow=SH_CARD))


def f_cards(lang, size):
    """Frame 7: all six habits as floating cards."""
    home, quit_ = pic('home', lang), pic('home_quit', lang)
    cards = [(home, b) for b in wide_cards(home, 5)] + [(quit_, wide_cards(quit_, 5)[0])]
    o = title(HEAD[lang][6], size)
    lay = [(70, -3), (214, 2), (96, -1.5), (224, 2.5), (120, -2), (200, 1.5)]
    for i, ((path, b), (x, rot)) in enumerate(zip(cards, lay)):
        o += crop(path, b, x, 620 + i * 352, 980, r=40, rot=rot, shadow=SH_CARD)
    return o


def f_review(lang, size):
    """Frame 8: the year in review story cards and the statistics."""
    o = title(HEAD[lang][7], size)
    st = pic('stats', lang)
    curve, _, habits = wide_cards(st, 3)
    o += crop(st, habits, 160, 2200, 1040, r=40, rot=1.5, shadow=SH_CARD)
    o += crop(st, curve, 76, 1590, 1040, r=40, rot=-2, shadow=SH_CARD)
    w, h = 410, round(410 * 1920 / 1080)
    for name, x, y, rot in (('5_month', 24, 696, -5), ('3_top', 850, 696, 5), ('1_open', 437, 640, 0)):
        o += img(review(name, lang), x, y, w, h, r=44, rot=rot, shadow=SH_CARD)
    return o


FRAMES = [f_phones, f_widgets, f_tap, f_cards, f_review]     # frames 4 to 8


# ================================================================ rendering
def render(html, width=W):
    """Renders a page with headless Chrome and returns the picture. Nothing is left behind."""
    with tempfile.TemporaryDirectory() as tmp:
        hp, out = os.path.join(tmp, 'page.html'), os.path.join(tmp, 'page.png')
        with open(hp, 'w') as f:
            f.write(html)
        for attempt in range(4):    # headless Chrome sometimes fails when several run at once
            if os.path.exists(out):
                os.remove(out)
            try:
                subprocess.run([CHROME, '--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1',
                                f'--user-data-dir={os.path.join(tmp, "profile%d" % attempt)}', f'--window-size={width},{H + 200}',
                                '--virtual-time-budget=5000', f'--screenshot={out}', url(hp)],
                               stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=180)
            except subprocess.TimeoutExpired:
                pass
            if os.path.exists(out) and os.path.getsize(out) > 10000:    # the exit code is not reliable
                break
        else:
            raise RuntimeError('Chrome could not render a page')
        im = Image.open(out).convert('RGB').crop((0, 0, width, H))
        im.load()
        return im


def build(job):
    lang, what, size = job
    out = os.path.join(HERE, STORE[lang])
    os.makedirs(out, exist_ok=True)
    if what == 'pano':
        im = render(page(panorama(lang, size), 3 * W), 3 * W)
        for j in range(3):
            im.crop((j * W, 0, (j + 1) * W, H)).save(os.path.join(out, f'{j + 1:02d}.png'))
    else:
        render(page(FRAMES[what](lang, size))).save(os.path.join(out, f'{what + 4:02d}.png'))
    print(lang, what, 'ok', flush=True)


def overview(lang, scale=0.3):
    fw, fh = round(W * scale), round(H * scale)
    gap, pad, lab = round(44 * scale), round(110 * scale), round(120 * scale)
    sheet = Image.new('RGB', (pad * 2 + 8 * fw + 7 * gap, pad + lab + fh + pad), '#ECE9E4')
    dr = ImageDraw.Draw(sheet)
    font = ImageFont.truetype(os.path.join(FONTS, 'Manrope-Variable.ttf'), round(64 * scale))
    font.set_variation_by_axes([800])
    for j in range(8):
        x = pad + j * (fw + gap)
        dr.text((x, pad), f'{j + 1:02d}', font=font, fill='#C7583A')
        im = Image.open(os.path.join(HERE, STORE[lang], f'{j + 1:02d}.png')).convert('RGB').resize((fw, fh), Image.LANCZOS)
        mask = Image.new('L', (fw, fh), 0)
        ImageDraw.Draw(mask).rounded_rectangle((0, 0, fw - 1, fh - 1), round(70 * scale), fill=255)
        sheet.paste(im, (x, pad + lab), mask)
    out = os.path.join(HERE, f'overview_{lang}.png')
    sheet.save(out)
    print('wrote', out, sheet.size)


if __name__ == '__main__':
    langs = [a for a in sys.argv[1:] if a in STORE] or list(STORE)
    only = {int(a) for a in sys.argv[1:] if a.isdigit()}      # frame numbers; 1, 2 and 3 are one picture
    jobs = []
    for lang in langs:
        size = headline_size(lang)
        print(lang, 'headline size', size)
        jobs += [(lang, w, size) for w in ['pano'] + list(range(len(FRAMES)))
                 if not only or (only & {1, 2, 3} if w == 'pano' else w + 4 in only)]
    with ThreadPoolExecutor(3) as ex:
        list(ex.map(build, jobs))
    for lang in langs:
        overview(lang)
