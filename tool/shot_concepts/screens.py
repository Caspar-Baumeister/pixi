"""Simplified Pixi app screens, drawn from scratch on a 430 x 932 unit canvas."""
from lib import *

MOOD = dict(name='Mood', levels=[hx('3F3B6E'), hx('8A86B3'), hx('CBC2EC'), hx('9A7BE3'), hx('E4A3D6')],
            labels=['Stormy', 'Grey', 'Calm', 'Good', 'Radiant'])
SLEEP = dict(name='Sleep', levels=[hx('ECE8F1'), hx('B9BFDC'), hx('7E8AC2'), hx('465298'), hx('1F2553')],
             labels=['Lay awake', 'Restless', 'Okay', 'Restful', 'Like a rock'])
TRAIN = dict(name='Training', levels=[hx('E7EDE2'), hx('B9D5A6'), hx('74AE66'), hx('3A7D44')],
             labels=['Couch day', 'Walk', 'Workout', 'Beast mode'])

# the pairs shown on the real statistics screen
PAIRS = [
    ('Radiant', 'Mood', MOOD['levels'][4], 'Like a rock', 'Sleep', SLEEP['levels'][4], 3),
    ('Like a rock', 'Sleep', SLEEP['levels'][4], 'Beast mode', 'Training', TRAIN['levels'][3], 3),
    ('Good', 'Mood', MOOD['levels'][3], 'Restful', 'Sleep', SLEEP['levels'][3], 3),
    ('Stormy', 'Mood', MOOD['levels'][0], 'Lay awake', 'Sleep', SLEEP['levels'][0], 3),
    ('Restful', 'Sleep', SLEEP['levels'][3], 'Workout', 'Training', TRAIN['levels'][2], 2),
    ('Stormy', 'Mood', MOOD['levels'][0], 'Couch day', 'Training', TRAIN['levels'][0], 2),
]


def screen_home(wpx, pal, data, paper=PAPER, ink=INK, days_logged='350', streak='20'):
    cv = Cv(430, 932, paper, wpx / 430)
    status_bar(cv, ink)
    cv.rect(26, 78, 60, 112, fill=mix(paper, ink, 0.05), r=11)
    for i in range(2):
        for j in range(2):
            cv.rect(36 + i * 8, 88 + j * 8, 42 + i * 8, 94 + j * 8, fill=ink, r=1.5)
    cv.text(215, 90, pal['name'], cv.F(21, 600), ink, anchor='mm')
    cv.text(215, 110, '2026', cv.M(11, 600), MUTED, anchor='mm')
    cv.rect(370, 78, 404, 112, fill=mix(paper, ink, 0.05), r=11)
    for j in range(3):
        cv.line([(379, 89 + j * 6), (395, 89 + j * 6)], ink, 1.6)
    cell, gap = 18.2, 4
    gx, gy = 62, 150
    f = cv.M(9.5, 700)
    for i, ch in enumerate('JFMAMJJASOND'):
        cv.text(gx + i * (cell + gap) + cell / 2, gy - 12, ch, f, MUTED, anchor='mm')
    for d in (1, 5, 10, 15, 20, 25, 30):
        cv.text(gx - 12, gy + (d - 1) * (cell + gap) + cell / 2, str(d), f, MUTED, anchor='mm')
    draw_grid(cv, gx, gy, cell, gap, lambda m, d, doy: pal['levels'][data[doy]] if data[doy] is not None else None,
              empty=mix(paper, ink, 0.07))
    lx = 346
    n = len(pal['levels'])
    for i in range(n):
        yy = 560 + i * 26
        cv.rect(lx, yy, lx + 13, yy + 13, fill=pal['levels'][n - 1 - i], r=3.5)
        cv.text(lx + 20, yy + 6.5, pal['labels'][n - 1 - i], cv.M(11, 600), mix(ink, paper, 0.3), anchor='lm')
    cv.text(lx, 716, days_logged, cv.F(24, 620), ink, anchor='ls')
    cv.text(lx, 732, 'days logged', cv.M(10.5, 600), MUTED, anchor='ls')
    cv.text(lx, 774, streak, cv.F(24, 620), ink, anchor='ls')
    cv.text(lx, 790, 'Streak', cv.M(10.5, 600), MUTED, anchor='ls')
    cv.rect(24, 852, 196, 902, fill=ink, r=25)
    cv.text(110, 877, 'How was yesterday?', cv.M(12.5, 700), paper, anchor='mm')
    for i in range(3):
        cx = 240 + i * 62
        cv.circle(cx, 877, 25, fill=(255, 255, 255), outline=mix(paper, ink, 0.1), width=1)
        if i == 0:
            cv.circle(cx, 877, 8, outline=ink, width=2)
        elif i == 1:
            cv.line([(cx - 9, 882), (cx - 3, 875), (cx + 2, 879), (cx + 9, 871)], ink, 2)
        else:
            cv.line([(cx, 885), (cx, 870)], ink, 2); cv.line([(cx - 5, 875), (cx, 869), (cx + 5, 875)], ink, 2)
    return cv


