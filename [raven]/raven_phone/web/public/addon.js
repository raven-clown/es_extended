/* For the web page of an app. Put these two lines into the head of your page:

   <link rel="stylesheet" href="https://cfx-nui-raven_phone/html/addon.css">
   <script src="https://cfx-nui-raven_phone/html/addon.js"></script>

   Phone.on("open", ({ page, data }) => {})   the app was opened at a page, for example from a notification
   Phone.on("active", (yes) => {})            the player looks at the app, or not any more
   Phone.on("look", (look) => {})             dark, text, hour24, locale and me { number, name, picture }
   Phone.on("data", (data) => {})             what exports.raven_phone:sendApp(id, data) sent
   await Phone.call("name", { ... })          RegisterNUICallback("name", ...) of your own resource
   await Phone.picture()                      the player picks a picture: { name, link, small } or null
   Phone.notify({ title, text }), Phone.badge(3), Phone.home() */
(() => {
  const heard = {};
  const last = {};
  const waiting = new Map();
  let count = 0;
  const post = (phone, data) => window.parent.postMessage({ phone, data }, "*");
  const resource = location.hostname.replace(/^cfx-nui-/, "");

  window.addEventListener("message", (event) => {
    if (event.source !== window.parent || !event.data || typeof event.data.phone !== "string") return;
    const { phone, data } = event.data;
    if (phone === "picture") {
      waiting.get(data.id)?.(data.name ? data : null);
      waiting.delete(data.id);
      return;
    }
    if (phone === "look") {
      document.documentElement.classList.toggle("dark", data.dark);
      document.documentElement.classList.toggle("light", !data.dark);
      document.documentElement.style.setProperty("--t", data.text);
    }
    last[phone] = data;
    (heard[phone] || []).forEach((run) => run(data));
  });

  const isText = (el) => el.matches?.("input:not([type=range]):not([type=checkbox]), textarea, [contenteditable]");
  addEventListener("focusin", (event) => isText(event.target) && post("typing", true));
  addEventListener("focusout", (event) => isText(event.target) && post("typing", false));
  addEventListener("keydown", (event) => event.key === "Escape" && post("home"));

  window.Phone = {
    on(name, run) {
      (heard[name] ||= []).push(run);
      if (name in last) run(last[name]);
    },
    async call(name, body = {}) {
      const answer = await fetch(`https://${resource}/${name}`, { method: "POST", headers: { "Content-Type": "application/json; charset=UTF-8" }, body: JSON.stringify(body) });
      return answer.json();
    },
    picture: () =>
      new Promise((done) => {
        waiting.set(++count, done);
        post("picture", count);
      }),
    notify: (notice) => post("notify", notice),
    badge: (number) => post("badge", number),
    home: () => post("home"),
  };
  if (document.readyState === "loading") addEventListener("DOMContentLoaded", () => post("ready"));
  else post("ready");
})();
