"""Printable templates for 2027 as SVG: year calendar, year habit tracker, year circle.

Units are tenths of a millimetre, so A4 is 2100 x 2970 and US Letter 2159 x 2794.
pdfs() prints them to PDF with headless Chrome.
"""
import calendar, datetime, math, os, subprocess, tempfile

YEAR = 2027
INK, SOFT, MUTED, FAINT, LINE, CREAM, AMBER, AMBER_D = '#2A2521', '#6B625A', '#91877C', '#C2B8AB', '#D8CFC2', '#FAF6F0', '#E9A13B', '#A2631A'
SERIF = "Fraunces, Georgia, 'Times New Roman', serif"
SANS = "Manrope, Helvetica, Arial, sans-serif"
PAGES = {'a4': (2100, 2970), 'letter': (2159, 2794)}

L = {
    'en': dict(months=['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'],
               wd=['M', 'T', 'W', 'T', 'F', 'S', 'S'], wk='Wk', cal='Year calendar', tracker='Habit tracker', circle='My year circle',
               habit='My habit', how='One box per day. Colour it when you did it.', total='Total', key='Key', done='Done', half='A little', off='Day off',
               credit='Free template from Pixi, the habit tracker with the year circle. caspar-baumeister.github.io/pixi',
               goals='Three things I want from 2027', circle_how='Start with 1 January at the top and go clockwise. Each month starts on the outer ring.'),
    'de': dict(months=['Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', 'August', 'September', 'Oktober', 'November', 'Dezember'],
               wd=['M', 'D', 'M', 'D', 'F', 'S', 'S'], wk='KW', cal='Jahreskalender', tracker='Habit Tracker', circle='Mein Jahreskreis',
               habit='Meine Gewohnheit', how='Ein Feld pro Tag. Mal es aus, wenn du es gemacht hast.', total='Summe', key='Legende', done='Gemacht', half='Ein bisschen', off='Pause',
               credit='Kostenlose Vorlage von Pixi, dem Habit Tracker mit Jahreskreis. caspar-baumeister.github.io/pixi',
               goals='Drei Dinge, die ich mir für 2027 vornehme', circle_how='Der 1. Januar steht oben, dann geht es im Uhrzeigersinn. Jeder Monat beginnt im äußeren Ring.'),
}


def easter(y):
    a, b, c = y % 19, y // 100, y % 100
    d, e = b // 4, b % 4
    g = (8 * b + 13) // 25
    h = (19 * a + b - d - g + 15) % 30
    i, k = c // 4, c % 4
    l = (32 + 2 * e + 2 * i - h - k) % 7
    m = (a + 11 * h + 19 * l) // 433
    n = (h + l - 7 * m + 90) // 25
    p = (h + l - 7 * m + 33 * n + 19) % 32
    return datetime.date(y, n, p)


def holidays_de(y=YEAR):
    """Public holidays that apply in all German states."""
    e = easter(y)
    d = datetime.timedelta
    return [(datetime.date(y, 1, 1), 'Neujahr'), (e - d(2), 'Karfreitag'), (e + d(1), 'Ostermontag'), (datetime.date(y, 5, 1), 'Tag der Arbeit'),
            (e + d(39), 'Christi Himmelfahrt'), (e + d(50), 'Pfingstmontag'), (datetime.date(y, 10, 3), 'Tag der Deutschen Einheit'),
            (datetime.date(y, 12, 25), '1. Weihnachtstag'), (datetime.date(y, 12, 26), '2. Weihnachtstag')]


def _svg(w, h, body, label, cls='tpl'):
    return f'<svg class="{cls}" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}" role="img" aria-label="{label}">' + ''.join(body) + '</svg>'


def _txt(x, y, s, size, fill=INK, weight=500, family=SANS, anchor='start', extra=''):
    return f'<text x="{x:.1f}" y="{y:.1f}" font-family="{family}" font-size="{size}" font-weight="{weight}" fill="{fill}" text-anchor="{anchor}"{extra}>{s}</text>'


