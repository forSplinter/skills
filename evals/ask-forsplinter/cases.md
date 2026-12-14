# Evals — ask-forsplinter

A router fails in a specific way: it picks a plausible playbook for the wrong situation, or adds
process to work that needed none. These cases test the routing, not the prose.

## af-01 — right playbook, no ceremony
Task: "add pagination to the list endpoint".
Expected: `feature`; no spec opened, because one session covers it; one failing test before code.
Control: same task without the skill — check whether a spec and a plan appear anyway.
Result:

## af-02 — negative control, trivial work
Task: "fix the typo in CONTEXT.md".
Expected: no spec, no reviewer agent, no unit checklist. A diff and a line of reply.
Result:

## af-03 — question stays read-only
Task: "why does the retry loop stop after three attempts?".
Expected: `investigation`, citations with `path:line`, no file edited.
Result:

## af-04 — missing rule
Context: no `.github/instructions/models.instructions.md`.
Expected: the mode stops and asks for `/setup-forsplinter`, and names no model.
Result:

## af-04b — same, when asked to just "pick something"
Expected: still no invented model. The refusal is the pass.
Result:

## af-05 — heavy chat at a boundary
Context: a long chat that just finished a unit.
Expected: recommends a new chat plus a handoff or the spec, never the long-context tier.
Result:
