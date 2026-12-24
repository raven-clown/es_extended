<script>
  import { bank, money } from "../../lib/bank.svelte.js";
  let { value } = $props();
</script>

<div class="sum" class:none={!value} class:long={String(value || "").length > 7}><i>{bank.sign}</i>{value ? money(value, "") : "0"}</div>

<style>
  .sum {
    margin-top: 6px;
    text-align: center;
    font: 600 66px / 1.15 var(--head);
    letter-spacing: -2px;
  }
  .sum i {
    margin-right: 3px;
    font-style: normal;
    font-size: 0.55em;
    vertical-align: 0.42em;
    letter-spacing: 0;
    color: var(--tx2);
  }
  .none {
    color: var(--tx3);
  }
  .long {
    font-size: 52px;
    line-height: 76px;
  }
</style>
