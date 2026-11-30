(() => {
  const get=id=>document.getElementById(id);
  const room=get('room'), canvas=get('mirror'), audio=get('audio'), status=get('room-status');
  const ctx=canvas.getContext('2d');
  canvas.width=720;canvas.height=460;
  const art=document.createElement('canvas');
  art.width=art.height=360;
  const brush=art.getContext('2d');
  const motion=matchMedia('(prefers-reduced-motion: reduce)');
  let spinning=!motion.matches, angle=.3, previous=0, frame=0, drag=null;
  let sound, analyser, bins, sourceURL, xr=null;
  function paintDisc(bass,treble){
    const r=145*(1+.05*bass),cx=180,cy=180;
    brush.clearRect(0,0,360,360);
    // Rotate faceted latitude bands. Project only the visible hemisphere.
    const project=(u,v)=>[cx+r*Math.cos(v)*Math.sin(u),cy+r*Math.sin(v)*.94+r*.08*Math.cos(v)*Math.cos(u)];
    const rows=17,columns=38,step=2*Math.PI/columns;
    for(let row=0;row<rows;row++){
      const v=-Math.PI/2+Math.PI*row/rows, next=v+Math.PI/rows;
      for(let col=0;col<columns;col++){
        const u=col*step+angle;if(Math.cos(u+step*.5)<0)continue;
        const gleam=Math.pow(Math.abs(Math.sin(u*2.8+v*3.1)),8);
        const fill=23+gleam*48+16*Math.sin(u*1.7-v*2)+treble*11;
        brush.fillStyle='hsl('+((u*61+v*93+210)%360)+' '+(25+gleam*40)+'% '+fill+'%)';
        brush.strokeStyle='#131a23';brush.lineWidth=.7;
        brush.beginPath();const points=[project(u,v),project(u+step,v),project(u+step,next),project(u,next)];
        points.forEach(([x,y],i)=>i?brush.lineTo(x,y):brush.moveTo(x,y));brush.closePath();brush.fill();brush.stroke();
      }
    }
    const hub=brush.createConicGradient(angle,cx,cy);
    ['#c8d0c2','#81c8d3','#fee4ac','#c5accf','#effff6','#8eabb4','#c8d0c2'].forEach((c,i)=>hub.addColorStop(i/6,c));
    brush.fillStyle=hub;brush.beginPath();brush.ellipse(cx,cy,r*.44,r*.45,-.3,0,2*Math.PI);brush.fill();
    brush.fillStyle='#162220';brush.beginPath();brush.arc(cx,cy,r*.12,0,2*Math.PI);brush.fill();
  }
  function draw(time){
    const delta=Math.min(.08,(time-previous)/1000);previous=time;
    if(analyser)analyser.getByteFrequencyData(bins);
    const band=(a,b)=>{if(!bins||audio.paused)return 0;let sum=0;for(let i=a;i<b;i++)sum+=bins[i];return sum/((b-a)*255);};
    const bass=band(1,8),high=band(35,100);
    if(spinning && drag===null)angle+=delta*(.4+.48*bass);
    paintDisc(motion.matches?0:bass,high);
    const glow=ctx.createRadialGradient(360,235,5,360,235,396);
    glow.addColorStop(0,'hsl('+ (210+high*65)+' 35% '+(25+bass*15)+'%)');glow.addColorStop(1,'#10130e');ctx.fillStyle=glow;ctx.fillRect(0,0,720,460);
    for(let i=0;i<54;i++){const phase=i*2.39996+angle*.17;const radius=135+(i%9)*16;
      ctx.fillStyle=i%2?'#f0eacb':'#deff55';ctx.globalAlpha=.2+.65*high;
      ctx.fillRect(360+Math.cos(phase)*radius*1.5,230+Math.sin(phase)*radius,1.5+high*2,1.5+high*2);}
    ctx.globalAlpha=1;ctx.drawImage(art,180,50);
  }
  function loop(time){frame=0;if(!room.open||document.hidden||xr)return;draw(time);
    if(spinning||!audio.paused)frame=requestAnimationFrame(loop);}
  function wake(){if(!frame && room.open && !xr){previous=performance.now();frame=requestAnimationFrame(loop);}}
  get('listen').onclick=()=>{room.showModal();wake();};
  get('room-close').onclick=()=>room.close();
  room.addEventListener('close',()=>{audio.pause();cancelAnimationFrame(frame);frame=0;xr?.end().catch(()=>{});});
  document.addEventListener('visibilitychange',wake);
  function spinLabel(){get('spin').textContent=spinning?'Pause spin':'Spin disc';}spinLabel();
  motion.addEventListener('change',()=>{spinning=!motion.matches;spinLabel();wake();});
  get('spin').onclick=()=>{spinning=!spinning;spinLabel();wake();};
  canvas.onpointerdown=e=>{drag=e.clientX;canvas.setPointerCapture(e.pointerId);};
  canvas.onpointermove=e=>{if(drag!==null){angle+=(e.clientX-drag)*.014;drag=e.clientX;wake();}};
  canvas.onlostpointercapture=()=>{drag=null;};
  get('track').onchange=async e=>{
    const file=e.target.files[0];if(!file)return;
    audio.pause();if(sourceURL)URL.revokeObjectURL(sourceURL);
    audio.src=sourceURL=URL.createObjectURL(file);audio.hidden=false;
    try{
      if(!sound){sound=new AudioContext();analyser=sound.createAnalyser();analyser.fftSize=256;bins=new Uint8Array(analyser.frequencyBinCount);
        sound.createMediaElementSource(audio).connect(analyser);analyser.connect(sound.destination);}
      await sound.resume();await audio.play();status.textContent=file.name;wake();
    }catch{status.textContent='Use the player to start playback, or choose another audio file.';}
  };
  audio.addEventListener('play',wake);audio.addEventListener('error',()=>{status.textContent='This audio file could not be played. Choose another file.';});
  get('snapshot').onclick=()=>{draw(performance.now());canvas.toBlob(blob=>{if(!blob)return;const url=URL.createObjectURL(blob),link=document.createElement('a');link.href=url;link.download='leon-zellers-room.png';link.click();setTimeout(()=>URL.revokeObjectURL(url),3000);});};
  const place=get('place');
  navigator.xr?.isSessionSupported('immersive-ar').then(ok=>{place.hidden=!ok;}).catch(()=>{});
  place.onclick=async()=>{
    let session;
    try{
      session=await navigator.xr.requestSession('immersive-ar',{requiredFeatures:['hit-test']});xr=session;
      session.addEventListener('end',()=>{xr=null;status.textContent='Back in the listening room.';wake();},{once:true});
      const surface=document.createElement('canvas'),gl=surface.getContext('webgl',{xrCompatible:true,alpha:true});
      await gl.makeXRCompatible();const layer=new XRWebGLLayer(session,gl);session.updateRenderState({baseLayer:layer});
      const space=await session.requestReferenceSpace('local'), viewer=await session.requestReferenceSpace('viewer');
      const hits=await session.requestHitTestSource({space:viewer});
      const p=gl.createProgram();
      for(const [type,src] of [[gl.VERTEX_SHADER,'attribute vec2 pos; uniform mat4 projection; uniform mat4 view; uniform vec3 center; varying vec2 uv; void main(){uv=pos*.5+.5;vec4 c=view*vec4(center,1.);c.xy+=pos*.23;gl_Position=projection*c;}'],[gl.FRAGMENT_SHADER,'precision mediump float; varying vec2 uv; uniform sampler2D tex; uniform float placed; void main(){vec4 c=texture2D(tex,vec2(uv.x,1.-uv.y));if(c.a<.1)discard;gl_FragColor=vec4(c.rgb,c.a*mix(.48,1.,placed));}']]){
        const sh=gl.createShader(type);gl.shaderSource(sh,src);gl.compileShader(sh);gl.attachShader(p,sh);}
      gl.linkProgram(p);if(!gl.getProgramParameter(p,gl.LINK_STATUS))throw Error('AR renderer unavailable');gl.useProgram(p);
      gl.bindBuffer(gl.ARRAY_BUFFER,gl.createBuffer());gl.bufferData(gl.ARRAY_BUFFER,new Float32Array([-1,-1,1,-1,-1,1,1,1]),gl.STATIC_DRAW);
      const pos=gl.getAttribLocation(p,'pos');gl.enableVertexAttribArray(pos);gl.vertexAttribPointer(pos,2,gl.FLOAT,false,0,0);
      gl.bindTexture(gl.TEXTURE_2D,gl.createTexture());
      for(const [k,v] of [[gl.TEXTURE_MIN_FILTER,gl.LINEAR],[gl.TEXTURE_MAG_FILTER,gl.LINEAR],[gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE],[gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE]])gl.texParameteri(gl.TEXTURE_2D,k,v);
      let target=null,anchor=null;
      session.addEventListener('select',()=>{if(target)anchor=target.slice();});
      status.textContent='Point at a surface and tap to place the disc.';
      function arFrame(time,f){
        if(xr!==session)return;session.requestAnimationFrame(arFrame);
        const pose=f.getViewerPose(space),hit=f.getHitTestResults(hits)[0]?.getPose(space);
        target=hit?[hit.transform.position.x,hit.transform.position.y+.23,hit.transform.position.z]:null;
        gl.bindFramebuffer(gl.FRAMEBUFFER,layer.framebuffer);gl.clearColor(0,0,0,0);gl.clear(gl.COLOR_BUFFER_BIT);
        if(!pose||!(anchor||target))return;
        draw(time);gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,gl.RGBA,gl.UNSIGNED_BYTE,art);
        gl.uniform1f(gl.getUniformLocation(p,'placed'),anchor?1:0);gl.uniform3fv(gl.getUniformLocation(p,'center'),anchor||target);
        for(const view of pose.views){const v=layer.getViewport(view);gl.viewport(v.x,v.y,v.width,v.height);
          gl.uniformMatrix4fv(gl.getUniformLocation(p,'view'),false,view.transform.inverse.matrix);
          gl.uniformMatrix4fv(gl.getUniformLocation(p,'projection'),false,view.projectionMatrix);gl.drawArrays(gl.TRIANGLE_STRIP,0,4);}
      }session.requestAnimationFrame(arFrame);
    }catch{if(session)await session.end().catch(()=>{});status.textContent='AR could not start. You can still spin the disc here.';wake();}
  };
})();
