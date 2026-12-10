// Product-level semantic policy; the existing world Kit owns all mutations.
const forms={arcane:['aurora forge','gravity river','star gate','crystal beacon'],genesis:['luminous grove','floating reef','spore garden','living bridge']};
const vocab=[['energy','light','fire'],['water','flow','gravity'],['plant','growth','wind'],['stone','metal','sound']];
const uint=n=>Number.isInteger(n)&&n>=0&&n<=0xffffffff;
const int=(n,a,b)=>Number.isSafeInteger(n)&&n>=a&&n<=b;
const hash=(s,h=2166136261)=>{for(let i=0;i<s.length;i++)h=Math.imul(h^s.charCodeAt(i),16777619)>>>0;return h;};
const boundedTags=tags=>[...new Set(tags)].slice(0,12);
const concepts=vocab.flat(),MAX_WEIGHT=4095;
const capped=(n,increment)=>Math.min(MAX_WEIGHT,n+increment);
export const causalEnabled=config=>config.semantic.evolution?.enabled===true&&config.semantic.evolution.causalFeedback===true;
export const gameplayEnabled=config=>causalEnabled(config)&&config.semantic.evolution.capabilityGameplay!==undefined;
// Small executable port vocabulary, not a catalog of player abilities. Seed tags
// supply compatible ports; observed graph edges determine which compositions exist.
const ports=Object.freeze({
 'charge.out':['energy','light','fire','water','flow','wind','gravity'],
 'charge.in':['energy','light','water','plant','growth','stone','metal','sound'],
 'space.motion':['water','flow','wind','gravity'],
 'space.anchor':['stone','metal','plant','growth','energy','light']
});
const operators=Object.freeze([
 {id:'basilisk.charge.transfer/v1',out:'charge.out',in:'charge.in'},
 {id:'basilisk.region.traverse/v1',out:'space.motion',in:'space.anchor'}
]);
function portOf(sector,port){
 const matches=sector.seeds.flatMap(seed=>seed.tags.filter(tag=>ports[port].includes(tag)).map(tag=>({seedId:seed.seedId,tag,score:seed.fitness+(sector.attention.tags[concepts.indexOf(tag)]??0)})));
 matches.sort((a,b)=>b.score-a.score||a.seedId-b.seedId||concepts.indexOf(a.tag)-concepts.indexOf(b.tag));
 return matches[0];
}
// Affordances are projections of the existing graph, not independently stored skills.
export function composeAffordances(state,config,observation){
 if(!gameplayEnabled(config)||!observation)return [];
 const o=normalizeObservation(state,observation),from=state.sectors[o.region],to=state.sectors[o.target],g=config.semantic.evolution.capabilityGameplay;
 const edge=neighbors(from.id,state.sectors.length).indexOf(to.id);
 if(edge<0||!from.discovered||from.attention.links[edge]<g.minLinkWeight)return [];
 const offers=[];
 for(const op of operators){
  const a=portOf(from,op.out),b=portOf(to,op.in);if(!a||!b)continue;
  const traversal=op.id==='basilisk.region.traverse/v1';
  const amount=traversal?g.traversalCost:Math.min(g.transferLimit,from.charge,config.nexus.maxCharge-to.charge);
  if(amount<=0||from.charge<amount||(!traversal&&!to.discovered))continue;
  offers.push({id:`${op.id}:${from.id}:${to.id}:${a.seedId}:${b.seedId}:${a.tag}:${b.tag}`,revision:state.revision,capability:op.id,source:from.id,target:to.id,sourceSeed:a.seedId,targetSeed:b.seedId,sourceTag:a.tag,targetTag:b.tag,amount,label:`${traversal?'Traverse':'Channel'} ${a.tag} → ${b.tag} · ${amount} charge`});
 }
 return offers;
}
// Authoritative invocation goes through the same existing Nexus world transaction.
// No arbitrary callbacks, model-supplied code or external byte accounting.
export function activateAffordance(state,config,observation,request,discover){
 if(!gameplayEnabled(config)||!request||typeof request.id!=='string'||request.id.length>180||request.revision!==state.revision||state.revision>Number.MAX_SAFE_INTEGER-2)throw Error('invalid or stale capability request');
 const offer=composeAffordances(state,config,observation).find(x=>x.id===request.id);
 if(!offer)throw Error('capability not available on observed graph edge');
 const progress=state.evolution.gameplay;if(progress.count>=Number.MAX_SAFE_INTEGER)throw Error('interaction limit');
 const from=state.sectors[offer.source],to=state.sectors[offer.target],traversal=offer.capability==='basilisk.region.traverse/v1';
 from.charge-=offer.amount;
 if(traversal)discover(state,to.id,config);else to.charge+=offer.amount;
 const edge=neighbors(from.id,state.sectors.length).indexOf(to.id);from.attention.links[edge]=capped(from.attention.links[edge],16);
 from.attention.weight=capped(from.attention.weight,4);to.attention.weight=capped(to.attention.weight,8);
 addTags(from.attention,[offer.sourceTag,offer.targetTag],4);addTags(to.attention,[offer.sourceTag,offer.targetTag],4);
 const f=state.evolution.feedback;f.digest=hash(`interaction:${state.tick}:${offer.id}:${offer.amount}`,f.digest);
 state.revision++;progress.count++;
 const receipt={capability:offer.capability,source:offer.source,target:offer.target,sourceSeed:offer.sourceSeed,targetSeed:offer.targetSeed,amount:offer.amount,revision:state.revision,tick:state.tick,destination:traversal?to.id:null};
 progress.last=receipt;return {...receipt};
}
function validateGameplayConfig(e){const g=e.capabilityGameplay;if(g===undefined)return;if(!e.enabled||e.causalFeedback!==true||!g||Object.keys(g).length!==3||!int(g.minLinkWeight,1,MAX_WEIGHT)||!int(g.transferLimit,1,100)||!int(g.traversalCost,1,100))throw Error('invalid capability gameplay configuration');}
function validateGameplayState(state,config){
 const g=state.evolution.gameplay;if(!gameplayEnabled(config)){if(g!==undefined)throw Error('unexpected gameplay state');return;}
 if(!g||Object.keys(g).length!==2||!int(g.count,0,Number.MAX_SAFE_INTEGER)||!(g.count===0?g.last===null:g.last&&Object.keys(g.last).length===9))throw Error('invalid capability state');
 const r=g.last;if(!r)return;
 const traversal=r.capability==='basilisk.region.traverse/v1',policy=config.semantic.evolution.capabilityGameplay;
 if(!operators.some(x=>x.id===r.capability)||!int(r.source,0,state.sectors.length-1)||!neighbors(r.source,state.sectors.length).includes(r.target)||![r.sourceSeed,r.targetSeed].every(n=>int(n,1,state.evolution.nextId-1))||!int(r.amount,1,traversal?policy.traversalCost:policy.transferLimit)||traversal&&r.amount!==policy.traversalCost||!int(r.revision,1,state.revision)||!int(r.tick,0,state.tick)||r.destination!==(traversal?r.target:null))throw Error('invalid capability receipt');
}
// Keep the same spatial topology; square worlds may exchange axes, preserving adjacency.
function realizedSector(id,count,seed){const width=Math.sqrt(count);return Number.isInteger(width)&&(seed&1)?(id%width)*width+Math.floor(id/width):id;}
export function realizationUnit(state,key){const f=state.evolution?.feedback;return f?hash(String(key),f.realizationSeed)/4294967296:.5;}
function attentionNode(id,count){return {weight:0,links:neighbors(id,count).map(()=>0),tags:concepts.map(()=>0)};}
function addTags(node,tags,amount){for(const tag of new Set(tags)){const i=concepts.indexOf(tag);if(i>=0)node.tags[i]=capped(node.tags[i],amount);}}
// The existing sector/seed graph owns feedback; only compact weights and one last observation survive.
export function normalizeObservation(state,observation){const count=state.sectors.length;
 if(observation===undefined){const region=(state.tick+state.evolution.cursor)%count;return {kind:'ambient',region,target:region,heading:null};}
 if(!observation||observation.kind!=='view'||!int(observation.region,0,count-1)||!int(observation.target,0,count-1)||!int(observation.heading,0,7)||observation.target!==observation.region&&!neighbors(observation.region,count).includes(observation.target))throw Error('invalid attention observation');
 return {kind:'view',region:observation.region,target:observation.target,heading:observation.heading};
}
export function observeAttention(state,config,observation){if(!causalEnabled(config))return;const f=state.evolution.feedback;
 // At a fixed cadence, compress older influence without retaining raw observations.
 if(state.tick%config.semantic.evolution.intervalTicks===0)for(const sector of state.sectors){const a=sector.attention;a.weight=Math.floor(a.weight*3/4);a.links=a.links.map(x=>Math.floor(x*3/4));a.tags=a.tags.map(x=>Math.floor(x*3/4));}
 const from=state.sectors[observation.region],target=state.sectors[observation.target];
 from.attention.weight=capped(from.attention.weight,1);target.attention.weight=capped(target.attention.weight,observation.kind==='view'?4:1);
 const edge=neighbors(from.id,state.sectors.length).indexOf(target.id);if(edge>=0)from.attention.links[edge]=capped(from.attention.links[edge],4);
 addTags(target.attention,target.seeds.flatMap(s=>s.tags),observation.kind==='view'?3:1);
 f.count++;f.last=observation;f.digest=hash(`${state.tick}:${observation.kind}:${from.id}:${target.id}:${observation.heading??-1}`,f.digest);
}
function weightedIndex(weights,random){const total=weights.reduce((a,b)=>a+b,0);let at=random%total;for(let i=0;i<weights.length;i++){at-=weights[i];if(at<0)return i;}return weights.length-1;}
function targetFor(state,sector,adjacent,variance,j){if(!sector.attention)return adjacent[(variance+j)%adjacent.length];const weights=adjacent.map((id,i)=>1+Math.min(24,sector.attention.links[i]+Math.floor(state.sectors[id].attention.weight/4)));return adjacent[weightedIndex(weights,(variance+j)>>>0)];}
function observedTag(state,sector,target){if(!sector.attention)return null;const local=state.sectors[target].attention;const weights=concepts.map((_,i)=>1+Math.min(32,local.tags[i]+Math.floor(sector.attention.tags[i]/2)));return concepts[weightedIndex(weights,draw(state))];}

