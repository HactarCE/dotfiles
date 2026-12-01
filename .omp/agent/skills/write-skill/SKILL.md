---
name: write-skill
description: Author a new skill or rewrite/reorganize an existing one so the procedure makes the most sense to an agent. Use when asked to create a skill, turn a workflow or repeated procedure into a skill, improve a skill's structure or wording, or audit a skill that misfires or never triggers.
---

# Write a skill

Produce a skill that an agent can follow without the conversation that produced it. A skill is a procedure, not a record of what happened: it states what to do, when, and in what order.

## Contract

- **Never invent procedure.** Every step, threshold, command, and gate comes from the user, from the codebase, or from a run you actually performed. Mark anything uncertain and ask.
- **Rewrite for the agent reader, then ask.** A first draft is raw material. Reorganize it for the reading order an agent needs, then put open questions to the user before finalizing (see step 6).
- **Evidence over assertion.** If the skill tells an agent to run a command, run it once. If it claims a file layout, read the tree.
- **Omit what the agent already has.** Do not restate harness behaviour, tool descriptions, or generic engineering advice. A line earns its place only by changing what the agent does.
- **Short.** `SKILL.md` is loaded into context on every use. Push bulky examples and variant detail into directly linked files under the same skill directory.

## 1. Establish the task and its triggers

Before writing anything, answer:

- What task does the skill serve, stated as the user would ask for it?
- What must an agent see to know the skill applies? Name the phrases, file types, commands, and situations.
- What goes wrong when an agent does this task without the skill?
- Which parts are already documented, and which did someone learn by getting burned?

Triggers belong in the frontmatter `description`, because that is the only text an agent sees before loading the body. Body text cannot compensate for a description that fails to match.

## 2. Check the destination

- **Repo fact, command, or convention** → the repo's `AGENTS.md`, not a skill.
- **Cross-project preference** → `~/.omp/agent/AGENTS.md`.
- **Multi-step procedure with decisions and ordering** → a skill.
- **One-off instruction** → no artifact; just do the task.

If an existing skill already covers the territory, extend it instead of adding a second skill that competes for the same trigger.

## 3. Interview for the missing material

Ask the user rather than guessing when any of these is unstated:

- the usual starting state and the expected end state;
- branches the procedure takes and how the agent chooses between them;
- steps that must not be skipped, reordered, or automated;
- approval gates and destructive actions;
- what a correct result looks like, and what evidence proves it;
- what the agent should do when a prerequisite is missing.

Batch the questions. Do not proceed to drafting with a blank in a step that changes behaviour.

## 4. Draft the body

Structure it as decisions and actions, in the order an agent encounters them:

- Open with the outcome the skill produces, in one or two sentences, so the agent has a target.
- One section per phase; each phase states its trigger, the action, and what completion looks like.
- Imperatives with an explicit subject where it matters ("the parent agent", "the subagent").
- Branch on observable conditions, not on judgement the agent cannot check.
- Put a warning immediately before the action it governs.
- End with verification: the commands or observations that show the work succeeded, and what to report when they fail.
- State the cases where doing nothing is correct, so the agent does not manufacture work.

Prefer a numbered flow over prose paragraphs. Use a table only for genuine parallel comparison.

## 5. Reframe for an agent reader

Rewrite the draft rather than transcribing the user's narration. Apply these transformations:

- **Narration → procedure.** "We found that X" becomes "Check X" or "X is true because …; do not assume otherwise."
- **Implicit ordering → explicit.** Rename sections by phase, and number them if the order is load-bearing.
- **Undifferentiated text → decision points.** Any place an agent must choose becomes a stated condition with one branch per outcome.
- **Buried rules → their point of action.** A constraint that applies at step 4 moves to step 4.
- **Rationale → one clause.** Keep the reason a rule exists only where the agent might otherwise deviate; the reason justifies the rule, so it stays adjacent to it.
- **Hedges → either a rule or nothing.** "Consider", "might", "as appropriate" give an agent no behaviour. Delete them or commit to the requirement.
- **Mixed audiences → split.** Do not mix instructions for the user, the agent, and a subagent in the same paragraph.

Then check the result by reading it as an agent with no memory of this conversation: can you find your first action, the constraints on it, and the way to know you are done?

## 6. Ask before finalizing

Always end the drafting phase with an explicit question to the user, in this shape:

- **Unclear** — list anything you inferred or had to guess, with the reading you chose.
- **Should be added** — list steps, failure modes, or gates you think are missing.
- **Should be removed** — list content that duplicates other docs, restates harness behaviour, or is too specific to matter next week.

Wait for answers before writing the final file, unless the user asked for a complete draft without further questions. If they did, still list the same three items after the draft.

## 7. Write and verify

Layout is strictly one level deep; nested paths are not discovered:

```
~/.omp/agent/skills/<name>/SKILL.md
```

- Directory name and frontmatter `name` match, lowercase `[a-z0-9-]`.
- The raw `name` contains no `/`.
- `description` is present and states triggers, not just the topic.
- Assets are referenced relatively or as `skill://<name>/<path>`; absolute paths and `..` are rejected at read time.

Verify by reading the skill through its own URI (`read skill://<name>`), confirming any command in it runs, and checking that the description matches the phrasing from step 1 rather than a summary of the body.

A newly written skill is not discoverable until the skill index reloads. After writing the file, ask the user to run `/reload-plugins`, then read the skill back. If the read reports `Unknown skill`, the reload has not happened: prompt for it again rather than concluding the layout is wrong.

If the reload happened and discovery still misses the directory, check the layout before the frontmatter: a nested `group/name/SKILL.md` is the usual cause.

## 8. Hand off

Report the final path, the trigger sentences you chose, and any item the user left unresolved. A run through `tighten-docs` is worthwhile for a long body, but check its edits against this skill's contract: tightening must not drop a constraint or a warning.
