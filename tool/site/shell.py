"""Page shell for the newer pages of the Pixi website (docs/).

The older pages (mood guides, legal) were built in October 2026 by a
generator that is not in this repo and were edited by hand afterwards, so they
are not rebuilt here. This module repeats their head, header and footer and
adds the cream and amber look of the app from version 2 on (body class "ny").
"""
import html, json, os, re

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')) + '/'
DOCS = ROOT + 'docs/'
BASE = 'https://caspar-baumeister.github.io/pixi/'
APP_ID = '6814462515'
X_URL = 'https://x.com/casparbuilds'
EMAIL = 'caspar.baumeister.dev@gmail.com'
DATE = '2026-12-21'
DATE_TXT = {'en': '21 December 2026', 'de': '21. Dezember 2026'}

T = {
    'en': dict(skip='Skip to content', nav='Main', how='How it works', maps='Maps', guides='Guides', support='Support',
               lang_name='Deutsch', lang_short='DE', get='Download on the App Store', get_short='Get the app',
               privacy='Privacy', imprint='Impressum', more='More apps by Caspar', follow='Caspar on X',
               about='Pixi is a habit tracker for iPhone with a year circle, made by Caspar Baumeister, an indie developer in Berlin.',
               guides_path='guides/', app_url='https://apps.apple.com/us/app/id' + APP_ID, locale='en_US', og='img/ny/og-en.jpg',
               calc='Resolution calculator', calc_path='new-year-resolution-calculator/'),
    'de': dict(skip='Zum Inhalt springen', nav='Hauptmenü', how="So geht's", maps='Maps', guides='Ratgeber', support='Hilfe',
               lang_name='English', lang_short='EN', get='Im App Store laden', get_short='App laden',
               privacy='Datenschutz', imprint='Impressum', more='Weitere Apps von Caspar', follow='Caspar auf X',
               about='Pixi ist ein Habit Tracker für das iPhone mit Jahreskreis, gebaut von Caspar Baumeister, Indie-Entwickler in Berlin.',
               guides_path='de/ratgeber/', app_url='https://apps.apple.com/de/app/id' + APP_ID, locale='de_DE', og='img/ny/og-de.jpg',
               calc='Vorsätze-Rechner', calc_path='de/vorsaetze-rechner/'),
}

# Footer lists: the new pages first, then the older guides.
FOOT_GUIDES = {
    'en': [('New Year\'s resolution ideas', 'guides/new-years-resolution-ideas/'),
           ('How to keep your resolutions', 'guides/how-to-keep-new-years-resolutions/'),
           ('2027 calendar printable', 'guides/2027-calendar-printable/'),
           ('Habit tracker printable', 'guides/habit-tracker-printable/'),
           ('Resolution calculator', 'new-year-resolution-calculator/'),
           ('Year in Pixels template', 'guides/year-in-pixels-template/'),
           ('Bullet journal mood tracker', 'guides/bullet-journal-mood-tracker/')],
    'de': [('Neujahrsvorsätze: Ideen', 'de/ratgeber/neujahrsvorsaetze-ideen/'),
           ('Gute Vorsätze umsetzen', 'de/ratgeber/gute-vorsaetze-umsetzen/'),
           ('Jahreskalender 2027', 'de/ratgeber/jahreskalender-2027/'),
           ('Habit Tracker Vorlage', 'de/ratgeber/habit-tracker-vorlage/'),
           ('Vorsätze-Rechner', 'de/vorsaetze-rechner/'),
           ('Mood Tracker Vorlage', 'de/ratgeber/mood-tracker-vorlage/'),
           ('Stimmungstagebuch führen', 'de/ratgeber/stimmungstagebuch/')],
}
MORE_APPS = [('FocusVille', 'https://focusville.web.app/', 'Pomodoro focus game', 'Pomodoro-Fokusspiel'),
             ('Sprout', 'https://focusville.web.app/sprout', 'Pomodoro timer for ADHD', 'Pomodoro-Timer für ADHS'),
             ('FocusTrain', 'https://focustrain.web.app/', 'Train journey focus timer', 'Fokus-Timer als Zugfahrt'),
             ('Push Up RPG', 'https://pushupville.web.app/', 'Push-up game with a pixel army', 'Liegestütz-Spiel mit Pixel-Armee')]
