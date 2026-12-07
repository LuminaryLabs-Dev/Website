// Calcite Grotto — original layered cave illustration with water reflections.
float cgRoof(float x,float k){return .52+.13*sin(x*3.+k)+.11*sin(x*7.2+k*2.)-.40*pow(.5+.5*sin(x*8.1+k),12.);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=(2.*pixel-uResolution)/min(uResolution.x,uResolution.y);float t=uTime*.22;float water=-.32;vec2 q=p;bool wet=p.y<water;if(wet){q.y=2.*water-p.y;q.x+=.015*sin(p.y*76.-t*5.)+.009*sin(p.x*14.+t);}
 vec3 c=mix(vec3(.03,.08,.12),vec3(.38,.70,.61),exp(-dot(q-vec2(.08,.05),q-vec2(.08,.05))*1.9));
 for(int i=0;i<5;i++){float k=float(i);vec2 z=q;z.x+=.025*sin(t+k)*k;float top=cgRoof(z.x*(1.+.15*k),k*2.1)+.09*k-.07*exp(-pow(abs(z.x+.54)/.18,2.));float bottom=-.55+.07*sin(z.x*6.+k)+.28*pow(.5+.5*sin(z.x*6.7+k*1.8),14.)-.06*k;float d=min(top-z.y,z.y-bottom);float m=1.-smoothstep(-.008,.008,d);vec3 stone=mix(vec3(.20,.33,.32),vec3(.06,.043,.046),k/4.);stone*=.65+.35*noise2(vec2(z.x*32.,z.y*6.)+k);stone+=vec3(.14,.09,.035)*pow(.5+.5*sin(z.x*62.+3.*noise2(z*9.)),6.);stone+=vec3(.25,.17,.10)*exp(-abs(d)*50.)*(.5+.5*exp(-abs(z.x)*.55));c=mix(c,stone,m);}
 if(wet){c*=vec3(.43,.68,.72)*(1.-.38*sat((water-p.y)/.65));c+=vec3(.025,.07,.08)*pow(.5+.5*sin(p.y*110.+sin(p.x*5.)-t*4.),10.)*exp(-abs(p.x)*.7);c+=vec3(.09,.17,.15)*exp(-abs(p.y-water)*60.);}c*=.75+.25*exp(-dot(p,p)*.5);color=vec4(clamp(c,0.,1.),1.);
}
