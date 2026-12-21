"""The New Year's resolution calculator page (EN and DE). The logic is in docs/ny/calc.js."""
import json, re
from shell import *
import printables

# Until the app version that can take over a plan (2.1.1) is live, the result only links to the App Store.
APP_IMPORT = False

ICON_KEYS = ['book', 'run', 'dumbbell', 'person_walking', 'piggy_bank', 'cigarette_off', 'wine_off', 'candy_off', 'smartphone', 'moon', 'lotus', 'graduation_cap', 'star']


def app_icons():
    """The app's own line icons (lib/core/icons*.dart), so the page shows what the app will show."""
    src = open(ROOT + 'lib/core/icons.dart', encoding='utf-8').read() + open(ROOT + 'lib/core/icons_more.dart', encoding='utf-8').read()
    out = {}
    for k in ICON_KEYS:
        m = re.search(r"^\s*'" + k + r"':\s*'(.*?)',?\s*$", src, re.M)
        assert m, k
        out[k] = m.group(1)
    return out


S = {
    'en': dict(
        back='Back', next='Next', next_n='Next ({n} picked)', finish='Show my year', step_of='Resolution {n} of {m}',
        pick_h='What do you want from {Y}?', pick_hint='Pick up to four. Fewer is better: one resolution you keep beats four you drop in February.',
        rem_h='When should Pixi remind you?', rem_hint='One reminder a day is enough. You can change it per habit later.',
        rem_am='Morning, 8 am', rem_noon='Midday, 12:30', rem_pm='Evening, 8 pm', rem_none='No reminder',
        res_h='Your {Y} in numbers', res_hint='If you start on 1 January and keep going until 31 December.', res_hint_now='If you start today and keep going until 31 December, {d} days.',
        day66='<b>Day 66 is {date}.</b> In a study at University College London, a new daily habit took 66 days on average to feel automatic, with a range from 18 to 254 days. Missing a single day made no measurable difference.',
        next_h='Put this plan on your phone',
        next_steps=['Tap the button. Your plan is copied and the App Store opens.', 'Install Pixi and open it.', 'On the first screen, tap <b>Paste my plan from the resolution calculator</b>. Your habits are set up, ready to tick off.'],
        cta_copy='Copy my plan and get Pixi', cta_open='I already have Pixi: open my plan in the app', copied='Plan copied. Opening the App Store.',
        next_manual='Add these as habits in Pixi and tick them off day by day. Each day fills one field in your year circle. Up to four habits are free.',
        cta_get='Get Pixi in the App Store', copy_link='Copy the link to my result', link_copied='Link copied', again='Start again',
        o=dict(
            read=dict(label='Read more', q=dict(books='How many books in {Y}?', pages='How long is a typical book?'), chip=dict(books='{v} books', pages='{v} pages'),
                      big='{books} books', do='Read {p} pages a day', sub='About {m} minutes a day at two minutes a page.', name='Read {p} pages', note='{books} books in {Y}'),
            run=dict(label='Run', q=dict(dist='How far do you want to run in {Y}?', per='How many runs a week?'), chip=dict(dist='{v} {u}', per='{v} runs'),
                     big='{dist} {u}', do='{per} runs a week, {each} {u} each', sub='{n} runs until 31 December.', name='Run {each} {u}', note='{dist} {u} in {Y}'),
            workout=dict(label='Work out', q=dict(per='How many workouts a week?', min='How long is one workout?'), chip=dict(per='{v} times', min='{v} min'),
                         big='{n} workouts', do='{per} times a week, {min} minutes each', sub='{hours} hours of training in {Y}.', name='Workout', note='{min} minutes'),
            walk=dict(label='Walk every day', q=dict(min='How long is your daily walk?'), chip=dict(min='{v} min'),
                      big='{hours} hours outside', do='Walk {min} minutes a day', sub='Roughly {dist} miles at an easy pace.', name='Walk {min} minutes', note='{hours} hours in {Y}'),
            save=dict(label='Save money', q=dict(sum='How much do you want to save in {Y}?'), chip=dict(sum='{cur}{v}'),
                      big='{cur}{sum}', do='Put {cur}{w} aside every week', sub='That is {cur}{day} a day.', name='Put {cur}{w} aside', note='{cur}{sum} by December'),
            smoke=dict(label='Quit smoking', q=dict(cigs='How many cigarettes a day now?', price='What does a pack of 20 cost?'), chip=dict(cigs='{v} a day', price='{cur}{v}'),
                       big='{cur}{money} not spent', do='No cigarettes, one day at a time', sub='{n} cigarettes you will not smoke.', name='No cigarettes', note='{cur}{money} saved by December'),
            alcohol=dict(label='Drink less alcohol', q=dict(free='How many alcohol free days a week?'), chip=dict(free='{v} days', free_7='Every day'),
                         big='{days} alcohol free days', do='{free} alcohol free days a week', sub='That is {pct} percent of the year.', name='Alcohol free day', note='{days} days in {Y}',
                         do_all='No alcohol, one day at a time', sub_all='Every clean day fills a field in your year circle.', name_all='No alcohol', note_all='{days} days in {Y}'),
            sugar=dict(label='Less sugar', q=dict(free='How many days a week without sweets?'), chip=dict(free='{v} days', free_7='Every day'),
                       big='{days} days without sweets', do='{free} days a week without sweets', sub='That is {pct} percent of the year.', name='Day without sweets', note='{days} days in {Y}',
                       do_all='No sweets, one day at a time', sub_all='Every clean day fills a field in your year circle.', name_all='No sweets', note_all='{days} days in {Y}'),
            phone=dict(label='Less phone', q=dict(less='How much less screen time a day?'), chip=dict(less='{v} min', less_60='1 hour', less_120='2 hours'),
                       big='{hours} hours back', do='{less} minutes less on your phone every day', sub='That is {fd} full days, around the clock.', name='{less} min less phone', note='{hours} hours back in {Y}'),
            sleep=dict(label='Go to bed earlier', q=dict(bed='When do you want to be in bed?', nights='On how many nights?'), chip=dict(nights='{v} nights', nights_5='Before work days', nights_7='Every night'),
                       big='{n} early nights', do='In bed by {bed}', sub='A fixed time is easier to keep than a number of hours.', name='In bed by {bed}', note='{n} nights in {Y}'),
            meditate=dict(label='Meditate', q=dict(min='How long each day?'), chip=dict(min='{v} min'),
                          big='{hours} hours of calm', do='Meditate {min} minutes a day', sub='{d} short sessions, not a few long ones.', name='Meditate {min} minutes', note='{hours} hours in {Y}'),
            learn=dict(label='Learn something', q=dict(min='How long is one session?', days='On how many days a week?'), chip=dict(min='{v} min', days='{v} days'),
                       big='{hours} hours of practice', do='{min} minutes on {days} days a week', sub='{n} sessions until 31 December.', name='Learn {min} minutes', note='{hours} hours in {Y}'),
            own=dict(label='Something else', ph='For example: call a friend', q=dict(name='What is it?', per='How often?'), chip=dict(per='{v} times a week', per_1='Once a week', per_7='Every day'),
                     big='{n} times', do='{name}, {per} times a week', sub='Small and often beats big and rare.', name='{name}', note='{n} times in {Y}',
                     do_all='{name}, every day', do_one='{name}, once a week'),
        )),
    'de': dict(
        back='Zurück', next='Weiter', next_n='Weiter ({n} gewählt)', finish='Mein Jahr zeigen', step_of='Vorsatz {n} von {m}',
        pick_h='Was nimmst du dir für {Y} vor?', pick_hint='Wähle bis zu vier. Weniger ist besser: Ein Vorsatz, den du hältst, schlägt vier, die im Februar weg sind.',
        rem_h='Wann soll Pixi dich erinnern?', rem_hint='Eine Erinnerung am Tag reicht. Du kannst sie später pro Gewohnheit ändern.',
        rem_am='Morgens, 8 Uhr', rem_noon='Mittags, 12:30 Uhr', rem_pm='Abends, 20 Uhr', rem_none='Keine Erinnerung',
        res_h='Dein {Y} in Zahlen', res_hint='Wenn du am 1. Januar anfängst und bis zum 31. Dezember dranbleibst.', res_hint_now='Wenn du heute anfängst und bis zum 31. Dezember dranbleibst, das sind {d} Tage.',
        day66='<b>Tag 66 ist der {date}.</b> In einer Studie des University College London brauchte eine neue tägliche Gewohnheit im Schnitt 66 Tage, bis sie sich automatisch anfühlte. Die Spanne reichte von 18 bis 254 Tagen. Ein einzelner verpasster Tag machte keinen messbaren Unterschied.',
        next_h='Hol dir den Plan aufs Handy',
        next_steps=['Tippe auf den Knopf. Dein Plan wird kopiert und der App Store öffnet sich.', 'Lade Pixi und öffne die App.', 'Tippe auf dem ersten Bildschirm auf <b>Plan aus dem Vorsätze-Rechner einfügen</b>. Deine Gewohnheiten sind angelegt und du kannst abhaken.'],
        cta_copy='Plan kopieren und Pixi laden', cta_open='Ich habe Pixi schon: Plan in der App öffnen', copied='Plan kopiert. Der App Store öffnet sich.',
        next_manual='Leg diese Vorsätze als Gewohnheiten in Pixi an und hake sie Tag für Tag ab. Jeder Tag füllt ein Feld in deinem Jahreskreis. Bis zu vier Gewohnheiten sind kostenlos.',
        cta_get='Pixi im App Store laden', copy_link='Link zu meinem Ergebnis kopieren', link_copied='Link kopiert', again='Neu starten',
        o=dict(
            read=dict(label='Mehr lesen', q=dict(books='Wie viele Bücher in {Y}?', pages='Wie dick ist ein typisches Buch?'), chip=dict(books='{v} Bücher', pages='{v} Seiten'),
                      big='{books} Bücher', do='{p} Seiten am Tag lesen', sub='Etwa {m} Minuten am Tag bei zwei Minuten pro Seite.', name='{p} Seiten lesen', note='{books} Bücher in {Y}'),
            run=dict(label='Laufen', q=dict(dist='Wie weit willst du {Y} laufen?', per='Wie viele Läufe pro Woche?'), chip=dict(dist='{v} {u}', per='{v} Läufe'),
                     big='{dist} {u}', do='{per} Läufe pro Woche, je {each} {u}', sub='{n} Läufe bis zum 31. Dezember.', name='{each} {u} laufen', note='{dist} {u} in {Y}'),
            workout=dict(label='Sport machen', q=dict(per='Wie oft pro Woche?', min='Wie lang ist ein Training?'), chip=dict(per='{v} mal', min='{v} Min.'),
                         big='{n} Trainings', do='{per} mal pro Woche, je {min} Minuten', sub='{hours} Stunden Training in {Y}.', name='Training', note='{min} Minuten'),
            walk=dict(label='Täglich spazieren', q=dict(min='Wie lang ist dein täglicher Spaziergang?'), chip=dict(min='{v} Min.'),
                      big='{hours} Stunden draußen', do='{min} Minuten am Tag gehen', sub='Rund {dist} km bei gemütlichem Tempo.', name='{min} Minuten gehen', note='{hours} Stunden in {Y}'),
            save=dict(label='Geld sparen', q=dict(sum='Wie viel willst du {Y} sparen?'), chip=dict(sum='{v} {cur}'),
                      big='{sum} {cur}', do='Jede Woche {w} {cur} zurücklegen', sub='Das sind {day} {cur} am Tag.', name='{w} {cur} zurücklegen', note='{sum} {cur} bis Dezember'),
            smoke=dict(label='Rauchen aufhören', q=dict(cigs='Wie viele Zigaretten am Tag sind es jetzt?', price='Was kostet eine Schachtel mit 20?'), chip=dict(cigs='{v} am Tag', price='{v} {cur}'),
                       big='{money} {cur} nicht ausgegeben', do='Keine Zigaretten, einen Tag nach dem anderen', sub='{n} Zigaretten, die du nicht rauchst.', name='Keine Zigaretten', note='{money} {cur} gespart bis Dezember'),
            alcohol=dict(label='Weniger Alkohol', q=dict(free='Wie viele alkoholfreie Tage pro Woche?'), chip=dict(free='{v} Tage', free_7='Jeden Tag'),
                         big='{days} alkoholfreie Tage', do='{free} alkoholfreie Tage pro Woche', sub='Das sind {pct} Prozent des Jahres.', name='Alkoholfreier Tag', note='{days} Tage in {Y}',
                         do_all='Kein Alkohol, einen Tag nach dem anderen', sub_all='Jeder saubere Tag füllt ein Feld in deinem Jahreskreis.', name_all='Kein Alkohol', note_all='{days} Tage in {Y}'),
            sugar=dict(label='Weniger Zucker', q=dict(free='Wie viele Tage pro Woche ohne Süßes?'), chip=dict(free='{v} Tage', free_7='Jeden Tag'),
                       big='{days} Tage ohne Süßes', do='{free} Tage pro Woche ohne Süßes', sub='Das sind {pct} Prozent des Jahres.', name='Tag ohne Süßes', note='{days} Tage in {Y}',
                       do_all='Keine Süßigkeiten, einen Tag nach dem anderen', sub_all='Jeder saubere Tag füllt ein Feld in deinem Jahreskreis.', name_all='Keine Süßigkeiten', note_all='{days} Tage in {Y}'),
            phone=dict(label='Weniger Handy', q=dict(less='Wie viel weniger Bildschirmzeit am Tag?'), chip=dict(less='{v} Min.', less_60='1 Stunde', less_120='2 Stunden'),
                       big='{hours} Stunden zurück', do='Jeden Tag {less} Minuten weniger am Handy', sub='Das sind {fd} volle Tage, rund um die Uhr.', name='{less} Min. weniger Handy', note='{hours} Stunden zurück in {Y}'),
            sleep=dict(label='Früher ins Bett', q=dict(bed='Wann willst du im Bett sein?', nights='An wie vielen Abenden?'), chip=dict(nights='{v} Abende', nights_5='Vor Arbeitstagen', nights_7='Jeden Abend'),
                       big='{n} frühe Abende', do='Um {bed} im Bett', sub='Eine feste Uhrzeit hält sich leichter als eine Stundenzahl.', name='Um {bed} im Bett', note='{n} Abende in {Y}'),
            meditate=dict(label='Meditieren', q=dict(min='Wie lange pro Tag?'), chip=dict(min='{v} Min.'),
                          big='{hours} Stunden Ruhe', do='{min} Minuten am Tag meditieren', sub='{d} kurze Einheiten statt weniger langer.', name='{min} Minuten meditieren', note='{hours} Stunden in {Y}'),
            learn=dict(label='Etwas lernen', q=dict(min='Wie lang ist eine Einheit?', days='An wie vielen Tagen pro Woche?'), chip=dict(min='{v} Min.', days='{v} Tage'),
                       big='{hours} Stunden Übung', do='{min} Minuten an {days} Tagen pro Woche', sub='{n} Einheiten bis zum 31. Dezember.', name='{min} Minuten lernen', note='{hours} Stunden in {Y}'),
            own=dict(label='Etwas anderes', ph='Zum Beispiel: Freunde anrufen', q=dict(name='Was ist es?', per='Wie oft?'), chip=dict(per='{v} mal pro Woche', per_1='Einmal pro Woche', per_7='Jeden Tag'),
                     big='{n} mal', do='{name}, {per} mal pro Woche', sub='Klein und oft schlägt groß und selten.', name='{name}', note='{n} mal in {Y}',
                     do_all='{name}, jeden Tag', do_one='{name}, einmal pro Woche'),
        )),
}

