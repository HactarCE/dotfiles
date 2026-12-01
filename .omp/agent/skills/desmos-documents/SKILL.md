---
name: desmos-documents
description: Build a Desmos graph or document — a self-contained HTML page embedding the Desmos Graphing Calculator API with curves, sliders, tables, and notes — and export graph-state JSON or an SVG/PNG figure. Use when the user asks for a Desmos graph, a Desmos document, an interactive graphing-calculator page, a shareable graph state, or a Desmos figure image. Not for static plots with no interactivity.
---

# Make a Desmos document

Deliverable: a self-contained HTML page that embeds the Desmos Graphing Calculator API with the requested math, verified rendering in a real browser. Export graph-state JSON or an SVG/PNG figure only when the request asks for a file.

## 1. Choose the output

| The user asks for | Produce |
|---|---|
| an interactive graph, a "Desmos document", a page to host/share | HTML page (default) |
| expressions to paste into desmos.com | LaTeX expression lines, one per line |
| an image or PDF figure | build the page, then `asyncScreenshot` (`format: 'svg'` or `'png'`) |
| a `desmos.com/calculator/<hash>` link | explain you cannot mint one (server-side, account-tied); offer the hosted HTML instead |

Do not use this skill for a static curve illustration with no interactivity: draw it directly as SVG (or use matplotlib for analysis).

## 2. Write the page

Start from `example.html` in this skill; it is the verified minimum (viewport, two curves, slider).

Rules:

1. Load the API with a key: `https://www.desmos.com/api/v1.9/calculator.js?apiKey=…`. The demo key in `example.html` is for local testing; production embedding requires your own key (per the API docs).
2. Size the container with CSS (`100%` height on `html`, `body`, and the container), then create `Desmos.GraphingCalculator(el, options)`. Assign the instance to `window.__calc` so verification can inspect it.
3. Call `setMathBounds({left, right, bottom, top})` before adding expressions; the default viewport is not your graph's.
4. Build every item with `setExpressions([...])` or `setExpression({id, ...})`, using stable string ids.
5. Type-specific fields:
   - curve: `{id, latex, color}`; LaTeX is a JS string, so `"y=a\\cdot x^2"`, `"y=\\sin(x)"`.
   - slider: `latex: "a=1"` plus `sliderBounds: {min, max, step}` (strings or numbers; omit `step` for continuous).
   - note: `{type: "text", id, text}`.
   - table: `{type: "table", id, columns: [{latex, values}, …]}`.
6. Style with `Desmos.Colors.*` or hex; `lineStyle`, `pointStyle`, `fillOpacity`, `label`, and `showLabel` are in the `setExpression` schema.

Hard constraints:

- Never hand-write state JSON. A partial object passed to `setState` throws `Cannot read properties of undefined (reading 'list')`, and the API treats states as opaque. Build with `setExpression`; feed `setState` only a complete `getState()` result.
- `getState()` output (API v1.9, state `version: 11`) is `{version, randomSeed, graph: {viewport, squareAxes}, expressions: {list}}` — expressions are at top level, not under `graph`.
- `setExpression` cannot change an existing id's `type`; call `removeExpression({id})` first.

## 3. Export only when asked

- State file: `JSON.stringify(calc.getState())` → write `.json`; reload with `calc.setState(JSON.parse(text))` (verified round-trip).
- Figure: `calc.asyncScreenshot({format: "svg"}, cb)` waits for evaluation and returns SVG text (verified); `calc.screenshot()` returns a PNG data URI immediately. Both accept `width`, `height`, `targetPixelRatio`; `asyncScreenshot` also accepts `mathBounds`.

## 4. Verify — mandatory

Serve the directory over HTTP; do not assume `file://` works with the API key:

```bash
python3 -m http.server 8765 --bind 127.0.0.1 --directory <dir>
```

Then drive it with the browser tool:

```js
// eval cell
const tab = await browser.open({ name: "desmos", url: "http://127.0.0.1:8765/" });
await new Promise(r => setTimeout(r, 3000));            // first paint is async
const state = JSON.parse(await tab.evaluate("JSON.stringify(window.__calc.getState())"));
console.log(state.expressions.list.map(e => e.latex));
console.log(JSON.stringify(await tab.errors()));        // {entries: [...]}; must be empty
await tab.screenshot({ path: "<dir>/verify.png" });
await tab.close();
```

Pass bar:

- The expression list and `graph.viewport` match the request.
- The screenshot shows the curves plus any labels, notes, tables, and sliders.
- A slider moves when its `latex` is changed with `setExpression({id, latex})`.
- `tab.errors()` has no entries. An undefined `Desmos` or an error at `calculator.js` means the script URL or key is wrong.

If a check fails, fix the page and rerun. Never report a graph you did not see render.

## 5. Report

Give file paths and how to open them (local URL, or host the HTML). State the limits that apply: pages using the demo key show a "powered by desmos" mark, and shareable `desmos.com/calculator/<hash>` documents cannot be created programmatically — only hosted HTML or state JSON.
