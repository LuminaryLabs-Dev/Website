vec2 cProduct(vec2 a, vec2 b) {
    return vec2(a.x*b.x-a.y*b.y, a.x*b.y+a.y*b.x);
}

vec2 cConjugate(vec2 z) {
    return vec2(z.x,-z.y);
}

vec3 basinPalette(float phase) {
    float wave = 0.5 + 0.5*cos(phase);
    vec3 abyssBlue = vec3(0.026,0.105,0.160);
    vec3 oxidizedCopper = vec3(0.52,0.265,0.115);
    vec3 antiqueGold = vec3(0.96,0.705,0.405);
    vec3 color = mix(abyssBlue,oxidizedCopper,smoothstep(0.18,0.82,wave));
    return mix(color,antiqueGold,pow(wave,12.0)*0.32);
}

void mainImage(out vec4 color, in vec2 pixel) {
    vec2 p = uvp(pixel);
    float t = uTime;
    float cycle = t*0.13;
    float aspect = uResolution.x/max(1.0,uResolution.y);
    vec2 aspectFix = vec2(max(1.0,1.0/max(0.55,aspect)),1.0);
    float scale = 1.95 + 0.10*cos(cycle);
    vec2 center = vec2(-0.278 + 0.025*sin(cycle),0.014 + 0.018*cos(cycle));
    vec2 c = p*aspectFix*scale + center;

    vec2 z = vec2(0.0);
    vec2 da = vec2(0.0);
    vec2 db = vec2(0.0);
    float lineTrap = 4.0;
    float ringTrap = 4.0;
    float escapedAt = 0.0;
    float radius2 = 0.0;
    int limit = uQuality > 0.5 ? 288 : 160;
    bool escaped = false;

    for (int i=0; i<288; i++) {
        if (i>=limit) break;
        vec2 zBar = cConjugate(z);
        vec2 nextA = vec2(1.0,0.0) + 2.0*cProduct(zBar,cConjugate(db));
        vec2 nextB = 2.0*cProduct(zBar,cConjugate(da));
        da = nextA;
        db = nextB;
        z = cProduct(zBar,zBar) + c;
        radius2 = dot(z,z);

        float radius = sqrt(max(radius2,0.0));
        float triad = min(abs(z.y),min(abs(0.8660254*z.x+0.5*z.y),abs(0.8660254*z.x-0.5*z.y)));
        lineTrap = min(lineTrap,triad);
        ringTrap = min(ringTrap,abs(radius-0.92));
        escapedAt = float(i);
        if (radius2>100.0) { escaped=true; break; }
    }

    vec3 background = vec3(0.003,0.008,0.016);
    vec3 result = background;
    if (escaped) {
        float radius = sqrt(max(radius2,100.0001));
        float smoothIter = escapedAt + 1.0 - log2(max(0.0001,log2(radius)));
        float angle = atan(z.y,z.x);
        float derivative = length(da)+length(db);
        float distanceEstimate = 0.5*radius*log(radius)/max(derivative,0.00001);
        float phase = smoothIter*0.68 + angle*0.17 + 0.06*sin(cycle);
        vec3 strata = basinPalette(phase);
        float reach = exp(-1.16*max(0.0,length(c)-1.02));
        float proximity = exp(-distanceEstimate*1.85);
        float contourCoord = log2(max(distanceEstimate,0.00006)) + 0.045*sin(cycle);
        float contourWidth = max(fwidth(contourCoord),0.004);
        float contour = 1.0-smoothstep(0.026,0.026+contourWidth,abs(fract(contourCoord*1.38)-0.5));
        float rim = exp(-distanceEstimate*108.0);
        float halo = exp(-distanceEstimate*7.0);
        float orbitFilament = exp(-lineTrap*17.0);
        result += strata*reach*(0.19+0.10*proximity);
        result += vec3(0.026,0.155,0.235)*halo*0.23;
        result += vec3(1.0,0.71,0.39)*rim*0.62;
        result += vec3(0.075,0.255,0.315)*contour*reach*0.17;
        result += vec3(0.18,0.35,0.39)*orbitFilament*reach*0.055;
    } else {
        float logLine = log(max(lineTrap,0.00010));
        float logRing = log(max(ringTrap,0.00010));
        float strata = 0.5+0.5*cos(5.15*logLine+1.75*logRing+1.25*length(c));
        float filigree = exp(-lineTrap*22.0);
        float annulus = exp(-ringTrap*12.0);
        result += vec3(0.024,0.112,0.143)*filigree*(0.38+0.62*strata);
        result += vec3(0.028,0.082,0.103)*annulus*(0.28+0.72*(1.0-strata));
        result += vec3(0.008,0.030,0.042)*strata;
    }

    float focal = exp(-dot(p-vec2(-0.07,0.0),p-vec2(-0.07,0.0))*0.24);
    result += vec3(0.004,0.018,0.026)*focal;
    float vignette = 0.87+0.13*pow(sat(1.0-dot(p,p)*0.095),1.3);
    result *= vignette;
    color = vec4(clamp(result,0.0,1.0),1.0);
}
