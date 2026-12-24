import { ask } from "./nui.js";
import { can, complain, phone, say, t } from "./phone.svelte.js";
import { readBar, readStory } from "./story.js";

// bar: { uid, name, picture, fresh, close }, of: the stories of a person as they were read last, open: { people, at }
const empty = () => ({ bar: null, of: {}, open: null });
export const stories = $state(empty());
let turn = 0;

export function forgetStories() {
  turn += 1;
  Object.assign(stories, empty());
}

export async function loadBar() {
  if (!can("stories")) return;
  const mine = turn;
  const { value, why } = await ask("story", "bar");
  if (mine !== turn) return;
  if (!why) stories.bar = readBar(value);
  else stories.bar ||= [];
}

export const ringOf = (uid) => stories.bar?.find((one) => one.uid === uid) || null;

export async function loadStories(uid) {
  const { value, why } = await ask("story", "list", uid);
  if (why) return complain(why), [];
  stories.of[uid] = (Array.isArray(value) ? value : []).map(readStory);
  if (!stories.of[uid].length && stories.bar) stories.bar = stories.bar.filter((one) => one.uid !== uid);
  return stories.of[uid];
}

// From one person on to the others of the row, the own ones stay for themselves
export function openStories(uid) {
  const row = (stories.bar || []).filter((one) => one.uid !== phone.me.uid).map((one) => one.uid);
  const at = row.indexOf(uid);
  stories.open = at < 0 ? { people: [uid], at: 0 } : { people: row, at };
}

export async function seeStory(uid, story) {
  if (story.seen || uid === phone.me.uid) return;
  story.seen = true;
  const { why } = await ask("story", "see", story.id);
  if (why) return;
  const one = ringOf(uid);
  if (one && stories.of[uid]?.every((s) => s.seen)) one.fresh = false;
}

export async function heartStory(story) {
  story.liked = !story.liked;
  const { why } = await ask("story", "heart", story.id, story.liked);
  if (!why) return;
  story.liked = !story.liked;
  complain(why);
}

export async function dropStory(uid, story) {
  const { why } = await ask("story", "drop", story.id);
  if (why) return complain(why), false;
  stories.of[uid] = (stories.of[uid] || []).filter((one) => one.id !== story.id);
  loadBar();
  say(t("feed_deleted"));
  return true;
}

export async function reportStory(story) {
  const { why } = await ask("story", "report", story.id);
  if (why) complain(why);
  else say(t("feed_reported"));
}

export async function tellStory({ picture, text, paper, place, audience, song, start, clip }) {
  const { value, why } = await ask("story", "post", picture, text, paper, place, audience, song, start, clip);
  if (why) return complain(why), false;
  const { uid } = phone.me;
  if (stories.of[uid]) stories.of[uid] = [...stories.of[uid], readStory(value)];
  loadBar();
  say(t("story_posted", phone.cfg.stories.hours));
  return true;
}
