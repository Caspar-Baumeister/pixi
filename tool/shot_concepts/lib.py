"""Shared drawing helpers for the App Store screenshot concepts (Pillow only).

All coordinates are given in final pixels (1290 x 2796 per screenshot). Every canvas is
drawn at SS times that size and scaled down at the end, which gives smooth edges.
"""
import math, os, random
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops, ImageOps

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
FR = f'{ROOT}/assets/fonts/Fraunces-Variable.ttf'
MR = f'{ROOT}/assets/fonts/Manrope-Variable.ttf'
W, H = 1290, 2796
SS = 2
PAPER = (250, 249, 246)
INK = (27, 27, 31)
MUTED = (120, 120, 128)
MONTH_DAYS = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
MONTHS = ['JANUARY', 'FEBRUARY', 'MARCH', 'APRIL', 'MAY', 'JUNE', 'JULY', 'AUGUST',
          'SEPTEMBER', 'OCTOBER', 'NOVEMBER', 'DECEMBER']


def hx(h, a=None):
    h = h.lstrip('#')
    c = tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))
    return c if a is None else c + (int(a * 255),)


def mix(a, b, t):
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(3))


def lum(c):
    return (0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2]) / 255


def with_a(c, a):
    return tuple(c[:3]) + (int(a * 255),)


_fonts = {}


def _font(path, px, axes):
    key = (path, round(px, 1), tuple(axes))
    if key not in _fonts:
        f = ImageFont.truetype(path, max(1, int(round(px))))
        f.set_variation_by_axes(list(axes))
        _fonts[key] = f
    return _fonts[key]


