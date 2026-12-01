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
  const revealNodes = document.querySelectorAll('.story-grid > *, .featured-release, .release-card, .watch-heading > *, .watch-card > *, .connect-top > *, .social-link');
  revealNodes.forEach((node,index)=>{node.dataset.reveal=index%3===0?'left':index%3===1?'up':'right';});
  if ('IntersectionObserver' in window) { const observer=new IntersectionObserver(entries=>entries.forEach(entry=>{if(entry.isIntersecting){entry.target.classList.add('is-visible');observer.unobserve(entry.target);}}),{threshold:.12,rootMargin:'0px 0px -6% 0px'});revealNodes.forEach(node=>observer.observe(node)); } else revealNodes.forEach(node=>node.classList.add('is-visible'));
  const dialog = document.querySelector('#watch-dialog');
  document.querySelectorAll('[data-open-dialog]').forEach(button=>button.addEventListener('click',()=>{if(dialog?.showModal)dialog.showModal();}));
  document.querySelectorAll('[data-close-dialog]').forEach(button=>button.addEventListener('click',()=>dialog?.close()));
  dialog?.addEventListener('click',event=>{if(event.target===dialog)dialog.close();});
  const navLinks = [...links.querySelectorAll('a')];
  const sections = ['#music','#story','#watch','#connect'].map(id=>document.querySelector(id)).filter(Boolean);
  if ('IntersectionObserver' in window) { const navObserver=new IntersectionObserver(entries=>entries.forEach(entry=>{if(entry.isIntersecting){navLinks.forEach(a=>a.classList.toggle('is-active',a.getAttribute('href')==='#'+entry.target.id));}}),{rootMargin:'-40% 0px -48% 0px'}); sections.forEach(section=>navObserver.observe(section)); }
  window.addEventListener('keydown',event=>{if(event.key==='Escape'){if(menu.open)closeMenu();if(dialog?.open)dialog.close();}});
  const reduced=window.matchMedia('(prefers-reduced-motion: reduce)');
  if(reduced.matches)document.documentElement.classList.add('reduced-motion');
})();
