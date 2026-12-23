<script>
  import Art from "../Art.svelte";
  import Icon from "../Icon.svelte";
  import Mark from "../Mark.svelte";
  import SubtleNumber from "../SubtleNumber.svelte";
  import Front from "./Front.svelte";
  import History from "./History.svelte";
  import Order from "./Order.svelte";
  import Paid from "./Paid.svelte";
  import Shelf from "./Shelf.svelte";
  import Topup from "./Topup.svelte";
  import { go, leave, shop, w } from "../../lib/shop.svelte.js";
  import { t, ui } from "../../lib/state.svelte.js";
  import { dissolve } from "../../lib/motion.js";

  const store = $derived(shop.store);
  const pages = $derived([
    { name: "front", label: w("front"), icon: "home" },
    ...store.sections,
    ...(store.topup ? [{ name: "topup", label: w("topup"), icon: "wallet" }] : []),
    { name: "history", label: w("history"), icon: "clock" },
  ]);
  const section = $derived(store.sections.find((one) => one.name === shop.page));
  const view = $derived(shop.page === "topup" ? (shop.paid ? "paid" : shop.order ? "order" : "topup") : shop.page);
</script>

<div class="store" class:is-open={shop.visible} class:behind={ui.shown && !ui.closing} inert={ui.shown && !ui.closing}>
  <nav>
    <h1>{store.label}</h1>
    {#each pages as page (page.name)}
      <button type="button" class:on={shop.page === page.name} aria-current={shop.page === page.name ? "page" : undefined} onclick={() => go(page.name)}>
        <Mark icon={page.icon ?? "box"} size={24} /><span>{page.label}</span>{#if page.name === "topup" && shop.order}<i></i>{/if}
      </button>
    {/each}
    <div class="purse">
      {#each store.purse as name (name)}
        <span><Art prize={{ kind: "custom", name, label: "" }} size={30} tone="var(--accent)" /><b><SubtleNumber value={shop.numbers.customs[name] ?? 0} /></b><small>{ui.customs[name]?.label ?? name}</small></span>
      {/each}
    </div>
  </nav>

  <main>
    {#key view}
      <div class="page" in:dissolve>
        {#if view === "front"}<Front />
        {:else if section}<Shelf {section} />
        {:else if view === "paid"}<Paid />
        {:else if view === "order"}<Order />
        {:else if view === "topup"}<Topup />
        {:else}<History />{/if}
      </div>
    {/key}
  </main>

  <button type="button" class="shut" onclick={() => leave()} aria-label={t("close")}><kbd>ESC</kbd><Icon name="x" size={14} /></button>
  <div class="say" role="status">
    {#if shop.message}{#key shop.message.serial}<span class={shop.message.kind} in:dissolve>{shop.message.text}</span>{/key}{/if}
  </div>
</div>

<style>
  .store {
    position: fixed;
    inset: 0;
    z-index: 5;
    background: linear-gradient(90deg, rgba(6, 8, 14, 0.97), rgba(8, 11, 18, 0.9) 24%, rgba(8, 11, 18, 0.84));
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .is-open {
    opacity: 1;
  }
  .behind {
    opacity: 0;
    pointer-events: none;
  }
  nav {
    position: absolute;
    left: calc(56 * var(--u));
    top: calc(56 * var(--u));
    bottom: calc(52 * var(--u));
    width: calc(230 * var(--u));
    display: flex;
    flex-direction: column;
    gap: calc(4 * var(--u));
  }
  h1 {
    margin: 0 0 calc(30 * var(--u)) calc(14 * var(--u));
    font-family: var(--font-head);
    font-size: calc(30 * var(--u));
    font-weight: 600;
    line-height: 1.15;
  }
  nav button {
    position: relative;
    display: flex;
    align-items: center;
    gap: calc(14 * var(--u));
    height: calc(52 * var(--u));
    padding: 0 calc(14 * var(--u));
    border: 0;
    border-radius: calc(10 * var(--u));
    background: none;
    color: var(--text-2);
    font-family: var(--font-head);
    font-size: calc(18 * var(--u));
    font-weight: 500;
    text-align: left;
    cursor: pointer;
    transition:
      background-color var(--dur) var(--ease),
      color var(--dur) var(--ease);
  }
  nav button:hover {
    color: var(--text);
  }
  nav .on {
    background: rgba(var(--accent-rgb), 0.16);
    color: var(--text);
  }
  nav .on :global(.icon) {
    color: var(--accent);
  }
  nav i {
    width: calc(8 * var(--u));
    height: calc(8 * var(--u));
    margin-left: auto;
    border-radius: 50%;
    background: var(--accent);
  }
  .purse {
    display: flex;
    flex-direction: column;
    gap: calc(14 * var(--u));
    margin: auto 0 0 calc(12 * var(--u));
  }
  .purse span {
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
  }
  .purse b {
    font-family: var(--font-head);
    font-size: calc(22 * var(--u));
    font-weight: 600;
  }
  .purse small {
    font-size: calc(15 * var(--u));
    color: var(--text-2);
  }
  main {
    position: absolute;
    left: calc(330 * var(--u));
    right: calc(56 * var(--u));
    top: calc(104 * var(--u));
    bottom: calc(76 * var(--u));
  }
  .page {
    position: absolute;
    inset: 0;
  }
  .shut {
    position: absolute;
    right: calc(56 * var(--u));
    top: calc(44 * var(--u));
    display: inline-flex;
    align-items: center;
    gap: calc(8 * var(--u));
    height: calc(36 * var(--u));
    padding: 0 calc(11 * var(--u)) 0 calc(8 * var(--u));
    border: 0;
    border-radius: 999px;
    background: var(--surface-2);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line-strong);
    color: var(--text-2);
    cursor: pointer;
  }
  .shut:hover {
    color: var(--text);
  }
  kbd {
    padding: 0 calc(6 * var(--u));
    border-radius: calc(4 * var(--u));
    background: #0e1118;
    font-family: var(--font-head);
    font-size: calc(10.5 * var(--u));
    font-weight: 600;
    line-height: calc(18 * var(--u));
    color: var(--muted);
  }
  .say {
    position: absolute;
    left: calc(330 * var(--u));
    right: calc(56 * var(--u));
    bottom: calc(28 * var(--u));
    font-size: calc(17 * var(--u));
    text-align: center;
    color: var(--text-2);
  }
  .say .success {
    color: var(--ok);
  }
  .say .error,
  .say .warning {
    color: var(--red);
  }
  @media (prefers-reduced-motion: reduce) {
    .store {
      transition: none;
    }
  }
</style>
