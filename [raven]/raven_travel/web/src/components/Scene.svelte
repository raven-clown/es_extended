<script module>
  let last = 0;

  // The sky from top to bottom, the light low in it, and where the light is
  const SKY = {
    city: ["#0c1a3a", "#27508c", "#7fb7e6", 118, 78],
    beach: ["#2b2a5e", "#c2607a", "#ffc37a", 122, 62],
    harbor: ["#0c2a3a", "#2b7387", "#a5dcd8", 40, 66],
    mountain: ["#16325c", "#4f8fc4", "#d5eefb", 126, 40],
    airport: ["#161a44", "#53499a", "#e39ab0", 52, 70],
    desert: ["#3a2a55", "#c26b4c", "#ffd08a", 46, 58],
    arena: ["#070b1f", "#1c2c66", "#3f6bb8", 86, 84],
    house: ["#0f2340", "#3a6d98", "#b4d9e8", 132, 60],
  };

  // x, width, height of the houses of a skyline
  const BACK = [[0, 15, 34], [13, 12, 46], [27, 16, 30], [44, 11, 52], [57, 18, 38], [77, 12, 58], [91, 15, 42], [108, 11, 50], [121, 17, 33], [140, 13, 47], [155, 17, 36]];
  const FRONT = [[-2, 20, 24], [21, 15, 36], [38, 22, 20], [63, 16, 44], [82, 24, 26], [109, 15, 38], [127, 20, 22], [150, 24, 31]];

  // Lit windows, always the same ones
  const lights = FRONT.flatMap(([x, w, h], i) => {
    const out = [];
    for (let row = 0; row * 5 + 5 < h; row += 1) for (let col = 0; col * 4 + 5 < w; col += 1) if ((i * 7 + row * 5 + col * 3) % 4 < 2) out.push([x + 3 + col * 4, 106 - h + 4 + row * 5]);
    return out;
  });
</script>

<script>
  let { name } = $props();

  const id = `scene-${(last += 1)}`;
  const sky = $derived(SKY[name] ?? SKY.city);
</script>

