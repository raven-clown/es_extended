import { timeOf } from "./talk.js";

// Posts of the world chat without the page
// 1840 is 1.8K, in the words of the language
export const short = (n, locale) => (n > 999 ? n.toLocaleString(locale, { notation: "compact", maximumFractionDigits: 1 }) : String(n));
export const LIKE = 1;
export const REPOST = 2;
const FOLLOWED = 4;
// Who a post or a story is for
export const FOR_ALL = 0;
export const FOR_FOLLOWERS = 1;
export const FOR_CLOSE = 2;

export const readPost = ([id, author, name, picture, body, pictures, likes, reposts, replies, own, by, root, to, audience]) => ({
  id, author, name: name || "", picture: picture || null, body: body || "", pictures: readPictures(pictures), likes, reposts, replies, liked: (own & LIKE) > 0, reposted: (own & REPOST) > 0, followed: (own & FOLLOWED) > 0, by: by || "", root, to: to || "", audience: audience || FOR_ALL, at: timeOf(id),
});

export const readPictures = (text) =>
  String(text || "").split(",").filter(Boolean).map((one) => {
    const [name, width, height] = one.split(" ");
    return { name, width: Number(width) || 1, height: Number(height) || 1 };
  });

// The key of a text and its number, or nothing when a date says more
export function ago(at, now) {
  const minutes = Math.floor((now - at) / 60000);
  if (minutes < 1) return ["now"];
  if (minutes < 60) return ["long_minutes", minutes];
  if (minutes < 1440) return ["long_hours", Math.floor(minutes / 60)];
  if (minutes < 7 * 1440) return ["long_days", Math.floor(minutes / 1440)];
  return null;
}

// A few words without a picture are set large
export const isLoud = (post) => !post.root && !post.pictures.length && [...post.body].length <= 70 && post.body.split("\n").length <= 3;

// One picture keeps its shape as long as it is not too narrow or too flat
export const shape = ({ width, height }) => Math.min(1.9, Math.max(0.82, width / height));

export function toggled(post, kind) {
  const [on, count] = kind === LIKE ? ["liked", "likes"] : ["reposted", "reposts"];
  return { [on]: !post[on], [count]: Math.max(0, post[count] + (post[on] ? -1 : 1)) };
}

// Ids in the order they came, each once
export const join = (first, second) => [...new Set([...first, ...second])];

export const newest = (ids, before) => ids.reduce((most, id) => Math.max(most, id), before);
