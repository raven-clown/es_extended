import { ask } from "./nui.js";
import { change, complain, phone, request } from "./phone.svelte.js";

export const photos = $state({ list: null, failed: false });
let owner = null;

export async function loadPhotos() {
  if (owner !== phone.me.number) photos.list = null;
  if (photos.list) return;
  owner = phone.me.number;
  photos.failed = false;
  const { value, why } = await ask("picture", "list");
  if (why) {
    photos.failed = true;
    return complain(why);
  }
  photos.list = Array.isArray(value) ? value.map(([id, name, width, height, created]) => ({ id, name, width, height, created })) : [];
}

export const added = (row) => {
  if (photos.list) photos.list = [row, ...photos.list];
};

export async function removePhoto(name) {
  if ((await request("picture", "drop", name)) === null) return false;
  photos.list = photos.list.filter((p) => p.name !== name);
  const s = phone.settings;
  const first = phone.cfg.wallpapers[0];
  if (s.lock === `p:${name}` || s.home === `p:${name}`) change({ lock: s.lock === `p:${name}` ? first : s.lock, home: s.home === `p:${name}` ? first : s.home });
  if (phone.me.picture === name) phone.me.picture = null;
  return true;
}
