"""German guides for the New Year. Tokens in double square brackets are filled in by build.py."""

SOURCES = '''<h2 id="quellen">Quellen</h2>
<ul class="src">
<li>Oscarsson, Carlbring, Andersson, Rozental (2020): A large-scale experiment on New Year's resolutions. PLOS ONE 15(12). <a href="https://doi.org/10.1371/journal.pone.0234097" rel="noopener">doi.org/10.1371/journal.pone.0234097</a></li>
<li>Lally, van Jaarsveld, Potts, Wardle (2010): How are habits formed: Modelling habit formation in the real world. European Journal of Social Psychology 40(6). <a href="https://doi.org/10.1002/ejsp.674" rel="noopener">doi.org/10.1002/ejsp.674</a></li>
<li>Norcross, Mrykalo, Blagys (2002): Auld Lang Syne: success predictors, change processes, and self-reported outcomes of New Year's resolvers and nonresolvers. Journal of Clinical Psychology 58(4). <a href="https://pubmed.ncbi.nlm.nih.gov/11920693/" rel="noopener">PubMed 11920693</a></li>
<li>Norcross, Vangarelli (1988): The resolution solution: longitudinal examination of New Year's change attempts. Journal of Substance Abuse 1(2). <a href="https://pubmed.ncbi.nlm.nih.gov/2980864/" rel="noopener">PubMed 2980864</a></li>
</ul>'''


def ideas(rows):
    return '<ul class="ideas">' + ''.join(f'<li><b>{a}</b>{b}</li>' for a, b in rows) + '</ul>'


