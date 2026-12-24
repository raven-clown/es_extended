import { ask, send } from "./nui.js";
import { applyBoard, applyChange, datesOf, on, onAccent, pagesOf, toneOf } from "./logic.js";

const seconds = () => Math.floor(Date.now() / 1000);

class Store {
  t = $state.raw({});
  config = $state.raw(null);
  dates = $state.raw(datesOf("en-GB"));
  shown = $state(false);
  viewOnly = $state(false);
  page = $state("mine");
  own = $state.raw(null);
  gangs = $state.raw([]);
  wait = $state.raw(null);
  create = $state(false);
  council = $state(0);
  board = $state.raw(null);
  office = $state.raw(null);
  // Counts up when a list of the council has to be read again
  turn = $state(0);
  dialog = $state.raw(null);
  invite = $state.raw(null);
  toast = $state.raw(null);
  busy = $state(false);
  clock = $state(seconds());
  offset = $state(0);
  timer = 0;

  get now() {
    return this.clock + this.offset;
  }

  get pages() {
    return this.config ? pagesOf(this.config, this.council) : [];
  }

  on(feature, gang) {
    return on(this.config, feature, gang);
  }

  boot({ locale, config }) {
    this.t = locale;
    this.config = config;
    this.dates = datesOf(locale.date_locale);
    const root = document.documentElement;
    root.lang = String(locale.date_locale || "en").slice(0, 2);
    root.style.setProperty("--ui-scale", String(Math.min(2, Math.max(0.5, config.scale || 1))));
    root.style.setProperty("--accent-rgb", toneOf(config.theme));
    root.style.setProperty("--on-accent", onAccent(config.theme));
  }

  take(data) {
    this.own = data.own || null;
    this.gangs = Array.isArray(data.gangs) ? data.gangs : [];
    this.wait = data.wait || null;
    this.create = data.create === true;
    this.council = data.council || 0;
    this.clock = seconds();
    if (data.now) this.offset = data.now - this.clock;
  }

  open(message) {
    this.take(message.data);
    this.viewOnly = message.viewOnly === true;
    this.page = this.pages.includes(message.page) ? message.page : this.pages[0];
    this.dialog = this.toast = this.office = null;
    this.busy = false;
    this.shown = true;
    clearInterval(this.timer);
    this.timer = setInterval(() => (this.clock = seconds()), 1000);
  }

  close(tell) {
    if (!this.shown) return;
    this.shown = false;
    clearInterval(this.timer);
    if (tell) send("close");
  }

  sound(name = "click") {
    if (this.config?.sounds) send("sound", { name });
  }

  go(page) {
    if (page === this.page) return;
    this.sound();
    this.page = page;
  }

  fail(why) {
    const id = (this.toast?.id || 0) + 1;
    this.toast = { text: this.t[why] || why || this.t.failed, id };
    this.sound("error");
    setTimeout(() => {
      if (this.toast?.id === id) this.toast = null;
    }, 3500);
  }

  async look(what, ...args) {
    const { value, why } = await ask("look", what, ...args);
    if (!why) return value;
    if (this.shown) this.fail(why);
    return null;
  }

  // The change itself comes back as an event, the same one everybody else gets
  async act(what, ...args) {
    if (this.busy) return null;
    this.busy = true;
    this.sound();
    const { value, why } = await ask("act", what, ...args);
    this.busy = false;
    if (!why) return value;
    this.fail(why);
    return null;
  }

  async reload(gang) {
    const data = await this.look("own", gang ?? this.own?.gang.id ?? null);
    if (data) this.take(data);
  }

  async readBoard() {
    const answer = await this.look("board", this.board?.epoch ?? null, this.board?.rev ?? null);
    if (answer) this.board = applyBoard(this.board, answer);
  }

  changed({ change, me }) {
    const before = this.own;
    this.own = applyChange(this.own, change, me);
    if (before && !this.own) {
      this.dialog = null;
      this.reload();
    }
  }

  mine({ ids }) {
    const list = Array.isArray(ids) ? ids : [];
    const same = this.own ? list.includes(this.own.gang.id) && list.length === Math.max(1, this.gangs.length) : list.length === 0;
    if (!same) this.reload();
  }

  officeChanged({ change }) {
    const before = this.office;
    this.office = applyChange(this.office, change);
    if (before && !this.office) this.turn++;
  }

  boardChanged({ id, gang, rev }) {
    if (!this.board) return;
    this.board = applyBoard(this.board, { epoch: this.board.epoch, rev: Math.max(rev, this.board.rev), rows: gang ? [gang] : [], gone: gang ? [] : [id] });
  }

  ask(dialog) {
    this.sound();
    this.dialog = dialog;
  }

  back() {
    this.sound("back");
    this.dialog = null;
  }

  logout() {
    this.close();
    this.own = this.board = this.office = this.invite = this.wait = null;
    this.gangs = [];
    this.council = 0;
  }
}

export const app = new Store();
