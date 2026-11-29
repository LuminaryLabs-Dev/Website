// Preserve published QR/game query routes; use #pageNN or ?view=comic&page=pageNN for the reader.
export function legacyLaunch(search){const p=new URLSearchParams(search);return p.get('view')!=='comic'&&(p.has('page')||p.get('hub')==='1'||p.get('play')==='1'||p.get('mock')==='1');}
