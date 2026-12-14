# Project instructions

This repo holds the skills and agents the team hands to Copilot. It holds no application code.

## Rules

- One skill = one directory `skills/<name>/` = one `SKILL.md`. The `name` field must be
  **identical** to the directory name, otherwise Copilot ignores the skill with no error message.
- A skill describes **one** procedure. Two distinct entry points means two skills.
- The `description` carries both the "what" and the "when": it is the only text read before loading.
- No duplicate names across skills: the namespace is flat.
- Standing conventions live here; skills do not restate them.
- Domain vocabulary lives in `CONTEXT.md`. A term missing from the glossary gets added there rather
  than paraphrased.
- No secrets, no absolute paths baked into a skill, no hardcoded model name. A runtime brief may
  compute an absolute path; the file itself must never contain one. The model budget lives in
  `.github/instructions/models.instructions.md` and is written by `/setup-forsplinter`, never by hand.
- Before commit: `docs/checklist.md`.
- Scripts under `scripts/` are POSIX bash with no dependencies beyond coreutils, because they run in
  Git Bash on Windows and on macOS alike. `set -euo pipefail`, quoted expansions, `--help`, and exit
  codes 0/1/2. They must work with paths containing spaces, and never delete outside their target.
- A playbook step ends in something checkable. A step that does not apply stays with `n/a: <reason>`
  rather than being deleted, so the procedure cannot quietly lose a gate.
- The mode's role labels (`lead`, `architecture`, `implementation`, `review`, `mechanical`) are the
  same strings as the model rule's lines. Renaming one silently loses its budget.

## Commit conventions

`<type>(<scope>): <summary>` — `type` ∈ feat, fix, docs, chore; `scope` = the skill or agent
touched. Example: `feat(code-review): require execution evidence`.
