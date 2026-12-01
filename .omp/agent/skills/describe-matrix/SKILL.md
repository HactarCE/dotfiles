---
name: describe-matrix
description: Clean up a square transformation matrix (any size) polluted with floating-point noise. Use when a matrix contains values like 0.9999999999999996 or -5.551115123125783e-17 and the user wants it rounded to exact values, displayed with clean integers or rationals, and briefly explained in terms of the rotation/reflection it represents. Preserves layout and the column-major convention.
---

# Clean up a numeric transformation matrix

Cleans a flat array representing a square transformation matrix by rounding
floating-point noise back to exact values, displaying it cleanly, and briefly
explaining the transformation it represents. Use for matrices produced by
composition of rotations/reflections, where accumulated FP error leaves values
like `0.9999999999999996` (intended `1.0`) and `-5.551115123125783e-17`
(intended `0.0`).

## Assumptions

- An `n×n` matrix **always represents a linear transformation of `n`-dimensional
  space** — it acts on `n`-vectors as a linear map. It is never a projective
  transformation of `(n-1)`-dimensional space, even when its extra row/column
  look like homogeneous/projective coordinates. So a 4×4 matrix transforms
  points in 4-space, not projective 3-space; treat every element as part of one
  `n×n` linear map, and explain the transformation in `n` dimensions.
- It is **column-major** (GLM/OpenGL convention): for an `n×n` matrix, column
  `j` occupies elements `[j*n .. j*n+n-1]`, so element `[i][j]` = `flat[j*n+i]`.

## Steps

1. **Keep the value order and flat layout intact.** Do not re-sort, re-pad, or
   change the sequence of numbers. You may reformat whitespace for readability.

2. **Round every element to the nearest exact value.** For each number:
    - If it is within ~1e-15 of an integer, write that integer
      (`0.9999999999999996 → 1.0`, `-5.551115123125783e-17 → 0.0`).
    - If it is within ~1e-15 of a common rational like `±1/2`, `±√2/2`, `±√3/2`
      (rotation angles at 45°/60°/30°), round to that exact value too.
    - Otherwise keep it unchanged.

3. **Sanity-check the result** so you don't round away a real transformation:
    - The linear (rotation/reflection) block's rows and columns must be
      orthonormal.
    - Determinant `+1` ⇒ proper rotation; `-1` ⇒ reflection (or an odd
      composition). Flag whichever applies.
    - Do not force-zero a real translation column.

4. **Display the cleaned matrix** using integers or rationals when cleaner than
   floats, preserving the column-major arrangement. Examples: `1.0 → 1`,
   `0.5 → 1/2`, `-0.7071067811865476 → -√2/2`. Keep `0` as `0` and avoid
   `-0`.

5. **Give a brief explanation of the transformation** in plain geometric terms
   — what rotation or reflection (or composition thereof) the matrix performs,
   with axis and angle for rotations, mirror plane/line for reflections.
   Describe it in terms of the geometric operation, not a matrix-theoretic
   label.

## Example

Input (flat, column-major):

```
[
    -5.551115123125783e-17, 0.9999999999999996, -5.551115123125783e-17, 0.0,
    -4.718447854656915e-16, 5.551115123125783e-17, 0.9999999999999996, 0.0,
    0.9999999999999996, 5.551115123125783e-17, 4.996003610813204e-16, 0.0,
    0.0, 0.0, 0.0, 0.9999999999999996,
]
```

Column-major, the 4×4 reads (columns from each group of four elements):

```
[ 0  0  1  0 ]
[ 1  0  0  0 ]
[ 0  1  0  0 ]
[ 0  0  0  1 ]
```

The 3×3 linear block is `[[0,0,1],[1,0,0],[0,1,0]]`, determinant `+1`.
Explanation: a proper rotation of **120° about the (1,1,1) axis** — it maps
`x → y`, `y → z`, `z → x` (the coordinate axes rotated as a cycle), with the
translation part exactly zero.
