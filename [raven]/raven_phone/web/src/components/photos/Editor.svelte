<script>
  import { onMount } from "svelte";
  import Icon from "../Icon.svelte";
  import Segment from "../Segment.svelte";
  import Slider from "../Slider.svelte";
  import { awake } from "../../lib/awake.js";
  import { drag } from "../../lib/drag.js";
  import { glass, loadPicture, samples } from "../../lib/glass.js";
  import { blend, isPlain, middle, mirrored, PLAIN, pull, sample, SHAPES, turned, whole } from "../../lib/look.js";
  import { fade, pop } from "../../lib/motion.js";
  import { savePicture } from "../../lib/picture.js";
  import { centred } from "../../lib/sideways.js";
  import { complain, phone, pictureUrl, say, t } from "../../lib/phone.svelte.js";

  let { picture, onclose, ondone } = $props();
  const LOOKS = [{ name: "none", ...PLAIN }, ...phone.cfg.camera.looks];
  const FULL = { x: 0, y: 0, w: 1, h: 1 };
  const TUNES = [["light", 50, 150], ["contrast", 50, 150], ["colour", 0, 200], ["warm", -100, 100], ["fade", 0, 100]];
  // Where the picture is shown, in pixels of the phone
  const ROOM = { w: 410, h: 540 };
  const GRIPS = ["nw", "ne", "se", "sw", "n", "e", "s", "w"];

  let canvas = $state();
  let tiny = $state([]);
  let view = $state.raw(null);
  let failed = $state(false);
  let node = $state();
  let tab = $state("crop");
  let quarter = $state(0);
  let mirror = $state(false);
  let angle = $state(0);
  let frame = $state(FULL);
  let shape = $state(null);
  let look = $state(0);
  let tune = $state({ light: 100, contrast: 100, colour: 100, warm: 0, fade: 0 });
  let busy = $state(false);

  const size = $derived.by(() => {
    if (!view) return { w: 3, h: 4 };
    const { width, height } = view.size();
    return quarter % 2 ? { w: height, h: width } : { w: width, h: height };
  });
  const k = $derived(Math.min(ROOM.w / size.w, ROOM.h / size.h));
  const box = $derived({ w: size.w * k, h: size.h * k });
  const how = $derived(blend(LOOKS[look], { light: tune.light / 100, contrast: tune.contrast / 100, colour: tune.colour / 100, warm: tune.warm / 100, fade: tune.fade / 100 }));
  const changed = $derived(quarter > 0 || mirror || angle !== 0 || !isPlain(how) || frame.w < 0.999 || frame.h < 0.999);
  // The frame counts in parts of the picture, a shape in pixels
  const ratioOf = (name, s = size) => (name ? (SHAPES[name] * s.h) / s.w : null);

  onMount(() => {
    (async () => {
      const image = await loadPicture(pictureUrl(picture.name));
      if (!node) return;
      const made = image && glass(canvas, image);
      if (!made) return (failed = true);
      view = made;
      const small = samples(image, LOOKS, 112);
      small.forEach((one, i) => tiny[i]?.getContext("2d").drawImage(one, 0, 0));
    })();
    return () => view?.end();
  });

  function paint(part, width, height) {
    const at = mirrored(part.frame, part.angle, mirror);
    view.draw({ width, height, part: part.cut(size.w, size.h, at.frame, at.angle), look: how, quarter, mirror });
  }
  $effect(() => {
    if (!view) return;
    // The other pages show what will be saved, this one the whole picture around the frame
    if (tab === "crop") paint({ frame, angle, cut: whole }, Math.round(box.w * 1.5), Math.round(box.h * 1.5));
    else {
      const s = shown;
      paint({ frame, angle, cut: sample }, Math.round(s.w * 1.5), Math.round(s.h * 1.5));
    }
  });
  const shown = $derived.by(() => {
    if (tab === "crop") return box;
    const w = frame.w * size.w;
    const h = frame.h * size.h;
    const scale = Math.min(ROOM.w / w, ROOM.h / h);
    return { w: w * scale, h: h * scale };
  });

  function cutTo(name) {
    shape = name;
    if (!name) return;
    const { x, y, w, h } = middle(size.w, size.h, SHAPES[name]);
    frame = { x: x / size.w, y: y / size.h, w: w / size.w, h: h / size.h };
  }
  function turn() {
    quarter = (quarter + (mirror ? 3 : 1)) % 4;
    frame = turned(frame);
    if (shape && shape !== "square") shape = null;
  }
  function flip() {
    mirror = !mirror;
    frame = { ...frame, x: 1 - frame.x - frame.w };
    angle = -angle;
  }
  function reset() {
    [quarter, mirror, angle, frame, shape, look] = [0, false, 0, FULL, null, 0];
    tune = { light: 100, contrast: 100, colour: 100, warm: 0, fade: 0 };
  }
  let before = FULL;
  const grab = (grip) => ({
    start: () => ((before = frame), true),
    move: (by) => (frame = pull(before, grip, by.x / box.w, by.y / box.h, ratioOf(shape))),
  });

  async function save() {
    if (busy || !changed) return;
    busy = true;
    const part = sample(size.w, size.h, frame, angle);
    const most = Math.min(1, phone.cfg.pictures.side / Math.max(part.w, part.h));
    paint({ frame, angle, cut: sample }, Math.max(1, Math.round(part.w * most)), Math.max(1, Math.round(part.h * most)));
    const copy = document.createElement("canvas");
    Object.assign(copy, { width: canvas.width, height: canvas.height });
    copy.getContext("2d").drawImage(canvas, 0, 0);
    const row = await savePicture(copy, undefined, true);
    busy = false;
    if (row.why) {
      if (view) paint({ frame, angle, cut: tab === "crop" ? whole : sample }, Math.round(shown.w * 1.5), Math.round(shown.h * 1.5));
      return complain(row.why, "");
    }
    say(t("photo_saved_new"));
    ondone(row);
  }
  const key = (e) => {
    if (e.key !== "Escape" || !awake(node)) return;
    e.stopPropagation();
    if (!busy) onclose();
  };
  const dark = $derived(`inset(${frame.y * 100}% ${(1 - frame.x - frame.w) * 100}% ${(1 - frame.y - frame.h) * 100}% ${frame.x * 100}%)`);
