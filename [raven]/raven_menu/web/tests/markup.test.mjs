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

test("a long text full of signs is read quickly", () => {
  const start = performance.now();
  read("<a ".repeat(20000));
  read(`<b ${"'".repeat(20001)}`);
  read("<!--".repeat(20000));
  assert.ok(performance.now() - start < 1500, `${performance.now() - start} ms`);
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

test("a cell full of brackets is read quickly", () => {
  const start = performance.now();
  cell("{{|".repeat(40000));
  cell("{{a|b".repeat(40000));
  cell("{{a|b}}".repeat(40000));
  assert.ok(performance.now() - start < 500, `${performance.now() - start} ms`);
});
