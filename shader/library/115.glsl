vec2 ngMul(vec2 a, vec2 b) {
    return vec2(a.x*b.x - a.y*b.y, a.x*b.y + a.y*b.x);
}
vec2 ngDiv(vec2 a, vec2 b) {
    return ngMul(a, vec2(b.x, -b.y)) / max(dot(b, b), 1.0e-5);
}

void mainImage(out vec4 color, in vec2 pixel) {
    vec2 p = uvp(pixel);
    float t = uTime * 0.19;
    float domainTurn = 0.12 * sin(uTime * 0.15);
    float growth = 1.0 + 0.012 * sin(uTime * 0.23);
    float phase = t + 0.025 * sin(uTime * 0.11);
    float targetRadius = 1.0 + 0.018 * sin(uTime * 0.17);
    vec2 target = targetRadius * vec2(cos(phase), sin(phase));
    vec2 z = rot(domainTurn) * p * (1.2 * growth);

    float iter = 0.0;
    float residual2 = 1.0;
    float orbitTrap = 10.0;
    for (int i = 0; i < 36; ++i) {
        if (i >= 28 && uQuality < 0.5) break;
        vec2 z2 = ngMul(z, z);
        vec2 z4 = ngMul(z2, z2);
        vec2 f = ngMul(z4, z) - target;
        residual2 = dot(f, f);
        float zRadius2 = dot(z, z);
        orbitTrap = min(orbitTrap, abs(zRadius2 - 0.5184));
        if (residual2 < 1.0e-6) break;
        z -= ngDiv(f, 5.0 * z4);
        iter += 1.0;
        if (dot(z, z) > 1.0e5) break;
    }

    float phaseRoot = atan(target.y, target.x);
    float angle = atan(z.y, z.x) - phaseRoot / 5.0;
    float rootId = mod(floor(angle / (2.0 * PI / 5.0) + 0.5), 5.0);
    float rootAngle = (phaseRoot + 2.0 * PI * rootId) / 5.0;
    float rootScale = (1.0 + 0.2 * (targetRadius - 1.0)) / (1.2 * growth);
    vec2 rootPoint = rot(-domainTurn) * vec2(cos(rootAngle), sin(rootAngle)) * rootScale;

    float smoothIter = iter + clamp(log(max(residual2, 1.0e-12) / 1.0e-6) * 0.085, -1.0, 1.0);
    vec3 rootColor = 0.49 + 0.37 * cos(rootId * 2.0 * PI / 5.0 + vec3(0.1, 2.2, 4.4));
    rootColor = mix(rootColor, vec3(0.12, 0.17, 0.20), 0.10);

    float bands = 0.5 + 0.5 * cos(smoothIter * 1.9 + rootId * 0.12);
    float reliefHeight = exp(-max(0.0, smoothIter) * 0.075) + 0.15 * bands;
    vec2 heightGradient = vec2(dFdx(reliefHeight), dFdy(reliefHeight));
    vec3 surfaceNormal = normalize(vec3(-heightGradient * 68.0, 1.0));
    vec3 lightDirection = normalize(vec3(-0.48, 0.56, 0.72));
    float relief = 0.58 + 0.42 * max(dot(surfaceNormal, lightDirection), 0.0);
    float ridgeLight = smoothstep(0.018, 0.16, length(heightGradient));
    float drift = uTime * 0.012;
    float vein = exp(-abs(fract(smoothIter * 0.29 + drift) - 0.5) * 16.0);
    float fineVein = exp(-abs(fract(smoothIter * 0.51 + 0.035 * angle - drift * 0.7) - 0.5) * 22.0);
    vec2 rootDelta = p - rootPoint;
    float rootRadius2 = dot(rootDelta, rootDelta);
    float rootGlow = 1.0 - smoothstep(0.0, 0.34, rootRadius2);
    float rootHalo = 1.0 - smoothstep(0.0008, 0.0045, abs(rootRadius2 - 0.0169));
    float centralSeed = 1.0 - smoothstep(0.0, 0.22, dot(p, p));
    float trapGlow = 1.0 - smoothstep(0.0, 0.20, orbitTrap);

    vec3 ink = vec3(0.010, 0.016, 0.032);
    vec3 c = rootColor * (0.40 + 0.43 * exp(-max(0.0, smoothIter) * 0.065) + 0.12 * bands);
    c *= relief;
    c *= 0.95 + 0.05 * sin(uTime * 0.34 + smoothIter * 0.11);
    c += rootColor * rootGlow * 0.12;
    c += vec3(0.98, 0.72, 0.41) * vein * 0.16;
    c += vec3(0.61, 0.80, 0.94) * fineVein * 0.045;
    c += vec3(1.00, 0.80, 0.50) * rootHalo * 0.08;
    c += vec3(0.97, 0.60, 0.28) * centralSeed * 0.11;
    c += vec3(1.00, 0.76, 0.46) * ridgeLight * 0.12;
    c += rootColor * trapGlow * 0.04;
    float unresolved = smoothstep(21.0, mix(28.0, 36.0, uQuality), iter);
    c = mix(c, ink + vec3(0.012, 0.022, 0.042), unresolved * 0.70);
    float vignette = 1.0 - 0.18 * smoothstep(0.3025, 4.41, dot(p, p));
    c *= vignette;
    c = c / (1.0 + c * 0.24);
    color = vec4(clamp(c, 0.0, 1.0), 1.0);
}
