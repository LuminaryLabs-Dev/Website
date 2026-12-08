// Folded Lightbox — Pass 3: final luminous origami lightbox.
// Preserves the alternating triangular pleats, diagonal creases and teal /
// parchment / terracotta palette while refining the fold field, transmission,
// central diamond aperture, paper grain and seamless 28-second light cycle.
void mainImage(out vec4 color, in vec2 pixel) {
    vec2 p = uvp(pixel);
    float phase = 6.28318530718 * mod(uTime, 28.0) / 28.0;
    float lightPhase = 2.0 * phase;
    vec2 q = rot(0.18) * p * 2.85;
    vec2 tile = floor(q);
    vec2 f = fract(q);
    float parity = mod(tile.x + tile.y, 2.0);
    float diagonal = mix(f.x - f.y, f.x + f.y - 1.0, parity);
    vec2 foldAxis = mix(vec2(1.0, -1.0), vec2(1.0, 1.0), parity);
    float foldSide = diagonal < 0.0 ? -1.0 : 1.0;

    // Continuous breathing height field: all temporal terms are integer cycles.
    float breathPhase = phase + q.x * 0.18 + q.y * 0.14;
    float amplitude = 0.22 + 0.065 * sin(breathPhase);
    vec2 amplitudeGradient = 0.065 * cos(breathPhase) * vec2(0.18, 0.14);
    float wavePhase = q.x * 0.62 + q.y * 0.41 + phase;
    float curlPhase = q.y * 0.47 - q.x * 0.28 - phase;
    float waveA = 0.013 * sin(wavePhase);
    float waveB = 0.008 * cos(curlPhase);
    float foldProfile = 1.0 - 2.0 * abs(diagonal);
    float height = amplitude * foldProfile + waveA + waveB;
    vec2 heightGradient = amplitudeGradient * foldProfile - 2.0 * amplitude * foldSide * foldAxis;
    heightGradient += 0.013 * cos(wavePhase) * vec2(0.62, 0.41);
    heightGradient += 0.008 * sin(curlPhase) * vec2(0.28, -0.47);
    vec3 normal = normalize(vec3(-heightGradient * 1.48, 1.0));

    // A moving softbox key, a low cool fill and rear transmission model paper.
    vec3 lightDir = normalize(vec3(1.0 * cos(lightPhase), 0.84 * sin(lightPhase), 1.08));
    vec3 viewDir = vec3(0.0, 0.0, 1.0);
    float ndl = max(dot(normal, lightDir), 0.0);
    float diffuse = 0.25 + 0.75 * ndl;
    float specular = pow(max(dot(reflect(-lightDir, normal), viewDir), 0.0), 30.0);
    float broadSpecular = pow(max(dot(reflect(-lightDir, normal), viewDir), 0.0), 9.0);
    vec3 backDir = normalize(vec3(-lightDir.xy * 0.48, -0.88));
    float transmission = pow(max(dot(-normal, backDir), 0.0), 1.8);

    // Original alternating stocks, with subtle sheet-to-sheet variation.
    vec3 petrol = vec3(0.028, 0.205, 0.235);
    vec3 ivory = vec3(0.755, 0.595, 0.405);
    vec3 terracotta = vec3(0.605, 0.235, 0.145);
    float stock = (h2(tile + vec2(19.7, 4.3)) - 0.5) * 0.055;
    vec3 paper = mix(petrol, ivory, parity);
    paper = mix(paper, terracotta, 0.29 * exp(-dot(p, p) * 1.4));
    paper *= 1.0 + stock;
    float facet = smoothstep(-0.035, 0.035, diagonal);
    paper *= mix(0.94, 1.065, facet);

    // Separate the fine folded crease from the larger panel seams.
    float edgeDistance = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y));
    float edgeAA = max(fwidth(edgeDistance), 0.00065);
    float seam = 1.0 - smoothstep(0.004, 0.004 + edgeAA * 3.0, edgeDistance);
    float creaseAA = max(fwidth(diagonal), 0.00065);
    float creaseShadow = exp(-abs(diagonal) * 31.0);
    float creaseLine = 1.0 - smoothstep(creaseAA * 0.75, creaseAA * 2.6, abs(diagonal));
    float creaseRidge = exp(-abs(diagonal - foldSide * 0.016) * 78.0);

    // The central diamond is a translucent aperture, not a separate object.
    float diamond = abs(p.x) * 0.76 + abs(p.y) * 0.98;
    float aperture = 1.0 - smoothstep(0.25, 0.31, diamond);
    float apertureRim = exp(-abs(diamond - 0.315) * 75.0);
    float apertureGlow = exp(-diamond * 5.8) * exp(-dot(p, p) * 0.55);
    float pulse = 0.91 + 0.09 * sin(phase - 0.45);
    float rayAngle = atan(p.y, p.x);
    float rays = pow(max(cos(rayAngle * 4.0 + phase * 2.0), 0.0), 14.0) * exp(-length(p) * 3.2);
    vec2 spotPosition = 0.74 * vec2(cos(phase), sin(phase));
    float movingSpot = exp(-dot(p - spotPosition, p - spotPosition) * 6.0);

    vec3 shaded = paper * (0.26 + 0.88 * diffuse);
    shaded *= 1.0 - 0.31 * creaseShadow - 0.21 * seam;
    shaded += vec3(1.0, 0.83, 0.62) * (0.13 * specular + 0.045 * broadSpecular);
    shaded += vec3(0.96, 0.57, 0.34) * transmission * 0.095;
    shaded += vec3(1.0, 0.59, 0.34) * apertureGlow * (0.18 * pulse);
    shaded = mix(shaded, vec3(0.92, 0.57, 0.34) * pulse, aperture * 0.32);
    shaded += vec3(1.0, 0.67, 0.43) * movingSpot * 0.075;
    shaded += vec3(1.0, 0.69, 0.43) * (0.035 * creaseLine + 0.035 * creaseRidge + 0.13 * apertureRim);
    shaded += vec3(1.0, 0.50, 0.26) * rays * 0.035;
    shaded += vec3(0.035, 0.14, 0.16) * (0.018 + 0.018 * (1.0 - parity));

    // Directional fiber grain and a restrained frame keep the whole panel legible.
    float detailScale = mix(0.62, 1.0, clamp(uQuality, 0.0, 1.0));
    float fiber = noise2(q * vec2(46.0, 13.0) * detailScale + vec2(phase * 0.018, -phase * 0.012)) - 0.5;
    shaded += fiber * vec3(0.018, 0.014, 0.010);
    float aspect = uResolution.x / max(1.0, uResolution.y);
    float edge = min(1.0 - abs(p.y), aspect - abs(p.x));
    float frame = smoothstep(0.008, 0.095, edge);
    float rim = exp(-max(edge, 0.0) * 62.0);
    shaded *= mix(0.72, 1.0, frame);
    shaded += vec3(0.18, 0.34, 0.34) * rim * 0.055;
    color = vec4(clamp(shaded, 0.0, 1.0), 1.0);
}
