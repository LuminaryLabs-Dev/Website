import {realizationUnit} from '../runtime/attention.mjs';
// Product scene descriptors only. NexusGL owns the geometry/material execution.
const norm=v=>{const n=Math.hypot(...v);return v.map(x=>x/n);};
const cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]];
const dot=(a,b)=>a.reduce((s,x,i)=>s+x*b[i],0);
const clamp=(x,a,b)=>Math.max(a,Math.min(b,x));
const tau=Math.PI*2;
export const EYE_HEIGHT=1.72;
export const MAX_PITCH=Math.PI*.43;
export const spawnCamera=()=>({x:0,z:-4,yaw:Math.PI,pitch:-.04});
export function look(camera,dx,dy){return {...camera,yaw:((camera.yaw+dx)%tau+tau)%tau,pitch:clamp((camera.pitch??-.16)+dy,-MAX_PITCH,MAX_PITCH)};}
export function multiply(a,b){return Array.from({length:16},(_,i)=>{const r=i%4,c=Math.floor(i/4);return [0,1,2,3].reduce((v,k)=>v+a[k*4+r]*b[c*4+k],0);});}
export function cameraMatrix(camera,aspect){
 const pitch=clamp(camera.pitch??-.16,-MAX_PITCH,MAX_PITCH),f=[Math.sin(camera.yaw)*Math.cos(pitch),Math.sin(pitch),-Math.cos(camera.yaw)*Math.cos(pitch)];
 const z=f.map(x=>-x),x=norm(cross([0,1,0],z)),y=cross(z,x),eye=[camera.x,EYE_HEIGHT,camera.z];
 const view=[x[0],y[0],z[0],0,x[1],y[1],z[1],0,x[2],y[2],z[2],0,-dot(x,eye),-dot(y,eye),-dot(z,eye),1];
 const near=.12,far=145,k=1/Math.tan(68*Math.PI/360),projection=[k/aspect,0,0,0,0,k,0,0,0,0,(far+near)/(near-far),-1,0,0,2*far*near/(near-far),0];
 return multiply(projection,view);
}
export const layout=count=>({columns:Math.ceil(Math.sqrt(count)),spacing:14});
export function sectorAt(camera,count){const {columns,spacing}=layout(count),x=Math.floor((camera.x+spacing/2)/spacing),z=Math.floor((camera.z+spacing/2)/spacing),id=z*columns+x;return x>=0&&x<columns&&z>=0&&id<count?id:-1;}
// Quantize the actual view direction to one of eight headings; look into a valid adjacent region.
export function observeView(camera,count){const region=sectorAt(camera,count);if(region<0)return undefined;const {columns}=layout(count),x=region%columns,z=Math.floor(region/columns),heading=((Math.round(camera.yaw/(Math.PI/4))%8)+8)%8;
 const sx=Math.sin(camera.yaw),sz=-Math.cos(camera.yaw);let tx=x,tz=z;
 if(Math.abs(sx)>Math.abs(sz))tx+=Math.sign(sx);else tz+=Math.sign(sz);
 const next=tz*columns+tx,target=tx>=0&&tx<columns&&tz>=0&&next<count?next:region;
 return {kind:'view',region,target,heading};}
