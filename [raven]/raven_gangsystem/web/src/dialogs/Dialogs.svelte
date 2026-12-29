<script>
  import CarConfirm from "./CarConfirm.svelte";
  import CarPut from "./CarPut.svelte";
  import CarRules from "./CarRules.svelte";
  import CarUnlock from "./CarUnlock.svelte";
  import Confirm from "./Confirm.svelte";
  import Contract from "./Contract.svelte";
  import EndStory from "./EndStory.svelte";
  import Form from "./Form.svelte";
  import Goods from "./Goods.svelte";
  import Notice from "./Notice.svelte";
  import Past from "./Past.svelte";
  import People from "./People.svelte";
  import Protect from "./Protect.svelte";
  import RankPoints from "./RankPoints.svelte";
  import RankPrizes from "./RankPrizes.svelte";
  import RankReset from "./RankReset.svelte";
  import RankReward from "./RankReward.svelte";
  import Results from "./Results.svelte";
  import { app } from "../lib/store.svelte.js";
  import { fade, rise } from "../lib/motion.js";

  const KINDS = {
    invite: People,
    add: People,
    create: Form,
    edit: Form,
    notice: Notice,
    past: Past,
    protect: Protect,
    contract: Contract,
    story: EndStory,
    results: Results,
    car_put: CarPut,
    car_rules: CarRules,
    car_unlock: CarUnlock,
    car_back: CarConfirm,
    car_lock: CarConfirm,
    shop_buy: Goods,
    ticket_trade: Goods,
    welfare_take: Goods,
    rank_points: RankPoints,
    rank_reset: RankReset,
    rank_prizes: RankPrizes,
    rank_reward: RankReward,
    kick: Confirm,
    lead: Confirm,
    leave: Confirm,
    disband: Confirm,
  };

  const Kind = $derived(app.dialog && KINDS[app.dialog.kind]);
  const big = $derived([Form, Contract].includes(Kind));
  const wide = $derived([RankPrizes, RankReward].includes(Kind));
</script>

{#if Kind}
  <div class="scrim" transition:fade onmousedown={(e) => e.target === e.currentTarget && app.back()}>
    {#key app.dialog}
      <div class="dialog r-win r-cap" class:big class:wide role="dialog" in:rise>
        <Kind dialog={app.dialog} />
      </div>
    {/key}
  </div>
{/if}
