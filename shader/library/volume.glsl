float density(vec3 p);
vec3 emission(vec3 p,float d);
vec3 integrateVolume(vec3 ro,vec3 rd,vec3 bg){float trans=1.;vec3 c=vec3(0);float ds=.075;int steps=int(mix(36.,72.,uQuality));for(int i=0;i<72;i++){if(i>=steps||trans<.012)break;vec3 p=ro+rd*(float(i)+.5)*ds*72./float(steps);float d=max(0.,density(p));float a=1.-exp(-d*ds*72./float(steps));c+=trans*a*emission(p,d);trans*=1.-a;}return c+trans*bg;}
