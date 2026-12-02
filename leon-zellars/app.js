(() => {
  const portrait = document.querySelector('.hero-portrait');
  const photo = portrait?.querySelector('img');
  if (photo) {
    const revealPortrait = () => portrait.classList.add('is-ready');
    if (photo.complete && photo.naturalWidth) revealPortrait();
    else photo.addEventListener('load', revealPortrait, { once: true });
  }
  const menu = document.querySelector('.edge-menu');
  const trigger = menu.querySelector('summary');
  const links = menu.querySelector('nav');
  let openedByPointer = false;
  let dismissedAtEdge = false;
  const closeMenu = () => {
    menu.open = false;
    openedByPointer = false;
    dismissedAtEdge = true;
  };
  document.addEventListener('pointermove', event => {
    if (event.pointerType !== 'mouse') return;
    if (event.clientY > 26) dismissedAtEdge = false;
    if (event.clientY <= 26 && !dismissedAtEdge && !menu.open) {
      menu.open = true;
      openedByPointer = true;
    } else if (menu.open && openedByPointer &&
        event.clientY > links.getBoundingClientRect().bottom + 10 &&
        !links.contains(document.activeElement)) {
      closeMenu();
    }
  }, { passive: true });
  document.documentElement.addEventListener('pointerleave', () => {
    if (openedByPointer && !links.contains(document.activeElement)) closeMenu();
  });
  trigger.addEventListener('click', () => {
    openedByPointer = false;
    dismissedAtEdge = menu.open;
  });
  document.addEventListener('pointerdown', event => {
    if (menu.open && !menu.contains(event.target)) closeMenu();
  });
  menu.addEventListener('focusout', event => {
    if (event.relatedTarget && !menu.contains(event.relatedTarget)) closeMenu();
  });
  links.addEventListener('click', event => {
    const link = event.target.closest('a');
    if (!link) return;
    closeMenu();
    document.querySelector(link.hash)?.focus({ preventScroll: true });
  });
  menu.addEventListener('keydown', event => {
    if (event.key === 'Escape' && menu.open) {
      closeMenu();
      trigger.focus();
    }
  });
  const revealNodes = document.querySelectorAll('.story-grid > *, .featured-release, .release-card, .closing-performance, .social-link');
  revealNodes.forEach((node,index)=>{node.dataset.reveal=index%3===0?'left':index%3===1?'up':'right';});
  if ('IntersectionObserver' in window) { const observer=new IntersectionObserver(entries=>entries.forEach(entry=>{if(entry.isIntersecting){entry.target.classList.add('is-visible');observer.unobserve(entry.target);}}),{threshold:.12,rootMargin:'0px 0px -6% 0px'});revealNodes.forEach(node=>observer.observe(node)); } else revealNodes.forEach(node=>node.classList.add('is-visible'));
  const navLinks = [...links.querySelectorAll('a')];
  const sections = ['#music','#story','#connect'].map(id=>document.querySelector(id)).filter(Boolean);
  if ('IntersectionObserver' in window) { const navObserver=new IntersectionObserver(entries=>entries.forEach(entry=>{if(entry.isIntersecting){navLinks.forEach(a=>a.classList.toggle('is-active',a.getAttribute('href')==='#'+entry.target.id));}}),{rootMargin:'-40% 0px -48% 0px'}); sections.forEach(section=>navObserver.observe(section)); }
  window.addEventListener('keydown',event=>{if(event.key==='Escape' && menu.open)closeMenu();});
  const reduced=window.matchMedia('(prefers-reduced-motion: reduce)');
  if(reduced.matches)document.documentElement.classList.add('reduced-motion');
})();

/* Native horizontal catalog controls and exact provider-sourced cover art. */
(() => {
  const gallery = document.querySelector('#release-gallery');
  if (!gallery) return;
  const buttons = [...document.querySelectorAll('[data-gallery-direction]')];
  const sync = () => {
    const max = Math.max(0, gallery.scrollWidth - gallery.clientWidth);
    buttons.forEach(button => {
      button.disabled = Number(button.dataset.galleryDirection) < 0
        ? gallery.scrollLeft < 2 : gallery.scrollLeft >= max - 2;
    });
  };
  buttons.forEach(button => button.addEventListener('click', () => {
    const card = gallery.querySelector('.release-card');
    const step = card.getBoundingClientRect().width + (parseFloat(getComputedStyle(gallery).columnGap) || 0);
    gallery.scrollBy({left: Number(button.dataset.galleryDirection) * step, behavior: matchMedia('(prefers-reduced-motion: reduce)').matches ? 'instant' : 'smooth'});
  }));
  gallery.addEventListener('scroll', sync, {passive:true});
  window.addEventListener('resize', sync, {passive:true});
  sync();
  const card = gallery.querySelector('[data-official-art="1821432936"]');
  if (!card) return;
  const cover = card.querySelector('img');
  const status = card.querySelector('.artwork-status');
  const callback = '__leonOfficialCover1821432936';
  const script = document.createElement('script');
  let timeout;
  function cleanup() { clearTimeout(timeout); script.remove(); delete window[callback]; }
  window[callback] = payload => {
    try {
      const album = Array.isArray(payload?.results) && payload.results.find(item =>
        Number(item.collectionId) === 1821432936 &&
        /leon zellers/i.test(item.artistName || '') &&
        /tell me you love me/i.test(item.collectionName || ''));
      if (!album?.artworkUrl100) return;
      const url = new URL(album.artworkUrl100);
      if (url.protocol !== 'https:' || !/(^|\.)mzstatic\.com$/i.test(url.hostname)) return;
      url.pathname = url.pathname.replace(/100x100(?:bb|-75)?\.(jpg|png|webp)$/i, '600x600bb.$1');
      cover.addEventListener('load', () => { cover.hidden = false; status.hidden = true; }, {once:true});
      cover.addEventListener('error', () => { cover.hidden = true; status.hidden = false; }, {once:true});
      cover.src = url.href;
    } catch { /* Leave the verified release link, never invent substitute artwork. */ }
    finally { cleanup(); }
  };
  script.src = 'https://itunes.apple.com/lookup?id=1821432936&country=US&entity=album&callback=' + callback;
  script.async = true;
  script.onerror = cleanup;
  timeout = setTimeout(cleanup, 12000);
  document.head.appendChild(script);
})();
