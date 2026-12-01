---
name: improve-agent-config
description: Run an end-of-session retrospective that converts what this session actually taught into durable improvements to agent configuration and repo documentation. Covers repo knowledge, workflow knowledge, stale/contradictory/redundant context files, and gaps in skills and settings. Use when the user asks for a session retro or wrap-up, asks to improve agent setup / AGENTS.md / repo docs after finishing work, or asks to review context files for drift. Reports findings for approval first; never edits until the user approves specific items.
---

# Improve agent configuration and repo docs

Turn session experience into durable context for future agents, without padding
context files with things that are already discoverable.

## Contract

- **Report first, edit nothing.** No file modification until the user approves
  specific items. Approval may be "all of them"; per-item approval still means
  apply only those.
- **Every item needs evidence.** Cite what in this session produced it (a
  command that failed, a wrong turn, a correction from the user, a file read)
  plus the exact file/section it changes.
- **Durable only.** Report a finding only if it will still be true and useful
  next week, in this repo, for an agent that was not in this session.
- **Never invent.** If you did not observe it, it is not a finding. Do not
  record guesses about user preferences, unverified claims about the toolchain,
  or "best practice" advice.
- **Nothing sensitive.** No credentials, tokens, private paths (beyond the
  config locations themselves), personal data, or names.
- **Context files are paid for every turn.** Prefer one precise line over a
  paragraph; prefer deleting an existing line over adding a new one.
  A finding that adds more text than it saves has to earn its place.
- **Respect the existing voice and structure.** Propose edits in place, in the
  file's current style.

## Step 1 — Read the current state, not your memory of it

Your memory of "what AGENTS.md says" is exactly what drifts. Read the sources:

- **Repo context**: every `AGENTS.md` in the project (root and nested), plus any
  other agent/contributor docs the repo uses (`CONTRIBUTING.md`, `README.md`,
  `docs/`, build scripts, `justfile` / `Makefile` / package scripts).
- **Global context**: `~/.omp/agent/AGENTS.md`, and the `SKILL.md` of each
  skill in `~/.omp/agent/skills/`.
- **Settings**: check `cfg://` only when a finding concerns harness behavior
  (tool approval, edit mode, model roles). Do not enumerate settings for their
  own sake.
- **Session**: the current conversation is the primary evidence. For a long or
  compacted session where exact wording matters, consult `history://<id>`.

If a doc updated mid-session (by you or the user), that is the version to
reason about.

## Step 2 — Mine the session

Walk these categories; each has a distinct bar.

| Category | Qualifies | Does not qualify |
|---|---|---|
| **Repo knowledge** | Non-obvious, repo-specific facts that cost you time: where generated files live, which crate owns what, a quirky build step, an invariant a test enforces, a trap in the API. | Anything readable from the source, README, or `--help` in one lookup. Architecture a fresh agent would infer in 30 seconds. |
| **Workflow knowledge** | Explicit user preferences and corrections ("use jj, not git"; "don't run the formatter"; "ask before touching X"), and process steps that were discovered rather than documented. | Preferences you inferred from a single request. Task-specific instructions ("change the color of this button"). |
| **Stale docs** | A doc, comment, or instruction that is now wrong, and was *not* fixed during the session. | Anything already corrected in this session. Docs you merely suspect are stale without checking the code. |
| **Contradictions** | Two context sources (or two sections) that disagree on a command, path, convention, or policy. Report both sides with quotes and locations. | Apparent conflicts that dissolve on closer reading (different scopes, different tools). |
| **Redundancy** | The same instruction duplicated across files, or a context line that restates something an agent gets for free (auto-loaded files, tool output, skill text). Safe to delete without losing information. | Repetition that is deliberate (a safety rule restated in a nested file where the root is not loaded). |
| **Config gaps** | A missing or overlapping skill, a skill whose description fails to trigger on the task you just did, or a `cfg://` default that actively hindered the work. A documented repo command that no longer exists is a *stale docs* finding, not a new category. | New skills whose existing skill already covers the task. Wishes that need user buy-in on scope. Anything needing repo automation you were not asked to add. |

