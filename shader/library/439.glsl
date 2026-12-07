// Original HPP lattice gas: four directional occupancy channels, streaming and local collisions.
vec4 gasAt(ivec2 p){ivec2 n=ivec2(uStateResolution);return texelFetch(uState,(p+n)%n,0);}
uint gasHash(uvec2 p){uint x=p.x*1664525u+p.y*1013904223u+2246822519u;x=(x^(x>>16u))*2246822519u;x=(x^(x>>13u))*3266489917u;return x^(x>>16u);}
float gasRand(ivec2 p){return float(gasHash(uvec2(p))>>8u)/16777216.;}
vec4 stepState(vec2 uv){ivec2 p=ivec2(uv*uStateResolution);if(uStep==0){vec2 q=uv-.5;float a=exp(-dot(q+vec2(.22,0),q+vec2(.22,0))*110.);float b=exp(-dot(q-vec2(.22,0),q-vec2(.22,0))*110.);return vec4(float(gasRand(p)<a*.95),float(gasRand(p+ivec2(37,19))<b*.95),0.,0.);}
 vec4 s=vec4(gasAt(p-ivec2(1,0)).r,gasAt(p+ivec2(1,0)).g,gasAt(p-ivec2(0,1)).b,gasAt(p+ivec2(0,1)).a);
 if(s.r+s.g==2.&&s.b+s.a==0.)s=vec4(0,0,1,1);else if(s.b+s.a==2.&&s.r+s.g==0.)s=vec4(1,1,0,0);return s;
}
// Display a bounded local density estimate; simulation remains on the unmodified lattice.
void mainImage(out vec4 color,in vec2 pixel){vec2 p=uvp(pixel),uv=p*.57+.5;vec3 c=vec3(.006,.013,.021);float edge=max(abs(uv.x-.5),abs(uv.y-.5));if(edge<.5){vec4 s=vec4(0);float total=0.;for(int y=-2;y<=2;y++)for(int x=-2;x<=2;x++){if(uQuality<.5&&(abs(x)==2||abs(y)==2))continue;float w=1./(1.+float(x*x+y*y));s+=texture(uState,uv+vec2(x,y)/uStateResolution)*w;total+=w;}s/=total;vec3 density=s.r*vec3(2.4,.37,.025)+s.g*vec3(.025,.62,2.5)+(s.b+s.a)*vec3(.38,2.0,.31);c+=density; c+=vec3(.08,.035,.015)*pow(max(0.,s.r+s.g+s.b+s.a),2.);float grid=min(abs(fract(uv.x*16.)-.5),abs(fract(uv.y*16.)-.5));c+=vec3(.008,.018,.022)*(1.-smoothstep(0.,.012,grid));}c+=vec3(.17,.22,.24)*exp(-abs(edge-.5)*250.);color=vec4(tone(c),1.);}
