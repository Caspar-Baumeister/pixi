// Sanity check: run all screens in Node, list taglines and forbidden dashes.
const fs = require('fs'), vm = require('vm'), ctx = { console }; vm.createContext(ctx);
const files = ['data.js', 'circles.js', 'ui.js', 'dirs1.js', 'dirs2.js', 'dirs3.js', 'dirs4.js'].filter(f => fs.existsSync(f));
vm.runInContext(files.map(f => fs.readFileSync(f, 'utf8')).join('\n') + `;
DIRS.forEach(D => { let bad = []; const html = D.s.map(f => f()).join('');
  const txt = (html.replace(/<svg[\\s\\S]*?<\\/svg>/g, '').replace(/<[^>]+>/g, '|') + '|' + D.de + '|' + D.tag + '|' + D.name);
  if (/[\\u2013\\u2014]/.test(txt)) bad.push('dash'); if (/ - /.test(txt)) bad.push('hyphen sep'); if (/NaN|undefined/.test(html)) bad.push('NaN/undefined');
  console.log(String(D.n).padStart(2), D.name.padEnd(16), String(D.tag.length).padStart(2), D.tag.padEnd(32), bad.join(',')); });`, ctx);