IDEAS = dict(
    path='de/ratgeber/neujahrsvorsaetze-ideen/',
    title='Neujahrsvorsätze 2027: 60 Ideen zum Abhaken | Pixi',
    desc='60 Ideen für Neujahrsvorsätze 2027, nach Lebensbereich sortiert und so formuliert, dass du sie abhaken kannst: klein, konkret und jeden Tag machbar.',
    h1='Neujahrsvorsätze 2027: 60 Ideen, die du wirklich abhaken kannst',
    crumb='Neujahrsvorsätze: Ideen',
    lead='Die meisten Listen mit guten Vorsätzen sind Wunschlisten: fitter werden, glücklicher sein, mehr sparen. Diese Liste ist andersherum gebaut. Jede Idee ist etwas, das du an einem normalen Dienstag tun und danach abhaken kannst.',
    toc=[('regel', 'Eine Regel vorab'), ('bewegung', 'Gesundheit und Bewegung'), ('kopf', 'Kopf und Ruhe'), ('lernen', 'Lesen und Lernen'), ('geld', 'Geld'), ('zuhause', 'Zuhause und Ordnung'),
         ('menschen', 'Menschen'), ('handy', 'Handy und Bildschirm'), ('aufhoeren', 'Dinge, mit denen du aufhörst'), ('auswahl', 'So wählst du aus'), ('sichtbar', 'Mach es sichtbar')],
    body='''<h2 id="regel">Eine Regel vorab</h2>
<p>Schreib den Vorsatz als etwas, das du tust, und nicht als etwas, das du lässt. In einer schwedischen Studie mit 1.066 Menschen waren nach einem Jahr diejenigen häufiger erfolgreich, die ihren Vorsatz als Annäherungsziel formuliert hatten: 58,9 Prozent gegenüber 47,1 Prozent bei Vermeidungszielen. <em>Jeden Nachmittag Obst essen</em> funktioniert besser als <em>nicht mehr naschen</em>, auch wenn beides dasselbe meint.</p>
<p>Die zweite Hälfte der Regel: Sag, wie viel und wie oft. <em>Mehr lesen</em> lässt sich nicht abhaken. <em>10 Seiten lesen</em> schon.</p>
[[CALC]]
<h2 id="bewegung">Gesundheit und Bewegung</h2>
''' + ideas([('20 Minuten spazieren', 'jeden Tag, am besten gleich nach dem Mittagessen'), ('Dreimal pro Woche laufen', 'kurz ist in Ordnung, die Zahl der Läufe zählt'), ('Zweimal pro Woche Sport', 'zwei feste Tage, gleiche Uhrzeit'),
             ('5 Minuten dehnen', 'jeden Morgen vor dem Kaffee'), ('Treppe nehmen', 'jedes Mal, bis in den vierten Stock'), ('2 Liter Wasser trinken', 'ein Glas zu jeder Mahlzeit, der Rest dazwischen'),
             ('Ein Stück Obst essen', 'jeden Nachmittag'), ('Selbst kochen', 'an drei Abenden pro Woche'), ('Um 23 Uhr im Bett sein', 'an den Abenden vor Arbeitstagen'), ('Mit dem Rad zur Arbeit', 'an zwei Tagen pro Woche')]) + '''
<h2 id="kopf">Kopf und Ruhe</h2>
''' + ideas([('10 Minuten meditieren', 'jeden Tag, immer am selben Platz'), ('Drei Zeilen schreiben', 'jeden Abend, über den Tag'), ('Eine gute Sache benennen', 'kurz vor dem Einschlafen'), ('15 Minuten Tageslicht', 'jeden Morgen draußen'),
             ('Erst atmen, dann antworten', 'ein ruhiger Atemzug vor jeder schwierigen Antwort'), ('Ein Abend ohne Plan', 'jede Woche'), ('Mit jemandem ehrlich reden', 'einmal im Monat, in Ruhe'), ('10 Minuten nichts tun', 'jeden Tag, ohne Handy')]) + '''
<h2 id="lernen">Lesen und Lernen</h2>
''' + ideas([('10 Seiten lesen', 'jeden Tag, das sind etwa 12 Bücher im Jahr'), ('15 Minuten Sprache lernen', 'an fünf Tagen pro Woche'), ('Instrument üben', '20 Minuten, an vier Tagen pro Woche'), ('Einen Kurs abschließen', 'jeden Sonntag eine Lektion'),
             ('200 Wörter schreiben', 'an jedem Werktag morgens'), ('Einen langen Podcast hören', 'pro Woche, statt zu scrollen'), ('Ein neues Rezept lernen', 'jeden Monat'), ('Vor dem Schlafen lesen', 'statt auf einen Bildschirm zu schauen')]) + '''
<h2 id="geld">Geld</h2>
''' + ideas([('20 € zurücklegen', 'jede Woche, am besten per Dauerauftrag'), ('Konto prüfen', 'jeden Sonntag, fünf Minuten'), ('Mittagessen mitnehmen', 'an drei Tagen pro Woche'), ('Ein Tag ohne Ausgaben', 'jede Woche'),
             ('Ein Abo kündigen', 'jedes Quartal'), ('Ausgaben aufschreiben', 'jeden Abend')]) + '''
<h2 id="zuhause">Zuhause und Ordnung</h2>
''' + ideas([('10 Minuten aufräumen', 'jeden Abend, mit Timer'), ('Bett machen', 'jeden Morgen'), ('Eine Schublade ausmisten', 'jeden Samstag'), ('Spüle leer machen', 'vor dem Schlafengehen'),
             ('Wäsche an einem festen Tag', 'jede Woche'), ('Eine Sache weggeben', 'jede Woche')]) + '''
<h2 id="menschen">Menschen</h2>
''' + ideas([('Eine Freundin oder einen Freund anrufen', 'einmal pro Woche'), ('Ohne Handy zusammen essen', 'bei jedem Abendessen'), ('Eine Nachricht schreiben', 'an jemanden, von dem du lange nichts gehört hast, jeden Sonntag'), ('Einen Abend zu zweit planen', 'alle zwei Wochen'),
             ('Die Eltern besuchen', 'einmal im Monat'), ('Danke sagen', 'einmal am Tag, laut'), ('Einen neuen Menschen treffen', 'jeden Monat'), ('20 Minuten mit den Kindern spielen', 'jeden Tag, ohne Handy')]) + '''
<h2 id="handy">Handy und Bildschirm</h2>
''' + ideas([('Handy raus aus dem Schlafzimmer', 'jede Nacht'), ('Die ersten 30 Minuten ohne Bildschirm', 'jeden Morgen'), ('Eine Stunde weniger Bildschirmzeit', 'jeden Tag, das sind 365 Stunden im Jahr'), ('Kein Handy am Tisch', 'bei jeder Mahlzeit'),
             ('Ein bildschirmfreier Abend', 'jede Woche'), ('Mitteilungen aus', 'für alles, was kein Mensch ist')]) + '''
<h2 id="aufhoeren">Dinge, mit denen du aufhörst</h2>
<p>Manche Vorsätze drehen sich wirklich ums Aufhören. Auch sie funktionieren besser, wenn du zählst: Jeder saubere Tag ist ein Tag, den du abhaken kannst.</p>
''' + ideas([('Keine Zigaretten', 'einen Tag nach dem anderen'), ('Alkoholfreie Tage', 'fünf pro Woche'), ('Tage ohne Süßes', 'fünf pro Woche'), ('Kein Schlummern', 'an Arbeitstagen'),
             ('Keine Shopping-Apps', 'nach 21 Uhr'), ('Kein Fast Food', 'unter der Woche'), ('Keine Energydrinks', 'einen Tag nach dem anderen'), ('Keine Arbeitsmails', 'nach 19 Uhr')]) + '''
<div class="note"><p><strong>Wenn es mehr ist als eine Gewohnheit:</strong> Bei Rauchen, Alkohol oder allem, was du nicht einfach weglassen kannst, ist ein Tracker ein Werkzeug und keine Behandlung. Deine Hausärztin, dein Hausarzt oder eine Suchtberatung helfen dir mit einem Plan, der zu dir passt.</p></div>
<h2 id="auswahl">So wählst du aus</h2>
<ol>
<li><strong>Nimm höchstens vier.</strong> Jeder Vorsatz konkurriert um dieselbe Aufmerksamkeit. Einer, den du hältst, schlägt vier, die im Februar weg sind.</li>
<li><strong>Nimm den, der die anderen leichter macht.</strong> Bei den meisten ist das Schlaf oder Bewegung.</li>
<li><strong>Mach ihn so klein, dass er fast zu leicht klingt.</strong> Zehn Seiten, nicht ein Buch pro Woche. An guten Tagen kannst du immer mehr machen.</li>
<li><strong>Gib ihm einen Platz im Tag.</strong> Nach dem Kaffee, vor dem Duschen, wenn du das Handy ans Ladekabel hängst.</li>
</ol>
<p>Im Ratgeber <a href="{rel}de/ratgeber/gute-vorsaetze-umsetzen/">Gute Vorsätze umsetzen</a> steht, was die Forschung zu jedem dieser Punkte sagt.</p>
<h2 id="sichtbar">Mach es sichtbar</h2>
<p>Einen Vorsatz, den du siehst, vergisst du schwerer. Auf Papier reicht ein Blatt mit einem Feld pro Tag. Die <a href="{rel}de/ratgeber/habit-tracker-vorlage/">Habit Tracker Vorlage</a> gibt es als Jahresraster und als Jahreskreis für 2027, und der <a href="{rel}de/ratgeber/jahreskalender-2027/">Jahreskalender 2027</a> passt auf eine Seite.</p>
[[PHONE:cards|Deine Gewohnheiten in Pixi: ein Tipp zum Abhaken, darunter die letzten Wochen als Raster.]]
[[CTA]]''',
    faqs=[('Wie viele Neujahrsvorsätze sind sinnvoll?', '<p>Weniger, als du denkst. Ein bis vier passen für die meisten. Jeder Vorsatz braucht einen Moment in deinem Tag, und davon gibt es nicht beliebig viele.</p>'),
          ('Was sind die häufigsten Neujahrsvorsätze?', '<p>In einer schwedischen Studie mit 1.066 Teilnehmenden ging es bei den beliebtesten Vorsätzen um körperliche Gesundheit, Abnehmen und Ernährung.</p>'),
          ('Was ist ein guter Vorsatz, wenn ich immer aufgebe?', '<p>Der kleinste tägliche, der dir einfällt, gekoppelt an etwas, das du ohnehin tust. Zwei Minuten dehnen nach dem Zähneputzen sind ein besserer Anfang als ein Trainingsplan.</p>'),
          ('Ist es nach dem 1. Januar zu spät?', '<p>Nein. Eine Gewohnheit weiß nicht, welches Datum ist. Der <a href="{rel}de/vorsaetze-rechner/">Vorsätze-Rechner</a> zählt ab dem Tag, an dem du anfängst.</p>')],
    related=[('Vorsätze-Rechner', 'de/vorsaetze-rechner/', 'Deine Vorsätze als Zahlen pro Tag und pro Jahr.'),
             ('Gute Vorsätze umsetzen', 'de/ratgeber/gute-vorsaetze-umsetzen/', 'Was vier Studien sagen, in sieben Schritten.'),
             ('Habit Tracker Vorlage', 'de/ratgeber/habit-tracker-vorlage/', 'Jahresraster und Jahreskreis zum Ausdrucken, kostenlos.')],
)

