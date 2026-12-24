<script>
  import { tick } from "svelte";
  import Face from "./Face.svelte";
  import Icon from "./Icon.svelte";
  import { bank, money, t } from "../lib/bank.svelte.js";
  import { clock, hide } from "../lib/format.js";
  import { sides } from "../lib/slip.js";

  let { slip, close } = $props();

  let open = $state(false);
  let leaving = $state(false);
  let button = $state();

  const row = $derived(slip.row);
  const both = $derived(sides(row, { name: slip.account?.name, text: slip.account?.text, color: bank.colors[(slip.account?.color ?? 1) - 1]?.hex }, t("cash")));
  const at = $derived(new Date(row.at * 1000));
  const lines = $derived(
    [
      [t("time"), `${at.getDate()} ${bank.months[at.getMonth()] ?? at.getMonth() + 1} ${at.getFullYear()}, ${clock(at)}`],
      row.fee > 0 && [t("fee"), money(row.fee)],
      row.where && [t("place"), row.where],
      row.who && row.who !== row.person && [t("done_by"), row.who],
      row.note && [t("note"), row.note],
      row.id && [t("slip_number"), String(row.id)],
    ].filter(Boolean),
  );

  $effect(() => {
    tick().then(() => {
      void button?.offsetWidth;
      open = true;
      button?.focus();
    });
  });

  export function shut() {
    if (leaving) return;
    leaving = true;
    open = false;
    setTimeout(close, 150);
  }
</script>

<div class="over t-scrim" class:is-open={open} class:is-closing={leaving} role="presentation" onclick={(e) => e.target === e.currentTarget && shut()}>
  <div class="slip t-modal" class:is-open={open} class:is-closing={leaving} role="dialog" aria-modal="true" aria-label={row.label}>
    <div class="paper">
      <span class="ok" class:into={row.amount >= 0}><Icon name="check" size={22} /></span>
      <h2>{row.label}</h2>
      <strong>{money(Math.abs(row.amount))}</strong>
      <div class="sides">
        {#each [["from", both.from], ["to", both.to]] as [key, side] (key)}
          <div>
            <Face name={side.name} color={side.color} size={34} />
            <span><em>{t(key)}</em><b>{side.name}</b></span>
            {#if side.text}<i>{hide(side.text)}</i>{/if}
          </div>
        {/each}
      </div>
      <hr />
      <dl>
        {#each lines as [name, value] (name)}<div><dt>{name}</dt><dd>{value}</dd></div>{/each}
      </dl>
    </div>
    <button type="button" class="act" bind:this={button} onclick={shut}>{t("close")}</button>
  </div>
</div>

<style>
  .over {
    position: fixed;
    inset: 0;
    z-index: 5;
    display: grid;
    place-items: center;
    background: rgba(5, 8, 14, 0.62);
  }
  .slip {
    width: calc(360 * var(--u));
    display: grid;
    gap: calc(12 * var(--u));
  }
  .paper {
    --cut: calc(9 * var(--u));
    display: grid;
    justify-items: center;
    padding: calc(24 * var(--u)) calc(20 * var(--u)) calc(28 * var(--u));
    border-radius: calc(14 * var(--u)) calc(14 * var(--u)) 0 0;
    background: linear-gradient(180deg, rgba(255, 255, 255, 0.075), rgba(255, 255, 255, 0) 40%), #171d2a;
    -webkit-mask: radial-gradient(circle at 50% 100%, transparent calc(var(--cut) * 0.62), #000 calc(var(--cut) * 0.66)) 0 0 / calc(var(--cut) * 2) 100%;
    mask: radial-gradient(circle at 50% 100%, transparent calc(var(--cut) * 0.62), #000 calc(var(--cut) * 0.66)) 0 0 / calc(var(--cut) * 2) 100%;
  }
  .ok {
    width: calc(46 * var(--u));
    height: calc(46 * var(--u));
    display: grid;
    place-items: center;
    border-radius: 50%;
    background: var(--accent-soft);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--accent-line);
    color: var(--accent);
  }
  .ok.into {
    background: rgba(62, 207, 142, 0.13);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(62, 207, 142, 0.35);
    color: var(--ok);
  }
  h2 {
    margin: calc(10 * var(--u)) 0 0;
    font-family: var(--font-head);
    font-size: calc(14 * var(--u));
    font-weight: 600;
    line-height: 1.6;
    color: var(--text-2);
  }
  strong {
    font-family: var(--font-head);
    font-size: calc(32 * var(--u));
    font-weight: 600;
    line-height: 1.35;
    letter-spacing: -0.015em;
  }
  .sides {
    width: 100%;
    display: grid;
    gap: calc(8 * var(--u));
    margin-top: calc(14 * var(--u));
  }
  .sides div {
    display: flex;
    align-items: center;
    gap: calc(11 * var(--u));
  }
  .sides span:not(:first-child) {
    flex: 1 1 0;
    min-width: 0;
  }
  em,
  .sides b {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    line-height: 1.5;
  }
  em {
    font-style: normal;
    font-size: calc(12 * var(--u));
    color: var(--muted);
  }
  .sides b {
    font-size: calc(14 * var(--u));
    font-weight: 600;
  }
  .sides i {
    font-family: var(--font-head);
    font-style: normal;
    font-size: calc(12.5 * var(--u));
    color: var(--muted);
  }
  hr {
    width: 100%;
    margin: calc(16 * var(--u)) 0 calc(10 * var(--u));
    border: 0;
    border-top: calc(1 * var(--u)) dashed var(--line-strong);
  }
  dl {
    width: 100%;
    margin: 0;
    font-size: calc(13 * var(--u));
  }
  dl div {
    display: flex;
    justify-content: space-between;
    gap: calc(16 * var(--u));
    line-height: 1.5;
    padding: calc(2.5 * var(--u)) 0;
  }
  dt {
    flex-shrink: 0;
    color: var(--muted);
  }
  dd {
    min-width: 0;
    margin: 0;
    text-align: right;
    overflow-wrap: anywhere;
  }
  .act {
    height: calc(44 * var(--u));
    background: #1d2433;
  }
</style>
