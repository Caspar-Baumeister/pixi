// Directions 16 to 20

/* ---------- 16 Stimmungssonne ---------- */
(() => {
  const ink = '#3B2A3E', mut = '#A2909F', off = '#EADFD6', fut = '#F3EADF';
  const LV = ['', '#5D5F97', '#9B7BA6', '#E2A9A0', '#F4A261', '#F2C14E'];
  const hs = [H.walk, H.read, H.yoga, H.meditate, H.sleep];
  const face = (l, s = 20) => `<svg class="ic" width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round"><path d="M8.800 9.200v.800M15.200 9.200v.800M8 ${15.2 - (l - 3) * .5}Q12 ${15.2 + (l - 3) * 1.7} 16 ${15.2 - (l - 3) * .5}"/></svg>`;
  const lift = h => { let a = 0, an = 0, b = 0, bn = 0; for (let i = h.start || 0; i <= TODAY; i++) { if (h.days && !h.days.includes(wdOf(i))) continue; const m = MOOD.d[i]; if (!m) continue; if (h.d[i]) { a += m; an++; } else { b += m; bn++; } } return [a / an, b / bn]; };
  const tabs = k => `<div class="tabs row">${['sun', 'ring', 'chart', 'user'].map((ic, j) => `<span class="ctr ${j === k ? 'on' : ''}">${I(ic, 23, 2)}</span>`).join('')}</div>`;
  const home = () => `${sb()}
  <div class="hd row"><div class="grow"><p>Tuesday, 8 December</p><h1>Good evening</h1></div><span class="pl ctr">${I('plus', 22, 2.4)}</span></div>
  <div class="ctr" style="margin-top:4px">${ring(C.sunrays(MOOD.d, { size: 288, lv: LV, off, fut, r0: 45, sw: 1.25 }), `<span class="core col ctr" style="color:${ink}">${face(4, 34)}<b>Good</b></span>`)}</div>
  <div class="scale row">${[1, 2, 3, 4, 5].map(l => `<span class="ctr ${l === 4 ? 'sel' : ''}" style="--c:${LV[l]}">${face(l, 20)}</span>`).join('')}</div>
  <p class="sec row"><b class="grow">Habits today</b><span>${doneN(hs)} of 5</span></p>
  <div class="chips">${hs.map(h => `<span class="row ${h.done ? 'on' : ''}">${I(h.icon, 17, 2)}${h.name}<i class="ctr">${I('check', 12, 3.6)}</i></span>`).join('')}</div>
  ${tabs(0)}${hi}`;
  const h = H.walk, st = h.st, [ma, mb] = lift(h), d2 = h.d.map((v, i) => v ? (MOOD.d[i] || 3) : 0);
  const detail = () => `${sb()}
  <div class="hd row" style="padding-top:2px"><span class="pl ctr">${I('back', 21, 2.4)}</span><div class="grow" style="text-align:center"><h2>${h.name}</h2><p>${h.desc}</p></div><span class="pl ctr">${I('edit', 19, 2)}</span></div>
  <div class="ctr" style="margin-top:6px">${ring(C.sunrays(d2, { size: 300, lv: LV, off, fut, r0: 45, sw: 1.25 }), `<b class="big">${st.cur}</b><span class="cap">day streak</span>`)}</div>
  <p class="leg">A ray for every walk, coloured by how the day felt.</p>
  <div class="cmp"><p>Your mood, on average</p><div class="row"><span>Days with a walk</span><i><u style="width:${ma / 5 * 100}%;background:${LV[4]}"></u></i><b>${ma.toFixed(1)}</b></div><div class="row"><span>Days without</span><i><u style="width:${mb / 5 * 100}%;background:${LV[2]}"></u></i><b>${mb.toFixed(1)}</b></div></div>
  <div class="st3 row"><div><b>${st.total}</b><span>days done</span></div><div><b>${st.best}</b><span>best streak</span></div><div><b>${st.rate}%</b><span>of days</span></div></div>${hi}`;
  const lf = hs.map(x => [x, ...lift(x)]).map(([x, a, b]) => [x, a - b]).sort((a, b) => b[1] - a[1]);
  const ins = () => `${sb()}
  <div class="hd row"><div class="grow"><p>Insights</p><h1>What lifts you</h1></div><span class="pl ctr">${I('share', 20, 2)}</span></div>
  <div class="hero"><p>Biggest lift</p><h3>${lf[0][0].name}</h3><div class="row"><b>+${lf[0][1].toFixed(1)}</b><span>mood points on days you do it, compared with days you skip it</span></div></div>
  <div class="lf">${lf.map(([x, d]) => `<div class="row"><span class="ci ctr">${I(x.icon, 18, 2)}</span><b>${x.name}</b><i><u style="width:${Math.max(4, Math.round(d / lf[0][1] * 100))}%;background:${d > .4 ? LV[5] : d > .2 ? LV[4] : LV[3]}"></u></i><em>+${d.toFixed(1)}</em></div>`).join('')}</div>
  <div class="yr"><p>Your mood this year</p><div class="row mb">${MOOD.mavg.map((v, m) => `<div class="col"><i style="height:${Math.round(v / 5 * 56)}px;background:${LV[Math.round(v)]}"></i><em>${MI[m]}</em></div>`).join('')}</div></div>
  ${tabs(2)}${hi}`;
  DIRS.push({
    n: 16, name: 'Stimmungssonne', tag: 'Mood and habits, one sun',
    de: 'Die Stimmung bleibt das Herz: ein Sonnenkranz aus 365 Strahlen, Länge und Farbe nach Tagesgefühl. Gewohnheiten hängen als Chips darunter, und die App zeigt, welche davon die Laune wirklich heben.',
    circle: 'Sonne aus 365 Strahlen, Länge und Farbe nach Stimmung', home: 'Eine große Sonne, darunter Stimmungsskala und Chips', type: 'System Rounded', pos: 'Stimmung plus Gewohnheiten',
    pal: ['#FFF7EC', '#5D5F97', '#9B7BA6', '#E2A9A0', '#F4A261', '#F2C14E'], third: 'Insights: mood and habits', s: [home, detail, ins],
    css: `.d16{--bg:#FFF7EC;--ink:${ink};font-family:${RND};
    .hd{padding:8px 22px 0;gap:10px} .hd p{font-size:14px;color:${mut};font-weight:600} h1{font-size:31px;font-weight:800;letter-spacing:-.01em;line-height:1.1} h2{font-size:19px;font-weight:800} .pl{width:44px;height:44px;border-radius:22px;background:#fff}
    .core{width:112px;height:112px;border-radius:50%;background:#fff;box-shadow:0 6px 18px -8px rgba(90,50,60,.35);gap:2px} .core b{font-size:17px;font-weight:800}
    .scale{justify-content:center;gap:10px;margin-top:6px} .scale span{width:44px;height:44px;border-radius:22px;background:var(--c);color:#fff;opacity:.5} .scale .sel{opacity:1;box-shadow:0 0 0 3px #FFF7EC,0 0 0 5.500px var(--c);color:${ink}}
    .sec{padding:20px 22px 10px;font-size:15px} .sec b{font-weight:800} .sec span{font-weight:700;color:${mut}}
    .chips{display:flex;flex-wrap:wrap;gap:8px;padding:0 16px} .chips span{height:44px;border-radius:22px;background:#fff;padding:0 8px 0 13px;gap:7px;font-size:14.5px;font-weight:700} .chips i{width:24px;height:24px;border-radius:12px;border:2px solid #E7DAD2;color:transparent;margin-left:2px} .chips .on{background:${ink};color:#FFF7EC} .chips .on i{background:${LV[5]};border-color:${LV[5]};color:${ink}}
    .tabs{position:absolute;left:50%;transform:translateX(-50%);bottom:26px;background:#fff;border-radius:30px;padding:6px;gap:4px;box-shadow:0 10px 24px -10px rgba(90,50,60,.35)} .tabs span{width:54px;height:46px;border-radius:23px;color:#C9BBC3} .tabs .on{background:${ink};color:${LV[5]}}
    .big{font-size:48px;font-weight:800;line-height:1} .cap{font-size:12.5px;font-weight:700;color:${mut}} .leg{text-align:center;font-size:13.5px;font-weight:600;color:${mut};padding:2px 50px 0}
    .cmp{margin:14px 16px 0;background:#fff;border-radius:28px;padding:16px 18px 12px} .cmp p,.hero p,.yr p{font-size:12.5px;font-weight:800;letter-spacing:.05em;text-transform:uppercase;color:${mut}} .cmp .row{height:36px;gap:10px;font-size:14px;font-weight:700} .cmp span{width:118px} .cmp i{flex:1;height:12px;border-radius:6px;background:#F3EADF} .cmp u{display:block;height:12px;border-radius:6px} .cmp b{width:30px;text-align:right;font-size:17px;font-weight:800}
    .st3{gap:8px;padding:10px 16px 0} .st3 div{flex:1;background:#fff;border-radius:24px;padding:11px 0;text-align:center} .st3 b{display:block;font-size:22px;font-weight:800} .st3 span{font-size:12px;color:${mut};font-weight:700}
    .hero{margin:16px 16px 0;background:${ink};color:#FFF7EC;border-radius:30px;padding:18px 20px} .hero p{color:${LV[3]}} h3{font-size:26px;font-weight:800;margin:2px 0 8px} .hero .row{gap:14px} .hero b{font-size:44px;font-weight:800;color:${LV[5]};line-height:1} .hero span{font-size:13.5px;font-weight:600;line-height:1.3;opacity:.85}
    .lf{margin:10px 16px 0;background:#fff;border-radius:30px;padding:8px 16px} .lf .row{height:48px;gap:10px;font-size:14.5px} .ci{width:34px;height:34px;border-radius:17px;background:#FBF0E4} .lf b{width:104px;font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis} .lf i{flex:1;height:12px;border-radius:6px;background:#F6EEE4} .lf u{display:block;height:12px;border-radius:6px} .lf em{font-style:normal;width:34px;text-align:right;font-weight:800}
    .yr{margin:10px 16px 0;background:#fff;border-radius:30px;padding:16px 18px 12px} .mb{gap:6px;align-items:flex-end;margin-top:8px} .mb div{flex:1;align-items:center;height:74px;justify-content:flex-end} .mb i{width:100%;border-radius:7px} .mb em{font-style:normal;font-size:10.5px;font-weight:700;color:${mut};margin-top:4px}}`
  });
})();

