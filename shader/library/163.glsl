void mainImage(out vec4 color,in vec2 pixel){
 float t=uTime;vec2 p=uvp(pixel);float aspect=uResolution.x/uResolution.y;float portrait=1.-smoothstep(.72,1.12,aspect);p*=vec2(mix(1.10,1.32,portrait),mix(1.14,.84,portrait));
 float breath=.97+.03*sin(t*.58);float radial=exp(-dot(p,p)*1.18);vec3 bg=mix(vec3(.006,.010,.020),vec3(.020,.037,.054),radial)*breath+vec3(.018,.055,.066)*exp(-dot(p,p)*8.);
 vec3 glow=vec3(0.),frontColor=vec3(0.);float frontDepth=1e4,frontAlpha=0.;float aa=2./min(uResolution.x,uResolution.y);
 const vec3 teal=vec3(.18,.78,.78),copper=vec3(1.0,.39,.17),ivory=vec3(.78,.82,.72);
 mat2 tilt=rot(.42),spin=rot(.105*t+.025*sin(.30*t));vec2 flow=vec2(cos(.82*t),sin(.82*t));
 for(int k=0;k<10;k++){
  if(uQuality<.25&&k>=6)break;if(uQuality<.5&&k>=8)break;
  float f=float(k),zBase=.55-1.10*(f+.5)/10.;float ta=sqrt((1.-zBase)/(1.+zBase)),b=mod(f*2.39996323,2.*PI);
  float cb=cos(b),sb=sin(b),radius=.31*sqrt(2./(1.+zBase));vec3 o=vec3(.31*ta*sb,.31*ta*cb,0.),n=normalize(vec3(-ta*cb,ta*sb,1.));
  o.yz=tilt*o.yz;n.yz=tilt*n.yz;o.xy=spin*o.xy;n.xy=spin*n.xy;
  float nz=(n.z<0.?-1.:1.)*max(abs(n.z),.12);vec2 q=p-o.xy;float h=-dot(n.xy,q)/nz;vec3 v3=vec3(q,h);float l=length(v3);
  vec2 g=q-h*n.xy/nz;float gl=length(g);float d=abs(l-radius)/max(gl/max(l,.001),.3);vec2 sn=g/max(gl,.0001);
  float width=.0125,core=1.-smoothstep(width-aa,width+aa,d),depth=o.z+h;
  float hue=.5+.5*cos(b*1.1+f*.2);vec3 base=mix(teal,copper,smoothstep(.18,.82,hue));if(hue>.78)base=mix(base,ivory,.24);
  float key=max(dot(sn,vec2(-.45,.72)),0.);float spec=max(dot(sn,vec2(.25,.97)),0.);spec*=spec;spec*=spec;spec*=spec;
  float depthFade=1./(1.+abs(depth)*.12);float halo=max(0.,1.-d*9.);halo*=halo;float tight=max(0.,1.-d*28.);tight*=tight;
  float invNxy=inversesqrt(max(dot(n.xy,n.xy),.0001));vec3 axisU=vec3(-n.y,n.x,0.)*invNxy,axisV=cross(n,axisU);
  float phaseDot=(dot(v3,axisU)*flow.x+dot(v3,axisV)*flow.y)/radius;float pulse=max(phaseDot,0.);pulse*=pulse;pulse*=pulse;pulse*=pulse;pulse*=pulse;
  pulse*=1.-smoothstep(width,.045,d);
  float fiberTint=.5+.5*dot(v3,axisU)/radius;base=mix(base,ivory,.10*fiberTint);
  glow+=base*(halo*.020+tight*.024)*depthFade+vec3(1.,.76,.48)*pulse*.018;
  if(core>.001&&depth<frontDepth){frontDepth=depth;frontColor=base*(.58+.52*key)*depthFade+vec3(1.,.87,.72)*(spec*.22+pulse*.62);frontAlpha=core;}
 }
 vec3 c=bg+glow*.82+vec3(.012,.032,.045)*exp(-dot(p,p)*12.);if(frontAlpha>0.)c=mix(c,frontColor,frontAlpha);
 color=vec4(c,1.);
}
