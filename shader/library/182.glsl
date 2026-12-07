// Hammered Gold Foil — Pass 3 / final candidate.
// Overlapping anisotropic strike marks, shallow rolled folds, restrained foil grain,
// derivative-based normals, variable GGX response, and slow moving studio reflections.
float strikeRelief(vec2 p){
    vec2 cell=floor(p),f=fract(p);
    float height=0.;
    for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){
        vec2 g=vec2(float(x),float(y)),id=cell+g;
        vec2 seed=vec2(h2(id+vec2(1.7,8.3)),h2(id+vec2(13.1,2.4)));
        vec2 center=.25+.50*seed;
        vec2 d=f-(g+center);
        vec2 axis=normalize(seed-.5+vec2(.0001,.0002));
        float along=dot(d,axis),across=dot(d,vec2(-axis.y,axis.x));
        float radius=mix(.29,.51,seed.y);
        float aspect=mix(.72,1.42,seed.x);
        along+=across*(seed.x-.5)*.24;
        float rr=along*along/(radius*radius*aspect)+across*across/(radius*radius/aspect);
        float bowl=1./(1.+2.8*rr+.9*rr*rr);
        float lip=1./(1.+26.*(rr-.82)*(rr-.82));
        float asym=.91+.18*seed.x+.08*(seed.y-.5)*(rr-.8);
        height+=-.030*bowl*asym+.0035*lip;
    }
    return height;
}
float foilHeight(vec2 p,out float low,out float mid,out float grain){
    float warp=noise2(p*.29+vec2(2.1,5.7));
    vec2 w=p+.11*vec2(warp-.5,.5-warp);
    low=noise2(w*.34);
    mid=noise2(w*1.08+4.3);
    grain=noise2(w*14.);
    float foldA=sin(w.x*.96+1.15*sin(w.y*.39)+low*2.5);
    float foldB=sin(w.y*.52+w.x*.21+mid*1.7);
    float longFold=sin(w.x*.46+w.y*.19+low*1.55);
    return strikeRelief(w)+.022*(low-.5)+.008*(mid-.5)+.014*foldA+.0045*foldB+.0055*longFold+.0014*(grain-.5);
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    vec2 q=rot(.12)*p*5.65;
    float low,mid,rawGrain;
    float h=foilHeight(q,low,mid,rawGrain);
    float invPixel=.5*min(uResolution.x,uResolution.y);
    vec2 grad=vec2(dFdx(h),dFdy(h))*invPixel;
    vec3 n=normalize(vec3(-grad*.78,1.));
    vec3 v=vec3(0.,0.,1.);
    float detail=mix(.45,1.,uQuality);
    float grain=rawGrain*detail;
    float brush=noise2(vec2(q.x*2.0,q.y*18.0))*detail;
    float scratch=smoothstep(.875,.985,brush);
    float toneNoise=low;
    float midNoise=mid;
    vec3 gold=mix(vec3(.43,.125,.014),vec3(.99,.665,.175),.34+.42*toneNoise+.24*midNoise);
    float rough=clamp(.22+.060*midNoise+.040*grain+.025*scratch,.20,.39);
    float sweep=uTime*.105;
    float sweep2=uTime*.071;
    vec3 l0=normalize(vec3(.56*sin(sweep),.30+.10*sin(sweep*.7),.86));
    vec3 l1=normalize(vec3(-.78+.10*sin(sweep2),.32+.06*cos(sweep2),.68));
    vec3 l2=normalize(vec3(.18,-.83,.57));
    vec3 c=brdf(gold,1.,rough,n,v,l0,vec3(3.35,2.55,1.48));
    c+=brdf(gold,1.,rough+.045,n,v,l1,vec3(1.28,.94,.50));
    c+=brdf(gold,1.,rough+.085,n,v,l2,vec3(.66,.43,.20));
    vec3 r=reflect(-v,n);
    float boxA=exp(-pow(r.y-(.02+.12*sin(sweep)),2.)*13.5);
    float boxB=exp(-pow(r.x+.08+.07*cos(sweep2),2.)*12.5);
    vec3 env=vec3(.055,.034,.014)+boxA*vec3(.38,.28,.15)+boxB*vec3(.12,.15,.19);
    c+=fresnel(max(dot(n,v),0.),gold)*env;
    c+=gold*(.035+.012*grain);
    c*=1.-scratch*.038;
    c*=.90+.10*exp(-dot(p,p)*.18);
    color=vec4(tone(c),1.);
}
