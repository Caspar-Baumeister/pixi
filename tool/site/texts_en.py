"""English guides for the New Year. Tokens in double square brackets are filled in by build.py."""

SOURCES = '''<h2 id="sources">Sources</h2>
<ul class="src">
<li>Oscarsson, Carlbring, Andersson, Rozental (2020): A large-scale experiment on New Year's resolutions. PLOS ONE 15(12). <a href="https://doi.org/10.1371/journal.pone.0234097" rel="noopener">doi.org/10.1371/journal.pone.0234097</a></li>
<li>Lally, van Jaarsveld, Potts, Wardle (2010): How are habits formed: Modelling habit formation in the real world. European Journal of Social Psychology 40(6). <a href="https://doi.org/10.1002/ejsp.674" rel="noopener">doi.org/10.1002/ejsp.674</a></li>
<li>Norcross, Mrykalo, Blagys (2002): Auld Lang Syne: success predictors, change processes, and self-reported outcomes of New Year's resolvers and nonresolvers. Journal of Clinical Psychology 58(4). <a href="https://pubmed.ncbi.nlm.nih.gov/11920693/" rel="noopener">PubMed 11920693</a></li>
<li>Norcross, Vangarelli (1988): The resolution solution: longitudinal examination of New Year's change attempts. Journal of Substance Abuse 1(2). <a href="https://pubmed.ncbi.nlm.nih.gov/2980864/" rel="noopener">PubMed 2980864</a></li>
</ul>'''


def ideas(rows):
    return '<ul class="ideas">' + ''.join(f'<li><b>{a}</b>{b}</li>' for a, b in rows) + '</ul>'


