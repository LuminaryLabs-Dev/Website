import {legacyLaunch} from './route.mjs';
if(legacyLaunch(location.search)){
 document.title='Museum Multiverse: Lost Pages';
 document.getElementById('living-comic-style')?.remove();
 const app=document.createElement('div');app.id='app';document.body.replaceChildren(app);
 const css=document.createElement('link');css.rel='stylesheet';css.href='/apps/lost-pages/assets/index-BHhHc5P4.css';document.head.append(css);
 try{await import('/apps/lost-pages/assets/index-CVZtSEzq.js')}catch(e){app.textContent='The original exhibit could not load. ';const a=document.createElement('a');a.href='/apps/lost-pages/launcher/';a.textContent='Open the original launcher';app.append(a)}
}else{await import('./book/host.mjs')}
