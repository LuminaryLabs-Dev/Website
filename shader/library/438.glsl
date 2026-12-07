// Original spherical radome material, using host sphere and studio BRDF.
void mainImage(out vec4 color,in vec2 pixel){
 vec3 p=normalize(vObject),n=normalize(vNormal),v=normalize(vec3(0,0,3.5)-vPosition);
 vec2 uv=vec2(atan(p.z,p.x+1e-7)/6.283185+.5,asin(clamp(p.y,-1.,1.))/PI+.5);
 vec2 grid=uv*vec2(24.,12.);grid.x+=.5*mod(floor(grid.y),2.);
 vec2 cell=fract(grid),id=floor(grid);float d=min(min(cell.x,1.-cell.x),min(cell.y,1.-cell.y));
 float seam=1.-smoothstep(.012,.042,d);float k=h2(id);vec3 base=mix(vec3(.22,.36,.39),vec3(.80,.85,.77),.30+.70*k);
 base=mix(base,vec3(.06,.085,.09),seam);float rough=mix(.32,.71,seam);float inset=smoothstep(.02,.12,d);float grain=noise3(p*170.);base*=.89+.11*inset+.045*(grain-.5);vec3 tangent=normalize(vec3(-p.z,.0001,p.x));float bevel=(smoothstep(.025,.075,d)-smoothstep(.075,.14,d));n=normalize(n+bevel*.11*tangent*sign(cell.x-.5));float stripe=1.-smoothstep(.055,.070,abs(p.y+.22+.055*sin(uv.x*6.283185*3.)));base=mix(base,vec3(.84,.23,.035),stripe*(1.-seam));
 float seal=1.-smoothstep(.018,.028,abs(abs(p.y+.22+.055*sin(uv.x*6.283185*3.))-.085));base=mix(base,vec3(.045,.13,.15),seal*(1.-seam));
 vec2 corner=abs(cell-.5)-vec2(.39,.34);float screw=1.-smoothstep(.033,.065,length(corner));base=mix(base,vec3(.09,.13,.13),screw*(1.-seam));rough=mix(rough,.24,screw);
 color=vec4(tone(studio(base,0.,rough,n,v)),1.);
}
