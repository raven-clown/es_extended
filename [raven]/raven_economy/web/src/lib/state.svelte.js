import { mockLocale } from "./mock.js";

export const ui = $state({
  shown: false,
  visible: false,
  closing: false,
  mode: "shop",
  loading: false,
  shop: null,
  tickets: false,
  view: null,
  guide: null,
  locale: { ...mockLocale },
  accounts: {},
  images: "",
  skew: 0,
});

export function t(key) {
  return ui.locale[key] ?? key;
}

export function setView(view) {
  if (!view) return;
  // Only the first view of an open shop picks the page, a refresh never swaps it under the player
  if (ui.loading) ui.tickets = !!view.shop?.tickets;
  ui.skew = view.now ? view.now * 1000 - Date.now() : 0;
  ui.view = view;
  ui.shop = view.shop ?? ui.shop;
  ui.loading = false;
}

export function serverNow() {
  return (Date.now() + ui.skew) / 1000;
}