export const evolutionDefaults=()=>({enabled:true,randomSeed:40185,intervalTicks:40,mutationRate:.15,branchingFactor:2,fantasyIntensity:.8,workBudget:8,primordial:[{sector:0,tags:['water','flow'],charge:12}]});
export function enableEvolution(config){config.semantic.evolution=evolutionDefaults();return config;}
export function validateEvolutionConfig(config){const e=config.semantic.evolution;if(e===undefined)return;if(!e||typeof e.enabled!=='boolean'||(e.causalFeedback!==undefined&&typeof e.causalFeedback!=='boolean')||!uint(e.randomSeed)||!int(e.intervalTicks,1,100000)||!int(e.branchingFactor,1,4)||!int(e.workBudget,1,64)||![e.mutationRate,e.fantasyIntensity].every(n=>typeof n==='number'&&n>=0&&n<=1)||!Array.isArray(e.primordial)||e.primordial.length>config.nexus.sectors||e.primordial.some(p=>!p||!int(p.sector,0,config.nexus.sectors-1)||!int(p.charge,1,100)||!validTags(p.tags)||!p.tags.length))throw Error('invalid evolution configuration');validateGameplayConfig(e);}
function validTags(tags){return Array.isArray(tags)&&tags.length<=12&&tags.every(t=>typeof t==='string'&&t.length<=32);}
function formFor(tags,profile,variance){const index=vocab.findIndex(group=>group.some(t=>tags.includes(t)));return forms[profile][index<0?variance%4:index];}
function draw(state){let x=state.evolution.rng||1;x^=x<<13;x^=x>>>17;x^=x<<5;state.evolution.rng=x>>>0;return state.evolution.rng;}
const neighbors=(id,count)=>{const cols=Math.ceil(Math.sqrt(count));return [id%cols>0?id-1:-1,id%cols<cols-1?id+1:-1,id-cols,id+cols].filter(x=>x>=0&&x<count);};
function fitness(seed,state,sector){const observed=sector?.attention?seed.tags.reduce((n,t)=>n+(sector.attention.tags[concepts.indexOf(t)]??0),0):0;return Math.min(100,seed.charge+seed.tags.filter(t=>state.influence.tags.includes(t)).length*5+Math.min(20,Math.floor(observed/4)));}
function manifest(state,sector,seed,config){sector.charge=Math.min(config.nexus.maxCharge,sector.charge+seed.charge);sector.form=seed.form;sector.variant=hash(`${seed.variance}:${state.tick}:${state.influence.variance}`);sector.activations=Math.min(Number.MAX_SAFE_INTEGER,sector.activations+1);}
export function initializeAttention(state,config,apply,realizationSeed){const e=config.semantic.evolution;if(!e?.enabled)return state;const causal=causalEnabled(config),seed=realizationSeed??e.randomSeed;if(!uint(seed))throw Error('invalid realization seed');state.evolution={rng:seed||1,nextId:1,births:0,branches:0,compactions:0,mutations:0,cursor:0};
 if(causal){state.evolution.feedback={realizationSeed:seed,count:0,digest:2166136261,last:null};for(const sector of state.sectors)sector.attention=attentionNode(sector.id,state.sectors.length);if(gameplayEnabled(config))state.evolution.gameplay={count:0,last:null};}
 for(const [i,p] of e.primordial.entries()){const variance=draw(state),root=hash(JSON.stringify([i,p.sector,[...p.tags].sort(),p.charge]));apply(state,{version:1,revision:state.revision,sector:causal?realizedSector(p.sector,state.sectors.length,seed):p.sector,form:formFor(p.tags,state.profile,causal?root:variance),charge:p.charge,seed:variance,source:'primordial',tags:p.tags,length:0},config,{kind:'primordial',...(causal?{root}:{})});}return state;}
