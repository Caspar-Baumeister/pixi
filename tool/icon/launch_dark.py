"""Makes the dark launch image from the light one: every pixel is a mix of paper
and amber, so the same share of amber goes over espresso. The tick stays white.
Run from the repo root: python3 tool/icon/launch_dark.py (needs Pillow)"""
from PIL import Image

D = 'ios/Runner/Assets.xcassets/LaunchImage.imageset/'
PAPER, NIGHT = (250, 246, 240), (23, 20, 18)

for s in ('', '@2x', '@3x'):
    im = Image.open(D + f'LaunchImage{s}.png').convert('RGB')
    w, h = im.size
    px = im.load()
    amber = px[w // 2, int(h * .62)]      # inside the disc, below the tick
    for y in range(h):
        for x in range(w):
            if ((x - w / 2) ** 2 + (y - h / 2) ** 2) ** .5 < w * .14:
                continue
            c = px[x, y]
            t = min(1, max(0, (PAPER[2] - c[2]) / (PAPER[2] - amber[2])))
            px[x, y] = tuple(round(n + (a - n) * t) for n, a in zip(NIGHT, amber))
    im.save(D + f'LaunchImageDark{s}.png')
    print(s, amber)