class Cv:
    """Canvas. w, h in units; u = pixels per unit (1 for a screenshot, w/430 for a phone screen)."""

    def __init__(self, w=W, h=H, bg=PAPER, u=1.0):
        self.w, self.h, self.u = w, h, u
        self.k = u * SS
        size = (int(round(w * self.k)), int(round(h * self.k)))
        if bg is None:
            self.img = Image.new('RGBA', size, (0, 0, 0, 0))
            self.d = ImageDraw.Draw(self.img)
        else:
            self.img = Image.new('RGB', size, bg)
            self.d = ImageDraw.Draw(self.img, 'RGBA')

    # fonts ---------------------------------------------------------------
    def F(self, size, wght=620, opsz=144, soft=40):
        return _font(FR, size * self.k, (opsz, wght, soft, 0))

    def M(self, size, wght=560):
        return _font(MR, size * self.k, (wght,))

    # shapes --------------------------------------------------------------
    def _p(self, pts):
        k = self.k
        return [(x * k, y * k) for x, y in pts]

    def rect(self, x0, y0, x1, y1, fill=None, r=0, outline=None, width=0):
        k = self.k
        box = [x0 * k, y0 * k, x1 * k, y1 * k]
        wd = max(1, int(round(width * k))) if outline else 0
        if r:
            self.d.rounded_rectangle(box, radius=r * k, fill=fill, outline=outline, width=wd)
        else:
            self.d.rectangle(box, fill=fill, outline=outline, width=wd)

    def circle(self, cx, cy, r, fill=None, outline=None, width=0):
        k = self.k
        wd = max(1, int(round(width * k))) if outline else 0
        self.d.ellipse([(cx - r) * k, (cy - r) * k, (cx + r) * k, (cy + r) * k], fill=fill, outline=outline, width=wd)

    def ellipse(self, x0, y0, x1, y1, fill=None, outline=None, width=0):
        k = self.k
        wd = max(1, int(round(width * k))) if outline else 0
        self.d.ellipse([x0 * k, y0 * k, x1 * k, y1 * k], fill=fill, outline=outline, width=wd)

    def poly(self, pts, fill=None, outline=None, width=0):
        wd = max(1, int(round(width * self.k))) if outline else 0
        self.d.polygon(self._p(pts), fill=fill, outline=outline, width=wd)

    def line(self, pts, fill, width, caps=True):
        p = self._p(pts)
        wd = max(1, int(round(width * self.k)))
        self.d.line(p, fill=fill, width=wd, joint='curve')
        if caps and wd > 2:
            r = wd / 2
            for x, y in (p[0], p[-1]):
                self.d.ellipse([x - r, y - r, x + r, y + r], fill=fill)

    def arc(self, cx, cy, r, a0, a1, fill, width):
        k = self.k
        self.d.arc([(cx - r) * k, (cy - r) * k, (cx + r) * k, (cy + r) * k], a0, a1, fill=fill,
                   width=max(1, int(round(width * k))))

    # text ----------------------------------------------------------------
    def tw(self, s, font, tracking=0):
        return font.getlength(s) / self.k + tracking * max(0, len(s) - 1)

    def text(self, x, y, s, font, fill, anchor='la', tracking=0):
        k = self.k
        if not tracking:
            self.d.text((x * k, y * k), s, font=font, fill=fill, anchor=anchor)
            return self.tw(s, font)
        total = self.tw(s, font, tracking)
        if anchor[0] == 'm':
            x -= total / 2
        elif anchor[0] == 'r':
            x -= total
        for ch in s:
            self.d.text((x * k, y * k), ch, font=font, fill=fill, anchor='l' + anchor[1])
            x += font.getlength(ch) / k + tracking
        return total

    def mtext(self, x, y, s, font, fill, align='l', lh=1.04, tracking=0):
        """Multi-line text, y is the top of the first line box. Returns bottom y."""
        size = font.size / self.k
        for i, ln in enumerate(s.split('\n')):
            self.text(x, y + i * size * lh, ln, font, fill, anchor={'l': 'la', 'm': 'ma', 'r': 'ra'}[align],
                      tracking=tracking)
        return y + len(s.split('\n')) * size * lh

    def wrap(self, s, font, maxw):
        out = []
        for para in s.split('\n'):
            cur = ''
            for wd in para.split(' '):
                t = (cur + ' ' + wd).strip()
                if self.tw(t, font) <= maxw:
                    cur = t
                else:
                    out.append(cur); cur = wd
            out.append(cur)
        return '\n'.join(out)

    def arc_text(self, cx, cy, r, s, font, fill, mid_deg, tracking=0):
        """Text along a circle, glyph tops pointing outwards, centred on mid_deg (0 = right, 90 = down)."""
        k = self.k
        adv = [font.getlength(ch) / k + tracking for ch in s]
        total = sum(adv) - tracking
        a = math.radians(mid_deg) - total / 2 / r
        ts = int(font.size * 2.2)
        for ch, ad in zip(s, adv):
            th = a + (ad - tracking) / 2 / r
            if ch != ' ':
                tile = Image.new('RGBA', (ts, ts), tuple(fill[:3]) + (0,))
                ImageDraw.Draw(tile).text((ts / 2, ts / 2), ch, font=font, fill=tuple(fill[:3]) + (255,), anchor='mm')
                tile = tile.rotate(-(math.degrees(th) + 90), resample=Image.BICUBIC)
                px, py = (cx + r * math.cos(th)) * k, (cy + r * math.sin(th)) * k
                self._blit(tile, px - ts / 2, py - ts / 2)
            a += ad / r

    # images --------------------------------------------------------------
    def _blit(self, im, px, py):
        px, py = int(round(px)), int(round(py))
        if self.img.mode == 'RGB':
            self.img.paste(im, (px, py), im)
            return
        x0, y0 = max(0, px), max(0, py)
        x1, y1 = min(self.img.width, px + im.width), min(self.img.height, py + im.height)
        if x1 > x0 and y1 > y0:
            self.img.alpha_composite(im.crop((x0 - px, y0 - py, x1 - px, y1 - py)), dest=(x0, y0))

    def frost(self, x0, y0, x1, y1, r, blur=36, tint=(255, 255, 255), ta=0.2, border=0.5, shadow=True):
        """Frosted glass card."""
        k = self.k
        if shadow:
            self.shadow(x0, y0, x1, y1, r, blur=40, dy=24, alpha=0.16, col=(20, 10, 60))
        box = tuple(int(round(v * k)) for v in (x0, y0, x1, y1))
        reg = self.img.crop(box).filter(ImageFilter.GaussianBlur(blur * k))
        reg = Image.blend(reg, Image.new('RGB', reg.size, tint), ta)
        self.img.paste(reg, box[:2], rounded_mask(reg.size, int(r * k)))
        if border:
            self.rect(x0, y0, x1, y1, r=r, outline=tuple(tint) + (int(255 * border),), width=2.5)

    def paste(self, im, x, y, w=None, h=None, anchor='lt', rot=0, opacity=1.0, shadow=None):
        """Paste an RGBA image scaled to width w (or height h) in units. anchor: l/m/r + t/m/b."""
        if w is None and h is None:
            w = im.width / self.k
        if w is None:
            w = h * im.width / im.height
        tw_, th_ = int(round(w * self.k)), int(round(w * self.k * im.height / im.width))
        if (tw_, th_) != im.size:
            im = im.resize((tw_, th_), Image.LANCZOS)
        if rot:
            im = im.rotate(rot, resample=Image.BICUBIC, expand=True)
        px, py = x * self.k, y * self.k
        px -= {'l': 0, 'm': im.width / 2, 'r': im.width}[anchor[0]]
        py -= {'t': 0, 'm': im.height / 2, 'b': im.height}[anchor[1]]
        if opacity < 1:
            a = im.getchannel('A').point(lambda v: int(v * opacity))
            im = im.copy(); im.putalpha(a)
        if shadow:
            blur, dy, alpha, col = shadow
            pad = int(blur * self.k * 3)
            sh = Image.new('L', (im.width + pad * 2, im.height + pad * 2), 0)
            sh.paste(im.getchannel('A'), (pad, pad))
            sh = sh.filter(ImageFilter.GaussianBlur(blur * self.k)).point(lambda v: int(v * alpha))
            self.img.paste(Image.new('RGB', sh.size, col), (int(px) - pad, int(py + dy * self.k) - pad), sh)
        self._blit(im, px, py)
        return im.width / self.k, im.height / self.k

    def comp(self, layer, opacity=1.0, blur=0):
        """Composite a same-size RGBA layer (Cv or image)."""
        im = layer.img if isinstance(layer, Cv) else layer
        if blur:
            im = im.convert('RGBa').filter(ImageFilter.GaussianBlur(blur * self.k)).convert('RGBA')
        if opacity < 1:
            a = im.getchannel('A').point(lambda v: int(v * opacity))
            im = im.copy(); im.putalpha(a)
        self.img.paste(im, (0, 0), im)

    def multiply(self, rgb_im, x=0, y=0):
        """Multiply an RGB image (white = no change) onto the canvas at unit position x, y."""
        px, py = int(round(x * self.k)), int(round(y * self.k))
        box = (px, py, px + rgb_im.width, py + rgb_im.height)
        region = self.img.crop(box)
        self.img.paste(ImageChops.multiply(region, rgb_im), box)

    def shadow(self, x0, y0, x1, y1, r, blur=40, dy=20, alpha=0.18, col=(30, 20, 60)):
        k = self.k
        pad = blur * 3
        w_, h_ = int((x1 - x0 + pad * 2) * k), int((y1 - y0 + pad * 2) * k)
        m = Image.new('L', (w_, h_), 0)
        ImageDraw.Draw(m).rounded_rectangle([pad * k, pad * k, w_ - pad * k, h_ - pad * k], radius=r * k, fill=int(255 * alpha))
        m = m.filter(ImageFilter.GaussianBlur(blur * k))
        self.img.paste(Image.new('RGB', m.size, col), (int((x0 - pad) * k), int((y0 - pad + dy) * k)), m)

    def out(self):
        im = self.img.resize((int(round(self.w * self.u)), int(round(self.h * self.u))), Image.LANCZOS)
        return im

    def save(self, prefix, n=1, start=1):
        """Save as n screenshots cut from a panorama of n * 1290 px."""
        im = self.out().convert('RGB')
        for i in range(n):
            im.crop((i * W, 0, (i + 1) * W, H)).save(f'{HERE}/{prefix}_{start + i}.png')


