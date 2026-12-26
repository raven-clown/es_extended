<script module>
  let next = 0;
</script>

<script>
  import BuffRing from "./BuffRing.svelte";
  import { letterSize, lettersOf, logoOf, path } from "../../lib/badge.js";
  import { alive } from "../../lib/match.js";

  let { teams, clock, match, marked } = $props();

  const id = `slant${(next += 1)}`;
  const W = 1240;
  const K = 0.372;
  const LEAN = (Math.atan(K) * 180) / Math.PI;
  const MIDDLE = [[503, 0], [737, 0], [704, 90], [536, 90]].map((point) => point.join()).join(" ");
  let broken = $state([null, null]);

  // Slabs from the middle to the outside
  function cells(one) {
    const n = Math.max(match.size, one.people.length, 1);
    const gap = n > 8 ? 3 : 6;
    const w = (286 - gap * (n - 1)) / n;
    return one.people.map((person, i) => ({ person, w, x: 386 - (i + 1) * w - i * gap, buff: n <= 8 ? Object.entries(person.buffs)[0] : null }));
  }
</script>

{#snippet half(one, right)}
  {@const X = (x) => (right ? W - x : x)}
  {@const most = Math.max(match.size, one.people.length)}
  {@const logo = one.side.logo && broken[right ? 1 : 0] !== one.side.logo ? logoOf(one.side.logo) : null}
  <g transform={right ? `translate(${W} 0) scale(-1 1)` : undefined}>
    <g transform="skewX({LEAN})">
      {#if most > 15}
        <rect class="cell" x="100" y="4" width="286" height="26" />
        <g class="grow" style="--part:{one.people.length ? alive(one.people) / one.people.length : 0}"><rect x="102" y="6" width="282" height="22" fill="url(#{id}h{right ? 1 : 0})" /><rect x="102" y="6" width="282" height="5" fill="#fff" opacity=".28" /></g>
        {#each Array.from({ length: Math.ceil(one.people.length / 5) - 1 }) as _, i (i)}<rect x={384 - (282 * 5 * (i + 1)) / one.people.length} y="6" width="2" height="22" fill="rgba(8,12,20,.55)" />{/each}
      {:else}
        {#each cells(one) as { person, w, x } (person.place)}
          <g class:out={person.out}>
            <rect class="cell" {x} y="4" width={w} height="26" />
            <g class="grow" style="--part:{person.out ? 0 : person.health / 100}"><rect x={x + 2} y="6" width={w - 4} height="22" fill="url(#{id}h{right ? 1 : 0})" /><rect x={x + 2} y="6" width={w - 4} height="5" fill="#fff" opacity=".28" /></g>
            <g class="grow" style="--part:{person.out ? 0 : person.armour / 100}"><rect x={x + 2} y="24" width={w - 4} height="4" fill="#eef4ff" /></g>
            {#if person.out}<rect class="flash" x={x - 3} y="1" width={w + 6} height="32" fill="#fff" />{/if}
            {#if person.place === marked}<rect x={x - 1} y="2" width={w + 2} height="30" fill="none" stroke="#fff" stroke-width="2.200" opacity={person.out ? 0.55 : 1} />{/if}
          </g>
        {/each}
      {/if}
      <rect x="394" y="0" width="106" height="72" fill="url(#{id}p{right ? 1 : 0})" /><rect x="394" y="0" width="106" height="3" fill={one.shade.high} /><rect x="394" y="66" width="106" height="6" opacity=".22" />
    </g>
  </g>
  {#if most > 15}
    <text class="stroke" x={X(366)} y="25" text-anchor={right ? "start" : "end"} font-size="22">{alive(one.people)}</text>
  {:else}
    {#each cells(one) as { person, w, x, buff } (person.place)}
      {@const m = X(x + w / 2 + 17 * K)}
      {#if person.out}<path class="cross" d="M{m - 5} 12l10 10M{m + 5} 12l-10 10" />{/if}
      {#if buff && !person.out}<BuffRing buff={Number(buff[0])} data={buff[1]} size={18} x={m - 9} y={5} />{/if}
    {/each}
  {/if}
  {#key one.score}<text class="score" x={X(460)} y="56" text-anchor="middle" font-size="60">{one.score}</text>{/key}
  <text x={X(114)} y="61" text-anchor={right ? "end" : "start"} font-size={[...one.side.name].length > 12 ? 19 : 25}>{[...one.side.name].length > 17 ? `${[...one.side.name].slice(0, 16).join("")}…` : one.side.name}</text>
  {#each Array.from({ length: match.need }) as _, i (i)}
    {@const x = X(396 - i * Math.min(23, 130 / match.need))}
    <rect class="pip" class:on={i < one.score} x={x - 7} y="45" width="14" height="14" transform="rotate(45 {x} 52)" style="--high:{one.shade.high}" />
  {/each}
  {#if logo}
    <image href={logo} x={X(56) - 47} y="-10" width="94" height="94" onerror={() => (broken[right ? 1 : 0] = one.side.logo)} />
  {:else}
    {@const text = lettersOf(one.side)}
    <g transform="translate({X(56) - 45} -8) scale(.75)">
      <path d={path} fill="url(#{id}m)" /><path d={path} transform="translate(60 60) scale(.91) translate(-60 -60)" fill="url(#{id}p{right ? 1 : 0})" />
      <text x="60" y="62" dy=".34em" text-anchor="middle" font-size={letterSize(text)}>{text}</text>
    </g>
  {/if}
{/snippet}

<svg class="bar" viewBox="0 0 {W} 110">
  <defs>
    {#each teams as one, i (i)}
      <linearGradient id="{id}h{i}" x2="0" y2="1"><stop stop-color={one.shade.high} /><stop offset="1" stop-color={one.shade.main} /></linearGradient>
      <linearGradient id="{id}p{i}" x2="0" y2="1"><stop stop-color={one.shade.main} /><stop offset="1" stop-color={one.shade.low} /></linearGradient>
    {/each}
    <linearGradient id="{id}m" x2="0" y2="1"><stop stop-color="#eaf3fb" /><stop offset="1" stop-color="#5d6f8a" /></linearGradient>
    <linearGradient id="{id}t" x2="0" y2="1"><stop stop-color={clock.hot ? "#54202a" : "#2b3448"} /><stop offset="1" stop-color={clock.hot ? "#1c0a10" : "#0b0f18"} /></linearGradient>
    <linearGradient id="{id}e"><stop stop-color={clock.hot ? "#ff6b6b" : teams[0].shade.high} /><stop offset=".5" stop-color={clock.hot ? "#ffb3b3" : "#fff"} /><stop offset="1" stop-color={clock.hot ? "#ff6b6b" : teams[1].shade.high} /></linearGradient>
  </defs>
  {@render half(teams[0], false)}
  {@render half(teams[1], true)}
  <polygon points={MIDDLE} fill="url(#{id}t)" stroke="rgba(255,255,255,.2)" stroke-width="1.500" />
  <path d="M535 87H705L703 92H537Z" fill="url(#{id}e)" />
  <text x="620" y="50" text-anchor="middle" font-size={clock.time.length > 4 ? 42 : 50} fill={clock.hot ? "#ffd5d5" : "#fff"}>{clock.time}</text>
  <text x="620" y="76" text-anchor="middle" font-size="16.500" fill="#c3cad8">{clock.note}</text>
</svg>

<style>
  .bar {
    display: block;
    width: calc(1240 * var(--u));
    height: calc(110 * var(--u));
    overflow: visible;
    font-family: var(--font-head);
    font-weight: 600;
    fill: #fff;
  }
  .cell {
    fill: rgba(8, 12, 20, 0.78);
    stroke: rgba(255, 255, 255, 0.26);
    transition: opacity 250ms var(--ease);
  }
  .out .cell {
    opacity: 0.55;
  }
  .grow {
    transform-box: fill-box;
    transform-origin: 100% 50%;
    transform: scaleX(var(--part));
    transition: transform 250ms var(--ease);
  }
  .cross {
    fill: none;
    stroke: rgba(255, 255, 255, 0.5);
    stroke-width: 2.5;
    animation: come 250ms var(--ease) both;
  }
  .flash {
    opacity: 0;
    animation: flash 360ms ease-out both;
  }
  .stroke {
    paint-order: stroke;
    stroke: rgba(6, 20, 34, 0.8);
    stroke-width: 5;
  }
  .score {
    transform-box: fill-box;
    transform-origin: 50% 50%;
    animation: grow 400ms var(--ease) both;
  }
  .pip {
    fill: rgba(8, 12, 20, 0.7);
    stroke: rgba(255, 255, 255, 0.32);
    stroke-width: 1.2;
    transition: fill 400ms var(--ease);
  }
  .pip.on {
    fill: var(--high);
    stroke: #fff;
  }
  @keyframes come {
    from {
      opacity: 0;
    }
  }
  @keyframes flash {
    from {
      opacity: 0.95;
    }
    to {
      opacity: 0;
    }
  }
  @keyframes grow {
    from {
      transform: scale(1.4);
      opacity: 0.4;
    }
  }
</style>
