export const RESOLUTIONS=Object.freeze({'4k':[3840,2160],'1440p':[2560,1440],'1080p':[1920,1080],'720p':[1280,720],'preview':[480,270]});
export const RENDER_OPTIONS=Object.freeze({backend:'wasm',memoryBudgetBytes:448*1024**2,maxResourceBytes:2*1024**2,maxFragments:65536,handoverBudgetBytes:1024*1024**2,nativeTileSize:1920,maxFrameDimension:3840,maxFramePixels:3840*2160});
export function nativeFrame(spec){return {...spec,frame:{...spec.frame,quality:'native'}};}
