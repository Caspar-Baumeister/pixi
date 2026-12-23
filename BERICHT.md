# Pixi: Bericht

## Website & SEO (13. Oktober 2026)

Die Website in `docs/` wurde komplett neu gebaut: statisches HTML ohne Build-Schritt, Englisch als Hauptsprache plus Deutsch, 14 indexierbare Seiten, dazu Datenschutz, Impressum und 404 (noindex). Veröffentlicht wird sie per GitHub Pages aus `main` im Ordner `/docs` unter https://caspar-baumeister.github.io/pixi/ . Alle App-Store-URLs funktionieren weiter: `/pixi/`, `/pixi/support.html`, `/pixi/privacy.html`.

### Keyword-Map

| Seite | URL | Sprache | Primär-Keyword | Sekundär |
|---|---|---|---|---|
| Startseite | /pixi/ | EN | year in pixels app | mood tracker app, year in pixels mood tracker, pixel diary app, cute mood tracker |
| Ratgeber Vorlage | /pixi/guides/year-in-pixels-template/ | EN | year in pixels template | year in pixels printable, template free, year in pixels pdf, how to make a year in pixels |
| Ratgeber Ideen | /pixi/guides/year-in-pixels-ideas/ | EN | year in pixels ideas | what to track in a year in pixels, tracker ideas, categories, themes, temperature |
| Ratgeber Farben | /pixi/guides/year-in-pixels-color-key/ | EN | year in pixels key | year in pixels colors, color code, key ideas |
| Ratgeber Bullet Journal | /pixi/guides/bullet-journal-mood-tracker/ | EN | bullet journal mood tracker | mood tracker ideas, mood tracker ideas easy, monthly mood tracker |
| Ratgeber Mood Diary | /pixi/guides/mood-diary/ | EN | mood diary | how to track your mood, mood diary template, mood diary app |
| Übersicht Guides | /pixi/guides/ | EN | (Hub) | year in pixels guides |
| Support | /pixi/support.html | EN | (Marke) | pixi app support |
| Startseite | /pixi/de/ | DE | mood tracker app | jahr in pixeln, stimmungstracker app, stimmungstagebuch app, year in pixels app |
| Ratgeber Vorlage | /pixi/de/ratgeber/mood-tracker-vorlage/ | DE | mood tracker vorlage | kostenlos, zum ausdrucken, pdf, jahr in pixeln vorlage |
| Ratgeber Ideen | /pixi/de/ratgeber/mood-tracker-ideen/ | DE | mood tracker ideen | bullet journal mood tracker ideen, was tracken, farben |
| Ratgeber Stimmungstagebuch | /pixi/de/ratgeber/stimmungstagebuch/ | DE | stimmungstagebuch | stimmungstagebuch führen, stimmungstagebuch vorlage |
| Übersicht Ratgeber | /pixi/de/ratgeber/ | DE | (Hub) | mood tracker ratgeber |
| Hilfe | /pixi/de/hilfe/ | DE | (Marke) | pixi hilfe |

hreflang-Paare: Startseiten, Hubs, Support/Hilfe, Vorlage EN/DE, Bullet Journal EN mit Mood Tracker Ideen DE, Mood Diary EN mit Stimmungstagebuch DE. Ideen EN und Farben EN haben kein deutsches Gegenstück.

### Quellen der Recherche

* App Store (Astro): year in pixels US Popularität 13, Difficulty 9, Pixi auf Rang 230. jahr in pixeln DE Rang 1. mood tracker US 53/60 und DE 47/52 (schwer). stimmungstagebuch DE 13/41, Rang 100. gefühlstagebuch DE 7/23.
* Google Suggest EN: "year in pixels" ergänzt zu ideas, template, journal, printable, app, tracker, pdf, mood tracker, excel template. "year in pixels t" zu template free download, template 2026, temperature, themes. "year in pixels c" zu colors, color code, categories, chart. "year in pixels k" zu key, key ideas. Fragen: what is a year in pixels, what to track in a year in pixels, how to make a year in pixels. "mood tracker" zu app, printable, bullet journal, ideas. "bullet journal mood tracker" zu ideas, template, printable, colors und Monatsnamen. "mood diary" zu pdf, app, template, nhs.
* Google Suggest DE: "mood tracker" zu vorlage, app, bullet journal, deutsch, vorlage kostenlos, zum ausdrucken. "mood tracker vorlage" zu kostenlos, zum ausdrucken, pdf, deutsch. "stimmungstagebuch" zu vorlage pdf, app, kostenlos, depression, zum ausdrucken. "stimmungstracker" zu vorlage, app. "mood tracker ideen" zu bullet journal mood tracker ideen. "jahr in pixeln" nur mein jahr in pixeln (kleine Nachfrage, daher kein eigener Ratgeber).
* SERP: year in pixels template, printable und ideas sind voller Spam- und Doorway-Seiten und kleiner Blogs (littlecoffeefox, archerandolive), also gut machbar. bullet journal mood tracker: Blogs (littlecoffeefox, craftsyhacks, archerandolive, gathered.how), mittel. mood tracker app: Medical News Today und App-Store-Seiten, schwer, deshalb nur Sekundär auf der Startseite. mood diary: calm.com, Bipolar UK, NHS-Trusts, mittel bis schwer. mood tracker vorlage: ClickUp und Spam, machbar. stimmungstagebuch führen: BetterHelp und App-Seiten, mittel. stimmungstracker app: Apotheken Umschau, Utopia, App-Seiten, mittel.
* Keine Konkurrenzmarken (Daylio, Pixa, Finch) in Titeln oder H1.

### Seiten und Inhalte

* Startseite EN/DE: Hero mit echtem Screenshot und Katze, Beispiel-Jahr als Pixelband (einmalige Einblend-Animation), Ablauf in drei Schritten, alle 16 App-Vorlagen mit ihren echten Farbskalen, Zusammenhänge (Premium), Poster-Ansicht, Datenschutz, Free und Premium (ohne Preisangaben), Ratgeber-Liste, FAQ, "Made by Caspar".
* Kostenlose Vorlage als PDF: `docs/downloads/year-in-pixels-template-a4.pdf`, `...-letter.pdf`, `mood-tracker-vorlage-a4.pdf` (deutsch). Dazu eine Druckfunktion direkt auf der Seite, die nur das Raster druckt.
* Gesundheitsthemen (Mood Diary, Stimmungstagebuch): sachlich, Hinweis "keine Behandlung, keine Diagnose", Krisennummern (988, Samaritans 116 123, TelefonSeelsorge 0800 111 0 111, Info-Telefon Depression 0800 33 44 533), Quellen: Bipolar UK, NHS Every Mind Matters, Deutsche Depressionshilfe, Apotheken Umschau, Lieberman 2007 (PubMed).
* Support (EN) und Hilfe (DE) mit 10 FAQ, jeweils FAQPage-JSON-LD.
* Datenschutz: Rechtstext unverändert, nur Head (noindex) und Navigation/Footer neu. Impressum neu (noindex), gleiche Angaben wie bei Tummi und Proti.

### Technik

* `docs/.nojekyll`, Ordner-URLs mit Schrägstrich, relative Pfade (404 mit absoluten /pixi/ Pfaden).
* Head: title, description, canonical, hreflang, Open Graph, Twitter Card, Smart App Banner (app-id 6814462515), theme-color, Favicons.
* JSON-LD: MobileApplication, WebSite, FAQPage (Startseiten), Article, BreadcrumbList, FAQPage (Ratgeber), CollectionPage (Hubs). Keine Bewertungen.
* Schriften aus der App (Fraunces, Manrope) selbst gehostet als WOFF2-Subset mit Preload. Screenshots als WebP aus `_shots/raw`, Katzen aus `assets/cats`, og-Bilder `img/og-en.jpg` und `img/og-de.jpg` (1200x630).
* `sitemap.xml` mit 14 URLs und hreflang, `robots.txt` (bei einer Projektseite wirkungslos, schadet nicht).
* Kein JavaScript außer dem Druckknopf. Kein Tracking.
* Gedankenstrich-Check: sauber bis auf den unveränderten Rechtstext in `privacy.html`.
* Generator (nicht im Repo): `~/Code/_seo/preview/pixi_work/build/`. Neu bauen mit `python3 build.py <docs-ordner> <original-privacy.html>`, PDFs mit `python3 pdfs.py <docs-ordner>` (braucht Playwright).

### Offene Punkte

1. Veröffentlichen: `git push origin main`. GitHub Pages baut automatisch aus `/docs`.
2. Google Search Console: Property für `https://caspar-baumeister.github.io/pixi/` anlegen (URL-Präfix, Verifizierung per Meta-Tag), dann `sitemap.xml` einreichen und die Startseiten zur Indexierung anfragen.
3. Datenschutzerklärung enthält im Rechtstext noch Gedankenstriche. Bewusst nicht angefasst. Bei Bedarf durch Komma oder Doppelpunkt ersetzen.
4. Impressum-Anschrift (Gneisenaustr. 6a, 10961 Berlin) wurde von Tummi/Proti übernommen. Bitte prüfen.
5. Preise stehen nicht auf der Website, weil sie sich gerade ändern (Ersatzpreis im Code 4,99 €). Text sagt nur: Monatsabo mit 3 Tagen gratis oder Einmalkauf.
6. Android: sobald live, Play-Store-Link und `operatingSystem` im JSON-LD ergänzen, FAQ "Android geplant" anpassen.
7. Falls später PostHog oder ein anderes Analyse-Tool in die App kommt: Datenschutz und die Website-Aussage "no analytics tools" anpassen.
8. Backlinks: Die kostenlose Vorlage eignet sich für Pinterest (stark bei "year in pixels") und r/bulletjournal.

## 2. Update: Harte Paywall, neue Preise, PostHog (21. Oktober 2026)

### 2.1 Entscheidungen (mit Caspar)
- Harte Paywall (Modell A) ab 1.1.0: nach dem Onboarding und bei jedem Start ohne Premium, kein Schließen-Button.
- Bestandsnutzer behalten das alte Modell (4 Maps gratis, Paywall mit X). Erkennung lokal über `Settings.legacyFree` (Daten von 1.0.0 ohne den Schlüssel und mit fertigem Onboarding), zusätzlich RevenueCat `originalApplicationVersion` <= 11 (falls jemand neu installiert; Sandbox/TestFlight melden "1.0" und zählen nie).
- Preise: Monatsabo 5,99 € mit 7 Tagen gratis, Lifetime 39,99 €. Basisland Deutschland, Apple-Umrechnung für alle 175 Länder. Produkt-IDs und Entitlement bleiben (`pixi_premium_monthly`, `pixi_premium_lifetime`, Entitlement `premium`), weil sie live sind; Name bleibt "Pixi Premium".
- PostHog im selben Projekt wie Sprout (auf Caspars Wunsch).

### 2.2 App Store Connect (per API, 21.10.)
- Monatsabo (Apple-ID 6816461663): neuer Preis 5,99 € ab 23.10.2026 (frühestes Datum, das Apple für eine Preisänderung eines freigegebenen Abos annimmt), bestehende Abonnenten behalten ihren Preis (`preserveCurrentPrice`). Apple-Umrechnung: USA 4,99 $, GB 4,99 £, CH 4,00 CHF, JP 800 ¥.
- Einführungsangebot: alle 175 Drei-Tage-Trials gelöscht und durch 7 Tage gratis (`ONE_WEEK`, `FREE_TRIAL`) ersetzt.
- Lifetime (6814468194): 39,99 € ab sofort, Basisland DEU.