KEEP = dict(
    path='de/ratgeber/gute-vorsaetze-umsetzen/',
    title='Gute Vorsätze umsetzen: Was die Forschung sagt | Pixi',
    desc='Gute Vorsätze umsetzen: was vier Studien darüber sagen, wer durchhält, warum die meisten Neujahrsvorsätze im Februar scheitern und sieben Schritte daraus.',
    h1='Gute Vorsätze umsetzen: Was die Forschung wirklich sagt',
    crumb='Gute Vorsätze umsetzen',
    lead='Gute Vorsätze haben einen schlechten Ruf, und die Zahlen sind besser als der Ruf. Wer sich etwas vornimmt, ändert viel häufiger etwas als jemand, der es nur vorhat. Entscheidend ist vor allem, wie der Vorsatz gebaut ist.',
    toc=[('zahlen', 'Die Zahlen'), ('scheitern', 'Warum Vorsätze scheitern'), ('schritte', 'Sieben Schritte'), ('verpasst', 'Wenn du einen Tag verpasst'), ('tag66', 'Zwischenstopp an Tag 66'), ('quellen', 'Quellen')],
    body='''<h2 id="zahlen">Die Zahlen</h2>
<ul class="stats">
<li><b>55 %</b><span>der Befragten einer schwedischen Studie sagten nach einem Jahr, sie hätten ihren Vorsatz gehalten.</span></li>
<li><b>46 % zu 4 %</b><span>Erfolg nach sechs Monaten: Menschen mit Vorsatz gegenüber Menschen, die etwas ändern wollten, aber keinen gefasst hatten.</span></li>
<li><b>66 Tage</b><span>dauerte es im Schnitt, bis eine neue tägliche Gewohnheit sich automatisch anfühlte. Die Spanne: 18 bis 254 Tage.</span></li>
</ul>
<p>Die erste Zahl stammt von Oscarsson und Kollegen, die 1.066 Menschen ein Jahr lang begleitet haben. Die zweite von John Norcross, der seit den 1980er Jahren zu Vorsätzen forscht: Nach sechs Monaten waren 46 Prozent derer mit Vorsatz durchgehend erfolgreich, aber nur 4 Prozent derer, die denselben Wunsch hatten und keinen Vorsatz gefasst hatten. Die dritte kommt aus der Studie von Phillippa Lally am University College London, in der 96 Freiwillige ein neues Verhalten jeden Tag wiederholten.</p>
<p>Ein Vorsatz ist also keine Garantie, eher ein Münzwurf. Ohne Vorsatz stand es in dieser Studie aber eins zu fünfundzwanzig.</p>
<h2 id="scheitern">Warum Vorsätze scheitern</h2>
<p>In einer älteren Studie von Norcross und Vangarelli mit 200 Menschen hielten 77 Prozent ihren Vorsatz eine Woche lang und 19 Prozent zwei Jahre. Der größte Teil bricht früh weg. Das passt zu dem, was die Gewohnheitsforschung erwarten lässt: In den ersten Wochen läuft ein neues Verhalten allein über Aufmerksamkeit, und genau die ist in einem vollen Januar als Erstes aufgebraucht.</p>
<p>Drei Muster tauchen immer wieder auf:</p>
<ul>
<li><strong>Der Vorsatz ist ein Wunsch und keine Handlung.</strong> <em>Fitter werden</em> sagt dir nicht, was heute zu tun ist.</li>
<li><strong>Er ist als Verbot formuliert.</strong> <em>Keine Süßigkeiten mehr</em> hinterlässt eine Lücke und nennt nichts, was sie füllt.</li>
<li><strong>Ein Ausrutscher beendet alles.</strong> Ein verpasster Tag gilt als Beweis, dass es nicht geklappt hat.</li>
</ul>
<h2 id="schritte">Sieben Schritte</h2>
<ol>
<li><strong>Formuliere es als etwas, das du tust.</strong> In der schwedischen Studie waren Menschen mit Annäherungszielen häufiger erfolgreich als Menschen mit Vermeidungszielen: 58,9 Prozent gegenüber 47,1 Prozent. Aus <em>weniger Handy im Bett</em> wird <em>zehn Seiten im Bett lesen</em>.</li>
<li><strong>Sag, wie viel und wie oft.</strong> Ein Vorsatz zum Abhaken hat eine Zahl: 20 Minuten, dreimal pro Woche, bis 23 Uhr.</li>
<li><strong>Mach ihn klein genug für einen schlechten Tag.</strong> Es zählt die Version, die du auch müde noch schaffst. Mehr geht immer.</li>
<li><strong>Häng ihn an einen festen Moment.</strong> In Lallys Studie wiederholten die Teilnehmenden ihr Verhalten jeden Tag in derselben Situation, zum Beispiel nach dem Frühstück. Die Situation übernimmt das Erinnern.</li>
<li><strong>Halte die Liste kurz.</strong> Ein bis vier Vorsätze. Fang mit dem an, der die anderen leichter macht.</li>
<li><strong>Mach es sichtbar.</strong> Ein Feld, das du jeden Tag ausfüllst, zeigt dir zwei Dinge, die ein Gefühl nicht zeigen kann: wie viel du schon geschafft hast und wie klein eine Lücke daneben ist.</li>
<li><strong>Leg jetzt fest, was nach einem verpassten Tag passiert.</strong> Dazu der nächste Abschnitt.</li>
</ol>
[[CALC]]
<h2 id="verpasst">Wenn du einen Tag verpasst</h2>
<p>Das ist vielleicht der nützlichste Befund in Lallys Daten: Eine einzelne verpasste Gelegenheit hatte keinen messbaren Einfluss darauf, wie sich die Gewohnheit bildete. Danach ging es einfach weiter. Geschadet hat es erst, wenn mehrere Tage hintereinander ausfielen.</p>
<p>Daraus folgt eine einfache Regel: Ein verpasster Tag ist in Ordnung, zwei hintereinander sind das Signal. Fang dann nicht von vorn an. Mach die Gewohnheit kleiner, bis sie wieder passt, und zähl von dort weiter.</p>
<div class="note"><p><strong>Tipp:</strong> Lass den verpassten Tag in deinem Tracker leer. Eine ehrliche Lücke zwischen zwei langen Reihen sieht aus wie das, was sie ist: eine Kleinigkeit.</p></div>
<h2 id="tag66">Zwischenstopp an Tag 66</h2>
<p>Wenn du am 1. Januar anfängst, ist Tag 66 der 7. März. Das ist ein Durchschnitt und keine Ziellinie: In der Studie saßen manche Gewohnheiten nach 18 Tagen, für andere sagte das Modell mehr als 250 voraus. Es ist aber ein guter Tag, um auf dein Jahr zu schauen und dir drei Fragen zu stellen:</p>
<ul>
<li>Braucht es noch eine Erinnerung, oder passiert es von selbst?</li>
<li>Stimmt die Größe, oder passt kleiner oder größer jetzt besser?</li>
<li>Ist Platz für einen weiteren Vorsatz?</li>
</ul>
<p>Trag dir das Datum jetzt ein. Im <a href="{rel}de/ratgeber/jahreskalender-2027/">Jahreskalender 2027</a> ist Platz dafür, und die <a href="{rel}de/ratgeber/habit-tracker-vorlage/">Habit Tracker Vorlage</a> zeigt dir die 66 Felder bis dahin.</p>
[[PHONE:habit|Eine Gewohnheit über das Jahr in Pixi: Jeder Tag ist ein Feld im Kreis, in der Mitte steht die Serie.]]
[[CTA]]
''' + SOURCES,
    faqs=[('Wie viele Neujahrsvorsätze werden eingehalten?', '<p>Das hängt davon ab, wann man fragt. In einer Studie waren nach einer Woche noch 77 Prozent dabei und nach zwei Jahren 19 Prozent. In einer neueren schwedischen Studie nannten sich nach einem Jahr 55 Prozent der Befragten erfolgreich.</p>'),
          ('Wie lange dauert es, bis etwas zur Gewohnheit wird?', '<p>In der bekanntesten Studie waren es im Schnitt 66 Tage, mit einer Spanne von 18 bis 254 Tagen. Einfache Gewohnheiten wie ein Glas Wasser saßen schneller als Sport.</p>'),
          ('Stimmt die 21-Tage-Regel?', '<p>Dafür gibt es keinen guten Beleg. Die Zahl geht auf ein Buch von 1960 zurück, in dem ein plastischer Chirurg beschrieb, wie lange seine Patienten brauchten, um sich an ein neues Gesicht zu gewöhnen. Eine Studie zu Gewohnheiten war das nie.</p>'),
          ('Was mache ich, wenn ich meinen Vorsatz gebrochen habe?', '<p>Am nächsten Tag weitermachen. In den Daten machte ein einzelner verpasster Tag keinen messbaren Unterschied. Passiert es zweimal hintereinander, mach die Gewohnheit kleiner und gib sie nicht auf.</p>')],
    related=[('Vorsätze-Rechner', 'de/vorsaetze-rechner/', 'Deine Vorsätze als Zahlen pro Tag und pro Jahr.'),
             ('Neujahrsvorsätze 2027: Ideen', 'de/ratgeber/neujahrsvorsaetze-ideen/', '60 Ideen zum Abhaken, nach Lebensbereich sortiert.'),
             ('Habit Tracker Vorlage', 'de/ratgeber/habit-tracker-vorlage/', 'Jahresraster und Jahreskreis zum Ausdrucken, kostenlos.')],
)

