import { descriptions } from './library-copy.mjs';
import { art } from './library-art.mjs';
import {SessionStorageAdapter,sessionScope} from './session-storage.mjs?v=20261016-2';
import {
  LATEST_URL,
  PACKAGE_REF,
  PACKAGE_URL,
  REGISTRY_PIN,
  REGISTRY_VERSION,
  publicGameUrl,
  trustedThumbnailUrl,
} from "./config.mjs?v=live-library-1";

const grid = document.querySelector("#game-grid");
const status = document.querySelector("#library-status");

const playerShell = document.querySelector("#player-shell");
const playerTitle = document.querySelector("#player-title");
const frame = document.querySelector("#game-frame");
const newTabButton = document.querySelector("#new-tab-button");
const fullscreenButton = document.querySelector("#fullscreen-button");
const closePlayerButton = document.querySelector("#close-player");

const manifests = new Map();
const installs = new Map();
const CATALOG_STORAGE_KEY = "nexus-arcade-catalog";
const MANIFEST_STORAGE_KEY = "nexus-arcade-manifests";
const SESSION_STORAGE_KEY = "nexus-arcade-session";
const SESSION_ID_PATTERN = /^[a-zA-Z0-9_-]{16,128}$/;
const gameViews = new Map();
const RUNTIME_SCOPE_PATH = "/nexus-arcade/";
const SERVICE_WORKER_PATH = `${RUNTIME_SCOPE_PATH}sw.js?v=arcade-cutover-1`;

function requestedGameSelector() {
  const query = new URLSearchParams(location.search).get("game");
  if (query && /^NXA-[0-9]{6}$/.test(query)) return { gameId: query, slug: null };
  if (query && /^[a-z0-9]+(?:-[a-z0-9]+)*$/.test(query)) return { gameId: null, slug: query };
  return null;
}

const REQUESTED_GAME = requestedGameSelector();
let serviceWorkerReady = false;
let library;
let installer;
let player;
let activeGame = null;
let sessionReleased = false;
const pageRegions = [...document.querySelectorAll(".site-header, main, .site-footer, .extras-rail")];

function currentSessionId() {
  let existing = null;
  try { existing = sessionStorage.getItem(SESSION_STORAGE_KEY); }
  catch { /* A valid in-memory session still permits temporary installs. */ }
  if (SESSION_ID_PATTERN.test(existing || "")) return existing;
  const created = crypto.randomUUID();
  try { sessionStorage.setItem(SESSION_STORAGE_KEY, created); }
  catch { /* Startup reconciliation still removes abandoned caches. */ }
  return created;
}

const SESSION_ID = currentSessionId();

function setStatus(message, state = "ready") {
  status.textContent = message;
  status.dataset.state = state;
  if (artAction) status.classList.toggle("status-visible", state === "error" || installs.size > 0 || !entries.length);
}

function readStored(key, fallback) {
  try { return JSON.parse(localStorage.getItem(key) || "null") || fallback; }
  catch { return fallback; }
}

function writeStored(key, value) {
  try { localStorage.setItem(key, JSON.stringify(value)); }
  catch { /* Storage is optional; verified runtime caches remain authoritative. */ }
}

async function registerServiceWorker() {
  if (!("serviceWorker" in navigator)) return false;
  const registration = await navigator.serviceWorker.register(SERVICE_WORKER_PATH, { type: "module", scope: RUNTIME_SCOPE_PATH });
  const expected = new URL(SERVICE_WORKER_PATH, location.href).href;
  if (navigator.serviceWorker.controller?.scriptURL !== expected) {
    await new Promise((resolve, reject) => {
      const check = () => { if (navigator.serviceWorker.controller?.scriptURL === expected) { cleanup(); resolve(); } };
      const cleanup = () => { clearTimeout(timer); navigator.serviceWorker.removeEventListener('controllerchange', check); };
      const timer = setTimeout(() => { cleanup(); reject(new Error('The game service is updating. Refresh and try again.')); }, 15000);
      navigator.serviceWorker.addEventListener('controllerchange', check);
      check();
    });
  }
  return true;
}

