// Deterministic fake data: the year 2026, filled up to today, 8 December.
const ML = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
const MS = []; { let s = 0; for (const l of ML) { MS.push(s); s += l; } }
const MN = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
const M3 = MN.map(m => m.slice(0, 3));
const MI = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
const WD = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const TODAY = globalThis.NAH_TODAY || 341;            // 8 December, zero based
const J1 = 3;                 // 1 January 2026 is a Thursday (Monday = 0)
const monthOf = d => { let m = 11; while (MS[m] > d) m--; return m; };
const domOf = d => d - MS[monthOf(d)] + 1;
const wdOf = d => (d + J1) % 7;
const wkOf = d => Math.floor((d + J1) / 7);   // 0..52
const dateStr = d => domOf(d) + ' ' + M3[monthOf(d)];

function rng(seed) {
  let s = seed >>> 0;
  return () => { s |= 0; s = s + 0x6D2B79F5 | 0; let t = Math.imul(s ^ s >>> 15, 1 | s); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; };
}

function gen(o, today = TODAY) {
  const r = rng(o.seed), d = new Array(365).fill(0), sch = i => !o.days || o.days.includes(wdOf(i));
  let on = 1;
  for (let i = o.start || 0; i <= today; i++) {
    if (!sch(i)) continue;
    let a = o.a, b = o.b;
    for (const [g0, g1] of (o.gaps || [])) if (i >= g0 && i <= g1) { a = .12; b = .06; }
    on = r() < (on ? a : b) ? 1 : 0; d[i] = on;
  }
  if (o.tail != null && today === TODAY) {
    // force the current streak: `tail` scheduled days in a row, ending today or yesterday
    let i = TODAY, n = o.tail;
    if (!o.today) { d[TODAY] = 0; i--; }
    while (n > 0 && i >= 0) { if (sch(i)) { d[i] = 1; n--; } i--; }
    while (i >= 0 && !sch(i)) i--;
    if (i >= 0) d[i] = 0;
  }
  return d;
}

function genMood(seed) {   // call after H is filled: mood leans on a few habits
  const r = rng(seed), d = new Array(365).fill(0); let v = 3.6;
  for (let i = 0; i <= TODAY; i++) {
    const wd = wdOf(i);
    let target = 3.05 + (wd >= 4 ? .5 : 0) + .5 * Math.sin((i - 100) / 365 * Math.PI * 2);
    if (i > 40 && i < 52) target = 1.5;         // a grey fortnight in February
    if (i > 196 && i < 214) target = 4.6;       // summer holiday
    if (i > 300 && i < 309) target = 1.9;
    target += (H.walk.d[i] ? .3 : -.9) + (H.sleep.d[i] ? .45 : -.55) + (H.yoga.d[i] ? .5 : 0) + (H.read.d[i] ? .1 : -.25);
    v += (target - v) * .35 + (r() - .5) * 2.1;
    v = Math.max(1, Math.min(5, v));
    d[i] = r() < .035 ? 0 : Math.round(v);
  }
  d[TODAY] = 4; d[TODAY - 1] = 4; d[TODAY - 2] = 3;
  return d;
}

function stats(h, today = TODAY) {
  const d = h.d, sch = i => !h.days || h.days.includes(wdOf(i));
  let total = 0, poss = 0, best = 0, run = 0, bestEnd = 0;
  const months = new Array(12).fill(0), mposs = new Array(12).fill(0), weeks = new Array(53).fill(0), wdays = new Array(7).fill(0), wposs = new Array(7).fill(0);
  const runs = []; let rs = -1;
  for (let i = h.start || 0; i <= today; i++) {
    if (!sch(i)) continue;
    const m = monthOf(i); poss++; mposs[m]++; wposs[wdOf(i)]++;
    if (d[i]) {
      total++; months[m]++; weeks[wkOf(i)]++; wdays[wdOf(i)]++;
      if (run === 0) rs = i; run++;
      if (run > best) { best = run; bestEnd = i; }
    } else if (i < today) { if (run) runs.push([rs, i - 1, run]); run = 0; }
  }
  if (run) runs.push([rs, today, run]);
  const mrate = months.map((c, m) => mposs[m] ? c / mposs[m] : 0);
  let bm = 0; const cm = monthOf(today); mrate.forEach((v, m) => { if (m >= cm && today < 364) return; if (v > mrate[bm] || (v === mrate[bm] && months[m] > months[bm])) bm = m; });
  return { total, poss, rate: Math.round(total / poss * 100), cur: run, best, bestEnd, months, mposs, mrate, weeks, wdays, wposs, runs, bestMonth: bm, per: h.days ? h.days.length : 7 };
}