CALENDAR = dict(
    path='de/ratgeber/jahreskalender-2027/',
    title='Jahreskalender 2027 zum Ausdrucken (PDF, kostenlos) | Pixi',
    desc='Jahreskalender 2027 zum Ausdrucken: kostenloses PDF in A4 mit Kalenderwochen und den bundesweiten Feiertagen. Das ganze Jahr auf einer Seite, ohne Anmeldung.',
    h1='Jahreskalender 2027 zum Ausdrucken: das ganze Jahr auf einer Seite',
    crumb='Jahreskalender 2027',
    lead='Ein aufgeräumter Jahreskalender für 2027 als kostenloses PDF. Alle zwölf Monate auf einer A4-Seite, mit Kalenderwochen, den bundesweiten Feiertagen und grauen Wochenenden.',
    toc=[('download', 'Download'), ('fakten', '2027 auf einen Blick'), ('feiertage', 'Feiertage 2027'), ('brueckentage', 'Brückentage 2027'), ('nutzen', 'Fünf Ideen für den Kalender'), ('drucken', 'Tipps zum Drucken'), ('mehr', 'Weitere Vorlagen')],
    body='''<div class="tplbox" id="download">[[SVG:calendar]]<div class="tpl-actions"><a class="btn" href="{rel}downloads/jahreskalender-2027-a4.pdf" download>PDF herunterladen (A4)</a></div></div>
<p class="figcap">Die Woche beginnt am Montag, links steht die Kalenderwoche. Markiert sind die neun Feiertage, die in ganz Deutschland gelten.</p>
<p>Der Kalender ist für den privaten Gebrauch kostenlos, zu Hause, im Büro oder im Unterricht. Wenn du ihn online teilst, verlinke bitte diese Seite, damit alle die aktuelle Datei bekommen.</p>
<h2 id="fakten">2027 auf einen Blick</h2>
<div class="tbl-wrap"><table class="tbl"><tbody>
<tr><td><strong>Erster Tag</strong></td><td>Freitag, 1. Januar 2027</td></tr>
<tr><td><strong>Letzter Tag</strong></td><td>Freitag, 31. Dezember 2027</td></tr>
<tr><td><strong>Tage</strong></td><td>365. 2027 ist kein Schaltjahr, das nächste ist 2028.</td></tr>
<tr><td><strong>KW 1</strong></td><td>Beginnt am Montag, 4. Januar. Die ersten drei Januartage gehören noch zur KW 53 von 2026.</td></tr>
<tr><td><strong>Ostersonntag</strong></td><td>28. März 2027</td></tr>
<tr><td><strong>Freitag, der 13.</strong></td><td>[[F13]]</td></tr>
</tbody></table></div>
<h2 id="feiertage">Feiertage 2027</h2>
<p>Diese neun Feiertage gelten in allen Bundesländern:</p>
<div class="tbl-wrap"><table class="tbl"><thead><tr><th>Feiertag</th><th>Datum</th></tr></thead><tbody>[[DE_HOLIDAYS]]</tbody></table></div>
<p>Dazu kommen je nach Bundesland weitere Tage, zum Beispiel Heilige Drei Könige, Fronleichnam, der Reformationstag oder Allerheiligen. Trag sie am besten von Hand ein, im Kalender ist Platz dafür.</p>
<h2 id="brueckentage">Brückentage 2027</h2>
<p>2027 liegt für Brückentage mittelmäßig: Drei Feiertage fallen auf ein Wochenende. Das bleibt übrig:</p>
<ul>
<li><strong>Neujahr</strong> ist ein Freitag. Das Jahr beginnt mit einem langen Wochenende, ganz ohne Urlaubstag.</li>
<li><strong>Ostern:</strong> Karfreitag, 26. März, bis Ostermontag, 29. März, sind vier freie Tage am Stück.</li>
<li><strong>Christi Himmelfahrt</strong> ist Donnerstag, der 6. Mai. Mit dem Freitag, 7. Mai, als Urlaubstag werden daraus vier freie Tage.</li>
<li><strong>Pfingstmontag</strong> ist der 17. Mai, ein langes Wochenende.</li>
<li><strong>Auf ein Wochenende fallen:</strong> der 1. Mai (Samstag), der Tag der Deutschen Einheit (Sonntag) und beide Weihnachtstage (Samstag und Sonntag).</li>
</ul>
<h2 id="nutzen">Fünf Ideen für den Kalender</h2>
<ol>
<li><strong>Starttage markieren.</strong> Wenn du einen Vorsatz hast, kreise den ersten Tag und Tag 66 ein. Bei Start am 1. Januar ist das der 7. März. In einer Studie brauchte eine neue Gewohnheit im Schnitt 66 Tage, bis sie sich automatisch anfühlte.</li>
<li><strong>Erst die festen Punkte eintragen.</strong> Urlaub, Geburtstage, Abgaben. Was übrig bleibt, ist das Jahr, mit dem du wirklich planen kannst.</li>
<li><strong>Eine Farbe pro Thema.</strong> Reisen in einer Farbe, Familie in einer anderen. Vier Farben reichen.</li>
<li><strong>Vier Zwischenstopps setzen.</strong> Ein Tag am Ende jedes Quartals, an dem du auf deine Vorhaben schaust.</li>
<li><strong>Dort aufhängen, wo du ohnehin hinschaust.</strong> An der Innenseite der Schranktür, neben dem Schreibtisch, am Kühlschrank.</li>
</ol>
[[CALC]]
<h2 id="drucken">Tipps zum Drucken</h2>
<ul>
<li>Drucke mit <strong>100 Prozent</strong> oder <strong>Originalgröße</strong>. <em>An Seite anpassen</em> geht auch, der Kalender wird dann nur etwas kleiner.</li>
<li>Für die Wand: die A4-Datei mit 141 Prozent auf A3 drucken. Die Datei ist ein Vektor-PDF und bleibt scharf.</li>
<li>Für den Planer: zwei Seiten pro Blatt drucken und zuschneiden, das ergibt A5.</li>
</ul>
<h2 id="mehr">Weitere Vorlagen</h2>
<p>Wenn du eine Sache an jedem Tag des Jahres verfolgen willst: Die <a href="{rel}de/ratgeber/habit-tracker-vorlage/">Habit Tracker Vorlage</a> hat 365 Felder für 2027, als Raster und als Jahreskreis. Für die Stimmung gibt es die undatierte <a href="{rel}de/ratgeber/mood-tracker-vorlage/">Mood Tracker Vorlage</a>.</p>
[[CTA]]''',
    faqs=[('Mit welchem Wochentag beginnt 2027?', '<p>2027 beginnt an einem Freitag und endet auch an einem Freitag.</p>'),
          ('Ist 2027 ein Schaltjahr?', '<p>Nein. 2027 hat 365 Tage. Das nächste Schaltjahr ist 2028.</p>'),
          ('Wie viele Kalenderwochen hat 2027?', '<p>52. Die KW 1 beginnt am Montag, 4. Januar 2027, die KW 52 endet am Sonntag, 2. Januar 2028.</p>'),
          ('Sind die Feiertage meines Bundeslands eingetragen?', '<p>Markiert sind die neun Feiertage, die überall in Deutschland gelten. Regionale Feiertage wie Fronleichnam oder Allerheiligen trägst du selbst ein.</p>')],
    related=[('Habit Tracker Vorlage', 'de/ratgeber/habit-tracker-vorlage/', '365 Felder für 2027, als Raster und als Jahreskreis.'),
             ('Vorsätze-Rechner', 'de/vorsaetze-rechner/', 'Deine Vorsätze als Zahlen pro Tag und pro Jahr.'),
             ('Neujahrsvorsätze 2027: Ideen', 'de/ratgeber/neujahrsvorsaetze-ideen/', '60 Ideen zum Abhaken, nach Lebensbereich sortiert.')],
)

