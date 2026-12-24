<script>
  import Row from "../Row.svelte";
  import Sheet from "../Sheet.svelte";
  import { account, bank, money, nameOf } from "../../lib/bank.svelte.js";
  import { phone } from "../../lib/phone.svelte.js";
  let { title, at = null, onpick, onclose } = $props();
</script>

<Sheet {title} {onclose}>
  <div class="group">
    {#each bank.accounts as a (a.number)}<Row label={nameOf(a)} text={account(a.number)} value={phone.settings.cover || a.balance === null ? "" : money(a.balance)} check={a.number === at} onclick={() => { onclose(); onpick(a.number); }}>{#snippet lead()}<i class="chip" style:--c={a.color}></i>{/snippet}</Row>{/each}
  </div>
</Sheet>

<style>
  .chip {
    width: 42px;
    height: 28px;
    border-radius: 7px;
    background: linear-gradient(160deg, rgba(255, 255, 255, 0.3), transparent 60%), linear-gradient(rgba(6, 10, 20, 0.2), rgba(6, 10, 20, 0.4)), var(--c);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.35);
  }
</style>
