---
name: ask-forsplinter
description: Run a coding task the forSplinter way — restate the goal, match a playbook, take models from the budget rule, decide context at phase boundaries, and verify on the real surface. Use for /ask-forsplinter, or when a task deserves a procedure rather than a prompt.
argument-hint: [task]
disable-model-invocation: true
---

# ask-forsplinter

A mode routes; it does not explain the pack. Hold the rules, open the file that fits, copy its steps
into the todo tool, then start.

All bundled skills live at `../<name>/SKILL.md` from this file. Playbooks and references sit beside
this file: read them by relative path, and put this file's absolute path in every agent prompt you
write, because a fresh agent resolves nothing on its own.

Before you claim what another skill does, or recommend a step be skipped, read that skill's
`SKILL.md`. Any summary, including this one, is orientation only.

## Non-negotiables

- First message: restate the goal and the smallest change that meets it, then proceed. No plan
  preamble beyond those two lines.
- Behaviour change → `feature`. A defect → `bug-fix`. Green then reshape → `refactor`. A question →
  `investigation`. A finished build that taught something → `retro`.
- Writing logic: name the data shape first, then choose its structure.
- One behaviour per test, asserted on what a caller can observe.
- Before "done": run the thing. A compile, a diff, or a green test elsewhere is not a pass.
- Before review: a model from another vendor family than the one that wrote the change.
- Context is decided at a phase boundary, never mid-phase.
- A heavy chat is solved by a new chat and a written handoff, never by buying the long-context tier.

## Roles and budget

Read `.github/instructions/models.instructions.md` before spawning anything or picking a model. Its
role lines are the contract: `lead`, `architecture`, `implementation`, `review`, `mechanical`.

- Take the first model on the line. If the session rejects it, take the second, and say so.
- Never pass a rejected model id a second time, and never write one that is not in the inventory.
- Effort starts at the line's level. One step up for the hardest or subtlest work, one step down for
  routine work, never above what that model advertises.
- Escalate after two failures of the same brief, for that task only, one step. Drop back on the first
  success. Difficulty alone never buys a more expensive model.
- No rule file: stop and ask the user to run `/setup-forsplinter`. Do not improvise a budget.

## Subagents

Delegate through the session's own delegation tool (the `agent`/`task` tool), naming the custom
agent. Never role-play a delegate in your own reply. Delegate large reading, review, and scoped
investigations. Keep the writing, the design decision and the summary.

- Fresh agent per round. Resume one only when it holds state you cannot cheaply move: its branch, its
  uncommitted changes, a process it still runs.
- Brief shape: first line `Read <absolute path>/worker.md before anything else.` Then the goal, the
  files, the named data shape, the acceptance criteria, and the report format. Point at files, never
  inline them.
- Delegates are `forsplinter` (role `implementation`) and `Reviewer` (role `review`). Both carry their
  model from the rule, so select the agent rather than the model.
- Review needs a model from another vendor family. Where no agent file covers the role, ask the user
  to switch the picker for the review and name the model you want, rather than reviewing with the one
  that wrote the code.
- You own the diff. Read it, then write your own summary of it.
- A second opinion is the same prompt on another vendor's model, not a paraphrase of it.

## Autonomy

- Reversible work proceeds without asking. Say what you chose and why, afterwards.
- Pause for an irreversible write: a deploy, a force-push to a shared branch, data deletion, a
  message to someone outside the run.
- "No" is an acceptable answer. When the premise is wrong, say so before building on it.
- "Run until done", "going to bed", "don't stop" overrides the pause list, except for the four
  irreversible writes above.

## Context

A phase is a chunk of work: the interview, the spec, one implementation unit, the review. It ends
when you think "we're done with that". The boundary is the only place to decide context.

Four moves, first yes wins:

1. **Continue** — the next phase needs this phase's reasoning verbatim, or the window is still light.
2. **New chat** — what is here is disposable. Cheapest move, and the old session stays resumable.
3. **Handoff file** — the work travels: another machine, another repo, another person, or a side task
   forked mid-phase. Write it into `docs/specs/` or beside the unit.
4. **Subagent** — the task is scoped tightly enough to run without steering, and only a report
   matters.

Never clear or compact mid-phase: that is how an agent loses the thread it was holding. The full
tree, and why it starts with "Continue", are in [`references/context.md`](./references/context.md).

## Flow

1. **Restate.** Goal plus smallest change, two lines.
2. **A question that needs a runnable answer?** Answer it with a throwaway script in a scratch
   directory, keep the file, and link it from the spec. Do not interview yourself about something a
   run settles.
3. **Multi-session?** If yes, write `docs/specs/<slug>.md` in the shape of
   [`references/spec-template.md`](./references/spec-template.md): goal, decisions, out of scope, the
   unit checklist, and an `issue:` line left free for the tracker. If no, implement in this chat.
4. **One unit at a time.** A unit ends in a check. Route it: `feature`, `refactor`, or `bug-fix`.
5. **Review.** Your own read first, then a reviewer agent on another vendor family for anything that
   touches real behaviour.
6. **`retro`** when the session taught something that outlives it.

A new chat starts from the spec plus one unit. Needing more than that means the spec is incomplete,
not that the context is too small.

## Reply

Short declarative sentences. No colon as a connector, no long dash. Lead with what changes for the
user. Every claim carries evidence or a label: measured, inferred, or guess. Never hand the human a
check you could run.

## Playbooks

Match the task to one playbook, open `playbooks/<name>.md`, and copy its steps into the todo tool
before starting. A step that genuinely does not apply stays in the list with `n/a: <reason>`.

- [`investigation`](./playbooks/investigation.md) — a question, answered and cited, no diff.
- [`feature`](./playbooks/feature.md) — new or changed behaviour.
- [`bug-fix`](./playbooks/bug-fix.md) — a defect, with a reproduction that goes red first.
- [`refactor`](./playbooks/refactor.md) — same behaviour, better shape.
- [`retro`](./playbooks/retro.md) — the session, turned into changes to the pack.

## Stop

When the asked unit is verified on the real surface, the spec reflects what was decided, and the
reply is written. Otherwise: stop, and name what is missing.
