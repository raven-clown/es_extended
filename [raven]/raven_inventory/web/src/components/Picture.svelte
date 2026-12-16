<script>
  import Icon from "./Icon.svelte";

  let { src = null, srcs = null, label = "", glyph = null, fit = "contain" } = $props();

  const list = $derived((srcs && srcs.length ? srcs : src ? [src] : []).filter(Boolean));
  const sig = $derived(list.join("|"));
  const initial = $derived((Array.from(String(label || "").trim())[0] || "?").toUpperCase());

  let index = $state(0);
  let loaded = $state(false);

  $effect.pre(() => {
    sig;
    index = 0;
    loaded = false;
  });

  const current = $derived(list[index]);

  function failed() {
    loaded = false;
    index += 1;
  }

  function ready(node) {
    if (node.complete && node.naturalWidth > 0) loaded = true;
  }
</script>

<div class="pic">
  {#if current}
    {#key current}
      <img
        src={current}
        alt=""
        loading="lazy"
        decoding="async"
        draggable="false"
        class:loaded
        style="object-fit:{fit}"
        onload={() => (loaded = true)}
        onerror={failed}
        use:ready
      />
    {/key}
  {:else}
    <div class="ph">
      {#if glyph}<Icon name={glyph} />{:else}<span>{initial}</span>{/if}
    </div>
  {/if}
</div>

<style>
  .pic {
    position: relative;
    width: 100%;
    height: 100%;
    display: flex;
    align-items: center;
    justify-content: center;
  }
  img {
    width: 100%;
    height: 100%;
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
    filter: drop-shadow(0 calc(4 * var(--u)) calc(6 * var(--u)) rgba(0, 0, 0, 0.45));
  }
  img.loaded {
    opacity: 1;
  }
  .ph {
    width: auto;
    height: 78%;
    max-width: min(78%, calc(64 * var(--u)));
    max-height: calc(64 * var(--u));
    aspect-ratio: 1;
    display: flex;
    align-items: center;
    justify-content: center;
    border-radius: 50%;
    background: radial-gradient(circle at 50% 40%, rgba(255, 255, 255, 0.06) 0%, rgba(255, 255, 255, 0) 70%);
    color: var(--faint);
    animation: ph-in var(--dur) var(--ease) both;
  }
  .ph span {
    font-family: var(--font-head);
    font-weight: 600;
    font-size: calc(24 * var(--u));
    line-height: 1;
    color: var(--muted);
  }
  .ph :global(.icon) {
    width: 46%;
    height: 46%;
  }
  @keyframes ph-in {
    from {
      opacity: 0;
    }
  }
  @media (prefers-reduced-motion: reduce) {
    img {
      transition: none;
    }
    .ph {
      animation: none;
    }
  }
</style>
