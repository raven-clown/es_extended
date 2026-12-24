import { inGame } from "./nui.js";
import { PLAIN } from "./look.js";

// Draws the game or a picture into a canvas, changed by a look. The same for what is seen and for what is saved
const VERTEX = `
attribute vec2 at;
uniform vec2 full, middle, part;
uniform float angle, mirror, quarter;
varying vec2 uv;
void main() {
  vec2 p = at * 0.5 * part * vec2(mirror, 1.0);
  p = vec2(p.x * cos(angle) - p.y * sin(angle), p.x * sin(angle) + p.y * cos(angle)) + middle - full * 0.5;
  vec2 q = p / full;
  if (quarter == 1.0) q = vec2(-q.y, q.x);
  else if (quarter == 2.0) q = -q;
  else if (quarter == 3.0) q = vec2(q.y, -q.x);
  uv = q + 0.5;
  gl_Position = vec4(at, 0.0, 1.0);
}`;
const FRAGMENT = `
precision mediump float;
varying vec2 uv;
uniform sampler2D picture;
uniform float light, contrast, colour, warm, fade;
void main() {
  if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) {
    gl_FragColor = vec4(0.02, 0.024, 0.035, 1.0);
    return;
  }
  vec3 c = texture2D(picture, uv).rgb * light;
  c = (c - 0.5) * contrast + 0.5;
  c = mix(vec3(dot(c, vec3(0.299, 0.587, 0.114))), c, colour);
  c += vec3(0.11, 0.02, -0.11) * warm;
  c = mix(c, c * 0.8 + 0.13, fade);
  gl_FragColor = vec4(clamp(c, 0.0, 1.0), 1.0);
}`;

function program(gl) {
  const made = gl.createProgram();
  for (const [kind, text] of [[gl.VERTEX_SHADER, VERTEX], [gl.FRAGMENT_SHADER, FRAGMENT]]) {
    const shader = gl.createShader(kind);
    gl.shaderSource(shader, text);
    gl.compileShader(shader);
    gl.attachShader(made, shader);
  }
  gl.linkProgram(made);
  return gl.getProgramParameter(made, gl.LINK_STATUS) ? made : null;
}

// source is a picture, or null for the game. Returns null where the computer can not draw it
export function glass(canvas, source = null) {
  const gl = canvas.getContext("webgl", { alpha: false, antialias: false, depth: false, stencil: false, preserveDrawingBuffer: false });
  const run = gl && program(gl);
  if (!run) return null;
  gl.useProgram(run);
  gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 1, -1, -1, 1, 1, 1]), gl.STATIC_DRAW);
  gl.enableVertexAttribArray(gl.getAttribLocation(run, "at"));
  gl.vertexAttribPointer(gl.getAttribLocation(run, "at"), 2, gl.FLOAT, false, 0, 0);

  gl.bindTexture(gl.TEXTURE_2D, gl.createTexture());
  const still = source || (!inGame && window.phoneGame);
  const put = () => {
    gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL, true);
    gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, still);
  };
  if (still) put();
  else gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, 1, 1, 0, gl.RGBA, gl.UNSIGNED_BYTE, new Uint8Array([0, 0, 0, 255]));
  gl.texParameterf(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, still ? gl.LINEAR : gl.NEAREST);
  gl.texParameterf(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, still ? gl.LINEAR : gl.NEAREST);
  gl.texParameterf(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
  gl.texParameterf(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
  if (!still) {
    // The browser of the game puts the picture of the game into the texture after these three in a row
    gl.texParameterf(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.MIRRORED_REPEAT);
    gl.texParameterf(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.REPEAT);
    gl.texParameterf(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
  }

  const places = {};
  const set = (name, ...values) => gl[`uniform${values.length}f`]((places[name] ||= gl.getUniformLocation(run, name)), ...values);
  const size = () => (still ? { width: still.naturalWidth || still.width, height: still.naturalHeight || still.height } : { width: Math.round(window.innerWidth * devicePixelRatio), height: Math.round(window.innerHeight * devicePixelRatio) });

  return {
    size,
    // part: { x, y, w, h, angle } of the picture after its quarter turns, x and y are the middle of it from the left and the top
    draw({ width, height, part, look = PLAIN, quarter = 0, mirror = false }) {
      if (canvas.width !== width || canvas.height !== height) Object.assign(canvas, { width, height });
      if (still && !source) put();
      const all = size();
      const [w, h] = quarter % 2 ? [all.height, all.width] : [all.width, all.height];
      gl.viewport(0, 0, width, height);
      set("full", w, h);
      set("middle", part.x, h - part.y);
      set("part", part.w, part.h);
      set("angle", ((part.angle || 0) * Math.PI) / 180);
      set("mirror", mirror ? -1 : 1);
      set("quarter", quarter);
      for (const name of Object.keys(PLAIN)) set(name, look[name]);
      gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
    },
    end: () => gl.getExtension("WEBGL_lose_context")?.loseContext(),
  };
}

// Small pictures of every look, drawn one after the other into canvases of their own
export function samples(source, looks, side) {
  const canvas = document.createElement("canvas");
  const one = glass(canvas, source);
  if (!one) return [];
  const { width, height } = one.size();
  const s = Math.min(width, height);
  const out = looks.map((look) => {
    one.draw({ width: side, height: side, part: { x: width / 2, y: height / 2, w: s, h: s }, look });
    const copy = document.createElement("canvas");
    Object.assign(copy, { width: side, height: side });
    copy.getContext("2d").drawImage(canvas, 0, 0);
    return copy;
  });
  one.end();
  return out;
}

export function loadPicture(url) {
  return new Promise((done) => {
    const image = new Image();
    image.crossOrigin = "anonymous";
    image.onload = () => done(image);
    image.onerror = () => done(null);
    image.src = url;
  });
}
