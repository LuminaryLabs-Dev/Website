// Original procedural relief: alternating linked metal rings.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),q=rot(.22)*p*3.3; q.y+=.22*sin(q.x*.8+uTime*.38);q.x+=.07*cos(q.y*.6-uTime*.2);vec2 cell=floor(q);vec3 c=vec3(.025,.037,.045);float top=-100.;
 for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){
 vec2 id=cell+vec2(i,j),d=q-id-vec2(.5+.23*mod(id.y,2.),.5);float a=.52*(2.*mod(id.x+id.y,2.)-1.);d=rot(a)*d;d.y*=1.25;float r=length(d);float k=(r-.70)/.15;
 if(abs(k)<1.){float z=sqrt(max(0.,1.-k*k));float depth=z*.25+.23*sin(atan(d.y,d.x)*2.+a*3.);if(depth>top){top=depth;vec2 nxy=rot(-a)*normalize(d+vec2(1e-5))*k;vec3 n=normalize(vec3(nxy,z));vec3 l=normalize(vec3(cos(uTime*.25),.7,1.));vec3 base=mix(vec3(.37,.46,.49),vec3(.68,.43,.23),step(.92,h2(id)));float wear=.85+.15*noise2(q*35.);base*=wear;c=.08*base+brdf(base,1.,.34,n,vec3(0,0,1),l,vec3(4.))+studio(base,1.,.3,n,vec3(0,0,1))*.45;}}
 }color=vec4(tone(c*(1.-.32*sat(length(p)*.45))),1.);
}
