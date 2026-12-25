<script>
  import Close from "./Close.svelte";
  import Gangs from "./Gangs.svelte";
  import Icon from "./Icon.svelte";
  import Thing from "./Thing.svelte";
  import { dissolve, fold, pass } from "../lib/motion.js";
  import { more } from "../lib/scroll.js";
  import { thingCount } from "../lib/rules.js";
  import { board, day, month, num } from "../lib/format.js";
  import { gangNow, money, say, send, t, toneNow, ui } from "../lib/ui.svelte.js";

  let { close } = $props();

  const gang = $derived(gangNow());
  const tone = $derived(toneNow());
  // 0 is the player, with what they won without a gang
  const alone = $derived(gang.id === 0);
  const rows = $derived(ui.page ?? []);

  let trouble = $state({ id: null, text: "", waits: false });
  let asked = $state(null);

  const title = (thing) => [thingCount(thing, money, num), thing.label ?? thing.name].filter(Boolean).join(" ");
  const where = (row) => [board(row.board, t("reward_citizens")), row.place ? say("reward_place", row.place) : "", month(row.month, ui.months)].filter(Boolean).join(", ");

  async function take(row) {
    if (ui.busy) return;
    asked = row.id;
    trouble = { id: null, text: "", waits: false };
    const answer = await send("reward", { id: row.id });
    asked = null;
    if (!answer.ok && answer.text) trouble = { id: row.id, text: answer.text, waits: answer.waits === true };
  }
</script>

