// Rutherford Scattering: repulsive inverse-square conics with parallel incoming asymptotes.
#define PASS 3
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel)*1.5;float t=uTime*.55;float a=.13+.035*sin(t*.28);float r=length(p);float aa=3./min(uResolution.x,uResolution.y);vec3 c=vec3(.023,.012,.008);float grid=min(abs(fract(p.x*4.+.5)-.5),abs(fract(p.y*4.+.5)-.5));c+=(PASS==1?1.:.45)*vec3(.025,.022,.015)*(1.-smoothstep(.01,.035,grid));
 for(int i=0;i<20;i++){if((PASS==1||uQuality<.5)&&i>=14)break;float b=(float(i/2)+1.)*.078*(mod(float(i),2.)<.5?-1.:1.);float f=r+p.x-b/a*p.y+b*b/a;vec2 grad=p/max(r,.0001)+vec2(1.,-b/a);float d=abs(f)/max(length(grad),.01);float w=PASS==1?.009:.004;vec3 ink=mix(vec3(.95,.22,.075),vec3(.26,.76,1.),sat(abs(b)*1.15));float mask=1.-smoothstep(w,w+aa,d);c+=ink*.62*mask+ink*.07*exp(-d*38.);if(PASS>=2){float u=atan(p.y,p.x);float pulse=pow(.5+.5*cos(12.*r-7.*t+u*2.+float(i)*.44),24.);c+=ink*1.6*mask*pulse;}}
 c+=vec3(1.5,.34,.04)*exp(-r*13.);float rr=abs(r-.045);c+=vec3(1.2,.65,.12)*exp(-rr*200.);if(PASS>=3){float rings=exp(-abs(fract(r*4.)-.5)*80.);c+=vec3(.028,.021,.014)*rings*exp(-r*.8);float beam=exp(-(p.y*1.2)*(p.y*1.2))*smoothstep(0.,1.8,-p.x);c+=vec3(.025,.022,.013)*beam;}
 c*=.72+.28*exp(-r*r*.18);color=vec4(tone(c),1.);
}
