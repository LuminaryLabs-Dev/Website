// Tyndall Colloid — a tilted scattering beam and slowly advected colloidal density.
float tcSq(float x){return x*x;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec3 c=vec3(.018,.026,.035);float t=uTime*.18;
 vec2 q=rot(-.28)*p;float vessel=1.-smoothstep(.76,.78,length(p*vec2(.9,1.05)));
 float beam=exp(-tcSq(q.y/(.045+.115*sat((q.x+.76)/1.55))));
 float fog=0.;if(vessel>.001){for(int i=0;i<12;i++){if(uQuality<.5&&i>=8)break;float z=(float(i)+.5)/mix(8.,12.,step(.5,uQuality));vec3 pos=vec3(q*3.7,z*4.5)+vec3(t*.25,-t*.16,0);float d=noise3(pos)+.45*noise3(pos*2.3);fog+=smoothstep(.25,1.05,d)/mix(8.,12.,step(.5,uQuality));}}
 c+=vessel*(vec3(.035,.09,.11)*fog+vec3(.18,.54,.72)*beam*fog*2.15);
 c+=vec3(.9,.72,.33)*exp(-dot(q-vec2(-.78,0.),q-vec2(-.78,0.))*150.)*.7;
 c+=vessel*vec3(.11,.28,.30)*star(q*38.+vec2(t*.5,-t*.3))*(.2+.8*beam);
 float rad=length(p*vec2(.9,1.05));float edge=abs(rad-.77);c+=vec3(.12,.28,.32)*exp(-edge*100.);
 c+=vec3(.19,.24,.24)*exp(-tcSq((rad-.80)/.007))*(.35+.65*sat(-p.x+.3));
 c+=vec3(.23,.29,.32)*exp(-tcSq((rad-.753)/.006))*(.12+.88*pow(sat(p.y+.25),3.));
 color=vec4(clamp(c,0.,1.),1.);
}
