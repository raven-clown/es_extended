import { ask, send } from "./nui.js";
import { sendLogo } from "./logo.js";
import { applyBoard, applyChange, boardChange, datesOf, has, litOf, on, onAccent, pagesOf, rgbOf, storyMap } from "./logic.js";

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
  // The page of the council that is open
  desk = $state("gangs");
  // Counts up when a list of the council has to be read again
  turn = $state(0);
  // Stories that are not over, and the one that is looked at
  stories = $state.raw(null);
  story = $state(null);
  // Counts up when a story that is over may have changed
  storyTurn = $state(0);
  // Counts up when something happened to a vehicle of the gang that is looked at
  carTurn = $state(0);
  carTimer = 0;
  // Counts up when something was moved in a vault of the gang that is looked at
  vaultTurn = $state(0);
  vaultTimer = 0;
  // Counts up when somebody signed for the welfare or took something out of it
  welfareTurn = $state(0);
  welfareTimer = 0;
  // Counts up after something was bought or handed in
  shopTurn = $state(0);
  // Counts up when the points, prizes or rewards of a board changed
  rankTurn = $state(0);
  // What can be picked as a prize: { kind, name, label }. Read again once every time the window opens
  goods = $state.raw(null);
  goodsRead = false;
  // Parts another resource has a window for
  away = $state.raw({});
  admin = $state(false);
  banner = $state.raw(null);
  dialog = $state.raw(null);
  invite = $state.raw(null);
  toast = $state.raw(null);
  busy = $state(false);
  lastWhy = null;
  clock = $state(seconds());
  offset = $state(0);
  timer = 0;
  // Changes of the board that come while it is being read
  early = null;
  earlyStories = null;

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
    root.style.setProperty("--accent-rgb", rgbOf(config.theme));
    root.style.setProperty("--on-accent", onAccent(config.theme));
    root.style.setProperty("--lit", litOf(config.theme));
  }

  // A resource with rights of its own started or stopped
  reconfigure({ config }) {
    this.config = config;
  }

  take(data) {
    this.own = data.own || null;
    this.gangs = Array.isArray(data.gangs) ? data.gangs : [];
    this.wait = data.wait || null;
    this.create = data.create === true;
    this.council = data.council || 0;
    this.admin = data.admin === true;
    this.away = data.away || {};
    this.clock = seconds();
    if (data.now) this.offset = data.now - this.clock;
  }

  open(message) {
    this.take(message.data);
    this.viewOnly = message.viewOnly === true;
    this.page = this.pages.includes(message.page) ? message.page : this.pages[0];
    this.dialog = this.toast = this.office = this.stories = this.story = null;
    this.busy = this.goodsRead = false;
    this.desk = "gangs";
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
    this.lastWhy = why;
    if (!why) return value;
    this.fail(why);
    return null;
  }

  // The server gives a ticket for exactly these two files. Returns the logo as it is saved
  async sendLogo(gang, picture, office) {
    const ticket = await this.act(office ? "o_logo_ticket" : "logo_ticket", gang, picture.big.size, picture.small.size);
    if (!ticket) return null;
    this.busy = true;
    const { logo, why } = await sendLogo(this.config.logo.up, ticket, picture);
    this.busy = false;
    if (why) this.fail(why);
    return logo || null;
  }

  async reload(gang) {
    const data = await this.look("own", gang ?? this.own?.gang.id ?? null);
    if (data) this.take(data);
  }

  async readGoods() {
    if (this.goodsRead) return;
    this.goodsRead = true;
    const { list } = await send("goods");
    if (Array.isArray(list)) this.goods = list;
    else {
      this.goodsRead = false;
      if (this.shown) this.fail("failed");
    }
  }

  async readBoard() {
    const early = (this.early = []);
    const answer = await this.look("board", this.board?.epoch ?? null, this.board?.rev ?? null);
    if (this.early !== early) return;
    this.early = null;
    let board = answer ? applyBoard(this.board, answer) : this.board;
    if (board) for (const change of early) board = boardChange(board, change);
    this.board = board;
  }

  changed({ change, me }) {
    const before = this.own;
    this.own = applyChange(this.own, change, me);
    if (before && !this.own) {
      this.dialog = null;
      this.reload();
    } else if (before && has(this.config, before.me.mask, "seen") !== has(this.config, this.own.me.mask, "seen")) {
      // Who is here and when they were is in every line, a change only brings some of them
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

  async readStories() {
    const early = (this.earlyStories = []);
    const answer = await this.look("stories");
    if (this.earlyStories !== early) return;
    this.earlyStories = null;
    let stories = new Map((answer?.rows || []).map((story) => [story.id, story]));
    for (const story of early) stories = storyMap(stories, story);
    this.stories = stories;
  }

  storyChanged({ story }) {
    // One that was over goes on
    const back = this.stories && !this.stories.has(story.id);
    if (this.earlyStories) this.earlyStories.push(story);
    else if (this.stories) this.stories = storyMap(this.stories, story);
    if (back || story.state > 3 || story.id === this.story) this.storyTurn++;
  }

  // A gang that is busy with its vehicles is read once a second at most
  carsChanged() {
    if (this.carTimer) return;
    this.carTimer = setTimeout(() => {
      this.carTimer = 0;
      this.carTurn++;
    }, 800);
  }

  vaultChanged() {
    if (this.vaultTimer) return;
    this.vaultTimer = setTimeout(() => {
      this.vaultTimer = 0;
      this.vaultTurn++;
    }, 800);
  }

  // The first signature shows at once, a whole gang that signs is read as rarely as its vehicles
  welfareChanged() {
    if (this.welfareTimer) return;
    this.welfareTimer = setTimeout(() => {
      this.welfareTimer = 0;
      this.welfareAt = Date.now();
      this.welfareTurn++;
    }, Math.max(0, (this.welfareAt || 0) + 800 - Date.now()));
  }

  // The server sends this only now and then, and only for the board that is looked at
  rankChanged() {
    this.rankTurn++;
  }

  // Also while the window is shut. Without a story another resource took the banner away
  showBanner({ story, what }) {
    if (!story) return void (this.banner = null);
    const banner = (this.banner = { story, what });
    setTimeout(() => {
      if (this.banner === banner) this.banner = null;
    }, this.config.story.seconds * 1000);
  }

  // A big board comes slower than the changes after it, so those wait for it
  boardChanged(change) {
    if (this.early) this.early.push(change);
    else if (this.board) this.board = boardChange(this.board, change);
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
    this.own = this.board = this.office = this.invite = this.wait = this.early = null;
    this.stories = this.story = this.earlyStories = this.banner = null;
    this.gangs = [];
    this.council = 0;
  }
}

export const app = new Store();