PERSON = {'@type': 'Person', 'name': 'Caspar Baumeister', 'url': X_URL}


def esc(s):
    return html.escape(s, quote=True)


def tracking():
    """The visitor counter block, taken from an existing page so all pages carry the same one."""
    t = open(DOCS + 'support.html', encoding='utf-8').read()
    a, b = t.index('<!-- app-websites-tracking -->'), t.index('<!-- /app-websites-tracking -->')
    return t[a:b] + '<!-- /app-websites-tracking -->'


def jsonld(obj):
    return '<script type="application/ld+json">' + json.dumps(obj, ensure_ascii=False, separators=(',', ':')) + '</script>'


def graph(*objs):
    return {'@context': 'https://schema.org', '@graph': list(objs)}


def strip_tags(s):
    return re.sub(r'<[^>]+>', '', s)


def head(lang, title, desc, path, rel, alternates=None, ld=None, og_type='website', extra=''):
    assert len(title) <= 60, (len(title), title)
    assert 140 <= len(desc) <= 160, (len(desc), desc)
    t = T[lang]
    canon = BASE + path
    h = ['<!doctype html>', f'<html lang="{lang}">', '<head>', '<meta charset="utf-8">',
         '<meta name="viewport" content="width=device-width,initial-scale=1">',
         f'<title>{esc(title)}</title>', f'<meta name="description" content="{esc(desc)}">',
         f'<link rel="canonical" href="{canon}">']
    if alternates:
        for l, p in alternates.items():
            h.append(f'<link rel="alternate" hreflang="{l}" href="{BASE + p}">')
        h.append(f'<link rel="alternate" hreflang="x-default" href="{BASE + alternates["en"]}">')
    h += [f'<meta property="og:title" content="{esc(title)}">', f'<meta property="og:description" content="{esc(desc)}">',
          f'<meta property="og:url" content="{canon}">', f'<meta property="og:type" content="{og_type}">',
          f'<meta property="og:image" content="{BASE + t["og"]}">', '<meta property="og:image:width" content="1200">',
          '<meta property="og:image:height" content="630">', f'<meta property="og:locale" content="{t["locale"]}">',
          '<meta property="og:site_name" content="Pixi">', '<meta name="twitter:card" content="summary_large_image">',
          '<meta name="twitter:site" content="@casparbuilds">', f'<meta name="apple-itunes-app" content="app-id={APP_ID}">',
          '<meta name="google-site-verification" content="Z_awhrOm0PDMupwTKNOtyiav2xqQjxxR62oRY-2BWsQ">',
          '<meta name="theme-color" content="#FAF6F0">',
          f'<link rel="icon" type="image/png" sizes="32x32" href="{rel}img/ny/favicon-32.png">',
          f'<link rel="apple-touch-icon" href="{rel}img/ny/apple-touch-icon.png">',
          f'<link rel="preload" href="{rel}fonts/manrope.woff2" as="font" type="font/woff2" crossorigin>',
          f'<link rel="preload" href="{rel}fonts/fraunces.woff2" as="font" type="font/woff2" crossorigin>',
          f'<link rel="stylesheet" href="{rel}style.css">', f'<link rel="stylesheet" href="{rel}ny/ny.css">']
    if extra:
        h.append(extra)
    for obj in ld or []:
        h.append(jsonld(obj))
    h += ['', tracking(), '</head>']
    return '\n'.join(h)


def app_button(lang, cls='btn', label=None):
    t = T[lang]
    return f'<a class="{cls}" href="{t["app_url"]}" rel="noopener">{esc(label or t["get"])}</a>'


def header(lang, rel, alt_href):
    t = T[lang]
    root = rel + ('' if lang == 'en' else 'de/')
    other = 'de' if lang == 'en' else 'en'
    return f'''<a class="skip" href="#main">{t["skip"]}</a>
<header class="top">
  <div class="wrap top-in">
    <a class="brand" href="{root or './'}"><img src="{rel}img/ny/icon-192.webp" width="36" height="36" alt=""><span>Pixi</span></a>
    <nav aria-label="{t["nav"]}">
      <a class="hide-s" href="{rel}{t["calc_path"]}">{t["calc"]}</a>
      <a href="{rel}{t["guides_path"]}">{t["guides"]}</a>
      <a class="hide-s" href="{rel}{'support.html' if lang == 'en' else 'de/hilfe/'}">{t["support"]}</a>
      <a class="lang" href="{alt_href}" hreflang="{other}" lang="{other}"><span class="hide-s">{t["lang_name"]}</span><span class="show-s">{t["lang_short"]}</span></a>
      {app_button(lang, 'btn btn-s hide-m', t['get_short'])}
    </nav>
  </div>
</header>'''


