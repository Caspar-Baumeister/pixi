// node build.js   -> assets/cats/<id>.riv, <id>_still.png, badges/<id>.png  (run from tool/tusche)
const fs = require('fs'), path = require('path'), { execFileSync } = require('child_process');
const { TuscheCats } = require('./gen.js');
const cats = path.join(__dirname, '..', '..', 'assets', 'cats');
// the frame used wherever the cat must hold still (exports, wheel centre, lists)
const STILL = { stretch: 0, neutral: 0, wave: 33, curious: 48, sad: 72, happy: 36, gym: 45, bell: 30, sleep: 44, meditation: 48, water: 12, reading: 30, anxiety: 96, energy: 0, gratitude: 30, screen: 60, pain: 20, social: 84, alcohol: 30, period: 20, dreams: 30 };
let bad = [], total = 0;
const frames = TuscheCats.list.map(c => {
  bad.push(...TuscheCats.build(c.id).problems);
  const riv = TuscheCats.rive(c.id);
  fs.writeFileSync(path.join(cats, c.id + '.riv'), riv); total += riv.length;
  return { id: c.id, f: STILL[c.id], ops: TuscheCats.frame(c.id, STILL[c.id]) };
});
if (bad.length) { console.error(bad.join('\n')); process.exit(1); }
const tmp = path.join(require('os').tmpdir(), 'tusche_stills.json');
fs.writeFileSync(tmp, JSON.stringify(frames));
console.log(TuscheCats.list.length + ' riv files, ' + (total / 1024).toFixed(0) + ' KB in total');
const launch = path.join(__dirname, '..', '..', 'ios', 'Runner', 'Assets.xcassets', 'LaunchImage.imageset');
console.log(execFileSync('python3', [path.join(__dirname, 'raster.py'), 'assets', tmp, cats, launch]).toString().trim());
