// Thue-Morse Tesserae — original recursive parity mosaic.
float parity(int n){uint x=uint(n);x^=x>>16;x^=x>>8;x^=x>>4;x^=x>>2;x^=x>>1;return float(x&1u);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.22;
 vec2 q=rot(.13*sin(t))*p*(.95+.10*sin(t));
 vec2 z=(q+1.)*8.;ivec2 cell=ivec2(floor(z));vec2 f=fract(z)-.5;
 float a=parity(cell.x+128),b=parity(cell.y+128);float v=abs(a-b);
 vec3 base=mix(vec3(.055,.16,.24),vec3(.91,.64,.31),v);
 float edge=max(abs(f.x),abs(f.y));float relief=smoothstep(.25,.47,edge);float m=1.-smoothstep(.455,.49,edge);
 float inner=1.-smoothstep(.028,.052,abs(length(f)-.27));float dotMask=1.-smoothstep(.09,.125,length(f));
 vec3 c=mix(vec3(.025,.04,.055),base,m);c=mix(c,mix(vec3(.28,.55,.58),vec3(.40,.16,.10),v),inner*m*.8);
 c=mix(c,mix(vec3(.65,.85,.78),vec3(.98,.84,.49),v),dotMask*m*.75);c*=.94+.18*cos(PI*(f.x+f.y))-.36*relief;float hierarchy=step(.94,max(abs(fract(z.x/4.)-.5),abs(fract(z.y/4.)-.5))*2.);c*=1.-.22*hierarchy;float vignette=1.-.27*smoothstep(.35,1.75,length(p));c*=vignette;c+=vec3(.018)*h2(floor(pixel));color=vec4(c,1.);
}
