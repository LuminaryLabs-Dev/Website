// Karesansui: analytic raked sand, asymmetric stone groups and moving sunlight.
const float gardenRelief=.49,gardenMoss=.58,gardenShade=.50;
float gardenStone(vec2 p,vec2 c,vec2 r,float a){vec2 v=rot(a)*(p-c)/r;return length(v)+.065*(noise2(v*5.)-.5)-1.;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);vec2 q=p*1.25;
 vec2 c0=vec2(-.51,.12),c1=vec2(.37,-.32),c2=vec2(.55,.28);vec2 r0=vec2(.25,.34),r1=vec2(.22,.14),r2=vec2(.11,.17);
 float d0=gardenStone(q,c0,r0,.45),d1=gardenStone(q,c1,r1,-.35),d2=gardenStone(q,c2,r2,.22);
 float field=q.y+.08*sin(q.x*2.5);float f0=length((q-c0)*vec2(1.,.8))-.27,f1=length((q-c1)*vec2(.88,1.))-.16,f2=length(q-c2)-.14;
 float w0=exp(-max(f0,0.)*3.8),w1=exp(-max(f1,0.)*4.8),w2=exp(-max(f2,0.)*5.5);float sum=w0+w1+w2;
 float phase=mix(field,(w0*f0+w1*f1+w2*f2)/max(sum,.001),sat(sum))*79.;phase+=.14*sin(q.x*8.+q.y*5.);
 vec2 light=normalize(vec2(-.60+.60*sin(uTime*.32),.8));float rake=sin(phase)+.35*cos(phase*2.);float grain=noise2(q*190.);vec3 col=vec3(.78,.72,.60)+gardenRelief*.13*rake+(.085*(grain-.5));
 float shadow=0.;for(int i=0;i<3;i++){vec2 c=i==0?c0:(i==1?c1:c2);vec2 r=i==0?r0:(i==1?r1:r2);float a=i==0?.45:(i==1?-.35:.22);float d=gardenStone(q+light*(.10+.055*sin(uTime*.32)),c,r*1.08,a);shadow=max(shadow,1.-smoothstep(-.08,.36,d));}col*=1.-gardenShade*shadow;
 for(int i=0;i<3;i++){float d=i==0?d0:(i==1?d1:d2);vec2 c=i==0?c0:(i==1?c1:c2);vec2 r=i==0?r0:(i==1?r1:r2);float a=i==0?.45:(i==1?-.35:.22);vec2 v=rot(a)*(q-c)/r;float z=sqrt(max(0.,1.-dot(v,v)));vec3 n=normalize(vec3(v*.8,z+.1));float lit=sat(dot(n,normalize(vec3(rot(a)*light,.85))));float strata=sin(v.y*15.+4.*noise2(v*4.));float detail=noise2(q*24.)*.72+noise2(q*52.)*.28;vec3 rock=mix(vec3(.16,.20,.19),vec3(.48,.46,.40),lit)*(.78+.33*detail)+.04*strata;float moss=smoothstep(.55,.75,noise2(v*8.)+.2*(1.-z));rock=mix(rock,vec3(.29,.34,.17)*(.65+lit*.5),moss*gardenMoss);col=mix(col,rock,1.-smoothstep(-aa/r.x,aa/r.x,d));}
 float edge=smoothstep(.65,1.55,length(p*vec2(.65,1.)));col*=1.-.16*edge;color=vec4(clamp(col,0.,1.),1.);
}