async function manifestFor(game) {
  if (!manifests.has(game.id)) {
    manifests.set(game.id, library.getManifest(game).then((manifest) => {
      const stored = readStored(MANIFEST_STORAGE_KEY, {});
      stored[game.id] = { ref: library.catalogClient.latest.ref, manifest };
      writeStored(MANIFEST_STORAGE_KEY, stored);
      return manifest;
    }).catch((error) => {
      const cached = readStored(MANIFEST_STORAGE_KEY, {})[game.id];
      if (cached?.ref === library.catalogClient.latest.ref && cached.manifest?.version === game.version && cached.manifest.id === game.id && cached.manifest.slug === game.slug) return cached.manifest;
      manifests.delete(game.id);
      throw error;
    }));
  }
  return manifests.get(game.id);
}

function textElement(tag, className, value) {
  const element = document.createElement(tag);
  if (className) element.className = className;
  element.textContent = value;
  return element;
}

function installedVersion(game) {
  return installer.storage.listInstalled()[game.id]?.version === game.version;
}

function syncPrimaryAction(game) {
  const view = gameViews.get(game.id);
  if (!view) return;
  const installed = installedVersion(game);
  view.primary.className = installed ? "play-button" : "install-button";
  view.primary.textContent = installed ? "Play" : "Install";
  view.primary.setAttribute("aria-label", `${view.primary.textContent} ${game.title}`);
  view.progressWrap.hidden = true;
  syncSurface();
  if (!installed) {
    view.progress.value = 0;
    view.progressText.textContent = "0%";
  }
}

let scenePlayer = null;
async function openPlayer(game, manifest, signal) {
  signal.throwIfAborted();
  if (!serviceWorkerReady) throw new Error("The local game service is not ready. Refresh and try again.");
  playerTitle.textContent = game.title;
  if (manifest.entry === 'game.nexus') {
    const {preparePackage,webSession} = await import('./package-player-c88ea08e37fa.mjs');
    const pkg = manifest.files.some(f=>f.path==='main.scene.json')
      ? await preparePackage(game,manifest,path=>installer.storage.url(manifest,path),signal)
      : null;
    const prepared = pkg ? webSession(game,pkg,signal)
      : await (await import('./native-scene.mjs')).prepareScene(game,manifest,installer.storage,signal);
    signal.throwIfAborted();
    scenePlayer = prepared;
    frame.style.display = 'none';
    newTabButton.textContent = 'Open game page';
    playerShell.append(scenePlayer.container);
  }
  const launchPath = scenePlayer ? publicGameUrl(game.slug) : player.play(manifest);
  newTabButton.href = launchPath;
  playerShell.hidden = false;
  for (const region of pageRegions) region.inert = true;
  document.body.style.overflow = "hidden";
  activeGame = { game, manifest };
  historyRecords[game.id] = Date.now();
  writeStored(HISTORY_KEY, historyRecords);
  updateHistory(game.id);
  if (scenePlayer) {
    const current = scenePlayer;
    try { await current.start(); }
    catch (error) {
      if (current !== scenePlayer) return;
      await closePlayer();
      throw error;
    }
  } else closePlayerButton.focus();
}