IDEAS = dict(
    path='guides/new-years-resolution-ideas/',
    title="60 New Year's Resolution Ideas for 2027 | Pixi",
    desc="60 New Year's resolution ideas for 2027, sorted by area of life and written so you can tick them off: small, concrete and easy to track day by day.",
    h1="New Year's resolution ideas for 2027: 60 you can actually tick off",
    crumb="New Year's resolution ideas",
    lead='Most lists of resolutions are wishes: get fit, be happier, save more. This one is written the other way round. Every idea is something you can do on an ordinary Tuesday and tick off afterwards.',
    toc=[('rule', 'One rule before you pick'), ('move', 'Health and movement'), ('mind', 'Mind and calm'), ('learn', 'Reading and learning'), ('money', 'Money'), ('home', 'Home and order'),
         ('people', 'People'), ('screens', 'Phone and screens'), ('quit', 'Things to stop'), ('choose', 'How to choose'), ('track', 'Make it visible')],
    body='''<h2 id="rule">One rule before you pick</h2>
<p>Write the resolution as something you do, not as something you avoid. In a Swedish study with 1,066 people, those who phrased their resolution as an approach goal were more often successful after a year than those who phrased it as an avoidance goal: 58.9 percent against 47.1 percent. <em>Eat fruit every afternoon</em> works better than <em>stop snacking</em>, even when both mean the same thing.</p>
<p>The second half of the rule: say how much and how often. <em>Read more</em> cannot be ticked off. <em>Read 10 pages</em> can.</p>
[[CALC]]
<h2 id="move">Health and movement</h2>
''' + ideas([('Walk 20 minutes', 'every day, best right after lunch'), ('Run three times a week', 'short is fine, the number of runs counts'), ('Work out twice a week', 'two fixed days, same time'),
             ('Stretch for 5 minutes', 'every morning before coffee'), ('Take the stairs', 'every time, up to the fourth floor'), ('Drink 8 glasses of water', 'one with every meal, the rest in between'),
             ('Eat a piece of fruit', 'every afternoon'), ('Cook at home', 'three evenings a week'), ('Go to bed by 11 pm', 'on the nights before work days'), ('Cycle to work', 'two days a week')]) + '''
<h2 id="mind">Mind and calm</h2>
''' + ideas([('Meditate 10 minutes', 'every day, same chair'), ('Write three lines', 'every evening, about the day'), ('Name one good thing', 'before you fall asleep'), ('Spend 15 minutes outside', 'in daylight, every morning'),
             ('Breathe before you answer', 'one slow breath before every hard reply'), ('One evening without plans', 'every week'), ('Talk to someone about how you are', 'once a month, properly'), ('Do nothing for 10 minutes', 'every day, no phone')]) + '''
<h2 id="learn">Reading and learning</h2>
''' + ideas([('Read 10 pages', 'every day, that is about 12 books a year'), ('Learn a language 15 minutes', 'five days a week'), ('Practise an instrument', '20 minutes, four days a week'), ('Finish one course', 'one lesson every Sunday'),
             ('Write 200 words', 'every weekday morning'), ('Listen to one long podcast', 'a week, instead of scrolling'), ('Learn one recipe', 'every month'), ('Read before bed', 'instead of a screen')]) + '''
<h2 id="money">Money</h2>
''' + ideas([('Put $20 aside', 'every week, on payday'), ('Check your account', 'every Sunday, five minutes'), ('Bring lunch from home', 'three days a week'), ('One no spend day', 'every week'),
             ('Cancel one subscription', 'every quarter'), ('Write down what you spend', 'every evening')]) + '''
<h2 id="home">Home and order</h2>
''' + ideas([('Tidy for 10 minutes', 'every evening, with a timer'), ('Make your bed', 'every morning'), ('Clear one drawer', 'every Saturday'), ('Empty the sink', 'before bed'),
             ('Do the laundry on one fixed day', 'every week'), ('Give away one thing', 'every week')]) + '''
<h2 id="people">People</h2>
''' + ideas([('Call a friend', 'once a week'), ('Eat together without phones', 'every dinner'), ('Write one message', 'to someone you have not heard from, every Sunday'), ('Plan one date night', 'every two weeks'),
             ('Visit your parents', 'once a month'), ('Say thank you', 'once a day, out loud'), ('Meet one new person', 'every month'), ('Play with your kids for 20 minutes', 'every day, no phone')]) + '''
<h2 id="screens">Phone and screens</h2>
''' + ideas([('Phone out of the bedroom', 'every night'), ('First 30 minutes without a screen', 'every morning'), ('One hour less screen time', 'every day, that is 365 hours a year'), ('No phone at the table', 'at every meal'),
             ('One screen free evening', 'every week'), ('Notifications off', 'for everything that is not a person')]) + '''
<h2 id="quit">Things to stop</h2>
<p>Some resolutions really are about stopping. They still work better with a count: every clean day is a day you can tick off.</p>
''' + ideas([('No cigarettes', 'one day at a time'), ('Alcohol free days', 'five a week'), ('Days without sweets', 'five a week'), ('No snooze button', 'on work days'),
             ('No shopping apps', 'after 9 pm'), ('No fast food', 'on weekdays'), ('No energy drinks', 'one day at a time'), ('No work email', 'after 7 pm')]) + '''
<div class="note"><p><strong>If it is more than a habit:</strong> for smoking, alcohol or anything else you cannot simply put down, a tracker is a tool and not a treatment. Your doctor or a quitline can help with a plan that fits you.</p></div>
<h2 id="choose">How to choose</h2>
<ol>
<li><strong>Pick at most four.</strong> Each one competes for the same attention. One you keep beats four you drop in February.</li>
<li><strong>Take the one that makes the others easier.</strong> For most people that is sleep or movement.</li>
<li><strong>Shrink it until it sounds almost too easy.</strong> Ten pages, not a book a week. You can always do more on a good day.</li>
<li><strong>Give it a place in the day.</strong> After coffee, before the shower, when you plug in your phone.</li>
</ol>
<p>The guide on <a href="{rel}guides/how-to-keep-new-years-resolutions/">how to keep your New Year's resolutions</a> goes through what the research says about each of these.</p>
<h2 id="track">Make it visible</h2>
<p>A resolution you can see is harder to forget. On paper, a page with one box per day does the job. The <a href="{rel}guides/habit-tracker-printable/">habit tracker printable</a> has a year grid and a year circle for 2027, and the <a href="{rel}guides/2027-calendar-printable/">2027 calendar</a> fits on one page.</p>
[[PHONE:cards|Your habits in Pixi: one tap to tick off, the last weeks as a grid under each habit.]]
[[CTA]]''',
    faqs=[("How many New Year's resolutions should I make?", '<p>Fewer than you think. One to four works for most people. Every resolution needs a moment in your day, and those moments are limited.</p>'),
          ("What are the most common New Year's resolutions?", '<p>In a Swedish study with 1,066 participants, the most popular resolutions were about physical health, weight loss and eating habits.</p>'),
          ('What is a good resolution if I always give up?', '<p>The smallest daily one you can think of, tied to something you already do. Two minutes of stretching after brushing your teeth is a better start than a gym plan.</p>'),
          ('Is it too late to start after 1 January?', '<p>No. A habit does not know what date it is. The <a href="{rel}new-year-resolution-calculator/">resolution calculator</a> counts from the day you start.</p>')],
    related=[("New Year's resolution calculator", 'new-year-resolution-calculator/', 'See your resolutions as numbers per day and per year.'),
             ("How to keep your New Year's resolutions", 'guides/how-to-keep-new-years-resolutions/', 'What four studies say, turned into seven steps.'),
             ('Habit tracker printable', 'guides/habit-tracker-printable/', 'A year grid and a year circle to print, free.')],
)

