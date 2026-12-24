<script>
  import { onMount, untrack } from "svelte";
  import Empty from "../components/Empty.svelte";
  import Icon from "../components/Icon.svelte";
  import Segment from "../components/Segment.svelte";
  import Slider from "../components/Slider.svelte";
  import { awake } from "../lib/awake.js";
  import { drag } from "../lib/drag.js";
  import { glass } from "../lib/glass.js";
  import { blend, middle, nearest, PLAIN, SHAPES, wheel, zoomText } from "../lib/look.js";
  import { eased, fade, ms } from "../lib/motion.js";
  import { send } from "../lib/nui.js";
  import { added, loadPhotos, photos } from "../lib/photos.svelte.js";
  import { savePicture } from "../lib/picture.js";
  import { complain, openApp, phone, pictureUrl, t } from "../lib/phone.svelte.js";

  let { active } = $props();
  const C = phone.cfg.camera;
  const P = phone.cfg.pictures;
  const LOOKS = [{ name: "none", ...PLAIN }, ...C.looks];
  const WIDTH = 450;
  const STAGE = 600;
  const SIDE = 112;

  let node = $state();
  let canvas = $state();
  let tiny = $state([]);
  let view = null;
  let on = $state(null);
  let front = $state(false);
  let zoom = $state(1);
  let timer = $state(0);
  let shape = $state(0);
  let grid = $state(false);
  let flash = $state(false);
  let look = $state(0);
  let light = $state(100);
  let pose = $state(0);
  let tab = $state(C.looks.length ? "looks" : "light");
  let left = $state(0);
  let blink = $state(0);
  let saving = $state(0);
  let fresh = $state(null);

  const here = $derived(active && phone.shown && !phone.locked && !phone.ring);
  const poses = $derived(front && C.poses.length > 0);
  const tabs = $derived([...(C.looks.length ? [["looks", "camera_looks"]] : []), ...(C.light ? [["light", "camera_light"]] : []), ...(poses ? [["poses", "camera_poses"]] : [])].map(([value, key]) => ({ value, label: t(key) })));
  const how = $derived(blend(LOOKS[look], { ...PLAIN, light: light / 100 }));
  const high = $derived(Math.min(STAGE, WIDTH / SHAPES[C.shapes[shape]]));
  const step = $derived(nearest(zoom, C.zoom));
  const last = $derived(fresh || (photos.list?.[0] ? pictureUrl(photos.list[0].name, true) : null));

  async function start() {
    on = null;
    const got = await send("camera", { on: true, front });
    if (here) on = got.on === true;
  }
  $effect(() => {
    if (!here) return;
    untrack(start);
    return () => {
      clearTimeout(count);
      left = pose = 0;
      zoom = 1;
      send("camera", { on: false });
    };
  });
  const stopped = (e) => e.detail.on === false && (on = false);

  onMount(() => {
    loadPhotos();
    view = glass(canvas);
    if (!view) complain("camera_blind");
    return () => view?.end();
  });

  // The width of the game that is seen, it glides when the shape changes
  let width = 0;
  let glide = null;
  function seen() {
    const { width: w, height: h } = view.size();
    const goal = middle(w, h, SHAPES[C.shapes[shape]]).w;
    if (!width) width = goal;
    if (glide?.to !== goal && Math.abs(goal - width) > 0.5) glide = { from: width, to: goal, at: performance.now() };
    if (glide) {
      const share = ms("normal") ? (performance.now() - glide.at) / ms("normal") : 1;
      width = glide.from + (glide.to - glide.from) * eased(share);
      if (share >= 1) glide = null;
    }
    return { x: w / 2, y: h / 2, w: width, h: (width * STAGE) / WIDTH };
  }
  const paint = () => view.draw({ width: 675, height: 900, part: seen(), look: how });

  let pulled = { x: 0, y: 0 };
  $effect(() => {
    if (!on || !view) return;
    let run;
    let before = 0;
    let shown = -1e9;
    const frame = (now) => {
      run = requestAnimationFrame(frame);
      if (now - before < 1000 / C.fps - 2) return;
      before = now;
      untrack(() => {
        if (pulled.x || pulled.y) {
          send("cameraTurn", pulled);
          pulled = { x: 0, y: 0 };
        }
        if (tab === "looks" && now - shown > 1500) {
          shown = now;
          sample();
        }
        paint();
      });
    };
    run = requestAnimationFrame(frame);
    return () => cancelAnimationFrame(run);
  });

  // What every look makes of the picture right now
  function sample() {
    const { width: w, height: h } = view.size();
    const s = Math.min(w, h);
    LOOKS.forEach((one, i) => {
      if (!tiny[i]) return;
      view.draw({ width: SIDE, height: SIDE, part: { x: w / 2, y: h / 2, w: s, h: s }, look: one });
      tiny[i].getContext("2d").drawImage(canvas, 0, 0);
    });
  }

  function copy(w, h, part, side = null) {
    view.draw({ width: w, height: h, part, look: how });
    const out = document.createElement("canvas");
    Object.assign(out, side ? { width: side, height: side } : { width: w, height: h });
    const s = Math.min(w, h);
    const g = out.getContext("2d");
    if (side) g.drawImage(canvas, (w - s) / 2, (h - s) / 2, s, s, 0, 0, side, side);
    else g.drawImage(canvas, 0, 0);
    return out;
  }

  let count;
  function shoot() {
    if (!on || !view || saving > 2) return;
    clearTimeout(count);
    if (left) return (left = 0);
    const wait = C.timers[timer] || 0;
    if (!wait) return take();
    const next = (n) => {
      left = n;
      if (n) count = setTimeout(() => next(n - 1), 1000);
      else take();
    };
    next(wait);
  }

  // One after the other, the server keeps one picture at a time
  let line = Promise.resolve();
  async function take() {
    if (flash) await send("cameraFlash");
    if (!on) return;
    blink += 1;
    const all = view.size();
    const part = middle(all.width, all.height, SHAPES[C.shapes[shape]]);
    const k = Math.min(1, P.side / Math.max(part.w, part.h));
    const [w, h] = [Math.round(part.w * k), Math.round(part.h * k)];
    const from = { x: all.width / 2, y: all.height / 2, w: part.w, h: part.h };
    const picture = copy(w, h, from);
    const mine = copy(w, h, from, 128).toDataURL("image/webp", 0.8);
    paint();
    const before = fresh;
    fresh = mine;
    saving += 1;
    line = line.then(async () => {
      const row = await savePicture(picture, undefined, true);
      saving -= 1;
      if (row.why) {
        if (fresh === mine) fresh = before;
        return complain(row.why, "");
      }
      added(row);
    });
  }

  async function flip() {
    clearTimeout(count);
    left = pose = 0;
    zoom = 1;
    const got = await send("cameraFront", { on: !front });
    front = got.on === true;
    if (!front && tab === "poses") tab = tabs[0]?.value;
  }
  function setZoom(value) {
    zoom = value;
    send("cameraZoom", { zoom });
  }
  function setPose(i) {
    pose = pose === i ? 0 : i;
    send("cameraPose", { pose });
  }
  let from = { x: 0, y: 0 };
  const pull = {
    start: (e) => on && !e.target.closest("button") && ((from = { x: 0, y: 0 }), true),
    move: (by) => {
      pulled = { x: pulled.x + (by.x - from.x) / WIDTH, y: pulled.y + (by.y - from.y) / WIDTH };
      from = by;
    },
  };
  const next = (now, list) => (now + 1) % list.length;
  const key = (e) => {
    if (!here || !awake(node) || phone.panel || e.repeat || (e.key !== "Enter" && e.key !== " ") || e.target.closest?.("button, input")) return;
    e.preventDefault();
    shoot();
  };
