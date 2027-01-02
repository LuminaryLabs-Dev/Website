/* WOVEN — playable physical-object interaction controller (no dependencies). */
(function () {
'use strict';
const {Renderer} = window.WovenEngine;
const PALETTE = [
 {name:'Madder red',hex:'#b76a63', light:'#e5a2a0'},
 {name:'Harvest gold',hex:'#d0ac67', light:'#efd59c'},
 {name:'River blue',hex:'#567a91',light:'#a6c3cb'},
 {name:'Thistle',hex:'#ae8dac',light:'#dbc2d6'},
 {name:'Sage',hex:'#839d81',light:'#bed0b5'},
 {name:'Unbleached linen',hex:'#e3dac2',light:'#f4ede0'}
];
const WEAVES = {
 plain:{name:'Plain weave',index:0,sequence:[0,1],lifts:[[0,2],[1,3]],title:'Over, under, over',description:'On each pick, the two warp groups trade places. Every weft crosses over one group and under the other, making a strong, balanced fabric.'},
 twill:{name:'2/2 twill',index:1,sequence:[0,1,2,3],lifts:[[0,1],[1,2],[2,3],[3,0]],title:'The shifting diagonal',description:'Each pick raises two neighboring shafts. Moving the raised pair creates the characteristic twill diagonal, with longer warp and weft floats.'},
 basket:{name:'2×2 basket',index:2,sequence:[0,0,1,1],lifts:[[0],[1]],title:'Threads in pairs',description:'Two adjacent warp threads act together, and two successive weft picks repeat the same shed. This creates a checkerboard of paired crossings.'}
};
const $=sel=>document.querySelector(sel);
const canvas=$('#scene'),overlay=$('#targets'),toast=$('#toast'),dialog=$('#dialog'),bubble=$('#bubble'),helpBtn=$('#helpBtn');
const title=$('#dialogTitle'),body=$('#dialogBody'),actions=$('#dialogActions');
let r;
try { r=new Renderer(canvas); } catch(err) {
 console.error(err); $('#loading').hidden=true; dialog.hidden=true;
 const fatal=$('#fatal');fatal.hidden=false;fatal.textContent='The 3D loom could not start. WebGL 2 is required for this view. Try a current desktop browser with graphics acceleration enabled.';
 const retry=document.createElement('button');retry.type='button';retry.textContent='Try again';retry.addEventListener('click',()=>window.location.reload());fatal.append(retry);retry.focus?.();return;
}
const FX=window.WovenAttention ? new window.WovenAttention.Attention($('#glimmer'),r):{burst(){},update(){},suspend(){}};
const SFX=window.WovenSound ? new window.WovenSound.SoundBank() : {play(){return false},muted:false,toggleMuted(){this.muted=!this.muted;return this.muted}};
const infoPanel=$('#infoPanel'),infoTitle=$('#infoTitle'),infoText=$('#infoText'),infoClose=$('#infoClose');
const swatchDock=$('#swatchDock'),swatchThumbnail=$('#swatchThumbnail'),swatchName=$('#swatchName'),swatchProgress=$('#swatchProgress'),swatchOpen=$('#swatchOpen'),swatchHide=$('#swatchHide'),marksLayer=$('#patternMarks');
const actionDock=$('#actionDock'),nextAction=$('#nextAction'),actionContext=$('#actionContext'),actionHint=$('#actionHint');
const soundBtn=$('#soundBtn'),resetViewBtn=$('#resetViewBtn');
function syncSoundControl(){soundBtn.textContent=SFX.muted?'Sound off':'Sound on';soundBtn.setAttribute('aria-pressed',String(!SFX.muted));}
function toggleSound(){SFX.toggleMuted();syncSoundControl();}
const clearBtn=$('#clearLoom'),clueBtn=$('#clueBtn'),cluePanel=$('#cluePanel'),clueText=$('#clueText'),clueClose=$('#clueClose'),shuttleBtn=$('#shuttleBtn'),beaterBtn=$('#beaterBtn');
const PLUCK_INTERVAL_MS=5000;
const workshopBtn=$('#workshopBtn'),orderDock=$('#orderDock'),orderName=$('#orderName'),orderProgress=$('#orderProgress'),orderGoal=$('#orderGoal'),orderRhythm=$('#orderRhythm'),orderBands=$('#orderBands'),orderYarns=$('#orderYarns'),orderYarnLabel=$('#orderYarnLabel'),repeatBand=$('#repeatBand'),pedalControls=$('#pedalControls');
const ORDERS={
 plain:{name:'A place at the table',object:'table runner sample',intro:'A family is setting a new table. Create a balanced striped sample with two yarns of your choice.',lesson:'Plain weave alternates the two sheds. The frequent interlacing forms a balanced fabric.',recipe:'Four bands: A · B · A · B',rhythm:'Alternate the two treadles.',layout:[0,1,0,1],milestones:['Alternating threads lock the first stripe.','Contrasting yarn reveals the stripe boundary.','The first color returns to establish a rhythm.']},
 twill:{name:'The maker’s apron',object:'apron fabric sample',intro:'A maker wants a diagonal pattern for an apron. Experiment with four different yarns.',lesson:'In 2/2 twill, the raised pair shifts each pick. Look for diagonal ribs and longer thread floats.',recipe:'Four bands: A · B · C · D',rhythm:'Cycle through all four treadles in order.',layout:[0,1,2,3],milestones:['The raised pair shifts into a diagonal.','The diagonal continues across a new yarn color.','Longer floats remain visible across the bands.']},
 basket:{name:'The market basket',object:'basket-weave cloth sample',intro:'A market stall needs a cloth with a paired structure. Design a mirrored sample using two yarns.',lesson:'In basket weave, pairs of threads act together. Two consecutive picks use the same shed before switching.',recipe:'Four bands: A · B · B · A',rhythm:'Use each of the first two treadles twice before switching.',layout:[0,1,1,0],milestones:['Paired crossings form larger woven blocks.','The contrasting band makes the paired structure easier to see.','The middle bands match; return to your first color for symmetry.']}
};
const CHAPTERS=['plain','twill','basket'];
const STORY={
 plain:{title:'I · The table',scene:'Morning. Alex is preparing a meal in a new Manchester home.',mission:'Choose the closest alternating crossings.',riddle:'Look for single thread alternations.',reward:'The table has its first sample. A friend arrives.'},
 twill:{title:'II · The apron',scene:'Midday. Alex’s friend needs an apron for the kitchen.',mission:'Find the diagonal weave. Choose four different yarns.',riddle:'A raised pair shifts each row.',reward:'The apron sample is ready. Time to visit the market.'},
 basket:{title:'III · The market',scene:'Afternoon. Bread awaits at the market. Alex needs a basket cloth.',mission:'Find paired crossings. Mirror two colors.',riddle:'Two threads and two rows form each block.',reward:'Three samples, one shared meal. Alex heads home.'}
};
const TIMES={plain:'Morning',twill:'Midday',basket:'Afternoon'};
let pendingCommission=null;
const commissionSlip=$('#commissionSlip'),commissionTime=$('#commissionTime'),commissionTitle=$('#commissionTitle'),commissionMission=$('#commissionMission');
function updateCommission(){
 const key=pendingCommission||nextChapter();
 commissionSlip.hidden=!dialog.hidden||(!pendingCommission&&orderRunning())||!key;
 if(key){commissionTime.textContent=TIMES[key];commissionTitle.textContent=STORY[key].title;commissionMission.textContent=pendingCommission?STORY[key].mission:'Read commission';}
 const chapter=orderRunning()?order.key:key;
 $('#loomStage').dataset.time=chapter?TIMES[chapter]:'Evening';
 r.dayTarget=chapter?CHAPTERS.indexOf(chapter):CHAPTERS.length;
}
function openCommission(){if(S.anim.length){recoverAction();return;}const key=pendingCommission||nextChapter();if(orderRunning()&&!pendingCommission){showOrders();return;}if(key)showChapter(key);else showEnding();}
function selectCommissionPattern(key){
 if(!pendingCommission)return false;
 const target=pendingCommission;
 if(key!==target){SFX.play('inspect');toastMsg('Compare the crossings.');announce('Compare the crossings.');return true;}
 pendingCommission=null;confirmOrder(key);
 if(dialog.hidden)FX.burst(definitions.find(d=>d.id==='sample_'+key).name,9);
 return true;
}
function chapterUnlocked(key){const i=CHAPTERS.indexOf(key);return i>=0&&(!!orderJournal[key]||CHAPTERS.slice(0,i).every(k=>!!orderJournal[k]));}
function nextChapter(){return CHAPTERS.find(k=>!orderJournal[k])||null;}
const ORDER_KEY='woven-loom-v13-workshop-orders';
const orderJournal={};let order=null;
const orderYarnButtons=[],orderPedals=[],orderBandMarks=[];
function orderRunning(){return !!order && S.pick<16;}
function orderBand(){return Math.min(3,Math.floor(S.pick/4));}
function validOrderRows(key,rows){
 if(!ORDERS[key]||!cleanRows(rows))return false;
 const chosen={};for(let band=0;band<4;band++){
  const col=rows[band*4],slot=ORDERS[key].layout[band];
  if(rows.slice(band*4,band*4+4).some(c=>c!==col))return false;
  if(slot in chosen){if(chosen[slot]!==col)return false;}
  else {if(Object.values(chosen).includes(col))return false;chosen[slot]=col;}
 }return true;
}
function restoreOrders(){try{const data=JSON.parse(window.localStorage?.getItem(ORDER_KEY)||'null');if(data?.version!==1)return;
 for(const key of Object.keys(ORDERS)){const item=data.orders?.[key];if(!item||!validOrderRows(key,item.rows))continue;
  const counts=[item.independent,item.assisted,item.repeated];if(!counts.every(n=>Number.isInteger(n)&&n>=0&&n<=16)||counts.reduce((a,b)=>a+b,0)!==16)continue;
  orderJournal[key]={rows:item.rows.slice(),independent:counts[0],assisted:counts[1],repeated:counts[2]};}
 }catch(_){} }
restoreOrders();
function saveOrders(){try{window.localStorage?.setItem(ORDER_KEY,JSON.stringify({version:1,orders:orderJournal}));}catch(_){} }
function orderRule(){
 const band=orderBand(),slot=ORDERS[order.key].layout[band],past={};
 for(let i=0;i<band;i++)past[ORDERS[order.key].layout[i]]=S.rows[i*4];
 if(S.pick%4!==0){const c=S.rows[band*4];return {colors:[c],text:'Keep '+PALETTE[c].name+' for this band.'};}
 if(slot in past){const c=past[slot];return {colors:[c],text:'Return to '+PALETTE[c].name+' to complete your design.'};}
 const colors=PALETTE.map((_,i)=>i).filter(i=>!Object.values(past).includes(i));
 return {colors,text:band===0?'Choose your first yarn.':'Choose a new, contrasting yarn.'};
}
function orderColorReady(){return !orderRunning() || (order.chosenBand===orderBand() && orderRule().colors.includes(S.selected));}
function orderColorPrompt(){const msg=tutorial.active?orderRule().text:order.chosenBand!==orderBand()?'Choose a yarn.':'Compare your bands.';toastMsg(msg);announce(msg);}
function initOrderControls(){
 for(let i=0;i<4;i++){const b=document.createElement('span');b.className='orderBand';orderBands.append(b);orderBandMarks.push(b);
  const pedal=document.createElement('button');pedal.type='button';pedal.textContent=String(i+1);const key=document.createElement('kbd');key.textContent=['Q','W','E','R'][i];key.setAttribute('aria-hidden','true');pedal.append(key);pedal.setAttribute('title','Keyboard '+['Q','W','E','R'][i]);pedal.setAttribute('aria-label','Press treadle '+(i+1));pedal.addEventListener('click',()=>{if(dialog.hidden){closeInfo();pressTreadle(i);}});pedalControls.append(pedal);orderPedals.push(pedal);}
 for(let i=0;i<PALETTE.length;i++){const b=document.createElement('button');b.type='button';b.className='orderYarn';const chip=document.createElement('span');chip.className='yarnChip';chip.style.background=PALETTE[i].hex;chip.setAttribute('aria-hidden','true');const label=document.createElement('span');label.className='yarnLabel';label.textContent=PALETTE[i].name;b.append(chip,label);b.setAttribute('title',PALETTE[i].name);b.setAttribute('aria-label','Select '+PALETTE[i].name);b.addEventListener('click',()=>{if(dialog.hidden)chooseYarn(i);});orderYarns.append(b);orderYarnButtons.push(b);}
}
function canRepeat(){return orderRunning()&&!order.repeatEnd&&!S.anim.length&&S.phase==='treadle'&&S.pick%4!==0&&S.pick>=WEAVES[order.key].sequence.length&&orderColorReady();}
function updateOrderDock(){
 const active=orderRunning(),show=active&&S.started&&dialog.hidden&&!pendingCommission,busy=S.anim.length>0;
 workshopBtn.hidden=!dialog.hidden;workshopBtn.textContent='Journal';updateCommission();
 clearBtn.hidden=!S.started||!dialog.hidden;clueBtn.hidden=!dialog.hidden||(!pendingCommission&&(!S.started||S.phase==='complete'));clueBtn.textContent=clueLevel===1&&clueState===currentClueState()?'Show me':'Clue';
 orderDock.hidden=!show;pedalControls.hidden=!S.started||!dialog.hidden||!controlsVisible;
 orderPedals.forEach((b,i)=>{b.disabled=busy||!!order?.repeatEnd;b.classList.toggle('clued',!!explicitClueTarget()&&explicitClueTarget()==='treadle'+i);});
 shuttleBtn.disabled=beaterBtn.disabled=busy||!!order?.repeatEnd;
 if(!active){repeatBand.hidden=true;return;}
 const band=orderBand();
 orderName.textContent=STORY[order.key].title;orderProgress.textContent=`${S.pick}/16`;
 orderGoal.textContent=ORDERS[order.key].recipe;
 orderRhythm.textContent=STORY[order.key].mission;
 orderYarnLabel.textContent=PALETTE[S.selected].name;
 orderBandMarks.forEach((b,i)=>{b.textContent=String(i+1);b.classList.toggle('done',S.pick>=(i+1)*4);b.classList.remove('current');const c=S.rows[i*4];b.style.background=Number.isInteger(c)?PALETTE[c].hex:'';});
 orderYarnButtons.forEach((b,i)=>{b.setAttribute('aria-pressed',String(S.selected===i));b.disabled=busy||!!order.repeatEnd;});
 // Repeat is a requested accessibility aid, never an automatic story shortcut.
 repeatBand.hidden=!order.repeatEnd;repeatBand.textContent=order.stopRepeat?'Stopping after this pick…':'Stop repeat';repeatBand.disabled=!!order.stopRepeat;
}
function showOrders(){
 if(S.anim.length){recoverAction();return;}
 const next=nextChapter();
 const cards=CHAPTERS.map(key=>`<div class="orderCard"><strong>${STORY[key].title}</strong><span>${orderJournal[key]?'Collected':chapterUnlocked(key)?'Ready':'Locked'}</span></div>`).join('');
 popup('Workshop journal',`<p>${Object.keys(orderJournal).length}/3 samples · Manchester</p><div class="orderCards">${cards}</div><p class="subtext">A fictional workshop.</p>`,[
  ...(S.started?[{label:'Back to loom',fn:closePopup}]:[]),
  ...CHAPTERS.filter(chapterUnlocked).map(key=>({label:STORY[key].title,fn:()=>showChapter(key)})),
  {label:next?'Samples':'Evening',secondary:true,fn:next?showOrderJournal:showEnding},
  {label:'Free weaving',secondary:true,fn:()=>{pendingCommission=null;confirmOrder(null);}},
  {label:'Guided pick',secondary:true,fn:replayTutorial},
  {label:'Close',secondary:true,fn:closePopup}
 ]);
}
function showChapter(key,feedback='',compare=false){
 if(!chapterUnlocked(key)){showOrders();return;}
 if(orderRunning()&&order.key===key){pendingCommission=null;closePopup();return;}
 if(S.anim.length||S.phase==='shuttle'||S.phase==='beat'){closePopup();recoverAction();return;}
 const story=STORY[key];
 const swatches=compare?`<div class="chapterSwatches">${CHAPTERS.map(k=>`<figure class="chapterSwatch"><img src="${structureDataURL(k)}" alt="${WEAVES[k].name} crossing structure"><figcaption>${WEAVES[k].name}</figcaption></figure>`).join('')}</div>`:'';
 popup(story.title,`<p>${story.scene}</p><p class="mission">${story.mission}</p>${swatches}${feedback?`<p class="chapterFeedback" role="status">${feedback}</p>`:''}`,[
  {label:'Use rack',fn:()=>{pendingCommission=key;closePopup();r.focusOn?.('Sample frame.001');updateTargets();}},
  ...(compare?CHAPTERS.map(k=>({label:WEAVES[k].name,fn:()=>{if(k!==key){showChapter(key,'Compare the crossings.',true);return;}pendingCommission=null;confirmOrder(key);}})):[{label:'Compare',secondary:true,fn:()=>showChapter(key,feedback,true)}]),
  {label:'Clue',secondary:true,fn:()=>showChapter(key,story.riddle,compare)},
  {label:'Journal',secondary:true,fn:showOrders},
  {label:'Close',secondary:true,fn:closePopup}
 ]);
}
function showEnding(){
 if(nextChapter()){showOrders();return;}
 popup('Evening · A place for us',`<p>Three samples. One shared meal.</p><div class="endingGallery">${CHAPTERS.map(k=>`<figure class="journalSwatch"><img src="${swatchDataURL(k,orderJournal[k].rows)}" alt="Your ${WEAVES[k].name} sample"><figcaption>${WEAVES[k].name}</figcaption></figure>`).join('')}</div><p>Same loom. Different crossings.</p><p class="subtext">Teaching samples, not finished textiles.</p>`,[
 {label:'Manchester',fn:showManchester},{label:'Samples',secondary:true,fn:showOrderJournal},{label:'Journal',secondary:true,fn:showOrders},{label:'Back to loom',secondary:true,fn:closePopup}]);
}
function confirmOrder(key){
 pendingCommission=null;
 if(key!==null&&!chapterUnlocked(key)){showOrders();return;}
 if(S.anim.length||S.phase==='shuttle'||S.phase==='beat'){closePopup();recoverAction();return;}
 if(orderRunning()&&key===order.key){closePopup();return;}
 if(S.pick>0&&S.pick<16||orderRunning()){
  popup('Change commission?',`<p>Clear ${S.pick} unfinished picks? Collected samples stay.</p>`,[{label:'Keep cloth',fn:closePopup},{label:key?'Start commission':'Free weaving',secondary:true,fn:()=>beginOrder(key)}]);return;
 }
 beginOrder(key);
}
function beginOrder(key){
 if(S.anim.length||S.phase==='shuttle'||S.phase==='beat'||(key!==null&&(!ORDERS[key]||!chapterUnlocked(key))))return;
 pendingCommission=null;order=null;tutorial.active=false;controlsVisible=true;clearClue();applyGuidancePresentation();S.started=true;
 if(key){S.pattern=key;S.patternIndex=WEAVES[key].index;order={key,chosenBand:-1,hint:false,independent:0,assisted:0,repeated:0,kind:'independent',repeatEnd:0,stopRepeat:false};}
 resetSample(true);r.resetView?.();startLoom();
 if(order){toastMsg(WEAVES[key].name+' selected');announce(STORY[key].mission+' '+ORDERS[key].recipe+'.');}
}
function revealOrderClue(){requestClue(true);}

function repeatCurrentBand(){
 if(order?.repeatEnd){order.stopRepeat=true;updateOrderDock();return;}
 if(!canRepeat())return;
 order.repeatEnd=Math.min(16,4*(orderBand()+1));order.stopRepeat=false;toastMsg('Repeating band.');driveRepeat();
}
function driveRepeat(){
 if(!order?.repeatEnd||S.anim.length)return false;
 if(S.phase==='complete'||S.phase==='treadle'&&(S.pick>=order.repeatEnd||order.stopRepeat)){
  order.repeatEnd=0;order.stopRepeat=false;updateTargets();return false;
 }
 if(S.phase==='treadle')pressTreadle(indexOfShed(),true);else if(S.phase==='shuttle')throwShuttle();else if(S.phase==='beat')beat();
 return true;
}
function recordOrderPick(){
 if(!order)return;
 order[order.kind]++;order.hint=false;
 if(S.pick===16&&validOrderRows(order.key,S.rows)){
  orderJournal[order.key]={rows:S.rows.slice(),independent:order.independent,assisted:order.assisted,repeated:order.repeated};saveOrders();
 }
}
function presentOrder(key,sample){
 const b=ORDERS[key],data=swatchDataURL(key,sample.rows),next=nextChapter();
 popup('Collected · '+STORY[key].title,`<p class="orderSeal">${Object.keys(orderJournal).length}/3 SAMPLES</p><figure class="swatchFigure"><img src="${data}" alt="Your finished ${WEAVES[key].name} sample" width="728" height="256"><figcaption>${WEAVES[key].name} · ${b.recipe}</figcaption></figure><p>${STORY[key].reward}</p>`,[
  {label:next?'Next commission':'Evening',fn:next?()=>showChapter(next):showEnding},
  {label:'Inspect weave',secondary:true,fn:()=>{closePopup();showInfo(definitions.find(d=>d.id==='sample_'+key),true);}},
  {label:'Save PNG',secondary:true,fn:()=>downloadSwatch(key,sample.rows)},
  {label:'Clear loom',secondary:true,fn:confirmClear},{label:'Samples',secondary:true,fn:showOrderJournal},{label:'Back to loom',secondary:true,fn:closePopup}]);
}
function showOrderJournal(){const keys=CHAPTERS.filter(k=>orderJournal[k]);
 popup('Collected cloth',`<p>${keys.length}/3 samples</p><div class="endingGallery">${keys.map(key=>`<figure class="journalSwatch"><img src="${swatchDataURL(key,orderJournal[key].rows)}" alt="${WEAVES[key].name} sample"><figcaption>${WEAVES[key].name}</figcaption></figure>`).join('')||'<p>Empty rack.</p>'}</div>`,[
 ...keys.map(key=>({label:WEAVES[key].name,fn:()=>presentOrder(key,orderJournal[key])})),{label:'Journal',secondary:true,fn:showOrders}]);
}
let controlsVisible=true,previousFocus=null;
let lastVisitorInteraction=performance.now(),attentionShown=false,pendingFocus=[];
const visitedInfo=new Set();
let inspectorTimer=null;

const TUTORIAL_KEY='woven-loom-v7-guided-pick-complete';
let previousTutorial=false;
try{previousTutorial=window.localStorage?.getItem(TUTORIAL_KEY)==='1';}catch(_){};
const tutorial={active:false,step:0,completed:previousTutorial};
const TUTORIAL_STEPS=[
  {kind:'treadle',anchor:'treadle',title:'Open the shed',instruction:'Separate the warp threads.'},
  {kind:'shuttle',anchor:'shuttle',title:'Pass the shuttle',instruction:'Carry the weft across the opening.'},
  {kind:'beater',anchor:'beater',title:'Beat the weft',instruction:'Pack the new thread into the cloth.'}
];
let clueLevel=0,clueState='',clueMessage='';
function currentClueState(){return `${S.pick}:${S.phase}:${orderRunning()&&!orderColorReady()?'yarn':'action'}`;}
function clearClue(){clueLevel=0;clueState='';clueMessage='';if(cluePanel)cluePanel.hidden=true;}
function explicitClueTarget(){
 if(clueLevel<2||clueState!==currentClueState())return null;
 if(S.phase==='treadle'&&orderRunning()&&!orderColorReady())return null;
 if(S.phase==='treadle')return 'treadle'+indexOfShed();
 if(S.phase==='shuttle'||S.phase==='beat')return S.phase==='beat'?'beater':'shuttle';
 return null;
}
function requestClue(direct=false){
 if(pendingCommission){showChapter(pendingCommission,STORY[pendingCommission].riddle);return;}
 if(!S.started||S.anim.length||S.phase==='complete')return;
 markVisitorInteraction();closeInfo();if(!dialog.hidden)closePopup();
 const key=currentClueState();clueLevel=direct?2:(key===clueState?Math.min(2,clueLevel+1):1);clueState=key;
 if(orderRunning()&&orderColorReady()){
  if(S.phase==='treadle')order.hint=true;else if(order.kind==='independent')order.kind='assisted';
 }
 if(S.phase==='treadle'&&orderRunning()&&!orderColorReady())clueMessage=clueLevel===2?orderRule().text:'Compare this band with earlier colors.';
 else if(S.phase==='treadle')clueMessage=clueLevel===2?'Try treadle '+(indexOfShed()+1)+'.':(orderRunning()?ORDERS[order.key].rhythm: 'Study the crossing order.');
 else if(S.phase==='shuttle')clueMessage=clueLevel===2?'Pass the shuttle.':'What carries the crosswise thread?';
 else if(S.phase==='beat')clueMessage=clueLevel===2?'Pull the beater.':'What packs the new thread?';
 clueText.textContent=clueMessage;cluePanel.hidden=false;announce(clueMessage);updateTargets();
}
function applyGuidancePresentation(){
 document.body?.classList?.toggle('freeWeaving', !tutorial.active);
}
const CHECKPOINT_KEY='woven-loom-v14-checkpoint';
const S={phase:'choose',pattern:'plain',selected:0,pick:0,rows:[],shedAmount:0,liftMask:0,patternIndex:0,anim:[],direction:1,started:false,heldTreadle:-1,weft:{progress:0,y:1.34,direction:1,startY:.57,color:[.5,.15,.13]}};
r.game=S;
const motionQuery=window.matchMedia?.('(prefers-reduced-motion: reduce)');
let reducedMotion=!!motionQuery?.matches;
motionQuery?.addEventListener?.('change',e=>{
 reducedMotion=r.reducedMotion=FX.reduced=e.matches;
 markVisitorInteraction();
 if(reducedMotion){
  r.settle=0;
  for(const part of r.nodes)if(part.liftTime){part.liftTime=0;part.transform.dy=0;}
 }
});
let checkpointReady=false;
function saveCheckpoint(){
 if(!checkpointReady)return;
 try{
  if(!S.started||S.pick===16){window.localStorage?.removeItem(CHECKPOINT_KEY);return;}
  const activeOrder=order?{key:order.key,chosenBand:order.chosenBand,independent:order.independent,assisted:order.assisted,repeated:order.repeated}:null;
  window.localStorage?.setItem(CHECKPOINT_KEY,JSON.stringify({version:1,pattern:S.pattern,selected:S.selected,rows:S.rows.slice(),order:activeOrder}));
 }catch(_){}
}
function restoreCheckpoint(){
 try{
  const d=JSON.parse(window.localStorage?.getItem(CHECKPOINT_KEY)||'null');
  if(d?.version!==1||!Object.hasOwn(WEAVES,d.pattern)||!Number.isInteger(d.selected)||d.selected<0||d.selected>=PALETTE.length||!Array.isArray(d.rows)||d.rows.length>=16||!d.rows.every(v=>Number.isInteger(v)&&v>=0&&v<PALETTE.length))return false;
  const counts=d.order?[d.order.independent,d.order.assisted,d.order.repeated]:[];
  if(d.order){
   if(d.order.key!==d.pattern||!Object.hasOwn(ORDERS,d.order.key)||!counts.every(v=>Number.isInteger(v)&&v>=0&&v<=16)||counts.reduce((a,b)=>a+b,0)!==d.rows.length)return false;
   const chosen={};for(let i=0;i<d.rows.length;i++){
    const slot=ORDERS[d.order.key].layout[Math.floor(i/4)],c=d.rows[i];
    if(Object.hasOwn(chosen,slot)){if(chosen[slot]!==c)return false;}
    else{if(Object.values(chosen).includes(c))return false;chosen[slot]=c;}
   }
   const band=Math.floor(d.rows.length/4);if(!Number.isInteger(d.order.chosenBand)||d.order.chosenBand< -1||d.order.chosenBand>band)return false;
   order={key:d.order.key,chosenBand:d.order.chosenBand,independent:counts[0],assisted:counts[1],repeated:counts[2],hint:false,kind:'independent',repeatEnd:0,stopRepeat:false};
  }
  S.pattern=d.pattern;S.patternIndex=WEAVES[d.pattern].index;S.selected=d.selected;S.rows=d.rows.slice();S.pick=S.rows.length;S.direction=S.pick%2?-1:1;S.started=true;S.phase='treadle';
  if(order){tutorial.active=false;const band=orderBand();if(order.chosenBand===band&&!orderRule().colors.includes(S.selected))order.chosenBand=-1;}
  else if(S.pick){tutorial.active=false;}
  return true;
 }catch(_){return false;}
}
const els=new Map();
const anchors=new Map();
const colorCanvas=document.createElement('canvas');colorCanvas.width=728;colorCanvas.height=256;
const clothCtx=colorCanvas.getContext('2d',{alpha:false});
// A finished swatch is a durable sample, not the current loom state.
// Retain exact per-pick yarn colors so changing patterns cannot rewrite old work.
const SWATCH_KEY='woven-loom-v9-swatch-journal';
const completedSwatches={};
let lastCompletedPattern=null,previewDismissed=false;
function cleanRows(rows){
 if(!Array.isArray(rows)||rows.length!==16||!rows.every(v=>Number.isInteger(v)&&v>=0&&v<PALETTE.length))return null;
 return rows.slice();
}
function restoreSwatches(){
 try{
  const data=JSON.parse(window.localStorage?.getItem(SWATCH_KEY)||'null');
  if(!data||data.version!==1||!data.samples||typeof data.samples!=='object')return;
  for(const key of Object.keys(WEAVES)){
   const rowList=cleanRows(data.samples[key]?.rows);
   if(rowList)completedSwatches[key]={rows:rowList,finishedAt:Math.max(0,Number(data.samples[key].finishedAt)||0)};
  }
  lastCompletedPattern=Object.keys(completedSwatches).sort((a,b)=>completedSwatches[b].finishedAt-completedSwatches[a].finishedAt)[0]||null;
 }catch(_){/* Private browsing still supports in-session achievements. */}
}
function saveSwatches(){
 try{window.localStorage?.setItem(SWATCH_KEY,JSON.stringify({version:1,samples:completedSwatches}));}catch(_){}
}
function recordCompletedSwatch(){
 const rows=cleanRows(S.rows);if(!rows)return false;
 completedSwatches[S.pattern]={rows,finishedAt:Math.max(Date.now(),1+Math.max(0,...Object.values(completedSwatches).map(v=>v.finishedAt||0)))};
 lastCompletedPattern=S.pattern;saveSwatches();updatePatternMarks();updateSwatchDock();return true;
}
restoreSwatches();
let tick=performance.now();let busy=false;let totalFrames=0;
const n=name=>r.node(name);
function ar(ids){return ids.map(n).filter(Boolean)}
function move(names,key,value){for(const obj of ar(names))obj.transform[key]=value;}
const INSPECT={
 yarn:{title:'Yarn and the weft',text:'Warp is prepared lengthwise. The shuttle carries crosswise weft. Change weft colors between picks to make stripes.'},
 treadle:{title:'Treadles and shafts',text:'Pedals separate warp groups to form a shed. This vertical teaching loom simplifies the four-shaft linkage.'},
 shuttle:{title:'The shuttle',text:'The shuttle carries weft through the shed, returning on the next pick.'},
 beater:{title:'The reed and beater',text:'The reed packs weft against the growing cloth edge, called the fell.'},
 warp:{title:'Warp: the lengthwise threads',text:'Lengthwise threads under tension. Alternating groups open the shed. Threads are spaced here for study.'},
 cloth:{title:'Your growing cloth',text:'Each packed shuttle pass adds one pick. The treadle sequence sets the crossings; yarn sets the color.'},
 basket:{title:'The yarn basket',text:'Prepared yarn waits beside the loom. Cotton, wool and linen behave differently; this model simplifies those differences.'},
 frame:{title:'The loom frame',text:'The frame supports warp tension, beams and reed. Manchester’s textile factories used powered machinery.'},
 roller:{title:'Rollers and tension',text:'Beams store yarn or cloth. Even tension keeps sheds and picks regular.'},
 ratchet:{title:'The ratchet mechanism',text:'Ratchet teeth stop a beam turning backward, helping maintain tension.'},
 reed:{title:'The reed',text:'The reed separates warp ends and packs weft against the growing cloth.'},
 paper:{title:'Weaving notes',text:'Read commissions or request a clue.'},
 mill:{title:'Manchester and the mills',text:'Manchester grew around water-powered textile manufacturing. This handloom teaches interlacing, not factory operation.'},
 plain:{title:'Plain weave',text:'Alternate two sheds. Each thread crosses over one and under one, producing balanced cloth.'},
 twill:{title:'2/2 twill',text:'Raise two neighboring groups. Shift the pair each pick to create a diagonal and longer floats.'},
 basketPattern:{title:'2×2 basket weave',text:'Two adjacent warp threads act together. Repeat each shed twice for paired blocks.'}
};
let lastPluck='',pluckCycle=-1;
const pluckedParts=[];
function noteFor(def){
 if(def.kind==='pattern')return INSPECT[def.id==='sample_plain'?'plain':def.id==='sample_twill'?'twill':'basketPattern'];
 if(def.kind==='yarn')return {...INSPECT.yarn,title:PALETTE[Number(def.id.slice(4))].name+' yarn'};
 if(def.kind==='explore')return INSPECT[def.topic];
 return INSPECT[def.kind]||INSPECT.paper;
}
function closeInfo(){
 if(!infoPanel) return;
 infoPanel.hidden=true;clearTimeout(inspectorTimer);inspectorTimer=null;
}
function releasePluck(){
 for(const part of pluckedParts){part.pluck=null;part.highlight=0;}
 pluckedParts.length=0;attentionShown=false;
}
function stopAttention(keepBurst=false){
 releasePluck();pluckCycle=-1;
 FX.suspend(keepBurst);
}
function markVisitorInteraction(){
 lastVisitorInteraction=performance.now();stopAttention();
}
function showInfo(def,always=false){
 if(!infoPanel) return;
 const info=noteFor(def);if(!info)return;
 if(!always && visitedInfo.has(def.id))return;
 if(!always)visitedInfo.add(def.id);
 infoTitle.textContent=info.title;infoText.textContent=info.text;
 infoPanel.hidden=false;clearTimeout(inspectorTimer);
 inspectorTimer=null; // Let visitors finish reading at their own pace.
 if(always)SFX.play('inspect');
 announce(info.title+'. '+info.text);
}
// Use the same interaction surfaces as a visitor. Ignore off-screen parts
// and parts behind the journal, control dock or a saved sample.
function reachable(def){
 const part=n(def.name),button=els.get(def.id),pt=part?.cuePoint;
 if(!part||part.visible===false||!button||button.hidden)return false;
 if(!pt||!document.elementFromPoint)return true;
 const box=canvas.getBoundingClientRect();
 return document.elementFromPoint(box.left+pt.x,box.top+pt.y)?.closest('.target')===button;
}
function pluckTargets(){
 if(pendingFocus.length)return pendingFocus.filter(reachable);
 // An unanswered puzzle gets one ripple across the whole choice, never a
 // suggestion that a randomly chosen color, sample or pedal is correct.
 if(pendingCommission||(orderRunning()&&S.phase==='treadle')){
  const kind=pendingCommission?'pattern':orderColorReady()?'treadle':'yarn';
  const choices=definitions.filter(d=>d.kind===kind&&reachable(d));
  return Math.random()<.5?choices:choices.reverse();
 }
 const betweenPicks=S.started&&S.phase==='treadle'&&!orderRunning();
 if(S.started&&S.phase!=='complete'&&!(betweenPicks&&pluckCycle%2===0)){
  const id=S.phase==='treadle'?'treadle'+indexOfShed():S.phase==='beat'?'beater':S.phase;
  return definitions.filter(d=>d.id===id&&reachable(d));
 }
 const available=definitions.filter(d=>{
  if(betweenPicks)return (d.kind==='yarn'||d.id==='warp')&&reachable(d);
  return ((d.kind==='yarn'&&S.phase!=='complete')||d.kind==='pattern'||d.kind==='help'||d.id==='warp')&&reachable(d);
 });
 if(!available.length)return [];
 const pool=available.length===1?available:available.filter(d=>d.id!==lastPluck);
 const target=pool[Math.floor(Math.random()*pool.length)];
 lastPluck=target.id;
 return [target];
}
// Use one pivot per assembly, even when its meshes have different origins.
function pluckPart(def,delay,side){
 const [x,y]=r.center(def.name);
 const suffix=i=>i?'.'+String(i).padStart(3,'0'):'';
 const bind=(names,mode,amplitude,px=0,py=0)=>{
  const pluck={mode,amplitude,x:px,y:py,delay};
  for(const part of ar(names)){part.pluck=pluck;pluckedParts.push(part);}
 };
 if(def.kind==='yarn'){
  const first=5*Number(def.id.slice(4));
  const wraps=Array.from({length:5},(_,i)=>'Thread wrap'+suffix(first+i));
  bind([def.name,...wraps],1,side*.235,x,y-.16);
 }else if(def.kind==='pattern'){
  const i=CHAPTERS.indexOf(def.id.slice(7));
  const fabric=['Diamond lattice woven sample','Blue diagonal twill sample','Purple checker woven sample'][i];
  bind([def.name,fabric,...['Frame inner rim','Woven background','Sample label'].map(k=>k+suffix(i))],1,side*.09,x,y+.44);
 }else if(def.kind==='help'){
  bind([def.name,...[0,1,2,3].map(i=>'Handwriting'+suffix(i))],1,side*.21,x,y+.175);
 }else if(def.kind==='treadle'){
  bind([def.name,def.name.replace('Foot treadle','Treadle pin')],2,-.077,.044,.2);
 }else if(def.kind==='shuttle')bind(shuttleNames,3,.096*S.direction);
 else if(def.kind==='beater')bind(reedNames,4,-.066);
 else if(def.id==='warp')bind([def.name],5,side*.078,(Math.random()-.5)*2.1);
}
function hushHintsUntilIdle(now){
 const quiet=document.hidden||!dialog.hidden||!infoPanel.hidden;
 if(quiet&&!r.quiet)stopAttention();
 r.quiet=quiet;
 const idle=now-lastVisitorInteraction;
 if(quiet||reducedMotion||S.anim.length||pull||drag||order?.repeatEnd||idle<PLUCK_INTERVAL_MS){
  if(attentionShown)releasePluck();
  return false;
 }
 // Timestamp-based so a suspended or slow tab never queues missed wiggles.
 const cycle=Math.floor(idle/PLUCK_INTERVAL_MS);
 r.pluckAge=(idle%PLUCK_INTERVAL_MS)/1000;
 if(cycle!==pluckCycle){
  releasePluck();pluckCycle=cycle;
  const side=Math.random()<.5?-1:1;
  pluckTargets().forEach((def,i)=>pluckPart(def,i*.055,side));
 }
 let live=false;
 for(const part of pluckedParts){
  const t=r.pluckAge-part.pluck.delay;
  if(t<.8)live=true;
  part.highlight=t>0&&t<.8 ? .30*Math.sin(Math.PI*t/.8)*Math.exp(-3*t) : 0;
 }
 if(!live&&pluckedParts.length)releasePluck();
 attentionShown=live;
 return live&&pendingFocus.length>0;
}
const reedNames=['Reed frame','Reed frame.001','Reed edge','Reed edge.001','Reed edge.002','Reed edge.003','Reed threads','V12 reed carriage'];
const shuttleNames=['Shuttle body','Shuttle bobbin'];
function announce(str){$('#announcer').textContent=str;}
function toastMsg(str){toast.textContent=str;toast.classList.add('visible');clearTimeout(toastMsg.t);toastMsg.t=setTimeout(()=>toast.classList.remove('visible'),2400);}
function anim(dur,onMove,onDone=()=>{}){S.anim.push({duration:reducedMotion?Math.min(.15,dur):dur,age:0,onMove,onDone});}
function ease(t){return t*t*(3-2*t)}
function nextTutorialStage(expected){
 if(!tutorial.active||TUTORIAL_STEPS[tutorial.step]?.kind!==expected)return;
 tutorial.step=Math.min(2,tutorial.step+1);
}
function completeTutorial(){
 if(!tutorial.active||tutorial.step!==2)return;
 tutorial.step=3;tutorial.active=false;tutorial.completed=true;
 try{window.localStorage?.setItem(TUTORIAL_KEY,'1')}catch(_){}
 applyGuidancePresentation();
 r.resetView?.();toastMsg('First pick complete. Keep weaving!');announce('First guided pick complete. The loom is yours to explore.');
 // Attention is deliberately delayed after every visitor interaction.
}
function replayTutorial(){
 pendingCommission=null;
 if(orderRunning()){closePopup();requestClue();return;}
 if(S.anim.length){closePopup();recoverAction();return;}
 markVisitorInteraction();closeInfo();closePopup();S.started=true;tutorial.active=true;controlsVisible=true;
 if(S.phase==='complete'){resetSample(true);}
 if(S.phase==='choose')S.phase='treadle';
 tutorial.step=S.phase==='shuttle'?1:S.phase==='beat'?2:0;
 applyGuidancePresentation();updateTargets();
 announce('Guidance resumed. Your current cloth is preserved. '+nextActionSpec().hint);
}
function nextActionSpec(){
 if(S.phase==='complete')return {label:'View cloth',hint:'Your 16-pick sample is complete.',run:openLiveSwatch};
 if(orderRunning()&&S.phase==='treadle'&&!order.hint)return {label:'Reveal treadle',hint:orderColorReady()?'Choose the treadle yourself, or request a clue.':'Select a yarn for the current band first.',run:revealOrderClue};
 if(S.phase==='shuttle')return {label:'Shuttle',hint:'Carry the weft through the open shed.',run:throwShuttle};
 if(S.phase==='beat')return {label:'Beater',hint:'Pack the new thread into your cloth.',run:beat};
 return {label:'Treadle '+(indexOfShed()+1),hint:'Separate the warp threads.',run:()=>pressTreadle(indexOfShed())};
}
function updateActionDock(){
 const spec=nextActionSpec(), moving=S.anim.length>0;
 actionDock.hidden=!S.started||!dialog.hidden||!controlsVisible;
 actionContext.textContent=tutorial.active?'Guide '+(tutorial.step+1)+'/3':S.pick+'/16';
 actionHint.textContent=tutorial.active?(moving?'Loom moving.':spec.hint):'';
 nextAction.hidden=!tutorial.active;
 nextAction.textContent=moving?'Moving…':spec.label;
 nextAction.setAttribute('aria-disabled',String(moving));
 cluePanel.hidden=!dialog.hidden||!clueMessage||clueState!==currentClueState();
 updateOrderDock();
}
function recoverAction(){
 let msg;
 if(S.anim.length)msg='Let the loom finish moving.';
 else if(S.phase==='complete')msg='Sample complete.';
 else if(tutorial.active){const spec=nextActionSpec();msg='Next: '+spec.label+'. '+spec.hint;}
 else msg='Study the loom.';
 toastMsg(msg);announce(msg);
}

function startLoom(){S.started=true;if(S.phase==='choose')S.phase='treadle';closePopup();updateTargets();saveCheckpoint();(tutorial.active&&controlsVisible?nextAction:helpBtn).focus?.({preventScroll:true});}
function shaderColor(index){return PALETTE[index].hex}
function indexOfShed(){const w=WEAVES[S.pattern];return w.sequence[S.pick%w.sequence.length]}
function currentLiftMask(){const w=WEAVES[S.pattern];return w.lifts[indexOfShed()].reduce((m,i)=>m|(1<<i),0)}
function rowWarpUp(col,row){
 const w=WEAVES[S.pattern],select=w.sequence[row % w.sequence.length];
 const shaft=S.pattern==='basket' ? (Math.floor(col/2)%2) : col%4;
 return w.lifts[select].includes(shaft);
}
function drawFabric(ctx,pattern,rows,xN=91,yN=16){
 // This one rasterization function drives the 3D cloth, live dock, saved preview,
 // and exported PNG. It prevents inconsistent weave/color representations.
 const w=ctx.canvas?.width||colorCanvas.width,h=ctx.canvas?.height||colorCanvas.height;
 const cellX=w/xN,cellY=h/yN;
 ctx.fillStyle='#f0e7d5';ctx.fillRect(0,0,w,h);
 for(let x=0;x<xN;x++){
  ctx.fillStyle=x%4===0?'#cdbca4':'#e8dfce';ctx.fillRect(x*cellX,0,cellX+1,h);
 }
 const weave=WEAVES[pattern];
 for(let row=0;row<rows.length;row++){
  const shade=PALETTE[rows[row]].hex,shadeHi=PALETTE[rows[row]].light;
  const yy=h-(row+1)*cellY,select=weave.sequence[row%weave.sequence.length];
  for(let col=0;col<xN;col++){
   const xx=col*cellX,shaft=pattern==='basket'?Math.floor(col/2)%2:col%4;
   const up=weave.lifts[select].includes(shaft);
   if(up){
    ctx.fillStyle=col%4===0?'#d0bfa8':'#ece3d5';ctx.fillRect(xx,yy,cellX+1,cellY+1);
    ctx.fillStyle='#c4b39a';ctx.fillRect(xx+cellX*.32,yy,cellX*.25,cellY+1);
   }else{
    ctx.fillStyle=shade;ctx.fillRect(xx,yy,cellX+1,cellY+1);
    ctx.fillStyle=shadeHi;ctx.fillRect(xx,yy+cellY*.28,cellX+1,cellY*.22);
   }
  }
 }
 ctx.strokeStyle='rgba(102,75,48,.3)';ctx.lineWidth=4;ctx.strokeRect(2,2,w-4,h-4);
}
function swatchDataURL(pattern,rows){
 const c=document.createElement('canvas');c.width=728;c.height=256;
 const ctx=c.getContext('2d',{alpha:false});drawFabric(ctx,pattern,rows);
 return c.toDataURL('image/png');
}
function structureDataURL(pattern){
 const c=document.createElement('canvas');c.width=c.height=192;
 drawFabric(c.getContext('2d',{alpha:false}),pattern,Array(8).fill(2),8,8);
 return c.toDataURL('image/png');
}
function repaintCloth(){
 drawFabric(clothCtx,S.pattern,S.rows);
 r.updateCloth();
 updateSwatchDock();
}
function updateSwatchDock(){
 if(!swatchDock)return;
 const hasCurrent=S.rows.length>0;
 const key=hasCurrent?S.pattern:lastCompletedPattern;
 const rows=hasCurrent?S.rows:completedSwatches[key]?.rows;
 if(!rows || previewDismissed){swatchDock.hidden=true;return;}
 const complete=!hasCurrent||S.pick===16;
 swatchDock.hidden=false;
 swatchThumbnail.src=hasCurrent?colorCanvas.toDataURL('image/png'):swatchDataURL(key,rows);
 swatchThumbnail.alt=WEAVES[key].name+' fabric woven with '+rows.length+' weft picks';
 swatchName.textContent=WEAVES[key].name;
 swatchProgress.textContent=complete?'16/16':`${rows.length}/16`;
 swatchDock.dataset.pattern=key;
}
function presentSwatch(pattern,rows,finished){
 const data=swatchDataURL(pattern,rows),weave=WEAVES[pattern];
 const colors=[...new Set(rows.map(i=>PALETTE[i].name))].join(', ');
 const titleText=finished?'Your finished '+weave.name:'Your growing '+weave.name;
 const descriptive=finished?weave.title:`${rows.length}/16 picks`;
 popup(titleText,`<figure class="swatchFigure"><img src="${data}" alt="Woven ${weave.name} textile preview" width="728" height="256"><figcaption>${finished?'Finished fabric':'Live sample'} · ${rows.length} picks</figcaption></figure><p>${descriptive}</p><p><strong>Weft yarn:</strong> ${colors||'No yarn yet'}</p>`,[
  {label:'Back to loom',fn:closePopup},
  ...(finished && !orderRunning() && (S.phase==='complete'||S.pick===0 && S.phase==='treadle')?[{label:'Weave another',secondary:true,fn:()=>{closePopup();if(S.anim.length){recoverAction();return;}resetSample(false);}}]:[]),
  {label:'Save PNG',secondary:true,fn:()=>downloadSwatch(pattern,rows)},
  {label:'Inspect weave',secondary:true,fn:()=>{closePopup();const id='sample_'+pattern;const def=definitions.find(d=>d.id===id);if(def)showInfo(def,true);}}
 ]);
}
function downloadSwatch(pattern,rows){
 const data=swatchDataURL(pattern,rows);const a=document.createElement('a');a.href=data;a.download=`Woven-${pattern}-${rows.length}-picks.png`;a.click();
}
function openCompletedSwatch(pattern){
 if(order&&S.anim.length){recoverAction();return false;}
 const sample=completedSwatches[pattern];if(!sample)return false;
 markVisitorInteraction();SFX.play('inspect');presentSwatch(pattern,sample.rows,true);return true;
}
function openLiveSwatch(){
 if(S.anim.length){recoverAction();return;}
 markVisitorInteraction();
 if(S.rows.length){presentSwatch(S.pattern,S.rows,S.pick===16);return;}
 if(lastCompletedPattern){openCompletedSwatch(lastCompletedPattern);return;}
 const def=definitions.find(d=>d.id==='cloth');if(def)showInfo(def,true);
}
const marks=new Map();
function createPatternMarks(){
 if(!marksLayer)return;
 for(const key of Object.keys(WEAVES)){
  const button=document.createElement('button');button.type='button';
  button.className='patternCheck';button.dataset.pattern=key;
  button.setAttribute('aria-label','View finished '+WEAVES[key].name+' cloth');
  button.setAttribute('title','View your finished '+WEAVES[key].name+' cloth');
  button.innerHTML='<span aria-hidden="true">✓</span>';
  button.addEventListener('click',()=>openCompletedSwatch(key));
  marksLayer.append(button);marks.set(key,button);
 }
 updatePatternMarks();
}
function updatePatternMarks(){
 for(const [key,button] of marks){const sample=completedSwatches[key];button.hidden=!sample;if(sample)button.innerHTML=`<img src="${swatchDataURL(key,sample.rows)}" alt=""><span aria-hidden="true">✓</span>`;}
}
function layOutPatternMarks(){
 for(const [key,button] of marks){
  if(!completedSwatches[key]){button.hidden=true;continue;}
  const point=r.center('Sample frame'+(WEAVES[key].index?'.'+String(WEAVES[key].index).padStart(3,'0'):''));
  if(!point){button.hidden=true;continue;}
  const p=r.project([point[0]+.62,point[1]+.29,point[2]+.08]);
  button.hidden=!p||p.z>1||p.z< -1||p.x<0||p.x>canvas.clientWidth||p.y<0||p.y>canvas.clientHeight;
  if(!button.hidden){button.style.left=p.x+'px';button.style.top=p.y+'px';}
 }
}

function modalBackground(inert){
 for(const el of Array.from(dialog.parentElement?.children||[]))if(el!==dialog&&el.id!=='loading'&&el.id!=='fatal')el.inert=inert;
}
function popup(heading,text,buttons){
 cancelPull();
 if(dialog.hidden)previousFocus=document.activeElement;
 closeInfo();markVisitorInteraction();
 dialog.dataset.view=text.includes('class="chapterSwatches"')?'puzzle':text.includes('class="orderCards"')?'journal':text.includes('class="endingGallery"')?'finale':text.includes('class="orderSeal"')?'completion':heading==='A day in Manchester'?'cover':'standard';
 title.textContent=heading;body.innerHTML=text;actions.replaceChildren();
 for(const cfg of buttons){const b=document.createElement('button');b.textContent=cfg.label;b.setAttribute('aria-label',cfg.label);if(cfg.secondary)b.classList.add('secondary');b.addEventListener('click',cfg.fn);actions.append(b);}
 dialog.hidden=false;dialog.setAttribute('aria-hidden','false');modalBackground(true);updateActionDock();
 $('#dialogPanel').scrollTop=0;title.focus?.({preventScroll:true});
}
function closePopup(){dialog.hidden=true;dialog.setAttribute('aria-hidden','true');modalBackground(false);markVisitorInteraction();updateActionDock();if(previousFocus?.isConnected&&!previousFocus.hidden)previousFocus.focus?.();else if(S.started)(tutorial.active&&controlsVisible?nextAction:helpBtn).focus?.();previousFocus=null;}
function savePNG(){downloadSwatch(S.pattern,S.rows);}
// Original teaching loom has a vertical warp; all distances use its actual GLB units.
const FELL_BASE=.57,FELL_HEIGHT=.58,REED_REST=1.48,SHUTTLE_Y=1.34,SHUTTLE_X=1.74,WARP_EDGE=1.63;
const fellY=()=>FELL_BASE+FELL_HEIGHT*S.pick/16;
function pedal(index,amount){
 const name=nameForTreadle(index),pin='Treadle pin'+(index?'.'+String(index).padStart(3,'0'):'');
 const angle=.064*amount,c=Math.cos(angle),si=Math.sin(angle);
 // Rotate each linked part about the fixed rear bearing, not its mesh center.
 for(const [part,y,z] of [[name,.065,.72],[pin,.11,1.16]]){
  const a=y-.019,b=z-.20;move([part],'rx',angle);move([part],'dy',.025+a*(c-1)-b*si);move([part],'dz',a*si+b*(c-1));
 }
}
function resetTreadles(){for(let i=0;i<4;i++)pedal(i,0);S.heldTreadle=-1;}
function reedAt(lower){
 // All six frame pieces and the originally misaligned reed teeth move together.
 move(reedNames.filter(name=>name!=='Reed threads'),'dy',lower-1.16);
 move(['Reed threads'],'dy',lower-.57);move(reedNames,'dz',0);
}
function shuttleAt(x){move(shuttleNames,'dx',x+1.35);move(shuttleNames,'dy',SHUTTLE_Y-1.79);move(['Shuttle body'],'dz',.175-.36);move(['Shuttle bobbin'],'dz',.247-.44);}
function threadColor(index){const h=PALETTE[index].hex;return [1,3,5].map(i=>Math.pow(parseInt(h.slice(i,i+2),16)/255,2.2));}
function resetMechanics(){resetTreadles();S.shedAmount=0;S.liftMask=0;S.weft={progress:0,y:SHUTTLE_Y,direction:S.direction,startY:fellY(),color:threadColor(S.selected)};reedAt(REED_REST);shuttleAt(S.direction===1?-SHUTTLE_X:SHUTTLE_X);}
function resetSample(keepColor=true){cancelPull();r.settle=0;clearClue();S.direction=1;S.pick=0;S.rows=[];S.anim=[];resetMechanics();
 previewDismissed=false;
 S.phase=S.started?'treadle':'choose';repaintCloth();updateTargets();saveCheckpoint();}
function changePattern(value){markVisitorInteraction();if(!WEAVES[value])return;
 if(orderRunning()){toastMsg('Finish this commission.');return;}
 if(S.anim.length||S.phase==='shuttle'||S.phase==='beat'){recoverAction();return;}
 S.pattern=value;S.patternIndex=WEAVES[value].index;resetSample(true);
 FX.burst(definitions.find(d=>d.id==='sample_'+value).name,9);SFX.play('pattern');toastMsg(WEAVES[value].name+' selected');announce('Selected '+WEAVES[value].name+'; new fabric ready.');}
function chooseYarn(value){
 if(pendingCommission){toastMsg('Choose a sample.');return;}
 markVisitorInteraction();if(!Number.isInteger(value)||value<0||value>=PALETTE.length)return;
 if(S.anim.length||S.phase==='shuttle'||S.phase==='beat'){recoverAction();return;}
 if(S.phase==='complete'){recoverAction();return;}
 if(orderRunning()&&!orderRule().colors.includes(value)){orderColorPrompt();return;}
 clearClue();S.selected=value;S.started=true;
 S.weft.color=threadColor(value);
 if(!reducedMotion)n(nameForYarn(value)).liftTime=.36;
 if(orderRunning()){order.chosenBand=orderBand();}
 if(S.phase==='choose')S.phase='treadle';
 FX.burst(nameForYarn(value),9);SFX.play('yarn');toastMsg(PALETTE[value].name+' yarn');saveCheckpoint();
 if(orderRunning()&&!orderColorReady()){orderColorPrompt();updateTargets();return;}
 announce(PALETTE[value].name+' selected.');updateTargets();
}
function pressTreadle(value,automatic=false){
 if(pendingCommission){toastMsg('Choose a sample.');return;}
 markVisitorInteraction();if(S.anim.length||S.phase!=='treadle'||value!==indexOfShed()||(order?.repeatEnd&&!automatic)){recoverAction();return;}
 if(orderRunning()){if(!orderColorReady()){orderColorPrompt();return;}order.kind=automatic?'repeated':order.hint?'assisted':'independent';}
 clearClue();resetTreadles();S.heldTreadle=value;S.liftMask=currentLiftMask();S.shedAmount=0;
 S.weft={progress:0,y:SHUTTLE_Y,direction:S.direction,startY:fellY(),color:threadColor(S.selected)};
 anim(.40,t=>{const p=ease(t);pedal(value,p);S.shedAmount=p;},()=>{pedal(value,1);S.shedAmount=1;});
 if(!automatic)FX.burst(nameForTreadle(value),8);
 S.phase='shuttle';SFX.play('treadle');nextTutorialStage('treadle');if(tutorial.active)toastMsg('Shed opening');announce('The selected warp groups separate.');updateTargets();
}
// Direct manipulation only previews travel. Existing release actions own every state change.
function slide(direction,p){
 const x=direction*SHUTTLE_X*(2*p-1);shuttleAt(x);
 S.weft.progress=Math.max(0,Math.min(1,(direction*x+WARP_EDGE)/(2*WARP_EDGE)));
}
function lowerReed(p,contact,approach=p){
 const lower=REED_REST+(contact-REED_REST)*p;reedAt(lower);
 S.weft.y=Math.max(contact-.052,Math.min(SHUTTLE_Y,lower-.052));
 S.shedAmount=1-ease(Math.max(0,(approach-.2)/.8));
 if(S.heldTreadle>=0)pedal(S.heldTreadle,S.shedAmount);
}
function throwShuttle(from=0){
 markVisitorInteraction();if(S.anim.length||S.phase!=='shuttle'){recoverAction();return;}
 clearClue();const direction=S.direction;
 anim(.76*(1-from),t=>slide(direction,from+(1-from)*ease(t)),()=>{slide(direction,1);S.direction=-direction;});
 if(!order?.repeatEnd)FX.burst('Shuttle body',8);
 S.phase='beat';SFX.play('shuttle');nextTutorialStage('shuttle');if(tutorial.active)toastMsg('Shuttle passing');announce('The weft crosses the open shed.');updateTargets();
}
function beat(from=0){
 markVisitorInteraction();if(S.anim.length||S.phase!=='beat'){recoverAction();return;}
 clearClue();const nextFell=FELL_BASE+FELL_HEIGHT*(S.pick+1)/16,contact=nextFell+.052;
 let packed=false;
 function pack(){
  if(packed)return;packed=true;
  // One logical pick, one physical contact. Update cloth and saved samples only here.
  if(S.pick===0)previewDismissed=false;S.rows.push(S.selected);S.pick=S.rows.length;recordOrderPick();S.weft.progress=0;S.shedAmount=0;S.liftMask=0;repaintCloth();
  if(!reducedMotion)r.settle=.32;
  FX.burst('Reed frame.001',12,r.project([0,nextFell+.035,.25]));
  SFX.play('beater');
  if(S.pick>=16){S.phase='complete';recordCompletedSwatch();}
  else{S.phase='treadle';if(order&&S.pick%4===0)toastMsg(`Band ${S.pick/4} complete.`);}
  announce('Pick '+S.pick+' woven.'+(S.pick>=16?' Your sample is complete.':''));
  completeTutorial();saveCheckpoint();updateTargets();
 }
 const down=.6*(1-from),duration=down+.4;
 anim(.74*duration,progress=>{
  const t=progress*duration;
  if(!packed){
   const approach=Math.min(1,t/down);
   lowerReed(from+(1-from)*ease(approach),contact,from+(1-from)*approach);
   if(t>=down)pack();
  }
  if(t>down)reedAt(contact+(REED_REST-contact)*ease((t-down)/.4));
 },()=>{pack();reedAt(REED_REST);resetTreadles();S.shedAmount=0;S.liftMask=0;});
 updateTargets();
}
function finishSample(){
 SFX.play('complete');
 if(order){const key=order.key,sample=orderJournal[key];order=null;updateTargets();if(sample){presentOrder(key,sample);return;}}
 // Showcase the actual 16-pick cloth. The sample is already stored and checked.
 const saved=completedSwatches[S.pattern];
 if(saved)presentSwatch(S.pattern,saved.rows,true);
}

function exitGuidedMode(){
 pendingCommission=null;
 markVisitorInteraction();tutorial.active=false;tutorial.completed=true;
 try{window.localStorage?.setItem(TUTORIAL_KEY,'1')}catch(_){}
 applyGuidancePresentation();startLoom();
 announce('Explore freely. Look at the loom or use its manual controls. Clues are available on request.');
}
function selectPatternFromMenu(key){
 if(orderRunning()){closePopup();toastMsg('Finish this commission.');return;}
 if(S.anim.length||S.phase==='shuttle'||S.phase==='beat'){closePopup();recoverAction();return;}
 if(S.pattern===key&&S.pick>0&&S.pick<16){closePopup();toastMsg('Already weaving '+WEAVES[key].name);return;}
 const apply=()=>{closePopup();changePattern(key);};
 if(S.pick>0&&S.pick<16){popup('Start a new pattern?',`<p>Your current ${S.pick}-pick sample will restart.</p>`,[{label:'Keep cloth',fn:closePopup},{label:'New pattern',secondary:true,fn:apply}]);}
 else apply();
}
function showChoices(){
 popup('Pattern and yarn',`<p>Choose pattern or yarn.</p>`,[
  ...Object.entries(WEAVES).map(([key,w])=>({label:w.name,fn:()=>selectPatternFromMenu(key)})),
  ...PALETTE.map((color,i)=>({label:color.name,secondary:true,fn:()=>{closePopup();chooseYarn(i);}})),
  {label:'Help',secondary:true,fn:showHelp}
 ]);
}
function showManchester(page=0){
 if(!Number.isInteger(page)||page<0||page>2)page=0;
 const pages=[
 ['Hand weaving','Warp runs lengthwise under tension. A shed opens; the shuttle carries weft across; the beater packs it.'],
 ['Manchester’s mills','Amoskeag used powered machinery. Its records describe power looms introduced in 1819 and fabric sample books from 1893–1924.'],
 ['Finishing cloth','These 16 picks are a sample. Actual weaving requires secured ends, removal and finishing. This fictional workshop is not an industrial reconstruction.']
 ];
 const [heading,copy]=pages[page];
 popup(heading,`<p>${copy}</p><p class="subtext">${page+1}/3 · <a href="https://manchesterhistoric.org/millyard-museum-2/" target="_blank" rel="noopener noreferrer">Millyard Museum</a> · <a href="https://manchesterhistoric.org/wp-content/uploads/2023/01/Amoskeag.pdf" target="_blank" rel="noopener noreferrer">Amoskeag records</a> · <a href="https://schachtspindle.com/blogs/faqs/weaving-terms" target="_blank" rel="noopener noreferrer">Weaving terms</a></p>`,[
 ...(page<2?[{label:'Next note',fn:()=>showManchester(page+1)}]:[]),...(page>0?[{label:'Previous note',secondary:true,fn:()=>showManchester(page-1)}]:[]),{label:'Help',secondary:true,fn:showHelp},{label:'Close',secondary:true,fn:closePopup}]);
}
function clearLoom(){
 pendingCommission=null;
 // Cancel uncommitted mechanical movement, never delete completed records.
 const key=orderRunning()?order.key:null;
 order=key?{key,chosenBand:-1,hint:false,independent:0,assisted:0,repeated:0,kind:'independent',repeatEnd:0,stopRepeat:false}:null;
 tutorial.active=false;clearClue();applyGuidancePresentation();S.started=true;
 resetSample(true);previewDismissed=true;updateSwatchDock();closePopup();updateTargets();saveCheckpoint();toastMsg('The loom is clear.');announce('The loom is clear. Your collected samples are preserved.');
}
function confirmClear(){
 popup('Clear the loom?',`<p>Remove current cloth? Collected samples stay.</p>`,[{label:'Keep cloth',fn:closePopup},{label:'Clear loom',secondary:true,fn:clearLoom}]);
}
function confirmRestart(){confirmClear();}
function showHelp(){
 markVisitorInteraction();SFX.play('inspect');
 popup('Workshop notes','<p>Explore the machinery. Ask only when needed.</p>',[
 {label:'Close',fn:closePopup},
 ...(S.started&&S.phase!=='complete'?[{label:'Clue',fn:()=>requestClue()}]:[]),
 ...(!orderRunning()?[{label:tutorial.active?'Free weaving':'Guided pick',secondary:true,fn:tutorial.active?exitGuidedMode:replayTutorial}]:[]),
 ...(canRepeat()?[{label:'Repeat band',secondary:true,fn:()=>{closePopup();repeatCurrentBand();}}]:[]),
 {label:'Keys',secondary:true,fn:showKeys},{label:'Materials',secondary:true,fn:showChoices},
 {label:'Manchester',secondary:true,fn:()=>showManchester(0)},{label:'Clear loom',secondary:true,fn:confirmClear}
 ]);
}
function showKeys(){
 popup('Workshop keys','<dl class="keyList"><dt>1–6</dt><dd>Yarn</dd><dt>Q W E R</dt><dd>Treadles</dd><dt>S</dt><dd>Shuttle</dd><dt>B</dt><dd>Beater</dd><dt>M / F</dt><dd>Sound / fullscreen</dd><dt>Drag / scroll</dt><dd>View / zoom</dd><dt>Right-click</dt><dd>Inspect</dd></dl>',[
 {label:controlsVisible?'Hide tools':'Show tools',fn:()=>{controlsVisible=!controlsVisible;showKeys();}},
 {label:'Help',secondary:true,fn:showHelp},{label:'Close',secondary:true,fn:closePopup}]);
}
function nameForYarn(i){return 'Yarn bobbin'+(i?'.'+String(i).padStart(3,'0'):'');}
function nameForTreadle(i){return 'Foot treadle'+(i?'.'+String(i).padStart(3,'0'):'');}
const definitions=[];
for(let i=0;i<6;i++)definitions.push({id:'yarn'+i,name:nameForYarn(i),label:PALETTE[i].name,kind:'yarn',action:()=>chooseYarn(i)});
for(let i=0;i<4;i++)definitions.push({id:'treadle'+i,name:nameForTreadle(i),label:'Treadle '+(i+1),kind:'treadle',action:()=>pressTreadle(i)});
definitions.push({id:'shuttle',name:'Shuttle body',label:'Shuttle',kind:'shuttle',action:throwShuttle});
definitions.push({id:'beater',name:'Reed frame.001',label:'Beater',kind:'beater',action:beat});
definitions.push({id:'sample_plain',name:'Sample frame',label:'Plain weave',kind:'pattern',action:()=>changePattern('plain')});
definitions.push({id:'sample_twill',name:'Sample frame.001',label:'2/2 twill',kind:'pattern',action:()=>changePattern('twill')});
definitions.push({id:'sample_basket',name:'Sample frame.002',label:'Basket weave',kind:'pattern',action:()=>changePattern('basket')});
definitions.push({id:'help',name:'Pinned paper',label:'Commission',kind:'help',action:openCommission});
// Discovery targets remain readable even when they are not the current weaving action.
for(const [id,name,label,topic] of [
 ['warp','91 individually spaced warp threads','Inspect the warp','warp'],
 ['cloth','Partly woven cloth','Inspect the growing cloth','cloth'],
 ['basket','Willow basket','Inspect the yarn basket','basket'],
 ['frame','Loom upright','Inspect the wooden loom frame','frame'],
 ['roller','Crown roller','Inspect the loom roller','roller'],
 ['ratchet','Brass ratchet wheel','Inspect the ratchet','ratchet'],
 ['reed','Reed threads','Inspect the reed threads','reed'],
 ['paper','Notes board','Inspect the workshop notes','paper'],
 ['mill','Far factory block','Learn about Manchester mills','mill']
 ])definitions.push({id,name,label,kind:'explore',topic});

let pull=null;
function cancelPull(){
 if(!pull)return;
 pull.cancel();
 if(!S.anim.length&&S.phase===pull.phase)pull.pose(0);
 pull=null;
}
window.addEventListener('blur',cancelPull);
function enablePull(b,def){
 const pass=def.kind==='shuttle';
 let suppress=false;
 b.style.touchAction='none';
 b.addEventListener('pointerdown',e=>{
  suppress=false;
  if(!e.isPrimary||e.button!==0||pull||!allowedTarget(def)||order?.repeatEnd||!dialog.hidden)return;
  const v=r.center(def.name),start=r.project(v),contact=fellY()+FELL_HEIGHT/16+.052;
  if(pass)v[0]=S.direction*SHUTTLE_X;else v[1]=contact;
  const end=r.project(v);
  if(!start||!end||Math.abs(pass?end.x-start.x:end.y-start.y)<1)return;
  pull={id:e.pointerId,phase:S.phase,p:0,moved:false,cancel(){suppress=true},
    axis:pass?'clientX':'clientY',origin:pass?e.clientX:e.clientY,
    span:pass?end.x-start.x:end.y-start.y,
    pose:p=>pass?slide(S.direction,p):lowerReed(p,contact)};
  b.setPointerCapture(e.pointerId);
 });
 b.addEventListener('pointermove',e=>{
  if(pull?.id!==e.pointerId)return;
  const d=e[pull.axis]-pull.origin;
  if(!pull.moved&&Math.abs(d)<5)return;
  pull.moved=true;pull.p=Math.max(0,Math.min(.96,d/pull.span));
  pull.pose(pull.p);
 });
 b.addEventListener('pointerup',e=>{
  if(pull?.id!==e.pointerId)return;
  const {p,moved}=pull;
  if(!moved){pull=null;return}
  suppress=true;
  if(p<.08){cancelPull();return}
  pull=null;closeInfo();def.action(p);
 });
 // A captured drag can also dispatch a click. Keep ordinary taps and keyboard activation.
 b.addEventListener('click',e=>{if(suppress&&e.detail){e.stopImmediatePropagation();suppress=false}},true);
 for(const type of ['lostpointercapture','pointercancel'])b.addEventListener(type,e=>{
  if(pull?.id===e.pointerId)cancelPull();
 });
}
function addTargets(){
 for(const def of definitions){
  const button=document.createElement('button');button.type='button';
  button.className='target '+(def.kind==='explore'?'explore':def.kind);
  button.style.left=button.style.top='-200px'; // Avoid a false hover before first projection.
  button.dataset.action=def.id;
  const tip=def.kind==='shuttle'?'Slide or tap the shuttle':def.kind==='beater'?'Pull or tap the beater':def.label;
  button.innerHTML=`<span class="tip">${tip}</span>`;
  button.setAttribute('aria-label',def.label);
  if(def.kind==='beater'||def.kind==='shuttle')enablePull(button,def);
  const part=n(def.name);
  if(part){
   button.addEventListener('pointerenter',()=>{part.pointed=true;if(!S.anim.length)markVisitorInteraction()});
   button.addEventListener('pointercancel',()=>{part.pointed=false});
   button.addEventListener('pointerleave',()=>{part.pointed=false});
   button.addEventListener('focus',()=>{part.keyFocus=button.matches?.(':focus-visible');if(part.keyFocus)markVisitorInteraction()});
   button.addEventListener('blur',()=>{part.keyFocus=false});
  }
  button.onclick=()=>{
   markVisitorInteraction();
   if(def.kind==='help'){openCommission();return;}
   if(def.id==='paper'){showHelp();return;}
   if(def.id==='mill'){showManchester();return;}
   if(def.kind==='pattern'&&selectCommissionPattern(def.id.slice(7)))return;
   if(def.id==='cloth'&&!tutorial.active){openLiveSwatch();return;}
   if(!S.started){S.started=true;if(S.phase==='choose')S.phase='treadle';closePopup();}
   const canAct=allowedTarget(def);
   if(def.kind==='explore'){showInfo(def,true);return;}
   if(!canAct){recoverAction();return;}
   // A finished pattern's frame is an invitation to inspect it again; the
   // adjacent check mark can open it even while weaving a different pattern.
   if(def.kind==='pattern'&&!tutorial.active&&S.pattern===def.id.slice(7)&&S.phase==='complete'&&completedSwatches[S.pattern]){
     openCompletedSwatch(S.pattern);return;
   }
   // Inspecting a sample should never destroy work in progress without notice.
   if(def.kind==='pattern'&&orderRunning()){showInfo(def,true);return;}
   if(pendingCommission&&def.kind!=='explore'){toastMsg('Choose a sample.');return;}
   if(def.kind==='pattern'&&S.pick>0&&S.pick<16){
     const newKey=def.id.replace('sample_','');
     if(newKey===S.pattern){showInfo(def,true);return;}
     const note=noteFor(def);
     popup('Try '+note.title+'?',`<p>Clear ${S.pick} unfinished picks?</p>`,[
      {label:'Keep cloth',fn:closePopup},
      {label:'New pattern',secondary:true,fn:()=>{closePopup();def.action();showInfo(def,true);}}
     ]);
     return;
   }
   // Working objects perform their action; workshop notes remain opt-in.
   closeInfo();def.action(); // Working parts stay unobstructed; notes are opt-in.
   if(tutorial.active){button.classList.remove('clicked');void button.offsetWidth;button.classList.add('clicked');}
  };
  button.addEventListener('contextmenu',e=>{e?.preventDefault?.();markVisitorInteraction();showInfo(def,true);});
  overlay.append(button);els.set(def.id,button);
 }
}
const allowedTarget=def=>{
 if(def.kind==='help'||def.kind==='explore')return true;
 if(S.anim.length)return false;
 if(def.kind==='pattern'||def.kind==='yarn')return S.phase==='choose'||S.phase==='treadle'||S.phase==='complete';
 if(def.kind==='treadle')return S.phase==='treadle';
 if(def.kind==='shuttle')return S.phase==='shuttle';
 if(def.kind==='beater')return S.phase==='beat';
 return false;
};
function updateTargets(){
 const focus=[];
 for(const def of definitions){
  const button=els.get(def.id);if(!button)continue;
  const valid=allowedTarget(def);
  const highlight=valid && ((tutorial.active&&((S.phase==='treadle'&&def.id==='treadle'+indexOfShed())||(S.phase==='shuttle'&&def.id==='shuttle')||(S.phase==='beat'&&def.id==='beater')))||def.id===explicitClueTarget());
  button.classList.toggle('active',!!highlight);button.classList.toggle('dim',tutorial.active&&!valid);
  button.classList.toggle('selected',def.kind==='pattern'&&def.id==='sample_'+S.pattern||def.kind==='yarn'&&def.id==='yarn'+S.selected);
  button.disabled=false; // every physical hotspot can open an information note
  const node=n(def.name);
  // Give available choices equal edge light, including all four treadles.
  if(node){
   node.dim=1;
   node.edge=highlight ? .64 : def.kind==='explore' ? .055 : valid ? .28 : .12;
   if(highlight)focus.push(def);
  }
 }
 // Only the guided pick or a requested clue singles out a puzzle answer.
 pendingFocus=focus;
 stopAttention(true);
 const target=definitions.find(d=>els.get(d.id)?.classList.contains('active'));
 if(target && tutorial.active && S.started)r.focusOn?.(target.name);
 $('#status').textContent=tutorial.active?nextActionSpec().label:WEAVES[S.pattern].name+' · '+S.pick+'/16 picks';
 bubble.textContent='';bubble.hidden=true;
 $('#pickCount').textContent=String(S.pick).padStart(2,'0');
 updateActionDock();
}
function layOut(){const centers=[];for(const def of definitions){const obj=n(def.name),button=els.get(def.id);if(!obj){button.hidden=true;continue;}
 const anchor=r.center(def.name); if(!anchor){button.hidden=true;continue;}
 if(def.kind==='treadle')anchor[1]+=.025;
 if(def.kind==='yarn')anchor[1]-=obj.transform.dy||0;
 if(def.kind==='help')anchor[2]+=.05;
 if(def.kind==='explore'){
  // Warp and reed vertices are offset from their object origins in this loom.
  if(def.id==='warp'){anchor[0]=.83;anchor[1]=2.44;anchor[2]=.18;}
  if(def.id==='cloth'){anchor[0]+=.72;anchor[1]=S.pick?(FELL_BASE+fellY())*.5:.74;}
  if(def.id==='reed'){anchor[0]-=.52;anchor[1]+=.85;anchor[2]+=.235;}
  if(def.id==='frame'){anchor[1]+=.4;}
 }
 const s=r.project(anchor);if(!s||s.z>1||s.z< -1){button.hidden=true;continue;}
 button.hidden=s.x<0||s.y<0||s.x>canvas.clientWidth||s.y>canvas.clientHeight;button.style.left=s.x+'px';button.style.top=s.y+'px';
 obj.cuePoint=s;
 if(!button.hidden)centers.push({x:s.x,y:s.y,button});}
 // Limit only crowded hit boxes. A hint must never steal the center of a neighbor.
 for(const a of centers){
  let w=150,h=123;
  for(const b of centers){
   const dx=Math.abs(a.x-b.x),dy=Math.abs(a.y-b.y);
   if(a===b||dx>100||dy>95)continue;
   if(dx>dy)w=Math.min(w,dx*1.24);else h=Math.min(h,dy*1.24);
  }
  a.button.style.maxWidth=Math.max(12,w)+'px';a.button.style.maxHeight=Math.max(12,h)+'px';
 }
 // The compact fixed control keeps instructions readable even when the target is off-screen.
 bubble.hidden=true;
 layOutPatternMarks();
}
let initialized=false;
function frame(now){const dt=Math.min(.05,Math.max(0,(now-tick)/1000));tick=now;
 const hadMotion=S.anim.length>0;
 if(dialog.hidden)for(let i=S.anim.length-1;i>=0;i--){const a=S.anim[i];a.age+=dt*(order?.repeatEnd?2.2:1);let t=Math.min(1,a.age/a.duration);a.onMove(t);if(t>=1){a.onDone();S.anim.splice(i,1);}}
 if(hadMotion&&!S.anim.length){markVisitorInteraction();if(!driveRepeat()){updateTargets();if(S.phase==='complete'&&dialog.hidden)finishSample();}}
 hushHintsUntilIdle(now);
 r.render(dt);layOut();
 FX.update(dt);totalFrames++;
 requestAnimationFrame(frame);
}
function assertScene(){
 const required=['Shuttle body','Shuttle bobbin','Reed frame.001','Partly woven cloth','Foot treadle','Yarn bobbin','Sample frame.002','91 individually spaced warp threads'];
 const missing=required.filter(k=>!n(k));if(missing.length)throw Error('The selected GLB lacks interaction nodes: '+missing.join(', '));
}
function init(){
 const stats=r.load(window.LOOM_MODEL_GLB_BASE64);assertScene();const resumed=restoreCheckpoint();if(resumed&&S.pick===0)previewDismissed=true;resetMechanics();
 r.setClothCanvas(colorCanvas);repaintCloth();S.patternIndex=WEAVES[S.pattern].index;
 addTargets();createPatternMarks();initOrderControls();syncSoundControl();applyGuidancePresentation();updateTargets();updateSwatchDock();
 $('#modelMeta').textContent=`Source: Millyard_Loom_Reference_Yarn.glb · ${stats.nodes} scene objects`;
 $('#loading').hidden=true;
 if(Object.keys(orderJournal).length&&!previousTutorial){tutorial.active=false;applyGuidancePresentation();}
 checkpointReady=true;
 if(resumed){
  popup('Continue your weaving',`<p>${WEAVES[S.pattern].name} · ${S.pick}/16 picks</p>`,[{label:'Resume weaving',fn:startLoom},{label:'Clear loom',secondary:true,fn:confirmClear}]);
 }else{
  closePopup();updateTargets();commissionSlip.focus?.({preventScroll:true});
 }

 initialized=true;
 requestAnimationFrame(t=>{tick=t;frame(t);});
 window.__woven={ready:true,workshop:{get active(){return order;},journal:orderJournal,showOrders,showChapter,beginOrder:confirmOrder,revealClue:revealOrderClue,repeatBand:repeatCurrentBand,nextChapter,chapterUnlocked,showEnding},clearLoom:confirmClear,requestClue,model:stats,state:S,tutorial,selectYarn:chooseYarn,pressTreadle,throwShuttle,beat,changePattern,replayTutorial,renderer:r,effects:FX,sounds:SFX,inspect:(id)=>{const def=definitions.find(d=>d.id===id);if(def){markVisitorInteraction();showInfo(def,true);}},getHintState:()=>({lastVisitorInteraction,attentionShown,delay:PLUCK_INTERVAL_MS,focusCount:pendingFocus.length}),advanceHintClock:hushHintsUntilIdle,savePNG,completedSwatches,openCompletedSwatch,openLiveSwatch,getSwatchImage:(key)=>completedSwatches[key]?swatchDataURL(key,completedSwatches[key].rows):null};
}
function fail(err){console.error(err);$('#loading').hidden=true;dialog.hidden=true;const fatal=$('#fatal');fatal.hidden=false;fatal.textContent='The workshop could not finish loading. Check that all project files are present, then try again.';const retry=document.createElement('button');retry.type='button';retry.textContent='Try again';retry.addEventListener('click',()=>window.location.reload());fatal.append(retry);retry.focus?.();}
window.addEventListener('resize',()=>{r.resize();layOut();});
window.addEventListener('pagehide',saveCheckpoint);
window.addEventListener('keydown',e=>{
 markVisitorInteraction();
 if(pull){cancelPull();if(e.key==='Escape')return;}
 if(e.key.toLowerCase()==='f'&&!e.ctrlKey&&!e.altKey&&!e.metaKey){
   const app=$('#app');
   if(document.fullscreenElement) document.exitFullscreen?.().catch?.(()=>{});
   else app?.requestFullscreen?.().catch?.(()=>{});
   return;
 }
 if(e.key==='Escape'&&!dialog.hidden){closePopup();return;}
 if(e.key==='Tab'&&!dialog.hidden){const items=Array.from(dialog.querySelectorAll?.('a[href],button:not([disabled]),[tabindex="0"]')||actions.children);const first=items[0],last=items[items.length-1];if(e.shiftKey&&(document.activeElement===first||!items.includes(document.activeElement))){e.preventDefault();last?.focus?.();}else if(!e.shiftKey&&(document.activeElement===last||!items.includes(document.activeElement))){e.preventDefault();first?.focus?.();}return;}
 if(e.key==='Escape'&&pendingCommission){pendingCommission=null;updateTargets();return;}
 if(e.key==='Escape'&&infoPanel&&!infoPanel.hidden){markVisitorInteraction();closeInfo();return;}
 if(e.key.toLowerCase()==='m'&&!e.ctrlKey&&!e.altKey&&!e.metaKey){markVisitorInteraction();toggleSound();toastMsg(SFX.muted?'Loom sounds muted':'Loom sounds on',true);return;}
 if(e.key==='?'||e.key.toLowerCase()==='h'){showHelp();return;}
 if(!dialog.hidden||e.repeat||e.ctrlKey||e.altKey||e.metaKey)return;
 if(/^[1-6]$/.test(e.key))chooseYarn(+e.key-1);
 if(['q','w','e','r'].includes(e.key.toLowerCase()))pressTreadle(['q','w','e','r'].indexOf(e.key.toLowerCase()));
 if(e.key.toLowerCase()==='s')throwShuttle();
 if(e.key.toLowerCase()==='b')beat();
 if(tutorial.active&&e.code==='Space'&&!e.target?.closest?.('button, input, select, textarea, a')){e.preventDefault();nextActionSpec().run();}
});
helpBtn.addEventListener('click',showHelp);
soundBtn.addEventListener('click',()=>{markVisitorInteraction();toggleSound();});
resetViewBtn.addEventListener('click',()=>{markVisitorInteraction();r.resetView?.();});
workshopBtn.addEventListener('click',showOrders);
commissionSlip.addEventListener('click',openCommission);
clearBtn.addEventListener('click',confirmClear);
clueBtn.addEventListener('click',()=>requestClue());
clueClose.addEventListener('click',()=>{clearClue();updateTargets();clueBtn.focus?.();});
shuttleBtn.addEventListener('click',()=>{if(dialog.hidden)throwShuttle();});
beaterBtn.addEventListener('click',()=>{if(dialog.hidden)beat();});
repeatBand.addEventListener('click',()=>{if(dialog.hidden)repeatCurrentBand();});
nextAction.addEventListener('click',()=>{if(!dialog.hidden||!tutorial.active)return;if(S.anim.length){recoverAction();return;}closeInfo();nextActionSpec().run();});
// Free exploration camera; drag only the bare scene, not physical-object targets.
let drag=null;
canvas.addEventListener?.('pointerdown',e=>{
 if(!dialog.hidden)return;
 drag={x:e.clientX,y:e.clientY,pointerId:e.pointerId};
 canvas.setPointerCapture?.(e.pointerId);markVisitorInteraction();closeInfo();
});
canvas.addEventListener?.('pointermove',e=>{
 if(!drag || e.pointerId!==drag.pointerId)return;
 const dx=e.clientX-drag.x,dy=e.clientY-drag.y;
 drag.x=e.clientX;drag.y=e.clientY;r.panPixels?.(dx,dy);markVisitorInteraction();
});
canvas.addEventListener?.('pointerup',()=>{drag=null;});
canvas.addEventListener?.('pointercancel',()=>{drag=null;});
canvas.addEventListener?.('wheel',e=>{
 if(!dialog.hidden)return;
 e.preventDefault?.();r.zoomBy?.(e.deltaY);markVisitorInteraction();
},{passive:false});
canvas.addEventListener?.('dblclick',()=>{r.resetView?.();markVisitorInteraction();});
infoClose?.addEventListener?.('click',()=>{markVisitorInteraction();closeInfo();});
swatchOpen?.addEventListener?.('click',()=>openLiveSwatch());
swatchHide?.addEventListener?.('click',()=>{previewDismissed=true;updateSwatchDock();markVisitorInteraction();});
// Returning to the room starts a fresh idle interval.
document.addEventListener?.('visibilitychange',markVisitorInteraction);
document.addEventListener?.('pointerdown',()=>markVisitorInteraction(),{passive:true});
document.addEventListener?.('wheel',()=>markVisitorInteraction(),{passive:true});

try{init();}catch(err){fail(err);}
})();
