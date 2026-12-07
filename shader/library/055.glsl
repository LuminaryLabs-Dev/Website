void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),q=rot(.09+.09*sin(uTime*.16))*p;float plate=max(abs(q.x),abs(q.y));
 float a=sin(3.*PI*q.x)*sin(5.*PI*q.y)-sin(5.*PI*q.x)*sin(3.*PI*q.y);
 float b=sin(2.*PI*q.x)*sin(7.*PI*q.y)-sin(7.*PI*q.x)*sin(2.*PI*q.y);
 float n=mix(a,b,.5+.5*sin(uTime*.24)),line=exp(-abs(n)*7.);
 vec2 grains=q*mix(100.,135.,uQuality);float grain=h2(floor(grains));vec2 f=fract(grains)-.5;
 float bead=1.-smoothstep(.24,.48,length(f));float sand=smoothstep(grain-.12,grain+.12,line*.96)*bead;
 vec3 c=vec3(.062,.085,.095)+vec3(.04,.045,.05)*noise2(q*6.);
 c+=vec3(.27,.17,.064)*line*.38;c=mix(c,vec3(.98,.76,.39)*(.62+.38*grain),sand);
 c=mix(vec3(.015,.027,.035)+.04*exp(-dot(p,p)),c,1.-smoothstep(.85,.85+fwidth(plate),plate));
 c+=vec3(.50,.40,.25)*exp(-abs(plate-.85)*110.)*.55;
 color=vec4(clamp(c,0.,1.),1.);
}
