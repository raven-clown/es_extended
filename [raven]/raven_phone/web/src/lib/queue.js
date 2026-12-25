// The order songs are played in. list is how they were given, order how they come, both have every song once
export const NO = 0;
export const ALL = 1;
export const ONE = 2;

const each = (songs) => [...new Map(songs.map((song) => [song.id, song])).values()];

export function mix(songs, random = Math.random) {
  const out = [...songs];
  for (let i = out.length - 1; i > 0; i--) {
    const j = Math.floor(random() * (i + 1));
    [out[i], out[j]] = [out[j], out[i]];
  }
  return out;
}

const mixed = (list, song, random) => [song, ...mix(list.filter((one) => one.id !== song.id), random)];

export function queueOf(songs, id, shuffle, random) {
  const list = each(songs);
  const song = list.find((one) => one.id === id) || (shuffle ? list[Math.floor((random || Math.random)() * list.length)] : list[0]);
  if (!song) return { list: [], order: [], at: 0 };
  const order = shuffle ? mixed(list, song, random) : list;
  return { list, order, at: order.indexOf(song) };
}

export function shuffled({ list, order, at }, on, random) {
  const song = order[at];
  if (!song) return { list, order, at };
  const next = on ? mixed(list, song, random) : list;
  return { list, order: next, at: next.findIndex((one) => one.id === song.id) };
}

// Right after the one that plays, also when it is in there already
export function putNext(queue, song) {
  const now = queue.order[queue.at];
  if (!now) return { list: [song], order: [song], at: 0 };
  if (now.id === song.id) return queue;
  const put = (songs) => {
    const rest = songs.filter((one) => one.id !== song.id);
    rest.splice(rest.findIndex((one) => one.id === now.id) + 1, 0, song);
    return rest;
  };
  const order = put(queue.order);
  return { list: put(queue.list), order, at: order.findIndex((one) => one.id === now.id) };
}

export function takeOut(queue, id) {
  const now = queue.order[queue.at];
  if (!now || now.id === id) return queue;
  const rest = (songs) => songs.filter((one) => one.id !== id);
  const order = rest(queue.order);
  return { list: rest(queue.list), order, at: order.findIndex((one) => one.id === now.id) };
}

// Where it goes on, or null when it is over. ended: nobody pressed anything, the song came to its end
export function step({ order, at }, by, repeat, ended = false) {
  if (!order.length) return null;
  if (ended && repeat === ONE) return at;
  const next = at + by;
  if (next >= 0 && next < order.length) return next;
  return repeat === NO ? null : (next + order.length) % order.length;
}

export const lengthText = (seconds) => {
  const whole = Math.max(0, Math.floor(seconds || 0));
  const hours = Math.floor(whole / 3600);
  const rest = `${String(Math.floor((whole % 3600) / 60)).padStart(hours ? 2 : 1, "0")}:${String(whole % 60).padStart(2, "0")}`;
  return hours ? `${hours}:${rest}` : rest;
};
