import { mockLocale } from "./mock.js";

export const ui = $state({
  shown: false,
  visible: false,
  closing: false,
  mode: "shop",
  loading: false,
  shop: null,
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
  ui.skew = view.now ? view.now * 1000 - Date.now() : 0;
  ui.view = view;
  ui.shop = view.shop ?? ui.shop;
  ui.loading = false;
}

export function serverNow() {
  return (Date.now() + ui.skew) / 1000;
}
