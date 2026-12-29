<script>
  import { bank, send, t } from "../../lib/bank.svelte.js";
  import { dissolve } from "../../lib/motion.js";

  let { account, say } = $props();

  let open = $state(false);
  let first = $state("");
  let again = $state("");

  const most = $derived(bank.features.pin.digits);
  const has = $derived(account.lock === "has");
  const other = $derived(again.length >= most && first !== again);
  const ready = $derived(!bank.busy && first.length === most && first === again);

  $effect(() => {
    void account.number;
    open = false;
    first = again = "";
  });

  function reach(node) {
    node.scrollIntoView({ block: "end", behavior: matchMedia("(prefers-reduced-motion: reduce)").matches ? "auto" : "smooth" });
  }

  const type = (e) => (e.currentTarget.value = e.currentTarget.value.replace(/\D/g, "").slice(0, most));

  async function save(code) {
    const answer = await send("code", { number: account.number, code });
    if (answer.ok) {
      open = false;
      first = again = "";
    }
    say(answer);
  }

  function onkey(e) {
    if (e.key !== "Enter") return;
    e.preventDefault();
    if (ready) save(first);
  }
</script>

<div class="pin">
  <div class="line">
    <span>{t("pin")}<em class:note={open && other} role="status">{t(open && other ? "pin_other" : has ? "pin_set" : "pin_unset")}</em></span>
    <button type="button" class="act" onclick={() => ((open = !open), (first = again = ""))}>{t(open ? "back" : "pin_new")}</button>
  </div>
  {#if open}
    <div class="new" use:reach in:dissolve>
      <input class="field" type="password" inputmode="numeric" autocomplete="new-password" placeholder={t("pin_new")} aria-label={t("pin_new")} value={first} oninput={(e) => (first = type(e))} onkeydown={onkey} />
      <input class="field" class:wrong={other} type="password" inputmode="numeric" autocomplete="new-password" placeholder={t("pin_again")} aria-label={t("pin_again")} value={again} oninput={(e) => (again = type(e))} onkeydown={onkey} />
      <div class="two">
        {#if has && !bank.features.pin.must}<button type="button" class="act" disabled={bank.busy} onclick={() => save("")}>{t("pin_remove")}</button>{/if}
        <button type="button" class="act on" disabled={!ready} onclick={() => save(first)}>{t("pin_save")}</button>
      </div>
    </div>
  {/if}
</div>

<style>
  .pin,
  .new {
    display: grid;
    gap: calc(8 * var(--u));
  }
  .new {
    scroll-margin-bottom: calc(48 * var(--u));
  }
  .line {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(10 * var(--u));
  }
  .line span {
    font-size: calc(13 * var(--u));
    line-height: 1.5;
  }
  .line em {
    display: block;
    font-style: normal;
    font-size: calc(12 * var(--u));
    color: var(--muted);
  }
  .act {
    height: calc(34 * var(--u));
    padding: 0 calc(13 * var(--u));
    font-size: calc(12.5 * var(--u));
  }
  .field {
    height: calc(38 * var(--u));
  }
  .wrong {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(var(--red-rgb), 0.5);
  }
  .line .note {
    color: #ff9c9c;
  }
  .two {
    display: flex;
    gap: calc(8 * var(--u));
  }
  .two .act {
    flex: 1 1 0;
  }
  .two .on:not(:disabled) {
    background: rgba(var(--accent-rgb), 0.24);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
</style>
