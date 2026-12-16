// Ten drafts of Pixi that sit closer to HabitKit: straight week grids, cards, compact table, month view.
// Own colours, type and icons. Run through nah.html. Data: data.js (invented).
const PAL = { walk: '#E9A13B', read: '#2A9D94', yoga: '#8E5A7E', journal: '#E56B52', meditate: '#7FA36B', water: '#5BA9C9', sugar: '#6C8FC7', sleep: '#A48FD6', stretch: '#D7739A', friend: '#A4BC55' };
const PALD = Object.assign({}, PAL, { walk: '#F2AE4A', read: '#35B8AD', yoga: '#B77BA3', journal: '#F07F66', meditate: '#93BC7D', sugar: '#82A5DE' });
const SETS = { five: ['walk', 'read', 'yoga', 'journal', 'meditate'], eight: ['walk', 'read', 'yoga', 'journal', 'meditate', 'water', 'sugar', 'stretch'], all: Object.keys(PAL) };
const f1 = v => v.toFixed(1);
const THIS_W = wkOf(TODAY);
// strength of a done day: mostly full, some lighter, always the same for the same day
const dayLvl = (h, i) => { if (!h.d[i]) return 0; if (i === TODAY) return 1; const r = ((i * 2654435761 + h.seed * 97) >>> 0) % 100; return r < 12 ? .45 : r < 27 ? .7 : 1; };
const isOff = (h, i) => h.days && !h.days.includes(wdOf(i));

