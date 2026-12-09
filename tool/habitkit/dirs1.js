// Directions 1 to 5
const RND = 'ui-rounded,"SF Pro Rounded","Arial Rounded MT Bold",Manrope,sans-serif';
const SER = 'Fraunces,ui-serif,Georgia,serif';
const SAN = 'Manrope,-apple-system,sans-serif';
const SYS = '-apple-system,"SF Pro Text","Helvetica Neue",sans-serif';
const nf = n => n.toLocaleString('en-US');
const sTxt = h => h.days ? `${h.st.cur} in a row` : `${h.st.cur} days`;
const doneN = l => l.filter(h => h.done).length;
const tint = (c, t, base = '#ffffff') => mix(base, c, t);

/* ---------- 1 Ringraster ---------- */
(() => {
  const hs = [[H.walk, '#E9A13B'], [H.read, '#2A9D94'], [H.yoga, '#8E5A7E'], [H.journal, '#E56B52'], [H.meditate, '#7FA36B']];
  const wr = (h, c, size, x = {}) => C.weekRing(h.d, Object.assign({ size, on: c, off: tint(c, .17), fut: '#F2EDE6', r0: 46 }, x));
  const home = () => `${sb()}
  <div class="top row"><span class="ib">${I('sliders', 20)}</span><div class="grow row logo" style="padding-left:12px">${cat(30, 'margin:-4px -2px 0 0')}<b>Pixi</b></div><span class="ib" style="margin-right:8px">${I('chart', 19, 2)}</span><span class="ib add">${I('plus', 20, 2.3)}</span></div>
  <div class="sub row"><span class="grow">Tuesday, 8 December</span><b>${doneN(hs.map(x => x[0]))} of 5 done</b></div>
  <div class="list col">${hs.map(([h, c]) => `<div class="card row" style="--c:${c};--t:${tint(c, .15)}">
    <div class="grow col"><div class="row hd"><span class="ico ctr">${I(h.icon, 20)}</span><div class="grow"><h3>${h.name}</h3><p>${h.desc}</p></div></div>
    <div class="row chips"><span class="row">${I('flame', 13, 2.2)}${sTxt(h)}</span><span>${h.st.rate}%</span></div></div>
    ${ring(wr(h, c, 100), `<span class="tick ctr ${h.done ? 'on' : ''}">${I('check', 18, 2.8)}</span>`)}
  </div>`).join('')}</div>${hi}`;
  const [h, c] = hs[0];
  const detail = () => `${sb()}
  <div class="top row"><span class="ib">${I('back', 20, 2.2)}</span><div class="grow ctr"><b class="nt">${h.name}</b></div><span class="ib">${I('edit', 19)}</span></div>
  <div class="ctr" style="margin-top:2px">${ring(wr(h, c, 322, { r0: 44, r1: 89, labels: { r: 95.500, color: '#91877C', size: 5.6 } }), `<span style="color:${c}">${I('flame', 22, 2)}</span><b class="big">${h.st.cur}</b><span class="cap">day streak</span>`)}</div>
  <div class="stats row" style="--c:${c}"><div><b>${h.st.total}</b><span>Days done</span></div><div><b>${h.st.best}</b><span>Best streak</span></div><div><b>${h.st.rate}%</b><span>Completed</span></div></div>
  <div class="calc" style="--c:${c};--t:${tint(c, .15)}"><div class="row ch"><b class="grow">December 2026</b>${I('back', 16, 2.2)}<span style="opacity:.3;margin-left:14px">${I('fwd', 16, 2.2)}</span></div>${cal(h, 11)}</div>${hi}`;
  const nc = '#D7739A';
  const add = () => `${sb()}
  <div class="dim"></div>
  <div class="sheet"><i class="grab"></i>
    <div class="row sh"><span class="lnk">Cancel</span><b class="grow" style="text-align:center">New habit</b><span class="lnk" style="color:${nc};font-weight:700">Save</span></div>
    <div class="row prev">${ring(C.weekRing(new Array(365).fill(0), { size: 76, on: nc, off: tint(nc, .2), fut: tint(nc, .2), r0: 46 }), `<span style="color:${nc}">${I('moon', 22)}</span>`)}<div class="grow"><div class="inp">Evening stretch</div><div class="inp sm">5 minutes before bed</div></div></div>
    <label>Icon</label><div class="row pick">${['moon', 'sun', 'book', 'drop', 'leaf', 'heart', 'dumbbell'].map((n, k) => `<span class="ctr ${k ? '' : 'sel'}" style="--c:${nc}">${I(n, 21)}</span>`).join('')}</div>
    <label>Color</label><div class="row pick sw">${['#D7739A', '#E56B52', '#E9A13B', '#7FA36B', '#2A9D94', '#6C8FC7', '#8E5A7E'].map((x, k) => `<span class="${k ? '' : 'sel'}" style="--c:${x}"></span>`).join('')}</div>
    <label>Repeat</label><div class="row seg"><span class="on">Every day</span><span>Times per week</span></div>
    <div class="row wds">${['M', 'T', 'W', 'T', 'F', 'S', 'S'].map(x => `<span class="ctr" style="--c:${nc}">${x}</span>`).join('')}</div>
    <div class="rowi row"><span class="ctr ri">${I('bell', 19)}</span><span class="grow">Reminder</span><b>21:30</b><i class="tog"></i></div>
    <div class="btn ctr" style="background:${nc}">Create habit</div>
  </div>${hi}`;
  DIRS.push({
    n: 1, name: 'Ringraster', tag: 'Habit tracker with a year ring',
    de: 'Am nächsten an HabitKit: dieselben Karten, aber das Kachelraster ist zum Ring gebogen und der Abhak-Knopf sitzt in seiner Mitte. Jede Gewohnheit hat ihre eigene Farbe.',
    circle: 'Wochenraster als Ring, 53 Wochen, 7 Wochentagsringe', home: 'Karten mit Ring und Haken in der Mitte', type: 'Manrope, klar', pos: 'Habit Tracker',
    pal: ['#FAF6F0', '#E9A13B', '#2A9D94', '#8E5A7E', '#E56B52', '#7FA36B'], third: 'Add habit', s: [home, detail, add],
    css: `.d1{--bg:#FAF6F0;--ink:#2A2521;font-family:${SAN};
    .top{height:50px;padding:0 18px} .ib{width:38px;height:38px;border-radius:19px;background:#fff;display:grid;place-items:center;box-shadow:0 1px 2px rgba(60,40,20,.08)} .ib.add{background:#2A2521;color:#fff}
    .logo b{font-size:21px;font-weight:800;letter-spacing:-.02em} .nt{font-size:17px;font-weight:700}
    .sub{padding:8px 22px 10px;font-size:13.5px;color:#91877C} .sub b{color:#2A2521;font-weight:700}
    .list{gap:10px;padding:0 16px} .card{background:#fff;border-radius:24px;padding:12px 12px 12px 16px;height:124px;box-shadow:0 1px 2px rgba(60,40,20,.06)}
    .hd{gap:12px} .ico{width:40px;height:40px;border-radius:13px;background:var(--t);color:var(--c)} h3{font-size:17px;font-weight:700;letter-spacing:-.01em} .card p{font-size:13px;color:#91877C;margin-top:1px}
    .chips{gap:6px;margin-top:14px} .chips span{font-size:12.5px;font-weight:700;color:#6b625a;background:#F6F1EA;border-radius:10px;padding:5px 9px;gap:4px} .chips svg{color:var(--c)}
    .tick{width:40px;height:40px;border-radius:20px;border:2.5px solid var(--c);color:var(--c);background:#fff} .tick svg{opacity:.35} .tick.on{background:var(--c);color:#fff} .tick.on svg{opacity:1}
    .big{font-size:50px;font-weight:800;letter-spacing:-.03em;line-height:1} .cap{font-size:13px;color:#91877C;font-weight:600}
    .stats{gap:10px;padding:8px 16px 0} .stats div{flex:1;background:#fff;border-radius:20px;padding:13px 14px} .stats b{display:block;font-size:24px;font-weight:800;letter-spacing:-.02em} .stats span{font-size:12.5px;color:#91877C;font-weight:600}
    .calc{margin:10px 16px 0;background:#fff;border-radius:24px;padding:14px 14px 10px} .ch{padding:0 6px 8px;font-size:15px} .ch b{font-weight:700}
    .cal em{font-size:11px;color:#b0a698;font-weight:700;padding-bottom:4px} .cal span{width:30px;height:30px;margin:2px auto;border-radius:15px;display:grid;place-items:center;font-size:13px;font-weight:600;color:#6b625a;background:var(--t)}
    .cal .on{background:var(--c);color:#fff} .cal .fut{background:none;color:#c9c0b4} .cal .tod{box-shadow:0 0 0 2px #fff,0 0 0 4px var(--c)}
    .dim{position:absolute;inset:0;background:#E9E2D8} .sheet{position:absolute;left:0;right:0;top:66px;bottom:0;background:#FAF6F0;border-radius:34px 34px 0 0;padding:10px 20px 0;box-shadow:0 -8px 30px rgba(60,40,20,.12)}
    .grab{display:block;width:40px;height:5px;border-radius:3px;background:#d9d0c4;margin:0 auto 10px} .sh{height:40px;font-size:16px} .sh b{font-weight:700} .lnk{color:#91877C;font-weight:600}
    .prev{gap:14px;background:#fff;border-radius:24px;padding:12px 14px;margin-top:10px} .inp{font-size:19px;font-weight:700;padding:6px 0 8px;border-bottom:1.500px solid #EFE8DE} .inp.sm{font-size:14.5px;font-weight:500;color:#91877C;border:0;padding-bottom:0}
    label{display:block;font-size:12.5px;font-weight:700;color:#91877C;text-transform:uppercase;letter-spacing:.07em;margin:18px 4px 9px}
    .pick{gap:8px} .pick span{width:43px;height:43px;border-radius:14px;background:#fff;color:#6b625a} .pick .sel{background:var(--c);color:#fff}
    .sw span{border-radius:50%;background:var(--c);width:36px;height:36px;margin-right:6.500px} .sw .sel{box-shadow:0 0 0 3px #FAF6F0,0 0 0 5.500px var(--c)}
    .seg{background:#EFE8DE;border-radius:15px;padding:4px} .seg span{flex:1;text-align:center;padding:10px 0;font-size:14.5px;font-weight:600;color:#91877C;border-radius:12px} .seg .on{background:#fff;color:#2A2521}
    .wds{justify-content:space-between;margin-top:12px} .wds span{width:42px;height:42px;border-radius:21px;background:var(--c);color:#fff;font-size:14px;font-weight:700}
    .rowi{background:#fff;border-radius:18px;padding:10px 12px;margin-top:16px;gap:12px;font-size:15.5px;font-weight:600} .ri{width:36px;height:36px;border-radius:12px;background:#F6F1EA} .rowi b{font-weight:700;color:#91877C}
    .tog{width:48px;height:29px;border-radius:15px;background:${nc};position:relative} .tog::after{content:"";position:absolute;right:3px;top:3px;width:23px;height:23px;border-radius:50%;background:#fff}
    .btn{height:56px;border-radius:20px;color:#fff;font-size:17px;font-weight:700;margin-top:18px}}`
  });
})();

