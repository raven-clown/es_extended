import { test } from "node:test";
import assert from "node:assert/strict";
import { cell, mayPress, plain, read } from "../src/markup.js";

test("colours, bold and new lines of old scripts are read", () => {
  assert.deepEqual(read('Bread <span style="color:green;">$5</span>'), [{ text: "Bread " }, { text: "$5", color: "green" }]);
  assert.deepEqual(read("<b>Big</b><br>small"), [{ text: "Big", bold: true }, { line: true }, { text: "small" }]);
  assert.deepEqual(read("<span style='font-size:9px; COLOR: #0f0'><strong>x</strong></span>y"), [{ text: "x", color: "#0f0", bold: true }, { text: "y" }]);
  assert.deepEqual(read("<span style=color:rgb(1,2,3)>x"), [{ text: "x", color: "rgb(1,2,3)" }]);
});

test("the innermost colour counts and a wrong end does no harm", () => {
  assert.deepEqual(read('<span style="color:red">a<span style="color:blue">b</span>c</span></span></b>d'), [
    { text: "a", color: "red" },
    { text: "b", color: "blue" },
    { text: "c", color: "red" },
    { text: "d" },
  ]);
});

test("every other tag is dropped, its words stay", () => {
  for (const [source, want] of [
    ['<img src=x onerror="alert(1)">Ann', "Ann"],
    ['<img src=x onerror="a>b">Ann', "Ann"],
    ["<div onclick='x'><i>Ann</i></div>", "Ann"],
    ["<script>steal()</script>Ann", "Ann"],
    ["<SCRIPT src=x>steal()", ""],
    ["<style>*{}</style><!-- x -->Ann<iframe src=x></iframe>", "Ann"],
    ["<svg><script>steal()</script></svg>Ann", "Ann"],
  ]) {
    assert.equal(plain(source), want, source);
  }
});

test("a colour can not smuggle anything else into the style", () => {
  for (const color of ["url(https://x)", "var(--accent)", "red;background:url(x)", "expression(alert(1))", "\\72 ed", "rgb(1,2,3);x"]) {
    const piece = read(`<span style="color:${color}">x</span>`)[0];
    assert.ok(!piece.color || piece.color === "red" || piece.color === "rgb(1,2,3)", color);
  }
  assert.equal(read('<span style="background-color:red">x</span>')[0].color, undefined);
});

test("signs that only look like a tag stay", () => {
  assert.equal(plain("a < b > c <3 <"), "a < b > c <3 <");
  assert.equal(plain("Tom &amp; Ann &lt;3 &#39;x&#x27; &copyx; &#0;"), "Tom & Ann <3 'x' &copyx; &#0;");
  assert.equal(plain("&lt;b&gt;"), "<b>");
  assert.equal(plain(null), "");
  assert.equal(plain(5), "5");
});

test("without colours only plain text is left", () => {
  assert.deepEqual(read('<b>a</b><br><span style="color:red">b</span>', false), [{ text: "a" }, { text: " " }, { text: "b" }]);
});

// Eight times the text may take eight times as long, 64 times when it is read over and over. What lies between is room for a
// busy computer, and the quickest of a few runs leaves out most of what else was going on
const quickest = (work, text) => {
  let least = Infinity;
  for (let i = 0; i < 5; i++) {
    const start = performance.now();
    work(text);
    least = Math.min(least, performance.now() - start);
  }
  return least;
};
const grows = (work, make) => {
  const [short, long] = [quickest(work, make(2500)), quickest(work, make(20000))];
  assert.ok(long < short * 24 + 100, `${make(2)}: ${short.toFixed(1)} ms, eight times as much ${long.toFixed(1)} ms`);
};

for (const part of ["<a ", '<a "', "<a \"'", "<a '\"' ", "<script ", "<!--", "<script></script ", "<b>x", "<span>x", "</b>", "&", "<a style="]) {
  test(`a long text of ${part} takes no longer than its length`, () => grows(read, (many) => part.repeat(many)));
}

test("a long text of one tag, or of tags in each other, takes no longer than its length", () => {
  grows(read, (many) => `<b ${"'".repeat(many + 1)}`);
  grows(read, (many) => `<b style='${'style="'.repeat(many)}'>x`);
  grows(read, (many) => `<b style="${"; ".repeat(many)}">x`);
  grows(read, (many) => "<b>".repeat(many) + "<span>".repeat(many) + "</b>".repeat(many));
});

test("a sign without an end keeps what comes after it", () => {
  assert.deepEqual(read("<a <b>x</b>"), [{ text: "<a " }, { text: "x", bold: true }]);
  assert.deepEqual(read("<b x=1<2>c</b>"), [{ text: "<b x=1<2>c" }]);
  assert.equal(plain('<span title="a<b>c">x</span>'), "x");
});

test("what stands inside of a script stays out, whatever its attributes hold", () => {
  for (const source of [
    '<script a="<">steal()</script>Ann',
    '<iframe srcdoc="<p>hi</p>">fallback</iframe>Ann',
    "<style title='a<b'>*{color:red}</style>Ann",
    '<template a="<b>">hidden <span style="color:red">x</span></template>Ann',
    '<script a="x>steal()</script>Ann',
  ]) {
    assert.deepEqual(read(source), [{ text: "Ann" }], source);
  }
  assert.equal(plain("Ann<script steal()"), "Ann");
});

test("a colour and bold last until their own end, however many tags are in between", () => {
  const many = (text) => text.repeat(100);
  assert.deepEqual(read(`<span style="color:red">${many("<span>")}in${many("</span>")}tail</span>out`), [{ text: "in", color: "red" }, { text: "tail", color: "red" }, { text: "out" }]);
  assert.deepEqual(read(`<b>${many("<b>")}in${many("</b>")}tail</b>out`), [{ text: "in", bold: true }, { text: "tail", bold: true }, { text: "out" }]);
  assert.deepEqual(read(`${many('<span style="color:red">')}<span style="color:blue">x`), [{ text: "x", color: "blue" }]);
  assert.deepEqual(read("</b><b>a</strong>b</b>c"), [{ text: "a", bold: true }, { text: "b", bold: true }, { text: "c" }]);
});

test("a cell has words and buttons", () => {
  assert.deepEqual(cell("{{Up|up}} {{Fire|fire}}"), [{ button: "Up", value: "up" }, { button: "Fire", value: "fire" }]);
  assert.deepEqual(cell("Ann {{Call|1}} now"), [{ text: "Ann" }, { button: "Call", value: "1" }, { text: "now" }]);
  assert.deepEqual(cell("plain"), [{ text: "plain" }]);
  assert.deepEqual(cell(""), []);
  assert.deepEqual(cell("{{no value}}"), [{ text: "{{no value}}" }]);
});

test("only the columns a script names have buttons", () => {
  assert.deepEqual([mayPress(undefined, 0), mayPress([2], 0), mayPress([2], 1), mayPress([], 0)], [true, false, true, false]);
  assert.deepEqual([mayPress(null, 0), mayPress({}, 0), mayPress(1, 0)], [true, false, false]);
  assert.deepEqual(cell("John {{Money|delete}} Doe", false), [{ text: "John {{Money|delete}} Doe" }]);
});

test("a cell full of brackets takes no longer than its length", () => {
  for (const part of ["{{", "{{|", "{{a|b", "{{a|b}}"]) grows(cell, (many) => part.repeat(many));
});
