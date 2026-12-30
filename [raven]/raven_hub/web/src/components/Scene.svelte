<script module>
  let last = 0;

  // x, width, height of the houses, far and near
  const FAR = [[-10, 62, 150], [48, 40, 205], [92, 58, 132], [150, 36, 236], [190, 66, 168], [262, 44, 262], [310, 70, 176], [386, 40, 224], [430, 62, 150], [498, 48, 248], [552, 72, 160], [630, 44, 212], [678, 60, 142]];
  const NEAR = [[-20, 86, 92], [72, 60, 142], [140, 92, 74], [330, 78, 96], [414, 58, 150], [480, 96, 84], [582, 64, 134], [652, 70, 98]];
  const lights = NEAR.flatMap(([x, w, h], i) => {
    const out = [];
    for (let row = 0; row * 17 + 18 < h; row += 1) for (let col = 0; col * 13 + 16 < w; col += 1) if ((i * 7 + row * 5 + col * 3) % 5 < 2) out.push([x + 9 + col * 13, 348 - h + 12 + row * 17]);
    return out;
  });
  const sparks = Array.from({ length: 26 }, (_, i) => [(i * 137) % 680, (i * 71) % 230, 0.8 + ((i * 31) % 10) / 6]);
</script>

<script>
  let { name } = $props();

  const id = `scene-${(last += 1)}`;
</script>

<svg viewBox="0 0 680 348" preserveAspectRatio="xMidYMid slice" aria-hidden="true">
  <defs>
    <linearGradient id="{id}-sky" x2="0.25" y2="1">
      <stop stop-color="#07142c" />
      <stop offset="0.6" stop-color="#0d3c6e" />
      <stop offset="1" stop-color="#1c7fbf" />
    </linearGradient>
    <radialGradient id="{id}-glow">
      <stop stop-color="#c4ecff" stop-opacity="0.85" />
      <stop offset="0.3" stop-color="#3fb4f2" stop-opacity="0.42" />
      <stop offset="1" stop-color="#0aaffb" stop-opacity="0" />
    </radialGradient>
    <linearGradient id="{id}-beam" x2="0" y2="1">
      <stop stop-color="#bfe9ff" stop-opacity="0.5" />
      <stop offset="1" stop-color="#bfe9ff" stop-opacity="0" />
    </linearGradient>
    <linearGradient id="{id}-metal" x2="0.4" y2="1">
      <stop stop-color="#f2fbff" />
      <stop offset="0.5" stop-color="#7fb7dc" />
      <stop offset="1" stop-color="#23547f" />
    </linearGradient>
    <linearGradient id="{id}-box" x2="0.3" y2="1">
      <stop stop-color="#1f8fd6" />
      <stop offset="1" stop-color="#0b3a68" />
    </linearGradient>
  </defs>
  <rect width="680" height="348" fill="url(#{id}-sky)" />
  {#each sparks as [x, y, r], i (i)}<circle cx={x} cy={y} {r} fill="#cdeeff" opacity={0.15 + (i % 4) * 0.12} />{/each}

  {#if name === "battle"}
    <circle cx="430" cy="190" r="230" fill="url(#{id}-glow)" />
    <path d="M210 0h60l120 300H300zM610 0h-54L470 300h90zM410 0h52l24 300H386z" fill="url(#{id}-beam)" opacity="0.55" />
    <path d="M0 300c120-52 230-66 430-66s230 16 250 24v90H0z" fill="#0a2340" />
    <ellipse cx="430" cy="288" rx="196" ry="34" fill="#0d4576" />
    <ellipse cx="430" cy="282" rx="176" ry="27" fill="none" stroke="#5fc9ff" stroke-width="3" />
    <ellipse cx="430" cy="282" rx="60" ry="9" fill="none" stroke="#5fc9ff" stroke-width="2" opacity="0.7" />
    <g stroke="#081a30" stroke-width="4" stroke-linejoin="round">
      <path d="M300 96 324 92 512 254 498 268 304 118z" fill="url(#{id}-metal)" />
      <path d="M560 96 536 92 348 254 362 268 556 118z" fill="url(#{id}-metal)" />
      <path d="m484 270 32-38 12 11-32 37zM376 270l-32-38-12 11 32 37z" fill="#0aaffb" />
      <path d="m512 262 32 28-13 14-31-29zM348 262l-32 28 13 14 31-29z" fill="#123a60" />
    </g>
    <path d="M430 112 476 130v38c0 32-20 54-46 66-26-12-46-34-46-66v-38z" fill="url(#{id}-box)" stroke="#bfe9ff" stroke-width="4" stroke-linejoin="round" />
    <path d="m430 142 9 19 21 3-15 15 4 21-19-10-19 10 4-21-15-15 21-3z" fill="#eafaff" />
  {:else if name === "gifts"}
    <circle cx="460" cy="190" r="240" fill="url(#{id}-glow)" />
    <path d="M0 296c150-26 420-30 680-8v60H0z" fill="#0a2340" />
    <ellipse cx="462" cy="292" rx="190" ry="20" fill="#051426" opacity="0.7" />
    <g stroke="#081a30" stroke-width="4" stroke-linejoin="round">
      <path d="M382 158h150v130H382z" fill="url(#{id}-box)" />
      <path d="M440 158h34v130h-34z" fill="#e6f7ff" />
      <path d="M368 128h178v36H368z" fill="#2ba6ec" />
      <path d="M438 128h38v36h-38z" fill="#ffffff" />
      <path d="M457 126c-44 4-76-14-66-38 12-26 58-6 66 38zM457 126c44 4 76-14 66-38-12-26-58-6-66 38z" fill="#d3f0ff" />
      <path d="M294 214h84v76h-84z" fill="#14588f" />
      <path d="M328 214h18v76h-18z" fill="#8fdcff" />
      <path d="M286 196h100v22H286z" fill="#1a74b8" />
      <path d="M337 196c-26 2-42-8-36-22 8-14 32-4 36 22zM337 196c26 2 42-8 36-22-8-14-32-4-36 22z" fill="#8fdcff" />
      <path d="M552 236h66v54h-66z" fill="#eaf8ff" />
      <path d="M578 236h14v54h-14z" fill="#0aaffb" />
      <path d="M546 220h78v18h-78z" fill="#ffffff" />
    </g>
    <path d="m250 120 5 13 14 5-14 5-5 13-5-13-14-5 14-5zM600 96l4 11 11 4-11 4-4 11-4-11-11-4 11-4zM330 78l3 8 9 3-9 3-3 9-3-9-8-3 8-3z" fill="#eafaff" />
  {:else}
    <circle cx="470" cy="210" r="250" fill="url(#{id}-glow)" />
    <circle cx="470" cy="196" r="58" fill="#e4f7ff" opacity="0.9" />
    {#each FAR as [x, w, h] (x)}<rect {x} y={348 - h} width={w} height={h} fill="#114a7c" />{/each}
    <path d="M284 86V40M518 100V62" stroke="#114a7c" stroke-width="5" />
    {#each NEAR as [x, w, h] (x)}<rect {x} y={348 - h} width={w} height={h} fill="#071a33" />{/each}
    {#each lights as [x, y] (`${x}:${y}`)}<rect {x} {y} width="5" height="8" fill="#9fe0ff" opacity="0.85" />{/each}
    <path d="M232 348 268 246h28l36 102z" fill="#0b2a4c" />
    <path d="M282 256v14M282 284v18M282 318v26" stroke="#d9f3ff" stroke-width="4" />
  {/if}
</svg>

<style>
  svg {
    display: block;
    width: 100%;
    height: 100%;
  }
</style>
