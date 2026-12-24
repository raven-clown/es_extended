<script>
  import { box } from "../../lib/draw.js";
  import Key from "../Key.svelte";
  import Progress from "../Progress.svelte";

  let { view } = $props();
  const uid = $props.id();

  // Tanks on one pipe, each with a valve
  const TANK = "M-46 172Q-46 132 -14 124V104H14V124Q46 132 46 172V286Q46 302 30 302H-30Q-46 302 -46 286Z";
  const DEEP = 178;
  const gap = $derived(Math.min(130, 520 / view.tanks.length));
  const size = $derived(Math.min(1, gap / 112));
  const x = (i) => 300 + (i - (view.tanks.length - 1) / 2) * gap;
  const levelOf = (fill) => (fill > 0.85 ? "high" : fill > 0.65 ? "warm" : "");
</script>

<svg class="art" viewBox="0 0 600 400" aria-hidden="true">
  <ellipse class="floor" cx="300" cy="314" rx="290" ry="38" />
  <path class="b" d={box(28, 58, 544, 20, 6)} />
  <clipPath id="{uid}-tank"><path d={TANK} /></clipPath>
  {#each view.tanks as tank, i (tank.key)}
    <g class="tank {levelOf(tank.fill)}" class:bad={view.bad === i && (view.mark === "miss" || view.phase === "over")} transform="translate({x(i)} 68) scale({size} 1) translate(0 -68)">
      <path class="b" d={box(-9, 76, 18, 12)} /><path class="b" d={TANK} />
      <g clip-path="url(#{uid}-tank)"><g transform="translate(0 {302 - tank.fill * DEEP})"><rect class="level" x="-50" width="100" height="200" /><path class="top" d="M-50 0H50" /></g></g>
      <path class="l shell" d={TANK} /><path class="l lit" d="M22 {302 - view.low * DEEP}h22" />
      <g class="valve" class:open={view.held.includes(tank.key)}><path class="b" d={box(-20, 84, 40, 22, 5)} /></g>
    </g>
  {/each}
</svg>
{#each view.tanks as tank, i (tank.key)}
  <Key x={x(i)} y={326} key={tank.key} down={view.held.includes(tank.key)} now={tank.fill > 0.65} />
{/each}
<Progress x={300} y={358} w={160} side="center" value={view.done} />