# ---------------------------------------------------------------------------
# Data
# ---------------------------------------------------------------------------

def gen_year(seed, levels=5, skew=0.25, rough=0.55):
    """365 plausible values 0..levels-1: slow seasons, weekly rhythm, some noise."""
    rnd = random.Random(seed)
    ph = [rnd.uniform(0, 6.28) for _ in range(4)]
    out, v = [], 0.0
    for i in range(365):
        slow = 0.9 * math.sin(i / 365 * 6.28 - 1.9 + ph[0] * 0.15) + 0.5 * math.sin(i / 45 + ph[1]) + 0.35 * math.sin(i / 17 + ph[2])
        week = 0.35 * math.sin((i % 7) / 7 * 6.28 + ph[3])
        v = 0.55 * v + rnd.gauss(0, rough)
        x = (slow * 0.55 + week + v + skew)
        t = 1 / (1 + math.exp(-x * 1.25))
        out.append(max(0, min(levels - 1, int(t * levels))))
    return out


def gen_linked(base, seed, levels=5, strength=0.75, base_levels=5):
    """A second series that moves with base."""
    rnd = random.Random(seed)
    out = []
    for b in base:
        x = b / (base_levels - 1) * strength + rnd.random() * (1 - strength) + rnd.gauss(0, 0.08)
        out.append(max(0, min(levels - 1, int(x * levels))))
    return out