<section>
  <header>
    <Gangs size={56} line={ui.title} />
    <Close {close} />
  </header>

  {#key gang.id}
    <div class="stack fade" style="--tone:{tone}" use:more in:pass={{ way: 1 }} out:dissolve={{ duration: 100 }}>
      {#each rows as row (row.id)}
        <article out:fold>
          <div class="body">
            <span class="picture" class:car={row.thing.kind === "vehicle"}><Thing thing={row.thing} /></span>
            <div class="words">
              <h2>{title(row.thing)}</h2>
              {#if row.why}<p class="why">{row.why}</p>{/if}
              {#if trouble.id === row.id}
                <p class="trouble" class:waits={trouble.waits} in:dissolve={{ duration: 250 }}>{trouble.text}</p>
              {:else}
                {#if where(row)}<p class="cut">{where(row)}</p>{/if}
                {#if row.thing.kind === "vehicle"}
                  <p>{t(alone ? "to_buyer_hint" : "reward_gang_car")}</p>
                {:else if row.till}
                  <p>{say("reward_till", day(row.till, ui.months))}</p>
                {/if}
              {/if}
            </div>
          </div>
          <button type="button" class:asked={asked === row.id} disabled={!gang.may} onclick={() => take(row)}>{t("reward_take")}</button>
        </article>
      {:else}
        <div class="none">
          <Icon name="ticket" size={34} />
          <b>{t("rewards_none")}</b>
          <p>{t(alone ? "rewards_hint_own" : "rewards_hint")}</p>
        </div>
      {/each}
    </div>
  {/key}
  {#if rows.length && !gang.may}<p class="right">{t("reward_right")}</p>{/if}
</section>

<style>
  section {
    display: grid;
    grid-template: auto minmax(0, 1fr) auto / minmax(0, 1fr);
    width: calc(500 * var(--u));
    height: calc(900 * var(--u));
  }
  h2,
  p {
    margin: 0;
  }
  header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(12 * var(--u));
    padding: 0 calc(6 * var(--u)) calc(16 * var(--u));
  }
  .stack {
    grid-area: 2 / 1;
    overflow-y: auto;
  }

  /* Two pieces of one card, with half a hole at the top and the bottom where it is torn */
  article {
    --hole: calc(10 * var(--u));
    display: grid;
    grid-template-columns: minmax(0, 1fr) calc(104 * var(--u));
    padding-bottom: calc(12 * var(--u));
  }
  .body,
  button {
    min-height: calc(142 * var(--u));
  }
  .body {
    display: grid;
    grid-template-columns: calc(96 * var(--u)) minmax(0, 1fr);
    align-items: center;
    gap: calc(16 * var(--u));
    padding: calc(14 * var(--u)) calc(18 * var(--u));
    border-radius: calc(12 * var(--u)) 0 0 calc(12 * var(--u));
    background: linear-gradient(100deg, rgba(var(--tone), 0.2), rgba(var(--tone), 0) 62%), rgba(17, 20, 28, 0.92);
    -webkit-mask: radial-gradient(circle at 100% 0, transparent calc(var(--hole) - 0.5px), #000 var(--hole)) top / 100% 51% no-repeat, radial-gradient(circle at 100% 100%, transparent calc(var(--hole) - 0.5px), #000 var(--hole)) bottom / 100% 51% no-repeat;
  }
  .picture {
    width: calc(96 * var(--u));
    height: calc(96 * var(--u));
  }
  .words {
    min-width: 0;
    font-size: calc(14 * var(--u));
    line-height: 1.5;
    color: var(--text-2);
  }
  h2 {
    display: -webkit-box;
    -webkit-box-orient: vertical;
    -webkit-line-clamp: 2;
    overflow: hidden;
    font-family: var(--font-head);
    font-size: calc(20 * var(--u));
    font-weight: 600;
    line-height: 1.35;
    color: var(--text);
  }
  .why {
    display: -webkit-box;
    -webkit-box-orient: vertical;
    -webkit-line-clamp: 2;
    overflow: hidden;
    color: var(--text);
  }
  .trouble {
    color: #ff9b9b;
  }
  .trouble.waits {
    color: var(--warn);
  }
  button {
    position: relative;
    border: 0;
    border-radius: 0 calc(12 * var(--u)) calc(12 * var(--u)) 0;
    background: linear-gradient(rgba(var(--accent-rgb), 0.16), rgba(var(--accent-rgb), 0.16)), rgba(17, 20, 28, 0.92);
    color: var(--accent);
    font-family: var(--font-head);
    font-size: calc(16 * var(--u));
    font-weight: 600;
    cursor: pointer;
    transform-origin: 0 100%;
    transition:
      transform var(--dur) var(--ease),
      opacity var(--dur-fast) var(--ease);
    -webkit-mask: radial-gradient(circle at 0 0, transparent calc(var(--hole) - 0.5px), #000 var(--hole)) top / 100% 51% no-repeat, radial-gradient(circle at 0 100%, transparent calc(var(--hole) - 0.5px), #000 var(--hole)) bottom / 100% 51% no-repeat;
  }
  button::before {
    content: "";
    position: absolute;
    top: calc(16 * var(--u));
    bottom: calc(16 * var(--u));
    left: 0;
    border-left: calc(2 * var(--u)) dashed rgba(var(--accent-rgb), 0.3);
  }
  button:hover:not(:disabled) {
    transform: rotate(1.500deg) translateX(calc(4 * var(--u)));
  }
  button.asked:not(:disabled) {
    transform: rotate(5deg) translateX(calc(12 * var(--u)));
  }
  button:disabled {
    opacity: 0.4;
    cursor: default;
  }
  .none {
    display: grid;
    justify-items: center;
    padding: calc(44 * var(--u)) calc(30 * var(--u));
    border: calc(2 * var(--u)) dashed rgba(255, 255, 255, 0.28);
    border-radius: calc(12 * var(--u));
    background: rgba(12, 15, 23, 0.72);
    font-size: calc(14.5 * var(--u));
    line-height: 1.6;
    text-align: center;
    color: var(--text-2);
  }
  .none b {
    margin-top: calc(12 * var(--u));
    font-family: var(--font-head);
    font-size: calc(19 * var(--u));
    color: var(--text);
  }
  .right {
    grid-row: 3;
    padding-top: calc(8 * var(--u));
    font-size: calc(14.5 * var(--u));
    text-align: center;
    color: var(--text-2);
  }
</style>
