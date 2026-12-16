// Shaders/catalog/catalog.js
var categories = { procedural: "Procedural", materials: "Materials & PBR", geometry: "Geometry", environments: "Environments", volumetric: "Volumetric", fractals: "Fractals", optics: "Optics", rhythmic: "Rhythmic", storytelling: "Storytelling", simulations: "Simulations" };
function validateCatalog(rows) {
  if (!Array.isArray(rows) || !rows.length) throw Error("Empty catalog");
  const ids = /* @__PURE__ */ new Set();
  for (const r of rows) {
    if (!Number.isSafeInteger(r.id) || r.id < 1 || ids.has(r.id) || typeof r.name !== "string" || !r.name || !/^library\/[0-9]+\.glsl$/.test(r.source) || !Object.hasOwn(categories, r.category) || !Array.isArray(r.tags) || !r.tags.every((t) => typeof t === "string" && /^[a-z0-9-]+$/.test(t)) || !["single-pass", "multipass", "mesh"].includes(r.renderMode) || !Array.isArray(r.requires) || !r.requires.every((x) => ["ray", "volume"].includes(x)) || !["basic", "intermediate", "advanced"].includes(r.complexity)) throw Error("Invalid catalog entry " + r.id);
    ids.add(r.id);
  }
  return rows;
}
function orderCatalog(rows, { category = "", tag = "", sort = "catalog" } = {}) {
  const list = rows.filter((x) => (!category || x.category === category) && (!tag || x.tags.includes(tag)));
  const rank = { basic: 0, intermediate: 1, advanced: 2 };
  const compare = { newest: (a, b) => b.id - a.id, name: (a, b) => a.name.localeCompare(b.name) || a.id - b.id, complexity: (a, b) => rank[a.complexity] - rank[b.complexity] || a.id - b.id, technique: (a, b) => (a.tags[0] || "").localeCompare(b.tags[0] || "") || a.id - b.id }[sort];
  return compare ? list.sort(compare) : list;
}
function resolveId(rows, explicit, cookie) {
  const id = explicit ?? cookie;
  return rows.find((r) => String(r.id) === id)?.id ?? rows[0].id;
}

// Shaders/runtime/render-core.js
var vertexSource = "#version 300 es\nvoid main(){gl_Position=vec4(float((gl_VertexID<<1)&2)*2.0-1.0,float(gl_VertexID&2)*2.0-1.0,0,1);}";
var meshVertex = `#version 300 es
layout(location=0) in vec3 aPosition;
uniform float uTime;
uniform vec2 uResolution;
out vec3 vObject;out vec3 vPosition;out vec3 vNormal;
void main(){float a=uTime*.25,c=cos(a),s=sin(a);vec3 p=vec3(c*aPosition.x+s*aPosition.z,aPosition.y,-s*aPosition.x+c*aPosition.z);vObject=aPosition;vPosition=p;vNormal=normalize(p);float z=3.5-p.z;float aspect=uResolution.x/uResolution.y;gl_Position=vec4(p.x*2.3/max(1.,aspect),p.y*2.3*min(1.,aspect),z*.8-1.,z);}`;
function fragmentSource(source, mode = "single-pass", update = false) {
  return `#version 300 es
precision highp float;precision highp int;
uniform vec2 uResolution,uStateResolution;
uniform float uTime,uQuality,uBpm,uDuration;
uniform int uStep;
uniform sampler2D uState;
${mode === "mesh" ? "in vec3 vObject;in vec3 vPosition;in vec3 vNormal;" : ""}
out vec4 fragColor;
${source}
${update ? "void main(){fragColor=stepState(gl_FragCoord.xy/uStateResolution);}" : "void main(){mainImage(fragColor,gl_FragCoord.xy);}"}
`;
}
function compile(gl, type, source) {
  const s = gl.createShader(type);
  gl.shaderSource(s, source);
  gl.compileShader(s);
  if (!gl.getShaderParameter(s, gl.COMPILE_STATUS)) {
    const e = gl.getShaderInfoLog(s);
    gl.deleteShader(s);
    throw Error(e);
  }
  return s;
}
function link(gl, vertex, fragment2) {
  let v, f, p;
  try {
    v = compile(gl, gl.VERTEX_SHADER, vertex);
    f = compile(gl, gl.FRAGMENT_SHADER, fragment2);
    p = gl.createProgram();
    gl.attachShader(p, v);
    gl.attachShader(p, f);
    gl.linkProgram(p);
    if (!gl.getProgramParameter(p, gl.LINK_STATUS)) throw Error(gl.getProgramInfoLog(p));
    return { p, uniforms: Object.fromEntries(["uResolution", "uStateResolution", "uTime", "uQuality", "uBpm", "uDuration", "uStep", "uState"].map((n) => [n, gl.getUniformLocation(p, n)])) };
  } catch (e) {
    if (p) gl.deleteProgram(p);
    throw e;
  } finally {
    if (v) gl.deleteShader(v);
    if (f) gl.deleteShader(f);
  }
}
function sphere() {
  const out = [], p = (i, j) => {
    const a = i * Math.PI / 32, b = j * Math.PI / 24;
    return [Math.sin(a) * Math.cos(b), Math.cos(a), Math.sin(a) * Math.sin(b)];
  };
  for (let i = 0; i < 32; i++) for (let j = 0; j < 48; j++) {
    const a = p(i, j), b = p(i + 1, j), c = p(i + 1, j + 1), d = p(i, j + 1);
    out.push(...a, ...b, ...c, ...a, ...c, ...d);
  }
  return new Float32Array(out);
}
function idleYield(signal) {
  return new Promise((resolve, reject) => {
    if (signal?.aborted) {
      reject(new DOMException("Shader preparation aborted", "AbortError"));
      return;
    }
    let handle = null;
    const idle = typeof requestIdleCallback === "function";
    const cleanup = () => signal?.removeEventListener("abort", abort);
    const finish = () => {
      cleanup();
      resolve();
    };
    const abort = () => {
      if (idle && handle !== null) cancelIdleCallback(handle);
      else if (handle !== null) clearTimeout(handle);
      cleanup();
      reject(new DOMException("Shader preparation aborted", "AbortError"));
    };
    if (idle) handle = requestIdleCallback(finish, { timeout: 1200 });
    else handle = setTimeout(finish, 32);
    signal?.addEventListener("abort", abort, { once: true });
  });
}
async function linkPrepared(gl, vertex, fragment2, signal) {
  let v, f, p;
  const parallel = gl.getExtension("KHR_parallel_shader_compile");
  try {
    await idleYield(signal);
    v = gl.createShader(gl.VERTEX_SHADER);
    if (!v) throw Error("Unable to allocate vertex shader");
    gl.shaderSource(v, vertex);
    gl.compileShader(v);
    await idleYield(signal);
    f = gl.createShader(gl.FRAGMENT_SHADER);
    if (!f) throw Error("Unable to allocate fragment shader");
    gl.shaderSource(f, fragment2);
    gl.compileShader(f);
    await idleYield(signal);
    p = gl.createProgram();
    if (!p) throw Error("Unable to allocate shader program");
    gl.attachShader(p, v);
    gl.attachShader(p, f);
    gl.linkProgram(p);
    if (parallel) {
      while (!gl.getProgramParameter(p, parallel.COMPLETION_STATUS_KHR)) await idleYield(signal);
    } else {
      await idleYield(signal);
      await new Promise((resolve) => setTimeout(resolve, 80));
    }
    if (signal?.aborted || gl.isContextLost()) throw new DOMException("Shader preparation aborted", "AbortError");
    if (!gl.getShaderParameter(v, gl.COMPILE_STATUS)) throw Error(gl.getShaderInfoLog(v) || "Vertex shader compilation failed");
    if (!gl.getShaderParameter(f, gl.COMPILE_STATUS)) throw Error(gl.getShaderInfoLog(f) || "Fragment shader compilation failed");
    if (!gl.getProgramParameter(p, gl.LINK_STATUS)) throw Error(gl.getProgramInfoLog(p) || "Shader program link failed");
    return { p, uniforms: Object.fromEntries(["uResolution", "uStateResolution", "uTime", "uQuality", "uBpm", "uDuration", "uStep", "uState"].map((n) => [n, gl.getUniformLocation(p, n)])) };
  } catch (e) {
    if (p) gl.deleteProgram(p);
    throw e;
  } finally {
    if (v) gl.deleteShader(v);
    if (f) gl.deleteShader(f);
  }
}
function buildExperience(gl, item, source, program, updateProgram = null) {
  const mode = item.renderMode || "single-pass", resource = { item, source, mode, step: 0, lastTime: null, accumulator: 0, resources: [] };
  const track = (kind, obj) => {
    resource.resources.push([kind, obj]);
    return obj;
  };
  function dispose() {
    for (const [kind, obj] of resource.resources.reverse()) gl["delete" + kind](obj);
    resource.resources = [];
  }
  track("Program", program.p);
  resource.program = program;
  if (updateProgram) {
    track("Program", updateProgram.p);
    resource.update = updateProgram;
  }
  try {
    if (mode === "mesh") {
      const vertices = sphere();
      resource.count = vertices.length / 3;
      resource.vao = track("VertexArray", gl.createVertexArray());
      const buffer = track("Buffer", gl.createBuffer());
      gl.bindVertexArray(resource.vao);
      gl.bindBuffer(gl.ARRAY_BUFFER, buffer);
      gl.bufferData(gl.ARRAY_BUFFER, vertices, gl.STATIC_DRAW);
      gl.enableVertexAttribArray(0);
      gl.vertexAttribPointer(0, 3, gl.FLOAT, false, 0, 0);
      gl.bindVertexArray(null);
      gl.bindBuffer(gl.ARRAY_BUFFER, null);
    }
    if (mode === "multipass") {
      if (!resource.update) throw Error("Multipass update program unavailable");
      resource.size = 256;
      resource.read = 0;
      resource.targets = [];
      const floating = gl.getExtension("EXT_color_buffer_float");
      if (!floating) throw Error("Floating-point simulation buffers are unavailable");
      for (let i = 0; i < 2; i++) {
        const texture = track("Texture", gl.createTexture());
        gl.bindTexture(gl.TEXTURE_2D, texture);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.NEAREST);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.NEAREST);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.REPEAT);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.REPEAT);
        gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA16F, resource.size, resource.size, 0, gl.RGBA, gl.HALF_FLOAT, null);
        const fbo = track("Framebuffer", gl.createFramebuffer());
        gl.bindFramebuffer(gl.FRAMEBUFFER, fbo);
        gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, texture, 0);
        if (gl.checkFramebufferStatus(gl.FRAMEBUFFER) !== gl.FRAMEBUFFER_COMPLETE) throw Error("Simulation buffer incomplete");
        gl.clearColor(0, 0, 0, 1);
        gl.clear(gl.COLOR_BUFFER_BIT);
        resource.targets.push({ texture, fbo });
      }
      gl.bindFramebuffer(gl.FRAMEBUFFER, null);
      gl.bindTexture(gl.TEXTURE_2D, null);
    }
  } catch (e) {
    gl.bindFramebuffer(gl.FRAMEBUFFER, null);
    gl.bindVertexArray(null);
    dispose();
    throw e;
  }
  function uniforms(p, w, h, time, quality) {
    gl.useProgram(p.p);
    const u = p.uniforms;
    gl.uniform2f(u.uResolution, w, h);
    gl.uniform2f(u.uStateResolution, resource.size || 1, resource.size || 1);
    gl.uniform1f(u.uTime, time);
    gl.uniform1f(u.uQuality, quality);
    gl.uniform1f(u.uBpm, item.bpm || 120);
    gl.uniform1f(u.uDuration, item.duration || 32);
    gl.uniform1i(u.uStep, resource.step);
    gl.uniform1i(u.uState, 0);
  }
  function advance(time, quality) {
    const a = resource.targets[resource.read], b = resource.targets[1 - resource.read];
    gl.bindFramebuffer(gl.FRAMEBUFFER, b.fbo);
    gl.viewport(0, 0, resource.size, resource.size);
    gl.activeTexture(gl.TEXTURE0);
    gl.bindTexture(gl.TEXTURE_2D, a.texture);
    uniforms(resource.update, resource.size, resource.size, time, quality);
    gl.drawArrays(gl.TRIANGLES, 0, 3);
    resource.read = 1 - resource.read;
    resource.step++;
  }
  resource.draw = (w, h, time, quality, freeze = false) => {
    gl.disable(gl.BLEND);
    gl.disable(gl.DEPTH_TEST);
    gl.bindVertexArray(null);
    if (mode === "multipass") {
      const delta = resource.lastTime === null ? 0 : Math.max(0, Math.min(0.15, time - resource.lastTime));
      resource.lastTime = time;
      if (resource.step === 0) {
        advance(0, quality);
        if (freeze) for (let i = 0; i < 24; i++) advance((i + 1) / 30, quality);
      }
      if (!freeze) {
        const interval = item.id === 49 ? 1 / 12 : 1 / 30;
        resource.accumulator = Math.min(0.18, resource.accumulator + delta);
        for (let k = 0; k < 5 && resource.accumulator >= interval; k++) {
          resource.accumulator -= interval;
          advance(time - resource.accumulator, quality);
        }
      }
      gl.activeTexture(gl.TEXTURE0);
      gl.bindTexture(gl.TEXTURE_2D, resource.targets[resource.read].texture);
    }
    gl.bindFramebuffer(gl.FRAMEBUFFER, null);
    gl.viewport(0, 0, w, h);
    uniforms(resource.program, w, h, time, quality);
    if (mode === "mesh") {
      gl.enable(gl.DEPTH_TEST);
      gl.clearColor(0.012, 0.018, 0.028, 1);
      gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
      gl.bindVertexArray(resource.vao);
      gl.drawArrays(gl.TRIANGLES, 0, resource.count);
      gl.bindVertexArray(null);
      gl.disable(gl.DEPTH_TEST);
    } else gl.drawArrays(gl.TRIANGLES, 0, 3);
    if (mode === "multipass") gl.bindTexture(gl.TEXTURE_2D, null);
  };
  resource.dispose = dispose;
  return resource;
}
function createExperience(gl, item, source) {
  const mode = item.renderMode || "single-pass", program = link(gl, mode === "mesh" ? meshVertex : vertexSource, fragmentSource(source, mode));
  let updateProgram = null;
  if (mode === "multipass") {
    try {
      updateProgram = link(gl, vertexSource, fragmentSource(source, mode, true));
    } catch (e) {
      gl.deleteProgram(program.p);
      throw e;
    }
  }
  return buildExperience(gl, item, source, program, updateProgram);
}
async function prepareExperience(gl, item, source, signal) {
  const mode = item.renderMode || "single-pass";
  let program = null, updateProgram = null;
  try {
    program = await linkPrepared(gl, mode === "mesh" ? meshVertex : vertexSource, fragmentSource(source, mode), signal);
    if (mode === "multipass") updateProgram = await linkPrepared(gl, vertexSource, fragmentSource(source, mode, true), signal);
    await idleYield(signal);
    if (signal?.aborted || gl.isContextLost()) throw new DOMException("Shader preparation aborted", "AbortError");
  } catch (e) {
    if (program) gl.deleteProgram(program.p);
    if (updateProgram) gl.deleteProgram(updateProgram.p);
    throw e;
  }
  return buildExperience(gl, item, source, program, updateProgram);
}

