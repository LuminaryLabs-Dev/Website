import {safePath} from './session-storage.mjs?v=20261016-2';
const consoleRoot = 'https://cdn.jsdelivr.net/gh/LuminaryLabs-Dev/NexusArcade@13fcb7cb066992de7e8f946b6db6d6a3c54daf88/console/';

// Pinned configured-scene assigns move-N and contact-N once per increasing
// frame. Keep the newest eight frames plus every non-frame operation.
// Restore the current snapshot without advancing the simulation clock.
function frameHistory() {
  let ticks = 0, disabled = false;
  return game => {
    if (disabled || ++ticks % 48 !== 0 || !game?.getSnapshot || !game.loadSnapshot) return;
    try {
      const snap = game.getSnapshot();
      if (snap.schema !== 'nexusengine.configured-scene-snapshot/1' ||
          !Number.isSafeInteger(snap.frame) || snap.frame < 48) return;
      let changed = false;
      for (const [domain, pattern] of [['actionLocomotion', /^move-([1-9][0-9]*)$/], ['worldContact', /^contact-([1-9][0-9]*)$/]]) {
        const receipts = snap.apis?.[domain]?.operationReceipts;
        if (!receipts) continue;
        for (const id of Object.keys(receipts)) {
          const match = pattern.exec(id);
          if (match && Number(match[1]) <= snap.frame - 8) {
            delete receipts[id];
            changed = true;
          }
        }
      }
      if (changed) game.loadSnapshot(snap);
    } catch (error) {
      disabled = true;
      console.warn('Frame history retained', error);
    }
  };
}

export async function prepareScene(game, manifest, storage, signal) {
  if (manifest.entry !== 'game.nexus' || manifest.id !== game.id || manifest.version !== game.version ||
      manifest.source.repository !== 'LuminaryLabs-Dev/NexusArcade-Games' ||
      manifest.source.basePath !== 'games/'+game.slug+'/build') throw Error('Unexpected scene package');
  if(game.id==='NXA-000012'&&game.version==='0.2.2')return (await import('./session-player.mjs')).prepareSession(manifest,storage,signal);
  async function read(path) {
    const expected = manifest.files.find(f => f.path === safePath(path));
    if (!expected) throw Error('Scene is absent from the manifest');
    const response = await fetch(storage.url(manifest, path), {cache:'no-store'});
    const bytes = await response.arrayBuffer();
    const hash = Array.from(new Uint8Array(await crypto.subtle.digest('SHA-256', bytes)), b => b.toString(16).padStart(2,'0')).join('');
    if (!response.ok || response.headers.get('X-Nexus-Arcade-Integrity') !== hash ||
        expected.sha256 !== hash || expected.bytes !== bytes.byteLength) throw Error('Installed scene integrity check failed');
    return JSON.parse(new TextDecoder().decode(bytes));
  }
  const {nativeData, nativeEntry} = await import(consoleRoot+'catalog.mjs');
  const descriptor = await read(manifest.entry);
  const scene = nativeData(await read(nativeEntry(descriptor,manifest,safePath)));
  const {mountGame,gameMessage} = await import(consoleRoot+'native-player.mjs');
  const container = document.createElement('section');
  container.style.cssText = 'display:grid;grid-template-rows:auto minmax(0,1fr);min-height:0;color:#e8f7ff;background:#0b1629';
  const toolbar = document.createElement('div');
  toolbar.style.cssText = 'display:flex;align-items:center;justify-content:space-between;gap:1rem;padding:.5rem 1rem;font:14px system-ui;flex-wrap:wrap';
  const help = document.createElement('span');
  help.textContent = (game.controls || []).join(' · ');
  const score = document.createElement('output');
  const restart = document.createElement('button');
  restart.id='restart-play';
  restart.textContent='Restart';
  restart.style.cssText='padding:.55rem 1rem;cursor:pointer;background:#83f3cd;color:#102436;border:0;border-radius:.4rem';
  const view = document.createElement('div');
  view.tabIndex=0;
  view.setAttribute('aria-label',game.title);
  view.style.cssText='min-height:0;overflow:hidden;position:relative';
  toolbar.append(help,score,restart);
  container.append(toolbar,view);
  let instance;
  function start(){
    instance?.dispose();
    view.replaceChildren();
    const trim = ((game.id === 'NXA-000023' && scene.world?.id === 'counterweight') ||
      (game.id === 'NXA-000021' && scene.world?.id === 'mail-hook')) ? frameHistory() : null;
    instance=mountGame(view,scene,state=>{
      trim?.(instance?.game);
      const message=gameMessage(state);
      if(score.textContent!==message)score.textContent=message;
    });
    const controls=view.querySelector('.game-controls');
    if (controls) {
      controls.style.cssText='position:absolute;bottom:4%;left:3%;display:flex;gap:5px;touch-action:none';
      for (const button of controls.querySelectorAll('button')) {
        button.style.cssText='min-width:44px;min-height:44px;touch-action:none;font:700 18px system-ui;background:#152c45df;color:white;border:1px solid #7797a8;border-radius:9px';
      }
    }
    view.focus();
  }
  restart.onclick=start;
  return {container,start,dispose(){instance?.dispose();instance=null;container.remove();}};
}
