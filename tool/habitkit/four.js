// Four worked-out variants: two styles (Ringraster, Mandala) times two circles (week ring, Pixi mosaic).
// Every variant shows the same eight screens so they can be compared side by side.
const SAN = 'Manrope,-apple-system,sans-serif';
const nf = n => n.toLocaleString('en-US');
const sTxt = h => h.days ? `${h.st.cur} in a row` : `${h.st.cur} days`;
const tint = (c, t, base = '#ffffff') => mix(base, c, t);
const SHORT = { walk: 'Walk', water: 'Water', sleep: 'Sleep' };
const WDL = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

const TH = {
  R: { cls: 'sR', bg: '#FAF6F0', ink: '#2A2521', mut: '#91877C', fut: '#F2EDE6', offT: .17, acc: '#D7739A', lab: '#91877C',
    hs: [['walk', '#E9A13B'], ['read', '#2A9D94'], ['yoga', '#8E5A7E'], ['journal', '#E56B52'], ['meditate', '#7FA36B']],
    wall: 'linear-gradient(165deg,#F9E3CF 0%,#F4C7B8 48%,#E7B4C8 100%)', themes: ['#E9A13B', '#E56B52', '#D7739A', '#8E5A7E', '#2A9D94'], theme: 'Apricot' },
  M: { cls: 'sM', bg: '#F5F8F6', ink: '#2D3142', mut: '#8A90A0', fut: '#E9EEEB', offT: .22, acc: '#4DB394', lab: '#A3A9B6',
    hs: [['meditate', '#4DB394'], ['walk', '#A48FD6'], ['yoga', '#3F9C95'], ['read', '#8093E0'], ['water', '#8FB65A'], ['sleep', '#C58BC6']],
    wall: 'linear-gradient(165deg,#D3EBE0 0%,#CBDDF0 50%,#DCCFEE 100%)', themes: ['#4DB394', '#3F9C95', '#8093E0', '#A48FD6', '#C58BC6'], theme: 'Mint and lilac' },
};

function cal2(h, m, sel) {
  let s = WD.map(w => `<em>${w.slice(0, 2)}</em>`).join('');
  for (let k = 0; k < wdOf(MS[m]); k++) s += '<u></u>';
  for (let k = 0; k < ML[m]; k++) { const i = MS[m] + k, ns = h.days && !h.days.includes(wdOf(i)); s += `<span class="${i > TODAY ? 'fut' : h.d[i] ? 'on' : ns ? 'ns' : 'off'}${i === TODAY ? ' tod' : ''}${i === sel ? ' sel' : ''}">${k + 1}</span>`; }
  return `<div class="cal">${s}</div>`;
}
function weekSel(i, o, dotShape, ink) {
  const r0 = o.r0 || 40, r1 = o.r1 || 98, rw = (r1 - r0) / 7, w = wkOf(i), ri = r0 + wdOf(i) * rw, sp = 1 / 53, col = colOf(o.d, i, o);
  if (dotShape) { const rm = ri + rw / 2, [x, y] = P(rm, (w + .5) * sp); return `<circle cx="${f(x)}" cy="${f(y)}" r="${f(rw * .62)}" fill="${col}" stroke="${ink}" stroke-width="1.5"/>`; }
  return `<path d="${sector(ri - 1.6, ri + rw + 1.6, (w - .22) * sp, (w + 1.22) * sp)}" fill="${col}" stroke="${ink}" stroke-width="1.5" stroke-linejoin="round"/>`;
}

