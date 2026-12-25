<script>
  import Badge from "./Badge.svelte";

  // One field of a gang as it is or as it would be. A colour and a shape can only be seen without the logo
  let { gang, field, value, size = 46 } = $props();

  const words = $derived(field === "name" || field === "tag");
  const look = $derived({ ...gang, logo: "", [field]: value });
</script>

{#if words}<strong class="cut">{value}</strong>{:else if field === "color"}<span class="tone"><Badge gang={look} {size} /><span class="code muted">#{value.toUpperCase()}</span></span>{:else}<Badge gang={look} {size} />{/if}

<style>
  .tone {
    display: flex;
    align-items: center;
    gap: 0.8rem;
  }

  .code {
    font: 500 1.4rem/1.4 var(--font-ui);
  }

  strong {
    font: 600 1.7rem/1.4 var(--font-ui);
  }
</style>
