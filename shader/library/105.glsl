// Quasicrystal Pavilion — five-fold nonperiodic interference mosaic.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.18;vec2 q=rot(.07*sin(t))*p*11.;float field=0.,edges=0.,bevel=0.;
 for(int i=0;i<5;i++){float a=float(i)*PI*.4;vec2 d=vec2(cos(a),sin(a));float wave=dot(q,d)+.5*sin(t+float(i)*1.2);field+=cos(wave);edges=max(edges,exp(-abs(sin(wave*.5))*22.));bevel=max(bevel,exp(-abs(sin(wave*.5+.045))*28.));}
 float facet=floor((field+5.)*1.5)/15.;vec3 c=mix(vec3(.035,.13,.22),vec3(.78,.45,.14),facet);c+=vec3(.24,.50,.66)*pow(sat(field*.2+.5),3.); float shine=pow(.5+.5*cos(field*1.7+q.x*.2-t),8.); c+=vec3(.23,.16,.07)*shine;c*=.87+.13*noise2(p*150.);c=mix(c,vec3(.025,.045,.07),edges*.85);c+=vec3(.36,.25,.12)*bevel*(1.-edges);c*=.80+.20*exp(-dot(p,p)*.18);color=vec4(clamp(c,0.,1.),1.);
}
