/* New Year's resolution calculator. Texts, icons and settings come from window.PIXI_CALC (set by the page). */
(function () {
  'use strict';
  var C = window.PIXI_CALC, S = C.s, root = document.getElementById('calc');
  if (!root) return;
  var COLORS = ['#E9A13B', '#E56B52', '#D7739A', '#8E5A7E', '#2A9D94', '#6C8FC7', '#7FA36B', '#C4634F', '#D9B44A', '#A48FD6', '#5BA9C9', '#A4BC55'];
  var MAX = 4;

  // The year the plan is for: from November on it is next year, starting on 1 January.
  var now = new Date(), Y = now.getMonth() >= 10 ? now.getFullYear() + 1 : now.getFullYear();
  var start = new Date(Y, 0, 1);
  if (now > start) start = new Date(now.getFullYear(), now.getMonth(), now.getDate());
  var DAYS = Math.round((new Date(Y, 11, 31) - start) / 864e5) + 1, WEEKS = DAYS / 7;

  function num(n) { return Number(n).toLocaleString(C.locale); }
  function f(t, v) { return t.replace(/\{(\w+)\}/g, function (_, k) { return v[k] === undefined ? '' : v[k]; }); }
  function clock(t) {
    var p = t.split(':'), h = +p[0], m = p[1];
    if (C.lang === 'de') return (m === '00' ? h : h + ':' + m) + ' Uhr';
    var s = h >= 12 ? 'pm' : 'am', hh = h % 12 || 12;
    return hh + (m === '00' ? '' : ':' + m) + ' ' + s;
  }
  var ALL = [1, 2, 3, 4, 5, 6, 7];

  // Every resolution: key, icon, colour index, questions [id, values, default] and the sum.
  var OPTS = [
    { k: 'read', i: 'book', c: 4, q: [['books', [6, 12, 24, 52], 12], ['pages', [200, 300, 400], 300]], calc: function (a) {
      var p = Math.ceil(a.books * a.pages / DAYS), v = { books: a.books, p: p, m: p * 2, Y: Y };
      return { v: v, h: { p: 'd', w: ALL } };
    } },
    { k: 'run', i: 'run', c: 7, q: [['dist', C.unit === 'mi' ? [150, 300, 500, 750] : [250, 500, 750, 1000], C.unit === 'mi' ? 300 : 500], ['per', [2, 3, 4, 5], 3]], calc: function (a) {
      var n = Math.round(WEEKS * a.per), v = { dist: num(a.dist), per: a.per, each: num(Math.round(a.dist / n * 10) / 10), n: num(n), u: C.unit, Y: Y };
      return { v: v, h: { p: 'w', x: a.per } };
    } },
    { k: 'workout', i: 'dumbbell', c: 1, q: [['per', [2, 3, 4, 5], 3], ['min', [20, 30, 45, 60], 30]], calc: function (a) {
      var n = Math.round(WEEKS * a.per), v = { n: num(n), per: a.per, min: a.min, hours: num(Math.round(n * a.min / 60)), Y: Y };
      return { v: v, h: { p: 'w', x: a.per } };
    } },
    { k: 'walk', i: 'person_walking', c: 0, q: [['min', [15, 20, 30, 45], 20]], calc: function (a) {
      var hours = Math.round(DAYS * a.min / 60), v = { min: a.min, hours: num(hours), dist: num(Math.round(hours * (C.unit === 'mi' ? 3 : 5))), u: C.unit, Y: Y };
      return { v: v, h: { p: 'd', w: ALL } };
    } },
    { k: 'save', i: 'piggy_bank', c: 8, q: [['sum', [500, 1000, 2500, 5000], 1000]], calc: function (a) {
      var v = { sum: num(a.sum), w: num(Math.ceil(a.sum / WEEKS)), day: (a.sum / DAYS).toLocaleString(C.locale, { minimumFractionDigits: 2, maximumFractionDigits: 2 }), cur: C.cur, Y: Y };
      return { v: v, h: { p: 'w', x: 1 } };
    } },
    { k: 'smoke', i: 'cigarette_off', c: 6, q: [['cigs', [5, 10, 15, 20], 10], ['price', C.packs, C.packs[1]]], calc: function (a) {
      var v = { money: num(Math.round(a.cigs / 20 * a.price * DAYS)), n: num(a.cigs * DAYS), cur: C.cur, Y: Y };
      return { v: v, h: { q: 1 } };
    } },
    { k: 'alcohol', i: 'wine_off', c: 3, q: [['free', [2, 3, 5, 7], 5]], calc: freeDays },
    { k: 'sugar', i: 'candy_off', c: 2, q: [['free', [3, 5, 6, 7], 5]], calc: freeDays },
    { k: 'phone', i: 'smartphone', c: 5, q: [['less', [30, 60, 90, 120], 60]], calc: function (a) {
      var hours = Math.round(a.less / 60 * DAYS), v = { less: a.less, hours: num(hours), fd: num(Math.round(hours / 24)), Y: Y };
      return { v: v, h: { p: 'd', w: ALL } };
    } },
    { k: 'sleep', i: 'moon', c: 9, q: [['bed', ['22:00', '22:30', '23:00', '23:30'], '23:00'], ['nights', [5, 7], 7]], calc: function (a) {
      var v = { bed: clock(a.bed), nights: a.nights, n: num(Math.round(WEEKS * a.nights)), Y: Y };
      return { v: v, h: { p: 'd', w: a.nights === 7 ? ALL : [1, 2, 3, 4, 7] } };
    } },
    { k: 'meditate', i: 'lotus', c: 10, q: [['min', [5, 10, 15, 20], 10]], calc: function (a) {
      var v = { min: a.min, hours: num(Math.round(a.min * DAYS / 60)), d: num(DAYS), Y: Y };
      return { v: v, h: { p: 'd', w: ALL } };
    } },
    { k: 'learn', i: 'graduation_cap', c: 11, q: [['min', [10, 15, 30, 60], 15], ['days', [3, 5, 7], 5]], calc: function (a) {
      var n = Math.round(WEEKS * a.days), v = { min: a.min, days: a.days, n: num(n), hours: num(Math.round(n * a.min / 60)), Y: Y };
      return { v: v, h: { p: 'd', w: a.days === 7 ? ALL : a.days === 5 ? [1, 2, 3, 4, 5] : [1, 3, 5] } };
    } },
    { k: 'own', i: 'star', c: 0, text: true, q: [['per', [1, 2, 3, 5, 7], 3]], calc: function (a) {
      var v = { name: (a.name || '').trim(), per: a.per, n: num(Math.round(WEEKS * a.per)), Y: Y };
      return { v: v, h: a.per === 7 ? { p: 'd', w: ALL } : { p: 'w', x: a.per }, variant: a.per === 7 ? '_all' : a.per === 1 ? '_one' : '' };
    } }
  ];
  function freeDays(a) {
    var all = a.free === 7, v = { free: a.free, days: num(all ? DAYS : Math.round(WEEKS * a.free)), pct: Math.round(a.free / 7 * 100), Y: Y };
    return { v: v, h: all ? { q: 1 } : { p: 'w', x: a.free }, variant: all ? '_all' : '' };
  }
  var BY = {}; OPTS.forEach(function (o) { BY[o.k] = o; });

  var st = { picked: [], ans: {}, rem: '20:00', step: 0 };
  function answers(k) {
    if (!st.ans[k]) { st.ans[k] = {}; BY[k].q.forEach(function (q) { st.ans[k][q[0]] = q[2]; }); }
    return st.ans[k];
  }
  function result(k) {
    var o = BY[k], r = o.calc(answers(k)), t = S.o[k], x = r.variant || '';
    var name = f(t['name' + x] || t.name, r.v).slice(0, 40), note = f(t['note' + x] || t.note || '', r.v).slice(0, 60);
    var h = { n: name, t: note, i: o.i, c: o.c };
    for (var p in r.h) h[p] = r.h[p];
    if (st.rem) h.r = st.rem;
    return { big: f(t['big' + x] || t.big, r.v), todo: f(t['do' + x] || t['do'], r.v), sub: f(t['sub' + x] || t.sub, r.v), h: h, o: o };
  }

  function b64(s) {
    var b = new TextEncoder().encode(s), out = '';
    for (var i = 0; i < b.length; i++) out += String.fromCharCode(b[i]);
    return btoa(out).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
  }
  function unb64(s) {
    var bin = atob(s.replace(/-/g, '+').replace(/_/g, '/')), b = new Uint8Array(bin.length);
    for (var i = 0; i < bin.length; i++) b[i] = bin.charCodeAt(i);
    return new TextDecoder().decode(b);
  }
  function planLink() {
    return 'pixi://plan?d=' + b64(JSON.stringify({ v: 1, y: Y, h: st.picked.map(function (k) { return result(k).h; }) }));
  }
  function track(e, p) { try { if (window.posthog && posthog.capture) posthog.capture(e, p || {}); } catch (_) {} }

  function el(tag, attrs, kids) {
    var e = document.createElement(tag);
    for (var a in attrs || {}) {
      if (a === 'html') e.innerHTML = attrs[a];
      else if (a === 'text') e.textContent = attrs[a];
      else if (a.slice(0, 2) === 'on') e.addEventListener(a.slice(2), attrs[a]);
      else if (attrs[a] !== false && attrs[a] != null) e.setAttribute(a, attrs[a]);
    }
    (kids || []).forEach(function (k) { if (k) e.appendChild(k); });
    return e;
  }
  function icon(o) { return el('span', { 'class': 'ic', style: '--c:' + COLORS[o.c], html: '<svg viewBox="0 0 24 24" aria-hidden="true">' + (C.icons[o.i] || '') + '</svg>' }); }

  function steps() { return 1 + st.picked.length + 1; } // pick, one per resolution, reminder (then the result)
  function show(n) {
    st.step = n;
    root.innerHTML = '';
    var total = steps();
    root.appendChild(el('div', { 'class': 'calc-bar', 'aria-hidden': 'true' }, [el('i', { style: 'width:' + Math.round(Math.min(n, total) / total * 100) + '%' })]));
    if (n === 0) pick();
    else if (n <= st.picked.length) detail(st.picked[n - 1], n);
    else if (n === st.picked.length + 1) reminder();
    else done();
    if (n > 0) root.scrollIntoView({ behavior: 'smooth', block: 'start' });
  }
  function nav(back, nextLabel, next, ok) {
    return el('div', { 'class': 'calc-nav' }, [
      back ? el('button', { type: 'button', 'class': 'back', text: S.back, onclick: back }) : el('span'),
      el('button', { type: 'button', 'class': 'btn', text: nextLabel, disabled: ok === false ? '' : null, onclick: next })
    ]);
  }

  function pick() {
    root.appendChild(el('h2', { text: f(S.pick_h, { Y: Y }) }));
    root.appendChild(el('p', { 'class': 'hint', text: S.pick_hint }));
    var grid = el('div', { 'class': 'calc-opts' }), nextBtn;
    OPTS.forEach(function (o) {
      var on = st.picked.indexOf(o.k) > -1;
      var b = el('button', { type: 'button', 'class': 'opt', 'aria-pressed': on ? 'true' : 'false', onclick: function () {
        var i = st.picked.indexOf(o.k);
        if (i > -1) st.picked.splice(i, 1); else if (st.picked.length < MAX) st.picked.push(o.k);
        show(0);
      } }, [icon(o), el('span', { text: S.o[o.k].label })]);
      if (!on && st.picked.length >= MAX) b.disabled = true;
      grid.appendChild(b);
    });
    root.appendChild(grid);
    root.appendChild(nav(null, st.picked.length ? f(S.next_n, { n: st.picked.length }) : S.next, function () {
      track('calc_pick', { count: st.picked.length, keys: st.picked.join(',') });
      show(1);
    }, st.picked.length > 0));
  }

  function detail(k, n) {
    var o = BY[k], t = S.o[k], a = answers(k);
    root.appendChild(el('h2', { text: t.label }));
    root.appendChild(el('p', { 'class': 'hint', text: f(S.step_of, { n: n, m: st.picked.length }) }));
    var live = el('div', { 'class': 'live', 'aria-live': 'polite' }), nextBtn;
    function paint() {
      var r = result(k);
      live.innerHTML = '';
      live.appendChild(el('b', { text: r.big }));
      live.appendChild(el('span', { text: r.todo }));
      if (nextBtn) nextBtn.disabled = !!(o.text && !(a.name || '').trim());
    }
    if (o.text) {
      var inp = el('input', { type: 'text', maxlength: '40', placeholder: t.ph, value: a.name || '', 'aria-label': t.q.name, oninput: function () { a.name = inp.value; paint(); } });
      root.appendChild(el('div', { 'class': 'q' }, [el('p', { 'class': 'q-l', text: t.q.name }), inp]));
    }
    o.q.forEach(function (q) {
      var row = el('div', { 'class': 'chips' });
      q[1].forEach(function (val) {
        var label = q[0] === 'bed' ? clock(val) : f(t.chip[q[0]], { v: num(val), cur: C.cur, u: C.unit });
        if (t.chip[q[0] + '_' + val]) label = t.chip[q[0] + '_' + val];
        row.appendChild(el('button', { type: 'button', 'class': 'chip', 'aria-pressed': a[q[0]] === val ? 'true' : 'false', text: label, onclick: function () {
          a[q[0]] = val;
          Array.prototype.forEach.call(row.children, function (c) { c.setAttribute('aria-pressed', 'false'); });
          this.setAttribute('aria-pressed', 'true');
          paint();
        } }));
      });
      root.appendChild(el('div', { 'class': 'q' }, [el('p', { 'class': 'q-l', text: f(t.q[q[0]], { Y: Y }) }), row]));
    });
    root.appendChild(live);
    var bar = nav(function () { show(n - 1); }, S.next, function () { show(n + 1); });
    nextBtn = bar.lastChild;
    root.appendChild(bar);
    paint();
  }

  function reminder() {
    root.appendChild(el('h2', { text: S.rem_h }));
    root.appendChild(el('p', { 'class': 'hint', text: S.rem_hint }));
    var row = el('div', { 'class': 'chips' });
    [['08:00', S.rem_am], ['12:30', S.rem_noon], ['20:00', S.rem_pm], ['', S.rem_none]].forEach(function (r) {
      row.appendChild(el('button', { type: 'button', 'class': 'chip', 'aria-pressed': st.rem === r[0] ? 'true' : 'false', text: r[1], onclick: function () { st.rem = r[0]; show(st.step); } }));
    });
    root.appendChild(el('div', { 'class': 'q' }, [row]));
    root.appendChild(nav(function () { show(st.step - 1); }, S.finish, function () {
      track('calc_done', { count: st.picked.length, keys: st.picked.join(','), reminder: st.rem || 'none' });
      save(); show(st.step + 1);
    }));
  }

  function save() {
    var o = st.picked.map(function (k) { return [k, answers(k)]; });
    try { history.replaceState(null, '', '#s=' + b64(JSON.stringify({ o: o, r: st.rem }))); } catch (_) {}
  }
  function restore() {
    var m = /#s=([\w-]+)/.exec(location.hash);
    if (!m) return false;
    try {
      var d = JSON.parse(unb64(m[1]));
      st.picked = []; st.ans = {};
      d.o.slice(0, MAX).forEach(function (p) {
        var o = BY[p[0]]; if (!o) return;
        var a = answers(p[0]);
        o.q.forEach(function (q) { if (q[1].indexOf(p[1][q[0]]) > -1) a[q[0]] = p[1][q[0]]; });
        if (o.text) a.name = String(p[1].name || '').slice(0, 40);
        if (!o.text || a.name.trim()) st.picked.push(p[0]);
      });
      st.rem = ['08:00', '12:30', '20:00', ''].indexOf(d.r) > -1 ? d.r : '20:00';
      return st.picked.length > 0;
    } catch (_) { return false; }
  }
  function copy(text) {
    if (navigator.clipboard && navigator.clipboard.writeText) return navigator.clipboard.writeText(text);
    return new Promise(function (ok, no) {
      var ta = el('textarea', { style: 'position:fixed;opacity:0' }); ta.value = text; document.body.appendChild(ta); ta.select();
      try { document.execCommand('copy') ? ok() : no(); } catch (e) { no(e); }
      document.body.removeChild(ta);
    });
  }

  function done() {
    var head = el('div', { 'class': 'res-head' }, [el('div', {}, [el('h2', { text: f(S.res_h, { Y: Y }) }), el('p', { 'class': 'hint', style: 'margin:0', text: f(start.getMonth() === 0 && start.getDate() === 1 ? S.res_hint : S.res_hint_now, { d: num(DAYS), Y: Y }) })])]);
    var ring = document.getElementById('calc-ring');
    if (ring) head.insertBefore(ring.content.cloneNode(true), head.firstChild);
    root.appendChild(head);
    var list = el('ul', { 'class': 'res' });
    st.picked.forEach(function (k) {
      var r = result(k);
      list.appendChild(el('li', { style: '--c:' + COLORS[r.o.c] }, [icon(r.o), el('span', { 'class': 'big', text: r.big }), el('span', { 'class': 'do', text: r.todo }), el('span', { 'class': 'sub', text: r.sub })]));
    });
    root.appendChild(list);
    var d66 = new Date(start.getTime()); d66.setDate(d66.getDate() + 65);
    root.appendChild(el('p', { 'class': 'day66', html: f(S.day66, { date: d66.toLocaleDateString(C.locale, { day: 'numeric', month: 'long' }) }) }));

    var next = el('div', { 'class': 'next' }), msg = el('p', { 'class': 'msg', hidden: '' });
    next.appendChild(el('h3', { text: S.next_h }));
    // ?import=1 shows the hand-over to the app before it is switched on for everyone.
    if (C.importOn || /[?&]import=1\b/.test(location.search)) {
      next.appendChild(el('ol', { html: S.next_steps.map(function (s) { return '<li>' + s + '</li>'; }).join('') }));
      next.appendChild(msg);
      next.appendChild(el('a', { 'class': 'btn', href: C.appUrl, rel: 'noopener', text: S.cta_copy, onclick: function (e) {
        e.preventDefault();
        var go = function () { setTimeout(function () { location.href = C.appUrl; }, 700); };
        track('calc_copy', { count: st.picked.length });
        copy(planLink()).then(function () { msg.textContent = S.copied; msg.hidden = false; go(); }, go);
      } }));
      next.appendChild(el('a', { 'class': 'alt', href: planLink(), text: S.cta_open, onclick: function () { track('calc_open_app', { count: st.picked.length }); } }));
    } else {
      next.appendChild(el('p', { text: S.next_manual }));
      next.appendChild(el('a', { 'class': 'btn', href: C.appUrl, rel: 'noopener', text: S.cta_get }));
    }
    var share = el('button', { type: 'button', 'class': 'again', text: S.copy_link, onclick: function () { copy(location.href).then(function () { share.textContent = S.link_copied; }); } });
    next.appendChild(share);
    next.appendChild(el('button', { type: 'button', 'class': 'again', text: S.again, onclick: function () { try { history.replaceState(null, '', location.pathname); } catch (_) {} show(0); } }));
    root.appendChild(next);
  }

  if (restore()) show(st.picked.length + 2); else show(0);
  var go = document.getElementById('calc-start');
  if (go) go.addEventListener('click', function () { track('calc_start'); });
})();
