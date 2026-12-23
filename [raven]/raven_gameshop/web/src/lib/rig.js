import * as THREE from "three";
import { RoomEnvironment } from "three/examples/jsm/environments/RoomEnvironment.js";
import { reduced } from "./motion.js";

export { THREE };

let glowMap = null;

function glowTexture() {
  if (glowMap) return glowMap;
  const canvas = document.createElement("canvas");
  canvas.width = canvas.height = 128;
  const pen = canvas.getContext("2d");
  const soft = pen.createRadialGradient(64, 64, 0, 64, 64, 64);
  for (const [at, a] of [[0, 1], [0.2, 0.62], [0.5, 0.18], [1, 0]]) soft.addColorStop(at, `rgba(255,255,255,${a})`);
  pen.fillStyle = soft;
  pen.fillRect(0, 0, 128, 128);
  glowMap = new THREE.CanvasTexture(canvas);
  return glowMap;
}

export const light = {
  transparent: true,
  depthWrite: false,
  toneMapped: false,
  blending: THREE.CustomBlending,
  blendEquation: THREE.AddEquation,
  blendSrc: THREE.SrcAlphaFactor,
  blendDst: THREE.OneFactor,
  blendSrcAlpha: THREE.ZeroFactor,
  blendDstAlpha: THREE.OneFactor,
};

export function glow(color, size, opacity = 1) {
  const sprite = new THREE.Sprite(new THREE.SpriteMaterial({ ...light, map: glowTexture(), color, opacity }));
  sprite.scale.setScalar(size);
  return sprite;
}

export function colorOf(css) {
  const probe = document.createElement("span");
  probe.style.color = css;
  document.body.appendChild(probe);
  const parts = getComputedStyle(probe).color.match(/[\d.]+/g) ?? [255, 255, 255];
  probe.remove();
  return new THREE.Color().setRGB(parts[0] / 255, parts[1] / 255, parts[2] / 255, THREE.SRGBColorSpace);
}

