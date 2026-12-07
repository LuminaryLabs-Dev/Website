// Midnight Pixel Harbor — original raster landscape, discrete low-resolution geometry.
float hpBox(vec2 p,vec2 a,vec2 b){return step(a.x,p.x)*step(a.y,p.y)*step(p.x,b.x)*step(p.y,b.y);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float scale=mix(68.,94.,uQuality);vec2 q=floor(p*scale)/scale;float horizon=-.15;
 vec3 c=mix(vec3(.055,.09,.19),vec3(.38,.25,.38),sat((.8-q.y)/1.2));
 float stars=step(.996,h2(floor(q*scale)))*step(.35,q.y);c+=vec3(.38,.42,.54)*stars;
 float moon=length(q-vec2(.34,.53));c+=vec3(.12,.045,.02)*exp(-moon*moon*12.);c=mix(c,vec3(.99,.75,.50),step(moon,.18));
 float distant=horizon+.24+.19*noise2(vec2(q.x*1.6,3.));c=mix(c,vec3(.21,.19,.30),step(q.y,distant));
 float hills=horizon+.13+.16*noise2(vec2(q.x*3.7,4.));c=mix(c,vec3(.12,.13,.25),step(q.y,hills));
 float row=floor(q.x*7.);float local=fract(q.x*7.);float height=.10+.26*h2(vec2(row,5.));
 float wall=step(q.y,horizon+height)*step(horizon,q.y)*step(.06,local)*step(local,.94);
 c=mix(c,vec3(.035,.065,.11),wall);float roof=step(abs(local-.5),.035)*step(horizon+height,q.y)*step(q.y,horizon+height+.055);c=mix(c,vec3(.06,.08,.13),roof);
 vec2 win=fract(vec2(q.x*35.,(q.y-horizon)*39.));float lamp=step(.26,win.x)*step(win.x,.7)*step(.25,win.y)*step(win.y,.65)*step(.35,h2(floor(vec2(q.x*35.,(q.y-horizon)*39.))));c=mix(c,vec3(.97,.55,.25),wall*lamp);
 if(q.y<horizon){float z=horizon-q.y;float wx=q.x+.025*sin(z*85.+uTime*1.5);float band=step(.67,noise2(vec2(wx*30.,z*28.-uTime*.25)));c=mix(vec3(.025,.085,.14),vec3(.34,.22,.28),exp(-z*3.));c+=vec3(.26,.12,.04)*band*exp(-z*3.5)*step(.55,h2(vec2(floor(wx*8.),5.)));float moonTrail=step(abs(wx-.34),.07+.20*z)*step(.35,noise2(vec2(wx*35.,z*65.-uTime*.7)));c+=vec3(.29,.17,.065)*moonTrail*exp(-z*3.);}
 float bx=.31*sin(uTime*.21);float wake=step(abs(q.x-bx),.38)*step(abs(q.y+.47-.012*sin(q.x*55.+uTime*3.)),.012);c=mix(c,vec3(.34,.40,.46),wake*.62);float boat=hpBox(q,vec2(bx-.23,-.45),vec2(bx+.23,-.39));boat*=step(abs(q.x-bx),.23-.45*max(0.,-.40-q.y));c=mix(c,vec3(.025,.035,.065),boat);c=mix(c,vec3(.75,.25,.16),hpBox(q,vec2(bx-.095,-.39),vec2(bx+.11,-.33)));c=mix(c,vec3(.98,.74,.40),hpBox(q,vec2(bx-.065,-.375),vec2(bx-.015,-.345)));c=mix(c,vec3(.04,.05,.09),hpBox(q,vec2(bx+.055,-.33),vec2(bx+.066,-.22)));
 float pier=hpBox(q,vec2(-.97,-.78),vec2(-.63,-.72))+hpBox(q,vec2(-.91,-1.),vec2(-.875,-.72))+hpBox(q,vec2(-.70,-1.),vec2(-.665,-.72));c=mix(c,vec3(.028,.035,.065),sat(pier));c=mix(c,vec3(.80,.40,.13),hpBox(q,vec2(-.89,-.70),vec2(-.865,-.66)));color=vec4(clamp(c,0.,1.),1.);
}