<svg viewBox="0 0 172 106" preserveAspectRatio="xMidYMid slice" aria-hidden="true">
  <defs>
    <linearGradient id="{id}-sky" x2="0" y2="1">
      <stop stop-color={sky[0]} />
      <stop offset="0.55" stop-color={sky[1]} />
      <stop offset="0.9" stop-color={sky[2]} />
    </linearGradient>
    <radialGradient id="{id}-glow">
      <stop stop-color="#fff" stop-opacity="0.75" />
      <stop offset="0.25" stop-color={sky[2]} stop-opacity="0.5" />
      <stop offset="1" stop-color={sky[2]} stop-opacity="0" />
    </radialGradient>
    <linearGradient id="{id}-near" x2="0" y2="1">
      <stop stop-color="#070c18" stop-opacity="0" />
      <stop offset="1" stop-color="#050810" stop-opacity="0.7" />
    </linearGradient>
  </defs>
  <rect width="172" height="106" fill="url(#{id}-sky)" />
  <circle cx={sky[3]} cy={sky[4]} r="52" fill="url(#{id}-glow)" />

  {#if name === "beach"}
    <circle cx="122" cy="60" r="11" fill="#ffe9bd" />
    <path d="M0 68h172v22H0z" fill="#4a5a94" />
    <path d="M104 71h36M110 75h25M100 79h44M114 83h18" stroke="#ffdca6" stroke-width="1.4" stroke-linecap="round" opacity="0.8" />
    <path d="M0 65h64v3H0zM6 68v12M20 68v12M34 68v12M48 68v12M60 68v10" fill="#2a2c55" stroke="#2a2c55" stroke-width="2" />
    <circle cx="42" cy="52" r="12.500" fill="none" stroke="#2a2c55" stroke-width="1.600" />
    <path d="M42 39.500v25M29.500 52h25M33.200 43.200l17.600 17.600M50.800 43.200 33.200 60.800M42 52l-6 13.500M42 52l6 13.500" stroke="#2a2c55" stroke-width="1" />
    <path d="M0 88c40-7 90-5 172-1v19H0z" fill="#c98f6c" />
    <path d="M0 95c50-6 110-3 172-3v14H0z" fill="#a26c58" />
    <path d="M150 100c2-18 0-30-5-44" fill="none" stroke="#1b1a38" stroke-width="3.200" stroke-linecap="round" />
    <path d="M145 56c-8-7-17-6-22 1 8-3 14-3 22-1zM145 56c-5-9-13-12-20-9 8 2 13 4 20 9zM145 56c0-10 7-15 15-14-7 3-11 7-15 14zM145 56c8-6 17-4 21 4-7-4-13-5-21-4zM145 56c-7 0-12 5-13 12 4-6 7-9 13-12zM145 56c7 2 11 8 10 15-3-6-5-10-10-15z" fill="#1b1a38" />
  {:else if name === "harbor"}
    <path d="M0 66c30-8 60-5 90-7s60-4 82 2v12H0z" fill="#1f5768" opacity="0.7" />
    <path d="M0 72h172v34H0z" fill="#123f50" />
    <path d="M22 78h34M30 83h22M16 88h40M120 80h30M126 86h34" stroke="#a5dcd8" stroke-width="1.300" stroke-linecap="round" opacity="0.45" />
    <path d="M112 82V30M124 82V30M112 30l46 4M112 30l-26 6M118 14l40 20M118 14 86 36M118 14v18M112 44h12M112 58h12M112 44l12 14M112 58l12 14" fill="none" stroke="#0a2430" stroke-width="2.400" stroke-linejoin="round" />
    <path d="M148 34v14" stroke="#0a2430" stroke-width="1" />
    <path d="M142 48h12v7h-12z" fill="#f2a65a" />
    <path d="M12 76h88l-9 15H20z" fill="#0b202b" />
    <path d="M14 78h85l-1.500 3H15.500z" fill="#d96a5c" />
    <path d="M20 58h11v18H20zM23 52h5v6h-5z" fill="#dcecef" />
    <path d="M22 61h7M22 65h7" stroke="#2b7387" stroke-width="1.600" />
    <path d="M36 68h14v8H36z" fill="#4aa3c7" /><path d="M51 68h14v8H51z" fill="#e08a52" /><path d="M66 68h14v8H66z" fill="#5fb98b" /><path d="M81 68h12v8H81z" fill="#c95b63" />
    <path d="M36 59h14v8H36z" fill="#d9c56b" /><path d="M51 59h14v8H51z" fill="#4c78b8" /><path d="M66 59h14v8H66z" fill="#b5686f" />
    <path d="M0 96h172v10H0z" fill="#0a1c26" />
  {:else if name === "mountain"}
    <circle cx="126" cy="34" r="8" fill="#fff8e4" />
    <path d="M-6 82 34 32l16 18 22-32 34 48 14-16 58 40v24H-6z" fill="#5f8fb8" />
    <path d="m72 18 15 21-7-3-5 5-6-6-7 3zM34 32l9 10-5-1-4 4-4-5-5 3z" fill="#f4fbff" />
    <path d="M-4 92c26-22 48-26 78-13s62-9 102-1v28H-4z" fill="#2c5f77" />
    <path d="M0 96c40-10 100-10 172-2v12H0z" fill="#173b45" />
    {#each [[8, 30], [20, 24], [31, 34], [44, 22], [128, 26], [140, 36], [153, 28], [165, 34]] as [x, h] (x)}
      <path d="M{x} {104 - h}l{h * 0.24} {h * 0.42}h-{h * 0.1}l{h * 0.16} {h * 0.3}h-{h * 0.12}l{h * 0.12} {h * 0.28}h-{h * 0.6}l{h * 0.12}-{h * 0.28}h-{h * 0.12}l{h * 0.16}-{h * 0.3}h-{h * 0.1}z" fill="#0d2730" />
    {/each}
    <path d="M70 106c3-9 22-10 17-18-3-4-9-4-8-7 7 2 14 4 14 9 0 7-10 8-9 16z" fill="#cfe6ec" opacity="0.6" />
  {:else if name === "airport"}
    <path d="M0 72h172v34H0z" fill="#1b1c44" />
    <path d="M0 72c40-3 120-3 172 0v4H0z" fill="#3a3576" />
    <path d="M128 76V42h6v34zM121 34h20l-3 9h-14z" fill="#12132f" />
    <path d="M123 36h16l-1.500 4h-13z" fill="#ffd9a0" /><path d="M131 26v8" stroke="#12132f" stroke-width="1.600" />
    <path d="M58 106 82 76h10l24 30z" fill="#2c2b62" />
    <path d="M87 78v4M87 86v5M87 96v8" stroke="#f5e9d6" stroke-width="1.800" />
    {#each [0, 1, 2, 3, 4] as i (i)}
      <circle cx={80 - i * 5.600} cy={78 + i * 7} r={0.9 + i * 0.25} fill="#8fe0ff" /><circle cx={94 + i * 5.600} cy={78 + i * 7} r={0.9 + i * 0.25} fill="#8fe0ff" />
    {/each}
    <path d="M26 46c12-6 38-17 58-23 7-2 12 0 11 3-1 4-8 7-14 9L64 41l-14 19-6 1 5-15-14 4-5 5-4 1 2-7-6-2z" fill="#eef1fb" />
    <path d="m61 31-18-9-6 2 13 11zM29 45l-5-9-4 1 2 9z" fill="#c9cdea" />
    <path d="M83 26c4-1 8-1 9 0-1 1-5 2-8 2z" fill="#39367a" />
  {:else if name === "desert"}
    <circle cx="46" cy="55" r="13" fill="#ffe6b4" />
    <path d="M78 74V48l7-5h20l5 6h14l4 8v17zM140 74V58l5-3h14l4 5v14z" fill="#94485a" />
    <path d="M78 58h50M80 65h48M140 65h23" stroke="#6f3650" stroke-width="2" opacity="0.7" />
    <path d="M0 74c34-9 66-7 100-1s56-3 72-3v36H0z" fill="#b8654a" />
    <path d="M0 86c50-10 96-3 172-5v25H0z" fill="#8a4541" />
    <path d="M66 106 82 80h5l34 26z" fill="#4b2b3d" /><path d="m85 83 1 3M88 89l2 4M92 97l4 7" stroke="#ffd08a" stroke-width="1.500" />
    <path d="M22 102V68M22 90h-8V78M22 86h9V73" fill="none" stroke="#2c1f38" stroke-width="4.200" stroke-linecap="round" stroke-linejoin="round" />
    <path d="M146 104V84M146 97h-5v-7M146 94h6v-6" fill="none" stroke="#2c1f38" stroke-width="2.800" stroke-linecap="round" stroke-linejoin="round" />
  {:else if name === "arena"}
    <path d="m30 62-22-62h26zM142 62l22-62h-26zM62 56 52 0h20zM110 56l10-56h-20z" fill="#bfe0ff" opacity="0.2" />
    <path d="M10 82c0-17 34-28 76-28s76 11 76 28v14H10z" fill="#111a3c" />
    <path d="M10 82c0-17 34-28 76-28s76 11 76 28c0 4-4 7-10 9 0-13-29-22-66-22s-66 9-66 22c-6-2-10-5-10-9z" fill="#2a3f80" />
    <ellipse cx="86" cy="86" rx="52" ry="13" fill="#5fc4ff" /><ellipse cx="86" cy="87" rx="44" ry="10" fill="#d7f2ff" />
    <path d="M86 77v20M42 87h88" stroke="#5fc4ff" stroke-width="1.200" /><ellipse cx="86" cy="87" rx="11" ry="4" fill="none" stroke="#5fc4ff" stroke-width="1.200" />
    <path d="M30 84V50M62 74V44M110 74V44M142 84V50" stroke="#0a1029" stroke-width="2.600" />
    {#each [[30, 49], [62, 43], [110, 43], [142, 49]] as [x, y] (x)}<rect x={x - 7} y={y - 5} width="14" height="7" rx="1.500" fill="#fff6d8" />{/each}
    <path d="M0 96c40-5 132-5 172 0v10H0z" fill="#080d22" />
  {:else if name === "house"}
    <path d="M0 70 22 52h20l10 12h70l14-16h36v40H0z" fill="#234c6c" opacity="0.8" />
    <path d="M36 88V40h58v48z" fill="#dfe9ef" /><path d="M94 88V54h48v34z" fill="#b6c9d6" /><path d="M36 40h58v4H36zM94 54h48v3H94z" fill="#7f9db1" />
    {#each [48, 58, 68] as y (y)}<path d="M42 {y}h9v6h-9zM54 {y}h9v6h-9zM67 {y}h9v6h-9zM79 {y}h9v6h-9z" fill={y === 58 ? "#ffd894" : "#4b83a8"} />{/each}
    <path d="M100 62h36v7h-36zM100 74h12v14h-12zM124 74h12v7h-12z" fill="#ffd894" />
    <path d="M54 78h22v10H54z" fill="#2d5a78" /><path d="M50 75h30v3H50z" fill="#e2595f" />
    <path d="M62 29h6v-6h6v6h6v6h-6v5h-6v-5h-6z" fill="#e2595f" />
    <path d="M0 88h172v18H0z" fill="#1a3245" /><path d="M8 98h18M42 98h18M76 98h18M110 98h18M144 98h18" stroke="#d3e2ea" stroke-width="1.800" opacity="0.6" />
    <circle cx="16" cy="76" r="10" fill="#17453f" /><circle cx="25" cy="80" r="8" fill="#1f5a4e" /><path d="M19 84v6" stroke="#0f2a2a" stroke-width="2.500" /><circle cx="156" cy="75" r="11" fill="#17453f" /><path d="M156 84v6" stroke="#0f2a2a" stroke-width="2.500" />
  {:else}
    {#each BACK as [x, w, h] (x)}<rect {x} y={96 - h} width={w} height={h + 10} fill="#2b5590" />{/each}
    <path d="M83 38V26" stroke="#2b5590" stroke-width="1.600" />
    {#each FRONT as [x, w, h] (x)}<rect {x} y={106 - h} width={w} height={h} fill="#0e1b38" />{/each}
    {#each lights as [x, y] (`${x}:${y}`)}<rect {x} {y} width="1.900" height="2.400" fill="#ffd894" />{/each}
    <path d="M71 62V52" stroke="#0e1b38" stroke-width="1.400" /><circle cx="71" cy="51.500" r="1.300" fill="#ff7a7a" />
  {/if}
  <rect y="62" width="172" height="44" fill="url(#{id}-near)" />
</svg>

<style>
  svg {
    display: block;
    width: 100%;
    height: 100%;
  }
</style>
