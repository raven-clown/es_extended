import { ui, t, serverNow } from "./state.svelte.js";
import { maxTimes, stateOf } from "./offers.js";
import { fill, span } from "./format.js";

// Amount, button and countdown of the picked offer. Has to be made while a component starts
export function makeDeal(pick, ontrade, ondone = () => {}) {
  let times = $state(1);
  let working = $state(null);
  let flash = $state(false);
  let error = $state("");
  let clock = $state(serverNow());
  let lastId = null;
  let flashTimer = 0;

  const offer = $derived(pick());
  const max = $derived(offer ? maxTimes(offer, ui.view) : 0);
  const state = $derived(offer ? stateOf(offer, ui.view) : "ok");
  const busy = $derived(working !== null && working === offer?.id);
  const can = $derived(!!offer && state === "ok" && max >= 1 && working === null);
  const face = $derived.by(() => {
    if (!offer) return "text|";
    if (busy) return "busy";
    if (flash) return "flash";
    if (state === "locked") return "lock|" + (offer.locked ?? t("locked"));
    if (state === "done") return "text|" + t("done");
    if (state === "sold_out") return "text|" + t("sold_out");
    if (state === "missing" || max < 1) return "text|" + t("not_ready");
    return offer.max > 1 ? "count|" + t("confirm_" + offer.kind) : "text|" + t("confirm_" + offer.kind);
  });
  const countdown = $derived(offer?.reset ? fill(t("resets"), span(offer.reset - clock, t)) : "");
  const leftKey = $derived(offer?.period === "weekly" ? "left_week" : offer?.period === "never" ? "left" : "left_today");

  $effect(() => {
    const id = offer?.id ?? null;
    if (id !== lastId) {
      lastId = id;
      times = 1;
      error = "";
      flash = false;
    }
  });

  $effect(() => {
    if (times > Math.max(1, max)) times = Math.max(1, max);
  });

  $effect(() => {
    if (!ui.shown || !offer?.reset) return;
    clock = serverNow();
    const id = setInterval(() => (clock = serverNow()), 1000);
    return () => clearInterval(id);
  });

  async function confirm() {
    if (!can) return;
    const { id } = offer;
    const count = times;
    working = id;
    error = "";
    let res;
    try {
      res = await ontrade(id, count);
    } catch {
      res = { ok: false };
    }
    working = null;
    if (!res || offer?.id !== id) return;
    if (res.ok) {
      flash = true;
      clearTimeout(flashTimer);
      flashTimer = setTimeout(() => (flash = false), 1200);
      ondone(offer, count);
    } else {
      error = res.message ?? "";
    }
  }

  return {
    get times() {
      return times;
    },
    set times(n) {
      times = n;
    },
    get max() {
      return max;
    },
    get state() {
      return state;
    },
    get busy() {
      return busy;
    },
    get can() {
      return can;
    },
    get flash() {
      return flash;
    },
    get error() {
      return error;
    },
    get face() {
      return face;
    },
    get countdown() {
      return countdown;
    },
    get leftKey() {
      return leftKey;
    },
    confirm,
  };
}
