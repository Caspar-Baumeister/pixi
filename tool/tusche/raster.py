"""Rasterises draw lists from dump.js with Pillow.
   python3 raster.py sheet <in.json> <out.png> [cols] [cell]     contact sheet on paper colour
   python3 raster.py single <in.json> <out.png> <size> [bg]      first frame only, transparent unless bg given
   python3 raster.py assets <in.json> <cats dir>                 <id>_still.png (420) and badges/<id>.png (360, fitted into a circle)
"""
import json, sys
from PIL import Image, ImageDraw

SS = 3

def hexrgb(h):
    h = h.lstrip('#'); return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))

def render(ops, size, bg=None):
    k = size / 400.0 * SS
    img = Image.new('RGBA', (size * SS, size * SS), (0, 0, 0, 0) if bg is None else hexrgb(bg) + (255,))
    for op in ops:
        pts = [(x * k, y * k) for x, y in op['pts']]
        layer = Image.new('RGBA', img.size, (0, 0, 0, 0)); d = ImageDraw.Draw(layer)
        if op['fill'] and op['closed'] and len(pts) > 2:
            d.polygon(pts, fill=hexrgb(op['fill']) + (int(255 * max(0, min(1, op['alpha']))),))
        if op['stroke'] and op['width'] > 0:
            w = max(1, int(round(op['width'] * k))); col = hexrgb(op['stroke']) + (int(255 * max(0, min(1, op['o']))),)
            line = pts + [pts[0]] if op['closed'] else pts
            d.line(line, fill=col, width=w, joint='curve')
            r = w / 2.0
            for x, y in line: d.ellipse((x - r, y - r, x + r, y + r), fill=col)
        img = Image.alpha_composite(img, layer)
    return img.resize((size, size), Image.LANCZOS)

def fit_circle(ops, size, fill=0.9):
    """Scale and centre the drawing (without ground shadow) so it fits inside the inscribed circle."""
    import math
    body = [op for op in ops if not op['id'].startswith('shadow')]
    xs = [x for op in body for x, _ in op['pts']]; ys = [y for op in body for _, y in op['pts']]
    cx, cy = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2
    far = max(math.hypot(x - cx, y - cy) for op in body for x, y in op['pts'])
    k = min(1.6, fill * 200 / far)
    out = []
    for op in body:
        q = dict(op); q['pts'] = [((x - cx) * k + 200, (y - cy) * k + 200) for x, y in op['pts']]; q['width'] = op['width'] * k
        out.append(q)
    return out

mode, src, dst = sys.argv[1], sys.argv[2], sys.argv[3]
data = json.load(open(src))
if mode == 'assets':
    import os
    os.makedirs(os.path.join(dst, 'badges'), exist_ok=True)
    for fr in data:
        render(fr['ops'], 420).save(os.path.join(dst, fr['id'] + '_still.png'))
        render(fit_circle(fr['ops'], 360), 360).save(os.path.join(dst, 'badges', fr['id'] + '.png'))
    print(len(data), 'stills and badges')
    if len(sys.argv) > 4:   # native launch screen shows the same picture as the splash (wave still)
        wave = [fr for fr in data if fr['id'] == 'wave'][0]
        for name, size in (('LaunchImage.png', 200), ('LaunchImage@2x.png', 400), ('LaunchImage@3x.png', 600)):
            render(wave['ops'], size).save(os.path.join(sys.argv[4], name))
        print('launch images')
elif mode == 'single':
    size = int(sys.argv[4]); bg = sys.argv[5] if len(sys.argv) > 5 else None
    render(data[0]['ops'], size, bg).save(dst)
else:
    cols = int(sys.argv[4]) if len(sys.argv) > 4 else 6
    cell = int(sys.argv[5]) if len(sys.argv) > 5 else 220
    rows = (len(data) + cols - 1) // cols
    sheet = Image.new('RGB', (cols * cell, rows * cell), hexrgb('#FAF9F6'))
    for i, fr in enumerate(data):
        im = render(fr['ops'], cell, '#FAF9F6').convert('RGB')
        sheet.paste(im, ((i % cols) * cell, (i // cols) * cell))
    sheet.save(dst)
