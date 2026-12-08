// Apollonian Universe — 3D Soddy–Descartes sphere packing.
// Four mutually tangent seed spheres and their recursively inserted tangent spheres.
// The fixed packing is generated from the small positive Soddy solution in each tetrahedral gap.
const int APO_COUNT=57;
const float APO_ROOT_RADIUS=0.449489743;
const vec4 APO_SPHERES[APO_COUNT]=vec4[APO_COUNT](
    vec4( 0.317837245, 0.317837245, 0.317837245,0.449489743), // level 0
    vec4( 0.317837245,-0.317837245,-0.317837245,0.449489743), // level 0
    vec4(-0.317837245, 0.317837245,-0.317837245,0.449489743), // level 0
    vec4(-0.317837245,-0.317837245, 0.317837245,0.449489743), // level 0
    vec4( 0.000000000, 0.000000000, 0.000000000,0.101020514), // level 1
    vec4( 0.098561982, 0.098561982,-0.098561982,0.069693846), // level 2
    vec4(-0.098561982,-0.098561982,-0.098561982,0.069693846), // level 2
    vec4(-0.098561982, 0.098561982, 0.098561982,0.069693846), // level 2
    vec4( 0.098561982,-0.098561982, 0.098561982,0.069693846), // level 2
    vec4(-0.026711303,-0.026711303,-0.133556514,0.037775487), // level 3
    vec4(-0.026711303, 0.026711303, 0.133556514,0.037775487), // level 3
    vec4( 0.026711303,-0.026711303, 0.133556514,0.037775487), // level 3
    vec4( 0.026711303, 0.026711303,-0.133556514,0.037775487), // level 3
    vec4(-0.133556514,-0.026711303,-0.026711303,0.037775487), // level 3
    vec4(-0.026711303,-0.133556514,-0.026711303,0.037775487), // level 3
    vec4(-0.026711303, 0.133556514, 0.026711303,0.037775487), // level 3
    vec4( 0.133556514,-0.026711303, 0.026711303,0.037775487), // level 3
    vec4( 0.026711303, 0.133556514,-0.026711303,0.037775487), // level 3
    vec4( 0.133556514, 0.026711303,-0.026711303,0.037775487), // level 3
    vec4(-0.133556514, 0.026711303, 0.026711303,0.037775487), // level 3
    vec4( 0.026711303,-0.133556514, 0.026711303,0.037775487), // level 3
    vec4( 0.059973141, 0.179919422,-0.059973141,0.028271610), // level 4
    vec4( 0.179919422, 0.059973141,-0.059973141,0.028271610), // level 4
    vec4(-0.179919422,-0.059973141,-0.059973141,0.028271610), // level 4
    vec4(-0.059973141,-0.179919422,-0.059973141,0.028271610), // level 4
    vec4(-0.059973141, 0.179919422, 0.059973141,0.028271610), // level 4
    vec4( 0.179919422,-0.059973141, 0.059973141,0.028271610), // level 4
    vec4(-0.179919422, 0.059973141, 0.059973141,0.028271610), // level 4
    vec4( 0.059973141,-0.179919422, 0.059973141,0.028271610), // level 4
    vec4(-0.059973141,-0.059973141,-0.179919422,0.028271610), // level 4
    vec4(-0.059973141, 0.059973141, 0.179919422,0.028271610), // level 4
    vec4( 0.059973141,-0.059973141, 0.179919422,0.028271610), // level 4
    vec4( 0.059973141, 0.059973141,-0.179919422,0.028271610), // level 4
    vec4(-0.069707390,-0.013941478,-0.097590347,0.019716227), // level 4
    vec4(-0.069707390, 0.013941478, 0.097590347,0.019716227), // level 4
    vec4( 0.069707390,-0.013941478, 0.097590347,0.019716227), // level 4
    vec4(-0.097590347,-0.069707390,-0.013941478,0.019716227), // level 4
    vec4( 0.097590347,-0.069707390, 0.013941478,0.019716227), // level 4
    vec4(-0.097590347, 0.013941478, 0.069707390,0.019716227), // level 4
    vec4( 0.069707390,-0.097590347, 0.013941478,0.019716227), // level 4
    vec4( 0.069707390, 0.013941478,-0.097590347,0.019716227), // level 4
    vec4(-0.069707390,-0.097590347,-0.013941478,0.019716227), // level 4
    vec4(-0.069707390, 0.097590347, 0.013941478,0.019716227), // level 4
    vec4( 0.069707390, 0.097590347,-0.013941478,0.019716227), // level 4
    vec4(-0.013941478,-0.097590347,-0.069707390,0.019716227), // level 4
    vec4(-0.097590347, 0.069707390, 0.013941478,0.019716227), // level 4
    vec4(-0.013941478, 0.097590347, 0.069707390,0.019716227), // level 4
    vec4(-0.097590347,-0.013941478,-0.069707390,0.019716227), // level 4
    vec4( 0.097590347,-0.013941478, 0.069707390,0.019716227), // level 4
    vec4( 0.097590347, 0.013941478,-0.069707390,0.019716227), // level 4
    vec4( 0.097590347, 0.069707390,-0.013941478,0.019716227), // level 4
    vec4( 0.013941478,-0.097590347, 0.069707390,0.019716227), // level 4
    vec4( 0.013941478, 0.097590347,-0.069707390,0.019716227), // level 4
    vec4(-0.013941478,-0.069707390,-0.097590347,0.019716227), // level 4
    vec4(-0.013941478, 0.069707390, 0.097590347,0.019716227), // level 4
    vec4( 0.013941478,-0.069707390, 0.097590347,0.019716227), // level 4
    vec4( 0.013941478, 0.069707390,-0.097590347,0.019716227) // level 4
);

