---
name: find-and-fix-typos
description: Search a repository for spelling typos, curate the real misspellings out of domain-specific false positives, fix the genuine ones (comments/docs, user-facing strings, identifiers, locale keys), and add a typos.toml whitelist. Use when the user asks to find or fix typos / spelling errors across a codebase, clean up scans from the `typos` spell checker, or set up a per-repo spelling whitelist.
---

# Find and fix typos in a repository

End-to-end workflow for spell-checking a codebase with [`typos`
(crate-ci/typos)](https://github.com/crate-ci/typos), separating real
misspellings from domain vocabulary, fixing the genuine ones, and whitelisting
the rest. Works for any language typos supports; includes Rust-specific notes
where the fix mechanics differ.

## Guiding principles

- **A scan is a list of candidates, not a list of bugs.** Most hits in a mature
  codebase are domain terms (identifiers, notation, acronyms). Never "fix" a hit
  without reading its source line in context.
- **Curation before editing.** Group hits by token, decide each token's fate
  (genuine / borderline / false positive) with evidence, then act. Report and ask
  before mass-editing — see [Decide before acting](#decide-before-acting).
- **Respect repo conventions.** Read the repo's agent/contributor docs
  (`AGENTS.md`, `CONTRIBUTING.md`, crate READMEs) first for formatter commands,
  commit rules, and where user-facing strings live.

## Step 1 — Ensure the tool exists

```sh
typos --version              # e.g. "typos-cli 1.48.0"
```

If missing, install one of:

```sh
cargo install typos-cli      # Rust users
brew install typos-cli       # macOS
```

Prebuilt binaries and other channels are listed in the project README.

## Step 2 — Scan and capture

Run from the repo root and capture machine-parseable output:

```sh
typos --format brief . | tee /tmp/typos_all.txt
```

`--format brief` emits one line per hit:

```
./path/to/file.rs:LINE:COL: error: `misspeld` should be `misspelled`
```

Some hits offer several suggestions separated by commas. Files/dirs matching
`.gitignore` are skipped by default.

## Step 3 — Reduce to a token histogram

Do **not** read hundreds of raw hits. First count by token to see what the bulk
is:

```sh
sed 's/.*error: `//; s/` should be .*//' /tmp/typos_all.txt | sort | uniq -c | sort -rn
```

Typically a few tokens dominate (a project abbreviation repeated hundreds of
times) and a long tail are one-off real typos. Triage the dominant tokens
first — silencing one of them removes most of the noise.

## Step 4 — Classify every token

For each token, look up the actual source line and decide which category it is.
`typos` reports file:line:col, so print the line:

```sh
# for a given token T, show each hit's source line
grep "error: \`T\`" /tmp/typos_all.txt | cut -d: -f1,2 | while IFS=: read -r f l; do
  printf '%s:%s | %s\n' "$f" "$l" "$(sed -n "${l}p" "$f")"
done
```

Categories, and what each implies:

| Category | Tell | Action |
|---|---|---|
| **Domain identifier** | token is a chunk of a symbol (`nd_euclid`, `NdEuclidCamera`, `NDIM_ND`); consistent across many files | false positive → whitelist |
| **Notation / data code** | token inside a data/asset/string literal (`"FPR"`, `[1, "IY"]`) | false positive → whitelist |
| **Deliberate obfuscation** | scrambled fixture/test data (`dhr_ist`) | false positive → whitelist |
| **Prose typo in comment/doc** | whole English word in `//`, `///`, `//!`, README | genuine → fix |
| **User-facing string** | inside a UI label, error/help message, or translation | genuine → fix (affects displayed text) |
| **Identifier typo** | misspelled exported symbol, struct/field, or **locale/translation key** | genuine → fix with a rename, not a text replace |
| **Spelling variant** | e.g. `vertexes`, `unparseable` — valid-but-less-common | borderline → ask |

Useful cross-checks:

- A token flagged only inside identifiers is usually intentional; a token in
  standalone prose is usually a real typo.
- A one-off real typo classically lives in a doc comment (`/// Returns the index
  of the coefficent ...`).
- Watch for typos the tool's dictionary **misses** (`promordial` for
  `primordial`): you may spot them while reading context. Mention them, but do
  not silently expand scope.

## Step 5 — Decide before acting

Present a categorized report: genuine (with file:line and the fix), borderline,
and false positives. **Ask the user** which categories to fix, and whether they
want report-only or fix mode, unless they already said so. Genuine fixes are
usually safe; borderline ones (`vertexes`, `assum`, coined verbs like
`direct-producted`) change tone or domain wording and deserve a yes/no.

For borderline/awkward phrasing the user wants kept, offer a rephrasing that
preserves meaning without reading like a typo (e.g. "This type cannot be
direct-producted." → "This type is not itself a direct product.").

## Step 6 — Fix the genuine typos

- **Comments / docs**: straightforward string replacement. Do each occurrence.
- **User-facing strings**: change the text, then check for snapshot tests or
  locale files that pin the old wording.
- **Identifiers / locale keys**: use a rename, not a blind text replace —
  `lsp rename` (Rust/TS/etc.) or the language's refactor tooling, so every
  callsite follows. If the identifier is a translation key, rename it in **both**
  the locale file and its usage(s); e.g. `show_remaining_peices_with_style` in
  `en.kdl` + `L.piece_filters.show_remaining_peices_with_style` in Rust. Generated
  bindings (if any) come from the locale keys at build time, so keeping both
  sides consistent is enough.

After editing, run the repo's formatter (Rust: `cargo +nightly fmt`) — but first
note it may also reformat the user's unrelated uncommitted work; if so, tell them
rather than trying to hide it.

## Step 7 — Whitelist the false positives in `typos.toml`

Create `typos.toml` at the repo root listing the intentional/borderline tokens so
future scans are clean:

```toml
[default.extend-words]
nd = "nd"     # "N-dimensional" (NdEuclid*, nd_euclid, NDIM_ND)
Nd = "Nd"
ND = "ND"
ba = "ba"     # shader vector identifiers
BA = "BA"
FPR = "FPR"   # move/sticker notation code
IY = "IY"
ist = "ist"   # deliberate scrambled test data
vertexes = "vertexes"  # accepted plural of "vertex"
```

Pattern is `token = "token"` (marking it as already-correct).

### Critical gotcha: use `extend-words`, not `extend-identifiers`

Tokens embedded in code identifiers (`nd` in `nd_euclid`, `Nd` in
`NdEuclidCamera`) are still reported through the **word** dictionary — typos
splits identifiers and checks the pieces as words. `[default.extend-identifiers]`
therefore does **not** silence them. Put them in `[default.extend-words]`.

Verify the classification with the debug modes:

```sh
typos --words       path/to/file   # shows tokens checked as words
typos --identifiers path/to/file   # shows tokens checked as identifiers
```

The token should appear under whichever mode lists it; whitelist it in the
matching table (in practice, `extend-words`).

Only whitelist tokens you have explicitly decided are correct — a permanent
whitelist also hides future occurrences of the same string.

Other config levers: `[default] extend-ignore-re = ["regex"]` for
context-sensitive cases; `--exclude <GLOB>` for paths; `[default] extend-ignore-*`
variants. Do **not** add CI wiring unless the user asks.

## Step 8 — Verify

```sh
typos .                      # expect zero findings
```

Also re-run only the whitelist-sensitive paths if useful:

```sh
typos --format brief . | grep error | wc -l   # 0
```

If the repo has tests/snapshots touching the changed strings, run those. Report
what you verified. Leave the user's pre-existing uncommitted changes alone; a
large `git diff` is expected in a dirty tree and is not caused by the typo work.

## Notes and pitfalls (learned)

- **Config filename**: `typos.toml` at the repo root is auto-discovered (so is
  `.typos.toml`). Confirm discovery by running plain `typos .` after writing it;
  use `-c typos.toml` to test a file explicitly.
- **Bulk-parse output**: process `--format brief` lines with `awk`/`sed`/a small
  script rather than eyeballing; long bash `while read` loops over process
  substitution can appear to hang — prefer Python/`awk` for parsing.
- **Don't fix the tool's false positives**: an identifier like `Nd` is not a
  typo; renaming the whole `NdEuclid*` family would be a huge, wrong change.
- **Ask on borderline**: spelling variants and coined domain words are the
  user's call.
