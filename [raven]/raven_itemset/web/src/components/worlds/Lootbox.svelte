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

  const SHOWN = 10;
  const R = 1.2;
  const FLAT = R * Math.cos(Math.PI / 6);
  const sway = bezier(0.45, 0, 0.55, 1);

  let canvas = $state();
  let loot = $state.raw([]);
  let rest = $state.raw([]);
  let stage = $state.raw(null);
  let lit = $state(false);

  const all = $derived(goods());

  let box, body, core, beam, halo, ring, seams, hinges, plain;
  let calm = 1;
  let ajar = 0;

  onMount(() => {
    const own = rig(canvas, { fov: 28, at: [0, 2.7, 10.5], look: [0, 1.05, 0], bright: 1.05 });
    const { scene } = own;
    plain = colorOf(getComputedStyle(canvas).getPropertyValue("--accent") || "#0aaffb");
    const white = skin("#273147", { rough: 0.36, metal: 0.55 });
    const dark = skin("#0b0f18", { rough: 0.42, metal: 0.7 });
    const steel = skin("#6d7c99", { rough: 0.24, metal: 1 });
    seams = new THREE.MeshBasicMaterial({ color: plain, toneMapped: false });

    const key = new THREE.DirectionalLight("#ffffff", 2.4);
    key.position.set(4, 7, 6);
    const back = new THREE.DirectionalLight(plain, 3);
    back.position.set(-5, 3, -5);
    scene.add(key, back);

    box = group(scene, [0, 0.35, 0]);
    body = group(box);
    put(body, new THREE.CylinderGeometry(R, R * 0.86, 1.2, 6), dark, [0, 0, 0]);
    put(body, new THREE.CylinderGeometry(R * 1.045, R * 1.045, 0.05, 6), seams, [0, 0.42, 0]);
    put(body, new THREE.CylinderGeometry(R * 0.95, R * 0.95, 0.05, 6), seams, [0, -0.44, 0]);
    put(body, new THREE.CylinderGeometry(R * 0.93, R * 0.78, 0.14, 6), steel, [0, -0.66, 0]);
    put(body, new THREE.CylinderGeometry(R * 1.1, R * 1.06, 0.17, 6), white, [0, 0.55, 0]);
    core = put(body, new THREE.CylinderGeometry(R * 0.94, R * 0.94, 0.02, 6), new THREE.MeshBasicMaterial({ color: plain, toneMapped: false }), [0, 0.642, 0]);

    hinges = [];
    for (let i = 0; i < 6; i++) {
      const side = group(body, [0, 0, 0], [0, ((i + 0.5) * Math.PI) / 3, 0]);
      const plate = group(side, [0, -0.02, FLAT * 0.955], [0.12, 0, 0]);
      put(plate, new RoundedBoxGeometry(0.86, 0.62, 0.14, 3, 0.05), white, [0, 0, 0.02]);
      put(plate, new RoundedBoxGeometry(0.42, 0.1, 0.06, 2, 0.02), dark, [0, 0.13, 0.09]);
      put(plate, new THREE.BoxGeometry(0.3, 0.028, 0.03), seams, [0, 0.13, 0.115]);
      put(plate, new RoundedBoxGeometry(0.1, 0.1, 0.05, 2, 0.02), steel, [-0.31, -0.2, 0.08]);
      put(plate, new RoundedBoxGeometry(0.1, 0.1, 0.05, 2, 0.02), steel, [0.31, -0.2, 0.08]);
      const post = group(body, [0, 0, 0], [0, (i * Math.PI) / 3, 0]);
      put(post, new RoundedBoxGeometry(0.2, 1.22, 0.2, 3, 0.05), steel, [0, -0.02, R * 0.955], [0.13, 0, 0]);
      put(post, new RoundedBoxGeometry(0.26, 0.34, 0.26, 3, 0.07), white, [0, -0.52, R * 0.9], [0.13, 0, 0]);

      const hinge = group(side, [0, 0.645, FLAT * 1.06]);
      const wedge = new THREE.Shape();
      const edge = R * 0.52;
      wedge.moveTo(-edge, 0.02);
      wedge.lineTo(edge, 0.02);
      wedge.lineTo(0.035, FLAT * 1.02);
      wedge.lineTo(-0.035, FLAT * 1.02);
      const lid = new THREE.ExtrudeGeometry(wedge, { depth: 0.13, bevelEnabled: true, bevelSize: 0.028, bevelThickness: 0.03, bevelSegments: 3 });
      lid.rotateX(-Math.PI / 2);
      put(hinge, lid, white, [0, 0.03, 0]);
      const inlay = new THREE.Shape();
      inlay.moveTo(-edge * 0.56, 0.16);
      inlay.lineTo(edge * 0.56, 0.16);
      inlay.lineTo(0, FLAT * 0.72);
      const strip = new THREE.ExtrudeGeometry(inlay, { depth: 0.03, bevelEnabled: false });
      strip.rotateX(-Math.PI / 2);
      put(hinge, strip, i % 2 ? dark : seams, [0, 0.185, 0]);
      hinges.push(hinge);
    }

    halo = glow(plain, 7, 0.4);
    halo.position.set(0, 0.6, -1.4);
    scene.add(halo);
    beam = put(scene, new THREE.CylinderGeometry(2.6, R * 0.8, 7, 40, 1, true), new THREE.ShaderMaterial({
      ...light,
      side: THREE.DoubleSide,
      uniforms: { tone: { value: plain.clone() }, power: { value: 0 } },
      vertexShader: "varying float h; varying float edge; void main(){ h = uv.y; vec4 at = modelViewMatrix * vec4(position, 1.0); edge = abs(dot(normalize(normalMatrix * normal), normalize(-at.xyz))); gl_Position = projectionMatrix * at; }",
      fragmentShader: "varying float h; varying float edge; uniform vec3 tone; uniform float power; void main(){ gl_FragColor = vec4(tone, power * pow(1.0 - h, 1.8) * pow(edge, 2.2) * 0.8); }",
    }), [0, 4.5, 0]);
    ring = put(scene, new THREE.RingGeometry(0.94, 1, 72), new THREE.MeshBasicMaterial({ ...light, color: plain, opacity: 0, side: THREE.DoubleSide }), [0, 0.9, 0], [-Math.PI / 2, 0, 0]);

    own.each((by, now) => {
      box.rotation.y += by * 0.32 * calm;
      box.position.y = 0.35 + Math.sin(now * 1.3) * 0.05 * calm;
      core.material.opacity = 1;
    });
    stage = own;
    return () => own.drop();
  });

  function paint(color) {
    for (const thing of [seams, core.material, halo.material, ring.material]) thing.color.copy(color);
    beam.material.uniforms.tone.value.copy(color);
  }

  function lids(at) {
    ajar = at;
    hinges.forEach((hinge, i) => (hinge.rotation.x = at * (2.05 + (i % 2) * 0.16)));
  }

  function spots(n) {
    const lines = n > 5 ? [Math.ceil(n / 2), Math.floor(n / 2)] : [n];
    const step = lines[0] > 4 ? 1.36 : 1.62;
    return lines.flatMap((many, line) => Array.from({ length: many }, (_, i) => [(i - (many - 1) / 2) * step, lines.length > 1 ? 2.75 - line * 1.55 : 2.05, 2]));
  }

  async function shut(run) {
    if (ajar === 0 && loot.length === 0) return;
    const from = ajar;
    lit = false;
    await run.tween((k) => {
      lids(mix(from, 0, k));
      box.position.y = mix(-0.55, 0.35, k);
      beam.material.uniforms.power.value *= 1 - k;
      for (const one of loot) one.object.scale.setScalar(Math.max(0.001, one.size * (1 - k)));
    }, { duration: 420 });
    loot = [];
    rest = [];
    paint(plain);
  }

  export async function play({ results, run, sound }) {
    await shut(run);
    const best = bestOf(results);
    const color = colorOf(toneOf(best.prize));
    const big = isBig(best.prize);
    const { eye, shake } = stage;
    const beats = big ? 5 : 3;
    calm = 0;
    run.tween((k) => (eye.z = mix(10.5, 8.6, k)), { duration: beats * 330, ease: sway });
    for (let i = 0; i < beats; i++) {
      const hard = (i + 1) / beats;
      sound("tick");
      await run.tween((k) => {
        const wave = Math.sin(k * Math.PI * 4) * (1 - k);
        box.rotation.z = wave * 0.1 * hard;
        box.rotation.x = Math.cos(k * Math.PI * 5) * (1 - k) * 0.05 * hard;
        box.position.y = 0.35 + Math.sin(k * Math.PI) * 0.22 * hard;
        lids(Math.abs(wave) * 0.07 * hard);
        halo.material.opacity = 0.4 + hard * 0.35;
        seams.color.copy(plain).lerp(color, hard * k);
      }, { duration: 330, ease: (x) => x });
    }
    box.rotation.x = box.rotation.z = 0;
    await run.tween((k) => (box.scale.set(1 + k * 0.07, 1 - k * 0.17, 1 + k * 0.07)), { duration: 170, ease: sway });
    paint(color);
    sound("flip");

    const shown = summaryOf(results);
    rest = shown.slice(SHOWN);
    const seats = spots(Math.min(SHOWN, shown.length));
    loot = shown.slice(0, SHOWN).map((row, i) => {
      const object = new THREE.Object3D();
      object.position.set(0, 0.9, 0);
      object.scale.setScalar(0.001);
      return { id: i, object, seat: seats[i], size: seats.length > 5 ? 0.86 : 1.1, row, tone: toneOf(row.prize), big: isBig(row.prize) };
    });
    await tick();
    stage.burst(color, { from: [0, 1, 0], count: big ? 340 : 170, speed: big ? 6.5 : 4.5, up: big ? 8 : 6, size: big ? 0.2 : 0.15, life: 1.7 });
    stage.burst("#ffffff", { from: [0, 1, 0], count: 60, speed: 3, up: 9, size: 0.1, life: 1 });
    shake.size = big ? 0.12 : 0.06;
    run.tween((k) => (shake.size = (big ? 0.12 : 0.06) * (1 - k)), { duration: 500 });
    run.tween((k) => {
      ring.scale.setScalar(1 + k * 7);
      ring.material.opacity = (1 - k) * 0.9;
    }, { duration: 760 });
    run.tween((k) => {
      box.scale.set(mix(1.07, 1, k), mix(0.83, 1, k), mix(1.07, 1, k));
      box.position.y = mix(0.35, -0.55, k);
      eye.z = mix(8.6, 10.5, k);
      halo.material.opacity = mix(1, 0.55, k);
      beam.material.uniforms.power.value = mix(big ? 1.7 : 1.1, 0.5, k);
    }, { duration: 900 });
    run.tween(lids, { duration: 460 });
    await Promise.all(
      loot.map((one, i) =>
        run.tween((k) => {
          const [x, y, z] = one.seat;
          one.object.position.set(x * k, mix(0.9, y, k) + Math.sin(k * Math.PI) * 1.5, z * k);
          one.object.scale.setScalar(Math.max(0.001, one.size * Math.min(1, k * 1.15)));
        }, { duration: 1050, delay: i * 95, ease: smooth })
      )
    );
    lit = true;
    calm = 0.35;
    await run.wait(200);
  }

  export function reset() {
    lids(0);
    lit = false;
    loot = [];
    rest = [];
    calm = 1;
    box.position.y = 0.35;
    beam.material.uniforms.power.value = 0;
    halo.material.opacity = 0.4;
    paint(plain);
  }
