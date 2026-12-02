/* Scroll-driven optical focus. Only image surfaces receive filters. */
(() => {
  const root = document.documentElement;
  const reduced = matchMedia('(prefers-reduced-motion: reduce)');
  const planes = [
    {selector:'.rooftop', max:5.2, hero:true},
    {selector:'.single-sleeve', max:6.0},
    {selector:'#release-gallery', max:4.8},
    {selector:'.episode-screen', max:5.6},
    {selector:'.closing-cutout', max:6.0, closing:true}
  ].map(config => ({...config, node:document.querySelector(config.selector), last:null})).filter(plane => plane.node);
  if (!planes.length) return;
  let pending = 0;
  const smooth = (a,b,x) => { const t = Math.max(0,Math.min(1,(x-a)/(b-a))); return t*t*(3-2*t); };
  function draw() {
    pending = 0;
    if (reduced.matches || document.hidden) return;
    const height = Math.max(1,window.innerHeight);
    const scrollTop = window.scrollY;
    const atStart = scrollTop <= 2;
    const atEnd = scrollTop + height >= root.scrollHeight - 3;
    const mobile = window.innerWidth <= 750 ? .78 : 1;
    // Read geometry together; write only changed filter values.
    const next = planes.map(plane => {
      const r = plane.node.getBoundingClientRect();
      if (!r.height || r.bottom < -height*.12 || r.top > height*1.12) return 0;
      if ((plane.hero && atStart) || (plane.closing && atEnd)) return 0;
      const visible = Math.max(0,Math.min(r.bottom,height)-Math.max(0,r.top));
      const coverage = visible / Math.max(1,Math.min(r.height,height));
      const distance = Math.max(0,height*.32-r.bottom,r.top-height*.68)/(height*.32);
      const depth = Math.max(smooth(0,.92,distance),.82*(1-smooth(.12,.76,coverage)));
      return Math.round(plane.max * mobile * depth * 10)/10;
    });
    planes.forEach((plane,index) => {
      const amount = next[index];
      if (plane.last === amount) return;
      plane.last = amount;
      plane.node.style.setProperty('--rack-filter',amount ? `blur(${amount}px)` : 'none');
      if (plane.hero) plane.node.style.setProperty('--rack-city-blur',`${Math.round(amount*.48*10)/10}px`);
    });
  }
  function request() {
    if (!pending && !reduced.matches && !document.hidden) pending = requestAnimationFrame(draw);
  }
  function applyPreference() {
    root.classList.toggle('rack-focus-active',!reduced.matches);
    if (reduced.matches) {
      if (pending) cancelAnimationFrame(pending);
      pending = 0;
      planes.forEach(plane => { plane.last = null; plane.node.style.removeProperty('--rack-filter'); plane.node.style.removeProperty('--rack-city-blur'); });
    } else request();
  }
  window.addEventListener('scroll',request,{passive:true});
  window.addEventListener('resize',request,{passive:true});
  window.addEventListener('load',request,{once:true});
  window.addEventListener('pageshow',request);
  document.addEventListener('visibilitychange',request);
  reduced.addEventListener('change',applyPreference);
  if ('ResizeObserver' in window) {
    const observer = new ResizeObserver(request);
    planes.forEach(plane => observer.observe(plane.node));
  }
  if (document.fonts) document.fonts.ready.then(request);
  applyPreference();
})();
