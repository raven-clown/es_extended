<script module>
  const spokes = (n, from, to) => Array.from({ length: n }, (_, i) => (Math.PI * 2 * i) / n).map((a) => `M${(128 + Math.cos(a) * from).toFixed(1)} ${(92 + Math.sin(a) * from).toFixed(1)}L${(128 + Math.cos(a) * to).toFixed(1)} ${(92 + Math.sin(a) * to).toFixed(1)}`).join("");
  const swell = Array.from({ length: 15 }, (_, i) => `M${i % 2 ? -32 : -16} ${30 + i * 9.5}q8 -8 16 0${"t16 0".repeat(18)}`).join("");
  const star = (x, y, r) => `M${x} ${y - r}Q${x} ${y} ${x + r} ${y}Q${x} ${y} ${x} ${y + r}Q${x} ${y} ${x - r} ${y}Q${x} ${y} ${x} ${y - r}Z`;
  const twig = "M0 0C16-10 34-14 58-12M14-7C12-18 20-24 28-25C28-16 22-10 14-7ZM30-11C32-22 41-26 49-25C47-16 40-11 30-11ZM22-9C28-2 36 0 43-3C38-10 30-12 22-9ZM58-12C62-19 70-20 76-17C72-10 65-9 58-12Z";

  // Each one closes in its own way. seal is where the flap ends, colors go from the light to the dark side
  const LOOKS = {
    wave: { colors: ["#3f9be8", "#14509c", "#0b2f63"], icon: "drop", seal: [128, 90], flap: "M0 0H256V34C214 40 190 96 128 96S42 40 0 34Z", pocket: "M0 26C52 30 78 78 128 78S204 30 256 26V164H0Z", lines: swell },
    sun: { colors: ["#f7c25a", "#c07412", "#6e3d06"], icon: "sun", seal: [128, 90], flap: "M0 0H256V30L140 94Q128 101 116 94L0 30Z", pocket: "M0 22L116 74Q128 80 140 74L256 22V164H0Z", lines: spokes(40, 30, 200) },
    leaf: { colors: ["#46b98a", "#14694c", "#0a3a2b"], icon: "leaf", seal: [166, 86], flap: "M0 0H256V36C240 36 224 44 208 60L180 86Q166 99 148 92L0 42Z", pocket: "M0 30L150 76Q164 80 176 70L256 24V164H0Z" },
    night: { colors: ["#7a68d8", "#372b86", "#1a1346"], icon: "moon", seal: [128, 91], flap: "M0 0H256V68H194Q180 68 173 78C164 93 150 101 128 101S92 93 83 78Q76 68 62 68H0Z", pocket: "M0 61H256V164H0Z", stars: [[28, 84, 6], [66, 98, 4], [216, 82, 7], [186, 112, 4], [236, 128, 5], [22, 128, 4], [104, 132, 3.500], [150, 146, 5], [74, 150, 3]].map((s) => star(...s)).join("") },
  };
  let made = 0;
</script>

<script>
  import Icon from "../Icon.svelte";

  // An envelope. paper is what is on the letter in it, open shows it. children lie on the lower half
  let { design = "wave", wide = 256, open = false, paper = "", blank = false, faded = false, children = null } = $props();
  const id = `cover${(made += 1)}`;
  const look = $derived(LOOKS[design] || LOOKS.wave);
</script>

