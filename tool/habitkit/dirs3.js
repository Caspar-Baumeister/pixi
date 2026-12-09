// Directions 11 to 15
const MONO = 'ui-monospace,"SF Mono",Menlo,monospace';

/* ---------- 11 Pixelscheibe ---------- */
(() => {
  const ink = '#1C1B19', off = '#E0D9C9', fut = '#EBE6D9';
  const LV = ['', '#6F7FA8', '#A9B8C9', '#EAD9A4', '#F3B36A', '#EE7A5A'];
  const hs = [[H.walk, '#E8A33D'], [H.read, '#5E8F7B'], [H.yoga, '#D9668A'], [H.sleep, '#6F7FA8']];
  const face = (l, s = 20) => `<svg class="ic" width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M8.800 9.200v.800M15.200 9.200v.800M8 ${15.2 - (l - 3) * .5}Q12 ${15.2 + (l - 3) * 1.7} 16 ${15.2 - (l - 3) * .5}"/></svg>`;
  const px = (d, size, x = {}) => C.pixelDisc(d, Object.assign({ size, off, fut }, x));
  const home = () => `${sb()}
  <div class="top row">${cat(36, 'margin:-8px -2px 0 -6px')}<b class="grow wm">pixi</b><span class="sq ctr">${I('chart', 19, 2.2)}</span><span class="sq ctr">${I('plus', 20, 2.6)}</span></div>
  <p class="date">TUE 08 DEC 2026 <b>DAY 342</b></p>
  <div class="list col"><div class="card mood row">${px(MOOD.d, 82, { lv: LV })}<div class="grow"><h3>Mood</h3><p>How was today?</p><div class="lv row">${[1, 2, 3, 4, 5].map(l => `<span class="ctr ${l === 4 ? 'sel' : ''}" style="background:${LV[l]}">${face(l, 19)}</span>`).join('')}</div></div></div>
  ${hs.map(([h, c]) => `<div class="card row" style="--c:${c}">${px(h.d, 76, { on: c })}<div class="grow"><h3>${h.name}</h3><p>${h.desc}</p><em>${h.st.cur} ${h.days ? 'IN A ROW' : 'DAYS'}</em></div><span class="tk ctr ${h.done ? 'on' : ''}">${I('check', 24, 3)}</span></div>`).join('')}</div>${hi}`;
  const bm = MOOD.mavg.slice(0, 11).indexOf(Math.max(...MOOD.mavg.slice(0, 11))), logged = MOOD.d.filter(v => v).length;
  const detail = () => `${sb()}
  <div class="top row"><span class="sq ctr" style="margin:0">${I('back', 20, 2.6)}</span><b class="grow" style="text-align:center;font-size:18px;font-weight:800">Mood</b><span class="sq ctr" style="margin:0">${I('share', 18, 2.2)}</span></div>
  <div class="ctr" style="margin-top:14px">${px(MOOD.d, 300, { lv: LV, g: 1.5 })}</div>
  <div class="lg row">${[1, 2, 3, 4, 5].map(l => `<span class="col"><i style="background:${LV[l]}"></i>${MOODW[l]}</span>`).join('')}</div>
  <div class="st row"><div class="bx"><em>AVERAGE</em><b>${MOOD.avg.toFixed(1)}</b><span>Okay to good</span></div><div class="bx"><em>BEST MONTH</em><b>${M3[bm]}</b><span>${MOOD.mavg[bm].toFixed(1)} on average</span></div><div class="bx"><em>LOGGED</em><b>${MOOD.st.cur}</b><span>days in a row</span></div></div>
  <div class="bx dist"><em>${logged} OF 342 DAYS</em><div class="row bar">${MOOD.dist.map((n, k) => `<i style="flex:${n};background:${LV[k + 1]}"></i>`).join('')}</div><div class="row nums">${MOOD.dist.map((n, k) => `<span style="flex:${Math.max(n, 22)}">${n}</span>`).join('')}</div></div>${hi}`;
  const check = () => `${sb()}
  <div class="top row"><span class="sq ctr" style="margin:0">${I('x', 19, 2.6)}</span><b class="grow date" style="text-align:center;padding:0">TUE 08 DEC</b><span style="width:42px"></span></div>
  <h1>How was today?</h1>
  <div class="tiles row">${[1, 2, 3, 4, 5].map(l => `<div class="col ${l === 4 ? 'sel' : ''}"><span class="ctr" style="background:${LV[l]}">${face(l, 30)}</span>${MOODW[l]}</div>`).join('')}</div>
  <p class="lab">WHAT SHAPED IT?</p>
  <div class="tags">${[['Sleep', 1], ['Work', 0], ['Friends', 1], ['Movement', 1], ['Family', 0], ['Weather', 0], ['Food', 0], ['Alone time', 0]].map(([t, s]) => `<span class="${s ? 'sel' : ''}">${t}</span>`).join('')}</div>
  <p class="lab">ONE LINE, IF YOU LIKE</p>
  <div class="note">Long walk at lunch, dinner with Jo. Early night planned.<i></i></div>
  <div class="btn ctr">Save today's pixel</div>${hi}`;
  DIRS.push({
    n: 11, name: 'Pixelscheibe', tag: 'Habits and mood in pixels',
    de: 'Die Brücke zum heutigen Pixi: das Jahr in Pixeln bleibt, aber zur Scheibe gepackt, und die Stimmung ist eine Gewohnheit unter anderen. Papier, Tusche und harte Kanten, die Katze sitzt klein im Logo.',
    circle: 'Pixelscheibe: 365 Kacheln, zeilenweise zum Kreis gepackt', home: 'HabitKit-Karten mit eckigem Haken, Stimmung als erste Karte', type: 'Manrope plus Mono', pos: 'Gewohnheiten und Stimmung',
    pal: ['#F2EEE4', '#1C1B19', '#6F7FA8', '#A9B8C9', '#EAD9A4', '#F3B36A', '#EE7A5A'], third: 'Mood check-in', s: [home, detail, check],
    css: `.d11{--bg:#F2EEE4;--ink:${ink};font-family:${SAN};
    .top{height:52px;padding:0 18px} .wm{font-size:26px;font-weight:800;letter-spacing:-.04em} .sq{width:42px;height:42px;border-radius:12px;border:1.800px solid ${ink};background:#FFFDF7;box-shadow:0 3px 0 ${ink};margin-left:10px}
    .date{font:600 11.5px ${MONO};letter-spacing:.08em;padding:8px 20px 12px;color:#7b7566} .date b{color:${ink};margin-left:8px}
    .list{gap:12px;padding:0 16px} .card{background:#FFFDF7;border:1.800px solid ${ink};border-radius:18px;box-shadow:0 3px 0 ${ink};height:102px;padding:0 14px 0 12px;gap:14px} .card.mood{height:122px}
    h3{font-size:17.5px;font-weight:800;letter-spacing:-.02em} .card p{font-size:13px;color:#7b7566;font-weight:500} .card em{font:600 11px ${MONO};font-style:normal;letter-spacing:.06em;display:inline-block;margin-top:7px;background:var(--c);border-radius:5px;padding:2px 6px}
    .lv{gap:7px;margin-top:9px} .lv span{width:36px;height:36px;border-radius:9px;color:${ink}} .lv .sel{border:2px solid ${ink};box-shadow:0 2.500px 0 ${ink};transform:translateY(-2px)} .lv span:not(.sel){opacity:.55}
    .tk{width:56px;height:56px;border-radius:14px;border:1.800px solid ${ink};background:#F2EEE4;color:#CFC8B8} .tk.on{background:var(--c);color:${ink};box-shadow:0 3px 0 ${ink}}
    .lg{justify-content:center;gap:14px;margin-top:16px} .lg span{align-items:center;gap:5px;font:600 10.5px ${MONO};width:50px} .lg i{width:26px;height:26px;border-radius:7px;border:1.500px solid ${ink}}
    .bx{background:#FFFDF7;border:1.800px solid ${ink};border-radius:16px;padding:11px 12px 12px} .bx em{font:600 10.5px ${MONO};font-style:normal;letter-spacing:.07em;color:#7b7566;display:block} .bx b{display:block;font-size:28px;font-weight:800;letter-spacing:-.03em;line-height:1.15} .bx span{font-size:12px;color:#7b7566;font-weight:600}
    .st{gap:10px;padding:18px 16px 0} .st .bx{flex:1} .dist{margin:10px 16px 0} .bar{height:22px;border-radius:7px;overflow:hidden;border:1.500px solid ${ink};margin-top:8px} .bar i{height:100%} .nums{margin-top:5px} .nums span{font:600 11px ${MONO};text-align:center;color:${ink}}
    h1{font-size:33px;font-weight:800;letter-spacing:-.035em;padding:18px 20px 0}
    .tiles{padding:20px 16px 0;justify-content:space-between} .tiles div{align-items:center;gap:8px;font:600 11px ${MONO};color:#7b7566} .tiles span{width:62px;height:62px;border-radius:16px;border:1.800px solid ${ink};color:${ink}} .tiles .sel{color:${ink}} .tiles .sel span{box-shadow:0 5px 0 ${ink};transform:translateY(-5px)} .tiles div:not(.sel) span{opacity:.6}
    .lab{font:600 11px ${MONO};letter-spacing:.08em;color:#7b7566;padding:26px 20px 10px}
    .tags{padding:0 16px;display:flex;flex-wrap:wrap;gap:8px} .tags span{border:1.800px solid ${ink};border-radius:12px;padding:9px 14px;font-size:14.5px;font-weight:700;background:#FFFDF7} .tags .sel{background:${ink};color:#F2EEE4}
    .note{margin:0 16px;background:#FFFDF7;border:1.800px solid ${ink};border-radius:16px;padding:14px 16px;height:92px;font-size:16px;font-weight:500;line-height:1.4} .note i{display:inline-block;width:2px;height:18px;background:${ink};vertical-align:-3px;margin-left:2px}
    .btn{position:absolute;left:16px;right:16px;bottom:36px;height:60px;border-radius:16px;background:${LV[4]};border:1.800px solid ${ink};box-shadow:0 4px 0 ${ink};font-size:17px;font-weight:800}}`
  });
})();