</script>

<div class="lootbox" class:won={loot.length > 0}>
  <canvas class="depth" bind:this={canvas}></canvas>

  {#if stage}
    {#each loot as one (one.id)}
      <div class="pinned" class:big={one.big} class:lit style="--own:{one.tone}" use:stage.pin={{ object: one.object }}><Loot row={one.row} size={196} tall={1.14} /></div>
    {/each}
  {/if}
  {#if rest.length > 0}<div class="rest">{#each rest as row, i (i)}<span in:dissolve={{ delay: i * 30 }}><Loot {row} size={92} /></span>{/each}</div>{/if}

  <div class="name air"><Tabs /><Head {set} /><Pledge /></div>
  {#if !secret() && loot.length === 0}
    <div class="line scroll" use:more>
      {#each all as g (g.id)}<Tile prize={g.prize} size={122} amount={g.amount} corner={g.chance} note={g.gone || !g.chance ? g.note : ""} gone={g.gone} lock={g} />{/each}
    </div>
  {/if}
  <div class="pay air"><Cost /><Count /></div>
  <div class="deal air"><Say /><Go size={62} wide={290} /></div>
  <div class="esc"><Close /></div>
</div>

<style>
  .lootbox {
    background: radial-gradient(64% 76% at 50% 54%, rgba(5, 7, 12, 0.42), rgba(5, 7, 12, 0.8));
  }
  .big.lit::before {
    content: "";
    position: absolute;
    left: calc(50% - 300 * var(--u));
    top: calc(50% - 300 * var(--u));
    width: calc(600 * var(--u));
    height: calc(600 * var(--u));
    background: repeating-conic-gradient(var(--own) 0 7deg, transparent 7deg 24deg);
    -webkit-mask-image: radial-gradient(closest-side, #000 26%, transparent);
    mask-image: radial-gradient(closest-side, #000 26%, transparent);
    opacity: 0.5;
    animation: round 18s linear infinite;
  }
  .pinned > :global(.tile) {
    position: relative;
  }
  @keyframes round {
    to {
      transform: rotate(360deg);
    }
  }
  .rest {
    position: absolute;
    left: 50%;
    bottom: calc(166 * var(--u));
    max-width: calc(1100 * var(--u));
    display: flex;
    flex-wrap: wrap;
    justify-content: center;
    gap: calc(8 * var(--u));
    transform: translateX(-50%);
  }
  .name {
    position: absolute;
    left: calc(64 * var(--u));
    bottom: calc(76 * var(--u));
    width: calc(360 * var(--u));
    display: flex;
    flex-direction: column;
    align-items: flex-start;
    gap: calc(18 * var(--u));
  }
  .line {
    position: absolute;
    right: calc(64 * var(--u));
    top: calc(50% - 40 * var(--u));
    max-height: calc(560 * var(--u));
    display: grid;
    grid-template-columns: repeat(2, auto);
    gap: calc(12 * var(--u));
    padding: calc(4 * var(--u));
    transform: translateY(-50%);
  }
  .pay {
    position: absolute;
    right: calc(64 * var(--u));
    bottom: calc(76 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(22 * var(--u));
  }
  .deal {
    position: absolute;
    left: 50%;
    bottom: calc(76 * var(--u));
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: calc(12 * var(--u));
    transform: translateX(-50%);
  }
  .esc {
    position: absolute;
    right: calc(48 * var(--u));
    top: calc(44 * var(--u));
  }
</style>