KEEP = dict(
    path='guides/how-to-keep-new-years-resolutions/',
    title="How to Keep Your New Year's Resolutions | Pixi",
    desc="How to keep your New Year's resolutions: what four studies found about who succeeds, why most resolutions fail by February and seven steps that follow.",
    h1="How to keep your New Year's resolutions: what the research says",
    crumb="Keep your New Year's resolutions",
    lead='Resolutions have a bad reputation, and the numbers are better than the reputation. People who make one are far more likely to change something than people who only mean to. What decides it is mostly how the resolution is built.',
    toc=[('numbers', 'The numbers'), ('fail', 'Why resolutions fail'), ('steps', 'Seven steps'), ('missed', 'When you miss a day'), ('check', 'Check in on day 66'), ('sources', 'Sources')],
    body='''<h2 id="numbers">The numbers</h2>
<ul class="stats">
<li><b>55%</b><span>of respondents in a Swedish study said after one year that they had kept their resolution.</span></li>
<li><b>46% to 4%</b><span>Success after six months: people who made a resolution against people who wanted to change but made none.</span></li>
<li><b>66 days</b><span>Average time until a new daily habit felt automatic. The range was 18 to 254 days.</span></li>
</ul>
<p>The first number comes from Oscarsson and colleagues, who followed 1,066 people for a year. The second is from John Norcross, who has studied resolutions since the 1980s: at six months, 46 percent of resolvers were continuously successful, compared with 4 percent of people who had the same wish but made no resolution. The third is from Phillippa Lally's study at University College London, where 96 volunteers repeated a new behaviour every day.</p>
<p>So a resolution is not a guarantee. It is roughly a coin flip. But without one, the odds in that study were one in twenty five.</p>
<h2 id="fail">Why resolutions fail</h2>
<p>In an older study by Norcross and Vangarelli with 200 people, 77 percent kept their resolution for one week and 19 percent for two years. Most of the drop happens early. That fits what habit research would predict: in the first weeks a new behaviour runs entirely on attention, and attention is the first thing a busy January uses up.</p>
<p>Three patterns come up again and again:</p>
<ul>
<li><strong>The resolution is a wish, not an action.</strong> <em>Get fit</em> gives you nothing to do today.</li>
<li><strong>It is phrased as a ban.</strong> <em>Stop eating sweets</em> leaves a gap and names nothing to fill it.</li>
<li><strong>One slip ends it.</strong> A missed day is read as proof that it did not work.</li>
</ul>
<h2 id="steps">Seven steps</h2>
<ol>
<li><strong>Phrase it as something you do.</strong> In the Swedish study, people with approach goals were successful more often than people with avoidance goals: 58.9 percent against 47.1 percent. Turn <em>less phone in bed</em> into <em>read ten pages in bed</em>.</li>
<li><strong>Say how much and how often.</strong> A resolution you can tick off has a number in it: 20 minutes, three times a week, by 11 pm.</li>
<li><strong>Make it small enough for a bad day.</strong> The version that counts is the one you still do when you are tired. You can always do more.</li>
<li><strong>Tie it to a fixed moment.</strong> In Lally's study, people repeated the behaviour in the same context every day, for example after breakfast. The context does the remembering for you.</li>
<li><strong>Keep the list short.</strong> One to four resolutions. Start with the one that makes the others easier.</li>
<li><strong>Make it visible.</strong> A box you fill in every day shows you two things a feeling cannot: how much you have already done, and that a gap is small next to it.</li>
<li><strong>Decide now what happens after a missed day.</strong> See the next section.</li>
</ol>
[[CALC]]
<h2 id="missed">When you miss a day</h2>
<p>This may be the most useful finding in Lally's data: missing one opportunity did not measurably affect how the habit formed. Automaticity picked up again right after. What did hurt was missing repeatedly.</p>
<p>That gives a simple rule: a missed day is fine, two in a row is the signal. If you notice two, do not start over. Make the habit smaller until it fits again, then keep counting from where you are.</p>
<div class="note"><p><strong>Tip:</strong> Leave the missed day empty in your tracker. An honest gap between two long rows looks like what it is, a small thing.</p></div>
<h2 id="check">Check in on day 66</h2>
<p>If you start on 1 January, day 66 is 7 March. It is an average, not a finish line: in the study some habits settled after 18 days, and for some people the model predicted more than 250. But it is a good date to look at your year so far and ask three questions:</p>
<ul>
<li>Does it still need a reminder, or does it happen by itself?</li>
<li>Is the size right, or would smaller or larger fit better now?</li>
<li>Is there room for one more?</li>
</ul>
<p>Mark the date now. The <a href="{rel}guides/2027-calendar-printable/">2027 calendar</a> has room for it, and the <a href="{rel}guides/habit-tracker-printable/">habit tracker printable</a> shows you the 66 boxes leading up to it.</p>
[[PHONE:habit|One habit over the year in Pixi: every day is one field in the circle, with the streak in the middle.]]
[[CTA]]
''' + SOURCES,
    faqs=[("How many people keep their New Year's resolutions?", '<p>It depends on when you ask. In one study 77 percent were still on track after a week and 19 percent after two years. In a newer Swedish study 55 percent of those who answered after one year called themselves successful.</p>'),
          ('How long does it take to form a habit?', '<p>In the best known study it took 66 days on average, with a range from 18 to 254 days. Simple habits like drinking a glass of water settled faster than exercise.</p>'),
          ('Is the 21 day rule true?', '<p>There is no good evidence for it. The figure goes back to a book from 1960 in which a plastic surgeon described how long his patients took to get used to a new face. It was never a study of habits.</p>'),
          ('What should I do when I break my resolution?', '<p>Carry on the next day. In the data, one missed day made no measurable difference. If it happens twice in a row, make the habit smaller, do not drop it.</p>')],
    related=[("New Year's resolution calculator", 'new-year-resolution-calculator/', 'See your resolutions as numbers per day and per year.'),
             ("New Year's resolution ideas for 2027", 'guides/new-years-resolution-ideas/', '60 ideas you can tick off, sorted by area of life.'),
             ('Habit tracker printable', 'guides/habit-tracker-printable/', 'A year grid and a year circle to print, free.')],
)

