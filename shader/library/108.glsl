float hexD(vec2 q){q=abs(q);return max(q.x*0.8660254+q.y*0.5,q.y);}
float maskD(float d,float aa){return 1.0-smoothstep(-aa,aa,d);}
void addColumn(inout vec3 c,vec2 p,vec2 id,float x,float yBase,float depth,float widthBase,float aa){
    vec2 q=p-vec2(x,yBase);
    if(abs(q.x)>widthBase+0.052||q.y< -0.15||q.y>0.86) return;
    float variation=fract(id.x*0.754877666+id.y*0.569840296+0.137);
    float width=widthBase*mix(0.90,1.12,fract(variation*3.71+0.17))*(0.92+0.08*depth);
    float crown0=(x+0.025)/0.42;
    float crown1=(abs(x)-0.60)/0.19;
    float crown2=(abs(x)-0.94)/0.15;
    float crown3=(abs(x)-1.22)/0.16;
    float crown=0.275*exp(-crown0*crown0)+0.125*exp(-crown1*crown1)
               +0.045*exp(-crown2*crown2)+0.025*exp(-crown3*crown3);
    float phase=uTime*0.42-x*1.30+id.y*0.28;
    float pulse=0.055*sin(phase)+0.018*sin(phase*2.0+0.55);
    float height=0.205+0.155*variation+crown+0.042*depth
                +0.021*sin(x*4.2+id.y*0.33)+pulse;
    if(q.y>height+0.045) return;
    float taper=0.010*smoothstep(0.0,height,q.y);
    float bodyD=max(abs(q.x)-width+taper,max(-q.y-0.125,q.y-height));
    float body=maskD(bodyD,aa);
    float sideFacing=smoothstep(-0.075,0.075,q.x);
    float grain=noise2(vec2(q.x*30.0,q.y*11.0)+id*2.73);
    if(uQuality>0.5) grain=0.70*grain+0.30*noise2(vec2(q.x*74.0,q.y*29.0)+id*5.17);
    float stria=0.5+0.5*sin(q.x*132.0+grain*6.0+id.y*0.7);
    float pits=0.5+0.5*sin(q.y*91.0+q.x*57.0+grain*4.0+id.x*1.3);
    float cooling=0.5+0.5*sin((q.y+(grain-0.5)*0.015)*52.0+id.x*1.7);
    float flute=0.5+0.5*cos((q.x/width)*12.56637+grain*1.1+id.y*0.37);
    vec3 base=mix(vec3(0.082,0.100,0.108),vec3(0.192,0.215,0.215),variation);
    float keyLight=0.78+0.30*sideFacing+0.12*(1.0-depth);
    float stoneGrain=0.78+0.30*grain;
    vec3 side=base*keyLight*stoneGrain*(0.90+0.17*stria)
             *(0.95+0.07*cooling)*(0.78+0.30*flute)*(0.92+0.12*pits);
    float leftRidge=exp(-pow((q.x+width*0.48)*55.0,2.0));
    float rightRidge=exp(-pow((q.x-width*0.64)*76.0,2.0));
    side+=vec3(0.060,0.079,0.080)*leftRidge*(0.40+0.40*depth);
    side+=vec3(0.045,0.060,0.063)*rightRidge*(0.25+0.30*depth);
    float outerEdge=exp(-abs(abs(q.x)-width)*105.0);
    side+=vec3(0.075,0.095,0.094)*outerEdge*(0.28+0.42*sideFacing);
    float seamPhase=0.5+0.5*sin(uTime*0.42+x*1.1-id.y*0.22);
    float veinSeed=fract(variation*5.31+0.37);
    float veinX=0.022*sin(q.y*6.8+id.x*1.7)+0.010*sin(q.y*18.0+id.y);
    float veinLine=abs(q.x-veinX-(veinSeed-0.5)*0.055);
    float vein=(1.0-smoothstep(0.0025,0.0080,veinLine))
              *smoothstep(0.60,0.88,veinSeed)
              *smoothstep(-0.11,0.02,q.y)
              *(1.0-smoothstep(height*0.56,height*0.88,q.y));
    side=mix(side,side+vec3(0.25,0.115,0.042)*(0.72+0.28*seamPhase),vein*0.72);
    c=mix(c,side,body);
    vec2 capP=vec2(q.x,(q.y-height)*1.82);
    float topNoise=noise2(capP*vec2(23.0,17.0)+id*4.7);
    if(uQuality>0.5) topNoise=0.70*topNoise+0.30*noise2(capP*vec2(58.0,43.0)+id*8.2);
    float capD=hexD(capP)-width*0.94+(topNoise-0.5)*0.0035;
    float capOuter=maskD(capD,aa);
    float capInner=maskD(capD+0.012,aa);
    float bevel=clamp(capOuter-capInner,0.0,1.0);
    float angle=atan(capP.y,capP.x);
    float topFacet=0.5+0.5*cos(angle*3.0+0.35+variation*0.8);
    float radial=length(capP)/max(width,0.001);
    vec3 top=base*(1.98+0.42*topFacet)*(0.88+0.25*topNoise)+vec3(0.046,0.060,0.058);
    top*=1.0-0.10*smoothstep(0.58,1.0,radial);
    top=mix(top,base*0.78+vec3(0.105,0.13,0.125),bevel*0.74);
    top+=vec3(0.16,0.19,0.18)*exp(-abs(capD+0.003)*155.0);
    float insetD=hexD(capP*0.72)-width*0.58;
    float inset=maskD(insetD,aa);
    vec3 insetTone=top*(0.91+0.08*topFacet)+vec3(0.010,0.015,0.015);
    top=mix(top,insetTone,inset*0.34);
    float capFissure=(1.0-smoothstep(0.0015,0.0045,abs(capP.y-(0.18*capP.x+0.004*sin(capP.x*40.0+id.x)))));
    top=mix(top,top+vec3(0.12,0.060,0.028),capFissure*0.14*step(0.76,variation));
    c=mix(c,top,capOuter);
}
void paintRow(inout vec3 c,vec2 p,int j,float rowMax,float rowStep,float xStep,int colRange,float widthBase,float aa){
    float depth=1.0-float(j)/rowMax;
    float offset=0.5*mod(float(j),2.0);
    int nearest=int(floor(p.x/xStep-offset+0.5));
    for(int di=-1;di<=1;di++){
        int i=nearest+di;
        if(abs(i)>colRange) continue;
        vec2 id=vec2(float(i),float(j));
        float jx=fract(float(i)*0.754877666+float(j)*0.569840296+0.137)-0.5;
        float jy=fract(float(i)*0.569840296+float(j)*0.438289+0.53)-0.5;
        float x=(float(i)+offset)*xStep+jx*0.018;
        float yBase=(float(j)-rowMax*0.5)*rowStep-0.18+jy*0.012;
        addColumn(c,p,id,x,yBase,depth,widthBase,aa);
    }
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float aspect=uResolution.x/max(1.0,uResolution.y);
    bool portrait=aspect<0.82;
    bool square=aspect>=0.82&&aspect<1.15;
    bool ultra=aspect>1.85;
    float sky=sat((p.y+1.08)*0.46);
    vec3 c=mix(vec3(0.020,0.033,0.041),vec3(0.105,0.155,0.162),sky);
    float backHaze=exp(-pow((p.y+0.54)*2.65,2.0))*exp(-pow(p.x*0.82,2.0));
    c+=vec3(0.042,0.063,0.064)*backHaze;
    float highRim=exp(-pow((p.y-0.66)*2.1,2.0))*exp(-pow(p.x*0.75,2.0));
    c+=vec3(0.012,0.023,0.027)*highRim;
    c+=vec3(0.010,0.018,0.020)*exp(-abs(p.x)*1.55)*exp(-pow((p.y-0.08)*1.7,2.0));
    float aa=1.25/max(1.0,min(uResolution.x,uResolution.y));
    float floorShadow=exp(-pow(abs(p.x)/1.18,4.0)-pow(abs(p.y+0.91)/0.16,2.0));
    c*=1.0-0.34*floorShadow;
    float floorPulse=0.5+0.5*sin(uTime*0.42-p.x*1.15);
    c+=vec3(0.046,0.060,0.055)*exp(-abs(p.y+0.91)*6.2)*(0.78+0.22*floorPulse);
    if(portrait){
        for(int j=13;j>=0;j--) paintRow(c,p,j,13.0,0.145,0.255,2,0.118,aa);
    }else if(square){
        for(int j=7;j>=0;j--) paintRow(c,p,j,7.0,0.12,0.24,3,0.116,aa);
    }else if(ultra){
        for(int j=7;j>=0;j--) paintRow(c,p,j,7.0,0.12,0.26,5,0.106,aa);
    }else{
        for(int j=7;j>=0;j--) paintRow(c,p,j,7.0,0.12,0.22,4,0.106,aa);
    }
    color=vec4(c,1.0);
}
