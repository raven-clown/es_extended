// The two badges as solid things: they meet, the one of the loser breaks into pieces, the other one stays and turns.
// createClash draws one moment of it, everything it takes from the graphics card is given back with free()

export const TIMES = { hit: 520, letters: 1000, line: 1750, fade: 3150, fly: 3250, land: 4050, end: 5200 };

const HALF = 0.56;
const BOX = [[-HALF, HALF], [-HALF, -HALF], [HALF, -HALF], [HALF, HALF]];
const DEEP = { whole: [72, 0.085], piece: [40, 0.055] };
const PIECES = 34;
const SPARKS = 80;
// Units of the scene from the middle of the screen to its upper edge
const VIEW = Math.tan(0.33) * 5;
const STRIDE = 9;

const clamp = (x) => Math.max(0, Math.min(1, x));
export const part = (t, from, to) => clamp((t - from) / (to - from));
export const ease = (x) => 1 - (1 - x) ** 5;
export const mix = (a, b, x) => a + (b - a) * x;

// The same pieces every time
function dice(seed) {
  let value = seed;
  return () => (value = (value * 16807) % 2147483647) / 2147483647;
}

// Keeps the part of a shape on one side of a line
export function cut(shape, [nx, ny], reach) {
  const out = [];
  shape.forEach((p, i) => {
    const q = shape[(i + 1) % shape.length];
    const a = p[0] * nx + p[1] * ny - reach;
    const b = q[0] * nx + q[1] * ny - reach;
    if (a <= 0) out.push(p);
    if (a * b < 0) out.push([mix(p[0], q[0], a / (a - b)), mix(p[1], q[1], a / (a - b))]);
  });
  return out;
}

export function pieces(count, random) {
  const seeds = Array.from({ length: count }, () => [mix(-HALF, HALF, random()), mix(-HALF, HALF, random())]);
  return seeds
    .map((p, i) => seeds.reduce((shape, q, j) => (i === j || shape.length === 0 ? shape : cut(shape, [q[0] - p[0], q[1] - p[1]], (q[0] ** 2 + q[1] ** 2 - p[0] ** 2 - p[1] ** 2) / 2)), BOX))
    .filter((shape) => shape.length > 2);
}

// Many thin layers of the picture make it look solid. kind 1 is the front, 3 the edge, 2 a spark
function solid(shape, [layers, depth], [cx, cy] = [0, 0]) {
  const out = [];
  const layer = (z, kind, flip) => {
    for (let i = 1; i < shape.length - 1; i += 1) {
      for (const [x, y] of flip ? [shape[0], shape[i + 1], shape[i]] : [shape[0], shape[i], shape[i + 1]]) {
        out.push(x - cx, y - cy, z, 0, 0, flip ? -1 : 1, (x + HALF) / (2 * HALF), (HALF - y) / (2 * HALF), kind);
      }
    }
  };
  layer(-depth, 1, true);
  for (let i = 1; i < layers; i += 1) layer(mix(-depth, depth, i / layers), 3);
  layer(depth, 1);
  return out;
}

const VERTEX = `attribute vec3 place, normal; attribute vec2 spot; attribute float kind;
uniform mat4 lens, model; varying vec3 turned, eye, right, up; varying vec2 at; varying float what;
void main() {
  vec4 seen = model * vec4(place, 1.0);
  right = mat3(model) * vec3(1.0, 0.0, 0.0); up = mat3(model) * vec3(0.0, 1.0, 0.0);
  eye = seen.xyz; turned = mat3(model) * normal; at = spot; what = kind;
  gl_Position = lens * seen;
}`;