/* ---------- 12 Kranz ---------- */
(() => {
  const ink = '#2E3A2D', sage = '#6F8F6C', rose = '#C4807F', off = '#DADECB';
  const hs = [H.walk, H.read, H.yoga, H.meditate, H.journal];
  const wr = (h, size, x = {}) => C.wreath(h.st.weeks, h.st.per, Object.assign({ size, on: sage, off, lo: '#B4C4A9', fut: '#C5CCB6', stem: '#C5CCB6' }, x));
  const tabs = k => `<div class="tabs row">${['leaf', 'ring', 'book', 'user'].map((ic, j) => `<span class="ctr ${j === k ? 'on' : ''}">${I(ic, 23, 1.6)}</span>`).join('')}</div>`;
  const home = () => `${sb()}
  <div class="hd row"><h1 class="grow">December</h1><span class="wk">Week 50</span><span class="pl ctr">${I('plus', 20, 1.6)}</span></div>
  <p class="lead">Tuesday the 8th. ${['None', 'One', 'Two', 'Three', 'Four', 'All'][doneN(hs)]} of five kept so far.</p>
  <div class="list col">${hs.map(h => `<div class="card row">${ring(wr(h, 80, { l: 23, w: 6.2 }), `<span class="ico">${I(h.icon, 21, 1.6)}</span>`)}<div class="grow"><h3>${h.name}</h3><p>${h.desc}</p><em>${sTxt(h)}</em></div><span class="tk ctr ${h.done ? 'on' : ''}">${I('check', 19, 2.2)}</span></div>`).join('')}</div>
  ${tabs(0)}${hi}`;
  const h = H.walk, st = h.st;
  const detail = () => `${sb()}
  <div class="hd row" style="height:48px"><span class="pl ctr" style="margin:0">${I('back', 20, 1.8)}</span><span class="grow"></span><span class="pl ctr">${I('edit', 18, 1.6)}</span></div>
  <h1 style="padding:4px 24px 0;font-size:38px">${h.name}</h1><p class="lead">${h.desc}</p>
  <div class="ctr" style="margin-top:6px">${ring(wr(h, 316, { r: 74, l: 22, w: 5.8 }), `<b class="big">${st.cur}</b><span class="cap">days in a row</span>`)}</div>
  <p class="leg">One leaf for every week. The fuller the week, the darker the leaf.</p>
  <div class="st3 row"><div><b>${st.total}</b><span>days kept</span></div><div><b>${st.best}</b><span>longest streak</span></div><div><b>${st.rate}%</b><span>of the year</span></div></div>
  <div class="lk row">${I('cal', 20, 1.6)}<b class="grow">Edit past days</b>${I('fwd', 16, 2)}</div>
  <div class="lk row">${I('bell', 20, 1.6)}<b class="grow">Reminder</b><span>07:15, every day</span></div>${hi}`;
  const all = combine(hs), bestS = hs.slice().sort((a, b) => b.st.best - a.st.best)[0], bmAll = all.mrate.slice(0, 11).indexOf(Math.max(...all.mrate.slice(0, 11)));
  const review = () => `${sb()}
  <div class="hd row" style="height:48px"><span class="pl ctr" style="margin:0">${I('x', 19, 1.8)}</span><span class="grow kick">Year in review</span><span class="pl ctr">${I('share', 18, 1.6)}</span></div>
  <h1 class="rv">A good year for small things.</h1>
  <div class="ws row">${hs.map(h => `<div class="col">${ring(wr(h, 62, { l: 25, w: 7 }), `<span class="ico">${I(h.icon, 17, 1.7)}</span>`)}<b>${h.st.rate}%</b></div>`).join('')}</div>
  <div class="facts"><div class="row"><b>${nf(all.total)}</b><span>times you showed up for yourself</span></div><div class="row"><b>${bestS.st.best}</b><span>days in a row, your longest streak, with ${bestS.name}</span></div><div class="row"><b>${M3[bmAll]}</b><span>was your fullest month, ${Math.round(all.mrate[bmAll] * 100)}% kept</span></div></div>
  <p class="quote">You came back after every gap. That is the habit.</p>
  <div class="btn ctr">Save as a keepsake</div>${hi}`;
  DIRS.push({
    n: 12, name: 'Kranz', tag: 'A wreath for your year',
    de: 'Das Jahr als Kranz aus 53 Blättern, eines pro Woche, je voller die Woche, desto dunkler das Blatt. Botanisch, leise und kursiv gesetzt, mit einem Jahresrückblick, den man aufheben möchte.',
    circle: 'Kranz aus 53 Wochenblättern', home: 'Listenzeilen als weiche Karten mit Minikranz', type: 'Fraunces kursiv', pos: 'Dein Jahr sehen, Rückblick',
    pal: ['#F2EFE5', '#6F8F6C', '#B4C4A9', '#C4807F', '#2E3A2D'], third: 'Year in review', s: [home, detail, review],
    css: `.d12{--bg:#F2EFE5;--ink:${ink};font-family:${SAN};
    .hd{padding:0 20px 0 24px;height:62px} h1{font:italic 400 42px ${SER};letter-spacing:-.02em;color:#4C6B4A;font-variation-settings:"SOFT" 100,"opsz" 144;line-height:1.05} .wk{font-size:11.5px;font-weight:700;letter-spacing:.13em;text-transform:uppercase;color:#8B937F;margin-right:12px}
    .pl{width:40px;height:40px;border-radius:20px;background:#FBF9F2;color:#4C6B4A;margin-left:8px} .lead{padding:2px 24px 0;font:italic 400 16px ${SER};color:#7C856F}
    .list{gap:9px;padding:16px 16px 0} .card{background:#FBF9F2;border-radius:28px;height:102px;padding:0 16px 0 11px;gap:13px} .ico{color:#4C6B4A}
    h3{font:500 20.5px ${SER};letter-spacing:-.01em} .card p{font-size:13px;color:#8B937F} .card em{font:italic 400 13.5px ${SER};color:${rose};display:block;margin-top:4px}
    .tk{width:42px;height:42px;border-radius:21px;border:1.500px solid #DDB6B1;color:#E6CCC6} .tk.on{background:${rose};border-color:${rose};color:#FBF9F2}
    .tabs{position:absolute;left:0;right:0;bottom:22px;height:56px;padding:0 54px;justify-content:space-between} .tabs span{width:46px;height:46px;border-radius:23px;color:#A9AF9B} .tabs .on{color:#4C6B4A;background:#E4E6D6}
    .big{font:400 60px ${SER};letter-spacing:-.03em;line-height:1;color:#4C6B4A} .cap{font:italic 400 15px ${SER};color:#7C856F}
    .leg{text-align:center;font:italic 400 14px ${SER};color:#8B937F;padding:0 60px;line-height:1.35}
    .st3{margin:16px 16px 0;background:#FBF9F2;border-radius:28px;padding:16px 0} .st3 div{flex:1;text-align:center} .st3 div+div{border-left:1px solid #E6E3D4} .st3 b{display:block;font:400 28px ${SER};letter-spacing:-.02em} .st3 span{font-size:12px;color:#8B937F;font-weight:600}
    .lk{margin:9px 16px 0;background:#FBF9F2;border-radius:28px;height:56px;padding:0 20px;gap:12px;color:#4C6B4A;font-size:15px} .lk b{color:${ink};font-weight:600} .lk span{font-size:14px;color:#8B937F;font-weight:500}
    .kick{text-align:center;font-size:11.5px;font-weight:700;letter-spacing:.14em;text-transform:uppercase;color:#8B937F} .rv{padding:14px 28px 0;font-size:40px}
    .ws{padding:22px 20px 0;justify-content:space-between} .ws div{align-items:center;gap:6px} .ws b{font:500 15px ${SER}}
    .facts{margin:20px 24px 0;border-top:1px solid #D9D8C6} .facts .row{border-bottom:1px solid #D9D8C6;padding:12px 0;gap:16px} .facts b{font:400 34px ${SER};letter-spacing:-.02em;color:#4C6B4A;width:104px;flex:none} .facts span{font-size:14px;color:#5d6652;line-height:1.35}
    .quote{font:italic 400 19px ${SER};text-align:center;padding:20px 44px 0;color:${rose};line-height:1.3}
    .btn{position:absolute;left:24px;right:24px;bottom:36px;height:56px;border-radius:28px;background:#4C6B4A;color:#F2EFE5;font-size:16px;font-weight:700}}`
  });
})();

