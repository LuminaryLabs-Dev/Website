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
  const tempos = [65,128,82,85,105,134];
  let selectionVersion = 0;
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
    const playing = !audio.paused && !audio.ended;
    const index = trackList.selectedIndex;
    const title = trackList.options[index].text;
    selectionVersion++;
    bass = highs = bassFloor = 0; lastHit=-Infinity; bands.fill(0);
    send();
    city.dispatchEvent(new CustomEvent('jam-track', {detail:index}));
    audio.src='assets/'+trackList.value+'.mp3';
    audio.setAttribute('aria-label',title+' by FlowForRhythm');
    credit.textContent='FlowForRhythm · ≈'+tempos[index]+' BPM';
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
    const playing = !audio.paused && !audio.ended;
    disc.setAttribute('aria-pressed', String(playing));
    const stage = city.parentElement;
    if (stage.classList.contains('performing') !== playing) {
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
    if (!audio.paused && !audio.ended) { audio.pause(); return; }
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
