import { ask } from "./nui.js";
import { complain, installedApps, notify, phone, say, t } from "./phone.svelte.js";
import { join, LIKE, readPost, toggled } from "./post.js";

// Every post is here once, the lists only have its number. So a like shows in all of them
export const posts = $state({});
const empty = () => ({ ids: null, next: false, top: 0, fresh: 0, failed: false, busy: false, staff: false, root: null, poke: 0, draft: { text: "", pictures: [] } });
export const feed = $state(empty());
let turn = 0;

export function forgetFeed() {
  turn += 1;
  Object.assign(feed, empty());
  for (const id of Object.keys(posts)) delete posts[id];
}

export function keep(row) {
  const post = readPost(row);
  posts[post.id] = post;
  return post.id;
}
export const keepAll = (rows) => (Array.isArray(rows) ? rows : []).map(keep);
export const alive = (ids) => ids.filter((id) => posts[id] && !posts[id].gone);

function take([rows, next, top, staff]) {
  Object.assign(feed, { ids: keepAll(rows), next, top, staff, fresh: 0, failed: false });
}

export async function loadFeed() {
  if (feed.busy) return;
  const mine = turn;
  feed.busy = true;
  const { value, why } = await ask("feed", "list");
  if (mine !== turn) return;
  feed.busy = false;
  if (!why) return take(value);
  if (feed.ids) complain(why);
  else feed.failed = true;
}

// Back in the app: what is on the screen stays where it is, new posts are only counted
export async function lookAgain() {
  if (!feed.ids) return loadFeed();
  const mine = turn;
  const { value, why } = await ask("feed", "list");
  if (why || mine !== turn) return;
  if (value[2] < feed.top || !feed.ids.length) take(value);
  else {
    keepAll(value[0]);
    feed.fresh = value[2] - feed.top;
  }
}

export async function moreFeed() {
  if (feed.busy || !feed.next) return;
  const mine = turn;
  feed.busy = true;
  const { value, why } = await ask("feed", "list", feed.next);
  if (mine !== turn) return;
  feed.busy = false;
  if (why) return complain(why);
  feed.ids = join(feed.ids, keepAll(value[0]));
  feed.next = value[1];
}

export const leaveFeed = () => ask("feed", "leave");

const marking = new Set();
export async function mark(id, kind) {
  const key = `${id}:${kind}`;
  const post = posts[id];
  if (!post || marking.has(key)) return;
  marking.add(key);
  Object.assign(post, toggled(post, kind));
  const on = kind === LIKE ? post.liked : post.reposted;
  const { value, why } = await ask("feed", "mark", id, kind, on);
  marking.delete(key);
  if (why) {
    if (posts[id]) Object.assign(posts[id], toggled(posts[id], kind));
    return complain(why);
  }
  if (value !== 2) return;
  feed.top += 1;
  say(t("feed_reposted"));
}

// Gives the number of the new post, or null
export async function publish(text, pictures, to = null) {
  const { value, why } = await ask("feed", "post", text, $state.snapshot(pictures), to);
  if (why) return complain(why), null;
  const id = keep(value);
  if (!phone.me.name) phone.me.name = posts[id].name;
  if (posts[id].root) {
    if (posts[posts[id].root]) posts[posts[id].root].replies += 1;
  } else {
    feed.top += 1;
    if (feed.ids) feed.ids = [id, ...feed.ids];
  }
  return id;
}

export async function dropPost(id) {
  const { why } = await ask("feed", "drop", id);
  if (why) return complain(why), false;
  const { root } = posts[id];
  posts[id].gone = true;
  if (posts[root]) posts[root].replies = Math.max(0, posts[root].replies - 1);
  say(t("feed_deleted"));
  return true;
}

export async function reportPost(id) {
  const { why } = await ask("feed", "report", id);
  if (why) complain(why);
  else say(t("feed_reported"));
}

export async function hideAuthor(uid, on) {
  const { why } = await ask("feed", "hide", uid, on);
  if (why) return complain(why), false;
  if (on && feed.ids) feed.ids = feed.ids.filter((id) => posts[id]?.author !== uid);
  say(t(on ? "feed_hidden" : "feed_shown"));
  return true;
}

export function onFeed([what, ...rest]) {
  if (what === "fresh") {
    if (feed.ids) feed.fresh = Math.max(0, rest[0] - feed.top);
    return;
  }
  const [id, name, picture, more] = rest;
  if (phone.shown && !phone.locked && phone.app === "feed" && feed.root === id) {
    feed.poke += 1;
    return;
  }
  if (!installedApps().some((app) => app.id === "feed")) return;
  const who = name || t("feed_nobody");
  const title = what === "answer" ? t("feed_answered", who) : what === "repost" ? t("feed_reposts_you", who) : more > 1 ? t("feed_liked_more", who, more - 1) : t("feed_liked", who);
  notify({ app: "feed", tag: `feed-${what}-${id}`, title, text: what === "answer" ? more : posts[id]?.body || "", face: { name: name || "", picture: picture || null }, page: "post", data: { id } });
}
