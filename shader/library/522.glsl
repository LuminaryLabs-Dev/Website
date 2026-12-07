void mainImage(out vec4 color,in vec2 pixel){
 vec3 p=normalize(vObject),n=normalize(vNormal),v=normalize(vec3(0.,0.,3.5)-vPosition);
 float w=fb3(p*3.7),w2=noise3(p*7.1+vec3(7.));
 float str=dot(p,vec3(3.8,7.4,2.7))+w*1.6;
 float slab=smoothstep(.25,.56,fract(str)),fine=.5+.5*sin(str*47.+w2*4.);
 float fracture=smoothstep(.016,.042,abs(sin(str*PI)));
 float crack=smoothstep(.008,.035,abs(sin(dot(p,vec3(9.,-2.,4.))+w*2.)));
 float patches=smoothstep(.17,.68,w2+.20*sin(str*2.));
 float a=uTime*.25;vec3 plane=normalize(vec3(.46,.32,.83)+.40*vec3(w-.5,w2-.5,0.));plane=vec3(cos(a)*plane.x+sin(a)*plane.z,plane.y,-sin(a)*plane.x+cos(a)*plane.z);
 float f=sat(dot(reflect(-v,n),plane));float flash=pow(f,1.7)*patches;
 float hue=sat(w2+.18*slab+.15*(1.-f));
 vec3 lab=mix(vec3(.012,.13,.92),vec3(.035,1.,.68),smoothstep(.22,.70,hue));lab=mix(lab,vec3(1.,.54,.075),smoothstep(.80,.99,hue));
 vec3 base=mix(vec3(.012,.016,.021),vec3(.065,.085,.09),w)*mix(.28,1.,fracture)*mix(.50,1.,crack);
 base=mix(base,lab*.72,flash*(.22+.78*slab));
 vec3 col=studio(base,.04,.18+.19*(1.-slab),n,v)+lab*flash*(.48+.44*fine)*fracture*crack;
 color=vec4(tone(col),1.);
}