/* ---------- 13 Serienbogen ---------- */
(() => {
  const ink = '#2A1A14', tom = '#E4472B', tn = '#FBDACE', soft = '#F2A692';
  const hs = [H.water, H.walk, H.stretch, H.read, H.yoga, H.sleep];
  const top = hs[0];
  const share = d => { let c = 0, p = 0; hs.forEach(h => { if (d < (h.start || 0) || (h.days && !h.days.includes(wdOf(d)))) return; p++; c += h.d[d]; }); return [c, p]; };
  const home = () => `${sb()}
  <div class="top row"><b class="grow dt">Tue 8 Dec</b><span class="ib ctr">${I('chart', 20, 2.2)}</span><span class="ib ctr on">${I('plus', 21, 2.6)}</span></div>
  <div class="hero row"><span class="fl ctr">${I('flame', 34, 2)}</span><div class="grow"><b>${top.st.cur} days</b><span>Longest live streak: ${top.name}</span></div></div>
  <div class="ws row">${week.map(x => { const [c, p] = x.fut ? [0, 1] : share(x.d); return `<div class="col ${x.today ? 'tod' : x.fut ? 'fut' : c === p ? 'full' : ''}"><em>${x.w[0]}</em><b>${x.fut ? x.dom : c + '/' + p}</b></div>`; }).join('')}</div>
  <div class="list col">${hs.map(h => `<div class="r row ${h.done ? 'on' : ''}"><span class="ck ctr">${I('check', 17, 3.2)}</span><b class="grow">${h.name}</b><span class="sk row">${I('flame', 14, 2.4)}${h.st.cur}</span></div>`).join('')}</div>${hi}`;
  const h = H.walk, st = h.st, runs = st.runs.slice().sort((a, b) => b[2] - a[2]).slice(0, 3);
  const detail = () => `${sb()}
  <div class="top row"><span class="ib ctr" style="margin:0">${I('back', 21, 2.6)}</span><b class="grow" style="text-align:center;font-size:18px;font-weight:800">${h.name}</b><span class="ib ctr" style="margin:0">${I('edit', 19, 2.2)}</span></div>
  <div class="ctr" style="margin-top:8px">${ring(C.streakArcs(h.d, { size: 310, on: soft, hi: tom, off: '#F6E2D8', r: 84, w3: 12, w2: 6.5, w1: 3.4, labels: { r: 67, color: '#B79A8E', size: 5.6, weight: 700 } }), `<span style="color:${tom}">${I('flame', 26, 2.2)}</span><b class="big">${st.cur}</b><span class="cap">days and counting</span>`)}</div>
  <p class="sec">Top streaks</p>
  <div class="runs">${runs.map(([s, e, n], k) => `<div class="row"><i>${k + 1}</i><div class="grow"><b>${n} days</b><span>${dateStr(s)} to ${e >= TODAY ? 'today' : dateStr(e)}</span></div><u style="width:${Math.round(n / runs[0][2] * 104)}px;${e >= TODAY ? `background:${tom}` : ''}"></u></div>`).join('')}</div>
  <div class="st3 row"><div><b>${st.total}</b><span>days done</span></div><div><b>${st.runs.length}</b><span>streaks started</span></div><div><b>${st.rate}%</b><span>of days</span></div></div>
  <div class="btn ctr" style="gap:8px">${I('check', 21, 3)}Done today</div>${hi}`;
  const rem = () => `${sb()}
  <div class="top row"><span class="ib ctr" style="margin:0">${I('x', 20, 2.6)}</span><div class="grow" style="text-align:center"><b style="font-size:18px;font-weight:800">Reminder</b></div><span style="width:42px"></span></div>
  <p class="for">for <b>${h.name}</b></p>
  <div class="wheel"><div class="row f2"><span>06</span><span>05</span></div><div class="row f1"><span>06</span><span>10</span></div><div class="row sel"><span>07</span><i>:</i><span>15</span></div><div class="row f1"><span>08</span><span>20</span></div><div class="row f2"><span>09</span><span>25</span></div></div>
  <div class="days row">${['M', 'T', 'W', 'T', 'F', 'S', 'S'].map((d, k) => `<span class="ctr ${k < 5 ? 'on' : ''}">${d}</span>`).join('')}</div>
  <div class="opt row"><div class="grow"><b>Save my streak</b><span>A second nudge at 20:00, only if today is still open</span></div><i class="tg"></i></div>
  <div class="pv"><div class="row"><span class="ai ctr">${I('flame', 14, 2.6)}</span><em class="grow">Pixi</em><em>07:15</em></div><b>${h.name}, day ${st.cur + 1}</b><p>Shoes on. ${st.cur} days in a row so far.</p></div>
  <div class="btn ctr">Set reminder</div>${hi}`;
  DIRS.push({
    n: 13, name: 'Serienbogen', tag: 'Build streaks you can see',
    de: 'Alles dreht sich um die Serie. Jede Folge erledigter Tage wird ein Bogen, lange Serien werden dick, die laufende leuchtet tomatenrot. Home ist eine schnelle Checkliste aus Pillen mit Flammenzähler.',
    circle: 'Serienbögen: jede Serie ein Bogen, Dicke nach Länge', home: 'Checkliste aus Pillenzeilen mit Wochenleiste', type: 'System Sans, sehr fett', pos: 'Habit Tracker, Serien zuerst',
    pal: ['#FFF7F1', '#E4472B', '#F2A692', '#FBDACE', '#2A1A14'], third: 'Reminder', s: [home, detail, rem],
    css: `.d13{--bg:#FFF7F1;--ink:${ink};font-family:${SYS};
    .top{height:52px;padding:0 16px} .dt{font-size:22px;font-weight:800;letter-spacing:-.02em;padding-left:4px} .ib{width:42px;height:42px;border-radius:21px;background:#fff;margin-left:8px} .ib.on{background:${ink};color:#fff}
    .hero{margin:8px 16px 0;background:${tom};border-radius:34px;height:104px;padding:0 20px;gap:16px;color:#fff} .fl{width:64px;height:64px;border-radius:32px;background:rgba(255,255,255,.2)} .hero b{display:block;font-size:36px;font-weight:800;letter-spacing:-.03em;line-height:1.05} .hero span{font-size:14px;font-weight:600;opacity:.9}
    .ws{padding:12px 16px 4px;gap:6px} .ws div{flex:1;height:60px;border-radius:22px;background:#fff;align-items:center;justify-content:center;gap:2px} .ws em{font-style:normal;font-size:11px;font-weight:700;color:#B79A8E} .ws b{font-size:14.5px;font-weight:800}
    .ws .full{background:${tn};color:${tom}} .ws .full em{color:${tom}} .ws .tod{box-shadow:inset 0 0 0 2.500px ${tom}} .ws .fut{background:none;box-shadow:inset 0 0 0 1.500px #F0DDD3;color:#CDB4A9}
    .list{gap:8px;padding:10px 16px 0} .r{height:60px;border-radius:30px;background:#fff;padding:0 10px 0 12px;gap:13px;font-size:16.5px} .r b{font-weight:700;letter-spacing:-.01em}
    .ck{width:34px;height:34px;border-radius:17px;border:2.500px solid #EFCFC3;color:transparent} .r.on{background:${tn}} .on .ck{background:${tom};border-color:${tom};color:#fff}
    .sk{height:36px;border-radius:18px;padding:0 12px;gap:4px;background:#FFF1EA;color:${tom};font-size:14.500px;font-weight:800} .on .sk{background:#fff}
    .big{font-size:64px;font-weight:800;letter-spacing:-.04em;line-height:1} .cap{font-size:13.5px;font-weight:700;color:#B79A8E}
    .sec{padding:10px 22px 8px;font-size:13px;font-weight:800;letter-spacing:.05em;text-transform:uppercase;color:#B79A8E}
    .runs{margin:0 16px;background:#fff;border-radius:30px;padding:6px 18px} .runs .row{height:56px;gap:14px} .runs .row+.row{border-top:1px solid #F6E6DD} .runs i{font-style:normal;width:26px;height:26px;border-radius:13px;background:#FFF1EA;color:${tom};font-size:13px;font-weight:800;display:grid;place-items:center} .runs b{display:block;font-size:16.500px;font-weight:800} .runs span{font-size:13px;color:#9E8479;font-weight:500} .runs u{height:10px;border-radius:5px;background:${soft}}
    .st3{margin:10px 16px 0;gap:8px} .st3 div{flex:1;background:#fff;border-radius:26px;padding:12px 0;text-align:center} .st3 b{display:block;font-size:24px;font-weight:800;letter-spacing:-.02em} .st3 span{font-size:12px;color:#9E8479;font-weight:600}
    .for{text-align:center;font-size:15px;color:#9E8479;margin-top:-4px} .for b{color:${ink}}
    .wheel{margin:18px 16px 0;background:#fff;border-radius:34px;padding:10px 0;position:relative} .wheel .row{justify-content:center;gap:54px;height:42px;font-size:24px;font-weight:600;color:#E3CFC6} .wheel .f1{color:#C9AFA4} .wheel .sel{height:56px;font-size:40px;font-weight:800;color:${ink};gap:10px;background:#FFF1EA;margin:2px 14px;border-radius:22px;letter-spacing:-.02em} .wheel i{font-style:normal;color:${tom}}
    .days{padding:14px 16px 0;justify-content:space-between} .days span{width:44px;height:44px;border-radius:22px;background:#fff;font-size:15px;font-weight:800;color:#CDB4A9} .days .on{background:${tom};color:#fff}
    .opt{margin:14px 16px 0;background:#fff;border-radius:30px;padding:14px 16px 14px 20px;gap:14px} .opt b{display:block;font-size:16px;font-weight:800} .opt span{font-size:13px;color:#9E8479;line-height:1.3;display:block;margin-top:2px}
    .tg{width:52px;height:31px;border-radius:16px;background:${tom};position:relative;flex:none} .tg::after{content:"";position:absolute;right:3px;top:3px;width:25px;height:25px;border-radius:50%;background:#fff}
    .pv{margin:14px 16px 0;border:1.500px dashed #EBCFC3;border-radius:26px;padding:13px 16px 14px} .pv .row{gap:8px;font-size:12.5px;color:#9E8479} .pv em{font-style:normal;font-weight:600} .ai{width:22px;height:22px;border-radius:7px;background:${tom};color:#fff} .pv b{display:block;font-size:15px;font-weight:800;margin-top:6px} .pv p{font-size:14.5px}
    .btn{position:absolute;left:16px;right:16px;bottom:34px;height:60px;border-radius:30px;background:${tom};color:#fff;font-size:17.5px;font-weight:800}}`
  });
})();

