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

// A crossing writes two notes. Only the first contact in each gap counts.
function stormSong(config){
 let notes,streak=0,falls,shields=0,gain=0,parameter,echo,feedback='',sustain=0;
 const {phrases,lanes}=config;
 const names=lanes.map(l=>l[0]),colors=['#ff6198','#ffd172','#56c9ff'];
 const strip=document.createElement('div');
 strip.style.cssText='position:absolute;top:1.5%;left:50%;transform:translateX(-50%);display:flex;justify-content:center;gap:8px;pointer-events:none;background:#0c112de3;border:1px solid #65809b;padding:.34rem .9rem;border-radius:7px;white-space:nowrap;font:700 clamp(11px,2.25vmin,19px) system-ui';
 const parts=Array.from({length:3},()=>strip.appendChild(document.createElement('span')));
 function paint(){
  for(let i=0;i<2;i++){
   const hide=echo&&notes[0]!=null&&i===1&&notes[1]==null;
   const hit=notes[i]==null?'':notes[i]===parameter[i]?'✓ ':'× ';
   parts[i].textContent=hit+(hide?'Recall':names[parameter[i]])+(i?'':'  ›');
   parts[i].style.color=hide?'#fff':colors[parameter[i]];
  }
  parts[2].textContent='  ×'+(1+streak);parts[2].style.color='#9bffe4';
 }
 return {
  strip,
  reset(){streak=shields=gain=0;feedback='';sustain=0},
  build:()=>['Silk','Guard','Aegis'][shields]+' + '+['Bell','Chorus','Overtone'][gain],
  begin(act){
   const index=act%phrases.length;
   parameter=phrases[(index+Math.floor(act/phrases.length)*3)%phrases.length];
   notes=[null,null];falls=0;echo=(act+1)%config.memoryEvery===0;paint();
  },
  observe(state,playNote){
   if(state.respawns>falls){
    falls=state.respawns;
    if(falls>shields)streak=0;
    feedback=falls>shields?'Splash • chain broken':'Guard saved the chain';
    playNote(155);sustain=performance.now()+950;paint();
   }
   for(let i=0;i<2;i++){
    if(notes[i]!=null)continue;
    const k=lanes.findIndex(l=>state.collected.includes(l[i+1]));
    if(k<0)continue;
    notes[i]=k;
    playNote([392,493.88,587.33][k]);
    paint();
   }
  },
  hint(){
   const lead=performance.now()<sustain?feedback:echo?'Echo • memorize both':'Play';
   return lead+'  '+names[parameter[0]]+' › '+(echo&&notes[0]!=null&&notes[1]==null?'?':names[parameter[1]])+'  ×'+(1+streak);
  },
  award(multiplier){
   const matches=notes.filter((v,i)=>v===parameter[i]).length;
   const perfect=matches===2&&falls<=shields;
   const value=2+matches*2+(perfect?(1+streak)*(2+gain)+(echo?5:0):0);
   streak=perfect?Math.min(3,streak+1):0;
   feedback=(perfect?'Harmony':matches?'Partial':'Crossed')+'  +'+value*multiplier;
   sustain=performance.now()+800;
   return value;
  },
  choose(show,done){
   show('crew','Tune the bells','Guard protects your chain from one more fall per trip. Chorus boosts perfect chords.',
    [[shields?'Aegis':'Guard',()=>{shields++;done()}],[gain?'Overtone':'Chorus',()=>{gain++;done()}]]);
  }
 };
}

