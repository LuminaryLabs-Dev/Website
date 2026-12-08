// Raku Vessel: hollow lathed ceramic, copper-teal raku glaze, and fired crackle.
float vesselRadius(float y) {
    float belly = .17 + .315 * exp(-pow((y + .27) * 2.8, 2.0));
    float shoulder = .105 * exp(-pow((y - .32) * 3.8, 2.0));
    float neck = .040 * exp(-pow((y - .61) * 13.0, 2.0));
    float foot = .032 * exp(-pow((y + .685) * 34.0, 2.0));
    float lip = .058 * exp(-pow((y - .715) * 42.0, 2.0));
    return belly + shoulder - neck + foot + lip;
}

float vesselInnerRadius(float y) {
    float cavity = smoothstep(-.52, -.405, y);
    float inner = vesselRadius(y) - (.058 + .012 * exp(-pow((y + .08) * 2.0, 2.0)));
    return max(0.0, inner) * cavity;
}

float vesselField(vec3 p) {
    float r = length(p.xz);
    float shell = max(r - vesselRadius(p.y), vesselInnerRadius(p.y) - r);
    return max(shell, max(-.735 - p.y, p.y - .755));
}

float pedestalField(vec3 p) {
    vec3 q = p;
    q.y += .785;
    vec2 d = vec2(length(q.xz) - .355, abs(q.y) - .050);
    return min(max(d.x, d.y), 0.0) + length(max(d, 0.0)) - .008;
}

float sceneField(vec3 p, out float materialId) {
    float vessel = vesselField(p);
    float pedestal = pedestalField(p);
    materialId = pedestal < vessel ? 1.0 : 0.0;
    return min(vessel, pedestal);
}

float traceScene(vec3 ro, vec3 rd, out vec3 hit, out float materialId) {
    float t = 0.0;
    hit = ro;
    materialId = 0.0;
    for (int i = 0; i < 88; ++i) {
        if (float(i) >= mix(54.0, 88.0, clamp(uQuality, 0.0, 1.0))) break;
        vec3 p = ro + rd * t;
        float id;
        float d = sceneField(p, id);
        hit = p;
        materialId = id;
        if (d < .00125) return t;
        t += max(d * .69, .0017);
        if (t > 6.4) break;
    }
    return -1.0;
}

vec3 sceneNormal(vec3 p) {
    const float e = .0015;
    float id;
    float xp = sceneField(p + vec3(e, 0.0, 0.0), id);
    float xm = sceneField(p - vec3(e, 0.0, 0.0), id);
    float yp = sceneField(p + vec3(0.0, e, 0.0), id);
    float ym = sceneField(p - vec3(0.0, e, 0.0), id);
    float zp = sceneField(p + vec3(0.0, 0.0, e), id);
    float zm = sceneField(p - vec3(0.0, 0.0, e), id);
    vec3 gradient = vec3(xp - xm, yp - ym, zp - zm);
    return gradient * inversesqrt(max(dot(gradient, gradient), 1e-8));
}

float crackleEdge(vec2 x) {
    vec2 cell = floor(x);
    vec2 f = fract(x);
    float first = 10.0;
    float second = 10.0;
    for (int y = -1; y <= 1; ++y) {
        for (int xoff = -1; xoff <= 1; ++xoff) {
            vec2 g = vec2(float(xoff), float(y));
            vec2 id = cell + g;
            vec2 jitter = vec2(h2(id + vec2(2.7, 9.1)), h2(id + vec2(17.3, 41.7)));
            vec2 delta = g + .10 + .80 * jitter - f;
            float d = dot(delta, delta);
            if (d < first) { second = first; first = d; }
            else if (d < second) second = d;
        }
    }
    return sqrt(second) - sqrt(first);
}