// week grid: columns are weeks, rows Monday to Sunday. o: w (total width), n (weeks), from (first week), gap, r, on, off, labels, dots, mosaic, hl
function wk(h, o) {
  const n = o.n || 30, from = o.from == null ? THIS_W - n + 1 : o.from, gap = o.gap == null ? 2.2 : o.gap, lw = o.wd ? (o.n > 24 ? 22 : 30) : 0, top = o.labels ? 15 : 0;
  const p = (o.w - lw + gap) / n, c = p - gap, H = top + 7 * p - gap; let s = '', cells = [];
  for (let k = 0; k < n; k++) for (let r = 0; r < 7; r++) {
    const i = (from + k) * 7 + r - J1; if (i < 0 || i > 364) { if (!o.mosaic) continue; }
    cells.push({ i, x: lw + k * p, y: top + r * p, k, r });
  }
  const fill = i => { const v = i >= 0 && i <= TODAY ? dayLvl(h, i) : 0; return v ? mix(o.off, o.on, v) : i > TODAY ? (o.fut || o.off) : o.off; };
  if (o.mosaic) {
    const rnd = rng(77 + (o.seed || 0)), S = cells.map(q => { const x = q.x + c / 2 + (rnd() - .5) * p * .62, y = q.y + c / 2 + (rnd() - .5) * p * .62; return Object.assign(q, { sx: x, sy: y }); });
    const clip = (poly, a, b) => {
      const mx = (a.sx + b.sx) / 2, my = (a.sy + b.sy) / 2, nx = b.sx - a.sx, ny = b.sy - a.sy, nl = Math.hypot(nx, ny), sd = q => ((q[0] - mx) * nx + (q[1] - my) * ny) / nl + gap / 2, out = [];
      poly.forEach((cur, j) => { const pr = poly[(j + poly.length - 1) % poly.length], sc = sd(cur), sp = sd(pr), X = () => { const t = sp / (sp - sc); return [pr[0] + (cur[0] - pr[0]) * t, pr[1] + (cur[1] - pr[1]) * t]; }; if (sc <= 0) { if (sp > 0) out.push(X()); out.push(cur); } else if (sp <= 0) out.push(X()); });
      return out;
    };
    S.forEach(a => {
      let poly = [[lw, top], [o.w, top], [o.w, H], [lw, H]];
      S.forEach(b => { if (b !== a && Math.abs(b.k - a.k) < 3 && Math.abs(b.r - a.r) < 3) poly = clip(poly, a, b); });
      if (poly.length > 2) s += `<path d="M${poly.map(q => f1(q[0]) + ' ' + f1(q[1])).join('L')}Z" fill="${fill(a.i)}" stroke="${a.i === TODAY ? o.hl || o.on : fill(a.i)}" stroke-width="${a.i === TODAY ? 1.4 : .8}" stroke-linejoin="round"/>`;
    });
  } else cells.forEach(q => {
    const t = q.i === TODAY && o.hl, col = fill(q.i);
    if (o.dots) { const rr = c / 2 * (q.i <= TODAY && h.d[q.i] ? 1 : .62); s += `<circle cx="${f1(q.x + c / 2)}" cy="${f1(q.y + c / 2)}" r="${f1(rr)}" fill="${col}"/>`; }
    else s += `<rect x="${f1(q.x)}" y="${f1(q.y)}" width="${f1(c)}" height="${f1(c)}" rx="${f1(o.r == null ? c * .28 : o.r)}" fill="${col}"${t ? ` stroke="${o.hl}" stroke-width="1.5"` : ''}/>`;
  });
  if (o.labels) { let last = -9; for (let m = 0; m < 12; m++) { const k = wkOf(MS[m]) - from; if (k < 0 || k > n - 2 || k - last < 3) continue; last = k; s += `<text x="${f1(lw + k * p)}" y="8.5" class="lb">${M3[m]}</text>`; } }
  if (o.wd) ['Mon', '', 'Wed', '', 'Fri', '', 'Sun'].forEach((w, r) => { if (w) s += `<text x="0" y="${f1(top + r * p + c / 2 + 3)}" class="lb">${w[0]}${o.n > 24 ? '' : w.slice(1)}</text>`; });
  return `<svg class="wk" width="${o.w}" height="${f1(H)}" viewBox="0 0 ${o.w} ${f1(H)}">${s}</svg>`;
}
// one month as a small block of tiles
function mon(h, m, o) {
  const n = 7, p = (o.w + o.gap) / n, c = p - o.gap; let s = '', off = wdOf(MS[m]);
  for (let k = 0; k < ML[m]; k++) { const i = MS[m] + k, q = k + off, x = q % 7 * p, y = Math.floor(q / 7) * p, v = i <= TODAY ? dayLvl(h, i) : 0; s += `<rect x="${f1(x)}" y="${f1(y)}" width="${f1(c)}" height="${f1(c)}" rx="${f1(o.r == null ? c * .3 : o.r)}" fill="${v ? mix(o.off, o.on, v) : o.off}"${i > TODAY ? ' opacity=".45"' : ''}${i === TODAY ? ` stroke="${o.hl}" stroke-width="1.3"` : ''}/>`; }
  return `<svg width="${o.w}" height="${f1(6 * p - o.gap)}">${s}</svg>`;
}
const circ = (h, c, size, o = {}) => { const off = o.off || mix('#ffffff', c, .15); return C.mosaic(h.d.map((v, i) => v ? { .45: 1, .7: 2, 1: 3 }[dayLvl(h, i)] : 0), Object.assign({ size, off, fut: '#F2EDE6', lv: [0, .45, .7, 1].map(v => mix(off, c, v)) }, o)); };

