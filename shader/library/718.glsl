// Halocline Curtain: layered refractive-index boundary, illustrated with volumetric scattering and extinction.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.23;vec3 c=mix(vec3(.003,.014,.036),vec3(.010,.065,.087),sat(p.y*.5+.5));float tr=1.;
 int n=uQuality>.5?24:16;float ds=2.5/float(n);
 for(int i=0;i<24;i++){if(i>=n)break;float z=(float(i)+.5)*ds;vec3 q=vec3(p*(1.+.15*z),z);float h=-.08+.16*sin(q.x*2.4+z*1.4-t)+.055*sin(q.x*8.-z*3.+t);float v=(q.y-h)/(.052+.018*z);float shear=noise2(vec2(q.x*17.+z*2.,q.y*25.-t+z));float d=exp(-v*v)*(.15+1.45*shear)+.28*exp(-pow((v-1.35)/.35,2.));float a=1.-exp(-d*ds*3.2);float ray=pow(.5+.5*cos(q.x*5.4+q.y*2.-z*1.2+.3*sin(t)),5.);vec3 light=mix(vec3(.035,.15,.32),vec3(.25,1.1,.82),sat(.12+ray));light+=vec3(.22,.35,.16)*exp(-pow((v-1.35)/.35,2.));c+=tr*a*light;tr*=1.-a;}
 float beams=pow(.5+.5*cos(p.x*5.+p.y*2.+.15*sin(t)),12.);c+=vec3(.018,.065,.085)*beams*smoothstep(-.35,.85,p.y);c+=vec3(.025,.11,.10)*star(p*38.+vec2(t*.5,-t*.2));c*=.72+.28*exp(-dot(p,p)*.15);color=vec4(tone(c),1.);
}
