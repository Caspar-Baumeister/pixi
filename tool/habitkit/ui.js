// Shared UI bits: line icons, status bar, calendar, page assembly.
const ICONS = {
  sun: '<circle cx="12" cy="12" r="3.6"/><path d="M12 3.2v2.3M12 18.500v2.300M3.200 12h2.300M18.500 12h2.300M5.800 5.800l1.600 1.600M16.600 16.600l1.600 1.600M5.800 18.200l1.600-1.600M16.600 7.400l1.600-1.600"/>',
  book: '<path d="M3.500 5.500c2.800-1 5.700-.8 8.500.9 2.800-1.700 5.700-1.900 8.500-.9v12.600c-2.800-1-5.700-.8-8.500.9-2.800-1.700-5.700-1.900-8.500-.9zM12 6.400V19"/>',
  drop: '<path d="M12 3.500c3.300 4 5.600 6.900 5.600 9.900a5.600 5.600 0 0 1-11.200 0c0-3 2.300-5.900 5.600-9.900z"/>',
  leaf: '<path d="M5 19.500C4.500 11 9.500 5.500 19.500 4.500c.5 9.500-4.500 15-13 14.500zM5 19.500c2.800-4.200 5.800-7.200 9.500-9.500"/>',
  pen: '<path d="M4 20l1.200-4.300L16.400 4.500a2.200 2.200 0 0 1 3.100 3.100L8.300 18.800zM14.300 6.600l3.100 3.100"/>',
  moon: '<path d="M19.500 14.300A8 8 0 0 1 9.700 4.500a7.800 7.800 0 1 0 9.800 9.800z"/>',
  heart: '<path d="M12 20s-7.500-4.600-7.500-10.200A4.300 4.300 0 0 1 12 7.200a4.300 4.300 0 0 1 7.500 2.600C19.500 15.400 12 20 12 20z"/>',
  apple: '<path d="M12 7.300c-2.200-1.500-6.300-.9-6.300 4.300 0 4 2.500 8 4.600 8 .8 0 1.100-.5 1.700-.5s.9.5 1.700.5c2.100 0 4.600-4 4.600-8 0-5.200-4.100-5.800-6.300-4.300zM12 7.300c0-2 .9-3.200 2.600-3.800"/>',
  lotus: '<path d="M12 19.500c-3.200 0-8.200-1.500-8.200-6.300 2 0 4 .6 5.200 2.100-.9-3.200.2-7.100 3-10.300 2.800 3.200 3.900 7.100 3 10.300 1.200-1.500 3.200-2.100 5.200-2.100 0 4.800-5 6.300-8.200 6.300z"/>',
  smile: '<circle cx="12" cy="12" r="8.500"/><path d="M8.600 14.200a4 4 0 0 0 6.800 0M9.200 9.800v.4M14.800 9.800v.4"/>',
  spark: '<path d="M12 3.500l1.900 5.600 5.600 1.900-5.600 1.900L12 18.500l-1.900-5.600L4.500 11l5.600-1.900z"/>',
  dumbbell: '<path d="M4 9.500v5M7 7.500v9M17 7.500v9M20 9.500v5M7 12h10"/>',
  check: '<path d="M5 12.600l4.600 4.600L19 7.600"/>',
  plus: '<path d="M12 5v14M5 12h14"/>',
  x: '<path d="M6 6l12 12M18 6L6 18"/>',
  sliders: '<path d="M4 7.500h9M17.500 7.500H20M4 16.500h2.500M11 16.500h9"/><circle cx="15.300" cy="7.500" r="2.200"/><circle cx="8.700" cy="16.500" r="2.200"/>',
  gear: '<circle cx="12" cy="12" r="3"/><path d="M12 3.500v2.200M12 18.300v2.200M3.500 12h2.200M18.300 12h2.200M6 6l1.600 1.600M16.400 16.400L18 18M6 18l1.600-1.600M16.400 7.600L18 6"/>',
  back: '<path d="M14.500 5.500L8 12l6.500 6.500"/>',
  fwd: '<path d="M9.500 5.500L16 12l-6.500 6.500"/>',
  down: '<path d="M5.500 9.500L12 16l6.500-6.500"/>',
  share: '<path d="M12 14.500V3.800M8 7.500l4-3.900 4 3.900M5.500 11.500v6.300a2 2 0 0 0 2 2h9a2 2 0 0 0 2-2v-6.300"/>',
  bell: '<path d="M6.200 16.500V11a5.800 5.800 0 0 1 11.600 0v5.500l1.500 2H4.700zM10 20.500a2.100 2.100 0 0 0 4 0"/>',
  cal: '<rect x="4" y="5.500" width="16" height="14.500" rx="3"/><path d="M4 10.500h16M8.500 3.500v4M15.500 3.500v4"/>',
  flame: '<path d="M12 3.500c.6 3.200 5.200 5 5.200 10.200a5.200 5.200 0 0 1-10.400 0c0-1.900.9-3.200 2-4.300.2 1.800.9 2.800 2 3.100-.4-3 .1-5.900 1.200-9z"/>',
  chart: '<path d="M5.500 19.500V11M12 19.500v-15M18.500 19.500v-6"/>',
  ring: '<circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="3.500"/>',
  list: '<path d="M9 6.500h11M9 12h11M9 17.500h11M4.500 6.500h.2M4.500 12h.2M4.500 17.500h.2"/>',
  dots: '<path d="M6 12h.2M12 12h.2M18 12h.2"/>',
  edit: '<path d="M4 20h16M6 16l1-3.800 9-9a2 2 0 0 1 2.800 2.800l-9 9z"/>',
  home: '<path d="M4.500 11L12 4.500l7.500 6.500v8a1 1 0 0 1-1 1h-4.300v-5.500H9.800V20H5.500a1 1 0 0 1-1-1z"/>',
  lock: '<rect x="5.500" y="10.500" width="13" height="9.500" rx="2.500"/><path d="M8.500 10.500V8a3.500 3.500 0 0 1 7 0v2.500"/>',
  star: '<path d="M12 4l2.400 5 5.400.7-4 3.800 1 5.400-4.800-2.600-4.800 2.600 1-5.400-4-3.800 5.400-.7z"/>',
  image: '<rect x="4" y="5" width="16" height="14" rx="3"/><path d="M4.500 16l4.500-4.500 4 4 2.500-2.500 4 4"/><circle cx="15.500" cy="9.500" r="1.300"/>',
  print: '<path d="M7.500 9V4.500h9V9M7.500 16.500h-2a1.500 1.500 0 0 1-1.500-1.500v-4.500A1.500 1.500 0 0 1 5.500 9h13a1.500 1.500 0 0 1 1.500 1.500V15a1.500 1.500 0 0 1-1.500 1.500h-2M7.500 13.500h9v6h-9z"/>',
  clock: '<circle cx="12" cy="12" r="8.500"/><path d="M12 7.500V12l3 2"/>',
  repeat: '<path d="M5 10.500V9a3 3 0 0 1 3-3h10.500M16 3.500L18.500 6 16 8.500M19 13.500V15a3 3 0 0 1-3 3H5.500M8 20.500L5.500 18 8 15.500"/>',
  grid: '<rect x="4.500" y="4.500" width="6" height="6" rx="1.500"/><rect x="13.500" y="4.500" width="6" height="6" rx="1.500"/><rect x="4.500" y="13.500" width="6" height="6" rx="1.500"/><rect x="13.500" y="13.500" width="6" height="6" rx="1.500"/>',
  user: '<circle cx="12" cy="8.500" r="3.700"/><path d="M4.800 20c.8-3.600 3.700-5.300 7.200-5.300s6.400 1.700 7.200 5.300"/>',
  palette: '<path d="M12 4a8 8 0 1 0 0 16c1.400 0 1.900-1 1.500-2-.5-1.300.3-2.500 1.700-2.500H17a3 3 0 0 0 3-3C20 7.600 16.400 4 12 4z"/><path d="M8 11.500h.2M10.500 8h.2M14.500 8h.2"/>',
};
const I = (n, s = 22, sw = 1.8) => `<svg class="ic" width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="${sw}" stroke-linecap="round" stroke-linejoin="round">${ICONS[n] || ''}</svg>`;
const sb = () => `<div class="sb"><b>9:41</b><i class="isl"></i><span><svg width="18" height="12" viewBox="0 0 18 12"><rect x="0" y="8" width="3" height="4" rx=".8"/><rect x="5" y="5.500" width="3" height="6.500" rx=".8"/><rect x="10" y="3" width="3" height="9" rx=".8"/><rect x="15" y="0" width="3" height="12" rx=".8"/></svg><svg width="16" height="12" viewBox="0 0 16 12"><path d="M8 2.200c2.300 0 4.400.9 6 2.400l1-1.100A10.200 10.200 0 0 0 8 .6C5.300.6 2.800 1.700 1 3.500l1 1.100a8.700 8.700 0 0 1 6-2.400zm0 3.300c1.400 0 2.700.5 3.700 1.400l1-1.100A7 7 0 0 0 8 3.900c-1.800 0-3.500.7-4.700 1.900l1 1.100c1-.9 2.300-1.400 3.700-1.400zm0 3.300c-.8 0-1.500.3-2 .8l2 2.200 2-2.200c-.5-.5-1.200-.8-2-.8z"/></svg><svg width="27" height="13" viewBox="0 0 27 13"><rect x=".5" y=".5" width="23" height="12" rx="3.800" fill="none" stroke="currentColor" opacity=".4"/><rect x="2" y="2" width="20" height="9" rx="2.500"/><rect x="25" y="4.300" width="1.800" height="4.400" rx=".9" opacity=".45"/></svg></span></div>`;
const hi = '<i class="hi"></i>';
const ring = (s, center = '', cls = '') => `<div class="rg ${cls}">${s}<div class="rc">${center}</div></div>`;
const cat = (h = 28, extra = '') => `<img class="cat" src="cat.png" alt="" style="height:${h}px;${extra}">`;
const week = (() => { const mon = TODAY - wdOf(TODAY); return WD.map((w, k) => ({ w, d: mon + k, dom: domOf(mon + k), today: mon + k === TODAY, fut: mon + k > TODAY })); })();

