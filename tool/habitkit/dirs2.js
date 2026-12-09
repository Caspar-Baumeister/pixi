// Directions 6 to 10

/* ---------- 6 Strahlen ---------- */
(() => {
  const coral = '#F0624D', teal = '#1F8A87', ink = '#14262B', off = '#DDE3E1';
  const hs = [H.walk, H.water, H.read, H.yoga, H.sleep];
  const rb = (h, size, x = {}) => C.radialBars(h.st.weeks, h.st.per, Object.assign({ size, on: coral, hi: teal, off, fut: '#E9EDEB' }, x));
  const tabs = k => `<div class="tabs row">${[['check', 'Today'], ['ring', 'Year'], ['sliders', 'Settings']].map(([ic, t], j) => `<span class="col ${j === k ? 'on' : ''}">${I(ic, 24, 2)}${t}</span>`).join('')}</div>`;
  const row = h => `<div class="r row ${h.done ? 'on' : ''}"><span class="cb ctr">${I('check', 16, 3.2)}</span><div class="grow"><h3>${h.name}</h3><p>${h.desc}</p></div><span class="stk row">${h.st.cur}${I('flame', 15, 2)}</span></div>`;
  const dayShare = d => { let c = 0, p = 0; hs.forEach(h => { if (h.days && !h.days.includes(wdOf(d))) return; p++; c += h.d[d]; }); return c / p; };
  const home = () => `${sb()}
  <div class="lt row"><div class="grow"><h1>Today</h1></div><span class="pl ctr">${I('plus', 22, 2.4)}</span></div>
  <div class="ws row">${week.map(x => `<div class="col ${x.today ? 'tod' : ''} ${x.fut ? 'fut' : ''}"><em>${x.w[0]}</em><b>${x.dom}</b><i><u style="width:${x.fut ? 0 : Math.round(dayShare(x.d) * 100)}%"></u></i></div>`).join('')}</div>
  <p class="sec">To do <b>${hs.filter(h => !h.done).length}</b></p>${hs.filter(h => !h.done).map(row).join('')}
  <p class="sec">Done <b>${doneN(hs)}</b></p>${hs.filter(h => h.done).map(row).join('')}
  ${tabs(0)}${hi}`;
  const h = H.walk, st = h.st;
  const detail = () => `${sb()}
  <div class="nav row"><span class="row bk">${I('back', 22, 2.4)}Today</span><b class="grow">${h.name}</b><span class="bk" style="width:66px;text-align:right">Edit</span></div>
  <div class="ctr" style="margin-top:8px">${ring(rb(h, 304, { r0: 42, sw: 3.6 }), `<b class="big">${st.cur}</b><span class="cap">day streak</span>`)}</div>
  <div class="lg row"><span class="row"><i style="background:${teal}"></i>Perfect week</span><span class="row"><i style="background:${coral}"></i>Some days</span><span class="row"><i style="background:${off}"></i>None</span></div>
  <div class="st3 row"><div><b>${st.total}</b><span>Days done</span></div><div><b>${st.best}</b><span>Best streak</span></div><div><b>${st.rate}%</b><span>Completion</span></div></div>
  <p class="sec" style="margin-top:20px">By weekday</p>
  <div class="wd row">${WD.map((w, k) => { const v = st.wdays[k] / st.wposs[k]; return `<div class="col"><span>${Math.round(v * 100)}</span><i style="height:${Math.round(v * 62)}px"></i><em>${w}</em></div>`; }).join('')}</div>
  <div class="rem row">${I('bell', 21, 2)}<span class="grow">Reminder</span><b>07:15, weekdays</b>${I('fwd', 15, 2.4)}</div>${hi}`;
  const lock = () => `<div class="wall">${sb()}
  <div class="lk ctr">${I('lock', 20, 2)}</div><p class="ld">Tuesday, 8 December</p><p class="ltm">9:41</p>
  <div class="lw row"><div class="lwr row">${rb(h, 54, { off: 'rgba(20,38,43,.16)', fut: 'rgba(20,38,43,.12)', on: ink, hi: ink, sw: 4.6, r0: 34 })}<div><b>${h.name}</b><span>${st.cur} day streak</span></div></div><div class="lwc ctr col"><b>3</b><span>of 5</span></div><div class="lwc ctr">${I('flame', 26, 1.9)}</div></div>
  <div class="nt"><div class="row"><span class="ai ctr">${I('ring', 15, 2.6)}</span><b class="grow">Pixi</b><em>now</em></div><h3>Yoga is still open today</h3><p>Two of three done this week. Ten minutes on the mat will do.</p></div>
  <div class="nt"><div class="row"><span class="ai ctr">${I('ring', 15, 2.6)}</span><b class="grow">Pixi</b><em>21:30</em></div><h3>Lights out soon?</h3><p>In bed by 11 worked 3 nights in a row.</p></div>
  <div class="lb row"><span class="ctr">${I('sun', 24, 1.8)}</span><span class="ctr">${I('image', 24, 1.8)}</span></div></div>${hi}`;
  DIRS.push({
    n: 6, name: 'Strahlen', tag: 'Daily habits, done simply',
    de: 'Der nüchterne Tracker: Home ist eine reine Checkliste mit Wochenleiste, der Kreis kommt erst im Detail. Dort steht jede Woche als Strahl, perfekte Wochen in Petrol, der Rest in Koralle.',
    circle: 'Radiale Balken, einer pro Woche', home: 'Checkliste mit Wochenleiste, Kreise erst im Detail', type: 'System Sans, neutral', pos: 'Habit Tracker, sachlich',
    pal: ['#FFFFFF', '#F0624D', '#1F8A87', '#14262B', '#DDE3E1'], third: 'Lock screen and reminders', s: [home, detail, lock],
    css: `.d6{--bg:#fff;--ink:${ink};font-family:${SYS};
    .lt{padding:6px 20px 0} h1{font-size:35px;font-weight:800;letter-spacing:-.02em} .pl{width:40px;height:40px;border-radius:10px;background:${coral};color:#fff}
    .ws{padding:14px 16px 6px;gap:6px} .ws div{flex:1;align-items:center;padding:8px 0 9px;border-radius:12px;background:#F4F6F5;gap:3px} .ws em{font-style:normal;font-size:11.5px;font-weight:600;color:#7E8B8C} .ws b{font-size:18px;font-weight:700}
    .ws i{width:26px;height:4px;border-radius:2px;background:#DDE3E1;overflow:hidden;margin-top:3px} .ws u{display:block;height:4px;background:${teal}} .ws .tod{background:${coral};color:#fff} .ws .tod em{color:#fff} .ws .tod i{background:rgba(255,255,255,.35)} .ws .tod u{background:#fff} .ws .fut b{color:#B3BEBD}
    .sec{padding:18px 20px 4px;font-size:13px;font-weight:700;letter-spacing:.05em;text-transform:uppercase;color:#7E8B8C} .sec b{color:${ink};margin-left:4px}
    .r{margin:0 20px;height:66px;gap:14px;border-bottom:1px solid #E9EDEB} h3{font-size:17px;font-weight:600;letter-spacing:-.01em} .r p{font-size:13.5px;color:#7E8B8C;margin-top:1px}
    .cb{width:28px;height:28px;border-radius:8px;border:2px solid #C3CCCA;color:transparent} .on .cb{background:${coral};border-color:${coral};color:#fff} .on h3{color:#7E8B8C}
    .stk{font-size:15px;font-weight:700;color:${teal};gap:3px}
    .tabs{position:absolute;left:0;right:0;bottom:0;height:84px;border-top:1px solid #E3E7E5;padding:8px 34px 0;justify-content:space-between;align-items:flex-start;background:#fff} .tabs span{width:70px;align-items:center;gap:3px;font-size:10.5px;font-weight:600;color:#9AA6A5} .tabs .on{color:${coral}}
    .nav{height:44px;padding:0 12px} .nav b{text-align:center;font-size:17px;font-weight:600} .bk{color:${coral};font-size:17px;width:76px}
    .big{font-size:58px;font-weight:800;letter-spacing:-.03em;line-height:1} .cap{font-size:13px;font-weight:600;color:#7E8B8C}
    .lg{justify-content:center;gap:16px;font-size:12.5px;color:#56686A;font-weight:500;margin-top:4px} .lg span{gap:6px} .lg i{width:9px;height:9px;border-radius:2px}
    .st3{margin:16px 20px 0;border-top:1px solid #E3E7E5;border-bottom:1px solid #E3E7E5} .st3 div{flex:1;padding:12px 0} .st3 div+div{border-left:1px solid #E3E7E5;padding-left:14px} .st3 b{display:block;font-size:26px;font-weight:700;letter-spacing:-.02em} .st3 span{font-size:12.5px;color:#7E8B8C}
    .wd{padding:6px 20px 0;gap:10px;align-items:flex-end;height:108px} .wd div{flex:1;align-items:center;justify-content:flex-end} .wd i{width:100%;background:${teal};border-radius:4px 4px 0 0} .wd span{font-size:11px;font-weight:600;color:#56686A;margin-bottom:3px} .wd em{font-style:normal;font-size:11.5px;color:#7E8B8C;margin-top:5px}
    .rem{margin:22px 20px 0;height:54px;border-top:1px solid #E3E7E5;border-bottom:1px solid #E3E7E5;gap:12px;font-size:16px;color:${coral}} .rem span{color:${ink};font-weight:500} .rem b{font-weight:500;color:#7E8B8C;font-size:15px} .rem svg:last-child{color:#B3BEBD}
    .wall{position:absolute;inset:0;background:linear-gradient(168deg,#FFF3EC,#FBD3C6 42%,#BFE3DE)} .lk{margin-top:6px;opacity:.75} .ld{text-align:center;font-size:20px;font-weight:600;margin-top:8px;opacity:.8} .ltm{text-align:center;font-size:98px;font-weight:600;letter-spacing:-.03em;line-height:1;opacity:.86}
    .lw{padding:10px 26px 0;gap:12px} .lwr{flex:1;gap:10px;background:rgba(255,255,255,.4);border-radius:18px;height:70px;padding:0 12px} .lwr b{display:block;font-size:15px;font-weight:700} .lwr span{font-size:13px;opacity:.7}
    .lwc{width:70px;height:70px;border-radius:35px;background:rgba(255,255,255,.4)} .lwc b{font-size:24px;font-weight:700;line-height:1} .lwc span{font-size:11px;opacity:.7;font-weight:600}
    .nt{margin:12px 12px 0;background:rgba(255,255,255,.78);border-radius:24px;padding:13px 16px 14px} .nt:first-of-type{margin-top:104px} .nt .row{gap:8px;font-size:13px} .nt .row b{font-weight:600;opacity:.6} .nt em{font-style:normal;opacity:.5}
    .ai{width:24px;height:24px;border-radius:7px;background:${coral};color:#fff} .nt h3{font-size:15.5px;font-weight:700;margin-top:7px} .nt p{font-size:15px;line-height:1.3;margin-top:1px}
    .lb{position:absolute;left:46px;right:46px;bottom:40px;justify-content:space-between} .lb span{width:54px;height:54px;border-radius:27px;background:rgba(20,38,43,.22);color:#fff}}`
  });
})();

