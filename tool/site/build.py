"""Builds the home pages, the help pages and the New Year pages of the Pixi website into docs/ and links them from the older pages.

    python3 tool/site/build.py          pages, pictures, sitemap, links
    python3 tool/site/build.py pdfs     also prints the PDF templates again (needs Google Chrome)
"""
import calendar, datetime, os, re, subprocess, sys, tempfile
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shell import *
import calc, home, printables, support, texts_de, texts_en
from PIL import Image

SHOTS = ROOT + 'tool/shot_concepts/final2/src/'
CAP_RE = re.compile(r'\[\[PHONE:(\w+)\|(.*?)\]\]')


def write(rel_file, content):
    p = DOCS + rel_file
    os.makedirs(os.path.dirname(p), exist_ok=True)
    open(p, 'w', encoding='utf-8').write(content)
    print('page', rel_file, len(content) // 1024, 'KB')


def pictures():
    out = DOCS + 'img/ny/'
    os.makedirs(out, exist_ok=True)
    icon = Image.open(ROOT + 'assets/icon/icon.png').convert('RGB')
    icon.resize((192, 192), Image.LANCZOS).save(out + 'icon-192.webp', quality=90)
    icon.resize((180, 180), Image.LANCZOS).save(out + 'apple-touch-icon.png')
    icon.resize((32, 32), Image.LANCZOS).save(out + 'favicon-32.png')
    for name in home.SHOTS:
        for lang in ('en', 'de'):
            im = Image.open(f'{SHOTS}{name}_{lang}.png').convert('RGB')
            im.resize((540, round(540 * im.height / im.width)), Image.LANCZOS).save(f'{out}{name}-{lang}.webp', quality=82)
    Image.open(SHOTS + 'circle_en.png').convert('RGB').resize((280, 280), Image.LANCZOS).save(out + 'circle.webp', quality=85)
    for lang in ('en', 'de'):  # home page: the big circle behind the phone (month names differ) and the widgets
        Image.open(f'{SHOTS}circle_{lang}.png').convert('RGBA').resize((900, 900), Image.LANCZOS).save(f'{out}circle-big-{lang}.webp', quality=82, method=6)
        for name, w in (('widget_medium', 676), ('widget_small', 316), ('widget_small_quit', 316)):
            im = Image.open(f'{SHOTS}{name}_{lang}.png').convert('RGB')
            im.resize((w, round(w * im.height / im.width)), Image.LANCZOS).save(f'{out}{name.replace("_", "-")}-{lang}.webp', quality=88, method=6)
    for name in ('calendar-2027-a4', 'habit-tracker-2027-a4', 'year-circle-2027-a4', 'jahreskalender-2027-a4', 'habit-tracker-vorlage-2027-a4', 'jahreskreis-2027-a4'):
        with tempfile.TemporaryDirectory() as tmp:  # first page of the PDF as a picture
            subprocess.run(['sips', '-s', 'format', 'png', '-Z', '2000', f'{DOCS}downloads/{name}.pdf', '--out', tmp + '/p.png'], check=True, capture_output=True)
            im = Image.open(tmp + '/p.png').convert('RGB')
            im.resize((1000, round(1000 * im.height / im.width)), Image.LANCZOS).save(f'{out}{name}.webp', quality=80, method=6)
    open(out + 'ring.svg', 'w').write(printables.demo_circle_svg('en', 440, until=(3, 7), seed=5, labels=False, digits=0))
    open(out + 'ring-dark.svg', 'w').write(printables.demo_circle_svg('en', 440, until=(12, 31), seed=9, labels=False, gap='#2A2521', empty='#4A423B', digits=0))
    og()


def og():
    """Share pictures (1200 x 630), drawn as a page and photographed with headless Chrome."""
    fonts = 'file://' + DOCS + 'fonts'
    for lang, a, b in (('en', 'Your year,', 'one circle.'), ('de', 'Dein Jahr,', 'ein Kreis.')):
        sub = 'Habit tracker for iPhone' if lang == 'en' else 'Habit Tracker für das iPhone'
        html_ = f'''<!doctype html><meta charset="utf-8"><style>
@font-face{{font-family:"Manrope";src:url({fonts}/manrope.woff2) format("woff2");font-weight:400 800}}
@font-face{{font-family:"Fraunces";src:url({fonts}/fraunces.woff2) format("woff2");font-weight:400 700}}
html,body{{margin:0}}body{{width:1200px;height:630px;background:#FAF6F0;overflow:hidden;position:relative;font-family:Manrope}}
h1{{position:absolute;left:80px;top:205px;margin:0;font:600 92px/1 Fraunces;color:#2A2521;letter-spacing:-1px}}h1 span{{color:#E9A13B;display:block}}
.b{{position:absolute;left:80px;top:78px;display:flex;align-items:center;gap:18px;font:800 40px/1 Manrope;color:#2A2521}}.b img{{width:72px;height:72px;border-radius:17px}}
p{{position:absolute;left:84px;top:430px;margin:0;font:600 34px/1.2 Manrope;color:#6B625A}}
svg{{position:absolute;right:-70px;top:-35px;width:700px;height:700px}}
</style><div class="b"><img src="file://{DOCS}img/ny/apple-touch-icon.png">Pixi</div><h1>{a}<span>{b}</span></h1><p>{sub}</p>{printables.demo_circle_svg(lang, 700, until=(10, 20), seed=4)}'''
        with tempfile.TemporaryDirectory() as tmp:
            src = tmp + '/og.html'
            open(src, 'w', encoding='utf-8').write(html_)
            png = tmp + '/og.png'
            subprocess.run([printables.CHROME, '--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1', '--window-size=1200,630',
                            '--virtual-time-budget=4000', f'--user-data-dir={tmp}/profile', f'--screenshot={png}', 'file://' + src], check=True, capture_output=True, timeout=120)
            Image.open(png).convert('RGB').crop((0, 0, 1200, 630)).save(f'{DOCS}img/ny/og-{lang}.jpg', quality=88)
    print('pictures done')


def f13():
    return [datetime.date(printables.YEAR, m, 13) for m in range(1, 13) if datetime.date(printables.YEAR, m, 13).weekday() == 4]


def nth(month, weekday, n):
    """n-th weekday of a month (Monday = 0), n = -1 for the last one."""
    days = [d for d in calendar.Calendar().itermonthdates(printables.YEAR, month) if d.month == month and d.weekday() == weekday]
    return days[n - 1] if n > 0 else days[-1]


def us_holidays():
    y = printables.YEAR
    D = datetime.date
    rows = [("New Year's Day", D(y, 1, 1)), ('Martin Luther King Jr. Day', nth(1, 0, 3)), ("Washington's Birthday (Presidents' Day)", nth(2, 0, 3)), ('Memorial Day', nth(5, 0, -1)),
            ('Juneteenth', D(y, 6, 19)), ('Independence Day', D(y, 7, 4)), ('Labor Day', nth(9, 0, 1)), ('Columbus Day', nth(10, 0, 2)), ('Veterans Day', D(y, 11, 11)),
            ('Thanksgiving Day', nth(11, 3, 4)), ('Christmas Day', D(y, 12, 25))]
    out = ''
    for name, d in rows:
        txt = d.strftime('%A, %B ') + str(d.day)
        if d.weekday() == 5:
            o = d - datetime.timedelta(1); txt += f' (observed {o.strftime("%A, %B ")}{o.day})'
        if d.weekday() == 6:
            o = d + datetime.timedelta(1); txt += f' (observed {o.strftime("%A, %B ")}{o.day})'
        out += f'<tr><td>{name}</td><td>{txt}</td></tr>'
    return out


WD_DE = ['Montag', 'Dienstag', 'Mittwoch', 'Donnerstag', 'Freitag', 'Samstag', 'Sonntag']


def de_date(d):
    return f'{WD_DE[d.weekday()]}, {d.day}. {printables.L["de"]["months"][d.month - 1]}'


def fill(lang, body, rel):
    """Replaces the tokens of the text files."""
    files = {'en': {'calendar': 'calendar-2027-a4', 'tracker': 'habit-tracker-2027-a4', 'circle': 'year-circle-2027-a4'},
             'de': {'calendar': 'jahreskalender-2027-a4', 'tracker': 'habit-tracker-vorlage-2027-a4', 'circle': 'jahreskreis-2027-a4'}}[lang]
    alts = {'en': {'calendar': 'Year calendar 2027 with all twelve months on one page', 'tracker': 'Habit tracker 2027 with one box for each of the 365 days', 'circle': 'Year circle 2027 with one field for every day'},
            'de': {'calendar': 'Jahreskalender 2027 mit allen zwölf Monaten auf einer Seite', 'tracker': 'Habit Tracker 2027 mit einem Feld für jeden der 365 Tage', 'circle': 'Jahreskreis 2027 mit einem Feld für jeden Tag'}}[lang]
    for k, f in files.items():
        body = body.replace(f'[[SVG:{k}]]', f'<img class="tpl" src="{rel}img/ny/{f}.webp" width="1000" height="1414" alt="{alts[k]}" loading="lazy" decoding="async">')
    body = body.replace('[[CALC]]', calc.teaser(lang, rel)).replace('[[CTA]]', cta(lang, rel))
    body = CAP_RE.sub(lambda m: f'<figure class="fig">{phone(f"{rel}img/ny/{m.group(1)}-{lang}.webp", m.group(2))}<figcaption>{m.group(2)}</figcaption></figure>', body)
    if lang == 'en':
        body = body.replace('[[F13]]', ', '.join(f'{d.day} {d.strftime("%B")}' for d in f13()) or 'None in 2027').replace('[[US_HOLIDAYS]]', us_holidays())
    else:
        body = body.replace('[[F13]]', ', '.join(f'{d.day}. {printables.L["de"]["months"][d.month - 1]}' for d in f13()) or 'Keiner in 2027')
        body = body.replace('[[DE_HOLIDAYS]]', ''.join(f'<tr><td>{n}</td><td>{de_date(d)}</td></tr>' for d, n in printables.holidays_de()))
    assert '[[' not in body, body[body.index('[['):][:60]
    return body


def guides():
    pairs = []
    for en, de in zip(texts_en.ALL, texts_de.ALL):
        alt = {'en': en['path'], 'de': de['path']}
        for lang, g in (('en', en), ('de', de)):
            rel = '../' * (g['path'].strip('/').count('/') + 1)
            html_ = guide(lang, g['path'], g['title'], g['desc'], g['h1'], g['crumb'], g['lead'], fill(lang, g['body'], rel), g['faqs'], g['related'], g['toc'], alt)
            write(g['path'] + 'index.html', html_)
        pairs.append(alt)
    return pairs


HUB_ICON = '<svg viewBox="0 0 48 48" aria-hidden="true"><circle cx="24" cy="24" r="19" fill="none" stroke="#E9A13B" stroke-width="7" stroke-dasharray="3.6 1.4"/><circle cx="24" cy="24" r="8" fill="#E9A13B"/><path d="M20.5 24.3l2.6 2.6 4.6-5" fill="none" stroke="#fff" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/></svg>'


def link_old_pages(pairs):
    """Adds the new pages to the two guide hubs and to the footer of every older page. The older pages also get the
    product line of the footer and the header links of the newer pages, because the home page no longer has the
    sections #how and #maps of the mood tracker. Safe to run again."""
    hub = {'en': ('guides/index.html', [(calc.PAGE['en']['path'], calc.PAGE['en']['h1'], 'Pick up to four resolutions and see your 2027 in numbers, per day and for the whole year.')] +
                  [(g['path'], g['h1'], g['desc']) for g in texts_en.ALL]),
           'de': ('de/ratgeber/index.html', [(calc.PAGE['de']['path'], calc.PAGE['de']['h1'], 'Wähle bis zu vier Vorsätze und sieh dein 2027 in Zahlen, pro Tag und für das ganze Jahr.')] +
                  [(g['path'], g['h1'], g['desc']) for g in texts_de.ALL])}
    for lang, (file, items) in hub.items():
        t = open(DOCS + file, encoding='utf-8').read()
        rel = '../' * file.count('/')
        t = re.sub(r'<!--ny-->.*?<!--/ny-->', '', t, flags=re.S)
        li = ''.join(f'<li><a href="{rel}{p}"><span class="gi">{HUB_ICON}</span><span class="gt">{esc(n)}</span><span class="gd">{esc(d)}</span></a></li>' for p, n, d in items)
        assert '<ul class="glist">' in t
        t = t.replace('<ul class="glist">', '<ul class="glist"><!--ny-->' + li + '<!--/ny-->', 1)
        open(DOCS + file, 'w', encoding='utf-8').write(t)
    new = {p for alt in pairs for p in alt.values()} | {calc.PAGE['en']['path'], calc.PAGE['de']['path']}
    n = 0
    for dirpath, _, files in os.walk(DOCS):
        for fn in files:
            if not fn.endswith('.html'):
                continue
            full = os.path.join(dirpath, fn)
            relfile = os.path.relpath(full, DOCS)
            if os.path.dirname(relfile) + '/' in new or relfile in ('index.html', 'de/index.html', 'support.html', 'de/hilfe/index.html') or '<ul class="foot-list">' not in open(full, encoding='utf-8').read():
                continue
            t = open(full, encoding='utf-8').read()
            lang = 'de' if '<html lang="de">' in t else 'en'
            rel = '../' * relfile.count('/')
            if relfile == '404.html':
                rel = '/pixi/'
            t2 = re.sub(r'<ul class="foot-list">.*?</ul>', '<ul class="foot-list">' + foot_list(lang, rel) + '</ul>', t, count=1, flags=re.S)
            t2 = re.sub(r'(<div class="foot-about">.*?<p>).*?(</p>)', lambda m: m.group(1) + T[lang]['about'] + m.group(2), t2, count=1, flags=re.S)
            t2 = re.sub(r'<a class="hide-s" href="[^"]*#how">[^<]*</a>\s*<a class="hide-s" href="[^"]*#maps">[^<]*</a>',
                        f'<a class="hide-s" href="{rel}{T[lang]["calc_path"]}">{T[lang]["calc"]}</a>', t2, count=1)
            if t2 != t:
                open(full, 'w', encoding='utf-8').write(t2); n += 1
    print('hubs updated, footer and header updated in', n, 'older pages')


def sitemap(pairs):
    p = DOCS + 'sitemap.xml'
    t = open(p, encoding='utf-8').read()
    t = re.sub(r'\s*<!--ny-->.*?<!--/ny-->', '', t, flags=re.S)
    for hp in list(home.PATH.values()) + list(support.PATH.values()):  # the home and help pages are rebuilt here as well
        t, k = re.subn(r'(<loc>' + re.escape(BASE + hp) + r'</loc>\s*<lastmod>)[^<]*', lambda m: m.group(1) + DATE, t)
        assert k == 1, hp
    add = ['<!--ny-->']
    for alt in pairs + [calc.ALT]:
        for lang in ('en', 'de'):
            add += ['  <url>', f'    <loc>{BASE}{alt[lang]}</loc>', f'    <lastmod>{DATE}</lastmod>']
            add += [f'    <xhtml:link rel="alternate" hreflang="{l}" href="{BASE}{q}"/>' for l, q in alt.items()]
            add += [f'    <xhtml:link rel="alternate" hreflang="x-default" href="{BASE}{alt["en"]}"/>', '  </url>']
    add.append('<!--/ny-->')
    t = t.replace('</urlset>', '\n'.join(add) + '\n</urlset>')
    open(p, 'w', encoding='utf-8').write(t)
    print('sitemap', t.count('<loc>'), 'urls')


if __name__ == '__main__':
    if 'pdfs' in sys.argv:
        printables.pdfs(DOCS)
    pictures()
    pairs = guides()
    for lang in ('en', 'de'):
        path, html_ = calc.build(lang)
        write(path + 'index.html', html_)
        path, html_ = home.build(lang)
        write(path + 'index.html', html_)
        path, html_ = support.build(lang)
        write(path if path.endswith('.html') else path + 'index.html', html_)
    link_old_pages(pairs)
    sitemap(pairs)