// month calendar; cells get classes on / off / fut / tod / ns (not scheduled)
function cal(h, m, o = {}) {
  let s = WD.map(w => `<em>${o.w1 ? w[0] : w.slice(0, 2)}</em>`).join('');
  for (let k = 0; k < wdOf(MS[m]); k++) s += '<u></u>';
  for (let k = 0; k < ML[m]; k++) {
    const i = MS[m] + k, ns = h.days && !h.days.includes(wdOf(i)), v = h.d[i];
    const c = i > TODAY ? 'fut' : v ? 'on' + (h.d === MOOD.d ? ' l' + v : '') : ns ? 'ns' : 'off';
    s += `<span class="${c}${i === TODAY ? ' tod' : ''}">${k + 1}</span>`;
  }
  return `<div class="cal">${s}</div>`;
}

const DIRS = [];
function buildPage() {
  const nav = document.getElementById('nav'), ov = document.getElementById('overview'), main = document.getElementById('dirs');
  let css = '';
  DIRS.sort((a, b) => a.n - b.n).forEach(D => {
    css += D.css;
    const no = String(D.n).padStart(2, '0'), cls = 'd' + D.n;
    const shots = D.s.map((fn, k) => `<figure><div class="ph"><div class="scr ${cls}">${fn()}</div></div><figcaption>${['Home', 'Habit detail', D.third][k]}</figcaption></figure>`).join('');
    main.insertAdjacentHTML('beforeend', `<section class="dir" id="d${D.n}">
      <header><span class="no">${no}</span><div class="ti"><h2>${D.name}</h2><p>${D.de}</p></div><div class="tag"><small>Store-Untertitel</small><b>${D.tag}</b><small class="len">${D.tag.length} Zeichen</small></div></header>
      <div class="meta"><span><i>Kreis</i>${D.circle}</span><span><i>Home</i>${D.home}</span><span><i>Schrift</i>${D.type}</span><span><i>Ausrichtung</i>${D.pos}</span><span class="sw">${D.pal.map(c => `<b style="background:${c}"></b>`).join('')}</span></div>
      <div class="phones">${shots}</div></section>`);
    nav.insertAdjacentHTML('beforeend', `<a href="#d${D.n}">${D.n}</a>`);
  });
  document.head.insertAdjacentHTML('beforeend', `<style>${css}</style>`);
  DIRS.forEach(D => {
    const src = document.querySelector(`#d${D.n} .ph`), a = document.createElement('a');
    a.href = '#d' + D.n; a.className = 'thumb';
    a.innerHTML = `<div class="tw"></div><span><b>${D.n}</b> ${D.name}</span>`;
    a.firstChild.appendChild(src.cloneNode(true)); ov.appendChild(a);
  });
  const fit = () => { const w = ov.clientWidth - 8, cols = w > 860 ? 10 : 5, gap = 14; document.documentElement.style.setProperty('--ts', ((w - gap * (cols - 1)) / cols / 300).toFixed(4)); ov.style.setProperty('--cols', cols); };
  fit(); addEventListener('resize', fit);
}
