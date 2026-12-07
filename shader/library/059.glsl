void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),q=rot(.13)*p*3.+vec2(.06*uTime,0.);q+=.70*vec2(fb(q*.9),fb(q*.9+12.));vec2 cell=floor(q),v=fract(q),best=vec2(0);float a=10.,b=10.;
 for(int y=-2;y<=2;y++)for(int x=-2;x<=2;x++){vec2 g=vec2(x,y),id=cell+g,o=g+vec2(h2(id),h2(id+7.))-v;float d=dot(o,o);if(d<a){b=a;a=d;best=id;}else b=min(b,d);}
 float edge=sqrt(b)-sqrt(a),wet=fb(best*.38),ripple=fb(q*6.);float crust=1.-smoothstep(.022,.11,edge+.045*ripple);float grain=noise2(q*mix(18.,28.,uQuality));vec3 brine=mix(vec3(.04,.26,.30),vec3(.32,.65,.58),smoothstep(.2,.65,wet));vec3 earth=mix(vec3(.52,.32,.21),vec3(.81,.61,.43),wet);vec3 c=mix(brine,earth,smoothstep(.48,.64,wet));c=mix(c,vec3(.91,.88,.77)*(.83+.23*grain),crust);c*=.76+.36*ripple+.07*grain;c+=vec3(.08,.13,.12)*exp(-abs(edge-.18)*18.);float waterline=.5+.5*sin(24.*edge+2.*ripple);c+=vec3(.05,.075,.07)*waterline*(1.-crust)*(1.-smoothstep(.45,.65,wet));color=vec4(clamp(c,0.,1.),1.);
}
