<script>
  import { t } from "../lib/phone.svelte.js";
  // One day as the leaf of a calendar. at is in seconds
  let { at, size = 52 } = $props();
  const d = $derived(new Date(at * 1000));
</script>

<i class="leaf" style:font-size="{size / 52}px"><small>{d.toLocaleDateString(t("date_locale"), { month: "short" })}</small><b>{d.getDate()}</b></i>

<style>
  .leaf {
    flex: none;
    display: grid;
    grid-template-rows: 18em 1fr;
    width: 52em;
    height: 56em;
    border-radius: 13em;
    overflow: hidden;
    text-align: center;
    font-style: normal;
    color: #1b1e26;
    background: linear-gradient(#fff, #e9ecf2);
    box-shadow: 0 8px 14px -8px rgba(0, 0, 0, 0.6), inset 0 0 0 1px rgba(20, 28, 48, 0.08);
  }
  small {
    display: block;
    color: #fff;
    background: linear-gradient(#36bcff, #0a94ee);
  }
  small {
    font: 600 11.5em/1.57 var(--head);
  }
  b {
    font: 600 26em/1.4 var(--head);
  }
</style>
