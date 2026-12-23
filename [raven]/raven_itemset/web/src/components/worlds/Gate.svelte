<script>
  import { onMount, tick } from "svelte";
  import { RoundedBoxGeometry } from "three/examples/jsm/geometries/RoundedBoxGeometry.js";
  import Close from "../Close.svelte";
  import Cost from "../Cost.svelte";
  import Count from "../Count.svelte";
  import Go from "../Go.svelte";
  import Head from "../Head.svelte";
  import Loot from "../Loot.svelte";
  import Pledge from "../Pledge.svelte";
  import Say from "../Say.svelte";
  import Tabs from "../Tabs.svelte";
  import Tile from "../Tile.svelte";
  import { isBig, toneOf } from "../../lib/state.svelte.js";
  import { bestOf, summaryOf } from "../../lib/rules.js";
  import { goods, secret } from "../../lib/game.svelte.js";
  import { more } from "../../lib/scroll.js";
  import { bezier, dissolve, smooth } from "../../lib/motion.js";
  import { colorOf, glow, group, light, mix, put, rig, skin, THREE } from "../../lib/rig.js";

  let { set } = $props();

  const SHOWN = 8;
  const W = 2;
  const H = 5.2;
  const sway = bezier(0.45, 0, 0.55, 1);
  const heave = bezier(0.6, 0, 0.2, 1);

  let canvas = $state();
  let stage = $state.raw(null);
  let loot = $state.raw([]);
  let rest = $state.raw([]);

  const all = $derived(goods());
  const half = $derived(Math.ceil(all.length / 2));

  let leaves, seal, halves, crack, flood, sun, inner, plain, floorGlow, seams;
  let ajar = 0;
  let turned = 0;

  function carved() {
    const pic = document.createElement("canvas");
    pic.width = pic.height = 512;
    const pen = pic.getContext("2d");
    pen.fillStyle = "#808080";
    pen.fillRect(0, 0, 512, 512);
    pen.translate(256, 256);
    pen.strokeStyle = "#fff";
    pen.lineWidth = 9;
    for (const r of [236, 206, 96]) {
      pen.beginPath();
      pen.arc(0, 0, r, 0, Math.PI * 2);
      pen.stroke();
    }
    for (let i = 0; i < 24; i++) {
      pen.save();
      pen.rotate((i * Math.PI) / 12);
      pen.beginPath();
      pen.moveTo(-11, -196);
      pen.lineTo(0, -132);
      pen.lineTo(11, -196);
      pen.stroke();
      pen.restore();
    }
    for (let i = 0; i < 8; i++) {
      pen.save();
      pen.rotate((i * Math.PI) / 4);
      pen.beginPath();
      pen.moveTo(0, -20);
      pen.bezierCurveTo(44, -52, 30, -84, 0, -96);
      pen.bezierCurveTo(-30, -84, -44, -52, 0, -20);
      pen.stroke();
      pen.restore();
    }
    return new THREE.CanvasTexture(pic);
  }

  onMount(() => {
    const own = rig(canvas, { fov: 34, at: [0, 2.2, 14.8], look: [0, 2.05, 0], bright: 0.95 });
    const { scene } = own;
    scene.environmentIntensity = 0.46;
    plain = colorOf(getComputedStyle(canvas).getPropertyValue("--accent") || "#0aaffb");
    seams = new THREE.MeshBasicMaterial({ color: plain, toneMapped: false });

    const wood = skin("#1c2436", { rough: 0.42, metal: 0.5 });
    const deep = skin("#0c1019", { rough: 0.5, metal: 0.4 });
    const stone = skin("#141a28", { rough: 0.7, metal: 0.3 });
    const bronze = skin("#5f6e8c", { rough: 0.28, metal: 1 });

    const key = new THREE.SpotLight("#dfeaff", 230, 26, 0.62, 0.8);
    key.position.set(0, 8.5, 9);
    key.target.position.set(0, 2.2, 0);
    scene.add(key, key.target);

    for (const side of [-1, 1]) {
      put(scene, new RoundedBoxGeometry(0.74, H + 1.1, 0.78, 3, 0.05), wood, [side * (W + 0.4), H / 2 + 0.05, 0]);
      put(scene, new RoundedBoxGeometry(1.02, 0.4, 1.1, 3, 0.05), bronze, [side * (W + 0.4), -0.2, 0]);
      put(scene, new THREE.BoxGeometry(0.07, H - 0.5, 0.03), seams, [side * (W + 0.4), H / 2 - 0.05, 0.4]);
      const lamp = glow(plain, 1.5, 0.5);
      lamp.position.set(side * (W + 0.4), H - 0.1, 0.5);
      scene.add(lamp);
    }
    put(scene, new THREE.BoxGeometry(W * 2 + 0.2, 0.16, 0.9), stone, [0, -0.24, 0]);
    put(scene, new RoundedBoxGeometry(W * 2 + 2.6, 0.62, 0.9, 3, 0.06), wood, [0, H + 0.34, 0.2]);
    put(scene, new RoundedBoxGeometry(W * 2 + 2.8, 0.1, 1, 2, 0.03), bronze, [0, H + 0.02, 0.2]);
    put(scene, new RoundedBoxGeometry(W * 2 + 3.2, 0.12, 1.1, 2, 0.03), bronze, [0, H + 0.68, 0.2]);

    const knob = new THREE.SphereGeometry(0.075, 18, 12);
    leaves = [-1, 1].map((side) => {
      const hinge = group(scene, [side * W, 0, 0]);
      const way = -side;
      put(hinge, new THREE.BoxGeometry(W - 0.012, H, 0.24), wood, [(way * W) / 2, H / 2 - 0.1, 0]);
      for (const x of [0.09, W - 0.07]) put(hinge, new THREE.BoxGeometry(0.11, H, 0.32), bronze, [way * x, H / 2 - 0.1, 0]);
      for (const y of [0.02, 1.35, H - 1.55, H - 0.24]) put(hinge, new THREE.BoxGeometry(W, 0.12, 0.31), bronze, [(way * W) / 2, y, 0]);
      put(hinge, new THREE.BoxGeometry(W - 0.42, 0.9, 0.28), deep, [(way * W) / 2, 0.69, 0]);
      put(hinge, new THREE.BoxGeometry(W - 0.42, 0.92, 0.28), deep, [(way * W) / 2, H - 0.9, 0]);
      const studs = new THREE.InstancedMesh(knob, bronze, 30);
      const at = new THREE.Matrix4();
      let n = 0;
      for (const y of [0.42, 0.95, H - 1.18, H - 0.62]) for (let i = 0; i < 5; i++) studs.setMatrixAt(n++, at.makeTranslation(way * (0.36 + i * 0.32), y, 0.15));
      for (let i = 0; i < 10; i++) studs.setMatrixAt(n++, at.makeTranslation(way * (0.36 + (i % 2) * 0.3), 1.72 + Math.floor(i / 2) * 0.42, 0.13));
      hinge.add(studs);
      return hinge;
    });

    const relief = carved();
    seal = group(scene, [0, H / 2 + 0.02, 0.24]);
    const gold = skin("#7788a8", { rough: 0.28, metal: 1, bumpMap: relief, bumpScale: 5 });
    halves = [0, 1].map((i) => {
      const plate = new THREE.CylinderGeometry(1.02, 1.08, 0.16, 48, 1, false, i * Math.PI, Math.PI);
      plate.rotateX(Math.PI / 2);
      return put(seal, plate, gold);
    });

    crack = put(scene, new THREE.PlaneGeometry(0.5, H), new THREE.ShaderMaterial({
      ...light,
      uniforms: { tone: { value: plain.clone() }, power: { value: 0 } },
      vertexShader: "varying vec2 p; void main(){ p = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }",
      fragmentShader: "varying vec2 p; uniform vec3 tone; uniform float power; void main(){ float x = abs(p.x - 0.5) * 2.0; float y = smoothstep(0.0, 0.08, p.y) * smoothstep(1.0, 0.92, p.y); gl_FragColor = vec4(mix(tone, vec3(1.0), pow(1.0 - x, 12.0)), power * y * pow(1.0 - x, 3.0)); }",
    }), [0, H / 2 - 0.1, 0.42]);
    flood = put(scene, new THREE.PlaneGeometry(W * 2, H), new THREE.ShaderMaterial({
      fog: false,
      uniforms: { tone: { value: plain.clone() }, power: { value: 0 }, time: { value: 0 } },
      vertexShader: "varying vec2 p; void main(){ p = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }",
      fragmentShader: `varying vec2 p; uniform vec3 tone; uniform float power; uniform float time;
        void main(){ vec2 c = (p - vec2(0.5, 0.46)) * vec2(1.0, 1.3); float r = length(c); float a = atan(c.y, c.x);
        float rays = 0.72 + 0.28 * sin(a * 14.0 + time * 0.6) * sin(a * 5.0 - time * 0.4);
        vec3 hot = mix(tone * 0.55, vec3(1.0, 0.98, 0.93), smoothstep(0.5, 0.02, r));
        gl_FragColor = vec4(hot * rays * power, 1.0); }`,
    }), [0, H / 2 - 0.1, -0.22]);
    sun = glow(plain, 11, 0);
    sun.position.set(0, H / 2, 0.2);
    inner = new THREE.PointLight(plain, 0, 18, 1.4);
    inner.position.set(0, 2.4, 1);
    floorGlow = put(scene, new THREE.PlaneGeometry(6.4, 8), new THREE.ShaderMaterial({
      ...light,
      uniforms: { tone: { value: plain.clone() }, power: { value: 0 } },
      vertexShader: "varying vec2 p; void main(){ p = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }",
      fragmentShader: "varying vec2 p; uniform vec3 tone; uniform float power; void main(){ float w = 0.24 + (1.0 - p.y) * 0.26; float x = smoothstep(w, w * 0.35, abs(p.x - 0.5)); gl_FragColor = vec4(tone, power * x * pow(p.y, 1.6)); }",
    }), [0, -0.09, 4], [-Math.PI / 2, 0, 0]);
    scene.add(sun, inner);

    own.each((by, now) => (flood.material.uniforms.time.value = now));
    stage = own;
    return () => own.drop();
  });

  function paint(color) {
    seams.color.copy(color);
    for (const thing of [crack, flood, floorGlow]) thing.material.uniforms.tone.value.copy(color);
    sun.material.color.copy(color);
    inner.color.copy(color);
  }

  function doors(at) {
    ajar = at;
    leaves[0].rotation.y = -at * 1.86;
    leaves[1].rotation.y = at * 1.86;
  }

  function shine(power) {
    flood.material.uniforms.power.value = power;
    floorGlow.material.uniforms.power.value = power * 0.55;
    sun.material.opacity = power * 0.62;
    inner.intensity = power * 34;
  }

  function mend() {
    for (const one of halves) {
      seal.add(one);
      one.position.set(0, 0, 0);
      one.rotation.set(0, 0, 0);
    }
    seal.rotation.z = turned = 0;
  }

  async function shut(run) {
    if (ajar === 0) return;
    const power = flood.material.uniforms.power.value;
    await run.tween((k) => {
      doors(mix(1, 0, k));
      shine(power * (1 - k));
      for (const one of loot) one.object.scale.setScalar(Math.max(0.001, one.size * (1 - Math.min(1, k * 2.4))));
    }, { duration: 620, ease: sway });
    loot = [];
    rest = [];
    mend();
  }

  function spots(n) {
    const step = n > 5 ? 1.4 : 1.9;
    return Array.from({ length: n }, (_, i) => {
      const x = i - (n - 1) / 2;
      return [x * step, 2.55 - Math.abs(x) * 0.09, 3.4 - Math.abs(x) * 0.22];
    });
  }

  export async function play({ results, run, sound }) {
    await shut(run);
    const best = bestOf(results);
    const color = colorOf(toneOf(best.prize)).lerp(plain, best.prize.kind === "nothing" || (best.prize.rarity ?? 1) < 2 ? 0.8 : 0.1);
    const big = isBig(best.prize);
    const { eye, shake } = stage;
    paint(plain);

    for (let i = 0; i < 2; i++) {
      sound("tick");
      const from = turned;
      await run.tween((k) => (seal.rotation.z = turned = mix(from, (i + 1) * (Math.PI / 2), k)), { duration: 620, ease: heave });
      stage.burst(plain, { from: [0, H / 2, 0.5], count: 18, speed: 1.6, up: 1.4, size: 0.06, life: 0.7 });
    }
    paint(color);
    for (const one of halves) {
      const way = new THREE.Box3().setFromObject(one).getCenter(new THREE.Vector3()).x < 0 ? 0 : 1;
      leaves[way].attach(one);
    }
    sound("flip");
    run.tween((k) => (eye.z = mix(14.8, 12.6, k)), { duration: 1500, ease: sway });
    await run.tween((k) => {
      crack.material.uniforms.power.value = k * 1.5;
      crack.scale.x = 1 + k * 2;
      doors(k * 0.018);
      shake.size = k * (big ? 0.05 : 0.025);
    }, { duration: big ? 900 : 520, ease: sway });

    const shown = summaryOf(results);
    rest = shown.slice(SHOWN);
    const seats = spots(Math.min(SHOWN, shown.length));
    loot = shown.slice(0, SHOWN).map((row, i) => {
      const object = new THREE.Object3D();
      object.position.set(0, 2.3, -0.1);
      object.scale.setScalar(0.001);
      return { id: i, object, seat: seats[i], size: seats.length > 5 ? 0.72 : seats.length === 1 ? 1.3 : 0.96, row };
    });
    await tick();
    const opening = run.tween((k) => {
      doors(mix(0.018, 1, k));
      shine(k * (big ? 1.5 : 1.15));
      crack.material.uniforms.power.value = 1.5 * Math.max(0, 1 - k * 3);
      shake.size = (big ? 0.07 : 0.03) * (1 - k);
    }, { duration: 1500, ease: heave });
    await run.wait(560);
    stage.burst(color, { from: [0, 2.2, 0], count: big ? 380 : 200, speed: 4, up: 2.6, fall: 1.4, size: big ? 0.14 : 0.1, life: 2.4 });
    sound("tick");
    run.tween((k) => (eye.z = mix(12.6, 14.8, k)), { duration: 1100 });
    await Promise.all([
      opening,
      ...loot.map((one, i) =>
        run.tween((k) => {
          const [x, y, z] = one.seat;
          one.object.position.set(x * k, mix(2.1, y, k) + Math.sin(k * Math.PI) * 0.35, mix(-0.1, z, k));
          one.object.scale.setScalar(Math.max(0.001, one.size * Math.min(1, k * 1.05)));
        }, { duration: 1000, delay: i * 120, ease: smooth })
      ),
    ]);
    await run.wait(200);
  }

  export function reset() {
    doors(0);
    shine(0);
    crack.material.uniforms.power.value = 0;
    loot = [];
    rest = [];
    mend();
    paint(plain);
  }