float apoHit(vec3 ro,vec3 rd,vec4 sphere){
    vec3 oc=ro-sphere.xyz;
    float b=dot(oc,rd),h=b*b-dot(oc,oc)+sphere.w*sphere.w;
    if(h<0.)return -1.;
    float s=sqrt(max(h,0.));
    float t=-b-s;
    return t>.0001?t:(-b+s>.0001?-b+s:-1.);
}

vec3 apoMaterial(vec3 n,vec3 center,float radius,vec3 viewDir,float time){
    float depth=clamp(log2(APO_ROOT_RADIUS/max(radius,.0001))/4.0,0.,1.);
    float longitude=atan(n.z,n.x),latitude=asin(clamp(n.y,-1.,1.));
    vec3 q=n*vec3(2.5,3.6,2.5)+center*3.8;
    float warp=fb3(q*1.55+vec3(time*.003,-time*.0015,time*.002));
    float field=fb3(q*3.25+vec3(warp*1.35,warp*.45,-warp));
    float ridged=1.-abs(2.*field-1.);
    float vein=smoothstep(.62,.86,ridged);
    float strata=.5+.5*sin(9.2*latitude+2.7*warp+1.8*field+1.7*sin(4.1*longitude+center.x));
    float crystal=noise3(q*8.2+vec3(warp,field,-warp));
    float inclusion=smoothstep(.72,.91,crystal);
    float micro=noise3(q*19.0+vec3(field*2.));
    vec3 obsidian=mix(vec3(.012,.020,.032),vec3(.024,.070,.084),depth);
    vec3 bronze=mix(vec3(.31,.112,.038),vec3(.045,.25,.29),depth);
    vec3 opal=mix(vec3(.92,.55,.22),vec3(.50,.90,.86),depth);
    float mineral=smoothstep(.18,.80,field*.58+strata*.42);
    vec3 base=mix(obsidian,bronze,mineral);
    base=mix(base,opal,vein*(.20+.28*depth));
    base=mix(base,vec3(.98,.78,.46),inclusion*(.13+.22*vein));
    base*=mix(.97,1.035,micro);
    float rough=clamp(.20+.13*depth+.035*(1.-crystal),.18,.40);
    float metal=mix(.46,.30,depth);
    vec3 lit=studio(base,metal,rough,n,viewDir);
    float ndv=sat(dot(n,viewDir));
    float rim=pow(1.-ndv,4.0);
    vec3 spectral=pal(.10+depth*.24+ndv*.14+time*.0012+warp*.035);
    lit+=mix(vec3(.025,.080,.105),spectral,.42)*rim*(.11+.13*crystal);
    float innerGlow=smoothstep(.20,.94,depth)*(.09+.14*vein);
    lit+=mix(vec3(.20,.078,.026),vec3(.040,.31,.35),depth)*innerGlow;
    return lit;
}

