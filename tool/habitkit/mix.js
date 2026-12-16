// The mix Caspar chose: draft 3 (three views, switched at the bottom) with the year circle of draft 8 as
// the third view, in the light of today and in the espresso of draft 2. Parts come from nah.js.
const posterOf = (d, c, dark, size, o = {}) => {
  const bg = dark ? '#171412' : '#FAF6F0', ink = dark ? '#F6F0E8' : '#2A2521', off = dark ? mix('#211D1A', c, .2) : mix('#FAF6F0', c, .1);
  let s = C.mosaic(d, Object.assign({ size, r0: 30, r1: 76, nums: 1, off, fut: dark ? '#211D1A' : '#F4F1EC', lv: [0, .45, .7, 1].map(v => mix(off, c, v)), poster: { ink, core: dark ? '#211D1A' : '#fff' } }, o));
  // on brown the joints between the stones are the ground, only the ring and the months are drawn in cream
  if (dark) s = s.split(`stroke="${ink}" stroke-opacity=".6" stroke-width=".42"`).join(`stroke="${bg}" stroke-width=".7"`).split(`stroke="${ink}" stroke-opacity=".8" stroke-width=".45" fill="none"/>`).join(`stroke="${bg}" stroke-width="1.5" fill="none"/>`).split('stroke-opacity=".8"').join('stroke-opacity=".5"');
  return s.replace('viewBox="0 0 200 200"', 'viewBox="4 4 192 192"');
};
const lvls = h => h.d.map((v, i) => v ? { .45: 1, .7: 2, 1: 3 }[dayLvl(h, i)] : 0);
const sw3 = k => `<div class="sw">${['grid', 'list', 'ring'].map((n, i) => `<i${i === k ? ' class="on"' : ''}>${I(n, 20)}</i>`).join('')}</div>`;
const circT = (h, c, size, dark, o) => circ(h, c, size, Object.assign({ off: dark ? mix('#211D1A', c, .2) : mix('#ffffff', c, .15), fut: dark ? '#2C2723' : '#F2EDE6' }, o));
const kp2 = (v, l) => `<div class="cd kp"><b>${v}</b><p>${l}</p></div>`;
const legend = (c, dark) => `<div class="lg">Less${[.45, .7, 1].map(v => `<i style="background:${mix(dark ? '#171412' : '#FAF6F0', c, v)}"></i>`).join('')}More</div>`;
const MIXS = (T, dark) => [
  ['Ansicht 1: Karten', () => scr(bar('Pixi') + cards(T, SETS.five, { n: 30 }) + sw3(0))],
  ['Ansicht 2: Tabelle', () => scr(bar('Pixi') + `<div class="rg2"><span>Last 5 days</span><em>${domOf(TODAY - 4)} to ${domOf(TODAY)} Dec</em></div>` + compact(T, SETS.all) + sw3(1))],
  ['Ansicht 3: Kreis', () => scr(bar('Pixi') + `<div class="m2 cy">${SETS.eight.slice(0, 6).map(k => { const h = H[k], c = T.pal[k]; return `<div class="cd" style="--c:${c}"><div class="cw">${circT(h, c, 146, dark, { r0: 40, gap: 1.8 })}${tk(h, c, 'ce s')}</div><h3>${h.name}</h3><p>${h.st.cur} days</p></div>`; }).join('')}</div>` + sw3(2))],
  ['Gewohnheit mit großem Kreis', () => { const h = H.walk, c = T.pal.walk; return scr(`<div class="bar"><i class="rb">${I('back', 21, 2.1)}</i><h1 class="mid" style="padding-left:50px">${h.name}</h1><i class="rb">${I('share', 20)}</i><i class="rb">${I('edit', 20)}</i></div><div class="dt">${seg(1).replace('vs', 'vs thin')}<div class="big"><div class="cw">${posterOf(lvls(h), c, dark, 318)}<div class="mid2"><b>${h.st.cur}</b><p>days</p></div></div>${legend(c, dark)}</div><div class="k3">${kp2(h.st.total, 'Days done')}${kp2(h.st.best, 'Best streak')}${kp2(h.st.rate + '%', 'Completed')}</div>${month(h, c)}</div>`); }],
  ['Übersicht mit großem Kreis', () => { const c = T.pal.walk, a = combine(SETS.eight.map(k => H[k])); return scr(`<div class="bar"><i class="rb">${I('back', 21, 2.1)}</i><h1 class="mid" style="padding-left:42px">Statistics</h1><i class="rb yr">2026</i></div><div class="dt"><div class="sc"><b>All</b>${SETS.eight.slice(0, 6).map(k => `<i class="rb" style="color:${T.pal[k]}">${I(H[k].icon, 20)}</i>`).join('')}</div><div class="big"><div class="cw">${posterOf(a.day.map(v => v <= 0 ? 0 : v < .5 ? 1 : v < .8 ? 2 : 3), c, dark, 256, { nums: 0, r0: 33 })}<div class="mid2 s"><b>2026</b><p>all habits</p></div></div>${legend(c, dark)}</div><div class="k2">${kp2('1,413', 'Check marks')}${kp2('81%', 'Completed')}</div><div class="cd"><div class="mh"><b>Done per month</b></div>${curve(H.walk, c)}</div></div>`); }],
  ['Widgets mit Kreis', () => wall(`<div class="wd m td"><div class="wh"><h3>Today</h3><span class="grow"></span><p>3 of 4</p></div><div class="r4">${['walk', 'read', 'meditate', 'journal'].map(k => { const h = H[k], c = T.pal[k]; return `<div style="--c:${c}"><div class="cw">${circT(h, c, 78, dark, { r0: 50, gap: 1.6, round: 0 })}${tk(h, c, 'ce w')}</div><p>${h.name.replace('Morning walk', 'Walk')}</p></div>`; }).join('')}</div></div>` + ['walk', 'yoga'].map(k => { const h = H[k], c = T.pal[k]; return `<div class="wd s sc1" style="--c:${c}"><div class="wh"><h3>${h.name.replace('Morning walk', 'Walk')}</h3><span class="grow"></span><em>${I('flame', 13, 2.2)}${h.st.cur}</em></div><div class="cw">${circT(h, c, 112, dark, { r0: 42, gap: 1.6 })}${tk(h, c, 'ce s')}</div></div>`; }).join(''), dark ? 'linear-gradient(170deg,#4A372B,#1E1613)' : 'linear-gradient(170deg,#F4D9B8,#E3A795)')],
];
const TONES = { a: ['A: wie Entwurf 2', '#171412', '#211D1A', '#2C2723', '#332D28'], b: ['B: wärmer', '#1F1814', '#2B221C', '#372C25', '#403329'], c: ['C: deutlich braun', '#2A1F19', '#382A22', '#45352B', '#4F3D31'] };
const tone = (html, t) => ['#171412', '#211D1A', '#2C2723', '#332D28'].reduce((s, c, i) => s.split(c).join(t[i + 1]), html);
function buildTones() {
  const out = document.getElementById('dirs'), old = D.off;
  out.insertAdjacentHTML('beforeend', `<section class="dir"><header><div class="ti"><h2>Wie braun?</h2><p>Derselbe Bildschirm in drei Tönen, oben die Kreisansicht, unten der große Kreis.</p></div></header>${[2, 3].map(n => `<div class="phones">${Object.values(TONES).map(t => {
    D.off = c => mix(t[2], c, .17); const body = tone(MIXS(D, 1)[n][1](), t);
    return `<figure><div class="ph"><div class="scr k mix dark" style="--bg:${t[1]};--card:${t[2]};--soft:${t[3]};--line:${t[4]};--sh:inset 0 0 0 1px ${t[4]}">${body}</div></div><figcaption>${t[0]}</figcaption></figure>`; }).join('')}</div>`).join('')}</section>`);
  D.off = old;
}
function buildMix() {
  const q = new URLSearchParams(location.search).get('m'), out = document.getElementById('dirs');
  [['dunkel', D, 1, 'Espresso', 'Deine drei Ansichten, der große Kreis und das Widget in warmem Dunkelbraun.'], ['hell', L, 0, 'Hell', 'Dieselben sechs Bildschirme in den Farben von heute.']].forEach(([id, T, dark, t, de]) => {
    if (q && q !== id) return;
    const sc = MIXS(T, dark), row = a => `<div class="phones">${a.map(([c, fn]) => `<figure><div class="ph"><div class="scr k mix ${dark ? 'dark' : ''}">${fn()}</div></div><figcaption>${c}</figcaption></figure>`).join('')}</div>`;
    out.insertAdjacentHTML('beforeend', `<section class="dir" id="${id}"><header><div class="ti"><h2>${t}</h2><p>${de}</p></div></header>${row(sc.slice(0, 3))}${row(sc.slice(3))}</section>`);
  });
}