TRACKER = dict(
    path='de/ratgeber/habit-tracker-vorlage/',
    title='Habit Tracker Vorlage 2027: PDF zum Ausdrucken | Pixi',
    desc='Habit Tracker Vorlage 2027 zum Ausdrucken: kostenloses PDF in A4 als Jahresraster mit 365 Feldern und als Jahreskreis. Eine Gewohnheit pro Seite.',
    h1='Habit Tracker Vorlage 2027: 365 Tage auf einer Seite',
    crumb='Habit Tracker Vorlage',
    lead='Zwei kostenlose Vorlagen, mit denen du eine Gewohnheit durch das ganze Jahr 2027 verfolgst: ein Raster mit einer Spalte pro Monat und ein Jahreskreis mit einem Feld pro Tag. Ausdrucken, Stift aussuchen, an jedem beliebigen Tag anfangen.',
    toc=[('download', 'Die zwei Vorlagen'), ('welche', 'Raster oder Kreis?'), ('einrichten', 'In vier Schritten einrichten'), ('verpasst', 'Was tun mit verpassten Tagen'), ('drucken', 'Tipps zum Drucken'), ('papier-oder-app', 'Papier oder App?')],
    body='''<div class="tpl-row" id="download">
<div class="tplbox"><p class="tpl-title">Jahresraster</p>[[SVG:tracker]]<div class="tpl-actions"><a class="btn" href="{rel}downloads/habit-tracker-vorlage-2027-a4.pdf" download>PDF herunterladen (A4)</a></div></div>
<div class="tplbox"><p class="tpl-title">Jahreskreis</p>[[SVG:circle]]<div class="tpl-actions"><a class="btn" href="{rel}downloads/jahreskreis-2027-a4.pdf" download>PDF herunterladen (A4)</a></div></div>
</div>
<p class="figcap">Beide sind für 2027 datiert. Im Raster sind die Wochenenden leicht getönt und jedes Feld trägt seinen Wochentag. Im Kreis steht der Januar oben, das Jahr läuft im Uhrzeigersinn.</p>
<p>Die Vorlagen sind für den privaten Gebrauch kostenlos, im Journal, im Unterricht oder in der Gruppe. Wenn du sie online teilst, verlinke bitte diese Seite.</p>
<h2 id="welche">Raster oder Kreis?</h2>
<div class="tbl-wrap"><table class="tbl"><thead><tr><th></th><th>Jahresraster</th><th>Jahreskreis</th></tr></thead><tbody>
<tr><td><strong>Gut für</strong></td><td>Wochen und Wochentage sehen, pro Monat zählen</td><td>Das Jahr als ein Bild an der Wand</td></tr>
<tr><td><strong>Felder</strong></td><td>Rechtecke, etwa 13 mal 5,5 mm</td><td>Kleine Felder, etwa 5 mm, mit Datum</td></tr>
<tr><td><strong>Extras</strong></td><td>Ein Summenfeld unter jedem Monat</td><td>Legende mit drei Plätzen, Platz für die Gewohnheit in der Mitte</td></tr>
<tr><td><strong>Stift</strong></td><td>Alles, auch ein Textmarker</td><td>Fineliner oder Buntstift</td></tr>
</tbody></table></div>
<p>Wenn du dich nicht entscheiden kannst: Nimm das Raster für eine Gewohnheit, die du zählen willst, etwa Trainings, und den Kreis für eine, die du wachsen sehen willst, etwa tägliches Lesen.</p>
<h2 id="einrichten">In vier Schritten einrichten</h2>
<ol>
<li><strong>Eine Gewohnheit pro Seite.</strong> Schreib sie so auf die Linie, dass du sie abhaken kannst: <em>10 Seiten lesen</em> und nicht <em>mehr lesen</em>. Für eine zweite Gewohnheit druckst du eine zweite Seite.</li>
<li><strong>Leg fest, was zählt.</strong> Eine Farbe für gemacht reicht. Wer es feiner mag, nutzt die Legende am Kreis: gemacht, ein bisschen, Pause.</li>
<li><strong>Such dir den Moment zum Ausfüllen.</strong> Gleich nach der Gewohnheit oder jeden Abend zur selben Zeit. Der Stift bleibt beim Blatt.</li>
<li><strong>Häng es dorthin, wo die Gewohnheit stattfindet.</strong> Neben die Laufschuhe, ans Bücherregal, an den Wasserkocher.</li>
</ol>
[[CALC]]
<h2 id="verpasst">Was tun mit verpassten Tagen</h2>
<p>Lass sie leer. Ein leeres Feld ist ehrlich, und ein leeres Feld neben zwanzig vollen rückt den Tag ins richtige Verhältnis. In einer Studie des University College London machte ein einzelner verpasster Tag keinen messbaren Unterschied dafür, wie sich eine Gewohnheit bildete. Mehrere hintereinander schon.</p>
<ul>
<li><strong>Ein leeres Feld:</strong> morgen weitermachen.</li>
<li><strong>Zwei hintereinander:</strong> die Gewohnheit kleiner machen, dann weitermachen.</li>
<li><strong>Geplante Pausen:</strong> Urlaub oder Ruhetage in einer zweiten Farbe markieren, damit sie nicht wie Lücken aussehen.</li>
</ul>
<p>Mehr dazu im Ratgeber <a href="{rel}de/ratgeber/gute-vorsaetze-umsetzen/">Gute Vorsätze umsetzen</a>.</p>
<h2 id="drucken">Tipps zum Drucken</h2>
<ul>
<li>Drucke mit <strong>100 Prozent</strong>. Die Dateien sind Vektor-PDFs, du kannst sie also auch größer drucken, zum Beispiel A4 mit 141 Prozent auf A3.</li>
<li>Für Filzstifte nimm Papier mit etwa 120 g/m², damit die Farbe nicht durchscheint.</li>
<li>Für ein A5-Journal: zwei Seiten pro Blatt drucken und zuschneiden.</li>
<li>Kein Drucker? Importiere das PDF in eine Notizen-App auf dem Tablet und male mit dem Textmarker-Werkzeug.</li>
</ul>
<h2 id="papier-oder-app">Papier oder App?</h2>
<p>Für eine einzelne Gewohnheit ist Papier schwer zu schlagen: Es hängt da und schaut dich an. Schwieriger wird es bei mehreren Gewohnheiten, bei Gewohnheiten nur an bestimmten Wochentagen und unterwegs.</p>
<p>Pixi ist die App zum Jahreskreis. Du hakst eine Gewohnheit mit einem Tipp ab, in der App oder direkt im Widget, und jeder Tag wird ein Feld im Kreis. Pixi erinnert dich, wenn du möchtest, zählt deine Serien und kann Wochenziele wie <em>dreimal laufen pro Woche</em>. Bis zu vier Gewohnheiten sind kostenlos.</p>
[[PHONE:habit|Der Jahreskreis in Pixi: Jeder abgehakte Tag füllt ein Feld.]]
[[CTA]]''',
    faqs=[('Ist die Habit Tracker Vorlage wirklich kostenlos?', '<p>Ja. Keine Anmeldung und keine E-Mail. Lade das PDF herunter und drucke es für dich so oft, wie du möchtest.</p>'),
          ('Kann ich die Vorlage für ein anderes Jahr nutzen?', '<p>Diese beiden sind für 2027 datiert, mit den passenden Wochentagen. Ein undatiertes Raster ist die <a href="{rel}de/ratgeber/mood-tracker-vorlage/">Mood Tracker Vorlage</a>, sie passt für jedes Jahr.</p>'),
          ('Wie viele Gewohnheiten sollte ich gleichzeitig tracken?', '<p>Fang mit einer bis vier an. Eine Seite pro Gewohnheit hält jedes Bild lesbar.</p>'),
          ('Wie groß sind die Felder?', '<p>Auf A4 sind die Felder im Raster etwa 13 mal 5,5 Millimeter groß. Die Felder im Jahreskreis haben etwa 5 Millimeter, nimm dafür einen feinen Stift.</p>')],
    related=[('Jahreskalender 2027', 'de/ratgeber/jahreskalender-2027/', 'Das ganze Jahr auf einer Seite, mit Kalenderwochen und Feiertagen.'),
             ('Gute Vorsätze umsetzen', 'de/ratgeber/gute-vorsaetze-umsetzen/', 'Was vier Studien sagen, in sieben Schritten.'),
             ('Vorsätze-Rechner', 'de/vorsaetze-rechner/', 'Deine Vorsätze als Zahlen pro Tag und pro Jahr.')],
)

ALL = [IDEAS, KEEP, CALENDAR, TRACKER]
