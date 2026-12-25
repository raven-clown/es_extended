import { ms } from "./motion.js";
import { ask } from "./nui.js";
import { can, change, complain, phone, request } from "./phone.svelte.js";

const picture = ([id, name, width, height, created]) => ({ id, name, width, height, created });

// shelf: { stars, albums: [{ id, name, ids }], trash, bytes }
export const photos = $state({ list: null, failed: false, shelf: null, trash: null, going: [] });
let owner = null;

export function forgetPhotos() {
  Object.assign(photos, { list: null, failed: false, shelf: null, trash: null });
}

export async function loadPhotos() {
  if (owner !== phone.me.number) forgetPhotos();
  if (photos.list) return;
  owner = phone.me.number;
  photos.failed = false;
  const { value, why } = await ask("picture", "list");
  if (why) {
    photos.failed = true;
    return complain(why);
  }
  photos.list = Array.isArray(value) ? value.map(picture) : [];
}

const listOf = (value) => (Array.isArray(value) ? value : []);
export async function loadShelf() {
  const { value, why } = await ask("picture", "shelf");
  if (why) return complain(why);
  photos.shelf = { stars: listOf(value.favourites), albums: listOf(value.albums).map(([id, name, ids]) => ({ id, name, ids: listOf(ids) })), trash: value.trash, bytes: value.bytes };
}

// Two pictures can arrive in another order than they were taken in
export const added = (row) => {
  if (photos.list) photos.list = [picture([row.id, row.name, row.width, row.height, row.created]), ...photos.list.filter((p) => p.id !== row.id)].sort((a, b) => b.id - a.id);
  if (photos.shelf) photos.shelf.bytes += row.bytes || 0;
};

const STARS = 0;
export const starred = (id) => !!photos.shelf?.stars.includes(id);
export const inside = (album) => photos.list?.filter((p) => album.ids.includes(p.id)) || [];

// Shown at once and taken back when the server says no
export async function fill(album, ids, on) {
  const { shelf } = photos;
  const row = album === STARS ? null : shelf.albums.find((a) => a.id === album);
  const before = row ? row.ids : shelf.stars;
  const after = on ? [...new Set([...before, ...ids])] : before.filter((id) => !ids.includes(id));
  const put = (list) => (row ? (row.ids = list) : (shelf.stars = list));
  put(after);
  if ((await request("picture", "fill", album, ids.join(","), on)) !== null) return true;
  put(before);
  return false;
}
export const star = (ids, on) => fill(STARS, ids, on);

export async function saveAlbum(id, name) {
  const got = await request("picture", "album", id, name);
  if (got === null) return null;
  await loadShelf();
  return got;
}
export async function dropAlbum(id) {
  if ((await request("picture", "unalbum", id)) === null) return false;
  photos.shelf.albums = photos.shelf.albums.filter((a) => a.id !== id);
  return true;
}

// They fade while the server is asked, the rest closes up afterwards
async function leaving(ids, asked) {
  photos.going = ids;
  const [got] = await Promise.all([asked, new Promise((done) => setTimeout(done, ms("fade")))]);
  photos.going = [];
  return got;
}
export async function removePhotos(names) {
  const ids = photos.list.filter((p) => names.includes(p.name)).map((p) => p.id);
  const got = await leaving(ids, names.length > 1 ? request("picture", "drops", names.join(",")) : request("picture", "drop", names[0]));
  if (got === null) return false;
  photos.trash = null;
  if (names.length > 1 && got < names.length) {
    // Some stayed, only the server knows which
    const { value } = await ask("picture", "list");
    if (Array.isArray(value)) photos.list = value.map(picture);
    names = names.filter((name) => !photos.list.some((p) => p.name === name));
  } else photos.list = photos.list.filter((p) => !names.includes(p.name));
  const s = phone.settings;
  const first = phone.cfg.wallpapers[0];
  const gone = (value) => names.some((name) => value === `p:${name}`);
  if (gone(s.lock) || gone(s.home)) change({ lock: gone(s.lock) ? first : s.lock, home: gone(s.home) ? first : s.home });
  if (names.includes(phone.me.picture)) phone.me.picture = null;
  if (!can("trash") || !photos.shelf) loadShelf();
  else {
    const stays = (id) => photos.list.some((p) => p.id === id);
    photos.shelf.stars = photos.shelf.stars.filter(stays);
    for (const album of photos.shelf.albums) album.ids = album.ids.filter(stays);
    photos.shelf.trash = Math.min(photos.shelf.trash + names.length, phone.cfg.pictures.most);
  }
  return true;
}

export async function loadTrash() {
  const { value, why } = await ask("picture", "trash");
  if (why) return void complain(why);
  const now = Date.now();
  photos.trash = listOf(value).map(([id, name, width, height, created, stays]) => ({ id, name, width, height, created, until: now + stays * 1000 }));
  return true;
}
export async function bringBack(id) {
  const row = await leaving([id], request("picture", "back", id));
  if (!row) return false;
  photos.trash = photos.trash.filter((p) => p.id !== id);
  photos.list = [picture(row), ...(photos.list || [])].sort((a, b) => b.id - a.id);
  loadShelf();
  return true;
}
// Without an id the whole trash is emptied
export async function forgetPhoto(id = null) {
  if ((await leaving(id ? [id] : photos.trash.map((p) => p.id), request("picture", "forget", id))) === null) return false;
  photos.trash = id ? photos.trash.filter((p) => p.id !== id) : [];
  loadShelf();
  return true;
}

export const canAdd = () => phone.cfg.pictures.enable && Object.values(phone.cfg.pictures.ways).some(Boolean);
export const canSee = () => can("albums") || can("trash");
export const spaceText = (bytes) => (bytes < 1048576 ? `${Math.ceil(bytes / 1024)} KB` : `${(bytes / 1048576).toFixed(bytes < 10485760 ? 1 : 0)} MB`);
