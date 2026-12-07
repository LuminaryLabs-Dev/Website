// Original stylized macro view of a carnivorous sundew leaf and mucilage droplets.
float maskD(float d,float aa){return 1.-smoothstep(0.,aa,d);}
void mainImage(out vec4 color,in vec2 pixel){
 float zoom=mix(1.,.82,smoothstep(1.,1.7,uResolution.x/uResolution.y));vec2 p=uvp(pixel)*zoom;float aa=2.*zoom/min(uResolution.x,uResolution.y),t=uTime*.35;
 vec3 c=mix(vec3(.012,.04,.035),vec3(.16,.26,.085),exp(-dot(p,p)*.65));
 for(int i=0;i<9;i++){float k=float(i);vec2 b=vec2(2.*h2(vec2(k,4.))-1.,2.*h2(vec2(k,9.))-1.);b*=1.5;float d=length(p-b);c+=vec3(.095,.14,.032)*exp(-d*d*21.)+vec3(.028,.043,.014)*exp(-pow(abs(d-.14)*38.,2.));}
 vec2 q=rot(-.38)*p; q.y+=.045*sin(t);float leaf=length((q-vec2(0.,-.14))*vec2(.94,2.25))-.72;
 float lm=maskD(leaf,aa);float rib=exp(-abs(q.y+.14+.035*sin(5.*q.x))*100.);float veins=exp(-abs(sin((q.x-.52*abs(q.y+.14))*39.))*10.);
 float gr=fb(q*17.);vec3 lc=mix(vec3(.07,.17,.025),vec3(.48,.54,.065),gr);lc+=vec3(.20,.20,.04)*rib+.08*veins;lc*=.58+.42*smoothstep(0.,.12,-leaf);lc+=vec3(.22,.21,.04)*exp(-pow(abs(leaf+.025)*55.,2.));lc*=.90+.10*noise2(q*130.);c=mix(c,lc,lm);
 c=mix(c,vec3(.14,.22,.03),maskD(seg(q,vec2(-.58,-.18),vec2(-1.12,-.56))-.028,aa)*(1.-lm));
 if(abs(q.x)<1.03&&q.y>-.64&&q.y<.84){for(int i=0;i<32;i++){float k=float(i),a=6.2831853*k/24.;bool interior=i>=24;vec2 b=interior?vec2((k-27.5)*.125,-.14+.065*sin(k*1.7)):vec2(.64*cos(a),-.14+.27*sin(a));if(abs(q.x-b.x)>.36)continue;vec2 e=b+(interior?vec2(.042*sin(k*2.1),.11+.05*sin(k*1.8)):vec2(.23*cos(a),.32+.19*sin(a))*(.8+.2*sin(k*3.)));e.x+=.025*sin(t+k);vec2 m=mix(b,e,.56)+vec2(.04*cos(a),.045);float d=min(seg(q,b,m),seg(q,m,e));float along=sat(dot(q-b,e-b)/max(.001,dot(e-b,e-b)));float width=mix(.013,.0035,along)*(interior?.75:1.);vec3 stalk=mix(vec3(.29,.025,.025),vec3(.93,.16,.08),along);stalk+=vec3(.22,.08,.03)*exp(-d*d*11000.);c=mix(c,stalk,maskD(d-width,aa));float r=(.035+.016*h2(vec2(k,2.)))*(interior?.68:1.);vec2 v=(q-e)/r;float rr=length(v);float drop=maskD((rr-1.)*r,aa);float z=sqrt(max(0.,1.-rr*rr));vec3 n=vec3(v,z);vec3 glass=mix(vec3(.06,.12,.055),vec3(.38,.53,.18),z);glass+=vec3(.50,.72,.50)*pow(sat(1.-z),3.);glass+=vec3(1.,.95,.78)*pow(sat(dot(n,normalize(vec3(-.4,.5,.7)))),24.);glass+=vec3(.22,.45,.28)*exp(-dot(v-vec2(.25,-.45),v-vec2(.25,-.45))*24.);c=mix(c,glass,drop*.96);c+=vec3(.10,.15,.075)*exp(-pow(abs(rr-1.)*9.,2.))*(1.-drop)*.30;}}
 c*=.76+.24*exp(-dot(p,p)*.35);color=vec4(clamp(c,0.,1.),1.);
}
