"""Data and small text helpers shared by all concepts."""
from lib import *
from screens import *

MOOD_DATA = gen_year(11)
SLEEP_DATA = gen_linked(MOOD_DATA, 5, levels=5, strength=0.7)
TRAIN_DATA = gen_linked(SLEEP_DATA, 9, levels=4, strength=0.6)


def headline(cv, x, y, s, size=168, fill=INK, align='l', wght=620, lh=1.0):
    return cv.mtext(x, y, s, cv.F(size, wght), fill, align=align, lh=lh)


def sub(cv, x, y, s, size=50, fill=MUTED, align='l', wght=540):
    return cv.mtext(x, y, s, cv.M(size, wght), fill, align=align, lh=1.32)


def caps(cv, x, y, s, size=30, fill=(255, 255, 255), anchor='la', wght=600, tr=None):
    return cv.text(x, y, s.upper(), cv.M(size, wght), fill, anchor=anchor, tracking=size * 0.22 if tr is None else tr)


def stat(cv, x, y, num, label, fill=(255, 255, 255), size=150):
    cv.text(x, y, num, cv.M(size, 250), fill, anchor='ls')
    caps(cv, x + 4, y + 30, label, 26, mix(fill, (0, 0, 0), 0.4))


def moon(cv, cx, cy, r, catname='stretch', ch=None, color=hx('F6F1E4')):
    g = Cv(cv.w, cv.h, None)
    g.circle(cx, cy, r * 1.25, fill=with_a(color, 0.5))
    cv.comp(g, blur=r * 0.35)
    cv.circle(cx, cy, r, fill=color)
    cv.paste(cat(catname), cx - r * 0.03, cy + r * 0.62, h=ch or r * 1.25, anchor='mb')
