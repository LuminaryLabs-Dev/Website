/* The site builder renders both navigation landmarks in their final positions. */
(() => {
  function enhance(disclosure, owner, nav, breakpoint) {
    const trigger = disclosure?.querySelector('summary');
    if (!trigger || !owner || !nav) return;
    const close = (restoreFocus = false) => {
      if (!disclosure.open) return;
      disclosure.open = false;
      if (restoreFocus) trigger.focus();
    };
    document.addEventListener('pointerdown', event => {
      if (!owner.contains(event.target)) close();
    });
    nav.addEventListener('click', event => {
      if (event.target.closest('a')) close();
    });
    owner.addEventListener('keydown', event => {
      if (event.key === 'Escape' && disclosure.open) {
        event.preventDefault();
        close(true);
      }
    });
    owner.addEventListener('focusout', event => {
      if (event.relatedTarget && !owner.contains(event.relatedTarget)) close();
    });
    const viewport = matchMedia(breakpoint);
    viewport.addEventListener('change', () => close());
  }
  enhance(document.querySelector('.primary-disclosure'), document.querySelector('.site-header'), document.querySelector('#site-nav'), '(max-width: 960px)');
  enhance(document.querySelector('.extras-disclosure'), document.querySelector('.extras-rail'), document.querySelector('#extras-nav'), '(max-width: 760px)');
})();
