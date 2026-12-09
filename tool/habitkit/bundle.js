// Packs a page of this folder into one self-contained HTML file (fonts, styles, scripts and cat inlined).
// Usage: node bundle.js four.html pixi_4_varianten.html
const fs = require('fs'), [src, out] = process.argv.slice(2);
const b64 = f => fs.readFileSync(f).toString('base64');
let html = fs.readFileSync(src, 'utf8');
html = html.replace(/<link rel="stylesheet" href="([^"]+)">/g, (m, f) => `<style>${fs.readFileSync(f, 'utf8').replace(/url\((fonts\/[^)]+)\)/g, (m2, p) => `url(data:font/ttf;base64,${b64(p)})`)}</style>`);
html = html.replace(/<script src="([^"]+)"><\/script>/g, (m, f) => `<script>${fs.readFileSync(f, 'utf8').replace(/<\/script>/g, '<\\/script>')}</script>`);
html = html.split('src="cat.png"').join(`src="data:image/png;base64,${b64('cat.png')}"`);
fs.writeFileSync(out, html); console.log(out, Math.round(html.length / 1024) + ' KB');
