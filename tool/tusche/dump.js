// node dump.js <out.json> id:frame id:frame ...   -> draw lists for raster.py
const fs = require('fs');
const { TuscheCats } = require('./gen.js');
const out = process.argv.slice(3).map(a => { const [id, f] = a.split(':'); return { id, f: +f, ops: TuscheCats.frame(id, +f) }; });
const bad = [];
TuscheCats.list.forEach(c => bad.push(...TuscheCats.build(c.id).problems));
if (bad.length) console.error(bad.join('\n'));
fs.writeFileSync(process.argv[2], JSON.stringify(out));
