// Ammonite Cross Section: an aragonite coil with sutured chambers and a nacreous light sweep.
void mainImage(out vec4 color, in vec2 pixel) {
    vec2 p = uvp(pixel);
    vec2 q = rot(0.018 * sin(uTime * 0.15)) * p;
    float r = length(q);
    float a = atan(q.y, q.x);
    float logR = log(max(r, 0.028));
    float aa = max(fwidth(r), 1.0 / max(1.0, min(uResolution.x, uResolution.y)));

    float phase = 4.5 * logR - a;
    // Keep angular harmonics 2π-periodic across atan's negative-X branch cut.
    float shellEdge = 0.837 + 0.007 * sin(3.0 * a + 0.35) + 0.0025 * sin(11.0 * a + 0.4 * sin(phase));
    float shell = 1.0 - smoothstep(shellEdge - aa, shellEdge + aa, r);
    float body = shell * smoothstep(0.025, 0.06, r);

    // Integer winding terms keep the septal field continuous around the full coil.
    float septaPhase = 9.0 * a + 3.7 * logR + 1.02 * sin(phase + 0.18 * sin(a * 3.0));
    septaPhase += 0.18 * sin(septaPhase * 2.0 + phase) + 0.055 * sin(septaPhase * 4.0 - phase * 2.0);
    float septaDistance = abs(sin(septaPhase));
    // Analytic angular pixel widths avoid derivative spikes at the atan branch cut.
    float septaAA = max(24.0 / (max(1.0, min(uResolution.x, uResolution.y)) * max(r, 0.08)), 0.0025);
    float septa = (1.0 - smoothstep(septaAA * 0.85, septaAA * 2.0, septaDistance)) * smoothstep(0.07, 0.22, r);
    float septaEdge = (1.0 - smoothstep(septaAA * 2.0, septaAA * 4.0, abs(sin(septaPhase + 0.14)))) * smoothstep(0.07, 0.22, r);
    float chamber = 0.5 + 0.5 * cos(septaPhase);

    float apertureAngle = abs(atan(sin(a + 0.72), cos(a + 0.72)));
    float bodyChamber = smoothstep(0.48, 0.65, r) * (1.0 - smoothstep(0.34, 0.86, apertureAngle));
    septa *= 1.0 - bodyChamber * 0.82;
    septaEdge *= 1.0 - bodyChamber * 0.68;
    chamber = mix(chamber, 0.74, bodyChamber * 0.72);

    float spiralDistance = abs(sin(phase * 0.5));
    float spiralAA = max(13.0 / (max(1.0, min(uResolution.x, uResolution.y)) * max(r, 0.08)), 0.0025);
    float spiralGroove = 1.0 - smoothstep(spiralAA * 0.7, spiralAA * 1.8, spiralDistance);
    float spiralRim = 1.0 - smoothstep(spiralAA * 2.0, spiralAA * 4.2, abs(sin(phase * 0.5 + 0.13)));

    float marble = fb(q * 5.7);
    float mineralVein = 1.0 - smoothstep(0.018, 0.085, abs(marble - 0.48 + 0.035 * sin(phase * 2.0)));
    float fineGrain = noise2(q * 18.0 + vec2(4.7, -8.1));
    float crystalField = noise2(q * 18.5 + vec2(7.3, 2.8));
    // High quality adds one fine-grain octave; standard retains the broader mineral structure.
    if (uQuality > 0.5) {
        fineGrain = 0.62 * fineGrain + 0.38 * noise2(q * 53.0 + vec2(13.1, -4.2));
    }
    float crystalPockets = smoothstep(0.80, 0.94, crystalField) * (0.22 + 0.78 * chamber);
    float growthWave = 0.5 + 0.5 * sin(phase * 27.0 + 0.65 * (fineGrain - 0.5));
    float growthRidge = 1.0 - smoothstep(0.94, 0.995, growthWave);
    float outerRib = 0.5 + 0.5 * sin(a * 62.0 + 2.2 * logR + 0.35 * sin(phase));
    float outerRibMask = smoothstep(0.62, 0.78, r);

    vec3 background = mix(vec3(0.012, 0.021, 0.023), vec3(0.034, 0.044, 0.041), 0.42 + 0.30 * noise2(p * 3.2));
    background *= 0.80 + 0.20 * (1.0 - smoothstep(0.35, 1.55, length(p)));
    float halo = exp(-pow((r - 0.91) * 34.0, 2.0));
    background += vec3(0.035, 0.043, 0.034) * halo;
    float sediment = 0.5 + 0.5 * sin(r * 82.0 + 1.8 * noise2(p * 5.2));
    background += vec3(0.008, 0.010, 0.008) * sediment * (1.0 - shell);

    vec3 umber = vec3(0.16, 0.105, 0.065);
    vec3 ochre = vec3(0.53, 0.37, 0.22);
    vec3 calcite = vec3(0.86, 0.77, 0.61);
    vec3 nacre = vec3(0.79, 0.75, 0.64);
    vec3 mineralColor = mix(umber, ochre, smoothstep(0.16, 0.82, marble));
    mineralColor = mix(mineralColor, calcite, smoothstep(0.34, 0.88, marble) * 0.64);
    mineralColor = mix(mineralColor, nacre, crystalPockets * 0.34);
    mineralColor = mix(mineralColor, vec3(0.30, 0.43, 0.37), mineralVein * 0.18);
    mineralColor *= mix(0.78, 1.10, chamber);
    mineralColor = mix(mineralColor, vec3(0.66, 0.55, 0.39), bodyChamber * 0.22);

    float chamberOcclusion = septa * 0.40;
    mineralColor *= 1.0 - chamberOcclusion;
    mineralColor += vec3(0.23, 0.17, 0.10) * septaEdge * 0.19;
    mineralColor *= 1.0 - spiralGroove * 0.54;
    mineralColor += vec3(0.30, 0.22, 0.13) * spiralRim * 0.27;
    mineralColor += vec3(0.16, 0.12, 0.075) * growthRidge * 0.12;
    mineralColor += vec3(0.11, 0.14, 0.105) * mineralVein * 0.12;
    mineralColor += vec3(0.18, 0.15, 0.11) * crystalPockets * 0.13;
    mineralColor += vec3(0.08, 0.065, 0.04) * (outerRib - 0.5) * outerRibMask * 0.11;

    float siphuncleRadius = shellEdge - 0.086 - 0.010 * sin(a * 3.0 + phase);
    float siphuncle = exp(-pow((r - siphuncleRadius) / 0.006, 2.0)) * (1.0 - smoothstep(0.42, 0.86, apertureAngle));
    float siphuncleLip = exp(-pow((r - (siphuncleRadius + 0.010)) / 0.008, 2.0)) * (1.0 - smoothstep(0.42, 0.86, apertureAngle));
    mineralColor = mix(mineralColor, vec3(0.105, 0.075, 0.047), siphuncle * 0.78);
    mineralColor += vec3(0.32, 0.24, 0.14) * siphuncleLip * 0.20;

    float heightField = marble * 0.20 + crystalPockets * 0.12 + growthRidge * 0.025 + chamber * 0.045 + bodyChamber * 0.035;
    vec3 normal = normalize(vec3(-dFdx(heightField) * 10.0, -dFdy(heightField) * 10.0, 1.0));
    vec3 lightDir = normalize(vec3(-0.42 + 0.12 * cos(uTime * 0.13), 0.58 + 0.10 * sin(uTime * 0.11), 0.70));
    float diffuse = 0.74 + 0.26 * max(dot(normal, lightDir), 0.0);
    float specular = pow(max(dot(reflect(-lightDir, normal), vec3(0.0, 0.0, 1.0)), 0.0), 24.0);
    mineralColor *= diffuse;
    mineralColor += vec3(0.22, 0.17, 0.11) * specular * 0.15;

    float movingGlint = pow(max(0.0, cos(a - 0.55 * logR - uTime * 0.18)), 13.0);
    float nacrePulse = 0.5 + 0.5 * sin(uTime * 0.22 + phase);
    mineralColor += vec3(0.18, 0.14, 0.095) * movingGlint * (0.18 + 0.30 * crystalPockets);
    mineralColor += vec3(0.025, 0.032, 0.026) * nacrePulse * crystalPockets;

    float rim = exp(-pow((r - shellEdge) / max(aa * 2.0, 0.002), 2.0));
    float outerLip = exp(-pow((r - (shellEdge - 0.018)) / max(aa * 2.8, 0.003), 2.0));
    vec3 specimen = mineralColor + vec3(0.43, 0.33, 0.21) * rim * 0.34;
    specimen += vec3(0.19, 0.15, 0.10) * outerLip * 0.22;
    specimen += vec3(0.012, 0.009, 0.006) * (fineGrain - 0.5);
    specimen = mix(background, specimen, body);
    color = vec4(clamp(specimen, 0.0, 1.0), 1.0);
}
