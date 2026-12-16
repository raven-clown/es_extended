<script>
  import { untrack } from "svelte";
  import VehicleArt from "./VehicleArt.svelte";

  let { sources, kind = "sedan", onsettle } = $props();

  let attempt = $state(0);
  let loaded = $state(false);
  let settled = false;

  const key = $derived(sources.join("|"));
  const failed = $derived(attempt >= sources.length);
  const src = $derived(failed ? null : sources[attempt]);

  $effect(() => {
    key;
    attempt = 0;
    loaded = false;
    settled = false;
    if (key === "") untrack(settle);
  });

  function settle() {
    if (settled) return;
    settled = true;
    onsettle?.();
  }

  function onload() {
    loaded = true;
    settle();
  }

  function onerror() {
    attempt++;
    if (attempt >= sources.length) settle();
  }
</script>

<div class="car-img" class:failed>
  <div class="car-ph" class:hide={loaded && !failed}>
    <VehicleArt {kind} />
  </div>
  {#if src}
    {#key src}
      <img {src} alt="" loading="lazy" decoding="async" class:on={loaded} {onload} {onerror} />
    {/key}
  {/if}
</div>
