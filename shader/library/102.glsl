// Kinetic Zoetrope — mechanical rotating disk with sequential silhouettes.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float r=length(p);float a=r<.000001?0.:atan(p.y,p.x);float t=uTime*.40;
 vec3 c=mix(vec3(.025,.035,.04),vec3(.10,.12,.13),exp(-dot(p,p)*1.5)); float disc=1.-smoothstep(.88,.89,r);c=mix(c,vec3(.15,.22,.22),disc);
 float spokes=pow(abs(cos((a-t)*12.)),14.); c+=vec3(.055,.04,.025)*disc*noise2(p*180.);c+=vec3(.32,.23,.10)*spokes*disc*smoothstep(.16,.28,r);
 float ang=floor((a-t)/(.523599)+.5)*.523599+t; vec2 q=rot(-ang)*p-vec2(.64,0.); q=q.yx;float phase=ang-t; float slot=pow(abs(cos((a-t)*6.)),30.); c=mix(c,vec3(.035,.046,.047),slot*(smoothstep(.34,.39,r)-smoothstep(.83,.87,r))*.65);
 float body=1.-smoothstep(.018,.025,seg(q,vec2(0.,-.045),vec2(.025,.055)));
 body=max(body,1.-smoothstep(.026,.033,length(q-vec2(.031,.09))));
 for(int i=0;i<4;i++){float j=float(i);float a2=phase*2.+(j==1.||j==3.?PI:0.);vec2 b=j<2.?vec2(0.,-.045):vec2(.025,.04);float dir=j<2.?-1.:1.;vec2 k=b+vec2(.065*sin(a2),dir*.052);vec2 e=k+vec2(.055*sin(a2+1.),dir*.045);body=max(body,1.-smoothstep(.008,.014,min(seg(q,b,k),seg(q,k,e))));}
 c=mix(c,vec3(.98,.83,.50),body*disc); c+=vec3(.08,.045,.018)*exp(-abs(r-.82)*140.);c+=vec3(.65,.43,.18)*exp(-abs(r-.86)*140.);c+=vec3(.45,.31,.15)*exp(-abs(r-.31)*90.); c+=vec3(.22,.13,.06)*exp(-abs(r-.13)*110.); c+=vec3(.28,.19,.08)*exp(-abs(r-.89)*160.); float gleam=pow(.5+.5*cos(a+.75),12.);c+=vec3(.18,.13,.06)*gleam*exp(-abs(r-.86)*90.);color=vec4(clamp(c,0.,1.),1.);
}