const HOL = [[199, 211]];   // late July holiday, everything slips a little
const H = {
  walk: { name: 'Morning walk', desc: '20 minutes before work', icon: 'sun', seed: 11, a: .92, b: .6, tail: 23, today: 1, gaps: [[44, 49]] },
  read: { name: 'Read', desc: '10 pages', icon: 'book', seed: 23, a: .88, b: .5, tail: 9, today: 1 },
  yoga: { name: 'Yoga', desc: '3 times a week', icon: 'lotus', seed: 37, a: .86, b: .55, start: 33, days: [1, 3, 5], tail: 6, today: 0, gaps: HOL },
  water: { name: 'Drink water', desc: '2 litres', icon: 'drop', seed: 41, a: .94, b: .65, tail: 41, today: 1 },
  journal: { name: 'Journal', desc: 'Three lines at night', icon: 'pen', seed: 53, a: .82, b: .34, start: 74, tail: 4, today: 0, gaps: HOL },
  sugar: { name: 'No sugar', desc: 'Weekdays only', icon: 'apple', seed: 67, a: .84, b: .5, start: 120, days: [0, 1, 2, 3, 4], tail: 12, today: 0 },
  meditate: { name: 'Meditate', desc: '10 minutes', icon: 'leaf', seed: 71, a: .9, b: .42, start: 12, tail: 15, today: 1, gaps: [[150, 162]] },
  sleep: { name: 'In bed by 11', desc: 'Lights out, phone away', icon: 'moon', seed: 83, a: .78, b: .45, tail: 3, today: 0, gaps: HOL },
  stretch: { name: 'Stretch', desc: '5 minutes', icon: 'spark', seed: 97, a: .9, b: .5, start: 181, tail: 18, today: 1 },
  friend: { name: 'Call a friend', desc: 'Once a week', icon: 'heart', seed: 101, a: .85, b: .7, days: [6], tail: 5, today: 0 },
};
for (const k in H) { const h = H[k]; h.key = k; h.d = gen(h); h.st = stats(h); h.done = !!h.d[TODAY]; }
const MOOD = { key: 'mood', name: 'Mood', desc: 'How was today?', icon: 'smile', d: genMood(5) };
MOOD.st = stats({ d: MOOD.d });
MOOD.avg = (() => { let s = 0, n = 0; MOOD.d.forEach(v => { if (v) { s += v; n++; } }); return s / n; })();
MOOD.mavg = ML.map((l, m) => { let s = 0, n = 0; for (let i = MS[m]; i < MS[m] + l; i++) if (MOOD.d[i]) { s += MOOD.d[i]; n++; } return n ? s / n : 0; });
MOOD.dist = [1, 2, 3, 4, 5].map(l => MOOD.d.filter(v => v === l).length);
const MOODW = ['', 'Awful', 'Low', 'Okay', 'Good', 'Great'];

// earlier years for the archive view
function pastYear(h, seed, a, b) { const o = Object.assign({}, h, { seed, a, b, tail: null, start: 0, gaps: [] }); const d = gen(o, 364); return { d, st: stats({ d, days: h.days }, 364) }; }

// all habits combined: share of the given habits done per day, month, week
function combine(list) {
  const day = new Array(365).fill(0), months = new Array(12).fill(0), mposs = new Array(12).fill(0);
  for (let i = 0; i <= TODAY; i++) {
    let c = 0, p = 0; for (const h of list) { if (i < (h.start || 0)) continue; if (h.days && !h.days.includes(wdOf(i))) continue; p++; c += h.d[i]; }
    day[i] = p ? c / p : 0; months[monthOf(i)] += c; mposs[monthOf(i)] += p;
  }
  return { day, mrate: months.map((c, m) => mposs[m] ? c / mposs[m] : 0), total: months.reduce((a, b) => a + b, 0) };
}
function mix(a, b, t) {
  const p = h => [1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16)), A = p(a), B = p(b);
  return '#' + A.map((v, i) => Math.round(v + (B[i] - v) * t).toString(16).padStart(2, '0')).join('');
}
