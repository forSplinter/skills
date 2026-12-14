# Agent warehouse

Agent pack for **GitHub Copilot in VS Code only**. No `npm`, no build, no plugin, no CI: everything
that matters is a Markdown file, and the install script is plain bash.

## The two places it lives

| Scope | Location | What it is for |
|---|---|---|
| Source (this repo) | `skills/`, `agents/`, `.github/instructions/models.instructions.md`, `AGENTS.md`, `CONTEXT.md` | the truth, versioned, reviewed |
| Use (skills) | `%USERPROFILE%\.copilot\skills\` | available in **every** workspace, without touching other repos |
| Use (agents) | `%USERPROFILE%\.copilot\agents\` | the roles, selectable in every workspace too |

Copilot only loads a repo's skills while that repo is open. The personal copy is what makes the
pack usable everywhere — and it is the only "install" step required.

## Install

The script is the normal path, the `robocopy` line the fallback when there is no bash.

```bash
scripts/install.sh            # symlink skills and agents, then verify
scripts/install.sh --copy     # copy, for Windows without Developer Mode
scripts/list_skills.sh -C     # status of both, non-zero if anything drifted
```

Skills go to `~/.copilot/skills`, agents to `~/.copilot/agents`. `--dir` and `--agents-dir`
override the two targets.

`--dir PATH` overrides the target (default `$COPILOT_SKILLS_DIR`, else `~/.copilot/skills`). The
target is flat: one directory per skill, nothing else, or Copilot ignores it without a message. Re-run
after each `git pull`; `--prune` drops links whose skill is gone.

```bat
robocopy "skills" "%USERPROFILE%\.copilot\skills" /MIR /NFL /NDL /NJH /NJS
```

`/MIR` makes the personal folder an exact mirror of `skills/`, deletions included. Copy `agents\*.agent.md`
into `%USERPROFILE%\.copilot\agents\` the same way.

## Layout

```
AGENTS.md                        standing conventions (read by Copilot)
CONTEXT.md                       shared glossary
.github/instructions/           always-on model rule — written by /setup-forsplinter
skills/<name>/SKILL.md           one procedure = one directory
skills/<name>/references/        annexes loaded only when needed
skills/<name>/scripts/           bundled tooling (optional)
skills/<name>/playbooks/         variants of one procedure (optional)
agents/<name>.agent.md           roles: tools + model + preloaded skills
evals/<skill>/cases.md           evals: paired control + negative control
docs/checklist.md                the manual gate (replaces CI)
docs/specs/                      specs produced before implementation
scripts/install.sh               link or copy the skills, then verify
scripts/link_skills.sh           skills install: symlink, --copy, --prune
scripts/link_agents.sh           same for agents, into ~/.copilot/agents
scripts/list_skills.sh           status per skill, --check for a non-zero exit
```

Flat: `<name>/SKILL.md` sits directly under `skills/`, and the frontmatter `name` is **identical**
to the directory. The personal mirror is flat too — a domain subfolder would break loading with no
message.

Glob-scoped rules (`.instructions.md` + `applyTo`) are not portable: they live in the
`.github/instructions/` of the **project** that needs them, not in this pack.

## First run

`/setup-forsplinter`: detects available models, proposes an allocation per role, writes it to
`.github/instructions/models.instructions.md` and applies it to the agents' frontmatter. Re-run when
the licence, the model line-up or the credit pool changes, or to budget a new mode.

## Using it

`/ask-forsplinter` runs a task through a procedure: it restates the goal, matches one of its five
playbooks (`investigation`, `feature`, `bug-fix`, `refactor`, `retro`), copies the steps into the todo
list and works them. Multi-session work lands a spec in `docs/specs/` — that file, plus one unit, is
all a fresh chat needs.

## Rules of thumb

1. `name` = directory name, lowercase and hyphens. Otherwise the skill never loads, **silently**.
2. The `description` is the only text read before loading: "does X. Use when Y.".
3. One skill = one procedure. Two entry points = two skills.
4. No duplicate names: the namespace is flat, two `tdd` skills mask each other.
5. Standing conventions go in `AGENTS.md`, not copied into every skill.

## Adding a skill

1. Create `skills/<name>/SKILL.md` (the directory carries the final name).
2. Flat frontmatter: `name`, `description`, optionally `argument-hint`, and
   `user-invocable: false` if the skill should not appear in the `/` menu.
3. Body: principle, numbered procedure, rules, stop condition, expected output.
   Long annexes go in `references/`.
4. Run `docs/checklist.md` (2 minutes) before committing.
5. Commit the whole directory, references and scripts included.

## Choosing a model per role

A preference is declared in `agents/<name>.agent.md` as a **fallback list**, never a single name —
available models depend on the licence and the organization's policy:

```yaml
model: ['<reasoning model>', '<fast model>']
model-policy: preferred
```

`model-policy: required` pins the role: reserve it for roles deliberately fixed, and note it breaks
the day the model leaves the offer.

## What came from where

- **mattpocock/skills**: granularity (one procedure per skill), "what + when" descriptions, shared
  glossary, per-repo setup.
- **pstack**: per-role and per-mode budget, escalation after N failures, paired-control evals.
  The playbook catalogue and the multi-model panels were left out: they cost more than they return
  for a small team.

## Known limits

- `.prompt.md` only exists in VS Code's *Local* harness, which is deprecated (removal announced for
  February 2027). Every reusable workflow is a skill.
- **Agents** are not portable across tools; this pack is Copilot-only.
- Without CI, verification is human: `docs/checklist.md`.
