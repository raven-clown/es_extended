<script>
  import Icon from "./Icon.svelte";

  let { app, size = 68 } = $props();
  const TINT = {
    contacts: ["#f3efe8", "#cfc8bd"],
    photos: ["#ffffff", "#eceef2"],
    clock: ["#1b1d22", "#08090b"],
    weather: ["#2f8fe8", "#8fd0ff"],
    notes: ["#fffdf4", "#f4ead0"],
    calculator: ["#34373f", "#15171b"],
    store: ["#b07cff", "#6a35dd"],
    settings: ["#d6dae2", "#8b919e"],
  };
  const tint = $derived(app.builtin ? TINT[app.id] : app.color);
  const now = new Date();
  const hour = (now.getHours() % 12) * 30 + now.getMinutes() / 2;
  const minute = now.getMinutes() * 6;
</script>

<div class="ti" style:width="{size}px" style:height="{size}px" style:border-radius="{size / 4}px" style:background="linear-gradient({tint[0]}, {tint[1]})">
  {#if app.picture}
    <img src={app.picture} alt="" />
  {:else if app.builtin}
    <svg viewBox="0 0 64 64">
      {#if app.id === "contacts"}
        <circle cx="32" cy="25" r="9.5" fill="#7a7267" /><path d="M13 54c1.500-12 9-17 19-17s17.500 5 19 17z" fill="#7a7267" />
      {:else if app.id === "photos"}
        <clipPath id="photo-cut"><rect x="9" y="12" width="46" height="40" rx="7" /></clipPath>
        <g clip-path="url(#photo-cut)">
          <rect x="9" y="12" width="46" height="40" fill="#ff9d6c" /><rect x="9" y="12" width="46" height="13" fill="#7a78d8" />
          <circle cx="40" cy="28" r="7" fill="#fff0b8" /><path d="M4 54 22 30l12 15 8-8 18 18z" fill="#3a3f86" /><path d="M-2 56 16 40l22 16z" fill="#1fa9a0" />
        </g>
      {:else if app.id === "clock"}
        <circle cx="32" cy="32" r="23" fill="#fbfbfc" />
        <path d="M32 12.500v4M32 47.500v4M12.500 32h4M47.500 32h4" stroke="#23262c" stroke-width="2.600" stroke-linecap="round" />
        <path d="M32 32V20.500" transform="rotate({hour} 32 32)" stroke="#15171b" stroke-width="4" stroke-linecap="round" />
        <path d="M32 32V16" transform="rotate({minute} 32 32)" stroke="#15171b" stroke-width="2.800" stroke-linecap="round" />
        <path d="M32 36V14.500" transform="rotate(200 32 32)" stroke="#0aaffb" stroke-width="1.600" /><circle cx="32" cy="32" r="2.400" fill="#0aaffb" />
      {:else if app.id === "weather"}
        <circle cx="24" cy="25" r="11" fill="#ffd650" /><path d="M21 48a9.500 9.500 0 0 1-.5-19 13 13 0 0 1 24.500 3 8.200 8.200 0 0 1-1 16z" fill="#fff" />
      {:else if app.id === "notes"}
        <path d="M14 20h36M14 29h36M14 38h22" stroke="#d3c49b" stroke-width="2.600" stroke-linecap="round" /><path d="m33 50 3-9 16-16 6 6-16 16z" fill="#f6a81b" /><path d="m33 50 3-9 6 6z" fill="#3a3326" />
      {:else if app.id === "calculator"}
        <rect x="13" y="11" width="38" height="12" rx="3.500" fill="#cfe3d6" />
        <g fill="#8b919e"><circle cx="18" cy="32" r="4.500" /><circle cx="32" cy="32" r="4.500" /><circle cx="18" cy="46" r="4.500" /><circle cx="32" cy="46" r="4.500" /></g>
        <rect x="41.500" y="27.500" width="9" height="23" rx="4.500" fill="#0aaffb" />
      {:else if app.id === "store"}
        <g fill="#fff"><rect x="13" y="13" width="16" height="16" rx="5" /><rect x="35" y="13" width="16" height="16" rx="5" /><rect x="13" y="35" width="16" height="16" rx="5" /></g>
        <path d="M43 35.500v15M35.500 43h15" stroke="#fff" stroke-width="5" stroke-linecap="round" />
      {:else if app.id === "settings"}
        <path d="M13 21h38M13 32h38M13 43h38" stroke="#3c424e" stroke-width="4" stroke-linecap="round" />
        <g fill="#fff" stroke="#3c424e" stroke-width="3"><circle cx="40" cy="21" r="5.500" /><circle cx="23" cy="32" r="5.500" /><circle cx="36" cy="43" r="5.500" /></g>
      {/if}
    </svg>
  {:else if app.icon}
    <Icon path={app.icon} size={size * 0.56} width={1.9} />
  {:else}
    <b style:font-size="{size * 0.46}px">{[...app.label][0]}</b>
  {/if}
</div>

<style>
  .ti {
    position: relative;
    display: grid;
    place-items: center;
    flex: none;
    overflow: hidden;
    color: #fff;
    box-shadow: 0 5px 12px -4px rgba(0, 0, 0, 0.5);
  }
  .ti::after {
    content: "";
    position: absolute;
    inset: 0;
    border-radius: inherit;
    box-shadow: inset 0 1px 1px rgba(255, 255, 255, 0.5), inset 0 0 0 1px rgba(255, 255, 255, 0.12);
  }
  svg,
  img {
    display: block;
    width: 100%;
    height: 100%;
    object-fit: cover;
  }
  .ti > :global(svg[fill="none"]) {
    width: 56%;
    height: 56%;
  }
  b {
    font-family: var(--head);
    font-weight: 600;
    line-height: 1;
  }
</style>
