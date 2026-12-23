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
  import { chances, isBig, toneOf } from "../../lib/state.svelte.js";
  import { drawFrom } from "../../lib/rules.js";
  import { busy, goods, press, rows, secret, several } from "../../lib/game.svelte.js";
  import { bezier, fadeBlur } from "../../lib/motion.js";
  import { more } from "../../lib/scroll.js";
  import { colorOf, glow, group, mix, put, rig, skin, THREE } from "../../lib/rig.js";

  let { set } = $props();

  const sway = bezier(0.45, 0, 0.55, 1);
  const roll = bezier(0.3, 0.2, 0.3, 1);
  const BALL = 0.31;
  const BOWL = 1.42;
  const X = -2.5;
  const GROUND = -1.18;
  const MOUTH = [0.02, -0.98, 1.05];

  let canvas = $state();
  let knobSpot = $state();
  let stage = $state.raw(null);
  let loot = $state.raw(null);
  let machine, bowl, knob, flap, halo, plain, clear, half, balls;
  let stir = 0;

  const all = $derived(goods());
  const haul = $derived(rows());

  function shell(parent, color) {
    const ball = group(parent);
    const paint = skin(color, { rough: 0.28, metal: 0.05 });
    const low = put(ball, half, paint);
    low.rotation.x = Math.PI;
    const top = put(ball, half, clear);
    const belt = put(ball, new THREE.TorusGeometry(BALL, 0.018, 8, 40), paint, [0, 0, 0], [Math.PI / 2, 0, 0]);
    return { ball, low, top, belt, paint };
  }

  function settle(times, by = 0) {
    for (let n = 0; n < times; n++) {
      for (const one of balls) {
        if (by) {
          one.way.y -= 5 * by;
          one.at.addScaledVector(one.way, by);
          one.way.multiplyScalar(1 - by * 1.4);
        } else one.at.y -= 0.02;
      }
      for (let i = 0; i < balls.length; i++) {
        for (let j = i + 1; j < balls.length; j++) {
          const gap = balls[i].at.clone().sub(balls[j].at);
          const far = gap.length() || 0.001;
          if (far >= BALL * 2) continue;
          gap.multiplyScalar((BALL * 2 - far) / far / 2);
          balls[i].at.add(gap);
          balls[j].at.sub(gap);
          if (by) {
            balls[i].way.addScaledVector(gap, 3);
            balls[j].way.addScaledVector(gap, -3);
          }
        }
        const { at, way } = balls[i];
        const reach = BOWL - BALL - 0.04;
        if (at.length() > reach) {
          const out = at.clone().normalize();
          at.copy(out).multiplyScalar(reach);
          const into = way.dot(out);
          if (into > 0) way.addScaledVector(out, -into * 1.35);
        }
        if (at.y < -0.72) {
          at.y = -0.72;
          way.y = Math.abs(way.y) * 0.3;
        }
      }
    }
    for (const one of balls) one.body.ball.position.copy(one.at);
  }

  onMount(() => {
    const own = rig(canvas, { fov: 28, at: [0, 1.9, 15], look: [0, 1.25, 0], bright: 0.95 });
    const { scene } = own;
    plain = colorOf(getComputedStyle(canvas).getPropertyValue("--accent") || "#0aaffb");
    scene.environmentIntensity = 0.55;
    const key = new THREE.DirectionalLight("#ffffff", 1.5);
    key.position.set(4, 7, 7);
    const back = new THREE.DirectionalLight(plain, 2.6);
    back.position.set(-6, 4, -4);
    scene.add(key, back);

    half = new THREE.SphereGeometry(BALL, 32, 16, 0, Math.PI * 2, 0, Math.PI / 2);
    clear = new THREE.MeshStandardMaterial({ color: "#cfe2f7", roughness: 0.08, metalness: 0.1, transparent: true, opacity: 0.26, side: THREE.DoubleSide, depthWrite: false });
    const body = skin("#222b3f", { rough: 0.34, metal: 0.35 });
    const dark = skin("#0e131e", { rough: 0.45, metal: 0.4 });
    const steel = skin("#9aabcb", { rough: 0.22, metal: 1 });
    const blue = skin(plain, { rough: 0.32, metal: 0.15 });

    machine = group(scene, [X, 0, 0]);
    put(machine, new RoundedBoxGeometry(2.5, 2.3, 2.1, 8, 0.36), body, [0, -0.05, 0]);
    put(machine, new RoundedBoxGeometry(2.62, 0.3, 2.22, 6, 0.14), blue, [0, 1.08, 0]);
    put(machine, new RoundedBoxGeometry(2.62, 0.28, 2.22, 6, 0.13), blue, [0, -1.18, 0]);
    for (const x of [-0.92, 0.92]) for (const z of [-0.7, 0.7]) put(machine, new THREE.CylinderGeometry(0.16, 0.2, 0.2, 24), dark, [x, -1.4, z]);

    put(machine, new RoundedBoxGeometry(1.24, 0.74, 0.2, 6, 0.1), dark, [0, -0.66, 1.0]);
    flap = group(machine, [0, -0.36, 1.12]);
    put(flap, new RoundedBoxGeometry(1.04, 0.56, 0.05, 4, 0.025), clear, [0, -0.29, 0]);

    knob = group(machine, [0, 0.36, 1.06]);
    put(knob, new THREE.CylinderGeometry(0.46, 0.5, 0.12, 48), steel, [0, 0, 0], [Math.PI / 2, 0, 0]);
    put(knob, new THREE.CylinderGeometry(0.37, 0.37, 0.16, 48), body, [0, 0, 0.06], [Math.PI / 2, 0, 0]);
    put(knob, new RoundedBoxGeometry(0.2, 0.78, 0.24, 6, 0.09), blue, [0, 0, 0.2]);
    knobSpot = knob;

    bowl = group(machine, [0, 2.42, 0]);
    const glass = new THREE.MeshStandardMaterial({ color: "#dceaff", roughness: 0.04, metalness: 0.2, transparent: true, opacity: 0.17, depthWrite: false });
    const globe = put(bowl, new THREE.SphereGeometry(BOWL, 64, 40), glass);
    globe.renderOrder = 5;
    put(bowl, new THREE.CylinderGeometry(0.62, 0.86, 0.2, 48), blue, [0, 1.36, 0]);
    put(bowl, new THREE.SphereGeometry(0.2, 32, 20), steel, [0, 1.56, 0]);
    put(bowl, new THREE.CylinderGeometry(1.18, 1.24, 0.14, 56), steel, [0, -1.18, 0]);

    balls = Array.from({ length: 24 }, (_, i) => {
      const color = secret() ? plain : colorOf(toneOf(drawFrom(set.prizes, chances())));
      const one = { body: shell(bowl, color), at: new THREE.Vector3(Math.sin(i * 2.4) * 0.8, -0.6 + (i % 8) * 0.2, Math.cos(i * 2.4) * 0.8), way: new THREE.Vector3() };
      one.body.ball.rotation.set(i * 1.7, i * 2.3, i);
      return one;
    });
    settle(160);
    halo = glow(plain, 9, 0.3);
    halo.position.set(X, 1.6, -2.4);
    scene.add(halo);

    own.each((by, now) => {
      machine.rotation.y = 0.2 + Math.sin(now * 0.6) * 0.05;
      if (stir <= 0) return;
      stir -= by;
      settle(1, by);
      for (const one of balls) {
        one.body.ball.rotation.x += one.way.z * by * 2;
        one.body.ball.rotation.z -= one.way.x * by * 2;
      }
    });
    stage = own;
    return () => own.drop();
  });

  function toss(strength) {
    stir = 1.6;
    for (const { way } of balls) way.set((Math.random() - 0.5) * strength, Math.random() * strength * 1.1, (Math.random() - 0.5) * strength);
  }

  let last = null;
  let away = 0;

  function stand(k) {
    away = k;
    machine.position.x = X - k * 1.1;
    machine.position.z = -k * 3;
  }

  function clean() {
    loot = null;
    if (!last) return;
    stage.scene.remove(last.ball);
    last.paint.dispose();
    last = null;
  }

  export async function play({ row, run, sound }) {
    clean();
    if (away) await run.tween((k) => stand(1 - k), { duration: 360 });
    const color = colorOf(toneOf(row.prize));
    const big = isBig(row.prize);
    const from = knob.rotation.z;
    for (let i = 0; i < 2; i++) {
      sound("tick");
      toss(big ? 5.4 : 4);
      await run.tween((k) => {
        knob.rotation.z = from - Math.PI * (i + k);
        machine.position.x = X + Math.sin(k * Math.PI * 6) * (1 - k) * 0.035;
      }, { duration: 560, ease: sway });
    }
    const one = shell(stage.scene, color);
    last = one;
    const { ball } = one;
    const start = machine.localToWorld(new THREE.Vector3(0, -0.6, 0.72));
    const rest = machine.localToWorld(new THREE.Vector3(...MOUTH).setZ(1.95));
    const floor = new THREE.Vector3(X + 1.55, GROUND, 2.7);
    const front = new THREE.Vector3(X + 1.35, 0.95, 4);
    sound("flip");
    run.tween((k) => (flap.rotation.x = -Math.sin(k * Math.PI) * 1.1), { duration: 620, ease: sway });
    await run.tween((k) => {
      ball.position.lerpVectors(start, rest, k);
      ball.position.y -= Math.sin(k * Math.PI) * 0.06;
      ball.rotation.x = k * 5;
    }, { duration: 620, ease: sway });
    const way = floor.clone().sub(rest).setY(0);
    const axis = new THREE.Vector3(way.z, 0, -way.x).normalize();
    const from0 = ball.quaternion.clone();
    const spin = new THREE.Quaternion();
    const turns = way.length() / BALL;
    await run.tween((k) => {
      ball.position.lerpVectors(rest, floor, k);
      ball.position.y = mix(rest.y, GROUND, Math.min(1, k * 4) ** 2);
      ball.quaternion.copy(spin.setFromAxisAngle(axis, turns * k)).multiply(from0);
    }, { duration: 1150, ease: roll });
    const from1 = ball.quaternion.clone();
    const flat = new THREE.Quaternion();
    await run.tween((k) => {
      ball.position.lerpVectors(floor, front, k);
      ball.quaternion.slerpQuaternions(from1, flat, k);
      ball.scale.setScalar(mix(1, 2.1, k));
      stand(k);
      halo.material.opacity = mix(0.3, 0.12, k);
    }, { duration: 760 });
    for (let i = 0; i < (big ? 3 : 1); i++) await run.tween((k) => (ball.rotation.z = Math.sin(k * Math.PI * 4) * (1 - k) * 0.24), { duration: 330, ease: (x) => x });

    const object = new THREE.Object3D();
    object.position.copy(front);
    object.scale.setScalar(0.001);
    loot = { object, row };
    await tick();
    sound("flip");
    halo.material.color.copy(color);
    stage.burst(color, { from: front.toArray(), count: big ? 300 : 110, speed: big ? 4 : 2.6, up: big ? 4 : 2.6, size: big ? 0.13 : 0.09, life: 1.5 });
    one.paint.transparent = true;
    await run.tween((k) => {
      one.top.position.y = k * 0.62;
      one.top.rotation.z = k * 0.5;
      one.low.position.y = one.belt.position.y = -k * 0.5;
      one.paint.opacity = 1 - k * 0.75;
      halo.material.opacity = Math.sin(k * Math.PI * 0.75) * 0.9;
      object.scale.setScalar(Math.max(0.001, k * 0.92));
    }, { duration: 700 });
    await run.wait(200);
  }

  export function reset() {
    clean();
    stand(0);
    halo.material.color.copy(plain);
    halo.material.opacity = 0.3;
  }
