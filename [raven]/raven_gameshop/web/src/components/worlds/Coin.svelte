<script>
  import { onMount } from "svelte";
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
  import { isBig, t, toneOf } from "../../lib/state.svelte.js";
  import { busy, goods, rows, secret } from "../../lib/game.svelte.js";
  import { bezier, fadeBlur } from "../../lib/motion.js";
  import { sideways } from "../../lib/scroll.js";
  import { colorOf, glow, group, light, mix, put, rig, skin, THREE } from "../../lib/rig.js";

  let { set } = $props();

  const sway = bezier(0.45, 0, 0.55, 1);
  const REST = 1.75;

  let canvas = $state();
  let call = $state("heads");
  let landed = $state(null);
  let stage, coin, rim, halo, ring, plain;
  let spin = 0;
  let calm = 1;

  const all = $derived(goods().filter((g) => g.prize.kind !== "nothing"));
  const haul = $derived(rows());

  function stamped(side) {
    const pic = document.createElement("canvas");
    pic.width = pic.height = 512;
    const pen = pic.getContext("2d");
    pen.fillStyle = "#666";
    pen.fillRect(0, 0, 512, 512);
    pen.translate(256, 256);
    pen.strokeStyle = pen.fillStyle = "#fff";
    pen.lineWidth = 12;
    pen.beginPath();
    pen.arc(0, 0, 226, 0, Math.PI * 2);
    pen.stroke();
    for (let i = 0; i < 60; i++) {
      pen.save();
      pen.rotate((i * Math.PI) / 30);
      pen.fillRect(-2.5, -212, 5, i % 5 ? 10 : 24);
      pen.restore();
    }
    if (side === "heads") {
      pen.beginPath();
      pen.moveTo(-104, 74);
      for (const [x, y] of [[-124, -66], [-58, -6], [0, -112], [58, -6], [124, -66], [104, 74]]) pen.lineTo(x, y);
      pen.closePath();
      pen.fill();
      pen.fillRect(-104, 92, 208, 22);
      for (const [x, y] of [[-124, -84], [0, -132], [124, -84]]) {
        pen.beginPath();
        pen.arc(x, y, 15, 0, Math.PI * 2);
        pen.fill();
      }
    } else {
      for (const way of [-1, 1]) {
        for (let i = 0; i < 5; i++) {
          pen.beginPath();
          pen.moveTo(way * 8, -40 + i * 26);
          pen.quadraticCurveTo(way * (100 - i * 6), -66 + i * 20, way * (156 - i * 24), -124 + i * 46);
          pen.quadraticCurveTo(way * (110 - i * 10), -20 + i * 26, way * 8, -18 + i * 26);
          pen.fill();
        }
      }
      pen.beginPath();
      pen.moveTo(0, -118);
      pen.lineTo(24, -70);
      pen.lineTo(12, 120);
      pen.lineTo(-12, 120);
      pen.lineTo(-24, -70);
      pen.fill();
    }
    const map = new THREE.CanvasTexture(pic);
    map.center.set(0.5, 0.5);
    map.anisotropy = 8;
    return map;
  }

  onMount(() => {
    const own = rig(canvas, { fov: 30, at: [0, 1.5, 13.5], look: [0, 1.12, 0], bright: 1.1 });
    const { scene } = own;
    plain = colorOf(getComputedStyle(canvas).getPropertyValue("--accent") || "#0aaffb");
    const key = new THREE.DirectionalLight("#ffffff", 3);
    key.position.set(3, 5, 7);
    const back = new THREE.DirectionalLight(plain, 5);
    back.position.set(-6, 2, -3);
    scene.add(key, back);
    halo = glow(plain, 9, 0.34);
    halo.position.set(0, REST, -1.6);
    scene.add(halo);

    coin = group(scene, [0, REST, 0]);
    const steel = skin("#6f7e9c", { rough: 0.24, metal: 1 });
    const dark = skin("#1a2232", { rough: 0.4, metal: 0.8 });
    rim = new THREE.MeshBasicMaterial({ color: plain, toneMapped: false });
    const edge = put(coin, new THREE.CylinderGeometry(1.5, 1.5, 0.24, 96, 1, true), dark);
    edge.rotation.x = Math.PI / 2;
    put(coin, new THREE.TorusGeometry(1.5, 0.018, 8, 96), rim);
    for (const side of [1, -1]) {
      put(coin, new THREE.TorusGeometry(1.46, 0.06, 14, 96), steel, [0, 0, side * 0.12]);
      const map = stamped(side > 0 ? "heads" : "tails");
      const face = put(coin, new THREE.CircleGeometry(1.45, 96), skin("#8c9cbb", { rough: 0.3, metal: 1, map, bumpMap: map, bumpScale: 7 }), [0, 0, side * 0.12]);
      if (side < 0) face.rotation.set(Math.PI, 0, 0);
    }
    ring = put(scene, new THREE.RingGeometry(0.95, 1, 80), new THREE.MeshBasicMaterial({ ...light, color: plain, opacity: 0, side: THREE.DoubleSide }), [0, REST, -0.3]);

    own.each((by, now) => {
      coin.rotation.y = Math.sin(now * 0.8) * 0.42 * calm;
      coin.position.y += (REST + Math.sin(now * 1.4) * 0.06 - coin.position.y) * calm * Math.min(1, by * 6);
    });
    stage = own;
    return () => own.drop();
  });

  const facing = (side) => (side === "heads" ? 0 : Math.PI);

  async function choose(side) {
    if (busy() || call === side) return;
    landed = null;
    call = side;
    const from = spin;
    const to = Math.ceil((from - facing(side)) / (Math.PI * 2)) * Math.PI * 2 + facing(side);
    const start = performance.now();
    const go = (now) => {
      if (busy() || call !== side) return;
      const k = Math.min(1, (now - start) / 520);
      coin.rotation.x = spin = mix(from, to, sway(k));
      if (k < 1) requestAnimationFrame(go);
    };
    requestAnimationFrame(go);
  }

  export async function play({ row, run, sound }) {
    landed = null;
    const good = row.prize.kind !== "nothing";
    const side = good === (call === "heads") ? "heads" : "tails";
    const color = colorOf(toneOf(row.prize));
    const big = isBig(row.prize);
    const { eye, aim, shake } = stage;
    const from = spin % (Math.PI * 2);
    const to = Math.PI * 2 * (big ? 11 : 8) + facing(side);
    calm = 0;
    rim.color.copy(plain);
    halo.material.color.copy(plain);
    coin.scale.setScalar(1);
    await run.tween((k) => (coin.position.y = REST - k * 0.4), { duration: 260, ease: sway });
    sound("flip");
    stage.burst(plain, { from: [0, REST - 1, 0], count: 60, speed: 3, up: 2.4, size: 0.1, life: 0.9 });
    await run.tween((k) => {
      const up = 4 * k * (1 - k);
      coin.position.y = REST - 0.4 * (1 - k) + up * 2.8;
      coin.position.z = up * 1.6;
      coin.rotation.x = spin = mix(from, to, k);
      coin.rotation.y = Math.sin(k * Math.PI) * 0.35;
      aim.y = 1.12 + up * 1.9;
      eye.z = 13.5 + up * 2;
      halo.material.opacity = 0.34 * (1 - up * 0.7);
    }, { duration: big ? 2100 : 1600, ease: (x) => x });
    sound("tick");
    spin = facing(side);
    coin.rotation.x = spin;
    landed = side;
    if (good) {
      rim.color.copy(color);
      halo.material.color.copy(color);
      ring.material.color.copy(color);
      stage.burst(color, { from: [0, REST, 0.4], count: big ? 320 : 130, speed: big ? 6 : 4, up: big ? 5 : 3.4, size: big ? 0.19 : 0.13, life: 1.6 });
      run.tween((k) => {
        ring.scale.setScalar(1.5 + k * 4);
        ring.material.opacity = (1 - k) * 0.9;
      }, { duration: 800 });
    }
    run.tween((k) => (shake.size = (big ? 0.12 : 0.05) * (1 - k)), { duration: 420 });
    await run.tween((k) => {
      const press = Math.sin(k * Math.PI) * 0.16;
      coin.scale.setScalar(1 + press);
      coin.rotation.x = spin + Math.sin(k * Math.PI * 3) * (1 - k) * 0.2;
      halo.material.opacity = good ? mix(1, 0.55, k) : mix(0.1, 0.2, k);
    }, { duration: 620, ease: sway });
    calm = 0.4;
    await run.wait(good ? 260 : 420);
  }

  export function reset() {
    landed = null;
    calm = 1;
    rim.color.copy(plain);
    halo.material.color.copy(plain);
    halo.material.opacity = 0.34;
  }
