"""Writes index.html: one section per concept, three screenshots side by side at App Store search size."""
import os
HERE = os.path.dirname(os.path.abspath(__file__))
M = 'https://mobbin.com/screens/'
C = [
    ('Riesenrad', 'Ein einziges riesiges Jahresrad läuft über Bild 1 und 2 und ragt über den Rand hinaus, die Tuschekatze sitzt in der Mitte. Bild 3 zeigt die Zusammenhänge als Karte. Am nächsten an der echten App: Papier, Flieder, Fraunces.',
     ['Panorama über 2 Bilder', 'Farben der App'], None),
    ('Ein Handy, zwei Bilder', 'Ein großes, leicht gekipptes iPhone liegt genau auf der Naht zwischen Bild 1 und 2, aus dem Bildschirm purzeln die Pixel heraus. Sonnengelb mit Flieder als Gegenfarbe, die schwarze Katze fällt sofort auf.',
     ['Panorama über 2 Bilder', 'Gelb und Flieder'], None),
    ('Größer als das Handy', 'Das Handy ist nur ein Fenster: Rad, Pixelteppich und Kurven laufen blass über das ganze Bild und werden im Bildschirm farbig. Ruhige Erdfarben (Sand, Salbei, Terrakotta).',
     ['Kreis ragt aus dem Handy', 'Erdfarben'], None),
    ('Tusche und Farbkleckse', 'Die schwarze Tuschekatze sitzt zwischen Aquarellklecksen und hat selbst Farbe im Fell. Das Jahr wird zum Farbkasten, zwei Kleckse überlappen sich als Bild für Zusammenhänge. Kein Handy, kein UI, nur Malerei.',
     ['Katze mit Farbklecksen', 'Aquarell auf Papier'], None),
    ('Nachtorbit', 'Schwarzer Grund, haarfeine Linien, leuchtende Punkte: jeder Tag ein Punkt auf einer Umlaufbahn, die Katze sitzt im Mond. Dazu dünne große Zahlen und gesperrte Versalien wie in einem Observatorium.',
     ['Mobbin', 'Schwarz mit Leuchtfarben'],
     ('Open (Meditations-App)', 'Orbit aus Punkten auf Schwarz, dünne Ziffern, gesperrte Kleinschrift auf dem Check-in und der Lifetime-Übersicht.',
      [M + 'cbdb39b3-1b28-4f56-9f1f-543c042780a7', M + '4b007651-1507-4c44-9f28-ca99172b0723'])),
    ('Farbfluss', 'Ein fließender Farbverlauf zieht sich durch alle drei Bilder, darüber weiße Serifenschrift, eine feine Diagonale und Milchglas-Karten. Das Rad erscheint als weißes Glasmosaik.',
     ['Mobbin', 'Panorama über 3 Bilder'],
     ('How We Feel', 'Wochenrückblick mit großer weißer Serifenschrift auf flüssigem Farbfeld und einer dünnen diagonalen Linie.',
      [M + '9b70b030-04c4-422f-aeef-04556bb27818'])),
    ('Die große Zahl', 'Plakativ wie ein Streak-Screen: Katze auf einem farbigen Tropfen, Sonnenstrahlen, darunter eine riesige Zahl und ein kurzer Satz. 365 Tage, 1 Tipp am Tag, +1.3 Stufen bessere Laune.',
     ['Mobbin', 'Creme, Senf, Zinnober'],
     ('BitePal', 'Streak-Screen mit Maskottchen auf einem gelben Tropfen, Strahlenhintergrund und einer übergroßen schwarzen Zahl.',
      [M + '1b55f563-990c-4d8b-9bb3-51d34da408d2'])),
    ('Mondjahr', 'Indigoblauer Sternenhimmel mit Neonfarben. Oben läuft ein Tagesstreifen durch alle drei Bilder, darunter das Rad als leuchtender Mond, Zusammenhänge als dicke Pillen und die Karten als runde Kacheln.',
     ['Mobbin', 'Panorama über 3 Bilder'],
     ('Stardust (Zyklus-App)', 'Nachthimmel mit Sternen, Mondphasen-Leiste am oberen Rand, dicke halbtransparente Pillen und runde Symbolkacheln.',
      [M + '678f3039-c42a-4586-850a-2b42ac973249', M + 'a837a670-7c86-4eef-8fb9-c34db825920f'])),
    ('Jahresband', 'Das Jahr als gestreiftes Band, das wie eine Welle durch alle drei Bilder läuft: oben Stimmung, darunter Schlaf, Punkte markieren die Tage, an denen beides gut war. Plakatfarben Rot, Blau, Gelb auf Papier.',
     ['Panorama über 3 Bilder', 'Plakatfarben'], None),
    ('Zwei Kreise', 'Die Zusammenhänge sind der Aufmacher: zwei große Pixelkreise (Schlaf und Training) überlappen sich, in der Schnittmenge sitzt die Katze. Dunkelgrün mit Rosa, Mint und Creme, erst danach kommen App und Jahresrad.',
     ['Zusammenhänge zuerst', 'Dunkelgrün und Rosa'], None),
]
css = '''
@font-face{font-family:Fraunces;src:url(../../assets/fonts/Fraunces-Variable.ttf);font-weight:100 900}
@font-face{font-family:Manrope;src:url(../../assets/fonts/Manrope-Variable.ttf);font-weight:200 800}
*{box-sizing:border-box}
body{margin:0;background:#FAF9F6;color:#1B1B1F;font-family:Manrope,system-ui,sans-serif;font-size:16px;line-height:1.5}
main{max-width:1040px;margin:0 auto;padding:56px 28px 96px}
h1{font-family:Fraunces,Georgia,serif;font-weight:620;font-size:44px;line-height:1.1;margin:0 0 12px;letter-spacing:-.4px}
h2{font-family:Fraunces,Georgia,serif;font-weight:620;font-size:30px;line-height:1.15;margin:0 0 8px}
h2 span{color:#8A8A90;font-weight:400;margin-right:10px}
p{margin:0 0 10px;color:#5A5A62;max-width:68ch}
.over{display:grid;grid-template-columns:repeat(10,1fr);gap:8px;margin:28px 0 8px}
.over a{display:block;text-decoration:none;color:#8A8A90;font-size:12px;font-weight:700;text-align:center}
.over img{width:100%;border-radius:8px;display:block;margin-bottom:4px;box-shadow:0 1px 0 #ECEBE7}
section{border-top:1px solid #ECEBE7;margin-top:44px;padding-top:36px;display:grid;grid-template-columns:minmax(0,1fr) auto;gap:36px;align-items:start}
.shots{display:flex;gap:9px}
.shots a{display:block}
.shots img{width:206px;height:auto;border-radius:20px;display:block;box-shadow:0 0 0 1px rgba(27,27,31,.08)}
.tags{display:flex;flex-wrap:wrap;gap:6px;margin:14px 0}
.tag{font-size:12px;font-weight:700;padding:4px 10px;border-radius:99px;background:#F1EFEA;color:#5A5A62}
.tag.m{background:#1B1B1F;color:#FAF9F6}
.src{font-size:14px;border-left:3px solid #ECEBE7;padding-left:12px;margin-top:14px}
.src a{color:#1B1B1F}
footer{margin-top:56px;font-size:14px;color:#8A8A90}
@media(max-width:980px){section{grid-template-columns:1fr}.over{grid-template-columns:repeat(5,1fr)}.shots img{width:30vw;max-width:206px}}
'''
h = ['<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">',
     '<title>Pixi: Screenshot-Konzepte</title><style>' + css + '</style></head><body><main>',
     '<h1>Pixi: zehn Screenshot-Konzepte</h1>',
     '<p>Jeweils die ersten drei Screenshots (1290 x 2796), so wie sie in der App-Store-Suche nebeneinander stehen. Ein Klick öffnet das Bild in voller Größe. Alle Texte auf den Bildern sind Englisch, alle Daten sind Beispieldaten.</p>',
     '<div class="over">']
