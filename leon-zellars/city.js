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
  const ground = program(`attribute vec3 point; attribute vec4 facade; uniform float aspect; uniform float bass; uniform vec2 eye;
    varying vec4 face; varying float distanceZ;
    void main(){float z=point.z+5.; vec2 view=vec2(point.x, point.y*(1.+.14*bass))-vec2(eye.x,9.+eye.y);
    gl_Position=vec4(view.x*1.48/aspect,view.y*1.48+z*.06,z*.997-.7,z);
    face=facade; distanceZ=z;}`, `precision highp float;
    varying vec4 face; varying float distanceZ;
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
      gl_FragColor=vec4(mix(c,vec3(.31,.255,.31),min(.62,distanceZ*.0018)),1.);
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
    const float pi=3.14159265;
    float hash(vec2 p){return fract(sin(dot(p,vec2(17.17,71.13)))*4375.12);}
    vec3 mirror(vec2 p){
      float z=sqrt(max(0.,1.-dot(p,p)));
      // Tilt the axis, snap the spherical normal to a mirror tile, then sample the reflected skyline.
      p=mat2(.963,-.269,.269,.963)*p;
      float lat=asin(clamp(p.y,-1.,1.)), lon=atan(p.x,z);
      float row=floor((lat/pi+.5)*18.);
      float count=max(8.,floor(38.*cos(((row+.5)/18.-.5)*pi)));
      vec2 grid=vec2((lon+spin)*count/(2.*pi)+mod(row,2.)*.5,(lat/pi+.5)*18.);
      vec2 tile=floor(grid), edge=min(fract(grid),1.-fract(grid));
      float a=(tile.x+.5-mod(row,2.)*.5)*2.*pi/count-spin;
      float b=((tile.y+.5)/18.-.5)*pi;
      vec3 n=vec3(sin(a)*cos(b),sin(b),cos(a)*cos(b));
      vec3 r=reflect(vec3(0.,0.,-1.),n);
      vec3 cityLight=texture2D(city,clamp(vec2(.5+.48*r.x,.48+.42*r.y),.003,.997)).rgb;
      vec3 chrome=mix(vec3(.12,.20,.32),vec3(.75,.82,.91),.5+.5*r.y);
      float stripe=.5+.5*cos(4.*r.y+2.*r.x);
      vec3 tileColor=chrome*(.23+.64*stripe)+cityLight*.7;
      tileColor+=vec3(.52,.85,1.)*pow(max(0.,dot(r,normalize(vec3(-.72,.63,.29)))),9.);
      tileColor+=vec3(1.,.53,.32)*pow(max(0.,dot(r,normalize(vec3(.87,-.2,.45)))),8.);
      tileColor*=.74+.44*hash(vec2(mod(tile.x,count),row));
      return tileColor*mix(.38,1.,smoothstep(.014,.09,min(edge.x,edge.y)))+vec3(.26,.43,.59)*pow(1.-z,3.);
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
        c+=show*tint*exp(-2.05*dist)*cloud*((.50+.21*bass)*shaft+.16*fine);
        c+=show*vec3(.21,.38,.57)*exp(-dist*18.);
        if(dist<radius+pixel.y){
          vec2 p=delta/radius;
          c=mix(c,mirror(p),show*(1.-smoothstep(radius-pixel.y,radius+pixel.y,dist)));
        }
      }
      gl_FragColor=vec4(c,1.);
    }`);
  const vertices=[];
  let state=83521;
  const random=()=>((state=(Math.imul(state,1664525)+1013904223)>>>0)/4294967296);
  function quad(points, width, height, seed, side) {
    const uv=[[0,0],[width,0],[width,height],[0,height]];
    for(const i of [0,1,2,0,2,3]) vertices.push(...points[i],...uv[i],seed,side);
  }
  function block(x,y,z,w,h,d,seed,trim=false) {
    const a=x+w,b=y+h,c=z+d;
    quad([[x,y,z],[a,y,z],[a,b,z],[x,b,z]],w,h,seed,trim ? -2.65 : .95);
    quad([[x,y,c],[x,y,z],[x,b,z],[x,b,c]],d,h,seed,trim ? -2.2 : .4);
    quad([[a,y,z],[a,y,c],[a,b,c],[a,b,z]],d,h,seed,trim ? -2.42 : .58);
    quad([[x,b,z],[a,b,z],[a,b,c],[x,b,c]],w,d,seed,trim ? -3 : -1);
  }
  for(let row=0;row<26;row++) for(let col=-9;col<9;col++){
    const z=row*8+4+random()*2;
    const x=(col<0?col*6.8-1.8:col*6.8+3.3)+random();
    const w=3.9+random()*2, d=4+random()*2, seed=random()*99;
    const h=2+random()*7+Math.min(row/8,1)*Math.pow(random(),2)*27;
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
  quad([[-4,0,0],[4,0,0],[4,0,230],[-4,0,230]],8,230,0,3);
  for(let z=3;z<207;z+=5.2){
    for(const edge of [-1,1]){
      const x=edge*3.1;
      block(x,0,z,.055,1.7,.055,0);
      quad([[x-.11,1.65,z],[x+.12,1.65,z],[x+.12,1.76,z],[x-.11,1.76,z]],1,1,1,4);
    }
  }
  for(let z=2;z<210;z+=2.2) for(const lane of [-1,1]){
    let x=lane*(1+random()*.7);quad([[x,.06,z],[x+.16,.06,z],[x+.16,.06,z+.8],[x,.06,z+.8]],1,1,1,2);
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
  function render(now){
    scheduled=0;
    if(performing && !motion.matches && now-lastTime<30){ queue(); return; }
    const elapsed=Math.max(0,now-changedAt);
    const fade=motion.matches ? 1 : Math.min(1, Math.max(0, (elapsed-(performing?630:0))/(performing?380:180)));
    intensity=startShow+((performing?1:0)-startShow)*fade;
    if(performing && !motion.matches) spin=(spin+Math.min(.08,(now-lastTime)/1000)*(.92+.62*levels.bass))%(Math.PI*20);
    lastTime=now;
    const scale=Math.min(1.25,devicePixelRatio,1600/canvas.clientWidth);
    const w=Math.max(1,Math.round(canvas.clientWidth*scale)),h=Math.max(1,Math.round(canvas.clientHeight*scale));
    gl.bindFramebuffer(gl.FRAMEBUFFER,target);
    if(canvas.width!==w||canvas.height!==h||!canvas.dataset.ready){
      canvas.width=w;canvas.height=h;gl.bindTexture(gl.TEXTURE_2D,texture);
      gl.texImage2D(gl.TEXTURE_2D,0,gl.RGB,w,h,0,gl.RGB,gl.UNSIGNED_BYTE,null);
      gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.COLOR_ATTACHMENT0,gl.TEXTURE_2D,texture,0);
      gl.bindRenderbuffer(gl.RENDERBUFFER,depth);gl.renderbufferStorage(gl.RENDERBUFFER,gl.DEPTH_COMPONENT16,w,h);
      gl.framebufferRenderbuffer(gl.FRAMEBUFFER,gl.DEPTH_ATTACHMENT,gl.RENDERBUFFER,depth);
      if(gl.checkFramebufferStatus(gl.FRAMEBUFFER)!==gl.FRAMEBUFFER_COMPLETE)return;
    }
    gl.viewport(0,0,w,h);gl.clear(gl.DEPTH_BUFFER_BIT);gl.disable(gl.DEPTH_TEST);fullscreen(sky);
    gl.enable(gl.DEPTH_TEST);gl.useProgram(ground);gl.bindBuffer(gl.ARRAY_BUFFER,mesh);
    attribute(ground,'point',3,28);const face=attribute(ground,'facade',4,28,12);
    gl.uniform1f(gl.getUniformLocation(ground,'aspect'),w/h);
    gl.uniform1f(gl.getUniformLocation(ground,'bass'),levels.bass);
    gl.uniform2fv(gl.getUniformLocation(ground,'eye'),pointer);gl.drawArrays(gl.TRIANGLES,0,vertices.length/7);gl.disableVertexAttribArray(face);
    gl.bindFramebuffer(gl.FRAMEBUFFER,null);gl.disable(gl.DEPTH_TEST);gl.useProgram(finish);gl.bindTexture(gl.TEXTURE_2D,texture);
    gl.uniform2f(gl.getUniformLocation(finish,'pixel'),1/w,1/h);
    gl.uniform1f(gl.getUniformLocation(finish,'highs'),levels.highs);
    gl.uniform1f(gl.getUniformLocation(finish,'bass'),levels.bass);
    gl.uniform1f(gl.getUniformLocation(finish,'show'),intensity);
    gl.uniform1f(gl.getUniformLocation(finish,'spin'),spin);
    gl.uniform1f(gl.getUniformLocation(finish,'radius'),Math.max(80,Math.min(150,innerWidth*.12))/(2*canvas.clientHeight));
    gl.uniform2fv(gl.getUniformLocation(finish,'eye'),pointer);fullscreen(finish);
    canvas.dataset.ready='true';
    if(!motion.matches && (performing || intensity>.001)) queue();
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