/* ---------- 2 Zitrus ---------- */
(() => {
  const hs = [[H.walk, '#F28B5B'], [H.read, '#E8B23A'], [H.yoga, '#86B08A'], [H.water, '#5BA9A0'], [H.journal, '#EC7A7E'], [H.meditate, '#A4BC55']];
  const cz = (h, c, size, x = {}) => { const sc = x.sc || 1.15; return C.monthWedges(h.d, Object.assign({ size, on: c, off: tint(c, .2), fut: '#F5EBDD', ri: 27 * sc, step: 6.7 * sc }, x)); };
  const n = doneN(hs.map(x => x[0]));
  const tabs = k => `<div class="tabs row">${['home', 'ring', 'user'].map((x, j) => `<span class="ctr ${j === k ? 'on' : ''}">${I(x, 23, 2)}</span>`).join('')}</div>`;
  const home = () => `${sb()}
  <div class="hd row"><div class="grow"><p>Tuesday, 8 December</p><h1>Hello Mia</h1></div><span class="add ctr">${I('plus', 24, 2.6)}</span></div>
  <div class="prog row"><b>${n} of 6</b><span class="grow">done today</span>${hs.map(([h, c]) => `<i style="background:${h.done ? c : '#F1E4D3'}"></i>`).join('')}</div>
  <div class="grid">${hs.map(([h, c]) => `<div class="card col" style="--c:${c}"><span class="tk ctr ${h.done ? 'on' : ''}">${I('check', 16, 3.2)}</span>${cz(h, c, 108)}<h3>${h.name}</h3><p>${sTxt(h)}</p></div>`).join('')}</div>
  ${tabs(0)}${hi}`;
  const [h, c] = hs[0], st = h.st;
  const detail = () => `${sb()}
  <div class="hd row" style="padding-top:2px"><span class="rb ctr">${I('back', 21, 2.4)}</span><div class="grow" style="text-align:center"><h2>${h.name}</h2><p>${h.desc}</p></div><span class="rb ctr">${I('dots', 21, 3)}</span></div>
  <div class="ctr" style="margin-top:6px">${ring(cz(h, c, 316, { sc: 1.04, labels: { r: 94.500, eq: 1, long: 1, color: '#B09A86', size: 5.4, weight: 700 } }), `<b class="big" style="color:${c}">${st.cur}</b><span class="cap">day streak</span>`)}</div>
  <div class="pills row" style="--c:${c}"><div><b>${st.total}</b><span>days done</span></div><div><b>${st.best}</b><span>best streak</span></div><div><b>${st.rate}%</b><span>of the year</span></div></div>
  <div class="mc" style="--c:${c}"><div class="row"><div class="grow"><p>Juiciest slice</p><h3>${MN[st.bestMonth]}</h3></div><b class="frac">${st.months[st.bestMonth]} of ${st.mposs[st.bestMonth]}</b></div>
  <div class="bars row">${st.mrate.map((v, m) => `<div class="col"><i style="height:${Math.round(8 + 44 * v)}px;${m === st.bestMonth ? '' : 'opacity:.38'}"></i><em>${MI[m]}</em></div>`).join('')}</div></div>${hi}`;
  const app = (c, ic) => `<span class="app ctr" style="background:${c}">${I(ic, 30, 1.9)}</span>`;
  const wid = () => `<div class="wall">${sb()}
  <div class="wrow row">
    <div class="w sm col" style="--c:${hs[0][1]}"><div class="row"><span class="grow wl">${hs[0][0].name}</span><span class="tk ctr on">${I('check', 14, 3.4)}</span></div><div class="ctr grow">${cz(hs[0][0], hs[0][1], 112)}</div></div>
    <div class="w sm col" style="--c:${hs[2][1]}"><div class="row"><span class="grow wl">Yoga</span><span class="tk ctr">${I('check', 14, 3.4)}</span></div><div class="ctr grow">${cz(hs[2][0], hs[2][1], 112)}</div></div>
  </div>
  <div class="w md"><div class="row" style="margin-bottom:8px"><b class="grow wt">Today</b><span class="wn">${n} of 6</span></div>
    ${[hs[3], hs[4], hs[1]].map(([h, c]) => `<div class="row wr" style="--c:${c}">${cz(h, c, 34, { dr: 3.2 })}<span class="grow">${h.name}</span><em>${sTxt(h)}</em><span class="tk ctr ${h.done ? 'on' : ''}">${I('check', 13, 3.4)}</span></div>`).join('')}</div>
  <div class="apps row">${app('#F6C453', 'image')}${app('#8CB7E0', 'cal')}${app('#F3A18E', 'heart')}${app('#9FC9A4', 'clock')}</div>
  <div class="lbl row"><span>Photos</span><span>Calendar</span><span>Health</span><span>Clock</span></div>
  <div class="dock row">${app('#7BC47F', 'user')}${app('#F28B5B', 'ring')}${app('#6FB3E8', 'list')}${app('#F2C063', 'star')}</div></div>${hi}`;
  DIRS.push({
    n: 2, name: 'Zitrus', tag: 'Twelve slices of your year',
    de: 'Das Jahr als aufgeschnittene Zitrusfrucht: zwölf Monatsspalten, gefüllt mit Tagespunkten. Rund, saftig und freundlich, im Zweierraster wie eine Obstschale.',
    circle: 'Zwölf Monatskeile mit Tagespunkten', home: 'Zweispaltiges Raster aus Kreiskarten', type: 'System Rounded, fett', pos: 'Habit Tracker, verspielt',
    pal: ['#FFF4E6', '#F28B5B', '#E8B23A', '#86B08A', '#5BA9A0', '#EC7A7E', '#A4BC55'], third: 'Home screen widgets', s: [home, detail, wid],
    css: `.d2{--bg:#FFF4E6;--ink:#3D2B1F;font-family:${RND};
    .hd{padding:8px 22px 0;gap:10px} .hd p{font-size:14px;color:#A58E7C;font-weight:600} h1{font-size:32px;font-weight:800;letter-spacing:-.01em;line-height:1.1} h2{font-size:19px;font-weight:800}
    .add{width:48px;height:48px;border-radius:24px;background:#F28B5B;color:#fff;box-shadow:0 6px 14px -4px rgba(242,139,91,.7)} .rb{width:42px;height:42px;border-radius:21px;background:#fff}
    .prog{margin:14px 16px 12px;background:#fff;border-radius:22px;height:46px;padding:0 16px;gap:5px;font-size:15px;color:#A58E7C;font-weight:600} .prog b{color:#3D2B1F;font-weight:800;margin-right:1px} .prog i{width:15px;height:15px;border-radius:50%}
    .grid{display:grid;grid-template-columns:1fr 1fr;gap:12px;padding:0 16px} .card{background:#fff;border-radius:30px;height:178px;align-items:center;padding-top:14px;position:relative}
    h3{font-size:16px;font-weight:800;margin-top:7px} .card p{font-size:12.5px;color:#A58E7C;font-weight:600}
    .tk{width:27px;height:27px;border-radius:14px;background:#F6EDE1;color:#fff} .tk.on{background:var(--c)} .card .tk{position:absolute;right:12px;top:12px}
    .tabs{position:absolute;left:50%;bottom:26px;transform:translateX(-50%);background:#fff;border-radius:32px;padding:6px;gap:4px;box-shadow:0 10px 26px -8px rgba(120,70,30,.35)} .tabs span{width:58px;height:48px;border-radius:26px;color:#C2AE9C} .tabs .on{background:#FFE9DC;color:#F28B5B}
    .big{font-size:44px;font-weight:800;line-height:1} .cap{font-size:12px;color:#A58E7C;font-weight:700}
    .pills{gap:8px;padding:10px 16px 0} .pills div{flex:1;background:#fff;border-radius:24px;padding:12px 0;text-align:center} .pills b{display:block;font-size:23px;font-weight:800;color:var(--c)} .pills span{font-size:12px;color:#A58E7C;font-weight:700}
    .mc{margin:10px 16px 0;background:#fff;border-radius:30px;padding:16px 18px 12px} .mc p{font-size:12.5px;color:#A58E7C;font-weight:700} .mc h3{margin:0;font-size:20px} .frac{background:var(--c);color:#fff;border-radius:14px;padding:6px 12px;font-size:14px;font-weight:800}
    .bars{gap:6px;margin-top:10px;align-items:flex-end} .bars div{flex:1;align-items:center;justify-content:flex-end;height:70px} .bars i{width:100%;border-radius:7px;background:var(--c)} .bars em{font-style:normal;font-size:10.5px;color:#B8A492;font-weight:700;margin-top:4px}
    .wall{position:absolute;inset:0;background:linear-gradient(170deg,#FFE7CF,#FFD0B5 60%,#F9B9A4)} .wrow{gap:18px;padding:22px 26px 0}
    .w{background:#FFFBF5;border-radius:26px;box-shadow:0 8px 22px -10px rgba(150,70,30,.35)} .w.sm{width:160px;height:160px;padding:13px 13px 8px} .wl{font-size:13.5px;font-weight:800} .w.md{margin:18px 26px 0;padding:14px 16px 10px;height:168px}
    .wt{font-size:16px;font-weight:800} .wn{font-size:13px;font-weight:700;color:#A58E7C} .wr{gap:10px;height:38px;font-size:14.5px;font-weight:700} .wr em{font-style:normal;font-size:12px;color:#A58E7C;font-weight:600}
    .apps{padding:26px 30px 0;justify-content:space-between} .app{width:62px;height:62px;border-radius:16px;color:#fff} .lbl{padding:5px 30px 0;justify-content:space-between} .lbl span{width:62px;text-align:center;font:500 11.5px ${SYS};color:#5b3a2a}
    .dock{position:absolute;left:14px;right:14px;bottom:22px;height:92px;border-radius:34px;background:rgba(255,255,255,.45);justify-content:space-between;padding:0 16px}}`
  });
})();

