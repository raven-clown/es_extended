<script>
  import Face from "./Face.svelte";
  import Icon from "./Icon.svelte";
  import { bank, money, t } from "../lib/bank.svelte.js";
  import { clock, hide } from "../lib/format.js";
  import { sides } from "../lib/slip.js";

  let { slip } = $props();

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
</script>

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

<style>
  .paper {
    --cut: calc(9 * var(--u));
    height: 100%;
    display: grid;
    align-content: start;
    justify-items: center;
    padding: calc(24 * var(--u)) calc(20 * var(--u)) calc(28 * var(--u));
    border-radius: calc(20 * var(--u)) calc(20 * var(--u)) 0 0;
    background: radial-gradient(calc(300 * var(--u)) calc(170 * var(--u)) at 50% 0, var(--wash), transparent 72%), linear-gradient(180deg, #1a202d, #10141d);
    box-shadow: inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.16);
    -webkit-mask: radial-gradient(circle at 50% 100%, transparent calc(var(--cut) * 0.62), #000 calc(var(--cut) * 0.66)) 0 0 / calc(var(--cut) * 2) 100%;
    mask: radial-gradient(circle at 50% 100%, transparent calc(var(--cut) * 0.62), #000 calc(var(--cut) * 0.66)) 0 0 / calc(var(--cut) * 2) 100%;
  }
  .ok {
    width: calc(46 * var(--u));
    height: calc(46 * var(--u));
    display: grid;
    place-items: center;
    border-radius: 50%;
    background: radial-gradient(circle at 50% 0, #1b202c, #05070c 75%);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent), 0 0 calc(15 * var(--u)) rgba(var(--accent-rgb), 0.36);
    color: var(--lit);
  }
  .ok.into {
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) rgba(var(--ok-rgb), 0.8), 0 0 calc(15 * var(--u)) rgba(var(--ok-rgb), 0.34);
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
</style>