</script>

{#snippet entry(g)}
  <Tile prize={g.prize} size={138} amount={g.amount} corner={g.chance} note={g.gone || !g.chance ? g.note : ""} gone={g.gone} lock={g} />
{/snippet}

<div class="gate" class:won={loot.length > 0}>
  <canvas class="depth" bind:this={canvas}></canvas>
  {#if stage}
    {#each loot as one (one.id)}<div class="pinned" use:stage.pin={{ object: one.object }}><Loot row={one.row} size={196} tall={1.14} /></div>{/each}
  {/if}
  {#if !secret()}
    <div class="side left scroll" use:more>{#each all.slice(0, half) as g (g.id)}{@render entry(g)}{/each}</div>
    <div class="side right scroll" use:more>{#each all.slice(half) as g (g.id)}{@render entry(g)}{/each}</div>
  {/if}
  <div class="name air"><Head {set} /><Tabs /></div>
  {#if rest.length > 0}<div class="rest">{#each rest as row, i (i)}<span in:dissolve={{ delay: i * 30 }}><Loot {row} size={92} /></span>{/each}</div>{/if}
  <div class="foot air">
    <div><Cost /><Count /></div>
    <Go size={62} wide={300} />
    <div><Pledge /><Say /></div>
  </div>
  <div class="esc"><Close /></div>
</div>

<style>
  .gate {
    background: radial-gradient(60% 76% at 50% 46%, rgba(5, 7, 12, 0.34), rgba(5, 7, 12, 0.84));
  }
  .side {
    position: absolute;
    top: 50%;
    max-height: calc(660 * var(--u));
    display: flex;
    flex-direction: column;
    gap: calc(14 * var(--u));
    padding: calc(4 * var(--u));
    transform: translateY(-50%);
    transition: opacity 400ms var(--ease);
  }
  .won .side {
    opacity: 0.35;
  }
  .left {
    left: calc(96 * var(--u));
  }
  .right {
    right: calc(96 * var(--u));
  }
  .name {
    position: absolute;
    left: calc(48 * var(--u));
    top: calc(44 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(24 * var(--u));
  }
  .rest {
    position: absolute;
    left: 50%;
    top: calc(44 * var(--u));
    max-width: calc(1100 * var(--u));
    display: flex;
    flex-wrap: wrap;
    justify-content: center;
    gap: calc(8 * var(--u));
    transform: translateX(-50%);
  }
  .foot {
    position: absolute;
    left: 50%;
    bottom: calc(48 * var(--u));
    display: grid;
    grid-template-columns: calc(380 * var(--u)) auto calc(380 * var(--u));
    align-items: center;
    gap: calc(32 * var(--u));
    transform: translateX(-50%);
  }
  .foot > div:not(.go) {
    display: flex;
    align-items: center;
    gap: calc(20 * var(--u));
  }
  .foot > div:first-child {
    justify-content: flex-end;
  }
  .esc {
    position: absolute;
    right: calc(48 * var(--u));
    top: calc(44 * var(--u));
  }
</style>
