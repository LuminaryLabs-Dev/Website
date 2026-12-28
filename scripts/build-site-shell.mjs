import fs from 'node:fs/promises';
import path from 'node:path';
import {fileURLToPath} from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const pages = [
  'index.html', 'nexus-arcade/index.html', 'opensource.html', 'services.html',
  'services/apex-benchworks/index.html', 'portfolio.html', 'team.html', 'contact.html',
  'articles/index.html', 'articles/prompt-engineering-isnt-dead/index.html',
  'privacy/cosmic-crafter/index.html', 'assets/index.html', 'assets/medieval-marketplace/index.html',
  'stitchlm/index.html', 'stitchlm/thanks/index.html',
];
// Ordered by appearance within each navigation landmark.
const links = [
  { label:'Home', href:'/index.html', placement:'top' },
  { label:'Team', href:'/team.html', placement:'top' },
  { label:'Open Source', href:'/opensource.html', placement:'top' },
  { label:'Services', href:'/services.html', placement:'top' },
  { label:'Portfolio', href:'/portfolio.html', placement:'top' },
  { label:'Contact', href:'/contact.html', placement:'top' },
  { label:'Nexus Engine Studio', href:'/nexus-engine-studio/', placement:'extras', icon:'<rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/><path d="M14 17h7m-3.5-3.5v7"/>' },
  { label:'Assets', href:'/assets/', placement:'extras', icon:'<path d="m12 2 9 5-9 5-9-5 9-5Zm-9 5v10l9 5 9-5V7M12 12v10"/>' },
  { label:'Shaders', href:'/shaders/', placement:'extras', icon:'<path d="M12 4 4 20h16L12 4Z"/><path d="m1 11 8 3 4 1 9-5M13 15l10 2M13 15l8 7"/>' },
  { label:'Articles', href:'/articles/', placement:'extras', icon:'<path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2Z"/><path d="M9 7h7m-7 4h7"/>' },
  { label:'Nexus Arcade', href:'/nexus-arcade/', placement:'extras', icon:'<rect x="3" y="8" width="18" height="11" rx="5"/><path d="M8 11v5m-2.5-2.5h5M15.5 12.5h.01M18 15h.01"/>' },
  { label:'APEX Benchworks', href:'/apex', placement:'extras', icon:'<path d="m3 18 9-13 9 13M8 15h8"/>' },
  { label:'StitchLM', href:'/stitchlm/', placement:'extras', icon:'<circle cx="12" cy="12" r="3"/><circle cx="12" cy="12" r="9"/><path d="M12 3v6m0 6v6M3 12h6m6 0h6"/>' },
];
const unique = new Set();
for (const {href,label,placement,icon} of links) {
  if (unique.has(href) || !href.startsWith('/') || !label ||
      !['top','extras'].includes(placement) || (placement === 'extras') !== Boolean(icon)) {
    throw Error(`Invalid or duplicate navigation entry: ${href}`);
  }
  unique.add(href);
}
const read = file => fs.readFile(path.join(root,file),'utf8');
const [header,extras,footer] = await Promise.all(
  ['templates/site-header.html','templates/site-extras.html','templates/site-footer.html'].map(read),
);
const escape = value => value.replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const check = process.argv.includes('--check');
const shellRevision = 'static-nav-1';

function activeFor(pathname) {
  if (pathname.startsWith('/stitchlm/')) return '/stitchlm/';
  if (pathname.startsWith('/nexus-arcade/')) return '/nexus-arcade/';
  if (pathname.startsWith('/services/')) return '/services.html';
  if (pathname === '/articles/index.html') return '/articles/';
  if (pathname.startsWith('/assets/')) return '/assets/';
  return pathname;
}
function renderLinks(placement,pathname) {
  return links.filter(link => link.placement === placement).map(({label,href,icon}) => {
    const active = href === activeFor(pathname) || href === '/apex' && pathname === '/services/apex-benchworks/index.html';
    const current = active ? ' aria-current="page"' : '';
    const text = escape(label);
    if (placement === 'top') return `      <a href="${escape(href)}"${active?' class="active"':''}${current}>${text}</a>`;
    return `    <a href="${escape(href)}" class="extras-rail-link" data-label="${text}" aria-label="${text}" title="${text}"${current}><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${icon}</svg></a>`;
  }).join('\n');
}
const block = name => new RegExp(`<!-- site:${name}:start -->[\\s\\S]*?<!-- site:${name}:end -->`,'g');
let drift = false;
for (const file of pages) {
  const source = await read(file);
  for (const name of ['header','footer']) {
    if ([...source.matchAll(block(name))].length !== 1) throw Error(`Expected exactly one ${name} block: ${file}`);
  }
  const extrasCount = [...source.matchAll(block('extras'))].length;
  if (extrasCount > 1) throw Error(`Duplicate Extras block: ${file}`);
  const pathname = '/'+file;
  const headerMarkup = header.replace('{{links}}',renderLinks('top',pathname)).trim();
  const extrasMarkup = extras.replace('{{links}}',renderLinks('extras',pathname)).trim();
  // Keep the studio description specific to the homepage on future shell builds.
  const footerMarkup = file === 'index.html'
    ? footer.replace('AI Consultants and Software Developers', 'Independent software and interactive technology studio')
    : footer;
  const next = source.replace(block('extras'),'')
    .replace(/<!-- site:header:start -->[\s\S]*?<!-- site:header:end -->(?:\n(?=\n))?/, () => headerMarkup+'\n'+extrasMarkup)
    .replace(block('footer'), () => footerMarkup.trim())
    .replace(/(\/assets\/(?:css\/site-shell\.css|js\/site-nav\.js))(?:\?[^"'\s>]*)?/g, `$1?v=${shellRevision}`);
  if (next !== source) {
    drift = true;
    if (check) console.error(`Shared shell differs: ${file}`);
    else await fs.writeFile(path.join(root,file),next);
  }
}
if (check && drift) process.exitCode = 1;
else console.log(`Shared shell ${check?'verified':'generated'} for ${pages.length} pages.`);