</script>

<div class="coin" class:done={landed}>
  <canvas class="depth" bind:this={canvas}></canvas>
  {#each ["heads", "tails"] as side (side)}
    <button type="button" class="call {side}" class:on={call === side} class:hit={landed === side} disabled={busy()} aria-pressed={call === side} onclick={() => choose(side)}>
      <b>{t(side)}</b><small>{call === side ? t("call") : ""}</small>
    </button>
  {/each}

  <div class="name air"><Head {set} center /><Tabs /></div>
  <div class="row" use:sideways>
    {#if haul.length > 0}
      {#each haul as row, i (i)}<span in:fadeBlur><Loot {row} size={132} /></span>{/each}
    {:else if !secret()}
      {#each all as g (g.id)}<Tile prize={g.prize} size={132} amount={g.amount} corner={g.chance} note={g.gone || !g.chance ? g.note : ""} gone={g.gone} lock={g} />{/each}
    {/if}
  </div>
  <div class="foot air"><Pledge /><Cost /><Count /><Go size={58} wide={240} /></div>
  <div class="say air"><Say /></div>
  <div class="esc"><Close /></div>
</div>

<style>
  .coin {
    background: linear-gradient(180deg, rgba(5, 7, 12, 0.6), rgba(5, 7, 12, 0.36) 45%, rgba(5, 7, 12, 0.84));
  }
  .call {
    position: absolute;
    top: calc(50% - 210 * var(--u));
    width: calc(50% - 260 * var(--u));
    height: calc(260 * var(--u));
    display: flex;
    flex-direction: column;
    justify-content: center;
    padding: 0;
    border: 0;
    background: none;
    color: var(--text);
    cursor: pointer;
    opacity: 0.42;
    transition: opacity var(--dur) var(--ease);
  }
  .call:disabled {
    cursor: default;
  }
  .call b {
    font-family: var(--font-head);
    font-size: calc(104 * var(--u));
    font-weight: 600;
    line-height: 1.15;
    transition:
      color var(--dur) var(--ease),
      transform 420ms var(--ease);
  }
  .call small {
    height: calc(26 * var(--u));
    font-family: var(--font-head);
    font-size: calc(18 * var(--u));
    font-weight: 500;
    color: var(--text);
  }
  .heads {
    left: 0;
    align-items: flex-end;
  }
  .tails {
    right: 0;
    align-items: flex-start;
  }
  .call:hover:not(:disabled) {
    opacity: 0.75;
  }
  .call.on,
  .call.on:hover {
    opacity: 1;
  }
  .on b {
    color: var(--accent);
  }
  .heads.on b {
    transform: translateX(calc(-12 * var(--u)));
  }
  .tails.on b {
    transform: translateX(calc(12 * var(--u)));
  }
  .done .call {
    opacity: 0.2;
  }
  .done .call.hit {
    opacity: 1;
  }
  .name {
    position: absolute;
    left: 50%;
    top: calc(40 * var(--u));
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: calc(12 * var(--u));
    transform: translateX(-50%);
  }
  .row {
    position: absolute;
    left: 50%;
    top: calc(50% + 150 * var(--u));
    max-width: calc(100vw - 96 * var(--u));
    display: flex;
    gap: calc(12 * var(--u));
    padding: calc(4 * var(--u));
    overflow-x: auto;
    transform: translateX(-50%);
  }
  .foot {
    position: absolute;
    left: 50%;
    bottom: calc(86 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(30 * var(--u));
    transform: translateX(-50%);
  }
  .say {
    position: absolute;
    left: 0;
    right: 0;
    bottom: calc(48 * var(--u));
    text-align: center;
  }
  .esc {
    position: absolute;
    right: calc(48 * var(--u));
    top: calc(44 * var(--u));
  }
</style>