float scene(vec3 p){
    float d=50.;
    for(int i=0;i<APO_COUNT;i++)d=min(d,length(p-APO_SPHERES[i].xyz)-APO_SPHERES[i].w);
    return d;
}
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){
    float best=50.;vec4 s=vec4(0.);
    for(int i=0;i<APO_COUNT;i++){float d=abs(length(p-APO_SPHERES[i].xyz)-APO_SPHERES[i].w);if(d<best){best=d;s=APO_SPHERES[i];}}
    return apoMaterial(n,s.xyz,s.w,v,uTime);
}

vec3 apoBackground(vec3 rd,vec2 uv,float time){
    float horizon=sat(rd.y*.5+.5);
    vec3 bg=mix(vec3(.0015,.0035,.012),vec3(.010,.022,.047),horizon);
    float nebulaA=fb(uv*1.8+vec2(time*.0012,-time*.0007));
    float nebulaB=fb(uv*4.0+vec2(-time*.0008,time*.0005));
    bg+=vec3(.014,.030,.060)*smoothstep(.28,.78,nebulaA)*.66;
    bg+=vec3(.030,.012,.040)*smoothstep(.52,.90,nebulaB)*.18;
    vec2 starUV=uv*vec2(190.,112.)+vec2(time*.001,-time*.00045);
    vec2 cell=floor(starUV),local=fract(starUV)-.5;
    float h=h2(cell),h2v=h2(cell+vec2(19.,47.));
    float stars=step(.9915,h)*exp(-dot(local,local)*650.);
    stars+=step(.998,h2v)*exp(-dot(local,local)*150.);
    bg+=vec3(.42,.61,.82)*stars;
    bg+=vec3(.014,.030,.050)*exp(-dot(uv,uv)*1.75);
    bg*=1.-.22*smoothstep(.42,1.35,dot(uv,uv));
    return bg;
}
vec3 apoOrbitGlow(vec3 ro,vec3 rd,float limit,float time){
    vec3 glow=vec3(0.);
    vec3 n0=vec3(0.,1.,0.);
    vec3 n1=normalize(vec3(.64,.52,.56));
    vec3 n2=normalize(vec3(-.58,.35,.73));
    vec3 normals[3]=vec3[3](n0,n1,n2);
    vec3 colors[3]=vec3[3](vec3(.10,.52,.66),vec3(.76,.36,.12),vec3(.22,.34,.72));
    for(int i=0;i<3;i++){
        float denom=dot(rd,normals[i]);
        if(abs(denom)<.0001)continue;
        float t=-dot(ro,normals[i])/denom;
        if(t<=0.||t>=limit)continue;
        vec3 p=ro+rd*t;
        float radius=length(p);
        float d=abs(radius-(1.18+.025*sin(time*.12+float(i)*2.1)));
        float line=exp(-d*210.)*.62+exp(-d*42.)*.12;
        float pulse=.72+.28*sin(time*.32+float(i)*2.4);
        glow+=colors[i]*line*pulse*(.16+.05*float(i));
    }
    return glow;
}

