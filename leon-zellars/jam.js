// The same media element powers the disc and the native seek/volume controls.
(() => {
  const audio = document.getElementById('jam-audio');
  const disc = document.getElementById('listen');
  const city = document.getElementById('city');
  const status = document.getElementById('jam-message');
  const reduced = matchMedia('(prefers-reduced-motion: reduce)');
  let context, analyser, bins, frame = 0, last = 0, visible = true;
  let bass = 0, highs = 0;

  const trackList = document.getElementById('jam-track');
  const credit = document.getElementById('jam-credit');
  let selectionVersion = 0;
  const flight = document.querySelector('.disc-flight');
  let flightFrame = 0;
  function stopFlight(){
    cancelAnimationFrame(flightFrame);
    flightFrame=0;
    flight.hidden=true;
  }
  function launchDisc(source){
    stopFlight();
    if(reduced.matches)return;
    const ctx=flight.getContext('2d');
    if(!ctx)return;
    const bounds=city.getBoundingClientRect();
    if(!bounds.width || !bounds.height)return;
    const w=bounds.width,h=bounds.height;
    const startX=source.left+source.width/2-bounds.left;
    const startY=source.top+source.height/2-bounds.top;
    const startR=disc.offsetWidth/2;
    const skyR=Math.min(w*.40,h*.56)/2;
    const skyX=w*2/3,skyY=Math.max(h*.18,h*.035+skyR*.85);
    const scale=Math.min(devicePixelRatio,1.5,1600/w);
    flight.width=Math.round(w*scale);flight.height=Math.round(h*scale);
    ctx.setTransform(flight.width/w,0,0,flight.height/h,0,0);
    const palette=['#e4ffff','#adfcff','#f0e4ff','#ffe7b0','#92caff'];
    const fragments=Array.from({length:84},(_,i)=>{
      const angle=i*2.399963, cx=Math.cos(angle),cy=Math.sin(angle);
      const band=[.23,.78,.97][i%3],spread=.9+.74*Math.random();
      const ring=startR*Math.sqrt(Math.random())*.90;
      return {
        x:startX+cx*ring,y:startY+cy*ring,
        burstX:startX+cx*startR*spread,burstY:startY+cy*startR*spread,
        bendX:(startX+skyX)*.5+cx*startR*.87-w*.06,
        bendY:Math.min(startY,skyY+h*.20)+cy*h*.15,
        endX:skyX+skyR*band*cx,endY:skyY+skyR*.85*band*cy,
        delay:(i%9)*.007, size:.9+Math.random()*1.55, color:palette[i%palette.length]
      };
    });
    function point(p,t){
      if(t<.19){
        const q=1-(1-Math.max(0,t)/.19)**3;
        return [p.x+(p.burstX-p.x)*q,p.y+(p.burstY-p.y)*q];
      }
      const q=Math.min(1,(t-.19)/(.64+p.delay));
      const e=q*q*(3-2*q),v=1-e;
      return [v*v*p.burstX+2*v*e*p.bendX+e*e*p.endX,
              v*v*p.burstY+2*v*e*p.bendY+e*e*p.endY];
    }
    const started=performance.now();
    flight.hidden=false;
    function draw(now){
      const t=Math.max(0,(now-started)/1150);
      if(t>=1 || reduced.matches || city.clientWidth!==Math.round(w) || city.clientHeight!==Math.round(h)){
        stopFlight();return;
      }
      ctx.clearRect(0,0,w,h);
      ctx.globalCompositeOperation='lighter';
      if(t<.32){
        const q=t/.32,r=startR*(.71+.99*q);
        const flash=ctx.createRadialGradient(startX,startY,0,startX,startY,r);
        flash.addColorStop(0,'rgba(255,255,242,.93)');
        flash.addColorStop(.38,'rgba(203,253,255,.76)');
        flash.addColorStop(.74,'rgba(152,151,255,.32)');
        flash.addColorStop(1,'rgba(130,190,255,0)');
        ctx.globalAlpha=(1-q)**2;ctx.fillStyle=flash;
        ctx.fillRect(startX-r,startY-r,2*r,2*r);
        ctx.strokeStyle='#ceffff';ctx.lineWidth=1.8;
        ctx.beginPath();ctx.arc(startX,startY,r*.83,0,Math.PI*2);ctx.stroke();
      }
      for(const p of fragments){
        const [x,y]=point(p,t),[tailX,tailY]=point(p,t-.035);
        const alpha=Math.min(1,(1-t)/(.08+p.delay));
        ctx.strokeStyle=ctx.fillStyle=p.color;ctx.lineCap='round';
        ctx.beginPath();ctx.moveTo(tailX,tailY);ctx.lineTo(x,y);
        ctx.globalAlpha=.22*alpha;ctx.lineWidth=p.size*3.6;ctx.stroke();
        ctx.globalAlpha=.92*alpha;ctx.lineWidth=p.size;ctx.stroke();
        ctx.beginPath();ctx.arc(x,y,p.size,0,Math.PI*2);ctx.fill();
      }
      ctx.globalAlpha=1;
      flightFrame=requestAnimationFrame(draw);
    }
    draw(started);
  }
  function playCurrent(){
    const version = selectionVersion;
    status.textContent = '';
    connect();
    audio.play().catch(error => {
      if(version!==selectionVersion || error.name==='AbortError')return;
      status.textContent = 'Playback could not start. Try the audio controls below.';
      refresh();
    });
  }
  trackList.addEventListener('change', () => {
    const playing = !audio.paused && !audio.ended && !audio.error;
    const index = trackList.selectedIndex;
    const option = trackList.options[index];
    selectionVersion++;
    bass = highs = bassFloor = 0; lastHit=-Infinity; bands.fill(0);
    send();
    city.dispatchEvent(new CustomEvent('jam-track', {detail:index}));
    audio.src='assets/'+trackList.value+'.mp3';
    audio.setAttribute('aria-label',option.text+' by '+option.dataset.artist);
    credit.textContent=option.dataset.artist+' · '+option.dataset.genre;
    status.textContent='';
    audio.load();
    if(playing) playCurrent(); else refresh();
  });

  function connect() {
    try {
      if (!context) {
        const Audio = window.AudioContext || window.webkitAudioContext;
        if (!Audio) return;
        context = new Audio();
        analyser = context.createAnalyser();
        analyser.fftSize = 1024;
        analyser.smoothingTimeConstant = .52;
        bins = new Uint8Array(analyser.frequencyBinCount);
        context.createMediaElementSource(audio).connect(analyser);
        analyser.connect(context.destination);
      }
      if (context.state === 'suspended') context.resume().catch(() => {});
    } catch { /* Native media playback is available without visualization. */ }
  }

  function band(lowHz, highHz) {
    const binWidth = context.sampleRate / analyser.fftSize;
    const start = Math.max(1, Math.floor(lowHz / binWidth));
    const end = Math.min(bins.length, Math.ceil(highHz / binWidth));
    let total = 0;
    for (let i = start; i < end; i++) total += bins[i];
    return total / (255 * (end - start));
  }
  const bands=new Float32Array(8);
  let bassFloor=0, lastHit=-Infinity;
  function send(hit=0, active=false) {
    city.dispatchEvent(new CustomEvent('jam-spectrum', { detail: { bass, highs, bands:active?bands:null, hit } }));
  }
  function tick(time) {
    frame = requestAnimationFrame(tick);
    if (time - last < 33) return;
    const elapsed=Math.min(.25,(time-last)/1000);
    last = time;
    analyser.getByteFrequencyData(bins);
    const low = Math.max(0, (band(45,180) - .28) / .72);
    const high = Math.min(1, band(1800,7600) * 1.7);
    bass += (low * low - bass) * .7;
    highs += (high * high - highs) * .55;
    let hit=0;
    if(low>.18 && low>bassFloor+.074 && time-lastHit>275){
      hit=Math.min(1,.25+.84*low); lastHit=time;
    }
    bassFloor+=(low-bassFloor)*(1-Math.exp(-elapsed/.24));
    for(let i=0;i<8;i++){
      const hz=45*2**i, energy=band(hz,hz*2);
      const target=Math.min(1,Math.max(0,(energy-.15)*(1.5+i*.14)));
      bands[i]+=(target-bands[i])*(target>bands[i]?.72:.32);
    }
    send(hit,true);
  }
  function refresh() {
    cancelAnimationFrame(frame);
    const playing = !audio.paused && !audio.ended && !audio.error;
    disc.setAttribute('aria-pressed', String(playing));
    const stage = city.parentElement;
    if (stage.classList.contains('performing') !== playing) {
      if(playing)launchDisc(disc.getBoundingClientRect()); else stopFlight();
      stage.classList.toggle('performing', playing);
      stage.querySelector('.ticket').inert = playing;
      city.dispatchEvent(new CustomEvent('jam-show', { detail: playing }));
    }
    disc.querySelector('span').textContent = playing ? 'Ⅱ' : '▶︎';
    if (playing && analyser && visible && !document.hidden && !reduced.matches && city.dataset.ready) {
      frame = requestAnimationFrame(tick);
    } else {
      bass = highs = bassFloor = 0; lastHit=-Infinity; bands.fill(0);
      send();
    }
  }
  disc.addEventListener('click', () => {
    if (!audio.paused && !audio.ended && !audio.error) { audio.pause(); return; }
    status.textContent = '';
    if (audio.error) audio.load();
    playCurrent();
  });
  audio.addEventListener('play', () => { connect(); refresh(); });
  for (const event of ['playing','pause','ended']) audio.addEventListener(event, refresh);
  audio.addEventListener('error', () => { status.textContent = 'The track could not load. Tap the disc to retry.'; refresh(); });
  reduced.addEventListener('change', refresh);
  document.addEventListener('visibilitychange', refresh);
  if ('IntersectionObserver' in window) {
    new IntersectionObserver(([entry]) => { visible = entry.isIntersecting; refresh(); }).observe(city);
  }
})();