def doy_of(m, d):
    return sum(MONTH_DAYS[:m - 1]) + d - 1


# ---------------------------------------------------------------------------
# Year wheel (same construction as lib/widgets/circle_year.dart)
# ---------------------------------------------------------------------------

class _Rng:
    def __init__(self, seed):
        self.s = seed & 0x7fffffff

    def next(self):
        self.s = (self.s * 1103515245 + 12345) & 0x7fffffff
        return self.s / 0x7fffffff


def _rows_for(days):
    return {31: [2, 3, 3, 4, 4, 4, 4, 4, 3], 30: [2, 3, 3, 4, 4, 4, 4, 3, 3], 29: [2, 3, 3, 3, 4, 4, 4, 3, 3]}.get(
        days, [2, 3, 3, 3, 4, 4, 3, 3, 3])


def _clip(poly, a, b):
    mx, my = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2
    nx, ny = b[0] - a[0], b[1] - a[1]
    out = []
    n = len(poly)
    for i in range(n):
        cur, prev = poly[i], poly[i - 1]
        sc = (cur[0] - mx) * nx + (cur[1] - my) * ny
        sp = (prev[0] - mx) * nx + (prev[1] - my) * ny
        if sc <= 0:
            if sp > 0:
                t = sp / (sp - sc); out.append((prev[0] + (cur[0] - prev[0]) * t, prev[1] + (cur[1] - prev[1]) * t))
            out.append(cur)
        elif sp <= 0:
            t = sp / (sp - sc); out.append((prev[0] + (cur[0] - prev[0]) * t, prev[1] + (cur[1] - prev[1]) * t))
    return out


_wheel_cache = {}


def wheel_cells(jitter=0.55, r_in=0.135, r_out=0.395, year=2026):
    """Cells for a wheel of size 1 centred on (0, 0): list of (month, day, poly, seed)."""
    key = (jitter, r_in, r_out, year)
    if key in _wheel_cache:
        return _wheel_cache[key]
    cells = []
    start = -math.pi / 2 - math.pi / 12
    for m in range(1, 13):
        a0 = start + (m - 1) * math.pi / 6
        a1 = a0 + math.pi / 6
        rows = _rows_for(MONTH_DAYS[m - 1])
        rnd = _Rng(year * 31 + m * 7)
        row_h = (r_out - r_in) / len(rows)
        seeds = []
        for r, n in enumerate(rows):
            rad = r_in + row_h * (r + 0.5)
            for kk in range(n):
                ang = a0 + (a1 - a0) * (kk + 0.5) / n
                jr = (rnd.next() - 0.5) * row_h * jitter
                ja = (rnd.next() - 0.5) * (a1 - a0) / n * jitter
                seeds.append(((rad + jr) * math.cos(ang + ja), (rad + jr) * math.sin(ang + ja)))
        seg = 10
        wedge = [(r_in * math.cos(a0 + (a1 - a0) * i / seg), r_in * math.sin(a0 + (a1 - a0) * i / seg)) for i in range(seg + 1)]
        wedge += [(r_out * math.cos(a0 + (a1 - a0) * i / seg), r_out * math.sin(a0 + (a1 - a0) * i / seg)) for i in range(seg, -1, -1)]
        for i, s in enumerate(seeds):
            poly = wedge
            for j, t in enumerate(seeds):
                if i != j:
                    poly = _clip(poly, s, t)
                    if len(poly) < 3:
                        break
            cells.append((m, i + 1, poly, s))
    _wheel_cache[key] = cells
    return cells


