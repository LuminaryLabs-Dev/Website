// Modular Chordwheel: 48 endpoints; phase interpolates between integer multiplication maps.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float r=length(p),aa=2./min(uResolution.x,uResolution.y);vec3 c=vec3(.045,.024,.052)+vec3(.07,.04,.06)*exp(-r*r*1.4);
 float m=2.+3.*(.5-.5*cos(uTime*.36));float a=2.*PI/48.;mat2 ra=rot(a),rb=rot(a*m);vec2 v=vec2(.86,0.),w=v;
 if(r<.92){for(int i=0;i<48;i++){float d=seg(p,v,w);vec3 ink=mix(vec3(.21,.58,.67),vec3(.92,.43,.16),.5+.5*v.x/.86);float line=1.-smoothstep(.001,.001+aa,d);float halo=1.-smoothstep(.002,.018,d);c+=ink*(.53*line+.065*halo);v=ra*v;w=rb*w;}}
 c+=vec3(.67,.38,.14)*exp(-abs(r-.86)*155.);float angle=atan(p.y,p.x);float tick=exp(-abs(sin(angle*24.))*9.);c+=vec3(.65,.40,.17)*tick*exp(-abs(r-.91)*125.);c+=vec3(.12,.08,.10)*exp(-abs(r-.935)*140.);color=vec4(clamp(c,0.,1.),1.);
}
