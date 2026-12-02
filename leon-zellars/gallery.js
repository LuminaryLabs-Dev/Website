/* Native gallery motion: a single reversible sweep, with no cloned links. */
(() => {
  const gallery = document.querySelector('#release-gallery');
  const frame = gallery?.closest('.gallery-frame');
  if (!frame) return;
  const arrows = [...frame.querySelectorAll('[data-gallery-direction]')];
  const toggle = frame.querySelector('[data-gallery-auto]');
  const reduced = matchMedia('(prefers-reduced-motion: reduce)');
  let enabled = !reduced.matches, visible = !('IntersectionObserver' in window);
  let hovering = false, pointerDown = false, focused = false;
  let direction = 1, raf = 0, last = 0, position = 0, holdUntil = 0;
  const speed = 42; // CSS pixels per second
  const limit = () => Math.max(0, gallery.scrollWidth - gallery.clientWidth);
  function sync() {
    const max = limit();
    arrows.forEach(button => {
      button.disabled = Number(button.dataset.galleryDirection) < 0
        ? gallery.scrollLeft <= 1 : gallery.scrollLeft >= max - 1;
    });
    toggle.disabled = reduced.matches || max <= 1;
    toggle.textContent = reduced.matches ? 'Auto-scroll off' : enabled ? 'Pause' : 'Play';
    toggle.setAttribute('aria-label', reduced.matches ? 'Auto-scroll disabled by reduced motion' : enabled ? 'Pause auto-scroll' : 'Resume auto-scroll');
  }
  function eligible() {
    return enabled && !reduced.matches && visible && !document.hidden && !hovering && !pointerDown && !focused && limit() > 1;
  }
  function stop() { if (raf) cancelAnimationFrame(raf); raf = 0; last = 0; }
  function schedule() {
    if (!eligible()) { stop(); return; }
    if (!raf) { position = gallery.scrollLeft; last = 0; raf = requestAnimationFrame(tick); }
  }
  function tick(now) {
    raf = 0;
    if (!eligible()) { last = 0; return; }
    if (now < holdUntil) { last = 0; position = gallery.scrollLeft; raf = requestAnimationFrame(tick); return; }
    if (!last) { last = now; position = gallery.scrollLeft; }
    const dt = Math.min(.05, Math.max(0, (now - last) / 1000));
    last = now;
    const max = limit();
    if (Math.abs(position - gallery.scrollLeft) > 3) position = gallery.scrollLeft;
    position += direction * speed * dt;
    if (position >= max && direction > 0) { position = max; direction = -1; holdUntil = now + 800; }
    else if (position <= 0 && direction < 0) { position = 0; direction = 1; holdUntil = now + 800; }
    gallery.scrollLeft = position;
    raf = requestAnimationFrame(tick);
  }
  function manual() { holdUntil = performance.now() + 3500; last = 0; position = gallery.scrollLeft; schedule(); }
  arrows.forEach(button => button.addEventListener('click', () => {
    manual();
    const cards = [...gallery.querySelectorAll('.release-card')];
    const offset = gallery.getBoundingClientRect().left + gallery.clientLeft;
    const padding = parseFloat(getComputedStyle(gallery).paddingInlineStart) || 0;
    const targets = cards.map(card => Math.min(limit(), Math.max(0, card.getBoundingClientRect().left - offset + gallery.scrollLeft - padding)));
    const current = gallery.scrollLeft;
    const sign = Number(button.dataset.galleryDirection);
    direction = sign;
    const next = sign > 0 ? targets.find(x => x > current + 2) ?? limit() : targets.reverse().find(x => x < current - 2) ?? 0;
    gallery.scrollTo({left:next, behavior:reduced.matches ? 'instant' : 'smooth'});
  }));
  toggle.hidden = false;
  toggle.addEventListener('click', () => { enabled = !enabled; if (enabled) holdUntil = 0; sync(); schedule(); });
  gallery.addEventListener('scroll', sync, {passive:true});
  gallery.addEventListener('pointerenter', event => { if (event.pointerType === 'mouse') { hovering = true; schedule(); } });
  gallery.addEventListener('pointerleave', event => { if (event.pointerType === 'mouse') { hovering = false; manual(); } });
  gallery.addEventListener('pointerdown', () => { pointerDown = true; schedule(); }, {passive:true});
  const release = () => { if (pointerDown) { pointerDown = false; manual(); } };
  window.addEventListener('pointerup', release, {passive:true});
  window.addEventListener('pointercancel', release, {passive:true});
  window.addEventListener('blur', release);
  gallery.addEventListener('wheel', manual, {passive:true});
  gallery.addEventListener('keydown', manual);
  gallery.addEventListener('focusin', () => { focused = true; schedule(); });
  gallery.addEventListener('focusout', event => { if (!gallery.contains(event.relatedTarget)) { focused = false; manual(); } });
  const resize = () => { position = gallery.scrollLeft; sync(); schedule(); };
  window.addEventListener('resize', resize, {passive:true});
  if ('ResizeObserver' in window) new ResizeObserver(resize).observe(gallery);
  if ('IntersectionObserver' in window) new IntersectionObserver(([entry]) => { visible = entry.isIntersecting; schedule(); }, {threshold:0.1}).observe(gallery);
  document.addEventListener('visibilitychange', schedule);
  reduced.addEventListener('change', () => { if (reduced.matches) enabled = false; sync(); schedule(); });
  sync(); schedule();
})();
