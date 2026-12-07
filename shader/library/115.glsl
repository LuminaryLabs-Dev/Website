vec2 ngMul(vec2 a,vec2 b){return vec2(a.x*b.x-a.y*b.y,a.x*b.y+a.y*b.x);}
vec2 ngDiv(vec2 a,vec2 b){return ngMul(a,vec2(b.x,-b.y))/max(dot(b,b),.00001);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),z=rot(.12*sin(uTime*.15))*p*1.2;float t=uTime*.19;
 vec2 target=vec2(cos(t),sin(t));float k=0.,e=1.;
 for(int i=0;i<36;i++){
  if(i>=28 && uQuality<.5)break;
  vec2 z2=ngMul(z,z),z4=ngMul(z2,z2),f=ngMul(z4,z)-target;e=dot(f,f);
  if(e<.000001)break;z-=ngDiv(f,5.*z4);k+=1.;if(dot(z,z)>1e5)break;
 }
 float a=atan(z.y,z.x+.00001)-t/5.;float id=mod(floor(a/(2.*PI/5.)+.5),5.);
 vec3 c=.49+.37*cos(id*2.*PI/5.+vec3(.1,2.2,4.4));
 c=mix(c,vec3(.12,.17,.20),.12);
 float smoothK=k+clamp(log(max(e,1e-12)/.000001)*.085,-1.,1.);
 float vein=exp(-abs(fract(smoothK*.29)-.5)*12.);c*=.29+.71*exp(-smoothK*.075);c+=vein*vec3(.21,.16,.08);
 float fine=exp(-abs(fract(smoothK*.51)-.5)*18.);c+=fine*vec3(.045,.036,.023);
 c=mix(c,vec3(.04,.055,.10),smoothstep(21.,mix(28.,36.,uQuality),k)*.85);c*=1.-.15*min(1.,dot(p,p)*.35);
 color=vec4(clamp(c,0.,1.),1.);
}
