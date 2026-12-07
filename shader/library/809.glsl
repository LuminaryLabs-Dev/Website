// Poincare Sphere Atlas — pass 3: saturated Stokes-state globe with luminous graticule and moving polarization state.
vec3 psHSV(float h,float s,float v){
    vec3 k=abs(fract(h+vec3(0.,2./3.,1./3.))*6.-3.);
    return v*mix(vec3(1.),clamp(k-1.,0.,1.),s);
}
void mainImage(out vec4 color,in vec2 pixel){
    vec3 n=normalize(vObject);
    vec3 wn=normalize(vNormal);
    float lon=atan(n.z,n.x+1e-7);
    float lat=asin(clamp(n.y,-1.,1.));
    float hue=fract(lon/(2.*PI)+.12+.24*lat/PI);
    float ellipticity=.5+.5*n.y;
    vec3 base=psHSV(hue,.94,.86+.10*ellipticity);
    float latGrid=exp(-abs(sin(lat*6.))*92.)*.92;
    float lonGrid=exp(-abs(sin(lon*8.))*88.)*sqrt(max(.02,1.-n.y*n.y))*.82;
    float equator=exp(-abs(n.y)*190.)*.98;
    float primeMeridian=exp(-abs(n.x)*175.)*.62;
    vec3 planeA=normalize(vec3(.32,.78,.54));
    vec3 planeB=normalize(vec3(-.76,.18,.62));
    vec3 planeC=normalize(vec3(.68,.12,.73));
    float pathA=exp(-abs(dot(n,planeA))*205.)*.96;
    float pathB=exp(-abs(dot(n,planeB))*190.)*.78;
    float pathC=exp(-abs(dot(n,planeC))*175.)*.48;
    vec3 state=normalize(vec3(.42*cos(uTime*.38),.26*sin(uTime*.38),.88+.05*cos(uTime*.23)));
    float stateDistance=length(n-state);
    float marker=exp(-pow(stateDistance*92.,2.));
    float markerHalo=exp(-pow(stateDistance*24.,2.));
    float markerRing=exp(-pow((stateDistance-.052)*100.,2.));
    float poles=exp(-length(n-vec3(0.,1.,0.))*38.)+exp(-length(n+vec3(0.,1.,0.))*38.);
    vec3 view=normalize(vec3(0.,0.,3.5)-vPosition);
    vec3 light=normalize(vec3(-.48,.72,1.));
    float diffuse=.25+.75*max(dot(wn,light),0.);
    float spec=pow(max(dot(reflect(-light,wn),view),0.),48.);
    float fres=pow(1.-max(dot(wn,view),0.),3.);
    float grid=sat(latGrid+lonGrid+equator+primeMeridian);
    vec3 surface=base*(.42+.58*diffuse);
    surface=mix(surface,vec3(.008,.025,.045),grid*.62);
    surface+=vec3(.32,.80,.96)*(latGrid+equator)*.36;
    surface+=vec3(.20,.58,.80)*(lonGrid+primeMeridian)*.28;
    surface+=vec3(.08,.70,.95)*pathA*.95+vec3(1.,.42,.13)*pathB*.86+vec3(.85,.22,.72)*pathC*.62;
    surface+=vec3(.94,.99,1.)*spec*.64+vec3(.08,.42,.68)*fres*.82;
    surface+=vec3(.10,.78,1.)*markerHalo*.82+vec3(1.,.98,.82)*marker*2.2+vec3(1.,.58,.20)*markerRing*.88;
    surface+=vec3(.85,.96,1.)*poles*.28;
    surface*=.95+.05*sin(lon*16.+lat*9.);
    color=vec4(tone(surface*1.08),1.);
}