/* ---------- 17 Mandala ---------- */
(() => {
  const ink = '#2D3142', mut = '#8A90A0', bg = '#F5F8F6';
  const hs = [[H.meditate, '#4DB394'], [H.walk, '#A48FD6'], [H.yoga, '#3F9C95'], [H.read, '#8093E0'], [H.water, '#8FB65A'], [H.sleep, '#C58BC6']];
  const md = (h, c, size, x = {}) => C.weekRing(h.d, Object.assign({ size, on: c, off: tint(c, .22, bg), fut: '#E9EEEB', shape: 'dot', r0: 37 }, x));
  const home = () => `${sb()}
  <div class="hd row"><div class="grow"><h1>Today</h1><p>Tuesday 8 December, ${doneN(hs.map(x => x[0]))} of 6</p></div><span class="pl ctr">${I('plus', 22, 1.5)}</span></div>
  <div class="grid">${hs.map(([h, c]) => `<div class="cell col" style="--c:${c}">${ring(md(h, c, 148), `<span class="tk ctr ${h.done ? 'on' : ''}">${I('check', 20, 2.4)}</span>`)}<b>${h.name}</b><span>${sTxt(h)}</span></div>`).join('')}</div>
  <div class="sw row"><span class="ctr on">${I('grid', 19, 1.8)}</span><span class="ctr">${I('list', 19, 1.8)}</span><span class="ctr">${I('sliders', 19, 1.8)}</span></div>${hi}`;
  const [h, c] = hs[0], st = h.st;
  const detail = () => `${sb()}
  <div class="hd row" style="height:50px;padding-top:0"><span class="pl ctr">${I('back', 21, 1.8)}</span><div class="grow"></div><span class="pl ctr">${I('dots', 21, 2.4)}</span></div>
  <h1 style="text-align:center">${h.name}</h1><p class="sub">${h.desc}</p>
  <div class="ctr" style="margin-top:8px">${ring(md(h, c, 332, { r0: 34, r1: 90, labels: { r: 96, color: '#A3A9B6', size: 5.2, weight: 600 } }), `<b class="big" style="color:${c}">${st.cur}</b><span class="cap">days</span>`)}</div>
  <p class="leg">Seven rings for seven weekdays, Monday in the middle.</p>
  <div class="st3 row"><div><b>${st.total}</b><span>days done</span></div><div><b>${st.best}</b><span>best streak</span></div><div><b>${st.rate}%</b><span>of the year</span></div></div>
  <div class="wk row" style="--c:${c}">${week.map(x => `<div class="col"><em>${x.w[0]}</em><i class="${x.fut ? 'fut' : h.d[x.d] ? 'on' : ''} ${x.today ? 'tod' : ''}"></i></div>`).join('')}</div>${hi}`;
  const themes = [['Mint and lilac', '#4DB394', '#A48FD6', '#F5F8F6'], ['Peach and sage', '#F0946A', '#8DB08A', '#FFF6EC'], ['Blush and clay', '#D98C8C', '#B5654A', '#FBF1EE'], ['Butter and lavender', '#E0B94A', '#8E82D0', '#FBF8EE'], ['Sand and sea', '#C9A573', '#5B9DB0', '#F6F3EC'], ['Berry and rose', '#B03A62', '#E79AAE', '#FCF1F3']];
  const theme = () => `${sb()}
  <div class="hd row" style="height:50px;padding-top:0"><span class="pl ctr">${I('back', 21, 1.8)}</span><div class="grow"></div><span class="done">Done</span></div>
  <h1 style="padding:0 24px">Your colors</h1><p class="sub" style="text-align:left;padding:4px 24px 0">Pick a pair. Every habit gets its own shade of it.</p>
  <div class="th">${themes.map(([n, a, b, g], k) => `<div class="col ${k ? '' : 'sel'}" style="background:${g}">${ring(C.weekRing(H.meditate.d, { size: 108, on: a, off: tint(a, .22, g), fut: tint(a, .12, g), shape: 'dot', r0: 37 }), `<i style="background:${b}"></i>`)}<b>${n}</b><div class="row dots"><u style="background:${a}"></u><u style="background:${mix(a, b, .5)}"></u><u style="background:${b}"></u></div>${k ? '' : `<span class="ck ctr">${I('check', 13, 3.4)}</span>`}</div>`).join('')}</div>${hi}`;
  DIRS.push({
    n: 17, name: 'Mandala', tag: 'A calm mandala of your days',
    de: 'Das Wochenraster als Punktmandala: sieben Ringe für die Wochentage, die Punkte werden nach außen größer. Ohne Karten, viel Luft, und der Haken sitzt als Knopf in der Mitte jedes Mandalas.',
    circle: 'Wochenraster als Punktringe, Punkte wachsen nach außen', home: 'Zweispaltiges Raster ohne Karten, Haken im Kreis', type: 'Manrope, leicht', pos: 'Ruhiger Habit Tracker',
    pal: ['#F5F8F6', '#4DB394', '#A48FD6', '#3F9C95', '#8093E0', '#8FB65A', '#C58BC6'], third: 'Color themes', s: [home, detail, theme],
    css: `.d17{--bg:${bg};--ink:${ink};font-family:${SAN};
    .hd{padding:6px 20px 0 24px;height:74px;gap:8px} h1{font-size:36px;font-weight:300;letter-spacing:-.03em;line-height:1.1} .hd p{font-size:13.5px;color:${mut};font-weight:500;margin-top:2px} .pl{width:42px;height:42px;border-radius:21px;border:1.200px solid #D3DAD6;background:#fff}
    .grid{display:grid;grid-template-columns:1fr 1fr;gap:16px 0;padding:8px 22px 0} .cell{align-items:center} .cell b{font-size:15.5px;font-weight:600;letter-spacing:-.01em;margin-top:6px} .cell span{font-size:12.5px;color:${mut};font-weight:500}
    .tk{width:50px;height:50px;border-radius:25px;background:#fff;border:1.500px solid var(--c);color:var(--c)} .tk svg{opacity:.3} .tk.on{background:var(--c);color:#fff} .tk.on svg{opacity:1}
    .sw{position:absolute;left:50%;transform:translateX(-50%);bottom:26px;background:#fff;border:1px solid #DEE4E0;border-radius:24px;padding:4px;gap:2px} .sw span{width:46px;height:38px;border-radius:19px;color:#B3BAC0} .sw .on{background:#EAF1EE;color:${ink}}
    .sub{text-align:center;font-size:14.5px;color:${mut};font-weight:500} .big{font-size:46px;font-weight:300;letter-spacing:-.04em;line-height:1} .cap{font-size:12px;color:${mut};font-weight:600}
    .leg{text-align:center;font-size:13px;color:${mut};margin-top:4px}
    .st3{margin:18px 24px 0;border-top:1px solid #DEE4E0;border-bottom:1px solid #DEE4E0;padding:14px 0} .st3 div{flex:1;text-align:center} .st3 b{display:block;font-size:27px;font-weight:300;letter-spacing:-.03em} .st3 span{font-size:12px;color:${mut};font-weight:500}
    .wk{padding:18px 30px 0;justify-content:space-between} .wk div{align-items:center;gap:8px} .wk em{font-style:normal;font-size:12px;font-weight:600;color:${mut}} .wk i{width:26px;height:26px;border-radius:50%;background:#E3EAE6} .wk .on{background:var(--c)} .wk .fut{background:none;border:1.200px dashed #C9D1CC} .wk .tod{box-shadow:0 0 0 3px ${bg},0 0 0 4.500px var(--c)}
    .done{font-size:16px;font-weight:700;color:#4DB394;padding-right:4px}
    .th{display:grid;grid-template-columns:1fr 1fr;gap:12px;padding:18px 20px 0} .th>div{height:190px;border-radius:26px;align-items:center;padding-top:14px;position:relative;border:1.200px solid #DEE4E0} .th .sel{border:2px solid ${ink}} .th .rc i{width:30px;height:30px;border-radius:50%}
    .th b{font-size:14px;font-weight:700;margin-top:8px} .dots{gap:4px;margin-top:6px} .dots u{width:12px;height:12px;border-radius:50%} .ck{position:absolute;right:10px;top:10px;width:24px;height:24px;border-radius:12px;background:${ink};color:#fff}}`
  });
})();

