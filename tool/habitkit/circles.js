// Year circles as SVG strings. All draw into a 200 x 200 viewBox, centre 100/100.
// Angles are given in turns (0..1), 0 at the top, clockwise.
const TAU = Math.PI * 2;
const f = n => { const s = n.toFixed(2); return s.indexOf('.') < 0 ? s : s.replace(/0+$/, '').replace(/\.$/, ''); };
const P = (r, a) => [100 + r * Math.sin(a * TAU), 100 - r * Math.cos(a * TAU)];
function sector(r0, r1, a0, a1) {
  const [x0, y0] = P(r1, a0), [x1, y1] = P(r1, a1), [x2, y2] = P(r0, a1), [x3, y3] = P(r0, a0), lg = (a1 - a0) > .5 ? 1 : 0;
  return `M${f(x0)} ${f(y0)}A${f(r1)} ${f(r1)} 0 ${lg} 1 ${f(x1)} ${f(y1)}L${f(x2)} ${f(y2)}A${f(r0)} ${f(r0)} 0 ${lg} 0 ${f(x3)} ${f(y3)}Z`;
}
const dot = (x, y, r) => `M${f(x - r)} ${f(y)}a${f(r)} ${f(r)} 0 1 0 ${f(2 * r)} 0a${f(r)} ${f(r)} 0 1 0 ${f(-2 * r)} 0Z`;
function arc(r, a0, a1) { const [x0, y0] = P(r, a0), [x1, y1] = P(r, a1), lg = (a1 - a0) > .5 ? 1 : 0; return `M${f(x0)} ${f(y0)}A${f(r)} ${f(r)} 0 ${lg} 1 ${f(x1)} ${f(y1)}`; }
function ray(r0, r1, a) { const [x0, y0] = P(r0, a), [x1, y1] = P(r1, a); return `M${f(x0)} ${f(y0)}L${f(x1)} ${f(y1)}`; }
function bucket() {
  const m = new Map();
  return { add(k, d) { m.set(k, (m.get(k) || '') + d); }, fill() { let s = ''; m.forEach((d, k) => s += `<path d="${d}" fill="${k}"/>`); return s; }, stroke(w, cap) { let s = ''; m.forEach((d, k) => s += `<path d="${d}" fill="none" stroke="${k}" stroke-width="${w}" stroke-linecap="${cap || 'butt'}"/>`); return s; } };
}
// colour of one day: o.on / o.off / o.fut, or o.lv[level] for mood data
function colOf(d, i, o) { if (i > (o.today == null ? TODAY : o.today)) return o.fut || o.off; const v = d[i]; return v ? (o.lv ? o.lv[v] : o.on) : o.off; }
const lvl = (v, max, o) => v <= 0 ? o.off : mix(o.lo || mix(o.off, o.on, .28), o.on, Math.min(1, (v - 1) / Math.max(1, max - 1)));
function labels(o) {
  const L = o.labels; if (!L) return ''; let s = '';
  for (let m = 0; m < 12; m++) { const a = L.eq ? (m + .5) / 12 : (MS[m] + ML[m] / 2) / 365, [x, y] = P(L.r || 96, a); s += `<text x="${f(x)}" y="${f(y)}" text-anchor="middle" dominant-baseline="central" font-size="${L.size || 6.5}" font-weight="${L.weight || 600}" fill="${L.color}" ${L.font ? `font-family="${L.font}"` : ''}>${L.long ? M3[m] : MI[m]}</text>`; }
  return s;
}
const svg = (o, body) => `<svg class="yc" width="${o.size}" height="${o.size}" viewBox="0 0 200 200">${body}${labels(o)}${o.extra || ''}</svg>`;
const C = {};

// 1. HabitKit's week grid bent into a ring: 53 weeks around, 7 weekday rings
C.weekRing = (d, o) => {
  const r0 = o.r0 || 40, r1 = o.r1 || 98, rw = (r1 - r0) / 7, gap = o.gap || 0, span = (1 - gap) / 53, pad = o.pad == null ? .7 : o.pad, b = bucket();
  for (let i = 0; i < 365; i++) {
    const w = wkOf(i), wd = wdOf(i), ri = r0 + wd * rw, col = colOf(d, i, o), a0 = gap / 2 + w * span;
    if (o.shape === 'dot') { const rm = ri + rw / 2, [x, y] = P(rm, a0 + span / 2); b.add(col, dot(x, y, Math.min(rw * .43, Math.PI * rm / 53 * (o.fillf || .78)))); }
    else { const pa = pad / (TAU * (ri + rw / 2)); b.add(col, sector(ri + pad / 2, ri + rw - pad / 2, a0 + pa / 2, a0 + span - pa / 2)); }
  }
  return svg(o, b.fill());
};

