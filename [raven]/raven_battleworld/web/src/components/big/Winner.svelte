<script>
  import { onMount } from "svelte";
  import Badge from "../Badge.svelte";
  import { app } from "../../lib/store.svelte.js";
  import { canvasOf } from "../../lib/badge.js";
  import { TIMES, createClash, ease, mix, part } from "../../lib/clash.js";
  import { dissolve, reduced } from "../../lib/motion.js";
  import { fill } from "../../lib/text.js";

  let { match, tones, L } = $props();

  // The page before it is over keeps what it said
  const final = match.final;
  const draw = final.winner === 0;
  const first = draw ? 1 : final.winner;
  const sides = [match.sides[first - 1], match.sides[2 - first]];
  const shades = [tones[first], tones[3 - first]];
  const [high, low] = [Math.max(final.a, final.b), Math.min(final.a, final.b)];
  const title = draw ? L.nobody_won : sides[0].name;
  const letters = [...title];
  // The badge of the next screen: 150 from the left, 90 from the top
  const LAND = { x: 150 + 44 - 960, y: 92 - 540, size: 88 };
  // A shorter or longer time in the config plays the same scene faster or slower
  const speed = TIMES.end / (app.config.finale.winner * 1000);

  let still = $state(reduced());
  let box;
  let canvas = $state();
  let spans = $state([]);
  const parts = {};

  const show = (node, opacity, transform) => {
    if (!node) return;
    node.style.opacity = opacity;
    if (transform !== undefined) node.style.transform = transform;
  };

  function seek(t) {
    const { hit } = TIMES;
    const after = part(t, hit, hit + 500);
    show(parts.sides, t < hit ? ease(part(t, 0, 400)) : 1 - after);
    show(parts.glow, t < hit ? 0 : ease(after));
    show(parts.wave, t < hit ? 0 : (1 - part(t, hit, hit + 650)) ** 1.5 * 0.7, `scale(${mix(0.1, 1.7, ease(part(t, hit, hit + 800)))})`);
    show(parts.flash, t < hit - 20 ? 0 : (1 - part(t, hit, hit + 280)) ** 2 * 0.9);
    const away = 1 - part(t, TIMES.fade, TIMES.fade + 250);
    const step = Math.min(55, 500 / letters.length);
    spans.forEach((span, i) => {
      const k = ease(part(t, TIMES.letters + i * step, TIMES.letters + 700 + i * step));
      show(span, Math.min(1, k * 1.6), `translateZ(${mix(340, 0, k)}px) rotateX(${mix(-96, 0, k)}deg)`);
    });
    show(parts.name, away);
    const line = ease(part(t, TIMES.line, TIMES.line + 600));
    show(parts.line, line * away, `translateY(${mix(24, 0, line)}px)`);
  }

  onMount(() => {
    if (still) return undefined;
    let scene = null;
    let frame = 0;
    let over = false;
    const began = performance.now();
    (async () => {
      const pictures = await Promise.all(sides.map((side, i) => canvasOf(side, shades[i]))).catch(() => null);
      if (over) return;
      const unit = Math.min(innerWidth / 1920, innerHeight / 1080);
      const sharp = Math.min(1.5, devicePixelRatio || 1, 2560 / innerWidth);
      canvas.width = Math.round(innerWidth * sharp);
      canvas.height = Math.round(innerHeight * sharp);
      try {
        const [left, right] = pictures;
        scene = createClash(canvas, { left: { canvas: left, color: shades[0].raw }, right: { canvas: right, color: shades[1].raw }, draw, unit, land: LAND });
      } catch {
        scene = null;
      }
      if (!scene) {
        still = true;
        return;
      }
      const run = (now) => {
        const t = app.moment ?? Math.min(TIMES.end, (now - began) * speed);
        scene.seek(t);
        seek(t);
        frame = requestAnimationFrame(run);
      };
      frame = requestAnimationFrame(run);
    })();
    return () => {
      over = true;
      cancelAnimationFrame(frame);
      scene?.free();
    };
  });
</script>

