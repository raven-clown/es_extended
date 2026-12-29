<script>
  import Cap from "../Cap.svelte";

  let { view } = $props();

  const levelOf = (fill) => (fill > 0.85 ? "high" : fill > 0.65 ? "warm" : "");
</script>

<div class="tanks">
  {#each view.tanks as tank, i (tank.key)}
    <div class="column">
      <div class="field tube {levelOf(tank.fill)}" class:bad={view.bad === i && (view.mark === "miss" || view.phase === "over")}>
        <div class="fill" style="transform:translateY({(1 - tank.fill) * 100}%)"></div>
        <i class="low" style="bottom:{view.low * 100}%"></i>
      </div>
      <Cap key={tank.key} down={view.held.includes(tank.key)} now={tank.fill > 0.85} />
    </div>
  {/each}
</div>
<div class="field thin"><div class="fill" style="transform:translateX({(view.done - 1) * 100}%)"></div></div>
