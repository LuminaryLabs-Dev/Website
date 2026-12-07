void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y),t=uTime;float horizon=-.17;vec3 c=mix(vec3(.033,.048,.081),vec3(.13,.16,.19),sat(1.-p.y));
 float depth=max(.012,horizon-p.y),wx=p.x/depth;float street=1.-smoothstep(1.24,1.34,abs(wx));
 float ridge=horizon+.035+.045*noise2(vec2(p.x*8.,2.));
 float trees=horizon+.012+.075*noise2(vec2(floor(p.x*34.),11.));
 if(abs(p.x)>.13&&p.y>horizon&&p.y<trees)c=mix(c,vec3(.036,.056,.071),.82);
 if(p.y>horizon&&p.y<ridge)c=mix(c,vec3(.048,.067,.088),.85);
 if(p.y<horizon){vec3 snow=vec3(.31,.35,.40)*(.7+.3*noise2(vec2(wx*2.,1./depth)));vec3 road=vec3(.065,.077,.09)+vec3(.035)*noise2(vec2(wx*4.,1./depth));c=mix(snow,road,street);c+=vec3(.23,.105,.025)*exp(-16.*(abs(wx)-.84)*(abs(wx)-.84))*exp(-depth*.65)*(.4+.6*noise2(vec2(wx*7.,1./depth*5.)));
 float line=(1.-smoothstep(.02,.045,abs(wx)))*step(.5,fract(.11/depth));c=mix(c,vec3(.40,.39,.30),line*.55*street);}
 for(int k=8;k>=0;k--){float j=float(k),z=1./(1.+j*.52);float x=(mod(j,2.)<.5?1.:-1.)*.94*z;float ground=horizon-.78*z,top=ground+1.12*z;
 vec2 lamp=vec2(x*.78,top);float halo=exp(-length((p-lamp)/max(z,.1))*6.);c+=vec3(.82,.40,.09)*halo*.72;float bx=(p.x-lamp.x)/(max(z,.1)*(.10+.27*sat((top-p.y)/z)));float beam=exp(-bx*bx)*exp(-max(0.,top-p.y)/(z*.42))*step(p.y,top);c+=vec3(.14,.065,.012)*beam;
 float pole=1.-smoothstep(.009*z,.009*z+aa,seg(p,vec2(x,ground),vec2(x,top)));float arm=1.-smoothstep(.009*z,.009*z+aa,seg(p,vec2(x,top),lamp));c=mix(c,vec3(.034,.038,.041),max(pole,arm));float bulb=1.-smoothstep(.018*z,.018*z+aa,length(p-lamp));c=mix(c,vec3(1.,.72,.28),bulb);}
 for(int k=0;k<3;k++){float j=float(k);vec2 q=p*(13.+j*8.)+vec2(t*(.8+j*.35),t*(1.2+j*.4));vec2 i=floor(q),f=fract(q)-vec2(h2(i),h2(i+7.));float flake=(1.-smoothstep(.022,.060,length(f*vec2(.72,1.))))*step(.67,h2(i+19.));c+=vec3(.65,.71,.79)*flake/(1.+j);}
 c*=1.-.26*sat(dot(p,p)*.24);color=vec4(clamp(c,0.,1.),1.);
}