/* ---------- 14 Zwölftel ---------- */
(() => {
  const ink = '#1F3044', mut = '#7F8FA1', line = '#E0E7EE';
  const hs = [[H.walk, '#F2955E'], [H.read, '#6FA3CC'], [H.yoga, '#3B6690'], [H.water, '#6FA3CC'], [H.journal, '#E57A6B'], [H.meditate, '#F2955E']];
  const ma = (h, c, size, x = {}) => C.monthArcs(h.st.mrate, Object.assign({ size, on: c, off: tint(c, .2), fut: '#E9EEF3', r: 82, sw: 12.5 }, x));
  const n = doneN(hs.map(x => x[0]));
  const home = () => `${sb()}
  <div class="top row"><h1 class="grow">Habits</h1><span class="seg row"><i class="ctr on">${I('grid', 18, 2)}</i><i class="ctr">${I('list', 18, 2)}</i></span><span class="pl ctr">${I('plus', 20, 2.4)}</span></div>
  <div class="pr"><div class="row"><span class="grow">Tuesday, 8 December</span><b>${n} of 6 done</b></div><i><u style="width:${n / 6 * 100}%"></u></i></div>
  <div class="grid">${hs.map(([h, c]) => `<div class="card col" style="--c:${c};--t:${tint(c, .16)}"><div class="row hd"><span class="ic1">${I(h.icon, 17, 2)}</span><b class="grow">${h.name}</b></div>
    <div class="ctr grow">${ring(ma(h, c, 98), `<b class="pc">${h.st.rate}<small>%</small></b>`)}</div><div class="tb ctr ${h.done ? 'on' : ''}">${I('check', 15, 3)}${h.done ? 'Done' : 'Tick today'}</div></div>`).join('')}</div>${hi}`;
  const [h, c] = hs[0], st = h.st;
  const detail = () => `${sb()}
  <div class="top row"><span class="bk ctr">${I('back', 20, 2.4)}</span><b class="grow nt">${h.name}</b><span class="bk ctr">${I('edit', 18, 2)}</span></div>
  <div class="ctr" style="margin-top:10px">${ring(ma(h, c, 290, { r: 84, sw: 13, labels: { r: 66, eq: 1, color: mut, size: 6, weight: 700 } }), `<b class="big">${st.rate}<small>%</small></b><span class="cap">of all days done</span>`)}</div>
  <div class="st3 row"><div><span>Streak</span><b>${st.cur}</b></div><div><span>Best</span><b>${st.best}</b></div><div><span>Total</span><b>${st.total}</b></div></div>
  <p class="sec">Month by month</p>
  <div class="mg">${st.months.map((v, m) => `<div class="${m === 11 ? 'cur' : ''}"><em>${M3[m]}</em><b>${v}<small>/${st.mposs[m]}</small></b><i><u style="width:${Math.round(st.mrate[m] * 100)}%;background:${c}"></u></i></div>`).join('')}</div>${hi}`;
  const rows = hs.map(([x, cc]) => ({ x, cc, a: x.st.months[10], p: x.st.mposs[10], d: Math.round((x.st.mrate[10] - x.st.mrate[9]) * 100) }));
  const tot = rows.reduce((a, r) => a + r.a, 0), pos = rows.reduce((a, r) => a + r.p, 0), imp = rows.slice().sort((a, b) => b.d - a.d)[0];
  const month = () => `${sb()}
  <div class="top row"><span class="bk ctr">${I('back', 20, 2.4)}</span><b class="grow nt">Monthly review</b><span class="bk ctr">${I('share', 18, 2)}</span></div>
  <div class="mh row">${ring(C.monthArcs(new Array(12).fill(0).map((_, m) => m === 10 ? 1 : 0), { size: 92, on: '#3B6690', off: '#DCE5EE', fut: '#DCE5EE', r: 80, sw: 15, today: 364 }), `<b class="pc" style="font-size:15px">Nov</b>`)}<div class="grow"><h1>November</h1><p>${tot} of ${pos} check-ins, ${Math.round(tot / pos * 100)}%</p></div></div>
  <div class="tbl">${rows.map(r => `<div class="row"><b>${r.x.name}</b><i><u style="width:${Math.round(r.a / r.p * 100)}%;background:${r.cc}"></u></i><span>${r.a}/${r.p}</span><em class="${r.d > 0 ? 'up' : r.d < 0 ? 'dn' : ''}">${r.d > 0 ? '↑ ' + r.d : r.d < 0 ? '↓ ' + (-r.d) : '0'}</em></div>`).join('')}</div>
  <p class="fn">Last column: change against October, in points.</p>
  <div class="two row"><div><span>Most improved</span><b>${imp.x.name}</b><em>up ${imp.d} points</em></div><div><span>Perfect days</span><b>${(() => { let k = 0; for (let i = MS[10]; i < MS[11]; i++) { if (hs.every(([x]) => (x.days && !x.days.includes(wdOf(i))) || x.d[i])) k++; } return k; })()}</b><em>all habits done</em></div></div>
  <div class="btn ctr">Plan December</div>${hi}`;
  DIRS.push({
    n: 14, name: 'Zwölftel', tag: 'Habit tracker, month by month',
    de: 'Zwölf dicke Monatsbögen, jeder so weit gefüllt wie der Monat gelungen ist. Das liest sich in einer Sekunde, auch ganz klein, und passt zu einem aufgeräumten Raster mit Prozentzahl in der Mitte.',
    circle: 'Zwölf Monatsbögen, Füllung nach Monatsquote', home: 'Zweispaltiges Raster mit Prozentring und Haken-Leiste', type: 'Manrope, klar', pos: 'Habit Tracker, übersichtlich',
    pal: ['#F3F6F9', '#F2955E', '#6FA3CC', '#3B6690', '#E57A6B', '#1F3044'], third: 'Monthly review', s: [home, detail, month],
    css: `.d14{--bg:#F3F6F9;--ink:${ink};font-family:${SAN};
    .top{height:52px;padding:0 16px;gap:10px} h1{font-size:29px;font-weight:800;letter-spacing:-.03em;padding-left:4px} .nt{text-align:center;font-size:17px;font-weight:700}
    .seg{background:#E4EAF0;border-radius:10px;padding:3px} .seg i{width:36px;height:32px;border-radius:8px;color:${mut}} .seg .on{background:#fff;color:${ink}} .pl{width:40px;height:38px;border-radius:10px;background:${ink};color:#fff} .bk{width:40px;height:38px;border-radius:10px;background:#fff;border:1px solid ${line}}
    .pr{padding:6px 20px 14px;font-size:13.5px;color:${mut};font-weight:500} .pr b{color:${ink};font-weight:700} .pr i{display:block;height:5px;border-radius:3px;background:#DFE6ED;margin-top:9px} .pr u{display:block;height:5px;border-radius:3px;background:${ink}}
    .grid{display:grid;grid-template-columns:1fr 1fr;gap:10px;padding:0 16px} .card{background:#fff;border:1px solid ${line};border-radius:16px;height:188px;padding:12px}
    .hd{gap:7px;font-size:14.5px} .hd b{font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis} .ic1{color:var(--c)} .pc{font-size:21px;font-weight:800;letter-spacing:-.03em} .pc small{font-size:12px;color:${mut}}
    .tb{height:34px;border-radius:9px;background:var(--t);color:var(--c);font-size:13.5px;font-weight:700;gap:6px;filter:saturate(1.2)} .tb.on{background:var(--c);color:#fff}
    .big{font-size:60px;font-weight:800;letter-spacing:-.04em;line-height:1} .big small{font-size:26px;color:${mut}} .cap{font-size:13px;color:${mut};font-weight:600;margin-top:2px}
    .st3{margin:14px 16px 0;background:#fff;border:1px solid ${line};border-radius:16px} .st3 div{flex:1;padding:11px 16px} .st3 div+div{border-left:1px solid ${line}} .st3 span{font-size:12px;color:${mut};font-weight:600} .st3 b{display:block;font-size:24px;font-weight:800;letter-spacing:-.02em}
    .sec{padding:18px 20px 8px;font-size:12px;font-weight:700;letter-spacing:.08em;text-transform:uppercase;color:${mut}}
    .mg{display:grid;grid-template-columns:repeat(4,1fr);gap:8px;padding:0 16px} .mg div{background:#fff;border:1px solid ${line};border-radius:12px;padding:8px 10px 10px} .mg em{font-style:normal;font-size:11.5px;font-weight:700;color:${mut}} .mg b{display:block;font-size:17px;font-weight:800;letter-spacing:-.02em} .mg small{font-size:11px;color:${mut};font-weight:600} .mg i{display:block;height:4px;border-radius:2px;background:#E4EAF0;margin-top:5px} .mg u{display:block;height:4px;border-radius:2px} .mg .cur{border-color:${ink}}
    .mh{padding:12px 20px 0;gap:16px} .mh h1{padding:0;font-size:32px} .mh p{font-size:14px;color:${mut};font-weight:500}
    .tbl{margin:16px 16px 0;background:#fff;border:1px solid ${line};border-radius:16px;padding:4px 14px} .tbl .row{height:44px;gap:10px;font-size:14px} .tbl .row+.row{border-top:1px solid #EDF1F5} .tbl b{width:104px;font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis} .tbl i{flex:1;height:7px;border-radius:4px;background:#E9EEF3} .tbl u{display:block;height:7px;border-radius:4px} .tbl span{width:40px;text-align:right;font-weight:700;font-size:13px} .tbl em{font-style:normal;width:56px;text-align:right;font-size:12.5px;font-weight:700;color:${mut}} .tbl .up{color:#2F8F6B} .tbl .dn{color:#C45A4C}
    .fn{padding:8px 20px 0;font-size:12px;color:${mut}}
    .two{gap:10px;padding:14px 16px 0} .two div{flex:1;background:#fff;border:1px solid ${line};border-radius:16px;padding:12px 14px} .two span{font-size:12px;font-weight:600;color:${mut}} .two b{display:block;font-size:19px;font-weight:800;letter-spacing:-.02em;margin:1px 0} .two em{font-style:normal;font-size:12.5px;font-weight:600;color:#2F8F6B}
    .btn{position:absolute;left:16px;right:16px;bottom:34px;height:54px;border-radius:14px;background:${ink};color:#fff;font-size:16px;font-weight:700}}`
  });
})();