/* ---------- 3 Jahresringe ---------- */
(() => {
  const clay = '#B4613F', off = '#E4D8C6', fut = '#ECE4D6';
  const hs = [H.walk, H.read, H.yoga, H.journal, H.sleep];
  const mr = (d, size, x = {}) => C.monthRings(d, Object.assign({ size, on: clay, off, fut, r0: 20 }, x));
  const tabs = k => `<div class="tabs row">${['Today', 'Year', 'Archive'].map((t, j) => `<span class="${j === k ? 'on' : ''}">${t}</span>`).join('')}</div>`;
  const home = () => `${sb()}
  <div class="kick row"><span class="grow">Tuesday 8 December</span>${I('plus', 24, 1.4)}</div>
  <h1>This year</h1><p class="lead">Day 342. ${['No', 'One', 'Two', 'Three', 'Four', 'Five'][doneN(hs)]} of five habits kept today.</p>
  <div class="rows">${hs.map(h => `<div class="r row">${mr(h.d, 76, { g: 0, fillf: .6, r0: 16 })}<div class="grow"><h3>${h.name}</h3><p>${h.desc}</p><em>${sTxt(h)}</em></div><span class="ck ctr ${h.done ? 'on' : ''}">${I('check', 17, 2)}</span></div>`).join('')}</div>
  ${tabs(0)}${hi}`;
  const h = H.walk, st = h.st;
  const detail = () => `${sb()}
  <div class="kick row"><span class="row grow" style="gap:4px;margin-left:-6px">${I('back', 18, 1.6)}Today</span><span>Edit</span></div>
  <h1 style="font-size:34px">${h.name}</h1><p class="lead">${h.desc}</p>
  <div class="ctr" style="margin:14px 0 8px">${mr(h.d, 306)}</div>
  <p class="leg">January at the heart, December at the bark.</p>
  <div class="tbl"><div><b>${st.cur}</b><span>Current streak</span></div><div><b>${st.best}</b><span>Longest streak</span></div><div><b>${st.total}</b><span>Days this year</span></div>
  <div><b>${st.rate}%</b><span>Of all days</span></div><div><b>${M3[st.bestMonth]}</b><span>Best month</span></div><div><b>${WD[st.wdays.indexOf(Math.max(...st.wdays))]}</b><span>Best weekday</span></div></div>${hi}`;
  const y25 = pastYear(h, 301, .93, .6), y24 = pastYear(h, 407, .8, .42);
  const arch = () => `${sb()}
  <div class="kick row"><span class="grow">Archive</span><span class="row" style="gap:3px">${h.name}${I('down', 15, 1.6)}</span></div>
  <h1>Three rings</h1><p class="lead">Every year adds one. Put them side by side.</p>
  <div class="yr big row">${mr(h.d, 178)}<div><h2>2026</h2><p>${st.total} days so far</p><p>${st.rate}% kept</p><em>Growing</em></div></div>
  <div class="yrs row"><div class="yr">${mr(y25.d, 158, { today: 364 })}<h2>2025</h2><p>${y25.st.total} days, ${y25.st.rate}%</p></div><div class="yr">${mr(y24.d, 158, { today: 364 })}<h2>2024</h2><p>${y24.st.total} days, ${y24.st.rate}%</p></div></div>
  ${tabs(2)}${hi}`;
  DIRS.push({
    n: 3, name: 'Jahresringe', tag: 'Watch your year grow rings',
    de: 'Wie eine Baumscheibe: zwölf Monatsringe, Januar im Kern, Dezember an der Rinde. Papier, Haarlinien und eine Serifenschrift, dazu ein Archiv, in dem die Jahre nebeneinander liegen.',
    circle: 'Zwölf konzentrische Monatsringe', home: 'Listenzeilen mit Minikreis, ohne Karten', type: 'Fraunces, redaktionell', pos: 'Dein Jahr sehen',
    pal: ['#F3ECE1', '#B4613F', '#E4D8C6', '#3B2D23'], third: 'Archive: years compared', s: [home, detail, arch],
    css: `.d3{--bg:#F3ECE1;--ink:#3B2D23;font-family:${SER};
    .kick{padding:10px 24px 0;font:700 11.5px ${SAN};letter-spacing:.14em;text-transform:uppercase;color:#9A8672;height:40px}
    h1{font-size:44px;font-weight:400;letter-spacing:-.02em;padding:6px 24px 0;line-height:1.05;font-variation-settings:"SOFT" 100,"opsz" 144} .lead{padding:6px 24px 0;font-size:16px;color:#7d6a58;font-style:italic}
    .rows{margin:16px 24px 0;border-top:1px solid #D6C8B4} .r{height:98px;border-bottom:1px solid #D6C8B4;gap:16px}
    h3{font-size:21px;font-weight:500;letter-spacing:-.01em} .r p{font:500 13px ${SAN};color:#9A8672;margin-top:2px} .r em{font:700 11px ${SAN};font-style:normal;letter-spacing:.08em;text-transform:uppercase;color:${clay};display:block;margin-top:6px}
    .ck{width:38px;height:38px;border-radius:50%;border:1.300px solid #B9A892;color:#cdbfaa} .ck.on{background:${clay};border-color:${clay};color:#F3ECE1}
    .tabs{position:absolute;left:24px;right:24px;bottom:30px;border-top:1px solid #D6C8B4;padding-top:14px;justify-content:space-between;font:700 11.5px ${SAN};letter-spacing:.14em;text-transform:uppercase;color:#B09D88} .tabs .on{color:#3B2D23;box-shadow:0 -15px 0 -13px #3B2D23}
    .leg{text-align:center;font-style:italic;font-size:14px;color:#9A8672}
    .tbl{display:grid;grid-template-columns:1fr 1fr 1fr;margin:18px 24px 0;border-top:1px solid #D6C8B4} .tbl div{padding:13px 0 12px;border-bottom:1px solid #D6C8B4} .tbl b{display:block;font-size:30px;font-weight:400;letter-spacing:-.02em;font-variation-settings:"SOFT" 100} .tbl span{font:700 10.5px ${SAN};letter-spacing:.09em;text-transform:uppercase;color:#9A8672}
    .yr h2{font-size:34px;font-weight:400;letter-spacing:-.02em} .yr p{font:500 13.5px ${SAN};color:#7d6a58} .yr em{display:inline-block;margin-top:8px;font:700 10.5px ${SAN};font-style:normal;letter-spacing:.1em;text-transform:uppercase;color:${clay};border:1px solid ${clay};border-radius:20px;padding:3px 10px}
    .yr.big{margin:18px 24px 0;gap:20px;padding-bottom:18px;border-bottom:1px solid #D6C8B4} .yrs{padding:18px 24px 0;justify-content:space-between} .yrs .yr h2{font-size:26px;margin-top:8px}}`
  });
})();

