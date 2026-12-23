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
  import { busy, goods, secret } from "../../lib/game.svelte.js";
  import { more } from "../../lib/scroll.js";
  import { bezier, dissolve, smooth } from "../../lib/motion.js";
  import { colorOf, glow, group, light, mix, put, rig, skin, THREE } from "../../lib/rig.js";

  let { set } = $props();

  const SHOWN = 4;
  const FAR = 10.5;
  const HIGH = 2.7;
  const LOOK = 1.05;
  const HOME = 0.35;
  const SEEN = 0.5;
  const FLOOR = -0.42;
  const R = 1.2;
  const FLAT = R * Math.cos(Math.PI / 6);
  const tint = new THREE.Color();
  const sway = bezier(0.45, 0, 0.55, 1);
  const rise = bezier(0.2, 0.5, 0.6, 1);
  const fall = bezier(0.5, 0, 0.9, 0.6);

  let canvas = $state();
  let loot = $state.raw([]);
  let rest = $state.raw([]);
  let stage = $state.raw(null);
  let lit = $state(false);

  const all = $derived(goods());

  let box, body, core, beam, halo, ring, seams, hinges, plain, stands, orbs;
  let calm = 1;
  let ajar = 0;
  let motes = 0;
  let turn = 0;

  onMount(() => {
    const own = rig(canvas, { fov: 28, at: [0, HIGH, FAR], look: [0, LOOK, 0], bright: 1.05 });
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
      hinge.userData.home = hinge.position.clone();
      hinges.push(hinge);
    }

    halo = glow(plain, 7, 0.4);
    halo.position.set(0, 0.6, -1.4);
    scene.add(halo);
    const shine = () => new THREE.ShaderMaterial({
      ...light,
      side: THREE.DoubleSide,
      uniforms: { tone: { value: plain.clone() }, power: { value: 0 } },
      vertexShader: "varying float h; varying float edge; void main(){ h = uv.y; vec4 at = modelViewMatrix * vec4(position, 1.0); edge = abs(dot(normalize(normalMatrix * normal), normalize(-at.xyz))); gl_Position = projectionMatrix * at; }",
      fragmentShader: "varying float h; varying float edge; uniform vec3 tone; uniform float power; void main(){ gl_FragColor = vec4(tone, power * pow(1.0 - h, 1.8) * pow(edge, 2.2) * 0.8); }",
    });
    beam = put(scene, new THREE.CylinderGeometry(2.6, R * 0.8, 7, 40, 1, true), shine(), [0, 4.5, 0]);
    stands = Array.from({ length: SHOWN }, () => {
      const node = group(scene);
      node.visible = false;
      const lamp = new THREE.MeshBasicMaterial({ color: plain, toneMapped: false });
      put(node, new THREE.CylinderGeometry(0.74, 0.8, 0.12, 64), dark, [0, -0.24, 0]);
      put(node, new THREE.TorusGeometry(0.735, 0.014, 8, 96), lamp, [0, -0.172, 0], [Math.PI / 2, 0, 0]);
      put(node, new THREE.CylinderGeometry(0.6, 0.66, 0.3, 64), white, [0, -0.03, 0]);
      for (let i = 0; i < 12; i++) {
        const rib = group(node, [0, -0.03, 0], [0, (i * Math.PI) / 6, 0]);
        put(rib, new RoundedBoxGeometry(0.05, 0.22, 0.03, 2, 0.012), i % 2 ? steel : dark, [0, 0, 0.635], [-0.2, 0, 0]);
      }
      put(node, new THREE.CylinderGeometry(0.66, 0.62, 0.07, 64), steel, [0, 0.155, 0]);
      put(node, new THREE.CylinderGeometry(0.56, 0.56, 0.03, 64), dark, [0, 0.2, 0]);
      put(node, new THREE.TorusGeometry(0.5, 0.012, 8, 96), lamp, [0, 0.222, 0], [Math.PI / 2, 0, 0]);
      const disc = put(node, new THREE.CircleGeometry(0.42, 64), new THREE.MeshBasicMaterial({ ...light, map: glow("#fff", 1).material.map, color: plain }), [0, 0.225, 0], [-Math.PI / 2, 0, 0]);
      const pool = put(node, new THREE.PlaneGeometry(3.4, 3.4), new THREE.MeshBasicMaterial({ ...light, map: disc.material.map, color: plain, opacity: 0.3 }), [0, -0.3, 0], [-Math.PI / 2, 0, 0]);
      const ripple = put(node, new THREE.RingGeometry(0.8, 0.83, 96), new THREE.MeshBasicMaterial({ ...light, color: plain, opacity: 0, side: THREE.DoubleSide }), [0, -0.29, 0], [-Math.PI / 2, 0, 0]);
      const ray = put(node, new THREE.CylinderGeometry(0.85, 0.42, 3.4, 32, 1, true), shine(), [0, 1.96, 0]);
      return { node, ray, ripple, tint: (color) => [lamp, disc.material, pool.material, ripple.material].forEach((skin) => skin.color.copy(color)) };
    });
    orbs = Array.from({ length: SHOWN }, () => {
      const orb = glow("#ffffff", 1, 1);
      orb.visible = false;
      scene.add(orb);
      return orb;
    });
    ring = put(scene, new THREE.RingGeometry(0.94, 1, 72), new THREE.MeshBasicMaterial({ ...light, color: plain, opacity: 0, side: THREE.DoubleSide }), [0, 0.9, 0], [-Math.PI / 2, 0, 0]);

    own.each((by, now) => {
      box.rotation.y += by * 0.32 * calm;
      if (calm === 1) box.position.y = HOME + Math.sin(now * 1.3) * 0.05;
      if (!lit) return;
      loot.forEach((one, i) => {
        one.object.position.y = one.top + 0.96 + Math.sin(now * 1.5 + i * 1.4) * 0.035;
        stands[i].ripple.scale.setScalar(1 + ((now * 0.4 + i * 0.27) % 1) * 0.55);
        stands[i].ripple.material.opacity = (1 - ((now * 0.4 + i * 0.27) % 1)) * (one.big ? 0.8 : 0.4);
      });
      motes += by;
      if (motes < 0.45) return;
      motes = 0;
      const one = loot[(turn = (turn + 1) % loot.length)];
      own.burst(one.color, { from: [one.seat[0], one.top, one.seat[2]], count: one.big ? 16 : 7, speed: 0.75, up: 0.7, fall: -0.5, size: 0.055, life: 1.9 });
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
    hinges.forEach((hinge) => {
      hinge.visible = true;
      hinge.position.copy(hinge.userData.home);
      hinge.rotation.set(at * 2.05, 0, 0);
    });
  }

  function fling(k) {
    ajar = 1;
    hinges.forEach((hinge, i) => {
      const { home } = hinge.userData;
      hinge.position.set(Math.sin(i * 2.1) * k * 1.2, home.y + k * (9 + (i % 3) * 1.4), home.z + k * (1.6 + (i % 2)));
      hinge.rotation.set(k * (7 + i), k * (i - 2.5), k * (i % 2 ? 3 : -4));
      hinge.visible = k < 1;
    });
  }

  function spots(n) {
    return Array.from({ length: n }, (_, i) => {
      const side = i - (n - 1) / 2;
      return [side * 1.72, FLOOR, 1.5 - Math.abs(side) * 0.42];
    });
  }

  function clear() {
    loot = [];
    rest = [];
    for (const stand of stands) stand.node.visible = false;
    for (const orb of orbs) orb.visible = false;
  }

  async function shut(run) {
    if (ajar === 0 && loot.length === 0) return;
    lit = false;
    const look = stage.aim.y;
    lids(0);
    paint(plain);
    box.position.y = HOME;
    box.visible = true;
    await run.tween((k) => {
      box.scale.setScalar(Math.max(0.001, k));
      stage.aim.y = mix(look, LOOK, k);
      beam.material.uniforms.power.value *= 1 - k;
      for (const stand of stands) stand.node.position.y = mix(FLOOR, FLOOR - 3, k);
      for (const one of loot) one.object.scale.setScalar(Math.max(0.001, 1.3 - k * 2));
    }, { duration: 420 });
    clear();
  }

  async function land(run, sound, one, i) {
    const stand = stands[i];
    const orb = orbs[i];
    const [x, y, z] = one.seat;
    const top = y + 0.42;
    await run.tween((k) => {
      orb.position.set(x, mix(9.5, top, k), z);
      orb.scale.set(0.8, mix(3.4, 0.9, k), 1);
    }, { duration: 520, delay: i * 210, ease: fall });
    orb.visible = false;
    sound(one.big ? "rare" : "tick");
    stage.burst(one.color, { from: [x, top, z], count: one.big ? 190 : 70, speed: one.big ? 3.4 : 2, up: one.big ? 5 : 2.6, size: one.big ? 0.14 : 0.1, life: 1.2 });
    stage.shake.size = one.big ? 0.1 : 0.035;
    run.tween((k) => (stage.shake.size = (one.big ? 0.1 : 0.035) * (1 - k)), { duration: 320 });
    await run.tween((k) => {
      stand.tint(tint.copy(plain).lerp(one.color, k));
      stand.ray.material.uniforms.tone.value.copy(one.color);
      stand.ray.material.uniforms.power.value = mix(2.2, one.big ? 1 : 0.42, k);
      one.object.scale.setScalar(Math.max(0.001, k * 1.3));
      one.object.position.y = top + mix(0.4, 0.96, k);
    }, { duration: 460 });
  }

  export async function play({ results, run, sound }) {
    await shut(run);
    const best = bestOf(results);
    const color = colorOf(toneOf(best.prize));
    const big = isBig(best.prize);
    const { eye, aim, shake } = stage;
    const beats = big ? 5 : 3;
    calm = 0;
    run.tween((k) => (eye.z = mix(FAR, 8.4, k)), { duration: beats * 330, ease: sway });
    for (let i = 0; i < beats; i++) {
      const hard = (i + 1) / beats;
      sound("tick");
      await run.tween((k) => {
        const wave = Math.sin(k * Math.PI * 4) * (1 - k);
        box.rotation.z = wave * 0.1 * hard;
        box.rotation.x = Math.cos(k * Math.PI * 5) * (1 - k) * 0.05 * hard;
        box.position.y = HOME + Math.sin(k * Math.PI) * 0.22 * hard;
        lids(Math.abs(wave) * 0.07 * hard);
        halo.material.opacity = 0.4 + hard * 0.35;
        seams.color.copy(plain).lerp(color, hard * k);
      }, { duration: 330, ease: (x) => x });
    }
    box.rotation.x = box.rotation.z = 0;
    await run.tween((k) => (box.scale.set(1 + k * 0.07, 1 - k * 0.17, 1 + k * 0.07)), { duration: 170, ease: sway });
    paint(color);
    sound("flip");

    const shown = results.length <= SHOWN ? results.map((row) => ({ ...row, times: 1 })) : summaryOf(results);
    const first = shown.slice(0, SHOWN);
    const seats = spots(first.length);
    const mixed = first.map((_, i) => (i % 2 ? first.length - 1 - (i >> 1) : i >> 1));
    const made = mixed.map((place, i) => {
      const row = first[place];
      const object = new THREE.Object3D();
      object.position.set(seats[i][0], seats[i][1] + 0.8, seats[i][2]);
      object.scale.setScalar(0.001);
      return { id: i, object, top: seats[i][1] + 0.42, seat: seats[i], row, tone: toneOf(row.prize), color: colorOf(toneOf(row.prize)), big: isBig(row.prize) };
    });
    made.forEach((one, i) => {
      orbs[i].visible = true;
      orbs[i].material.color.copy(one.color);
      stands[i].node.position.set(one.seat[0], FLOOR - 3, one.seat[2]);
      stands[i].tint(plain);
      stands[i].ripple.material.opacity = 0;
      stands[i].ray.material.uniforms.power.value = 0;
      stands[i].node.visible = true;
    });

    stage.burst(color, { from: [0, 1, 0], count: big ? 340 : 190, speed: big ? 5 : 3.6, up: big ? 12 : 10, size: big ? 0.2 : 0.15, life: 1.6 });
    stage.burst("#ffffff", { from: [0, 1, 0], count: 60, speed: 2.4, up: 13, size: 0.1, life: 1 });
    shake.size = big ? 0.12 : 0.07;
    run.tween((k) => (shake.size = (big ? 0.12 : 0.07) * (1 - k)), { duration: 520 });
    run.tween((k) => {
      ring.scale.setScalar(1 + k * 7);
      ring.material.opacity = (1 - k) * 0.9;
    }, { duration: 760 });
    run.tween(fling, { duration: 1150, ease: rise });
    run.tween((k) => {
      box.scale.set(mix(1.07, 1, k), mix(0.83, 1, k), mix(1.07, 1, k));
    }, { duration: 260 });
    run.tween((k) => {
      halo.material.opacity = mix(1, 0.55, k);
      beam.material.uniforms.power.value = mix(big ? 1.9 : 1.4, 0.7, k);
    }, { duration: 900 });
    run.tween((k) => {
      box.scale.set(1 - k * 0.999, 1 + k * 1.6, 1 - k * 0.999);
      if (k < 1) return;
      box.visible = false;
      stage.burst(color, { from: [0, 0.6, 0], count: 120, speed: 3, up: 3, size: 0.12, life: 1 });
    }, { duration: 420, delay: 420, ease: sway });
    await Promise.all([
      run.tween((k) => {
        aim.y = mix(LOOK, 6.4, k);
        eye.y = mix(HIGH, 1.5, k);
        eye.z = mix(8.4, 11.5, k);
      }, { duration: 820, delay: 110, ease: sway }),
      ...made.map((one, i) =>
        run.tween((k) => {
          const out = i - (made.length - 1) / 2;
          orbs[i].position.set(out * 0.95 * k, mix(0.9, 7.6 + (i % 2) * 0.7, k), 0.4 * k);
          orbs[i].scale.set(mix(0.4, one.big ? 2 : 1.3, k), mix(3.6, one.big ? 2 : 1.3, k), 1);
        }, { duration: 900, delay: i * 80, ease: smooth })
      ),
    ]);
    loot = made;
    rest = [];
    await tick();
    await run.wait(big ? 420 : 160);
    run.tween((k) => {
      stands.forEach((stand, i) => (stand.node.position.y = mix(FLOOR - 3, FLOOR, Math.min(1, k * 1.12 - i * 0.03))));
      beam.material.uniforms.power.value = mix(0.7, 0, k);
      halo.material.opacity = mix(0.55, 0.3, k);
    }, { duration: 620 });
    run.tween((k) => {
      aim.y = mix(6.4, SEEN, k);
      eye.y = mix(1.5, HIGH, k);
      eye.z = mix(11.5, FAR, k);
    }, { duration: 760, ease: sway });
    await run.wait(280);
    await Promise.all(made.map((one, i) => land(run, sound, one, i)));
    rest = shown.slice(SHOWN);
    lit = true;
    await run.wait(200);
  }

  export function reset() {
    clear();
    lids(0);
    lit = false;
    calm = 1;
    box.visible = true;
    box.scale.setScalar(1);
    box.position.set(0, HOME, 0);
    stage.eye.set(0, HIGH, FAR);
    stage.aim.y = LOOK;
    beam.material.uniforms.power.value = 0;
    halo.material.opacity = 0.4;
    paint(plain);
  }
</script>

<div class="lootbox" class:won={loot.length > 0}>
  <canvas class="depth" bind:this={canvas}></canvas>

  {#if stage}
    {#each loot as one (one.id)}
      <div class="pinned" class:big={one.big} class:lit style="--own:{one.tone}" use:stage.pin={{ object: one.object }}><Loot row={one.row} size={188} /></div>
    {/each}
  {/if}
  {#if rest.length > 0}<div class="rest">{#each rest as row, i (i)}<span in:dissolve={{ delay: i * 30 }}><Loot {row} size={92} /></span>{/each}</div>{/if}

  <div class="name air"><Tabs /><Head {set} /><Pledge /></div>
  {#if !secret() && !busy() && loot.length === 0}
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
    opacity: 0.26;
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
    top: calc(60 * var(--u));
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