// ---- parts. T = theme: {pal, card, ink, off(c)}
const L = { pal: PAL, off: c => mix('#FFFFFF', c, .15), hl: '#2A2521' };
const D = { pal: PALD, off: c => mix('#211D1A', c, .17), hl: '#FFFFFF' };
const B = { pal: PALD, off: c => mix('#0D0D0E', c, .2), hl: '#FFFFFF' };
const tk = (h, c, cls = '') => `<b class="tk ${h.done ? 'on' : ''} ${cls}" style="--c:${c}">${I('check', 21, 2.8)}</b>`;
const ib = (h, c, s = 20) => `<b class="ib" style="--c:${c}">${I(h.icon, s, 1.9)}</b>`;
const bar = (t = '', r = '') => `<div class="bar"><i class="rb">${I('sliders', 21)}</i><h1>${t}</h1><span class="grow"></span>${r || `<i class="rb">${I('chart', 21)}</i>`}<i class="rb add">${I('plus', 22, 2.2)}</i></div>`;
const chips = a => `<div class="chips">${a.map((c, i) => `<span${i ? '' : ' class="on"'}>${c}</span>`).join('')}</div>`;
const sw = k => `<div class="sw">${['grid', 'list', 'cal'].map((n, i) => `<i${i === k ? ' class="on"' : ''}>${I(n, 20)}</i>`).join('')}</div>`;
const head = (h, c, r) => `<div class="hd">${ib(h, c)}<div class="grow"><h3>${h.name}</h3><p>${h.desc}</p></div>${r}</div>`;
const card = (h, c, body, r, st = '') => `<div class="cd" style="--c:${c};${st}">${head(h, c, r)}${body}</div>`;
const scr = (body, cls = '') => `<div class="wrap ${cls}">${sb()}${body}</div>${hi}`;
const cards = (T, set, o) => `<div class="list">${set.map(k => { const h = H[k], c = T.pal[k]; return card(h, c, `<div class="gr">${wk(h, Object.assign({ w: 330, on: c, off: T.off(c), hl: T.hl }, typeof o === 'function' ? o(h, c) : o))}</div>`, tk(h, c)); }).join('')}</div>`;
const dtop = () => `<div class="bar"><i class="rb">${I('back', 21, 2.1)}</i><span class="grow"></span><i class="rb">${I('share', 20)}</i><i class="rb">${I('edit', 20)}</i></div>`;
const month = (h, c) => `<div class="cd mc" style="--c:${c}"><div class="mh"><b>December 2026</b><span class="grow"></span><i>${I('back', 17, 2.2)}</i><i class="dim">${I('fwd', 17, 2.2)}</i></div>${cal(h, 11, { w1: 1 })}</div>`;
const pills = (h, c) => `<div class="pl" style="--c:${c}"><span>${I('flame', 16, 2)}${h.st.cur} days</span><span>${I('repeat', 16, 2)}${h.days ? h.days.length + ' a week' : 'Daily'}</span><span>${h.st.rate}%</span></div>`;
const note = c => `<div class="cd nt" style="--c:${c}"><div class="grow"><h3>Note for today</h3><p>What helped, what got in the way?</p></div><i class="rb">${I('plus', 18, 2.2)}</i></div>`;
const dhead = (h, c) => `<div class="dh" style="--c:${c}">${ib(h, c, 26)}<div class="grow"><h2>${h.name}</h2><p>${h.desc}</p></div>${tk(h, c, 'big')}</div>`;
const detail = (T, k, hero, extra = '') => { const h = H[k], c = T.pal[k]; return scr(dtop() + `<div class="dt">${dhead(h, c)}${hero(h, c)}${pills(h, c)}${month(h, c)}${extra || note(c)}</div>`); };
const hero = (T, o = {}) => (h, c) => `<div class="cd" style="--c:${c}">${wk(h, Object.assign({ w: 330, n: 26, labels: 1, wd: 1, on: c, off: T.off(c), hl: T.hl }, o))}</div>`;
// compact table: habits in rows, the last days as tiles
function compact(T, set, days = 5) {
  const ds = [...Array(days)].map((_, k) => TODAY - days + 1 + k);
  return `<div class="cd tb"><div class="tr th"><em class="grow">${set.length} habits</em>${ds.map(i => `<em class="${i === TODAY ? 'now' : ''}">${WD[wdOf(i)]}<b>${domOf(i)}</b></em>`).join('')}</div>${set.map(k => { const h = H[k], c = T.pal[k]; return `<div class="tr">${ib(h, c, 16)}<span class="grow">${h.name}</span>${ds.map(i => { const v = dayLvl(h, i); return `<u style="background:${v ? mix(T.off(c), c, v) : T.off(c)};${i === TODAY ? `box-shadow:0 0 0 1.6px ${T.hl}` : ''}">${v ? I('check', 15, 3) : ''}</u>`; }).join('')}</div>`; }).join('')}</div>`;
}
const months3 = (T, set, o = {}) => `<div class="m3">${set.map(k => { const h = H[k], c = T.pal[k]; return `<div class="cd ms" style="--c:${c}">${o.top || `<div class="mt">${ib(h, c, 15)}${tk(h, c, 'sm')}</div>`}<h3>${h.name}</h3>${mon(h, 11, { w: 88, gap: 2.4, on: c, off: T.off(c), hl: T.hl })}</div>`; }).join('')}</div>`;
// home screen with widgets
const wall = (inner, bg) => `<div class="wall" style="background:${bg}">${sb()}<div class="wg">${inner}</div><div class="apps">${'<i></i>'.repeat(8)}</div><div class="dock">${'<i></i>'.repeat(4)}</div></div>${hi}`;
const wSmall = (T, k, o) => { const h = H[k], c = T.pal[k]; return `<div class="wd s" style="--c:${c}"><div class="wh">${ib(h, c, 15)}<span class="grow"></span>${tk(h, c, 'sm')}</div><h3>${h.name}</h3>${wk(h, Object.assign({ w: 137, n: 14, gap: 1.9, on: c, off: T.off(c), hl: T.hl }, o))}</div>`; };
const wMed = (T, k, o) => { const h = H[k], c = T.pal[k]; return `<div class="wd m" style="--c:${c}">${head(h, c, tk(h, c))}${wk(h, Object.assign({ w: 314, n: 30, on: c, off: T.off(c), hl: T.hl }, o))}</div>`; };
const kpi = (v, l, c) => `<div class="cd kp"><b style="color:${c || 'inherit'}">${v}</b><p>${l}</p></div>`;
const curve = (h, c) => { const w = 330, H0 = 86, v = h.st.months, mx = Math.max(...v), pt = v.slice(0, 12).map((x, i) => [i * w / 11, H0 - x / mx * (H0 - 8)]); let d = `M${pt[0]}`; for (let i = 1; i < 12; i++) { const [a, b] = [pt[i - 1], pt[i]], x = (a[0] + b[0]) / 2; d += `C${x} ${a[1]} ${x} ${b[1]} ${b}`; } return `<svg width="${w}" height="${H0 + 18}"><path d="${d}L${w} ${H0}L0 ${H0}Z" fill="${c}" opacity=".16"/><path d="${d}" fill="none" stroke="${c}" stroke-width="2.6" stroke-linecap="round"/>${MI.map((m, i) => `<text class="lb" x="${f1(i * w / 11 * .97 + 1)}" y="${H0 + 15}">${m}</text>`).join('')}</svg>`; };
const statsScr = (T, k, o = {}) => { const h = H[k], c = T.pal[k]; return scr(`<div class="bar"><i class="rb">${I('back', 21, 2.1)}</i><h1 class="mid">Statistics</h1><i class="rb">${I('share', 20)}</i></div><div class="dt"><div class="ir">${SETS.eight.slice(0, 7).map(q => `<b class="${q === k ? 'on' : ''}">${ib(H[q], T.pal[q], 19)}</b>`).join('')}</div><div class="cd"><div class="mh"><b>2026</b><span class="grow"></span><i>${I('back', 17, 2.2)}</i><i class="dim">${I('fwd', 17, 2.2)}</i></div>${wk(h, Object.assign({ w: 330, n: 53, from: 0, gap: 1.3, labels: 1, on: c, off: T.off(c), hl: null }, o))}</div><div class="k2">${kpi(h.st.total, 'Days done', c)}${kpi(h.st.rate + '%', 'Completion rate')}${kpi(h.st.cur, 'Current streak')}${kpi(h.st.best, 'Best streak')}</div><div class="cd"><div class="mh"><b>Done per month</b></div>${curve(h, c)}</div></div>`); };