export function rig(canvas, { fov = 30, at = [0, 1.2, 8], look = [0, 0.6, 0], bright = 1 } = {}) {
  const renderer = new THREE.WebGLRenderer({ canvas, alpha: true, antialias: true });
  renderer.toneMapping = THREE.ACESFilmicToneMapping;
  renderer.toneMappingExposure = bright;
  const scene = new THREE.Scene();
  const camera = new THREE.PerspectiveCamera(fov, 1, 0.1, 80);
  const maker = new THREE.PMREMGenerator(renderer);
  const room = maker.fromScene(new RoomEnvironment(), 0.03);
  scene.environment = room.texture;
  maker.dispose();

  const eye = new THREE.Vector3(...at);
  const aim = new THREE.Vector3(...look);
  const lean = { x: 0, y: 0, wantX: 0, wantY: 0 };
  const shake = { size: 0 };
  const pins = new Map();
  const steps = new Set();
  const spot = new THREE.Vector3();
  const near = eye.distanceTo(aim);
  let frame = 0;
  let last = performance.now();
  let width = 1;
  let height = 1;

  function fit() {
    width = canvas.clientWidth || window.innerWidth;
    height = canvas.clientHeight || window.innerHeight;
    renderer.setPixelRatio(Math.min(1.5, window.devicePixelRatio || 1));
    renderer.setSize(width, height, false);
    camera.aspect = width / height;
    camera.fov = width / height < 1.6 ? (Math.atan((Math.tan((fov * Math.PI) / 360) * 1.6) / (width / height)) * 360) / Math.PI : fov;
    camera.updateProjectionMatrix();
  }

  function pointed(e) {
    lean.wantX = (e.clientX / window.innerWidth - 0.5) * 2;
    lean.wantY = (e.clientY / window.innerHeight - 0.5) * 2;
  }

  function draw(now) {
    const by = Math.min(0.05, (now - last) / 1000);
    last = now;
    for (const step of steps) step(by, now / 1000);
    const ease = 1 - Math.exp(-by * 4);
    if (!reduced()) {
      lean.x += (lean.wantX - lean.x) * ease;
      lean.y += (lean.wantY - lean.y) * ease;
    }
    camera.position.set(eye.x + lean.x * 0.28 + (Math.random() - 0.5) * shake.size, eye.y - lean.y * 0.14 + (Math.random() - 0.5) * shake.size, eye.z);
    camera.lookAt(aim);
    renderer.render(scene, camera);
    for (const [node, pin] of pins) {
      pin.object.getWorldPosition(spot);
      const far = spot.distanceTo(camera.position);
      spot.project(camera);
      const size = (near / far) * pin.object.scale.x * pin.size;
      node.style.transform = `translate3d(${((spot.x + 1) / 2) * width}px, ${((1 - spot.y) / 2) * height}px, 0) translate(-50%, -50%) scale(${size.toFixed(4)})`;
    }
    frame = requestAnimationFrame(draw);
  }

  function burst(color, { from = [0, 0, 0], count = 160, speed = 5, up = 3, fall = 7, size = 0.16, life = 1.5, spread = 1 } = {}) {
    if (reduced()) return;
    const place = new Float32Array(count * 3);
    const way = Array.from({ length: count }, (_, i) => {
      place.set(from, i * 3);
      const turn = Math.random() * Math.PI * 2;
      const out = Math.pow(Math.random(), 0.6) * speed;
      return [Math.cos(turn) * out * spread, up * (0.35 + Math.random()), Math.sin(turn) * out * spread];
    });
    const shape = new THREE.BufferGeometry();
    shape.setAttribute("position", new THREE.BufferAttribute(place, 3));
    const skin = new THREE.PointsMaterial({ ...light, map: glowTexture(), color, size });
    const dust = new THREE.Points(shape, skin);
    dust.frustumCulled = false;
    scene.add(dust);
    let age = 0;
    const step = (by) => {
      age += by;
      for (let i = 0; i < count; i++) {
        const v = way[i];
        const drag = Math.exp(-by * 1.6);
        v[0] *= drag;
        v[2] *= drag;
        v[1] -= fall * by;
        for (let axis = 0; axis < 3; axis++) place[i * 3 + axis] += v[axis] * by;
      }
      shape.attributes.position.needsUpdate = true;
      skin.opacity = Math.max(0, 1 - age / life);
      if (age < life) return;
      steps.delete(step);
      scene.remove(dust);
      shape.dispose();
      skin.dispose();
    };
    steps.add(step);
  }

  function pin(node, { object, size = 1 }) {
    pins.set(node, { object, size });
    return {
      update: (next) => pins.set(node, { size: 1, ...next }),
      destroy: () => pins.delete(node),
    };
  }

  function drop() {
    cancelAnimationFrame(frame);
    window.removeEventListener("resize", fit);
    window.removeEventListener("pointermove", pointed);
    scene.traverse((node) => {
      node.geometry?.dispose();
      for (const skin of [node.material].flat()) {
        if (!skin) continue;
        for (const value of Object.values(skin)) if (value?.isTexture && value !== glowMap) value.dispose();
        skin.dispose();
      }
    });
    room.dispose();
    renderer.dispose();
    renderer.forceContextLoss();
    glowMap = null;
  }

  window.addEventListener("resize", fit);
  window.addEventListener("pointermove", pointed);
  fit();
  frame = requestAnimationFrame(draw);

  return { scene, camera, eye, aim, shake, burst, pin, drop, each: (step) => steps.add(step) };
}

export function skin(color, { metal = 0, rough = 0.5, ...more } = {}) {
  return new THREE.MeshStandardMaterial({ color, metalness: metal, roughness: rough, ...more });
}

export function put(parent, shape, material, at = [0, 0, 0], turn = [0, 0, 0]) {
  const mesh = new THREE.Mesh(shape, material);
  mesh.position.set(...at);
  mesh.rotation.set(...turn);
  parent.add(mesh);
  return mesh;
}

export function group(parent, at = [0, 0, 0], turn = [0, 0, 0]) {
  const node = new THREE.Group();
  node.position.set(...at);
  node.rotation.set(...turn);
  parent.add(node);
  return node;
}

export const mix = (a, b, t) => a + (b - a) * t;