/* ---------- 18 Perlenkette ---------- */
(() => {
  const ink = '#40332E', gold = '#B9816F', deep = '#9A6050', mut = '#A3938A', line = '#E7DCCF';
  const hs = [H.water, H.walk, H.read, H.yoga, H.journal];
  const pr = (h, size, x = {}) => C.pearls(h.st.weeks, h.st.per, Object.assign({ size, on: '#D6AC9C', hi: gold, off: '#E4D6C7', fut: '#EDE3D7', thread: '#E0D2C2' }, x));
  const share = d => { let c = 0, p = 0; hs.forEach(h => { if (d < (h.start || 0) || (h.days && !h.days.includes(wdOf(d)))) return; p++; c += h.d[d]; }); return c / p; };
  const neck = () => { const pts = week.map((x, k) => { const t = k / 6, X = 30 + t * 282, Y = 16 + 44 * (1 - Math.pow(2 * t - 1, 2)); return [X, Y, x]; }); return `<svg width="342" height="104" viewBox="0 0 342 104"><path d="M30 16Q171 104 312 16" fill="none" stroke="#DCCDBD" stroke-width="1"/>${pts.map(([X, Y, x]) => { const s = x.fut ? 0 : share(x.d), r = x.fut ? 4 : 6 + 9 * s; return `${x.today ? `<circle cx="${X}" cy="${Y}" r="${r + 4.5}" fill="none" stroke="${gold}" stroke-width="1"/>` : ''}<circle cx="${X}" cy="${Y}" r="${r}" fill="${x.fut ? '#E9DED1' : s >= 1 ? gold : '#D6AC9C'}"/><text x="${X}" y="${Y + 34}" text-anchor="middle" font-size="11" font-weight="600" fill="${x.today ? ink : mut}" font-family="Manrope">${x.w}</text>`; }).join('')}</svg>`; };
  const home = () => `${sb()}
  <div class="hd row"><div class="grow"><h1>Tuesday</h1><p>8 December</p></div><span class="pl">${I('plus', 26, 1.2)}</span></div>
  <div class="ctr" style="margin-top:8px">${neck()}</div>
  <div class="list">${hs.map(h => `<div class="r row ${h.done ? 'on' : ''}"><span class="ck ctr">${I('check', 15, 2.2)}</span><div class="grow"><h3>${h.name}</h3></div><em>${sTxt(h)}</em></div>`).join('')}</div>
  <div class="yl row">${pr(hs[0], 54, { mr: 5.6 })}<div class="grow"><b>Your year in pearls</b><span>Five strings, ${nf(combine(hs).total)} days</span></div>${I('fwd', 18, 1.5)}</div>${hi}`;
  const h = H.water, st = h.st;
  const detail = () => `${sb()}
  <div class="hd row" style="height:48px;padding-top:0"><span class="row lnk grow">${I('back', 20, 1.4)}Today</span><span class="lnk">Edit</span></div>
  <h1 style="text-align:center;font-size:36px;margin-top:4px">${h.name}</h1><p class="sub">${h.desc}</p>
  <div class="ctr" style="margin-top:4px">${ring(pr(h, 328, { r: 83, mr: 4.8, labels: { r: 67, color: '#B9AA9E', size: 5.4, weight: 600, font: 'Manrope' } }), `<b class="big">${st.cur}</b><span class="cap">days in a row</span>`)}</div>
  <p class="leg">One pearl for each week. The fuller the week, the larger the pearl.</p>
  <div class="st3 row"><div><b>${st.total}</b><span>Days</span></div><div><b>${st.best}</b><span>Longest streak</span></div><div><b>${st.weeks.filter(v => v >= 7).length}</b><span>Perfect weeks</span></div></div>
  <div class="two row"><span class="ctr">Edit past days</span><span class="ctr on">${I('check', 17, 2)}Done today</span></div>${hi}`;
  const ideas = [['Morning', [['Drink a glass of water', 'drop'], ['Make the bed', 'home'], ['Stretch for five minutes', 'spark']]], ['Day', [['Walk at lunch', 'sun'], ['No phone at the table', 'heart']]], ['Evening', [['Read ten pages', 'book'], ['Write three lines', 'pen']]]];
  const idea = () => `${sb()}
  <div class="hd row" style="height:48px;padding-top:0"><span class="lnk grow">Cancel</span><span class="lnk" style="color:${mut}">2 of 4 free</span></div>
  <h1 style="font-size:36px;padding:6px 24px 0">Begin with<br>something small</h1>
  <div class="cats row"><span class="on">All</span><span>Morning</span><span>Day</span><span>Evening</span><span>Health</span></div>
  <div class="ideas">${ideas.map(([t, l]) => `<p>${t}</p>${l.map(([n, ic], k) => `<div class="row">${I(ic, 20, 1.4)}<b class="grow">${n}</b><span class="ad ctr ${t === 'Evening' && k === 0 ? 'on' : ''}">${I(t === 'Evening' && k === 0 ? 'check' : 'plus', 15, 1.8)}</span></div>`).join('')}`).join('')}</div>
  <div class="own ctr">${I('pen', 17, 1.5)}Write your own</div>${hi}`;
  DIRS.push({
    n: 18, name: 'Perlenkette', tag: 'String your days like pearls',
    de: 'Elegant und sehr reduziert: jede Woche ist eine Perle, je voller, desto größer, das Jahr wird zur Kette. Home ist eine ruhige Liste mit der laufenden Woche als kleinem Collier, der Kreis wartet im Detail.',
    circle: 'Perlenkette: 53 Wochenperlen, Größe nach Tagen', home: 'Checkliste mit Wochenkette, Kreise erst im Detail', type: 'Fraunces leicht plus Manrope', pos: 'Ruhiger Habit Tracker, edel',
    pal: ['#FAF6F1', '#B9816F', '#D6AC9C', '#E4D6C7', '#40332E'], third: 'Habit ideas', s: [home, detail, idea],
    css: `.d18{--bg:#FAF6F1;--ink:${ink};font-family:${SAN};
    .hd{padding:10px 24px 0;height:92px;align-items:flex-start} h1{font:300 46px ${SER};letter-spacing:-.03em;line-height:1.02;font-variation-settings:"opsz" 144} .hd p{font:italic 300 19px ${SER};color:${gold};margin-top:2px} .pl{color:${gold};margin-top:6px}
    .list{margin:14px 24px 0;border-top:1px solid ${line}} .r{height:64px;border-bottom:1px solid ${line};gap:16px} h3{font:400 20px ${SER};letter-spacing:-.01em} .r em{font-style:normal;font-size:12.5px;color:${mut};font-weight:500}
    .ck{width:28px;height:28px;border-radius:50%;border:1px solid #C9B5A6;color:transparent} .on .ck{background:${gold};border-color:${gold};color:#FAF6F1} .on h3{color:${mut}}
    .yl{position:absolute;left:24px;right:24px;bottom:42px;gap:14px;border:1px solid ${line};border-radius:40px;padding:8px 18px 8px 10px;background:#FDFAF6;color:${gold}} .yl b{display:block;font:400 17px ${SER};color:${ink}} .yl span{font-size:12.5px;color:${mut}}
    .lnk{font-size:15px;font-weight:500;color:${gold};gap:2px} .sub{text-align:center;font:italic 300 17px ${SER};color:${mut}}
    .big{font:300 64px ${SER};letter-spacing:-.03em;line-height:1} .cap{font:italic 300 15px ${SER};color:${mut}} .leg{text-align:center;font-size:13px;color:${mut};padding:0 60px;line-height:1.4}
    .st3{margin:18px 24px 0;border-top:1px solid ${line};border-bottom:1px solid ${line};padding:14px 0} .st3 div{flex:1;text-align:center} .st3 div+div{border-left:1px solid ${line}} .st3 b{display:block;font:300 30px ${SER};letter-spacing:-.02em} .st3 span{font-size:11px;font-weight:600;letter-spacing:.1em;text-transform:uppercase;color:${mut}}
    .two{gap:10px;margin:18px 24px 0} .two span{flex:1;height:50px;border-radius:25px;border:1px solid #C9B5A6;font-size:14.5px;font-weight:600;gap:7px} .two .on{background:${gold};border-color:${gold};color:#FAF6F1}
    .cats{padding:18px 24px 0;gap:18px;font-size:14px;font-weight:500;color:${mut}} .cats .on{color:${ink};box-shadow:0 7px 0 -5.800px ${gold}}
    .ideas{margin:10px 24px 0} .ideas p{font:italic 300 17px ${SER};color:${gold};padding:14px 0 6px;border-bottom:1px solid ${line}} .ideas .row{height:50px;gap:14px;border-bottom:1px solid ${line};color:${mut}} .ideas b{font:400 17.5px ${SER};color:${ink}}
    .ad{width:30px;height:30px;border-radius:50%;border:1px solid #C9B5A6;color:${gold}} .ad.on{background:${gold};border-color:${gold};color:#FAF6F1}
    .own{position:absolute;left:24px;right:24px;bottom:38px;height:52px;border-radius:26px;border:1px solid ${ink};font-size:15px;font-weight:600;gap:8px;background:#FAF6F1}}`
  });
})();

