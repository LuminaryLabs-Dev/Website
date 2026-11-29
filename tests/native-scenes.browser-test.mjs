import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { createServer } from 'node:http';
import { readFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { chromium } from 'playwright';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const gamesRoot = path.resolve(root, '../NexusArcade-Games');
const runtimeRoot = '/tmp/arcade-runtime';
const baseGamesRef = 'cbad10a225ef0bc15392c1f720725f317575d33a';
const registryRef = 'bf8b7efc5edd536c978cfabe7fb4150b334a5621';
const engineRef = '491677d17082ef5567eb3368b629e4f5b2468bfd';
const fixtureSpecs = [
  { id: 'NXA-990001', slug: 'fixture-aurora', dir: 'fixture-aurora', title: 'Native Fixture A — Aurora Run' },
  { id: 'NXA-990002', slug: 'fixture-rust', dir: 'fixture-rust', title: 'Native Fixture B — Rust Circuit' },
];
const fixtureBytes = new Map();
const manifests = new Map();
for (const fixture of fixtureSpecs) {
  const bytes = await readFile(path.join(gamesRoot, 'tests/fixtures/native-scenes', fixture.dir, 'scene.json'));
  fixtureBytes.set(fixture.id, bytes);
  manifests.set(fixture.id, {
    schemaVersion: 1, packageType: 'native-scene', sceneFormat: 'nexusengine.configured-scene/1',
    engine: { repository: 'LuminaryLabs-Dev/NexusEngine', ref: engineRef },
    id: fixture.id, slug: fixture.slug, version: '0.1.0', entry: 'scene.json', offlineReady: true,
    source: { repository: 'LuminaryLabs-Dev/NexusArcade-Games', ref: baseGamesRef, basePath: `tests/fixtures/native-scenes/${fixture.dir}` },
    files: [{ path: 'scene.json', bytes: bytes.length, sha256: createHash('sha256').update(bytes).digest('hex') }],
  });
}
const legacyBytes = Buffer.from('<!doctype html><title>Legacy fixture</title><main id="legacy-fixture">Legacy iframe path is active</main>');
const legacy = { schemaVersion: 1, id: 'NXA-990003', slug: 'legacy-fixture', version: '0.1.0', entry: 'index.html', offlineReady: true,
  source: { repository: 'LuminaryLabs-Dev/NexusArcade-Games', ref: baseGamesRef, basePath: 'tests/fixtures/legacy' },
  files: [{ path: 'index.html', bytes: legacyBytes.length, sha256: createHash('sha256').update(legacyBytes).digest('hex') }] };
const bad = structuredClone(manifests.get('NXA-990001'));
bad.id = 'NXA-990004'; bad.slug = 'bad-digest'; bad.source.basePath = 'tests/fixtures/bad'; bad.files[0].sha256 = '0'.repeat(64);
manifests.set(legacy.id, legacy); manifests.set(bad.id, bad);
const games = [...fixtureSpecs.map(f => ({ id: f.id, slug: f.slug, title: f.title, version: '0.1.0', genre: 'Test fixture', description: 'Review branch native adapter fixture', controls: ['Arrow keys'], status: 'fixture', featured: false, sortOrder: 1, manifestPath: `registry/games/${f.id}.json` })),
  { id: legacy.id, slug: legacy.slug, title: 'Legacy iframe fixture', version: legacy.version, genre: 'Test fixture', description: 'Legacy package path', controls: [], status: 'fixture', featured: false, sortOrder: 2, manifestPath: `registry/games/${legacy.id}.json` },
  { id: bad.id, slug: bad.slug, title: 'Bad digest fixture', version: bad.version, genre: 'Test fixture', description: 'Integrity rejection fixture', controls: [], status: 'fixture', featured: false, sortOrder: 3, manifestPath: `registry/games/${bad.id}.json` },
].sort((a,b)=>a.id.localeCompare(b.id));

const types = { '.html': 'text/html; charset=utf-8', '.mjs': 'text/javascript; charset=utf-8', '.js': 'text/javascript; charset=utf-8', '.css': 'text/css; charset=utf-8', '.webmanifest': 'application/manifest+json', '.json': 'application/json', '.png': 'image/png', '.ico': 'image/x-icon', '.svg': 'image/svg+xml' };
const server = createServer(async (req, res) => {
  try {
    const pathname = decodeURIComponent(new URL(req.url, 'http://localhost').pathname);
    let relative = pathname === '/' ? '/arcade/index.html' : pathname;
    if (relative.endsWith('/')) relative += 'index.html';
    const full = path.resolve(root, `.${relative}`);
    if (!full.startsWith(`${root}${path.sep}`)) throw new Error('bad path');
    const bytes = await readFile(full);
    res.writeHead(200, { 'content-type': types[path.extname(full)] || 'application/octet-stream', 'cache-control': 'no-store' }); res.end(bytes);
  } catch { res.writeHead(404); res.end('not found'); }
});
await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
const address = server.address();
const browser = await chromium.launch({ executablePath: '/usr/bin/chromium', headless: true, args: ['--no-sandbox', '--enable-webgl', '--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
const context = await browser.newContext();
const errors = [];
const consoleErrors = [];
const page = await context.newPage();
page.on('pageerror', error => errors.push(error.message));
page.on('console', message => { if (message.type() === 'error') consoleErrors.push(`${message.text()} @ ${message.location().url}`); });
await context.route('https://cdn.jsdelivr.net/**', async route => {
  const url = new URL(route.request().url());
  const pathname = url.pathname;
  const header = { 'access-control-allow-origin': '*', 'cache-control': 'no-store' };
  const finish = (body, type) => route.fulfill({ status: 200, body, headers: { ...header, 'content-type': type } });
  if (pathname.includes('/NexusArcade@c7d1ac67063c9950d59a09c51d1cb068c1028652/')) {
    const rel = pathname.split('c7d1ac67063c9950d59a09c51d1cb068c1028652/')[1];
    return finish(await readFile(path.join(runtimeRoot, rel)), rel.endsWith('.mjs') ? 'text/javascript' : 'application/octet-stream');
  }
  if (pathname.includes(`/NexusArcade-Games@${registryRef}/registry/index.json`)) return finish(JSON.stringify({ schemaVersion: 1, registryVersion: '0.2.0', games }), 'application/json');
  if (pathname.includes(`/NexusArcade-Games@${registryRef}/registry/games/`)) {
    const id = pathname.split('/').pop().replace(/\.json$/, '');
    return finish(JSON.stringify(manifests.get(id)), 'application/json');
  }
  if (pathname.includes(`/NexusArcade-Games@${baseGamesRef}/tests/fixtures/native-scenes/fixture-aurora/scene.json`)) return finish(fixtureBytes.get('NXA-990001'), 'application/json');
  if (pathname.includes(`/NexusArcade-Games@${baseGamesRef}/tests/fixtures/native-scenes/fixture-rust/scene.json`)) return finish(fixtureBytes.get('NXA-990002'), 'application/json');
  if (pathname.includes(`/NexusArcade-Games@${baseGamesRef}/tests/fixtures/legacy/index.html`)) return finish(legacyBytes, 'text/html');
  if (pathname.includes(`/NexusArcade-Games@${baseGamesRef}/tests/fixtures/bad/scene.json`)) return finish(fixtureBytes.get('NXA-990001'), 'application/json');
  return route.abort('blockedbyclient');
});

try {
  await page.goto(`http://127.0.0.1:${address.port}/arcade/`, { waitUntil: 'domcontentloaded' });
  await page.locator('.game-card').first().waitFor({ state: 'attached', timeout: 30000 }).catch(async error => { throw new Error(`${error.message}; status=${await page.locator('#library-status').textContent()}; errors=${errors.join('; ')}`); });
  assert.equal(new URL(page.url()).pathname, '/arcade/');
  const button = id => page.locator(`article[data-game-id="${id}"] button`).first();
  const installPlay = async (id) => {
    await button(id).click();
    await page.waitForFunction(id => document.querySelector(`article[data-game-id="${id}"] button`)?.textContent === 'Play', id);
    await button(id).click();
    await page.locator('#player-shell:not([hidden])').waitFor();
  };
  const close = async () => { await page.locator('#close-player').click(); await page.locator('#player-shell[hidden]').waitFor({ state: 'attached' }); };
  await installPlay('NXA-990001');
  await page.locator('#native-scene-host canvas').waitFor();
  assert.equal(await page.locator('#native-scene-host').getAttribute('data-engine-ref'), engineRef);
  assert.equal(await page.locator('#native-scene-host').getAttribute('data-game-id'), 'NXA-990001');
  assert.equal(await page.locator('#native-scene-host canvas').count(), 1);
  const renderedCanvas = await page.locator('#native-scene-host canvas').evaluate(el => ({ width: el.getBoundingClientRect().width, height: el.getBoundingClientRect().height }));
  assert(renderedCanvas.width >= 320 && renderedCanvas.height >= 320, `native canvas has no usable layout: ${JSON.stringify(renderedCanvas)}`);
  await page.keyboard.down('ArrowRight'); await page.waitForTimeout(1200); await page.keyboard.up('ArrowRight');
  const keyA = 'nexus-arcade-native-save:NXA-990001:0.1.0';
  const duringA = await page.evaluate(key => localStorage.getItem(key), keyA);
  assert(duringA, 'first native fixture save was not written');
  await close();
  const savedA = await page.evaluate(key => localStorage.getItem(key), keyA);
  assert.equal(await page.locator('#native-scene-host canvas').count(), 0, 'dispose should remove the first renderer canvas');
  await installPlay('NXA-990002');
  assert.equal(await page.locator('#native-scene-host').getAttribute('data-game-id'), 'NXA-990002');
  assert.equal(await page.locator('#native-scene-host canvas').count(), 1, 'host should contain only the active renderer canvas');
  await page.keyboard.down('ArrowRight'); await page.waitForTimeout(1200); await page.keyboard.up('ArrowRight');
  const keyB = 'nexus-arcade-native-save:NXA-990002:0.1.0';
  const savedB = await page.evaluate(key => localStorage.getItem(key), keyB);
  assert(savedB && savedB !== savedA, 'second game save must be independently stored');
  assert.equal(await page.evaluate(key => localStorage.getItem(key), keyA), savedA, 'inactive first game state changed while B was active');
  await close();
  await button('NXA-990001').click();
  await page.locator('#native-scene-host canvas').waitFor();
  assert.equal(await page.locator('#native-scene-host').getAttribute('data-save-restored'), 'true', 'A was not restored after A/B/A same-document switching');
  assert.equal(new URL(page.url()).pathname, '/arcade/');
  await close();

  await installPlay('NXA-990003');
  await page.locator('#game-frame').waitFor();
  assert.equal(await page.locator('#game-frame').isVisible(), true, 'legacy player iframe path should remain available');
  await page.locator('#game-frame').contentFrame().locator('#legacy-fixture').waitFor();
  assert.equal(await page.locator('#native-scene-host').isVisible(), false);
  await close();

  await button('NXA-990004').click();
  await page.waitForFunction(() => document.querySelector('#library-status')?.textContent.includes('SHA-256 mismatch'));
  assert.equal(await button('NXA-990004').textContent(), 'Install', 'bad package must not activate');
  assert.deepEqual(errors, [], `unhandled browser errors: ${errors.join('; ')}`);
  assert(consoleErrors.some(error => error.includes('SHA-256 mismatch')), 'expected integrity rejection was not logged');
  console.log(JSON.stringify({ result: 'PASS', path: '/arcade/', nativeSwitch: 'A/B/A same page', host: 'one active canvas; previous canvas disposed; renderer recreated for each scene', canvasLayout: renderedCanvas, saves: 'per-NXA/version; restoration observed', legacyIframe: 'verified', badDigest: 'rejected before activation', engineRef, engineBundleSha256: 'c085151744f5403769d9dd2e2bb5b49077be4f3a67898c7ebfe9aa6a8672ac93', evidenceKind: 'real headless Chromium with local scene fixtures and intercepted fixture registry/CDN responses', expectedConsoleMessages: consoleErrors }, null, 2));
} finally {
  await context.close(); await browser.close(); await new Promise(resolve => server.close(resolve));
}
