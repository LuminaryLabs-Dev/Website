float hh3Box(vec2 p,vec2 b){vec2 d=abs(p)-b;return max(d.x,d.y);}

void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float t=uTime;
    float aspect=uResolution.x/max(1.0,uResolution.y);
    float verticalExtent=uResolution.y/max(1.0,min(uResolution.x,uResolution.y));
    float wide=smoothstep(0.70,1.38,aspect);
    float horizon=mix(0.155,0.118,wide);
    vec2 sunPos=vec2(-0.57,mix(0.65,0.56,wide));
    float sunDist=length(p-sunPos);

    // Heat distortion is evaluated only in the receiver's local atmosphere.
    float heatZone=0.0;
    vec2 atmosphereP=p;
    if(p.y>horizon && abs(p.x-0.18)<0.24){
        heatZone=exp(-abs(p.x-0.18)*34.0)*smoothstep(0.48,0.78,p.y);
        atmosphereP.x+=sin(p.y*112.0-t*1.75)*0.0022*heatZone;
    }
    float skyH=sat((atmosphereP.y-horizon)/max(0.25,verticalExtent-horizon));
    vec3 sky=mix(vec3(0.84,0.39,0.20),vec3(0.27,0.43,0.59),smoothstep(0.0,0.58,skyH));
    sky=mix(sky,vec3(0.055,0.115,0.20),smoothstep(0.52,1.0,skyH));
    if(p.y>horizon){
        float cloudA=noise2(vec2(atmosphereP.x*4.2+t*0.005,atmosphereP.y*8.0+3.4));
        float cloudB=noise2(vec2(atmosphereP.x*2.0-t*0.002,atmosphereP.y*14.0+8.2));
        float cloud=smoothstep(0.60,0.78,cloudA*0.66+cloudB*0.34)*smoothstep(horizon+0.20,horizon+0.78,atmosphereP.y);
        sky=mix(sky,vec3(0.68,0.56,0.46),cloud*0.16);
        float sunHalo=exp(-sunDist*4.5)*0.24+exp(-sunDist*15.0)*0.42;
        float sunCorona=exp(-abs(sunDist-0.088)*128.0)*0.22;
        sky+=vec3(1.0,0.42,0.18)*sunHalo+vec3(1.0,0.59,0.29)*sunCorona;
        float sunDisc=1.0-smoothstep(0.073,0.079,sunDist);
        sky=mix(sky,vec3(1.0,0.91,0.70),sunDisc);

        // One low-frequency ridge sample and one foothill sample establish scale.
        float ridgeNoise=noise2(vec2(p.x*3.0,7.4));
        float ridgeFar=horizon+0.041+0.048*(ridgeNoise-0.5);
        float ridgeNear=horizon+0.014+0.021*(noise2(vec2(p.x*8.6,5.2))-0.5);
        float ridgeAA=max(0.0011,fwidth(p.y)*1.25);
        float farMask=1.0-smoothstep(-ridgeAA,ridgeAA,p.y-ridgeFar);
        float nearMask=1.0-smoothstep(-ridgeAA,ridgeAA,p.y-ridgeNear);
        sky=mix(sky,vec3(0.42,0.30,0.245),farMask*0.94);
        sky=mix(sky,vec3(0.24,0.205,0.17),nearMask*0.82);
        sky=mix(sky,vec3(0.82,0.43,0.24),exp(-abs(p.y-horizon)*15.0)*0.13);
    }
    vec3 c=sky;

    // The array is a perspective field of tracked mirrors with a clear service aisle.
    if(p.y<horizon){
        float depth=0.78/max(0.016,horizon-p.y);
        vec2 world=vec2(p.x*depth,depth);
        vec2 grid=world*1.36;
        float row=floor(grid.y);
        grid.x+=mod(row,2.0)*0.5;
        vec2 cell=floor(grid);
        vec2 v=fract(grid)-0.5;
        float hash=h2(cell);
        float fade=exp(-depth*0.019);
        float terrain=noise2(world*0.43+vec2(1.7,3.1));
        float grit=noise2(world*7.2+cell*0.09);
        vec3 ground=mix(vec3(0.205,0.112,0.060),vec3(0.53,0.305,0.155),sat(terrain*0.92+0.11));
        ground+=vec3(0.045,0.026,0.012)*(grit-0.5);
        float aisleWidth=mix(0.050,0.012,sat((horizon-p.y)*1.7));
        float aisle=1.0-smoothstep(aisleWidth,aisleWidth+0.009,abs(p.x-0.18));
        ground=mix(ground,vec3(0.215,0.128,0.074),aisle*0.30);

        float panelD=hh3Box(v,vec2(0.344,0.203));
        float aa=max(0.0011,fwidth(panelD)*1.30);
        float outer=1.0-smoothstep(-aa,aa,panelD);
        float inner=1.0-smoothstep(-aa,aa,panelD+0.020);
        float bevel=clamp(outer-inner,0.0,1.0);
        float phase=t*0.17+cell.x*0.31+cell.y*0.19+hash*6.28318;

        vec3 panel=ground;
        if(outer>0.0){
        // Screen-space optical approximation: the mirror normal bisects sun and receiver rays.
        // A bounded, deterministic servo error makes the reflected beam breathe rather than pop.
        vec3 toSun=normalize(vec3(sunPos.x-p.x,sunPos.y-p.y,1.28));
        vec3 toReceiver=normalize(vec3((0.18-p.x)*0.66,0.48-horizon,0.94));
        vec3 servo=vec3(0.014*sin(phase*0.79),0.010*cos(phase*0.63),0.013*sin(phase*1.11));
        vec3 mirrorNormal=normalize(toSun+toReceiver+servo);
        vec3 reflected=reflect(-toSun,mirrorNormal);
        float alignment=pow(max(dot(reflected,toReceiver),0.0),42.0);
        vec3 viewDir=normalize(vec3(0.0,0.18,1.0));
        float fresnel=0.035+0.84*pow(1.0-sat(dot(mirrorNormal,viewDir)),5.0);
        float reflectedElevation=sat(0.36+0.38*reflected.y+0.18*reflected.x);
        vec3 reflectedSky=mix(vec3(0.035,0.105,0.16),vec3(0.55,0.69,0.73),reflectedElevation);
        vec3 glass=mix(vec3(0.014,0.046,0.072),reflectedSky,0.48+fresnel*0.44);
        float faceLight=sat(0.62+0.22*v.x-0.18*v.y+0.06*sin(phase*0.24));
        glass*=mix(0.84,1.43,faceLight);
        float broadGlint=pow(max(0.0,0.5+0.5*cos(phase+v.x*2.2-v.y*1.1)),16.0);
        float focusedGlint=alignment*(0.28+0.72*pow(max(0.0,0.5+0.5*cos(phase*0.72+v.x*2.7)),18.0));
        float streak=exp(-abs(v.x+v.y*0.48-0.05*sin(phase*0.7))*46.0);
        glass+=vec3(1.0,0.76,0.46)*(broadGlint*0.20+focusedGlint*1.02);
        vec2 glintPos=vec2(-0.15+0.11*sin(phase*0.82),0.06+0.05*cos(phase*0.71));
        float pointGlint=exp(-dot(v-glintPos,v-glintPos)*270.0);
        glass+=vec3(1.0,0.91,0.70)*pointGlint*(0.10+alignment*0.62);
        glass+=vec3(0.23,0.42,0.48)*streak*(0.08+fresnel*0.18);
        float scratch=noise2(v*46.0+cell*0.31)-0.5;
        glass+=vec3(0.025,0.044,0.050)*scratch*mix(0.3,1.0,sat(uQuality));

        // Frames, offset shadows and small gimbal supports make the array read as machinery.
        float shadowD=hh3Box(v-vec2(0.10,-0.105),vec2(0.352,0.211));
        float shadow=1.0-smoothstep(-aa,aa,shadowD);
        ground*=1.0-0.30*shadow*fade;
        float axle=seg(v,vec2(-0.25,-0.228),vec2(0.25,-0.228));
        float legL=seg(v,vec2(-0.22,-0.205),vec2(-0.235,-0.305));
        float legR=seg(v,vec2(0.22,-0.205),vec2(0.235,-0.305));
        float hardware=1.0-smoothstep(0.002,0.0055,min(axle,min(legL,legR)));
        float hardwareFade=smoothstep(0.72,2.4,depth)*fade;
        panel=mix(panel,vec3(0.042,0.052,0.057),outer);
        panel=mix(panel,glass,inner);
        panel+=vec3(0.29,0.19,0.105)*bevel;
        panel=mix(panel,vec3(0.11,0.12,0.115),hardware*hardwareFade*0.52);
        panel+=vec3(1.0,0.55,0.22)*alignment*exp(-abs(v.x+0.16*v.y)*13.0)*0.11;
        }
        c=mix(c,vec3(0.69,0.40,0.22),fade*0.035);
        c=mix(c,panel,fade);
    }

    // Receiver tower: tapered pylons, cross-bracing, catwalks and a broad solar crown.
    if(abs(p.x-0.18)<0.13 && p.y>0.11 && p.y<0.58){
    float towerBase=0.132;
    float towerTop=0.505;
    float towerY=sat((p.y-towerBase)/(towerTop-towerBase));
    float towerWidth=mix(0.044,0.016,towerY);
    float shaftD=max(abs(p.x-0.18)-towerWidth,max(towerBase-p.y,p.y-towerTop));
    float towerAA=max(0.0011,fwidth(shaftD)*1.25);
    float shaft=1.0-smoothstep(-towerAA,towerAA,shaftD);
    vec3 steel=mix(vec3(0.032,0.044,0.052),vec3(0.13,0.14,0.13),towerY);
    c=mix(c,steel,shaft);
    float legL=seg(p,vec2(0.128,0.14),vec2(0.165,0.47));
    float legR=seg(p,vec2(0.232,0.14),vec2(0.195,0.47));
    float brace1=seg(p,vec2(0.133,0.205),vec2(0.227,0.285));
    float brace2=seg(p,vec2(0.227,0.205),vec2(0.133,0.285));
    float brace3=seg(p,vec2(0.145,0.325),vec2(0.215,0.405));
    float brace4=seg(p,vec2(0.215,0.325),vec2(0.145,0.405));
    float brace5=seg(p,vec2(0.157,0.435),vec2(0.203,0.47));
    float truss=1.0-smoothstep(0.0012,0.0030,min(min(legL,legR),min(min(brace1,brace2),min(min(brace3,brace4),brace5))));
    c=mix(c,vec3(0.31,0.245,0.17),truss*0.98);
    float crossbar=1.0-smoothstep(0.0015,0.0035,abs(mod(p.y-0.16,0.060)-0.030));
    crossbar*=step(0.15,p.y)*step(p.y,0.47)*step(abs(p.x-0.18),0.044);
    c=mix(c,vec3(0.28,0.225,0.16),crossbar*0.88);
    float catwalkD=hh3Box(p-vec2(0.18,0.467),vec2(0.065,0.007));
    float catwalk=1.0-smoothstep(-0.0018,0.0025,catwalkD);
    c=mix(c,vec3(0.17,0.15,0.12),catwalk);
    float baseD=hh3Box(p-vec2(0.18,0.137),vec2(0.075,0.011));
    c=mix(c,vec3(0.14,0.12,0.10),1.0-smoothstep(-0.0018,0.0025,baseD));

    }

    // Receiver crown: concentric refractory rings, radial ribs and a contained hot aperture.
    if(abs(p.x-0.18)<0.075 && abs(p.y-0.518)<0.08){
    vec2 receiverPos=vec2(0.18,0.518);
    vec2 rp=(p-receiverPos)*vec2(1.0,1.20);
    float receiverR=length(rp);
    float angle=atan(rp.y,rp.x);
    float housing=1.0-smoothstep(0.050,0.056,receiverR);
    float outerRing=1.0-smoothstep(0.0020,0.0042,abs(receiverR-0.049));
    float innerRing=1.0-smoothstep(0.0020,0.0040,abs(receiverR-0.030));
    float ribPattern=1.0-smoothstep(0.0015,0.0045,abs(sin(angle*10.0+0.12*sin(t*0.22))));
    float ribs=ribPattern*step(0.031,receiverR)*step(receiverR,0.047);
    float aperture=1.0-smoothstep(0.019,0.024,receiverR);
    float thermal=exp(-receiverR*31.0)*(0.70+0.055*sin(t*1.25));
    float heatRipple=(0.5+0.5*sin(p.y*188.0-t*2.0))*heatZone;
    c+=vec3(1.0,0.30,0.075)*thermal*0.62;
    c+=vec3(1.0,0.47,0.18)*heatRipple*0.028;
    c=mix(c,vec3(0.105,0.12,0.12),housing);
    c=mix(c,vec3(0.57,0.37,0.19),outerRing);
    c=mix(c,vec3(0.90,0.66,0.33),ribs*0.72);
    c=mix(c,vec3(0.96,0.72,0.38),innerRing);
    c=mix(c,vec3(1.0,0.94,0.74),aperture);
    c+=vec3(1.0,0.45,0.12)*exp(-receiverR*88.0)*0.19;

    }

    // A restrained desert grain and warm shoulder preserve contrast in both quality tiers.
    float grain=noise2(pixel*0.37+vec2(t*0.022,0.0))-0.5;
    c+=grain*mix(0.0035,0.0075,sat(uQuality));
    c=pow(max(c,vec3(0.0)),vec3(0.93));
    color=vec4(clamp(c,0.0,1.0),1.0);
}