PAGE = {
    'en': dict(
        path='new-year-resolution-calculator/', title="New Year's Resolution Calculator for 2027 | Pixi",
        desc="Free New Year's resolution calculator: pick up to four resolutions, answer a few questions and see your 2027 in numbers, per day and for the whole year.",
        h1="New Year's resolution calculator", crumb='Resolution calculator',
        lead='Pick what you want from 2027, answer one or two questions each, and see what it comes to: per day, per week and by 31 December.',
        noscript='The calculator needs JavaScript. You can still read how it works below.',
        how_h='How the calculator works',
        how=['<p>A resolution like <em>read more</em> is hard to keep because it never tells you what to do today. The calculator turns it around. You say where you want to be on 31 December, and it works out the small thing that gets you there: ten pages, three runs, twenty dollars.</p>',
             '<p>It counts from 1 January 2027, or from today if the year has already started, to the end of the year. Weekly goals use the number of weeks in that span. Nothing you enter leaves your browser. The result is stored in the link of the page, so you can bookmark it or send it to yourself.</p>'],
        assume_h='What the numbers assume',
        assume=[('Reading', 'Two minutes per page. A fast reader needs less, a dense textbook more.'), ('Walking', 'An easy 3 miles per hour.'), ('Smoking', 'Packs of 20 at the price you choose. Prices differ a lot by state and country.'),
                ('Phone', 'One full day is 24 hours, so 365 hours are a little over 15 days.'), ('Day 66', 'The average from Lally et al. 2010, European Journal of Social Psychology. It is an average, not a promise.')],
        why_h='Why at most four',
        why='<p>Every resolution you add competes for the same attention. In Pixi the free plan covers four habits, and that is a sensible ceiling for a new year anyway. If you are unsure, pick the one that would make the other ones easier, usually sleep or movement. The guide on <a href="{rel}guides/how-to-keep-new-years-resolutions/">how to keep your resolutions</a> goes through what the research says.</p>',
        faqs=[('Is the calculator free?', '<p>Yes. There is no sign up and nothing you enter is sent anywhere. The numbers are worked out in your browser.</p>'),
              ('Do I need the Pixi app to use it?', '<p>No. The result works on its own, and you can track it on paper with the free <a href="{rel}guides/habit-tracker-printable/">habit tracker printable</a>. Pixi is there if you would like reminders and a year circle that fills up as you go.</p>'),
              ('Can I change the numbers later?', '<p>Yes. Tap <em>Start again</em> under the result, or change the habit in the app. A goal you adjust in March is still a goal you kept.</p>'),
              ('What if I start after 1 January?', '<p>From January on, the calculator counts from today to 31 December and tells you how many days that is. Starting on 14 February works just as well as starting on New Year\'s Day.</p>')],
        related=[('How to keep your New Year\'s resolutions', 'guides/how-to-keep-new-years-resolutions/', 'What four studies say, turned into seven steps.'),
                 ('New Year\'s resolution ideas for 2027', 'guides/new-years-resolution-ideas/', '60 ideas you can tick off, sorted by area of life.'),
                 ('Habit tracker printable', 'guides/habit-tracker-printable/', 'A year grid and a year circle to print, free.')]),
    'de': dict(
        path='de/vorsaetze-rechner/', title='Vorsätze-Rechner 2027: Dein Jahr in Zahlen | Pixi',
        desc='Kostenloser Vorsätze-Rechner: Wähle bis zu vier Neujahrsvorsätze, beantworte ein paar Fragen und sieh dein 2027 in Zahlen, pro Tag und für das ganze Jahr.',
        h1='Vorsätze-Rechner für 2027', crumb='Vorsätze-Rechner',
        lead='Wähle, was du dir für 2027 vornimmst, beantworte je ein oder zwei Fragen und sieh, was dabei herauskommt: pro Tag, pro Woche und bis zum 31. Dezember.',
        noscript='Der Rechner braucht JavaScript. Wie er rechnet, steht weiter unten.',
        how_h='So rechnet der Rechner',
        how=['<p>Ein Vorsatz wie <em>mehr lesen</em> hält selten, weil er dir nie sagt, was heute dran ist. Der Rechner dreht das um. Du sagst, wo du am 31. Dezember stehen willst, und er rechnet aus, welcher kleine Schritt dich dorthin bringt: zehn Seiten, drei Läufe, zwanzig Euro.</p>',
             '<p>Gezählt wird vom 1. Januar 2027 bis zum Jahresende, oder ab heute, wenn das Jahr schon läuft. Wochenziele rechnen mit der Zahl der Wochen in diesem Zeitraum. Was du eingibst, verlässt deinen Browser nicht. Das Ergebnis steckt im Link der Seite, du kannst ihn also speichern oder dir selbst schicken.</p>'],
        assume_h='Womit der Rechner rechnet',
        assume=[('Lesen', 'Zwei Minuten pro Seite. Wer schnell liest, braucht weniger, ein dichtes Sachbuch mehr.'), ('Spazieren', 'Gemütliche 5 km pro Stunde.'), ('Rauchen', 'Schachteln mit 20 Stück zu dem Preis, den du wählst.'),
                ('Handy', 'Ein voller Tag hat 24 Stunden, 365 Stunden sind also gut 15 Tage.'), ('Tag 66', 'Der Durchschnitt aus Lally u. a. 2010, European Journal of Social Psychology. Ein Mittelwert, kein Versprechen.')],
        why_h='Warum höchstens vier',
        why='<p>Jeder weitere Vorsatz konkurriert um dieselbe Aufmerksamkeit. In Pixi sind vier Gewohnheiten kostenlos, und das ist für ein neues Jahr ohnehin eine vernünftige Obergrenze. Wenn du unsicher bist, nimm den Vorsatz, der die anderen leichter macht, meist Schlaf oder Bewegung. Im Ratgeber <a href="{rel}de/ratgeber/gute-vorsaetze-umsetzen/">Gute Vorsätze umsetzen</a> steht, was die Forschung dazu sagt.</p>',
        faqs=[('Ist der Rechner kostenlos?', '<p>Ja. Es gibt keine Anmeldung und deine Eingaben werden nirgendwohin geschickt. Gerechnet wird in deinem Browser.</p>'),
              ('Brauche ich die Pixi-App dafür?', '<p>Nein. Das Ergebnis steht für sich, und du kannst es auch auf Papier verfolgen, mit der kostenlosen <a href="{rel}de/ratgeber/habit-tracker-vorlage/">Habit Tracker Vorlage</a>. Pixi ist für alle, die Erinnerungen möchten und einen Jahreskreis, der sich nach und nach füllt.</p>'),
              ('Kann ich die Zahlen später ändern?', '<p>Ja. Tippe unter dem Ergebnis auf <em>Neu starten</em> oder ändere die Gewohnheit in der App. Ein Ziel, das du im März anpasst, ist immer noch ein Ziel, an dem du drangeblieben bist.</p>'),
              ('Was ist, wenn ich nach dem 1. Januar anfange?', '<p>Ab Januar zählt der Rechner von heute bis zum 31. Dezember und sagt dir, wie viele Tage das sind. Am 14. Februar anzufangen funktioniert genauso gut wie an Neujahr.</p>')],
        related=[('Gute Vorsätze umsetzen', 'de/ratgeber/gute-vorsaetze-umsetzen/', 'Was vier Studien sagen, in sieben Schritten.'),
                 ('Neujahrsvorsätze 2027: Ideen', 'de/ratgeber/neujahrsvorsaetze-ideen/', '60 Ideen zum Abhaken, nach Lebensbereich sortiert.'),
                 ('Habit Tracker Vorlage', 'de/ratgeber/habit-tracker-vorlage/', 'Jahresraster und Jahreskreis zum Ausdrucken, kostenlos.')]),
}
ALT = {'en': PAGE['en']['path'], 'de': PAGE['de']['path']}


