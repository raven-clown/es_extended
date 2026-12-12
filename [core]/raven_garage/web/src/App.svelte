<script>
  import { onMount } from "svelte";
  import VehicleCard from "./components/VehicleCard.svelte";
  import { fetchNui, onNuiMessage, inGame } from "./lib/nui.js";
  import { sortVehicles, matches, actionsFor } from "./lib/vehicles.js";
  import { mockOpen, mockLocale } from "./lib/mock.js";

  let shown = $state(false);
  let kind = $state("garage");
  let title = $state("");
  let vehicles = $state([]);
  let options = $state({});
  let images = $state({});
  let t = $state(mockLocale);
  let query = $state("");
  let selected = $state(null);
  let busy = $state(null);

  const list = $derived(sortVehicles(vehicles.filter((v) => matches(v, query)), kind));
  const counts = $derived({
    total: vehicles.length,
    ready: vehicles.filter((v) => (kind === "pound" ? v.state === "out" || v.state === "impounded" : v.state === "here")).length,
  });

  function open(msg) {
    t = msg.locale || t;
    images = msg.images || {};
    kind = msg.data.kind;
    title = msg.data.title;
    vehicles = msg.data.vehicles || [];
    options = msg.data.options || {};
    query = "";
    selected = null;
    busy = null;
    shown = true;
  }

  function close(tell = true) {
    if (!shown) return;
    shown = false;
    selected = null;
    if (tell) fetchNui("close");
  }

  function select(v) {
    selected = selected === v.plate ? null : v.plate;
  }

  function run(v, action, value) {
    if (busy) return;
    busy = v.plate;
    fetchNui("action", { action, plate: v.plate, value });
    if (!inGame) setTimeout(() => (busy = null), 400);
  }

  onMount(() => {
    const off = onNuiMessage((msg) => {
      if (msg.action === "open") open(msg);
      else if (msg.action === "update") {
        vehicles = msg.vehicles || [];
        if (msg.options) options = msg.options;
        busy = null;
      } else if (msg.action === "close") close(false);
    });
    if (!inGame) open(mockOpen());
    return off;
  });

  function keydown(e) {
    if (e.key === "Escape" && shown) close();
  }
</script>

<svelte:window onkeydown={keydown} />

<div class="garage" class:shown>
  <header>
    <div class="badge">
      <iconify-icon icon={kind === "pound" ? "mdi:tow-truck" : "mdi:garage-variant"}></iconify-icon>
    </div>
    <div class="heading">
      <div class="title">{title}</div>
      <div class="sub">{counts.ready} / {counts.total}</div>
    </div>
    <button class="close" onclick={() => close()}>
      <iconify-icon icon="mdi:close"></iconify-icon>
    </button>
  </header>

  <label class="search">
    <iconify-icon icon="mdi:magnify"></iconify-icon>
    <input placeholder={t.search} bind:value={query} />
  </label>

  <div class="list">
    {#each list as v (v.plate)}
      <VehicleCard
        {v}
        {t}
        {images}
        selected={selected === v.plate}
        busy={busy === v.plate}
        actions={actionsFor(v, kind, options)}
        onselect={select}
        onaction={(veh, a) => run(veh, a.id)}
        onrename={(veh, name) => run(veh, "rename", name)}
      />
    {:else}
      <div class="empty">
        <iconify-icon icon="mdi:car-off"></iconify-icon>
        <span>{t.empty}</span>
      </div>
    {/each}
  </div>
</div>
