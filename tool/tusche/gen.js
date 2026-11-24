/* Pixi "Tusche" cats -> one Rive file per cat animation (assets/cats/<id>.riv).
 *
 * Black brush-silhouette cat, side view. Every scene is a hand-placed drawing (point lists
 * smoothed into curves) with one looping animation. Two things give the hand-drawn feel:
 *   boil: every shape exists in three slightly different tracings that alternate
 *   step: poses are held for a few frames instead of gliding
 *
 * TuscheCats.list, TuscheCats.rive(id) -> Uint8Array, TuscheCats.frame(id, f) -> draw list
 */
(function (root) {
  'use strict';
  const FPS = 30, W = 400, H = 400, D = Math.PI / 180;
  const PAPER = '#FAF9F6', K = '#17171B', PINK = '#F0889B', BLUE = '#7DB7E8';
  const EASE = { io: [0.42, 0, 0.58, 1], out: [0.22, 0.61, 0.36, 1], in: [0.6, 0, 0.9, 0.4], back: [0.3, 1.6, 0.5, 1], soft: [0.3, 0, 0.2, 1] };

  /* ================================================================ drawing helpers */
  function blob(pts, closed) {
    closed = closed !== false;
    const n = pts.length, out = [];
    for (let i = 0; i < n; i++) {
      const p = pts[i], hasPrev = closed || i > 0, hasNext = closed || i < n - 1;
      if (p[2] || !hasPrev || !hasNext) { out.push([p[0], p[1]]); continue; }
      const a = pts[(i - 1 + n) % n], b = pts[(i + 1) % n];
      const dx = b[0] - a[0], dy = b[1] - a[1], len = Math.hypot(dx, dy) || 1;
      const li = Math.hypot(p[0] - a[0], p[1] - a[1]) * 0.34, lo = Math.hypot(b[0] - p[0], b[1] - p[1]) * 0.34;
      out.push([p[0], p[1], -dx / len * li, -dy / len * li, dx / len * lo, dy / len * lo]);
    }
    return out;
  }
  const poly = pts => pts.map(p => [p[0], p[1]]);
  function oval(cx, cy, w, h) {
    const kx = w / 2 * 0.5523, ky = h / 2 * 0.5523;
    return [[cx, cy - h / 2, -kx, 0, kx, 0], [cx + w / 2, cy, 0, -ky, 0, ky], [cx, cy + h / 2, kx, 0, -kx, 0], [cx - w / 2, cy, 0, ky, 0, -ky]];
  }
  const G = (id, p, kids, extra) => Object.assign({ id, kind: 'g', p: p || [0, 0], r: 0, s: [1, 1], o: 1, kids: kids || [] }, extra || {});
  const S = (id, verts, closed, paint, extra) => Object.assign({ id, kind: 'shape', p: [0, 0], r: 0, s: [1, 1], o: 1, verts, closed, paint, kids: [] }, extra || {});
  const fill = (c, a) => ({ fill: c, alpha: a });
  const line = (c, w) => ({ stroke: c, width: w });
  const both = (f, c, w) => ({ fill: f, stroke: c, width: w });
  const B = (id, pts, paint, extra) => S(id, blob(pts), true, paint || fill(K), extra);          // closed blob
  const L = (id, pts, paint, extra) => S(id, blob(pts, false), false, paint || line(PAPER, 1.7), extra);   // open line
  function rng(seed) { let t = seed >>> 0; return () => { t += 0x6D2B79F5; let x = Math.imul(t ^ (t >>> 15), 1 | t); x ^= x + Math.imul(x ^ (x >>> 7), 61 | x); return ((x ^ (x >>> 14)) >>> 0) / 4294967296; }; }

  /* ================================================================ the kit */
  const shadow = (x, w) => S('shadow', oval(0, 0, w || 190, 14), true, fill('#000000', 0.07), { p: [x, 337], boil: 0 });

  // profile head; x = id prefix. opts: p (neck pivot), r, eyes: 'open' | 'shut' | 'happy', kids, back (kids drawn behind the head)
  function head(x, opts) {
    opts = opts || {};
    const m = opts.eyes || 'open';
    return G(x + 'head', opts.p || [26, -146], [].concat(opts.back || [], [
      B(x + 'headS', [[-27, -7], [-35, -36], [-30, -79, 1], [-12, -57], [7, -81, 1], [17, -52], [31, -44], [49, -27], [47, -14], [31, -2], [8, 7], [-15, 5]]),
      L(x + 'earLine', [[-22, -52], [-25, -68]]),
      S(x + 'eye', oval(0, 0, 11, 12), true, fill(PAPER), { p: [23, -31], boil: 0.4, o: m === 'open' ? 1 : 0 }),
      S(x + 'pupil', oval(0, 0, 4, 8), true, fill(K), { p: [24, -31], boil: 0, o: m === 'open' ? 1 : 0 }),
      B(x + 'lid', [[15, -41], [31, -37], [31, -31], [15, -34]], fill(K), { o: 0 }),
      L(x + 'eyeShut', [[17, -31], [23, -27], [29, -31]], line(PAPER, 2), { o: m === 'shut' ? 1 : 0 }),
      L(x + 'eyeHappy', [[17, -28], [23, -34], [29, -28]], line(PAPER, 2.2), { o: m === 'happy' ? 1 : 0 }),
      S(x + 'mouthOpen', poly([[50, -14], [38, -13], [46, -6]]), true, fill(PAPER), { o: 0, boil: 0.5 }),
      B(x + 'tongue', [[44, -13], [53, -9], [52, 0], [44, -2]], fill(PINK), { o: 0 }),
      B(x + 'tear', [[0, -7, 1], [4, 2], [0, 6], [-4, 2]], fill(BLUE), { p: [26, -20], s: [0, 0] }),
      L(x + 'wa', [[40, -17], [68, -26]], line(K, 1.6)),
      L(x + 'wb', [[41, -13], [71, -13]], line(K, 1.6)),
      L(x + 'wc', [[39, -9], [66, -1]], line(K, 1.6)),
    ], opts.kids || []), { r: opts.r || 0 });
  }
  // tail lying on the ground with a curled tip; p = base
  function tail(x, p, opts) {
    opts = opts || {};
    return G(x + 'tailA', p || [-50, -14], [
      B(x + 'tailAS', [[6, -9], [-28, -13], [-58, -8], [-66, 4], [-57, 11], [-28, 8], [6, 9]]),
      G(x + 'tailB', [-58, 2], [
        B(x + 'tailBS', [[6, 9], [-10, 7], [-27, -7], [-34, -29], [-28, -50], [-17, -55], [-11, -47], [-17, -31], [-13, -14], [-2, -8], [8, -9]]),
      ], { r: opts.tip || 0 }),
    ], { r: opts.r || 0 });
  }
  // sitting body + near front leg (two joints). opts.inPaw: kids that stick to the paw, opts.legU / legD: rest angles
  function sitBody(x) {
    return G(x + 'body', [0, 0], [
      B(x + 'bodyS', [[12, -150], [-17, -129], [-43, -92], [-61, -49], [-62, -16], [-45, 0], [0, 2], [41, 0], [47, -20], [39, -60], [45, -100], [47, -134], [31, -153]]),
      L(x + 'haunch', [[-30, -60], [-6, -66], [13, -45], [12, -15], [1, -1]], line(PAPER, 1.8)),
      B(x + 'farPaw', [[30, -8], [52, -9], [58, -2], [52, 3], [30, 3]]),
    ]);
  }
  function sitLeg(x, opts) {
    opts = opts || {};
    return G(x + 'legU', [33, -106], [
      B(x + 'legUS', [[-11, -4], [9, -6], [13, 24], [11, 56], [-8, 56], [-11, 26]]),
      L(x + 'legLine', [[-11, 2], [-11, 28], [-8, 54]], line(PAPER, 1.6)),
      G(x + 'legD', [1, 52], [].concat(opts.behindPaw || [], [
        B(x + 'legDS', [[-9, -4], [10, -4], [10, 34], [23, 44], [22, 53], [-7, 53], [-9, 30]]),
        L(x + 'legLine2', [[-9, 0], [-8, 30], [-7, 50]], line(PAPER, 1.6)),
      ], opts.inPaw || []), { r: opts.legD || 0 }),
    ], { r: opts.legU || 0 });
  }
  function sitCat(x, pos, opts) {
    opts = opts || {};
    return G(x + 'cat', pos, [].concat([tail(x, null, opts.tail), sitBody(x)], opts.chest || [], [sitLeg(x, opts), head(x, opts.head)]), opts.root);
  }
  // lying like a sphinx, head up
  function lieCat(x, pos, opts) {
    opts = opts || {};
    return G(x + 'cat', pos, [].concat([
      tail(x, [-70, -14], opts.tail),
      G(x + 'body', [0, 0], [
        B(x + 'bodyS', [[44, -84], [10, -89], [-30, -81], [-62, -58], [-78, -28], [-74, -6], [-50, 2], [40, 2], [66, -4], [70, -34], [62, -66]]),
        L(x + 'haunch', [[-54, -50], [-31, -55], [-15, -36], [-17, -11], [-30, 0]], line(PAPER, 1.8)),
      ]),
      G(x + 'paw', [42, -14], [
        B(x + 'pawS', [[-2, -8], [28, -8], [58, 0], [70, 8], [66, 16], [18, 16], [-2, 14]]),
        L(x + 'pawLine', [[2, -8], [28, -8], [56, 0]], line(PAPER, 1.6)),
      ]),
      head(x, Object.assign({ p: [50, -80] }, opts.head)),
    ], opts.front || []), opts.root);
  }
  // curled up asleep, chin on the ground
  function sleepCat(x, pos, opts) {
    opts = opts || {};
    return G(x + 'cat', pos, [].concat([
      G(x + 'body', [0, 0], [
        B(x + 'bodyS', [[58, -40], [30, -70], [-10, -80], [-50, -68], [-76, -36], [-76, -8], [-50, 2], [60, 2], [78, -8], [74, -28]]),
        L(x + 'haunch', [[-56, -44], [-34, -52], [-14, -38], [-12, -18]], line(PAPER, 1.8)),
      ]),
    ], opts.over || [], [
      head(x, Object.assign({ p: [52, -22], r: 38, eyes: 'shut' }, opts.head)),
      B(x + 'chinPaw', [[70, -8], [96, -9], [114, -3], [112, 4], [72, 4]]),
      G(x + 'tailW', [-70, -4], [
        B(x + 'tailWS', [[0, -8], [30, -10], [70, -6], [104, -2], [114, 6], [104, 12], [60, 11], [10, 10], [-6, 4]]),
        L(x + 'tailWL', [[8, -9], [40, -9], [74, -6], [104, -2]], line(PAPER, 1.6)),
      ]),
    ], opts.front || []), opts.root);
  }
  // small extras
  const heartPts = [[0, -4, 1], [5, -11], [13, -8], [12, 2], [0, 13, 1], [-12, 2], [-13, -8], [-5, -11]];
  const heart = (id, p, k) => G(id, p, [B(id + 'S', heartPts.map(v => [v[0] * (k || 1), v[1] * (k || 1), v[2]]), fill(PINK))], { s: [0, 0] });
  const zed = (id, p, k) => G(id, p, [S(id + 'S', poly([[-6, -6], [6, -6], [-6, 6], [6, 6]].map(v => [v[0] * k, v[1] * k])), false, line(K, 3.2))], { s: [0, 0] });
  const drop = (id, p, color) => G(id, p, [B(id + 'S', [[0, -8, 1], [5, 2], [0, 7], [-5, 2]], fill(color || BLUE))], { s: [0, 0] });
  const spark = (id, p, k) => G(id, p, [S(id + 'S', poly([[0, -9], [2.5, -2.5], [9, 0], [2.5, 2.5], [0, 9], [-2.5, 2.5], [-9, 0], [-2.5, -2.5]].map(v => [v[0] * (k || 1), v[1] * (k || 1)])), true, fill(K))], { s: [0, 0] });
  const quest = (id, p) => G(id, p, [
    L(id + 'H', [[-7, -7], [0, -14], [7, -7], [0, 1], [0, 6]], line(K, 4.5)),
    S(id + 'D', oval(0, 14, 6, 6), true, fill(K), { boil: 0.4 }),
  ], { s: [0, 0] });

  /* ================================================================ clip helpers */
  function Clip(len) { this.len = len; this.tr = {}; }
  Clip.prototype.k = function (ch, f, v, e) { (this.tr[ch] = this.tr[ch] || []).push([f, v, e || 'io']); return this; };
  Clip.prototype.seq = function (ch, list) { list.forEach(a => this.k(ch, a[0], a[1], a[2])); return this; };
  Clip.prototype.blink = function (x, f) {
    [x + 'eye', x + 'pupil'].forEach(id => this.seq(id + '.s', [[f, [1, 1]], [f + 3, [1, 0.08], 'hold'], [f + 6, [1, 0.08], 'hold'], [f + 9, [1, 1], 'hold']]));
    return this;
  };
  // show a node only between two frames (base 1: hide it only between them)
  Clip.prototype.show = function (id, f0, f1, base) {
    base = base || 0;
    return this.seq(id + '.o', [[Math.max(0, f0 - 1), base], [f0, 1 - base, 'hold'], [f1, 1 - base, 'hold'], [f1 + 1, base, 'hold']]);
  };
  // swap the open eye for another eye drawing between two frames
  Clip.prototype.eyes = function (x, kind, f0, f1) {
    this.show(x + 'eye', f0, f1, 1); this.show(x + 'pupil', f0, f1, 1);
    return this.show(x + kind, f0, f1);
  };
  // something small pops up, drifts and fades
  Clip.prototype.pop = function (id, f0, f1, from, to) {
    this.seq(id + '.s', [[f0, [0, 0]], [f0 + 6, [1.2, 1.2], 'back'], [f0 + 12, [1, 1]], [f1, [1, 1], 'hold'], [f1 + 1, [0, 0], 'hold']]);
    this.seq(id + '.p', [[f0, from], [f1, to, 'out'], [f1 + 1, from, 'hold']]);
    return this.seq(id + '.o', [[f0, 1], [f1 - 9, 1, 'hold'], [f1, 0], [f1 + 2, 1, 'hold']]);
  };
  Clip.prototype.wag = function (ch, f0, f1, every, a, b) {
    const list = [[f0, 0]]; let up = true;
    for (let f = f0 + every; f < f1; f += every) { list.push([f, up ? a : b]); up = !up; }
    list.push([f1, 0]);
    return this.seq(ch, list);
  };

  /* ================================================================ the 21 scenes */
  const SCENES = [];
  const scene = def => SCENES.push(Object.assign({ step: 3, boil: 1.6 }, def));

  /* 1 stretch (default cat): sits, big play-bow stretch with a yawn, sits again */
  scene({
    id: 'stretch', len: 192,
    scene() {
      return [
        shadow(196),
        sitCat('', [206, 334]),
        G('bow', [196, 334], [
          B('bowTail', [[-66, -112], [-85, -140], [-81, -172], [-63, -187], [-50, -178], [-58, -166], [-66, -148], [-52, -118]], fill(K), { p: [0, 0] }),
          B('bowLegF', [[-56, -98], [-28, -104], [-18, -70], [-28, -40], [-20, -6], [-6, 0], [-34, 0], [-40, -34], [-58, -62]]),
          B('bowLeg', [[-74, -100], [-44, -104], [-34, -70], [-44, -40], [-36, -6], [-22, 0], [-50, 0], [-56, -34], [-74, -62]]),
          B('bowBody', [[-70, -112], [-40, -131], [0, -113], [40, -79], [64, -49], [70, -28], [50, -18], [10, -40], [-30, -62], [-62, -70]]),
          L('bowLine', [[-58, -72], [-40, -92], [-46, -116]], line(PAPER, 1.8)),
          B('bowArm', [[40, -34], [70, -30], [110, -14], [128, -8], [126, 2], [80, 2], [44, -8]]),
          L('bowArmLine', [[46, -32], [72, -28], [108, -13]], line(PAPER, 1.6)),
          head('b', { p: [62, -40], r: 12, eyes: 'happy' }),
        ], { o: 0 }),
      ];
    },
    clip(c) {
      c.wag('tailB.r', 0, 42, 6, 16, -4); c.blink('', 18);
      c.seq('cat.s', [[42, [1, 1]], [51, [1.05, 0.93]], [54, [1.05, 0.93], 'hold'], [141, [0.94, 1.07], 'hold'], [150, [1, 1]]]);
      c.show('cat', 54, 138, 1); c.show('bow', 54, 138);
      c.seq('bow.s', [[54, [0.93, 1.07]], [60, [1.04, 0.97]], [69, [1, 1]], [84, [1.03, 0.99]], [108, [1.05, 0.97]], [126, [1, 1]], [132, [1.04, 0.93]], [138, [1.04, 0.93], 'hold'], [192, [1, 1], 'hold']]);
      c.seq('bowTail.r', [[54, 0], [66, 8], [78, -6], [90, 8], [102, -6], [114, 8], [126, 0]]);
      c.show('bmouthOpen', 84, 114);
      c.seq('bhead.r', [[54, 12], [84, 12, 'hold'], [96, 2], [111, 2, 'hold'], [123, 12]]);
      c.seq('head.r', [[150, 0], [162, -9], [177, -9, 'hold'], [189, 0]]);
      c.wag('tailB.r', 150, 192, 6, 14, -4); c.blink('', 168);
    },
  });

  /* 2 neutral: lies like a sphinx, looks around */
  scene({
    id: 'neutral', len: 168,
    scene() { return [shadow(204, 230), lieCat('', [210, 334])]; },
    clip(c) {
      c.seq('body.s', [[0, [1, 1]], [42, [1.01, 1.025]], [84, [1, 1]], [126, [1.01, 1.025]], [168, [1, 1]]]);
      c.seq('head.r', [[18, 0], [30, -10], [66, -10, 'hold'], [81, 7], [114, 7, 'hold'], [129, 0]]);
      c.seq('pupil.p', [[18, [24, -31]], [27, [25, -33]], [66, [25, -33], 'hold'], [78, [25, -29]], [114, [25, -29], 'hold'], [126, [24, -31]]]);
      c.blink('', 48); c.blink('', 138);
      c.wag('tailB.r', 84, 126, 6, 18, -5);
    },
  });

  /* 3 wave */
  scene({
    id: 'wave', len: 144,
    scene() { return [shadow(196), sitCat('', [206, 334])]; },
    clip(c) {
      c.seq('legU.r', [[6, 0], [21, -58, 'back'], [108, -58, 'hold'], [126, 0, 'soft']]);
      c.seq('legD.r', [[6, 0], [21, -30], [33, -78], [45, -30], [57, -78], [69, -30], [81, -78], [93, -30], [108, -50], [126, 0]]);
      c.seq('head.r', [[6, 0], [21, -7], [108, -7, 'hold'], [126, 0]]);
      c.eyes('', 'eyeHappy', 21, 111); c.show('mouthOpen', 24, 105);
      c.wag('tailB.r', 21, 111, 9, 14, -4);
    },
  });

  /* 4 curious: lies down and pats a little pixel that keeps hopping away */
  scene({
    id: 'curious', len: 180,
    scene() {
      return [shadow(196, 230), lieCat('', [186, 334]),
        S('pixel', poly([[-9, -9], [9, -9], [9, 9], [-9, 9]]), true, fill(K), { p: [322, 322], r: 8 }),
        quest('quest', [278, 196])];
    },
    clip(c) {
      c.seq('head.r', [[0, 0], [15, 16], [150, 16, 'hold'], [168, 0]]);
      c.seq('head.p', [[0, [50, -80]], [15, [56, -76]], [150, [56, -76], 'hold'], [168, [50, -80]]]);
      c.seq('pupil.p', [[0, [24, -31]], [12, [25, -28]], [150, [25, -28], 'hold'], [165, [24, -31]]]);
      [36, 84, 126].forEach(f => c.seq('paw.r', [[f - 12, 0], [f - 3, -22, 'out'], [f, 8, 'in'], [f + 9, 0]]));
      c.seq('paw.p', [[24, [42, -14]], [33, [50, -16]], [135, [50, -16], 'hold'], [147, [42, -14]]]);
      c.seq('pixel.p', [[36, [322, 322]], [45, [336, 292], 'out'], [54, [350, 322], 'in'], [84, [350, 322], 'hold'], [93, [338, 286], 'out'], [102, [326, 322], 'in'],
        [126, [326, 322], 'hold'], [135, [330, 300], 'out'], [144, [322, 322], 'in']]);
      c.seq('pixel.r', [[36, 8], [54, 98], [84, 98, 'hold'], [102, 8], [126, 8, 'hold'], [144, 98], [145, 8, 'hold']]);
      c.seq('quest.s', [[54, [0, 0]], [63, [1, 1], 'back'], [96, [1, 1], 'hold'], [102, [0, 0]]]);
      c.wag('tailB.r', 48, 150, 9, 18, -6); c.blink('', 111);
    },
  });

  /* 5 sad: head hangs, tears */
  scene({
    id: 'sad', len: 168,
    scene() { return [shadow(196), sitCat('', [206, 334])]; },
    clip(c) {
      c.seq('head.r', [[6, 0], [30, 22], [138, 22, 'hold'], [159, 0]]);
      c.seq('head.p', [[6, [26, -146]], [30, [29, -142]], [138, [29, -142], 'hold'], [159, [26, -146]]]);
      c.show('lid', 21, 147);
      c.seq('pupil.p', [[6, [24, -31]], [24, [24, -28]], [144, [24, -28], 'hold'], [159, [24, -31]]]);
      c.seq('tailB.r', [[6, 0], [30, -34], [138, -34, 'hold'], [159, 0]]);
      c.seq('body.s', [[36, [1, 1]], [48, [1.02, 0.98]], [63, [1, 1]], [96, [1, 1], 'hold'], [108, [1.02, 0.98]], [123, [1, 1]]]);
      [48, 96].forEach(f => {
        c.seq('tear.s', [[f, [0, 0]], [f + 9, [1, 1], 'back'], [f + 33, [1, 1], 'hold'], [f + 34, [0, 0], 'hold']]);
        c.seq('tear.p', [[f, [26, -20]], [f + 12, [27, -16]], [f + 33, [34, 44], 'in'], [f + 34, [26, -20], 'hold']]);
      });
    },
  });

  /* 6 happy: two hops, hearts */
  scene({
    id: 'happy', len: 144,
    scene() { return [shadow(196), sitCat('', [206, 334]), heart('h1', [306, 132]), heart('h2', [118, 170], 0.8), heart('h3', [322, 96], 0.7)]; },
    clip(c) {
      [12, 54].forEach(f => {
        c.seq('cat.p', [[f, [206, 334]], [f + 6, [206, 338]], [f + 15, [206, 300], 'out'], [f + 24, [206, 334], 'in']]);
        c.seq('cat.s', [[f, [1, 1]], [f + 6, [1.06, 0.92]], [f + 15, [0.95, 1.07], 'out'], [f + 24, [1, 1], 'in'], [f + 27, [1.05, 0.94]], [f + 33, [1, 1]]]);
        c.seq('shadow.s', [[f + 6, [1, 1]], [f + 15, [0.78, 0.78], 'out'], [f + 24, [1, 1], 'in']]);
      });
      c.eyes('', 'eyeHappy', 12, 120); c.show('mouthOpen', 18, 111);
      c.wag('tailB.r', 6, 126, 6, 22, -8);
      c.seq('head.r', [[12, 0], [24, -10], [108, -10, 'hold'], [126, 0]]);
      c.pop('h1', 27, 66, [306, 132], [316, 90]).pop('h2', 51, 90, [118, 170], [106, 126]).pop('h3', 75, 114, [322, 96], [330, 58]);
    },
  });

  /* 7 gym: curls a dumbbell */
  scene({
    id: 'gym', len: 156,
    scene() {
      const bell = [
        L('bar', [[-18, 47], [40, 47]], line(K, 5)),
        S('wA', poly([[-25, 33], [-13, 33], [-13, 61], [-25, 61]]), true, both(K, PAPER, 1.5)),
        S('wB', poly([[35, 33], [47, 33], [47, 61], [35, 61]]), true, both(K, PAPER, 1.5)),
      ];
      return [shadow(196), sitCat('', [200, 334], { behindPaw: bell }), drop('d1', [292, 168]), drop('d2', [300, 190])];
    },
    clip(c) {
      c.seq('legU.r', [[6, 0], [21, -46, 'soft'], [132, -46, 'hold'], [150, 0, 'soft']]);
      const reps = [[21, -34]]; [30, 54, 78, 102].forEach(f => { reps.push([f + 9, -112, 'soft'], [f + 24, -34, 'soft']); });
      c.seq('legD.r', [[6, 0]].concat(reps, [[132, -34, 'hold'], [150, 0, 'soft']]));
      c.seq('head.r', [[6, 0], [21, 6], [132, 6, 'hold'], [150, 0]]);
      c.seq('body.s', [[39, [1, 1]], [45, [1.015, 0.985]], [54, [1, 1]], [63, [1.015, 0.985]], [78, [1, 1]], [87, [1.015, 0.985]], [102, [1, 1]], [111, [1.015, 0.985]], [126, [1, 1]]]);
      c.pop('d1', 84, 108, [292, 168], [304, 196]).pop('d2', 108, 132, [300, 190], [310, 216]);
      c.wag('tailB.r', 30, 126, 12, 12, -4);
    },
  });

  /* 8 bell: the alarm clock rings, the cat pats it quiet */
  scene({
    id: 'bell', len: 180,
    scene() {
      const ring = (id, pts) => L(id, pts, line(K, 2.4), { o: 0 });
      return [shadow(210, 230), sitCat('', [176, 334]),
        G('clock', [296, 334], [
          L('footA', [[-16, -8], [-24, 0]], line(K, 4)), L('footB', [[16, -8], [24, 0]], line(K, 4)),
          B('bellA', [[-30, -60], [-22, -74], [-8, -72], [-12, -60]]), B('bellB', [[30, -60], [22, -74], [8, -72], [12, -60]]),
          L('hammer', [[0, -66], [0, -78]], line(K, 3.4)),
          S('face', oval(0, -36, 58, 58), true, both(PAPER, K, 4)),
          L('handA', [[0, -36], [0, -54]], line(K, 3)), L('handB', [[0, -36], [12, -30]], line(K, 3)),
        ]),
        ring('r1', [[252, 250], [240, 240]]), ring('r2', [[342, 250], [354, 240]]), ring('r3', [[296, 238], [296, 224]]),
        ring('r4', [[256, 270], [242, 270]]), ring('r5', [[338, 270], [352, 270]])];
    },
    clip(c) {
      const sh = [[12, 0]]; for (let f = 15; f < 84; f += 3) sh.push([f, (f / 3) % 2 ? 6 : -6, 'hold']); sh.push([84, 0, 'hold']);
      c.seq('clock.r', sh);
      for (let f = 15; f < 84; f += 12) { c.show('r1', f, f + 5); c.show('r2', f, f + 5); c.show('r3', f, f + 5); c.show('r4', f + 6, f + 11); c.show('r5', f + 6, f + 11); }
      c.seq('cat.s', [[12, [1, 1]], [15, [0.96, 1.05]], [24, [1, 1]]]);
      c.seq('eye.s', [[12, [1, 1]], [15, [1.35, 1.35], 'hold'], [60, [1.35, 1.35], 'hold'], [63, [1, 1], 'hold']]);
      c.seq('head.r', [[12, 0], [18, -8], [48, -8, 'hold'], [60, 6], [108, 6, 'hold'], [126, 0]]);
      c.seq('legU.r', [[51, 0], [69, -74, 'soft'], [78, -74, 'hold'], [84, -58, 'in'], [96, -58, 'hold'], [117, 0, 'soft']]);
      c.seq('legD.r', [[51, 0], [69, -24], [78, -24, 'hold'], [84, 4, 'in'], [96, 4, 'hold'], [117, 0]]);
      c.seq('clock.s', [[84, [1, 1]], [87, [1.06, 0.9], 'hold'], [93, [1, 1]]]);
      c.eyes('', 'eyeHappy', 99, 156);
      c.wag('tailB.r', 99, 165, 9, 16, -4);
    },
  });

  /* 9 sleep */
  scene({
    id: 'sleep', len: 168,
    scene() { return [shadow(200, 220), sleepCat('', [196, 334]), zed('z1', [300, 236], 0.8), zed('z2', [318, 206], 1.05), zed('z3', [338, 172], 1.35)]; },
    clip(c) {
      c.seq('body.s', [[0, [1, 1]], [42, [1.02, 1.05]], [84, [1, 1]], [126, [1.02, 1.05]], [168, [1, 1]]]);
      [['z1', 12], ['z2', 30], ['z3', 48], ['z1', 96], ['z2', 114], ['z3', 132]].forEach(z => {
        const n = SCN.find(z[0]);
        c.pop(z[0], z[1], z[1] + 30, n, [n[0] + 10, n[1] - 16]);
      });
      c.seq('head.r', [[60, 38], [63, 35, 'hold'], [69, 38, 'hold']]);
      c.seq('tailW.r', [[78, 0], [84, -3], [90, 0]]);
    },
  });

  /* 10 meditation: floats, eyes closed */
  scene({
    id: 'meditation', len: 192,
    scene() {
      return [shadow(196, 160),
        S('ringA', oval(0, 0, 250, 250), true, line(K, 2), { p: [200, 236], s: [0.6, 0.6], o: 0, boil: 0.8 }),
        S('ringB', oval(0, 0, 250, 250), true, line(K, 2), { p: [200, 236], s: [0.6, 0.6], o: 0, boil: 0.8 }),
        sitCat('', [206, 316], { head: { eyes: 'shut' }, legU: -12, legD: -20, tail: { tip: 18 } }),
        spark('s1', [108, 150], 0.9), spark('s2', [310, 190], 0.7), spark('s3', [296, 96], 1)];
    },
    clip(c) {
      c.seq('cat.p', [[0, [206, 316]], [48, [206, 306]], [96, [206, 316]], [144, [206, 306]], [192, [206, 316]]]);
      c.seq('shadow.s', [[0, [1, 1]], [48, [0.86, 0.86]], [96, [1, 1]], [144, [0.86, 0.86]], [192, [1, 1]]]);
      [['ringA', 0], ['ringB', 96]].forEach(r => {
        c.seq(r[0] + '.s', [[r[1], [0.6, 0.6]], [r[1] + 90, [1.25, 1.25], 'out'], [r[1] + 93, [0.6, 0.6], 'hold']]);
        c.seq(r[0] + '.o', [[r[1], 0], [r[1] + 3, 0.5, 'hold'], [r[1] + 45, 0.35, 'hold'], [r[1] + 72, 0.18, 'hold'], [r[1] + 90, 0, 'hold']]);
      });
      c.pop('s1', 24, 60, [108, 150], [104, 134]).pop('s2', 78, 114, [310, 190], [314, 174]).pop('s3', 132, 168, [296, 96], [300, 82]);
      c.seq('head.r', [[0, 0], [48, -3], [96, 0], [144, -3], [192, 0]]);
    },
  });

  /* 11 water: laps from a bowl */
  scene({
    id: 'water', len: 168,
    scene() {
      const leg = (id, dx) => B(id, [[-74 + dx, -92], [-46 + dx, -98], [-36 + dx, -70], [-46 + dx, -40], [-38 + dx, -8], [-24 + dx, 0], [-52 + dx, 0], [-58 + dx, -34], [-76 + dx, -60]]);
      const arm = (id, dx) => B(id, [[34 + dx, -70], [58 + dx, -66], [56 + dx, -30], [60 + dx, -6], [72 + dx, 0], [44 + dx, 0], [42 + dx, -30]]);
      return [shadow(196, 250),
        G('cat', [176, 334], [
          G('tailUp', [-68, -100], [B('tailUpS', [[-2, 4], [-24, -20], [-30, -52], [-20, -72], [-8, -66], [-14, -48], [-10, -24], [10, -4]])]),
          leg('legF', 18), arm('armF', 16),
          B('bodyS', [[-72, -104], [-40, -117], [0, -111], [36, -97], [60, -79], [66, -58], [48, -46], [8, -48], [-30, -52], [-62, -60], [-78, -80]]),
          leg('legN', 0), L('legNL', [[-46, -96], [-37, -70], [-46, -42]], line(PAPER, 1.7)),
          arm('armN', 0), L('armNL', [[35, -66], [42, -32], [44, -4]], line(PAPER, 1.6)),
          head('', { p: [60, -62], r: 60 }),
        ]),
        G('bowl', [296, 334], [
          S('bowlS', poly([[-34, -26], [34, -26], [26, 0], [-26, 0]]), true, both(PAPER, K, 3.4)),
          S('wtr', poly([[-29, -22], [29, -22], [27, -15], [-27, -15]]), true, fill(BLUE), { boil: 0.6 }),
        ]),
        drop('d1', [270, 300], BLUE), drop('d2', [322, 298], BLUE)];
    },
    clip(c) {
      const laps = [[0, 60]]; for (let f = 6; f <= 96; f += 12) laps.push([f, 66], [f + 6, 58]); laps.push([108, 60]);
      c.seq('head.r', laps.concat([[120, 22, 'soft'], [147, 22, 'hold'], [162, 60, 'soft']]));
      for (let f = 6; f <= 96; f += 12) c.show('tongue', f, f + 5);
      c.show('tongue', 126, 132); c.show('tongue', 138, 143);
      c.pop('d1', 30, 54, [270, 300], [262, 284]).pop('d2', 66, 90, [322, 298], [330, 282]);
      c.wag('tailUp.r', 0, 168, 12, 10, -8);
      c.blink('', 129);
    },
  });

  /* 12 reading: lies in front of an open book, turns a page */
  scene({
    id: 'reading', len: 192,
    scene() {
      const ln = (id, pts) => L(id, pts, line(K, 1.6));
      return [shadow(206, 270), lieCat('', [184, 334], { head: { r: 14 } }),
        G('book', [338, 334], [
          S('pgL', poly([[-40, -6], [-36, -46], [0, -37], [0, 0]]), true, both(PAPER, K, 3)),
          S('pgR', poly([[0, 0], [0, -37], [36, -46], [40, -6]]), true, both(PAPER, K, 3)),
          ln('t1', [[-30, -36], [-8, -30]]), ln('t2', [[-31, -27], [-8, -21]]), ln('t3', [[-32, -18], [-8, -12]]),
          ln('t4', [[8, -30], [30, -36]]), ln('t5', [[8, -21], [31, -27]]), ln('t6', [[8, -12], [32, -18]]),
          G('flip', [0, 0], [S('pgF', poly([[0, 0], [0, -37], [36, -46], [40, -6]]), true, both(PAPER, K, 3))], { o: 0 }),
        ])];
    },
    clip(c) {
      [[6, 60], [108, 162]].forEach(r => {
        c.seq('pupil.p', [[r[0], [24, -31]], [r[0] + 9, [22, -29]], [r[0] + 24, [26, -29]], [r[0] + 27, [22, -28], 'hold'], [r[0] + 42, [26, -28]], [r[0] + 45, [22, -29], 'hold'], [r[1], [24, -31]]]);
        c.seq('head.r', [[r[0], 14], [r[0] + 9, 17], [r[0] + 24, 12], [r[0] + 27, 18, 'hold'], [r[0] + 42, 13], [r[1], 14]]);
      });
      c.seq('paw.r', [[66, 0], [78, -30, 'soft'], [84, -30, 'hold'], [96, 0, 'soft']]);
      c.seq('paw.p', [[66, [42, -14]], [78, [66, -30]], [84, [66, -30], 'hold'], [96, [42, -14]]]);
      c.show('flip', 78, 93);
      c.seq('flip.s', [[78, [1, 1]], [84, [0.3, 1.05]], [87, [-0.3, 1.05], 'hold'], [93, [-1, 1]], [94, [1, 1], 'hold']]);
      c.blink('', 99); c.wag('tailB.r', 120, 168, 9, 14, -4);
    },
  });

  /* 13 anxiety: hides in a box, peeks out */
  scene({
    id: 'anxiety', len: 168,
    scene() {
      const eye = (id, x) => G(id, [x, -6], [S(id + 'W', oval(0, 0, 21, 23), true, fill(PAPER), { boil: 0.5 }), S(id + 'P', oval(0, 0, 7, 9), true, fill(K), { boil: 0 })]);
      return [shadow(200, 230),
        G('peek', [200, 232], [
          B('fhead', [[-49, -47, 1], [-27, -32], [0, -36], [27, -32], [50, -48, 1], [56, -6], [44, 26], [-44, 26], [-56, -6]]),
          L('fearA', [[-40, -34], [-37, -22]]), L('fearB', [[41, -35], [38, -22]]),
          eye('eL', -20), eye('eR', 20),
          L('fwA', [[-50, 10], [-78, 4]], line(K, 1.6)), L('fwB', [[50, 10], [78, 4]], line(K, 1.6)),
        ]),
        G('box', [200, 334], [
          S('flapL', poly([[-74, -98], [-108, -80], [-102, -66], [-74, -84]]), true, both(PAPER, K, 3.4)),
          S('flapR', poly([[74, -98], [108, -80], [102, -66], [74, -84]]), true, both(PAPER, K, 3.4)),
          S('front', poly([[-74, -98], [74, -98], [70, 0], [-70, 0]]), true, both(PAPER, K, 3.4)),
          L('tape', [[-2, -98], [0, -62]], line(K, 2.2)),
        ]),
        G('paws', [200, 236], [B('pawA', [[-44, -8], [-30, -11], [-18, -6], [-20, 6], [-42, 6]]), B('pawB', [[44, -8], [30, -11], [18, -6], [20, 6], [42, 6]])]),
        drop('sw', [262, 196], BLUE)];
    },
    clip(c) {
      // ducks down, comes back up slowly, eyes dart, trembles
      c.seq('peek.p', [[0, [200, 232]], [9, [200, 262], 'in'], [36, [200, 262], 'hold'], [66, [200, 228], 'soft'], [132, [200, 228], 'hold'], [150, [200, 232]]]);
      c.seq('paws.p', [[0, [200, 236]], [9, [200, 240]], [36, [200, 240], 'hold'], [60, [200, 236]]]);
      const look = [[66, [0, 0]], [72, [-5, 1], 'hold'], [84, [-5, 1], 'hold'], [87, [5, 1], 'hold'], [102, [5, 1], 'hold'], [105, [-4, 0], 'hold'], [117, [-4, 0], 'hold'], [120, [0, 0], 'hold']];
      c.seq('eLP.p', look).seq('eRP.p', look);
      const tr = []; for (let f = 72; f < 132; f += 3) tr.push([f, (f / 3) % 2 ? 1.5 : -1.5, 'hold']); tr.push([132, 0, 'hold']);
      c.seq('peek.r', [[0, 0]].concat(tr));
      c.pop('sw', 78, 108, [262, 196], [268, 220]);
      ['eL', 'eR'].forEach(e => c.seq(e + '.s', [[138, [1, 1]], [141, [1, 0.1], 'hold'], [144, [1, 0.1], 'hold'], [147, [1, 1], 'hold']]));
    },
  });

  /* 14 energy: runs flat out */
  scene({
    id: 'energy', len: 96,
    scene() {
      const sp = (id, pts) => L(id, pts, line(K, 2.6), { o: 0 });
      return [shadow(200, 230),
        G('ext', [206, 322], [
          B('eTail', [[-78, -90], [-110, -101], [-140, -96], [-142, -88], [-110, -90], [-80, -80]]),
          B('eHind', [[-60, -84], [-80, -76], [-116, -52], [-132, -50], [-130, -42], [-104, -42], [-62, -62]]),
          B('eFore', [[60, -74], [84, -80], [120, -58], [134, -52], [130, -44], [104, -52], [70, -58]]),
          B('eBody', [[70, -96], [20, -105], [-40, -101], [-76, -88], [-80, -70], [-40, -62], [30, -60], [74, -66], [84, -82]]),
          head('e', { p: [74, -88], r: 4 }),
        ]),
        G('gath', [206, 306], [
          B('gTail', [[-54, -98], [-80, -112], [-96, -136], [-88, -141], [-72, -118], [-50, -106]]),
          B('gHind', [[-44, -80], [-58, -66], [-30, -40], [4, -30], [8, -38], [-18, -50], [-26, -72]]),
          B('gFore', [[40, -74], [58, -70], [40, -40], [14, -28], [8, -34], [26, -48]]),
          B('gBody', [[50, -100], [10, -117], [-30, -113], [-56, -92], [-56, -70], [-20, -64], [30, -62], [56, -70], [62, -88]]),
          head('g', { p: [54, -92], r: 10 }),
        ], { o: 0 }),
        sp('l1', [[40, 214], [10, 214]]), sp('l2', [[58, 244], [20, 244]]), sp('l3', [[44, 272], [14, 272]]),
        G('bolt', [300, 130], [S('boltS', poly([[4, -22], [-10, 2], [0, 2], [-5, 22], [11, -4], [1, -4]]), true, fill(K))], { s: [0, 0] })];
    },
    clip(c) {
      for (let f = 0; f < 96; f += 12) { c.show('ext', f + 6, f + 11, 1); c.show('gath', f + 6, f + 11); }
      for (let f = 0; f < 96; f += 12) { c.show('l1', f + 1, f + 3); c.show('l2', f + 4, f + 7); c.show('l3', f + 8, f + 10); }
      const sh = []; for (let f = 0; f <= 96; f += 6) sh.push([f, (f / 6) % 2 ? [0.8, 0.8] : [1, 1], 'hold']);
      c.seq('shadow.s', sh);
      c.seq('bolt.s', [[12, [0, 0]], [18, [1.2, 1.2], 'back'], [24, [1, 1]], [48, [1, 1], 'hold'], [54, [0, 0]]]);
      c.seq('bolt.r', [[12, -20], [18, 8], [30, -6], [42, 4], [54, 0], [96, 0, 'hold']]);
    },
  });

  /* 15 gratitude: hugs a heart */
  scene({
    id: 'gratitude', len: 168,
    scene() {
      const big = G('hug', [50, -74], [B('hugS', heartPts.map(v => [v[0] * 2.5, v[1] * 2.5, v[2]]), fill(PINK))]);
      return [shadow(196), sitCat('', [202, 334], { chest: [big], legU: -34, legD: -58, head: { eyes: 'happy' } }),
        heart('h1', [296, 150], 0.8), heart('h2', [316, 116], 0.6), heart('h3', [282, 96], 0.7)];
    },
    clip(c) {
      [12, 96].forEach(f => c.seq('hug.s', [[f, [1, 1]], [f + 3, [1.14, 1.14], 'hold'], [f + 9, [1, 1], 'hold'], [f + 15, [1.1, 1.1], 'hold'], [f + 21, [1, 1], 'hold']]));
      c.seq('head.r', [[0, 0], [30, 8], [66, 8, 'hold'], [96, -4], [132, -4, 'hold'], [168, 0]]);
      c.seq('legD.r', [[0, -58], [30, -64], [96, -56], [168, -58]]);
      c.pop('h1', 24, 63, [296, 150], [306, 108]).pop('h2', 72, 111, [316, 116], [324, 78]).pop('h3', 114, 153, [282, 96], [276, 58]);
      c.wag('tailB.r', 0, 168, 12, 14, -4);
    },
  });

  /* 16 screen: stares at a phone */
  scene({
    id: 'screen', len: 168,
    scene() {
      const phone = [G('phone', [16, 44], [
        S('phoneS', poly([[-13, -22], [13, -22], [13, 22], [-13, 22]]), true, both(PAPER, K, 3.2)),
        L('phoneL', [[-5, 16], [5, 16]], line(K, 1.8)),
      ], { r: 100 })];
      return [shadow(196), sitCat('', [196, 334], { inPaw: phone, legU: -50, legD: -72, head: { r: 12 } }),
        heart('h1', [300, 190], 0.6), heart('h2', [300, 190], 0.6),
        L('n1', [[296, 196], [306, 186]], line(K, 2.4), { o: 0 }), L('n2', [[304, 212], [318, 210]], line(K, 2.4), { o: 0 })];
    },
    clip(c) {
      c.seq('pupil.p', [[0, [24, -31]], [12, [25, -28]], [48, [25, -28], 'hold'], [51, [23, -28], 'hold'], [84, [25, -27], 'hold'], [120, [23, -28], 'hold'], [150, [24, -31], 'hold']]);
      [30, 42, 96, 108].forEach(f => c.seq('legD.r', [[f, -72], [f + 3, -66, 'hold'], [f + 6, -72, 'hold']]));
      c.seq('head.r', [[0, 12], [48, 15], [57, 8, 'back'], [84, 8, 'hold'], [96, 14], [168, 12]]);
      c.seq('eye.s', [[54, [1, 1]], [57, [1.35, 1.35], 'hold'], [84, [1.35, 1.35], 'hold'], [87, [1, 1], 'hold']]);
      [48, 114].forEach(f => { c.show('n1', f, f + 5); c.show('n2', f, f + 5); });
      c.pop('h1', 54, 90, [300, 190], [312, 150]).pop('h2', 120, 156, [300, 190], [290, 148]);
      c.blink('', 132); c.wag('tailB.r', 60, 150, 12, 12, -4);
    },
  });

  /* 17 pain: lies low with an ice bag on the head */
  scene({
    id: 'pain', len: 168,
    scene() {
      const ice = [G('ice', [-2, -66], [
        B('iceS', [[-24, 6], [-22, -16], [-6, -26], [14, -22], [24, -6], [20, 8], [-4, 12]], both(PAPER, K, 3)),
        B('iceK', [[-4, -26], [0, -36], [8, -34], [6, -24]], both(PAPER, K, 3)),
        L('iceL', [[-10, -6], [-4, -12]], line(K, 1.6)), L('iceM', [[4, -4], [10, -10]], line(K, 1.6)),
      ])];
      const z = (id, pts) => L(id, pts, line(K, 2.6), { o: 0 });
      return [shadow(204, 230), lieCat('', [196, 334], { head: { r: 20, p: [54, -72], eyes: 'shut', kids: ice } }),
        z('p1', [[300, 196], [312, 186], [308, 200], [320, 190]]), z('p2', [[318, 226], [332, 222], [324, 234], [338, 230]]), z('p3', [[272, 168], [278, 154], [284, 168], [290, 154]])];
    },
    clip(c) {
      for (let f = 12; f < 150; f += 36) { c.show('p1', f, f + 8); c.show('p2', f + 9, f + 17); c.show('p3', f + 18, f + 26); }
      c.seq('body.s', [[0, [1, 1]], [42, [1.01, 1.03]], [84, [1, 1]], [126, [1.01, 1.03]], [168, [1, 1]]]);
      c.seq('head.r', [[0, 20], [42, 23], [84, 20], [96, 14, 'back'], [108, 20], [168, 20, 'hold']]);
      c.seq('ice.r', [[84, 0], [96, -8], [108, 3], [120, 0]]);
      c.wag('tailB.r', 42, 126, 12, 26, 0);
      c.seq('paw.r', [[114, 0], [126, -14], [138, 0]]);
    },
  });

  /* 18 social: nose to nose with a rabbit */
  scene({
    id: 'social', len: 168,
    scene() {
      const W3 = both('#FFFFFF', K, 3.2);
      return [shadow(210, 250), sitCat('', [160, 334]),
        G('bun', [306, 334], [
          B('bunEarA', [[-6, -70], [-14, -108], [-6, -126], [2, -108], [2, -72]], W3, { p: [0, 0] }),
          B('bunEarB', [[6, -72], [8, -110], [18, -124], [22, -106], [14, -72]], W3),
          B('bunBody', [[-8, -64], [16, -58], [32, -30], [30, -6], [10, 2], [-22, 2], [-34, -8], [-30, -34]], W3),
          S('bunTail', oval(32, -12, 14, 14), true, W3),
          B('bunHead', [[-22, -52], [-28, -70], [-16, -86], [6, -88], [20, -74], [16, -54], [-2, -46]], W3),
          S('bunEye', oval(-10, -70, 5, 6), true, fill(K), { boil: 0.3 }),
          L('bunW', [[-26, -64], [-40, -66]], line(K, 1.4)),
        ]),
        heart('h1', [246, 150])];
    },
    clip(c) {
      [12, 132].forEach(f => {
        c.seq('bun.p', [[f, [306, 334]], [f + 6, [306, 318], 'out'], [f + 12, [306, 334], 'in']]);
        c.seq('bun.s', [[f, [1, 1]], [f + 6, [0.96, 1.05]], [f + 12, [1.05, 0.94]], [f + 18, [1, 1]]]);
      });
      c.seq('bunEarA.r', [[30, 0], [33, -8, 'hold'], [39, 0, 'hold'], [90, 0, 'hold'], [93, -8, 'hold'], [99, 0, 'hold']]);
      c.seq('head.r', [[42, 0], [60, 14], [108, 14, 'hold'], [126, 0]]);
      c.seq('head.p', [[42, [26, -146]], [60, [36, -140]], [108, [36, -140], 'hold'], [126, [26, -146]]]);
      c.seq('body.r', [[42, 0], [60, 3], [108, 3, 'hold'], [126, 0]]);
      c.seq('bun.r', [[48, 0], [60, -5], [108, -5, 'hold'], [120, 0]]);
      c.eyes('', 'eyeHappy', 63, 111);
      c.pop('h1', 66, 108, [246, 150], [246, 104]);
      c.wag('tailB.r', 60, 126, 9, 16, -4);
    },
  });

  /* 19 alcohol: lies next to a cocktail, sips, hiccups */
  scene({
    id: 'alcohol', len: 168,
    scene() {
      const bub = (id, p) => S(id, oval(0, 0, 9, 9), true, line(K, 2), { p, s: [0, 0], boil: 0.4 });
      return [shadow(206, 270), lieCat('', [184, 334]),
        G('glass', [330, 334], [
          S('drink', poly([[-17, -52], [17, -52], [3, -32], [-3, -32]]), true, fill(PINK), { boil: 0.5 }),
          S('cup', poly([[-22, -58], [22, -58], [2, -30], [-2, -30]]), true, line(K, 3)),
          L('stem', [[0, -30], [0, -4]], line(K, 3)), L('foot', [[-14, -2], [14, -2]], line(K, 3.4)),
          L('straw', [[2, -40], [-18, -74]], line(K, 2.4)),
        ]),
        bub('b1', [314, 236]), bub('b2', [328, 214])];
    },
    clip(c) {
      c.seq('head.r', [[0, 0], [18, 10], [48, 10, 'hold'], [60, 0], [168, 0, 'hold']]);
      c.seq('head.p', [[0, [50, -80]], [18, [62, -76]], [48, [62, -76], 'hold'], [60, [50, -80]]]);
      c.eyes('', 'eyeShut', 21, 48);
      c.seq('drink.s', [[21, [1, 1]], [48, [1, 0.72]], [156, [1, 0.72], 'hold'], [165, [1, 1]]]);
      c.seq('drink.p', [[21, [0, 0]], [48, [0, -8.6]], [156, [0, -8.6], 'hold'], [165, [0, 0]]]);
      [78, 114].forEach(f => {
        c.seq('cat.s', [[f, [1, 1]], [f + 3, [0.97, 1.05], 'hold'], [f + 9, [1, 1]]]);
        c.seq('cat.p', [[f, [184, 334]], [f + 3, [184, 329], 'hold'], [f + 9, [184, 334]]]);
      });
      c.pop('b1', 81, 108, [314, 236], [320, 206]).pop('b2', 117, 144, [328, 214], [324, 184]);
      c.show('lid', 60, 150);
      c.seq('cat.r', [[60, 0], [84, 1.6], [108, -1.6], [132, 1.2], [156, 0]]);
      c.wag('tailB.r', 60, 150, 15, 22, -6);
    },
  });

  /* 20 period: wrapped in a blanket with a hot-water bottle */
  scene({
    id: 'period', len: 168,
    scene() {
      const BL = both(PAPER, K, 3.2), wave = (id, x) => L(id, [[x, -112], [x + 5, -122], [x - 3, -132], [x + 3, -142]], line(K, 2.2), { o: 0 });
      const blanket = [
        B('blanket', [[66, -30], [44, -70], [0, -86], [-48, -76], [-82, -40], [-86, -4], [-60, 4], [50, 4], [72, -6]], BL),
        L('bs1', [[-70, -50], [-50, -8]], line(K, 1.8)), L('bs2', [[-36, -76], [-20, -4]], line(K, 1.8)), L('bs3', [[8, -84], [16, -2]], line(K, 1.8)),
        G('bottle', [36, -62], [
          B('bottleS', [[-16, -22], [14, -24], [20, 6], [14, 28], [-14, 30], [-20, 4]], both(PINK, K, 3)),
          S('bottleN', poly([[-6, -24], [-5, -34], [5, -35], [6, -25]]), true, both(PINK, K, 3)),
          L('bottleX', [[-8, -6], [8, 12]], line(K, 1.6)), L('bottleY', [[8, -6], [-8, 12]], line(K, 1.6)),
        ], { r: 14 }),
      ];
      return [shadow(200, 220), sleepCat('', [194, 334], { over: blanket, head: { eyes: 'shut' } }),
        G('heat', [230, 334], [wave('w1', -8), wave('w2', 6), wave('w3', 20)])];
    },
    clip(c) {
      c.seq('body.s', [[0, [1, 1]], [42, [1.02, 1.04]], [84, [1, 1]], [126, [1.02, 1.04]], [168, [1, 1]]]);
      c.seq('blanket.s', [[0, [1, 1]], [42, [1.015, 1.035]], [84, [1, 1]], [126, [1.015, 1.035]], [168, [1, 1]]]);
      for (let f = 0; f < 168; f += 42) { c.show('w1', f + 1, f + 13); c.show('w2', f + 14, f + 27); c.show('w3', f + 28, f + 40); }
      c.seq('head.r', [[60, 38], [72, 30], [84, 38], [96, 31], [108, 38]]);
      c.seq('bottle.r', [[60, 14], [72, 9], [96, 16], [108, 14]]);
    },
  });

  /* 21 dreams: sleeps under a dream bubble */
  scene({
    id: 'dreams', len: 180,
    scene() {
      const dot = (id, p, d) => S(id, oval(0, 0, d, d), true, both(PAPER, K, 2.6), { p, boil: 0.5 });
      return [shadow(200, 220), sleepCat('', [196, 334]),
        dot('c1', [286, 236], 9), dot('c2', [272, 212], 14),
        G('cloud', [222, 138], [
          B('cloudS', [[-62, 8], [-58, -22], [-30, -40], [4, -46], [40, -38], [62, -14], [56, 16], [28, 34], [-18, 36], [-48, 28]], both(PAPER, K, 3)),
          G('moon', [0, -4], [B('moonS', [[4, -22], [-12, -14], [-16, 4], [-4, 20], [14, 20], [0, 8], [-4, -8]], fill(K))]),
          G('fish', [0, -4], [B('fishS', [[-22, 0], [-6, -11], [12, -4], [24, -12], [22, 0], [24, 12], [12, 4], [-6, 11]], fill(K)), S('fishE', oval(-10, -2, 4, 4), true, fill(PAPER), { boil: 0 })], { o: 0 }),
          G('star', [0, -4], [S('starS', poly([[0, -22], [6, -7], [22, -6], [10, 4], [14, 20], [0, 11], [-14, 20], [-10, 4], [-22, -6], [-6, -7]]), true, fill(K))], { o: 0 }),
        ])];
    },
    clip(c) {
      c.seq('body.s', [[0, [1, 1]], [45, [1.02, 1.05]], [90, [1, 1]], [135, [1.02, 1.05]], [180, [1, 1]]]);
      c.seq('cloud.p', [[0, [222, 138]], [45, [222, 132]], [90, [222, 138]], [135, [222, 132]], [180, [222, 138]]]);
      c.show('moon', 60, 179, 1); c.show('fish', 60, 119); c.show('star', 120, 179);
      [['fish', 60], ['star', 120], ['moon', 0]].forEach(a => c.seq(a[0] + '.s', [[a[1], [0.7, 0.7]], [a[1] + 6, [1.1, 1.1], 'hold'], [a[1] + 12, [1, 1], 'hold']].concat(a[1] === 0 ? [] : [[a[1] + 59, [1, 1], 'hold']])));
      c.seq('moon.s', [[0, [1, 1]]]);
      c.seq('fish.p', [[60, [6, -4]], [119, [-6, -4]], [120, [0, -4], 'hold']]);
      c.seq('star.r', [[120, -10], [150, 10], [179, -4], [180, 0, 'hold']]);
      c.seq('c1.s', [[0, [1, 1]], [45, [1.2, 1.2]], [90, [1, 1]], [135, [1.2, 1.2]], [180, [1, 1]]]);
      c.seq('head.r', [[96, 38], [99, 35, 'hold'], [105, 38, 'hold']]);
    },
  });

  /* ================================================================ build */
  const SCN = { cur: null, find(id) { return SCN.cur[id].p; } };
  function bez(e, t) {
    if (t <= 0) return 0; if (t >= 1) return 1;
    let lo = 0, hi = 1, u = t;
    for (let i = 0; i < 24; i++) { u = (lo + hi) / 2; const x = 3 * (1 - u) * (1 - u) * u * e[0] + 3 * (1 - u) * u * u * e[2] + u * u * u; if (x < t) lo = u; else hi = u; }
    return 3 * (1 - u) * (1 - u) * u * e[1] + 3 * (1 - u) * u * u * e[3] + u * u * u;
  }
  const lerp = (a, b, t) => Array.isArray(a) ? a.map((v, i) => v + (b[i] - v) * t) : a + (b - a) * t;
  function evalTrack(keys, f) {
    if (f <= keys[0][0]) return keys[0][1];
    for (let i = 1; i < keys.length; i++) {
      if (f <= keys[i][0]) {
        const a = keys[i - 1], b = keys[i], e = b[2];
        if (e === 'hold') return f === b[0] ? b[1] : a[1];
        const t = (f - a[0]) / (b[0] - a[0]);
        return lerp(a[1], b[1], e === 'lin' ? t : bez(EASE[e], t));
      }
    }
    return keys[keys.length - 1][1];
  }
  const same = (a, b) => Array.isArray(a) ? a.every((v, i) => Math.abs(v - b[i]) < 1e-4) : Math.abs(a - b) < 1e-4;

  const cache = {};
  function build(id) {
    if (cache[id]) return cache[id];
    const def = SCENES.find(c => c.id === id), problems = [];
    const rand = rng(id.split('').reduce((a, ch) => a * 31 + ch.charCodeAt(0), 7));
    const BS = 4, boilCh = {};
    function expand(n) {
      if (n.kind === 'g') { n.kids = n.kids.map(expand); return n; }
      const amp = n.boil != null ? n.boil : def.boil;
      if (!amp) return n;
      const kids = [0, 1, 2].map(v => {
        const verts = n.verts.map(p => {
          const q = [p[0] + (rand() - 0.5) * 2 * amp, p[1] + (rand() - 0.5) * 2 * amp];
          if (p.length > 2) for (let i = 2; i < 6; i++) q.push(p[i] ? p[i] + (rand() - 0.5) * amp : 0);
          return q;
        });
        const kid = S(n.id + '~' + v, verts, n.closed, n.paint, { o: v === 0 ? 1 : 0 });
        boilCh[kid.id] = v;
        return kid;
      });
      return G(n.id, n.p, kids, { r: n.r, s: n.s, o: n.o });
    }
    const nodes = def.scene().map(expand), map = {};
    (function walk(list) { list.forEach(n => { if (map[n.id]) problems.push(id + ': duplicate node ' + n.id); map[n.id] = n; walk(n.kids); }); })(nodes);
    SCN.cur = map;
    const c = new Clip(def.len);
    def.clip(c);
    const tracks = {};
    Object.keys(c.tr).forEach(ch => {
      const dot = ch.lastIndexOf('.'), nid = ch.slice(0, dot), prop = ch.slice(dot + 1), node = map[nid];
      if (!node) { problems.push(id + ': unknown node ' + nid); return; }
      const rest = node[prop], keys = [];
      c.tr[ch].slice().sort((a, b) => a[0] - b[0]).forEach(k => { if (keys.length && keys[keys.length - 1][0] === k[0]) keys[keys.length - 1] = k; else keys.push(k); });
      if (keys[0][0] > 0) keys.unshift([0, rest, 'io']);
      if (keys[keys.length - 1][0] < def.len) keys.push([def.len, keys[keys.length - 1][1], 'hold']);
      if (keys[keys.length - 1][0] > def.len) problems.push(id + ' ' + ch + ': key after the end');
      if (!same(keys[0][1], rest) || !same(keys[keys.length - 1][1], rest)) problems.push(id + ' ' + ch + ': loop does not start and end at rest');
      if (def.step && prop !== 'o') {
        const out = [];
        for (let f = 0; f <= def.len; f += def.step) {
          const v = evalTrack(keys, f);
          if (!out.length || !same(out[out.length - 1][1], v)) out.push([f, v, 'hold']);
        }
        tracks[ch] = out;
      } else tracks[ch] = keys;
    });
    Object.keys(boilCh).forEach(nid => {
      const v = boilCh[nid], out = [];
      for (let f = 0; f <= def.len; f += BS) {
        const on = (f / BS) % 3 === v ? 1 : 0;
        if (!out.length || out[out.length - 1][1] !== on) out.push([f, on, 'hold']);
      }
      tracks[nid + '.o'] = out;
    });
    if (def.len % (BS * 3)) problems.push(id + ': length must be a multiple of ' + BS * 3);
    return (cache[id] = { def, nodes, map, tracks, problems });
  }

  /* ---- one frame as a flat draw list in artboard space (for stills and previews) ---- */
  function frame(id, f) {
    const b = build(id), out = [];
    const val = (n, pr) => { const t = b.tracks[n.id + '.' + pr]; return t ? evalTrack(t, f) : n[pr]; };
    function walk(list, M, op) {
      list.forEach(n => {
        const p = val(n, 'p'), r = val(n, 'r') * D, s = val(n, 's'), o = op * val(n, 'o');
        if (o <= 0.001) return;
        const c = Math.cos(r), sn = Math.sin(r);
        const L2 = [c * s[0], sn * s[0], -sn * s[1], c * s[1], p[0], p[1]];
        const T = [M[0] * L2[0] + M[2] * L2[1], M[1] * L2[0] + M[3] * L2[1], M[0] * L2[2] + M[2] * L2[3], M[1] * L2[2] + M[3] * L2[3], M[0] * L2[4] + M[2] * L2[5] + M[4], M[1] * L2[4] + M[3] * L2[5] + M[5]];
        if (n.kind === 'g') { walk(n.kids, T, o); return; }
        const at = (x, y) => [T[0] * x + T[2] * y + T[4], T[1] * x + T[3] * y + T[5]];
        const pts = [], v = n.verts, m = v.length, segs = n.closed ? m : m - 1;
        for (let i = 0; i < segs; i++) {
          const a = v[i], z = v[(i + 1) % m];
          const c1 = [a[0] + (a[4] || 0), a[1] + (a[5] || 0)], c2 = [z[0] + (z[2] || 0), z[1] + (z[3] || 0)];
          const curved = (a[4] || a[5] || z[2] || z[3]) ? 10 : 1;
          for (let k = 0; k < curved; k++) {
            const t = k / curved, u = 1 - t;
            pts.push(at(u * u * u * a[0] + 3 * u * u * t * c1[0] + 3 * u * t * t * c2[0] + t * t * t * z[0], u * u * u * a[1] + 3 * u * u * t * c1[1] + 3 * u * t * t * c2[1] + t * t * t * z[1]));
          }
        }
        if (!n.closed) pts.push(at(v[m - 1][0], v[m - 1][1]));
        const sc = Math.sqrt(Math.abs(T[0] * T[3] - T[1] * T[2]));
        out.push({ id: n.id, pts, closed: !!n.closed, fill: n.paint.fill || null, alpha: (n.paint.alpha == null ? 1 : n.paint.alpha) * o, stroke: n.paint.stroke || null, width: (n.paint.width || 0) * sc, o });
      });
    }
    walk(b.nodes, [1, 0, 0, 1, 0, 0], 1);
    return out;
  }

  /* ================================================================ Rive writer */
  const FT = {
    4: 's', 5: 'u', 7: 'f', 8: 'f', 13: 'f', 14: 'f', 15: 'f', 16: 'f', 17: 'f', 18: 'f', 24: 'f', 25: 'f', 32: 'b', 37: 'c', 47: 'f', 48: 'u', 49: 'u',
    51: 'u', 53: 'u', 55: 's', 56: 'u', 57: 'u', 59: 'u', 63: 'f', 64: 'f', 65: 'f', 66: 'f', 67: 'u', 68: 'u', 69: 'u', 70: 'f', 84: 'f', 85: 'f', 86: 'f', 87: 'f',
    138: 's', 149: 'u', 151: 'u', 152: 'u', 158: 'u', 160: 'u',
  };
  function Writer() { this.b = []; }
  const scratch = new DataView(new ArrayBuffer(4));
  Writer.prototype.u8 = function (v) { this.b.push(v & 255); };
  Writer.prototype.varuint = function (v) { v = Math.round(v); do { let x = v & 127; v = Math.floor(v / 128); if (v > 0) x |= 128; this.b.push(x); } while (v > 0); };
  Writer.prototype.f32 = function (v) { scratch.setFloat32(0, v, true); for (let i = 0; i < 4; i++) this.b.push(scratch.getUint8(i)); };
  Writer.prototype.u32 = function (v) { scratch.setUint32(0, v >>> 0, true); for (let i = 0; i < 4; i++) this.b.push(scratch.getUint8(i)); };
  Writer.prototype.str = function (s) { const bytes = unescape(encodeURIComponent(s)); this.varuint(bytes.length); for (let i = 0; i < bytes.length; i++) this.b.push(bytes.charCodeAt(i)); };
  Writer.prototype.obj = function (type, props) {
    this.varuint(type);
    Object.keys(props).forEach(key => {
      const v = props[key], t = FT[key];
      if (v == null) return;
      if (!t) throw new Error('no field type for property ' + key);
      this.varuint(+key);
      if (t === 'u') this.varuint(v); else if (t === 's') this.str(v); else if (t === 'f') this.f32(v); else if (t === 'c') this.u32(v); else this.u8(v ? 1 : 0);
    });
    this.varuint(0);
  };
  const argb = (hex, alpha) => ((Math.round((alpha == null ? 1 : alpha) * 255) << 24) | parseInt(hex.slice(1), 16)) >>> 0;

  function rive(id) {
    const b = build(id), w = new Writer();
    'RIVE'.split('').forEach(ch => w.u8(ch.charCodeAt(0)));
    w.varuint(7); w.varuint(0); w.varuint(0); w.varuint(0);
    w.obj(23, {});
    w.obj(1, { 4: 'Cat', 7: W, 8: H });
    let count = 1; const index = {};
    const add = (type, props) => { w.obj(type, props); return count++; };
    const xf = n => ({ 4: n.id, 13: n.p[0], 14: n.p[1], 15: n.r ? n.r * D : null, 16: n.s[0] !== 1 ? n.s[0] : null, 17: n.s[1] !== 1 ? n.s[1] : null, 18: n.o !== 1 ? n.o : null });
    (function emit(list, parent) {                       // Rive draws the first drawable on top
      list.slice().reverse().forEach(n => {
        const props = xf(n); props[5] = parent;
        if (n.kind === 'g') { index[n.id] = add(2, props); emit(n.kids, index[n.id]); return; }
        const si = index[n.id] = add(3, props), pi = add(16, { 5: si, 32: !!n.closed });
        n.verts.forEach(v => {
          const ix = v[2] || 0, iy = v[3] || 0, ox = v[4] || 0, oy = v[5] || 0;
          if (!ix && !iy && !ox && !oy) add(5, { 5: pi, 24: v[0], 25: v[1] });
          else add(6, { 5: pi, 24: v[0], 25: v[1], 84: Math.atan2(iy, ix), 85: Math.hypot(ix, iy), 86: Math.atan2(oy, ox), 87: Math.hypot(ox, oy) });
        });
        const p = n.paint;
        if (p.stroke) { const st = add(24, { 5: si, 47: p.width, 48: 1, 49: 1 }); add(18, { 5: st, 37: argb(p.stroke, 1) }); }
        if (p.fill) { const fl = add(20, { 5: si }); add(18, { 5: fl, 37: argb(p.fill, p.alpha) }); }
      });
    })(b.nodes, 0);
    const interp = {};
    Object.keys(EASE).forEach(name => { const e = EASE[name]; interp[name] = add(28, { 63: e[0], 64: e[1], 65: e[2], 66: e[3] }); });
    const byNode = {};
    Object.keys(b.tracks).forEach(ch => { const nid = ch.slice(0, ch.lastIndexOf('.')); (byNode[nid] = byNode[nid] || []).push(ch); });
    const PROPS = { p: [13, 14], s: [16, 17], r: [15], o: [18] };
    w.obj(31, { 55: 'loop', 56: FPS, 57: b.def.len, 59: 1 });
    Object.keys(byNode).forEach(nid => {
      w.obj(25, { 51: index[nid] });
      byNode[nid].forEach(ch => {
        const pr = ch.slice(ch.lastIndexOf('.') + 1), keys = b.tracks[ch];
        PROPS[pr].forEach((key, dim) => {
          w.obj(26, { 53: key });
          keys.forEach((k, i) => {
            let v = Array.isArray(k[1]) ? k[1][dim] : k[1];
            if (pr === 'r') v *= D;
            const next = keys[i + 1], e = next ? next[2] : 'lin', kf = { 67: k[0], 70: v };
            if (e === 'hold') kf[68] = 0; else if (e === 'lin') kf[68] = 1; else { kf[68] = 2; kf[69] = interp[e]; }
            w.obj(30, kf);
          });
        });
      });
    });
    // a one-state machine, so runtimes that only play state machines loop the animation too
    w.obj(53, { 55: 'Cat' });
    w.obj(57, { 138: 'Layer' });
    w.obj(63, {}); w.obj(65, { 151: 3 });
    w.obj(62, {});
    w.obj(64, {});
    w.obj(61, { 149: 0 });
    return new Uint8Array(w.b);
  }

  root.TuscheCats = { list: SCENES.map(c => ({ id: c.id, len: c.len })), build, rive, frame, FPS, W, H };
})(typeof module !== 'undefined' && module.exports ? module.exports : this);
