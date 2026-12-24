<script>
  import Icon from "../components/Icon.svelte";
  import { phone, t } from "../lib/phone.svelte.js";
  import { groupDigits, press, reckon } from "../lib/rules.js";

  let { active } = $props();
  let parts = $state([]);
  let done = $state(null);
  let past = $state([]);
  const KEYS = ["clear", "sign", "%", "÷", "7", "8", "9", "×", "4", "5", "6", "-", "1", "2", "3", "+", "0", ".", "="];
  const show = (list) => list.map((p) => (/\d/.test(p) ? groupDigits(p) : ` ${p} `)).join("");
  const line = $derived(show(parts) || "0");
  const early = $derived(parts.length > 2 ? reckon(parts) : null);
  const size = $derived(Math.max(30, Math.min(74, 640 / Math.max(8, line.length))));
  const finish = $derived(phone.cfg.finishes.find((f) => f.name === phone.settings.finish));

  function hit(key) {
    if (key === "clear") {
      parts = [];
      done = null;
      return;
    }
    if (key === "=") {
      if (parts.length < 3) return;
      const value = reckon(parts);
      done = show(parts);
      if (value === null) {
        parts = [];
        done = t("calc_error");
        return;
      }
      past = [{ text: done, value }, ...past].slice(0, 20);
      parts = [String(value)];
      return;
    }
    // A digit after a result starts anew
    if (done !== null && /[\d.]/.test(key)) parts = [];
    done = null;
    parts = press(parts, key);
  }
  function key(e) {
    if (!active || !phone.shown || phone.panel || phone.locked) return;
    const k = { "*": "×", "/": "÷", Enter: "=", Backspace: "back", Delete: "clear", ",": "." }[e.key] || e.key;
    if (/^[\d.+\-×÷%=]$/.test(k) || k === "back" || k === "clear") {
      e.preventDefault();
      hit(k);
    }
  }
</script>

<svelte:window onkeydown={key} />

<div class="calc" style:--edge={finish.edge} style:--light={finish.light} style:--dark={finish.dark}>
  <div class="paper">
    {#each past as row, i (past.length - i)}<button onclick={() => { parts = [String(row.value)]; done = row.text; }}><span class="cut">{row.text}</span><b>{groupDigits(row.value)}</b></button>{/each}
  </div>
  <div class="now">
    <small class="cut">{done ?? (early === null ? "" : groupDigits(early))}</small>
    <strong style:font-size="{size}px">{line}</strong>
    <button class="rnd" onclick={() => hit("back")} aria-label={t("delete")}><Icon name="back" size={22} width={2} /></button>
  </div>
  <div class="keys">
    {#each KEYS as k (k)}
      <button class:op={"÷×-+".includes(k)} class:fn={["clear", "sign", "%"].includes(k)} class:is={k === "="} class:zero={k === "0"} onclick={() => hit(k)}>{k === "clear" ? "C" : k === "sign" ? "±" : k === "-" ? "−" : k}</button>
    {/each}
  </div>
</div>

<style>
  .calc {
    position: absolute;
    inset: 0;
    display: flex;
    flex-direction: column;
    padding: 60px 18px 42px;
    background: var(--bg);
  }
  .paper {
    flex: 1;
    min-height: 0;
    display: flex;
    flex-direction: column-reverse;
    overflow: hidden auto;
    -webkit-mask: linear-gradient(transparent, #000 50px);
    mask: linear-gradient(transparent, #000 50px);
  }
  .paper button {
    flex: none;
    display: flex;
    justify-content: flex-end;
    gap: 12px;
    padding: 5px 8px;
    font: 500 17px/1.5 var(--head);
    color: var(--tx3);
  }
  .paper b {
    font-weight: 600;
    color: var(--tx2);
  }
  .paper button:hover b {
    color: var(--tx);
  }
  .now {
    position: relative;
    display: grid;
    align-content: end;
    height: 158px;
    padding: 0 8px 18px 44px;
    text-align: right;
  }
  small {
    min-height: 30px;
    font: 500 20px/30px var(--head);
    color: var(--tx2);
  }
  strong {
    font-weight: 600;
    font-family: var(--head);
    line-height: 1.2;
    letter-spacing: -1px;
    white-space: nowrap;
  }
  .now button {
    position: absolute;
    left: 0;
    bottom: 24px;
    width: 42px;
    height: 42px;
    color: var(--tx2);
  }
  .keys {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 11px;
  }
  .keys button {
    height: 80px;
    border-radius: 21px;
    text-align: center;
    font: 500 31px var(--head);
    background: var(--card);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.1), inset 0 -4px 0 rgba(0, 0, 0, 0.2), 0 9px 14px -10px rgba(0, 0, 0, 0.8);
    transition: transform var(--dur-fast) var(--ease), box-shadow var(--dur-fast) var(--ease);
  }
  :global(.light) .keys button {
    box-shadow: inset 0 1px 0 #fff, inset 0 -4px 0 rgba(20, 30, 60, 0.07), 0 9px 14px -10px rgba(20, 30, 60, 0.4);
  }
  .keys button:active {
    transform: translateY(3px);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.08), inset 0 -1px 0 rgba(0, 0, 0, 0.2);
  }
  .keys .fn {
    font-size: 25px;
    background: var(--card2);
  }
  .keys .op {
    color: #fff;
    background: linear-gradient(var(--edge), var(--dark));
  }
  .keys .is {
    color: #fff;
    background: linear-gradient(#36bcff, #0a90ec);
  }
  .zero {
    grid-column: span 2;
  }
</style>