const N = [];
// 1
N.push({ n: 1, name: 'Raster hell', near: 4, de: 'Aufgebaut wie HabitKits Kartenliste, aber in Pixis heller, warmer Welt. Das Wochenraster ersetzt den Kreis auf der Karte, der Haken sitzt rechts oben.', keep: 'Papierton, Farben, Schrift', lose: 'Kreis auf der Startseite',
  cap: ['Start', 'Gewohnheit', 'Widgets'], s: [
    () => scr(bar('Pixi') + chips(['All', 'Morning', 'Evening', 'Body']) + cards(L, SETS.five, { n: 30 })),
    () => detail(L, 'walk', hero(L)),
    () => wall(wMed(L, 'walk') + wSmall(L, 'read') + wSmall(L, 'stretch'), 'linear-gradient(170deg,#F4D9B8,#E3A795)')] });
// 2
N.push({ n: 2, name: 'Raster dunkel', near: 5, dark: 1, de: 'Derselbe Aufbau in Dunkel. Kein Schwarz, sondern ein warmes Espressobraun, jede Karte schimmert leicht in ihrer Farbe. Am nächsten an HabitKit.', keep: 'Farben, Schrift, warme Töne', lose: 'Kreis, heller Grund',
  cap: ['Start', 'Gewohnheit', 'Statistik'], s: [
    () => scr(bar('') + cards(D, SETS.five, { n: 30 }) + sw(0)),
    () => detail(D, 'journal', hero(D)),
    () => statsScr(D, 'read')] });
