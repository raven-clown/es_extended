<script>
  let { url = null, name = "", size = 34, live = null } = $props();
  let broken = $state(null);
  let ready = $state(null);

  const letters = $derived(
    (name || "?")
      .replace(/[^\p{L}\p{N} ]/gu, "")
      .trim()
      .split(/\s+/)
      .slice(0, 2)
      .map((w) => w[0] ?? "")
      .join("")
      .toUpperCase() || "?",
  );
</script>

<span class="avatar" style="width: calc({size} * var(--u)); height: calc({size} * var(--u)); font-size: calc({Math.round(size * 0.36)} * var(--u));">
  {#if url && broken !== url}
    {#if ready !== url}<span style="position: absolute">{letters}</span>{/if}
    <img src={url} alt="" draggable="false" loading="lazy" decoding="async" class:ready={ready === url} onload={() => (ready = url)} onerror={() => (broken = url)} />
  {:else}
    {letters}
  {/if}
  {#if live !== null}<i class="live" class:on={live}></i>{/if}
</span>
