void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),q=rot(.22*sin(uTime*.2))*p;vec2 a=q-vec2(-.48,0),b=q-vec2(.48,0);float ra=max(.008,length(a)),rb=max(.008,length(b));
 float phase=atan(a.y,a.x+.00001)-atan(b.y,b.x+.00001);float s=sin(phase*16.),width=min(.65,max(.025,fwidth(s))),line=(1.-smoothstep(.035,.035+width,abs(s)))*min(1.,.55/width);
 float strength=length(a/(ra*ra)-b/(rb*rb));vec3 c=vec3(.018,.028,.052)+line*mix(vec3(.10,.53,.85),vec3(.96,.39,.10),smoothstep(-.6,.6,q.x))*(.25+.7*sat(strength*.4));
 float pulse=pow(.5+.5*cos(8.*log(ra/rb)-uTime*2.),6.);float grid=1.-smoothstep(.012,.012+fwidth(q.x*4.),min(abs(fract(q.x*4.+.5)-.5),abs(fract(q.y*4.+.5)-.5)));float halo=exp(-abs(s)*4.)*.10/(1.+length(q));c+=line*pulse*.42+grid*vec3(.025,.045,.06)+halo*vec3(.30,.43,.62); c+=vec3(.18,.66,1.)*exp(-ra*21.)+vec3(1.,.35,.12)*exp(-rb*21.);color=vec4(clamp(c,0.,1.),1.);
}
