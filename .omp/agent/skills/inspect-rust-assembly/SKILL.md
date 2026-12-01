---
name: inspect-rust-assembly
description: Generate, extract, and explain optimized assembly for a Rust function. Use when a user asks to see compiler-generated assembly, understand optimization/code generation, inspect calling conventions, or compare source code with machine instructions.
---

# Inspect generated Rust assembly

Produce assembly that is reproducible, narrowly scoped to the requested function, and explained in terms of the source behavior. Do not treat one assembly dump as universal: output depends on the compiler, target, profile, flags, panic strategy, and whether the function is inlined or eliminated.

## 1. Establish the compilation context

Read the relevant source, `Cargo.toml`, workspace configuration, and any applicable build script before editing. Identify:

- the package and target (`--lib`, `--bin`, or a test/benchmark);
- the exact function, including generic parameters or trait implementation;
- whether the function is called in the selected target;
- the target triple, Rust version, profile, and relevant `RUSTFLAGS`/Cargo config;
- whether generated source is involved (do not edit generated output directly).

Before changing an exported symbol or changing its visibility, use symbol-aware references when an LSP server is available. Preserve the repository's existing conventions.

Record the compiler and host/target information:

```sh
rustc -Vv
cargo metadata --no-deps --format-version 1
```

Use the harness file/search tools for source discovery and assembly extraction; do not use shell `grep`/`rg`.

## 2. Build optimized assembly

Start without source changes:

```sh
cargo rustc -p <package> --lib --release -- --emit=asm
```

Adapt `--lib` and the package/target as necessary. Use `--target <triple>` only when the requested target differs from the host. Do not silently add `-C target-cpu=native`; if it is useful, run it as a separate explicitly labelled variant.

Locate the emitted `.s` file under the relevant `target/<profile>/deps/` directory. Search for the function's mangled symbol or label, then read only the function's line range. Do not dump the whole crate assembly.

If the function is absent, distinguish these cases:

- **dead code elimination**: the function is not reachable from the selected target;
- **inlining**: the function exists only inside a caller;
- **monomorphization**: the requested generic has no emitted instantiation;
- **wrong target/profile**: the assembly was emitted somewhere else;
- **symbol spelling**: the function is present under a mangled name.

## 3. Make a function inspectable when necessary

If the user permits minor code changes, use the smallest inspection-only change that makes a standalone symbol reliable:

```rust
#[inline(never)]
#[unsafe(no_mangle)]
pub(crate) fn target_function(...) -> ... {
    // existing body
}
```

For Rust 2024, `no_mangle` must use the `unsafe(...)` attribute syntax. Prefer `pub(crate)` over `pub` when the function does not need to become part of the public API. Do not add `extern "C"` merely for inspection: it changes the ABI and can change the generated code. `no_mangle` changes the symbol name, not the Rust calling convention.

Explain that:

- `inline(never)` preserves a standalone function boundary for this build;
- `no_mangle` makes the assembly label predictable;
- these attributes do not make optimized output universal;
- if the attributes are only temporary, revert them after collecting the dump unless the user wants reproducible inspection symbols.

For generic functions or methods where `no_mangle` is unsuitable, prefer a small non-generic wrapper or a throwaway caller. Do not alter generated files or add permanent test scaffolding solely to expose a symbol.

Rebuild after instrumentation and confirm the symbol is present. A successful `cargo rustc` build is evidence that the requested assembly was generated; it is not evidence that unrelated repository tests pass.

## 4. Present the assembly precisely

Show the requested symbol, including the prologue, hot path, return sequence, and any relevant cold/error path. It is acceptable to omit `.cfi`, `.loc`, alignment, and relocation directives, but say exactly what was omitted. Keep labels and branch targets when they help explain control flow.

State the assembly context immediately above the dump:

- compiler version and target triple;
- release/debug and optimization-relevant flags;
- whether inspection attributes were added;
- emitted assembly file and symbol name.

Do not present annotated pseudocode as if it were compiler output. If comments are added to an assembly block, clearly label them as explanatory annotations.

## 5. Explain source-to-assembly lowering

Map the important instruction groups back to source constructs:

- argument and return registers according to the target ABI;
- integer width changes (`wN` versus `xN` on AArch64);
- packed byte/bit-field extraction and recombination;
- loops that were unrolled or vectorized;
- branches removed through conditional moves/selects;
- inlined helper functions;
- bounds checks proven unnecessary or retained;
- stack slots caused by spills, panic handling, unwinding, or aggregate arguments;
- cold assertion/panic paths versus the normal path;
- calls that remain and why they remain.

For packed representations, explicitly account for endianness. Code using `to_ne_bytes`/`from_ne_bytes` is target-endian-dependent; do not describe a byte order as universal without checking the target.

For a function with pairwise sorting, masking, or small fixed arrays, expect LLVM to emit compare/select instructions and unroll fixed-size work. Verify each claim against the actual instructions rather than relying on what the source appears likely to compile into.

Call out important performance caveats:

- the assembly may change when the function is inlined into a real caller;
- `inline(never)` is useful for inspection but can alter surrounding optimization;
- panic strategy and debug information affect cold paths and stack frames;
- `target-cpu` and feature flags can produce materially different instructions.

## 6. Verify and report cleanly

Run the exact optimized compilation command used for the dump. If the function's behavior was changed, run the narrowest relevant test or a small smoke scenario. Do not run or report a full test suite as successful when unrelated existing `todo!()` or fixture failures occur.

When verification fails, report:

1. whether assembly generation itself succeeded;
2. the exact failing command or test;
3. the failure location and whether it is in the inspected function or unrelated code;
4. whether the assembly dump is still valid for the stated build.

Finish by stating any source changes made for inspection and whether they were retained or reverted.
