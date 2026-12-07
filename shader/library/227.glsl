void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel)*.88;float aa=2./min(uResolution.x,uResolution.y),t=uTime*uBpm/60.;
 vec3 c=vec3(.009,.016,.036)+vec3(.012,.019,.039)*exp(-dot(p,p)*.8);
 c+=vec3(.14,.28,.48)*star(p*70.);
 float r=length(p);float center=1.-smoothstep(.06,.06+aa,r);c+=vec3(.15,.28,.7)*exp(-r*r*45.);
 for(int i=0;i<8;i++){float k=float(i);float a=k*2.399963;vec2 dir=vec2(cos(a),sin(a));float d=.34+.075*k;vec2 pos=dir*d;float ph=fract(t/(2.+mod(k,3.))+.137*k);float rr=length(p-pos);vec3 col=mix(vec3(.20,.63,1.),vec3(1.,.43,.18),k/7.);float wire=exp(-seg(p,vec2(0),pos)*180.);c+=col*.19*wire;float wave=exp(-abs(rr-ph*.33)*120.)*pow(1.-ph,2.);c+=col*wave*.85;float tail=exp(-seg(p,pos*(1.-ph),pos*(1.-max(0.,ph-.14)))*110.);c+=col*tail*.28;float packet=exp(-dot(p-pos*(1.-ph),p-pos*(1.-ph))*1700.);c+=col*packet*3.6;c+=col*exp(-rr*85.)*3.6;c+=col*.25*exp(-abs(rr-.055)*170.);}
 c+=vec3(.7,.83,1.)*center*(.5+.5*exp(-5.*fract(t)));
 for(int i=1;i<5;i++){float k=float(i);c+=vec3(.025,.06,.09)*exp(-abs(r-k*.19)*230.);}
 color=vec4(tone(c),1.);
}