const stage = document.querySelector('.arcade-stage');
const artAction = document.querySelector('#art-action');
const artVerb = document.querySelector('#art-verb');
const controls = document.querySelector('#record-controls');
const disc = document.querySelector('.record-disc');
const selectionStatus = document.querySelector('#selected-game-status');
const artLayers = [...document.querySelectorAll('.library-backdrop img')];
const motion = matchMedia('(prefers-reduced-motion: reduce)');
const HISTORY_KEY = 'nexus-arcade-last-played-v1';
let historyRecords = readStored(HISTORY_KEY, {});
if (!historyRecords || typeof historyRecords !== 'object' || Array.isArray(historyRecords)) historyRecords = {};
let entries = [], selected = -1, artRequest = 0, currentLayer = 0, rotation = 0;
let copyAnimations = [], installFocus = new Set();
function syncSurface() {
  const entry = entries[selected];
  if (!entry) return;
  const primary = gameViews.get(entry.game.id).primary;
  artAction.disabled = primary.disabled;
  artVerb.textContent = primary.textContent;
  artAction.dataset.action = primary.textContent.toLowerCase();
  artAction.setAttribute('aria-label', primary.getAttribute('aria-label'));
  stage.classList.toggle('art-sharp', installFocus.has(entry.game.id) || installedVersion(entry.game));
}
function updateHistory(gameId) {
  const view = gameViews.get(gameId);
  if (!view) return;
  const n = historyRecords[gameId], date = new Date(n);
  view.last.textContent = typeof n === 'number' && Number.isFinite(date.valueOf())
    ? 'Last played ' + new Intl.DateTimeFormat(undefined, { dateStyle:'medium', timeStyle:'short' }).format(date)
    : 'Not played yet';
}
function selectGame(i, direction = 0) {
  if (!entries.length) return;
  i = (i + entries.length) % entries.length;
  if (selected === i) return;
  for (const a of copyAnimations) a.cancel();
  copyAnimations = [];
  const previous = entries[selected]?.panel;
  for (const e of entries) { e.panel.hidden = true; e.panel.inert = true; }
  selected = i;
  const { game, panel } = entries[i];
  panel.hidden = false;
  panel.inert = false;
  if (previous && !motion.matches && !previous.matches(':focus-within')) {
    previous.hidden = false;
    copyAnimations = [
      previous.animate([{transform:'translateX(0)',opacity:1},{transform:'translateX(-40px)',opacity:0}],{duration:180,easing:'ease-in',fill:'both'}),
      panel.animate([{transform:'translateX(28px)',opacity:0},{transform:'translateX(0)',opacity:1}],{duration:290,delay:65,easing:'cubic-bezier(.18,.74,.19,1)',fill:'both'})
    ];
    const prior = copyAnimations[0];
    prior.finished.then(() => { if (entries[selected]?.panel !== previous) previous.hidden = true; prior.cancel(); }).catch(() => {});
  }
  rotation += direction * 68;
  disc.style.setProperty('--rotation', rotation + 'deg');
  selectionStatus.textContent = game.title + ', game ' + (i+1) + ' of ' + entries.length;
  syncSurface();
  const requested = ++artRequest;
  const nextLayer = 1 - currentLayer;
  const layer = artLayers[nextLayer];
  let artwork = art[game.id];
  try { artwork ||= trustedThumbnailUrl(game.thumbnail); } catch {}
  if (!artwork) { artLayers[currentLayer].classList.remove('is-active'); return; }
  const preload = new Image();
  preload.onload = async () => {
    try { await preload.decode(); } catch {}
    if (requested !== artRequest) return;
    layer.hidden = false;
    layer.src = artwork;
    artLayers[currentLayer].classList.remove('is-active');
    layer.classList.add('is-active');
    currentLayer = nextLayer;
  };
  preload.onerror = () => { if (requested === artRequest) artLayers[currentLayer].classList.remove('is-active'); };
  preload.src = artwork;
}
function installWheel(games) {
  entries = games.map(game => ({game,panel:renderGame(game)}));
  grid.replaceChildren(...entries.map(e => e.panel));
  controls.hidden = entries.length < 2;
  selectGame(0);
}
const browse = delta => selectGame(selected + delta, delta);
for (const [id,delta] of [['wheel-prev',-1],['wheel-next',1],['dial-prev',-1],['dial-next',1]]) {
  document.querySelector('#'+id).addEventListener('click',() => browse(delta));
}
stage.addEventListener('keydown', e => {
  if (entries.length < 2 || e.altKey || e.ctrlKey || e.metaKey) return;
  if (e.key === 'ArrowLeft' || e.key === 'ArrowRight') {
    e.preventDefault();
    browse(e.key === 'ArrowRight' ? 1 : -1);
  }
  if (e.key === 'Home' || e.key === 'End') {
    e.preventDefault();
    selectGame(e.key === 'Home' ? 0 : entries.length-1, e.key === 'Home' ? -1 : 1);
  }
});
let touchStart, ignoreClickUntil=0;
artAction.addEventListener('pointerdown', e => { if(e.pointerType==='touch') touchStart={x:e.clientX,y:e.clientY}; });
artAction.addEventListener('pointercancel',()=>{touchStart=null;});
artAction.addEventListener('pointerup', e => {
  if (!touchStart) return;
  const x=e.clientX-touchStart.x, y=e.clientY-touchStart.y;
  touchStart=null;
  if(Math.abs(x)>42 && Math.abs(x)>Math.abs(y)*1.35){
    ignoreClickUntil=performance.now()+550;
    browse(x<0?1:-1);
  }
});
artAction.addEventListener('click', () => {
  if (performance.now()<ignoreClickUntil) return;
  const entry = entries[selected];
  if (!entry) return;
  if (!installedVersion(entry.game)) {installFocus.add(entry.game.id);syncSurface();}
  gameViews.get(entry.game.id)?.primary.click();
});
function renderGame(game) {
  const article = document.createElement("article");
  article.className = "game-card";
  article.id = 'game-card-' + game.id;
  article.dataset.gameId = game.id;
  const body = document.createElement("div");
  body.className = "game-body";
  body.append(textElement("h2", "", game.title));
  body.append(textElement("p", "game-description", descriptions[game.id] || game.description || "Play this game in Nexus Arcade. Choose Install when you’re ready."));
  const last = textElement('p', 'last-played', '');
  last.className = "last-played arcade-sr-only";
  body.append(last);
  const actions = document.createElement("div");
  actions.className = "card-actions";
  const primary = document.createElement("button");
  primary.type = "button";
  primary.className = installedVersion(game) ? "play-button" : "install-button";
  primary.textContent = installedVersion(game) ? "Play" : "Install";
  primary.setAttribute("aria-label", `${primary.textContent} ${game.title}`);
  primary.hidden = true;
  primary.tabIndex = -1;
  actions.append(primary);
  if (REQUESTED_GAME) {
    const all = textElement('a','hosted-link','All games');
    all.href = '/nexus-arcade/#library';
    actions.append(all);
  }
  const progressWrap = document.createElement("div");
  progressWrap.className = "progress-wrap";
  progressWrap.hidden = true;
  const progress = document.createElement("progress");
  progress.setAttribute("aria-label", `Installing ${game.title}`);
  progress.max = 100;
  progress.value = 0;
  const progressText = textElement("span", "", "0%");
  progressWrap.append(progress, progressText);
  actions.append(progressWrap);
  body.append(actions);
  article.append(body);
  gameViews.set(game.id, { primary, progressWrap, progress, progressText, last });
  updateHistory(game.id);

  primary.addEventListener("click", async () => {
    const active = installs.get(game.id);
    if (active) {
      active.abort(new DOMException("Install cancelled", "AbortError"));
      return;
    }
    if (installs.size) { setStatus("Another game is installing. Wait for it to finish or cancel it first."); return; }
    primary.disabled = true;
    syncSurface();
    const pending = new AbortController();
    installs.set(game.id, pending);
    try {
      const manifest = await manifestFor(game);
      if (installedVersion(game)) {
        await openPlayer(game, manifest, pending.signal);
        return;
      }
      const controller = pending;
      installs.set(game.id, controller);
      primary.disabled = false;
      primary.textContent = "Cancel";
      primary.setAttribute("aria-label", `Cancel installing ${game.title}`);
      syncSurface();
      progressWrap.hidden = false;
      setStatus(`Installing ${game.title}… files are verified before activation.`);
      await installer.install(manifest, (update) => {
        progress.value = update.percent;
        progressText.textContent = `${update.percent.toFixed(0)}%`;
        setStatus(`Installing ${game.title}: ${update.completedFiles}/${update.totalFiles} files · ${update.percent.toFixed(0)}%`);
      }, { signal: controller.signal });
      syncPrimaryAction(game);
      setStatus(`${game.title} ${game.version} is verified and ready. Press Play to launch.`);
    } catch (error) {
      if (error.name !== "AbortError") console.error("[nexus-arcade] install failed", error);
      progressWrap.hidden = true;
      syncPrimaryAction(game);
      installFocus.delete(game.id);
      syncSurface();
      setStatus(error.name === "AbortError" ? `${game.title} installation cancelled. No partial version was activated.` : `${game.title} was not installed: ${error.message}`, error.name === "AbortError" ? "ready" : "error");
    } finally {
      installs.delete(game.id);
      status.classList.toggle("status-visible", status.dataset.state === "error" || installs.size > 0);
      primary.disabled = false;
      syncSurface();
    }
  });
  return article;
}