const VARS = [];
function mkVariant(cfg) {
  const T = TH[cfg.th], R = cfg.th === 'R', mos = cfg.kind === 'mos', hs = T.hs.map(([k, c]) => [H[k], c]), list = hs.map(x => x[0]);
  const base = (c, size) => ({ size, on: c, off: tint(c, T.offT, R ? '#ffffff' : T.bg), fut: T.fut });
  const draw = (d, o) => {
    if (mos) return C.mosaic(d, Object.assign({ selInk: T.ink }, o));
    const q = Object.assign(R ? {} : { shape: 'dot' }, o);
    if (o.sel != null) q.extra = weekSel(o.sel, Object.assign({ d }, q), !R, T.ink);
    return C.weekRing(d, q);
  };
  // ring with a hole for the check button
  const card = (d, c, size, x = {}) => draw(d, Object.assign(base(c, size), { r0: R ? 46 : 37 }, x));
  const bigO = mos ? (R ? { r0: 31, r1: 79, poster: { ink: T.ink } } : { r0: 34, r1: 89, mlab: { r: 95.500, color: T.lab, size: 5.2, weight: 600 } })
    : (R ? { r0: 44, r1: 89, labels: { r: 95.500, color: T.lab, size: 5.6 } } : { r0: 34, r1: 90, labels: { r: 96, color: T.lab, size: 5.2, weight: 600 } });
  const big = (d, c, size, x = {}) => draw(d, Object.assign(base(c, size), bigO, mos && R && size >= 280 ? { nums: 1 } : {}, x));
  const tick = (h, cls = '', sz = 18, sw = 2.8) => `<span class="tick ctr ${cls} ${h.done ? 'on' : ''}">${I('check', sz, sw)}</span>`;
  const done = list.filter(h => h.done).length, N = list.length;
  const back = `<span class="ib ctr">${I('back', 20, R ? 2.2 : 1.8)}</span>`;
  const [h, c] = hs[0], st = h.st, hv = `--c:${c};--t:${tint(c, .15, R ? '#ffffff' : T.bg)}`;

  /* 1 home */
  const home = () => R ? `${sb()}
  <div class="top row"><span class="ib ctr">${I('sliders', 20)}</span><div class="grow row logo" style="padding-left:6px">${cat(30, 'margin:-4px -2px 0 0')}<b>Pixi</b></div><span class="ib ctr">${I('chart', 19, 2)}</span><span class="ib ctr dark">${I('plus', 20, 2.3)}</span></div>
  <div class="sub row"><span class="grow">Tuesday, 8 December</span><b>${done} of ${N} done</b></div>
  <div class="list col">${hs.map(([h, c]) => `<div class="card hcard row" style="--c:${c};--t:${tint(c, .15)}">
    <div class="grow col"><div class="row hd"><span class="ico ctr">${I(h.icon, 20)}</span><div class="grow"><h3>${h.name}</h3><p>${h.desc}</p></div></div>
    <div class="row chips"><span class="row">${I('flame', 13, 2.2)}${sTxt(h)}</span><span>${h.st.rate}%</span></div></div>
    ${ring(card(h.d, c, 100), tick(h))}
  </div>`).join('')}</div>${hi}`
    : `${sb()}
  <div class="mh row"><div class="grow"><h1>Today</h1><p>Tuesday 8 December, ${done} of ${N}</p></div><span class="ib ctr">${I('chart', 20, 1.5)}</span><span class="ib ctr">${I('plus', 22, 1.5)}</span></div>
  <div class="grid">${hs.map(([h, c]) => `<div class="cell col" style="--c:${c}">${ring(card(h.d, c, 148), tick(h, '', 20, 2.4))}<b>${h.name}</b><span>${sTxt(h)}</span></div>`).join('')}</div>
  <div class="sw row"><span class="ctr on">${I('grid', 19, 1.8)}</span><span class="ctr">${I('list', 19, 1.8)}</span><span class="ctr">${I('sliders', 19, 1.8)}</span></div>${hi}`;

  /* 2 habit detail */
  const cn = cfg.cn;
  const centre = `${cn.flame ? `<span style="color:${c}">${I('flame', 22, 2)}</span>` : ''}<b class="big" style="font-size:${cn.big}px${R ? '' : `;color:${c}`}">${st.cur}</b><span class="cap">${cn.cap}</span>`;
  const st3 = `<div class="st3 row"><div><b>${st.total}</b><span>${R ? 'Days done' : 'days done'}</span></div><div><b>${st.best}</b><span>${R ? 'Best streak' : 'best streak'}</span></div><div><b>${st.rate}%</b><span>${R ? 'Completed' : 'of the year'}</span></div></div>`;
  const detail = () => R ? `${sb()}
  <div class="top row">${back}<div class="grow ctr"><b class="nt">${h.name}</b></div><span class="ib ctr">${I('edit', 19)}</span></div>
  <div class="ctr" style="margin-top:2px">${ring(big(h.d, c, 322), centre)}</div>
  ${st3}
  <div class="card calc" style="${hv}"><div class="row ch"><b class="grow">December 2026</b>${I('back', 16, 2.2)}<span style="opacity:.3;margin-left:14px">${I('fwd', 16, 2.2)}</span></div>${cal2(h, 11)}</div>${hi}`
    : `${sb()}
  <div class="top row">${back}<div class="grow"></div><span class="ib ctr">${I('dots', 21, 2.4)}</span></div>
  <h1 class="c">${h.name}</h1><p class="subc">${h.desc}</p>
  <div class="ctr" style="margin-top:8px">${ring(big(h.d, c, 326), centre)}</div>
  ${st3}
  <div class="wk row" style="--c:${c}">${week.map(x => `<div class="col"><em>${x.w[0]}</em><i class="${x.fut ? 'fut' : h.d[x.d] ? 'on' : ''} ${x.today ? 'tod' : ''}"></i></div>`).join('')}</div>
  <div class="acts row"><span class="row">${I('cal', 17, 1.7)}Edit days</span><span class="row">${I('bell', 17, 1.7)}7:30</span><span class="row">${I('share', 17, 1.7)}Share</span></div>${hi}`;

  /* 3 edit past days */
  let sel = TODAY - 1; while (sel > 0 && h.d[sel]) sel--;
  const sm = monthOf(sel);
  const edit = () => `${sb()}
  <div class="top row">${back}<div class="grow ctr"><b class="nt">Edit days</b></div><span class="lnk" style="color:${c}">Done</span></div>
  <div class="ctr" style="margin-top:${R ? 0 : 4}px">${ring(big(h.d, c, 212, { sel }), `<span style="color:${c}">${I(h.icon, 26, 1.7)}</span>`)}</div>
  <p class="hint">Tap any day in the circle or in the calendar.</p>
  <div class="card calc ed" style="${hv}"><div class="row ch"><b class="grow">${MN[sm]} 2026</b>${I('back', 16, 2.2)}<span style="margin-left:14px">${I('fwd', 16, 2.2)}</span></div>${cal2(h, sm, sel)}</div>
  <div class="dsheet" style="--c:${c}"><i class="grab"></i>
    <div class="row"><div class="grow"><b class="dt">${WDL[wdOf(sel)]}, ${domOf(sel)} ${MN[sm]}</b><span class="dm">Not done yet</span></div><span class="ib ctr soft">${I('x', 17, 2)}</span></div>
    <div class="row seg2"><span class="ctr go">${I('check', 17, 2.8)}Done</span><span class="ctr on">Not done</span></div>
    <div class="row note">${I('pen', 17, 1.7)}<span>Add a note for this day</span></div>
  </div>${hi}`;

  /* 4 new habit */
  const nc = T.acc, empty = new Array(365).fill(0);
  const add = () => `${sb()}
  <div class="dim"></div>
  <div class="sheet"><i class="grab"></i>
    <div class="row sh"><span class="lnk mu">Cancel</span><b class="grow nt" style="text-align:center">New habit</b><span class="lnk" style="color:${nc}">Save</span></div>
    <div class="card row prev">${ring(card(empty, nc, 76, { fut: tint(nc, .2, R ? '#ffffff' : T.bg), r0: 46 }), `<span style="color:${nc}">${I('moon', 22, R ? 1.8 : 1.5)}</span>`)}<div class="grow"><div class="inp">Evening stretch</div><div class="inp sm">5 minutes before bed</div></div></div>
    <label>Icon</label><div class="row pick">${['moon', 'sun', 'book', 'drop', 'leaf', 'heart', 'dumbbell'].map((n, k) => `<span class="ctr ${k ? '' : 'sel'}" style="--c:${nc}">${I(n, 21, R ? 1.8 : 1.5)}</span>`).join('')}</div>
    <label>Color</label><div class="row pick cw">${[nc].concat(T.themes.filter(x => x !== nc), R ? ['#6C8FC7', '#7FA36B'] : ['#8FB65A', '#E0A45C']).slice(0, 7).map((x, k) => `<span class="${k ? '' : 'sel'}" style="--c:${x}"></span>`).join('')}</div>
    <label>Repeat</label><div class="row seg"><span class="on">Every day</span><span>Per week</span><span>Per month</span></div>
    <div class="row wds">${['M', 'T', 'W', 'T', 'F', 'S', 'S'].map(x => `<span class="ctr" style="--c:${nc}">${x}</span>`).join('')}</div>
    <div class="card rowi row"><span class="ctr ri">${I('bell', 19, 1.7)}</span><span class="grow">Reminder</span><b>21:30</b><i class="tog" style="background:${nc}"></i></div>
    <div class="card rowi row"><span class="ctr ri">${I('grid', 18, 1.7)}</span><span class="grow">Category</span><b>Evening</b>${I('fwd', 15, 2.2)}</div>
    <div class="btn ctr" style="background:${nc}">Create habit</div>
  </div>${hi}`;

  /* 5 overview of all habits */
  const cb = combine(list), lvD = cb.day.map((v, i) => i > TODAY || v <= 0 ? 0 : 1 + Math.min(3, Math.floor(v * 4 - .001)));
  const lv = [null, tint(nc, .3, T.bg), tint(nc, .52, T.bg), tint(nc, .76, T.bg), nc];
  const tot = list.reduce((a, x) => a + x.st.total, 0), poss = list.reduce((a, x) => a + x.st.poss, 0);
  const perfect = cb.day.filter((v, i) => i <= TODAY && v === 1).length, bestH = list.slice().sort((a, b) => b.st.best - a.st.best)[0];
  const wdr = WD.map((w, k) => list.reduce((a, x) => a + x.st.wdays[k], 0) / list.reduce((a, x) => a + x.st.wposs[k], 0)), wmax = Math.max(...wdr);
  const ovw = () => `${sb()}
  <div class="top row">${back}<div class="grow ctr"><b class="nt">Overview</b></div><span class="yr row">2026${I('down', 14, 2.4)}</span></div>
  <div class="ctr" style="margin-top:${R ? 0 : 6}px">${ring(big(lvD, nc, 214, { lv, off: tint(nc, .1, T.bg), r0: mos && R ? 36 : 40 }), `<b class="big" style="font-size:${mos && R ? 26 : 32}px${R ? '' : `;color:${nc}`}">${Math.round(tot / poss * 100)}%</b><span class="cap">all habits</span>`)}</div>
  <div class="st3 row"><div><b>${nf(tot)}</b><span>${R ? 'Check-ins' : 'check-ins'}</span></div><div><b>${perfect}</b><span>${R ? 'Perfect days' : 'perfect days'}</span></div><div><b>${bestH.st.best}</b><span>${R ? 'Best streak' : 'best streak'}</span></div></div>
  <div class="card wdc" style="--c:${nc}"><div class="row ct"><b class="grow">By weekday</b><span>${WDL[wdr.indexOf(wmax)]}s are your best</span></div>
    <div class="row wb">${wdr.map((v, k) => `<div class="col"><i style="height:${Math.max(4, Math.round(8 + 40 * (v - .5) / (wmax - .5)))}px;${v === wmax ? '' : 'opacity:.38'}"></i><em>${WD[k][0]}</em></div>`).join('')}</div></div>
  <div class="card hl">${hs.map(([x, xc]) => `<div class="row" style="--c:${xc}"><span class="dotc"></span><span class="hn">${x.name}</span><span class="grow bar"><i style="width:${x.st.rate}%"></i></span><b>${x.st.rate}%</b></div>`).join('')}</div>${hi}`;

  /* 6 widgets */
  const app = (col, ic) => `<span class="app ctr" style="background:${col}">${I(ic, 30, 1.9)}</span>`;
  const wsm = ([x, xc]) => `<div class="w sm col" style="--c:${xc}"><div class="row"><span class="grow wl">${x.name}</span><em class="row">${I('flame', 12, 2.4)}${x.st.cur}</em></div><div class="ctr grow">${ring(card(x.d, xc, 116, { r0: 46 }), tick(x, 'md', 18, 2.8))}</div></div>`;
  const wid = () => `<div class="wall" style="background:${T.wall}">${sb()}
  <div class="wrow row">${wsm(hs[0])}${wsm(hs[2])}</div>
  <div class="w md"><div class="row" style="margin-bottom:10px"><b class="grow wt">Today</b><span class="wn">${done} of ${N}</span></div>
    <div class="row wr">${hs.slice(R ? 1 : 2, R ? 5 : 6).map(([x, xc]) => `<div class="col" style="--c:${xc}">${ring(card(x.d, xc, 70, { r0: mos || R ? 50 : 45, gap: 2.2 }), tick(x, 'sm', 13, 3.2))}<span>${SHORT[x.key] || x.name}</span></div>`).join('')}</div></div>
  <div class="apps row">${app('#F6C453', 'image')}${app('#8CB7E0', 'cal')}${app('#F3A18E', 'heart')}${app('#9FC9A4', 'clock')}</div>
  <div class="lbl row"><span>Photos</span><span>Calendar</span><span>Health</span><span>Clock</span></div>
  <div class="apps row" style="padding-top:22px">${app('#B9A4E3', 'book')}${app('#F2A65A', 'sun')}${app('#7CC6C0', 'drop')}${app('#E58FA6', 'pen')}</div>
  <div class="lbl row"><span>Books</span><span>Weather</span><span>Water</span><span>Notes</span></div>
  <div class="dock row">${app('#7BC47F', 'user')}${app(nc, 'ring')}${app('#6FB3E8', 'list')}${app('#F2C063', 'star')}</div></div>${hi}`;

  /* 7 share */
  const pbg = tint(c, R ? .16 : .1, R ? '#ffffff' : T.bg);
  const share = () => `${sb()}
  <div class="top row"><span class="ib ctr">${I('x', 19, 2)}</span><div class="grow ctr"><b class="nt">Share your year</b></div><span style="width:40px"></span></div>
  <div class="poster col" style="background:${pbg};--c:${c}"><div class="row pt"><div class="grow"><h2>${h.name}</h2><p>My year 2026</p></div><div class="row pm">${cat(20)}<b>pixi</b></div></div>
    <div class="ctr">${ring(big(h.d, c, 262, Object.assign({ off: tint(c, T.offT + .06, pbg), fut: tint(c, .05, pbg) }, mos && R ? { poster: { ink: T.ink, core: pbg } } : {})), `<b class="big" style="font-size:${mos && R ? 27 : 34}px${R ? '' : `;color:${c}`}">${st.total}</b><span class="cap">days</span>`)}</div>
    <div class="row pf"><div><b>${st.cur}</b><span>current streak</span></div><div><b>${st.best}</b><span>best streak</span></div><div><b>${st.rate}%</b><span>completed</span></div></div></div>
  <div class="row seg fmt"><span>Story</span><span class="on">Square</span><span>Poster</span></div>
  <div class="row opt"><span class="grow">Show numbers</span><i class="tog" style="background:${c}"></i></div>
  <div class="row bts"><span class="btn ctr ghost">${I('image', 19, 1.8)}Save image</span><span class="btn ctr" style="background:${c}">${I('share', 19, 2)}Share</span></div>${hi}`;

  /* 8 settings */
  const row = (ic, t, val = '', x = '') => `<div class="row"><span class="ctr ri">${I(ic, 18, 1.7)}</span><span class="grow">${t}</span>${x || `<b>${val}</b>${I('fwd', 15, 2.2)}`}</div>`;
  const set = () => `${sb()}
  <div class="top row">${back}<div class="grow ctr"><b class="nt">Settings</b></div><span style="width:40px"></span></div>
  <div class="pro row" style="--c:${nc}"><div class="grow"><b>Pixi Pro</b><p>Unlimited habits, all widgets, all color themes</p></div><span class="btn ctr">See plans</span></div>
  <div class="card grp">${row('palette', 'Theme', '', `<span class="row dots">${T.themes.map(x => `<u style="background:${x}"></u>`).join('')}</span>${I('fwd', 15, 2.2)}`)}${row('grid', 'App icon', 'Circle')}${row('cal', 'Week starts on', 'Monday')}</div>
  <div class="card grp">${row('bell', 'Reminders', '4 active')}${row('list', 'Reorder habits')}${row('grid', 'Categories', '3')}${row('lock', 'Archive', '2 habits')}</div>
  <div class="card grp">${row('repeat', 'iCloud sync', '', `<i class="tog" style="background:${nc}"></i>`)}${row('share', 'Export data', 'CSV')}${row('down', 'Import data')}</div>${hi}`;

  VARS.push(Object.assign({ T, s: [home, detail, edit, add, ovw, wid, share, set] }, cfg));
}

