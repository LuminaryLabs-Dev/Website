precision highp float;

// Luminary website host adapter. Original GLSL Shader Studio scene math is preserved.
#define u_resolution iResolution.xy
#define u_time iTime
#define u_mouse (iMouse.xy / max(iResolution.xy, vec2(1.0)))
#define u_intensity 1.0


// 2D rotation matrix helper
mat2 rot(float a) {
  float s = sin(a), c = cos(a);
  return mat2(c, -s, s, c);
}

// Smooth minimum for organic metaball blending
float smin(float a, float b, float k) {
  float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0);
  return mix(b, a, h) - k * h * (1.0 - h);
}

// Gentle winding flight path along Z
vec2 tunnelPath(float z) {
  return vec2(sin(z * 0.18) * 0.9, cos(z * 0.15) * 0.65);
}

// Signed Distance Function (SDF) for a Torus in the XY plane
float sdTorusXY(vec3 p, vec2 t) {
  vec2 q = vec2(length(p.xy) - t.x, p.z);
  return length(q) - t.y;
}

// Infinite 3D liquid-chrome tunnel with morphing rings & orbiting metaballs
float map(vec3 p) {
  // Follow the winding camera corridor
  p.xy -= tunnelPath(p.z);

  // Repeat geometry infinitely along the Z axis
  float spacing = 4.5;
  float cellId = floor((p.z + spacing * 0.5) / spacing);
  vec3 q = p;
  q.z = mod(p.z + spacing * 0.5, spacing) - spacing * 0.5;

  // Per-cell twist and organic wobble
  q.xy *= rot(cellId * 0.65 + u_time * 0.25);

  float torus = sdTorusXY(q, vec2(1.85, 0.34));
  float d = torus;

  // Three orbiting chrome spheres smoothly blended into each ring
  for (int i = 0; i < 3; i++) {
    float fi = float(i);
    float angle = u_time * (0.8 + fi * 0.2) + cellId * 1.3 + fi * 2.094;
    vec3 offset = vec3(
      cos(angle) * 1.65,
      sin(angle) * 1.65,
      sin(angle * 1.5 + cellId) * 0.75
    );
    float sphere = length(q - offset) - 0.42;
    d = smin(d, sphere, 0.55);
  }

  // Subtle liquid-chrome surface ripples
  d += 0.025 * sin(p.x * 4.5 + u_time) * sin(p.y * 4.5) * sin(p.z * 3.5);
  return d;
}

// Estimate surface normal via tetrahedron gradient
vec3 calcNormal(vec3 p) {
  vec2 e = vec2(0.0015, -0.0015);
  return normalize(
    e.xyy * map(p + e.xyy) +
    e.yyx * map(p + e.yyx) +
    e.yxy * map(p + e.yxy) +
    e.xxx * map(p + e.xxx)
  );
}

// Iridescent cosine color palette
vec3 palette(float t) {
  vec3 a = vec3(0.5, 0.5, 0.55);
  vec3 b = vec3(0.5, 0.45, 0.5);
  vec3 c = vec3(1.0, 1.0, 1.0);
  vec3 d = vec3(0.05, 0.35, 0.65);
  return a + b * cos(6.28318 * (c * t + d));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
  vec2 uv = (fragCoord - 0.5 * u_resolution.xy) / u_resolution.y;
  vec2 mouse = (u_mouse - 0.5) * 1.2;

  // Camera flying continuously forward along +Z
  float zPos = u_time * 3.2;
  vec3 ro = vec3(tunnelPath(zPos), zPos);
  vec3 target = vec3(tunnelPath(zPos + 2.5), zPos + 2.5);

  vec3 forward = normalize(target - ro);
  vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), forward));
  vec3 up = cross(forward, right);

  vec3 rd = normalize(forward * 1.35 + right * uv.x + up * uv.y);

  // Interactive mouse look + gentle banking roll
  rd.xz *= rot(mouse.x * 0.65);
  rd.yz *= rot(-mouse.y * 0.5);
  rd.xy *= rot(sin(u_time * 0.25) * 0.18);

  // Raymarching loop
  float t = 0.0;
  float glow = 0.0;
  bool hit = false;

  for (int i = 0; i < 88; i++) {
    vec3 p = ro + rd * t;
    float d = map(p);
    glow += 0.011 / (0.05 + abs(d));
    if (d < 0.002) {
      hit = true;
      break;
    }
    if (t > 38.0) break;
    t += d * 0.82;
  }

  // Deep atmospheric background gradient
  vec3 bgCol = mix(vec3(0.02, 0.03, 0.07), vec3(0.06, 0.04, 0.14), uv.y + 0.5);
  vec3 col = bgCol;

  if (hit) {
    vec3 p = ro + rd * t;
    vec3 n = calcNormal(p);
    vec3 viewDir = -rd;

    float fresnel = pow(1.0 - max(dot(n, viewDir), 0.0), 3.0);
    vec3 lightDir = normalize(vec3(0.8, 1.4, -0.9));
    float diff = max(dot(n, lightDir), 0.0);
    float spec = pow(max(dot(reflect(-lightDir, n), viewDir), 0.0), 36.0);

    vec3 irid = palette(dot(n, viewDir) * 0.8 + p.z * 0.08 + u_time * 0.15);
    col = irid * (0.28 + 0.72 * diff) + vec3(0.88, 0.94, 1.0) * spec * 0.95;
    col += palette(fresnel + u_time * 0.12) * fresnel * 1.15 * u_intensity;

    // Smooth atmospheric depth fog
    float fog = exp(-t * 0.055);
    col = mix(bgCol, col, fog);
  }

  // Soft volumetric glow halo
  col += vec3(0.18, 0.48, 0.88) * glow * 0.012 * u_intensity;

  // Gamma correction
  col = pow(max(col, 0.0), vec3(0.4545));
  fragColor = vec4(col, 1.0);
}