// A studio with a few lamps is reflected, one more light runs over it once
const FRAGMENT = `precision highp float;
varying vec3 turned, eye, right, up; varying vec2 at; varying float what;
uniform vec3 color; uniform sampler2D picture; uniform float sweep, alpha, flash;
float lamp(float x, float a, float b, float soft) { return smoothstep(a - soft, a + soft, x) * (1.0 - smoothstep(b - soft, b + soft, x)); }
vec3 studio(vec3 r) {
  vec3 c = mix(vec3(.02, .03, .06), vec3(.30, .38, .50), smoothstep(-.7, .9, r.y));
  c += lamp(r.y, .35, .72, .05) * 1.25 + lamp(r.x, -.85, -.6, .06) * vec3(.8, .95, 1.1) + lamp(r.x, .55, .7, .05) * .7;
  return c + lamp(r.x + r.y * .6, sweep - .12, sweep + .12, .07) * 2.2;
}
vec2 slope(float d, float level) {
  return vec2(texture2D(picture, at + vec2(d, 0.0), level).a - texture2D(picture, at - vec2(d, 0.0), level).a, texture2D(picture, at + vec2(0.0, d), level).a - texture2D(picture, at - vec2(0.0, d), level).a);
}
void main() {
  if (what > 1.5 && what < 2.5) { gl_FragColor = vec4(mix(color, vec3(1.0), .6) * alpha, 0.0); return; }
  vec4 paint = texture2D(picture, at);
  if (paint.a < .5) discard;
  bool edge = what > 2.5;
  vec3 n = normalize(turned), v = normalize(-eye);
  if (dot(n, v) < 0.0) n = -n;
  vec2 g = edge ? slope(.03, 4.0) : slope(.005, 0.0);
  vec3 lean = -right * g.x + up * g.y;
  n = edge ? normalize(lean + n * .02) : normalize(n + lean * .5);
  vec3 light = studio(reflect(-v, n));
  float day = max(dot(n, normalize(vec3(-.3, .7, .8))), 0.0);
  vec3 c = edge ? mix(color, vec3(.75, .84, .94), .35) * (.1 + light * .85 + day * .25) : paint.rgb * (.62 + .46 * day) + light * .13;
  c += flash * vec3(.8, .92, 1.0);
  gl_FragColor = vec4(c / (1.0 + c * .28) * 1.18 * alpha, alpha);
}`;

function times(a, b) {
  const out = new Float32Array(16);
  for (let column = 0; column < 4; column += 1) for (let row = 0; row < 4; row += 1) for (let k = 0; k < 4; k += 1) out[column * 4 + row] += a[k * 4 + row] * b[column * 4 + k];
  return out;
}

function placed({ x = 0, y = 0, z = 0, rx = 0, ry = 0, rz = 0, w = 1, h = w }) {
  const [cx, sx, cy, sy, cz, sz] = [Math.cos(rx), Math.sin(rx), Math.cos(ry), Math.sin(ry), Math.cos(rz), Math.sin(rz)];
  const turnX = [1, 0, 0, 0, 0, cx, sx, 0, 0, -sx, cx, 0, 0, 0, 0, 1];
  const turnY = [cy, 0, -sy, 0, 0, 1, 0, 0, sy, 0, cy, 0, 0, 0, 0, 1];
  const turnZ = [cz, sz, 0, 0, -sz, cz, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1];
  const grown = [w, 0, 0, 0, 0, h, 0, 0, 0, 0, w, 0, 0, 0, 0, 1];
  return times([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, x, y, z - 5, 1], times(turnZ, times(turnY, times(turnX, grown))));
}

