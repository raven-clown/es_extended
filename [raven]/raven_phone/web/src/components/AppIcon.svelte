<script>
  import { rosette } from "../lib/money.js";
  import Icon from "./Icon.svelte";
  import { phone, t } from "../lib/phone.svelte.js";

  let { app, size = 68 } = $props();
  const TINT = {
    calls: ["#41d6a3", "#0a8f78"],
    messages: ["#35c1ff", "#0a62d8"],
    contacts: ["#f3efe8", "#cfc8bd"],
    feed: ["#ffb545", "#ee5f1f"],
    photos: ["#ffffff", "#eceef2"],
    camera: ["#e9ebf0", "#b4bac6"],
    music: ["#ff6f91", "#c2255c"],
    clock: ["#1b1d22", "#08090b"],
    bank: ["#23806a", "#0a3c37"],
    bills: ["#5878ad", "#1c2d52"],
    calendar: ["#ffffff", "#e9ecf2"],
    weather: ["#2f8fe8", "#8fd0ff"],
    notes: ["#fffdf4", "#f4ead0"],
    calculator: ["#34373f", "#15171b"],
    store: ["#b07cff", "#6a35dd"],
    settings: ["#d6dae2", "#8b919e"],
  };
  const tint = $derived(app.builtin ? TINT[app.id] : app.color);
  const at = $derived(Math.floor(phone.now / 60000));
  const now = $derived(new Date(at * 60000));
  const hour = $derived((now.getHours() % 12) * 30 + now.getMinutes() / 2);
  const minute = $derived(now.getMinutes() * 6);
  const weekday = $derived(now.toLocaleDateString(t("date_locale"), { weekday: "short" }));
</script>