mkVariant({ id: 'A', name: 'Ringraster', th: 'R', kind: 'week', cn: { big: 50, flame: 1, cap: 'day streak' },
  de: 'Wie Richtung 1: Karten wie bei HabitKit, das Wochenraster ist zum Ring gebogen, der Haken sitzt in der Mitte. Jede Gewohnheit hat ihre eigene Farbe.',
  circle: '53 Wochen im Kreis, 7 Ringe für die Wochentage', style: 'Warm, weiße Karten, kräftige Schrift' });
mkVariant({ id: 'B', name: 'Mandala', th: 'M', kind: 'dot', cn: { big: 46, cap: 'days' },
  de: 'Wie Richtung 17: dieselben Daten als Punktmandala, ohne Karten, mit viel Luft. Der Haken sitzt als Knopf in der Mitte jedes Mandalas.',
  circle: '53 Wochen im Kreis als Punkte, nach außen größer', style: 'Kühl und ruhig, feine Linien, leichte Schrift' });
mkVariant({ id: 'C', name: 'Pixi-Kreis im Ringraster-Stil', th: 'R', kind: 'mos', cn: { big: 36, cap: 'days' },
  de: 'Der Jahreskreis, den die App heute schon hat (zwölf Monatskeile, ungleiche kantige Tage), aber für jede Gewohnheit einzeln auf einer Karte und mit dem Haken in der Mitte. In der Detailansicht bleibt er so, wie er jetzt ist, mit Monatsband und Tageszahlen.',
  circle: 'Der heutige Pixi-Kreis: 12 Keile, Tage als Mosaik', style: 'Warm, weiße Karten, kräftige Schrift' });