<div class="winner" class:still bind:this={box} style="--one:{shades[0].main};--one-low:{shades[0].low};--one-high:{shades[0].high};--two:{shades[1].main};--deep:{shades[0].deep}" in:dissolve={{ duration: 200 }} out:dissolve={{ duration: 400 }}>
  <div class="ground"></div>
  <div class="ground sides" bind:this={parts.sides}></div>
  <div class="ground glow" class:draw bind:this={parts.glow}></div>
  {#if !still}
    <i class="wave" bind:this={parts.wave}></i>
    <canvas bind:this={canvas}></canvas>
  {:else}
    <div class="badges"><Badge side={sides[0]} size={380} tone={shades[0].main} />{#if draw}<Badge side={sides[1]} size={380} tone={shades[1].main} />{/if}</div>
  {/if}
  <div class="name" class:long={letters.length > 9} class:longer={letters.length > 16} bind:this={parts.name}>
    {#each letters as letter, i (i)}<span bind:this={spans[i]}>{letter === " " ? " " : letter}</span>{/each}
  </div>
  <div class="line" bind:this={parts.line}><i></i><span>{draw ? `${final.a} : ${final.b}` : `${L.winner} ${high} : ${low}`}</span><i></i></div>
  {#if !still}<div class="ground flash" bind:this={parts.flash}></div>{/if}
</div>

<style>
  .winner,
  .ground,
  canvas {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
  }
  .ground {
    background: rgba(5, 8, 14, 0.8);
  }
  .sides {
    opacity: 0;
    background: radial-gradient(60% 90% at 0 50%, var(--one), transparent), radial-gradient(60% 90% at 100% 50%, var(--two), transparent);
  }
  .glow {
    opacity: 0;
    background: radial-gradient(64% 78% at 50% 40%, var(--one), var(--one-low) 50%, var(--deep));
  }
  .glow.draw {
    background: radial-gradient(64% 78% at 50% 40%, #5a677f, #232b3c 55%, #0a0e17);
  }
  .flash {
    opacity: 0;
    background: radial-gradient(50% 60% at 50% 50%, #fff, rgba(200, 236, 255, 0.5) 45%, transparent);
  }
  .wave {
    position: absolute;
    left: calc(50% - 600 * var(--u));
    top: calc(50% - 600 * var(--u));
    width: calc(1200 * var(--u));
    height: calc(1200 * var(--u));
    border-radius: 50%;
    border: calc(26 * var(--u)) solid var(--one-high);
    opacity: 0;
  }
  .badges {
    position: absolute;
    left: 0;
    right: 0;
    top: calc(50% - 330 * var(--u));
    display: flex;
    justify-content: center;
    gap: calc(120 * var(--u));
  }
  .name {
    position: absolute;
    left: 0;
    right: 0;
    top: calc(50% + 150 * var(--u));
    height: calc(230 * var(--u));
    display: flex;
    justify-content: center;
    align-items: center;
    perspective: calc(1100 * var(--u));
    font: 600 calc(210 * var(--u)) / 1.1 var(--font-head);
    letter-spacing: calc(-5 * var(--u));
  }
  .long {
    font-size: calc(136 * var(--u));
    letter-spacing: calc(-3 * var(--u));
  }
  .longer {
    font-size: calc(84 * var(--u));
    letter-spacing: 0;
  }
  .name span {
    display: block;
    white-space: pre;
    transform-origin: 50% 80%;
    color: transparent;
    background: linear-gradient(180deg, #fff 30%, var(--one-high) 88%);
    -webkit-background-clip: text;
    background-clip: text;
    filter: drop-shadow(0 calc(8 * var(--u)) 0 var(--deep));
  }
  .line {
    position: absolute;
    left: 0;
    right: 0;
    top: calc(50% + 390 * var(--u));
    height: calc(80 * var(--u));
    display: flex;
    justify-content: center;
    align-items: center;
    gap: calc(34 * var(--u));
    font: 600 calc(50 * var(--u)) / 1 var(--font-head);
  }
  .line i {
    width: calc(220 * var(--u));
    height: calc(3 * var(--u));
    background: linear-gradient(90deg, transparent, var(--one-high));
  }
  .line i:last-child {
    transform: scaleX(-1);
  }
  .winner:not(.still) .name span,
  .winner:not(.still) .line {
    opacity: 0;
  }
  .still .glow {
    opacity: 1;
  }
</style>