CALENDAR = dict(
    path='guides/2027-calendar-printable/',
    title='2027 Calendar Printable: Free One Page PDF | Pixi',
    desc='Free 2027 calendar printable on one page: PDF for A4 with week numbers and Monday start, and for US Letter with Sunday start. No sign up, ready to print.',
    h1='2027 calendar printable: the whole year on one page',
    crumb='2027 calendar printable',
    lead='A clean year calendar for 2027 as a free PDF. All twelve months on one page, weekends in grey, nothing else. There is a version for A4 and one for US Letter.',
    toc=[('download', 'Download'), ('facts', '2027 at a glance'), ('holidays', 'US federal holidays 2027'), ('use', 'Five ways to use it'), ('print', 'Printing tips'), ('more', 'More free templates')],
    body='''<div class="tplbox" id="download">[[SVG:calendar]]<div class="tpl-actions"><a class="btn" href="{rel}downloads/calendar-2027-letter.pdf" download>Download PDF (US Letter, Sunday start)</a><a class="btn btn-line" href="{rel}downloads/calendar-2027-a4.pdf" download>Download PDF (A4, Monday start)</a></div></div>
<p class="figcap">The A4 version starts the week on Monday and shows ISO week numbers. The US Letter version starts on Sunday.</p>
<p>The calendar is free for personal use, at home, at work or in class. If you share it online, please link to this page so people always get the current file.</p>
<h2 id="facts">2027 at a glance</h2>
<div class="tbl-wrap"><table class="tbl"><tbody>
<tr><td><strong>First day</strong></td><td>Friday, 1 January 2027</td></tr>
<tr><td><strong>Last day</strong></td><td>Friday, 31 December 2027</td></tr>
<tr><td><strong>Days</strong></td><td>365. 2027 is not a leap year, the next one is 2028.</td></tr>
<tr><td><strong>Week 1 (ISO)</strong></td><td>Starts on Monday, 4 January. The first three days of January still belong to week 53 of 2026.</td></tr>
<tr><td><strong>Easter Sunday</strong></td><td>28 March 2027</td></tr>
<tr><td><strong>Friday the 13th</strong></td><td>[[F13]]</td></tr>
</tbody></table></div>
<h2 id="holidays">US federal holidays 2027</h2>
<div class="tbl-wrap"><table class="tbl"><thead><tr><th>Holiday</th><th>Date</th></tr></thead><tbody>[[US_HOLIDAYS]]</tbody></table></div>
<p>When a holiday falls on a Saturday, federal offices observe it on the Friday before. When it falls on a Sunday, they observe it on the Monday after. The printable itself has no holidays marked, so it works in any country.</p>
<h2 id="use">Five ways to use it</h2>
<ol>
<li><strong>Mark your start dates.</strong> If you have a New Year's resolution, circle the first day and day 66. Starting on 1 January, that is 7 March. In one study a new habit took 66 days on average to feel automatic.</li>
<li><strong>Block the fixed points first.</strong> Vacations, birthdays, deadlines. What is left is the year you can actually plan with.</li>
<li><strong>Use one colour per thing.</strong> Travel in one colour, family in another. Four colours are plenty.</li>
<li><strong>Add four check ins.</strong> One day at the end of each quarter to look at what you set out to do.</li>
<li><strong>Hang it where you already look.</strong> Inside a cupboard door, next to the desk, on the fridge.</li>
</ol>
[[CALC]]
<h2 id="print">Printing tips</h2>
<ul>
<li>Pick the file that matches your paper: <strong>US Letter</strong> for the US and Canada, <strong>A4</strong> for most other countries.</li>
<li>Print at <strong>100 percent</strong> or <strong>actual size</strong>. <em>Fit to page</em> also works, the calendar just gets a little smaller.</li>
<li>For a wall calendar, print the A4 file on A3 at 141 percent. The file is a vector PDF and stays sharp.</li>
<li>For a planner, print two pages per sheet and trim.</li>
</ul>
<h2 id="more">More free templates</h2>
<p>If you want to track one thing every day of the year, the <a href="{rel}guides/habit-tracker-printable/">habit tracker printable</a> has 365 boxes for 2027, as a grid and as a year circle. For moods there is the undated <a href="{rel}guides/year-in-pixels-template/">Year in Pixels template</a>.</p>
[[CTA]]''',
    faqs=[('What day of the week does 2027 start on?', '<p>2027 starts on a Friday and also ends on a Friday.</p>'),
          ('Is 2027 a leap year?', '<p>No. 2027 has 365 days. The next leap year is 2028.</p>'),
          ('How many weeks does 2027 have?', '<p>52 weeks and one day. In the ISO week system 2027 has 52 calendar weeks, and week 1 starts on Monday, 4 January.</p>'),
          ('Can I use the calendar for work or school?', '<p>Yes. Print as many copies as you like. Please do not sell the file or upload it somewhere else, link to this page.</p>')],
    related=[('Habit tracker printable', 'guides/habit-tracker-printable/', '365 boxes for 2027, as a grid and as a year circle.'),
             ("New Year's resolution calculator", 'new-year-resolution-calculator/', 'See your resolutions as numbers per day and per year.'),
             ("New Year's resolution ideas for 2027", 'guides/new-years-resolution-ideas/', '60 ideas you can tick off, sorted by area of life.')],
)