// 3
N.push({ n: 3, name: 'Drei Ansichten', near: 5, de: 'Eine Liste, drei Blicke: Karten, Tabelle mit den letzten fünf Tagen, Monate. Umgeschaltet wird unten in der Mitte. Das ist die Funktion, die HabitKit hat und Pixi noch fehlt.', keep: 'Papierton, Farben', lose: 'Kreis nur noch in der Gewohnheit',
  cap: ['Karten', 'Tabelle', 'Monate'], s: [
    () => scr(bar('Pixi') + cards(L, SETS.five, { n: 30, gap: 2.6, r: 3.6 }) + sw(0)),
    () => scr(bar('Pixi') + `<div class="rg2"><span>Last 5 days</span><em>${domOf(TODAY - 4)} to ${domOf(TODAY)} Dec</em></div>` + compact(L, SETS.all) + sw(1)),
    () => scr(bar('Pixi') + `<div class="rg2"><span>December</span><em>1 to ${domOf(TODAY)} Dec</em></div>` + months3(L, SETS.all.slice(0, 9)) + sw(2))] });
// 4
const ringT = (h, c) => `<div class="rt">${circ(h, c, 88, { r0: 50, gap: 1.1, round: 0 })}${tk(h, c, 'rd')}</div>`;
N.push({ n: 4, name: 'Raster und Ring', near: 4, de: 'Links das Wochenraster wie bei HabitKit, rechts der kleine Jahreskreis als Abhak-Knopf. Man erkennt sofort Pixi, liest aber wie bei HabitKit.', keep: 'Jahreskreis als Knopf', lose: 'Nur die Größe des Kreises',
  cap: ['Start', 'Gewohnheit', 'Widgets'], s: [
    () => scr(bar('Pixi') + `<div class="list">${SETS.five.map(k => { const h = H[k], c = PAL[k]; return `<div class="cd rr" style="--c:${c}"><div class="grow"><div class="hd">${ib(h, c)}<div class="grow"><h3>${h.name}</h3><p>${h.desc}</p></div></div>${wk(h, { w: 230, n: 23, gap: 2, on: c, off: L.off(c), hl: L.hl })}</div>${ringT(h, c)}</div>`; }).join('')}</div>`),
    () => detail(L, 'read', (h, c) => `<div class="cd ch" style="--c:${c}"><div class="cw">${circ(h, c, 214, { r0: 38, gap: 1.7 })}${tk(h, c, 'ce')}</div>${wk(h, { w: 330, n: 30, labels: 1, on: c, off: L.off(c), hl: L.hl })}</div>`, ' '),
    () => wall(['walk', 'read'].map(k => { const h = H[k], c = PAL[k]; return `<div class="wd m rr2" style="--c:${c}"><div class="grow"><div class="hd">${ib(h, c)}<div class="grow"><h3>${h.name}</h3><p>${h.st.cur} days</p></div></div>${wk(h, { w: 206, n: 21, gap: 2, on: c, off: L.off(c), hl: L.hl })}</div><div class="rt b">${circ(h, c, 104, { r0: 48, gap: 1.1, round: 0 })}${tk(h, c, 'rd')}</div></div>`; }).join(''), 'linear-gradient(170deg,#CFE3DD,#8FB9B4)')] });