/* ---------- 15 Rose ---------- */
(() => {
  const ink = '#2B1A1D', wine = '#7A2B3A', line = '#DCCFBD', off = '#EDE2D2';
  const hs = [[H.walk, '#7A2B3A'], [H.read, '#C6953C'], [H.yoga, '#D6A19B'], [H.meditate, '#8B8F68'], [H.sleep, '#B8613F']];
  const list = hs.map(([h, c]) => ({ mrate: h.st.mrate, per: 1, on: c }));
  const one = (h, c, size, x = {}) => C.rose([{ mrate: h.st.mrate, per: 1, on: c }], Object.assign({ size, off, fut: '#F1E8DB', r0: 10 }, x));
  const home = () => `${sb()}
  <div class="mast row"><b class="grow">Pixi</b><span>No. 342</span><span class="pl">${I('plus', 19, 1.5)}</span></div>
  <h1>The year<br><i>so far</i></h1>
  <div class="ctr rz">${C.rose(list, { size: 300, off, fut: '#F1E8DB', r0: 13 })}</div>
  <div class="lgd row">${hs.map(([h, c], k) => `<span class="row"><i style="background:${c}"></i>${['Walk', 'Read', 'Yoga', 'Meditate', 'Sleep'][k]}</span>`).join('')}</div>
  <div class="rule row"><b class="grow">Today</b><span>${doneN(hs.map(x => x[0]))} of 5 kept</span></div>
  <div class="strip row">${hs.map(([h, c]) => `<div class="cd col" style="--c:${c}"><div class="row">${one(h, c, 62)}<span class="grow"></span><span class="tk ctr ${h.done ? 'on' : ''}">${I('check', 15, 2.4)}</span></div><h3>${h.name}</h3><p>${sTxt(h)}</p></div>`).join('')}</div>${hi}`;
  const [h, c] = hs[0], st = h.st, lo = st.mrate.slice(0, 11).indexOf(Math.min(...st.mrate.slice(0, 11)));
  const detail = () => `${sb()}
  <div class="mast row"><span class="row grow" style="gap:4px;margin-left:-5px">${I('back', 17, 1.6)}The year</span><span>Habit 1 of 5</span></div>
  <h1 style="font-size:40px">${h.name}</h1><p class="dek">${h.desc}</p>
  <div class="ctr" style="margin-top:8px">${one(h, c, 312, { r1: 86, labels: { r: 94, eq: 1, color: '#A08C7A', size: 5.8, weight: 600, font: 'Manrope' } })}</div>
  <div class="cols row"><div><b class="huge">${st.total}</b><span>days out of 342</span></div><p>${MN[st.bestMonth]} was your fullest month, ${MN[lo]} the thinnest. You are on day ${st.cur} of a new run.</p></div>
  <div class="tb3 row"><div><b>${st.cur}</b><span>Current streak</span></div><div><b>${st.best}</b><span>Longest</span></div><div><b>${st.rate}%</b><span>Kept</span></div></div>
  <div class="mast row" style="border:0;margin-top:10px"><span class="row grow" style="gap:8px">${I('cal', 17, 1.6)}Edit past days</span>${I('fwd', 15, 1.8)}</div>${hi}`;
  const print = () => `<div class="wallp">${sb()}
  <div class="mast row" style="border:0"><span class="row grow" style="gap:4px;margin-left:-5px">${I('back', 17, 1.6)}Back</span><span>Poster</span></div>
  <div class="frame"><div class="mat col"><span class="pk">Twenty twenty-six</span><div class="ctr">${C.rose(list, { size: 190, off, fut: '#F1E8DB', r0: 9 })}</div><h2>A year of<br><i>small habits</i></h2><p>${nf(combine(hs.map(x => x[0])).total)} days kept</p></div></div>
  <div class="shadow"></div></div>
  <div class="sheet"><div class="sz row"><span>A4</span><span class="on">30 × 40 cm</span><span>50 × 70 cm</span></div>
  <div class="row acts"><div class="b2 ctr">${I('image', 18, 1.6)}Save PDF</div><div class="b1 ctr">Order print, 24 €</div></div></div>${hi}`;
  DIRS.push({
    n: 15, name: 'Rose', tag: 'Your year, made to be framed',
    de: 'Eine Rosengrafik wie aus einem alten Atlas: zwölf Monatskeile, gestapelt aus allen Gewohnheiten. Gesetzt wie ein Magazin, und am Jahresende hängt das Ergebnis als Poster an der Wand.',
    circle: 'Rosendiagramm: zwölf Monatskeile, nach Gewohnheit gestapelt', home: 'Titelbild mit großem Kreis, darunter Kartenstreifen zum Wischen', type: 'Fraunces, Magazin', pos: 'Dein Jahr als Poster',
    pal: ['#F7F0E6', '#7A2B3A', '#C6953C', '#D6A19B', '#8B8F68', '#B8613F'], third: 'Print poster', s: [home, detail, print],
    css: `.d15{--bg:#F7F0E6;--ink:${ink};font-family:${SER};
    .mast{margin:6px 24px 0;height:38px;border-bottom:1px solid ${ink};font:700 11.5px ${SAN};letter-spacing:.16em;text-transform:uppercase;gap:14px} .mast b{font-weight:800;letter-spacing:.3em} .pl{margin-right:-4px}
    h1{font-size:48px;font-weight:400;letter-spacing:-.025em;line-height:.98;padding:16px 24px 0;font-variation-settings:"opsz" 144} h1 i{color:${wine}} .dek{padding:6px 24px 0;font-style:italic;font-size:16px;color:#7b6660}
    .rz{margin-top:-50px;padding-left:66px} .lgd{padding:14px 24px 0;gap:12px;font:600 11.5px ${SAN};color:#6e5a55;flex-wrap:wrap} .lgd span{gap:5px} .lgd i{width:9px;height:9px;border-radius:50%}
    .rule{margin:22px 24px 0;border-top:1px solid ${line};padding-top:12px;font:700 11.5px ${SAN};letter-spacing:.14em;text-transform:uppercase} .rule span{color:#A08C7A}
    .strip{padding:12px 0 0 24px;gap:10px;overflow:hidden} .strip .row{align-items:flex-start} .cd{flex:none;width:140px;height:184px;background:#FFFAF2;border:1px solid ${line};border-radius:4px;padding:12px} h3{font-size:18px;font-weight:500;letter-spacing:-.01em;margin-top:auto;line-height:1.1} .cd p{font:600 11.5px ${SAN};color:var(--c);margin-top:4px}
    .tk{width:30px;height:30px;border-radius:50%;border:1.200px solid #BFAE9B;color:#D9CCBB} .tk.on{background:${ink};border-color:${ink};color:#F7F0E6}
    .cols{padding:14px 24px 0;gap:20px;align-items:flex-start} .huge{display:block;font-size:66px;font-weight:400;letter-spacing:-.04em;line-height:.9;color:${wine}} .cols span{font:700 10.5px ${SAN};letter-spacing:.12em;text-transform:uppercase;color:#A08C7A;white-space:nowrap} .cols p{font-size:16px;font-style:italic;line-height:1.32;color:#4f3b3b;padding-top:2px}
    .tb3{margin:18px 24px 0;border-top:1px solid ${ink};border-bottom:1px solid ${line};padding:10px 0} .tb3 div{flex:1} .tb3 b{display:block;font-size:26px;font-weight:400;letter-spacing:-.02em} .tb3 span{font:700 10.5px ${SAN};letter-spacing:.1em;text-transform:uppercase;color:#A08C7A}
    .wallp{position:absolute;inset:0 0 196px 0;background:linear-gradient(180deg,#E6DBCB,#DDD0BD)} .frame{margin:14px auto 0;width:262px;height:356px;background:#5B4636;padding:7px;box-shadow:0 26px 30px -16px rgba(50,30,15,.55),0 2px 4px rgba(50,30,15,.3)}
    .mat{width:100%;height:100%;background:#FBF6EC;align-items:center;padding:22px 0 0;box-shadow:inset 0 0 0 1px rgba(0,0,0,.08)} .pk{font:700 9.5px ${SAN};letter-spacing:.26em;text-transform:uppercase;margin-bottom:10px} h2{font-size:25px;font-weight:400;text-align:center;line-height:1.05;margin-top:12px;letter-spacing:-.015em} h2 i{color:${wine}} .mat p{font:600 8.500px ${SAN};letter-spacing:.14em;text-transform:uppercase;color:#A08C7A;margin-top:8px}
    .shadow{position:absolute;left:0;right:0;bottom:0;height:46px;background:linear-gradient(180deg,rgba(120,95,70,0),rgba(120,95,70,.18))}
    .sheet{position:absolute;left:0;right:0;bottom:0;height:196px;background:#F7F0E6;border-top:1px solid ${line};padding:18px 24px 0}
    .sz{gap:8px} .sz span{flex:1;height:44px;border:1px solid #BFAE9B;border-radius:4px;display:grid;place-items:center;font:600 13.5px ${SAN}} .sz .on{background:${ink};color:#F7F0E6;border-color:${ink}}
    .acts{gap:10px;margin-top:14px} .b1,.b2{height:56px;border-radius:4px;font:700 15px ${SAN};gap:8px} .b2{flex:.8;border:1px solid ${ink}} .b1{flex:1.2;background:${wine};color:#F7F0E6}}`
  });
})();
