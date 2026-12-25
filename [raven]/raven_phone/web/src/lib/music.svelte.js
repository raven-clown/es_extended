import { ask, send } from "./nui.js";
import { can, complain, phone, say, t } from "./phone.svelte.js";
import { ALL, NO, ONE, putNext, queueOf, shuffled, step } from "./queue.js";
import { readSong } from "./story.js";
import { tube } from "./tube.js";

const empty = () => ({ queue: { list: [], order: [], at: 0 }, song: null, on: false, waits: false, time: 0, length: 0, shuffle: false, repeat: NO, speaker: false, lists: null, changes: 0 });
export const music = $state(empty());

// Why it is quiet for a while: a call, a story with a song, the phone is put away
const holds = new Set();
let player = null;
let bad = 0;
// The song people nearby hear
let told = null;
let telling = null;
let turn = 0;

export const readSongs = (rows) => (Array.isArray(rows) ? rows : []).map(readSong);
export const cover = (id, large = false) => phone.cfg.music[large ? "large" : "cover"].replace("%s", id);
// The ear hears a half as much less than a half
export const strength = (percent) => (percent / 100) ** 1.4;
const plays = () => music.on && holds.size === 0;

// The game knows that something plays, and people nearby hear it with the speaker on
let known = false;
function tell(now = false) {
  if (known !== music.on) {
    known = music.on;
    send("loud", { kind: "playing", off: !known });
  }
  const loud = music.speaker && can("musicSpeaker") && plays() && phone.device.volume > 0;
  clearTimeout(telling);
  // Between two songs they hear the last one until the next one plays
  if (loud && music.waits) return;
  if (!loud) {
    if (told) send("loud", { kind: "music", off: true });
    told = null;
    return;
  }
  telling = setTimeout(() => {
    told = music.song.id;
    send("loud", { kind: "music", song: told, volume: phone.device.volume, at: music.time });
  }, now ? 0 : 350);
}

function make() {
  return tube({
    onplay() {
      bad = 0;
      if (!plays()) return player?.pause();
      if (!music.waits) return;
      music.waits = false;
      tell(true);
    },
    onend() {
      if (music.on && !music.waits) move(1, true);
    },
    ontime(at, length) {
      if (music.waits && !at) return;
      music.time = at;
      if (length) music.length = length;
    },
    onbad(why) {
      if (!music.on) return;
      bad += 1;
      if (bad >= 3 || bad >= music.queue.order.length) {
        stopMusic();
        return complain(why);
      }
      say(t("music_skipped", music.song.title));
      move(1, true, true);
    },
  });
}

function start(at = 0) {
  music.song = music.queue.order[music.queue.at] || null;
  if (!music.song) return stopMusic();
  Object.assign(music, { on: true, waits: true, time: at, length: music.song.seconds });
  tell();
  if (holds.size) return;
  player ||= make();
  player.volume(strength(phone.device.volume));
  player.load(music.song.id, at);
}

export function playSongs(songs, id = null) {
  bad = 0;
  music.queue = queueOf($state.snapshot(songs), id, music.shuffle);
  start();
}

export function mixSongs(songs) {
  music.shuffle = true;
  playSongs(songs);
}

export function move(by, ended = false, skip = false) {
  const next = step(music.queue, by, skip && music.repeat === ONE ? ALL : music.repeat, ended);
  if (next === null) {
    if (by < 0) return seek(0);
    music.on = false;
    music.time = 0;
    player?.close();
    player = null;
    return tell();
  }
  music.queue.at = next;
  start();
}
// Back leads to the beginning of the song first
export const back = () => (music.time > 4 ? seek(0) : move(-1));

export function toggle() {
  if (!music.song) return;
  music.on = !music.on;
  if (music.on && (!player || music.waits)) return start(music.time);
  if (plays()) player?.play();
  else player?.pause();
  tell(true);
}

export function seek(to) {
  if (!music.song) return;
  music.time = to;
  if (!player) return;
  player.seek(to);
  tell();
}

export function stopMusic() {
  player?.close();
  player = null;
  Object.assign(music, { queue: { list: [], order: [], at: 0 }, song: null, on: false, waits: false, time: 0, length: 0 });
  tell();
}

export function shuffle() {
  music.shuffle = !music.shuffle;
  music.queue = shuffled($state.snapshot(music.queue), music.shuffle);
}
export const repeat = () => (music.repeat = (music.repeat + 1) % 3);

export function speaker() {
  music.speaker = !music.speaker;
  tell(true);
  say(t(music.speaker ? "music_speaker_on" : "music_speaker_off"));
}

export function queueNext(song) {
  if (!music.song) return playSongs([song], song.id);
  music.queue = putNext($state.snapshot(music.queue), $state.snapshot(song));
  say(t("music_queued"));
}

export function holdMusic(why, on) {
  if (holds.has(why) === on) return;
  const before = plays();
  if (on) holds.add(why);
  else holds.delete(why);
  if (plays() === before) return;
  if (before) player?.pause();
  else if (!player || music.waits) return start(music.time);
  else player.play();
  tell(true);
}

export function musicVolume(volume) {
  player?.volume(strength(volume));
  if (told) tell();
}

// The music of phones nearby. at is how far it is by now
const others = new Map();
export function hearMusic({ id, level, song, volume, at }) {
  let one = others.get(id);
  if (!(level > 0)) {
    one?.player.close();
    others.delete(id);
    return;
  }
  if (!one) {
    one = { player: tube({ onbad: () => one.player.close() }), key: null };
    others.set(id, one);
  }
  one.level = level * strength(volume);
  one.player.volume(one.level);
  const since = Date.now() / 1000 - at;
  if (one.song === song && Math.abs(one.since - since) < 1.5) return;
  if (one.song === song) one.player.seek(at);
  else one.player.load(song, at);
  one.song = song;
  one.since = since;
}

export function forgetMusic() {
  turn += 1;
  stopMusic();
  for (const one of others.values()) one.player.close();
  others.clear();
  holds.clear();
  Object.assign(music, empty());
}

// Playlists: { id, name, count, cover }
export async function loadLists() {
  if (!can("playlists")) return;
  const mine = turn;
  const { value, why } = await ask("music", "lists");
  if (mine !== turn) return;
  if (why) return complain(why);
  music.lists = (Array.isArray(value) ? value : []).map(([id, name, count, first]) => ({ id, name, count, cover: first || null }));
}

const wrong = (why) => complain(why, why === "list_name" ? phone.cfg.music.name : "");

export async function changeList(what, ...args) {
  const { value, why } = await ask("music", what, ...args);
  if (why) return wrong(why), null;
  music.changes += 1;
  loadLists();
  return value;
}

export async function findSongs(text, far = false) {
  const { value, why } = await ask("music", "find", text, far);
  return why ? { why } : { songs: readSongs(value[0]), further: value[1] === true };
}