// 2. Twelve month wedges, each filled with day dots from the centre outwards
C.monthWedges = (d, o) => {
  const ri = o.ri || 27, step = o.step || 6.7, padA = .0085, wedge = 1 / 12 - 2 * padA, b = bucket(), dr = o.dr || step * .39;
  const rows = []; { let n = 0, r = ri; while (n < 31) { const k = Math.max(1, Math.floor(wedge * TAU * r / step + .5)); rows.push([r, Math.min(k, 31 - n)]); n += k; r += step; } }
  for (let m = 0; m < 12; m++) {
    let day = 0;
    for (const [r, k] of rows) for (let j = 0; j < k; j++, day++) {
      if (day >= ML[m]) break;
      const a = m / 12 + padA + wedge * (j + .5) / k, [x, y] = P(r, a);
      b.add(colOf(d, MS[m] + day, o), dot(x, y, dr));
    }
  }
  return svg(o, b.fill());
};

// 3. Twelve concentric month rings, January in the middle
C.monthRings = (d, o) => {
  const r0 = o.r0 || 22, r1 = o.r1 || 98, pitch = (r1 - r0) / 12, sw = pitch * (o.fillf || .66), b = bucket(), g = o.g == null ? .12 : o.g;
  for (let m = 0; m < 12; m++) {
    const r = r0 + ((o.rev ? 11 - m : m) + .5) * pitch;
    for (let k = 0; k < ML[m]; k++) b.add(colOf(d, MS[m] + k, o), arc(r, (k + g) / ML[m], (k + 1 - g) / ML[m]));
  }
  return svg(o, b.stroke(f(sw)));
};

// 4. A spiral of 365 dots, 1 January in the centre
C.spiral = (d, o) => {
  const ri = o.ri || 15, ro = o.ro || 95, turns = o.turns || 9, k = (ro - ri) / (turns * TAU), N = 3000, cum = [0], b = bucket();
  for (let j = 1; j <= N; j++) { const t = turns * TAU * j / N, r = ri + k * t; cum.push(cum[j - 1] + Math.hypot(r, k) * turns * TAU / N); }
  let j = 0; const pts = [];
  for (let i = 0; i < 365; i++) {
    const s = cum[N] * i / 364; while (j < N && cum[j] < s) j++;
    const t = turns * TAU * j / N, r = ri + k * t, x = 100 + r * Math.sin(t), y = 100 - r * Math.cos(t);
    pts.push([x, y]); b.add(colOf(d, i, o), dot(x, y, o.dr || 3.1));
  }
  let line = ''; if (o.thread) { line = `<path d="M${pts.map(p => f(p[0]) + ' ' + f(p[1])).join('L')}" fill="none" stroke="${o.thread}" stroke-width=".6"/>`; }
  return svg(o, line + b.fill());
};

// 5. Twelve petals, one per month, each grown to that month's share
C.petals = (v, o) => {
  const r0 = o.r0 || 16, L = (o.r1 || 97) - r0, w = o.w || 15; let s = '';
  const petal = (len, wd) => `M100 ${f(100 - r0)}C${f(100 - wd)} ${f(100 - r0 - len * .3)} ${f(100 - wd * .95)} ${f(100 - r0 - len * .78)} 100 ${f(100 - r0 - len)}C${f(100 + wd * .95)} ${f(100 - r0 - len * .78)} ${f(100 + wd)} ${f(100 - r0 - len * .3)} 100 ${f(100 - r0)}Z`;
  const tm = o.today == null ? monthOf(TODAY) : 11;
  for (let m = 0; m < 12; m++) {
    const rot = `transform="rotate(${m * 30 + 15} 100 100)"`, fut = m > tm;
    s += `<path d="${petal(L, w)}" ${rot} fill="${fut ? (o.fut || o.off) : o.off}" ${o.line ? `stroke="${o.line}" stroke-width=".8"` : ''}/>`;
    if (!fut && v[m] > 0) { const t = .3 + .7 * v[m]; s += `<path d="${petal(L * t, w * (.55 + .45 * v[m]))}" ${rot} fill="${o.cols ? o.cols[m] : o.on}"/>`; }
  }
  if (o.core) s += `<circle cx="100" cy="100" r="${r0 - 3}" fill="${o.core}"/>`;
  return svg(o, s);
};

