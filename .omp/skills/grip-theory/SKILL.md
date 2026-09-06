---
name: grip-theory
description: Understand and reason about Grip Theory and Laminated Theory, the twisty-puzzle model used by hypercubing.xyz (see docs/theory/grip-theory/). Covers attitudes, grips, grip signatures (active/inactive/blocked), twists, bandaging/fudging/jumbling, position-vs-orientation, indistinguishable pieces/orientations, and lamination. Use when explaining how a twisty puzzle (or a grip-theory passage) behaves, simulating moves, or comparing the "Slightly Wrong" vs "Formal" grip-theory documents. Prefers the Slightly Wrong document's vocabulary.
---

# Understanding Grip Theory

Grip Theory is an alternative to the standard "track sticker permutations" model
of twisty puzzles. Instead of modeling the puzzle as a whole, it models each
**piece on its own** by answering two questions about it at any moment:

1. *Which regions of space does the piece currently occupy?* (its grip signature)
2. *How is it rotated relative to solved?* (its attitude)

Then the whole puzzle is just the list of pieces. This handles bandaged and
jumbling puzzles gracefully and gives language for things like piece isolation
in solving strategies.

Terminology below follows the "Slightly Wrong" grip-theory document unless noted.
(That page is deliberately loose/intuitive; the "Formal" page adds exact
group theory. Prefer the Slightly Wrong terms when talking to people, and only
reach for Formal terms like *stabilizer*, *orbit*, or *wreath product* when
precision demands them.)

## Mental model first

Picture a 3×3×3 not as 54 stickers but as 27 whole 1×1×1 cubes. Mark, on each,
the stickers that exist on the real puzzle (corners get 3, edges 2, centers 1,
core 0). Forget about pieces exchanging stickers; instead imagine each cube
rotating on its own, and use the marked faces to tell where it belongs.

Key subtlety to internalize: **a twist moves the pieces inside a region, not the
region itself.** Doing `R` rotates the pieces sitting in the `R` layer; the `R`
region (its location) stays put. This is why a twist "stabilizes" its grip.

## Core concepts

- **Grip** — a region of space you can turn (a thing the grip group can permute).
  On a 3×3×3 the grips are the 6 faces `R, U, F, L, D, B`.
- **Twist** — turn a grip by a rotation that keeps that grip (region) fixed; the
  rotation *stabilizes* the grip (maps the region onto itself). Pieces in the
  grip move; the region doesn't.
- **Grip group** — the set of all twist rotations plus everything you get by
  composing/inverting them. It acts on (permutes) the grips. For the 3×3×3 it is
  the 24 rotations of a cube.
