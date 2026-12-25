<script>
  import { onMount, tick, untrack } from "svelte";
  import Icon from "../Icon.svelte";
  import Hint from "./Hint.svelte";
  import { glass } from "../../lib/glass.js";
  import { middle, PLAIN, ratio, zoomText } from "../../lib/look.js";
  import { keyText, pressed } from "../../lib/lens.svelte.js";
  import { fade, rise } from "../../lib/motion.js";
  import { send } from "../../lib/nui.js";
  import { added, photos } from "../../lib/photos.svelte.js";
  import { savePicture } from "../../lib/picture.js";
  import { complain, phone, pictureUrl, t } from "../../lib/phone.svelte.js";

  const C = phone.cfg.camera;
  const P = phone.cfg.pictures;
  const K = C.keys;
  const LOOKS = [{ name: "none", ...PLAIN }, ...C.looks];
  const SHAPES = C.shapes.filter((name) => ratio(name, 1));
  // Room for the keys beside the frame, and for what is above and below it
  const SIDE = 276;
  const ENDS = 142;

  let wide = $state(window.innerWidth);
  let tall = $state(window.innerHeight);
  // Everything is drawn for a screen of 1080. A small one gets less room around the frame before the words get small
  const u = $derived(Math.min(Math.max(tall / 1080, 0.82), tall / 860, wide / 1560));
  const W = $derived(wide / u);
  const H = $derived(tall / u);

  let canvas = $state();
  let view = null;
  let front = $state(false);
  let zoom = $state(1);
  let shape = $state(Math.max(0, SHAPES.indexOf(C.shape)));
  let blur = $state(false);
  let flash = $state(false);
  let timer = $state(0);
  let grid = $state(C.grid === true);
  let look = $state(0);
  let pose = $state(0);
  let left = $state(0);
  let dark = $state(true);
  let busy = false;
  let saving = $state(0);
  let fresh = $state(null);
  let gone = false;

  const name = $derived(SHAPES[shape] || "full");
  const full = $derived(name === "full");
  const cut = $derived.by(() => {
    if (full) return { w: W, h: H };
    const { w, h } = middle(W - SIDE * 2, H - ENDS * 2, ratio(name, W / H));
    return { w, h };
  });
  const x = $derived((W - cut.w) / 2);
  const y = $derived((H - cut.h) / 2);
  const last = $derived(fresh || (photos.list?.[0] ? pictureUrl(photos.list[0].name, true) : null));

  onMount(() => {
    view = glass(canvas);
    if (!view) complain("camera_blind");
    requestAnimationFrame(() => requestAnimationFrame(() => (dark = false)));
    return () => {
      gone = true;
      clearTimeout(count);
      view?.end();
    };
  });

  const paint = () => {
    const { width, height } = view.size();
    view.draw({ width, height, part: { x: width / 2, y: height / 2, w: width, h: height }, look: LOOKS[look] });
  };
  // Without a look the game itself is seen
  $effect(() => {
    if (!look || !view) return;
    let run;
    let before = 0;
    const frame = (now) => {
      run = requestAnimationFrame(frame);
      if (busy || now - before < 1000 / C.fps - 2) return;
      before = now;
      untrack(paint);
    };
    run = requestAnimationFrame(frame);
    return () => cancelAnimationFrame(run);
  });

  let count;
  function shoot() {
    if (!view || busy || saving > 2) return;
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

  const frames = async (n) => {
    while (n--) await new Promise((done) => requestAnimationFrame(done));
  };
  function small(of) {
    const out = document.createElement("canvas");
    const s = Math.min(of.width, of.height);
    Object.assign(out, { width: 128, height: 128 });
    out.getContext("2d").drawImage(of, (of.width - s) / 2, (of.height - s) / 2, s, s, 0, 0, 128, 128);
    return out.toDataURL("image/webp", 0.8);
  }

  // The screen is dark for a moment, like a shutter. Meanwhile the game shows only what is in the frame, as large as it can
  async function take() {
    busy = dark = true;
    await tick();
    await frames(1);
    const got = await send("cameraTake", { fill: Math.min(W / cut.w, H / cut.h), flash });
    let picture = null;
    if (got.on && !gone) {
      paint();
      await frames(2);
      const all = view.size();
      const part = middle(all.width, all.height, cut.w / cut.h);
      const k = Math.min(1, P.side / Math.max(part.w, part.h));
      const size = { width: Math.round(part.w * k), height: Math.round(part.h * k) };
      view.draw({ ...size, part: { x: all.width / 2, y: all.height / 2, w: part.w, h: part.h }, look: LOOKS[look] });
      picture = document.createElement("canvas");
      Object.assign(picture, size);
      picture.getContext("2d").drawImage(canvas, 0, 0);
    }
    await send("cameraTake", {});
    if (!gone) await frames(2);
    busy = dark = false;
    if (picture) save(picture);
  }

  async function save(picture) {
    const before = fresh;
    const mine = small(picture);
    fresh = mine;
    saving += 1;
    const row = await savePicture(picture, undefined, true);
    saving -= 1;
    if (row.why) {
      if (fresh === mine) fresh = before;
      return complain(row.why, "");
    }
    added(row);
  }

  async function flip() {
    clearTimeout(count);
    left = pose = 0;
    zoom = 1;
    const got = await send("cameraFront", { on: !front });
    front = got.on === true;
  }
  async function soft() {
    blur = !blur;
    const got = await send("cameraBlur", { on: blur });
    blur = got.on === true;
  }
  function stand() {
    if (!front || !C.poses.length) return;
    pose = (pose + 1) % (C.poses.length + 1);
    send("cameraPose", { pose });
  }
  const leave = () => window.dispatchEvent(new CustomEvent("phone:camera", { detail: { on: false, left: true } }));

  const HOLD = { left: ["roll", -1], right: ["roll", 1], higher: ["height", 1], lower: ["height", -1] };
  const DO = {
    take: shoot,
    shape: () => (shape = (shape + 1) % SHAPES.length),
    blur: C.blur && soft,
    flash: C.flash && (() => (flash = !flash)),
    timer: C.timers.length > 1 && (() => (timer = (timer + 1) % C.timers.length)),
    look: C.looks.length > 0 && (() => (look = (look + 1) % LOOKS.length)),
    grid: () => (grid = !grid),
    front: C.front && flip,
    pose: stand,
    leave,
  };
  let holds = $state({});
  function down(e) {
    // The phone below hears nothing of this
    e.stopImmediatePropagation();
    if (e.key === "Escape" || pressed(e, K.leave)) {
      e.preventDefault();
      return leave();
    }
    const held = Object.keys(HOLD).find((what) => pressed(e, K[what]));
    const what = held || Object.keys(DO).find((what) => DO[what] && pressed(e, K[what]));
    if (!what) return;
    e.preventDefault();
    if (e.repeat || busy) return;
    if (!held) return DO[what]();
    holds[what] = true;
    move(HOLD[what][0]);
  }
  function up(e) {
    const what = Object.keys(HOLD).find((what) => holds[what] && pressed(e, K[what]));
    if (!what) return;
    holds[what] = false;
    move(HOLD[what][0]);
  }
  const move = (part) => send("cameraHold", { what: part, way: Object.keys(HOLD).reduce((sum, what) => sum + (holds[what] && HOLD[what][0] === part ? HOLD[what][1] : 0), 0) });
  function still() {
    if (!Object.values(holds).includes(true)) return;
    holds = {};
    move("roll");
    move("height");
  }
  function told({ detail }) {
    if (detail.zoom) zoom = detail.zoom;
    else if (detail.take) shoot();
  }

  const yes = (on) => t(on ? "on" : "off");
  const keys = (...names) => names.filter((what) => K[what]).map((what) => ({ text: keyText(K[what]), on: holds[what] === true }));
  const toLeft = $derived([
    { id: "zoom", keys: [{ text: t("camera_wheel") }], label: t("camera_zoom"), value: `${zoomText(zoom)}×`, on: zoom !== 1 },
    { id: "height", keys: keys("higher", "lower"), label: t("camera_height"), value: t("camera_hold") },
    { id: "roll", keys: keys("left", "right"), label: t("camera_roll"), value: t("camera_hold") },
    ...(C.front ? [{ id: "front", keys: keys("front"), label: t("camera_front"), value: t(front ? "camera_selfie" : "camera_back"), on: front }] : []),
    ...(C.front && C.poses.length ? [{ id: "pose", keys: keys("pose"), label: t("camera_pose"), value: t(pose ? `pose_${C.poses[pose - 1]}` : "look_none"), on: pose > 0, away: !front }] : []),
  ].filter((one) => one.keys.length));
  const toRight = $derived([
    ...(C.blur ? [{ id: "blur", keys: keys("blur"), label: t("camera_blur"), value: yes(blur), on: blur }] : []),
    ...(C.flash ? [{ id: "flash", keys: keys("flash"), label: t("camera_flash"), value: yes(flash), on: flash }] : []),
    ...(C.timers.length > 1 ? [{ id: "timer", keys: keys("timer"), label: t("camera_timer"), value: C.timers[timer] ? t("camera_seconds", C.timers[timer]) : t("off"), on: C.timers[timer] > 0 }] : []),
    ...(C.looks.length ? [{ id: "look", keys: keys("look"), label: t("camera_look"), value: t(`look_${LOOKS[look].name}`), on: look > 0 }] : []),
    { id: "grid", keys: keys("grid"), label: t("camera_grid"), value: yes(grid), on: grid },
  ].filter((one) => one.keys.length));
</script>

<svelte:window bind:innerWidth={wide} bind:innerHeight={tall} onkeydowncapture={down} onkeyup={up} onblur={still} onphone:camera={told} />

<div class="lens" transition:fade={{}} aria-hidden="true">
  <canvas class="look" class:on={look > 0 && !busy} bind:this={canvas} style:clip-path="inset({y * u}px {x * u}px)"></canvas>
  <div class="all" style:width="{W}px" style:height="{H}px" style:transform="scale({u})">
    <i class="shade" style:clip-path="polygon(evenodd, 0 0, 100% 0, 100% 100%, 0 100%, 0 0, {x}px {y}px, {x + cut.w}px {y}px, {x + cut.w}px {y + cut.h}px, {x}px {y + cut.h}px, {x}px {y}px)"></i>
    <div class="mid" class:full>
      {#each [[-1, -1], [1, -1], [1, 1], [-1, 1]] as [a, b], i (i)}<i class="corner" style:transform="translate({(a * cut.w) / 2}px, {(b * cut.h) / 2}px) rotate({i * 90}deg)"></i>{/each}
      <div class="lines" class:on={grid}>
        {#each [-1, 1] as a (a)}
          <i class="v" style:transform="translateX({(a * cut.w) / 6}px) scaleY({cut.h / 1000})"></i>
          <i class="h" style:transform="translateY({(a * cut.h) / 6}px) scaleX({cut.w / 1000})"></i>
        {/each}
      </div>
      <i class="dot"></i>
      {#if left}{#key left}<strong class="count">{left}</strong>{/key}{/if}
    </div>

    {#if SHAPES.length > 1}
      <div class="top glass">
        {#if K.shape}<kbd>{keyText(K.shape)}</kbd>{/if}
        <div class="shapes">
          <i class="pill" style:transform="translateX({shape * 72}px)"></i>
          {#each SHAPES as one (one)}<span class:on={one === name}>{one === "full" ? t("camera_full") : one}</span>{/each}
        </div>
      </div>
    {/if}
    {#if phone.toast}{#key phone.toast.id}<div class="toast glass" class:bad={phone.toast.bad} transition:rise={{}} role="status">{phone.toast.text}</div>{/key}{/if}

    <div class="side">{#each toLeft as one (one.id)}<Hint {...one} />{/each}</div>
    <div class="side right">{#each toRight as one (one.id)}<Hint {...one} right />{/each}</div>

    <div class="foot">
      <div class="last">
        <Icon name="photo" size={26} />
        {#if last}{#key last}<img src={last} alt="" in:fade={{}} />{/key}{/if}
        {#if saving}<i class="busy" transition:fade={{}}></i>{/if}
      </div>
      <div class="shutter" class:stop={left > 0}><i></i><span>{K.take ? keyText(K.take) : ""}</span></div>
      <div class="leave glass"><kbd>{keyText(K.leave || "ESCAPE")}</kbd>{t("camera_leave")}</div>
    </div>
  </div>
  <i class="dark" class:on={dark}></i>
</div>

<style>
  .lens,
  .look,
  .shade,
  .dark {
    position: absolute;
    inset: 0;
  }
  .lens {
    overflow: hidden;
    color: #f3f4f7;
    font: 400 16px/1.35 var(--body);
    pointer-events: none;
  }
  .look {
    width: 100%;
    height: 100%;
    opacity: 0;
    transition: opacity var(--dur) var(--ease), clip-path var(--dur) var(--ease);
  }
  .look.on {
    opacity: 1;
  }
  .all {
    position: absolute;
    left: 0;
    top: 0;
    transform-origin: 0 0;
  }
  .shade {
    background: rgba(6, 8, 13, 0.46);
    transition: clip-path var(--dur) var(--ease);
  }
  .mid {
    position: absolute;
    left: 50%;
    top: 50%;
  }
  .corner {
    position: absolute;
    transition: transform var(--dur) var(--ease);
  }
  .corner::before {
    content: "";
    position: absolute;
    left: -2px;
    top: -2px;
    width: 34px;
    height: 34px;
    border: solid #fff;
    border-width: 3px 0 0 3px;
    border-radius: 7px 0 0 0;
    filter: drop-shadow(0 1px 3px rgba(0, 0, 0, 0.55));
    transition: transform var(--dur) var(--ease);
  }
  .full .corner::before {
    transform: translate(30px, 30px);
  }
  .lines {
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .lines.on {
    opacity: 1;
  }
  .lines i {
    position: absolute;
    background: rgba(255, 255, 255, 0.52);
    box-shadow: 0 0 2px rgba(0, 0, 0, 0.45);
    transition: transform var(--dur) var(--ease);
  }
  .v {
    top: -500px;
    width: 1px;
    height: 1000px;
  }
  .h {
    left: -500px;
    width: 1000px;
    height: 1px;
  }
  .dot {
    position: absolute;
    left: -20px;
    top: -20px;
    width: 40px;
    height: 40px;
    border-radius: 50%;
    background: radial-gradient(circle, #fff 2.4px, rgba(10, 13, 20, 0.4) 3.2px, transparent 4.4px);
    box-shadow: inset 0 0 0 2px rgba(255, 255, 255, 0.9), 0 0 0 1px rgba(10, 13, 20, 0.35), 0 0 6px rgba(0, 0, 0, 0.3);
  }
  .count {
    position: absolute;
    left: -200px;
    top: -130px;
    width: 400px;
    text-align: center;
    font: 600 230px/260px var(--head);
    text-shadow: 0 6px 60px rgba(0, 0, 0, 0.65), 0 0 6px rgba(0, 0, 0, 0.4);
    animation: count var(--dur) var(--ease);
  }
  @keyframes count {
    from {
      opacity: 0;
      transform: scale(0.94);
    }
  }
  .glass {
    background: linear-gradient(180deg, rgba(28, 34, 47, 0.86), rgba(13, 16, 24, 0.86));
    box-shadow: inset 0 0 0 1px rgba(255, 255, 255, 0.13), inset 0 1px 0 rgba(255, 255, 255, 0.12);
  }
  kbd {
    display: grid;
    place-items: center;
    min-width: 38px;
    height: 38px;
    padding: 0 11px;
    border-radius: 9px;
    font: 600 17px var(--head);
    color: #fff;
    background: rgba(255, 255, 255, 0.14);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.22), 0 2px 0 rgba(0, 0, 0, 0.38);
  }
  .top {
    position: absolute;
    left: 50%;
    top: 44px;
    display: flex;
    align-items: center;
    gap: 10px;
    padding: 8px;
    border-radius: 14px;
    transform: translateX(-50%);
  }
  .shapes {
    position: relative;
    display: flex;
  }
  .shapes span {
    position: relative;
    width: 72px;
    text-align: center;
    font: 600 17px/38px var(--head);
    color: rgba(255, 255, 255, 0.74);
    white-space: nowrap;
    transition: color var(--dur) var(--ease);
  }
  .shapes .on {
    color: #fff;
  }
  .pill {
    position: absolute;
    left: 0;
    top: 0;
    width: 72px;
    height: 38px;
    border-radius: 9px;
    background: #0a8fe0;
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.28);
    transition: transform var(--dur) var(--ease);
  }
  .toast {
    position: absolute;
    left: 0;
    right: 0;
    top: 116px;
    width: max-content;
    max-width: 620px;
    margin: 0 auto;
    padding: 11px 20px;
    border-radius: 12px;
    font-weight: 500;
    font-size: 17px;
  }
  .toast.bad {
    box-shadow: inset 0 0 0 1.5px rgba(255, 93, 93, 0.7);
  }
  .side {
    position: absolute;
    left: 34px;
    top: 50%;
    display: grid;
    gap: 12px;
    transform: translateY(-50%);
  }
  .side.right {
    left: auto;
    right: 34px;
  }
  .foot {
    position: absolute;
    left: 50%;
    bottom: 24px;
    width: 0;
    height: 96px;
  }
  .last {
    position: absolute;
    right: 84px;
    top: 16px;
    display: grid;
    place-items: center;
    width: 64px;
    height: 64px;
    border-radius: 13px;
    overflow: hidden;
    color: rgba(255, 255, 255, 0.72);
    background: rgba(16, 20, 29, 0.82);
    box-shadow: 0 0 0 2px rgba(255, 255, 255, 0.85);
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
    inset: 17px;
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
  .shutter {
    position: absolute;
    left: -48px;
    top: 0;
    display: grid;
    place-items: center;
    width: 96px;
    height: 96px;
    border-radius: 50%;
    background: rgba(10, 13, 20, 0.35);
    box-shadow: inset 0 0 0 4px #fff, 0 2px 14px rgba(0, 0, 0, 0.35);
  }
  .shutter i {
    position: absolute;
    inset: 9px;
    border-radius: 50%;
    background: #fff;
    transition: background-color var(--dur) var(--ease);
  }
  .shutter.stop i {
    background: #7fd2ff;
  }
  .shutter span {
    position: relative;
    font: 600 19px var(--head);
    color: #10141d;
  }
  .leave {
    position: absolute;
    left: 84px;
    top: 21px;
    display: flex;
    align-items: center;
    gap: 11px;
    padding: 8px 18px 8px 8px;
    border-radius: 14px;
    font-weight: 500;
    font-size: 17px;
    white-space: nowrap;
  }
  .dark {
    background: #000;
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .dark.on {
    opacity: 1;
    transition: none;
  }
</style>