export function applyTraversal(camera,receipt,count){
 if(receipt?.destination===null)return camera;
 if(receipt?.capability!=='basilisk.region.traverse/v1'||!Number.isSafeInteger(receipt.destination)||receipt.destination<0||receipt.destination>=count||receipt.destination!==receipt.target)throw Error('invalid traversal receipt');
 const {columns,spacing}=layout(count);return {...camera,x:receipt.destination%columns*spacing,z:Math.floor(receipt.destination/columns)*spacing};
}
export function move(camera,keys,dt,count){
 const c=look(camera,((keys.has('ArrowRight')?1:0)-(keys.has('ArrowLeft')?1:0))*dt*1.65,((keys.has('PageUp')?1:0)-(keys.has('PageDown')?1:0))*dt*1.2);
 const forward=(keys.has('KeyW')||keys.has('ArrowUp')?1:0)-(keys.has('KeyS')||keys.has('ArrowDown')?1:0),side=(keys.has('KeyD')?1:0)-(keys.has('KeyA')?1:0),speed=(keys.has('ShiftLeft')||keys.has('ShiftRight')?8:4.6)*dt/Math.max(1,Math.hypot(forward,side));
 const next={...c,x:c.x+(Math.sin(c.yaw)*forward+Math.cos(c.yaw)*side)*speed,z:c.z+(-Math.cos(c.yaw)*forward+Math.sin(c.yaw)*side)*speed};
 return sectorAt(next,count)<0?c:next;
}
const tr=(x,y,z,sx,sy,sz,a=0)=>[Math.cos(a)*sx,0,-Math.sin(a)*sx,0,0,sy,0,0,Math.sin(a)*sz,0,Math.cos(a)*sz,0,x,y,z,1];
function mesh(id,positions,indices,normals){return {id,kind:'geometry',data:{positions,indices,...(normals?{normals}:{}),castsShadow:false}};}
const mat=(id,tint,opts={})=>({id,kind:'material',data:{shading:'toon',tint,alphaMode:'opaque',bands:5,softness:.68,outlinePixels:2,outlineColor:[.018,.032,.09],shadowColor:[.10,.15,.29],highlight:.05,rim:.10,...opts}});
const plain=(id,tint)=>({id,kind:'material',data:{shading:'unlit',tint,alphaMode:'opaque'}});
function prism(id,sides=6){const p=[],ix=[];for(const y of [0,1])for(let i=0;i<sides;i++){const a=tau*i/sides;p.push(.5*Math.cos(a),y,.5*Math.sin(a));}for(let i=0;i<sides;i++){const j=(i+1)%sides;ix.push(i,i+sides,j+sides,i,j+sides,j);}for(let i=1;i<sides-1;i++){ix.push(0,i,i+1,sides,sides+i+1,sides+i);}return mesh(id,p,ix);}
function cone(id,sides=6){const p=[0,1,0],ix=[];for(let i=0;i<sides;i++){const a=tau*i/sides;p.push(.5*Math.cos(a),0,.5*Math.sin(a));}for(let i=1;i<=sides;i++)ix.push(0,i%sides+1,i);for(let i=2;i<sides;i++)ix.push(1,i,i+1);return mesh(id,p,ix);}
function ring(id,segments=24){const p=[],ix=[];for(let i=0;i<segments;i++){const t=tau*i/segments;for(const r of [.83,1])p.push(r*Math.cos(t),r*Math.sin(t),0);}for(let i=0;i<segments;i++){const j=(i+1)%segments;ix.push(i*2,i*2+1,j*2+1,i*2,j*2+1,j*2);ix.push(j*2+1,i*2+1,i*2,j*2,j*2+1,i*2);}return mesh(id,p,ix);}
function ribbon(){const p=[],ix=[];for(let i=0;i<=32;i++){const x=i/32*2-1,z=.19*Math.sin(x*Math.PI*1.4),y=.13*Math.cos(x*Math.PI);p.push(x,y,z-.16,x,y,z+.16);if(i){const a=2*(i-1);ix.push(a,a+1,a+3,a,a+3,a+2);}}return mesh('ribbon',p,ix);}
function terrain(){const p=[],ix=[];for(let z=0;z<=6;z++)for(let x=0;x<=6;x++){const a=x/6-.5,b=z/6-.5;const edge=x===0||z===0||x===6||z===6;const hill=edge?0:Math.max(0,Math.min(.11,(Math.abs(a)+Math.abs(b)-.28)*.26))*(.65+.35*Math.sin(x*3+z));p.push(a,hill,b);}for(let z=0;z<6;z++)for(let x=0;x<6;x++){const a=z*7+x;ix.push(a,a+7,a+8,a,a+8,a+1);}return mesh('terrain',p,ix);}
function skyTexture(){const rgba=[];const stops=[[0,[32,58,119]],[.43,[56,123,180]],[.50,[191,116,168]],[.57,[241,177,139]],[.70,[82,128,173]],[1,[36,64,119]]];for(let y=0;y<128;y++){const f=y/127;let j=1;while(j<stops.length-1&&stops[j][0]<f)j++;const [a,u]=stops[j-1],[b,v]=stops[j],t=(f-a)/(b-a);const color=u.map((x,i)=>Math.round(x+(v[i]-x)*t));for(let x=0;x<4;x++)rgba.push(...color,255);}return {id:'sky-gradient',kind:'texture',data:{width:4,height:128,rgba,filter:'bilinear'}};}
function skySphere(){const p=[],uv=[],ix=[],sides=32,rows=24;for(let y=0;y<=rows;y++){const phi=Math.PI*y/rows;for(let i=0;i<=sides;i++){const a=tau*i/sides;p.push(Math.sin(phi)*Math.cos(a),Math.cos(phi),Math.sin(phi)*Math.sin(a));uv.push(i/sides,y/rows);}}for(let y=0;y<rows;y++)for(let i=0;i<sides;i++){const a=y*(sides+1)+i,b=a+sides+1;ix.push(a,b,a+1,a+1,b,b+1);}const r=mesh('sky-sphere',p,ix);r.data.uvs=uv;return r;}
export function resources(){return [
 skyTexture(),skySphere(),{id:'sky-material',kind:'material',data:{shading:'unlit',tint:[1,1,1],colorTexture:'sky-gradient',alphaMode:'opaque'}},
 mesh('plane',[-.5,0,-.5,-.5,0,.5,.5,0,.5,.5,0,-.5],[0,1,2,0,2,3]),terrain(),prism('pillar'),cone('spire'),ring('ring'),ribbon(),
 mesh('crystal',[0,1,0,-.5,0,-.5,.5,0,-.5,.5,0,.5,-.5,0,.5,0,-1,0],[0,1,2,0,2,3,0,3,4,0,4,1,5,2,1,5,3,2,5,4,3,5,1,4]),
 mat('dormant',[.10,.24,.34],{outlinePixels:0}),mat('latent',[.24,.10,.44],{outlinePixels:0}),mat('open',[.09,.39,.36],{outlinePixels:0}),mat('open2',[.12,.31,.43],{outlinePixels:0}),mat('stone',[.13,.18,.35]),mat('path',[.27,.52,.53],{outlinePixels:0}),
 mat('arcane',[.03,.85,1]),mat('genesis',[.13,.92,.40]),mat('marker',[.66,.12,1]),mat('water',[.035,.58,.98]),mat('forge',[1,.29,.055]),mat('gate',[.55,.06,.96]),mat('petal',[1,.16,.45]),mat('gold',[1,.63,.07]),mat('leaf',[.03,.55,.24]),mat('violet',[.27,.09,.62]),mat('cliff',[.12,.24,.49]),mat('cliff2',[.23,.14,.47]),
 plain('halo',[.18,1,1]),plain('star',[1,.72,.18]),plain('skyviolet',[.24,.22,.57]),plain('skypink',[.78,.25,.45]),plain('skyblue',[.14,.42,.64]),plain('skycream',[1,.72,.35])
 ];}
