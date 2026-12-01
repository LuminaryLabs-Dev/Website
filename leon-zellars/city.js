// The skyline is built from seeded city blocks. A second pass splits only the city's color channels.
(() => {
  const canvas = document.querySelector('#city');
  const stage = canvas.parentElement;
  const gl = canvas.getContext('webgl', { alpha: false, antialias: false });
  if (!gl) return;
  const motion = matchMedia('(prefers-reduced-motion: reduce)');
  const pointer = [0, 0];
  let scheduled = 0;
  const levels = { bass: 0, highs: 0 };
  function program(vertex, fragment) {
    const p = gl.createProgram();
    for (const [type, source] of [[gl.VERTEX_SHADER, vertex], [gl.FRAGMENT_SHADER, fragment]]) {
      const shader = gl.createShader(type);
      gl.shaderSource(shader, source);
      gl.compileShader(shader);
      if (!gl.getShaderParameter(shader, gl.COMPILE_STATUS)) throw Error(gl.getShaderInfoLog(shader));
      gl.attachShader(p, shader);
    }
    gl.linkProgram(p);
    if (!gl.getProgramParameter(p, gl.LINK_STATUS)) throw Error(gl.getProgramInfoLog(p));
    return p;
  }
  const ground = program(`attribute vec3 point, lot;
attribute vec4 facade;
uniform float aspect, trafficTime;
uniform int waveCount;
uniform vec2 eye, waves[8];
uniform float spectrum[8];
varying vec4 face;
varying float distanceZ;
varying vec3 musicLight;

float swell(float distanceFromDisc) {
  float height=0.;
  for(int i=0;i<8;i++){
    if(i>=waveCount)break;
    float behind=waves[i].x-distanceFromDisc;
    float crest=1.-smoothstep(0.,8.,abs(behind));
    float trough=1.-smoothstep(0.,9.,abs(behind-11.));
    height+=waves[i].y*(crest-.29*trough);
  }
  return clamp(height,-.35,1.35)/(1.+distanceFromDisc*.005);
}
void main(){
  vec3 pos=point;
  // Invert the camera projection so the center lot stays directly beneath the CD.
  vec2 origin=vec2(eye.x+.28*37.*aspect/1.48,32.);
  musicLight=vec3(0.);
  if(lot.z>0.){
    float wave=swell(distance(lot.xy,origin));
    pos.y+=wave*min(pos.y/lot.z,1.2)*(2.8+.24*lot.z);
    float screenX=.5+.74*(lot.x-eye.x)/((lot.y+5.)*aspect);
    float band=clamp((screenX-.04)/.92,0.,1.)*7.;
    int i=int(floor(band));
    float energy=mix(spectrum[i],spectrum[int(min(7.,float(i+1)))],fract(band));
    vec3 tint=.56+.44*cos(6.283*(.66-.94*band/7.+vec3(0.,.667,.333)));
    musicLight=tint*energy;
  }else{
    float roadZ=point.z;
    if(lot.z<0.){
      float direction=sign(lot.x);
      roadZ=mod(lot.y+direction*trafficTime*(-lot.z)+8.,216.)-8.;
      pos.z+=roadZ-lot.y;
    }
    float wave=swell(distance(vec2(0.,roadZ),origin));
    pos.x+=.85*wave;
    pos.y+=1.26*wave;
    if(lot.z<0.){
      // A short parabolic hop starts where a bass crest reaches this car's lane.
      float hop=0.;
      for(int i=0;i<8;i++){
        if(i>=waveCount)break;
        float phase=clamp((waves[i].x-distance(vec2(lot.x,roadZ),origin))/24.,0.,1.);
        hop=max(hop,4.*phase*(1.-phase)*waves[i].y);
      }
      pos.y+=1.55*hop;
    }
  }
  float z=pos.z+5.;
  vec2 view=pos.xy-vec2(eye.x,9.+eye.y);
  gl_Position=vec4(view.x*1.48/aspect,view.y*1.48+z*.06,z*.997-.7,z);
  face=facade; distanceZ=z;
}
`, `precision highp float;
    varying vec4 face; varying float distanceZ; varying vec3 musicLight;
    float hash(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
    void main(){
      float seed=face.z, side=face.w; vec2 grid=face.xy*vec2(1.8,1.45);
      vec2 cell=floor(grid), uv=fract(grid); float r=hash(cell+seed);
      vec3 base=mix(vec3(.062,.064,.095),vec3(.22,.14,.12),fract(seed*.17))*(.58+.42*side);
      float lit=step(.42,r)*(.44+.56*hash(vec2(cell.y,seed)));
      float pane=smoothstep(.13,.22,uv.x)*(1.-smoothstep(.76,.84,uv.x))*smoothstep(.2,.28,uv.y)*(1.-smoothstep(.72,.8,uv.y));
      vec3 light=mix(vec3(1.,.62,.27),vec3(.38,.81,.89),step(.70,fract(seed*.63+r*.28)));
      // Combine vertical glazing, warm punched windows and occasional unlit service floors.
      float glass=step(.53,fract(seed*.271));
      float office=step(.21,hash(vec2(cell.y,seed*.8)));
      float ribs=smoothstep(.80,.96,uv.x)*glass;
      float spandrel=smoothstep(.86,.96,uv.y);
      vec3 c=base+glass*vec3(.03,.061,.092)+ribs*vec3(.076,.095,.12);
      c+=light*pane*lit*(.42+.58*office)+light*.032*lit;
      c*=1.-.33*spandrel;
      c+=glass*vec3(.07,.10,.15)*(.5+.5*sin(face.x*.82+seed))*pane;
      // Recess the window glazing and catch light along the sill and mullion.
      float detail = 1.-smoothstep(22.,68.,distanceZ);
      float sill = smoothstep(.085,.12,uv.y)*(1.-smoothstep(.17,.21,uv.y));
      float mullion = (1.-smoothstep(.018,.045,abs(uv.x-.50)))*pane;
      c += detail*(vec3(.18,.155,.14)*sill - light*.48*lit*mullion);
      c+=musicLight*(.10+.94*pane*(.42+.58*lit)+.19*sill);
      if(side<0.) c=base*1.65;
      if(side < -1.5) c=mix(vec3(.09,.10,.12),vec3(.44,.36,.30),clamp(-side-2.,0.,1.));
      if(side>1.5) c=vec3(1.,.55,.19);
      if(side>2.5) {
        float lane=fract(face.x*.5);
        float paint=step(.965,lane)*step(.48,fract(face.y*.23));
        float reflection=pow(max(0.,sin(face.x*7.+sin(face.y*1.3)*.37)),7.);
        c=vec3(.085,.087,.108)+paint*vec3(.41,.36,.25)+reflection*vec3(.12,.067,.033);
      }
      if(side>3.5)c=vec3(.95,.9,.65);
      if(side>=5. && side<6.) c=mix(vec3(.09,.25,.35),vec3(.78,.22,.09),fract(seed*.73))*(side-4.);
      if(side==6.) c=vec3(.18,.32,.40);
      if(side==7.) c=vec3(.032,.038,.052);
      if(side==8.) c=vec3(1.,.97,.70);
      if(side==9.) c=vec3(1.,.075,.04);
      gl_FragColor=vec4(mix(c,vec3(.31,.255,.31),min(.62,distanceZ*.0018)),min(distanceZ/240.,.985));
    }`);
  const quadVertex='attribute vec2 point; varying vec2 uv; void main(){uv=point*.5+.5;gl_Position=vec4(point,0.,1.);}';
  // Layer distant atmospheric shafts behind the towers so the roofs cut through them.
  const sky=program(quadVertex,`precision highp float; varying vec2 uv;
    float noise(vec2 p) {
      vec2 cell=floor(p), f=fract(p); f=f*f*(3.-2.*f);
      vec4 v=fract(sin(dot(cell,vec2(37.,17.))+vec4(0.,37.,17.,54.))*4375.23);
      return mix(mix(v.x,v.y,f.x),mix(v.z,v.w,f.x),f.y);
    }
    void main(){
      float haze=exp(-abs(uv.y-.53)*6.);
      vec3 c=mix(vec3(.023,.039,.105),vec3(.53,.29,.35),haze);
      vec2 sun=uv-vec2(.73,.55);
      float angle=atan(sun.y,sun.x);
      float dust=.55+.45*noise(uv*vec2(8.,16.));
      float shafts=pow(.5+.5*sin(angle*21.+1.6*sin(angle*6.)),5.);
      shafts+=.4*pow(.5+.5*sin(angle*47.),8.);
      c+=vec3(.39,.19,.09)*exp(-length(sun*vec2(2.5,4.7)))*(1.+shafts*dust);
      c+=vec3(.09,.10,.16)*noise(uv*vec2(7.,29.))*smoothstep(.48,.84,uv.y);
      gl_FragColor=vec4(c,1.);
    }`);
  const finish=program(quadVertex,`precision highp float;
    varying vec2 uv; uniform sampler2D city; uniform vec2 pixel, eye;
    uniform float highs, bass, show, spin, radius;
    // Project a thin annulus into the tilted sky plane. The hole reveals the moving rays.
    vec3 compactDisc(vec2 p, vec3 skyColor, float aa){
      float roll=.28+.13*sin(spin*.8);
      float tilt=.54+.11*cos(spin);
      vec2 plane=mat2(cos(roll),-sin(roll),sin(roll),cos(roll))*p;
      vec2 face=vec2(plane.x,plane.y/tilt);
      float r=length(face), a=atan(face.y,face.x);
      float edge=1.-smoothstep(1.-aa,1.+aa,r);
      float lower=length(vec2(plane.x,(plane.y+.039)/tilt));
      float rim=1.-smoothstep(1.-aa,1.+aa,lower);
      vec3 result=mix(skyColor,vec3(.38,.51,.65),rim*smoothstep(.20,.23,r));
      float streak=cos(a-spin);
      float silver=.52+.29*streak+.12*cos(3.*(a-spin)+.45);
      vec3 metal=vec3(.90,.96,1.)*silver;
      vec3 spectrum=.55+.45*cos(a*2.+r*2.5-spin*2.+vec3(.0,2.1,4.2));
      float fan=pow(abs(sin(a-spin+.22)),5.);
      float grooves=cos(r*136.)*.022*smoothstep(.34,.43,r);
      metal+=fan*(spectrum-.25)*.86+grooves;
      metal+=vec3(.72,.78,.85)*pow(max(0.,cos(a-spin-.36)),42.);
      metal+=.31*smoothstep(.963,.992,r);
      float hub=1.-smoothstep(.29,.32,r);
      vec3 hubColor=mix(skyColor,vec3(.74,.83,.89),.51);
      metal=mix(metal,hubColor,hub);
      metal+=vec3(.4)*((1.-smoothstep(.0,.017,abs(r-.31)))+(1.-smoothstep(.0,.025,abs(r-.15))));
      float hole=smoothstep(.132-aa,.132+aa,r);
      return mix(result,metal,edge*hole);
    }
    // Test the path from the airborne light to a layer of haze against the live scene depth.
    // Depth follows the animated mesh, including tower crowns and passing wave crests.
    float openPath(vec2 at, float layerZ, float surfaceZ){
      float visibility=smoothstep(layerZ,layerZ+2.,surfaceZ);
      if(visibility<=0.)return 0.;
      for(int j=1;j<=12;j++){
        float t=float(j)/13.;
        vec2 along=mix(vec2(.64,.79),at,t);
        float rayZ=1./mix(1./37.,1./layerZ,t);
        float blocker=240.*texture2D(city,along).a;
        visibility=min(visibility,smoothstep(rayZ-1.,rayZ+1.,blocker));
      }
      return visibility;
    }
    void main(){
      float aspect=pixel.y/pixel.x;
      vec2 delta=(uv-vec2(.64,.79))*vec2(aspect,1.);
      float dist=length(delta), angle=atan(delta.y,delta.x);
      vec2 d=pixel*vec2(2.8+abs(eye.x)*3.5+highs*10.,.6+highs*1.3);
      d*=.62+length((uv-.5)*1.5);
      vec3 c=vec3(texture2D(city,uv+d).r,texture2D(city,uv).g,texture2D(city,uv-d).b);
      if(abs(eye.x)+abs(eye.y)>.02){
        vec3 bloom=.5*(texture2D(city,uv+2.8*d).rgb+texture2D(city,uv-2.8*d).rgb);
        c=mix(c,bloom,.12*length(eye));
      }
      if(show>.001){
        float sweep=angle+spin*.63;
        float shaft=pow(.5+.5*cos(9.*sweep+1.85*sin(3.*sweep)),14.);
        float fine=pow(.5+.5*cos(27.*sweep+.8*sin(6.*sweep)),36.);
        vec3 tint=mix(vec3(.28,.69,1.),vec3(1.,.54,.30),.5+.5*sin(sweep*5.));
        float cloud=.84+.16*sin(24.*dist+2.*sin(7.*angle));
        float surfaceZ=240.*texture2D(city,uv).a;
        float visible=.65*openPath(uv,40.,surfaceZ)+.35*openPath(uv,66.,surfaceZ);
        c+=show*visible*tint*exp(-2.05*dist)*cloud*((.50+.21*bass)*shaft+.16*fine);
        c+=show*visible*vec3(.21,.38,.57)*exp(-dist*18.);
        if(dist<radius*1.05+pixel.y){
          vec2 p=delta/radius;
          c=mix(c,compactDisc(p,c,pixel.y/radius),show);
        }
      }
      gl_FragColor=vec4(c,1.);
    }`);
  const vertices=[];
  let lot=[0,0,0];
  let state=83521;
  const random=()=>((state=(Math.imul(state,1664525)+1013904223)>>>0)/4294967296);
  function quad(points, width, height, seed, side, offset=0) {
    const uv=[[0,offset],[width,offset],[width,height+offset],[0,height+offset]];
    for(const i of [0,1,2,0,2,3]) vertices.push(...points[i],...uv[i],seed,side,...lot);
  }
  function block(x,y,z,w,h,d,seed,trim=false,material=0) {
    const a=x+w,b=y+h,c=z+d;
    quad([[x,y,z],[a,y,z],[a,b,z],[x,b,z]],w,h,seed,material || (trim ? -2.65 : .95));
    quad([[x,y,c],[x,y,z],[x,b,z],[x,b,c]],d,h,seed,material || (trim ? -2.2 : .4));
    quad([[a,y,z],[a,y,c],[a,b,c],[a,b,z]],d,h,seed,material || (trim ? -2.42 : .58));
    quad([[x,b,z],[a,b,z],[a,b,c],[x,b,c]],w,d,seed,material || (trim ? -3 : -1));
  }
  for(let row=0;row<26;row++) for(let col=-9;col<9;col++){
    const z=row*8+4+random()*2;
    const x=(col<0?col*6.8-1.8:col*6.8+3.3)+random();
    const w=3.9+random()*2, d=4+random()*2, seed=random()*99;
    const h=2+random()*7+Math.min(row/8,1)*Math.pow(random(),2)*27;
    lot=[x+w/2,z+d/2,h];
    block(x,0,z,w,h,d,seed);
    // Projecting cornices alter the silhouette; nearby blocks also get a belt course.
    const lip = .11 + (seed % 1)*.13;
    block(x-lip,h-.18,z-lip,w+2*lip,.21,d+2*lip,seed,true);
    if(row<9 && h>6){
      const bandHeight = Math.floor(h*.55);
      block(x-.08,bandHeight,z-.08,w+.16,.13,d+.16,seed,true);
    }
    if(h>13 && row<18){
      // Stepped crowns and illuminated mechanical floors give individual towers a readable silhouette.
      const crown=h*(.08+.07*(seed%1));
      block(x+w*.12,h,z+d*.13,w*.76,crown,d*.74,seed+4);
      block(x+w*.10,h+crown,z+d*.11,w*.80,.16,d*.78,seed,true);
      if(seed%3<1.35) block(x+w*.26,h+crown,z+d*.27,w*.46,crown*.58,d*.46,seed+4);
    } else if(row<9 && seed%2<1){
      block(x+w*.14,h+.1,z+d*.18,w*.25,.53,d*.25,seed,true);
      block(x+w*.55,h+.1,z+d*.18,w*.25,.53,d*.25,seed,true);
    }
    if(random()>.46) block(x+w*.18,h,z+.8,w*.62,.8+random()*2,d*.6,seed);
    if(h>25&&random()>.42) block(x+w*.49,h,z+2,.12,2+random()*4,.12,seed);
  }
  lot=[0,0,0];
  for(let z=-4;z<230;z+=1.5){
    quad([[-4,0,z],[4,0,z],[4,0,z+1.5],[-4,0,z+1.5]],8,1.5,0,3,z);
  }
  for(let z=3;z<207;z+=5.2){
    for(const edge of [-1,1]){
      const x=edge*3.1;
      block(x,0,z,.055,1.7,.055,0);
      quad([[x-.11,1.65,z],[x+.12,1.65,z],[x+.12,1.76,z],[x-.11,1.76,z]],1,1,1,4);
    }
  }
  // All pieces of a vehicle share one anchor, speed and suspension.
  for(const direction of [-1,1]) for(let i=0;i<22;i++){
    const x=direction*1.35, z=i*(216/22)+random()*3, seed=random()*20;
    lot=[x,z,direction<0?-5.8:-6.6];
    block(x-.52,.16,z-1.08,1.04,.37,2.16,seed,false,5.85);
    block(x-.42,.53,z-.56,.84,.28,1.05,seed,false,6);
    for(const side of [-1,1]){
      for(const axle of [-.65,.65]) block(x+side*.51-.065,.02,z+axle-.17,.13,.27,.34,0,false,7);
      for(const end of [-1,1]){
        const zz=z+end*1.083;
        quad([[x+side*.34-.11,.28,zz],[x+side*.34+.11,.28,zz],[x+side*.34+.11,.43,zz],[x+side*.34-.11,.43,zz]],1,1,0,end===direction?8:9);
      }
    }
  }
  function buffer(data){let b=gl.createBuffer();gl.bindBuffer(gl.ARRAY_BUFFER,b);gl.bufferData(gl.ARRAY_BUFFER,new Float32Array(data),gl.STATIC_DRAW);return b;}
  const mesh=buffer(vertices),screen=buffer([-1,-1,1,-1,-1,1,-1,1,1,-1,1,1]);
  const target=gl.createFramebuffer(),texture=gl.createTexture(),depth=gl.createRenderbuffer();
  gl.bindTexture(gl.TEXTURE_2D,texture);
  for(const [key,val] of [[gl.TEXTURE_MIN_FILTER,gl.LINEAR],[gl.TEXTURE_MAG_FILTER,gl.LINEAR],[gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE],[gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE]]) gl.texParameteri(gl.TEXTURE_2D,key,val);
  function attribute(p,name,size,stride=0,offset=0){
    const loc=gl.getAttribLocation(p,name);gl.enableVertexAttribArray(loc);gl.vertexAttribPointer(loc,size,gl.FLOAT,false,stride,offset);return loc;
  }
  function fullscreen(p){gl.useProgram(p);gl.bindBuffer(gl.ARRAY_BUFFER,screen);attribute(p,'point',2);gl.drawArrays(gl.TRIANGLES,0,6);}
  let performing=false, changedAt=0, startShow=0, intensity=0, spin=0, lastTime=0, onscreen=true;
  let trafficTime=0;
  const waves=new Float32Array(16), spectrum=new Float32Array(8);
  const pulses=[];
  function render(now){
    scheduled=0;
    if(!motion.matches && now-lastTime<(performing?30:55)){ queue(); return; }
    const elapsed=Math.max(0,now-changedAt);
    const fade=motion.matches ? 1 : Math.min(1, Math.max(0, (elapsed-(performing?630:0))/(performing?380:180)));
    intensity=startShow+((performing?1:0)-startShow)*fade;
    if(performing && !motion.matches) spin=(spin+Math.min(.08,(now-lastTime)/1000)*(.92+.62*levels.bass))%(Math.PI*20);
    if(!motion.matches) trafficTime+=Math.min(.1,(now-lastTime)/1000);
    lastTime=now;
    while(pulses.length && now-pulses[0].time>3100) pulses.shift();
    for(let i=0;i<pulses.length;i++){
      const radius=(now-pulses[i].time)*.072;
      waves[2*i]=Math.max(0,radius); waves[2*i+1]=pulses[i].strength;
    }
    const scale=Math.min(1.25,devicePixelRatio,1600/canvas.clientWidth);
    const w=Math.max(1,Math.round(canvas.clientWidth*scale)),h=Math.max(1,Math.round(canvas.clientHeight*scale));
    gl.bindFramebuffer(gl.FRAMEBUFFER,target);
    if(canvas.width!==w||canvas.height!==h||!canvas.dataset.ready){
      canvas.width=w;canvas.height=h;gl.bindTexture(gl.TEXTURE_2D,texture);
      gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,w,h,0,gl.RGBA,gl.UNSIGNED_BYTE,null);
      gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.COLOR_ATTACHMENT0,gl.TEXTURE_2D,texture,0);
      gl.bindRenderbuffer(gl.RENDERBUFFER,depth);gl.renderbufferStorage(gl.RENDERBUFFER,gl.DEPTH_COMPONENT16,w,h);
      gl.framebufferRenderbuffer(gl.FRAMEBUFFER,gl.DEPTH_ATTACHMENT,gl.RENDERBUFFER,depth);
      if(gl.checkFramebufferStatus(gl.FRAMEBUFFER)!==gl.FRAMEBUFFER_COMPLETE)return;
    }
    gl.viewport(0,0,w,h);gl.clear(gl.DEPTH_BUFFER_BIT);gl.disable(gl.DEPTH_TEST);fullscreen(sky);
    gl.enable(gl.DEPTH_TEST);gl.useProgram(ground);gl.bindBuffer(gl.ARRAY_BUFFER,mesh);
    attribute(ground,'point',3,40);const face=attribute(ground,'facade',4,40,12);
    const anchor=attribute(ground,'lot',3,40,28);
    gl.uniform1f(gl.getUniformLocation(ground,'aspect'),w/h);
    gl.uniform1f(gl.getUniformLocation(ground,'trafficTime'),trafficTime);
    gl.uniform1i(gl.getUniformLocation(ground,'waveCount'),pulses.length);
    gl.uniform2fv(gl.getUniformLocation(ground,'waves[0]'),waves);
    gl.uniform1fv(gl.getUniformLocation(ground,'spectrum[0]'),spectrum);
    gl.uniform2fv(gl.getUniformLocation(ground,'eye'),pointer);gl.drawArrays(gl.TRIANGLES,0,vertices.length/10);gl.disableVertexAttribArray(face);gl.disableVertexAttribArray(anchor);
    gl.bindFramebuffer(gl.FRAMEBUFFER,null);gl.disable(gl.DEPTH_TEST);gl.useProgram(finish);gl.bindTexture(gl.TEXTURE_2D,texture);
    gl.uniform2f(gl.getUniformLocation(finish,'pixel'),1/w,1/h);
    gl.uniform1f(gl.getUniformLocation(finish,'highs'),levels.highs);
    gl.uniform1f(gl.getUniformLocation(finish,'bass'),levels.bass);
    gl.uniform1f(gl.getUniformLocation(finish,'show'),intensity);
    gl.uniform1f(gl.getUniformLocation(finish,'spin'),spin);
    gl.uniform1f(gl.getUniformLocation(finish,'radius'),Math.max(80,Math.min(150,innerWidth*.12))/(2*canvas.clientHeight));
    gl.uniform2fv(gl.getUniformLocation(finish,'eye'),pointer);fullscreen(finish);
    canvas.dataset.ready='true';
    if(!motion.matches) queue();
  }
  canvas.addEventListener('jam-show', event => {
    performing=event.detail; startShow=intensity; changedAt=performance.now(); queue();
  });
  if ('IntersectionObserver' in window) new IntersectionObserver(([entry])=>{
    onscreen=entry.isIntersecting; if(onscreen) queue();
  }).observe(stage);
  document.addEventListener('visibilitychange',queue);
  function queue(){if(!scheduled && onscreen && !document.hidden)scheduled=requestAnimationFrame(render);}
  canvas.addEventListener('jam-spectrum', event => {
    if(!event.detail.bands || !performing || motion.matches){
      pulses.length=0; spectrum.fill(0);
    }else{
      spectrum.set(event.detail.bands);
      if(event.detail.hit>0){
        if(pulses.length===8)pulses.shift();
        pulses.push({time:performance.now(),strength:event.detail.hit});
      }
    }
    levels.bass = motion.matches ? 0 : event.detail.bass;
    levels.highs = motion.matches ? 0 : event.detail.highs;
    queue();
  });
  function aim(x,y){pointer[0]=x;pointer[1]=y;queue();}
  stage.addEventListener('pointermove',e=>{if(!motion.matches && e.pointerType==='mouse'){const r=stage.getBoundingClientRect();aim((e.clientX-r.left)/r.width*2-1,.5-(e.clientY-r.top)/r.height);}});
  stage.addEventListener('pointerleave',()=>aim(0,0));
  motion.addEventListener('change',()=>aim(0,0));
  canvas.addEventListener('webglcontextlost',()=>{delete canvas.dataset.ready;});
  new ResizeObserver(queue).observe(stage);queue();
})();