/* ---------- 4 Spirale ---------- */
(() => {
  const plum = '#5A2A4B', off = '#E7D6DA', fut = '#F2E8DF';
  const hs = [H.read, H.sleep, H.walk, H.yoga, H.journal];
  const sp = (h, size, x = {}) => C.spiral(h.d, Object.assign({ size, on: plum, off, fut }, x));
  const h = H.sleep, st = h.st;
  const cardIn = (h, k) => `<span class="kk">${k} of 5</span>${sp(h, 256)}<h2>${h.name}</h2><p>${h.desc}</p><div class="row stt"><span><b>${h.st.cur}</b> day streak</span><i></i><span><b>${h.st.total}</b> days</span></div><div class="pill ctr">${I('check', 19, 2.4)}Mark as done</div>`;
  const home = () => `${sb()}
  <div class="top row"><b class="wm grow">pixi</b><span class="ob ctr">${I('chart', 19, 1.7)}</span><span class="ob ctr">${I('plus', 19, 1.7)}</span></div>
  <p class="date">Tuesday 8 December</p>
  <div class="car"><div class="cd col" style="left:-262px">${cardIn(hs[0], 1)}</div><div class="cd col" style="left:46px">${cardIn(h, 2)}</div><div class="cd col" style="left:354px">${cardIn(hs[2], 3)}</div></div>
  <div class="dots ctr"><i></i><i class="on"></i><i></i><i></i><i></i></div>
  <p class="hint">Swipe for your other habits</p>${hi}`;
  const detail = () => `${sb()}
  <div class="top row"><span class="ob ctr" style="margin:0">${I('back', 19, 1.9)}</span><span class="grow"></span><span class="ob ctr">${I('share', 18, 1.7)}</span><span class="ob ctr">${I('edit', 18, 1.7)}</span></div>
  <h1>${h.name}</h1><p class="sub">${h.desc}</p>
  <div class="ctr" style="margin-top:6px">${sp(h, 326, { ri: 13, ro: 96, thread: '#E3D2D2' })}</div>
  <p class="leg">1 January in the centre. Today on the outer edge.</p>
  <div class="nums row"><div><b>${st.cur}</b><span>Current streak</span></div><div><b>${st.best}</b><span>Longest streak</span></div><div><b>${st.total}</b><span>Nights kept</span></div></div>
  <div class="yp"><div class="row"><span class="grow">Day 342 of 365</span><span>${st.rate}% kept</span></div><i><u style="width:${(342 / 365 * 100).toFixed(1)}%"></u></i></div>
  <div class="two row"><span class="ctr">${I('cal', 18, 1.7)}Edit past days</span><span class="ctr">${I('bell', 18, 1.7)}22:30</span></div>${hi}`;
  const poster = () => `${sb()}
  <div class="top row"><span class="ob ctr" style="margin:0">${I('x', 18, 1.9)}</span><b class="grow" style="text-align:center;font:600 16px ${SAN}">Share your year</b><span style="width:40px"></span></div>
  <div class="poster col"><span class="pk">In bed by 11</span><div class="ctr">${sp(h, 232, { thread: '#EADADA' })}</div><h1>2026</h1><p>${st.total} nights, one spiral</p><div class="sig row">${cat(22)}<span>pixi</span></div></div>
  <div class="sty row"><span class="on" style="--c:#FFFDF8"></span><span style="--c:#F3DDD9"></span><span style="--c:#E4E7D5"></span><span style="--c:#EFE3F0"></span><em>Paper</em></div>
  <div class="acts row"><div class="col"><span class="ctr">${I('image', 22, 1.7)}</span>Save image</div><div class="col"><span class="ctr on">${I('share', 22, 1.7)}</span>Share</div><div class="col"><span class="ctr">${I('print', 22, 1.7)}</span>Print</div></div>${hi}`;
  DIRS.push({
    n: 4, name: 'Spirale', tag: 'One year, one quiet spiral',
    de: 'Jede Gewohnheit ist eine Spirale aus 365 Punkten, die von innen nach außen wächst. Man wischt durch große Karten statt durch eine Liste, und das fertige Jahr wird zum Poster.',
    circle: 'Spirale aus 365 Punkten', home: 'Wischbarer Stapel großer Kreiskarten', type: 'Fraunces plus Manrope', pos: 'Dein Jahr sehen, Poster',
    pal: ['#FAF3E8', '#5A2A4B', '#E7D6DA', '#FFFDF8'], third: 'Share poster', s: [home, detail, poster],
    css: `.d4{--bg:#FAF3E8;--ink:#33202C;font-family:${SAN};
    .top{height:48px;padding:0 20px} .wm{font:italic 500 27px ${SER};color:${plum};letter-spacing:-.01em} .ob{width:40px;height:40px;border-radius:20px;border:1.200px solid #D9C7C4;margin-left:8px;color:${plum}}
    .date{text-align:center;font-size:12px;font-weight:700;letter-spacing:.14em;text-transform:uppercase;color:#9C8794;margin-top:6px}
    .car{position:relative;height:606px;margin-top:14px} .cd{position:absolute;top:0;width:298px;height:606px;background:#FFFDF8;border:1px solid #EADFD2;border-radius:38px;align-items:center;padding:18px 20px 0}
    .kk{font-size:11px;font-weight:700;letter-spacing:.14em;text-transform:uppercase;color:#B7A3AC;margin-bottom:10px} h2{font:500 33px ${SER};letter-spacing:-.015em;margin-top:22px;color:${plum}} .cd p{font-size:14px;color:#9C8794;margin-top:2px}
    .stt{gap:14px;margin-top:22px;font-size:13.5px;color:#7c6873} .stt b{font:600 19px ${SER};color:${plum}} .stt i{width:1px;height:18px;background:#E3D5D3}
    .pill{position:absolute;left:20px;right:20px;bottom:20px;height:56px;border-radius:28px;background:${plum};color:#FAF3E8;font-size:16px;font-weight:700;gap:8px}
    .dots{gap:7px;margin-top:16px} .dots i{width:7px;height:7px;border-radius:50%;background:#DFCFCF} .dots .on{background:${plum};width:20px;border-radius:4px}
    .hint{text-align:center;font-size:12.5px;color:#B7A3AC;margin-top:10px}
    h1{font:400 38px ${SER};letter-spacing:-.02em;padding:10px 24px 0;color:${plum}} .sub{padding:2px 24px 0;color:#9C8794;font-size:15px}
    .leg{text-align:center;font:italic 400 14px ${SER};color:#9C8794;margin-top:6px}
    .nums{margin:16px 24px 0;border-top:1px solid #E6D8D2;border-bottom:1px solid #E6D8D2;padding:13px 0} .nums div{flex:1} .nums div+div{border-left:1px solid #E6D8D2;padding-left:16px} .nums b{display:block;font:400 32px ${SER};color:${plum};letter-spacing:-.02em} .nums span{font-size:12px;color:#9C8794;font-weight:600}
    .yp{margin:16px 24px 0;font-size:13px;font-weight:600;color:#7c6873} .yp i{display:block;height:6px;border-radius:3px;background:#E7D6DA;margin-top:8px} .yp u{display:block;height:6px;border-radius:3px;background:${plum}}
    .two{gap:10px;margin:20px 24px 0} .two span{flex:1;height:50px;border-radius:25px;border:1.200px solid #D9C7C4;gap:8px;font-size:14.5px;font-weight:600;color:${plum}} .two span+span{flex:.6}
    .poster{margin:14px auto 0;width:300px;height:444px;background:#FFFDF8;border-radius:6px;box-shadow:0 22px 40px -18px rgba(70,30,50,.45),0 0 0 1px #EFE4D8;padding:22px 22px 0;align-items:center}
    .pk{font-size:11px;font-weight:700;letter-spacing:.2em;text-transform:uppercase;color:${plum};margin-bottom:14px} .poster h1{font-size:60px;padding:0;margin-top:8px;line-height:1} .poster p{font:italic 400 15px ${SER};color:#9C8794}
    .sig{gap:2px;margin-top:10px;font:italic 500 15px ${SER};color:#33202C}
    .sty{justify-content:center;gap:12px;margin-top:22px} .sty span{width:30px;height:30px;border-radius:50%;background:var(--c);box-shadow:0 0 0 1px #DCCBC6} .sty .on{box-shadow:0 0 0 1px #DCCBC6,0 0 0 3px #FAF3E8,0 0 0 4.500px ${plum}} .sty em{font-style:normal;font-size:13px;font-weight:600;color:#7c6873;margin-left:4px}
    .acts{justify-content:center;gap:34px;margin-top:22px} .acts div{align-items:center;font-size:12.5px;font-weight:600;color:#7c6873;gap:8px} .acts span{width:58px;height:58px;border-radius:29px;border:1.200px solid #D9C7C4;color:${plum}} .acts .on{background:${plum};color:#FAF3E8;border-color:${plum}}}`
  });
})();