</script>

<svelte:window onkeydown={key} onphone:camera={stopped} />

<div class="camera screen dark" bind:this={node}>
  <div class="stage" use:drag={pull} onwheel={(e) => on && setZoom(wheel(zoom, e.deltaY, C.zoom))}>
    <canvas bind:this={canvas} class:on></canvas>
    {#if C.grid}
      <div class="lines" class:on={grid && on} aria-hidden="true">
        <i class="v" style:left="33.33%"></i><i class="v" style:left="66.66%"></i>
        <i class="h" style:transform="translateY({-high / 6}px)"></i><i class="h" style:transform="translateY({high / 6}px)"></i>
      </div>
    {/if}
    <i class="mask" style:transform="translateY({(STAGE - high) / 2 - STAGE / 2}px)"></i>
    <i class="mask low" style:transform="translateY({STAGE / 2 - (STAGE - high) / 2}px)"></i>
    {#key blink}{#if blink}<i class="blink"></i>{/if}{/key}
    {#if left}{#key left}<strong class="count" aria-live="assertive">{left}</strong>{/key}{/if}
    {#if on === false}<div class="off" transition:fade={{}}><Empty icon="camera" title={t("camera_not_now")} text={t("camera_not_now_text")}><button class="btn press" onclick={start}>{t("try_again")}</button></Empty></div>{/if}
    <div class="zoom gd" class:gone={!on} role="group" aria-label={t("camera_zoom")}>
      <i style:transform="translateX({C.zoom.indexOf(step) * 42}px)"></i>
      {#each C.zoom as z (z)}<button class:on={z === step} onclick={() => setZoom(z)} aria-pressed={z === step}>{z === step ? `${zoomText(zoom)}×` : zoomText(z)}</button>{/each}
    </div>
  </div>

  <div class="top">
    {#if C.flash}<button class="rnd press" class:on={flash} onclick={() => (flash = !flash)} aria-pressed={flash} aria-label={t("camera_flash")}><Icon name="bolt" size={23} solid={flash} /></button>{/if}
    {#if C.timers.length > 1}<button class="press chip" class:on={C.timers[timer] > 0} onclick={() => (timer = next(timer, C.timers))} aria-label="{t('camera_timer')} {C.timers[timer]}"><Icon name="timer" size={21} />{#if C.timers[timer]}<span>{t("camera_seconds", C.timers[timer])}</span>{/if}</button>{/if}
    {#if C.shapes.length > 1}<button class="press chip" onclick={() => (shape = next(shape, C.shapes))} aria-label={t("camera_shape")}><u style:transform="scale({C.shapes[shape] === 'wide' ? 1 : C.shapes[shape] === 'square' ? 0.72 : 0.6}, {C.shapes[shape] === 'wide' ? 0.66 : 0.82})"></u><span>{t(`shape_${C.shapes[shape]}`)}</span></button>{/if}
    {#if C.grid}<button class="rnd press" class:on={grid} onclick={() => (grid = !grid)} aria-pressed={grid} aria-label={t("camera_grid")}><Icon name="thirds" size={23} /></button>{/if}
  </div>

  <div class="tray">
    <div class="part looks" class:on={tab === "looks"} inert={tab !== "looks"}>
      {#each LOOKS as one, i (one.name)}<button class="press" class:on={look === i} onclick={() => (look = i)} aria-pressed={look === i}><canvas width={SIDE} height={SIDE} bind:this={tiny[i]}></canvas><span class="cut">{t(`look_${one.name}`)}</span></button>{/each}
    </div>
    <div class="part light" class:on={tab === "light"} inert={tab !== "light"}>
      <Icon name="moon" size={20} /><Slider value={light} min={50} max={150} label={t("camera_light")} onchange={(v) => (light = Math.abs(v - 100) < 4 ? 100 : v)} /><Icon name="sun" size={23} /><b>{light > 100 ? "+" : ""}{light - 100}</b>
    </div>
    <div class="part poses" class:on={tab === "poses"} inert={tab !== "poses"}>
      {#each C.poses as name, i (name)}<button class="press" class:on={pose === i + 1} onclick={() => setPose(i + 1)} aria-pressed={pose === i + 1}>{t(`pose_${name}`)}</button>{/each}
    </div>
  </div>
  {#if tabs.length > 1}<div class="tabs"><Segment options={tabs} value={tab} wide={false} onchange={(v) => (tab = v)} /></div>{/if}

  <div class="foot">
    <button class="last press" onclick={() => openApp("photos", { page: "last" })} disabled={!last} aria-label={t("camera_last")}>
      {#if last}{#key last}<img src={last} alt="" in:fade={{}} />{/key}{:else}<Icon name="photo" size={25} />{/if}
      {#if saving}<i class="busy" transition:fade={{}}></i>{/if}
    </button>
    <button class="shutter" class:stop={left > 0} onclick={shoot} disabled={!on || saving > 2} aria-label={t(left ? "cancel" : "camera_take")}><i></i></button>
    {#if C.front}<button class="rnd flip press" onclick={flip} disabled={!on} aria-label={t("camera_front")}><span style:transform="rotate({front ? 180 : 0}deg)"><Icon name="again" size={27} /></span></button>{:else}<span class="flip"></span>{/if}
  </div>
</div>

<style>
  .camera {
    position: absolute;
    inset: 0;
    overflow: hidden;
    color: #fff;
    background: #07080c;
  }
  .stage {
    position: absolute;
    left: 0;
    top: 112px;
    width: 450px;
    height: 600px;
    overflow: hidden;
    background: #0d0f15;
    cursor: grab;
    touch-action: none;
  }
  .stage:active {
    cursor: grabbing;
  }
  .stage > canvas {
    display: block;
    width: 100%;
    height: 100%;
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .stage > canvas.on {
    opacity: 1;
  }
  .lines {
    position: absolute;
    inset: 0;
    opacity: 0;
    pointer-events: none;
    transition: opacity var(--dur) var(--ease);
  }
  .lines.on {
    opacity: 1;
  }
  .lines i {
    position: absolute;
    background: rgba(255, 255, 255, 0.5);
  }
  .v {
    top: 0;
    bottom: 0;
    width: 1px;
  }
  .h {
    left: 0;
    right: 0;
    top: 50%;
    height: 1px;
    transition: transform var(--dur) var(--ease);
  }
  .mask {
    position: absolute;
    left: 0;
    right: 0;
    top: 0;
    height: 300px;
    background: #07080c;
    transition: transform var(--dur) var(--ease);
    pointer-events: none;
  }
  .mask.low {
    top: 300px;
  }
  .blink {
    position: absolute;
    inset: 0;
    background: #000;
    opacity: 0;
    pointer-events: none;
    animation: blink var(--dur) var(--ease);
  }
  @keyframes blink {
    from {
      opacity: 1;
    }
  }
  .count {
    position: absolute;
    inset: 0;
    display: grid;
    place-items: center;
    font: 600 168px/1 var(--head);
    color: rgba(255, 255, 255, 0.94);
    text-shadow: 0 4px 40px rgba(0, 0, 0, 0.5);
    pointer-events: none;
    animation: count var(--dur) var(--ease);
  }
  @keyframes count {
    from {
      opacity: 0;
      transform: scale(0.94);
    }
  }
  .off {
    position: absolute;
    inset: 0;
    background: #0d0f15;
  }
  .zoom {
    position: absolute;
    left: 50%;
    bottom: 14px;
    display: flex;
    padding: 4px;
    border-radius: 25px;
    transform: translateX(-50%);
    transition: opacity var(--dur) var(--ease);
  }
  .zoom.gone {
    opacity: 0;
    pointer-events: none;
  }
  .zoom i {
    position: absolute;
    left: 4px;
    top: 4px;
    width: 42px;
    height: 42px;
    border-radius: 50%;
    background: rgba(255, 255, 255, 0.17);
    transition: transform var(--dur) var(--ease);
  }
  .zoom button {
    position: relative;
    width: 42px;
    height: 42px;
    text-align: center;
    font: 600 14px var(--head);
    color: rgba(255, 255, 255, 0.86);
    transition: color var(--dur) var(--ease);
  }
  .zoom .on {
    color: #5ccbff;
  }
  .top {
    position: absolute;
    left: 16px;
    right: 16px;
    top: 60px;
    display: flex;
    justify-content: space-between;
  }
  .top button {
    height: 44px;
    color: rgba(255, 255, 255, 0.9);
    transition: color var(--dur) var(--ease), background-color var(--dur) var(--ease), transform var(--dur-fast) var(--ease);
  }
  .top .rnd {
    width: 44px;
  }
  .top .on {
    color: #5ccbff;
    background: rgba(10, 175, 251, 0.16);
  }
  .chip {
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 8px;
    min-width: 44px;
    padding: 0 12px;
    border-radius: 22px;
    font: 500 15px var(--head);
  }
  u {
    width: 22px;
    height: 22px;
    border-radius: 4px;
    border: 2px solid;
    transition: transform var(--dur) var(--ease);
  }
  .tray {
    position: absolute;
    left: 0;
    right: 0;
    top: 715px;
    height: 86px;
  }
  .part {
    position: absolute;
    inset: 0;
    display: flex;
    align-items: center;
    padding: 0 16px;
    opacity: 0;
    visibility: hidden;
    transition: opacity var(--dur) var(--ease), visibility var(--dur);
  }
  .part.on {
    opacity: 1;
    visibility: visible;
  }
  .looks,
  .poses {
    gap: 10px;
    overflow: auto hidden;
  }
  .looks button {
    flex: none;
    width: 58px;
    text-align: center;
    font-size: 12.5px;
    color: rgba(255, 255, 255, 0.72);
  }
  .looks canvas {
    display: block;
    width: 58px;
    height: 58px;
    margin-bottom: 4px;
    border-radius: 11px;
    background: #171a22;
    box-shadow: 0 0 0 0 rgba(10, 175, 251, 0);
    transition: box-shadow var(--dur) var(--ease);
  }
  .looks span {
    display: block;
  }
  .looks .on {
    color: #fff;
  }
  .looks .on canvas {
    box-shadow: 0 0 0 2.5px #0aaffb;
  }
  .light {
    gap: 13px;
    padding: 0 30px;
    color: rgba(255, 255, 255, 0.8);
  }
  .light :global(input) {
    flex: 1;
  }
  .light b {
    width: 34px;
    text-align: right;
    font: 600 16px var(--head);
  }
  .poses button {
    flex: none;
    height: 46px;
    padding: 0 18px;
    border-radius: 15px;
    font-weight: 500;
    font-size: 15px;
    background: #1b1f29;
  }
  .poses .on {
    background: #0a8fe0;
  }
  .tabs {
    position: absolute;
    left: 0;
    right: 0;
    top: 799px;
    display: grid;
    justify-items: center;
    --card: #2b303d;
    --card2: #141720;
  }
  .foot {
    position: absolute;
    left: 34px;
    right: 34px;
    bottom: 26px;
    display: flex;
    align-items: center;
    justify-content: space-between;
  }
  .last,
  .flip {
    width: 54px;
    height: 54px;
  }
  .last {
    position: relative;
    display: grid;
    place-items: center;
    border-radius: 14px;
    overflow: hidden;
    color: rgba(255, 255, 255, 0.6);
    background: #1b1f29;
  }
  .last img {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    object-fit: cover;
  }
  .busy {
    position: absolute;
    inset: 14px;
    border-radius: 50%;
    border: 3px solid rgba(255, 255, 255, 0.35);
    border-top-color: #fff;
    animation: turn 900ms linear infinite;
  }
  @keyframes turn {
    to {
      transform: rotate(360deg);
    }
  }
  .flip {
    background: #1b1f29;
  }
  span.flip {
    background: none;
  }
  .flip span {
    display: grid;
    transition: transform var(--dur) var(--ease);
  }
  .shutter {
    display: grid;
    place-items: center;
    width: 72px;
    height: 72px;
    border-radius: 50%;
    box-shadow: inset 0 0 0 4px #fff;
  }
  .shutter i {
    width: 57px;
    height: 57px;
    border-radius: 50%;
    background: #fff;
    transition: transform var(--dur-fast) var(--ease), border-radius var(--dur) var(--ease);
  }
  .shutter:active:not(:disabled) i {
    transform: scale(0.92);
  }
  .shutter.stop i {
    border-radius: 14px;
    transform: scale(0.5);
  }
</style>
