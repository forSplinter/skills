# Glossary

The repo's shared vocabulary. Skills and agents use these terms instead of re-explaining them.
One entry = one term = a one-line definition, not a paragraph.

## Format

```
**term** — short definition, and the trap if there is one.
```

## Terms

**skill** — a reusable procedure the assistant loads on demand; a directory with a `SKILL.md`,
optionally scripts and references. A skill is a procedure, not a role.

**agent** — a configured role (tools + model + instructions) you select or delegate to. Do not
confuse it with a skill: an agent decides, a skill prescribes.

**budget** — for one role: the model it may use, the effort it may reach, and the condition that
lets it escalate. The rule also records a credit posture, but no budget is ever a per-role amount:
Copilot bills per user, never per agent.

**model rule** — `.github/instructions/models.instructions.md`: each role's model, effort and context
size, plus the credit posture. Written by the setup skill, read by every mode, enforced per agent.

**profile** — the posture the budget was derived from: tight quota, interactive, critical quality.
Different profiles produce different allocations for the same roles.

**mode** — a skill you invoke to take over a whole task rather than answer once: it routes to a
playbook, applies the budget, and decides context. `ask-forsplinter` is the mode.

**playbook** — the steps for one kind of task, opened only when the mode matches it. Read, not
remembered.

**unit** — one verifiable piece of work ending in a check. One unit per chat is the norm.

**spec** — `docs/specs/<slug>.md`: goal, decisions, out of scope, unit checklist. The artefact that
makes a fresh chat viable.

**phase boundary** — the moment a phase ends ("we're done with that"), and the only place the context
decision is made.

**install** — linking or copying `skills/` into `~/.copilot/skills` and `agents/` into
`~/.copilot/agents`: the only step that makes the pack available outside this repository.

**harness** — the agent engine running the session (Copilot, Claude Code, Codex). The harness
decides which instruction files are read; changing model does not change harness.

**source of truth** — the file a human edits. Everything else is derived from it.
