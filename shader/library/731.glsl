// Taut Membrane Quartet: rectangular standing-wave modes driven by a musical clock.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aspect=uResolution.x/uResolution.y;bool row=aspect>=1.65;
 vec3 col=mix(vec3(.016,.025,.033),vec3(.075,.099,.11),exp(-dot(p,p)*.55));float pulse=uTime*uBpm/60.;
 for(int i=0;i<4;i++){
  float j=float(i);vec2 center=row?vec2((j-1.5)*.79,0.):vec2(mod(j,2.)-.5,floor(j/2.)-.5)*.94;
  float size=row?.365:.415;vec2 a=(p-center)/size;float box=max(abs(a.x),abs(a.y));float aa=2./(min(uResolution.x,uResolution.y)*size);
  float shadow=1.-smoothstep(1.,1.15,max(abs(a.x-.06),abs(a.y+.08)));col*=1.-shadow*.65;
  float frame=1.-smoothstep(1.04,1.04+aa,box);float bevel=clamp((1.04-box)*12.,0.,1.);
  vec3 rim=mix(vec3(.16,.10,.052),vec3(.72,.50,.25),bevel)*(.8+.2*a.y);col=mix(col,rim,frame);
  vec2 uv=a/.84*.5+.5;float m=1.+mod(j,2.),n=1.+floor(j/2.);
  float w=sin(PI*m*uv.x)*sin(PI*n*uv.y)*cos(2.*PI*pulse/(2.+j));
  w+=.20*sin(PI*(m+1.)*uv.x)*sin(PI*(n+1.)*uv.y)*sin(PI*pulse/(1.+j));
  vec3 skin=mix(vec3(.025,.22,.39),vec3(.95,.39,.13),smoothstep(-.65,.65,w));
  skin*=.88+.12*sin(w*12.);
  float node=1.-smoothstep(.02,.065,abs(w));skin=mix(skin,vec3(.78,.90,.92),node*.78);
  skin*=.90+.10*noise2(a*vec2(80.,105.));
  float inner=1.-smoothstep(.84,.84+aa,box);col=mix(col,skin,inner);
  float border=1.-smoothstep(.015,.015+aa,abs(box-.90));col=mix(col,vec3(.88,.67,.35),border*.7);
  float pin=1.-smoothstep(.034,.052,length(a-vec2(0.,-1.0)));col=mix(col,mix(vec3(.24,.15,.08),vec3(1.,.76,.23),exp(-4.*fract(pulse/(1.+j)))),pin);
  for(int b=0;b<4;b++){vec2 corner=vec2(b%2==0?-.95:.95,b/2==0?-.95:.95);col=mix(col,vec3(.92,.75,.46),1.-smoothstep(.025,.035,length(a-corner)));}
 }
 color=vec4(col,1.);
}