// Use stable placement and reuse immutable meshes. All form geometry is bounded per sector.
export function sceneFrame(state,camera,width,height,serial,time){
 const {columns,spacing}=layout(state.sectors.length),draws=[];
 const draw=(instanceId,geometryId,materialId,t)=>draws.push({instanceId,geometryId,materialId,transform:t});
 // Distant, sculptural skyline. No authored photorealistic medieval assets.
 const center=(columns-1)*spacing/2;
 draw('sky','sky-sphere','sky-material',tr(camera.x,EYE_HEIGHT,camera.z,110,110,110));
 draw('horizon-base','plane','dormant',tr(center,-.18,center,190,1,190));
 for(let i=0;i<18;i++){const a=tau*i/18,r=49+(i%3)*7;const ar=a+(realizationUnit(state,'mountain:'+i)-.5)*.24;const x=center+Math.cos(ar)*r,z=center+Math.sin(ar)*r;const m=i%3===0?'skyviolet':i%3===1?'skyblue':'skypink';draw('sky-island-'+i,'pillar',m,tr(x,-3,z,12+(i%4)*4,5+(i%5)*2.2,14+(i%4)*5,a));draw('sky-peak-'+i,'spire',m,tr(x,2+(i%5)*2.2,z,13+(i%4)*4,9+(i%5)*2.3+(realizationUnit(state,'peak:'+i)-.5)*5,14+(i%4)*5,a));}
 draw('sun','crystal','skycream',tr(center-30,24,center+60,6.5,6.5,6.5,.35));
 for(const s of state.sectors){const x=s.id%columns*spacing,z=Math.floor(s.id/columns)*spacing;
  draw('tile-'+s.id,'terrain',s.discovered?(s.id%2?'open2':'open'):s.seeds.length?'latent':'dormant',tr(x,0,z,spacing,1.6,spacing));
  // Connected, level paths hide tile seams and guide first-person traversal.
  draw('path-x-'+s.id,'plane','path',tr(x,.015,z,spacing,1,1.2));draw('path-z-'+s.id,'plane','path',tr(x,.016,z,1.2,1,spacing));
  const angle=((s.id*77)%360)*Math.PI/180+(realizationUnit(state,'grove:'+s.id)-.5)*.9;
  // Fade to a simpler distant landscape outside the local first-person detail range.
  const near=Math.hypot(x-camera.x,z-camera.z)<25;
  if(near){
  // Sculpted terrain and permanent botanical silhouettes flank the traversal lanes.
  for(let i=0;i<4;i++){if(i===1)continue;const rx=x+(i%2?4.7:-4.7),rz=z+(i<2?4.8:-4.8),t=angle+i*tau/4;const mh=1.2+((s.id*11+i*7)%9)*.19;draw('rock-'+s.id+'-'+i,'pillar',i%2?'cliff':'cliff2',tr(rx,0,rz,2.2,mh,2.5,t));draw('rock-top-'+s.id+'-'+i,'spire',i%2?'cliff':'cliff2',tr(rx,mh,rz,2.3,mh*.65,2.5,t));
   const tx=rx+(rx>x?-1.0:1.0),tz=rz+(rz>z?-1.1:1.1);draw('tree-'+s.id+'-'+i,'pillar','stone',tr(tx,0,tz,.24,1.7,.24,t));draw('crown-'+s.id+'-'+i,'crystal',s.discovered?(i%2?'leaf':'genesis'):'violet',tr(tx,1.85,tz,.85,1.24,.85,t));
  }
  // Paired luminous boundary pylons mark the corridor, without obstructing its center.
  for(let i=0;i<2;i++){const px=x+(i?2.2:-2.2),pz=z-5.2;draw('pylon-'+s.id+'-'+i,'pillar','stone',tr(px,0,pz,.65,1.8,.65,.5));draw('pylon-gem-'+s.id+'-'+i,'crystal',s.discovered?'gold':'marker',tr(px,2.05,pz,.42,.48,.42,tau*.1));}
  }
  if(!s.discovered){draw('marker-'+s.id,'crystal','marker',tr(x,.95+Math.sin(time*1.3+s.id)*.14,z,.30,.55,.30,time*.3));continue;}
  if(!s.charge)continue;
  const cx=x+3.35+(realizationUnit(state,'form-x:'+s.id)-.5)*.8,cz=z+3.35+(realizationUnit(state,'form-z:'+s.id)-.5)*.8;
  const manifestDraw=(id,g,m,t)=>{const scale=.65;const local=t.slice();for(let j=0;j<3;j++){local[j]*=scale;local[8+j]*=scale;}local[12]=cx+(t[12]-x)*scale;local[14]=cz+(t[14]-z)*scale;draw(id,g,m,local);};
  const h=Math.min(4.0,1.0+Math.log2(s.charge+1)*.28),a=(s.variant??0)%360*Math.PI/180,m=state.profile==='arcane'?'arcane':'genesis';
  const pulse=.12*Math.sin(time*1.6+s.id);
  if(['gravity river','floating reef'].includes(s.form)){
   manifestDraw('river-bed-'+s.id,'ribbon','water',tr(x,1.35+pulse,z,3.8,.85,3.7,a));
   manifestDraw('river-core-'+s.id,'ribbon','halo',tr(x,1.41+pulse,z,3.8,.85,1.7,a));
   for(let i=0;i<5;i++){const t=i/4,xp=(t-.5)*6.5;manifestDraw('river-rock-'+s.id+'-'+i,'crystal',i%2?'arcane':'water',tr(x+xp*Math.cos(a),.5+(i%3)*.35,z-xp*Math.sin(a),.45,.65,.45,a+t));}
  }else if(['star gate','spore garden'].includes(s.form)){
   manifestDraw('gate-body-'+s.id,'ring',s.form==='star gate'?'gate':'petal',tr(x,2.3+pulse,z,2.05,2.05,1,a));
   manifestDraw('gate-inner-'+s.id,'ring','halo',tr(x,2.3+pulse,z,1.77,1.77,1,a));
   for(let i=0;i<6;i++){const t=i*tau/6+time*.28,xx=2.3*Math.cos(t);manifestDraw('gate-gem-'+s.id+'-'+i,'crystal',i%2?'gold':'marker',tr(x+xx*Math.cos(a),2.3+Math.sin(t)*2.3,z-xx*Math.sin(a),.30,.50,.30,t));}
  }else if(['aurora forge','luminous grove'].includes(s.form)){
   for(let i=0;i<5;i++){const t=a+i*tau/5,px=x+Math.cos(t)*2, pz=z+Math.sin(t)*2;manifestDraw('stem-'+s.id+'-'+i,'pillar','stone',tr(px,0,pz,.48,h*.40,.48,t));manifestDraw('spire-'+s.id+'-'+i,s.form==='aurora forge'?'crystal':'spire',s.form==='aurora forge'?'forge':'leaf',tr(px,h*.58,pz,1.1,h*.43,1.1,t));}
   manifestDraw('forge-core-'+s.id,'crystal',s.form==='aurora forge'?'gold':'genesis',tr(x,h*.68+pulse,z,.72,h*.54,.72,time*.35));
  }else if(s.form==='living bridge'){
   for(let i=0;i<7;i++){const t=i/6,u=(t-.5)*7,px=x+u*Math.cos(a),pz=z-u*Math.sin(a);manifestDraw('bridge-'+s.id+'-'+i,'pillar',i%2?'genesis':'leaf',tr(px,.45+Math.sin(t*Math.PI)*1.4,pz,1,.33,1.45,a));}
  }else{
   manifestDraw('base-'+s.id,'pillar','stone',tr(x,0,z,2.0,.5,2.0,a));manifestDraw('form-'+s.id,'crystal',m,tr(x,h*.70+1.0+pulse,z,.95,h*.57,.95,a+time*.18));
   for(let i=0;i<3;i++){const t=a+i*tau/3+time*.3;manifestDraw('orbit-'+s.id+'-'+i,'crystal',i%2?'marker':'halo',tr(x+Math.cos(t)*1.7,1.65+Math.sin(t)*.35,z+Math.sin(t)*1.7,.22,.52,.22,t));}
  }
  // A bounded constellation of inherited attention (not full input bytes).
  for(let i=0;i<Math.min(4,s.seeds.length);i++){const t=i*tau/4+a+time*.12;manifestDraw('seed-'+s.id+'-'+i,'crystal','gold',tr(x+Math.cos(t)*2.8,.35+Math.sin(time+t)*.10,z+Math.sin(t)*2.8,.17,.25,.17,t));}
 }
 // A recent committed graph operation lights the actual connection, not a fixed spell.
 const interaction=state.evolution?.gameplay?.last;
 if(interaction&&state.tick-interaction.tick<16){
  const from=interaction.source,to=interaction.target,ax=from%columns*spacing,az=Math.floor(from/columns)*spacing,bx=to%columns*spacing,bz=Math.floor(to/columns)*spacing;
  const energy=interaction.destination===null,age=state.tick-interaction.tick;
  for(let i=1;i<=7;i++){const f=i/8,phase=(i+age*.5)%7,scale=(energy?.15:.11)*(1-age/24),side=.55;draw('attention-action-'+i,'crystal',energy?'halo':'gold',tr(ax+(bx-ax)*f+(bz-az)/spacing*side,.48+.12*Math.sin(phase),az+(bz-az)*f-(bx-ax)/spacing*side,scale,scale*1.8,scale,time*.4+i));}
 }
 const glow=Math.min(24,Math.floor(Math.log2(state.influence.charge+1)*2));
 return {frame:{frameId:'basilisk-'+serial,width,height,quality:'guided-half',clear:[50+glow,99,160+glow,255],view:{projection:cameraMatrix(camera,width/height),camera:[camera.x,EYE_HEIGHT,camera.z],lightDirection:[-.45,.85,.32],shadowResolution:64,exposure:1.18},light:{intensity:1.24,fill:.31,sky:.16,skyGradient:.3}},draws};
}
