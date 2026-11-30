(() => {
  const toggle = document.querySelector('.menu-toggle');
  const mobileNav = document.querySelector('.mobile-nav');
  const closeMenu = () => { if (!toggle || !mobileNav) return; toggle.setAttribute('aria-expanded','false'); toggle.setAttribute('aria-label','Open navigation'); mobileNav.classList.remove('is-open'); mobileNav.hidden = true; };
  if (toggle && mobileNav) {
    toggle.addEventListener('click', () => { const open = toggle.getAttribute('aria-expanded') !== 'true'; toggle.setAttribute('aria-expanded',String(open)); toggle.setAttribute('aria-label',open?'Close navigation':'Open navigation'); mobileNav.hidden=!open; mobileNav.classList.toggle('is-open',open); });
    mobileNav.querySelectorAll('a').forEach(link => link.addEventListener('click',closeMenu));
  }
  const revealNodes = document.querySelectorAll('.story-grid > *, .featured-release, .release-card, .watch-heading > *, .watch-card > *, .connect-top > *, .social-link');
  revealNodes.forEach((node,index)=>{node.dataset.reveal=index%3===0?'left':index%3===1?'up':'right';});
  if ('IntersectionObserver' in window) { const observer=new IntersectionObserver(entries=>entries.forEach(entry=>{if(entry.isIntersecting){entry.target.classList.add('is-visible');observer.unobserve(entry.target);}}),{threshold:.12,rootMargin:'0px 0px -6% 0px'});revealNodes.forEach(node=>observer.observe(node)); } else revealNodes.forEach(node=>node.classList.add('is-visible'));
  const dialog = document.querySelector('#watch-dialog');
  document.querySelectorAll('[data-open-dialog]').forEach(button=>button.addEventListener('click',()=>{if(dialog?.showModal)dialog.showModal();}));
  document.querySelectorAll('[data-close-dialog]').forEach(button=>button.addEventListener('click',()=>dialog?.close()));
  dialog?.addEventListener('click',event=>{if(event.target===dialog)dialog.close();});
  const navLinks = [...document.querySelectorAll('.primary-nav a')];
  const sections = ['#music','#story','#watch','#connect'].map(id=>document.querySelector(id)).filter(Boolean);
  if ('IntersectionObserver' in window) { const navObserver=new IntersectionObserver(entries=>entries.forEach(entry=>{if(entry.isIntersecting){navLinks.forEach(a=>a.classList.toggle('is-active',a.getAttribute('href')==='#'+entry.target.id));}}),{rootMargin:'-40% 0px -48% 0px'}); sections.forEach(section=>navObserver.observe(section)); }
  const ring=document.querySelector('.cursor-ring');
  if(ring && window.matchMedia('(pointer:fine)').matches){window.addEventListener('pointermove',event=>{document.body.classList.add('has-pointer');ring.style.left=event.clientX+'px';ring.style.top=event.clientY+'px';},{passive:true});}
  window.addEventListener('pointerdown',event=>{const pulse=document.createElement('span');pulse.className='tap-pulse';pulse.style.left=event.clientX+'px';pulse.style.top=event.clientY+'px';document.body.appendChild(pulse);pulse.addEventListener('animationend',()=>pulse.remove(),{once:true});},{passive:true});
  window.addEventListener('scroll',()=>document.querySelector('.site-header')?.classList.toggle('is-scrolled',window.scrollY>18),{passive:true});
  window.addEventListener('keydown',event=>{if(event.key==='Escape'){closeMenu();if(dialog?.open)dialog.close();}});
  const reduced=window.matchMedia('(prefers-reduced-motion: reduce)');
  if(reduced.matches)document.documentElement.classList.add('reduced-motion');
})();