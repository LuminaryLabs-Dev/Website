float sdRoundBox2(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

float lineAA(float d, float width) {
    float aa = max(0.0008, fwidth(d));
    return 1.0 - smoothstep(width - aa, width + aa, abs(d));
}

vec3 marimbaHue(float h) {
    vec3 p = abs(fract(h + vec3(0.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0);
    return mix(vec3(1.0), clamp(p - 1.0, 0.0, 1.0), 0.74);
}

void mainImage(out vec4 color, in vec2 pixel) {
    float aspect = uResolution.x / max(1.0, uResolution.y);
    vec2 uv = uvp(pixel);
    // Keep the same instrument readable in portrait: rotate its eight-note rail onto the long axis.
    vec2 p = aspect < 0.82 ? rot(-1.5707963) * uv * 0.91 : rot(-0.145) * uv * 0.91;
    float beatTime = uTime * uBpm / 60.0;

    vec2 stage = p * vec2(0.76, 1.12);
    float vignette = smoothstep(1.72, 0.10, length(stage));
    float spotlight = 1.0 - smoothstep(0.12, 1.25, dot(p - vec2(-0.06, 0.08), p - vec2(-0.06, 0.08)));
    vec3 c = mix(vec3(0.0035, 0.007, 0.015), vec3(0.014, 0.027, 0.046), vignette * 0.72);
    c += vec3(0.022, 0.033, 0.050) * spotlight;
    c += vec3(0.012, 0.019, 0.030) * (1.0 - smoothstep(0.0, 0.42, abs(p.y + 0.76)));

    float railLimit = 1.0 - smoothstep(0.88, 0.98, abs(p.x));
    float topRail = abs(p.y - 0.805);
    float lowerRail = abs(p.y + 0.690);
    c += vec3(0.27, 0.19, 0.11) * lineAA(topRail, 0.005) * railLimit;
    c += vec3(0.17, 0.115, 0.066) * lineAA(lowerRail, 0.005) * railLimit;
    c += vec3(0.11, 0.075, 0.043) * (1.0 - smoothstep(0.0, 0.075, topRail)) * railLimit * 0.42;
    c += vec3(0.085, 0.058, 0.035) * (1.0 - smoothstep(0.0, 0.075, lowerRail)) * railLimit * 0.42;

    for (int i = 0; i < 8; ++i) {
        float k = float(i);
        float x = (k - 3.5) * 0.215;
        float len = 0.555 - k * 0.025;
        vec2 q = p - vec2(x, 0.0);
        vec2 halfSize = vec2(0.069, len);
        float d = sdRoundBox2(q, halfSize, 0.021);
        float aa = max(0.0011, fwidth(d));
        float mask = 1.0 - smoothstep(-aa, aa, d);
        float inside = max(0.0, -d);
        float rim = 1.0 - smoothstep(0.003, 0.030, inside);
        vec3 tint = marimbaHue(0.985 + k * 0.105);

        float ph = fract((beatTime - k * 0.5) / 4.0);
        float hit = 1.0 - smoothstep(0.0, 0.34, ph);
        float lift = 0.112 * max(0.0, sin(PI * ph));
        float face = 0.5 + 0.5 * smoothstep(-len, len, q.y);
        float internalWave = 0.46;
        if (uQuality > 0.5) internalWave = 0.5 + 0.5 * sin(q.y * 17.0 + sin(q.x * 18.0 + k * 0.65) * 0.55 - uTime * 0.42);
        float reflection = 1.0 - smoothstep(0.0, 0.019, abs(q.x + 0.040));
        float secondary = 0.0;
        if (uQuality > 0.5) secondary = 1.0 - smoothstep(0.0, 0.013, abs(q.x - 0.048));

        // One restrained resonance front travels down the bar after each deterministic BPM strike.
        float radius = length(vec2(q.x, (q.y - len) * 0.82));
        float ringRadius = 0.022 + ph * 0.18;
        float ring = (1.0 - smoothstep(0.006, 0.022, abs(radius - ringRadius))) * (1.0 - smoothstep(0.18, 0.52, ph));

        vec3 glass = tint * (0.20 + 0.12 * face + 0.080 * internalWave);
        glass += vec3(0.72, 0.87, 1.0) * reflection * (0.26 + 0.14 * hit);
        glass += vec3(0.42, 0.65, 0.84) * secondary * 0.12;
        glass += tint * rim * 0.20;
        glass += tint * ring * 0.27 + vec3(0.60, 0.82, 1.0) * ring * 0.075;
        glass *= 0.91 + 0.18 * hit;

        // Polished edge light and a restrained silhouette separate the glass from the stage.
        c = mix(c, glass, mask);

        // Each rounded mallet returns to its rail in a fixed, half-beat stagger.
        vec2 headPos = vec2(0.0, len + 0.075 + lift);
        float handleD = seg(q, headPos + vec2(0.0, 0.022), vec2(0.048, len + 0.315 + lift));
        c = mix(c, vec3(0.12, 0.078, 0.050), 1.0 - smoothstep(0.009, 0.014, handleD));
        c = mix(c, vec3(0.48, 0.33, 0.20), 1.0 - smoothstep(0.004, 0.008, handleD));
        float headD = length((q - headPos) * vec2(0.92, 1.15)) - 0.034;
        float headMask = 1.0 - smoothstep(-aa, aa, headD);
        vec3 headColor = mix(vec3(0.37, 0.25, 0.15), vec3(0.88, 0.79, 0.63), smoothstep(-0.025, 0.030, q.x - headPos.x + q.y - headPos.y));
        c = mix(c, headColor, headMask);
    }

    // Gentle display-glass falloff; no post-process or shared renderer modification.
    c = max(c, 0.0);
    c = c / (1.0 + c * 0.10);
    color = vec4(clamp(c, 0.0, 1.0), 1.0);
}
