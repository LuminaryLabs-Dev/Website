// The publisher's visible player owns playback, captions, volume and fullscreen.
// The waveform is a graphic timeline. Its playhead follows YouTube's media clock.
(() => {
  const panel = document.querySelector('.episode-player');
  const poster = document.querySelector('.episode-poster');
  const screen = poster.parentElement;
  const jam = document.querySelector('#jam-audio');
  const toggle = panel.querySelector('.episode-toggle');
  const wave = panel.querySelector('.episode-wave');
  const seek = panel.querySelector('.episode-seek');
  const bars = panel.querySelector('.episode-bars');
  const elapsed = panel.querySelector('.episode-time');
  const duration = panel.querySelector('.episode-duration');
  const status = panel.querySelector('.episode-status');

  let frame, player, ready = false, playing = false, scrubbing = false;
  let clock, loadTimer, bufferingTimer, pendingSeek = null;
  let length = Number(seek.max);

  const strokes = Array.from({ length: 88 }, (_, i) => {
    const bar = document.createElement('i');
    const phrase = Math.abs(Math.sin(i * .115) * Math.cos(i * .207));
    bar.style.height = (12 + 88 * phrase * (.55 + .45 * Math.abs(Math.sin(i * 1.32)))) + '%';
    bars.appendChild(bar);
    return bar;
  });
  toggle.hidden = wave.hidden = panel.querySelector('.episode-times').hidden = false;

  function stamp(seconds) {
    const n = Math.max(0, Math.floor(seconds));
    return Math.floor(n / 60) + ':' + String(n % 60).padStart(2, '0');
  }

  function draw(time) {
    const t = Math.min(length, Math.max(0, time));
    const cursor = Math.floor(t / length * strokes.length);
    strokes.forEach((bar, i) => {
      bar.classList.toggle('heard', i < cursor);
      bar.classList.toggle('cursor', i === cursor);
    });
    seek.value = String(Math.floor(t));
    seek.setAttribute('aria-valuetext', stamp(t) + ' of ' + stamp(length));
    elapsed.textContent = stamp(t);
  }

  function sync() {
    if (!ready || scrubbing) return;
    const seconds = player.getDuration();
    if (seconds > 0 && seconds !== length) {
      length = seconds;
      seek.max = String(Math.floor(seconds));
      duration.textContent = stamp(seconds);
    }
    draw(player.getCurrentTime() || 0);
  }

  function setPlaying(active) {
    playing = active;
    toggle.classList.toggle('is-playing', active);
    toggle.setAttribute('aria-label', active ? 'Pause interview' : 'Play interview');
    clearInterval(clock);
    if (active) {
      jam.pause();
      clock = setInterval(sync, 200);
    }
  }

  function nativeControlsOnly(message) {
    clearTimeout(loadTimer);
    clearTimeout(bufferingTimer);
    setPlaying(false);
    ready = false;
    seek.disabled = toggle.disabled = true;
    status.textContent = message;
  }

  function attach() {
    if (!frame || player || !window.YT?.Player) return;
    player = new window.YT.Player(frame, { events: {
      onReady(event) {
        player = event.target;
        clearTimeout(loadTimer);
        ready = true;
        seek.disabled = toggle.disabled = false;
        status.textContent = '';
        if (pendingSeek !== null) player.seekTo(pendingSeek, true);
        pendingSeek = null;
        sync();
        setPlaying(player.getPlayerState() === 1);
      },
      onStateChange(event) {
        if (!ready) return;
        clearTimeout(bufferingTimer);
        if (event.data === 3) {
          bufferingTimer = setTimeout(() => {
            status.textContent = 'Still buffering? Open the episode on YouTube below the video.';
          }, 10000);
        } else if (event.data === 1) status.textContent = '';
        setPlaying(event.data === 1);
        if (event.data === 0) draw(length);
        else sync();
      },
      onAutoplayBlocked() {
        status.textContent = 'Press play in the video to start the interview.';
      },
      onError() {
        nativeControlsOnly('Playback is unavailable here. Use “Watch on YouTube” below the video.');
      }
    } });
  }

  function openEpisode() {
    if (frame) return;
    jam.pause();
    const video = new URL('https://www.youtube-nocookie.com/embed/qRCgN9Pk4EE');
    video.search = new URLSearchParams({
      autoplay: '1', playsinline: '1', enablejsapi: '1', origin: location.origin,
      start: String(Math.floor(pendingSeek || 0))
    }).toString();
    frame = document.createElement('iframe');
    frame.title = 'Get Off the Mic, episode 6 with Leon Zellers';
    frame.allow = 'autoplay; encrypted-media; picture-in-picture; fullscreen';
    frame.allowFullscreen = true;
    frame.referrerPolicy = 'strict-origin-when-cross-origin';
    frame.src = video.href;
    const fromPoster = document.activeElement === poster;
    poster.hidden = true;
    screen.appendChild(frame);
    if (fromPoster) frame.focus();
    toggle.disabled = true;
    status.textContent = 'Loading interview…';
    loadTimer = setTimeout(() => {
      if (!ready) nativeControlsOnly('Use the video controls or open the episode on YouTube.');
    }, 12000);
    if (window.YT?.Player) attach();
    else {
      window.onYouTubeIframeAPIReady = attach;
      const api = document.createElement('script');
      api.src = 'https://www.youtube.com/iframe_api';
      api.onerror = () => nativeControlsOnly('Use the video controls or open the episode on YouTube.');
      document.head.appendChild(api);
    }
  }

  poster.addEventListener('click', event => {
    if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
    event.preventDefault();
    openEpisode();
  });
  toggle.addEventListener('click', () => {
    if (!frame) openEpisode();
    else if (ready && playing) player.pauseVideo();
    else if (ready) {
      jam.pause();
      player.playVideo();
    }
  });
  seek.addEventListener('input', () => {
    scrubbing = true;
    draw(Number(seek.value));
  });
  seek.addEventListener('change', () => {
    scrubbing = false;
    const time = Number(seek.value);
    if (ready) player.seekTo(time, true);
    else {
      pendingSeek = time;
      openEpisode();
    }
  });
  seek.addEventListener('pointercancel', () => { scrubbing = false; sync(); });
  jam.addEventListener('play', () => {
    if (ready) player.pauseVideo();
    else if (frame) {
      // The native iframe may already be audible while the API is loading or unavailable.
      frame.contentWindow?.postMessage(JSON.stringify({ event: 'command', func: 'pauseVideo', args: [] }), 'https://www.youtube-nocookie.com');
    }
  });
  draw(0);
})();
