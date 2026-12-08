// Kármán Street — Pass 03: resolved scientific-illustration finish
// Incompressible cylinder potential flow + a finite regularized alternating vortex street.
// This is an analytical visualization, not a time-stepped CFD solver.
float kgFlow(vec2 p,float t,out vec2 velocity,out float positiveCore,out float negativeCore,out float positiveRing,out float negativeRing,out float signedVorticity){
    vec2 body=p-vec2(-.73,0.0);
    float r2=dot(body,body);
    float a2=.15*.15;
    float invR2=1.0/max(r2,a2);
    float invR4=invR2*invR2;
    float psi=p.y*(1.0-a2*invR2);
    velocity=vec2(1.0-a2*invR2+2.0*a2*body.y*body.y*invR4,-2.0*a2*body.x*body.y*invR4);
    float travel=t*.19;
    float spacing=.36;
    float phase=mod(travel,spacing);
    float parity=mod(floor(travel/spacing),2.0);
    positiveCore=0.0;
    negativeCore=0.0;
    positiveRing=0.0;
    negativeRing=0.0;
    signedVorticity=0.0;
    for(int i=0;i<16;i++){
        if(uQuality<.5 && i>=12) continue;
        float k=float(i);
        float x=-.52+k*spacing+phase;
        float s=cos((k+parity)*PI);
        float y=.205*s;
        vec2 d=p-vec2(x,y);
        float d2=dot(d,d);
        float envelope=smoothstep(-.52,-.28,x)*(1.0-smoothstep(1.22,1.72,x));
        float core=.0045;
        float strength=.073*s*envelope;
        psi+=strength*log(d2+core);
        velocity+=strength*vec2(2.0*d.y,-2.0*d.x)/(d2+core);
        float gaussian=exp(-d2*105.0)*envelope;
        float ring=exp(-pow(sqrt(d2)-.058,2.0)*680.0)*envelope;
        signedVorticity+=s*gaussian;
        if(s>0.0){positiveCore+=gaussian;positiveRing+=ring;}
        else{negativeCore+=gaussian;negativeRing+=ring;}
    }
    return psi;
}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float t=uTime;
    vec2 velocity;
    float positiveCore,negativeCore,positiveRing,negativeRing,signedVorticity;
    float psi=kgFlow(p,t,velocity,positiveCore,negativeCore,positiveRing,negativeRing,signedVorticity);
    float aa=2.0/min(uResolution.x,uResolution.y);
    float speed=length(velocity);
    float wake=smoothstep(-.84,-.36,p.x)*exp(-p.y*p.y*2.35);
    float pressure=clamp(1.08-speed*.32,0.0,1.0);
    float phase=psi*44.0;
    float phaseAA=max(fwidth(phase),.012);
    float primary=1.0-smoothstep(.085,.085+phaseAA*1.65,abs(sin(phase)));
    float finePhase=phase*2.0+1.17;
    float fineAA=max(fwidth(finePhase),.018);
    float secondary=(1.0-smoothstep(.12,.12+fineAA*2.1,abs(sin(finePhase))))*(1.0-primary);
    float speedBand=smoothstep(.35,1.55,speed);
    vec3 deep=mix(vec3(.003,.010,.023),vec3(.009,.033,.052),smoothstep(-1.2,1.2,p.y)*.5+.18);
    vec3 pressureTint=mix(vec3(.008,.026,.047),vec3(.025,.090,.118),pressure);
    vec3 c=mix(deep,pressureTint,.18+.16*wake);
    // A restrained velocity/pressure wash gives the wake depth without obscuring its lines.
    c+=mix(vec3(.006,.026,.043),vec3(.020,.082,.105),speedBand)*wake*.28;
    float shear=exp(-abs(p.y)*6.6)*wake;
    c+=vec3(.014,.067,.096)*shear;
    vec3 cool=vec3(.10,.54,.79);
    vec3 warm=vec3(.98,.50,.21);
    float circulation=smoothstep(-.18,.18,signedVorticity);
    vec3 localInk=mix(cool,warm,circulation);
    float contourTint=.5+.5*sin(psi*7.4+p.y*.48);
    vec3 ink=mix(cool,warm,smoothstep(.28,.78,contourTint));
    float lineWeight=.58+.20*wake+.10*speedBand;
    c+=ink*primary*lineWeight;
    c+=localInk*secondary*(.055+.035*wake);
    // Alternating circulation halos and thin rings distinguish the two vortex rows.
    c+=cool*(clamp(positiveCore,0.0,1.2)*.105+clamp(positiveRing,0.0,1.4)*.095);
    c+=warm*(clamp(negativeCore,0.0,1.2)*.105+clamp(negativeRing,0.0,1.4)*.095);
    float vorticityGlow=abs(signedVorticity)*exp(-abs(signedVorticity)*1.5);
    c+=mix(cool,warm,step(0.0,signedVorticity))*vorticityGlow*.032;
    // Sparse, low-energy tracer beads drift downstream; they never form a competing grid.
    float beadPhase=fract(p.x*7.0-t*.42+psi*.16);
    float bead=exp(-pow(beadPhase-.5,2.0)*260.0)*wake;
    c+=vec3(.20,.56,.72)*bead*.055;
    // The obstacle's pressure wake and surface edge connect the cylinder to the first shed pair.
    vec2 body=p-vec2(-.73,0.0);
    float radius=length(body);
    float obstacle=1.0-smoothstep(.15-aa,.15+aa,radius);
    float bodyShadow=exp(-p.y*p.y*88.0)*smoothstep(-.60,-.32,p.x)*.035;
    c*=1.0-bodyShadow;
    vec2 n=body/max(radius,.001);
    vec2 lightDir=normalize(vec2(-.62,.78));
    float diffuse=clamp(.18+.82*max(dot(n,lightDir),0.0),0.0,1.0);
    float spec=pow(max(0.0,1.0-length(n-vec2(-.43,.43))*.72),28.0);
    float rim=exp(-abs(radius-.153)*112.0);
    vec3 metal=mix(vec3(.032,.064,.086),vec3(.84,.91,.90),diffuse);
    metal+=vec3(.48,.69,.72)*spec*.43;
    c=mix(c,metal,obstacle);
    c+=vec3(.18,.64,.80)*rim*.32;
    // A fine edge falloff retains negative space in both wide and portrait views.
    float vignette=1.0-.14*smoothstep(.70,1.55,abs(p.y));
    c*=vignette;
    color=vec4(clamp(c,0.0,1.0),1.0);
}