/* ---------- 19 Zwölf Monde ---------- */
(() => {
  const ink = '#28284F', ind = '#34346B', butter = '#F1D27A', off = '#D7D5E8', mut = '#8785A6', bg = '#EFEEF6';
  const hs = [H.read, H.walk, H.meditate, H.journal, H.sleep];
  const mo = (h, size, x = {}) => C.moons(h.st.mrate, Object.assign({ size, on: ind, off, fut: '#C6C4DC', r: 78, mr: 16.5 }, x));
  const home = () => `${sb()}
  <div class="hd row"><div class="grow"><p>Tuesday 8 December</p><h1>Good evening</h1></div><span class="pl ctr">${I('plus', 21, 1.6)}</span></div>
  <div class="list col">${hs.map(h => `<div class="card row">${mo(h, 76)}<div class="grow"><h3>${h.name}</h3><p>${h.desc}</p><em>${sTxt(h)}</em></div><span class="tk ctr ${h.done ? 'on' : ''}">${I('check', 18, 2.2)}</span></div>`).join('')}</div>
  <div class="eve row"><span class="ctr">${I('moon', 19, 1.8)}</span><div class="grow"><b>Evening check-in</b><p>Three habits still open</p></div><em>Start</em></div>${hi}`;
  const h = H.read, st = h.st;
  const detail = () => `${sb()}
  <div class="hd row" style="height:50px;padding-top:0"><span class="pl ctr">${I('back', 20, 1.8)}</span><div class="grow"></div><span class="pl ctr">${I('edit', 18, 1.6)}</span></div>
  <h1 style="text-align:center;font-size:34px">${h.name}</h1><p class="sub">${h.desc}</p>
  <div class="ctr" style="margin-top:8px">${ring(mo(h, 326, { r: 76, mr: 17.5, labels: { r: 49, eq: 1, color: mut, size: 5.6, weight: 600, font: 'Manrope' } }), `<b class="big">${st.cur}</b><span class="cap">nights in a row</span>`)}</div>
  <p class="leg">Each moon is a month. It is full when you kept every day.</p>
  <div class="now row"><div class="grow"><p>Fullest moon</p><b>${MN[st.bestMonth]}</b><span>${st.months[st.bestMonth]} of ${st.mposs[st.bestMonth]} days</span></div><div class="grow"><p>This moon</p><b>December</b><span>${st.months[11]} of ${st.mposs[11]} so far</span></div></div>
  <div class="st3 row"><div><b>${st.total}</b><span>days kept</span></div><div><b>${st.best}</b><span>longest streak</span></div><div><b>${st.rate}%</b><span>of the year</span></div></div>${hi}`;
  const cur = H.journal;
  const eve = () => `<div class="evb">${sb()}
  <div class="hd row" style="height:50px;padding-top:0"><span class="pl ctr">${I('x', 19, 1.8)}</span><div class="grow kick">Evening check-in</div><span style="width:40px"></span></div>
  <div class="pd row">${hs.map((x, k) => `<i class="${k < 3 ? 'on' : k === 3 ? 'cur' : ''}"></i>`).join('')}</div>
  <div class="stack"><div class="back2"></div><div class="back1"></div><div class="qc col"><span class="qi ctr">${I(cur.icon, 30, 1.5)}</span><p>Question 4 of 5</p><h2>Did you write your three lines?</h2><div class="mini ctr">${mo(cur, 96, { r: 76, mr: 17 })}</div><em>${cur.st.cur} nights in a row so far</em></div></div>
  <div class="ans row"><span class="ctr no">Not today</span><span class="ctr yes">${I('check', 20, 2.2)}Yes</span></div>
  <div class="dn row">${hs.slice(0, 3).map(x => `<span class="row">${I(x.done ? 'check' : 'x', 13, 2.6)}${x.name}</span>`).join('')}</div></div>${hi}`;
  DIRS.push({
    n: 19, name: 'Zwölf Monde', tag: 'Twelve moons of small habits',
    de: 'Zwölf Monde im Kreis, jeder Monat nimmt zu, je mehr Tage gelungen sind. Ein Abendritual statt Dauerdruck: einmal am Tag fragt die App Karte für Karte, was heute geklappt hat.',
    circle: 'Zwölf Monde im Kreis, Mondphase nach Monatsquote', home: 'Listenzeilen als Karten mit Mondring, Abend-Check-in unten', type: 'Fraunces, ruhig', pos: 'Abendritual, sanft',
    pal: ['#EFEEF6', '#34346B', '#D7D5E8', '#F1D27A', '#28284F'], third: 'Evening check-in', s: [home, detail, eve],
    css: `.d19{--bg:${bg};--ink:${ink};font-family:${SAN};
    .hd{padding:8px 20px 0 24px;height:78px;gap:8px} .hd p{font-size:13px;font-weight:600;color:${mut}} h1{font:400 35px ${SER};letter-spacing:-.02em;line-height:1.1;font-variation-settings:"SOFT" 100} .pl{width:40px;height:40px;border-radius:20px;background:#F9F8FD;color:${ind}}
    .list{gap:9px;padding:8px 16px 0} .card{background:#F9F8FD;border-radius:26px;height:100px;padding:0 16px 0 12px;gap:14px}
    h3{font:500 20px ${SER};letter-spacing:-.01em} .card p{font-size:13px;color:${mut}} .card em{font-style:normal;font-size:12px;font-weight:700;color:${ind};display:block;margin-top:5px}
    .tk{width:42px;height:42px;border-radius:21px;border:1.500px solid #BDBAD8;color:#CFCDE3} .tk.on{background:${ind};border-color:${ind};color:${butter}}
    .eve{position:absolute;left:16px;right:16px;bottom:34px;height:64px;border-radius:32px;background:${ind};color:#F9F8FD;padding:0 20px 0 10px;gap:12px} .eve span{width:44px;height:44px;border-radius:22px;background:rgba(255,255,255,.12);color:${butter}} .eve b{font-size:15.5px;font-weight:700} .eve p{font-size:12.5px;opacity:.7} .eve em{font-style:normal;font-size:14px;font-weight:700;color:${butter}}
    .sub{text-align:center;font-size:14.5px;color:${mut}} .big{font:400 46px ${SER};letter-spacing:-.03em;line-height:1} .cap{font-size:11.5px;font-weight:600;color:${mut}}
    .leg{text-align:center;font:italic 400 14px ${SER};color:${mut};padding:2px 50px 0}
    .now{margin:14px 16px 0;background:#F9F8FD;border-radius:26px;padding:14px 20px;gap:10px} .now p{font-size:11.5px;font-weight:700;letter-spacing:.08em;text-transform:uppercase;color:${mut}} .now b{display:block;font:500 21px ${SER}} .now span{font-size:13px;color:${mut}}
    .st3{margin:9px 16px 0;background:#F9F8FD;border-radius:26px;padding:14px 0} .st3 div{flex:1;text-align:center} .st3 div+div{border-left:1px solid #E3E1F0} .st3 b{display:block;font:400 26px ${SER};letter-spacing:-.02em} .st3 span{font-size:12px;color:${mut};font-weight:600}
    .evb{position:absolute;inset:0;background:#E6E4F1} .kick{text-align:center;font-size:12px;font-weight:700;letter-spacing:.14em;text-transform:uppercase;color:${mut}}
    .pd{justify-content:center;gap:6px;margin-top:6px} .pd i{width:34px;height:4px;border-radius:2px;background:#CFCDE3} .pd .on{background:${ind}} .pd .cur{background:${butter}}
    .stack{position:relative;margin:34px 28px 0;height:440px} .back1,.back2{position:absolute;left:14px;right:14px;top:-12px;height:100px;border-radius:34px;background:#F1F0F8} .back2{left:30px;right:30px;top:-23px;background:#ECEAF5}
    .qc{position:absolute;inset:0;background:#F9F8FD;border-radius:36px;align-items:center;padding:34px 28px 0;box-shadow:0 20px 40px -24px rgba(40,40,90,.5)} .qi{width:68px;height:68px;border-radius:34px;background:#ECEAF6;color:${ind}} .qc p{font-size:12px;font-weight:700;letter-spacing:.1em;text-transform:uppercase;color:${mut};margin-top:22px}
    h2{font:400 32px ${SER};letter-spacing:-.02em;text-align:center;line-height:1.12;margin-top:8px;font-variation-settings:"SOFT" 100} .mini{margin-top:20px} .qc em{font:italic 400 15px ${SER};color:${mut};margin-top:12px}
    .ans{gap:12px;margin:26px 28px 0} .ans span{flex:1;height:60px;border-radius:30px;font-size:16.5px;font-weight:700;gap:8px} .no{border:1.500px solid #BDBAD8;color:${ind}} .yes{background:${ind};color:${butter}}
    .dn{justify-content:center;gap:14px;margin-top:22px;font-size:12.5px;font-weight:600;color:${mut}} .dn span{gap:4px}}`
  });
})();