<div class="ti" style:width="{size}px" style:height="{size}px" style:border-radius="{size / 4}px" style:background="linear-gradient({tint[0]}, {tint[1]})">
  {#if app.picture}
    <img src={app.picture} alt="" />
  {:else if app.builtin}
    <svg viewBox="0 0 64 64">
      {#if app.id === "calls"}
        <path d="M21.5 14.5c-4 1-6.8 3.8-6.5 7.8C16 36.5 27.5 48 41.7 49c4 .3 6.8-2.5 7.8-6.5l-9.3-5.2-4.2 3.8a26 26 0 0 1-13.1-13.1l3.8-4.2z" fill="#fff" />
        <path d="M37 21.5a9 9 0 0 1 5.5 5.5M38.5 13.5a17 17 0 0 1 12 12" fill="none" stroke="#fff" stroke-opacity=".6" stroke-width="3.4" stroke-linecap="round" />
      {:else if app.id === "messages"}
        <path d="M27 24h21a7 7 0 0 1 7 7v11a7 7 0 0 1-7 7h-1v6l-7-6H27a7 7 0 0 1-7-7V31a7 7 0 0 1 7-7z" fill="#083f96" fill-opacity=".55" />
        <path d="M16 11h25a7 7 0 0 1 7 7v13a7 7 0 0 1-7 7H25l-8 7v-7h-1a7 7 0 0 1-7-7V18a7 7 0 0 1 7-7z" fill="#fff" />
        <path d="M18 21h21M18 28.5h13" stroke="#1c86e6" stroke-width="3" stroke-linecap="round" />
      {:else if app.id === "contacts"}
        <circle cx="32" cy="25" r="9.5" fill="#7a7267" /><path d="M13 54c1.5-12 9-17 19-17s17.5 5 19 17z" fill="#7a7267" />
      {:else if app.id === "feed"}
        <path d="M32 11a21 21 0 1 1-9.500 39.700L13 53l2.600-8.600A21 21 0 0 1 32 11z" fill="#fff" />
        <g fill="none" stroke="#ee6a22" stroke-width="2.700" stroke-linecap="round"><ellipse cx="32" cy="32" rx="7.500" ry="14.500" /><path d="M32 17.500v29M17.500 32h29M20.300 24.200h23.400M20.300 39.800h23.400" /></g>
      {:else if app.id === "photos"}
        <clipPath id="photo-cut"><rect x="9" y="12" width="46" height="40" rx="7" /></clipPath>
        <g clip-path="url(#photo-cut)">
          <rect x="9" y="12" width="46" height="40" fill="#ff9d6c" /><rect x="9" y="12" width="46" height="13" fill="#7a78d8" />
          <circle cx="40" cy="28" r="7" fill="#fff0b8" /><path d="M4 54 22 30l12 15 8-8 18 18z" fill="#3a3f86" /><path d="M-2 56 16 40l22 16z" fill="#1fa9a0" />
        </g>
      {:else if app.id === "camera"}
        <path d="M13 20h9l4-6h12l4 6h9a4 4 0 0 1 4 4v22a4 4 0 0 1-4 4H13a4 4 0 0 1-4-4V24a4 4 0 0 1 4-4z" fill="#2b303b" />
        <circle cx="32" cy="34.500" r="11.500" fill="#0c0e13" /><circle cx="32" cy="34.500" r="8" fill="#1a5f8c" /><circle cx="32" cy="34.500" r="4.200" fill="#0b2c47" /><circle cx="29.200" cy="31.600" r="1.900" fill="#bfe6ff" />
        <circle cx="48" cy="27" r="2.300" fill="#ffc65c" />
      {:else if app.id === "music"}
        <circle cx="37" cy="32" r="19" fill="#23131b" /><g fill="none" stroke="#fff" stroke-opacity=".2" stroke-width="1.2"><circle cx="37" cy="32" r="15" /><circle cx="37" cy="32" r="11.500" /></g><circle cx="37" cy="32" r="6" fill="#ffd3a8" />
        <rect x="9" y="13" width="30" height="38" rx="5" fill="#fff" />
        <path d="M19.500 41.500V25l12-2.600v15.800" fill="none" stroke="#c2255c" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" /><circle cx="16.500" cy="41.500" r="3.700" fill="#c2255c" /><circle cx="28.500" cy="38.500" r="3.700" fill="#c2255c" />
      {:else if app.id === "clock"}
        <circle cx="32" cy="32" r="23" fill="#fbfbfc" />
        <path d="M32 12.5v4M32 47.5v4M12.5 32h4M47.5 32h4" stroke="#23262c" stroke-width="2.6" stroke-linecap="round" />
        <path d="M32 32V20.5" transform="rotate({hour} 32 32)" stroke="#15171b" stroke-width="4" stroke-linecap="round" />
        <path d="M32 32V16" transform="rotate({minute} 32 32)" stroke="#15171b" stroke-width="2.8" stroke-linecap="round" />
        <path d="M32 36V14.5" transform="rotate(200 32 32)" stroke="#0aaffb" stroke-width="1.6" /><circle cx="32" cy="32" r="2.4" fill="#0aaffb" />
      {:else if app.id === "bank"}
        <path d={rosette("bank", 25)} transform="translate(7 7)" fill="none" stroke="#9fe0c8" stroke-width=".9" stroke-opacity=".85" />
        <circle cx="32" cy="32" r="11.5" fill="#f4e3b2" /><circle cx="32" cy="32" r="8.6" fill="none" stroke="#b98f3a" stroke-width="1.3" />
        <path d="M28.300 34.800 32 27.500l3.700 7.300zM27.800 36.800h8.400" fill="#8a6420" stroke="#8a6420" stroke-width="1.300" stroke-linejoin="round" stroke-linecap="round" />
      {:else if app.id === "bills"}
        <path d="M17 11h30v42l-5-4-5 4-5-4-5 4-5-4-5 4z" fill="#0b1630" fill-opacity=".4" transform="translate(2 2.500)" /><path d="M17 11h30v42l-5-4-5 4-5-4-5 4-5-4-5 4z" fill="#fff" />
        <path d="M22.500 19h13M22.500 26h19M22.500 32h19" stroke="#a9b6cc" stroke-width="2.600" stroke-linecap="round" />
        <g transform="rotate(-14 37 41)" fill="none" stroke="#0a94ee" stroke-width="2"><rect x="27" y="36" width="20" height="10" rx="2.500" /><path d="M32 41h10" stroke-linecap="round" /></g>
      {:else if app.id === "calendar"}
        <text x="32" y="20.5" text-anchor="middle" fill="#0a8be4" font-size="12.5" font-weight="600">{weekday}</text>
        <text x="32" y="51" text-anchor="middle" fill="#1b1e26" font-size="34" font-weight="500" letter-spacing="-1">{now.getDate()}</text>
      {:else if app.id === "weather"}
        <circle cx="24" cy="25" r="11" fill="#ffd650" /><path d="M21 48a9.5 9.5 0 0 1-.5-19 13 13 0 0 1 24.5 3 8.2 8.2 0 0 1-1 16z" fill="#fff" />
      {:else if app.id === "notes"}
        <path d="M14 20h36M14 29h36M14 38h22" stroke="#d3c49b" stroke-width="2.6" stroke-linecap="round" /><path d="m33 50 3-9 16-16 6 6-16 16z" fill="#f6a81b" /><path d="m33 50 3-9 6 6z" fill="#3a3326" />
      {:else if app.id === "calculator"}
        <rect x="13" y="11" width="38" height="12" rx="3.5" fill="#cfe3d6" />
        <g fill="#8b919e"><circle cx="18" cy="32" r="4.5" /><circle cx="32" cy="32" r="4.5" /><circle cx="18" cy="46" r="4.5" /><circle cx="32" cy="46" r="4.5" /></g>
        <rect x="41.5" y="27.5" width="9" height="23" rx="4.5" fill="#0aaffb" />
      {:else if app.id === "store"}
        <g fill="#fff"><rect x="13" y="13" width="16" height="16" rx="5" /><rect x="35" y="13" width="16" height="16" rx="5" /><rect x="13" y="35" width="16" height="16" rx="5" /></g>
        <path d="M43 35.5v15M35.5 43h15" stroke="#fff" stroke-width="5" stroke-linecap="round" />
      {:else if app.id === "settings"}
        <path d="M13 21h38M13 32h38M13 43h38" stroke="#3c424e" stroke-width="4" stroke-linecap="round" />
        <g fill="#fff" stroke="#3c424e" stroke-width="3"><circle cx="40" cy="21" r="5.5" /><circle cx="23" cy="32" r="5.5" /><circle cx="36" cy="43" r="5.5" /></g>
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
  text {
    font-family: var(--head);
  }
  b {
    font-family: var(--head);
    font-weight: 600;
    line-height: 1;
  }
</style>