def draw_wheel(cv, cx, cy, size, fill_of, gap=PAPER, gap_w=None, band=None, numbers=None, rot=0.0,
               jitter=0.55, r_in=0.135, r_out=0.395, outline_only=None):
    """fill_of(month, day, doy) -> colour or None. band = dict(bg, ink, months, dots, border) or None.
    numbers = dict(light, dark) to print day numbers. outline_only = (colour, width) draws just the cell lines."""
    cr, sr = math.cos(rot), math.sin(rot)
    gap_w = size * 0.0022 if gap_w is None else gap_w

    def tr(p):
        return (cx + (p[0] * cr - p[1] * sr) * size, cy + (p[0] * sr + p[1] * cr) * size)

    if band:
        if band.get('bg'):
            cv.circle(cx, cy, size * 0.485, fill=band['bg'])
        if band.get('border', True):
            cv.circle(cx, cy, size * 0.485, outline=band['ink'], width=max(1.2, size * 0.0016))
            cv.circle(cx, cy, size * 0.398, outline=band['ink'], width=max(1.2, size * 0.0016))
    nf = cv.M(size * 0.0125, 600) if numbers else None
    for (m, d, poly, seed) in wheel_cells(jitter, r_in, r_out):
        pts = [tr(p) for p in poly]
        if outline_only:
            cv.line(pts + [pts[0]], outline_only[0], outline_only[1], caps=False)
            continue
        c = fill_of(m, d, doy_of(m, d))
        if c is None:
            continue
        cv.poly(pts, fill=c, outline=gap, width=gap_w)
        if numbers:
            x, y = tr(seed)
            cv.text(x, y, str(d), nf, numbers['light'] if lum(c) < 0.62 else numbers['dark'], anchor='mm')
    if band:
        if band.get('dots', True):
            n = 120
            for i in range(n):
                a = rot + i / n * 2 * math.pi
                cv.circle(cx + size * 0.462 * math.cos(a), cy + size * 0.462 * math.sin(a), size * 0.0022, fill=band['ink'])
        if band.get('months', True):
            f = cv.F(size * 0.027, 600, opsz=36, soft=0)
            for m in range(12):
                mid = math.degrees(rot) - 90 + m * 30
                cv.arc_text(cx, cy, size * 0.4215, MONTHS[m], f, band['ink'], mid, tracking=size * 0.003)
                a = rot + math.radians(-90 + m * 30 + 15)
                cv.circle(cx + size * 0.4215 * math.cos(a), cy + size * 0.4215 * math.sin(a), size * 0.004, fill=band['ink'])


def draw_grid(cv, x, y, cell, gap, color_of, r=0.26, months=range(1, 13), rows=31, empty=None):
    """Year in pixels: one column per month, one row per day. color_of(m, d, doy) -> colour or None."""
    for ci, m in enumerate(months):
        for d in range(1, rows + 1):
            if d > MONTH_DAYS[m - 1]:
                continue
            c = color_of(m, d, doy_of(m, d))
            if c is None:
                c = empty
            if c is None:
                continue
            x0 = x + ci * (cell + gap); y0 = y + (d - 1) * (cell + gap)
            cv.rect(x0, y0, x0 + cell, y0 + cell, fill=c, r=cell * r)
    return len(list(months)) * (cell + gap) - gap, rows * (cell + gap) - gap


# ---------------------------------------------------------------------------
# Cat (Tusche)
# ---------------------------------------------------------------------------

_cats = {}


def cat(name, body=INK, line=PAPER, flip=False):
    """Tusche cat as RGBA, cropped, ground shadow removed, recoloured."""
    key = (name, body, line, flip)
    if key not in _cats:
        im = Image.open(f'{HERE}/cats/{name}.png').convert('RGBA')
        a = im.getchannel('A').point(lambda v: 0 if v < 40 else v)
        g = im.convert('L').point(lambda v: 0 if v < 110 else 255).filter(ImageFilter.GaussianBlur(0.6))
        rgb = ImageOps.colorize(g, black=body, white=line)
        rgb.putalpha(a)
        rgb = rgb.crop(a.getbbox())
        if flip:
            rgb = ImageOps.mirror(rgb)
        _cats[key] = rgb
    return _cats[key]


