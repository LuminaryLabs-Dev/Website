// Riveted Duralumin — original rotating mesh material, using the gallery sphere.
void mainImage(out vec4 color,in vec2 pixel){
 vec3 p=normalize(vObject), n=normalize(vNormal), v=normalize(vec3(0,0,3.5)-vPosition);
 float lon=atan(p.z,p.x), lat=asin(clamp(p.y,-1.,1.));
 vec2 uv=vec2(lon/(2.*PI)+.5,lat/PI+.5);
 vec2 g=uv*vec2(10.,5.);g.x+=.5*mod(floor(g.y),2.);vec2 f=fract(g);vec2 k=vec2(mod(floor(g.x),10.),floor(g.y));
 float d=min(min(f.x,1.-f.x),min(f.y,1.-f.y));float seam=1.-smoothstep(.012,.035,d);
 vec2 riv=vec2(fract(f.x*5.)-.5,(f.y-(f.y<.5?.105:.895))*5.);
 float r=length(riv);float bolt=1.-smoothstep(.19,.29,r);
 float brushed=sin(180.*g.x+3.*noise2(vec2(g.y*20.,g.x*10.)));brushed*=1.-smoothstep(.11,.45,fwidth(g.x)*180.);
 vec3 base=mix(vec3(.23,.36,.40),vec3(.81,.76,.66),h2(k));base*=1.-.68*seam;float stripe=smoothstep(.15,.23,abs(p.y))*(1.-smoothstep(.26,.34,abs(p.y)));base=mix(base,base*vec3(.73,.84,.88),stripe*.65);float groove=1.-smoothstep(.03,.08,d);base=mix(base,vec3(.28,.22,.14),groove*.25);base=mix(base,vec3(.89,.66,.33),bolt);
 float rough=mix(.25+.22*h2(k)+.024*brushed,.18,bolt);
 vec3 tangent=normalize(cross(vec3(0,1,0),n)+vec3(.00001));vec3 bi=cross(n,tangent);
 n=normalize(n+.025*brushed*bi+bolt*.95*(riv.x*tangent+riv.y*bi));
 color=vec4(tone(studio(base,.96,rough,n,v)),1.);
}
