// Foucault Mirror Test — geometric knife-edge occultation of a zonal wavefront slope.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float r=length(p),aa=2./min(uResolution.x,uResolution.y);float disk=1.-smoothstep(.83-aa,.83+aa,r);
 vec2 q=p/.83;float r2=dot(q,q);float edge=.070*sin(uTime*.38);float slope=q.x*(.95*(r2-.5)+.15*cos(20.*r2));float softness=.018+.8*fwidth(slope);float lit=smoothstep(-softness,softness,slope-edge);
 vec3 c=vec3(.023,.027,.031)+vec3(.022,.029,.031)*exp(-r*r*1.2);vec3 optic=mix(vec3(.045,.08,.13),vec3(.90,.83,.66),lit);optic*=.92+.08*noise2(q*100.);float zone=exp(-pow(abs((r2-.5)/.045),2.));optic+=zone*vec3(.07,.08,.06);c=mix(c,optic,disk);float rim=exp(-pow(abs((r-.84)/.012),2.));c+=rim*vec3(.24,.29,.32);float bezel=exp(-pow(abs((r-.89)/.014),2.));c+=bezel*vec3(.13,.16,.18);float a=atan(p.y,p.x+1e-7);float tick=(1.-smoothstep(.018,.018+aa*35.,abs(sin(a*24.))))*smoothstep(.866,.87,r)*(1.-smoothstep(.885,.89,r));c+=tick*vec3(.29,.34,.36);color=vec4(c,1.);
}
