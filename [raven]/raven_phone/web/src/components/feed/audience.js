import { can } from "../../lib/phone.svelte.js";
import { canChoose, canClose, feed } from "../../lib/feed.svelte.js";
import { FOR_ALL, FOR_CLOSE, FOR_FOLLOWERS } from "../../lib/post.js";

export const audienceIcon = (audience) => ({ [FOR_FOLLOWERS]: "people", [FOR_CLOSE]: "star" })[audience] || "city";
export const audienceName = (audience) => ({ [FOR_FOLLOWERS]: "feed_followers", [FOR_CLOSE]: "feed_close" })[audience] || "feed_all";

const isPrivate = () => can("feedPrivate") && feed.me.private === true;
// What a private account writes for all is for its followers
export const reaches = (audience) => (audience === FOR_ALL && isPrivate() && canChoose() ? FOR_FOLLOWERS : audience);
export const audiences = () => [...(isPrivate() && canChoose() ? [] : [FOR_ALL]), ...(canChoose() ? [FOR_FOLLOWERS] : []), ...(canChoose() && canClose() ? [FOR_CLOSE] : [])];
