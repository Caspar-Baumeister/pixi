"""The two help pages (EN docs/support.html, DE docs/de/hilfe/index.html) for Pixi as a habit tracker.

Button names in the answers are the app's own (lib/core/strings.dart), so keep them in step with the app.
"""
from shell import *

PATH = {'en': 'support.html', 'de': 'de/hilfe/'}

P = {
    'en': dict(
        title='Support and FAQ | Pixi Habit Tracker',
        desc='Help for Pixi, the habit tracker for iPhone: contact, ticking off and filling in days, reminders, widgets, Pixi Pro, backups and moving to a new iPhone.',
        h1='Support', sub='Habit Tracker &amp; Goals: Pixi', icon_alt='Pixi app icon',
        contact='<p><strong>Questions, ideas or a bug?</strong> Write to me, I usually reply within one or two days.</p>'
                '<p>Email: <a href="mailto:{mail}?subject=Pixi%20Support">{mail}</a><br>X: <a href="{x}" rel="noopener">@casparbuilds</a></p>'
                '<p class="muted">Please include your iPhone model and iOS version if something is not working. A screenshot helps a lot.</p>',
        groups=[
            ('First steps', [
                ('How do I add a habit?', '<p>Tap the plus at the top right of the home screen. Choose <em>Build a habit</em> or <em>Quit a habit</em>, give it a name, an icon and a color, and say how often it counts: <em>Every day</em>, <em>Per week</em> or <em>Per month</em>. A reminder and a category are optional.</p>'),
                ('How do I tick off a day?', '<p>Tap the check mark of the habit, in the app or on a widget. Press and hold the check mark to say how much you did: <em>Light</em>, <em>Medium</em> or <em>Full</em>. Lighter days stay paler in your year circle.</p>'),
                ('How do I fill in a day I missed?', '<p>In the table view you can tap each of the last five days directly. For older days, open the habit and tap the day in the calendar. There you choose how much you did and can add a note.</p>'),
                ('How do quit habits work?', '<p>Choose <em>Quit a habit</em> when you create it. Every day counts as clean and you only note the slips: tap the check mark on the day it happened, and tap again to take it back. The habit page shows your clean days and your best streak.</p>'),
                ('How do I switch between cards, table and year circles?', '<p>With the three buttons at the bottom of the home screen. Pixi remembers the view you used last.</p>'),
                ('How do I change, archive or delete a habit?', '<p>Open the habit and tap the pencil at the top right. At the bottom of the sheet you find <em>Archive</em> and <em>Delete</em>. An archived habit keeps its year and can come back at any time under <em>Settings</em>, <em>Archive</em>. Deleting removes the habit and its whole year for good.</p>'),
            ]),
            ('Reminders and widgets', [
                ('How do I set a reminder?', '<p>Open the habit, tap the pencil and add a reminder with a time and the weekdays you want. One reminder per habit is free, Pixi Pro allows up to three. Under <em>Settings</em>, <em>Reminders</em> you also find the <em>Daily check-in</em>, one reminder for all your habits.</p>'),
                ('A reminder does not show up.', '<p>A reminder stays quiet once the habit is done for the day, and the daily check-in stays quiet when everything is done. If nothing arrives at all, check in the iPhone <em>Settings</em> under <em>Notifications</em> that notifications are allowed for Pixi. Focus modes can also hold notifications back.</p>'),
                ('How do I add a widget?', '<p>Touch and hold an empty area of the Home Screen until the apps jiggle, tap the button at the top left to add a widget and search for Pixi. There is a small widget for one habit and a medium one for your day with your first four habits. To pick the habit of the small widget, touch and hold it and tap <em>Edit Widget</em>. You can tick off right on the widget. Widgets need iOS 17 or later.</p>'),
            ]),
            ('Your year', [
                ('How do I share or print my year?', '<p>Open a habit and tap the share icon at the top. Choose <em>Story</em>, <em>Square</em> or <em>Poster</em>, then <em>Share</em> or <em>Save image</em>. The saved image can be printed like any photo. Your year in review opens from the card at the top of the statistics.</p>'),
                ('How do I switch to dark mode or another color?', '<p>Under <em>Settings</em>, <em>Appearance</em> you choose <em>Automatic</em>, <em>Light</em> or <em>Dark</em>. Automatic follows your iPhone. <em>Theme</em> changes the accent color of the app. All color themes are part of Pixi Pro.</p>'),
            ]),
            ('Pixi Pro and purchases', [
                ('What does Pixi Pro include?', '<p>Unlimited habits, up to three reminders per habit and all color themes. Pixi itself is free with up to four habits, including widgets, statistics, sharing your year and export. You can try the monthly plan of Pixi Pro free for 7 days, or pay once for lifetime access.</p>'),
                ('How do I restore Pixi Pro on a new iPhone?', '<p>Open Pixi, go to <em>Settings</em> and tap <em>Restore purchases</em>. Use the same Apple Account you bought Pixi Pro with.</p>'),
                ('How do I cancel the monthly plan?', '<p>Open the iPhone <em>Settings</em> app, tap your name, then <em>Subscriptions</em> and <em>Pixi</em>. Cancel at least 24 hours before the current period ends. Your habits and their years stay on your iPhone either way.</p>'),
            ]),
            ('Your data', [
                ('Where is my data stored?', '<p>Only on your iPhone. Pixi has no account and no server that stores your habits. More in the <a href="{rel}privacy.html">privacy policy</a>.</p>'),
                ('How do I back up my habits or move them to a new iPhone?', '<p>Under <em>Settings</em>, <em>Export data</em> the <em>Full backup (JSON)</em> saves everything in one file. On the new iPhone choose <em>Settings</em>, <em>Import data</em> and pick that file. The import replaces everything that is in Pixi at that moment. The <em>CSV table</em> is meant for Numbers or Excel and cannot be imported again.</p>'),
                ('Is there an Android version?', '<p>Not at the moment. Pixi is available for iPhone on the App Store.</p>'),
                ('Is Pixi a medical app?', '<p>No. Pixi is a habit tracker. It does not diagnose anything and does not replace medical or psychological advice. If a habit is hurting your health, please talk to a doctor.</p>'),
            ]),
        ],
        cta_t='Pixi on the App Store', cta_p='Free with up to four habits. Pixi Pro comes as a monthly plan with a 7-day free trial, or you pay once.',
    ),
    'de': dict(
        title='Hilfe und FAQ | Pixi Habit Tracker',
        desc='Hilfe für Pixi, den Habit Tracker für das iPhone: Kontakt, abhaken und nachtragen, Erinnerungen, Widgets, Pixi Pro, Sicherung und Umzug auf ein neues iPhone.',
        h1='Hilfe', sub='Habit Tracker &amp; Ziele: Pixi', icon_alt='App-Icon von Pixi',
        contact='<p><strong>Fragen, Ideen oder ein Fehler?</strong> Schreib mir, ich antworte meistens innerhalb von ein bis zwei Tagen.</p>'
                '<p>E-Mail: <a href="mailto:{mail}?subject=Pixi%20Support">{mail}</a><br>X: <a href="{x}" rel="noopener">@casparbuilds</a></p>'
                '<p class="muted">Wenn etwas nicht funktioniert, schreib bitte dein iPhone-Modell und deine iOS-Version dazu. Ein Screenshot hilft sehr.</p>',
        groups=[
            ('Erste Schritte', [
                ('Wie lege ich eine Gewohnheit an?', '<p>Tippe auf der Startseite oben rechts auf das Plus. Wähle <em>Aufbauen</em> oder <em>Aufhören</em>, gib der Gewohnheit einen Namen, ein Symbol und eine Farbe und leg fest, wie oft sie zählt: <em>Jeden Tag</em>, <em>Pro Woche</em> oder <em>Pro Monat</em>. Erinnerung und Kategorie sind freiwillig.</p>'),
                ('Wie hake ich einen Tag ab?', '<p>Tippe auf den Haken der Gewohnheit, in der App oder im Widget. Drück lang auf den Haken und sag, wie stark es war: <em>Leicht</em>, <em>Mittel</em> oder <em>Voll</em>. Leichtere Tage bleiben in deinem Jahreskreis blasser.</p>'),
                ('Wie trage ich einen verpassten Tag nach?', '<p>In der Tabelle kannst du jeden der letzten fünf Tage direkt antippen. Für ältere Tage öffnest du die Gewohnheit und tippst im Kalender auf den Tag. Dort wählst du die Stärke und kannst eine Notiz schreiben.</p>'),
                ('Wie funktioniert das Abgewöhnen?', '<p>Wähle beim Anlegen <em>Aufhören</em>. Jeder Tag zählt als durchgehalten, du trägst nur die Ausrutscher ein: Tippe an dem Tag auf den Haken, und tippe noch einmal, um ihn zurückzunehmen. Die Seite der Gewohnheit zeigt deine guten Tage und deine beste Serie.</p>'),
                ('Wie wechsle ich zwischen Karten, Tabelle und Jahreskreisen?', '<p>Mit den drei Knöpfen unten auf der Startseite. Pixi merkt sich die Ansicht, die du zuletzt benutzt hast.</p>'),
                ('Wie ändere, archiviere oder lösche ich eine Gewohnheit?', '<p>Öffne die Gewohnheit und tippe oben rechts auf den Stift. Ganz unten findest du <em>Archivieren</em> und <em>Löschen</em>. Eine archivierte Gewohnheit behält ihr Jahr und kommt unter <em>Einstellungen</em>, <em>Archiv</em> jederzeit zurück. Löschen entfernt die Gewohnheit und ihr ganzes Jahr endgültig.</p>'),
            ]),
            ('Erinnerungen und Widgets', [
                ('Wie stelle ich eine Erinnerung ein?', '<p>Öffne die Gewohnheit, tippe auf den Stift und füg eine Erinnerung mit Uhrzeit und Wochentagen hinzu. Eine Erinnerung pro Gewohnheit ist kostenlos, mit Pixi Pro sind es bis zu drei. Unter <em>Einstellungen</em>, <em>Erinnerungen</em> findest du außerdem den <em>Täglichen Check-in</em>, eine Erinnerung für alle Gewohnheiten.</p>'),
                ('Eine Erinnerung kommt nicht.', '<p>Eine Erinnerung bleibt still, sobald die Gewohnheit für den Tag erledigt ist, und der tägliche Check-in bleibt still, wenn alles erledigt ist. Kommt gar nichts an, prüfe in den iPhone-Einstellungen unter <em>Mitteilungen</em>, ob Mitteilungen für Pixi erlaubt sind. Auch Fokus-Modi können Mitteilungen zurückhalten.</p>'),
                ('Wie füge ich ein Widget hinzu?', '<p>Halte eine freie Stelle auf dem Home-Bildschirm gedrückt, bis die Apps wackeln, tippe oben links auf den Knopf zum Hinzufügen eines Widgets und such nach Pixi. Es gibt ein kleines Widget für eine Gewohnheit und ein mittleres für deinen Tag mit deinen ersten vier Gewohnheiten. Welche Gewohnheit das kleine Widget zeigt, wählst du, indem du es gedrückt hältst und auf <em>Widget bearbeiten</em> tippst. Abhaken kannst du direkt im Widget. Widgets brauchen iOS 17 oder neuer.</p>'),
            ]),
            ('Dein Jahr', [
                ('Wie teile oder drucke ich mein Jahr?', '<p>Öffne eine Gewohnheit und tippe oben auf das Teilen-Symbol. Wähle <em>Story</em>, <em>Quadrat</em> oder <em>Poster</em>, dann <em>Teilen</em> oder <em>Bild sichern</em>. Das gesicherte Bild lässt sich wie jedes Foto drucken. Deinen Jahresrückblick öffnest du über die Karte oben in der Statistik.</p>'),
                ('Wie stelle ich den Dark Mode oder eine andere Farbe ein?', '<p>Unter <em>Einstellungen</em>, <em>Darstellung</em> wählst du <em>Automatisch</em>, <em>Hell</em> oder <em>Dunkel</em>. Automatisch folgt deinem iPhone. <em>Farbthema</em> ändert die Akzentfarbe der App. Alle Farbthemen gehören zu Pixi Pro.</p>'),
            ]),
            ('Pixi Pro und Käufe', [
                ('Was ist in Pixi Pro enthalten?', '<p>Unbegrenzt viele Gewohnheiten, bis zu drei Erinnerungen pro Gewohnheit und alle Farbthemen. Pixi selbst ist mit bis zu vier Gewohnheiten kostenlos, mit Widgets, Statistik, dem Teilen deines Jahres und Export. Das Monatsabo von Pixi Pro kannst du 7 Tage gratis testen, oder du zahlst einmal und behältst es für immer.</p>'),
                ('Wie stelle ich Pixi Pro auf einem neuen iPhone wieder her?', '<p>Öffne Pixi, geh in die <em>Einstellungen</em> und tippe auf <em>Käufe wiederherstellen</em>. Nutze denselben Apple Account wie beim Kauf.</p>'),
                ('Wie kündige ich das Monatsabo?', '<p>Öffne die iPhone-App <em>Einstellungen</em>, tippe auf deinen Namen, dann auf <em>Abonnements</em> und <em>Pixi</em>. Kündige mindestens 24 Stunden vor Ende des aktuellen Zeitraums. Deine Gewohnheiten und ihre Jahre bleiben so oder so auf deinem iPhone.</p>'),
            ]),
            ('Deine Daten', [
                ('Wo liegen meine Daten?', '<p>Nur auf deinem iPhone. Pixi hat kein Konto und keinen Server, der deine Gewohnheiten speichert. Mehr dazu in der <a href="{rel}privacy.html">Datenschutzerklärung</a>.</p>'),
                ('Wie sichere ich meine Gewohnheiten oder ziehe auf ein neues iPhone um?', '<p>Unter <em>Einstellungen</em>, <em>Daten exportieren</em> speichert die <em>Vollständige Sicherung (JSON)</em> alles in einer Datei. Auf dem neuen iPhone wählst du <em>Einstellungen</em>, <em>Daten importieren</em> und diese Datei. Der Import ersetzt alles, was in dem Moment in Pixi ist. Die <em>CSV Tabelle</em> ist für Numbers oder Excel gedacht und lässt sich nicht wieder einspielen.</p>'),
                ('Gibt es Pixi für Android?', '<p>Im Moment nicht. Pixi gibt es für das iPhone im App Store.</p>'),
                ('Ist Pixi eine medizinische App?', '<p>Nein. Pixi ist ein Habit Tracker. Die App stellt keine Diagnose und ersetzt keine ärztliche oder psychologische Beratung. Wenn eine Gewohnheit deiner Gesundheit schadet, sprich bitte mit einer Ärztin oder einem Arzt.</p>'),
            ]),
        ],
        cta_t='Pixi im App Store', cta_p='Kostenlos mit bis zu vier Gewohnheiten. Pixi Pro gibt es als Monatsabo mit 7 Tagen gratis oder als Einmalkauf.',
    ),
}


def build(lang):
    p, path = P[lang], PATH[lang]
    rel = '../' * path.count('/')
    other = 'de' if lang == 'en' else 'en'
    groups = [(g, [(q, a.replace('{rel}', rel)) for q, a in items]) for g, items in p['groups']]
    faqs = [qa for _, items in groups for qa in items]
    head_html = head(lang, p['title'], p['desc'], path, rel, alternates=PATH, ld=[graph(faq_ld(faqs))])
    faq = ''.join(f'<h2>{esc(g)}</h2>' + ''.join(f'<details><summary>{esc(q)}</summary><div class="ans">{a}</div></details>' for q, a in items) for g, items in groups)
    body = f'''<div class="legal">
<header><img src="{rel}img/ny/icon-192.webp" width="64" height="64" alt="{p["icon_alt"]}"><div><h1>{p["h1"]}</h1><div class="muted">{p["sub"]}</div></div></header>
<div class="contact">{p["contact"].format(mail=EMAIL, x=X_URL)}</div>
<section class="faq" id="faq">{faq}</section>
{cta(lang, rel, title=p["cta_t"], text=p["cta_p"], img=f"circle-big-{lang}")}
</div>'''
    return path, page(head_html, body, lang, rel, rel + PATH[other], body_class='help')