/* ---------- 7 Zifferblatt ---------- */
(() => {
  const lav = '#7A6ACB', butter = '#F0C74A', ink = '#2B2840', off = '#CFC8EA', fut = '#E7E3F3';
  const hs = [H.meditate, H.walk, H.yoga, H.read, H.sleep];
  const tr = (h, size, x = {}) => C.tickRing(h.d, Object.assign({ size, on: lav, off, fut, rin: 70 }, x));
  const home = () => `${sb()}
  <div class="top row">${cat(30, 'margin:-5px -3px 0 -4px')}<b class="grow wm">Pixi</b><span class="ib ctr">${I('chart', 19, 1.8)}</span><span class="ib ctr">${I('plus', 19, 1.8)}</span></div>
  <div class="yp"><div class="row"><b class="grow">Tuesday 8 December</b><span>Day 342 of 365</span></div><i><u></u><s></s></i></div>
  <div class="list col">${hs.map(h => `<div class="card row">${ring(tr(h, 88, { sw: 1.25 }), `<span class="ico">${I(h.icon, 22, 1.7)}</span>`)}
    <div class="grow"><h3>${h.name}</h3><p>${h.desc}</p><em class="row">${I('flame', 13, 2)}${sTxt(h)}</em></div>
    <span class="tk ctr ${h.done ? 'on' : ''}">${I('check', 22, 2.6)}</span></div>`).join('')}</div>${hi}`;
  const h = H.meditate, st = h.st, cm = 11;
  const detail = () => `${sb()}
  <div class="top row"><span class="ib ctr" style="margin:0">${I('back', 19, 2)}</span><b class="grow" style="text-align:center;font-size:17px">${h.name}</b><span class="ib ctr" style="margin:0">${I('dots', 19, 2.6)}</span></div>
  <div class="ctr" style="margin-top:10px">${ring(tr(h, 326, { rin: 78, r1: 97, sw: 1.05, marks: '#B9B2D6', hand: butter, handR: 34, labels: { r: 60, color: '#8D89A6', size: 5.2, long: 1, weight: 700 } }), `<b class="big">${st.cur}</b><span class="cap">days in a row</span>`)}</div>
  <div class="st3 row"><div><span>Longest run</span><b>${st.best}</b></div><div><span>This month</span><b>${st.months[cm]}<small> of ${st.mposs[cm]}</small></b></div><div><span>This year</span><b>${st.total}</b></div></div>
  <div class="l14"><div class="row"><b class="grow">Last 14 days</b><span>${h.d.slice(TODAY - 13, TODAY + 1).reduce((a, b) => a + b, 0)} of 14</span></div><div class="row sq">${h.d.slice(TODAY - 13, TODAY + 1).map((v, k) => `<i class="${v ? 'on' : ''} ${k === 13 ? 'tod' : ''}"></i>`).join('')}</div></div>
  <div class="l14 row"><span style="color:${lav};margin-right:10px">${I('bell', 19, 1.9)}</span><b class="grow">Reminder</b><span>07:00, every day</span></div>
  <div class="btn ctr">${I('check', 20, 2.6)}Done for today</div>${hi}`;
  const edit = () => `${sb()}
  <div class="top row"><span class="lnk" style="width:70px">Cancel</span><b class="grow" style="text-align:center;font-size:17px">Edit days</b><span class="lnk" style="width:70px;text-align:right;color:${lav};font-weight:700">Done</span></div>
  <div class="hb row">${ring(tr(h, 52, { sw: 1.6 }), '')}<div class="grow"><h3>${h.name}</h3><p>Tap a day to tick or untick it.</p></div></div>
  <div class="cc"><div class="row mh"><span class="ib ctr" style="margin:0">${I('back', 17, 2)}</span><b class="grow">November 2026</b><span class="ib ctr" style="margin:0">${I('fwd', 17, 2)}</span></div>${cal(h, 10, { w1: 1 })}</div>
  <div class="sum row"><div class="grow"><span>November</span><b>${st.months[10]} of ${st.mposs[10]} days</b></div><div><span>Streak after edit</span><b>${st.cur} days</b></div></div>
  <p class="note">Editing past days updates your dial and your streak right away.</p>${hi}`;
  DIRS.push({
    n: 7, name: 'Zifferblatt', tag: 'Your year on a dial',
    de: 'Das Jahr als Uhr: 365 feine Striche, lang für erledigt, kurz für verpasst, ein buttergelber Zeiger steht auf heute. Präzise, leicht und technisch, aber in Lavendel statt in Schwarz.',
    circle: 'Uhrenring aus 365 Strichen mit Zeiger', home: 'HabitKit-Karten mit hohem Haken-Knopf', type: 'Manrope, fein', pos: 'Habit Tracker, präzise',
    pal: ['#F5F2FA', '#7A6ACB', '#CFC8EA', '#F0C74A', '#2B2840'], third: 'Edit past days', s: [home, detail, edit],
    css: `.d7{--bg:#F5F2FA;--ink:${ink};font-family:${SAN};
    .top{height:50px;padding:0 18px} .wm{font-size:21px;font-weight:700;letter-spacing:-.02em} .ib{width:40px;height:40px;border-radius:13px;border:1.200px solid #D8D2EC;background:#fff;margin-left:8px;color:${lav}}
    .yp{padding:8px 20px 14px;font-size:13px;color:#8D89A6;font-weight:600} .yp b{color:${ink};font-weight:700} .yp i{display:block;height:3px;border-radius:2px;background:#DDD7EF;margin-top:10px;position:relative} .yp u{position:absolute;left:0;top:0;height:3px;width:93.7%;background:${lav};border-radius:2px} .yp s{position:absolute;left:93.7%;top:-4px;width:11px;height:11px;border-radius:50%;background:${butter};margin-left:-5px;box-shadow:0 0 0 2.500px #F5F2FA}
    .list{gap:10px;padding:0 16px} .card{background:#fff;border:1px solid #E4DFF3;border-radius:22px;height:116px;padding:0 12px 0 13px;gap:14px}
    .ico{color:${lav}} h3{font-size:17px;font-weight:700;letter-spacing:-.01em} .card p,.hb p{font-size:13px;color:#8D89A6;margin-top:1px} .card em{font-style:normal;font-size:12.5px;font-weight:700;color:${lav};gap:4px;margin-top:8px}
    .tk{width:60px;height:90px;border-radius:17px;background:#ECE8F8;color:${lav}} .tk svg{opacity:.45} .tk.on{background:${lav};color:#fff} .tk.on svg{opacity:1}
    .big{font-size:52px;font-weight:700;letter-spacing:-.03em;line-height:1;margin-top:74px} .cap{font-size:12.5px;font-weight:600;color:#8D89A6}
    .st3{margin:14px 16px 0;background:#fff;border:1px solid #E4DFF3;border-radius:22px;padding:14px 0} .st3 div{flex:1;padding-left:16px} .st3 div+div{border-left:1px solid #E4DFF3} .st3 span{font-size:12px;color:#8D89A6;font-weight:600} .st3 b{display:block;font-size:25px;font-weight:700;letter-spacing:-.02em} .st3 small{font-size:13px;color:#8D89A6;font-weight:600}
    .l14{margin:10px 16px 0;background:#fff;border:1px solid #E4DFF3;border-radius:22px;padding:14px 16px;font-size:13.5px} .l14 b{font-weight:700} .l14 span{color:#8D89A6;font-weight:600} .sq{gap:5px;margin-top:11px} .sq i{flex:1;height:18px;border-radius:6px;background:#E7E3F3} .sq .on{background:${lav}} .sq .tod{box-shadow:0 0 0 2px #fff,0 0 0 4px ${butter}}
    .btn{position:absolute;left:16px;right:16px;bottom:34px;height:56px;border-radius:18px;background:${lav};color:#fff;font-size:16.5px;font-weight:700;gap:8px}
    .lnk{font-size:16px;color:#8D89A6;font-weight:600} .hb{margin:10px 16px 0;gap:14px;padding:4px 4px 0}
    .cc{margin:14px 16px 0;background:#fff;border:1px solid #E4DFF3;border-radius:26px;padding:14px 12px 12px} .mh{padding:0 2px 10px} .mh b{text-align:center;font-size:16px;font-weight:700}
    .cal em{font-size:12px;font-weight:700;color:#A8A3C2;padding:4px 0 6px} .cal span{width:40px;height:40px;margin:3px auto;border-radius:50%;display:grid;place-items:center;font-size:15px;font-weight:600;border:1.300px solid #D8D2EC;color:#8D89A6}
    .cal .on{background:${lav};border-color:${lav};color:#fff} .cal .fut{border-color:transparent;color:#C9C4DE}
    .sum{margin:10px 16px 0;background:#fff;border:1px solid #E4DFF3;border-radius:22px;padding:14px 18px} .sum span{display:block;font-size:12px;color:#8D89A6;font-weight:600} .sum b{font-size:17px;font-weight:700}
    .note{padding:14px 34px 0;text-align:center;font-size:13px;color:#8D89A6;line-height:1.4}}`
  });
})();

