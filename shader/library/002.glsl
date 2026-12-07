// Silk Aurora: six coherent emission curtains, pleated by an advected phase field.
// Analytic 2.5D emission approximation; no external textures or state.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.19;
 float x=p.x/max(1.,uResolution.x/uResolution.y*.85);
 float skyFade=exp(-abs(p.y+.45)*1.7);
 vec3 c=vec3(.0009,.002,.008)+vec3(.003,.006,.016)*skyFade;
 c+=vec3(.65,.78,1.)*star(p*48.)*.19;
 float warp=fb(vec2(x*3.2-t*.16,t*.19));
 float trans=1.;
 for(int i=0;i<6;i++){
  float f=float(i),z=f/5.;
  float a=x*2.5+t*.72+f*.24;
  float y=-.49+f*.138+.25*sin(a)+.12*sin(x*5.4+t*.83+f*.43)+.055*sin(x*10.+t*.46-f*.71);
  float d=p.y-y;
  float drift=x-t*.047;
  float phase=drift*51.+10.*sin(drift*3.1+f*.66+t*.23)+3.*sin(drift*11.+f*.9-t*.18)+f*7.+d*(2.1+2.*sin(x*2.+f));
  float aa=max(fwidth(phase),.001);
  float peak=.5+.5*cos(phase);float fil=peak*peak;fil*=fil;
  fil=mix(fil,.273,smoothstep(.7,2.4,aa));
  float fine=0.;
  if(uQuality>.25){float k=.5+.5*cos(phase*2.13+2.*sin(drift*19.+f));fine=k*k*k;fine*=fine;fine=mix(fine,.225,smoothstep(.5,1.7,aa*2.13));}
  float fold=.24+.76*pow(.5+.5*sin(x*7.+f*.95+t*.6+warp*4.),2.);
  float dz=(z-.36)*2.8;
  float energy=(.30+.70*exp(-dz*dz))*(.60+.40*cos(x*.95-.5));
  energy*=.88+.12*sin(t*.58+x*3.2+f*.42);
  float edge=smoothstep(-.030,.016,d);
  float height=max(d,0.);
  float haze=edge*exp(-height*(3.2+z));
  float rim=exp(-abs(d)*(56.+13.*fold));
  vec3 green=mix(vec3(.012,.45,.13),vec3(.045,1.32,.68),1.-z*.58);
  vec3 violet=mix(vec3(.14,.025,.43),vec3(.42,.05,.85),z);
  vec3 hue=mix(green,violet,smoothstep(.025,.61,d+z*.10));
  float density=haze*(.13+.69*fil+.15*fine)*fold;
  // Bounded optical depth gives overlapping veils a gentle attenuation cue.
  float opacity=1.-exp(-density*energy*.36);
  vec3 hem=mix(green,vec3(.22,1.1,.78),.25*fil);
  vec3 emission=hue*density*1.16+hem*rim*(.06+.27*fold);
  c+=trans*emission*energy;
  trans*=1.-opacity;
 }
 color=vec4(tone(c),1.);
}