<span class="cover" class:open class:faded style:width="{wide}px" style:font-size="{wide / 256}px" style:--a={look.colors[0]} style:--b={look.colors[1]} style:--c={look.colors[2]}>
  {#if paper !== null}<span class="paper"><strong class:long={paper.length > 9} class:blank>{paper}</strong></span>{/if}
  <svg class="front" viewBox="0 0 256 164" aria-hidden="true">
    <defs>
      <linearGradient id="{id}g" x1="0" y1="0" x2="0.5" y2="1"><stop offset="0" stop-color={look.colors[0]} /><stop offset="1" stop-color={look.colors[1]} /></linearGradient>
      <clipPath id="{id}c"><path d={look.pocket} /></clipPath>
    </defs>
    <path d={look.pocket} fill="url(#{id}g)" />
    <g class="art" clip-path="url(#{id}c)">
      {#if look.lines}<path d={look.lines} />
      {:else if look.stars}<path class="full" d={look.stars} />
      {:else}{#each ["translate(2 96) rotate(24) scale(1.25)", "translate(254 158) rotate(196) scale(1.35)", "translate(86 170) rotate(-34)", "translate(262 78) rotate(158) scale(1.05)"] as at (at)}<path class="full" transform={at} d={twig} />{/each}{/if}
    </g>
    <path class="edge" d={look.pocket} />
  </svg>
  <span class="low">{@render children?.()}</span>
  <svg class="flap" viewBox="0 0 256 164" aria-hidden="true"><path d={look.flap} fill="url(#{id}g)" /><path class="edge" d={look.flap} /></svg>
  <i class="seal" style:left="{look.seal[0] / 2.56}%" style:top="{look.seal[1] / 1.64}%"><Icon name={look.icon} size={(wide / 256) * 21} width={2} /></i>
</span>

<style>
  .cover {
    position: relative;
    display: block;
    aspect-ratio: 256 / 164;
    overflow: hidden;
    border-radius: 18em;
    text-align: center;
    color: #fff;
    background: linear-gradient(var(--c), var(--b));
    transition: filter var(--dur) var(--ease);
  }
  .faded {
    filter: saturate(0.45) brightness(0.78);
  }
  svg:not([width]) {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
  }
  .front {
    filter: drop-shadow(0 -2em 5em rgba(0, 0, 0, 0.28));
  }
  .art {
    fill: none;
    stroke: #fff;
    stroke-width: 1.1;
    opacity: 0.2;
  }
  .art .full {
    fill: #fff;
    stroke-width: 0.8;
  }
  .edge {
    fill: none;
    stroke: rgba(255, 255, 255, 0.3);
    stroke-width: 1;
  }
  .flap {
    filter: drop-shadow(0 3em 4em rgba(0, 0, 0, 0.34));
    transform-origin: top;
    transition: transform var(--dur) var(--ease), opacity var(--dur) var(--ease);
  }
  .open .flap {
    transform: scaleY(0);
    opacity: 0;
  }
  .seal {
    position: absolute;
    display: grid;
    place-items: center;
    width: 38em;
    height: 38em;
    margin: -19em 0 0 -19em;
    border-radius: 50%;
    color: var(--b);
    background: linear-gradient(#ffffff, #e3e9f2);
    box-shadow: inset 0 0 0 2.5em #fff, inset 0 0 0 3.5em rgba(20, 30, 50, 0.13), 0 4em 9em rgba(0, 0, 0, 0.35);
    transition: transform var(--dur) var(--ease), opacity var(--dur-fast) var(--ease);
  }
  .open .seal {
    transform: translateY(-30em) scale(0.9);
    opacity: 0;
  }
  .paper {
    position: absolute;
    left: 17em;
    right: 17em;
    top: 9em;
    height: 130em;
    padding-top: 7em;
    border-radius: 7em 7em 0 0;
    color: #17202e;
    background: linear-gradient(#ffffff, #e6ebf2);
    transform: translateY(78em);
    transition: transform var(--dur) var(--ease);
  }
  .open .paper {
    transform: none;
    transition-delay: calc(var(--dur) * 0.45);
  }
  strong {
    display: block;
    font: 600 31em/1.3 var(--head);
    letter-spacing: -0.02em;
    transition: color var(--dur) var(--ease);
  }
  .blank {
    color: #a4aebc;
  }
  .long {
    font-size: 24em;
    line-height: 1.68;
  }
  .low {
    position: absolute;
    left: 14em;
    right: 14em;
    bottom: 10em;
    display: grid;
    text-shadow: 0 1px 3px rgba(0, 0, 0, 0.4);
  }
</style>