for i, c in enumerate(C, 1):
    h.append(f'<a href="#c{i:02d}"><img src="c{i:02d}_1.png" alt="" loading="lazy">{i:02d}</a>')
h.append('</div>')
for i, (name, idea, tags, src) in enumerate(C, 1):
    h.append(f'<section id="c{i:02d}"><div><h2><span>{i:02d}</span>{name}</h2><p>{idea}</p><div class="tags">')
    for t in tags:
        h.append(f'<span class="tag{" m" if t == "Mobbin" else ""}">{t}</span>')
    h.append('</div>')
    if src:
        links = ', '.join(f'<a href="{u}">Screen {j}</a>' for j, u in enumerate(src[2], 1))
        h.append(f'<p class="src"><b>Inspiration von Mobbin: {src[0]}.</b> {src[1]} {links}</p>')
    h.append('</div><div class="shots">')
    for j in (1, 2, 3):
        h.append(f'<a href="c{i:02d}_{j}.png"><img src="c{i:02d}_{j}.png" alt="Konzept {i} Bild {j}" loading="lazy"></a>')
    h.append('</div></section>')
h.append('<footer>Neu rendern: <code>python3 render.py</code> (alle) oder <code>python3 render.py 4 7</code> (einzelne), danach <code>python3 build_index.py</code>. Die Katzen liegen als PNG in <code>cats/</code>.</footer>')
h.append('</main></body></html>')
open(f'{HERE}/index.html', 'w').write('\n'.join(h))
print('index.html written')
