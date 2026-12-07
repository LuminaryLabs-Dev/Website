// Spherical Voronoi tessellation with a raised metallic seam and vitreous cells.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel)/.85;float rr=dot(p,p);vec3 col=vec3(.021,.034,.052)*exp(-.45*rr)+vec3(.015,.02,.023)*exp(-pow((p.y+.96)*9.,2.)-p.x*p.x*1.6);
 if(rr<1.){vec3 n=vec3(p,sqrt(max(0.,1.-rr)));vec3 q=n;q.xz=rot(uTime*.17)*q.xz;q.yz=rot(.35)*q.yz;
 float first=-2.,second=-2.,id=0.;for(int i=0;i<55;i++){float z=1.-2.*(float(i)+.5)/55.;float a=float(i)*2.399963;vec3 s=vec3(sqrt(1.-z*z)*cos(a),z,sqrt(1.-z*z)*sin(a));float v=dot(q,s);if(v>first){second=first;first=v;id=float(i);}else second=max(second,v);}
 float gap=first-second;float edge=smoothstep(.004,.012+fwidth(gap),gap);vec3 ink=mix(vec3(.025,.30,.38),vec3(.8,.14,.035),smoothstep(.3,.8,h2(vec2(id,5.))));float grain=noise3(q*62.);ink*=.94+.12*grain;vec3 l=normalize(vec3(-.5,.7,1.));float shade=.17+.83*max(0.,dot(n,l));float spec=pow(max(0.,dot(n,normalize(l+vec3(0,0,1)))),45.);float rim=pow(1.-n.z,3.);col=mix(vec3(.82,.52,.13)*(1.+.4*exp(-abs(gap-.006)*200.)),ink,edge)*shade+spec*vec3(.72,.86,1.)*(.35+.25*edge)+rim*vec3(.12,.22,.28);
 float coverage=1.-smoothstep(.992,1.,rr);col=mix(vec3(.018,.028,.04)*exp(-.45*rr),col,coverage);
 }color=vec4(pow(clamp(col,0.,1.),vec3(.78)),1.);
}