Also capture, in the same spirit: anything that actively wasted time in this
session (bad error message, missing diagnostic, an undocumented invariant) where
a one-line note would have prevented it.

## Step 3 — Filter and place

For each candidate, run these checks:

1. **Counterfactual.** Would a fresh agent without this note plausibly take the
   same wrong turn? If no, drop it.
2. **Already covered.** Search the current context files for the topic. If it is
   covered, the finding is "the existing line is buried/misplaced", not a new
   line.
3. **Correct destination.**
   - Repo fact, repo command, repo convention → that repo's `AGENTS.md` or the
     relevant doc.
   - Cross-project workflow preference → `~/.omp/agent/AGENTS.md`.
   - Repeated multi-step procedure → a skill, not a context file.
   - Harness behavior → `cfg://`, with the setting named.
4. **History exclusion.** Brainstormed-and-rejected or implemented-and-removed
   decisions stay out, *unless* the absence would otherwise look like a
   mistake. Then state it as the current rule plus one clause of why.
5. **Shortest form.** Write the proposed line. If it is longer than the value it
   adds, tighten or drop it.
6. **Merge duplicates.** Several weak candidates on the same topic become one
   item.

Never re-propose something the user declined earlier in this session.

## Step 4 — Present the report

Group by target file, highest impact first. One block per item, in this shape:

```
[1] CONTRADICTION — AGENTS.md (## Commands) vs CONTRIBUTING.md (## Tests)
  Both claim the test command, and they differ:
    AGENTS.md:   cargo nextest run --workspace
    CONTRIBUTING: cargo test --workspace
  Evidence: `cargo test --workspace` in this session skipped the doctests that
  caught the failure at crates/x/src/lib.rs:88.
  Proposed: keep `cargo nextest run --workspace` in AGENTS.md; delete the
  CONTRIBUTING line or point it at AGENTS.md.
  Confidence: high — verified by running both.
```

Include, per item: category, target file and section, the exact current text
(quoted), the proposed replacement, the session evidence, and confidence
(verified / inferred). For stale docs, quote the wrong line and show the correct
replacement.

For a proposed new skill, state the procedure that repeated, why no existing
skill covers it, and the trigger sentence you would put in `description`. Do not
write the body until the item is approved.

End the report with:

- a **"checked, nothing to report"** note naming the sources you read and found
  clean — so the user knows the coverage, not just the gaps;
- a short **priority list** if there are more items than the user will read
  carefully (high = wrong instructions or repeated time sink; low = wording).

Do not pad. If the session produced nothing worth changing, say so in two lines
and stop. A report of three verified items beats fifteen speculative ones.

## Step 5 — Apply approved items

Only after approval:

- Apply exactly the approved items, smallest edit each, in the file's existing
  style. Do not sneak in adjacent "improvements".
- For a contradiction, use the version the user chose. Delete the loser rather
  than leaving a softened duplicate.
- For redundancy, delete the line; do not comment it out.
- Do not create a new skill unless the user approved that specific item. An
  approved skill proposal is written as
  `~/.omp/agent/skills/<name>/SKILL.md`: directory and frontmatter `name` match,
  `description` states the trigger conditions (not just the topic), body follows
  the shape of the existing skills. Report it as a proposal first.
- Do not commit, stage, or run `jj describe`/`git commit` for these edits unless
  asked; leave the changes visible to the user for review.
- If applying an item reveals a second-order inconsistency (a reference to a
  deleted line, a command that no longer exists), stop and report it instead of
  fixing it unasked.

Verify: re-read each edited file, confirm the changed instruction is unambiguous
on its own, and run any command the new text now instructs the user to run (or
say you could not).

Report what changed, what was declined, and what remains open.