// 5
N.push({ n: 5, name: 'Mosaikband', near: 4, de: 'HabitKits Raster, aber aus Pixis unregelmäßigen Mosaiksteinen statt aus Quadraten. Die Wochen laufen genauso von links nach rechts, das Muster erkennt man trotzdem sofort als Pixi.', keep: 'Mosaik, Papierton, Farben', lose: 'Kreis auf der Startseite',
  cap: ['Start', 'Gewohnheit', 'Teilen'], s: [
    () => scr(bar('Pixi') + cards(L, SETS.five, h => ({ n: 26, gap: 1.5, mosaic: 1, seed: h.seed }))),
    () => detail(L, 'meditate', hero(L, { mosaic: 1, n: 22, gap: 1.8 })),
    () => scr(`<div class="bar"><i class="rb">${I('back', 21, 2.1)}</i><h1 class="mid">Share</h1><i class="rb">${I('image', 20)}</i></div><div class="po"><small>2026</small><h2>Morning walk</h2>${[0, 1, 2].map(q => wk(H.walk, { w: 270, n: 18, from: q * 18, gap: 1.8, mosaic: 1, seed: q, on: '#ffffff', off: mix(PAL.walk, '#ffffff', .22), fut: mix(PAL.walk, '#ffffff', .12), hl: '#fff' })).join('')}<div class="pf"><b>${H.walk.st.total}</b> days done<span class="grow"></span>pixi</div></div><div class="btn">Share</div>`)] });
// 6
N.push({ n: 6, name: 'Monatskacheln', near: 3, de: 'Die Monatsansicht als Startseite: zwei Spalten, jede Kachel ist ein Kalender. Sechs Gewohnheiten auf einen Blick, abgehakt wird direkt in der Kachel.', keep: 'Papierton, Farben', lose: 'Jahresblick erst in der Gewohnheit',
  cap: ['Start', 'Gewohnheit', 'Widgets'], s: [
    () => scr(bar('Pixi') + chips(['Dec', 'Nov', 'Oct', 'Sep', 'Aug', 'Jul']) + `<div class="m2">${SETS.eight.slice(0, 6).map(k => { const h = H[k], c = PAL[k]; return `<div class="cd" style="--c:${c}"><div class="mt">${ib(h, c, 18)}<div class="grow"></div>${tk(h, c)}</div><h3>${h.name}</h3>${mon(h, 11, { w: 147, gap: 3.6, on: c, off: L.off(c), hl: L.hl })}</div>`; }).join('')}</div>`),
    () => { const h = H.yoga, c = PAL.yoga; return scr(dtop() + `<div class="dt">${dhead(h, c)}<div class="cd"><div class="mh"><b>2026</b><span class="grow"></span><i>${I('back', 17, 2.2)}</i><i class="dim">${I('fwd', 17, 2.2)}</i></div><div class="y12">${M3.map((m, i) => `<div><em>${m}</em>${mon(h, i, { w: 98, gap: 2.2, on: c, off: L.off(c), hl: L.hl })}</div>`).join('')}</div></div>${pills(h, c)}</div>`); },
    () => wall(['walk', 'read', 'journal', 'water'].map(k => { const h = H[k], c = PAL[k]; return `<div class="wd s" style="--c:${c}"><div class="wh"><h3>${h.name}</h3><span class="grow"></span>${tk(h, c, 'sm')}</div>${mon(h, 11, { w: 132, gap: 3.4, on: c, off: L.off(c), hl: L.hl })}</div>`; }).join(''), 'linear-gradient(170deg,#E7DDF1,#B9A6D6)')] });
