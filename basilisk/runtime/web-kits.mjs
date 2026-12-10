import {check,newWorld,snapshot,restore,apply,discover,advance,affordances,interact} from './core.mjs';
import {streamFile} from './stream-client.mjs';
import {linearDecision} from './intelligence.mjs';
// Product-specific runtime Kits; the supplied API must be the installed Nexus package.
export function createBasiliskRuntime(api,configuration,initial){
 const config=structuredClone(check(configuration));
 for(const name of ['createEngine','defineRuntimeKit','defineResource'])if(typeof api?.[name]!=='function')throw Error('Missing Nexus public API: '+name);
 const engine=api.createEngine({tick:{maxDelta:.25}}),resource=api.defineResource('basilisk.world.v1');
 const initialState=restore(snapshot(initial??newWorld(config),config)).state;
 const copy=s=>restore(snapshot(s,config)).state;
 const current=()=>engine.world.getResource(resource);
 const mutate=fn=>engine.world.atomic(()=>{const next=copy(current()),result=fn(next);engine.world.setResource(resource,next);return result;});
 const fluid=api.defineRuntimeKit({id:'basilisk-fluid-v1',provides:['basilisk:fluid'],bindings:{basiliskFluid:streamFile}});
 const semantic=api.defineRuntimeKit({id:'basilisk-semantic-v1',requires:['basilisk:fluid'],provides:['basilisk:semantic'],bindings:{basiliskDecision:linearDecision,basiliskAffordances:affordances}});
 let observation;
 const execution=api.defineRuntimeKit({id:'basilisk-world-v1',requires:['basilisk:semantic'],provides:['basilisk:world'],bindings:{basiliskActivate:interact},resources:{resource},initWorld:({world:w})=>w.setResource(resource,initialState),systems:[{phase:'simulate',system:()=>mutate(s=>advance(s,config,observation))}]});
 for(const kit of [fluid,semantic,execution])engine.installKit(kit);
 const runtime={engine, get config(){return structuredClone(config);},get state(){return copy(current());},apply:p=>mutate(s=>apply(s,p,config)),discover:id=>mutate(s=>discover(s,id,config)),affordances:obs=>engine.kitBindings.basiliskAffordances(current(),config,obs),interact:(obs,request)=>mutate(s=>engine.kitBindings.basiliskActivate(s,config,obs,request)),tick:value=>{observation=value;try{return engine.tick(.25);}finally{observation=undefined;}},save:()=>snapshot(current(),config),restore:raw=>{const saved=restore(raw);if(JSON.stringify(saved.config)!==JSON.stringify(config))throw Error('Snapshot configuration differs; reopen matching profile');mutate(s=>Object.assign(s,saved.state));}};
 return runtime;
}
