// Original sintered cobalt alloy specimen: porous relief and polished sinter bands, host sphere and GGX.
float cobaltBand(vec3 p){return .5+.5*sin(p.y*14.+1.8*noise3(p*4.)+2.8*p.x);}
float cobaltH(vec3 p){float n=noise3(p*21.);float band=cobaltBand(p);return -.033*pow(smoothstep(.45,.76,n),2.)*mix(.22,1.,band)+.0012*noise3(p*65.);}
void mainImage(out vec4 color,in vec2 pixel){
 vec3 p=normalize(vObject);float h=cobaltH(p),e=.003;vec3 grad=vec3(cobaltH(p+vec3(e,0,0))-h,cobaltH(p+vec3(0,e,0))-h,cobaltH(p+vec3(0,0,e))-h)/e;grad-=p*dot(grad,p);vec3 no=normalize(p-grad);float a=uTime*.25;vec3 n=vec3(cos(a)*no.x+sin(a)*no.z,no.y,-sin(a)*no.x+cos(a)*no.z);
 float pore=smoothstep(.003,.027,-h),band=cobaltBand(p);vec3 base=mix(vec3(.09,.22,.48),vec3(.43,.49,.54),1.-band);base=mix(base,vec3(.012,.022,.038),pore);base*=.80+.35*noise3(p*7.);float burnish=pow(1.-band,5.);base=mix(base,vec3(.53,.60,.65),burnish*.42*(1.-pore));float rough=mix(.17,.40,band);rough=mix(rough,.70,pore);vec3 c=studio(base,.96,rough,n,normalize(vec3(0,0,3.5)-vPosition));color=vec4(tone(c),1.);
}