// 6. Radial bars, one per week, as long as the days done that week
C.radialBars = (v, max, o) => {
  const r0 = o.r0 || 40, r1 = o.r1 || 97, b = bucket(), tw = wkOf(o.today == null ? TODAY : o.today);
  for (let w = 0; w < 53; w++) {
    const a = (w + .5) / 53;
    if (w > tw || v[w] === 0) b.add(w > tw ? (o.fut || o.off) : o.off, ray(r0, r0 + .01, a));
    else b.add(v[w] >= max && o.hi ? o.hi : o.on, ray(r0, r0 + (r1 - r0) * v[w] / max, a));
  }
  return svg(o, b.stroke(o.sw || 3.4, 'round'));
};

// 7. A dial of 365 ticks: long when done, short when missed
C.tickRing = (d, o) => {
  const r1 = o.r1 || 98, rin = o.rin || 76, b = bucket(), td = o.today == null ? TODAY : o.today; let s = '';
  for (let i = 0; i < 365; i++) {
    const a = (i + .5) / 365;
    if (i > td) b.add(o.fut || o.off, ray(r1 - 4, r1, a));
    else if (d[i]) b.add(o.lv ? o.lv[d[i]] : o.on, ray(rin, r1, a));
    else b.add(o.off, ray(r1 - 7, r1, a));
  }
  if (o.marks) for (let m = 0; m < 12; m++) s += `<path d="${ray(rin - 9, rin - 4, MS[m] / 365)}" stroke="${o.marks}" stroke-width="1" stroke-linecap="round"/>`;
  if (o.hand) { const a = (td + .5) / 365, [x, y] = P(rin - 6, a); s += `<path d="${ray(o.handR || 30, rin - 6, a)}" stroke="${o.hand}" stroke-width="1.6" stroke-linecap="round"/><circle cx="${f(x)}" cy="${f(y)}" r="3" fill="${o.hand}"/>`; }
  return svg(o, b.stroke(o.sw || 1.05) + s);
};

// 8. A donut cut into weeks, each week as strong as its days done
C.weekDonut = (v, max, o) => {
  const r0 = o.r0 || 52, r1 = o.r1 || 97, g = o.g == null ? .0022 : o.g, b = bucket(), tw = wkOf(o.today == null ? TODAY : o.today);
  for (let w = 0; w < 53; w++) b.add(w > tw ? (o.fut || o.off) : lvl(v[w], max, o), sector(r0, r1, w / 53 + g, (w + 1) / 53 - g));
  return svg(o, b.fill());
};

// 9. All habits as concentric rings inside one shared circle
C.concentric = (list, o) => {
  const r0 = o.r0 || 38, r1 = o.r1 || 98, n = list.length, pitch = (r1 - r0) / n, sw = pitch * (o.fillf || .7); let s = '';
  list.forEach((h, k) => {
    const r = r1 - (k + .5) * pitch, b = bucket();
    s += `<circle cx="100" cy="100" r="${f(r)}" fill="none" stroke="${h.off || o.off}" stroke-width="${f(sw)}"/>`;
    let st = -1;
    for (let i = 0; i <= TODAY + 1; i++) {
      const v = i <= TODAY && h.d[i];
      if (v && st < 0) st = i;
      if (!v && st >= 0) { b.add(h.on, arc(r, (st + .08) / 365, (i - .08) / 365)); st = -1; }
    }
    s += b.stroke(f(sw));
  });
  return svg(o, s);
};

// 10. Sunflower: 365 seeds set by the golden angle, 1 January in the centre
C.phyllo = (d, o) => {
  const R = o.R || 95, k = R / Math.sqrt(365), b = bucket();
  for (let i = 0; i < 365; i++) {
    const r = k * Math.sqrt(i + .6), t = i * 2.399963, x = 100 + r * Math.sin(t), y = 100 - r * Math.cos(t);
    b.add(colOf(d, i, o), dot(x, y, (o.dr || 2.75) * (.8 + .25 * Math.sqrt(i / 365))));
  }
  return svg(o, b.fill());
};

