import { resolveShaderRelease } from '../../shader/shader-viewer.js?v=gallery-hero-1';
import { createLibrary } from './gallery-loader.js';

// One draw per document, including when reduced motion recreates the renderer.
// Mix in entropy so simultaneous visits need not show the same work.
const seed = (Date.now() ^ crypto.getRandomValues(new Uint32Array(1))[0]) >>> 0;
let selection;

async function choose() {
  const release = await resolveShaderRelease();
  const library = await createLibrary({ ...release, timeout: 6000 });
  // The gallery's numbered catalog is contiguous and starts at one.
  const id = 1 + Math.floor(seed / 0x100000000 * library.size);
  return { library, id };
}

export async function loadHero(signal) {
  // Leave the existing loading cover time to draw the original local shader
  // when the gallery release, catalog or source is unavailable.
  const request = AbortSignal.any([signal, AbortSignal.timeout(21000)]);
  const cancelled = new Promise((_, reject) => {
    request.addEventListener('abort', () => reject(request.reason), { once: true });
  });
  const { library, id } = await Promise.race([selection ??= choose(), cancelled]);
  return library.load(id, { signal: request, variant: 'screen' });
}