</script>

<div class="capsule">
  <canvas class="depth" bind:this={canvas}></canvas>
  {#if stage}
    <button type="button" class="pinned turn" disabled={busy()} onclick={press} aria-label={set.label} use:stage.pin={{ object: knobSpot }}></button>
    {#if loot}<div class="pinned" use:stage.pin={{ object: loot.object }}><Loot row={loot.row} size={210} /></div>{/if}
  {/if}

  <div class="card">
    <div class="top air"><Head {set} /><Close /></div>
    <Tabs />
    <div class="line scroll" use:more>
      {#if several()}
        {#each haul as row, i (i)}<span in:fadeBlur><Loot {row} size={132} /></span>{/each}
      {:else if !secret()}
        {#each all as g (g.id)}<Tile prize={g.prize} size={132} amount={g.amount} corner={g.chance} note={g.gone || !g.chance ? g.note : ""} gone={g.gone} lock={g} />{/each}
      {/if}
    </div>
    <div class="air"><Pledge /></div>
    <div class="top air"><Cost /><Count /></div>
    <Go size={60} wide={260} />
    <div class="say air"><Say /></div>
  </div>
</div>

<style>
  .capsule {
    background: linear-gradient(90deg, rgba(5, 7, 12, 0.3), rgba(5, 7, 12, 0.76) 62%);
  }
  .turn {
    width: calc(150 * var(--u));
    height: calc(150 * var(--u));
    padding: 0;
    border: 0;
    border-radius: 50%;
    background: none;
    cursor: pointer;
  }
  .turn:disabled {
    cursor: default;
  }
  .card {
    position: absolute;
    left: calc(50% + 50 * var(--u));
    top: 50%;
    width: calc(440 * var(--u));
    max-height: calc(860 * var(--u));
    display: flex;
    flex-direction: column;
    gap: calc(20 * var(--u));
    transform: translateY(-50%);
  }
  .top {
    display: flex;
    align-items: center;
    justify-content: space-between;
    flex-wrap: wrap;
    gap: calc(16 * var(--u));
  }
  .line {
    min-height: calc(280 * var(--u));
    display: grid;
    grid-template-columns: repeat(3, auto);
    justify-content: space-between;
    align-content: start;
    gap: calc(14 * var(--u));
    padding: calc(4 * var(--u));
  }
  .say {
    min-height: calc(22 * var(--u));
    text-align: center;
  }
</style>