async function initialize() {
  try {
    serviceWorkerReady = await registerServiceWorker();
    const arcade = await import(PACKAGE_URL);
    document.documentElement.dataset.packageRef = PACKAGE_REF;
    // Read the small mutable pointer directly. Immutable assets prefer the pinned CDN.
    const browserFetch = async (input, init) => {
      if (input !== LATEST_URL) {
        // Preserve the commit and path on CDN failure. BrowserInstaller still
        // checks every byte count and digest against the installed manifest.
        const file = /^https:\/\/cdn\.jsdelivr\.net\/gh\/LuminaryLabs-Dev\/NexusArcade-Games@([a-f0-9]{40})\/(registry\/(?:index|games\/NXA-\d{6})\.json|games\/[a-z0-9-]+\/build\/(?:[\w-][\w.-]*\/)*[\w-][\w.-]*)$/.exec(String(input));
        if (!file) return fetch(input, init);
        try {
          const result = await fetch(input, init);
          if (result.ok || ![403,404,502,503,504].includes(result.status)) return result;
        } catch (error) {
          if (init?.signal?.aborted || error.name === 'AbortError') throw error;
        }
        return fetch('https://raw.githubusercontent.com/LuminaryLabs-Dev/NexusArcade-Games/'+file[1]+'/'+file[2], init);
      }
      return fetch('https://raw.githubusercontent.com/LuminaryLabs-Dev/NexusArcade-Games/main/registry/latest.json',
        { ...init, cache: 'no-store', signal: AbortSignal.timeout(6000) });
    };
    const openLibrary = (pin = {}) => new arcade.ArcadeLibrary({
      latestUrl: LATEST_URL, fetchImpl: browserFetch, ...pin
    });
    library = openLibrary();
    installer = new arcade.BrowserInstaller({
      fetchImpl: browserFetch,
      sessionId: SESSION_ID,
      storage: new SessionStorageAdapter({ sessionId: SESSION_ID, scopePath: RUNTIME_SCOPE_PATH }),
    });
    await installer.storage.reconcile();
    player = new arcade.ArcadePlayer(frame, { scopePath: sessionScope(RUNTIME_SCOPE_PATH, SESSION_ID) });
    let games;
    let catalogFromCache = false;
    let catalogVersion = REGISTRY_VERSION || "cached";
    try {
      const catalog = await library.load();
      games = catalog.filter(game => ['index.html','game.nexus'].includes(game.entry ?? 'index.html'));
      if (!games.length) throw new Error('No browser titles in the registry');
      const { ref, registryVersion } = library.catalogClient.latest;
      catalogVersion = registryVersion;
      writeStored(CATALOG_STORAGE_KEY, { ref, registryVersion, games });
    } catch (error) {
      const cached = readStored(CATALOG_STORAGE_KEY, null);
      if (cached?.games?.length && /^[a-f0-9]{40}$/.test(cached.ref)) {
        games = cached.games;
        catalogVersion = cached.registryVersion;
        library.catalogClient.latest = { ref: cached.ref, registryVersion: catalogVersion };
      } else {
        library = openLibrary({ registryRef: REGISTRY_PIN, registryVersion: REGISTRY_VERSION });
        games = (await library.load()).filter(game => ['index.html','game.nexus'].includes(game.entry ?? 'index.html'));
      }
      catalogFromCache = true;
      setStatus(`${games.length} games from the last verified catalog. Live refresh unavailable.`);
    }
    library.games = games;
    document.documentElement.dataset.registryRef = library.catalogClient.latest.ref;
    const visibleGames = REQUESTED_GAME
      ? games.filter((game) => REQUESTED_GAME.gameId ? game.id === REQUESTED_GAME.gameId : game.slug === REQUESTED_GAME.slug)
      : games;
    if (REQUESTED_GAME && !visibleGames.length) {
      const requested = REQUESTED_GAME.gameId || REQUESTED_GAME.slug;
  
      setStatus(`Game "${requested}" is not in the public NexusArcade registry.`, "error");
      const browse = textElement("a", "", "Browse all games");
      browse.href = "/nexus-arcade/#library";
      grid.replaceChildren(browse);
      return;
    }

    installWheel(visibleGames);
    if (REQUESTED_GAME) {
      const game = visibleGames[0];
      document.title = `${game.title} — Nexus Arcade — Luminary Labs`;
      if (!catalogFromCache) setStatus(`${game.title} v${game.version} loaded from registry ${catalogVersion}. Nothing downloads until you choose Install.`);
    } else if (!catalogFromCache) {
      setStatus("Game files download only when you choose Install.");
    }
  } catch (error) {
    console.error("[nexus-arcade] initialization failed", error);
    setStatus(`The public registry could not load: ${error.message}`, "error");
    grid.replaceChildren(textElement("p", "", "Refresh when the registry connection is restored to install and play."));
  }
}