/* ---------- 8 Donut ---------- */
(() => {
  const ink = '#4A1027', berry = '#B0244F';
  const hs = [[H.walk, '#B0244F'], [H.read, '#7A3E86'], [H.yoga, '#E0465C'], [H.water, '#F08A5D'], [H.sleep, '#9C5560'], [H.stretch, '#D8609A']];
  const dn = (h, c, size, inv, x = {}) => C.weekDonut(h.st.weeks, h.st.per, Object.assign(inv ? { size, on: '#ffffff', lo: mix(c, '#ffffff', .45), off: mix(c, '#ffffff', .18), fut: mix(c, '#ffffff', .1) } : { size, on: c, off: tint(c, .22), fut: tint(c, .12) }, x));
  const home = () => `${sb()}
  <div class="top row"><div class="grow"><h1>Pixi</h1></div><span class="dt">Tue 8 Dec</span><span class="pl ctr">${I('plus', 24, 3)}</span></div>
  <div class="grid">${hs.map(([h, c]) => `<div class="tile col ${h.done ? 'on' : ''}" style="--c:${c};--t:${tint(c, .15)}">
    <div class="row"><span class="grow">${ring(dn(h, c, 104, h.done, { r0: 56 }), `<b>${h.st.cur}</b>`)}</span><span class="ck ctr">${I('check', 17, 3.6)}</span></div>
    <h3>${h.name}</h3><p>${h.done ? 'Done today' : 'Tap to tick'}</p></div>`).join('')}</div>
  <div class="tabs row"><span class="on">Today</span><span>Stats</span><span>Settings</span></div>${hi}`;
  const [h, c] = hs[0], st = h.st;
  const detail = () => `${sb()}
  <div class="top row"><span class="pl lt ctr">${I('back', 22, 3)}</span><div class="grow" style="text-align:center"><h2>${h.name}</h2></div><span class="pl lt ctr">${I('edit', 20, 2.4)}</span></div>
  <div class="ctr" style="margin-top:14px">${ring(dn(h, c, 296, false, { r0: 54 }), `<b class="big" style="color:${c}">${st.cur}</b><span class="cap">day streak</span>`)}</div>
  <div class="lg row"><span>Days per week</span>${[0, 2, 4, 7].map(v => `<i style="background:${v ? mix(mix(tint(c, .22), c, .28), c, (v - 1) / 6) : tint(c, .22)}"></i>`).join('')}<span>7</span></div>
  <div class="st3 row"><div style="background:${tint(c, .16)}"><b>${st.total}</b><span>days</span></div><div style="background:${tint('#F08A5D', .2)}"><b>${st.best}</b><span>best streak</span></div><div style="background:${tint('#7A3E86', .16)}"><b>${st.rate}%</b><span>done</span></div></div>
  <div class="wkr row" style="--c:${c};--t:${tint(c, .16)}">${week.map(x => `<div class="col"><i class="ctr ${x.fut ? 'fut' : h.d[x.d] ? 'on' : ''}">${x.dom}</i><em>${x.w[0]}</em></div>`).join('')}</div>
  <div class="btn ctr" style="background:${c}">${I('check', 24, 3.4)}Done today</div>${hi}`;
  const nc = '#E0465C';
  const add = () => `${sb()}
  <div class="top row"><span class="pl lt ctr">${I('x', 20, 3)}</span><div class="grow" style="text-align:center"><h2>New habit</h2></div><span style="width:46px"></span></div>
  <div class="inp row"><span class="ctr" style="background:${nc}">${I('heart', 24, 2.4)}</span><b>Dance break</b><i></i></div>
  <p class="lab">Color</p><div class="sws row">${['#B0244F', '#E0465C', '#F08A5D', '#E8B04A', '#D8609A', '#7A3E86', '#9C5560'].map(x => `<span class="${x === nc ? 'sel' : ''}" style="--c:${x}"></span>`).join('')}</div>
  <p class="lab">Icon</p><div class="ics">${['heart', 'sun', 'book', 'drop', 'leaf', 'moon', 'dumbbell', 'pen', 'apple', 'lotus'].map((n, k) => `<span class="ctr ${k ? '' : 'sel'}" style="--c:${nc}">${I(n, 26, 2.2)}</span>`).join('')}</div>
  <p class="lab">Repeat</p><div class="stp row"><span class="ctr"><i style="width:16px;height:3.500px;background:currentColor;border-radius:2px"></i></span><b class="grow">5 days a week</b><span class="ctr">${I('plus', 22, 3)}</span></div>
  <div class="stp row" style="margin-top:12px"><span class="ctr">${I('bell', 22, 2.4)}</span><b class="grow" style="text-align:left;padding-left:14px">Remind me at 17:00</b><u class="tg"></u></div>
  <div class="btn ctr" style="background:${nc}">Add habit</div>${hi}`;
  DIRS.push({
    n: 8, name: 'Donut', tag: 'Chunky habits that stick',
    de: 'Laut und fröhlich: dicke Donuts aus 53 Wochenstücken auf großen Farbkacheln. Eine erledigte Kachel färbt sich komplett ein, so sieht man den Stand des Tages aus zwei Metern Entfernung.',
    circle: 'Donut aus 53 Wochensegmenten, Stärke nach Tagen', home: 'Zweispaltiges Raster aus dicken Farbkacheln', type: 'System Rounded, sehr fett', pos: 'Habit Tracker, verspielt und laut',
    pal: ['#FFF1F0', '#B0244F', '#7A3E86', '#E0465C', '#F08A5D', '#9C5560', '#D8609A'], third: 'New habit with big pickers', s: [home, detail, add],
    css: `.d8{--bg:#FFF1F0;--ink:${ink};font-family:${RND};
    .top{height:60px;padding:0 18px;gap:10px} h1{font-size:34px;font-weight:900;letter-spacing:-.02em;color:${berry}} h2{font-size:20px;font-weight:800}
    .dt{font-size:14px;font-weight:800;background:#fff;border-radius:16px;padding:9px 13px} .pl{width:46px;height:46px;border-radius:17px;background:${berry};color:#fff} .pl.lt{background:#fff;color:${berry}}
    .grid{display:grid;grid-template-columns:1fr 1fr;gap:12px;padding:4px 16px 0} .tile{height:188px;border-radius:36px;background:var(--t);padding:14px 16px 0} .tile .row{align-items:flex-start}
    .tile .rc b{font-size:25px;font-weight:900;color:var(--c)} h3{font-size:17px;font-weight:800;margin-top:9px;color:var(--c);filter:brightness(.7)} .tile p{font-size:13px;font-weight:700;color:var(--c);opacity:.75}
    .ck{width:34px;height:34px;border-radius:13px;background:#fff;color:var(--c)} .ck svg{opacity:.25}
    .tile.on{background:var(--c)} .tile.on .rc b,.tile.on h3,.tile.on p{color:#fff;filter:none} .tile.on .ck svg{opacity:1}
    .tabs{position:absolute;left:50%;transform:translateX(-50%);bottom:26px;background:#fff;border-radius:24px;padding:6px;gap:2px;box-shadow:0 10px 24px -10px rgba(120,20,60,.4)} .tabs span{padding:12px 18px;border-radius:18px;font-size:14.5px;font-weight:800;color:#C596A6} .tabs .on{background:${berry};color:#fff}
    .big{font-size:76px;font-weight:900;letter-spacing:-.03em;line-height:.95} .cap{font-size:15px;font-weight:800;color:#A8778A}
    .lg{justify-content:center;gap:6px;font-size:13px;font-weight:700;color:#A8778A;margin-top:14px} .lg i{width:26px;height:14px;border-radius:5px} .lg span:first-child{margin-right:6px}
    .st3{gap:10px;padding:16px 16px 0} .st3 div{flex:1;border-radius:28px;padding:16px 0;text-align:center} .st3 b{display:block;font-size:30px;font-weight:900;letter-spacing:-.02em} .st3 span{font-size:13px;font-weight:800;opacity:.6}
    .wkr{padding:16px 16px 0;justify-content:space-between} .wkr div{align-items:center;gap:5px} .wkr i{width:44px;height:44px;border-radius:16px;background:var(--t);font-style:normal;font-size:16px;font-weight:900;color:var(--c)} .wkr .on{background:var(--c);color:#fff} .wkr .fut{background:#fff;color:#D9B9C4} .wkr em{font-style:normal;font-size:12px;font-weight:800;color:#A8778A}
    .btn{position:absolute;left:16px;right:16px;bottom:34px;height:68px;border-radius:28px;color:#fff;font-size:20px;font-weight:900;gap:10px}
    .inp{margin:14px 16px 0;height:76px;background:#fff;border-radius:28px;padding:0 14px;gap:14px} .inp span{width:50px;height:50px;border-radius:18px;color:#fff} .inp b{font-size:23px;font-weight:800} .inp i{width:2.500px;height:28px;background:${nc};border-radius:2px;margin-left:-10px}
    .lab{padding:20px 22px 9px;font-size:14px;font-weight:800;color:#A8778A} .sws{padding:0 16px;justify-content:space-between} .sws span{width:42px;height:42px;border-radius:16px;background:var(--c)} .sws .sel{box-shadow:0 0 0 3.500px #FFF1F0,0 0 0 7px var(--c)}
    .ics{display:grid;grid-template-columns:repeat(5,1fr);gap:10px;padding:0 16px} .ics span{height:62px;border-radius:22px;background:#fff;color:#C596A6} .ics .sel{background:var(--c);color:#fff}
    .stp{margin:0 16px;height:70px;background:#fff;border-radius:28px;padding:0 10px} .stp span{width:50px;height:50px;border-radius:18px;background:#FFE3E3;color:${nc}} .stp b{text-align:center;font-size:19px;font-weight:800} .tg{width:54px;height:32px;border-radius:16px;background:${nc};position:relative;margin-right:6px} .tg::after{content:"";position:absolute;right:3px;top:3px;width:26px;height:26px;border-radius:50%;background:#fff}}`
  });
})();

