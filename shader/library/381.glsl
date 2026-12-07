// Alpine powder descent; stylized, continuous repeating event.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);p.x/=max(1.,uResolution.x/uResolution.y*.75);float t=uTime*.10;vec3 c=mix(vec3(.86,.86,.83),vec3(.22,.42,.60),smoothstep(-.15,1.,p.y));
 for(int i=0;i<3;i++){float k=float(i);float h=.16-k*.20+.19*sin(p.x*(3.8+k*.6)+k)+.17*fb(vec2(p.x*7.+k*19.,k));vec3 rock=mix(vec3(.50,.63,.73),vec3(.14,.25,.34),k*.43);c=mix(c,rock,1.-smoothstep(h,h+.008,p.y));}
 float ridge=.76-.68*abs(p.x+.55)+.075*sin(p.x*11.);float slope=ridge-.16;float mountain=1.-smoothstep(ridge,ridge+.008,p.y);float strata=fb(vec2(p.x*5.+p.y*2.,p.y*12.));float shade=.62+.22*sin(p.x*13.+p.y*6.);vec3 sc=mix(vec3(.24,.37,.49),vec3(.90,.94,.96),smoothstep(.45,.70,strata)*shade*.65);c=mix(c,sc,mountain);
 float cycle=fract(t),front=mix(-.72,.85,cycle);vec2 d=p-vec2(front,.76-.68*abs(front+.55)-.21);d=rot(.58)*d;float shape=exp(-dot(d*vec2(2.2,4.4),d*vec2(2.2,4.4)));float powder=fb(p*13.-vec2(t*3.,t));float plume=smoothstep(.09,.53,shape*(.60+.65*powder));vec2 trail=d+vec2(.30,.0);plume=max(plume,.55*exp(-dot(trail*vec2(2.5,7.),trail*vec2(2.5,7.)))*(.5+.5*powder));plume*=smoothstep(0.,.12,cycle)*(1.-smoothstep(.78,1.,cycle));c=mix(c,vec3(.97,.98,1.),plume*.97);color=vec4(clamp(c,0.,1.),1.);
}