fullscreenButton.addEventListener("click", () => (scenePlayer?.container || frame).requestFullscreen?.());
async function unloadPlayerFrame() {
  if (!frame.getAttribute("src") || frame.getAttribute("src") === "about:blank") return;
  const unloaded = new Promise((resolve) => {
    const timer = setTimeout(resolve, 1500);
    frame.addEventListener("load", () => { clearTimeout(timer); resolve(); }, { once: true });
  });
  frame.src = "about:blank";
  await unloaded;
}

async function closePlayer() {
  const closing = activeGame;
  if (scenePlayer) {
    scenePlayer.dispose();
    scenePlayer = null;
    frame.style.removeProperty('display');
    newTabButton.textContent = 'Open in new tab';
  }
  playerShell.hidden = true;
  for (const region of pageRegions) region.inert = false;
  document.body.style.overflow = "";
  await unloadPlayerFrame();
  activeGame = null;
  if (!closing) return;
  // Keep this session alive for a game opened in another tab. Reclaimed on exit
  // only when the service worker can establish there are no remaining clients.
  syncPrimaryAction(closing.game);
  const i = entries.findIndex(e => e.game.id === closing.game.id);
  if (i >= 0) selectGame(i);
  syncSurface();
  artAction.focus({ preventScroll: true });
  setStatus(`${closing.game.title} closed. Verified files remain for this tab; saved game data was kept.`);
}