// Shaders/mapping/project.js
var surfaces = ["screen", "sphere", "cube", "plane", "skybox"];
var fragment = `#version 300 es
precision highp float;
uniform sampler2D imageMap;
uniform vec2 resolution,angles,offset;
uniform float zoom,tiling,turn,lighting;
uniform int mode;
out vec4 color;
mat2 rotate(float a){return mat2(cos(a),sin(a),-sin(a),cos(a));}
vec3 orbit(vec3 v){v.yz=rotate(angles.y)*v.yz;v.xz=rotate(angles.x)*v.xz;return v;}
vec2 polar(vec3 p){return vec2(atan(p.x,p.z)/6.2831853,asin(clamp(p.y,-1.,1.))/3.14159265)+.5;}
void main(){
 vec2 p=(2.*gl_FragCoord.xy-resolution)/min(resolution.x,resolution.y);
 vec3 ro=orbit(vec3(0,0,3.4)),rd=orbit(normalize(vec3(p,-2.6*zoom)));
 vec3 normal=vec3(0,0,1);
 vec2 uv;
 color=vec4(mix(vec3(.012,.017,.034),vec3(.12,.15,.20),exp(-dot(p,p)*.85)),1.);
 if(mode==1){
  float b=dot(ro,rd),h=b*b-dot(ro,ro)+1.;
  if(h<0.)return;
  normal=normalize(ro-rd*(b+sqrt(h)));uv=polar(normal);
 }else if(mode==2){
  vec3 inv=1./mix(rd,vec3(1e-6),lessThan(abs(rd),vec3(1e-6)));
  vec3 a=(-.77-ro)*inv,b=(.77-ro)*inv,lo=min(a,b),hi=max(a,b);
  float t=max(max(lo.x,lo.y),lo.z);
  if(t>min(min(hi.x,hi.y),hi.z))return;
  vec3 q=(ro+rd*t)/1.54;
  normal=-sign(rd)*step(vec3(t),lo);
  uv=.5+(lo.x==t?q.zy:lo.y==t?q.xz:q.xy);
 }else if(mode==3){
  if(abs(rd.z)<.0001||ro.z*rd.z>=0.)return;
  uv=(ro-rd*ro.z/rd.z).xy/vec2(2.3,1.55)+.5;
  if(any(greaterThan(abs(uv-.5),vec2(.5))))return;
 }else uv=polar(rd);
 uv=rotate(turn)*(uv-.5)*tiling+.5+offset;
 float l=mode==4||lighting==0.?1.:.38+.75*max(0.,dot(normal,orbit(normalize(vec3(-.5,lighting==1.?.65:1.6,1.)))));
 color=vec4(texture(imageMap,uv).rgb*l,1.);
}`;
function createProjector(gl) {
  const program = gl.createProgram(), tex = gl.createTexture();
  const dispose = () => {
    gl.deleteProgram(program);
    gl.deleteTexture(tex);
  };
  for (const [type, code] of [[gl.VERTEX_SHADER, vertexSource], [gl.FRAGMENT_SHADER, fragment]]) {
    const s = gl.createShader(type);
    gl.shaderSource(s, code);
    gl.compileShader(s);
    gl.attachShader(program, s);
    gl.deleteShader(s);
  }
  gl.linkProgram(program);
  if (!gl.getProgramParameter(program, gl.LINK_STATUS)) {
    const e = gl.getProgramInfoLog(program);
    dispose();
    throw Error(e);
  }
  const u = Object.fromEntries("resolution angles zoom mode tiling turn lighting offset".split(" ").map((k) => [k, gl.getUniformLocation(program, k)]));
  let w = 0, h = 0;
  function draw({ surface = "screen", yaw = 0.5, pitch = -0.25, zoom = 1, tiling = 1, turn = 0, lighting = 1, x = 0, y = 0 } = {}) {
    const mode = surfaces.indexOf(surface);
    if (!mode) return;
    if (mode < 0) throw Error("Unknown surface");
    gl.activeTexture(gl.TEXTURE0);
    gl.bindTexture(gl.TEXTURE_2D, tex);
    if (w !== gl.drawingBufferWidth || h !== gl.drawingBufferHeight) {
      w = gl.drawingBufferWidth;
      h = gl.drawingBufferHeight;
      gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGB8, w, h, 0, gl.RGB, gl.UNSIGNED_BYTE, null);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR);
    }
    gl.copyTexSubImage2D(gl.TEXTURE_2D, 0, 0, 0, 0, 0, w, h);
    gl.useProgram(program);
    gl.uniform2f(u.resolution, w, h);
    gl.uniform2f(u.angles, yaw, pitch);
    gl.uniform2f(u.offset, x, y);
    gl.uniform1i(u.mode, mode);
    for (const [k, v] of Object.entries({ zoom, tiling, turn, lighting })) gl.uniform1f(u[k], v);
    gl.drawArrays(gl.TRIANGLES, 0, 3);
    gl.bindTexture(gl.TEXTURE_2D, null);
  }
  return { draw, dispose };
}