### 2.3 Code
- `lib/app.dart`: Gate Onboarding → harte Paywall → App. Wartet bis 4 s auf RevenueCat, damit Zahlende nie die Paywall sehen. Benachrichtigungs-Tap öffnet den Check-in nur mit Zugang.
- `lib/core/dev_flow.dart`: Debug startet immer mit Onboarding, Paywall mit "Skip (debug)"; `--dart-define=DEV_FLOW=0` schaltet ab. Long-Press auf die Katze der Paywall = Debug-Unlock.
- Onboarding: alter Plan-Schritt mit verzögertem X entfernt, Events ergänzt.
- Paywall neu nach Sprout-Aufbau (`features/premium/paywall_screen.dart`, `paywall_story.dart`): Katze, personalisierter Einzeiler (erste Map), 4 Benefits, zwei Plan-Karten, ein CTA im Sticky Footer mit echtem StoreKit-Preis, Restore, Terms, Privacy, automatische Wiederholung beim Laden. Social Proof V1 (138 Studien, 66 Tage, 1 Frage). Sales-Story mit vier animierten Karten (Erinnerung, Benennen, Festhalten, Muster), "After this screen", Katzen-Footer mit @casparbuilds. Weich (mit X) nur für Bestandsnutzer an Map-Limit, Statistik und Einstellungen.
- Quellen der Story: Fredrickson & Kahneman 1993 (J. Personality and Social Psychology, Peak-End-Regel), Lieberman et al. 2007 (Psychological Science, Putting Feelings Into Words), Harkin et al. 2016 (Psychological Bulletin, 138 Studien, 19.951 Personen), Lally et al. 2010 (European Journal of Social Psychology, Median 66 Tage).
- Bewertungsfrage zusätzlich nach dem 10. Check-in. Feedback-Mail mit App, Version, Build, iOS, Gerät (`services/support_service.dart`, neu: `package_info_plus`, `device_info_plus`). Versionsnummer in den Einstellungen kommt aus dem Bundle.
- Test `test/legacy_free_test.dart` für die Bestandserkennung.

### 2.4 PostHog
- Projekt "Sprout" (282981, eu.posthog.com), Key wie Sprout. Jedes Pixi-Event trägt `$app_name = pixi` und die Super-Property `app = pixi`. IP-Anonymisierung ist im Projekt an.
- Taxonomie: `onboarding_step_viewed {step, name}`, `onboarding_answer {question: name|first_map|extra_maps, answer}`, `onboarding_first_pixel {level}`, `onboarding_notifications {choice}`, `onboarding_completed`, `paywall_viewed {source, hard}`, `paywall_section_viewed {section}`, `paywall_plan_selected`, `purchase_started/completed/not_completed {plan}`, `restore_tapped`, `paywall_load_failed/recovered`, `paywall_closed`, `first_checkin_completed`, `checkin_completed {count, maps}`, `review_ask_shown/answered`, `feedback_tapped`, `rate_tapped`, `x_profile_tapped`.
- Debug-Builds senden nur mit `--dart-define=POSTHOG_DEBUG_SEND=true` (dann `debug_build: true`). Am 21.10. so verifiziert: alle Onboarding- und Paywall-Events kamen an.
- Dashboard "Pixi: Funnel & Conversion" (1043922), gefiltert auf `$app_name = pixi`: Onboarding → Kauf, Paywall-Scrolltiefe, Paywall → Kauf, Kauf → erster Check-in, Käufe nach Plan, erste Map, Erinnerung, Paywall-Quelle, Check-ins und Installationen pro Tag.
- Sprout-Dashboard (971880) hat jetzt den Dashboard-Filter `$app_name = Sprout`, damit Pixi die Sprout-Zahlen nicht verfälscht. Bei eigenen HogQL-Abfragen immer nach `$app_name` filtern.

### 2.5 Store-Texte und Website
- Beschreibung in allen 39 Sprachen: Premium-Absatz neu (ganze App, 7 Tage gratis oder Einmalkauf), keine "gratis bis 4 Maps"-Aussage mehr. `release_notes.txt` für 1.1.0 in allen Sprachen.
- Website (`docs/`, Generator in `~/Code/_seo/preview/pixi_work/build/`, Datenschutz-Quelle jetzt `build/privacy_source.html`): Preismodell, FAQ, "no tracking"-Aussagen ersetzt, Datenschutzerklärung mit PostHog-Abschnitt (Stand 21.10.2026).

### 2.6 Build
- 1.1.0 (12) am 21.10. per `fastlane beta` zu TestFlight hochgeladen. Noch nicht eingereicht.

### 2.7 Offen
1. Website veröffentlichen (`git push`), Store-Texte mit der Version hochladen (`fastlane metadata_text`).
2. ASC-Privacy-Label ergänzen: Usage Data (Product Interaction, Analyse), Diagnostics, nicht verknüpft, kein Tracking.
3. Im Simulator zeigte StoreKit den neuen Trial noch nicht an (Cache nach der Änderung); in TestFlight prüfen, ob "7 days free" erscheint.
4. Onboarding hat noch keine Ziel-Frage und kein Video nach Standard; die Demo-Screens (Kreis, Statistik, Zusammenhänge) übernehmen die Rolle des Videos.
5. Social Proof auf V2 (echte Reviews) umstellen, sobald es Bewertungen gibt.

## 3. Update: ASO in allen Sprachen und Einreichung 1.1.0 (22. Oktober 2026)

### 3.1 Recherche (Astro, Popularität/Schwierigkeit)
Daten aus 14 Stores (us, de, fr, es, mx, it, br, nl, jp, kr, cn, tr, pl, se, ru), alle Kandidaten in Astro bei Pixi getrackt. Wichtigste Funde:

| Store | Keyword | Pop. | Diff. | Absicht geprüft |
|---|---|---|---|---|
| us | mood tracker | 53 | 60 | Mood-Tracker-Apps, passt |
| us | color diary | 17 | 5 | genau Pixi-artige Apps (eine Farbe pro Tag) |
| us | feelings | 21 | 17 | passt |
| us | energy tracker | 19 | 15 | Energie-Tracker, passt zur Energie-Map |
| us | year in pixels | 13 | 9 | Nische, Pixi Rang 234 |
| de | mood tracker | 47 | 52 | passt |
| de | stimmungstagebuch | 16 | 39 | passt |
| fr | mood tracker / mood | 46 / 37 | 39 / 17 | Daylio, DailyBean, passt |
| fr | journal intime | 57 | 52 | Daylio nutzt es im Titel, passt |
| es | mood tracker / diario personal | 42 / 44 | 39 / 48 | passt (Daylio-Umfeld) |
| it | mood / diario segreto | 40 / 30 | 21 / 40 | Daylio heißt in IT "Diario Segreto, Umore" |
| jp | mood / 気分記録 / 感情日記 | 41 / 15 / 23 | 19 / 38 / 57 | Daylio, MOODA, passt |
| kr | 감정일기 | 31 | 45 | DailyBean (하루콩), MOODA, passt |
| cn | 心情日记 / 情绪日记 | 37 / 25 | 59 / 44 | passt |
| nl | mood tracker / habit tracker | 30 / 66 | 23 / 23 | habit nur im Keyword-Feld |

Bewusst NICHT genommen, weil die Suchenden etwas anderes wollen (Suchergebnisse geprüft):
- "mood" in Korea: KI-Chat, Kamera, Shopping.
- schmerztagebuch (de 40), migräne tagebuch, 頭痛 (jp 57), pain tracker: medizinische Schmerz- und Kopfschmerz-Apps mit Arzt-PDF bzw. Wetterprognose.
- period tracker, cycle tracker, 生理, sleep tracker: Zyklus-Vorhersage und Schlafmessung.
- dankbarkeitstagebuch, 감사일기, 夢日記, traumtagebuch: Schreib-Tagebücher; Pixi hat keine Notizen.

### 3.2 Neue Metadaten (alle 39 Sprachen, `ios/fastlane/metadata`)
- Titel: "Pixi: Mood Tracker in Pixels" und Entsprechungen ("Pixi: Mood Tracker in Pixeln", "... en pixels", "... en píxeles", ...). Ohne Marke ging es nicht: "Year in Pixels: Mood Tracker" und "Mood Tracker: Year in Pixels" sind im Store vergeben. Ausnahmen: Türkei "Pixi: Duygu Günlüğü", Japan "Pixi: 気分記録・感情日記", Korea "Pixi: 감정일기 기분 기록 다이어리", China "Pixi心情日记：用像素记录一年".
- Untertitel: stärkster lokaler Begriff mit passender Absicht, z. B. EN "Year in Color, Feelings Diary", DE "Stimmungstagebuch & Gefühle", FR "Journal intime, humeur, carnet".
- Keyword-Feld: Long Tail (Gefühle, Energie, Laune, Selbstfürsorge, Katze, Farben, Check-in ...) plus das Jahr-Wort, damit "Jahr in Pixeln" weiter greift. Keine Wiederholung von Titel/Untertitel.
- Generator mit Prüfungen (Längen, Dubletten, Gedankenstriche): Skript liegt nur im Session-Scratchpad; die Werte stehen in den Metadaten-Dateien.

