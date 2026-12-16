<script>
  import { untrack } from "svelte";
  import Icon from "./Icon.svelte";

  let { sources, initial = "", onsettle } = $props();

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
    if (sources.length === 0) untrack(settle);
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
    <div class="ph-glyph"><Icon name="car" /></div>
    {#if initial}<span class="ph-initial">{initial}</span>{/if}
  </div>
  {#if src}
    {#key src}
      <img {src} alt="" loading="lazy" decoding="async" class:on={loaded} {onload} {onerror} />
    {/key}
  {/if}
</div>
