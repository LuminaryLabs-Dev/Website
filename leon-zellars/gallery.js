/* Infinite rightward record reel. Copies repeat the real releases; no duplicate tab stops. */
(() => {
  const gallery = document.querySelector('#release-gallery');
  const frame = gallery?.closest('.gallery-frame');
  if (!frame) return;
  const originals = [...gallery.querySelectorAll('.release-card')];
  const arrows = [...frame.querySelectorAll('[data-gallery-direction]')];
  const toggle = frame.querySelector('[data-gallery-auto]');
  const reduced = matchMedia('(prefers-reduced-motion: reduce)');
  if (!originals.length || !toggle) return;
  let enabled = !reduced.matches, visible = !('IntersectionObserver' in window);
  let hovering = false, pointerDown = false, focused = false, pointerKind = "";
  let copies = [], period = 0, position = 0, raf = 0, last = 0, holdUntil = 0;
  const speed = 42; // CSS pixels per second; decreasing scrollLeft moves the covers right.
  const limit = () => Math.max(0, gallery.scrollWidth - gallery.clientWidth);
  const mod = (x, n) => ((x % n) + n) % n;
  const middle = x => period + mod(x, period);
  function mirrorArt(original, copy) {
    const src = original.querySelector('img');
    const dest = copy.querySelector('img');
    if (src && dest) {
      for (const attr of ['src', 'srcset', 'sizes', 'hidden']) {
        const value = src.getAttribute(attr);
        if (value === null) dest.removeAttribute(attr);
        else if (dest.getAttribute(attr) !== value) dest.setAttribute(attr, value);
      }
    }
    const status = original.querySelector('.artwork-status');
    const duplicate = copy.querySelector('.artwork-status');
    if (status && duplicate) duplicate.hidden = status.hidden;
  }
  function makeCopy(original, index) {
    const copy = original.cloneNode(true);
    copy.dataset.galleryCopy = String(index);
    copy.setAttribute('aria-hidden', 'true');
    copy.removeAttribute('data-official-art');
    copy.removeAttribute('data-reveal');
    copy.classList.remove('is-visible');
    copy.querySelectorAll('[id]').forEach(node => node.removeAttribute('id'));
    copy.querySelectorAll('a,button,input,select,textarea,[tabindex]').forEach(node => node.tabIndex = -1);
    copy.querySelectorAll('img').forEach(img => img.loading = 'eager');
    return copy;
  }
  function ensureTrailingCopies() {
    if (!period || !copies.length) return;
    // One preceding cycle and enough following cycles for a full-width reel,
    // including ultrawide screens and the next manual navigation step.
    const needed = (1 + Math.ceil((gallery.clientWidth + 64) / period)) * originals.length;
    while (copies.length < needed) {
      const extra = originals.map(makeCopy);
      copies.push(...extra);
      gallery.append(...extra);
    }
  }
  function measure() {
    if (!copies.length) { period = 0; return; }
    const next = originals[0].getBoundingClientRect().left - copies[0].getBoundingClientRect().left;
    if (next <= 0) return;
    if (Math.abs(next - period) > .05) {
      const phase = period ? mod(gallery.scrollLeft, period) / period : 0;
      period = next;
      ensureTrailingCopies();
      if (!focused && !pointerDown) gallery.scrollLeft = period * (1 + phase);
      position = gallery.scrollLeft;
      last = 0;
    } else { ensureTrailingCopies(); }
  }
  function setupCopies() {
    if (!reduced.matches && !copies.length) {
      const before = originals.map(makeCopy);
      const after = originals.map(makeCopy);
      copies = [...before, ...after];
      gallery.prepend(...before);
      gallery.append(...after);
      measure();
    } else if (reduced.matches && copies.length) {
      const offset = period ? mod(gallery.scrollLeft, period) : 0;
      copies.forEach(copy => copy.remove());
      copies = [];
      period = 0;
      gallery.scrollLeft = Math.min(offset, limit());
      position = gallery.scrollLeft;
    }
  }
  const canLoop = () => period > 0 && limit() >= 2 * period - 2;
  function sync() {
    const max = limit(), looping = canLoop();
    arrows.forEach(button => {
      button.disabled = !looping && (Number(button.dataset.galleryDirection) < 0
        ? gallery.scrollLeft <= 1 : gallery.scrollLeft >= max - 1);
    });
    toggle.disabled = reduced.matches || !looping;
    const state = enabled && !reduced.matches ? 'pause' : 'play';
    const label = reduced.matches ? 'Auto-scroll disabled by reduced motion' : enabled ? 'Pause auto-scroll' : 'Resume auto-scroll';
    if (toggle.dataset.galleryState !== state) toggle.dataset.galleryState = state;
    if (toggle.getAttribute('aria-label') !== label) toggle.setAttribute('aria-label', label);
    if (toggle.title !== label) toggle.title = label;
  }
  function eligible() {
    return enabled && !reduced.matches && visible && !document.hidden && !hovering && !pointerDown && !focused && canLoop();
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
    if (Math.abs(position - gallery.scrollLeft) > 3) position = gallery.scrollLeft;
    position = middle(position - speed * dt);
    gallery.scrollLeft = position;
    raf = requestAnimationFrame(tick);
  }
  function manual() { holdUntil = performance.now() + 3500; last = 0; position = gallery.scrollLeft; schedule(); }
  function resumeAfterHover() { holdUntil = 0; last = 0; position = gallery.scrollLeft; schedule(); }
  arrows.forEach(button => button.addEventListener('click', () => {
    manual();
    if (canLoop()) gallery.scrollLeft = middle(gallery.scrollLeft);
    const cards = [...gallery.querySelectorAll('.release-card')];
    const offset = gallery.getBoundingClientRect().left + gallery.clientLeft;
    const padding = parseFloat(getComputedStyle(gallery).paddingInlineStart) || 0;
    const current = gallery.scrollLeft;
    const targets = cards.map(card => Math.min(limit(), Math.max(0, card.getBoundingClientRect().left - offset + current - padding)));
    const sign = Number(button.dataset.galleryDirection);
    const next = sign > 0 ? targets.find(x => x > current + 2) ?? limit() : targets.reverse().find(x => x < current - 2) ?? 0;
    gallery.scrollTo({left:next, behavior:reduced.matches ? 'instant' : 'smooth'});
  }));
  toggle.hidden = false;
  toggle.addEventListener('click', () => { enabled = !enabled; if (enabled) holdUntil = 0; sync(); schedule(); });
  gallery.addEventListener('scroll', sync, {passive:true});
  gallery.addEventListener('pointerenter', event => { if (event.pointerType === 'mouse') { hovering = true; schedule(); } });
  gallery.addEventListener('pointerleave', event => {
    if (event.pointerType === 'mouse') { hovering = false; resumeAfterHover(); }
  });
  gallery.addEventListener('pointerdown', event => {
    pointerDown = true; pointerKind = event.pointerType; focused = false; schedule();
  }, {passive:true});
  const release = () => {
    if (!pointerDown) return;
    pointerDown = false;
    if (pointerKind === 'mouse' && !hovering) resumeAfterHover();
    else manual();
  };
  window.addEventListener('pointerup', release, {passive:true});
  window.addEventListener('pointercancel', release, {passive:true});
  window.addEventListener('blur', () => { release(); hovering = false; schedule(); });
  gallery.addEventListener('wheel', manual, {passive:true});
  gallery.addEventListener('keydown', () => { focused = true; manual(); });
  gallery.addEventListener('focusin', event => { focused = event.target.matches(':focus-visible'); schedule(); });
  gallery.addEventListener('focusout', event => {
    if (!gallery.contains(event.relatedTarget)) { focused = false; resumeAfterHover(); }
  });
  const resize = () => { measure(); sync(); schedule(); };
  window.addEventListener('resize', resize, {passive:true});
  if ('ResizeObserver' in window) new ResizeObserver(resize).observe(gallery);
  if ('IntersectionObserver' in window) new IntersectionObserver(([entry]) => { visible = entry.isIntersecting; schedule(); }, {threshold:0.1}).observe(gallery);
  document.addEventListener('visibilitychange', schedule);
  reduced.addEventListener('change', () => { if (reduced.matches) enabled = false; stop(); setupCopies(); sync(); schedule(); });
  if ('MutationObserver' in window) {
    originals.forEach((original, index) => new MutationObserver(() => {
      copies.filter(copy => Number(copy.dataset.galleryCopy) === index).forEach(copy => mirrorArt(original, copy));
    }).observe(original, {subtree:true, attributes:true, attributeFilter:['src','srcset','sizes','hidden']}));
  }
  setupCopies(); sync(); schedule();
})();
