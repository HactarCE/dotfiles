---
name: subagent-design-review
description: Use when asked to review, critique, or stress-test a design doc, implementation plan, spec, RFC, or architecture proposal before implementation — e.g. "poke holes in this plan", "is this ready to implement", "design review", "what's missing from this spec", or after writing a substantial design doc. Not for code review or prose-only editing.
---

# Subagent design review

An independent subagent reviews the design artifact for anything that blocks or misleads implementation; the parent verifies each critique, fixes clear defects in the doc, and asks the user about the rest.

## 1 — Locate the artifact

Take the path from the invocation when given. Otherwise infer from the current context: the design doc just written or edited, or the single obvious candidate passed or discussed in this session. Search `docs/`, `design/`, `plans/`, and markdown files with design intent only if the candidate is not already clear.

Read the artifact fully before spawning only if it is not already in context, or if the user mentioned external edits since you last saw it. Identify what it is for, its intended audience, and the implementation step it is supposed to enable.

If no artifact exists, or two or more candidates are equally plausible, ask the user for the path. Never review code or the conversation itself as a substitute.

## 2 — Spawn the review subagent

Use one `task` subagent (general-purpose) in a single `tasks[]` item. It must be read-only for this job: no edits, no builds, no tests, no code.

Give it the absolute path and the context it cannot recover: the next implementation step, the intended implementer, constraints or interfaces that cannot change, and any adjacent docs it should read. Do not point it at your own conclusions; the value is an independent reading.

Assignment:

```text
Read <path> in full. Also read the files it references, and where the doc makes
a checkable claim about the existing system, read the relevant source. Do not
modify, create, or delete anything; do not run builds or tests.

Find everything that makes this design not yet ready to implement:
1. Contradictory — two statements conflict, or the doc conflicts with the code
   or data it claims to describe.
2. Unspecified — an implementer would have to invent a decision: interface,
   ordering or precedence, error and failure paths, data shape, migration or
   rollback, ownership, defaults, concurrency, compatibility, tests or
   acceptance criteria.
3. Dubious — the approach plausibly fails, costs far more than stated, rests on
   an unsupported assumption, or dismisses an alternative without reason.
4. Not ready — missing prerequisites, unresolved dependencies, undefined scope
   or non-goals, or a decision disguised as an open question.

For each finding report:
- one-line title and class;
- exact location (file:line, section, or quoted phrase);
- what is wrong and why an implementer cannot proceed;
- for Unspecified, the decision that must be made;
- if a fix follows directly from the doc's own constraints, state it;
- confidence: verified in the repo, or inferred.

No style nitpicks, no praise, no summary of the doc, no rewritten sections.
Order by severity. If there is nothing substantive, say so in one line.
Report only to the parent agent; do not address the user.
```

## 3 — Triage every finding

Verify each finding yourself against the artifact and the repo. The subagent may be wrong, may have missed nearby text, or may be applying a different scope.

Classify into exactly one branch:

- **Discard** — incorrect, already specified elsewhere in the doc, out of scope, style-only, or a fix that would violate a stated constraint. Change nothing.
- **Fix** — good finding and the resolution follows from the doc's own constraints or verified reality. Edit the artifact now.
- **Ask** — good finding, but more than one reasonable resolution exists, or choosing requires a product, priority, or design decision. Do not edit yet.

The dividing line between Fix and Ask is certainty about the resolution, not severity. If two defensible fixes exist, it is an Ask.

When fixing:

- Preserve the document's voice and structure; insert the decision where an implementer will read it.
- Update every place the change affects, not just the first mention. If the fix cascades into an interface or section you cannot resolve from the doc, reclassify it as Ask.
- Do not add speculative scope or redesign parts the critique did not touch.

## 4 — Put open findings to the user

Present all Ask findings in one free-form message: location, the issue, why it blocks implementation, the plausible resolutions, and your recommendation. Do not use a structured question tool and do not edit these items before the user answers.

After the user decides, apply their resolutions.

## 5 — Verify and report

Check that every accepted finding is either changed in the doc or recorded as a user decision.

Report:

- the artifact path and what changed;
- one-line counts: findings, fixed, discarded, open;
- the open items and their status;
- anything you could not verify.

If the artifact had no substantive findings and nothing was edited, say that in one line and stop.

## When not to run this

- The artifact is an explicit sketch or exploration, not an implementation plan. Ask whether the implementation-readiness bar applies before reviewing.
- The request is code review. Use the reviewer agent instead.
- The path cannot be determined and the user has not supplied one. Ask; do not guess.