// Timed sessions on the pinned native scene player.
function mountRelay(root,scene,mount,report,cabinet=false){
 const config=scene.arcadeSession,lanes=config.lanes;
 const song=config.format==='storm-song/1'?stormSong(config):null;
 const dock=config.format==='dock-freight/1';
 let drops=0,jetty='';
 const menu=document.createElement('section'),bar=document.createElement('button');
 const original=root.style.position;
 root.style.position='relative';
 menu.style.cssText='position:absolute;inset:0;display:grid;place-content:center;justify-items:center;gap:7px;background:#081229bb;color:#ffedce;text-align:center;font:600 clamp(13px,2vmin,19px) system-ui;overflow:auto;padding:12px;z-index:3';
 bar.style.cssText='position:absolute;right:4%;bottom:5%;min-height:44px;border:1px solid #ffd790;border-radius:8px;background:#091932;color:white;padding:8px 18px';
 bar.textContent='Pause';
 let mode,player,active,lease,started,last,act,total,score,fly,spot,choice,items,heading,detail,generation=0,frame,closed=false;
 let audio,sound=true,lastBeat,route,tip='',until=0;
 const clock=n=>[Math.floor(Math.ceil(n)/60),Math.ceil(n)%60].map(x=>String(x).padStart(2,'0')).join(':');
 const build=()=>song?song.build():dock?['Deckhand','Pilot','Captain'][fly]+' + '+['Standard','Broker','Exporter'][spot]:['Apprentice','Fly crew','Head rigger'][fly]+' + '+['Hand','Spot crew','Light master'][spot];
 function chime(hz){
  if(!sound||!window.AudioContext)return;
  try{
   audio??=new AudioContext();if(audio.state==='suspended')audio.resume().catch(()=>{});
   const o=audio.createOscillator(),g=audio.createGain(),t=audio.currentTime;
   o.frequency.value=hz;g.gain.setValueAtTime(.045,t);g.gain.exponentialRampToValueAtTime(.0001,t+.34);o.connect(g);g.connect(audio.destination);o.start();o.stop(t+.35);
  }catch{}
 }
 function tick(){
  const now=performance.now();let dt=(now-last)/1000;last=now;
  if(mode==='title'||mode==='options'||mode==='end'||closed)return;
  if(mode==='paused'||mode==='settings'){
   const use=Math.min(dt,lease);lease-=use;dt-=use;
   if(lease<=0)resume();
  }
  active=Math.max(0,active-dt);
  if(active<=.000001||now-started>=420000){
   active=0;if(mode==='run')player.game.pause();
   show('end',song?(total>=config.target?'Storm virtuoso':'Dawn chorus'):dock?(total>=config.target?'Harbor master':'Shift ended'):total>=config.target?'Standing ovation':'Curtain call',total+' points • '+act+(song?' crossings • ':dock?' loads • ':' acts • ')+build(),[['Restart',start],['Exit to title',title]]);
  }
 }
 function draw(){
  if(closed)return;
  tick();
  const paused=mode==='paused'||mode==='settings';
  const line=paused?'Pause '+clock(lease)+(lease<15?' • resuming soon':'')+'   /   '+clock(active):
   total+' pts  ·  '+score+'/'+scene.settings.goal+'  ·  '+clock(active);
  if(mode==='run'&&active<=60&&lastBeat!==Math.ceil(active)){
   lastBeat=Math.ceil(active);if(lastBeat%3===0)chime(392);
  }
  const hint=song?(active<=60?'DOUBLE · ':'')+song.hint():performance.now()<until?tip:(active<=60?'DOUBLE  ·  ':'')+(dock?lanes[act%3][0]+' +9 · '+jetty:'Call '+lanes[act%3][0]+' +5');
  report(line,mode==='run'?hint:'',mode==='run'?null:{heading,detail,choice,labels:items.map(x=>x[0])});
  frame=requestAnimationFrame(draw);
 }
 function highlight(){
  Array.from(menu.querySelectorAll('button')).forEach((b,i)=>{
   b.style.background=i===choice?'#ffcc66':'#14294a';b.style.color=i===choice?'#10172a':'white';
  });
 }
 function show(next,h,d,rows){
  mode=next;heading=h;detail=d;items=rows;choice=0;bar.hidden=true;
  menu.replaceChildren();menu.style.display='grid';
  const title=document.createElement('strong'),copy=document.createElement('span');
  title.textContent=h;title.style.cssText='color:#ffcc66;font:700 clamp(21px,4vmin,42px) Georgia';
  copy.textContent=d;copy.style.maxWidth='46ch';menu.append(title,copy);
  rows.forEach(([label,fn])=>{
   const b=document.createElement('button');b.textContent=label;b.onclick=fn;
   b.style.cssText='border:1px solid #987d5b;border-radius:8px;min-height:44px;width:min(320px,78vw);font:inherit';
   menu.append(b);
  });highlight();
 }
 function play(){
  mode='run';bar.hidden=false;menu.style.display='none';root.focus();
 }
 function mountAct(){
  const pass=++generation;
  player?.dispose();player=null;root.replaceChildren();score=0;route=new Set();drops=0;jetty='';
  const b={};
  for(const [id,v] of Object.entries(scene.bindings)){
   b[id]={...v};
   if(v.movingPlatform){
    const scale=Math.max(.65,1-.04*act);
    b[id].travelSeconds=v.travelSeconds*scale*(v.collectible?1+spot*.28:1);
    if(!v.collectible)b[id].pauseSeconds=v.pauseSeconds*(1+.32*fly);
   }
   if(!dock&&v.player)b[id].speed=v.speed*(1+.075*fly);
  }
  song?.begin(act);
  const trim=frameHistory();
  player=mount(root,{...scene,bindings:b},state=>{
   if(closed||pass!==generation||mode!=='run')return;
   trim(player?.game);
   if(song)song.observe(state,chime);
   if(dock){
    const boats=Object.keys(b).filter(id=>b[id].movingPlatform);
    const dest=score>=4?boats.find(id=>b[id].travel[2]):boats.find(id=>b[id].travel[0]);
    const axis=score>=4?2:0;
    const distance=Math.abs((state.platforms?.[dest]?.[axis]??10)-(axis===2?1.23:-2.18));
    jetty=(axis===2?'Blue':'Orange')+(distance<.44?' docked':' en route');
    if(state.respawns>drops){
     drops=state.respawns;tip='Overboard • clean bonus lost';until=performance.now()+1350;chime(132);
    }
   }
   if(state.score>score){
    score=state.score;if(!song)chime(440+score*55);
    for(const [label,...ids] of lanes)if(ids.some(x=>state.collected.includes(x)))route.add(label);
   }
   if(state.status==='won'){
    mode='award';
    queueMicrotask(()=>{
     if(pass!==generation||closed||mode!=='award')return;
     tick();if(mode==='end')return;
     const contract=lanes[act%3];
     const called=dock?(act%3===0?score===8:contract.slice(1).every(id=>state.collected.includes(id))):route.has(contract[0]);
     const reward=song?song.award(active<=60?2:1)*(active<=60?2:1):dock?(6+(score-8)*(2+spot*2)+(called?9:0)+(drops?0:4))*(active<=60?2:1):(score*2+(called?5:0)+(score>4?3+spot*2:0))*(active<=60?2:1);
     total+=reward;act++;tip=(dock?'Load ':'Act ')+act+'  +'+reward+(called?(dock?' • contract':' • on cue'):'');until=performance.now()+1800;chime(1046);
     const proceed=()=>{mountAct();play()};
     if(song){
      if(act===2||act===6)song.choose(show,proceed);else proceed();
     }else if(act===1||act===3){
      if(dock)show('crew','Choose your crew','Pilot extends boarding time. Broker adds two points per red crate. Clock runs.',
       [[fly?'Captain':'Pilot',()=>{fly++;proceed()}],[spot?'Exporter':'Broker',()=>{spot++;proceed()}]]);
      else show('crew','Cast your crew','Fly → Rigger: faster cart, longer holds. Spot → Master: slower lights, extra bonus. Clock runs.',
       [[fly?'Head rigger':'Fly crew',()=>{fly++;proceed()}],[spot?'Light master':'Spot crew',()=>{spot++;proceed()}]]);
     }else proceed();
    });
   }
  });
  const controls=root.querySelector('.game-controls');
  if(controls){
   controls.style.cssText='position:absolute;bottom:5%;left:3%;display:flex;gap:4px;touch-action:none';
   for(const b of controls.querySelectorAll('button'))b.style.cssText='min-width:44px;min-height:44px;background:#12213eee;border:1px solid #93c8d5;border-radius:8px;color:white;font-size:18px';
  }
  if(song&&!cabinet)root.append(song.strip);
  root.append(bar,menu);
 }
 function reset(){song?.reset();total=act=fly=spot=score=0;lease=120;active=300;until=lastBeat=0}
 function start(){
  reset();mode='starting';mountAct();last=started=performance.now();chime(523);play();
 }
 function settings(){
  const inRun=mode!=='title'&&mode!=='options';
  show(inRun?'settings':'options','Sound','Cue chimes and final-minute rhythm',[[sound?'Mute chimes':'Enable chimes',()=>{sound=!sound;chime(660);settings()}],['Back',inRun?pauseMenu:title]]);
 }
 function title(){
  reset();mode='title';mountAct();player.game.pause();
  if(song)show('title','Skip Current','Jump from each striped edge. Match Rose (left), Sun (center) or Rain (right), then land on gold. Echo hides note two. Target '+config.target+'.',[['Play',start],['Settings',settings]]);
  else if(dock)show('title','Shift Dock','Take both gold seals north. Ride ferries or walk. Express skips red freight. East needs both pier crates. Target '+config.target+' in five minutes.',[['Play',start],['Settings',settings]]);
  else show('title','Scene Change','Take 4 cues to gold. Left weave • center curtains • right moving lights. Reach '+config.target+' in five minutes.',[['Play',start],['Settings',settings]]);
 }
 function pauseMenu(){show('paused','Intermission',build()+' • '+total+' points',[['Resume',resume],['Settings',settings],['Restart',start],['Exit to title',title]])}
 function resume(){player.game.pause();play()}
 function pause(){
  if(mode!=='run')return;
  tick();if(mode!=='run')return;
  if(lease<=0){tip='Pause time spent';until=performance.now()+1400;return}
  player.game.pause();pauseMenu();
 }
 bar.onclick=pause;
 function key(e){
  if(closed)return;
  const k=e.code;
  if(song&&mode==='run'&&k==='Space')return;
  if(song&&(k==='KeyP'||(cabinet&&k==='KeyR'))){
   e.preventDefault();e.stopImmediatePropagation();
   if(!e.repeat){if(mode==='run')pause();else if(mode==='paused')resume()}
   return;
  }
  if(k==='KeyR')return;
  if(mode==='run'&&!['Space','Enter','Escape'].includes(k))return;
  if(!['Space','Enter','Escape','KeyW','KeyS','KeyA','KeyD','ArrowUp','ArrowDown','ArrowLeft','ArrowRight'].includes(k))return;
  e.preventDefault();e.stopImmediatePropagation();if(e.repeat)return;
  if(mode==='run'){pause();return}
  if(mode==='award'||mode==='starting')return;
  if(k==='Escape'){if(mode==='paused'||mode==='settings')resume();return}
  if(k==='Space'||k==='Enter'){items[choice][1]();return}
  choice=(choice+(['KeyW','KeyA','ArrowLeft','ArrowUp'].includes(k)?-1:1)+items.length)%items.length;highlight();
 }
 window.addEventListener('keydown',key,true);title();draw();
 return {restart:start,dispose(){
  closed=true;generation++;cancelAnimationFrame(frame);window.removeEventListener('keydown',key,true);
  player?.dispose();menu.remove();bar.remove();root.style.position=original;audio?.close().catch(()=>{});
 }};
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
  if((game.id==='NXA-000024' && scene.world?.id==='scene-change' && scene.arcadeSession?.format==='cue-relay/1') || (game.id==='NXA-000022' && scene.world?.id==='shift-dock' && scene.arcadeSession?.format==='dock-freight/1') || (game.id==='NXA-000025' && scene.world?.id==='skip-current' && scene.arcadeSession?.format==='storm-song/1')){
    let relay;
    function start(){
      relay?.dispose();
      relay=mountRelay(view,scene,mountGame,(line,hint)=>{
        const label=line+(hint?'  ·  '+hint:'');
        if(score.textContent!==label)score.textContent=label;
      });
    }
    help.textContent=game.id==='NXA-000025'?'Arrows move • Space jumps • P pauses':'Move with arrows • Space selects or pauses';
    restart.onclick=()=>relay?.restart();
    return {container,start,dispose(){relay?.dispose();container.remove()}};
  }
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