// This function is reached only after the common proposal validation in apply().
export function acceptAttention(state,p,config,origin){const e=config.semantic.evolution,v=state.evolution,sector=state.sectors[p.sector],parent=origin?.parent;if(!forms[state.profile].includes(p.form)||v.nextId>=Number.MAX_SAFE_INTEGER||state.tick>Number.MAX_SAFE_INTEGER-e.intervalTicks)throw Error('invalid attention proposal');const seed={seedId:v.nextId++,parentId:parent?.seedId??null,generation:parent?Math.min(0xffffffff,parent.generation+1):0,variance:p.seed,form:p.form,charge:p.charge,source:p.source,tags:[...p.tags],count:1,fitness:0,nextEvolutionTick:state.tick+e.intervalTicks,provenance:parent?.provenance??origin?.root??hash(`${p.source}:${p.seed}`),lineage:hash(String(p.seed),parent?.lineage??2166136261)};if(sector.attention)addTags(sector.attention,seed.tags,1);seed.fitness=fitness(seed,state,sector);v.births=Math.min(Number.MAX_SAFE_INTEGER,v.births+1);if(origin?.kind==='evolution')v.branches=Math.min(Number.MAX_SAFE_INTEGER,v.branches+1);
 const same=sector.seeds.find(x=>x.form===seed.form&&x.provenance===seed.provenance);
 if(same){same.variance=hash(String(seed.variance),same.variance);same.lineage=hash(String(seed.lineage),same.lineage);same.count=Math.min(Number.MAX_SAFE_INTEGER,same.count+1);same.charge=Math.min(100,same.charge+seed.charge);same.tags=boundedTags([...same.tags,...seed.tags]);same.generation=Math.max(same.generation,seed.generation);same.fitness=fitness(same,state,sector);v.compactions=Math.min(Number.MAX_SAFE_INTEGER,v.compactions+1);}
 else if(sector.seeds.length<config.nexus.seedLimit)sector.seeds.push(seed);
 else{const weakest=sector.seeds.reduce((a,b)=>fitness(a,state,sector)<=fitness(b,state,sector)?a:b);if(seed.fitness>fitness(weakest,state,sector)){seed.lineage=hash(String(weakest.lineage),seed.lineage);sector.seeds[sector.seeds.indexOf(weakest)]=seed;}else{weakest.lineage=hash(String(seed.lineage),weakest.lineage);weakest.count=Math.min(Number.MAX_SAFE_INTEGER,weakest.count+1);weakest.variance=hash(String(seed.variance),weakest.variance);}v.compactions=Math.min(Number.MAX_SAFE_INTEGER,v.compactions+1);}
 if(sector.discovered&&(!origin||sector.seeds.includes(seed)||same))manifest(state,sector,seed,config);
 const i=state.influence;i.variance=hash(String(p.seed),i.variance);i.charge=Math.min(config.nexus.maxCharge,i.charge+p.charge);i.tags=boundedTags([...i.tags,...p.tags]);if(!origin){i.chunks=Math.min(Number.MAX_SAFE_INTEGER,i.chunks+1);state.bytes+=p.length;}state.revision++;state.last={sector:p.sector,form:p.form,deferred:!sector.discovered,source:p.source,origin:origin?.kind??'external'};return state.last;
}
export function activateAttention(state,sector,config){for(const seed of sector.seeds)manifest(state,sector,seed,config);}
export function evolveAttention(state,config,apply){const e=config.semantic.evolution;if(!e?.enabled||state.tick%e.intervalTicks!==0)return;const v=state.evolution,n=state.sectors.length;let budget=e.workBudget;
 // Round-robin sectors; rank eligible seeds by context without scanning unbounded history.
 const start=v.cursor;for(let k=0;k<n&&budget>0;k++){const sector=state.sectors[(start+k)%n];const parent=sector.seeds.filter(s=>s.nextEvolutionTick<=state.tick).sort((a,b)=>fitness(b,state,sector)-fitness(a,state,sector)||a.seedId-b.seedId)[0];if(!parent)continue;parent.nextEvolutionTick=state.tick+e.intervalTicks;parent.fitness=fitness(parent,state,sector);const adjacent=neighbors(sector.id,n);for(let j=0;j<e.branchingFactor&&budget>0;j++,budget--){const variance=draw(state),target=targetFor(state,sector,adjacent,variance,j),mutate=draw(state)/4294967296<e.mutationRate;let tags=[...parent.tags],form=parent.form;if(mutate){const group=vocab[draw(state)%vocab.length],tag=observedTag(state,sector,target)??group[draw(state)%group.length];tags=boundedTags([...tags,tag]);if(draw(state)/4294967296<e.fantasyIntensity)form=sector.attention?formFor([tag],state.profile,variance):forms[state.profile][draw(state)%4];v.mutations=Math.min(Number.MAX_SAFE_INTEGER,v.mutations+1);}const charge=Math.max(1,Math.min(100,Math.floor(parent.charge/2)+1+variance%4));apply(state,{version:1,revision:state.revision,sector:target,form,charge,seed:hash(`${variance}:${parent.variance}:${state.influence.variance}${v.feedback?':'+v.feedback.digest:''}`),source:parent.source,tags,length:0},config,{kind:'evolution',parent});}v.cursor=(sector.id+1)%n;}
}
export function validateAttentionState(state,config){const e=config.semantic.evolution;if(!e?.enabled){if(state.evolution!==undefined)throw Error('unexpected evolution state');return;}const v=state.evolution;if(!v||!uint(v.rng)||!int(v.nextId,1,Number.MAX_SAFE_INTEGER)||![v.births,v.branches,v.compactions,v.mutations].every(n=>int(n,0,Number.MAX_SAFE_INTEGER))||!int(v.cursor,0,state.sectors.length-1))throw Error('invalid evolution state');const f=v.feedback;
 if(causalEnabled(config)){if(!f||Object.keys(f).length!==4||!uint(f.realizationSeed)||!uint(f.digest)||f.count!==state.tick||!int(f.count,0,Number.MAX_SAFE_INTEGER)||!(f.count===0?f.last===null:f.last&&Object.keys(f.last).length===4))throw Error('invalid feedback state');
 if(f.last){const o=f.last;if(o.kind==='ambient'){if(!int(o.region,0,state.sectors.length-1)||o.target!==o.region||o.heading!==null)throw Error('invalid ambient observation');}else normalizeObservation(state,o);}
 for(const sector of state.sectors){const a=sector.attention;if(!a||Object.keys(a).length!==3||!int(a.weight,0,MAX_WEIGHT)||!Array.isArray(a.links)||a.links.length!==neighbors(sector.id,state.sectors.length).length||!Array.isArray(a.tags)||a.tags.length!==concepts.length||![...a.links,...a.tags].every(x=>int(x,0,MAX_WEIGHT)))throw Error('invalid attention weights');}}
 else if(f!==undefined||state.sectors.some(s=>s.attention!==undefined))throw Error('unexpected feedback state');
 validateGameplayState(state,config);const ids=new Set();for(const sector of state.sectors)for(const s of sector.seeds){if(!int(s.seedId,1,v.nextId-1)||ids.has(s.seedId)||!(s.parentId===null||int(s.parentId,1,s.seedId-1))||!uint(s.generation)||!uint(s.provenance)||!uint(s.lineage)||!int(s.fitness,0,100)||!int(s.nextEvolutionTick,0,Number.MAX_SAFE_INTEGER)||!forms[state.profile].includes(s.form))throw Error('invalid attention record');ids.add(s.seedId);}}