def foot_list(lang, rel):
    return ''.join(f'<li><a href="{rel}{p}">{esc(n)}</a></li>' for n, p in FOOT_GUIDES[lang])


def footer(lang, rel):
    t = T[lang]
    home = rel + ('' if lang == 'en' else 'de/')
    apps = ''.join(f'<li><a href="{u}" rel="noopener">{n}</a><span>{en if lang == "en" else de}</span></li>' for n, u, en, de in MORE_APPS)
    return f'''<footer class="foot">
  <div class="wrap foot-in">
    <div class="foot-about">
      <a class="brand" href="{home or './'}"><img src="{rel}img/ny/icon-192.webp" width="36" height="36" alt="" loading="lazy"><span>Pixi</span></a>
      <p>{t["about"]}</p>
      <ul class="foot-links">
        <li><a href="{rel}{'support.html' if lang == 'en' else 'de/hilfe/'}">{t["support"]}</a></li>
        <li><a href="{rel}privacy.html">{t["privacy"]}</a></li>
        <li><a href="{rel}impressum.html">{t["imprint"]}</a></li>
        <li><a href="{X_URL}" rel="me noopener">{t["follow"]}</a></li>
      </ul>
    </div>
    <div>
      <h2 class="foot-h">{t["guides"]}</h2>
      <ul class="foot-list">{foot_list(lang, rel)}</ul>
    </div>
    <div>
      <h2 class="foot-h">{t["more"]}</h2>
      <ul class="foot-apps">{apps}</ul>
    </div>
  </div>
  <div class="wrap foot-base"><p>© 2026 Caspar Baumeister, Berlin</p></div>
</footer>'''


def page(head_html, body_html, lang, rel, alt_href, body_class=''):
    return (head_html + f'\n<body class="ny {body_class}">\n' + header(lang, rel, alt_href) + '\n<main id="main">\n'
            + body_html + '\n</main>\n' + footer(lang, rel) + '\n</body>\n</html>\n')


def cta(lang, rel, title=None, text=None, img='circle'):
    if lang == 'en':
        title = title or 'Keep it going in Pixi'
        text = text or 'Pixi is a habit tracker for iPhone. Tick off your habits and watch every day fill a field in your year circle. Free with up to four habits.'
        alt = 'The year circle in Pixi with every day as one field'
    else:
        title = title or 'In Pixi geht es weiter'
        text = text or 'Pixi ist ein Habit Tracker für das iPhone. Du hakst deine Gewohnheiten ab und jeder Tag füllt ein Feld in deinem Jahreskreis. Kostenlos mit bis zu vier Gewohnheiten.'
        alt = 'Der Jahreskreis in Pixi, jeder Tag ist ein Feld'
    return f'''<aside class="cta">
  <img src="{rel}img/ny/{img}.webp" width="140" height="140" alt="{alt}" loading="lazy">
  <div>
    <p class="cta-t">{esc(title)}</p>
    <p>{esc(text)}</p>
    {app_button(lang)}
  </div>
</aside>'''


def crumbs_html(items, rel, label):
    parts = [f'<li><a href="{rel}{p}">{esc(n)}</a></li>' if i < len(items) - 1 else f'<li aria-current="page">{esc(n)}</li>' for i, (n, p) in enumerate(items)]
    return f'<nav class="crumbs" aria-label="{label}"><ol>{"".join(parts)}</ol></nav>'


def crumbs_ld(items):
    return {'@type': 'BreadcrumbList', 'itemListElement': [{'@type': 'ListItem', 'position': i + 1, 'name': n, 'item': BASE + p} for i, (n, p) in enumerate(items)]}


def faq_html(faqs, heading):
    items = ''.join(f'<details><summary>{esc(q)}</summary><div class="ans">{a}</div></details>' for q, a in faqs)
    return f'<section class="faq" id="faq" aria-labelledby="faq-h"><h2 id="faq-h">{heading}</h2>{items}</section>'