// 11. Year in pixels, packed into a disc: 365 tiles, read row by row
const PIX = (() => { const N = 23, c = []; for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) c.push([x, y, Math.hypot(x - 11, y - 11) + (y * N + x) * 1e-6]); c.sort((a, b) => a[2] - b[2]); return c.slice(0, 365).sort((a, b) => a[1] - b[1] || a[0] - b[0]); })();
C.pixelDisc = (d, o) => {
  const s = 200 / 23, g = o.g == null ? 1.3 : o.g, q = o.rad == null ? 1.6 : o.rad, b = bucket(), w = s - g;
  PIX.forEach(([x, y], i) => { const X = x * s + g / 2, Y = y * s + g / 2; b.add(colOf(d, i, o), `M${f(X + q)} ${f(Y)}h${f(w - 2 * q)}a${q} ${q} 0 0 1 ${q} ${q}v${f(w - 2 * q)}a${q} ${q} 0 0 1 -${q} ${q}h${f(-(w - 2 * q))}a${q} ${q} 0 0 1 -${q} -${q}v${f(-(w - 2 * q))}a${q} ${q} 0 0 1 ${q} -${q}Z`); });
  return svg(o, b.fill());
};

// 12. A wreath: one leaf per week
C.wreath = (v, max, o) => {
  const r = o.r || 76, tw = wkOf(o.today == null ? TODAY : o.today), l = o.l || 21, w = o.w || 5.6; let s = `<circle cx="100" cy="100" r="${r}" fill="none" stroke="${o.stem || o.off}" stroke-width="1"/>`;
  const leaf = `M0 0C${-w} ${-l * .3} ${-w} ${-l * .7} 0 ${-l}C${w} ${-l * .7} ${w} ${-l * .3} 0 0Z`;
  for (let k = 0; k < 53; k++) {
    const a = (k + .5) / 53, [x, y] = P(r, a), rot = a * 360 + (k % 2 ? 38 : 142), fut = k > tw;
    s += `<path d="${leaf}" transform="translate(${f(x)} ${f(y)}) rotate(${f(rot)})" fill="${fut ? 'none' : lvl(v[k], max, o)}" ${fut ? `stroke="${o.fut || o.off}" stroke-width=".9"` : ''}/>`;
  }
  return svg(o, s);
};

// 13. Streak arcs: every run of days is one arc, long runs are thick
C.streakArcs = (d, o) => {
  const r = o.r || 84, td = o.today == null ? TODAY : o.today, thin = bucket(), mid = bucket(), fat = bucket();
  let s = `<circle cx="100" cy="100" r="${r}" fill="none" stroke="${o.off}" stroke-width="${o.track || 2}"/>`, st = -1;
  for (let i = 0; i <= td + 1; i++) {
    const v = i <= td && d[i];
    if (v && st < 0) st = i;
    if (!v && st >= 0) {
      const n = i - st, cur = i >= td && o.hi, col = cur ? o.hi : o.on, B = n >= 7 ? fat : n >= 3 ? mid : thin, w = n >= 7 ? (o.w3 || 11) : n >= 3 ? (o.w2 || 6) : (o.w1 || 3);
      const capA = w / 2 / (TAU * r), a0 = st / 365 + capA, a1 = Math.max(a0 + .0001, i / 365 - capA);
      B.add(col, arc(r, a0, a1)); st = -1;
    }
  }
  return svg(o, s + thin.stroke(o.w1 || 3, 'round') + mid.stroke(o.w2 || 6, 'round') + fat.stroke(o.w3 || 11, 'round'));
};

// 14. Twelve month arcs, each filled to that month's share
C.monthArcs = (v, o) => {
  const r = o.r || 84, sw = o.sw || 13, capA = sw / 2 / (TAU * r), g = (o.g || .006) + capA, tm = o.today == null ? monthOf(TODAY) : 11; let s = '';
  for (let m = 0; m < 12; m++) {
    const a0 = m / 12 + g, a1 = (m + 1) / 12 - g;
    s += `<path d="${arc(r, a0, a1)}" fill="none" stroke="${m > tm ? (o.fut || o.off) : o.off}" stroke-width="${sw}" stroke-linecap="round"/>`;
    if (m <= tm && v[m] > .02) s += `<path d="${arc(r, a0, a0 + (a1 - a0) * v[m])}" fill="none" stroke="${o.cols ? o.cols[m] : o.on}" stroke-width="${sw}" stroke-linecap="round"/>`;
  }
  return svg(o, s);
};