vec3 rakuMaterial(vec3 p, vec3 n, vec3 v) {
    float angle = atan(p.z, abs(p.x) < .00001 ? .00001 : p.x);
    vec2 uv = vec2(angle * 1.95, p.y * 3.7);
    float drift = uTime * .008;
    float broad = fb(uv * 1.00 + vec2(drift, -drift * .42));
    float mid = fb(uv * 1.72 + vec2(4.2, -2.7) + broad * .31);
    float warp = fb(uv * 1.55 + vec2(13.1, 4.7));
    float oxidation = fb(uv * .78 + vec2(8.0, 3.0));

    vec2 crackUv = uv * vec2(3.15, 3.85) + .66 * vec2(
        fb(uv * 1.85 + vec2(3.1, 8.2)),
        fb(uv * 2.05 + vec2(19.3, 7.1))
    );
    float edge = crackleEdge(crackUv);
    float fineEdge = crackleEdge(crackUv * 1.85 + vec2(7.3, 2.1));
    float cracks = max(1.0 - smoothstep(.015, .045, edge),
                       (1.0 - smoothstep(.012, .034, fineEdge)) * .18);
    float crackRim = smoothstep(.050, .135, edge) * (1.0 - smoothstep(.135, .24, edge));

    float tealPool = smoothstep(.27, .64, broad + .11 * mid);
    float copperPool = smoothstep(.34, .66, mid + .16 * broad);
    float carbon = smoothstep(.43, .69, oxidation + .15 * warp);
    vec3 teal = mix(vec3(.008, .026, .024), vec3(.025, .235, .195), tealPool);
    vec3 copper = mix(vec3(.15, .034, .012), vec3(.57, .19, .047), copperPool);
    vec3 base = mix(teal, copper, .76 * copperPool);
    base = mix(base, vec3(.006, .009, .009), carbon * .84);

    float grazing = 1.0 - sat(dot(n, v));
    vec3 spectral = .5 + .5 * cos(6.28318 * (broad * .16 + grazing * .20 + vec3(.0, .34, .68)));
    base = mix(base, base * .70 + spectral * .15, .09 + .15 * grazing);
    base = mix(base, vec3(.005, .008, .007), cracks * .92);
    base += vec3(.47, .27, .105) * crackRim * .12;

    float throwing = sin(p.y * 90.0 + warp * 3.8);
    float wheelRings = smoothstep(.93, .998, abs(throwing));
    base *= .965 + .035 * wheelRings;
    float pores = noise2(uv * 61.0);
    base *= .965 + .055 * pores;

    float lip = exp(-pow((p.y - .724) * 76.0, 2.0));
    float foot = exp(-pow((p.y + .688) * 84.0, 2.0));
    base = mix(base, vec3(.31, .105, .028), .40 * lip + .20 * foot);

    float rough = clamp(.235 + .14 * (1.0 - broad) + .065 * carbon + .035 * pores, .19, .47);
    float metallic = .025 + .12 * copperPool * (1.0 - carbon);
    vec3 lit = studio(base, metallic, rough, n, v) * .84;
    float fleck = smoothstep(.989, .999, h2(floor(uv * 52.0)));
    vec3 fleckColor = mix(vec3(.075, .32, .255), vec3(.68, .29, .075), copperPool);
    lit += fleckColor * fleck * (1.0 - rough) * .07;
    lit += base * pow(grazing, 3.0) * .05;
    return lit;
}

vec3 pedestalMaterial(vec3 p, vec3 n, vec3 v) {
    float grain = fb(p.xz * 22.0 + vec2(2.0, 5.0));
    float band = exp(-pow((p.y + .785) * 90.0, 2.0));
    vec3 base = mix(vec3(.010, .013, .015), vec3(.052, .033, .022), grain * .72);
    base = mix(base, vec3(.30, .105, .030), band * .65);
    return studio(base, .12, .31 + .10 * grain, n, v) * .82;
}

vec3 studioBackdrop(vec2 p) {
    float radial = dot(p * vec2(.72, .88), p * vec2(.72, .88));
    vec3 bg = mix(vec3(.006, .009, .013), vec3(.068, .049, .038), exp(-radial * .70));
    bg += vec3(.018, .027, .026) * exp(-dot(p - vec2(-.22, .25), p - vec2(-.22, .25)) * 1.6);
    float halo = exp(-dot(p - vec2(.05, .12), p - vec2(.05, .12)) * 1.25);
    bg += vec3(.012, .014, .012) * halo;
    float grounding = exp(-p.x * p.x * 2.3 - pow((p.y + .76) / .085, 2.0));
    bg *= 1.0 - .22 * grounding;
    bg += vec3(.010, .007, .004) * grounding;
    float vignette = 1.0 - smoothstep(.16, 1.72, length(p * vec2(.58, .82)));
    return bg * (.74 + .26 * vignette);
}

void mainImage(out vec4 color, in vec2 pixel) {
    vec2 q = uvp(pixel);
    float aspect = uResolution.x / uResolution.y;
    q.y *= min(1.0, aspect);

    vec3 ro = vec3(0.0, .98, 3.55);
    vec3 rd = normalize(vec3(q.x * .82, q.y - .72, -2.85));
    float orbit = uTime * .028;
    ro.xz = rot(orbit) * ro.xz;
    rd.xz = rot(orbit) * rd.xz;

    vec3 hit;
    float materialId;
    float t = traceScene(ro, rd, hit, materialId);
    vec3 c = studioBackdrop(q);
    if (t > 0.0) {
        vec3 n = sceneNormal(hit);
        c = materialId > .5 ? pedestalMaterial(hit, n, -rd) : rakuMaterial(hit, n, -rd);
    }
    color = vec4(tone(c), 1.0);
}