void mainImage(out vec4 color,in vec2 px){
    vec2 uv=uvp(px);
    float orbit=uTime*.046+5.536990817;
    vec3 viewAxis=vec3(.81649658*cos(orbit),-.57735027,.81649658*sin(orbit));
    vec3 ro=3.02*viewAxis+vec3(0.,.065*sin(uTime*.037),0.);
    vec3 rd=camera(ro,vec3(0.),uv,2.48);
    vec3 bg=apoBackground(rd,uv,uTime);
    float nearest=50.;int first=-1;
    float aspect=uResolution.x/uResolution.y;
    int sphereLimit=uQuality>.75?((aspect>.88&&aspect<1.12)?37:APO_COUNT):(uQuality>.25?37:21);
    float boundHit=apoHit(ro,rd,vec4(0.,0.,0.,1.));
    if(boundHit>0.){
        // The four seed spheres form the packing's outer boundary.
        // Only rays passing through a tetrahedral gap need the inner search.
        for(int i=0;i<4;i++){
            float t=apoHit(ro,rd,APO_SPHERES[i]);
            if(t>0.&&t<nearest){nearest=t;first=i;}
        }
        if(first<0){
            for(int i=4;i<APO_COUNT;i++){
                if(i>=sphereLimit)break;
                float t=apoHit(ro,rd,APO_SPHERES[i]);
                if(t>0.&&t<nearest){nearest=t;first=i;}
            }
        }
    }
    vec3 col=bg+apoOrbitGlow(ro,rd,nearest,uTime);
    if(first>=0){
        vec4 shell=APO_SPHERES[first];
        vec3 p=ro+rd*nearest;
        vec3 n=normalize((p-shell.xyz)/shell.w);
        vec3 surface=apoMaterial(n,shell.xyz,shell.w,-rd,uTime);
        vec3 transmitted=bg;
        vec3 insideDir=refract(rd,n,1.0/1.34);
        if(first<4&&shell.w>.20&&dot(insideDir,insideDir)>.001){
            vec3 insideOrigin=p-n*.0015;
            vec3 oc=insideOrigin-shell.xyz;
            float b=dot(oc,insideDir),h=b*b-dot(oc,oc)+shell.w*shell.w;
            if(h>0.){
                float exitT=-b+sqrt(h);
                vec3 exitP=insideOrigin+insideDir*exitT;
                vec3 exitN=normalize(exitP-shell.xyz);
                vec3 outsideDir=refract(insideDir,-exitN,1.34);
                if(dot(outsideDir,outsideDir)<.001)outsideDir=reflect(insideDir,-exitN);
                outsideDir=normalize(outsideDir);
                vec3 throughOrigin=exitP+outsideDir*.002;
                float secondT=50.;int second=-1;
                for(int i=4;i<APO_COUNT;i++){
                    if(i>=sphereLimit)break;
                    float t=apoHit(throughOrigin,outsideDir,APO_SPHERES[i]);
                    if(t>0.&&t<secondT){secondT=t;second=i;}
                }
                transmitted=apoBackground(outsideDir,uv,uTime);
                if(second>=0){
                    vec4 inner=APO_SPHERES[second];
                    vec3 ip=throughOrigin+outsideDir*secondT;
                    vec3 inn=normalize((ip-inner.xyz)/inner.w);
                    transmitted=apoMaterial(inn,inner.xyz,inner.w,-outsideDir,uTime);
                    float innerFog=1.-exp(-secondT*.024);
                    transmitted=mix(transmitted,apoBackground(outsideDir,uv,uTime),innerFog*.28);
                }
            }
        }
        float depth=clamp(log2(APO_ROOT_RADIUS/max(shell.w,.0001))/4.0,0.,1.);
        float ndv=sat(dot(n,-rd));
        float fres=.045+.955*pow(1.-ndv,5.);
        float transmission=mix(.42,.12,depth)*(1.-fres);
        col=mix(surface,transmitted,transmission);
        float atmosphere=pow(1.-ndv,2.5)*.035;
        col+=mix(vec3(.018,.12,.17),vec3(.34,.15,.055),depth)*atmosphere;
    }
    color=vec4(tone(col),1.);
}