// 15. Rose chart: twelve month wedges, stacked by habit
C.rose = (list, o) => {
  const r0 = o.r0 || 14, R = o.r1 || 97, g = .004, tm = monthOf(TODAY); let s = '';
  const tot = list.reduce((a, h) => a + (h.per || 1), 0);
  for (let m = 0; m < 12; m++) {
    const a0 = m / 12 + g, a1 = (m + 1) / 12 - g; let cum = 0;
    s += `<path d="${sector(r0, R, a0, a1)}" fill="${m > tm ? (o.fut || o.off) : o.off}"/>`;
    if (m > tm) continue;
    for (const h of list) {
      const share = h.mrate[m] * (h.per || 1) / tot, ra = r0 + (R - r0) * Math.sqrt(cum), rb = r0 + (R - r0) * Math.sqrt(cum + share);
      if (share > .003) s += `<path d="${sector(ra + (cum ? .5 : 0), rb, a0, a1)}" fill="${h.on}"/>`;
      cum += share;
    }
  }
  return svg(o, s);
};

// 16. Sun: 365 rays, length and colour follow the day's level (mood 1..5)
C.sunrays = (d, o) => {
  const r0 = o.r0 || 44, r1 = o.r1 || 98, b = bucket(), td = TODAY;
  for (let i = 0; i < 365; i++) {
    const a = (i + .5) / 365, v = d[i];
    if (i > td || !v) b.add(i > td ? (o.fut || o.off) : o.off, ray(r0, r0 + 2.5, a));
    else b.add(o.lv[v], ray(r0, r0 + (r1 - r0) * (.18 + .82 * v / 5), a));
  }
  return svg(o, b.stroke(o.sw || 1.2, o.cap || 'butt'));
};

// 18. Pearls: one bead per week, as big as the days done
C.pearls = (v, max, o) => {
  const r = o.r || 84, mr = o.mr || 4.7, b = bucket(), tw = wkOf(o.today == null ? TODAY : o.today); let s = o.thread ? `<circle cx="100" cy="100" r="${r}" fill="none" stroke="${o.thread}" stroke-width=".7"/>` : '';
  for (let w = 0; w < 53; w++) {
    const [x, y] = P(r, (w + .5) / 53);
    if (w > tw || !v[w]) b.add(w > tw ? (o.fut || o.off) : o.off, dot(x, y, 1.25));
    else b.add(v[w] >= max && o.hi ? o.hi : o.on, dot(x, y, 1.7 + (mr - 1.7) * v[w] / max));
  }
  return svg(o, s + b.fill());
};

// 19. Twelve moons: each month waxes with its share of days done
C.moons = (v, o) => {
  const r = o.r || 74, mr = o.mr || 16.5, tm = o.today == null ? monthOf(TODAY) : 11; let s = '';
  for (let m = 0; m < 12; m++) {
    const [x, y] = P(r, (m + .5) / 12), p = v[m];
    if (m > tm) { s += `<circle cx="${f(x)}" cy="${f(y)}" r="${mr - .6}" fill="none" stroke="${o.fut || o.off}" stroke-width="1.2" stroke-dasharray="2.2 2.6"/>`; continue; }
    s += `<circle cx="${f(x)}" cy="${f(y)}" r="${mr}" fill="${o.off}"/>`;
    if (p >= .985) s += `<circle cx="${f(x)}" cy="${f(y)}" r="${mr}" fill="${o.on}"/>`;
    else if (p > .02) { const rx = mr * Math.abs(1 - 2 * p); s += `<path d="M${f(x)} ${f(y - mr)}A${mr} ${mr} 0 0 1 ${f(x)} ${f(y + mr)}A${f(rx)} ${mr} 0 0 ${p > .5 ? 1 : 0} ${f(x)} ${f(y - mr)}Z" fill="${o.on}"/>`; }
  }
  return svg(o, s);
};

// 20. Sunburst: months inside, weeks in the middle, days outside
C.sunburst = (d, st, o) => {
  const b = bucket(), td = TODAY, tw = wkOf(td), tm = monthOf(td), R = o.radii || [30, 50, 53, 72, 75, 98];
  for (let m = 0; m < 12; m++) b.add(m > tm ? (o.fut || o.off) : lvl(Math.round(st.mrate[m] * 6), 6, o), sector(R[0], R[1], MS[m] / 365 + .003, (MS[m] + ML[m]) / 365 - .003));
  for (let w = 0; w < 53; w++) { const a0 = Math.max(0, (w * 7 - J1) / 365), a1 = Math.min(1, (w * 7 - J1 + 7) / 365); b.add(w > tw ? (o.fut || o.off) : lvl(st.weeks[w], st.per, o), sector(R[2], R[3], a0 + .0012, a1 - .0012)); }
  for (let i = 0; i < 365; i++) b.add(colOf(d, i, o), sector(R[4], R[5], (i + .14) / 365, (i + .86) / 365));
  return svg(o, b.fill());
};
