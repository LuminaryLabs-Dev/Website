// Original: de Rham two-map curve; dual-branch inverse similarity distance estimate.
vec2 zdiv(vec2 z,vec2 a){return vec2(dot(z,a),z.y*a.x-z.x*a.y)/dot(a,a);}
float zd(vec2 z,vec2 a){float scale=1.;vec2 b=vec2(1.,0.)-a;for(int i=0;i<11;i++){float d0=seg(z,vec2(0),a),d1=seg(z,a,vec2(1,0));if(d0<d1){z=zdiv(z,a);scale*=length(a);}else{z=zdiv(z-a,b);scale*=length(b);}}return scale*seg(z,vec2(0),vec2(1,0));}
float zdist(vec2 z,vec2 a){vec2 b=vec2(1.,0.)-a;return min(length(a)*zd(zdiv(z,a),a),length(b)*zd(zdiv(z-a,b),a));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float wide=smoothstep(1.,1.7,uResolution.x/uResolution.y);float s=mix(.59,.44,wide);vec2 z=p*s+vec2(.5,.25);vec2 a=vec2(.50,.27+.026*sin(uTime*.45));float d=zdist(z,a);float aa=s*2./min(uResolution.x,uResolution.y);
 vec3 c=vec3(.009,.014,.024)+vec3(.037,.028,.045)*exp(-dot(p,p)*1.2);vec3 ink=mix(vec3(.08,.56,.72),vec3(1.45,.57,.14),.5+.5*sin(z.x*6.283+uTime*.35));
 float line=1.-smoothstep(aa*.55,aa*1.65,d);c+=exp(-d*56.)*ink*.20+line*ink*1.5;
 vec2 z2=(z-vec2(.5,-.05))*1.46+vec2(.5,.10);float echo=zdist(z2,vec2(.5,.17));c+=vec3(.035,.11,.14)*exp(-echo*180.)*(1.-smoothstep(.12,.19,z.y));
 float base=seg(z,vec2(0),vec2(1,0));c+=vec3(.14,.10,.065)*exp(-base*400.);float ticks=(1.-smoothstep(.006,.014,abs(fract(z.x*16.)-.5)))*(1.-smoothstep(.012,.024,abs(z.y+.045)))*step(0.,z.x)*step(z.x,1.);c+=ticks*vec3(.19,.13,.07);
 color=vec4(tone(c),1.);
}