# ---------------------------------------------------------------------------
# Phone
# ---------------------------------------------------------------------------

def rounded_mask(size, radius):
    m = Image.new('L', size, 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, size[0] - 1, size[1] - 1], radius=radius, fill=255)
    return m


def phone_img(screen, bezel=(20, 20, 24), rim=(74, 74, 82), island=True):
    """screen: Cv (430 x 932 units) or RGB image at SS resolution. Returns RGBA at SS resolution."""
    scr = screen.img if isinstance(screen, Cv) else screen
    sw, sh = scr.size
    bez = int(sw * 0.036)
    rad = int(sw * 0.15)
    pw, ph = sw + bez * 2, sh + bez * 2
    im = Image.new('RGBA', (pw, ph), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([0, 0, pw - 1, ph - 1], radius=rad + bez, fill=bezel + (255,))
    d.rounded_rectangle([2, 2, pw - 3, ph - 3], radius=rad + bez - 2, outline=rim + (255,), width=max(2, int(sw * 0.004)))
    im.paste(scr.convert('RGB'), (bez, bez), rounded_mask((sw, sh), rad))
    if island:
        iw, ih = int(sw * 0.29), int(sw * 0.085)
        ix, iy = (pw - iw) // 2, bez + int(sw * 0.03)
        d.rounded_rectangle([ix, iy, ix + iw, iy + ih], radius=ih // 2, fill=(8, 8, 10, 255))
    return im


def status_bar(cv, ink=INK, ox=0, oy=0, s=1, w=None):
    """iOS status bar. Default: on a 430 wide screen canvas; ox, oy, s place it elsewhere."""
    w = cv.w if w is None else w
    X = lambda v: ox + v * s
    Y = lambda v: oy + v * s
    cv.text(X(56), Y(30), '9:41', cv.M(17 * s, 700), ink, anchor='lm')
    x = w - 34
    cv.rect(X(x - 27), Y(23), X(x), Y(36), outline=ink, width=1.3 * s, r=4 * s)
    cv.rect(X(x - 25), Y(25), X(x - 5), Y(34), fill=ink, r=2.5 * s)
    cv.rect(X(x + 1.5), Y(27), X(x + 3.5), Y(32), fill=ink, r=1 * s)
    wx, wy = x - 42, 36
    for r in (12, 8, 4):
        cv.arc(X(wx), Y(wy), r * s, 225, 315, ink, 2.4 * s)
    sx = x - 80
    for i in range(4):
        hh = 4 + i * 2.8
        cv.rect(X(sx + i * 5.5), Y(36 - hh), X(sx + i * 5.5 + 3.5), Y(36), fill=ink, r=1 * s)


def lens_phone(cv, inner, cx, cy, wpx, shadow=(50, 36, 0.3, (40, 30, 20)), ink=INK):
    """A phone whose screen shows the part of `inner` (same size canvas as cv) that lies behind it."""
    hpx = wpx * 932 / 430
    s = wpx / 430
    status_bar(inner, ink, cx - wpx / 2, cy - hpx / 2, s, w=430)
    k = cv.k
    box = [int(round(v * k)) for v in (cx - wpx / 2, cy - hpx / 2, cx + wpx / 2, cy + hpx / 2)]
    ph = phone_img(inner.img.crop(box))
    cv.paste(ph, cx, cy, anchor='mm', shadow=shadow)
    return cx - wpx / 2, cy - hpx / 2, cx + wpx / 2, cy + hpx / 2


def smooth(pts, n=14):
    """Catmull-Rom through pts."""
    out = []
    P = [pts[0]] + list(pts) + [pts[-1]]
    for i in range(1, len(P) - 2):
        p0, p1, p2, p3 = P[i - 1], P[i], P[i + 1], P[i + 2]
        for j in range(n):
            t = j / n
            out.append(tuple(0.5 * ((2 * p1[a]) + (-p0[a] + p2[a]) * t + (2 * p0[a] - 5 * p1[a] + 4 * p2[a] - p3[a]) * t * t +
                                    (-p0[a] + 3 * p1[a] - 3 * p2[a] + p3[a]) * t ** 3) for a in (0, 1)))
    out.append(pts[-1])
    return out


def card_img(cv_card, radius):
    """Turn an opaque canvas into an RGBA card with rounded corners (for rotated pasting)."""
    im = cv_card.img.convert('RGBA')
    im.putalpha(rounded_mask(im.size, int(radius * cv_card.k)))
    return im


def rot_square(cv, cx, cy, size, deg, fill, r=0.24):
    """A rounded square rotated by deg."""
    k = cv.k
    s = int(size * k)
    tile = Image.new('RGBA', (s, s), (0, 0, 0, 0))
    ImageDraw.Draw(tile).rounded_rectangle([0, 0, s - 1, s - 1], radius=s * r, fill=tuple(fill[:3]) + (255,))
    cv.paste(tile, cx, cy, anchor='mm', rot=deg)


def pair_row(cv, cx, y, k, left, lsub, lc, right, rsub, rc, ink=INK, muted=MUTED, dots=3, dot_off=None, chip_outline=None):
    """One 'what goes together' row: label, chip, line, chip, label. k scales everything."""
    chip = 44 * k
    half = 78 * k
    f1, f2 = cv.M(26 * k, 600), cv.M(21 * k, 500)
    xl, xr = cx - half - chip, cx + half
    cv.rect(xl, y, xl + chip, y + chip, fill=lc, r=chip * 0.28, outline=chip_outline, width=1.5 * k if chip_outline else 0)
    cv.rect(xr, y, xr + chip, y + chip, fill=rc, r=chip * 0.28, outline=chip_outline, width=1.5 * k if chip_outline else 0)
    x0, x1 = xl + chip + 10 * k, xr - 10 * k
    n = 24
    for i in range(n):
        c = mix(lc, rc, (i + 0.5) / n)
        cv.line([(x0 + (x1 - x0) * i / n, y + chip * 0.36), (x0 + (x1 - x0) * (i + 1) / n + 0.6, y + chip * 0.36)], c, 5 * k, caps=i in (0, n - 1))
    for i in range(3):
        col = ink if i < dots else (dot_off or mix(ink, PAPER, 0.8))
        cv.circle(cx + (i - 1) * 13 * k, y + chip * 0.78, 4 * k, fill=col)
    cv.text(xl - 20 * k, y + chip * 0.3, left, f1, ink, anchor='rm')
    cv.text(xl - 20 * k, y + chip * 0.3 + 31 * k, lsub, f2, muted, anchor='rm')
    cv.text(xr + chip + 20 * k, y + chip * 0.3, right, f1, ink, anchor='lm')
    cv.text(xr + chip + 20 * k, y + chip * 0.3 + 31 * k, rsub, f2, muted, anchor='lm')


def vgrad(size, top, bottom):
    g = Image.linear_gradient('L').resize(size)
    return Image.composite(Image.new('RGB', size, bottom), Image.new('RGB', size, top), g)


def noise_blob(cx, cy, r, seed, rough=0.12, n=140, squash=1.0):
    """An irregular closed blob outline."""
    rnd = random.Random(seed)
    hs = [(rnd.uniform(0, 6.28), rnd.uniform(0.3, 1.0) / (i + 1.5)) for i in range(7)]
    pts = []
    for i in range(n):
        a = i / n * 2 * math.pi
        rr = 1 + rough * sum(amp * math.sin((j + 2) * a + ph) for j, (ph, amp) in enumerate(hs))
        pts.append((cx + r * rr * math.cos(a), cy + r * rr * math.sin(a) * squash))
    return pts


# ---------------------------------------------------------------------------
# Watercolour
# ---------------------------------------------------------------------------

def splotch(cv, cx, cy, r, color, seed, squash=1.0, rough=0.10, layers=5, strength=0.26, edge=True):
    """A watercolour blob, multiplied onto the canvas."""
    k = cv.k
    rnd = random.Random(seed)
    half = int(r * 1.5 * k)
    size = (half * 2, half * 2)
    paint = Image.new('RGBA', size, tuple(color) + (0,))
    for j in range(layers):
        lay = Image.new('RGBA', size, tuple(color) + (0,))
        rr = r * (1 - 0.085 * j) * rnd.uniform(0.96, 1.04) * k
        pts = noise_blob(half + rnd.uniform(-1, 1) * r * 0.05 * k, half + rnd.uniform(-1, 1) * r * 0.05 * k, rr, seed * 13 + j,
                         rough=rough + 0.035 * j, squash=squash)
        ImageDraw.Draw(lay).polygon(pts, fill=tuple(color) + (int(255 * strength),))
        if edge and j == 0:
            ImageDraw.Draw(lay).line(pts + [pts[0]], fill=tuple(mix(color, (40, 30, 60), 0.25)) + (120,), width=max(2, int(r * 0.022 * k)))
        paint = Image.alpha_composite(paint, lay)
    paint = paint.filter(ImageFilter.GaussianBlur(max(1.2, r * 0.012 * k)))
    a = paint.getchannel('A')
    grain = Image.effect_noise(size, 46).filter(ImageFilter.GaussianBlur(1.3 * k)).point(lambda v: 205 + int(v * 50 / 255))
    cloud = Image.effect_noise((max(4, size[0] // 48), max(4, size[1] // 48)), 70).resize(size, Image.BICUBIC).point(lambda v: 150 + int(v * 105 / 255))
    a = ImageChops.multiply(ImageChops.multiply(a, grain), cloud)
    paint.putalpha(a)
    tile = Image.new('RGB', size, (255, 255, 255))
    tile.paste(paint, (0, 0), paint)
    x0, y0 = int(cx * k) - half, int(cy * k) - half
    # clip to canvas
    bx0, by0 = max(0, x0), max(0, y0)
    bx1, by1 = min(cv.img.width, x0 + size[0]), min(cv.img.height, y0 + size[1])
    if bx1 <= bx0 or by1 <= by0:
        return
    tile = tile.crop((bx0 - x0, by0 - y0, bx1 - x0, by1 - y0))
    region = cv.img.crop((bx0, by0, bx1, by1))
    cv.img.paste(ImageChops.multiply(region, tile), (bx0, by0))


def splatter(cv, cx, cy, spread, color, seed, n=14, rmax=20):
    rnd = random.Random(seed)
    for i in range(n):
        a = rnd.uniform(0, 6.28)
        d = spread * (0.75 + rnd.random() ** 2 * 0.7)
        splotch(cv, cx + d * math.cos(a), cy + d * math.sin(a), rnd.uniform(4, rmax), color, seed * 7 + i, rough=0.2, layers=2, strength=0.42, edge=False)


def paper_grain(cv, lo=246):
    g = Image.effect_noise(cv.img.size, 30).filter(ImageFilter.GaussianBlur(1.2)).point(lambda v: lo + int(v * (255 - lo) / 255))
    cv.img.paste(ImageChops.multiply(cv.img, Image.merge('RGB', (g, g, g))))


def painted_cat(name, dabs, **kw):
    """Cat with paint dabs clipped to its silhouette. dabs: (fx, fy, fr, colour, seed) in fractions of the cat size."""
    im = cat(name, **kw).copy()
    w, h = im.size
    over = Image.new('RGBA', im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(over)
    for fx, fy, fr, col, seed in dabs:
        d.polygon(noise_blob(fx * w, fy * h, fr * w, seed, rough=0.22), fill=tuple(col) + (235,))
    over.putalpha(ImageChops.multiply(over.getchannel('A'), im.getchannel('A')))
    return Image.alpha_composite(im, over)


def glow_layer(cv, layer, blur=18, strength=0.9):
    """Composite a transparent layer with a soft glow around everything on it."""
    im = layer.img
    g = im.convert('RGBa').filter(ImageFilter.GaussianBlur(blur * cv.k)).convert('RGBA')
    if strength < 1:
        g.putalpha(g.getchannel('A').point(lambda v: int(v * strength)))
    cv.img.paste(g, (0, 0), g)
    cv.img.paste(g, (0, 0), g)
    cv.img.paste(im, (0, 0), im)


def rot_ellipse(cx, cy, rx, ry, deg, n=160, a0=0, a1=360):
    c, s = math.cos(math.radians(deg)), math.sin(math.radians(deg))
    pts = []
    for i in range(n + 1):
        t = math.radians(a0 + (a1 - a0) * i / n)
        x, y = rx * math.cos(t), ry * math.sin(t)
        pts.append((cx + x * c - y * s, cy + x * s + y * c))
    return pts
