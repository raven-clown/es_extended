<script>
  import Pile from "./Pile.svelte";
  import { go, shop, w } from "../../lib/shop.svelte.js";
  import { num } from "../../lib/format.js";
</script>

<div class="paid" role="status">
  <Pile level={5} size={420} />
  <h2>{shop.paid.points > 0 ? `+${num(shop.paid.points)}` : w("paid")}</h2>
  <p>{w("paid_hint")}</p>
  <button type="button" class="r-go" onclick={() => ((shop.paid = null), go("front"))}>{w("back")}</button>
</div>

<style>
  .paid {
    height: 100%;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    background: radial-gradient(closest-side, rgba(var(--accent-rgb), 0.24), transparent);
  }
  h2 {
    margin: calc(26 * var(--u)) 0 0;
    font-family: var(--font-head);
    font-size: calc(76 * var(--u));
    font-weight: 600;
    line-height: 1.1;
  }
  p {
    margin: calc(8 * var(--u)) 0 calc(30 * var(--u));
    font-size: calc(18 * var(--u));
    color: var(--text-2);
  }
  button {
    height: calc(54 * var(--u));
    padding: 0 calc(40 * var(--u));
    font-size: calc(18 * var(--u));
  }
</style>
