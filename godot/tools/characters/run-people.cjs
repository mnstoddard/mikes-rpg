const { chromium } = require('playwright');
const http = require('http'), fs = require('fs'), path = require('path');
const [root, jobsFile, outDir, only] = process.argv.slice(2);
const MT = { '.html': 'text/html', '.js': 'text/javascript', '.json': 'application/json' };
// The page's debug handle only exposes a few things; the exporter needs more of the page's insides.
const EXPOSE = 'hero: () => hero, THREE, renderer, SKINS, HAIRS, props, morphed, getData, applyPose,';
const srv = http.createServer((q, r) => { const p = path.join(root, decodeURIComponent(q.url.split('?')[0])); fs.readFile(p, (e, d) => { if (e) { r.writeHead(404); r.end(); return; }
  if (p.endsWith('index.html') && !d.includes('getData, applyPose')) d = Buffer.from(d.toString().replace('hero: () => hero,', EXPOSE));
  r.writeHead(200, { 'content-type': MT[path.extname(p)] || 'application/octet-stream' }); r.end(d); }); }).listen(8765);
// THREE_DIR=/path/to/node_modules/three serves three.js locally when the browser can't reach the CDN.
const THREE_DIR = process.env.THREE_DIR;
(async () => {
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
  const pg = await b.newPage({ viewport: { width: 600, height: 500 } });
  await pg.route(/fonts\.(googleapis|gstatic)/, (r) => r.abort());
  if (THREE_DIR) await pg.route(/cdn\.jsdelivr\.net\/npm\/three@[0-9.]+\//, (r) => r.fulfill({ status: 200, contentType: 'text/javascript', body: fs.readFileSync(path.join(THREE_DIR, r.request().url().split(/three@[0-9.]+\//)[1])) }));
  pg.on('pageerror', (e) => console.log('[err]', e.message));
  pg.on('console', (m) => { if (m.type() === 'error' || m.type() === 'warning') console.log('[page]', m.text().slice(0, 200)); });
  await pg.goto('http://localhost:8765/index.html');
  await pg.waitForFunction(() => window.__dbg && window.__dbg.hero(), null, { timeout: 60000 });
  await pg.addScriptTag({ type: 'module', content: "import { GLTFExporter } from 'three/addons/exporters/GLTFExporter.js'; window.GLTFExporter = GLTFExporter;" });
  await pg.waitForFunction(() => window.GLTFExporter, null, { timeout: 30000 });
  await pg.addScriptTag({ path: path.join(__dirname, 'export-hero.js') });
  fs.mkdirSync(outDir, { recursive: true });
  for (const job of JSON.parse(fs.readFileSync(jobsFile, 'utf8'))) {
    if (only && !only.split(',').includes(job.file)) continue;
    const r = await pg.evaluate((j) => window.__exportPerson(j), job);
    const buf = Buffer.from(r.b64, 'base64'); fs.writeFileSync(path.join(outDir, job.file + '.glb'), buf);
    console.log(job.file, (buf.length / 1024).toFixed(0) + ' KB', r.tris + ' tris', r.clips + ' clips', r.parts.join(','));
  }
  await b.close(); srv.close();
})();