// 7
const T7 = { pal: PAL, off: c => mix('#FFFFFF', c, .34), hl: null };
N.push({ n: 7, name: 'Pastellpunkte', near: 3, de: 'Dasselbe Raster mit runden Punkten auf farbigen Pastellkarten. Weicher und deutlich weiblicher als HabitKit, der Aufbau bleibt gleich.', keep: 'Farben, runde Formen', lose: 'Kreis, weiße Karten',
  cap: ['Start', 'Gewohnheit', 'Neue Gewohnheit'], s: [
    () => scr(bar('Today') + cards(T7, SETS.five, { n: 24, gap: 3.4, dots: 1 })),
    () => detail(T7, 'stretch', hero(T7, { dots: 1, n: 22, gap: 3.6 })),
    () => { const c = PAL.stretch; return scr(`<div class="bar"><i class="rb">${I('x', 20, 2.1)}</i><h1 class="mid">New habit</h1><i class="rb" style="opacity:0"></i></div><div class="dt ed" style="--c:${c}"><div class="ei">${['sun', 'book', 'drop', 'leaf', 'heart', 'moon'].map(x => `<u>${I(x, 22)}</u>`).join('')}<b>${I('spark', 38, 1.7)}</b></div><label>Name</label><div class="in">Stretch</div><label>Color</label><div class="co">${Object.values(PAL).concat(['#D9B44A', '#C4634F']).map(x => `<i style="background:${x}" class="${x === c ? 'on' : ''}"></i>`).join('')}</div><label>Type</label><div class="sg"><b>Build</b><span>Quit</span></div><label>Repeat</label><div class="sg"><b>Every day</b><span>Weekly</span><span>Monthly</span></div><label>Reminder</label><div class="in">${I('bell', 18)} 20:00 <span class="grow"></span>Every day</div></div><div class="btn">Save</div>`); }] });
// 8
const seg = k => `<div class="sg vs"><${k ? 'span' : 'b'}>${I('grid', 17)}Weeks</${k ? 'span' : 'b'}><${k ? 'b' : 'span'}>${I('ring', 17)}Year</${k ? 'b' : 'span'}></div>`;
N.push({ n: 8, name: 'Wochen oder Kreis', near: 4, de: 'Oben ein Schalter: Wochen zeigt HabitKits Raster, Jahr zeigt Pixis Kreis. Wer von HabitKit kommt, fühlt sich zu Hause, der Kreis bleibt einen Tipp entfernt.', keep: 'Kreis vollständig', lose: 'Nichts, Raster kommt dazu',
  cap: ['Start, Wochen', 'Start, Jahr', 'Gewohnheit'], s: [
    () => scr(bar('Pixi') + seg(0) + cards(L, SETS.five, { n: 30 })),
    () => scr(bar('Pixi') + seg(1) + `<div class="m2 cy">${SETS.eight.slice(0, 6).map(k => { const h = H[k], c = PAL[k]; return `<div class="cd" style="--c:${c}"><div class="cw">${circ(h, c, 146, { r0: 40, gap: 1.8 })}${tk(h, c, 'ce s')}</div><h3>${h.name}</h3><p>${h.st.cur} days</p></div>`; }).join('')}</div>`),
    () => detail(L, 'walk', (h, c) => `${seg(1)}<div class="cd ch" style="--c:${c}"><div class="cw">${circ(h, c, 268, { r0: 36, gap: 1.6 })}${tk(h, c, 'ce l')}</div></div>`, ' ')] });
