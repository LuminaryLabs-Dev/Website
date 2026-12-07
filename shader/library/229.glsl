void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.13;vec2 q=p*vec2(1.,1.12)+vec2(.05*sin(t),.025*cos(t));float a=atan(q.y,q.x+1e-6),r=length(q);
 float rim=.64+.065*sin(5.*a+.3)+.045*sin(11.*a-1.)+.028*sin(19.*a);
 float wall=smoothstep(rim-.015,rim+.015,r);float rad=max(0.,r-rim);float strata=sin(rad*31.+6.*fb(q*5.));float rubble=noise2(q*43.);
 vec3 c=mix(vec3(.045,.17,.30),vec3(.45,.70,.84),sat(q.y*.8+.5));float cloud=fb(vec2(q.x*4.+t,q.y*8.));c=mix(c,vec3(.83,.89,.83),smoothstep(.49,.68,cloud)*.72);
 vec3 rock=mix(vec3(.012,.016,.018),vec3(.23,.16,.10),.45+.25*strata+.25*rubble);float key=pow(sat(.55+.45*sin(a+1.1)),2.);rock*=.12+.88*key;rock*=.55+.45*exp(-rad*1.8);rock+=vec3(.14,.065,.025)*noise2(q*18.)*exp(-rad*2.5);
 rock*=.7+.3*smoothstep(0.,.16,rad);c=mix(c,rock,wall);float moss=smoothstep(.46,.74,noise2(q*24.))*exp(-rad*10.)*wall*key;c=mix(c,vec3(.20,.28,.09),moss*.8);
 float shafts=pow(sat(cos(a+1.8)),14.)*exp(-max(0.,q.y+.6)*1.7)*(1.-wall);c+=vec3(.45,.33,.15)*shafts;
 c*=1.-.54*smoothstep(.65,1.8,r);color=vec4(tone(c),1.);
}
