// Original procedural ironstone mineral study; analytic ellipsoid and layered reflectance.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);vec3 c=vec3(.043,.051,.056)+.09*exp(-dot(p,p)*.85);vec2 sp=p-vec2(.10,-.27);c*=1.-.64*exp(-dot(sp/vec2(.73,.54),sp/vec2(.73,.54))*3.);
 vec2 q=rot(.13)*p/vec2(.87,.70);float d=dot(q,q);if(d<1.){
 float z=sqrt(max(0.,1.-d));vec3 n=normalize(vec3(q.x/.87,q.y/.70,z/.82));vec3 s=vec3(q,z);s.xz=rot(.40*sin(uTime*.23))*s.xz;
 float y=s.y+.16*sin(s.x*3.4+.5*s.z)+.15*fb(s.xy*4.3)+.022*sin(s.x*19.+s.z*8.);
 float f=19.*y+1.1*sin(4.*s.x+2.*s.z);float layer=sin(f+.45*sin(f*.5));float iron=smoothstep(-.25,.38,layer);float thin=1.-smoothstep(.05,.16,abs(sin(f*2.1+.2)));float rust=fb(s.xy*22.+s.z*4.);
 vec3 base=mix(vec3(.055,.075,.086),mix(vec3(.22,.049,.027),vec3(.57,.15,.055),rust),iron);base=mix(base,vec3(.60,.37,.17),thin*.45);float grain=noise3(s*80.);base*=.72+.48*grain;float fiss=1.-smoothstep(.015,.06,abs(sin(7.*s.x+2.*s.y+fb(s.xy*7.)*2.)));base*=1.-.25*fiss;
 vec3 nn=normalize(n+vec3(.055*(grain-.5),.06*cos(f*2.)*thin,0.));vec3 lit=studio(base,.94-.83*iron,.32+.31*iron,nn,vec3(0,0,1));lit+=base*.12+vec3(.13,.12,.10)*pow(1.-z,4.);c=mix(c,tone(lit),1.-smoothstep(1.-aa*3.,1.,d));}
 color=vec4(c,1.);
}
