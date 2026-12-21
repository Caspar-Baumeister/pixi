"""The two home pages (EN docs/index.html, DE docs/de/index.html): Pixi as a habit tracker with a year circle.

Facts come from the store texts (ios/fastlane/metadata) and the app itself (lib/core/strings*.dart,
lib/data/providers.dart): four habits free, one reminder per habit free, Pixi Pro for more.
"""
from shell import *
import calc, texts_de, texts_en

PATH = {'en': '', 'de': 'de/'}
SHOTS = ('circles', 'cards', 'table', 'habit', 'reminders', 'quit', 'stats')  # phone pictures used here, see build.pictures()

H = {
    'en': dict(
        title='Pixi: Habit Tracker for iPhone with a Year Circle',
        desc='Pixi is a habit tracker for iPhone. Tick off your habits and watch every day fill a field in your year circle. Free with up to four habits, no account.',
        store_name='Habit Tracker & Goals: Pixi',
        ld_desc='Pixi is a habit tracker for iPhone with a year circle for every habit, streaks, Home Screen widgets and reminders. Free with up to four habits. Pixi Pro (in-app purchase) unlocks unlimited habits, more reminders per habit and all color themes.',
        kicker='Habit tracker for iPhone',
        h1='Your habits, a whole year at a glance.',
        lead='Pixi gives every habit its own year circle and every day its own field. Tick off today, in the app or on a widget, and watch the year fill in.',
        note='Free with up to four habits.<br>No account, no ads.',
        hero_alt='Pixi home screen with one year circle per habit: Morning walk, Read, Workout, Drink water, Meditate and Journal',
        how_h='How Pixi works', how_p='One tap a day is enough. The picture of your year builds itself.',
        steps=[('cards', 'Set up your habits', 'Give each habit a name, an icon and a color, and say how often it counts: every day, a few times a week or a few times a month.',
                'Pixi cards view with Morning walk, Read, Workout and Drink water, each with a grid of the last weeks'),
               ('table', 'Tick off today', 'One tap in the app or on a widget. Press and hold to say how much it was: a little, some or all of it. Missed a day? Fill it in later.',
                'Pixi table view with ten habits and their check marks for the last five days'),
               ('habit', 'Watch the year fill in', 'Every day is one field in the circle of its habit. A few weeks in, you can see your year taking shape.',
                'Pixi habit page for Morning walk: a year circle with one field per day, a streak of 23 days and 85 percent completed')],
        views_h='Three views of the same habits', views_p='Switch with one tap at the bottom of the screen. Pixi remembers the view you like.',
        views=[('Cards', 'Every habit with a grid of the last 30 weeks. Good for seeing how steady you are.'),
               ('Table', 'All habits and the last five days side by side. Good for catching up on yesterday.'),
               ('Circles', 'One year circle per habit, the whole year on one screen. This is where Pixi starts.')],
        ny_tag='New Year 2027', ny_h='Turn your resolutions into a plan',
        ny_p='Pick up to four resolutions, answer one or two questions each and see your 2027 in numbers: what to do per day and what it adds up to by 31 December.',
        ny_btn='Open the resolution calculator', ny_guides_h='Guides for the new year', ny_all='All guides',
        guides=['60 ideas, sorted by area of life and small enough to tick off.', 'What four studies found, turned into seven steps.',
                'The whole year on one page, as a free PDF for A4 and US Letter.', 'A 365 day grid and a year circle to print, free.'],
        wid_h='On your Home Screen, out of your way',
        wid_p=['Put one habit or your whole day on the Home Screen and tick off right there, without opening the app.',
               'Reminders come at your times, on your weekdays, and stay quiet once the habit is done. The daily check-in only speaks up when something is still open.'],
        rem_alt='Pixi reminders screen with the daily check-in at 21:30 and a reminder time for every habit',
        wid_alt=['Pixi widget Today with four habits as year circles, 4 of 6 done', 'Pixi widget for the habit Morning walk with a streak of 23 days', 'Pixi widget for the quit habit No sugar after 8 with a streak of 12 days'],
        quit_h='For the habits you want to drop',
        quit_p=['Pixi works both ways: build good habits, break bad ones. A quit habit counts your clean days, and a slip is one tap, with a note if you like.',
                'You see your clean days, your best streak and the share of days you kept. One slip is one field in the circle, not the end of the year.'],
        quit_alt='Pixi quit habit No sugar after 8 with a week grid, 304 clean days and a best streak of 121 days',
        stats_h='See what your year is made of',
        stats_p=['The statistics show what you got done each month, your best weekday and the completion rate of every habit.',
                 'Pixi also turns your year into a year in review, a story you can share. And every circle works as a poster, to send or to hang on the wall.'],
        stats_alt='Pixi statistics for 2026 with done days per month, the best weekday and the completion rate of each habit',
        priv_h='Private by design',
        priv=[('No account', 'Your habits are saved on your iPhone only. There is no login and no server that holds them.'),
              ('No ads', 'Pixi shows no ads. Anonymous usage statistics help improve the app, never the names of your habits or your notes. Purchases are handled by Apple.'),
              ('Yours to keep', 'Export everything as a CSV table or as a full JSON backup from the settings, and import it again whenever you like.')],
        pro_h='Free, and Pixi Pro when you want more', pro_p='Pixi is free with up to four habits, with no time limit. Pixi Pro is for when four are not enough.',
        free_t='Free', free_sub='No time limit',
        free=['Up to four habits', 'Cards, table and year circles', 'Home Screen widgets', 'One reminder per habit and the daily check-in', 'Statistics, sharing your year and export', 'Light and dark mode'],
        pro_t='Pixi Pro', pro_sub='Monthly with 7 days free, or pay once',
        pro=['Unlimited habits', 'Up to three reminders per habit', 'All color themes', 'Supports a solo developer'],
        pro_note='Prices are shown in the App Store in your currency. The monthly plan renews automatically until you cancel it in your Apple account settings. The lifetime purchase has no subscription.',
        faq_h='Questions and answers',
        faqs=[('Is Pixi free?', '<p>Yes. Pixi is free with up to four habits and has no time limit. Widgets, statistics, sharing your year and the export are included. Pixi Pro unlocks unlimited habits, up to three reminders per habit and all color themes. You can try the monthly plan free for 7 days or pay once for lifetime access.</p>'),
              ('What is the year circle?', '<p>Every habit gets a circle with one field for every day of the year, sorted by month. When you tick off a day, its field takes the color of the habit. Days you did only a little of stay paler. After a few weeks you can see at a glance how your year is going.</p>'),
              ('Can I track habits that are not daily?', '<p>Yes. A habit can count every day, a few times a week or a few times a month. Reminders can be set for the weekdays you choose.</p>'),
              ('Can I use Pixi to quit a habit?', '<p>Yes. A quit habit counts your clean days instead of check marks. If you slip, you note it with one tap and can add a few words about what happened.</p>'),
              ('Are there widgets?', '<p>Yes, two for the Home Screen: a small one for a single habit and a medium one for your day. You can tick off right in the widget.</p>'),
              ('Can I fill in a day I missed?', '<p>Yes. Tap the day in the table or in the calendar of the habit and tick it off later. You can add a note to any day.</p>'),
              ('Where is my data stored?', '<p>Only on your iPhone. Pixi has no account and no server that stores your habits. In the settings you can export everything as CSV or JSON and import it again.</p>'),
              ('Is there a dark mode?', '<p>Yes. Pixi follows your iPhone, or you choose light or dark in the settings. The widgets follow along.</p>'),
              ('Is there an Android version?', '<p>Not at the moment. Pixi is available for iPhone on the App Store.</p>'),
              ('I want to start on 1 January. How do I prepare?', '<p>The <a href="{calc}">resolution calculator</a> turns up to four resolutions into daily and weekly steps. If you prefer paper, the <a href="{tracker}">habit tracker printable</a> and the <a href="{calendar}">2027 calendar</a> are free to print.</p>')],
        maker_h='Made by Caspar',
        maker='Hi, I\'m Caspar, an indie developer in Berlin. I build Pixi on my own and I read every message. If something is missing or broken, tell me on <a href="{x}" rel="noopener">X (@casparbuilds)</a> or by <a href="mailto:{mail}?subject=Pixi">email</a>.',
        final_h='Your circle starts the day you do', final_p='No need to wait for 1 January. Set up one habit today, tick it off, and the first field is filled.',
        final_alt='A year circle in Pixi with one field for every day',
    ),
    'de': dict(
        title='Pixi: Habit Tracker fürs iPhone mit Jahreskreis',
        desc='Pixi ist ein Habit Tracker fürs iPhone. Hak deine Gewohnheiten ab und jeder Tag füllt ein Feld in deinem Jahreskreis. Mit bis zu vier Gewohnheiten kostenlos.',
        store_name='Habit Tracker & Ziele: Pixi',
        ld_desc='Pixi ist ein Habit Tracker für das iPhone mit einem Jahreskreis für jede Gewohnheit, Serien, Widgets für den Homescreen und Erinnerungen. Kostenlos mit bis zu vier Gewohnheiten. Pixi Pro (In-App-Kauf) schaltet unbegrenzt viele Gewohnheiten, mehr Erinnerungen pro Gewohnheit und alle Farbthemen frei.',
        kicker='Habit Tracker für das iPhone',
        h1='Deine Gewohnheiten, das ganze Jahr auf einen Blick.',
        lead='Pixi gibt jeder Gewohnheit ihren eigenen Jahreskreis und jedem Tag sein eigenes Feld. Hak heute ab, in der App oder im Widget, und sieh zu, wie sich dein Jahr füllt.',
        note='Kostenlos mit bis zu vier Gewohnheiten.<br>Kein Konto, keine Werbung.',
        hero_alt='Startseite von Pixi mit einem Jahreskreis pro Gewohnheit: Morgenrunde, Lesen, Training, Wasser trinken, Meditieren und Tagebuch',
        how_h='So funktioniert Pixi', how_p='Ein Tipp am Tag reicht. Das Bild deines Jahres entsteht von selbst.',
        steps=[('cards', 'Gewohnheiten anlegen', 'Gib jeder Gewohnheit einen Namen, ein Symbol und eine Farbe und leg fest, wie oft sie zählt: jeden Tag, ein paarmal pro Woche oder ein paarmal im Monat.',
                'Kartenansicht in Pixi mit Morgenrunde, Lesen, Training und Wasser trinken, jede mit einem Raster der letzten Wochen'),
               ('table', 'Heute abhaken', 'Ein Tipp in der App oder im Widget. Drück lang und sag, wie viel es war: ein bisschen, einiges oder alles. Tag verpasst? Trag ihn später nach.',
                'Tabellenansicht in Pixi mit zehn Gewohnheiten und ihren Haken der letzten fünf Tage'),
               ('habit', 'Dem Jahr beim Füllen zusehen', 'Jeder Tag ist ein Feld im Kreis seiner Gewohnheit. Nach ein paar Wochen siehst du, wie dein Jahr Gestalt annimmt.',
                'Seite der Gewohnheit Morgenrunde in Pixi: ein Jahreskreis mit einem Feld pro Tag, eine Serie von 23 Tagen und 85 Prozent geschafft')],
        views_h='Drei Ansichten für dieselben Gewohnheiten', views_p='Du wechselst mit einem Tipp unten am Bildschirm. Pixi merkt sich, welche du magst.',
        views=[('Karten', 'Jede Gewohnheit mit einem Raster der letzten 30 Wochen. Gut, um zu sehen, wie regelmäßig du dabei bist.'),
               ('Tabelle', 'Alle Gewohnheiten und die letzten fünf Tage nebeneinander. Gut, um gestern schnell nachzutragen.'),
               ('Kreise', 'Ein Jahreskreis pro Gewohnheit, das ganze Jahr auf einem Bildschirm. So startet Pixi.')],
        ny_tag='Neujahr 2027', ny_h='Mach aus deinen Vorsätzen einen Plan',
        ny_p='Wähle bis zu vier Vorsätze, beantworte je ein oder zwei Fragen und sieh dein 2027 in Zahlen: was pro Tag zu tun ist und was bis zum 31. Dezember zusammenkommt.',
        ny_btn='Zum Vorsätze-Rechner', ny_guides_h='Ratgeber für das neue Jahr', ny_all='Alle Ratgeber',
        guides=['60 Ideen, nach Lebensbereich sortiert und klein genug zum Abhaken.', 'Was vier Studien herausgefunden haben, in sieben Schritten.',
                'Das ganze Jahr auf einer Seite, als kostenloses PDF in A4 mit Feiertagen.', 'Ein Jahresraster mit 365 Feldern und ein Jahreskreis zum Ausdrucken, kostenlos.'],
        wid_h='Auf dem Homescreen, nicht im Weg',
        wid_p=['Leg eine Gewohnheit oder deinen ganzen Tag auf den Homescreen und hak direkt dort ab, ohne die App zu öffnen.',
               'Erinnerungen kommen zu deinen Uhrzeiten und an deinen Wochentagen. Sie bleiben still, sobald die Gewohnheit erledigt ist. Der tägliche Check-in meldet sich nur, wenn noch etwas offen ist.'],
        rem_alt='Erinnerungen in Pixi mit dem täglichen Check-in um 21:30 Uhr und einer Uhrzeit für jede Gewohnheit',
        wid_alt=['Pixi-Widget Heute mit vier Gewohnheiten als Jahreskreise, 4 von 6 erledigt', 'Pixi-Widget für die Gewohnheit Morgenrunde mit einer Serie von 23 Tagen', 'Pixi-Widget für Abends kein Zucker, eine Gewohnheit zum Abgewöhnen, mit einer Serie von 12 Tagen'],
        quit_h='Auch für das, was du lassen willst',
        quit_p=['Pixi kann beides: Gutes angewöhnen und Schlechtes abgewöhnen. Beim Abgewöhnen zählt Pixi deine sauberen Tage. Ein Ausrutscher ist ein Tipp, auf Wunsch mit Notiz.',
                'Du siehst deine sauberen Tage, deine beste Serie und den Anteil der Tage, die du durchgehalten hast. Ein Ausrutscher ist ein Feld im Kreis und nicht das Ende des Jahres.'],
        quit_alt='Abends kein Zucker, eine Gewohnheit zum Abgewöhnen in Pixi, mit Wochenraster, 304 guten Tagen und einer besten Serie von 121 Tagen',
        stats_h='Sieh, woraus dein Jahr besteht',
        stats_p=['Die Statistik zeigt, was du in jedem Monat geschafft hast, deinen besten Wochentag und die Erfolgsquote jeder Gewohnheit.',
                 'Aus deinem Jahr macht Pixi außerdem einen Jahresrückblick, eine Story zum Teilen. Und jeder Kreis taugt als Poster, zum Verschicken oder für die Wand.'],
        stats_alt='Statistik in Pixi für 2026 mit erledigten Tagen pro Monat, dem besten Wochentag und der Erfolgsquote jeder Gewohnheit',
        priv_h='Privat gedacht',
        priv=[('Kein Konto', 'Deine Gewohnheiten liegen nur auf deinem iPhone. Es gibt keine Anmeldung und keinen Server, der sie speichert.'),
              ('Keine Werbung', 'Pixi zeigt keine Werbung. Anonyme Nutzungsstatistiken helfen, die App zu verbessern, nie die Namen deiner Gewohnheiten oder deine Notizen. Käufe laufen über Apple.'),
              ('Deine Daten gehören dir', 'Exportiere alles als CSV-Tabelle oder als vollständige Sicherung im JSON-Format und spiel es jederzeit wieder ein.')],
        pro_h='Kostenlos, und Pixi Pro für alle, die mehr wollen', pro_p='Pixi ist mit bis zu vier Gewohnheiten kostenlos, ohne Zeitlimit. Pixi Pro ist für alle, denen vier nicht reichen.',
        free_t='Kostenlos', free_sub='Ohne Zeitlimit',
        free=['Bis zu vier Gewohnheiten', 'Karten, Tabelle und Jahreskreise', 'Widgets für den Homescreen', 'Eine Erinnerung pro Gewohnheit und der tägliche Check-in', 'Statistik, dein Jahr teilen und Export', 'Hell und dunkel'],
        pro_t='Pixi Pro', pro_sub='Monatsabo mit 7 Tagen gratis oder Einmalkauf',
        pro=['Unbegrenzt viele Gewohnheiten', 'Bis zu drei Erinnerungen pro Gewohnheit', 'Alle Farbthemen', 'Hilft einem Solo-Entwickler'],
        pro_note='Die Preise siehst du im App Store in deiner Währung. Das Monatsabo verlängert sich automatisch, bis du es in den Einstellungen deines Apple Accounts kündigst. Der Einmalkauf läuft ganz ohne Abo.',
        faq_h='Fragen und Antworten',
        faqs=[('Ist Pixi kostenlos?', '<p>Ja. Pixi ist mit bis zu vier Gewohnheiten kostenlos und hat kein Zeitlimit. Widgets, Statistik, das Teilen deines Jahres und der Export sind dabei. Pixi Pro schaltet unbegrenzt viele Gewohnheiten, bis zu drei Erinnerungen pro Gewohnheit und alle Farbthemen frei. Du kannst das Monatsabo 7 Tage gratis testen oder einmal zahlen und Pixi Pro für immer behalten.</p>'),
              ('Was ist der Jahreskreis?', '<p>Jede Gewohnheit bekommt einen Kreis mit einem Feld für jeden Tag des Jahres, nach Monaten sortiert. Hakst du einen Tag ab, bekommt sein Feld die Farbe der Gewohnheit. Tage, an denen es nur ein bisschen war, bleiben blasser. Nach ein paar Wochen siehst du auf einen Blick, wie dein Jahr läuft.</p>'),
              ('Kann ich Gewohnheiten tracken, die nicht täglich sind?', '<p>Ja. Eine Gewohnheit kann jeden Tag zählen, ein paarmal pro Woche oder ein paarmal im Monat. Erinnerungen stellst du für die Wochentage ein, die du willst.</p>'),
              ('Kann ich mir mit Pixi etwas abgewöhnen?', '<p>Ja. Beim Abgewöhnen zählt Pixi deine sauberen Tage statt der Haken. Einen Ausrutscher trägst du mit einem Tipp ein und kannst ein paar Worte dazuschreiben.</p>'),
              ('Gibt es Widgets?', '<p>Ja, zwei für den Homescreen: ein kleines für eine einzelne Gewohnheit und ein mittleres für deinen Tag. Abhaken kannst du direkt im Widget.</p>'),
              ('Kann ich einen verpassten Tag nachtragen?', '<p>Ja. Tippe den Tag in der Tabelle oder im Kalender der Gewohnheit an und hak ihn nachträglich ab. Zu jedem Tag kannst du eine Notiz schreiben.</p>'),
              ('Wo liegen meine Daten?', '<p>Nur auf deinem iPhone. Pixi hat kein Konto und keinen Server, der deine Gewohnheiten speichert. In den Einstellungen kannst du alles als CSV oder JSON exportieren und wieder einspielen.</p>'),
              ('Gibt es einen Dark Mode?', '<p>Ja. Pixi folgt deinem iPhone, oder du wählst in den Einstellungen hell oder dunkel. Die Widgets ziehen mit.</p>'),
              ('Gibt es Pixi für Android?', '<p>Im Moment nicht. Pixi gibt es für das iPhone im App Store.</p>'),
              ('Ich will am 1. Januar anfangen. Wie bereite ich mich vor?', '<p>Der <a href="{calc}">Vorsätze-Rechner</a> macht aus bis zu vier Vorsätzen Schritte pro Tag und pro Woche. Wer lieber auf Papier arbeitet, kann die <a href="{tracker}">Habit Tracker Vorlage</a> und den <a href="{calendar}">Jahreskalender 2027</a> kostenlos ausdrucken.</p>')],
        maker_h='Gebaut von Caspar',
        maker='Hi, ich bin Caspar, Indie-Entwickler in Berlin. Ich baue Pixi allein und lese jede Nachricht. Wenn etwas fehlt oder nicht funktioniert, schreib mir auf <a href="{x}" rel="noopener">X (@casparbuilds)</a> oder per <a href="mailto:{mail}?subject=Pixi">E-Mail</a>.',
        final_h='Dein Kreis beginnt an dem Tag, an dem du anfängst', final_p='Du musst nicht auf den 1. Januar warten. Leg heute eine Gewohnheit an, hak sie ab, und das erste Feld ist gefüllt.',
        final_alt='Ein Jahreskreis in Pixi mit einem Feld für jeden Tag',
    ),
}


