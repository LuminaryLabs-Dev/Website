vec3 thinFilmSpectrum(float thicknessNm, float viewCos) {
    const float silicaIOR = 1.38;
    float sinFilm2 = (1.0 - viewCos * viewCos) / (silicaIOR * silicaIOR);
    float cosFilm = sqrt(max(0.035, 1.0 - sinFilm2));
    vec3 wavelengthNm = vec3(650.0, 535.0, 460.0);
    vec3 phase = 4.0 * PI * silicaIOR * thicknessNm * cosFilm / wavelengthNm;
    return 0.5 + 0.5 * cos(phase + vec3(0.12, 2.18, 4.23));
}

vec3 opalPalette(float h) {
    vec3 bands = 0.5 + 0.5 * cos(6.2831853 * (h + vec3(0.015, 0.335, 0.665)));
    return pow(max(bands, vec3(0.0)), vec3(1.12));
}

vec3 material(vec3 p, vec3 n, vec3 v) {
    float viewCos = sat(dot(n, v));
    float grazing = pow(1.0 - viewCos, 2.0);

    float warp = fb3(p * 2.9 + vec3(1.8, 3.4, 0.6));
    float cloud = fb3(p * 5.0 + vec3(warp * 1.35, -warp * 0.7, warp));
    float platelets = fb3(p * 10.8 + vec3(3.2, 1.4, 4.7) + warp * 1.15);
    float fireMask = smoothstep(0.385, 0.705, platelets + 0.085 * sin(cloud * 13.0));
    float bodyMask = smoothstep(0.18, 0.86, cloud);

    vec3 lamellarAxis = normalize(vec3(0.71, 0.24, -0.66));
    float lamellarPhase = dot(p, lamellarAxis) * 31.0 + warp * 11.0 + cloud * 7.0 + uTime * 0.075;
    float lamella = sin(lamellarPhase);
    float seam = pow(1.0 - abs(lamella), 10.0);
    float thicknessNm = 185.0 + 285.0 * cloud + 52.0 * lamella + 34.0 * warp;

    vec3 filmA = thinFilmSpectrum(thicknessNm, viewCos);
    vec3 filmB = thinFilmSpectrum(thicknessNm * 0.71 + 96.0, viewCos);
    vec3 interference = mix(filmA, filmB, 0.22 + 0.20 * fireMask);
    float latticePhase = dot(p, normalize(vec3(-0.38, 0.86, 0.34))) * 25.0 + warp * 6.0 + uTime * 0.075;
    vec3 diffraction = 0.5 + 0.5 * cos(vec3(latticePhase, latticePhase * 1.17 + 1.8, latticePhase * 1.39 + 3.1));
    vec3 spectral = mix(interference, diffraction, 0.26);

    vec3 fireColor = opalPalette(0.10 + cloud * 0.76 + lamella * 0.035 + uTime * 0.014);
    float amberFire = smoothstep(0.58, 0.83, cloud + 0.22 * platelets + 0.10 * lamella);
    float roseFire = smoothstep(0.64, 0.88, platelets + 0.12 * cloud);
    fireColor = mix(fireColor, vec3(0.98, 0.49, 0.19), amberFire * 0.30);
    fireColor = mix(fireColor, vec3(0.88, 0.25, 0.62), roseFire * 0.16);
    vec3 deepBody = mix(vec3(0.012, 0.040, 0.082), vec3(0.055, 0.19, 0.24), bodyMask * 0.72);
    vec3 playOfColor = mix(fireColor, spectral, 0.38 + 0.20 * grazing);
    vec3 base = mix(deepBody, playOfColor, 0.38 + 0.52 * fireMask);
    base = mix(base, spectral, 0.22 * grazing);
    base = clamp(base * 1.16, 0.0, 0.96);

    vec3 tangent = lamellarAxis - n * dot(n, lamellarAxis);
    vec3 microNormal = normalize(n + tangent * cos(lamellarPhase) * 0.019);
    float microGrain = noise3(p * 28.0);
    float rough = 0.115 + 0.12 * microGrain + 0.045 * (1.0 - fireMask);
    vec3 lit = studio(base, 0.012, rough, microNormal, v);

    float crystalHash = h3(floor(p * 52.0) + vec3(13.0, 5.0, 2.0));
    float glint = smoothstep(0.976, 0.998, crystalHash) * (0.25 + 0.75 * fireMask);
    vec3 glintColor = mix(vec3(0.28, 0.82, 0.96), vec3(1.0, 0.52, 0.79), fract(cloud * 4.7));
    vec3 subsurface = fireColor * (0.025 + 0.13 * grazing) * (0.35 + 0.65 * bodyMask);
    vec3 nacreLines = spectral * (0.014 + 0.040 * seam) * (0.30 + 0.70 * fireMask);
    vec3 sparkle = glintColor * glint * 0.28;
    return lit * 0.76 + subsurface + nacreLines + sparkle;
}

void mainImage(out vec4 color, in vec2 px) {
    vec2 q = uvp(px);
    vec3 ro = vec3(0.0, 0.0, 3.5);
    vec3 rd = normalize(vec3(q, -2.6));
    float t = sphereHit(ro, rd, 1.0);

    float radial = dot(q * vec2(0.72, 0.84), q * vec2(0.72, 0.84));
    vec3 bg = mix(vec3(0.005, 0.009, 0.019), vec3(0.021, 0.033, 0.060), exp(-radial * 0.60));
    bg += vec3(0.014, 0.027, 0.050) * exp(-dot(q - vec2(0.0, 0.08), q - vec2(0.0, 0.08)) * 2.05);
    float softShadow = exp(-q.x * q.x * 2.0 - (q.y + 0.93) * (q.y + 0.93) * 18.0);
    bg *= 1.0 - 0.14 * softShadow;

    vec3 c = bg;
    if (t > 0.0) {
        vec3 p = ro + rd * t;
        vec3 n = normalize(p);
        vec3 obj = p;
        obj.xz = rot(uTime * 0.12) * obj.xz;
        obj.yz = rot(uTime * 0.038) * obj.yz;
        c = material(obj, n, -rd);
    }
    color = vec4(tone(c), 1.0);
}