/* ---------- 9 Orbit ---------- */
(() => {
  const ink = '#2F2A2E', bg = '#F6F2EC', grey = '#D5CEC3';
  const hs = [[H.walk, '#9A6A8C'], [H.read, '#7B8048'], [H.yoga, '#C27C56'], [H.journal, '#6E8CA3'], [H.sleep, '#C9A44C']];
  const list = sel => hs.map(([h, c], k) => ({ d: h.d, on: sel == null || sel === k ? c : grey, off: sel == null || sel === k ? tint(c, .2, bg) : '#ECE6DC' }));
  const n = doneN(hs.map(x => x[0]));
  const tabs = k => `<div class="tabs row">${['Today', 'Year', 'Insights', 'Settings'].map((t, j) => `<span class="${j === k ? 'on' : ''}">${t}</span>`).join('')}</div>`;
  const home = () => `${sb()}
  <div class="top row"><div class="grow"><h1>Tuesday</h1><p>8 December, day 342</p></div><span class="ib ctr">${I('plus', 22, 2)}</span></div>
  <div class="ctr" style="margin-top:6px">${ring(C.concentric(list(), { size: 316, r0: 36 }), `<b class="big">${n}<small>/5</small></b><span class="cap">today</span>`)}</div>
  <div class="leg">${hs.map(([h, c], k) => `<div class="row" style="--c:${c}"><i></i><b class="grow">${h.name}</b><em>${sTxt(h)}</em><span class="tk ctr ${h.done ? 'on' : ''}">${I('check', 16, 2.8)}</span></div>`).join('')}</div>
  ${tabs(0)}${hi}`;
  const [h, c] = hs[0], st = h.st;
  const detail = () => `${sb()}
  <div class="top row"><span class="ib ctr">${I('back', 21, 2.2)}</span><div class="grow" style="text-align:center"><h2>${h.name}</h2><p>Outer ring</p></div><span class="ib ctr">${I('edit', 19, 2)}</span></div>
  <div class="ctr" style="margin-top:8px">${ring(C.concentric(list(0), { size: 316, r0: 36 }), `<b class="big" style="color:${c}">${st.cur}</b><span class="cap">day streak</span>`)}</div>
  <div class="st3 row"><div><b>${st.total}</b><span>Days done</span></div><div><b>${st.best}</b><span>Best streak</span></div><div><b>${st.rate}%</b><span>Of the year</span></div></div>
  <p class="sec">Next to your other rings</p>
  <div class="cmp">${hs.map(([x, cc], k) => `<div class="row"><span>${x.name}</span><i><u style="width:${x.st.rate}%;background:${k ? grey : c}"></u></i><b>${x.st.rate}%</b></div>`).join('')}</div>${hi}`;
  const A = H.walk.d, B = H.read.d; let both = 0, either = 0; for (let i = 0; i <= TODAY; i++) { if (A[i] && B[i]) both++; if (A[i]) either++; }
  const all = combine(hs.map(x => x[0])), bwd = WD.map((w, k) => hs.reduce((a, [x]) => a + x.st.wdays[k], 0) / hs.reduce((a, [x]) => a + x.st.wposs[k], 0)), bw = bwd.indexOf(Math.max(...bwd));
  const ins = () => `${sb()}
  <div class="top row"><div class="grow"><h1>Insights</h1><p>Your year so far</p></div><span class="ib ctr">${I('share', 20, 2)}</span></div>
  <div class="hero row"><div class="grow"><b class="huge">${nf(all.total)}</b><span>check-ins across five habits</span></div>${C.concentric(list(), { size: 92, r0: 30 })}</div>
  <div class="icd"><p>Best together</p><h3><i style="background:${hs[0][1]}"></i>Morning walk and <i style="background:${hs[1][1]};margin-left:3px"></i>Read</h3><span>On ${Math.round(both / either * 100)}% of your walking days you also read.</span></div>
  <div class="two row"><div class="icd"><p>Strongest day</p><h3>${['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'][bw]}</h3><span>${Math.round(bwd[bw] * 100)}% kept</span></div><div class="icd"><p>Quiet patch</p><h3>Late July</h3><span>Holiday, 12 days</span></div></div>
  <div class="icd"><p>Month by month</p><div class="mm row">${all.mrate.map((v, m) => `<div class="col"><i style="width:${Math.round(8 + 15 * v)}px;height:${Math.round(8 + 15 * v)}px;opacity:${(.35 + .65 * v).toFixed(2)}"></i><em>${MI[m]}</em></div>`).join('')}</div></div>
  ${tabs(2)}${hi}`;
  DIRS.push({
    n: 9, name: 'Orbit', tag: 'All your habits, one circle',
    de: 'Ein einziger Kreis für alles: jede Gewohnheit ist ein eigener Ring, Serien werden zu durchgehenden Bögen. Home ist damit ein Bild statt einer Liste, im Detail leuchtet nur der gewählte Ring.',
    circle: 'Alle Gewohnheiten als konzentrische Ringe in einem Kreis', home: 'Ein großer Kreis, darunter die Legende zum Abhaken', type: 'Manrope, sachlich', pos: 'Habit Tracker mit Überblick',
    pal: ['#F6F2EC', '#9A6A8C', '#7B8048', '#C27C56', '#6E8CA3', '#C9A44C'], third: 'Insights', s: [home, detail, ins],
    css: `.d9{--bg:${bg};--ink:${ink};font-family:${SAN};
    .top{padding:6px 20px 0;height:58px;gap:8px} h1{font-size:28px;font-weight:800;letter-spacing:-.025em;line-height:1.1} h2{font-size:18px;font-weight:700} .top p{font-size:13.5px;color:#8E857F;font-weight:500}
    .ib{width:42px;height:42px;border-radius:21px;background:#EAE4DA}
    .big{font-size:50px;font-weight:800;letter-spacing:-.03em;line-height:1} .big small{font-size:22px;color:#B1A89E} .cap{font-size:13px;font-weight:600;color:#8E857F}
    .leg{padding:8px 20px 0} .leg .row{height:50px;gap:12px;border-bottom:1px solid #E6DFD4} .leg i{width:14px;height:14px;border-radius:50%;border:4px solid var(--c)} .leg b{font-size:16px;font-weight:700;letter-spacing:-.01em} .leg em{font-style:normal;font-size:13px;color:#8E857F;font-weight:500}
    .tk{width:32px;height:32px;border-radius:16px;border:2px solid var(--c);color:transparent} .tk.on{background:var(--c);color:#fff}
    .tabs{position:absolute;left:0;right:0;bottom:0;height:78px;padding:16px 24px 0;justify-content:space-between;align-items:flex-start;font-size:13.5px;font-weight:700;color:#B1A89E;background:${bg}} .tabs .on{color:${ink};box-shadow:0 8px 0 -5.500px ${ink}}
    .st3{margin:12px 20px 0;gap:8px} .st3 div{flex:1;background:#EFE9DF;border-radius:14px;padding:12px 14px} .st3 b{display:block;font-size:24px;font-weight:800;letter-spacing:-.02em} .st3 span{font-size:12px;color:#8E857F;font-weight:600}
    .sec{padding:20px 20px 6px;font-size:12px;font-weight:700;letter-spacing:.08em;text-transform:uppercase;color:#8E857F}
    .cmp{padding:0 20px} .cmp .row{height:30px;gap:10px;font-size:13.5px;font-weight:600} .cmp span{width:104px} .cmp i{flex:1;height:8px;border-radius:4px;background:#E9E2D7} .cmp u{display:block;height:8px;border-radius:4px} .cmp b{width:36px;text-align:right;font-weight:700}
    .hero{margin:16px 20px 0;padding-bottom:14px;border-bottom:1px solid #E0D8CC;gap:12px} .huge{display:block;font-size:54px;font-weight:800;letter-spacing:-.04em;line-height:1} .hero span{font-size:14px;color:#8E857F;font-weight:500}
    .icd{margin:10px 20px 0;background:#EFE9DF;border-radius:16px;padding:14px 16px} .icd p{font-size:11.5px;font-weight:700;letter-spacing:.08em;text-transform:uppercase;color:#8E857F} h3{font-size:18px;font-weight:800;letter-spacing:-.015em;margin:4px 0 2px} h3 i{display:inline-block;width:11px;height:11px;border-radius:50%;margin-right:5px} .icd span{font-size:13.5px;color:#6b635d;font-weight:500}
    .two{gap:10px;margin:0 20px} .two .icd{flex:1;margin:10px 0 0}
    .mm{justify-content:space-between;margin-top:10px;align-items:flex-end} .mm div{align-items:center;gap:5px;width:24px;height:44px;justify-content:flex-end} .mm i{border-radius:50%;background:${hs[0][1]}} .mm em{font-style:normal;font-size:10.5px;font-weight:700;color:#8E857F}}`
  });
})();