// Shaders/converter/portable.js
var structures = {
  petals: "length(p)*K + 0.27*cos(A*atan(p.y,p.x)+t)",
  ripple: "length(p)*K + sin(p.x*A+t)*cos(p.y*A-t)",
  lattice: "sin(p.x*K+t)+cos(p.y*K-t)+sin((p.x+p.y)*A)",
  helix: "p.x*K+cos(p.y*A+t)*3.0+sin(p.x*A-t)",
  prism: "max(abs(p.x),abs(p.y))*K+sin(min(abs(p.x),abs(p.y))*A+t)",
  vortex: "log(length(p)+0.01)*K*0.25+A*atan(p.y,p.x)",
  cells: "length(fract(p*A)-0.5)*K+cos(length(p)*3.0-t)",
  facets: "(abs(p.x)+abs(p.y))*K+sin(atan(p.y,p.x)*A+t)"
};
var families = Object.keys(structures);
function compileRecipe(r, target = "glsl") {
  if (r?.version !== 1 || !families.includes(r.family) || !["glsl", "hlsl", "godot"].includes(target)) throw Error("Unsupported operation or target");
  const num = (k, min, max) => {
    const v = r[k];
    if (!Number.isFinite(v) || v < min || v > max) throw Error("Invalid " + k);
    return v.toFixed(5);
  };
  const form = structures[r.family].replaceAll("K", num("frequency", 2, 48)).replaceAll("A", num("arms", 2, 20));
  let fn = `vec3 llField(vec2 p,float t){
  t*=${num("speed", 0.05, 3)};
  vec2 q=p;
  for(int j=1;j<=${checkLayers(r.layers)};j++){
   float i=float(j);
   p+=${num("warp", 0, 1)}*vec2(sin(p.y*i*3.1+t),cos(p.x*i*3.7-t))/(i*i);
  }
  float phase=${form}-t;
  float wave=0.5+0.5*cos(phase);
  vec3 hue=0.5+0.5*cos(vec3(0.0,2.1,4.2)+${num("hue", 0, 6.29)}+phase*0.21+length(q));
  float line=pow(wave,${num("power", 2, 48)});
  return (0.09+wave*0.41+line)*hue+line*0.24;
}`;
  if (target === "hlsl") return fn.replaceAll("vec", "float").replaceAll("atan(", "atan2(").replaceAll("fract(", "frac(");
  if (target === "godot") return "shader_type spatial;\nrender_mode unshaded, cull_disabled;\nuniform float speed=1.0;\n" + fn + "\nvoid fragment(){ALBEDO=llField(UV*2.0-1.0,TIME*speed);}";
  return fn + "\nvoid mainImage(out vec4 c,in vec2 px){c=vec4(llField((2.0*px-uResolution)/min(uResolution.x,uResolution.y),uTime),1.0);}";
}
function checkLayers(n) {
  if (!Number.isInteger(n) || n < 1 || n > 6) throw Error("Invalid layers");
  return n;
}

// Shaders/exporters/archive.js
function archive(files) {
  const enc = new TextEncoder(), blocks = [], directory = [];
  let offset = 0;
  function bytes(...fields) {
    const out = [];
    for (let [number, length] of fields) for (let j = 0; j < length; j++) out.push(number >>> 8 * j & 255);
    return new Uint8Array(out);
  }
  for (const [path, value] of Object.entries(files)) {
    if (!/^[\w./-]+$/.test(path) || path.startsWith("/") || path.includes("..")) throw Error("Invalid file name");
    const name = enc.encode(path), data = enc.encode(value);
    let crc = -1;
    for (const b of data) {
      crc ^= b;
      for (let i = 0; i < 8; i++) crc = crc >>> 1 ^ (crc & 1 ? 3988292384 : 0);
    }
    const common = [[20, 2], [2048, 2], [0, 2], [0, 2], [33, 2], [~crc, 4], [data.length, 4], [data.length, 4], [name.length, 2], [0, 2]];
    const local = bytes([67324752, 4], ...common);
    blocks.push(local, name, data);
    directory.push(bytes([33639248, 4], [20, 2], ...common, [0, 2], [0, 2], [0, 2], [0, 4], [offset, 4]), name);
    offset += local.length + name.length + data.length;
  }
  const n = directory.length / 2;
  return new Blob([...blocks, ...directory, bytes([101010256, 4], [0, 4], [n, 2], [n, 2], [directory.reduce((s, b) => s + b.length, 0), 4], [offset, 4], [0, 2])], { type: "application/zip" });
}