/* ---------- 5 Blüte ---------- */
(() => {
  const terra = '#C5553B', rose = '#EBA99B', off = '#F7DDD3', fut = '#FAE9E2';
  const hs = [H.walk, H.read, H.yoga, H.water, H.journal, H.meditate];
  const all = combine(hs), n = doneN(hs);
  const tabs = k => `<div class="tabs row">${[['sun', 'Today'], ['ring', 'Year'], ['user', 'Me']].map(([ic, t], j) => `<span class="col ${j === k ? 'on' : ''}">${I(ic, 23, 2)}${t}</span>`).join('')}</div>`;
  const home = () => `${sb()}
  <div class="hd row"><div class="grow"><h1>Today</h1><p>Tuesday, 8 December</p></div><span class="add ctr">${I('plus', 22, 2.6)}</span></div>
  <div class="ctr" style="margin-top:2px">${ring(C.petals(all.mrate, { size: 276, on: terra, off, fut, r0: 26, w: 16 }), `<span class="core col ctr"><b>${n}<small>/6</small></b></span>`)}</div>
  <p class="cap">Twelve petals, one for each month. ${nf(all.total)} check-ins so far.</p>
  <div class="chips">${hs.map(h => `<div class="chip row ${h.done ? 'on' : ''}"><span class="ci ctr">${I(h.icon, 19, 2)}</span><b class="grow">${h.name}</b><i class="ctr">${I('check', 14, 3.2)}</i></div>`).join('')}</div>
  ${tabs(0)}${hi}`;
  const h = H.read, st = h.st, lo = st.mrate.indexOf(Math.min(...st.mrate.slice(0, 12)));
  const detail = () => `${sb()}
  <div class="hd row" style="padding-top:2px"><span class="rb ctr">${I('back', 21, 2.4)}</span><div class="grow" style="text-align:center"><h2>${h.name}</h2><p>${h.desc}</p></div><span class="rb ctr">${I('edit', 19, 2)}</span></div>
  <div class="ctr" style="margin-top:2px">${ring(C.petals(st.mrate, { size: 318, on: terra, off, fut, r0: 24, r1: 85, w: 14.5, labels: { r: 93.500, eq: 1, long: 1, color: '#B08A80', size: 5.6, weight: 700 } }), `<span class="core sm col ctr"><b>${st.cur}</b><small>days</small></span>`)}</div>
  <div class="two row"><div><p>Fullest petal</p><h3>${MN[st.bestMonth]}</h3><span>${st.months[st.bestMonth]} of ${st.mposs[st.bestMonth]} days</span></div><div class="lo"><p>Needs water</p><h3>${MN[lo]}</h3><span>${st.months[lo]} of ${st.mposs[lo]} days</span></div></div>
  <div class="pills row"><div><b>${st.total}</b><span>days done</span></div><div><b>${st.best}</b><span>best streak</span></div><div><b>${st.rate}%</b><span>kept</span></div></div>
  <div class="lnk row">${I('cal', 20, 2)}<b class="grow">Edit past days</b>${I('fwd', 16, 2.4)}</div>
  <div class="lnk row">${I('bell', 20, 2)}<b class="grow">Reminder</b><span>20:30, every day</span></div>${hi}`;
  const wk = week.map(x => x.d - 7), wc = wk.map(d => hs.reduce((a, h) => a + h.d[d], 0)), tot = wc.reduce((a, b) => a + b, 0), prev = wk.reduce((a, d) => a + hs.reduce((b, h) => b + h.d[d - 7], 0), 0), df = tot - prev;
  const per = hs.map(h => [h, wk.reduce((a, d) => a + h.d[d], 0), h.days ? h.days.length : 7]).sort((a, b) => b[1] / b[2] - a[1] / a[2]);
  const review = () => `${sb()}
  <div class="hd row" style="padding-top:2px"><span class="rb ctr">${I('x', 19, 2.4)}</span><div class="grow"></div><span class="rb ctr">${I('share', 19, 2)}</span></div>
  <p class="kick">Weekly review</p><h1 class="rv">You showed up ${tot} times.</h1><p class="rvs">30 November to 6 December. ${df > 0 ? `That is ${df} more than the week before.` : df < 0 ? `That is ${-df} fewer than the week before.` : 'Exactly as often as the week before.'}</p>
  <div class="wk row">${wk.map((d, k) => `<div class="col"><span class="bl" style="--p:${wc[k] / 6 * 360}deg"><u>${wc[k]}</u></span><em>${WD[k]}</em></div>`).join('')}</div>
  <div class="best"><p>In full bloom</p>${per.slice(0, 2).map(([h, c, p]) => `<div class="row"><span class="ci ctr">${I(h.icon, 19, 2)}</span><b class="grow">${h.name}</b><span>${c} of ${p}</span></div>`).join('')}</div>
  <div class="best lo"><p>Could use some water</p>${per.slice(-1).map(([h, c, p]) => `<div class="row"><span class="ci ctr">${I(h.icon, 19, 2)}</span><b class="grow">${h.name}</b><span>${c} of ${p}</span></div>`).join('')}</div>
  <div class="btn ctr">Start the new week</div>${hi}`;
  DIRS.push({
    n: 5, name: 'Blüte', tag: 'Small habits, full bloom',
    de: 'Das Jahr als Blüte mit zwölf Blütenblättern, eines pro Monat, das mit jedem erledigten Tag wächst. Auf Home steht eine einzige Blüte für alles, die Gewohnheiten sind weiche Chips darunter.',
    circle: 'Zwölf Blütenblätter, Länge nach Monatsquote', home: 'Eine große Blüte, darunter Gewohnheiten als Chips', type: 'System Rounded', pos: 'Sanfter Habit Tracker',
    pal: ['#FCEFE9', '#C5553B', '#EBA99B', '#F7DDD3', '#6E2A20'], third: 'Weekly review', s: [home, detail, review],
    css: `.d5{--bg:#FCEFE9;--ink:#5A2219;font-family:${RND};
    .hd{padding:8px 22px 0;gap:10px} h1{font-size:34px;font-weight:800;letter-spacing:-.01em;line-height:1.05} h2{font-size:19px;font-weight:800} .hd p{font-size:14px;color:#B08A80;font-weight:600}
    .add{width:46px;height:46px;border-radius:23px;background:#fff;color:${terra}} .rb{width:42px;height:42px;border-radius:21px;background:#fff;color:${terra}}
    .core{width:74px;height:74px;border-radius:50%;background:#fff;box-shadow:0 4px 14px -4px rgba(150,60,40,.4)} .core b{font-size:30px;font-weight:800;color:${terra};line-height:1} .core small{font-size:15px;color:${rose};font-weight:800} .core.sm small{font-size:11.5px;color:#B08A80;font-weight:700}
    .cap{text-align:center;font-size:13px;color:#B08A80;font-weight:600;padding:0 50px;margin-top:2px}
    .chips{display:grid;grid-template-columns:1fr 1fr;gap:9px;padding:14px 16px 0} .chip{height:58px;border-radius:29px;background:#fff;padding:0 10px 0 8px;gap:8px;font-size:14px}
    .ci{width:38px;height:38px;border-radius:19px;background:#FBE6DF;color:${terra}} .chip b{font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis} .chip i{width:24px;height:24px;border-radius:12px;border:2px solid #F0CFC5;color:transparent;flex:none}
    .chip.on{background:${terra};color:#fff} .chip.on .ci{background:rgba(255,255,255,.2);color:#fff} .chip.on i{background:#fff;border-color:#fff;color:${terra}}
    .tabs{position:absolute;left:0;right:0;bottom:0;height:88px;padding:10px 40px 0;justify-content:space-between;align-items:flex-start;background:#FFF8F5;border-radius:30px 30px 0 0} .tabs span{align-items:center;gap:3px;font-size:11.5px;font-weight:700;color:#D4B5AC;width:64px} .tabs .on{color:${terra}}
    .two{gap:10px;padding:0 16px} .two div{flex:1;background:#fff;border-radius:26px;padding:14px 16px} .two p{font-size:12px;font-weight:700;color:#B08A80} h3{font-size:20px;font-weight:800;color:${terra}} .two .lo h3{color:${rose}} .two span{font-size:13px;color:#8b5d52;font-weight:600}
    .pills{gap:8px;padding:10px 16px 0} .pills div{flex:1;background:#FBE6DF;border-radius:24px;padding:11px 0;text-align:center} .pills b{display:block;font-size:22px;font-weight:800} .pills span{font-size:12px;color:#9c6f64;font-weight:700}
    .lnk{margin:10px 16px 0;background:#fff;border-radius:26px;height:54px;padding:0 18px;gap:12px;color:${terra};font-size:15px} .lnk b{color:#5A2219;font-weight:700} .lnk span{font-size:14px;font-weight:600;color:#B08A80}
    .kick{padding:18px 26px 0;font-size:13px;font-weight:800;letter-spacing:.08em;text-transform:uppercase;color:${terra}} .rv{padding:6px 26px 0;font-size:35px} .rvs{padding:8px 26px 0;font-size:15px;color:#8b5d52;font-weight:500;line-height:1.35}
    .wk{margin:18px 16px 0;background:#fff;border-radius:30px;padding:16px 14px 12px;justify-content:space-between} .wk div{align-items:center;gap:6px} .wk em{font-style:normal;font-size:11.5px;font-weight:700;color:#B08A80}
    .bl{width:38px;height:38px;border-radius:50%;background:conic-gradient(${terra} var(--p),${off} 0);display:grid;place-items:center} .bl u{width:26px;height:26px;border-radius:50%;background:#fff;text-decoration:none;font-size:13px;font-weight:800;display:grid;place-items:center}
    .best{margin:10px 16px 0;background:#fff;border-radius:30px;padding:14px 16px 8px} .best p{font-size:12px;font-weight:800;letter-spacing:.06em;text-transform:uppercase;color:${terra};margin-bottom:4px} .best .row{height:48px;gap:10px;font-size:15px} .best b{font-weight:700} .best .row span:last-child{font-weight:700;color:#8b5d52}
    .best.lo p{color:#C99486} .best.lo .ci{color:#C99486}
    .btn{position:absolute;left:16px;right:16px;bottom:34px;height:58px;border-radius:29px;background:${terra};color:#fff;font-size:17px;font-weight:800}}`
  });
})();