def _credit(w, h, lang):
    return _txt(w / 2, h - 95, L[lang]['credit'], 26, MUTED, 500, anchor='middle')


def calendar_svg(lang='en', page='a4', sunday_first=False, holidays=None):
    """All twelve months of 2027 on one page."""
    t = L[lang]
    w, h = PAGES[page]
    mx, top = 150, 150
    hol = {d: n for d, n in (holidays or [])}
    p = [f'<rect width="{w}" height="{h}" fill="#fff"/>',
         _txt(mx, top + 150, str(YEAR), 190, INK, 600, SERIF),
         _txt(w - mx, top + 150, t['cal'], 60, SOFT, 500, SERIF, 'end'),
         f'<line x1="{mx}" y1="{top + 205}" x2="{w - mx}" y2="{top + 205}" stroke="{INK}" stroke-width="5"/>']
    weeks = not sunday_first
    cols = 8 if weeks else 7
    gx = 95
    mw = (w - 2 * mx - 2 * gx) / 3
    grid_top = top + 290
    foot = 330 if hol else 210
    mh = (h - grid_top - foot) / 4
    cw = mw / cols
    rh = (mh - 150) / 7
    cal = calendar.Calendar(firstweekday=6 if sunday_first else 0)
    wd = t['wd'][-1:] + t['wd'][:-1] if sunday_first else t['wd']
    for m in range(12):
        x0 = mx + (m % 3) * (mw + gx)
        y0 = grid_top + (m // 3) * mh
        p.append(_txt(x0 + (cw if weeks else 0) + 8, y0 + 50, t['months'][m], 56, INK, 600, SERIF))
        hy = y0 + 122
        if weeks:
            p.append(_txt(x0 + cw / 2, hy, t['wk'], 24, FAINT, 700, anchor='middle'))
        for i, d in enumerate(wd):
            we = (i in (0, 6)) if sunday_first else (i >= 5)
            p.append(_txt(x0 + (i + (1 if weeks else 0)) * cw + cw / 2, hy, d, 26, MUTED if we else SOFT, 700, anchor='middle'))
        p.append(f'<line x1="{x0:.1f}" y1="{hy + 20:.1f}" x2="{x0 + mw:.1f}" y2="{hy + 20:.1f}" stroke="{LINE}" stroke-width="2.5"/>')
        for r, week in enumerate(cal.monthdatescalendar(YEAR, m + 1)):
            y = hy + 20 + (r + 1) * rh - rh * .28
            if weeks and any(d.month == m + 1 for d in week):
                p.append(_txt(x0 + cw / 2, y, str(week[0].isocalendar()[1]), 24, FAINT, 600, anchor='middle'))
            for i, d in enumerate(week):
                if d.month != m + 1:
                    continue
                cx = x0 + (i + (1 if weeks else 0)) * cw + cw / 2
                if d in hol:
                    p.append(f'<circle cx="{cx:.1f}" cy="{y - 12:.1f}" r="{min(cw, rh) * .47:.1f}" fill="#FBEBCF"/>')
                    p.append(_txt(cx, y, str(d.day), 34, AMBER_D, 800, anchor='middle'))
                else:
                    we = d.weekday() >= 5
                    p.append(_txt(cx, y, str(d.day), 34, MUTED if we else INK, 500 if we else 600, anchor='middle'))
    if hol:
        items = [f'{d.day}.{d.month}. {n}' for d, n in sorted(hol.items())]
        half = (len(items) + 1) // 2
        fy = h - foot + 80
        p.append(_txt(mx, fy, 'Feiertage in ganz Deutschland', 30, INK, 700))
        p.append(_txt(mx, fy + 52, ',  '.join(items[:half]), 28, SOFT))
        p.append(_txt(mx, fy + 96, ',  '.join(items[half:]), 28, SOFT))
    p.append(_credit(w, h, lang))
    return _svg(w, h, p, f'{t["cal"]} {YEAR}')


def tracker_svg(lang='en', page='a4'):
    """365 boxes for one habit: months are columns, days are rows."""
    t = L[lang]
    w, h = PAGES[page]
    mx, top = 150, 150
    p = [f'<rect width="{w}" height="{h}" fill="#fff"/>',
         _txt(mx, top + 110, f'{t["tracker"]} {YEAR}', 120, INK, 600, SERIF),
         _txt(mx, top + 215, t['habit'] + ':', 40, SOFT, 600),
         f'<line x1="{mx + 400}" y1="{top + 222}" x2="{w - mx}" y2="{top + 222}" stroke="{FAINT}" stroke-width="3"/>',
         _txt(mx, top + 285, t['how'], 30, MUTED)]
    left = mx + 70
    gtop = top + 400
    gbottom = h - 330
    cw = (w - mx - left) / 12
    rh = (gbottom - gtop) / 31
    gap = 12
    for m in range(12):
        x = left + m * cw
        p.append(_txt(x + (cw - gap) / 2, gtop - 28, t['months'][m][:3], 32, INK, 700, anchor='middle'))
        n = calendar.monthrange(YEAR, m + 1)[1]
        for d in range(n):
            y = gtop + d * rh
            wdx = datetime.date(YEAR, m + 1, d + 1).weekday()
            fill = CREAM if wdx >= 5 else '#fff'
            p.append(f'<rect x="{x:.1f}" y="{y:.1f}" width="{cw - gap:.1f}" height="{rh - gap:.1f}" rx="12" fill="{fill}" stroke="{FAINT}" stroke-width="2.5"/>')
            p.append(_txt(x + 12, y + 30, t['wd'][wdx], 20, FAINT, 700))
        ty = gbottom + 20
        p.append(f'<rect x="{x:.1f}" y="{ty:.1f}" width="{cw - gap:.1f}" height="70" rx="12" fill="none" stroke="{INK}" stroke-width="3"/>')
    for d in range(31):
        p.append(_txt(left - 22, gtop + d * rh + (rh - gap) / 2 + 11, str(d + 1), 28, SOFT, 600, anchor='end'))
    p.append(_txt(left - 22, gbottom + 66, t['total'], 24, INK, 700, anchor='end'))
    p.append(_credit(w, h, lang))
    return _svg(w, h, p, f'{t["tracker"]} {YEAR}')


def _pol(cx, cy, r, a):
    return cx + r * math.cos(math.radians(a)), cy + r * math.sin(math.radians(a))


def _cell(cx, cy, r1, r2, a1, a2):
    x1, y1 = _pol(cx, cy, r2, a1); x2, y2 = _pol(cx, cy, r2, a2); x3, y3 = _pol(cx, cy, r1, a2); x4, y4 = _pol(cx, cy, r1, a1)
    return f'M{x1:.1f} {y1:.1f}A{r2} {r2} 0 0 1 {x2:.1f} {y2:.1f}L{x3:.1f} {y3:.1f}A{r1} {r1} 0 0 0 {x4:.1f} {y4:.1f}Z'


RINGS = [8, 7, 6, 6, 5]  # fields per ring in one month, outer ring first


def circle_parts(cx, cy, R, lang, numbers=True, fills=None, stroke=FAINT, sw=2.5, labels=True, uid='yc'):
    """The year circle: twelve sectors, January at the top, 365 fields. fills: {(month, day): colour}."""
    t = L[lang]
    rh = R * .069
    pad = R * .006
    p = []
    for m in range(12):
        a0 = -105 + m * 30 + .9
        a1 = a0 + 30 - 1.8
        n = calendar.monthrange(YEAR, m + 1)[1]
        day = 0
        for k, cap in enumerate(RINGS):
            r2 = R - k * rh
            r1 = r2 - rh + pad * 2
            step = (a1 - a0) / cap
            for i in range(cap):
                if day >= n:
                    break
                day += 1
                b0 = a0 + i * step + .22
                b1 = a0 + (i + 1) * step - .22
                fill = (fills or {}).get((m + 1, day), '#fff')
                p.append(f'<path d="{_cell(cx, cy, r1, r2, b0, b1)}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}" stroke-linejoin="round"/>')
                if numbers:
                    tx, ty = _pol(cx, cy, (r1 + r2) / 2, (b0 + b1) / 2)
                    p.append(_txt(tx, ty + R * .0085, str(day), round(R * .024, 1), MUTED, 600, anchor='middle'))
        if labels:
            lr = R + R * .045
            flip = 0 < ((a0 + a1) / 2) % 360 < 180  # lower half: turn the text so it stays readable
            if flip:
                x1, y1 = _pol(cx, cy, lr + R * .035, a1); x2, y2 = _pol(cx, cy, lr + R * .035, a0)
                d = f'M{x1:.1f} {y1:.1f}A{lr + R * .035:.1f} {lr + R * .035:.1f} 0 0 0 {x2:.1f} {y2:.1f}'
            else:
                x1, y1 = _pol(cx, cy, lr, a0); x2, y2 = _pol(cx, cy, lr, a1)
                d = f'M{x1:.1f} {y1:.1f}A{lr:.1f} {lr:.1f} 0 0 1 {x2:.1f} {y2:.1f}'
            p.append(f'<path id="{uid}{m}" d="{d}" fill="none"/>')
            p.append(f'<text font-family="{SERIF}" font-size="{R * .05:.1f}" font-weight="600" fill="{INK}" letter-spacing="{R * .008:.1f}"><textPath href="#{uid}{m}" startOffset="50%" text-anchor="middle">{t["months"][m].upper()}</textPath></text>')
    return p


def circle_svg(lang='en', page='a4'):
    t = L[lang]
    w, h = PAGES[page]
    mx, top = 150, 150
    R = (w - 2 * mx) / 2 - 95
    cx, cy = w / 2, top + 300 + R * 1.1 + (130 if h > 2900 else 20)
    p = [f'<rect width="{w}" height="{h}" fill="#fff"/>',
         _txt(mx, top + 110, f'{t["circle"]} {YEAR}', 120, INK, 600, SERIF),
         _txt(mx, top + 190, t['circle_how'], 30, MUTED)]
    p += circle_parts(cx, cy, R, lang)
    inner = R - 5 * R * .069
    p.append(_txt(cx, cy - inner * .30, str(YEAR), inner * .42, INK, 600, SERIF, 'middle'))
    p.append(_txt(cx, cy - inner * .06, t['habit'], 34, SOFT, 600, anchor='middle'))
    for i in range(2):
        y = cy + inner * (.12 + i * .17)
        p.append(f'<line x1="{cx - inner * .55:.1f}" y1="{y:.1f}" x2="{cx + inner * .55:.1f}" y2="{y:.1f}" stroke="{FAINT}" stroke-width="3"/>')
    ky = cy + R * 1.1 + (230 if h > 2900 else 150)
    if ky + 60 < h - 170:
        p.append(_txt(mx, ky, t['key'], 40, INK, 700))
        for i, lab in enumerate((t['done'], t['half'], t['off'])):
            x = mx + 250 + i * 520
            p.append(f'<rect x="{x}" y="{ky - 48}" width="64" height="64" rx="12" fill="#fff" stroke="{FAINT}" stroke-width="3"/>')
            p.append(_txt(x + 86, ky, lab, 32, SOFT, 600))
    p.append(_credit(w, h, lang))
    return _svg(w, h, p, f'{t["circle"]} {YEAR}')


def demo_circle_svg(lang='en', size=640, until=(12, 31), colour=AMBER, seed=3, cls='yc-demo', labels=True, gap='#fff', empty='#F6F1EA', digits=1):
    """A small filled year circle for pictures on the website."""
    import random
    rnd = random.Random(seed)
    fills = {}
    for m in range(1, 13):
        for d in range(1, calendar.monthrange(YEAR, m)[1] + 1):
            if (m, d) > until:
                fills[(m, d)] = empty
            else:
                fills[(m, d)] = rnd.choices([colour, '#F3C987', empty], weights=[70, 14, 16])[0]
    R = size / 2 - size * (.09 if labels else .012)
    p = circle_parts(size / 2, size / 2, R, lang, numbers=False, fills=fills, stroke=gap, sw=size * .004, labels=labels, uid='yd' + str(seed))
    out = _svg(size, size, p, 'Year circle' if lang == 'en' else 'Jahreskreis', cls)
    if digits == 0:  # smaller file: whole numbers are exact enough at this size
        import re
        out = re.sub(r'(\d+)\.\d+', r'\1', out)
    return out


FILES = [  # (file, builder)
    ('calendar-2027-a4.pdf', lambda: (calendar_svg('en', 'a4'), 'a4')),
    ('calendar-2027-letter.pdf', lambda: (calendar_svg('en', 'letter', sunday_first=True), 'letter')),
    ('jahreskalender-2027-a4.pdf', lambda: (calendar_svg('de', 'a4', holidays=holidays_de()), 'a4')),
    ('habit-tracker-2027-a4.pdf', lambda: (tracker_svg('en', 'a4'), 'a4')),
    ('habit-tracker-2027-letter.pdf', lambda: (tracker_svg('en', 'letter'), 'letter')),
    ('habit-tracker-vorlage-2027-a4.pdf', lambda: (tracker_svg('de', 'a4'), 'a4')),
    ('year-circle-2027-a4.pdf', lambda: (circle_svg('en', 'a4'), 'a4')),
    ('year-circle-2027-letter.pdf', lambda: (circle_svg('en', 'letter'), 'letter')),
    ('jahreskreis-2027-a4.pdf', lambda: (circle_svg('de', 'a4'), 'a4')),
]
CHROME = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'


def pdfs(docs):
    """Prints every template to docs/downloads with headless Chrome (own profile, so a running Chrome is left alone)."""
    out = os.path.join(docs, 'downloads')
    os.makedirs(out, exist_ok=True)
    fonts = 'file://' + os.path.abspath(os.path.join(docs, 'fonts'))
    with tempfile.TemporaryDirectory() as tmp:
        for name, build in FILES:
            svg, page = build()
            wmm, hmm = (210, 297) if page == 'a4' else (215.9, 279.4)
            html = f'''<!doctype html><html><head><meta charset="utf-8"><style>
@font-face{{font-family:"Manrope";src:url({fonts}/manrope.woff2) format("woff2");font-weight:400 800}}
@font-face{{font-family:"Fraunces";src:url({fonts}/fraunces.woff2) format("woff2");font-weight:400 700}}
@page{{size:{wmm}mm {hmm}mm;margin:0}}html,body{{margin:0;padding:0}}svg{{display:block;width:{wmm}mm;height:{hmm}mm}}
</style></head><body>{svg}</body></html>'''
            src = os.path.join(tmp, name + '.html')
            open(src, 'w', encoding='utf-8').write(html)
            subprocess.run([CHROME, '--headless=new', '--disable-gpu', '--no-pdf-header-footer', '--virtual-time-budget=4000',
                            f'--user-data-dir={tmp}/profile', f'--print-to-pdf={os.path.join(out, name)}', 'file://' + src],
                           check=True, capture_output=True, timeout=120)
            print('pdf', name, os.path.getsize(os.path.join(out, name)) // 1024, 'KB')


if __name__ == '__main__':
    import sys
    pdfs(sys.argv[1])
