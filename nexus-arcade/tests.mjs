import assert from "node:assert/strict";
import { readFile, readdir } from "node:fs/promises";
import path from "node:path";
import vm from "node:vm";
import { redirectPage } from "../scripts/build-arcade-routes.mjs";
import {
  LATEST_URL,
  PACKAGE_REF,
  PACKAGE_URL,
  SERVICE_WORKER_PACKAGE_URL,
  hostedGameUrl,
  publicGameUrl,
  trustedThumbnailUrl,
} from "./config.mjs";

const root = path.dirname(new URL(import.meta.url).pathname);
const siteRoot = path.join(root, "..");
const read = (name) => readFile(path.join(root, name), "utf8");
const files = await readdir(root);

assert.deepEqual(files.sort(), ["app.mjs", "art", "library-art.mjs", "library-copy.mjs", "native-scene.mjs", "config.mjs", "index.html", "manifest.webmanifest", "play", "session-service-worker.mjs", "session-storage.mjs", "session-player.mjs", "styles.css", "sw.js", "tests.mjs"].sort());
assert(!files.some((name) => /\.(?:wasm|mp3|wav|ogg|webp|jpe?g|png)$/i.test(name)), "Website route must not contain game assets");

assert.match(PACKAGE_REF, /^[a-f0-9]{40}$/);
assert.equal(PACKAGE_REF, "c7d1ac67063c9950d59a09c51d1cb068c1028652");
assert.equal(PACKAGE_URL, `https://cdn.jsdelivr.net/gh/LuminaryLabs-Dev/NexusArcade@${PACKAGE_REF}/dist/browser/nexus-arcade.mjs`);
assert.equal(SERVICE_WORKER_PACKAGE_URL, `https://cdn.jsdelivr.net/gh/LuminaryLabs-Dev/NexusArcade@${PACKAGE_REF}/dist/browser/service-worker.mjs`);
assert.equal(LATEST_URL, "https://cdn.jsdelivr.net/gh/LuminaryLabs-Dev/NexusArcade-Games@main/registry/latest.json");
assert.equal(hostedGameUrl("blood-maiden"), "https://luminarylabs-dev.github.io/NexusArcade-Games/games/blood-maiden/");
assert.equal(publicGameUrl("wrong-floor"), "https://luminarylabs.dev/nexus-arcade/?game=wrong-floor#library");
assert.throws(() => publicGameUrl("../private"), /Invalid game slug/);
assert.equal(trustedThumbnailUrl(`https://cdn.jsdelivr.net/gh/LuminaryLabs-Dev/NexusArcade-Games@${"a".repeat(40)}/games/bumble-beez/build/cover.png`).includes("bumble-beez"), true);
assert.throws(() => trustedThumbnailUrl("https://cdn.jsdelivr.net/gh/attacker/games@main/cover.png"), /Untrusted/);

const overview = await read("index.html");
assert.match(overview, /href="https:\/\/luminarylabs\.dev\/nexus-arcade\/"/);
assert.doesNotMatch(overview, /href="\/arcade\//);
assert.match(overview, /src="\/nexus-arcade\/app\.mjs\?v=/);
assert.match(overview, /<iframe id="game-frame"[^>]*allow="autoplay; fullscreen; gamepad"[^>]*allowfullscreen><\/iframe>/);
assert.doesNotMatch(overview, /<iframe[^>]*\bsrc=/);
assert(overview.indexOf('id="library"') < overview.indexOf('id="cabinet-showcase"'));

const manifest = JSON.parse(await read("manifest.webmanifest"));
assert.equal(manifest.id, "/nexus-arcade/");
assert.equal(manifest.start_url, "/nexus-arcade/");
assert.equal(manifest.scope, "/nexus-arcade/");

const arcade = await readFile(path.join(siteRoot, "arcade", "index.html"), "utf8");
assert.equal(arcade, redirectPage());
assert.equal(await read("play/index.html"), redirectPage());
const script = arcade.match(/<script>([\s\S]+?)<\/script>/)[1];
for (const [search, hash, expected] of [
  ["", "", "/nexus-arcade/"],
  ["?game=wrong-floor", "", "/nexus-arcade/?game=wrong-floor#library"],
  ["?game=NXA-000010", "", "/nexus-arcade/?game=NXA-000010#library"],
  ["?game=%2F%2Fevil.test", "#library", "/nexus-arcade/#library"],
]) {
  assert.equal(vm.runInNewContext(script, {URLSearchParams, location: {search, hash, replace: value => value}}), expected);
}
const arcadeEntries = await readdir(path.join(siteRoot, "arcade"), { withFileTypes: true });
const routeDirs = arcadeEntries.filter((entry) => entry.isDirectory()).map((entry) => entry.name).sort();
assert(routeDirs.includes("wrong-floor"), "Wrong Floor bookmark alias is missing");
for (const slug of routeDirs) {
  const page = await readFile(path.join(siteRoot, "arcade", slug, "index.html"), "utf8");
  assert.equal(page, redirectPage(slug));
  assert.match(page, /^<!-- generated:arcade-redirect -->/);
  assert(page.includes(`/nexus-arcade/?game=${slug}#library`));
  assert.doesNotMatch(page, /<iframe|app\.mjs|serviceWorker/);
}

const app = await read("app.mjs");
assert.doesNotMatch(app, /PUBLIC_ARCADE_ROUTE/);
assert.match(app, /RUNTIME_SCOPE_PATH = "\/nexus-arcade\/"/);
assert.match(app, /requestedGameSelector/);
assert.match(app, /publicGameUrl\(game\.slug\)/);
assert.match(app, /library\.getManifest\(game\)/);
assert.match(app, /player\.play\(manifest\)/);
assert.match(app, /new arcade\.ArcadePlayer\(frame, \{ scopePath: sessionScope\(RUNTIME_SCOPE_PATH, SESSION_ID\) \}\)/);
assert.match(app, /navigator\.serviceWorker\.register\(SERVICE_WORKER_PATH/);
assert.match(app, /new SessionStorageAdapter\(\{ sessionId: SESSION_ID, scopePath: RUNTIME_SCOPE_PATH \}\)/);
assert.match(app, /await unloadPlayerFrame\(\)/);
assert.doesNotMatch(app, /localStorage\.clear\(/);

const sw = await read("sw.js");
assert.doesNotMatch(sw, /https?:/);
assert(sw.includes("scopePath: '/nexus-arcade/'"));

const legacy = await readFile(path.join(siteRoot, "gemini-arcade.html"), "utf8");
assert.match(legacy, /http-equiv="refresh" content="0;url=\/nexus-arcade\/"/);

console.log(`Nexus Arcade Website contract validation ok: ${routeDirs.length} preserved game bookmarks`);

const native = await read('native-scene.mjs');
assert.match(overview, /"three":"https:\/\/cdn\.jsdelivr\.net\/npm\/three@0\.186\.1\/build\/three\.module\.js"/);
assert.match(native, /nativeEntry\(descriptor,manifest,safePath\)/);
assert.match(native, /crypto\.subtle\.digest\('SHA-256', bytes\)/);
assert.match(native, /expected\.sha256 !== hash/);
assert.match(app, /await prepareScene\(game, manifest, installer\.storage, signal\)/);
assert.match(app, /scenePlayer\.dispose\(\)/);

const session = await read('session-player.mjs');
assert.match(session, /import\(new URL\(scene.session,root\).href\)/);
assert.match(session, /sessionCacheName\(storage.sessionId,manifest\)/);
assert.match(sw, /await sha\(body\) !== row\[2\]/);
assert.match(sw, /await sha\(encoded\) !== digest/);
