// Original geometric approximation of eclipse crescents projected by small canopy gaps.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),q=rot(-.23)*p*3.1;vec2 cell=floor(q);float phase=.49+.24*sin(uTime*.18);float light=0.,warm=0.;
 for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){
  vec2 k=cell+vec2(i,j),o=k+vec2(.10+.80*h2(k+9.),.10+.80*h2(k+23.));vec2 v=q-o-vec2(.045*sin(uTime*.44+k.y),.05*cos(uTime*.38+k.x));
  float r=.13+.19*h2(k+43.);v=rot(.06*sin(uTime*.5+k.x*.8)+.12*(h2(k)-.5))*v;
  float d=max(length(v)-r,-(length(v-vec2(phase*r,.12*r))-r*.98));
  float aperture=(1.-smoothstep(-.022,.038,d))*smoothstep(.22,.52,noise2(k*.52+4.));light+=aperture;warm+=aperture*h2(k+77.);
 }
 vec2 stone=rot(.16)*p*2.;stone.x+=.5*mod(floor(stone.y),2.);vec2 s=fract(stone);float seam=smoothstep(.015,.045,min(min(s.x,1.-s.x),min(s.y,1.-s.y)));
 float grain=fb(p*14.);vec3 c=mix(vec3(.045,.061,.039),vec3(.22,.25,.15),grain);c*=mix(.62,1.,seam);c*=.83+.24*noise2(p*47.);float leaf=fb(rot(.55)*p*3.2+vec2(.14*sin(uTime*.3),.12*cos(uTime*.23)));c*=.68+.52*smoothstep(.22,.65,leaf);c+=mix(vec3(.82,.52,.19),vec3(.99,.77,.40),warm/max(light,.001))*min(light,1.)*(.84+.16*seam);c*=1.-.22*sat(dot(p,p)*.3);
 color=vec4(clamp(c,0.,1.),1.);
}