// left and right are { canvas, color }, right loses unless it is a draw. land is where the winner flies to: { x, y, size } in pixels from the middle
export function createClash(canvas, { left, right, draw, unit, land }) {
  const gl = canvas.getContext("webgl", { alpha: true, antialias: true, premultipliedAlpha: true, powerPreference: "high-performance" });
  if (!gl) return null;
  const random = dice(7);
  const buffers = [];
  const textures = [];
  const shaders = [];

  const compile = (kind, text) => {
    const shader = gl.createShader(kind);
    gl.shaderSource(shader, text);
    gl.compileShader(shader);
    shaders.push(shader);
    return shader;
  };
  const program = gl.createProgram();
  gl.attachShader(program, compile(gl.VERTEX_SHADER, VERTEX));
  gl.attachShader(program, compile(gl.FRAGMENT_SHADER, FRAGMENT));
  gl.linkProgram(program);

  let gone = false;
  function free() {
    if (gone) return;
    gone = true;
    for (const buffer of buffers) gl.deleteBuffer(buffer);
    for (const texture of textures) gl.deleteTexture(texture);
    for (const shader of shaders) gl.deleteShader(shader);
    gl.deleteProgram(program);
    gl.getExtension("WEBGL_lose_context")?.loseContext();
  }
  if (!gl.getProgramParameter(program, gl.LINK_STATUS)) {
    free();
    return null;
  }
  gl.useProgram(program);

  const input = Object.fromEntries(["place", "normal", "spot", "kind"].map((name) => [name, gl.getAttribLocation(program, name)]));
  const set = Object.fromEntries(["lens", "model", "color", "sweep", "alpha", "flash"].map((name) => [name, gl.getUniformLocation(program, name)]));
  const load = (list) => {
    const buffer = gl.createBuffer();
    buffers.push(buffer);
    gl.bindBuffer(gl.ARRAY_BUFFER, buffer);
    gl.bufferData(gl.ARRAY_BUFFER, new Float32Array(list), gl.STATIC_DRAW);
    return { buffer, count: list.length / STRIDE };
  };
  const paint = (source) => {
    const texture = gl.createTexture();
    textures.push(texture);
    gl.bindTexture(gl.TEXTURE_2D, texture);
    gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, source);
    gl.generateMipmap(gl.TEXTURE_2D);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR_MIPMAP_LINEAR);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
    return texture;
  };

  const whole = load(solid(BOX, DEEP.whole));
  const spark = load([[-1, 0], [0.6, -0.06], [1, 0], [-1, 0], [1, 0], [0.6, 0.06]].flatMap(([x, y]) => [x, y, 0, 0, 0, 1, 0, 0, 2]));
  const broken = draw
    ? []
    : pieces(PIECES, random).map((shape) => {
        const middle = shape.reduce(([x, y], p) => [x + p[0] / shape.length, y + p[1] / shape.length], [0, 0]);
        return {
          mesh: load(solid(shape, DEEP.piece, middle)), middle,
          way: [0.9 + middle[0] * 2.2 + random() * 1.6, middle[1] * 3.4 + (random() - 0.4) * 1.2, 0.6 + random() * 3.4], turn: [random() * 7 - 3.5, random() * 7 - 3.5, random() * 5 - 2.5],
        };
      });
  const sparks = Array.from({ length: SPARKS }, () => ({ angle: random() * 6.283, fast: 0.6 + random() * 2.6, z: random() * 2.4 - 0.6, long: 0.05 + random() * 0.14, lives: 0.5 + random() * 0.9 }));
  const pictures = [paint(left.canvas), paint(right.canvas)];
  const colors = [left.color, right.color].map((color) => color.map((v) => v / 255));

  // One pixel of the 1080 layout in units of the scene
  const pixel = VIEW / 540;
  const high = 5 / ((canvas.clientHeight / (1080 * unit)) * VIEW);
  const wide = (high * canvas.clientHeight) / canvas.clientWidth;
  const [near, far] = [0.1, 30];
  gl.viewport(0, 0, canvas.width, canvas.height);
  gl.uniformMatrix4fv(set.lens, false, [wide, 0, 0, 0, 0, high, 0, 0, 0, 0, (far + near) / (near - far), -1, 0, 0, (2 * far * near) / (near - far), 0]);
  gl.enable(gl.DEPTH_TEST);
  gl.enable(gl.BLEND);
  gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA);
  gl.clearColor(0, 0, 0, 0);

  function put(mesh, model, side, { sweep = -3, alpha = 1, flash = 0, color = colors[side] } = {}) {
    gl.bindBuffer(gl.ARRAY_BUFFER, mesh.buffer);
    [["place", 3, 0], ["normal", 3, 12], ["spot", 2, 24], ["kind", 1, 32]].forEach(([name, size, offset]) => {
      gl.enableVertexAttribArray(input[name]);
      gl.vertexAttribPointer(input[name], size, gl.FLOAT, false, STRIDE * 4, offset);
    });
    gl.bindTexture(gl.TEXTURE_2D, pictures[side]);
    gl.uniformMatrix4fv(set.model, false, placed(model));
    gl.uniform3fv(set.color, color);
    gl.uniform1f(set.sweep, sweep);
    gl.uniform1f(set.alpha, alpha);
    gl.uniform1f(set.flash, flash);
    gl.drawArrays(gl.TRIANGLES, 0, mesh.count);
  }

  const target = { x: land.x * pixel, y: -land.y * pixel, w: (land.size * pixel) / (2 * HALF) };

  function meet(t) {
    const k = clamp(t / TIMES.hit) ** 1.7;
    for (const [side, way] of [[0, -1], [1, 1]]) {
      put(whole, { x: way * mix(3.5, 0.52, k), y: -way * mix(0.5, 0, k), z: mix(1.6, 0, k), rx: way * mix(0.7, 0, k), ry: way * mix(2.6, -0.55, k), rz: -way * mix(0.5, 0, k), w: 1.15 }, side);
    }
  }

  function apart(t, s) {
    const k = ease(clamp(s / 1.2));
    const sway = Math.sin(s * 0.9) * 0.12 * part(t, 1500, 2600);
    const alpha = 1 - part(t, TIMES.fly, TIMES.land);
    for (const [side, way] of [[0, -1], [1, 1]]) {
      put(whole, { x: way * mix(0.52, 0.95, k), y: mix(0, 0.42, k), ry: way * mix(-0.55, -0.22, k) + sway, w: mix(1.15, 1.2, k) }, side, { sweep: mix(-1.8, 2.2, part(t, 1500, 2700)), alpha, flash: (1 - clamp(s / 0.3)) ** 2 * 0.8 });
    }
  }

  function win(t, s) {
    const k = ease(clamp(s / 1.35));
    const g = ease(part(t, TIMES.fly, TIMES.land));
    const sway = Math.sin(s * 0.9) * 0.16 * part(t, 1500, 2600) * (1 - g);
    put(
      whole,
      { x: mix(mix(-0.52, 0, k), target.x, g), y: mix(mix(0, 0.46, k), target.y, g), z: mix(0, 0.55, k) * (1 - g), rx: mix(0, 0.04, k) * (1 - g), ry: mix(0.55, 6.283, k) + sway + g * 6.283, w: mix(mix(1.15, 1.55, k), target.w, g) },
      0,
      { sweep: mix(-1.8, 2.2, part(t, 1500, 2700)), flash: (1 - clamp(s / 0.3)) ** 2 * 0.8 },
    );
    const go = 0.62 * (1 - Math.exp(-7 * s)) + 0.26 * s;
    const alpha = 1 - part(s, 0.7, 1.25);
    if (alpha <= 0) return;
    for (const { mesh, middle, way, turn } of broken) {
      put(
        mesh,
        { x: 0.52 + middle[0] * 1.15 + way[0] * go * 1.5, y: middle[1] * 1.15 + way[1] * go - 1.3 * s * s, z: way[2] * go, rx: turn[0] * go * 1.6, ry: -0.55 + turn[1] * go * 1.6, rz: turn[2] * go * 1.6, w: 1.15 },
        1,
        { alpha, flash: (1 - clamp(s / 0.22)) ** 2 * 0.55 },
      );
    }
  }

  function burst(s) {
    gl.depthMask(false);
    for (const { angle, fast, z, long, lives } of sparks) {
      const alpha = 1 - clamp(s / lives);
      if (alpha <= 0) continue;
      const r = fast * (1 - Math.exp(-5 * s)) * 1.5;
      put(spark, { x: Math.cos(angle) * r * 1.4, y: Math.sin(angle) * r - 0.5 * s * s, z, rz: angle, w: long * (0.4 + alpha) }, 0, { alpha: alpha * alpha, color: [1, 0.86, 0.66] });
    }
    gl.depthMask(true);
  }

  function seek(t) {
    if (gone) return;
    gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
    const s = (t - TIMES.hit) / 1000;
    if (s < 0) return meet(t);
    if (draw) apart(t, s);
    else win(t, s);
    return burst(s);
  }

  return { seek, free };
}