def build(lang):
    P, t = PAGE[lang], T[lang]
    path = P['path']
    rel = '../' * (path.strip('/').count('/') + 1)
    cr = [('Pixi', '' if lang == 'en' else 'de/'), (P['crumb'], path)]
    faqs = [(q, a.replace('{rel}', rel)) for q, a in P['faqs']]
    webapp = {'@type': 'WebApplication', 'name': P['h1'], 'url': BASE + path, 'description': P['desc'], 'applicationCategory': 'LifestyleApplication',
              'operatingSystem': 'Any', 'inLanguage': lang, 'offers': {'@type': 'Offer', 'price': 0, 'priceCurrency': 'EUR'}, 'author': PERSON}
    h = head(lang, P['title'], P['desc'], path, rel, alternates=ALT, ld=[graph(webapp, crumbs_ld(cr), faq_ld(faqs))])
    cfg = dict(lang=lang, locale='en-US' if lang == 'en' else 'de-DE', s=S[lang], icons=app_icons(), appUrl=t['app_url'], importOn=APP_IMPORT,
               cur='$' if lang == 'en' else '€', unit='mi' if lang == 'en' else 'km', packs=[8, 10, 12, 15] if lang == 'en' else [8, 9, 10, 12])
    ring = f'<img src="{rel}img/ny/ring.svg" width="120" height="120" alt="">'
    rows = ''.join(f'<tr><td><strong>{esc(a)}</strong></td><td>{esc(b)}</td></tr>' for a, b in P['assume'])
    other = 'de' if lang == 'en' else 'en'
    cfg_js = json.dumps(cfg, ensure_ascii=False, separators=(',', ':')).replace('</', '<' + chr(92) + '/')
    body = f'''<div class="calc-page">
{crumbs_html(cr, rel, 'Breadcrumb' if lang == 'en' else 'Brotkrumen')}
<h1>{esc(P['h1'])}</h1>
<p class="lead">{P['lead']}</p>
<section class="calc" id="calc" aria-label="{esc(P['h1'])}"><noscript><p>{P['noscript']}</p></noscript></section>
<template id="calc-ring">{ring}</template>
<article class="article" style="padding:0;max-width:none">
<h2 id="how">{P['how_h']}</h2>
{''.join(P['how'])}
<h2 id="assume">{P['assume_h']}</h2>
<div class="tbl-wrap"><table class="tbl"><tbody>{rows}</tbody></table></div>
<h2 id="why">{P['why_h']}</h2>
{P['why'].replace('{rel}', rel)}
{faq_html(faqs, 'Questions and answers' if lang == 'en' else 'Fragen und Antworten')}
{related(lang, rel, P['related'])}
{author_box(lang, rel)}
</article>
</div>
<script>window.PIXI_CALC={cfg_js};</script>
<script src="{rel}ny/calc.js" defer></script>'''
    return path, page(h, body, lang, rel, rel + ALT[other])


def teaser(lang, rel):
    """Dark box that sends readers of a guide to the calculator."""
    if lang == 'en':
        t, p, b = 'See your 2027 in numbers', 'Pick up to four resolutions and the calculator turns them into what to do each day, and what that adds up to by December.', 'Open the calculator'
    else:
        t, p, b = 'Dein 2027 in Zahlen', 'Wähle bis zu vier Vorsätze, und der Rechner macht daraus, was pro Tag zu tun ist und was bis Dezember zusammenkommt.', 'Zum Vorsätze-Rechner'
    ring = f'<img src="{rel}img/ny/ring-dark.svg" width="110" height="110" alt="" loading="lazy">'
    return f'<aside class="calc-teaser">{ring}<div><p class="ct-t">{t}</p><p>{p}</p><a class="btn" href="{rel}{PAGE[lang]["path"]}">{b}</a></div></aside>'
