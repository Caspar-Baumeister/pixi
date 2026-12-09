// Pixi's current year wheel as SVG: twelve month wedges, each a mosaic of uneven, angular day cells
// (Voronoi cells around jittered seeds), day 1 at the centre, January centred at the top.
// Same construction as lib/widgets/circle_year.dart, only the rows adapt to the size of the hole.
const MOS = {};
const MOS_W = Math.PI / 6, MOS_A0 = -Math.PI / 2 - MOS_W / 2;
function mosGeo(r0, r1, gap) {
  const key = r0 + '|' + r1 + '|' + gap; if (MOS[key]) return MOS[key];
  const W = MOS_W, cells = new Array(365), g = gap / 2;
  const clip = (poly, a, b) => {
    const mx = (a[0] + b[0]) / 2, my = (a[1] + b[1]) / 2, nx = b[0] - a[0], ny = b[1] - a[1], nl = Math.hypot(nx, ny);
    const side = p => ((p[0] - mx) * nx + (p[1] - my) * ny) / nl + g, out = [];
    for (let i = 0; i < poly.length; i++) {
      const cur = poly[i], prev = poly[(i + poly.length - 1) % poly.length], sc = side(cur), sp = side(prev);
      const X = () => { const t = sp / (sp - sc); return [prev[0] + (cur[0] - prev[0]) * t, prev[1] + (cur[1] - prev[1]) * t]; };
      if (sc <= 0) { if (sp > 0) out.push(X()); out.push(cur); } else if (sp <= 0) out.push(X());
    }
    return out;
  };
  for (let m = 0; m < 12; m++) {
    const a0 = MOS_A0 + m * W, days = ML[m], rnd = rng(2026 * 31 + (m + 1) * 7);
    const side = Math.sqrt(W / 2 * (r1 * r1 - r0 * r0) / days), R = Math.max(2, Math.round((r1 - r0) / side)), rh = (r1 - r0) / R;
    // days per row, in proportion to the row's radius
    const rad = [], cnt = [], frac = []; let sum = 0, left = days;
    for (let r = 0; r < R; r++) { rad.push(r0 + rh * (r + .5)); sum += rad[r]; }
    for (let r = 0; r < R; r++) { const v = days * rad[r] / sum; cnt.push(Math.floor(v)); frac.push([v - cnt[r], r]); left -= cnt[r]; }
    frac.sort((x, y) => y[0] - x[0]); for (let k = 0; k < left; k++) cnt[frac[k][1]]++;
    const seeds = [];
    for (let r = 0; r < R; r++) for (let k = 0; k < cnt[r]; k++) {
      const ang = a0 + W * (k + .5) / cnt[r], jr = (rnd() - .5) * rh * .55, ja = (rnd() - .5) * W / cnt[r] * .55;
      seeds.push([100 + (rad[r] + jr) * Math.cos(ang + ja), 100 + (rad[r] + jr) * Math.sin(ang + ja)]);
    }
    const wedge = [], seg = 10, ri = r0 + g, ro = r1 - g;
    for (let i = 0; i <= seg; i++) { const a = a0 + g / ri + (W - 2 * g / ri) * i / seg; wedge.push([100 + ri * Math.cos(a), 100 + ri * Math.sin(a)]); }
    for (let i = seg; i >= 0; i--) { const a = a0 + g / ro + (W - 2 * g / ro) * i / seg; wedge.push([100 + ro * Math.cos(a), 100 + ro * Math.sin(a)]); }
    seeds.forEach((s, i) => { let poly = wedge; for (let j = 0; j < seeds.length && poly.length >= 3; j++) if (j !== i) poly = clip(poly, s, seeds[j]); cells[MS[m] + i] = poly; });
  }
  return MOS[key] = cells;
}
let MOS_ID = 0;
// o.poster {ink}: the current app look with ink outlines, month band, dotted ring. Without it: cells with gaps.
// o.nums: day numbers, o.mlab: month initials outside, o.sel: one highlighted day.
C.mosaic = (d, o) => {
  const r0 = o.r0 || 40, r1 = o.r1 || 98, po = o.poster, gap = po ? 0 : (o.gap == null ? 1.7 : o.gap), cells = mosGeo(r0, r1, gap), by = new Map();
  const pth = p => 'M' + p.map(q => f(q[0]) + ' ' + f(q[1])).join('L') + 'Z';
  const cen = p => { let x = 0, y = 0; p.forEach(q => { x += q[0]; y += q[1]; }); return [x / p.length, y / p.length]; };
  const at = (r, a) => [100 + r * Math.cos(a), 100 + r * Math.sin(a)];
  let s = '', nums = '';
  for (let i = 0; i < 365; i++) {
    const p = cells[i]; if (!p || p.length < 3) continue;
    const c = colOf(d, i, o); by.set(c, (by.get(c) || '') + pth(p));
    if (o.nums) { const [x, y] = cen(p), on = d[i] && i <= TODAY; nums += `<text x="${f(x)}" y="${f(y)}" fill="${on ? '#fff' : po.ink}" fill-opacity="${on ? .92 : .6}">${domOf(i)}</text>`; }
  }
  by.forEach((dd, c) => s += po ? `<path d="${dd}" fill="${c}" stroke="${po.ink}" stroke-opacity=".6" stroke-width=".42" stroke-linejoin="round"/>` : `<path d="${dd}" fill="${c}" stroke="${c}" stroke-width="${o.round == null ? .7 : o.round}" stroke-linejoin="round"/>`);
  if (nums) s += `<g font-size="3.1" font-weight="700" text-anchor="middle" dominant-baseline="central">${nums}</g>`;
  if (po) {
    const ink = po.ink, rb = r1 + 10, rd = r1 + 13.4, rx = r1 + 18, id = 'mo' + (MOS_ID++); let ln = '', dots = '', txt = '', defs = '';
    for (let m = 0; m < 12; m++) {
      const a = MOS_A0 + m * MOS_W, [x0, y0] = at(r0, a), [x1, y1] = at(r1, a), [bx, by2] = at(r1 + 5, a), [tx0, ty0] = at(r1 + 3, a), [tx1, ty1] = at(r1 + 3, a + MOS_W);
      ln += `M${f(x0)} ${f(y0)}L${f(x1)} ${f(y1)}`; dots += dot(bx, by2, .55);
      defs += `<path id="${id}${m}" d="M${f(tx0)} ${f(ty0)}A${f(r1 + 3)} ${f(r1 + 3)} 0 0 1 ${f(tx1)} ${f(ty1)}"/>`;
      txt += `<text><textPath href="#${id}${m}" startOffset="50%" text-anchor="middle">${MN[m].toUpperCase()}</textPath></text>`;
    }
    for (let k = 0; k < 144; k++) { const [x, y] = at(rd, k / 144 * TAU); dots += dot(x, y, .5); }
    s = `<circle cx="100" cy="100" r="${rx}" fill="${po.glow || 'none'}"/>` + s
      + `<path d="${ln}" stroke="${ink}" stroke-opacity=".8" stroke-width=".45" fill="none"/>`
      + `<circle cx="100" cy="100" r="${r1}" fill="none" stroke="${ink}" stroke-opacity=".8" stroke-width=".45"/><circle cx="100" cy="100" r="${rb}" fill="none" stroke="${ink}" stroke-opacity=".8" stroke-width=".35"/><circle cx="100" cy="100" r="${rx}" fill="none" stroke="${ink}" stroke-opacity=".8" stroke-width=".55"/>`
      + `<circle cx="100" cy="100" r="${r0}" fill="${po.core || '#fff'}" stroke="${ink}" stroke-opacity=".8" stroke-width=".5"/>`
      + `<path d="${dots}" fill="${ink}" fill-opacity=".75"/><defs>${defs}</defs><g font-size="5.4" font-weight="600" letter-spacing=".7" fill="${ink}" font-family="Fraunces,serif">${txt}</g>`;
  }
  if (o.mlab) { const L = o.mlab; for (let m = 0; m < 12; m++) { const [x, y] = at(L.r || 96, MOS_A0 + (m + .5) * MOS_W); s += `<text x="${f(x)}" y="${f(y)}" text-anchor="middle" dominant-baseline="central" font-size="${L.size || 5.4}" font-weight="${L.weight || 600}" fill="${L.color}">${L.long ? M3[m] : MI[m]}</text>`; } }
  if (o.sel != null && cells[o.sel]) {
    const p = cells[o.sel], [cx, cy] = cen(p), k = 1.35, q = p.map(v => [cx + (v[0] - cx) * k, cy + (v[1] - cy) * k]);
    s += `<path d="${pth(q)}" fill="${colOf(d, o.sel, o)}" stroke="${o.selInk || '#222'}" stroke-width="1.5" stroke-linejoin="round"/>`;
  }
  return svg(o, s);
};