closePlayerButton.addEventListener("click", () => {
  closePlayer().catch((error) => {
    console.error("[nexus-arcade] cleanup failed", error);
    setStatus(`The player could not finish closing: ${error.message}`, "error");
  });
});

function releaseCurrentSession() {
  scenePlayer?.dispose();
  if (sessionReleased || !installer) return;
  sessionReleased = true;
  for (const controller of installs.values()) controller.abort(new DOMException("Arcade session ended", "AbortError"));
  frame.src = "about:blank";
  const games = installer.storage.releaseSessionMetadata(SESSION_ID);
  navigator.serviceWorker.controller?.postMessage({
    type: "NEXUS_ARCADE_COLLECT_UNUSED_SESSIONS",
    departing: true,
    sessionId: SESSION_ID,
    games,
  });
}

window.addEventListener("pagehide", releaseCurrentSession);
window.addEventListener("pageshow", (event) => {
  if (event.persisted) location.reload();
});

initialize();


const cabinetJump = document.querySelector('.cabinet-jump');
cabinetJump.addEventListener('click', e => {
  if (e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
  const cabinet = document.querySelector('#cabinet-showcase');
  if (!cabinet) return;
  e.preventDefault();
  if (location.hash !== '#cabinet-showcase') history.pushState(null, '', '#cabinet-showcase');
  cabinet.scrollIntoView({ block:'start', behavior:motion.matches ? 'instant' : 'smooth' });
  cabinet.querySelector('h2')?.focus({preventScroll:true});
});