def faq_ld(faqs):
    return {'@type': 'FAQPage', 'mainEntity': [{'@type': 'Question', 'name': q, 'acceptedAnswer': {'@type': 'Answer', 'text': strip_tags(a)}} for q, a in faqs]}


def related(lang, rel, items):
    li = ''.join(f'<li><a href="{rel}{p}"><span class="rt">{esc(n)}</span><span class="rd">{esc(d)}</span></a></li>' for n, p, d in items)
    return f'<section class="related" aria-labelledby="rel-h"><h2 id="rel-h">{"Keep reading" if lang == "en" else "Weiterlesen"}</h2><ul>{li}</ul></section>'


def author_box(lang, rel):
    if lang == 'en':
        return f'''<section class="maker maker-s"><img src="{rel}img/ny/icon-192.webp" width="84" height="84" alt="" loading="lazy"><p><strong>Written by Caspar Baumeister.</strong> I'm an indie developer in Berlin and I build Pixi on my own. I read every message, so if something here is unclear or you have an idea for the app, write to me: <a href="{X_URL}" rel="noopener">@casparbuilds on X</a> or <a href="mailto:{EMAIL}">email</a>.</p></section>'''
    return f'''<section class="maker maker-s"><img src="{rel}img/ny/icon-192.webp" width="84" height="84" alt="" loading="lazy"><p><strong>Geschrieben von Caspar Baumeister.</strong> Ich bin Indie-Entwickler in Berlin und baue Pixi allein. Ich lese jede Nachricht. Wenn hier etwas unklar ist oder du eine Idee für die App hast, schreib mir: <a href="{X_URL}" rel="noopener">@casparbuilds auf X</a> oder per <a href="mailto:{EMAIL}">E-Mail</a>.</p></section>'''


def phone(src, alt):
    return f'<figure class="phone"><img src="{src}" width="540" height="1169" alt="{esc(alt)}" loading="lazy" decoding="async"></figure>'


def guide(lang, path, title, desc, h1, crumb, lead, body, faqs, related_items, toc, alternates):
    """A guide article. body may use {rel} for links and images."""
    rel = '../' * (path.strip('/').count('/') + 1)
    if lang == 'en':
        cr = [('Pixi', ''), ('Guides', 'guides/'), (crumb, path)]
        byline, toc_t, faq_t, bc = f'By Caspar Baumeister. Updated {DATE_TXT["en"]}.', 'On this page', 'Questions and answers', 'Breadcrumb'
    else:
        cr = [('Pixi', 'de/'), ('Ratgeber', 'de/ratgeber/'), (crumb, path)]
        byline, toc_t, faq_t, bc = f'Von Caspar Baumeister. Aktualisiert am {DATE_TXT["de"]}.', 'Auf dieser Seite', 'Fragen und Antworten', 'Brotkrumen'
    faqs = [(q, a.replace('{rel}', rel)) for q, a in faqs]
    article = {'@type': 'Article', 'headline': h1, 'description': desc, 'image': BASE + T[lang]['og'], 'author': PERSON, 'publisher': PERSON,
               'datePublished': DATE, 'dateModified': DATE, 'inLanguage': lang, 'mainEntityOfPage': BASE + path}
    h = head(lang, title, desc, path, rel, alternates=alternates, ld=[graph(article, crumbs_ld(cr), faq_ld(faqs))], og_type='article')
    toc_html = f'<nav class="toc" aria-label="{toc_t}"><p>{toc_t}</p><ol>' + ''.join(f'<li><a href="#{a}">{esc(t)}</a></li>' for a, t in toc) + '</ol></nav>'
    other = 'de' if lang == 'en' else 'en'
    art = f'''<article class="article">
{crumbs_html(cr, rel, bc)}
<h1>{esc(h1)}</h1>
<p class="lead">{lead.replace("{rel}", rel)}</p>
<p class="byline">{byline}</p>
{toc_html}
{body.replace("{rel}", rel)}
{faq_html(faqs, faq_t)}
{related(lang, rel, related_items)}
{author_box(lang, rel)}
</article>'''
    return page(h, art, lang, rel, rel + alternates[other])