def screen_wheel(wpx, pal, data, paper=PAPER, ink=INK, catname='stretch'):
    cv = Cv(430, 932, paper, wpx / 430)
    status_bar(cv, ink)
    cv.text(215, 96, pal['name'] + ' 2026', cv.F(21, 600), ink, anchor='mm')
    cv.line([(34, 96), (48, 96)], ink, 2); cv.line([(40, 90), (34, 96), (40, 102)], ink, 2)
    draw_wheel(cv, 215, 430, 410, lambda m, d, doy: pal['levels'][data[doy]], gap=paper,
               band=dict(bg=(255, 255, 255), ink=ink))
    cv.circle(215, 430, 410 * 0.135, fill=paper, outline=ink, width=0.8)
    cv.paste(cat(catname), 215, 430 + 36, h=74, anchor='mb')
    n = len(pal['levels'])
    tot = sum(cv.tw(l, cv.M(12, 600)) + 36 for l in pal['labels'])
    x = 215 - tot / 2
    for i in range(n):
        cv.rect(x, 690, x + 14, 704, fill=pal['levels'][i], r=4)
        x += 20
        x += cv.text(x, 697, pal['labels'][i], cv.M(12, 600), mix(ink, paper, 0.3), anchor='lm') + 16
    cv.rect(140, 780, 290, 832, fill=ink, r=26)
    cv.text(215, 806, 'Share', cv.M(15, 700), paper, anchor='mm')
    return cv


def screen_links(wpx, pairs=PAIRS, paper=PAPER, ink=INK, statement='Restful nights and radiant days show up together.',
                 accent=hx('9A7BE3')):
    cv = Cv(430, 932, paper, wpx / 430)
    status_bar(cv, ink)
    cv.text(215, 92, 'Statistics', cv.F(19, 600), ink, anchor='mm')
    cv.line([(30, 92), (44, 92)], ink, 2); cv.line([(36, 86), (30, 92), (36, 98)], ink, 2)
    cv.text(28, 142, 'What goes together', cv.F(25, 620), ink, anchor='ls')
    cv.mtext(28, 154, 'Colours that show up on the same days\nfar more often than chance.', cv.M(13, 520), MUTED, lh=1.35)
    y0 = 208
    rows = len(pairs)
    cv.shadow(22, y0, 408, y0 + rows * 62 + 26, 26, blur=14, dy=6, alpha=0.10)
    cv.rect(22, y0, 408, y0 + rows * 62 + 26, fill=(255, 255, 255), r=26)
    for i, p in enumerate(pairs):
        pair_row(cv, 215, y0 + 24 + i * 62, 0.52, p[0], p[1], p[2], p[3], p[4], p[5], ink=ink, dots=p[6],
                 chip_outline=mix(paper, ink, 0.08))
    y1 = y0 + rows * 62 + 50
    cv.shadow(22, y1, 408, y1 + 132, 26, blur=14, dy=6, alpha=0.10)
    cv.rect(22, y1, 408, y1 + 132, fill=(255, 255, 255), r=26)
    cv.text(44, y1 + 34, 'WHAT GOES TOGETHER', cv.M(11, 700), accent, anchor='ls', tracking=0.6)
    cv.mtext(44, y1 + 46, cv.wrap(statement, cv.F(21, 600), 340), cv.F(21, 600), ink, lh=1.2)
    y2 = y1 + 156
    cv.text(28, y2 + 28, 'Mood', cv.F(25, 620), ink, anchor='ls')
    cv.rect(22, y2 + 46, 408, 960, fill=(255, 255, 255), r=26)
    cv.text(44, y2 + 78, 'Per month', cv.M(12, 600), MUTED, anchor='ls')
    hs = [0.5, 0.55, 0.62, 0.6, 0.7, 0.78, 0.74, 0.95, 0.7, 0.66, 0.6, 0.58]
    for i, hgt in enumerate(hs):
        x = 46 + i * 29.5
        cv.rect(x, 932 - 20 - hgt * 110 if False else y2 + 200 - hgt * 100, x + 21, y2 + 200, fill=mix(accent, (255, 255, 255), 0.0 if i == 7 else 0.5), r=5)
    return cv


def screen_checkin(wpx, pal, paper=PAPER, ink=INK, sel=3, catname='stretch'):
    cv = Cv(430, 932, paper, wpx / 430)
    status_bar(cv, ink)
    cv.circle(48, 96, 17, fill=(255, 255, 255))
    cv.line([(42, 90), (54, 102)], ink, 1.8); cv.line([(54, 90), (42, 102)], ink, 1.8)
    cv.rect(84, 94, 330, 98, fill=mix(paper, ink, 0.08), r=2)
    cv.rect(84, 94, 150, 98, fill=ink, r=2)
    cv.circle(215, 300, 120, fill=mix(paper, pal['levels'][3], 0.18))
    cv.paste(cat(catname), 215, 400, h=220, anchor='mb')
    cv.text(34, 478, 'Good morning.', cv.M(13, 560), MUTED, anchor='ls')
    cv.text(34, 514, 'How was your mood?', cv.F(27, 620), ink, anchor='ls')
    cv.rect(34, 534, 118, 562, fill=mix(paper, ink, 0.06), r=14); cv.text(76, 548, 'Yesterday', cv.M(11.5, 650), ink, anchor='mm')
    cv.rect(126, 534, 190, 562, fill=ink, r=14); cv.text(158, 548, 'Today', cv.M(11.5, 650), paper, anchor='mm')
    n = len(pal['levels'])
    for i in range(n):
        cx = 62 + i * (306 / (n - 1))
        if i == sel:
            cv.circle(cx, 628, 31, outline=ink, width=2.4)
        cv.circle(cx, 628, 25, fill=pal['levels'][i])
        cv.text(cx, 676, pal['labels'][i], cv.M(11.5, 650 if i == sel else 520), ink if i == sel else MUTED, anchor='mm')
    return cv