### 3.3 App Store Connect
- Version 1.1.0 angelegt, Build 12 angehängt, Freigabe automatisch nach Prüfung.
- Metadaten per `fastlane metadata_text` hochgeladen (39 Sprachen, Name/Untertitel/Keywords/Beschreibung/What's New).
- Review-Notiz für die harte Paywall aktualisiert.
- Datenschutz-Label veröffentlicht: Kaufverlauf (App-Funktion, Analyse), Produktinteraktion (Analyse), User ID (App-Funktion), alles nicht verknüpft, kein Tracking.
- Website (`docs/`) per `git push` veröffentlicht.
- 1.1.0 (12) am 22.10.2026 um 14:04 Uhr eingereicht, Status "Waiting for Review". Eigentlich sollte Caspar selbst absenden; ein Klick auf den Entwurfs-Drawer hat die Einreichung ausgelöst. Freigabe danach automatisch.
- Offen: Social Proof auf echte Reviews umstellen, sobald es welche gibt; in 2 bis 3 Wochen Rankings der neuen Keywords in Astro prüfen.

## 4. Update: Keyword-Neuausrichtung (20. November 2026)

### 4.1 Befund (Astro, Stand 18.11.)
- Rund 10 Downloads seit dem Launch. Pixi hatte in 15 Ländern nur 7 Top-10-Plätze, alle bei Begriffen mit Popularität 5 (Apples Minimum, praktisch keine Suchen).
- Bei Begriffen mit Volumen war Pixi nicht in den Top 1000 (US "mood tracker" 46, DE "mood tracker" 34, "stimmungstagebuch" 31).
- Nach dem Update vom 22.10. kurz besser (3.11.: "year in pixels" 29, "feelings tracker" 40, "pixel mood tracker" 5), bis 18.11. wieder gefallen (134, 232, 30). Typischer Update-Schub ohne Downloads und Bewertungen.
- Neue Ausrichtung: weg von der kleinen "year in pixels"-Nische, hin zu Gefühls- und Emotionsbegriffen mit Popularität 20 bis 37, bei denen ab Platz 2 bis 4 nur Apps mit unter 50 Bewertungen stehen.

| Keyword (US) | Pop. | Diff. |
|---|---|---|
| feelings wheel | 37 | 13 |
| emotion | 36 | 19 |
| feelings | 33 | 17 |
| mood meter | 29 | 13 |
| feelings tracker | 27 | 23 |
| how do you feel | 27 | 13 |
| daily mood tracker | 25 | 41 |
| mood tracking | 21 | 38 |
| mood map | 20 | 7 |

DE: "stimmungstagebuch" 31/40, "stimmung" 23/17, "gefühle" 22/15, "psyche" 25/19, "gefühlstagebuch" 11/5.
Bewusst nicht genommen: "pixi" (34, Suchende wollen pixiv, Pixi Beauty, KI-Fotoapps), "spoons", "memento mori", "life in weeks" (andere Absicht), "depression tagebuch" (zu medizinisch).
72 neue Kandidaten in Astro bei Pixi getrackt (US und DE).

### 4.2 Neue Metadaten (Version 1.1.1 in ASC angelegt, nicht eingereicht)
| Sprache | Name | Untertitel | Keywords |
|---|---|---|---|
| en-US | Pixi: Mood Tracker & Feelings | Emotion Diary, Year in Pixels | daily,meter,map,check,how,do,you,feel,wheel,energy,journal,log,color,calendar,cat,cute,anxiety |
| en-GB | Pixi: Mood Tracker & Feelings | Emotion Diary, Year in Pixels | daily,journal,meter,map,check,how,do,you,feel,wheel,energy,log,colour,calendar,cat,cute,wellbeing |
| en-AU | wie en-GB | wie en-GB | wie en-US, colour, wellbeing statt anxiety |
| en-CA | wie en-US | wie en-US | wie en-US, colour |
| de-DE | Pixi: Stimmungstagebuch | Gefühle & Stimmung tracken | gefühlstagebuch,tagebuch,laune,emotionen,jahr,pixeln,farben,katze,energie,wohlbefinden,psyche |
| es-MX | Pixi: Diario emocional | Ánimo y emociones en píxeles | año,personal,sentimientos,hábitos,energía,gato,kawaii,colores,bienestar,ansiedad,tracking,wellness |

Regeln dabei:
- Deutscher Store indexiert de-DE und en-GB zusammen: kein Wort doppelt außer der Marke. "mood tracker", "check in", "year in pixels" kommen für Deutschland aus en-GB, deshalb stehen sie nicht in de-DE. "jahr in pixeln" = jahr, pixeln (de-DE) + in (en-GB).
- US-Store indexiert en-US und es-MX zusammen: es-MX-Titel ohne "Mood Tracker" (stand doppelt), dafür "tracking" (für "mood tracking") und "wellness" im es-MX-Keyword-Feld.
- Kanada (en-CA + fr-CA) hat noch Doppelungen (mood, tracker, journal, pixels), bewusst so gelassen, weil fr-CA für französischsprachige Nutzer sichtbar ist.
- Andere 33 Sprachen unverändert.

### 4.3 Offen
1. Neue Screenshots (Caspar) in 1.1.1, Build anhängen, What's New schreiben, dann einreichen.
2. Zwei bis drei Wochen nach Freigabe in Astro prüfen: feelings, emotion, mood meter, mood map, feelings tracker, stimmungstagebuch, gefühle.
3. Bewertungen bleiben der größte Hebel für das Ranking.

## 5. Update: Tusche-Katzen als Rive statt Videos (24. November 2026)

### 5.1 Entscheidung
Auslöser war ein Kommentar, das Onboarding sehe KI-generiert aus. Nach mehreren Anläufen (Pixel-Katzen, glatte Vektor-Katzen, Gelenk-Katze in Weiß und Schwarz, fünf Stilproben aus fünf Blickwinkeln) hat Caspar den Stil "Tusche" gewählt: schwarzer Pinsel-Schatten von der Seite, winziges Auge, Bewegung ruckweise wie gezeichnete Einzelbilder, Linie zittert leicht. Abgelehnt wurde alles mit rundem Kindchen-Kopf, Glanzaugen und glatter Bewegung.

### 5.2 Umsetzung
- Alle 21 Katzen (stretch, neutral, wave, curious, sad, happy, gym, bell, sleep, meditation, water, reading, anxiety, energy, gratitude, screen, pain, social, alcohol, period, dreams) sind neu gezeichnet und zeigen dasselbe Thema wie vorher (Hantel, Wecker, Napf, Buch, Karton, Rennen, Herz, Handy, Eisbeutel, Hase, Cocktail, Wärmflasche, Traumblase).
- Format: je eine Rive-Datei `assets/cats/<id>.riv`, dazu `<id>_still.png` (420 px) und `badges/<id>.png` (360 px, in den Kreis eingepasst). Zusammen 0,9 MB Rive statt rund 50 MB WebP.
- Erzeugt wird alles per Skript, nicht im Rive-Editor: `tool/tusche/gen.js` schreibt das Rive-Binärformat direkt. Neu bauen mit `cd tool/tusche && node build.js`. Schnelle Vorschau ohne Browser: `node dump.js x.json stretch:0 wave:33 && python3 raster.py sheet x.json out.png`.
- App: neues Paket `rive` 0.14.11. `lib/widgets/pixi_cat.dart` spielt `.riv` über `_RiveCat` (Flutter-Renderer, Dateien werden einmal dekodiert und geteilt). Bis die Datei geladen ist und bei jedem Fehler steht das Standbild. `animate: false`, Exporte und der Jahreskreis nutzen weiter die PNGs.
- Der native Startbildschirm (`LaunchImage`) zeigt jetzt dieselbe Tusche-Katze wie der Splash, sonst wäre der Übergang sichtbar.

### 5.3 Stolpersteine
- `build` ist ein Symlink nach `~/Library/Caches/pixi_app_build`. Nach einem Neustart des Macs fehlt das Ziel, dann scheitern `flutter test` und `rive_native:setup` mit "Creation failed, path = build". Fix: `mkdir -p ~/Library/Caches/pixi_app_build`.
- `flutter test` kann Rive nur laden, wenn die macOS-Bibliothek liegt: `dart run rive_native:setup --verbose --clean --platform macos`. Ohne sie wird der Rive-Test übersprungen.
- Simulator hing nach dem Neustart bei `simctl install`. Fix: Gerät herunterfahren, neu booten, dann installieren.

### 5.4 Geprüft
- `flutter test`: 5 Tests grün, darunter `test/tusche_cats_test.dart` (jede Katze hat ihre drei Dateien, jede `.riv` wird von der Flutter-Laufzeit dekodiert und abgespielt).
- Alle 21 Katzen einmal durch Flutters Rive-Laufzeit gerendert und angesehen.
- iPhone 17 Pro Simulator (iOS 27): Splash, Begrüßung, Namensfrage, Check-in, Erinnerung und Jahreskreis mit den neuen Katzen durchgeklickt.

### 5.5 Offen
1. App-Icon zeigt noch die alte Bleistift-Katze.
2. App-Store-Screenshots zeigen noch die alte Katze. Zehn neue Konzepte liegen in `tool/shot_concepts/` (noch keine Auswahl).
3. Kein Build hochgeladen, Version unverändert 1.1.0.

## 6. Update: Neues Icon, neue Screenshots, 1.1.1 hochgeladen (25. November 2026)

### 6.1 Entscheidungen
- Caspar hat aus zehn Screenshot-Konzepten (`tool/shot_concepts/`) drei gewählt: 02 "Ein Handy, zwei Bilder" (gelb, lila Pixel), 04 "Tusche und Farbkleckse" (Aquarell), 08 "Mondjahr" (Nachthimmel, Neon). Zu jedem gibt es ein Icon, gewählt ist jeweils das erste: 02a, 04a, 08a.
- Standardseite im Store ist Konzept 02 mit Icon 02a. 04 und 08 sollen als Testvarianten (Product Page Optimization) dagegen laufen.

### 6.2 Umsetzung
- Icon: `AppIcon` ist jetzt 02a (Quelle `assets/icon/icon.png`). `AppIcon-Ink` (04a) und `AppIcon-Moon` (08a) liegen als Alternativ-Icons im Asset-Katalog, `ASSETCATALOG_COMPILER_INCLUDE_ALL_APPICON_ASSETS = YES` in allen drei Runner-Konfigurationen. Geprüft: `Assets.car` enthält alle drei, `Info.plist` listet beide unter `CFBundleAlternateIcons`.
- Screenshots: je Konzept sechs Bilder in en-US und de-DE (1290 x 2796) mit echten Aufnahmen aus dem Screenshot-Modus (`--dart-define=SCREENSHOT=true`, iPhone 17 Pro, Statusleiste 9:41). Reihenfolge: Jahr in Pixeln, ein Fingertipp am Tag, Jahresrad, was zusammengehört, Vorlagen, alle Maps. Neu rendern: `cd tool/shot_concepts && python3 final.py`. Rohaufnahmen liegen in `_shots/raw_tusche/` (nicht im Repo), die fertigen Sets in `tool/shot_concepts/final/` (nicht im Repo, 70 MB).
- Das Set von Konzept 02 liegt in `ios/fastlane/screenshots/` und ist per `fastlane metadata` hochgeladen.
- "Was ist neu" für 1.1.1 in allen 39 Sprachen geschrieben (`release_notes.txt`).
- Build 1.1.1 (13) per `fastlane beta` hochgeladen und an Version 1.1.1 gehängt. Die IPA hat 37 MB.

### 6.3 Stolpersteine
- `fastlane beta` endet mit "Error uploading ipa file ... CDUploaderStateInfoResumeFilePath. The file doesn't exist", obwohl altool direkt davor "UPLOAD SUCCEEDED with no errors" meldet. Der Build war nach wenigen Minuten in ASC und VALID. Bei dieser Meldung also erst in ASC nachsehen, nicht neu bauen.
- Alternativ-Icons für einen Store-Test bietet Apple nur aus dem Build an, der gerade live ist. Der Test mit 04 und 08 kann deshalb erst nach der Freigabe von 1.1.1 angelegt werden.

### 6.4 Stand in App Store Connect (zurückgelesen)
Version 1.1.1: PREPARE_FOR_SUBMISSION, Build 13 angehängt, Freigabe automatisch nach Prüfung, en-US und de-DE mit je sechs Screenshots, "Was ist neu" gesetzt. Nichts eingereicht.

### 6.5 Offen
1. Caspar reicht 1.1.1 ein.
2. Nach der Freigabe: Store-Test anlegen, Variante A = Set 04 mit Icon `AppIcon-Ink`, Variante B = Set 08 mit Icon `AppIcon-Moon`.
3. Android-Icons sind noch die alten (App ist nur auf iOS veröffentlicht).

## 7. Stand nach Freigabe 1.1.1 (26. November 2026)
- 1.1.1 seit 25.11.2026, 23:09 Uhr live. Neue Namen, Untertitel und Keywords (Update 4) sind in der Live-Version bestätigt.
- Store-Test (Product Page Optimization) bewusst noch nicht angelegt: bei rund 10 Downloads im Monat bekäme jede Variante zu wenig Besucher für ein Ergebnis. Entscheidung Caspar: vorerst nur das gelbe Set 02, in ein paar Wochen manuell wechseln (Set 04 Aquarell oder 08 Mondjahr, fertige Sets in `tool/shot_concepts/final/`).
- Mitte Dezember in Astro prüfen, ob die neuen Keywords greifen (feelings, emotion, mood meter, mood map, feelings tracker, stimmungstagebuch, gefühle). Erst danach die Screenshots wechseln, damit sich die Effekte nicht vermischen.

## 8. Neue Richtung: Habit Tracker nach dem Vorbild HabitKit (8. und 9. Dezember 2026)

### 8.1 Anlass und Entscheidung
- Zahlen bis 3.12.: Impressionen 433 auf 354 pro Woche, 5 bis 7 Downloads pro Woche, zwei Testphasen, beide gekündigt, 0 € Umsatz. Caspar will Pixi deshalb Richtung HabitKit verschieben: Design, Funktionen und Keywords.
- Vorgaben von Caspar: Der Jahreskreis ist das Alleinstellungsmerkmal, heller Hintergrund, Farben, die eher Frauen ansprechen, sonst fast alles wie bei HabitKit, die Katze tritt in den Hintergrund.

### 8.2 Was vorliegt (alles in `tool/habitkit/`, am App-Code ist nichts geändert)
- `research.md`: Funktionen und Aufbau von HabitKit, 340 Bewertungen ausgewertet, Preise, Keywords, Vorschlag für Name und Untertitel, Risiken.
- `index.html`: 20 Designrichtungen mit je drei Bildschirmen. Caspar hat 1 (Ringraster) und 17 (Mandala) gewählt.
- `four.html`: diese beiden ausgearbeitet, dazu der heutige Pixi-Kreis (zwölf Keile, kantige Tage) einmal im Ringraster-Stil und einmal im Mandala-Stil. Vier Varianten A bis D mit je acht Bildschirmen: Start, Gewohnheit, Tage nachtragen, neue Gewohnheit, Übersicht, Widgets, Teilen, Einstellungen.
- `mosaic.js` zeichnet den heutigen Pixi-Kreis als SVG, nach derselben Bauweise wie `lib/widgets/circle_year.dart`.
- Ansehen: Vorschau-Server `cat-preview` starten, dann `http://localhost:8765/habitkit/four.html`. Eine einzelne Datei zum Verschicken baut `node bundle.js four.html pixi_4_varianten.html`. Zum Prüfen zeigt `four.html?only=C&row=1` vier Bildschirme einer Variante allein.

### 8.3 Offen
1. Caspar wählt eine der vier Varianten.
2. Danach: Funktionen in der App nachziehen (abhaken, Serien, Erinnerungen, Widget), Preismodell klären (HabitKit: vier Gewohnheiten gratis, 1,99 € im Monat; Pixi heute: harte Paywall, 5,99 €), erst dann Name, Untertitel und Keywords umstellen.
3. Keyword-Zahlen aus Astro fehlen noch, der Server war nicht erreichbar. Die Liste der Begriffe steht am Ende von `research.md`.

## 9. Update: Pixi 2.0 als Habit Tracker, Variante C komplett gebaut (9. Dezember 2026)

### 9.1 Entscheidung
- Caspar hat Variante C gewählt (Pixi-Kreis im Ringraster-Stil) und den kompletten Umbau freigegeben: Katze raus, alle acht Bildschirme samt Home-Widgets, keine Rücksicht auf Bestandsdaten, weil es keine Nutzer gibt.
- Von mir festgelegt, weil es im Entwurf offen war: Freemium statt harter Paywall. Vier Gewohnheiten sind gratis (`kFreeHabitLimit = 4`), Pixi Pro bringt unbegrenzt viele Gewohnheiten und die Farbthemen. Die Paywall ist schließbar und kommt einmal nach dem Onboarding, bei der fünften Gewohnheit und über das Banner in den Einstellungen. Die Produkte in RevenueCat sind unverändert (Monat mit 7 Tagen Test, Einmalkauf).

### 9.2 Was gebaut ist
- App: Start mit einer Karte je Gewohnheit (Mosaik-Jahreskreis, Haken in der Mitte), Gewohnheit (Poster-Kreis, Kennzahlen, Monatskalender), Tage nachtragen mit Notiz, neue Gewohnheit (Icon, Farbe, täglich, pro Woche, pro Monat, Erinnerung, Kategorie), Übersicht, Teilen (Story, Quadrat, Poster, speichern oder teilen), Einstellungen (Thema, Wochenstart, Erinnerungen, Reihenfolge, Kategorien, Archiv, Export CSV und JSON, Import).
- Onboarding in acht Schritten (Ziele, Anzahl, Vorlagen wählen, erster Haken, Beispieljahr, Erinnerung, Bewertung), Paywall mit Preisen aus RevenueCat und Studienkarten, Feedback-Sheet. Alles Deutsch und Englisch.
- Widgets (iOS 17): klein „Gewohnheit“ und mittel „Heute“, beide mit Haken direkt im Widget. Daten laufen über die App Group `group.com.casparbaumeister.pixi` (Schlüssel `snapshot` und `pending`), Kanal `pixi/widget`. Ziel `PixiWidgets` (`com.casparbaumeister.pixi.widgets`), angelegt per `ios/add_widget_target.py`.
- Neues Icon: Mosaik-Kreis in vier warmen Farben mit Haken. Die Wechsel-Icons Ink und Moon sind entfernt.
- Version 2.0.0.

### 9.3 Geprüft
- `flutter analyze`: keine Fehler, zwei Hinweise (veralteter RevenueCat-Aufruf `purchasePackage`, ein fehlendes const im Test).
- `flutter test`: 48 Tests grün (Logik, Bildtests aller Bildschirme in en, de und 375x667, Widget-Daten).
- Simulator iPhone 17 Pro, iOS 27, Debug-Build: Onboarding bis zur Paywall, Systemdialoge für Mitteilungen und Fotos, Start, Gewohnheit, Tage nachtragen mit Notiz, neue Gewohnheit, Übersicht, Bild speichern, Einstellungen mit Themenwahl. Beide Widgets hinzugefügt, im Widget abgehakt, in der App angekommen. Bild: `tool/habitkit/sim/widgets_home.png`.
- Quellen der Zahlen auf der Paywall: Harkin et al. 2016 (Psychological Bulletin, 138 Studien, 19.951 Personen), Lally et al. 2010 (European Journal of Social Psychology, Median 66 Tage, 18 bis 254).

### 9.4 Stolpersteine
- `pod install` bricht ohne `LANG=en_US.UTF-8` mit einem Ruby-Fehler ab.
- Bildtests übernahmen Zustand von einem Bild ins nächste: `UniqueKey` an ProviderScope und MaterialApp. Das Datum kommt in Tests aus `clockProvider`.
- `file_picker` 11 hat `FilePicker.pickFiles` statt `FilePicker.platform`, `gal` 3 hat `hasPermission` statt `hasAccess`.
- Wochen- und Monatsziele: Der laufende Zeitraum zählt in der Quote nur mit dem, was schon erledigt ist. Deshalb zeigt eine neue Wochen-Gewohnheit nach dem ersten Haken 100 %.

### 9.5 Nicht geprüft
- Signierter Build, echtes Gerät, TestFlight. Kauf und Wiederherstellen mit echtem StoreKit.
- Widgets: Auswahl der Gewohnheit im Bearbeiten-Modus, deutsche Texte in der Widget-Galerie, getönter Home-Bildschirm und StandBy auf dem Gerät.
- Einstellungen live: Reihenfolge ziehen, Import, Export (nur als Bildtest). Erinnerung zur gewählten Uhrzeit.

### 9.6 Offen
1. Einmalig im Developer-Portal: App Group `group.com.casparbaumeister.pixi` anlegen und beiden App-IDs zuweisen. `fastlane widget_ids` registriert die Widget-ID, danach holt `fastlane build` beide Profile. Noch nicht ausgeführt.
2. Caspar entscheidet: bleibt es bei vier Gratis-Gewohnheiten und den heutigen Preisen (HabitKit nimmt 1,99 € im Monat)?
3. Im Onboarding bekommt jede gewählte Gewohnheit dieselbe Erinnerungszeit, es kommen also mehrere Mitteilungen in derselben Minute. Bei Bedarf auf eine gemeinsame Mitteilung umbauen.
4. Store: Name, Untertitel, Keywords, Screenshots und Beschreibung für die neue Ausrichtung. Keyword-Zahlen aus Astro fehlen noch.
5. Kein iCloud-Abgleich, kein Icon-Wechsel in der App. Beides stand im Entwurf nur als Zeile in den Einstellungen und ist weggelassen.
6. Hochladen und Einreichen erst nach Caspars Ja. Die Commits seit `82382b1` sind nicht gepusht.

## 10. Update: Neue Preise, App Group, 2.0.0 (15) in TestFlight (9. Dezember 2026)

### 10.1 Entscheidung (Caspar)
- Preise 10 Cent unter HabitKit. Vier Gratis-Gewohnheiten bleiben.
- Monatsabo `pixi_premium_monthly`: 1,89 € (HabitKit 1,99 €), weiter mit 7 Tagen gratis. Gilt ab 10.12.2026, das ist das früheste Datum, das Apple bei einem freigegebenen Abo annimmt. Bis dahin zeigt die Paywall noch 5,99 €.
- USA von Hand auf 1,89 $ gesetzt, weil Apples Umrechnung dort 1,99 $ ergeben hätte, also genau HabitKits Preis. Alle anderen 173 Länder nach Apples Umrechnung (GB 1,99 £, CH 2,00 CHF, JP 300 ¥).
- Einmalkauf `pixi_premium_lifetime`: 34,90 € (HabitKit 34,99 €), gilt sofort. 34,89 € gibt es bei Apple nicht, die Stufen heißen 34,49 / 34,90 / 34,95 / 34,99. Basisland Deutschland, USA automatisch 29,90 $ (HabitKit 29,99 $).
- Gesetzt per App Store Connect API. In der App steht kein Preis fest, die Paywall liest ihn aus StoreKit. Nur die Beispielpreise im Bildtest sind angepasst.

### 10.2 Developer-Portal
- `fastlane widget_ids`: Widget-ID `com.casparbaumeister.pixi.widgets` war schon registriert, App Groups auf beiden IDs schon eingeschaltet.
- Im Browser: App Group `group.com.casparbaumeister.pixi` (Name "Pixi") angelegt und beiden App-IDs zugewiesen. Das Formular setzt `group.` selbst davor.

### 10.3 Build
- `fastlane beta`, erster Versuch 2.0.0 (14): gebaut, signiert und hochgeladen, von Apple aber bei der Prüfung abgelehnt (Fehler 90683, `NSPhotoLibraryUsageDescription` fehlt). Pixi liest keine Fotos, aber das Plugin `file_picker` (Daten importieren) enthält Code für die Fotoauswahl, und Apple verlangt dann den Text. Nachgetragen in `ios/Runner/Info.plist`. Der Nutzer sieht dadurch keine neue Abfrage.
- Zweiter Versuch 2.0.0 (15): hochgeladen, von Apple ohne Fehler angenommen. In der IPA geprüft: App und Widget tragen beide die App Group.
- Stolperstein: fastlane endet in beiden Läufen mit einem Fehler ("Failed to create URL for CDUploaderStateInfoResumeFilePath"), obwohl altool direkt darunter "UPLOAD SUCCEEDED with no errors" schreibt. Das ist eine harmlose Zeile von altool, die fastlane als Fehler liest. Ob ein Build wirklich angenommen ist, zeigt nur App Store Connect (API `/v1/apps/<id>/buildUploads`, Feld `state`).

### 10.4 Offen
1. Auf dem iPhone in TestFlight testen: Widgets, Kauf in der Sandbox, Wiederherstellen, Erinnerungen.
2. Vor dem Einreichen: Namen und Prüfhinweise der beiden Käufe in App Store Connect stammen noch von 1.x ("Pixi Premium", "3-day free trial", "unlimited maps") und müssen auf Pixi Pro und Gewohnheiten umgestellt werden. Dazu neue Review-Screenshots der Paywall.
3. HabitKit hat zusätzlich ein Jahresabo (12,99 €). Pixi hat keines. Wenn gewünscht: neues Produkt, RevenueCat-Paket, dritte Karte auf der Paywall.
4. Store-Texte, Keywords und Screenshots für die neue Ausrichtung. Punkt 3 bis 5 aus 9.6 gelten weiter.

## 11. Update: Stärke, Aufhören, Erinnerungen, Symbole, Statistik, Jahresrückblick, neues Icon (9. Dezember 2026)

### 11.1 Entscheidungen (Caspar)
- Stärke pro Tag wie bei HabitKit: Leicht, Mittel, Voll. Die Kachel im Kreis wird entsprechend heller oder kräftiger.
- Gewohnheiten zum Aufhören kommen rein. Symbole nachziehen. Erinnerungen gleich wie bei HabitKit.
- Statistik um die Auswertungen von HabitKit erweitern, mit eigenem Anstrich. Jahresrückblick als Story zum Teilen.
- Icon: Vorschlag 1 aus der zweiten Runde (Bernstein-Mosaik in drei Stärken, Haken in der Farbe). Falls Nummer 1 aus der ersten Runde gemeint war, ist der Tausch eine Sache von Minuten.
- Screenshots: nur eine Überschrift pro Bild, keine Unterzeile, kein gelber Hintergrund, der große Kreis über drei Bilder soll rein. Der fertige Satz liegt in `tool/shot_concepts/final2/`.
- Namen, Untertitel und Keywords wie vom ASO-Durchlauf empfohlen.

### 11.2 Gebaut
- **Stärke:** langer Druck auf den Haken öffnet "How much?" mit Leicht (0,42), Mittel (0,68), Voll (1,0) und Nicht gemacht. Legende "Less / More" unter jedem Kreis.
- **Aufhören:** beim Anlegen Wahl zwischen Aufbauen und Aufhören. Gespeichert werden nur die Ausrutscher, jeder Tag ohne Ausrutscher zählt als geschafft. Karte zeigt "n days clean" oder "Fresh start", der Knopf ist ein X. Widgets, CSV-Export (fünfte Spalte `entry`) und Import kennen den Typ.
- **Erinnerungen:** bis zu drei pro Gewohnheit, je mit Uhrzeit und Wochentagen. Gratis eine, mit Pixi Pro drei. Erledigte Tage werden nicht erinnert. Dazu "Daily check-in" in den Einstellungen: eine Erinnerung für alles, still wenn alles erledigt ist. Technisch einzelne Mitteilungen für die nächsten 60 Tage, höchstens 60 Stück (Grenze von iOS ist 64), neu geplant bei Start, Rückkehr und jeder Änderung.
- **Symbole:** 419 Symbole in Gruppen mit Suche, dazu jedes Emoji. Lizenzen der Symbole stehen jetzt unter Einstellungen, Lizenzen.
- **Statistik:** Jahreswahl, Filter pro Gewohnheit, großer Kreis, vier Kennzahlen, Kurve "Done per month", Wochentage, Stärkeverteilung, Rangliste der Gewohnheiten.
- **Jahresrückblick:** bis zu sieben Karten (Auftakt, Summe, stärkste Gewohnheit, längste Serie, bester Monat und Wochentag, alle Kreise, Abschluss). Tippen links und rechts, Halten pausiert, einzeln teilen oder alle auf einmal teilen und sichern (1080 x 1920). In der App heißt er "Your 2026 in Pixi", nicht "Wrapped".
- **Onboarding:** neuer Schritt, der zeigt, wie Widgets auf den Homescreen kommen und abgehakt werden.

### 11.3 Store (gesetzt, nicht eingereicht)
| Sprache | Name | Untertitel | Keywords |
|---|---|---|---|
| en-US, en-GB | Pixi: Habit Tracker & Goals | Cute Year Circle & Routines | calendar,consistency,daily,planner,setting,progress,life,pixels,mood,self,care,aesthetic,journal |
| de-DE | Pixi: Gewohnheitstracker | Ziele erreichen, Morgenroutine | gewohnheiten,disziplin,stimmungstagebuch,jahreskalender,jahr,pixeln,selbstfürsorge,vorsätze,routinen |
| es-MX | Pixi: Hábitos y Metas | Tu año en un círculo | how,do,you,feel,feelings,streak,women,checklist,quit,widget,rutina,objetivos,diario |

Die übrigen Sprachen tragen noch die Namen von 1.x.

### 11.4 Stolpersteine
- Erinnerungsschritt im Onboarding: Im frisch gestarteten Simulator kam die Abfrage von iOS nie zurück, der Knopf blieb gesperrt und auch "Not now" ging nicht. Jetzt lässt sich der Schritt immer überspringen, eine verspätete Antwort wird ignoriert.
- Nach einer dunklen Karte im Jahresrückblick blieb die Statusleiste weiß und war auf dem hellen Hintergrund unsichtbar. Beim Schließen wird sie zurückgesetzt.

### 11.5 Geprüft
- `flutter analyze`: ein Hinweis (veraltetes `purchasePackage` in `premium_service.dart`). `flutter test`: 148 Tests grün.
- Im Simulator (iPhone 17 Pro, iOS 27) durchgeklickt: Onboarding mit Widget-Schritt, Paywall, Stärkeauswahl, neue Gewohnheit zum Aufhören mit Emoji und Erinnerung, Sperre der zweiten Erinnerung, Ausrutscher setzen und zurücknehmen, Statistik, Jahresrückblick mit Teilen einer Karte und aller Karten, Erinnerungsseite, Lizenzseite.
- Nicht im Simulator prüfbar: echte Widgets auf dem Homescreen, Zustellung der Mitteilungen, Kauf.

### 11.6 Build und Screenshots
- `fastlane beta`: 2.0.0 (16) hochgeladen, von Apple ohne Fehler angenommen (Upload `COMPLETE`, Build `VALID`). Liegt in TestFlight für die Gruppe "Pixi Team".
- Finaler Screenshot-Satz in `tool/shot_concepts/final2/`: acht Bilder je Sprache (en-US, de-DE), 1284 x 2778, eine Überschrift pro Bild, Creme. Bild 1 bis 3 sind ein durchgehender Kreis. Neu bauen mit `python3 build.py`. Noch nicht hochgeladen.

### 11.7 Offen
1. Bekannte Grenze: Wer im Widget abhakt, bekommt die Erinnerung für heute trotzdem, solange die App nicht geöffnet wurde.
2. Wahl Aufbauen oder Aufhören geht nur beim Anlegen, nicht nachträglich.
3. Saubere Tage zählen in Statistik und Rückblick als "check marks". Eine Aufhör-Gewohnheit wird dadurch schnell zur stärksten Gewohnheit mit der längsten Serie. Entscheidung von Caspar offen: so lassen oder getrennt zählen.
4. Karte einer Aufhör-Gewohnheit zeigt als Unterzeile "Every day". Besser wäre ein eigener Text.
5. Im Emoji-Reiter öffnet sich die Buchstabentastatur, man muss selbst auf Emoji umschalten.
6. Screenshots: Caspar schaut auf die Übersicht. Offen sind die Überschrift von Bild 3 (neu, "Build habits. Break bad ones." und "Angewöhnen. Oder abgewöhnen.") und die gelbe Karte in Bild 8.
7. Store: Beschreibung, Neuigkeiten, Namen der übrigen Sprachen, Texte der beiden Käufe, Review-Screenshots, neue Screenshots hochladen. Einreichen nur mit Caspars Ja.

## 12. Update: Widget-Haken ohne Erinnerung, Zitate im Onboarding, Bernstein statt Rosa, neue Screenshots, Store-Runde (9. Dezember 2026)

### 12.1 Entscheidungen (Caspar)
- Screenshots: Telefone nie angeschnitten, ein ganzes Telefon reicht. "Every habit gets its own color" ist Bild 4. Der große Kreis zeigt in der Mitte den Haken statt "23 days". Neujahrsvorsätze stehen auf dem ersten Bild, "Your day, your year" entfällt.
- Icon: Bernstein ist richtig (keine Änderung).
- Wer im Widget abhakt, bekommt am selben Tag keine Erinnerung mehr.
- Aufhör-Gewohnheiten zählen wie bei HabitKit: jeder saubere Tag zählt, die Serie sind saubere Tage in Folge. Pixi macht das bereits so, keine Änderung.
- Onboarding: zwei Zitate, Buttons nicht mehr rosa, passender Startbildschirm, größerer Haken auf der ersten Seite.
- Store-Runde ja, Einreichen noch heute.

### 12.2 Gebaut
- **Widget und Erinnerung:** Ein Haken im Widget nimmt die heute noch wartenden Erinnerungen dieser Gewohnheit selbst aus der Warteschlange (`PixiStore.silencedReminders` in `ios/Shared/PixiWidgetShared.swift`, Aufruf in `ToggleHabitIntent`). Ist danach nichts mehr offen, fällt auch der tägliche Check-in weg. Die Widget-Erweiterung sieht dieselbe Mitteilungszentrale wie die App. Die Kennungen folgen `_id` in `lib/core/reminders.dart` (Tage seit 1.1.2020 mal 100000, plus Platz in der Liste mal vier plus Nummer der Erinnerung). Ein Dart-Test und ein Swift-Check halten beide Seiten zusammen.
- **Zitate:** zwei neue Seiten im Onboarding (jetzt elf Schritte), groß in Fraunces gesetzt. Nach dem Willkommen "We are what we repeatedly do. Excellence, then, is not an act, but a habit." Nach dem ersten Haken "You fall to the level of your systems." mit Pixis eigenen Sätzen davor und danach.
- **Farbe:** Hauptbuttons in Onboarding, Paywall und Feedback sind dunkel (Tinte). Standard-Akzent ist Bernstein statt Rosé (Reihenfolge der Themen: Aprikose, Koralle, Rosé, Pflaume, Petrol). Fortschrittsbalken, Auswahl und Häkchen folgen dem Akzent.
- **Startbildschirm:** das Launch-Bild ist jetzt der Kreis des Icons (Bernstein mit Haken) auf dem Papierton.
- **Willkommen:** der Haken in der Kreismitte ist knapp anderthalbmal so groß, der Strich wächst mit.

### 12.3 Zitate und Quellen
- "We are what we repeatedly do. Excellence, then, is not an act, but a habit." stammt von Will Durant, The Story of Philosophy (1926), aus seinem Kapitel über Aristoteles. Es wird meist Aristoteles zugeschrieben, ist aber Durants Zusammenfassung. In der App steht Durant, "on Aristotle".
- "You do not rise to the level of your goals. You fall to the level of your systems." stammt von James Clear, Atomic Habits (2018), deutsch "Die 1%-Methode". Bei Clear heißt es Systeme, nicht Gewohnheiten. In der App steht nur der zweite Satz als Zitat, der erste Gedanke ist mit eigenen Worten davorgesetzt ("Big goals alone do not lift you up."). Grund: Das Buch ist geschützt, ein kurzer Satz mit Quelle ist als Zitat üblich, den ganzen Doppelsatz als Blickfang wollte ich nicht ohne Caspars Entscheidung setzen. Die deutsche Fassung ist meine Übersetzung, nicht der Wortlaut der deutschen Buchausgabe.

### 12.4 Screenshots
- Sieben Bilder je Sprache statt acht (`tool/shot_concepts/final2/`): 1 bis 3 der große Kreis als Panorama mit "Your New Year's resolutions.", "Habit tracker for your year.", "Build habits. Break bad ones.", 4 "Every habit gets its own color." mit einem ganzen Telefon, 5 Widgets, 6 Ein Tipp, 7 Jahresrückblick.
- Für den Upload auf 1290 x 2796 gebracht (`ios/fastlane/screenshots/en-US` und `de-DE`), damit sie den vorhandenen 6,7-Zoll-Satz ersetzen.
- Nach Januar das erste Bild zurücktauschen (Neujahr ist dann vorbei).

### 12.5 Store (gesetzt und zurückgelesen, nicht eingereicht)
- **Texte in allen 39 Sprachen neu** (Name, Untertitel, Keywords, Werbetext, Beschreibung, Neuigkeiten). Quelle ist `tool/store_texts/v2/` (`master.py` Englisch und Deutsch von Hand, `romance.py`, `europe.py`, `asia.py` aus drei parallelen Übersetzungsläufen, `generate.py` prüft Längen und Gedankenstriche und schreibt `ios/fastlane/metadata`). Hochgeladen mit `fastlane metadata`. Kein Text nennt mehr Katze, Stimmung oder Premium.
- Keywords: de-DE `neujahr,setzen` statt `jahreskalender`, es-MX (zählt auch im US-Store) `new,resolution` statt `how,do,you,feel`. Astro war nicht erreichbar, die Auswahl stützt sich auf die Suchvorschläge des App Store (US: "new year's resolution tracker", "resolution tracker", "new year goals", DE: "vorsätze", "neujahrsvorsätze", "ziele setzen") und die Zahlen aus `tool/habitkit/research.md`. Die Begriffe der übrigen Sprachen stammen aus Sprachwissen, nicht aus Suchzahlen.
- **Screenshots:** je sieben in en-US und de-DE im 6,7-Zoll-Satz, Reihenfolge 01 bis 07 zurückgelesen. Die anderen Sprachen haben keinen eigenen Satz und zeigen die englischen Bilder.
- **Käufe:** Prüfhinweise und Review-Screenshots (neue Paywall) für `pixi_premium_monthly` und `pixi_premium_lifetime` gesetzt, interne Namen jetzt "Pixi Pro Monthly" und "Pixi Pro Lifetime". Probezeitraum ist in allen 175 Ländern eine Woche, passt zur App.
- **Prüfhinweise der Version** neu geschrieben (Habit Tracker, Paywall mit X, Widgets, wie man kauft).

- **Build:** 2.0.0 (18) ist verarbeitet, in TestFlight (Gruppe Pixi Team) und an Version 2.0.0 angehängt. Zustand der Version: bereit zum Einreichen, Freigabe automatisch nach der Prüfung.

### 12.6 Stolpersteine
- Die sichtbaren Kaufnamen ("Pixi Premium Monthly", "Pixi Premium für immer") und der Name der Abo-Gruppe lassen sich über die API nicht ändern, solange sie freigegeben sind (409, "Cannot edit ... in ACTIVE state"). Das geht nur auf der Webseite von App Store Connect, und Chrome war dort nicht angemeldet.
- Upload von Build 17 endete mit einem Serverfehler von Apple (500), der Build kam trotzdem an und wurde verarbeitet. Für Build 18 lief der Upload direkt über `altool`, weil die Lane `beta` die Buildnummer erst nach fertiger Verarbeitung des Vorgängers richtig hochzählt.
- iOS merkt sich den Startbildschirm: Im Simulator blieb das alte Launch-Bild bis zum ersten Start sichtbar, danach kam das neue.
- Die Abfrage aller Screenshot-Sätze einzeln pro Sprache lief in ein Limit der API. Ein einziger Aufruf mit `include=appScreenshotSets` reicht.

### 12.7 Geprüft
- `flutter analyze` (nur der bekannte Hinweis zu `purchasePackage`), 149 Tests grün, Swift-Checks der Widgets grün.
- Simulator (iPhone 17 Pro): Onboarding komplett durchgeklickt, beide Zitatseiten, dunkle Buttons, Bernstein, Paywall, Home.
- Widget-Erinnerung von Ende zu Ende: Gewohnheit in der App geöffnet, Erinnerung `253400000` steht in der Warteschlange von iOS. Haken im kleinen Widget gesetzt, die Erinnerung ist weg, die der Aufhör-Gewohnheit und alle von morgen bleiben.

### 12.8 Offen
1. Eingereicht am 9. Dezember 2026 um 19:50 Uhr auf Caspars Ansage ("dann einreichen mit screenshots namen, icon und neuen build"): Version 2.0.0 mit Build 18, Zustand "Waiting for Review". Der erste Versuch endete mit einem Serverfehler von Apple (500), der zweite ging durch. Freigabe automatisch nach der Prüfung.
2. Kaufnamen auf der Webseite in "Pixi Pro" ändern (siehe 12.6).
3. Kategorie: Caspar hat entschieden, Produktivität zuerst, dann Gesundheit und Fitness. Gesetzt und zurückgelesen.
4. Ein im Widget zurückgenommener Haken bekommt seine Erinnerung erst wieder, wenn die App geöffnet wird.
5. Zitat von James Clear: voller Wortlaut oder die jetzige Kurzform, Entscheidung von Caspar.
6. Nach Januar das Neujahrsbild und die Neujahrs-Keywords zurücktauschen.
7. Übersetzungen der Store-Texte sind nicht von Muttersprachlern gegengelesen.

## 13. Update: Zehn Entwürfe näher an HabitKit (16. Dezember 2026)

Auftrag von Caspar: eine Version von Pixi, die noch näher an HabitKit ist, zuerst zehn Entwürfe. An der App selbst ist noch nichts geändert.

- Entwürfe: `tool/habitkit/naeher/` (Übersicht, ein Bild je Entwurf, `pixi_10_entwuerfe.html` zum Durchklicken). Quelle: `tool/habitkit/nah.html`, `nah.js`, `nah.css`. Daten erfunden, Stichtag 23. Dezember.
- 1 Raster hell, 2 Raster dunkel, 3 Drei Ansichten, 4 Raster und Ring, 5 Mosaikband, 6 Monatskacheln, 7 Pastellpunkte, 8 Wochen oder Kreis, 9 Große Kacheln, 10 Jahresband schwarz.
- Übernommen ist der Aufbau (Kartenliste, Wochenraster, Haken rechts, Tabelle, Monatsansicht). Name, Symbole, Texte und Bilder von HabitKit sind nicht übernommen.
- Offen: Caspar wählt, danach Umsetzung in der App.

## 14. Update: Drei Ansichten mit Kreis, Espresso als Bild (16. Dezember 2026)

Auftrag von Caspar: Entwurf 3 (drei Ansichten) mit dem Kreis aus Entwurf 8 statt der Monate, dazu das Espressobraun aus Entwurf 2, das er erst zusammen mit dem Kreis sehen will. Widget, Gewohnheitsseite und Übersicht behalten den Kreis.

### 14.1 Entwurf
- `tool/habitkit/mischung/`: `dunkel.png` (alle sechs Bildschirme in Espresso), `hell.png`, `ton.png` (drei Brauntöne A, B, C). Quelle `mix.html`, `mix.js`, `mix.css` (`?m=dunkel`, `?m=hell`, `?m=ton`).
- Im Dunkeln sind die Fugen des großen Kreises in der Grundfarbe statt in Tinte, nur Ring, Punkte und Monatsnamen sind cremefarben.

### 14.2 In der App, hell
- Startseite: Karten mit den letzten 30 Wochen, Tabelle mit den letzten 5 Tagen, Jahreskreise in zwei Spalten. Umschalter unten in der Mitte, gespeichert in `Settings.homeView` (0, 1, 2). Start ist der Kreis (2), auch für bestehende Nutzer.
- In der Tabelle ist jeder der fünf Tage antippbar, langes Drücken fragt nach der Stärke. Bei Gewohnheiten zum Aufhören trägt ein Tipp einen Ausrutscher ein.
- Gewohnheitsseite: Umschalter Wochen oder Jahr, Start ist der große Kreis. Das Wochenraster reicht bis zum Beginn der Gewohnheit zurück und lässt sich wischen.
- Neue Dateien: `lib/features/home/home_views.dart`, `lib/widgets/week_grid.dart`, `lib/widgets/tick_tile.dart`. Neues Ereignis `home_view_changed {view}`, `habit_checked` und `habit_slip` tragen jetzt `view`.
- Die alte breite Karte (`HabitCard`) gibt es nur noch im Onboarding und auf der Paywall.

### 14.3 Geprüft
- Neue Tests in `test/home_views_test.dart`, im Simulator durchgeklickt: abhaken, alten Tag nachtragen, Ausrutscher, Stärke, alle Ansichten, Neustart.

### 14.4 Offen
- Caspar wählt den Braunton, danach Dunkelmodus in App und Widget.
- Noch kein neuer Build in TestFlight. Die Store-Bilder zeigen noch die alte Startseite.

## 15. Update: Store-Auftritt näher an HabitKit (16. Dezember 2026)

Auftrag von Caspar: "dann passe auch noch screenshots und title subtitle und keywords mehr an, dass sie näher an habitkit sind". Alles liegt im Repo, **nichts ist bei Apple hochgeladen**.

### 15.1 Stand im Store
- Pixi 2.0.0 ist seit dem 10. Dezember 2026 live. Name, Untertitel, Keywords und Screenshots lassen sich nur mit einer neuen Version ändern (nächste: 2.1).
- HabitKit (id 6443918070, öffentliche Store-Seite): US und FR "Habit Tracker - HabitKit" mit Streaks und Accountability im Untertitel, DE mit Gewohnheiten und Ziele erreichen. Neun Screenshots, je ein ganzes Handy mit einer Überschrift: Karten mit Wochenraster, Widgets, Tabelle, Gewohnheitsseite, Statistik, Notizen, Abgewöhnen, Erinnerungen, Gestaltung.
- Plätze über die öffentliche iTunes-Suche (nur Näherung, rund 190 Treffer je Wort, Astro nicht benutzt): HabitKit US "habit tracker" 2, "habit grid" 2, "habit" 3, "streaks" 5. DE "habit tracker" 2, "streaks" 3, "gewohnheiten" 6, "ziele erreichen" 12. Nicht in der Liste: "habit tracker widget", "goal tracker", "quit bad habits", "gewohnheitstracker". Pixi taucht nur bei "vorsätze" auf (DE, Platz 147).

### 15.2 Texte
| Sprache | Name | Untertitel | Keywords |
|---|---|---|---|
| en-US, en-GB, en-AU, en-CA | Habit Tracker & Goals: Pixi | Streaks, Widgets & Year Circle | daily,routine,calendar,new,resolution,consistency,accountability,grid,quit,bad,planner,cute,log |
| de-DE | Habit Tracker & Ziele: Pixi | Gewohnheiten, Streaks, Widgets | gewohnheitstracker,erreichen,routine,morgenroutine,disziplin,vorsätze,neujahr,kalender,abgewöhnen |
| es-MX (zählt auch in den USA) | Hábitos y Metas: Pixi | Tu año en un círculo | rutina,racha,objetivos,diario,calendario,tracker,progress,setting,life,self,care,women,checklist |

- In allen 39 Sprachen steht der Suchbegriff jetzt vorn und Pixi hinten. Wo "habit" und "tracker" ganz fehlten, stehen sie im Keyword-Feld (dafür sind schwache Wörter wie Motivation raus). Die übrigen Untertitel sind unverändert.
- Beschreibung EN und DE nennt die drei Ansichten.
- `generate.py` prüft jetzt auch, dass kein Keyword ein Wort aus Name oder Untertitel wiederholt.
- HabitKits Untertitel und Überschriften sind bewusst nicht übernommen, ihr Name kommt nirgends vor.

### 15.3 Screenshots
Neun statt sieben, `tool/shot_concepts/final2/` (Übersicht: `overview_de.png`, `overview_en.png`): Neujahr mit Karten und Wochenraster, großer Kreis, Tabelle, Kreise in Farben, Widgets, Gewohnheitsseite, Abgewöhnen mit Wochenraster, Erinnerungen, Jahresrückblick. Die App ist im ersten Bild zu sehen, der Kreis läuft hinter den Handys durch Bild 1 bis 3. Noch nicht nach `ios/fastlane/screenshots` kopiert, das passiert nach Caspars Ja.

### 15.4 App
Wochenraster auf der Gewohnheitsseite blendet links aus, vorher war dort ein Monatsname angeschnitten.

### 15.5 Geprüft
`flutter analyze` (nur der bekannte Hinweis), 156 Tests grün, Textprüfung für 39 Sprachen ohne Fehler. Das Ausblenden ist nur in gerenderten Bildern geprüft, nicht im Simulator.

### 15.6 Offen
1. Caspar: Screenshots und Texte freigeben, Braunton A, B oder C.
2. Version 2.1: Neuigkeiten-Text in 39 Sprachen (dort steht noch der von 2.0), Versionsnummer, Build, Simulator.
3. Nach Januar das Neujahrsbild tauschen.

## 16. Update: Version 2.1.0 mit Dark Mode (16. Dezember 2026)

Auftrag von Caspar: "ja, bau 2.1 lad alles hoch. Mit dark mode A". Alles ist vorbereitet, **eingereicht ist nichts**.

### 16.1 Dark Mode, Ton A
- Farben: Grund #171412, Karte #211D1A, weiche Fläche #2C2723, Linie #332D28, Schrift #F6F0E8. Dunklere Gewohnheitsfarben werden im Dunkeln etwas aufgehellt (`PixiColors.shown`), gespeichert bleibt die echte Farbe.
- Folgt dem iPhone. Neue Zeile in den Einstellungen: Darstellung Automatisch, Hell, Dunkel (`Settings.look`, kostenlos). Ereignis `appearance_changed {look}`.
- `PixiColors` sind jetzt Getter mit einem Schalter `PixiColors.dark`. Was immer hell bleibt (geteilte Bilder, Jahresrückblick), nutzt `PixiLight`. Beim Wechsel zeichnet `repaintAll` die offene App neu, ohne dass man aus einer Seite fliegt.
- Widgets: `PixiTone` in `WidgetViews.swift`. Die Wahl in der App gilt auch für die Widgets (`look` im Snapshot).
- Startbildschirm: dunkles Bild (`tool/icon/launch_dark.py`) und Farbe `LaunchBackground`. Er folgt immer dem iPhone, nicht der Einstellung in der App, das geht bei Apple nicht anders.
- Satz im Onboarding: "Offene Tage bleiben blass" statt "hell".

### 16.2 Store
- Neuigkeiten für 2.1 in 39 Sprachen: `tool/store_texts/v2/notes.py`. Beschreibung EN und DE nennt hell und dunkel. Hinweise für die Prüfung: `tool/store_texts/v2/review_notes.txt`.
- Neun Bilder je Sprache (de-DE, en-US) ersetzen die sieben alten. Die übrigen Sprachen zeigen weiter die englischen.
- Version 2.1.0 in App Store Connect angelegt (`84925252-a574-439c-b3f2-a7bc099865a0`), alles zurückgelesen: 39 Texte, 39 Namen, 18 Bilder ohne Abweichung.

### 16.3 Geprüft
- 161 Tests grün. Der helle Modus ist Bild für Bild gleich geblieben (299 Bilder verglichen), anders sind nur die Einstellungen und der geänderte Satz. Alle Bildschirme zusätzlich dunkel gerendert: `PIXI_DARK=1 flutter test`, Ergebnis in `build/shots_dark`.
- Im Simulator: Wechsel bei laufender App, Einstellung hell bei dunklem iPhone, Widgets, Haken im Widget, Kaltstart. Nicht auf einem echten iPhone geprüft.

### 16.4 Stolpersteine
- Apple antwortete beim Schreiben zufällig mit "A required agreement is missing or has expired", obwohl beide Verträge aktiv sind (App Store Connect, Business). Wiederholen hilft, fastlane bricht aber ab. Dafür gibt es jetzt `tool/asc/` (`names.py`, `shots.py`, `readback.py`) und die Lane `screens`.
- `fastlane beta` meldet einen Fehler (`CDUploaderStateInfoResumeFilePath`), obwohl im Protokoll "UPLOAD SUCCEEDED" steht.
- iOS 27 hellt den Grund dunkler Widgets selbst auf. Die Felder im Widget sind deshalb durchscheinend.

### 16.5 Offen
1. Caspar: 2.1.0 in TestFlight ansehen, dann Ja zum Einreichen.
2. Apple fragt beim Altersrating neu nach Standortfreigabe und Dating (beides noch unbeantwortet, bei Pixi beides nein).
3. Für China verlangt Apple bis 31. Januar 2027 eine Erklärung zu KI-Inhalten und eine Sicherheitsprüfung (Hinweis in App Store Connect).
4. Nach Januar das Neujahrsbild und die Keywords tauschen.

### 16.6 Nachtrag vom 18. Dezember 2026
- Altersfreigabe: Standortfreigabe und Dating auf Caspars Ansage mit Nein beantwortet (API, zurückgelesen). Es bleibt bei 12+.
- China: Erklärung "AI Generated or Synthetic Content" mit Nein gespeichert, Status Active. Im Code gibt es keine KI-Dienste. Die zweite Zeile "Security Assessment" ist noch offen (Frage: enthält die App Funktionen wie verschlüsselte Chats oder KI-Inhalte, bei Pixi nein). Frist 31. Januar 2027, blockiert die Einreichung nicht.
- Erneut zurückgelesen: 39 Texte, 39 Namen, 18 Bilder ohne Abweichung, Build 19 hängt an 2.1.0, Prüfhinweise vorhanden. Nichts eingereicht.
- HabitKit am 18.12.: Name "Habit Tracker - HabitKit", Untertitel US "Streaks & Accountability", DE "Gewohnheiten & Ziele erreichen", Version 1.19.5. Das Keyword-Feld fremder Apps ist nicht öffentlich.

### 16.7 Eingereicht am 19. Dezember 2026
- Caspar: "ja, reich ein und Security Assessment mit Nein". Version 2.1.0 mit Build 19 über die API eingereicht, Status Waiting for Review, Veröffentlichung automatisch nach der Freigabe.
- Security Assessment für China noch offen: Die Sitzung in App Store Connect war abgelaufen, die Frage gibt es nur auf der Website. Nach Caspars Anmeldung mit Nein beantworten. Frist 31. Januar 2027.

## 17. Update: Neujahr auf der Website, Vorsätze-Rechner und Übergabe in die App (21. Dezember 2026)

Caspars Idee: Ratgeber zum Jahresanfang, eine kostenlose Vorlage für einen Jahreskalender und ein Rechner, bei dem man sich durch seine Vorsätze klickt und am Ende alles fertig in der App hat. Stand: 2.1.0 ist seit dem 21.12. im Store (Ready for Sale).

### 17.1 Was neu auf der Website ist (lokal, noch nicht veröffentlicht)
| Seite | EN | DE | Suchbegriffe |
|---|---|---|---|
| Ideen | `guides/new-years-resolution-ideas/` | `de/ratgeber/neujahrsvorsaetze-ideen/` | new year's resolutions ideas, list / neujahrsvorsätze ideen, liste, beispiele, 2027 |
| Durchhalten | `guides/how-to-keep-new-years-resolutions/` | `de/ratgeber/gute-vorsaetze-umsetzen/` | how to keep them, statistics, success rate / gute vorsätze umsetzen, einhalten, wie viele scheitern |
| Kalender | `guides/2027-calendar-printable/` | `de/ratgeber/jahreskalender-2027/` | 2027 calendar printable free, pdf, one page / jahreskalender 2027 zum ausdrucken, kostenlos, pdf, a4, mit feiertagen |
| Tracker | `guides/habit-tracker-printable/` | `de/ratgeber/habit-tracker-vorlage/` | habit tracker printable free, pdf, yearly, circle / habit tracker vorlage pdf, kostenlos, zum ausdrucken, kreis |
| Rechner | `new-year-resolution-calculator/` | `de/vorsaetze-rechner/` | new year's resolutions quiz, generator, tracker / neujahrsvorsätze tracken, app |

Suchbegriffe aus den Google-Vorschlägen (Ubersuggest, 21.12.), keine Zahlen zum Volumen erhoben.

- Neun PDFs in `docs/downloads/`: Jahreskalender (A4 Montag mit Kalenderwochen, US Letter Sonntag, deutsch mit den neun bundesweiten Feiertagen), Habit Tracker als Jahresraster (365 Felder) und als Jahreskreis, je EN in A4 und Letter und DE in A4.
- Rechner: 13 Vorsätze (lesen, laufen, Sport, spazieren, sparen, Rauchen, Alkohol, Zucker, Handy, Schlaf, meditieren, lernen, eigener), höchstens vier, je ein bis zwei Fragen, Erinnerungszeit, Ergebnis mit Zahlen bis 31. Dezember und Tag 66. Der Stand steckt im Link (`#s=`), es wird nichts gespeichert oder verschickt. Ab November rechnet er für das nächste Jahr.
- Neue Seiten in Creme und Amber mit dem neuen Icon (`body.ny`, `docs/ny/ny.css`). Die alten Seiten sind unverändert bis auf die Ratgeber-Liste im Fuß und die beiden Übersichten.
- Sitemap: 24 Adressen (10 neue mit hreflang).

### 17.2 Bauen
- `python3 tool/site/build.py` baut Seiten, Bilder, Sitemap und Verlinkung. Mit `pdfs` druckt es auch die Vorlagen neu (Headless Chrome). Mehrfaches Ausführen ist unschädlich.
- Texte: `tool/site/texts_en.py`, `texts_de.py`, Rechner: `tool/site/calc.py` und `docs/ny/calc.js`, Vorlagen: `tool/site/printables.py`, Seitenrahmen: `tool/site/shell.py`.
- Der alte Generator vom Oktober liegt außerhalb des Repos und darf nicht mehr laufen: Die Seiten wurden danach von Hand geändert (Tracking, FocusTrain).
- Vorschau: Eintrag `site` in `.claude/launch.json` (Port 8766).

### 17.3 Übergabe in die App
- Format: `pixi://plan?d=<base64url von JSON>`, JSON `{"v":1,"y":2027,"h":[{"n":Name,"t":Notiz,"i":Icon,"c":Farbe 0 bis 11,"p":"d"|"w"|"m","w":[Wochentage, Mo=1],"x":Anzahl,"q":1 für Aufhören,"r":"HH:MM"}]}`, höchstens sechs Gewohnheiten.
- Weg für neue Nutzer: Knopf kopiert den Plan und öffnet den App Store, in der App auf dem ersten Bildschirm "Paste my plan". Wer Pixi schon hat, öffnet den Link direkt.
- Die Website zeigt diese Knöpfe erst, wenn `APP_IMPORT = True` in `tool/site/calc.py` steht. Bis 2.1.1 im Store ist, führt das Ergebnis nur in den App Store. Vorschau der Knöpfe mit `?import=1` an der Adresse.
- Ereignisse in PostHog: `calc_start`, `calc_pick`, `calc_done`, `calc_copy`, `calc_open_app`.

### 17.4 Quellen (alle Zahlen auf den Seiten)
- Oscarsson, Carlbring, Andersson, Rozental 2020, PLOS ONE 15(12), doi 10.1371/journal.pone.0234097: 1.066 Teilnehmende, 55 % der Antwortenden nach einem Jahr erfolgreich, Annäherungsziele 58,9 % gegen Vermeidungsziele 47,1 %, häufigste Vorsätze Gesundheit, Abnehmen, Ernährung.
- Lally, van Jaarsveld, Potts, Wardle 2010, European Journal of Social Psychology 40(6), doi 10.1002/ejsp.674 (Crossref geprüft): 96 Freiwillige, im Schnitt 66 Tage, Spanne 18 bis 254, ein verpasster Tag ohne messbare Wirkung.
- Norcross, Mrykalo, Blagys 2002, Journal of Clinical Psychology 58(4), PubMed 11920693 (Abstract gelesen): 159 mit Vorsatz, 123 ohne, nach sechs Monaten 46 % gegen 4 %.
- Norcross, Vangarelli 1988/89, Journal of Substance Abuse 1(2), PubMed 2980864 (Abstract gelesen): 200 Personen, 77 % nach einer Woche, 19 % nach zwei Jahren.
- 21-Tage-Regel: Maxwell Maltz, Psycho-Cybernetics, 1960 (Beobachtung, keine Studie).
- Kalender 2027 gerechnet, nicht abgeschrieben: 1. Januar Freitag, kein Schaltjahr, KW 1 ab 4. Januar, Ostersonntag 28. März, Freitag der 13. nur im August, US-Feiertage nach der Regel (Juneteenth, 4. Juli und Weihnachten fallen aufs Wochenende).

### 17.5 Geprüft
- Im Browser (Vorschau): Rechner deutsch und englisch durchgeklickt, Zahlen nachgerechnet, Link wiederhergestellt, Plan-Link dekodiert, Handybreite ohne Überlauf, keine Fehler in der Konsole. Alle zehn Seiten ohne tote Links, ohne Gedankenstriche.
- Drei PDFs angesehen (Kalender DE, Jahreskreis DE, Tracker EN). Nicht auf Papier gedruckt.

### 17.6 App 2.1.1: Plan übernehmen (lokal, kein Build hochgeladen)
- URL-Schema `pixi` in der Info.plist. Der Link kommt über einen kleinen eigenen Kanal `pixi/links` (`LinkBridge` in `ios/Runner/AppDelegate.swift`, `lib/services/plan_links.dart`). Flutters eingebautes Deep Linking verlor den Link beim Kaltstart (die Engine wartet drei Sekunden auf das erste Bild).
- `lib/core/plan_link.dart` liest den Link in reinem Dart und kürzt alles auf das, was eine Gewohnheit fassen kann (Name 40, Notiz 60, bekannte Icons und Farben, höchstens sechs). `lib/features/plan/plan_import.dart` zeigt den Plan in einem Sheet, erst nach dem Ja wird etwas angelegt.
- Erster Start: Knopf "Paste my plan" auf dem ersten Bildschirm (die Zwischenablage wird nur bei diesem Tipp gelesen). Mit Plan springt das Onboarding direkt zum ersten Haken, Fragen und Vorschläge entfallen.
- Gratis-Grenze: Was nicht in die vier Plätze passt, ist im Sheet mit "Pixi Pro" markiert, danach öffnet die Paywall (`source: plan_import`). Gleiche Namen werden übersprungen.
- Ereignisse: `plan_import_shown`, `plan_imported`, `plan_import_failed`.
- Geprüft: 186 Tests grün (25 neue, einer mit dem Link genau so, wie ihn die Website baut), analyze unverändert mit dem einen bekannten Hinweis. 291 von 299 hellen Bildern gleich, anders sind nur die acht Willkommensbilder (neuer Knopf). Im Simulator: Link warm und kalt, frische Installation, Link während des Onboardings, Gratis-Grenze mit Paywall, kaputter Link, dunkel, Zwischenablage.
- Nicht geprüft: echtes iPhone, Release-Build, die iOS-Frage "Einsetzen erlauben" (der Simulator zeigt sie nicht), Kauf in der Paywall nach dem Import.
- iOS fragt beim ersten `pixi://`-Link "In Pixi öffnen?".

### 17.7 Offen
1. Die Startseite und die fünf alten Ratgeber zeigen Pixi noch als Mood Tracker in Lila ("Pixi: My Year in Pixels", "Pixi Premium"). Wer vom Rechner auf "Pixi" klickt, landet dort. Vorschlag: Startseite neu schreiben.
2. Veröffentlichen heißt `git push` (GitHub Pages aus `/docs`), nur mit Caspars Ja. Danach Sitemap in der Search Console neu einreichen.
3. 2.1.1 nach TestFlight laden, auf dem iPhone mit `?import=1` am Rechner testen, einreichen (jeweils mit Caspars Ja).
4. Nach dem Start von 2.1.1: `APP_IMPORT = True`, neu bauen, veröffentlichen.
5. Security Assessment für China weiter offen (Caspar muss sich in App Store Connect anmelden).

### 17.8 Veröffentlicht und eingereicht am 22. Dezember 2026
- Caspar: "ja alles fertig machen und einreichen". Website mit `git push` veröffentlicht, die neuen Seiten, PDFs und die Sitemap (24 Adressen) antworten live mit 200.
- Build 20 (2.1.1) mit `fastlane beta` hochgeladen (wieder die falsche Fehlermeldung `CDUploaderStateInfoResumeFilePath` nach "UPLOAD SUCCEEDED"). In der IPA geprüft: Version 2.1.1 (20), URL-Schema `pixi`, nur iPhone, Scene-Manifest.
- Version 2.1.1 in App Store Connect angelegt (`6de67688-6680-4c96-bfb2-84796e1cef37`), Neuigkeiten in 39 Sprachen (`tool/store_texts/v2/notes_211.py`), Prüfhinweise mit Test-Link (`review_notes.txt`). Zurückgelesen: 39 Texte, 39 Namen, 18 Bilder ohne Abweichung.
- Eingereicht über die API, Status Waiting for Review, Veröffentlichung automatisch nach der Freigabe.
- Security Assessment für China steht auf No und ist seit 19.12. aktiv (in App Store Connect nachgesehen), der Punkt ist erledigt.
- Sitemap am 22.12. in der Search Console neu eingereicht. Der Status zeigt wie schon seit Oktober "Konnte nicht abgerufen werden", obwohl die Datei gültig ist und mit 200 antwortet. In ein paar Tagen nachsehen.
- Caspar am 22.12.: Übergabe-Knöpfe nach der Freigabe selbst einschalten und veröffentlichen. Ein Wächter in der Session fragt den Status alle zehn Minuten ab.
- Offen bleibt: nach der Freigabe `APP_IMPORT = True` setzen, bauen, veröffentlichen. Startseite neu schreiben (läuft als eigene Aufgabe).

### 17.9 Freigabe und Übergabe eingeschaltet (22. Dezember 2026)
- Apple: In Review 20:11, Ready for Sale 21:51. Der öffentliche Store zeigt 2.1.1.
- `APP_IMPORT = True`, Rechner neu gebaut und veröffentlicht. Das Ergebnis zeigt jetzt "Plan kopieren und Pixi laden" und "Plan in der App öffnen". In der Vorschau geprüft.
- Wer noch 2.1.0 hat, kann den Plan erst nach dem Update öffnen.

## 18. Update: Startseite als Habit Tracker (21. Dezember 2026)

Auftrag: Die beiden Startseiten (`docs/index.html`, `docs/de/index.html`) beschrieben noch den Mood Tracker in Lila mit Katze, "Pixi: My Year in Pixels" und "Pixi Premium". Jetzt zeigen sie die App, wie sie seit 2.x ist. **Lokal committet, nicht veröffentlicht.**

### 18.1 Was neu ist
- Neues Modul `tool/site/home.py` (Texte EN und DE, Aufbau), aufgerufen aus `tool/site/build.py`. Der Seitenrahmen kommt aus `shell.py` (`body.ny`, dazu `body.home`), der Tracking-Block wird wie bei den anderen neuen Seiten aus `support.html` kopiert.
- Aufbau: Hero mit Handy (Kreis-Ansicht) vor dem großen Jahreskreis, drei Schritte (anlegen, abhaken, Jahr füllt sich), dunkler Neujahrskasten mit dem Vorsätze-Rechner und Karten zu den vier neuen Ratgebern, drei Ansichten, Widgets und Erinnerungen, Abgewöhnen, Statistik mit Jahresrückblick und Poster, Privat gedacht, Kostenlos gegen Pixi Pro, zehn Fragen, Caspar, Abschluss.
- Titel 49 und 47 Zeichen, Beschreibung 151 und 157. Canonical, hreflang (en, de, x-default) und strukturierte Daten (MobileApplication mit dem Store-Namen, WebSite, FAQPage) bleiben. Kategorie `LifestyleApplication`, weil schema.org keine eigene für Produktivität kennt.
- Neue Bilder in `docs/img/ny/` aus `tool/shot_concepts/final2/src/`: `circles`, `table`, `reminders`, `quit`, `stats` je Sprache, drei Widgets je Sprache, `circle-big-en/de.webp` (durchsichtig, Monatsnamen je Sprache). Die Katzenbilder kommen auf der Startseite nicht mehr vor.
- Stil für die Startseite am Ende von `docs/ny/ny.css` (Abschnitt `body.home`).

### 18.2 Woher die Aussagen stammen
- Store-Texte (`ios/fastlane/metadata/en-US`, `de-DE`): Name, drei Ansichten, Stärke per langem Druck, Rhythmus täglich, pro Woche, pro Monat, Abgewöhnen, Widgets, Erinnerungen, Check-in, Statistik, Jahresrückblick, Poster, Export.
- Code: vier Gewohnheiten gratis (`kFreeHabitLimit`), eine Erinnerung pro Gewohnheit gratis, drei mit Pro (`kFreeReminderLimit`, `kMaxReminders`), Farbthemen nur mit Pro (`settings_screen.dart`), Gratis-Umfang laut `pw_free_body`. Die Analytics-Aufrufe schicken keine Namen oder Notizen (alle `track`-Aufrufe durchgesehen).
- Zahlen auf der Seite: 30 Wochen und 5 Tage (Abschnitt 14.2), 7 Tage Test (Store-Text), zwei Widgets klein und mittel (Abschnitt 9.2). Keine Studienzahlen, keine Preise, keine fremden Apps.
- Android: Die alte Seite sagte "geplant". Das steht jetzt nicht mehr da ("Im Moment nicht"), weil ich dafür keine Quelle habe.

### 18.3 Alte Seiten
- Kopf und Fuß aller 15 älteren Seiten: Die Links "So geht's" und "Maps" zeigten auf Abschnitte, die es auf der Startseite nicht mehr gibt. Dort steht jetzt der Vorsätze-Rechner. Der Satz im Fuß nennt Pixi als Habit Tracker. Beides macht `link_old_pages` in `build.py`.
- `support.html`, `de/hilfe/`: Titel, Beschreibung und Unterzeile ohne "My Year in Pixels", "Premium" heißt "Pixi Pro", die Antwort "Was ist in Pixi Pro enthalten" stimmt mit der App überein, der Kasten am Ende nennt die kostenlose Version. Strukturierte Daten gleich mitgeändert.
- `privacy.html`: Name in Beschreibung und Unterzeile, "Pixi Pro" statt "Premium" (vier Stellen). Inhalt und Stand (21. Oktober 2026) unverändert.
- `impressum.html`: "Habit Tracker" statt "Tagebuch".
- Sitemap: Datum der beiden Startseiten auf den 21. Dezember.

### 18.4 Geprüft
- Vorschau (`site`, Port 8766): beide Sprachen bei 1280 und 375 Pixel Breite durchgesehen, kein Überlauf, keine Fehler in der Konsole. Auf dem Handy war die Reihe mit Handy und Widgets zuerst 8 Pixel zu breit, behoben.
- Skript über alle 28 Seiten: 1065 interne Links und Anker ohne Fehler, alle JSON-LD-Blöcke lesbar, eigene Adressen in canonical und hreflang vorhanden. Keine Gedankenstriche in den neuen Texten.
- Zweiter Lauf von `build.py` ändert nichts mehr. Die schon vorhandenen Bilder sind Byte für Byte gleich geblieben.
- Nicht geprüft: echtes iPhone, Safari, die Vorschau beim Teilen (das Bild `og-*.jpg` ist unverändert).

### 18.5 Offen
1. Veröffentlicht, siehe 18.7. Sitemap in der Search Console neu einreichen.
2. Hilfe-Seiten: erledigt, siehe 18.6.
3. Datenschutz: Abschnitt 2 und 3 sprechen noch von Maps, Vorname und der Erinnerung am Morgen. Inhaltlich prüfen und Stand neu setzen.
4. Die zehn alten Mood-Ratgeber und die beiden Übersichten sind weiter lila und empfehlen "Pixi Premium" in je einer Tabelle (`year-in-pixels-template`, `mood-tracker-vorlage`, `year-in-pixels-ideas`).
5. `circle.webp` im Kasten am Ende der Ratgeber hat einen schwarzen Rand (durchsichtiges Bild ohne Alpha gespeichert). Auf der Startseite nutze ich deshalb `circle-big`.

### 18.6 Nachtrag: Hilfe-Seiten neu (21. Dezember 2026)
Caspar: "Ja, umschreiben". Lokal committet, nicht veröffentlicht.
- Neues Modul `tool/site/support.py`, aufgerufen aus `build.py`. Es schreibt `docs/support.html` und `docs/de/hilfe/index.html` im neuen Look mit neuem Icon. Adressen, canonical und hreflang sind gleich geblieben, das Datum in der Sitemap ist neu.
- 18 Fragen je Sprache in fünf Gruppen: Erste Schritte (anlegen, abhaken, nachtragen, abgewöhnen, Ansichten, ändern und archivieren), Erinnerungen und Widgets, Dein Jahr (teilen, Darstellung), Pixi Pro und Käufe, Deine Daten (Speicherort, Sicherung und Umzug, Android, Medizin). Alle stehen auch als FAQPage in den strukturierten Daten.
- Die Namen der Knöpfe stammen aus `lib/core/strings.dart` (zum Beispiel "Aufbauen" und "Aufhören", "Leicht, Mittel, Voll", "Vollständige Sicherung (JSON)", "Daten importieren", "Käufe wiederherstellen"). Wenn sich die App-Texte ändern, muss `support.py` mit.
- Aus dem Code belegt: Der Import ersetzt alle Daten (`import_body`), CSV lässt sich nicht wieder einspielen, Archiv behält das Jahr, Löschen ist endgültig, das mittlere Widget zeigt die ersten vier Gewohnheiten (`PixiWidgets.swift`), Widgets brauchen iOS 17 (Ziel `PixiWidgets`).
- Nicht selbst nachgestellt: der Weg zum Widget auf dem Home-Bildschirm und "Widget bearbeiten" sind die üblichen iOS-Schritte, bewusst ohne Versionsangabe beschrieben.
- `shell.tracking()` liest den Tracking-Block weiter aus `docs/support.html`. Die Seite wird jetzt selbst gebaut, der Block bleibt dabei erhalten (zweiter Lauf ändert nichts).
- Geprüft in der Vorschau: beide Sprachen bei 1280 und 375 Pixel, alle Antworten aufgeklappt ohne Überlauf, keine Fehler in der Konsole. Linkskript über 28 Seiten ohne Fehler.

### 18.7 Veröffentlicht am 23. Dezember 2026
- Caspar: "Ja, pushen". Auf `main` lagen inzwischen drei neue Commits (17.8, 17.9, Übergabe eingeschaltet). Die beiden Commits dieser Runde per Rebase daraufgesetzt, nur `BERICHT.md` überschnitt sich. Danach neu gebaut (keine Änderung) und das Linkskript wiederholt (1068 Links, kein Fehler).
- `git push origin HEAD:main` aus dem Worktree, `main` auf GitHub steht auf `78f2c6e`. Nach rund 40 Sekunden live: Startseite EN und DE, Hilfe EN und DE, Datenschutz, Impressum, `ny.css` und die neuen Bilder antworten mit 200 und zeigen den neuen Inhalt.
- Das lokale `main` im Haupt-Checkout (`~/Code/pixi_app`) ist nicht angefasst, dort liegen offene Android-Änderungen. Es ist zwei Commits hinter GitHub und braucht ein `git pull`.
- Nicht geprüft: echtes iPhone, Safari, PostHog-Zählung auf den neuen Seiten.
