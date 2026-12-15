// Closed, versioned operation set. Only validated numbers enter generated code.
const structures={
 petals:'length(p)*K + 0.27*cos(A*atan(p.y,p.x)+t)',
 ripple:'length(p)*K + sin(p.x*A+t)*cos(p.y*A-t)',
 lattice:'sin(p.x*K+t)+cos(p.y*K-t)+sin((p.x+p.y)*A)',
 helix:'p.x*K+cos(p.y*A+t)*3.0+sin(p.x*A-t)',
 prism:'max(abs(p.x),abs(p.y))*K+sin(min(abs(p.x),abs(p.y))*A+t)',
 vortex:'log(length(p)+0.01)*K*0.25+A*atan(p.y,p.x)',
 cells:'length(fract(p*A)-0.5)*K+cos(length(p)*3.0-t)',
 facets:'(abs(p.x)+abs(p.y))*K+sin(atan(p.y,p.x)*A+t)'
};
export const families=Object.keys(structures);
export function compileRecipe(r,target='glsl'){
 if(r?.version!==1||!families.includes(r.family)||!['glsl','hlsl','godot'].includes(target))throw Error('Unsupported operation or target');
 const num=(k,min,max)=>{
  const v=r[k];if(!Number.isFinite(v)||v<min||v>max)throw Error('Invalid '+k);
  return v.toFixed(5);
 };
 const form=structures[r.family].replaceAll('K',num('frequency',2,48)).replaceAll('A',num('arms',2,20));
 let fn=`vec3 llField(vec2 p,float t){
  t*=${num('speed',.05,3)};
  vec2 q=p;
  for(int j=1;j<=${checkLayers(r.layers)};j++){
   float i=float(j);
   p+=${num('warp',0,1)}*vec2(sin(p.y*i*3.1+t),cos(p.x*i*3.7-t))/(i*i);
  }
  float phase=${form}-t;
  float wave=0.5+0.5*cos(phase);
  vec3 hue=0.5+0.5*cos(vec3(0.0,2.1,4.2)+${num('hue',0,6.29)}+phase*0.21+length(q));
  float line=pow(wave,${num('power',2,48)});
  return (0.09+wave*0.41+line)*hue+line*0.24;
}`;
 if(target==='hlsl')return fn.replaceAll('vec','float').replaceAll('atan(','atan2(').replaceAll('fract(','frac(');
 if(target==='godot')return 'shader_type spatial;\nrender_mode unshaded, cull_disabled;\nuniform float speed=1.0;\n'+fn+'\nvoid fragment(){ALBEDO=llField(UV*2.0-1.0,TIME*speed);}';
 return fn+'\nvoid mainImage(out vec4 c,in vec2 px){c=vec4(llField((2.0*px-uResolution)/min(uResolution.x,uResolution.y),uTime),1.0);}';
}
function checkLayers(n){if(!Number.isInteger(n)||n<1||n>6)throw Error('Invalid layers');return n}