mkVariant({ id: 'D', name: 'Pixi-Kreis im Mandala-Stil', th: 'M', kind: 'mos', cn: { big: 46, cap: 'days' },
  de: 'Derselbe Pixi-Kreis, aber leicht und luftig: ohne dunkle Umrisse, mit hellen Fugen, im Zweierraster ohne Karten. Der Haken sitzt in der Mitte.',
  circle: 'Der heutige Pixi-Kreis ohne Umrisse, mit Fugen', style: 'Kühl und ruhig, feine Linien, leichte Schrift' });

const CAPS = ['Start', 'Gewohnheit', 'Tage nachtragen', 'Neue Gewohnheit', 'Übersicht', 'Widgets', 'Teilen', 'Einstellungen'];
function buildFour() {
  const main = document.getElementById('vars'), ov = document.getElementById('overview'), nav = document.getElementById('nav');
  // ?only=A&row=0 shows four phones of one variant on their own, for checking screenshots
  const q = new URLSearchParams(location.search), only = q.get('only'), rowQ = q.get('row');
  if (only) document.body.classList.add('solo');
  VARS.filter(v => !only || v.id === only).forEach(v => {
    const shots = v.s.map((fn, k) => rowQ != null && Math.floor(k / 4) !== +rowQ ? null : [fn, k]).filter(Boolean).map(([fn, k]) => `<figure><div class="ph"><div class="scr ${v.T.cls} k${v.kind}">${fn()}</div></div><figcaption>${k + 1}. ${CAPS[k]}</figcaption></figure>`).join('');
    main.insertAdjacentHTML('beforeend', `<section class="dir" id="v${v.id}">
      <header><span class="no">${v.id}</span><div class="ti"><h2>${v.name}</h2><p>${v.de}</p></div></header>
      <div class="meta"><span><i>Kreis</i>${v.circle}</span><span><i>Stil</i>${v.style}</span><span class="sw">${v.T.hs.map(x => `<b style="background:${x[1]}"></b>`).join('')}</span></div>
      <div class="phones">${shots}</div></section>`);
    nav.insertAdjacentHTML('beforeend', `<a href="#v${v.id}">${v.id}</a>`);
    const a = document.createElement('a'); a.href = '#v' + v.id; a.className = 'pair';
    a.innerHTML = `<div class="pp"></div><span><b>${v.id}</b> ${v.name}</span>`;
    document.querySelectorAll(`#v${v.id} .ph`).forEach((p, k) => { if (k < 2) a.firstChild.appendChild(p.cloneNode(true)); });
    ov.appendChild(a);
  });
}