- **Attitude** — a piece's current rotation relative to its solved state. It is
  an element of the grip group. (Only well-defined when pieces and orientations
  are distinguishable — see [Indistinguishables](#indistinguishables).)
- **Status of a grip on a piece**:
  - **active** — the piece is inside the grip's region;
  - **inactive** — the piece is outside it;
  - **blocked** (bandaged puzzles only) — the piece *straddles* the grip (part
    inside, part outside). Added in [Bandaging](#bandaging).
- **Grip signature** — the status of every grip for a piece. Casually we say a
  piece "**has**" a grip when that grip is active on it.
  - *current* grip signature = what it is right now;
  - *solved/initial* grip signature = what it is in the solved position.
  As a piece moves its current grip signature changes: it equals the initial one
  transformed by the current attitude (active grips follow the piece).
- **Puzzle** — a grip group, the set of grips it acts on, and a set of pieces
  (each piece defined by its initial grip signature, which dictates how it moves).
- **Puzzle state** — an attitude for each piece.
- **Applying a twist** — take every piece *active* on that grip and compose its
  attitude with the twist rotation; i.e. rotate all the pieces in that grip.
- **Solved** — a piece is solved when its attitude is the identity (do-nothing)
  rotation; the puzzle is solved when all pieces are. (Supercube caveat.)

*Grip signatures vs Formal vocabulary:* what Slightly Wrong calls the "grip
signature" (esp. the set of active grips) is what the Formal doc calls the "set
of active grips" / "set of solved grips." Same idea.

## Worked example: the 3×3×3

- Grip group = 24 cube rotations; 6 grips = the 6 faces.
- Active-grip examples: URF corner `{U,R,F}`; UF edge `{U,F}`; F center `{F}`;
  core `{}` (empty).
- Attitudes per piece type (only some are reachable for a given piece):
  corners 8 positions × 3 orientations = 24; edges 12 × 2 = 24; a center is
  fixed in place, so 1 × 4 = 4; the core 1 × 1 = 1.
- E.g. run `R U R' U'`: the piece that started at URF (initial `{U,R,F}`) ends
  at DRF (current `{D,R,F}`) with a `z`-rotation attitude. The initial signature
  `{U,R,F}` moved to `{D,R,F}`.

## Position and orientation

A piece often has many attitudes with the *same* grip signature (e.g. a corner
at DRF can be spun three ways). Split the attitude:

- **Position** — the part that affects the grip signature (i.e. *where* the
  piece is, as captured by its active grips).
- **Orientation** — the part that does *not* affect the grip signature (the spin
  in place).

Counting: number of positions × number of orientations = number of attitudes
(this is orbit–stabilizer; Formal spells it out). Corner: 8 × 3 = 24.

## Indistinguishables

Attitudes-as-single-rotations assumes a **super** puzzle where every piece and
orientation is distinguishable. To model indistinguishable orientations (e.g.
3×3×3 centers) or indistinguishable pieces (e.g. 4×4×4 centers), a piece keeps a
**set** of attitudes — a superposition of all mutually indistinguishable
attitudes, with one element per way the piece could count as solved.

- The grip signature is *never* superposed: it is fixed by the piece's physical
  location.
- A piece is solved iff its attitude set contains the identity rotation.

## Extensions

### Bandaging
Grips can also be **blocked** on a piece — the piece straddles the grip (part of
it inside, part outside). If a grip is blocked on any piece, that grip cannot be
turned (turning it would split the piece).

### Fudging
Just make up the grip group / geometry; it need not correspond to real physical
cuts.

### Jumbling
Some twist (or a composition of twists) is an *irrational angle*, so the grip
group is infinite, and since the grip group must permute the grips, there must be
infinitely many grips. In practice almost all of them are permanently blocked, so
you can pretend the extra grips are blocked on every piece and get an equivalent
puzzle.

## Laminated Theory

Lamination is a reformulation of Grip Theory (both can describe the same puzzles;
each fits some puzzles more naturally). Use it when a puzzle is organized into
coordinate-like directions with several layers each (e.g. `n×n×n` puzzles).

- When grips share the same stabilizer (e.g. `R` and `L` on a 3×3×3 — both spin
  about the same geometric axis), group them into an **axis**. An axis is a block
  of grips; the axes partition the grips (a block system).
  - On the 3×3×3 it is more useful to think of 9 layers: `R`/`M`/`L`,
    `U`/`E`/`D`, `F`/`S`/`B` (three axes, three layers each).
  - Layers of an axis are disjoint and (in the geometric picture) fill space;
    abstractly a layer is just a symbol.
- The grip group permutes **layers**, in a way that reduces to permuting axes:
  if a group element sends one layer of axis `A` to a layer of axis `B`, it sends
  *all* of `A`'s layers to `B`.
- Instead of active/inactive/blocked per grip, a laminated grip signature is a
  **set of active layers** (all others inactive), with at least one layer per
  axis.
- A **twist** is a rotation on a set of layers within a *single* axis that
  stabilizes those layers (keeps their regions fixed). It pointwise-stabilizes
  the axis.
- A twist is **blocked** if some piece has, on the twist's axis, at least one
  layer the twist affects *and* at least one it doesn't — i.e. the turn would
  split the piece.
- Applying a twist: rotate all pieces active on any of the turned layers.

**Blocking in lamination (the subtle part).** In the one-layer-per-axis model a
piece never straddles, so lamination is doctrinaire. The blocking generalization
lets a piece occupy a **set** of layers on an axis (it can span several). A
spanning piece is read per layer-grip, not by unioning its layers:
- wholly inside a turned layer ⇒ that grip is **active**;
- straddling a cut (occupies both the turned and an adjacent unturned layer) ⇒
  **blocked**;
- not touching the turned layer ⇒ **inactive**.

This makes blocking-lamination *strictly more expressive* than blocking grip
theory: grip theory can only say a grip is atomic-blocked, while lamination can
natively express "these adjacent layers must move together." Translating such a
piece back to grip theory can require a separate grip for every co-moving subset
of layers. Jumbling also works in lamination via infinitely many axes.

### Grip Theory ↔ Lamination translations
- **Grip Theory → Lamination:** give each grip its own axis with two layers
  (active / inactive). A piece occupies the active layer on the axes of the grips
  it has. A *blocked* grip is represented by occupying *both* layers of that
  grip's axis (so any turn of that grip would split the piece).
- **Lamination → Grip Theory:** (non-blocking case) one grip per layer; the grip
  group acts on these grips the same way it acted on layers.

## Terminology pitfalls (learned the hard way)

- **"Axis"** means a lamination *block of grips* (e.g. `{R,L}`) — a coordinate
  direction. Do **not** call a single twist grip (like `R` or `U`) an "axis";
  that wording is an old misuse. In basic grip theory the thing you twist about
  is just a grip.
- **"Layer"** is overloaded: it can mean a physical layer of a puzzle, a
  lamination *layer* (symbol/region within an axis), or "adding layers to a
  puzzle by adding more grips" (grip-theory `1R`,`2R`,…). When a passage uses it,
  ask/note which sense.
- **The region doesn't move; the pieces do.** A twist stabilizes the grip region;
  it rotates the pieces currently inside it.
- **Blocked ≠ active.** A piece straddling a grip is blocked on it, not active.
- **Supercube caveat:** single-attitude language silently assumes distinguishable
  pieces/orientations; for non-super puzzles fall back on superposition
  (Indistinguishables).

## How to use this skill

To reason about or explain a puzzle (or interpret a grip-theory passage):

1. **Fix the framing.** Identify the grips and grip group; ask which framework the
   user means (basic grip theory vs lamination) and whether the puzzle is
   doctrinaire, bandaged, fudged, or jumbling. Use Slightly Wrong vocabulary
   unless the user wants Formal precision.
2. **Describe pieces by their initial grip signatures**, then a state is just the
   pieces' current attitudes (equivalently, each piece's current signature =
   initial signature acted on by its attitude).
3. **Simulate a twist** by rotating all pieces active on the turned grip/layers,
   remembering to update each piece's attitude.
4. **Check legality** for bandaged/blocked states: a twist is illegal if it would
   split a piece (any grip it turns is blocked on some piece, or a piece spans
   the turned and unturned layers of an axis).
5. **If you get confused**, state your confusion and ask a concrete disambiguating
   question rather than guessing — e.g. which "layer" sense, whether a piece is
   super/distinguishable, or which framework the piece belongs to.