// 9
N.push({ n: 9, name: 'Große Kacheln', near: 3, de: 'Weniger Wochen, größere Felder, dazu Serie und Quote gleich auf der Karte. Die Serie auf der Karte kostet bei HabitKit extra. Gut lesbar, sehr ruhig.', keep: 'Serie und Quote auf der Karte, Farben', lose: 'Kreis, ganzes Jahr auf der Karte',
  cap: ['Start', 'Gewohnheit', 'Statistik'], s: [
    () => scr(bar('Pixi') + `<div class="list">${SETS.five.slice(0, 4).map(k => { const h = H[k], c = PAL[k]; return card(h, c, `<div class="gr">${wk(h, { w: 330, n: 18, gap: 3, r: 5, labels: 1, on: c, off: L.off(c), hl: L.hl })}</div><div class="ft"><span>${I('flame', 15, 2.1)}${h.st.cur} days</span><span>${h.st.rate}%</span><em>${h.st.total} in 2026</em></div>`, tk(h, c)); }).join('')}</div>`),
    () => detail(L, 'water', hero(L, { n: 16, gap: 3.4, r: 6 })),
    () => statsScr(L, 'water')] });
// 10
N.push({ n: 10, name: 'Jahresband schwarz', near: 5, dark: 1, de: 'Tiefes Schwarz, Zahlen in Schreibmaschinenschrift, jede Gewohnheit zeigt das ganze Kalenderjahr von Januar bis Dezember als schmales Band. Rund sieben Gewohnheiten auf einem Bildschirm.', keep: 'Farben, das ganze Jahr', lose: 'Kreis, heller Grund, Weichheit',
  cap: ['Start', 'Tabelle', 'Widgets'], s: [
    () => scr(bar('2026') + `<div class="ax">${M3.map(m => `<em>${m[0]}</em>`).join('')}</div><div class="list">${SETS.eight.slice(0, 7).map(k => { const h = H[k], c = PALD[k]; return `<div class="cd bd" style="--c:${c}"><div class="hd">${ib(h, c, 15)}<h3 class="grow">${h.name}</h3><em>${h.st.cur}d</em>${tk(h, c, 'sm')}</div>${wk(h, { w: 334, n: 53, from: 0, gap: 1.2, r: 1.4, on: c, off: B.off(c), fut: '#19191B', hl: '#fff' })}</div>`; }).join('')}</div>` + sw(0)),
    () => scr(bar('2026') + `<div class="rg2"><span>Last 7 days</span><em>${domOf(TODAY - 6)} to ${domOf(TODAY)} Dec</em></div>` + compact(B, SETS.all, 7) + sw(1)),
    () => wall(wMed(B, 'read') + wSmall(B, 'walk') + wSmall(B, 'journal'), 'linear-gradient(170deg,#3B3350,#14131A)')] });

function buildNah() {
  const ov = document.getElementById('overview'), main = document.getElementById('dirs'), nav = document.getElementById('nav');
  N.forEach(d => {
    const no = String(d.n).padStart(2, '0'), cls = `k n${d.n} ${d.dark ? 'dark' : ''}`;
    main.insertAdjacentHTML('beforeend', `<section class="dir" id="d${d.n}"><header><span class="no">${no}</span><div class="ti"><h2>${d.name}</h2><p>${d.de}</p></div></header><div class="meta"><span><i>Nähe zu HabitKit</i>${'●'.repeat(d.near)}${'○'.repeat(5 - d.near)}</span><span><i>Bleibt Pixi</i>${d.keep}</span><span><i>Fällt weg</i>${d.lose}</span></div><div class="phones">${d.s.map((fn, i) => `<figure><div class="ph"><div class="scr ${cls}">${fn()}</div></div><figcaption>${d.cap[i]}</figcaption></figure>`).join('')}</div></section>`);
    nav.insertAdjacentHTML('beforeend', `<a href="#d${d.n}">${d.n}</a>`);
    const a = document.createElement('a'); a.href = '#d' + d.n; a.className = 'thumb'; a.innerHTML = `<div class="tw"></div><span><b>${d.n}</b> ${d.name}</span>`;
    a.firstChild.appendChild(document.querySelector(`#d${d.n} .ph`).cloneNode(true)); ov.appendChild(a);
  });
  const fit = () => { const w = ov.clientWidth - 8, cols = w > 700 ? 5 : 2, gap = 26; document.documentElement.style.setProperty('--ts', ((w - gap * (cols - 1)) / cols / 300).toFixed(4)); ov.style.setProperty('--cols', cols); };
  fit(); addEventListener('resize', fit);
}