/* ---------- 20 Fächer ---------- */
(() => {
  const ink = '#1D2033', mut = '#8B8FA3', surf = '#F5F5F8';
  const hs = [[H.walk, '#F8964A'], [H.read, '#6C84E8'], [H.yoga, '#F2708A'], [H.meditate, '#2FB894']];
  const sbt = (h, c, size, x = {}) => C.sunburst(h.d, h.st, Object.assign({ size, on: c, off: tint(c, .17), fut: '#ECECF1' }, x));
  const home = () => `${sb()}
  <div class="top row"><span class="ib ctr">${I('gear', 21, 1.9)}</span><b class="grow wm">Pixi</b><span class="ib ctr">${I('chart', 20, 2)}</span><span class="ib ctr on">${I('plus', 21, 2.4)}</span></div>
  <div class="cats row"><span class="on">All</span><span>Morning</span><span>Day</span><span>Evening</span><span>Health</span></div>
  <div class="list col">${hs.map(([h, c]) => `<div class="card row" style="--c:${c};--t:${tint(c, .17)}"><div class="grow col"><div class="row hd"><span class="ico ctr">${I(h.icon, 20, 2)}</span><div class="grow"><h3>${h.name}</h3><p>${h.desc}</p></div></div>
    <div class="tb ctr ${h.done ? 'on' : ''}">${I('check', 16, 3)}${h.done ? 'Done today' : 'Mark as done'}</div></div>${ring(sbt(h, c, 104), `<b class="sn">${h.st.cur}</b>`)}</div>`).join('')}</div>
  <div class="sw row"><span class="ctr on">${I('ring', 19, 2)}</span><span class="ctr">${I('list', 19, 2)}</span><span class="ctr">${I('cal', 19, 2)}</span></div>${hi}`;
  const [h, c] = hs[0], st = h.st;
  const detail = () => `${sb()}
  <div class="top row"><span class="ib ctr">${I('back', 21, 2.2)}</span><b class="grow nt">${h.name}</b><span class="ib ctr">${I('edit', 19, 2)}</span></div>
  <div class="ctr" style="margin-top:8px">${ring(sbt(h, c, 312, { radii: [33, 51, 54, 73, 76, 98] }), `<b class="big">${st.cur}</b><span class="cap">days</span>`)}</div>
  <div class="lg row"><span class="row"><i class="a" style="--c:${c}"></i>Months</span><span class="row"><i class="b" style="--c:${c}"></i>Weeks</span><span class="row"><i class="c" style="--c:${c}"></i>Days</span></div>
  <div class="chips row"><span class="row" style="color:${c}">${I('flame', 15, 2.2)}<b>${st.cur}</b></span><span class="row">${I('repeat', 15, 2)}<b>Daily</b></span><span class="row">${I('bell', 15, 2)}<b>07:15</b></span></div>
  <div class="g4"><div><span>Completions</span><b>${st.total}</b></div><div><span>Completion rate</span><b>${st.rate}%</b></div><div><span>Current streak</span><b>${st.cur}</b></div><div><span>Best streak</span><b>${st.best}</b></div></div>${hi}`;
  const pro = () => `${sb()}
  <div class="top row"><span class="ib ctr">${I('x', 20, 2.2)}</span><span class="grow"></span><span class="rs">Restore</span></div>
  <div class="fan ctr">${[['#6C84E8', H.read, -52, 14], ['#F2708A', H.yoga, -26, 4], ['#F8964A', H.walk, 0, 0], ['#2FB894', H.meditate, 26, 4], ['#E5B91F', H.water, 52, 14]].map(([cc, x, dx, dy], k) => `<div style="transform:translate(${dx * 1.9}px,${dy}px);z-index:${k === 2 ? 3 : k % 4 ? 2 : 1}">${C.sunburst(x.d, x.st, { size: k === 2 ? 116 : k % 4 ? 96 : 78, on: cc, off: tint(cc, .25), fut: tint(cc, .25) })}</div>`).join('')}</div>
  <h1>Pixi Pro</h1><p class="pp">You have used your 4 free habits. Go Pro for the whole picture.</p>
  <div class="ben">${[['Unlimited habits', 'ring'], ['Home screen widgets', 'grid'], ['Statistics for every habit', 'chart'], ['Up to 3 reminders per habit', 'bell']].map(([t, ic]) => `<div class="row"><span class="ctr">${I(ic, 17, 2.2)}</span>${t}</div>`).join('')}</div>
  <div class="plans row"><div><span>Lifetime</span><b>$29.99</b><em>once</em></div><div class="on"><i>Popular</i><span>Annual</span><b>$11.99</b><em>per year</em></div><div><span>Monthly</span><b>$1.99</b><em>per month</em></div></div>
  <div class="btn ctr">Continue</div><p class="fine">Cancel anytime. Terms and Privacy.</p>${hi}`;
  DIRS.push({
    n: 20, name: 'Fächer', tag: 'Months, weeks, days. Done.',
    de: 'Für alle, die Zahlen mögen: innen zwölf Monate, in der Mitte die Wochen, außen jeder einzelne Tag. Dazu das nüchternste HabitKit-Gerüst mit breitem Haken-Knopf, Kategorien und einer klaren Pro-Seite.',
    circle: 'Sunburst in drei Ebenen: Monate, Wochen, Tage', home: 'HabitKit-Karten mit breitem Haken-Knopf und Kategorien', type: 'Manrope, kräftig', pos: 'Habit Tracker, datenreich',
    pal: ['#FFFFFF', '#F8964A', '#6C84E8', '#F2708A', '#2FB894', '#E5B91F', '#1D2033'], third: 'Pro paywall', s: [home, detail, pro],
    css: `.d20{--bg:#fff;--ink:${ink};font-family:${SAN};
    .top{height:52px;padding:0 16px;gap:8px} .ib{width:42px;height:42px;border-radius:21px;background:${surf}} .ib.on{background:${ink};color:#fff} .wm{font-size:22px;font-weight:800;letter-spacing:-.03em;padding-left:6px} .nt{text-align:center;font-size:17px;font-weight:700}
    .cats{padding:8px 16px 12px;gap:8px} .cats span{height:34px;border-radius:17px;padding:0 14px;display:grid;place-items:center;background:${surf};font-size:13.5px;font-weight:700;color:${mut}} .cats .on{background:${ink};color:#fff}
    .list{gap:10px;padding:0 16px} .card{background:${surf};border-radius:24px;padding:13px 12px 13px 14px;gap:12px;height:132px} .card>.col{align-self:stretch}
    .hd{gap:11px} .ico{width:40px;height:40px;border-radius:13px;background:var(--t);color:var(--c)} h3{font-size:16.500px;font-weight:800;letter-spacing:-.015em} .card p{font-size:12.5px;color:${mut};font-weight:500}
    .tb{margin-top:auto;height:40px;border-radius:13px;background:var(--t);color:var(--c);font-size:14px;font-weight:800;gap:7px} .tb.on{background:var(--c);color:#fff} .sn{font-size:16px;font-weight:800;letter-spacing:-.02em}
    .sw{position:absolute;left:50%;transform:translateX(-50%);bottom:26px;background:rgba(255,255,255,.92);border:1px solid #E4E4EC;border-radius:24px;padding:4px;gap:2px;box-shadow:0 8px 20px -10px rgba(30,30,60,.3)} .sw span{width:48px;height:38px;border-radius:19px;color:#B4B7C6} .sw .on{background:${surf};color:${ink}}
    .big{font-size:40px;font-weight:800;letter-spacing:-.04em;line-height:1} .cap{font-size:11.5px;color:${mut};font-weight:700}
    .lg{justify-content:center;gap:18px;font-size:12.5px;font-weight:700;color:${mut};margin-top:8px} .lg span{gap:6px} .lg i{width:16px;height:16px;border-radius:50%;border:2px solid #DCDCE6} .lg .a{border-width:5px;border-color:var(--c)} .lg .b{box-shadow:inset 0 0 0 3px #fff,inset 0 0 0 6px var(--c)} .lg .c{border-color:var(--c)}
    .chips{justify-content:center;gap:8px;margin-top:14px} .chips span{height:34px;border-radius:12px;background:${surf};padding:0 12px;gap:6px;font-size:13.5px;color:${mut}} .chips b{color:${ink};font-weight:800}
    .g4{display:grid;grid-template-columns:1fr 1fr;gap:10px;padding:14px 16px 0} .g4 div{background:${surf};border-radius:20px;padding:13px 16px} .g4 span{font-size:12.5px;font-weight:700;color:${mut}} .g4 b{display:block;font-size:28px;font-weight:800;letter-spacing:-.03em}
    .rs{font-size:14.5px;font-weight:700;color:${mut};padding-right:6px} .fan{height:128px;margin-top:6px;position:relative} .fan div{position:absolute;background:#fff;border-radius:50%;padding:4px;line-height:0}
    h1{font-size:34px;font-weight:800;letter-spacing:-.035em;text-align:center;margin-top:10px} .pp{text-align:center;font-size:14.5px;color:${mut};font-weight:500;padding:4px 50px 0;line-height:1.35}
    .ben{margin:16px 24px 0} .ben .row{height:42px;gap:12px;font-size:15.5px;font-weight:700} .ben span{width:32px;height:32px;border-radius:10px;background:${surf}} .ben .row:nth-child(1) span{color:#F8964A;background:${tint('#F8964A', .15)}} .ben .row:nth-child(2) span{color:#6C84E8;background:${tint('#6C84E8', .15)}} .ben .row:nth-child(3) span{color:#F2708A;background:${tint('#F2708A', .15)}} .ben .row:nth-child(4) span{color:#2FB894;background:${tint('#2FB894', .15)}}
    .plans{gap:8px;padding:16px 16px 0;align-items:stretch} .plans div{flex:1;border:1.500px solid #E4E4EC;border-radius:20px;padding:16px 0 13px;text-align:center;position:relative} .plans span{display:block;font-size:12.5px;font-weight:700;color:${mut}} .plans b{display:block;font-size:21px;font-weight:800;letter-spacing:-.02em;margin:3px 0 1px} .plans em{font-style:normal;font-size:11.5px;color:${mut};font-weight:600}
    .plans .on{border:2px solid ${ink};background:${surf}} .plans i{position:absolute;left:50%;top:-10px;transform:translateX(-50%);font-style:normal;font-size:10.5px;font-weight:800;background:${ink};color:#fff;border-radius:9px;padding:3px 9px}
    .btn{margin:16px 16px 0;height:58px;border-radius:20px;background:${ink};color:#fff;font-size:17px;font-weight:800} .fine{text-align:center;font-size:12px;color:${mut};margin-top:10px;font-weight:500}}`
  });
})();