</script>

<svelte:window onkeydowncapture={key} />

<div class="edit screen dark" bind:this={node} transition:pop={{}}>
  <header>
    <button class="press" onclick={onclose} disabled={busy}>{t("cancel")}</button>
    <button class="press" class:hide={!changed} onclick={reset} disabled={busy || !changed}>{t("photo_reset")}</button>
    <button class="press save" onclick={save} disabled={busy || !changed}>{t("photo_save_new")}</button>
  </header>

  <div class="room">
    <div class="paper" style:width="{shown.w}px" style:height="{shown.h}px">
      <canvas bind:this={canvas} class:ready={view}></canvas>
      {#if tab === "crop" && view}
        <div class="crops" transition:fade={{}}>
          <i class="shade" style:clip-path="polygon(evenodd, 0 0, 100% 0, 100% 100%, 0 100%, 0 0, {frame.x * 100}% {frame.y * 100}%, {(frame.x + frame.w) * 100}% {frame.y * 100}%, {(frame.x + frame.w) * 100}% {(frame.y + frame.h) * 100}%, {frame.x * 100}% {(frame.y + frame.h) * 100}%, {frame.x * 100}% {frame.y * 100}%)"></i>
          <i class="thirds" style:clip-path={dark} style:--x="{frame.x * box.w}px" style:--y="{frame.y * box.h}px" style:--w="{frame.w * box.w}px" style:--h="{frame.h * box.h}px"></i>
          <div class="frame" style:left="{frame.x * box.w}px" style:top="{frame.y * box.h}px" style:width="{frame.w * box.w}px" style:height="{frame.h * box.h}px">
            <div class="whole" use:drag={grab("")}></div>
            {#each GRIPS as grip (grip)}<b class="g {grip}" class:corner={grip.length === 2} use:drag={grab(grip)}></b>{/each}
          </div>
        </div>
      {/if}
    </div>
    {#if failed}<p class="failed">{t("photo_edit_failed")}</p>{/if}
    {#if busy}<div class="busy" transition:fade={{}} role="status"><i></i>{t("photo_sending")}</div>{/if}
  </div>

  <div class="tray">
    <div class="part crop" class:on={tab === "crop"} inert={tab !== "crop"}>
      <div class="shapes">
        {#each [null, "screen", "upright", "square", "wide"] as name (name)}<button class="press" class:on={shape === name} onclick={() => cutTo(name)}>{t(name ? `shape_${name}` : "shape_free")}</button>{/each}
      </div>
      <div class="level">
        <button class="rnd press" onclick={turn} aria-label={t("photo_turn")}><Icon name="turn" size={24} /></button>
        <Slider value={angle} min={-20} max={20} step={0.5} label={t("photo_level")} onchange={(v) => (angle = Math.abs(v) < 0.75 ? 0 : v)} />
        <em>{angle > 0 ? "+" : ""}{angle}°</em>
        <button class="rnd press" class:on={mirror} onclick={flip} aria-label={t("photo_mirror")} aria-pressed={mirror}><Icon name="mirror" size={24} /></button>
      </div>
    </div>
    <div class="part tunes" class:on={tab === "light"} inert={tab !== "light"}>
      {#each TUNES as [name, min, max] (name)}<label><span>{t(`tune_${name}`)}</span><Slider value={tune[name]} {min} {max} label={t(`tune_${name}`)} onchange={(v) => (tune[name] = v)} /><em>{tune[name] - (min === 50 || max === 200 ? 100 : 0)}</em></label>{/each}
    </div>
    <div class="part looks" class:on={tab === "looks"} inert={tab !== "looks"} use:centred={look}>
      {#each LOOKS as one, i (one.name)}<button class="press" class:on={look === i} onclick={() => (look = i)} aria-pressed={look === i}><canvas width="112" height="112" bind:this={tiny[i]}></canvas><span class="cut">{t(`look_${one.name}`)}</span></button>{/each}
    </div>
  </div>
  <div class="tabs"><Segment options={["crop", "light", "looks"].map((value) => ({ value, label: t(`photo_tab_${value}`) }))} value={tab} wide={false} onchange={(v) => (tab = v)} /></div>
</div>

<style>
  .edit {
    position: absolute;
    inset: 0;
    z-index: 9;
    overflow: hidden;
    color: #fff;
    background: #07080c;
  }
  header {
    position: absolute;
    left: 16px;
    right: 16px;
    top: 60px;
    display: flex;
    justify-content: space-between;
    align-items: center;
  }
  header button {
    height: 44px;
    padding: 0 18px;
    border-radius: 22px;
    font: 500 16px var(--head);
    transition: opacity var(--dur) var(--ease);
  }
  header .hide {
    opacity: 0;
  }
  .save {
    font-weight: 600;
    background: #0a8fe0;
  }
  .room {
    position: absolute;
    left: 0;
    right: 0;
    top: 122px;
    height: 560px;
    display: grid;
    place-items: center;
  }
  .paper {
    position: relative;
  }
  .paper > canvas {
    display: block;
    width: 100%;
    height: 100%;
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .paper > .ready {
    opacity: 1;
  }
  .crops {
    position: absolute;
    inset: 0;
    overflow: visible;
    white-space: normal;
  }
  .shade {
    position: absolute;
    inset: 0;
    background: rgba(5, 6, 10, 0.66);
    pointer-events: none;
  }
  .thirds {
    position: absolute;
    inset: 0;
    pointer-events: none;
    background: linear-gradient(rgba(255, 255, 255, 0.4), rgba(255, 255, 255, 0.4)) calc(var(--x) + var(--w) / 3) 0 / 1px 100% no-repeat, linear-gradient(rgba(255, 255, 255, 0.4), rgba(255, 255, 255, 0.4)) calc(var(--x) + var(--w) * 2 / 3) 0 / 1px 100% no-repeat, linear-gradient(rgba(255, 255, 255, 0.4), rgba(255, 255, 255, 0.4)) 0 calc(var(--y) + var(--h) / 3) / 100% 1px no-repeat, linear-gradient(rgba(255, 255, 255, 0.4), rgba(255, 255, 255, 0.4)) 0 calc(var(--y) + var(--h) * 2 / 3) / 100% 1px no-repeat;
  }
  .frame {
    position: absolute;
    box-shadow: 0 0 0 1.5px rgba(255, 255, 255, 0.9);
  }
  .whole {
    position: absolute;
    inset: 0;
    cursor: move;
  }
  .g {
    position: absolute;
    width: 40px;
    height: 40px;
  }
  .corner::after {
    content: "";
    position: absolute;
    inset: 16px;
    width: 22px;
    height: 22px;
    border: solid #fff;
    border-width: 4px 0 0 4px;
    border-radius: 3px 0 0 0;
  }
  .nw { left: -20px; top: -20px; cursor: nwse-resize; }
  .ne { right: -20px; top: -20px; cursor: nesw-resize; transform: rotate(90deg); }
  .se { right: -20px; bottom: -20px; cursor: nwse-resize; transform: rotate(180deg); }
  .sw { left: -20px; bottom: -20px; cursor: nesw-resize; transform: rotate(270deg); }
  .n, .s { left: 20px; right: 20px; width: auto; height: 24px; cursor: ns-resize; }
  .n { top: -12px; }
  .s { bottom: -12px; }
  .e, .w { top: 20px; bottom: 20px; width: 24px; height: auto; cursor: ew-resize; }
  .e { right: -12px; }
  .w { left: -12px; }
  .failed {
    position: absolute;
    padding: 0 40px;
    text-align: center;
    color: rgba(255, 255, 255, 0.8);
  }
  .busy {
    position: absolute;
    inset: 0;
    display: grid;
    place-content: center;
    justify-items: center;
    gap: 14px;
    font-weight: 500;
    background: rgba(7, 8, 12, 0.72);
  }
  .busy i {
    width: 40px;
    height: 40px;
    border-radius: 50%;
    border: 3.5px solid rgba(255, 255, 255, 0.2);
    border-top-color: #0aaffb;
    animation: turn 900ms linear infinite;
  }
  @keyframes turn {
    to {
      transform: rotate(360deg);
    }
  }
  .tray {
    position: absolute;
    left: 0;
    right: 0;
    top: 692px;
    height: 180px;
  }
  .part {
    position: absolute;
    inset: 0;
    opacity: 0;
    visibility: hidden;
    transition: opacity var(--dur) var(--ease), visibility var(--dur);
  }
  .part.on {
    opacity: 1;
    visibility: visible;
  }
  .crop {
    display: grid;
    align-content: center;
    gap: 18px;
    padding: 0 16px;
  }
  .shapes {
    display: flex;
    justify-content: space-between;
    gap: 6px;
  }
  .shapes button {
    flex: 1 1 auto;
    height: 42px;
    padding: 0 8px;
    border-radius: 13px;
    text-align: center;
    font-weight: 500;
    font-size: 14.5px;
    white-space: nowrap;
    background: #1b1f29;
  }
  .shapes .on {
    background: #0a8fe0;
  }
  .level {
    display: flex;
    align-items: center;
    gap: 12px;
  }
  .level .rnd {
    width: 48px;
    height: 48px;
    background: #1b1f29;
  }
  .level .on {
    color: #5ccbff;
  }
  em {
    flex: none;
    width: 44px;
    text-align: right;
    font: 500 14.5px var(--head);
    font-style: normal;
  }
  .tunes {
    display: grid;
    align-content: center;
    padding: 0 20px;
  }
  .tunes label {
    display: grid;
    grid-template-columns: 78px 1fr 44px;
    align-items: center;
    gap: 10px;
    height: 34px;
    font-size: 14.5px;
  }
  .looks {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 0 16px;
    overflow: auto hidden;
  }
  .looks button {
    flex: none;
    width: 78px;
    text-align: center;
    font-size: 13.5px;
    color: rgba(255, 255, 255, 0.74);
  }
  .looks canvas {
    display: block;
    width: 78px;
    height: 78px;
    margin-bottom: 6px;
    border-radius: 13px;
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
  .tabs {
    position: absolute;
    left: 0;
    right: 0;
    bottom: 36px;
    display: grid;
    justify-items: center;
    --card: #2b303d;
    --card2: #141720;
  }
</style>
