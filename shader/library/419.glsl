float ecoRandom(ivec2 q,int frame){uint n=uint(q.x)*747796405u+uint(q.y)*2891336453u+uint(frame)*277803737u; n=(n^(n>>16u))*2246822519u;n=(n^(n>>13u))*3266489917u;n^=n>>16u;return float(n>>8u)/16777216.;}
vec4 ecoRead(ivec2 q){return texelFetch(uState,(q+256)%256,0);}
float riverMask(vec2 q){return smoothstep(4.,8.,abs(q.x-128.-35.*sin(q.y*.025)-9.*sin(q.y*.061)));}
vec4 stepState(vec2 uv){
 ivec2 q=ivec2(uv*uStateResolution);vec2 p=vec2(q);float forest=riverMask(p);float r=ecoRandom(q,uStep);
 if(uStep==0){float trees=step(.34,noise2(p*.063)+.15*h2(p))*forest;float ignite=length(p-vec2(90.,108.))<3.||length(p-vec2(193.,168.))<3.?1.:0.;return vec4(trees,ignite*trees,0.,1.);}
 vec4 a=ecoRead(q);if(forest<.8)return vec4(0,0,0,1);
 float nearFire=max(max(ecoRead(q+ivec2(1,0)).g,ecoRead(q-ivec2(1,0)).g),max(ecoRead(q+ivec2(0,1)).g,ecoRead(q-ivec2(0,1)).g));
 float fuel=a.r,burn=a.g,ash=a.b;
 if(burn>.03){fuel=max(0.,fuel-.13);burn*=.83;ash=1.;}
 else {burn=(fuel>.45 && (nearFire>.30 && r<.16 || r<.0000004))?1.:0.;fuel=min(1.,fuel+.0019);ash=max(0.,ash-.0012);}
 return vec4(fuel,burn,ash,1.);
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec2 uv=fract(p*.27+.5);vec2 q=uv*256.;vec4 a=ecoRead(ivec2(q));float forest=riverMask(floor(q));vec3 water=mix(vec3(.025,.13,.21),vec3(.035,.21,.26),noise2(q*.1));vec3 soil=mix(vec3(.18,.12,.05),vec3(.085,.075,.063),a.b);vec3 tree=mix(vec3(.075,.25,.12),vec3(.29,.57,.23),h2(floor(q)));
 vec3 c=mix(water,mix(soil,tree,smoothstep(.1,.7,a.r)),forest);c=mix(c,vec3(1.,.22,.025),smoothstep(.025,.45,a.g));c+=vec3(.95,.65,.13)*pow(a.g,3.);float halo=max(max(ecoRead(ivec2(q)+ivec2(1,0)).g,ecoRead(ivec2(q)+ivec2(-1,0)).g),max(ecoRead(ivec2(q)+ivec2(0,1)).g,ecoRead(ivec2(q)+ivec2(0,-1)).g));c+=vec3(.30,.08,.008)*halo;float smoke=.12*noise2(q*.09+vec2(uTime*.13,0.))*max(a.b,halo);c=mix(c,vec3(.38,.32,.22),smoke);c*=.83+.17*exp(-dot(p,p)*.3);color=vec4(clamp(c,0.,1.),1.);
}