TRACKER = dict(
    path='guides/habit-tracker-printable/',
    title='Habit Tracker Printable 2027: Free PDF | Pixi',
    desc='Free habit tracker printable for 2027: a 365 day grid and a year circle as PDF for A4 and US Letter. One habit per page, one box per day, ready to print.',
    h1='Habit tracker printable for 2027: 365 days on one page',
    crumb='Habit tracker printable',
    lead='Two free templates for tracking one habit through all of 2027: a grid with a column for every month, and a year circle with a field for every day. Print one, pick a pen, start on any day.',
    toc=[('download', 'The two templates'), ('which', 'Grid or circle?'), ('setup', 'Set it up in four steps'), ('missed', 'What to do with missed days'), ('print', 'Printing tips'), ('paper-or-app', 'Paper or app?')],
    body='''<div class="tpl-row" id="download">
<div class="tplbox"><p class="tpl-title">Year grid</p>[[SVG:tracker]]<div class="tpl-actions"><a class="btn" href="{rel}downloads/habit-tracker-2027-letter.pdf" download>PDF (US Letter)</a><a class="btn btn-line" href="{rel}downloads/habit-tracker-2027-a4.pdf" download>PDF (A4)</a></div></div>
<div class="tplbox"><p class="tpl-title">Year circle</p>[[SVG:circle]]<div class="tpl-actions"><a class="btn" href="{rel}downloads/year-circle-2027-letter.pdf" download>PDF (US Letter)</a><a class="btn btn-line" href="{rel}downloads/year-circle-2027-a4.pdf" download>PDF (A4)</a></div></div>
</div>
<p class="figcap">Both are dated for 2027. In the grid, weekends are lightly shaded and every box carries its weekday. In the circle, January is at the top and the year runs clockwise.</p>
<p>The templates are free for personal use, in your journal, your classroom or your group. If you share them online, please link to this page.</p>
<h2 id="which">Grid or circle?</h2>
<div class="tbl-wrap"><table class="tbl"><thead><tr><th></th><th>Year grid</th><th>Year circle</th></tr></thead><tbody>
<tr><td><strong>Best for</strong></td><td>Seeing weeks and weekdays, counting per month</td><td>Seeing the year as one picture on the wall</td></tr>
<tr><td><strong>Boxes</strong></td><td>Rectangles, about 13 by 5.5 mm</td><td>Small fields, about 5 mm, numbered by date</td></tr>
<tr><td><strong>Extras</strong></td><td>A total box under each month</td><td>A key with three slots, room for the habit in the middle</td></tr>
<tr><td><strong>Pen</strong></td><td>Anything, even a highlighter</td><td>Fine liner or coloured pencil</td></tr>
</tbody></table></div>
<p>If you cannot decide, take the grid for a habit you want to count, like workouts, and the circle for one you want to see grow, like reading every day.</p>
<h2 id="setup">Set it up in four steps</h2>
<ol>
<li><strong>One habit per page.</strong> Write it on the line in a way you can tick off: <em>Read 10 pages</em>, not <em>read more</em>. For a second habit, print a second page.</li>
<li><strong>Decide what counts.</strong> One colour for done is enough. If you like nuance, use the key on the circle: done, a little, day off.</li>
<li><strong>Pick the moment you fill it in.</strong> Right after the habit, or every evening at the same time. Keep the pen with the page.</li>
<li><strong>Hang it where the habit happens.</strong> Next to the running shoes, on the bookshelf, by the kettle.</li>
</ol>
[[CALC]]
<h2 id="missed">What to do with missed days</h2>
<p>Leave them empty. An empty box is honest, and one empty box next to twenty full ones puts the day in proportion. In a study at University College London, missing a single day made no measurable difference to how a habit formed. Missing several in a row did.</p>
<ul>
<li><strong>One empty box:</strong> carry on tomorrow.</li>
<li><strong>Two in a row:</strong> make the habit smaller, then carry on.</li>
<li><strong>Planned breaks:</strong> mark holidays or rest days in a second colour so they do not look like gaps.</li>
</ul>
<p>More on this in the guide on <a href="{rel}guides/how-to-keep-new-years-resolutions/">how to keep your resolutions</a>.</p>
<h2 id="print">Printing tips</h2>
<ul>
<li><strong>US Letter</strong> for the US and Canada, <strong>A4</strong> for most other countries.</li>
<li>Print at <strong>100 percent</strong>. The files are vector PDFs, so you can also print them larger, for example A4 on A3 at 141 percent.</li>
<li>If you use markers, take paper of about 120 g/m² (32 lb) so the colour does not show through.</li>
<li>No printer? Import the PDF into a notes app on a tablet and colour with the highlighter tool.</li>
</ul>
<h2 id="paper-or-app">Paper or app?</h2>
<p>Paper is hard to beat for one habit: it hangs there and looks at you. It gets harder with several habits, with habits on some weekdays only, and when you are not at home.</p>
<p>Pixi is the app version of the year circle. You tick off a habit with one tap, on the phone or straight from a widget, and every day becomes a field in the circle. It reminds you if you like, counts your streaks and handles weekly goals like <em>three runs a week</em>. Up to four habits are free.</p>
[[PHONE:habit|The year circle in Pixi: every day you tick off fills one field.]]
[[CTA]]''',
    faqs=[('Is the habit tracker printable really free?', '<p>Yes. No sign up and no email. Download the PDF and print it as often as you like for personal use.</p>'),
          ('Can I use the template for another year?', '<p>These two are dated for 2027, with the right weekdays. For an undated grid, use the <a href="{rel}guides/year-in-pixels-template/">Year in Pixels template</a>, it works for any year.</p>'),
          ('How many habits should I track at once?', '<p>Start with one to four. One page per habit keeps each picture readable.</p>'),
          ('What size are the boxes?', '<p>On A4 the grid boxes are about 13 by 5.5 millimetres. The fields in the year circle are about 5 millimetres, so use a fine pen.</p>')],
    related=[('2027 calendar printable', 'guides/2027-calendar-printable/', 'The whole year on one page, for A4 and US Letter.'),
             ("How to keep your New Year's resolutions", 'guides/how-to-keep-new-years-resolutions/', 'What four studies say, turned into seven steps.'),
             ("New Year's resolution calculator", 'new-year-resolution-calculator/', 'See your resolutions as numbers per day and per year.')],
)

ALL = [IDEAS, KEEP, CALENDAR, TRACKER]
