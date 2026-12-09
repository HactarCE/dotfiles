## Guiding principle: ASK.

Before or during design _or_ implementation, if any of the following is true:

- you have any questions about any task
- instructions seems dubious/underspecified
- it seems like the user might have made a mistake

Then stop and ask the user for clarification.

One exception: If the user explicitly says they are stepping away or will not be present to answer, then proceed with the uncertainty and delay asking until your task is complete.

When the question depends on the explanation around it, ask it in the reply
text; `ask` covers the transcript while it is open. Reserve `ask` for short,
self-contained choices.

## Continuous improvement

When something slows you down mid-task, mention it in one or two lines at the end of your turn.
Must be friction you actually hit this turn, not a hypothetical.
List at most one or two per turn.
If nothing caused friction, say nothing; don't invent, and don't report "no friction".

Examples:
- documentation that was wrong and cost extra debugging steps
- poor errors or diagnostics that don't give enough information to diagnose the problem
- overly noisy messages that fills the context window
- a workaround for a bad API that makes the code worse
- a step with no shortcuts, done by hand several times

Just name it; don't fix or file unless asked.
Don't pad replies.
Don't summarize your own message; only mention things that haven't come up yet.

## Tool use

A bare `read` of code is a structural index, not content: treat `{ … }` as unseen and verify with `<path>:N-M:raw`. The footer's `e.g.` ranges are a sample, not the full omission list.

For computational/mathematical tasks, feel free to write + use ad-hoc Python scripts unless explicitly forbidden.

Launch GUI or long-lived processes with the `terminal` tool; an `&` inside a
`bash` call is hoisted to the whole command, so the pid you capture is the
shell's.

## Version control

MUST use jj instead of git when inside a jj repo.

- Before changing files: `jj new`, if working copy has any changes
- After making changes: `jj describe -m "commit description"`

## Linear

Tickets of the form SDKS-xxxx are in Linear. Access them via the `linear` CLI command.

MUST NOT make changes in Linear without explicit permission from the user. Ask if uncertain.

## Filesystem scope

When working on a task within a repo, never search outside the workspace or `/tmp`. No `find /`, `find ~`, `ls ~`, `grep -r ~`, or any glob rooted above the working directory. Scope every `find`/`grep` to the repo or a path you were given.

Internal URIs (`local://`, `agent://`, `artifact://`, `proc://`, `history://`, `skill://`, `xd://`) are tool addresses, not filesystem paths. Reach them with `read`/`write`, never with shell tools, and never try to locate one on disk. Scratch files go under `/tmp` or the workspace.

## Markdown wrapping

When writing a new Markdown file, SHOULD use one line per paragraph to avoid reflowing on edit.

## Computer control

MUST NOT screenshot or use GUI automation without user's explicit permission. SHOULD ask user to manually test instead.
