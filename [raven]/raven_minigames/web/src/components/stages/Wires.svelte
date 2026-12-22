<script>
  import Cap from "../Cap.svelte";
  import Icon from "../Icon.svelte";

  let { view, click } = $props();

  // A sign and a colour each, so nobody needs the colours
  const KINDS = [
    ["bolt", "#f5b545"], ["star", "#3ecf8e"], ["heart", "#ff6b81"], ["water", "#4aa8ff"],
    ["flag", "#b48cff"], ["key", "#ff9f5a"], ["bell", "#5fe0d8"], ["gift", "#e58ad8"],
  ];
  const count = $derived(view.left.length);
  const y = (i) => ((i + 0.5) / count) * 100;
</script>

<div class="wires" style="--n:{count}">
  <div class="ends">
    {#each view.left as kind (kind)}
      <button type="button" tabindex="-1" class="end" class:now={view.at === kind && !view.joined.has(kind)} class:done={view.joined.has(kind)} style="--wire:{KINDS[kind][1]}" onpointerdown={() => click({ side: "left", kind })} aria-label={KINDS[kind][0]}>
        <Icon name={KINDS[kind][0]} />
      </button>
    {/each}
  </div>
  <svg viewBox="0 0 100 100" preserveAspectRatio="none" aria-hidden="true">
    {#each view.left as kind, i (kind)}
      {#if view.joined.has(kind)}
        <path d="M0 {y(i)}C50 {y(i)} 50 {y(view.right.indexOf(kind))} 100 {y(view.right.indexOf(kind))}" stroke={KINDS[kind][1]} />
      {:else}
        <path class:now={view.at === kind} d="M0 {y(i)}H{view.at === kind ? 22 : 10}" stroke={KINDS[kind][1]} />
      {/if}
    {/each}
    {#each view.right as kind, i (kind)}
      {#if !view.joined.has(kind)}<path d="M90 {y(i)}H100" stroke={KINDS[kind][1]} />{/if}
    {/each}
  </svg>
  <div class="ends">
    {#each view.right as kind, i (kind)}
      <div class="socket">
        <button type="button" tabindex="-1" class="end" class:done={view.joined.has(kind)} style="--wire:{KINDS[kind][1]}" onpointerdown={() => click({ side: "right", kind })} aria-label={KINDS[kind][0]}>
          <Icon name={KINDS[kind][0]} />
        </button>
        <Cap key={view.keys[i]} small />
      </div>
    {/each}
  </div>
</div>
