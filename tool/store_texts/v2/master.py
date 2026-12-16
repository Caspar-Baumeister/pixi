# Store texts for Pixi 2.0 (habit tracker): English and German, written by hand.
# The other languages follow these two: romance.py, europe.py, asia.py.
# House rule: no dashes as punctuation anywhere.

EN_US = dict(
    name="Habit Tracker & Goals: Pixi",
    subtitle="Streaks, Widgets & Year Circle",
    keywords="daily,routine,calendar,new,resolution,consistency,accountability,grid,quit,bad,planner,cute,log",
    promo="New year, new habits. One circle per habit, one tile per day. Tick off today in the app or on a widget and watch your year fill in.",
    notes="Pixi 2.0 is a new app. It is now a habit tracker: one year circle per habit, check marks straight from the widget, quit habits, reminders, statistics and your year in review.",
    intro="Your habits, a whole year at a glance. Every habit gets its own circle, every day its own tile. Tick off today and watch the year fill in.",
    about="Pixi is a habit tracker for people who like to see their progress. Build good habits, break bad ones and keep your New Year's resolutions past January. No account, no ads, no clutter.",
    h1="ONE TAP A DAY",
    l1=["Tick off a habit in the app or straight from a widget",
        "Press and hold to say how much: a little, some or all of it",
        "Missed a day? Fill it in later and add a note"],
    h2="BUILD HABITS, BREAK BAD ONES",
    l2=["Every day, a few times a week or a few times a month",
        "Quit habits count your clean days. A slip is one tap",
        "419 icons, every emoji and one color per habit"],
    h3="WIDGETS AND REMINDERS",
    l3=["Home screen widgets for one habit or for your whole day",
        "Reminders at your times, on your weekdays. Silent once the habit is done",
        "A daily check-in that only speaks up when something is still open"],
    h4="SEE YOUR YEAR",
    l4=["Three views of your habits: cards with a week grid, a table of the last days, a circle for the whole year",
        "Streaks, completion rate, best month and best weekday",
        "Your year in review as a story you can share",
        "Every circle as a poster, to share or to hang on the wall"],
    h5="PRIVATE BY DESIGN",
    l5=["No account, no ads. Your habits stay on your device",
        "Light and dark, following your iPhone or your choice. Export and import as CSV or JSON"],
    h_pro="PIXI PRO",
    pro1="Pixi is free with up to 4 habits, forever. Pixi Pro unlocks unlimited habits, more reminders per habit and all color themes: try the monthly plan free for 7 days, or pay once for lifetime access.",
)

# British spelling for en-GB, en-AU and en-CA
EN_GB = {k: ([x.replace("color", "colour") for x in v] if isinstance(v, list) else v.replace("color", "colour")) for k, v in EN_US.items()}

DE = dict(
    name="Habit Tracker & Ziele: Pixi",
    subtitle="Gewohnheiten, Streaks, Widgets",
    keywords="gewohnheitstracker,erreichen,routine,morgenroutine,disziplin,vorsätze,neujahr,kalender,abgewöhnen",
    promo="Neues Jahr, neue Gewohnheiten. Ein Kreis pro Gewohnheit, ein Feld pro Tag. Hak heute ab, in der App oder im Widget, und sieh zu, wie sich dein Jahr füllt.",
    notes="Pixi 2.0 ist eine neue App. Pixi ist jetzt ein Habit Tracker: ein Jahreskreis pro Gewohnheit, Abhaken direkt im Widget, Gewohnheiten zum Abgewöhnen, Erinnerungen, Statistik und dein Jahresrückblick.",
    intro="Deine Gewohnheiten, das ganze Jahr auf einen Blick. Jede Gewohnheit bekommt ihren eigenen Kreis, jeder Tag sein eigenes Feld. Hak heute ab und sieh zu, wie sich das Jahr füllt.",
    about="Pixi ist ein Habit Tracker für alle, die ihren Fortschritt gern sehen. Gewöhn dir Gutes an, gewöhn dir Schlechtes ab und halte deine Vorsätze fürs neue Jahr länger als bis Ende Januar. Kein Konto, keine Werbung, kein Schnickschnack.",
    h1="EIN TIPP AM TAG",
    l1=["Hak eine Gewohnheit in der App ab oder direkt im Widget",
        "Lang drücken und sagen, wie viel es war: ein bisschen, einiges oder alles",
        "Tag verpasst? Trag ihn später nach und schreib eine Notiz dazu"],
    h2="ANGEWÖHNEN ODER ABGEWÖHNEN",
    l2=["Jeden Tag, ein paarmal pro Woche oder ein paarmal im Monat",
        "Beim Abgewöhnen zählt Pixi deine sauberen Tage. Ein Ausrutscher ist ein Tipp",
        "419 Symbole, jedes Emoji und eine Farbe pro Gewohnheit"],
    h3="WIDGETS UND ERINNERUNGEN",
    l3=["Widgets für den Homescreen: für eine Gewohnheit oder für deinen ganzen Tag",
        "Erinnerungen zu deinen Uhrzeiten, an deinen Wochentagen. Still, sobald die Gewohnheit erledigt ist",
        "Ein täglicher Check-in, der sich nur meldet, wenn noch etwas offen ist"],
    h4="SIEH DEIN JAHR",
    l4=["Drei Ansichten: Karten mit Wochenraster, eine Tabelle der letzten Tage, ein Kreis für das ganze Jahr",
        "Serien, Erfolgsquote, bester Monat und bester Wochentag",
        "Dein Jahresrückblick als Story zum Teilen",
        "Jeder Kreis als Poster, zum Teilen oder für die Wand"],
    h5="PRIVAT GEDACHT",
    l5=["Kein Konto, keine Werbung. Deine Gewohnheiten bleiben auf deinem Gerät",
        "Hell und dunkel, wie dein iPhone oder wie du es willst. Export und Import als CSV oder JSON"],
    h_pro="PIXI PRO",
    pro1="Pixi ist mit bis zu 4 Gewohnheiten kostenlos, für immer. Pixi Pro schaltet unbegrenzt viele Gewohnheiten, mehr Erinnerungen pro Gewohnheit und alle Farbthemen frei: Teste das Monatsabo 7 Tage gratis oder kauf einmal für immer.",
)

LOCALES = {"en-US": EN_US, "en-GB": EN_GB, "en-AU": EN_GB, "en-CA": EN_GB, "de-DE": DE}
