// A museum-lit ammonite cross section with nacreous chambers and a living mineral glint.
void mainImage(out vec4 color, in vec2 pixel) {
    float t = uTime;
    vec2 p = uvp(pixel);
    vec2 q = rot(0.0065 * sin(t * 0.12)) * p;
    float r = length(q);
    float a = atan(q.y, q.x);
    float logR = log(max(r, 0.028));
    float minDim = max(1.0, min(uResolution.x, uResolution.y));
    float aa = max(fwidth(r), 1.0 / minDim);

    // A gently irregular shell margin encloses the logarithmically expanding whorl.
    float spiralPhase = 4.68 * logR - a;
    float shellEdge = 0.828
        + 0.011 * sin(3.0 * a + 0.18 * sin(2.0 * a))
        + 0.004 * sin(7.0 * a + 0.32 * sin(spiralPhase))
        + 0.0015 * sin(15.0 * a + 0.45 * spiralPhase);
    float shellMask = 1.0 - smoothstep(shellEdge - aa, shellEdge + aa, r);
    float specimenMask = shellMask * smoothstep(0.026, 0.064, r);

    // Folded septal sutures create chambers with fine ammonitic saddle structure.
    float suturePhase = 8.82 * a + 3.86 * logR;
    suturePhase += 0.235 * sin(2.0 * suturePhase + 1.02 * spiralPhase);
    suturePhase += 0.086 * sin(4.0 * suturePhase - 1.95 * spiralPhase);
    suturePhase += 0.027 * sin(7.0 * suturePhase + 3.0 * spiralPhase);
    float sutureDistance = abs(sin(suturePhase));
    float sutureAA = max(18.0 / (minDim * max(r, 0.075)), 0.0019);
    float septa = (1.0 - smoothstep(sutureAA * 0.80, sutureAA * 2.0, sutureDistance))
        * smoothstep(0.065, 0.205, r);
    float septaLip = (1.0 - smoothstep(sutureAA * 1.9, sutureAA * 4.0, abs(sin(suturePhase + 0.12))))
        * smoothstep(0.07, 0.22, r);
    float frillPhase = 2.0 * suturePhase + 0.72 * spiralPhase
        + 0.20 * sin(3.0 * suturePhase + 1.15 * spiralPhase);
    float suturalFrill = 1.0 - smoothstep(0.11, 0.25, abs(sin(frillPhase)));
    suturalFrill *= smoothstep(0.18, 0.42, r) * (1.0 - smoothstep(0.72, 0.84, r));
    float chamber = 0.5 + 0.5 * cos(suturePhase);

    // The body chamber opens into a smooth aperture, leaving the phragmocone intact.
    float apertureAngle = abs(atan(sin(a + 0.70), cos(a + 0.70)));
    float apertureSector = 1.0 - smoothstep(0.43, 1.02, apertureAngle);
    float bodyChamber = smoothstep(0.48, 0.62, r) * apertureSector;
    septa *= 1.0 - bodyChamber * 0.95;
    septaLip *= 1.0 - bodyChamber * 0.88;
    suturalFrill *= 1.0 - bodyChamber;
    chamber = mix(chamber, 0.84, bodyChamber * 0.82);

    // Growth increments follow the whorl; the outer ribbing is deliberately restrained.
    float spiralDistance = abs(sin(spiralPhase * 0.5));
    float spiralAA = max(11.0 / (minDim * max(r, 0.075)), 0.0020);
    float spiralGroove = 1.0 - smoothstep(spiralAA * 0.72, spiralAA * 1.85, spiralDistance);
    float spiralRim = 1.0 - smoothstep(spiralAA * 1.9, spiralAA * 4.1, abs(sin(spiralPhase * 0.5 + 0.13)));

    // Reuse the broad mineral field; high quality adds only one fine-grain sample.
    float marble = fb(q * 5.25 + vec2(0.25, -0.35));
    float veinNoise = noise2(q * 12.5 + vec2(5.8, -2.6));
    float veinField = 0.72 * marble + 0.28 * veinNoise;
    float grain = noise2(q * 22.0 + vec2(4.7, -8.1));
    if (uQuality > 0.5) grain = 0.68 * grain + 0.32 * noise2(q * 46.0 + vec2(13.1, -4.2));
    float crystalField = noise2(q * 17.5 + vec2(7.3, 2.8));
    float crystalPockets = smoothstep(0.82, 0.96, crystalField) * (0.20 + 0.80 * chamber);
    float calciteVeins = 1.0 - smoothstep(0.032, 0.105, abs(veinField - 0.49 + 0.03 * sin(spiralPhase * 1.5)));
    float growthWave = 0.5 + 0.5 * sin(spiralPhase * 32.0 + 0.72 * (grain - 0.5));
    float growthRidge = 1.0 - smoothstep(0.93, 0.993, growthWave);
    float outerRibWave = 0.5 + 0.5 * sin(a * 60.0 + 2.25 * logR + 0.30 * sin(spiralPhase));
    float outerRib = (1.0 - smoothstep(0.90, 0.985, outerRibWave)) * smoothstep(0.69, 0.79, r);

    // Deep marine-black matrix and a restrained sediment halo frame the specimen.
    vec3 background = mix(vec3(0.007, 0.014, 0.017), vec3(0.025, 0.037, 0.037),
        0.38 + 0.30 * noise2(p * 3.0));
    float vignette = 1.0 - smoothstep(0.48, 1.62, length(p));
    background *= 0.76 + 0.24 * vignette;
    float halo = exp(-pow((r - 0.902) * 30.0, 2.0));
    background += vec3(0.030, 0.043, 0.039) * halo;
    float sedimentNoise = noise2(p * 5.6 + vec2(0.0, t * 0.0012));
    float sedimentStrata = 0.5 + 0.5 * sin(p.y * 39.0 + p.x * 7.0 + 1.7 * sedimentNoise);
    background += vec3(0.006, 0.009, 0.008) * sedimentStrata * (1.0 - shellMask);

    // Honey aragonite grades into old umber, pale calcite and sparse opalescence.
    vec3 umber = vec3(0.105, 0.062, 0.038);
    vec3 amber = vec3(0.43, 0.265, 0.132);
    vec3 honey = vec3(0.73, 0.525, 0.305);
    vec3 calcite = vec3(0.92, 0.84, 0.69);
    vec3 mineral = mix(umber, amber, smoothstep(0.12, 0.78, marble));
    mineral = mix(mineral, honey, smoothstep(0.34, 0.83, marble) * 0.53);
    mineral = mix(mineral, calcite, smoothstep(0.70, 0.94, veinField) * 0.18);
    mineral *= mix(0.72, 1.17, chamber);
    mineral = mix(mineral, vec3(0.63, 0.51, 0.36), bodyChamber * 0.24);
    mineral = mix(mineral, vec3(0.27, 0.41, 0.40), calciteVeins * 0.14);

    // Thin-film interference appears only in mineral pockets, not across the whole shell.
    float filmPhase = 6.2831853 * (1.55 * marble + 0.56 * chamber
        + 0.10 * sin(spiralPhase * 0.65) + t * 0.018);
    vec3 film = 0.5 + 0.5 * cos(filmPhase + vec3(0.10, 2.18, 4.22));
    vec3 opal = mix(vec3(0.30, 0.43, 0.40), vec3(0.42, 0.49, 0.60), film.b);
    mineral = mix(mineral, opal, crystalPockets * 0.22);
    mineral += vec3(0.12, 0.15, 0.14) * crystalPockets * smoothstep(0.80, 0.97, grain) * 0.14;

    // Chamber occlusion and layered ridges give the section a carved mineral relief.
    mineral *= 1.0 - septa * 0.52;
    mineral += vec3(0.30, 0.21, 0.12) * septaLip * 0.23;
    mineral *= 1.0 - suturalFrill * 0.12;
    mineral *= 1.0 - spiralGroove * 0.49;
    mineral += vec3(0.33, 0.24, 0.14) * spiralRim * 0.23;
    mineral += vec3(0.15, 0.11, 0.065) * growthRidge * 0.105;
    mineral += vec3(0.10, 0.075, 0.045) * outerRib * 0.085;
    mineral += vec3(0.17, 0.13, 0.085) * calciteVeins * 0.11;
    mineral += vec3(0.010, 0.007, 0.005) * (grain - 0.5);

    // A dark umbilical pit is ringed by a polished inner whorl.
    float umbilicus = 1.0 - smoothstep(0.038, 0.071, r);
    float innerWhorl = exp(-pow((r - 0.078) / 0.014, 2.0));
    mineral = mix(mineral, vec3(0.040, 0.027, 0.018), umbilicus * 0.94);
    mineral += vec3(0.31, 0.22, 0.13) * innerWhorl * 0.25;

    // The siphuncle follows the ventral edge of the chamber series.
    float siphuncleRadius = shellEdge - 0.086 - 0.009 * sin(a * 3.0 + spiralPhase);
    float siphuncle = exp(-pow((r - siphuncleRadius) / 0.0065, 2.0)) * apertureSector;
    float siphuncleLip = exp(-pow((r - (siphuncleRadius + 0.010)) / 0.009, 2.0)) * apertureSector;
    mineral = mix(mineral, vec3(0.072, 0.046, 0.027), siphuncle * 0.80);
    mineral += vec3(0.35, 0.24, 0.13) * siphuncleLip * 0.18;

    // Height-derived normals, a broad key light and a slow grazing glint.
    float heightField = marble * 0.15 + veinField * 0.03 + crystalPockets * 0.12
        + growthRidge * 0.032 + chamber * 0.050 + bodyChamber * 0.038 + septaLip * 0.018;
    vec3 normal = normalize(vec3(-dFdx(heightField) * 10.0, -dFdy(heightField) * 10.0, 1.0));
    vec3 lightDir = normalize(vec3(-0.47 + 0.13 * cos(t * 0.13),
        0.63 + 0.10 * sin(t * 0.11), 0.72));
    float diffuse = 0.60 + 0.40 * max(dot(normal, lightDir), 0.0);
    vec3 reflected = reflect(-lightDir, normal);
    float specular = pow(max(reflected.z, 0.0), 31.0);
    float sheen = pow(max(reflected.z, 0.0), 8.0);
    float fresnelRim = pow(1.0 - clamp(normal.z, 0.0, 1.0), 3.0);
    mineral *= diffuse * 1.035;
    mineral += vec3(0.31, 0.23, 0.145) * specular * (0.13 + 0.16 * crystalPockets);
    mineral += vec3(0.105, 0.085, 0.065) * sheen * 0.065;
    mineral += vec3(0.085, 0.13, 0.12) * fresnelRim * crystalPockets * 0.10;

    float glint = pow(max(0.0, cos(a - 0.46 * logR - t * 0.17)), 14.0);
    float nacrePulse = 0.5 + 0.5 * sin(t * 0.20 + spiralPhase * 0.32);
    mineral += vec3(0.22, 0.17, 0.11) * glint * (0.12 + 0.34 * crystalPockets);
    mineral += vec3(0.022, 0.034, 0.032) * nacrePulse * crystalPockets * 0.42;

    // A fine outer bevel and open aperture lip catch the moving museum light.
    float rim = exp(-pow((r - shellEdge) / max(aa * 2.0, 0.002), 2.0));
    float outerLip = exp(-pow((r - (shellEdge - 0.018)) / max(aa * 2.7, 0.003), 2.0));
    float apertureLip = exp(-pow((apertureAngle - 0.44) / 0.038, 2.0))
        * smoothstep(0.53, 0.69, r) * bodyChamber;
    vec3 specimen = mineral + vec3(0.49, 0.37, 0.21) * rim * 0.36;
    specimen += vec3(0.20, 0.15, 0.085) * outerLip * 0.19;
    specimen += vec3(0.42, 0.30, 0.17) * apertureLip * 0.30;
    specimen = mix(background, specimen, specimenMask);
    color = vec4(clamp(specimen, 0.0, 1.0), 1.0);
}