def _phone(rel, lang, name, alt, first=False):
    extra = 'fetchpriority="high"' if first else 'loading="lazy" decoding="async"'
    return f'<figure class="phone"><img src="{rel}img/ny/{name}-{lang}.webp" width="540" height="1169" alt="{esc(alt)}" {extra}></figure>'


def build(lang):
    h, t, path = H[lang], T[lang], PATH[lang]
    rel = '../' * path.count('/')
    other = 'de' if lang == 'en' else 'en'
    guides = (texts_en if lang == 'en' else texts_de).ALL
    assert len(guides) == len(h['guides'])
    calc_url = rel + calc.PAGE[lang]['path']
    links = dict(calc=calc_url, tracker=rel + guides[3]['path'], calendar=rel + guides[2]['path'])
    faqs = [(q, a.format(**links)) for q, a in h['faqs']]

    app = {'@type': 'MobileApplication', '@id': BASE + path + '#app', 'name': h['store_name'], 'alternateName': 'Pixi', 'operatingSystem': 'iOS',
           'applicationCategory': 'LifestyleApplication', 'description': h['ld_desc'], 'url': BASE + path, 'image': BASE + 'img/ny/apple-touch-icon.png',
           'screenshot': [f'{BASE}img/ny/{n}-{lang}.webp' for n in SHOTS], 'installUrl': t['app_url'], 'downloadUrl': t['app_url'],
           'offers': {'@type': 'Offer', 'price': 0, 'priceCurrency': 'EUR'}, 'inLanguage': ['en', 'de'], 'author': PERSON, 'publisher': PERSON}
    site = {'@type': 'WebSite', '@id': BASE + path + '#site', 'name': 'Pixi', 'url': BASE + path, 'inLanguage': lang, 'publisher': PERSON}
    head_html = head(lang, h['title'], h['desc'], path, rel, alternates=PATH, ld=[graph(app, site, faq_ld(faqs))])

    steps = ''.join(f'<li>{_phone(rel, lang, shot, alt)}<div><span class="step-n">{i}</span><h3>{esc(st)}</h3><p>{esc(sp)}</p></div></li>'
                    for i, (shot, st, sp, alt) in enumerate(h['steps'], 1))
    points = lambda items: ''.join(f'<li><h3>{esc(a)}</h3><p>{esc(b)}</p></li>' for a, b in items)
    paras = lambda items: ''.join(f'<p>{esc(p)}</p>' for p in items)
    gcards = ''.join(f'<li><a href="{rel}{g["path"]}"><span class="gt">{esc(g["crumb"])}</span><span class="gd">{esc(d)}</span></a></li>' for g, d in zip(guides, h['guides']))
    widgets = ''.join(f'<img class="{c}" src="{rel}img/ny/{n}-{lang}.webp" width="{w}" height="{hh}" alt="{esc(a)}" loading="lazy" decoding="async">'
                      for (c, n, w, hh), a in zip((('w-m', 'widget-medium', 676, 316), ('w-s', 'widget-small', 316, 316), ('w-s', 'widget-small-quit', 316, 316)), h['wid_alt']))
    li = lambda items: ''.join(f'<li>{esc(x)}</li>' for x in items)

    body = f'''<section class="hero">
  <div class="wrap hero-in">
    <div>
      <p class="kicker">{h["kicker"]}</p>
      <h1>{h["h1"]}</h1>
      <p class="lead">{h["lead"]}</p>
      <div class="hero-cta">{app_button(lang)}<p class="hero-note">{h["note"]}</p></div>
    </div>
    <div class="hero-art">
      <img class="yc" src="{rel}img/ny/circle-big-{lang}.webp" width="900" height="900" alt="" aria-hidden="true">
      {_phone(rel, lang, 'circles', h['hero_alt'], first=True)}
    </div>
  </div>
</section>
<section class="sec" id="how" aria-labelledby="how-h">
  <div class="wrap">
    <div class="sec-head"><h2 id="how-h">{h["how_h"]}</h2><p>{h["how_p"]}</p></div>
    <ol class="steps">{steps}</ol>
  </div>
</section>
<section class="sec sec-ny" id="new-year" aria-labelledby="ny-h">
  <div class="wrap">
    <div class="nyb">
      <div>
        <p class="tag">{h["ny_tag"]}</p>
        <h2 id="ny-h">{h["ny_h"]}</h2>
        <p>{h["ny_p"]}</p>
        <a class="btn" href="{calc_url}">{h["ny_btn"]}</a>
      </div>
      <img src="{rel}img/ny/ring-dark.svg" width="220" height="220" alt="" loading="lazy">
    </div>
    <h3 class="gcards-h">{h["ny_guides_h"]}</h3>
    <ul class="gcards">{gcards}</ul>
    <p class="gcards-all"><a href="{rel}{t["guides_path"]}">{h["ny_all"]}</a></p>
  </div>
</section>
<section class="sec sec-alt" id="views" aria-labelledby="views-h">
  <div class="wrap">
    <div class="sec-head"><h2 id="views-h">{h["views_h"]}</h2><p>{h["views_p"]}</p></div>
    <ul class="points">{points(h["views"])}</ul>
  </div>
</section>
<section class="sec" aria-labelledby="wid-h">
  <div class="wrap split">
    <div><h2 id="wid-h">{h["wid_h"]}</h2>{paras(h["wid_p"])}</div>
    <div class="split-art pair">{_phone(rel, lang, 'reminders', h['rem_alt'])}<div class="wcol">{widgets}</div></div>
  </div>
</section>
<section class="sec sec-alt" aria-labelledby="quit-h">
  <div class="wrap split rev">
    <div><h2 id="quit-h">{h["quit_h"]}</h2>{paras(h["quit_p"])}</div>
    <div class="split-art">{_phone(rel, lang, 'quit', h['quit_alt'])}</div>
  </div>
</section>
<section class="sec" aria-labelledby="stats-h">
  <div class="wrap split">
    <div><h2 id="stats-h">{h["stats_h"]}</h2>{paras(h["stats_p"])}</div>
    <div class="split-art">{_phone(rel, lang, 'stats', h['stats_alt'])}</div>
  </div>
</section>
<section class="sec sec-alt" aria-labelledby="priv-h">
  <div class="wrap">
    <div class="sec-head"><h2 id="priv-h">{h["priv_h"]}</h2></div>
    <ul class="points">{points(h["priv"])}</ul>
  </div>
</section>
<section class="sec" id="pro" aria-labelledby="pro-h">
  <div class="wrap">
    <div class="sec-head"><h2 id="pro-h">{h["pro_h"]}</h2><p>{h["pro_p"]}</p></div>
    <div class="plans">
      <div class="plan"><h3>{h["free_t"]}</h3><p class="sub">{h["free_sub"]}</p><ul>{li(h["free"])}</ul></div>
      <div class="plan pro"><h3>{h["pro_t"]}</h3><p class="sub">{h["pro_sub"]}</p><ul>{li(h["pro"])}</ul></div>
    </div>
    <p class="plans-note">{h["pro_note"]}</p>
  </div>
</section>
<section class="sec sec-alt">
  <div class="wrap">
    {faq_html(faqs, h["faq_h"])}
  </div>
</section>
<section class="sec" aria-labelledby="maker-h">
  <div class="wrap">
    <div class="maker"><img src="{rel}img/ny/icon-192.webp" width="120" height="120" alt="" loading="lazy"><div><h2 id="maker-h" class="cta-t">{h["maker_h"]}</h2><p>{h["maker"].format(x=X_URL, mail=EMAIL)}</p></div></div>
  </div>
</section>
<section class="final" aria-labelledby="final-h">
  <div class="wrap">
    <img src="{rel}img/ny/circle-big-{lang}.webp" width="180" height="180" alt="{esc(h["final_alt"])}" loading="lazy">
    <h2 id="final-h">{h["final_h"]}</h2>
    <p>{h["final_p"]}</p>
    {app_button(lang)}
  </div>
</section>'''
    return path, page(head_html, body, lang, rel, rel + PATH[other], body_class='home')