// Shaders/exporters/index.js
function webglBundle({ item, source }) {
  const mode = item.renderMode;
  return { item, vertex: mode === "mesh" ? meshVertex : vertexSource, fragment: fragmentSource(source, mode), ...mode === "multipass" ? { updateVertex: vertexSource, update: fragmentSource(source, mode, true) } : {} };
}
function ionHlsl(source) {
  const lines = source.slice(0, source.indexOf("// Ion Vortex")).split("\n").filter((s) => /^(float h2|float noise2|float fb\(|vec2 uvp|vec3 tone)/.test(s));
  if (lines.length !== 5 || !source.includes("// Ion Vortex")) throw Error("Unexpected Ion Vortex dependencies");
  return `#define uResolution float2(1024.,1024.)
#define uTime (_Time.y * _Speed)
#define uQuality 1.0
float2 llRotate(float a,float2 p){return float2(cos(a)*p.x-sin(a)*p.y,sin(a)*p.x+cos(a)*p.y);}
` + (lines.join("\n") + "\n" + source.slice(source.indexOf("// Ion Vortex"))).replace(/rot\(([^()]+)\)\*([a-z]+)/g, "llRotate($1,$2)").replaceAll("vec", "float").replaceAll("fract(", "frac(").replaceAll("mix(", "lerp(").replaceAll("atan(", "atan2(").replaceAll("dFdy(", "ddy(").replaceAll("dFdx(", "ddx(").replaceAll("float3(1./2.2)", "float3(1./2.2,1./2.2,1./2.2)").replace(/\b(half|line|point|sample|linear|smooth|matrix|texture)\b/g, "ll_$1");
}
function unityShader({ item, source, recipe }, speed = 1) {
  if (!Number.isFinite(speed) || speed < 0 || speed > 4) throw Error("Invalid speed");
  const ion = item.id === 1 && item.hash === "ec61ba0c3421eeb3a5505709fb81aa067e77fad03f5b6580501de253907d2472";
  if (!ion && !recipe) throw Error("No portable program for this shader");
  const body = ion ? ionHlsl(source) : compileRecipe(recipe, "hlsl");
  const invoke = ion ? "float4 c; mainImage(c,i.uv*uResolution); return c;" : "return float4(llField(i.uv*2.0-1.0,_Time.y*_Speed),1.0);";
  return `Shader "Luminary/${String(item.uid).replace(/[^a-zA-Z0-9-]/g, "")}" {
 Properties { _Speed("Speed", Range(0,4)) = ${speed} }
 SubShader {
  Tags { "RenderPipeline"="UniversalPipeline" "RenderType"="Opaque" }
  Pass {
   Cull Off
   HLSLPROGRAM
   #pragma target 3.5
   #pragma vertex LLVert
   #pragma fragment LLFrag
   #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
   CBUFFER_START(UnityPerMaterial)
   float _Speed;
   CBUFFER_END
   struct LLInput { float4 pos:POSITION; float2 uv:TEXCOORD0; };
   struct LLOut { float4 pos:SV_POSITION; float2 uv:TEXCOORD0; };
   LLOut LLVert(LLInput v){LLOut o; o.pos=TransformObjectToHClip(v.pos.xyz);o.uv=v.uv;return o;}
   ${body}
   float4 LLFrag(LLOut i):SV_Target { ${invoke} }
   ENDHLSL
  }
 }
}`;
}
function unityArchive(asset, speed = 1) {
  const uid = asset.item.uid;
  if (!/^LL-SH-\d{5}$/.test(uid)) throw Error("Invalid shader identifier");
  const key = uid.replaceAll("-", ""), dir = "Assets/Luminary/" + uid;
  const script = `using UnityEngine;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine.SceneManagement;
public static class Setup${key} {
 [MenuItem("Luminary/Build ${uid} Demo")]
 public static void Build(){
  string root="${dir}/";
  var shader=AssetDatabase.LoadAssetAtPath<Shader>(root+"${uid}.shader");
  if(!shader || ShaderUtil.ShaderHasError(shader))throw new System.Exception("Check URP and compiler diagnostics");
  var path=AssetDatabase.GenerateUniqueAssetPath(root+"Preview.mat");
  var material=new Material(shader);
  AssetDatabase.CreateAsset(material,path);
  var scene=EditorSceneManager.NewScene(NewSceneSetup.EmptyScene,NewSceneMode.Additive);
  var obj=GameObject.CreatePrimitive(PrimitiveType.Sphere);
  SceneManager.MoveGameObjectToScene(obj,scene);
  obj.GetComponent<Renderer>().sharedMaterial=material;
  PrefabUtility.SaveAsPrefabAsset(obj,AssetDatabase.GenerateUniqueAssetPath(root+"Preview.prefab"));
  var cam=new GameObject("Camera",typeof(Camera));
  SceneManager.MoveGameObjectToScene(cam,scene);
  cam.transform.position=new Vector3(0,0,-1.6f);
  EditorSceneManager.SaveScene(scene,AssetDatabase.GenerateUniqueAssetPath(root+"Preview.unity"));
  EditorSceneManager.CloseScene(scene,true);
  AssetDatabase.SaveAssets();
  Selection.activeObject=material;
 }
}`;
  return archive({
    [dir + "/" + uid + ".shader"]: unityShader(asset, speed),
    [dir + "/Editor/Setup" + key + ".cs"]: script,
    [dir + "/Parameters.json"]: JSON.stringify({ speed, uid, mode: "UV projection" }),
    "README.txt": "Experimental Unity URP export. Copy Assets into a URP project. After import run Luminary > Build " + uid + " Demo to generate material, prefab and scene. UV projection only. Not tested in Unity. No additional license is granted by this package."
  });
}

// Shaders/loader/index.js
var root = new URL("../", import.meta.url);
async function sha256(buffer) {
  const bytes = new Uint8Array(await crypto.subtle.digest("SHA-256", buffer));
  return Array.from(bytes, (b) => b.toString(16).padStart(2, "0")).join("");
}
async function createLibrary({ base = root, fallback = [], limit = 48, timeout = 1e4, indexHash, signal } = {}) {
  const cache = /* @__PURE__ */ new Map();
  async function read(path, hash, abort, priority = "auto") {
    if (!/^(catalog\/(index|\d+)\.json|library\/[a-z0-9-]+\.glsl)$/.test(path)) throw Error("Unsafe asset path");
    abort?.throwIfAborted();
    const key = path + "@" + hash;
    if (cache.has(key)) return cache.get(key);
    let failure;
    for (const from of [base, ...fallback]) {
      try {
        const timer = AbortSignal.timeout(timeout);
        const r = await fetch(new URL(path, from), { signal: abort ? AbortSignal.any([timer, abort]) : timer, priority });
        if (!r.ok) throw Error(path + " HTTP " + r.status);
        const bytes = await r.arrayBuffer();
        if (hash && await sha256(bytes) !== hash) throw Error("Integrity mismatch " + path);
        const value = new TextDecoder().decode(bytes);
        if (limit > 0) {
          cache.set(key, value);
          if (cache.size > limit) cache.delete(cache.keys().next().value);
        }
        return value;
      } catch (e) {
        abort?.throwIfAborted();
        failure = e;
      }
    }
    throw failure;
  }
  const index = JSON.parse(await read("catalog/index.json", indexHash, signal));
  if (index.schema !== 1 || !index.pages.length) throw Error("Invalid library version");
  const ids = /* @__PURE__ */ new Map();
  for (const page2 of index.pages) {
    if (!/^[a-f0-9]{64}$/.test(page2.hash)) throw Error("Invalid catalog digest");
    for (const id of page2.ids) {
      if (ids.has(id)) throw Error("Duplicate ID");
      ids.set(id, page2);
    }
  }
  async function page(p, abort) {
    const rows = validateCatalog(JSON.parse(await read(p.path, p.hash, abort)));
    if (rows.length !== p.ids.length || rows.some((x, i) => x.id !== p.ids[i] || x.hash !== index.files[x.source])) throw Error("Invalid page");
    return rows;
  }
  async function catalog(abort) {
    return (await Promise.all(index.pages.map((p) => page(p, abort)))).flat();
  }
  async function text(path, abort, low) {
    const hash = index.files[path];
    if (!/^[a-f0-9]{64}$/.test(hash)) throw Error("Undeclared dependency " + path);
    return read(path, hash, abort, low ? "low" : "auto");
  }
  async function load(id, { signal: signal2 } = {}) {
    const p = ids.get(Number(id));
    if (!p) throw Error("Unknown shader " + id);
    const item = (await page(p, signal2)).find((x) => x.id === Number(id));
    const source = (await Promise.all([...item.dependencies, item.source].map((x) => text(x, signal2)))).join("\n");
    return { item, source, profile: index.profiles[item.profile], create: (gl) => createExperience(gl, item, source) };
  }
  return { catalog, text, load, size: ids.size, clear: () => cache.clear() };
}

// Shaders/viewer/studio.js
function studio(root2, gl, canvas, active, refresh, signal) {
  const form = root2.querySelector("#studio form");
  form.onsubmit = (e) => e.preventDefault();
  const field = (name) => form.elements.namedItem(name);
  const settings = () => Object.fromEntries([...new FormData(form)].map(([k, v]) => [k, k === "surface" ? v : +v]));
  let view, angle = 0.55, pitch = -0.28, time = 0, last = 0, paused = false;
  const info = root2.querySelector("#status");
  const triggers = [...form.querySelectorAll("[aria-controls]")];
  const popup = (b) => root2.getElementById(b.getAttribute("aria-controls"));
  function close() {
    for (const b of triggers) {
      popup(b).hidden = true;
      b.setAttribute("aria-expanded", "false");
    }
  }
  for (const b of triggers) {
    const list = popup(b), name = b.dataset.picker;
    if (name) {
      for (const option of field(name).options) {
        const choice = document.createElement("button");
        choice.type = "button";
        choice.textContent = option.text;
        choice.onclick = () => {
          field(name).value = option.value;
          close();
          update();
          refresh();
          b.focus();
          if (name === "surface") root2.host.dispatchEvent(new CustomEvent("surfacechange", { detail: { surface: option.value }, bubbles: true }));
        };
        list.append(choice);
      }
    }
    b.onclick = () => {
      const open2 = list.hidden;
      close();
      if (open2) {
        list.hidden = false;
        b.setAttribute("aria-expanded", "true");
        list.querySelector("[aria-pressed=true]")?.focus();
      }
    };
  }
  for (const event of ["pointerdown", "focusin"]) document.addEventListener(event, (e) => {
    if (!e.composedPath().includes(form)) close();
  }, { signal });
  form.onkeydown = (e) => {
    e.stopPropagation();
    const b = triggers.find((x) => !popup(x).hidden);
    if (!b) return;
    if (e.key === "Escape") {
      close();
      b.focus();
    }
    if (b.dataset.picker && ["ArrowUp", "ArrowDown"].includes(e.key)) {
      e.preventDefault();
      const options = [...popup(b).querySelectorAll("button:enabled")];
      options[(options.indexOf(e.target) + (e.key === "ArrowUp" ? -1 : 1) + options.length) % options.length].focus();
    }
  };
  function update() {
    const item = active()?.item;
    const projected = field("surface").value !== "screen";
    form.querySelector("fieldset").hidden = !projected;
    field("format").querySelector("[value=unity]").disabled = item?.id !== 1;
    if (item?.id !== 1 && field("format").value === "unity") field("format").value = "glsl";
    for (const b of triggers.filter((b2) => b2.dataset.picker)) {
      const select = field(b.dataset.picker), label = select.selectedOptions[0].text;
      b.querySelector("span").textContent = label;
      b.title = (select.name === "format" ? "Export format" : "Preview surface") + " \xB7 " + label;
      b.setAttribute("aria-label", b.title);
      [...popup(b).children].forEach((btn, i) => {
        btn.disabled = select.options[i].disabled;
        btn.setAttribute("aria-pressed", String(select.selectedIndex === i));
      });
    }
    field("download").disabled = !item;
  }
  form.oninput = () => {
    update();
    refresh();
  };
  form.onreset = () => {
    angle = 0.55;
    pitch = -0.28;
    paused = false;
    field("pause").textContent = "Pause";
    queueMicrotask(() => {
      update();
      refresh();
    });
  };
  field("pause").onclick = () => {
    paused = !paused;
    field("pause").textContent = paused ? "Resume" : "Pause";
    refresh();
  };
  field("download").onclick = () => {
    close();
    const asset = active();
    if (!asset) return;
    try {
      const mode = field("format").value;
      const file = mode === "unity" ? unityArchive(asset, +field("speed").value) : new Blob([mode === "glsl" ? asset.source : JSON.stringify(webglBundle(asset), null, 2)], { type: "text/plain" });
      const a = document.createElement("a");
      a.href = URL.createObjectURL(file);
      a.download = (asset.item.uid || asset.item.id) + "." + { unity: "zip", glsl: "glsl", webgl: "json" }[mode];
      a.click();
      setTimeout(() => URL.revokeObjectURL(a.href), 3e4);
    } catch (e) {
      info.textContent = e.message;
    }
  };
  canvas.onpointerdown = (e) => {
    if (field("surface").value !== "screen") canvas.setPointerCapture(e.pointerId);
  };
  canvas.onpointermove = (e) => {
    if (canvas.hasPointerCapture(e.pointerId)) {
      angle += e.movementX * 0.012;
      pitch = Math.min(1.45, Math.max(-1.45, pitch - e.movementY * 0.012));
      refresh();
    }
  };
  canvas.addEventListener("webglcontextlost", () => {
    view = null;
  });
  function surface(value) {
    if (!Array.from(field("surface").options).some((o) => o.value === value)) value = "screen";
    field("surface").value = value;
    update();
  }
  surface(root2.host.getAttribute("surface"));
  return {
    surface,
    dispose() {
      view?.dispose();
      view = null;
    },
    reset() {
      time = last = 0;
      update();
    },
    clock(seconds) {
      const dt = Math.max(0, seconds - last);
      last = seconds;
      if (!paused) {
        time += dt * Number(field("speed").value);
        if (field("rotate").checked) angle += dt * 0.4;
      }
      return time;
    },
    project() {
      if (field("surface").value === "screen") return;
      view ??= createProjector(gl);
      view.draw({ ...settings(), yaw: angle, pitch });
    }
  };
}

// Shaders/viewer/controls.html
var controls_default = '<canvas id="view" aria-label="Live shader artwork"></canvas><nav aria-label="Shader navigation"><button id="prev" aria-label="Previous shader" title="Previous shader" disabled>\u2190</button><button id="next" aria-label="Next shader" title="Next shader" disabled>\u2192</button><button id="filter-toggle" type="button" aria-label="Filter and sort shaders" aria-expanded="false" aria-controls="filter-panel" disabled><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"><path d="M3 6h18M6 12h12M9 18h6"/></svg></button></nav><section id="filter-panel" aria-label="Shader library" hidden><header><strong>Shader library</strong><span id="count"></span></header><label>Category<select id="category"></select></label><label>Tag<select id="tag"></select></label><label>Sort by<select id="sort"><option value="catalog">Catalog order</option><option value="newest">Newest</option><option value="name">Name A\u2013Z</option><option value="complexity">Complexity</option><option value="technique">Technique</option></select></label><label>Quality<select id="quality"><option value="auto">Auto</option><option value="standard">Standard</option><option value="high">High</option></select></label><p id="description"></p></section><div id="playback-controls" role="group" aria-label="Shader auto-advance"><button id="playback-slower" type="button" aria-label="Slower" title="Slower (Down Arrow)" disabled>\u2212</button><button id="playback-faster" type="button" aria-label="Faster" title="Faster (Up Arrow)" disabled>+</button><button id="playback-toggle" type="button" aria-label="Play shader slideshow" aria-pressed="false" title="Play (Space)" disabled><svg width="20" height="20" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path class="play-icon" d="M8 5v14l11-7z"/><path class="pause-icon" d="M7 5h4v14H7zm6 0h4v14h-4z"/></svg></button></div><a id="home" href="/" aria-label="Return home" title="Return home">\xD7</a><div id="studio"><form aria-label="Preview and export">\n<select hidden name="surface"><option value="screen">Screen</option><option value="sphere">Sphere</option><option value="cube">Cube</option><option value="plane">Plane</option><option value="skybox">Skybox</option></select><button type="button" data-picker="surface" aria-controls="surface-list" aria-expanded="false"><svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round" stroke-linecap="round" aria-hidden="true"><path d="M12 3 22 12 12 21 2 12Z"/></svg><span></span> \u25BE</button><div class="popup" id="surface-list" hidden></div>\n<select hidden name="format"><option value="glsl">GLSL</option><option value="webgl">WebGL</option><option value="unity">Unity URP beta</option></select><button type="button" data-picker="format" aria-controls="format-list" aria-expanded="false"><span></span> \u25BE</button><div class="popup" id="format-list" hidden></div>\n<button type="button" name="download" title="Download" aria-label="Download" disabled><svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round" stroke-linecap="round" aria-hidden="true"><path d="M12 3v13m-6-6 6 6 6-6M4 17v4h16v-4"/></svg></button><button type="button" aria-controls="advanced" aria-expanded="false" title="Advanced settings" aria-label="Advanced settings"><svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round" stroke-linecap="round" aria-hidden="true"><path d="M10 2h4l.6 2.6 2 .9 2.4-1.3 2.1 3.5-2 1.9.2 2.4 2.4 1.6-1.5 3.8-2.8-.5-1.7 1.6-.1 2.9-4 .6-1.2-2.6-2.2-.7-2.4 1.5-2.6-3.1 1.5-2.4-.6-2.3-2.5-1.3 1.1-4 2.9.2 1.7-1.6L10 2ZM15.5 12a3.5 3.5 0 1 1-7 0 3.5 3.5 0 1 1 7 0"/></svg></button><div class="popup" id="advanced" hidden>\n<fieldset hidden>\n<label>Zoom<input type="range" name="zoom" min=".45" max="2" step=".05" value="1"></label>\n<label>Tiling<input type="range" name="tiling" min=".25" max="5" step=".25" value="1"></label>\n<label>Rotation<input type="range" name="turn" min="-3.14" max="3.14" step=".01" value="0"></label>\n<label>Offset X<input type="range" name="x" min="-1" max="1" step=".01" value="0"></label>\n<label>Offset Y<input type="range" name="y" min="-1" max="1" step=".01" value="0"></label>\n<label>Lighting<select name="lighting"><option value="1">Studio</option><option value="2">Outdoor</option><option value="0">Unlit</option></select></label>\n<label>Auto orbit<input type="checkbox" name="rotate" value="1"></label>\n</fieldset>\n<label>Speed<input name="speed" type="range" value="1" min="0" max="3" step=".05"></label>\n<div><button name="pause" type="button">Pause</button><button type="reset">Reset view</button></div>\n</div></form></div>\n<output id="status" role="status" aria-live="polite"></output>';

// Shaders/viewer/gallery.css
var gallery_default = '*{box-sizing:border-box}:host{display:block;position:relative;isolation:isolate;container-type:size;margin:0;width:100%;height:100%;overflow:hidden;background:#090b15;color:white;font:16px Arial,sans-serif,sans-serif}canvas{display:block;width:100%;height:100%;position:absolute;inset:0}nav,#home{position:absolute;top:max(12px,env(safe-area-inset-top));z-index:1}nav{left:max(12px,env(safe-area-inset-left));display:flex;gap:4px}#home{right:max(12px,env(safe-area-inset-right))}button,#home{display:grid;place-items:center;width:44px;height:44px;border:0;border-radius:8px;background:#0005;color:white;text-shadow:0 1px 4px #000;font:30px/1 Arial,sans-serif,sans-serif;text-decoration:none;cursor:pointer;touch-action:manipulation}button:hover,#home:hover{background:#000a}button:focus-visible,#home:focus-visible{outline:2px solid white;outline-offset:2px}button:disabled{opacity:.35;cursor:default}#status{position:absolute;bottom:16px;left:50%;transform:translateX(-50%);max-width:90cqw;background:#111e;padding:8px 14px;border-radius:6px;text-align:center}#status:empty{display:none}\n#filter-panel{position:absolute;top:calc(max(12px,env(safe-area-inset-top)) + 52px);left:max(12px,env(safe-area-inset-left));z-index:3;width:min(280px,calc(100cqw - 24px));max-height:calc(100cqh - 80px);overflow:auto;padding:15px;background:rgba(12,15,23,.95);border:1px solid rgba(255,255,255,.18);border-radius:10px;box-shadow:0 12px 45px #0008;backdrop-filter:blur(16px);color-scheme:dark}#filter-panel[hidden]{display:none}#filter-panel header{display:flex;justify-content:space-between;align-items:center;font-size:14px;margin-bottom:12px}#count{font-size:11px;color:#b6bdcc}#filter-panel label{display:block;font-size:12px;color:#c6cbd5;margin:10px 0}#filter-panel select{width:100%;margin-top:4px;padding:8px;border:1px solid #ffffff25;border-radius:5px;background:#222733;color:#fff;font:14px Arial,sans-serif}#filter-panel select:focus-visible{outline:2px solid white}#description{font-size:11px;line-height:1.5;color:#c4c9d7;margin:12px 0 0;overflow-wrap:anywhere}\n#playback-controls{position:absolute;right:max(12px,env(safe-area-inset-right));bottom:max(12px,env(safe-area-inset-bottom));z-index:2;display:flex;gap:4px}#playback-controls button{font-size:23px}#playback-toggle .pause-icon,#playback-toggle[aria-pressed="true"] .play-icon{display:none}#playback-toggle[aria-pressed="true"] .pause-icon{display:inline}\n#view{touch-action:none}\n#studio{position:absolute;left:max(12px,env(safe-area-inset-left));bottom:max(12px,env(safe-area-inset-bottom));z-index:3}\n#studio form{display:flex;gap:4px;font:14px Arial,sans-serif}\n#studio button{font:inherit;display:flex;align-items:center;justify-content:center;gap:6px}\n#studio [data-picker]{width:auto;padding:0 11px;white-space:nowrap}\n#studio [aria-expanded=true]{background:#000b}\n#studio .popup{position:absolute;bottom:52px;left:0;background:#10131af5;padding:6px;border-radius:10px;max-height:calc(100cqh - 90px);overflow:auto;box-shadow:0 6px 24px #0005}\n#studio .popup button{width:100%;justify-content:flex-start;background:transparent;padding:0 12px}\n#studio .popup button:is(:hover,:focus-visible,[aria-pressed=true]){background:#ffffff20}\n#studio #format-list{left:84px}\n#studio #advanced{width:min(280px,90cqw);padding:13px}\n#advanced fieldset{border:0;margin:0;padding:0}\n#advanced label,#advanced div{display:flex;align-items:center;justify-content:space-between;gap:6px;margin:10px 0}\n#advanced input[type=range],#advanced select{width:55%;accent-color:white;color-scheme:dark}\n#studio #advanced button{background:#ffffff14;justify-content:center;white-space:nowrap}\n@container(max-width:560px){\n #studio form{font-size:12px}\n #studio form,#playback-controls{gap:1px}\n #studio form>button:not([data-picker]),#playback-controls button{width:34px}\n #studio [data-picker]{width:auto;padding:0 5px;gap:3px}\n #studio [data-picker] svg{width:14px}\n}\n@container(max-width:385px){\n #studio{left:4px}#playback-controls{right:4px}\n #studio [data-picker] svg{display:none}\n #studio [data-picker=format] span{max-width:48px;overflow:hidden;text-overflow:ellipsis}\n #studio form>button:not([data-picker]),#playback-controls button{max-width:25cqw}\n}\n\n:host([controls="none"]) :is(nav,#home,#studio,#playback-controls,#filter-panel){display:none}\n:host(:not([gallery])) #home{display:none}\n';

// Shaders/viewer/gallery.js
async function open({ base, fallback, indexHash, signal }) {
  const library = await createLibrary({ base, fallback, indexHash, timeout: 5500, signal });
  const rows = await library.catalog(signal);
  return { rows, text: library.text };
}
function mount(host, data, lifetime) {
  const root2 = host.shadowRoot;
  const page = host.hasAttribute("gallery");
  root2.innerHTML = "<style>" + gallery_default + "</style>" + controls_default;
  const listen = (target, event, handler) => target.addEventListener(event, handler, { signal: lifetime });
  const notify = (name, detail) => host.dispatchEvent(new CustomEvent(name, { detail, bubbles: true }));
  const requested = () => host.getAttribute("shader-id") ?? (page ? new URL(location.href).searchParams.get("shader-id") : null);
  const $ = (id) => root2.querySelector("#" + id), canvas = $("view"), status = $("status"), prev = $("prev"), next = $("next"), toggle = $("filter-toggle"), panel = $("filter-panel"), cat = $("category"), tag = $("tag"), sort = $("sort"), count = $("count"), description = $("description"), qualitySelect = $("quality");
  const gl = canvas.getContext("webgl2", { alpha: false, antialias: false, depth: true, powerPreference: "low-power" }), reduced = matchMedia("(prefers-reduced-motion: reduce)");
  const cookieName = "luminary_shader_id";
  let catalog = [], ordered = [], current = null, desired = null, request, generation = 0, frame = 0, start = 0, last = -Infinity, scale = 1, quality = 1, autoSlow = 0, hiddenAt = null;
  const PRELOAD_COUNT = 2, experienceCache = /* @__PURE__ */ new Map(), preloadJobs = /* @__PURE__ */ new Map();
  let preloadQueue = [], preloadRunning = false, activePreloadJob = null;
  let getText;
  const controls = studio(root2, gl, canvas, () => current, wake, lifetime);
  const slower = $("playback-slower"), faster = $("playback-faster"), playbackToggle = $("playback-toggle");
  const MIN_INTERVAL = 0.025, MAX_INTERVAL = 2, SPEED_FACTOR = 0.75;
  let playbackInterval = 0.5, playing = false, playbackTimer = null, selecting = false;
  function clearPlaybackTimer() {
    if (playbackTimer !== null) clearTimeout(playbackTimer);
    playbackTimer = null;
  }
  function updatePlaybackUI() {
    const enabled = ordered.length > 1 && !!gl && !gl.isContextLost();
    const interval = playbackInterval.toFixed(3) + "s";
    slower.disabled = !enabled || playbackInterval >= MAX_INTERVAL;
    faster.disabled = !enabled || playbackInterval <= MIN_INTERVAL;
    playbackToggle.disabled = !enabled;
    slower.title = "Slower (Down Arrow) \xB7 " + interval;
    faster.title = "Faster (Up Arrow) \xB7 " + interval;
    playbackToggle.setAttribute("aria-pressed", String(playing));
    playbackToggle.setAttribute("aria-label", playing ? "Pause shader slideshow" : "Play shader slideshow");
    playbackToggle.title = (playing ? "Pause" : "Play") + " (Space) \xB7 " + interval;
  }
  function schedulePlayback() {
    clearPlaybackTimer();
    if (!playing || selecting || document.hidden || !panel.hidden || ordered.length < 2 || !gl || gl.isContextLost()) return;
    playbackTimer = setTimeout(() => {
      playbackTimer = null;
      void navigate(1, "replace");
    }, playbackInterval * 1e3);
  }
  function pausePlayback() {
    playing = false;
    clearPlaybackTimer();
    updatePlaybackUI();
  }
  function togglePlayback() {
    if (playing) {
      pausePlayback();
      return;
    }
    if (playbackToggle.disabled) return;
    playing = true;
    updatePlaybackUI();
    schedulePlayback();
  }
  function changePlayback(delta) {
    if (playbackToggle.disabled) return;
    const next2 = delta < 0 ? playbackInterval * SPEED_FACTOR : playbackInterval / SPEED_FACTOR;
    playbackInterval = Math.min(MAX_INTERVAL, Math.max(MIN_INTERVAL, next2));
    updatePlaybackUI();
    schedulePlayback();
  }
  slower.onclick = () => changePlayback(1);
  faster.onclick = () => changePlayback(-1);
  playbackToggle.onclick = togglePlayback;
  function remembered() {
    if (!page) return null;
    try {
      return document.cookie.split(";").map((s) => s.trim()).find((s) => s.startsWith(cookieName + "="))?.slice(cookieName.length + 1) ?? null;
    } catch {
      return null;
    }
  }
  function remember(id) {
    if (!page) return;
    try {
      document.cookie = cookieName + "=" + id + "; Path=/shaders/; Max-Age=31536000; SameSite=Lax" + (location.protocol === "https:" ? "; Secure" : "");
    } catch {
    }
  }
  function setUrl(id, mode) {
    if (!page) return;
    const url = new URL(location.href);
    url.searchParams.set("shader-id", String(id));
    if (url.href !== location.href) history[mode + "State"](null, "", url);
  }
  function resize() {
    const w = Math.max(1, canvas.clientWidth), h = Math.max(1, canvas.clientHeight), cap = current?.item.complexity === "advanced" ? 64e4 : 921600;
    const d = Math.min(devicePixelRatio || 1, 1.5, Math.sqrt(cap / (w * h))) * scale;
    const x = Math.max(1, Math.floor(w * d)), y = Math.max(1, Math.floor(h * d));
    if (canvas.width !== x || canvas.height !== y) {
      canvas.width = x;
      canvas.height = y;
    }
  }
  function draw(now) {
    if (!current || document.hidden || gl.isContextLost() || now - last < 1e3 / 30 - 1) return;
    const elapsed = now - last;
    last = now;
    resize();
    current.draw(canvas.width, canvas.height, controls.clock(reduced.matches ? 0 : Math.max(0, (now - start) / 1e3)), quality, reduced.matches);
    controls.project();
    if (!current.remembered && !gl.isContextLost() && gl.getError() === gl.NO_ERROR) {
      current.remembered = true;
      remember(current.item.id);
    }
    if (qualitySelect.value === "auto" && Number.isFinite(elapsed)) {
      autoSlow = elapsed > 70 ? autoSlow + 1 : Math.max(0, autoSlow - 1);
      if (autoSlow >= 12) {
        scale = Math.max(0.48, scale * 0.85);
        quality = Math.max(0, quality - 0.25);
        autoSlow = 0;
      }
    }
  }
  function tick(now) {
    frame = 0;
    try {
      draw(now);
    } catch (e) {
      console.error(e);
      status.textContent = "Rendering interrupted. Select another shader.";
      return;
    }
    if (!document.hidden && !reduced.matches && current && !gl.isContextLost()) frame = requestAnimationFrame(tick);
  }
  function wake() {
    if (lifetime.aborted) return;
    if (frame) cancelAnimationFrame(frame);
    frame = 0;
    last = -Infinity;
    if (!document.hidden) tick(performance.now());
  }
  function describe() {
    description.textContent = current ? current.item.name + " \xB7 " + current.item.tags.join(" \xB7 ") : "";
  }
  function waitForIdle(signal) {
    return new Promise((resolve, reject) => {
      if (signal?.aborted) {
        reject(new DOMException("Shader preload aborted", "AbortError"));
        return;
      }
      let handle = null;
      const idle = typeof requestIdleCallback === "function";
      const cleanup = () => signal?.removeEventListener("abort", abort);
      const finish = () => {
        cleanup();
        resolve();
      };
      const abort = () => {
        if (idle && handle !== null) cancelIdleCallback(handle);
        else if (handle !== null) clearTimeout(handle);
        cleanup();
        reject(new DOMException("Shader preload aborted", "AbortError"));
      };
      if (idle) handle = requestIdleCallback(finish, { timeout: 1200 });
      else handle = setTimeout(finish, 32);
      signal?.addEventListener("abort", abort, { once: true });
    });
  }
  function neighborItems(id) {
    const index = ordered.findIndex((x) => x.id === id);
    if (index < 0 || ordered.length < 2) return [];
    const result = [];
    for (const i of [(index + 1) % ordered.length, (index - 1 + ordered.length) % ordered.length]) {
      const item = ordered[i];
      if (item.id !== id && !result.some((x) => x.id === item.id)) result.push(item);
      if (result.length >= PRELOAD_COUNT) break;
    }
    return result;
  }
  function isPreloadTarget(id) {
    return !!current && neighborItems(current.item.id).some((x) => x.id === id);
  }
  async function preloadOne(job) {
    const { item, controller } = job, signal = controller.signal;
    try {
      await waitForIdle(signal);
      if (signal.aborted || !isPreloadTarget(item.id) || gl.isContextLost()) return null;
      const paths = [...item.dependencies, item.source];
      const parts = await Promise.all(paths.map((path) => getText(path, signal, true)));
      if (signal.aborted || !isPreloadTarget(item.id) || gl.isContextLost()) return null;
      const source = parts.join("\n");
      const experience = await prepareExperience(gl, item, source, signal);
      if (signal.aborted || !isPreloadTarget(item.id) || gl.isContextLost()) {
        experience.dispose();
        return null;
      }
      const entry = { item, source, experience };
      experienceCache.set(item.id, entry);
      return entry;
    } catch (e) {
      if (e.name !== "AbortError") console.warn("Shader preload failed for " + item.id, e);
      return null;
    }
  }
  async function pumpPreloads() {
    if (preloadRunning) return;
    preloadRunning = true;
    while (preloadQueue.length) {
      const job = preloadQueue.shift();
      activePreloadJob = job;
      let entry = null;
      try {
        entry = await preloadOne(job);
      } catch (e) {
        console.warn("Shader preload queue failed", e);
      } finally {
        job.resolve(entry);
        if (preloadJobs.get(job.item.id) === job) preloadJobs.delete(job.item.id);
        activePreloadJob = null;
        if (job.controller.signal.aborted && current && !document.hidden) {
          if (typeof queueMicrotask === "function") queueMicrotask(syncPreloads);
          else Promise.resolve().then(syncPreloads);
        }
      }
    }
    preloadRunning = false;
  }
  function queuePreload(item) {
    const controller = new AbortController();
    let resolve;
    const job = { item, controller, promise: new Promise((r) => {
      resolve = r;
    }), resolve: null };
    job.resolve = resolve;
    preloadJobs.set(item.id, job);
    preloadQueue.push(job);
    void pumpPreloads();
  }
  function prioritizePreload(id) {
    const job = preloadJobs.get(id);
    if (!job) return;
    const index = preloadQueue.indexOf(job);
    if (index > 0) {
      preloadQueue.splice(index, 1);
      preloadQueue.unshift(job);
    }
    if (activePreloadJob && activePreloadJob !== job) activePreloadJob.controller.abort();
  }
  function abortPreloads() {
    for (const job of preloadJobs.values()) job.controller.abort();
  }
  function syncPreloads() {
    if (!current || !gl || gl.isContextLost()) return;
    const neighbors = neighborItems(current.item.id), keep = /* @__PURE__ */ new Set([current.item.id, ...neighbors.map((x) => x.id)]);
    for (const [id, entry] of experienceCache) {
      if (!keep.has(id)) {
        if (entry.experience !== current) entry.experience.dispose();
        experienceCache.delete(id);
      }
    }
    for (const [id, job] of preloadJobs) if (!keep.has(id)) job.controller.abort();
    if (document.hidden) return;
    for (const item of neighbors) if (!experienceCache.has(item.id) && !preloadJobs.has(item.id)) queuePreload(item);
  }
  async function select(id, mode = "push", force = false) {
    const item = catalog.find((x) => x.id === id);
    if (!item || !gl) return;
    clearPlaybackTimer();
    selecting = true;
    desired = id;
    request?.abort();
    request = new AbortController();
    const signal = request.signal, token = ++generation;
    status.textContent = "";
    let candidate = null, candidateEntry = null, old = current, committed = false;
    try {
      if (!force) candidateEntry = experienceCache.get(id) || null;
      if (!candidateEntry && !force) {
        const pending = preloadJobs.get(id);
        if (pending) {
          prioritizePreload(id);
          candidateEntry = await pending.promise;
        }
      }
      if (token !== generation || gl.isContextLost()) return;
      if (!candidateEntry) {
        const paths = [...item.dependencies, item.source];
        const parts = await Promise.all(paths.map((path) => getText(path, signal)));
        if (token !== generation || gl.isContextLost()) return;
        const source = parts.join("\n");
        candidateEntry = { item, source, experience: createExperience(gl, item, source) };
      }
      if (token !== generation) {
        if (candidateEntry.experience !== old && !experienceCache.has(id)) candidateEntry.experience.dispose();
        return;
      }
      candidate = candidateEntry.experience;
      const previousEntry = experienceCache.get(id);
      current = candidate;
      current.remembered = false;
      scale = qualitySelect.value === "standard" ? 0.7 : 1;
      quality = qualitySelect.value === "standard" ? 0 : 1;
      autoSlow = 0;
      start = performance.now();
      resize();
      current.draw(canvas.width, canvas.height, 0, quality, reduced.matches);
      const err = gl.getError();
      if (err !== gl.NO_ERROR) {
        current = old;
        if (candidate !== old) {
          if (experienceCache.get(id) === candidateEntry) experienceCache.delete(id);
          candidate.dispose();
        }
        candidate = null;
        throw Error("WebGL draw error " + err);
      }
      experienceCache.set(id, candidateEntry);
      if (previousEntry && previousEntry.experience === old && old !== candidate) old.dispose();
      committed = true;
      controls.reset();
      remember(id);
      current.remembered = true;
      if (page) document.title = item.name + " \u2014 Luminary Labs";
      canvas.setAttribute("aria-label", item.name);
      setUrl(id, mode === "pop" ? "replace" : mode);
      describe();
      wake();
      syncPreloads();
      notify("shaderchange", { id: item.id, name: item.name });
    } catch (e) {
      if (token !== generation || e.name === "AbortError") {
        if (!committed && candidate && candidate !== old && !experienceCache.has(id)) candidate.dispose();
        return;
      }
      if (!committed && candidate && candidate !== old) {
        if (experienceCache.get(id)?.experience === candidate) experienceCache.delete(id);
        candidate.dispose();
        if (current === candidate) current = old;
      }
      console.error(e);
      status.textContent = "Shader unavailable. Use an arrow to continue.";
      if (current) wake();
    } finally {
      if (token === generation) {
        selecting = false;
        schedulePlayback();
      }
    }
  }
  function options(el, items, first) {
    el.replaceChildren(new Option(first, ""), ...items.map(([v, n]) => new Option(n, v)));
  }
  function tagOptions() {
    const previous = tag.value;
    const set = [...new Set(catalog.filter((r) => !cat.value || r.category === cat.value).flatMap((r) => r.tags))].sort();
    options(tag, set.map((x) => [x, x.replaceAll("-", " ")]), "All techniques & themes");
    if (set.includes(previous)) tag.value = previous;
  }
  function updateOrder({ choose = true } = {}) {
    ordered = orderCatalog(catalog, { category: cat.value, tag: tag.value, sort: sort.value });
    count.textContent = ordered.length + " / " + catalog.length + " shaders";
    prev.disabled = next.disabled = ordered.length < 2;
    if (ordered.length < 2) pausePlayback();
    else {
      updatePlaybackUI();
      schedulePlayback();
    }
    if (!ordered.length) {
      status.textContent = "No matching shaders.";
      syncPreloads();
      return;
    }
    if (choose && !ordered.some((x) => x.id === desired)) select(ordered[0].id);
    else syncPreloads();
  }
  function navigate(delta, mode = "push") {
    if (!ordered.length) return;
    let i = ordered.findIndex((x) => x.id === desired);
    if (i < 0) i = delta > 0 ? -1 : 0;
    return select(ordered[(i + delta + ordered.length) % ordered.length].id, mode);
  }
  function openMenu(open2) {
    panel.hidden = !open2;
    toggle.setAttribute("aria-expanded", String(open2));
    if (open2) {
      describe();
      cat.focus();
    }
    schedulePlayback();
  }
  function resetFilters() {
    cat.value = "";
    tagOptions();
    tag.value = "";
    updateOrder({ choose: false });
  }
  prev.onclick = () => navigate(-1);
  next.onclick = () => navigate(1);
  toggle.onclick = () => openMenu(panel.hidden);
  cat.onchange = () => {
    tagOptions();
    updateOrder();
    openMenu(false);
    toggle.focus();
  };
  tag.onchange = sort.onchange = () => {
    updateOrder();
    openMenu(false);
    toggle.focus();
  };
  qualitySelect.onchange = () => {
    scale = qualitySelect.value === "standard" ? 0.7 : 1;
    quality = qualitySelect.value === "standard" ? 0 : 1;
    autoSlow = 0;
    wake();
    openMenu(false);
    toggle.focus();
  };
  listen(document, "pointerdown", (e) => {
    if (!panel.hidden && !e.composedPath().includes(panel) && !e.composedPath().includes(toggle)) openMenu(false);
  });
  async function copy() {
    if (!current) return;
    try {
      await navigator.clipboard.writeText(current.source);
      status.textContent = "Shader source copied";
      setTimeout(() => {
        if (status.textContent === "Shader source copied") status.textContent = "";
      }, 1400);
    } catch {
      status.textContent = "Copy unavailable in this browser.";
    }
  }
  listen(page ? window : root2, "keydown", (e) => {
    const target = e.composedPath()[0];
    if (e.defaultPrevented || host.getAttribute("controls") === "none") return;
    if (page && e.composedPath().some((x) => x instanceof HTMLElement && x.localName === "shader-viewer" && x !== host)) return;
    if (e.key === "Escape") {
      if (!panel.hidden) {
        openMenu(false);
        toggle.focus();
      } else if (page) location.assign("/");
      return;
    }
    if (e.altKey || e.ctrlKey || e.metaKey || e.repeat || ["SELECT", "INPUT", "TEXTAREA", "BUTTON"].includes(root2.activeElement?.tagName) && !panel.hidden) return;
    if (target?.isContentEditable || ["SELECT", "INPUT", "TEXTAREA"].includes(target?.tagName)) return;
    if (e.code === "Space" || e.key === " ") {
      e.preventDefault();
      togglePlayback();
    } else if (e.key === "ArrowUp" || e.key === "ArrowDown") {
      e.preventDefault();
      changePlayback(e.key === "ArrowUp" ? -1 : 1);
    } else if (e.key === "ArrowLeft" || e.key === "ArrowRight") {
      e.preventDefault();
      navigate(e.key === "ArrowLeft" ? -1 : 1);
    } else if (e.key.toLowerCase() === "c") copy();
  });
  if (page) listen(window, "popstate", () => {
    if (!catalog.length) return;
    const id = resolveId(catalog, new URL(location.href).searchParams.get("shader-id"), remembered());
    if (!ordered.some((r) => r.id === id)) resetFilters();
    select(id, "pop");
  });
  listen(window, "resize", wake);
  listen(document, "visibilitychange", () => {
    if (document.hidden) {
      clearPlaybackTimer();
      abortPreloads();
      hiddenAt = performance.now();
      if (frame) cancelAnimationFrame(frame);
      frame = 0;
    } else {
      if (hiddenAt !== null) {
        start += performance.now() - hiddenAt;
        hiddenAt = null;
      }
      wake();
      schedulePlayback();
      syncPreloads();
    }
  });
  listen(reduced, "change", () => {
    if (current && current.mode === "multipass") select(current.item.id, "replace", true);
    else wake();
  });
  canvas.addEventListener("webglcontextlost", (e) => {
    e.preventDefault();
    request?.abort();
    abortPreloads();
    generation++;
    selecting = false;
    pausePlayback();
    current = null;
    experienceCache.clear();
    if (frame) cancelAnimationFrame(frame);
    frame = 0;
    status.textContent = "Graphics context lost. Waiting for recovery.";
  });
  canvas.addEventListener("webglcontextrestored", () => {
    updatePlaybackUI();
    if (catalog.length) select(desired ?? catalog[0].id, "replace");
  });
  async function init() {
    if (!gl) {
      status.textContent = "WebGL 2 is unavailable on this device.";
      return;
    }
    try {
      getText = data.text;
      catalog = validateCatalog(data.rows);
      options(cat, Object.entries(categories).filter(([k]) => catalog.some((x) => x.category === k)), "All shaders");
      tagOptions();
      updateOrder({ choose: false });
      toggle.disabled = false;
      await select(resolveId(catalog, requested(), remembered()), "replace");
      if (current && !lifetime.aborted && host.hasAttribute("autoplay")) togglePlayback();
    } catch (e) {
      console.error(e);
      status.textContent = "Shader catalog unavailable.";
    }
  }
  const observer = new ResizeObserver(wake);
  observer.observe(host);
  lifetime.addEventListener("abort", () => {
    observer.disconnect();
    clearPlaybackTimer();
    generation++;
    request?.abort();
    abortPreloads();
    if (frame) cancelAnimationFrame(frame);
    for (const entry of experienceCache.values()) entry.experience.dispose();
    experienceCache.clear();
    current = null;
    controls.dispose();
  }, { once: true });
  init();
  return {
    get id() {
      return current?.item.id ?? null;
    },
    select(id) {
      if (!ordered.some((item) => item.id === Number(id))) resetFilters();
      return select(resolveId(catalog, String(id), null));
    },
    surface(value) {
      controls.surface(value);
      wake();
    }
  };
}
export {
  mount,
  open
};