/* ---------- 10 Sonnenblume ---------- */
(() => {
  const honey = '#E0A01C', leaf = '#5B7D45', ink = '#3A2E1C', off = '#F0E1C2', fut = '#F8EFDC';
  const hs = [H.read, H.walk, H.yoga, H.meditate, H.journal];
  const ph = (h, size, x = {}) => C.phyllo(h.d, Object.assign({ size, on: honey, off, fut }, x));
  const h = H.walk, st = h.st;
  const home = () => `${sb()}
  <div class="top row">${cat(30, 'margin:-6px 0 0 -4px')}<span class="grow date">Tuesday 8 December</span><span class="ib ctr">${I('plus', 21, 1.8)}</span></div>
  <div class="car"><div class="side" style="left:-86px">${ph(hs[0], 168)}</div><div class="mid">${ph(h, 262)}</div><div class="side" style="right:-86px">${ph(hs[2], 168)}</div></div>
  <h1>${h.name}</h1><p class="sub">${h.desc}</p>
  <div class="ctr"><span class="chip row">${I('flame', 15, 2)}Day ${st.cur} in a row</span></div>
  <div class="ctr"><span class="tick ctr on">${I('check', 36, 2.8)}</span></div><p class="tl">Done today. Tap to undo.</p>
  <div class="av row">${hs.map((x, k) => `<span class="ctr ${k === 1 ? 'on' : ''}">${I(x.icon, 21, 1.8)}${x.done ? '<i></i>' : ''}</span>`).join('')}</div>${hi}`;
  const detail = () => `${sb()}
  <div class="top row"><span class="ib ctr">${I('back', 20, 2)}</span><span class="grow date">Year view</span><span class="ib ctr">${I('share', 19, 1.8)}</span></div>
  <h1 style="margin-top:6px">${h.name}</h1><p class="sub">Every seed is a day. The newest sit at the rim.</p>
  <div class="ctr" style="margin-top:10px">${ph(h, 318)}</div>
  <div class="nums row"><div><b>${st.cur}</b><span>day streak</span></div><div><b>${st.best}</b><span>best streak</span></div><div><b>${st.total}</b><span>seeds</span></div><div><b>${st.rate}%</b><span>of days</span></div></div>
  <div class="lk row">${I('cal', 20, 1.8)}<b class="grow">Edit past days</b>${I('fwd', 17, 2)}</div><div class="lk row">${I('bell', 20, 1.8)}<b class="grow">Reminder</b><span>07:15</span></div>${hi}`;
  const full = new Array(365).fill(0); for (let i = 0; i < 300; i++) full[i] = 1;
  const mile = () => `<div class="ms">${sb()}
  <div class="top row"><span class="ib ctr">${I('x', 19, 2)}</span><span class="grow"></span></div>
  <div class="ctr" style="margin-top:8px">${C.phyllo(full, { size: 268, on: honey, off: '#F4DD9F', fut: '#F4DD9F', today: 364 })}</div>
  <p class="mk">Milestone</p><h1 class="mh">300</h1><p class="mt">morning walks this year</p>
  <p class="mp">You planted seed number 300 on 7 December. Your sunflower is almost full.</p>
  <div class="btn ctr">${I('share', 20, 2)}Share this</div><p class="skip">Keep going</p></div>${hi}`;
  DIRS.push({
    n: 10, name: 'Sonnenblume', tag: 'Plant a seed every day',
    de: 'Jeder erledigte Tag ist ein Kern im Blütenkorb einer Sonnenblume, gesetzt im goldenen Winkel. Es entsteht kein Raster, sondern ein organisches Bild, das mit Meilensteinen gefeiert wird.',
    circle: 'Sonnenblume: 365 Punkte im goldenen Winkel', home: 'Karussell mit einem großen Kreis und rundem Haken', type: 'Fraunces, weich', pos: 'Dein Jahr wachsen sehen',
    pal: ['#FFF8EA', '#E0A01C', '#F0E1C2', '#5B7D45', '#3A2E1C'], third: 'Milestone', s: [home, detail, mile],
    css: `.d10{--bg:#FFF8EA;--ink:${ink};font-family:${SAN};
    .top{height:48px;padding:0 20px} .date{text-align:center;font-size:11.5px;font-weight:700;letter-spacing:.14em;text-transform:uppercase;color:#A89673} .ib{width:40px;height:40px;border-radius:20px;background:#F6EACF;color:${ink}} .top .cat+.date{margin-right:-10px}
    .car{position:relative;height:270px;margin-top:10px} .mid{position:absolute;left:64px;top:4px} .side{position:absolute;top:51px;opacity:.5}
    h1{font:500 36px ${SER};letter-spacing:-.02em;text-align:center;margin-top:10px;font-variation-settings:"SOFT" 100} .sub{text-align:center;font-size:14.5px;color:#8F7E5E;padding:2px 40px 0}
    .chip{margin-top:14px;gap:6px;background:#F6EACF;border-radius:20px;padding:8px 14px;font-size:13.5px;font-weight:700;color:#8A6410}
    .tick{width:92px;height:92px;border-radius:50%;margin-top:22px;border:2.500px solid ${leaf};color:${leaf}} .tick.on{background:${leaf};color:#FFF8EA;box-shadow:0 12px 24px -10px rgba(60,90,40,.6)} .tl{text-align:center;font-size:13px;color:#A89673;margin-top:12px}
    .av{position:absolute;left:0;right:0;bottom:34px;justify-content:center;gap:12px} .av span{width:46px;height:46px;border-radius:23px;background:#F6EACF;color:#A89673;position:relative} .av .on{background:${honey};color:#fff} .av i{position:absolute;right:-1px;top:-1px;width:13px;height:13px;border-radius:50%;background:${leaf};border:2.500px solid #FFF8EA}
    .nums{margin:14px 20px 0;background:#F9EFD9;border-radius:24px;padding:14px 4px} .nums div{flex:1;text-align:center} .nums div+div{border-left:1px solid #EBDDBE} .nums b{display:block;font:500 27px ${SER};letter-spacing:-.02em} .nums span{font-size:11.5px;color:#8F7E5E;font-weight:600}
    .lk{margin:0 24px;height:52px;gap:12px;border-bottom:1px solid #EFE3C8;font-size:15px;color:#8A6410} .lk b{color:${ink};font-weight:600} .lk span{font-weight:600;color:#8F7E5E} .nums+.lk{margin-top:6px}
    .ms{position:absolute;inset:0;background:#FFF1CC} .ms .ib{background:#FBE3A6}
    .mk{text-align:center;font-size:12px;font-weight:700;letter-spacing:.18em;text-transform:uppercase;color:#A87A12;margin-top:18px} .mh{font-size:104px;line-height:.95;margin-top:2px;font-weight:400} .mt{text-align:center;font:italic 400 22px ${SER};margin-top:2px}
    .mp{text-align:center;font-size:15px;line-height:1.4;color:#7A6A47;padding:14px 46px 0}
    .btn{position:absolute;left:24px;right:24px;bottom:84px;height:58px;border-radius:29px;background:${leaf};color:#FFF8EA;font-size:16.5px;font-weight:700;gap:8px} .skip{position:absolute;left:0;right:0;bottom:44px;text-align:center;font-size:15px;font-weight:700;color:#7A6A47}}`
  });
})();
