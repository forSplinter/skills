# Checklist before commit

Without CI, this list is the gate. Two minutes, by hand.

## Skills

- [ ] Directory name and `name` field are identical, lowercase with hyphens.
- [ ] The `name` exists only once across `skills/`.
- [ ] `description` is one sentence and says when to use the skill.
- [ ] Body has: principle, numbered procedure, rules, stop condition, expected output.
- [ ] Relative links (`./script.js`, `references/…`) point at files that exist.
- [ ] No model name, absolute path or secret (the model rule lives in
  `.github/instructions/models.instructions.md`).

## Agents

- [ ] `description` present (required by the Copilot schema).
- [ ] `tools` grants only what the role needs (a reviewer does not write).
- [ ] Every `skills:` entry matches an existing skill.
- [ ] Every `agents:` entry matches an existing agent.

## Instructions

- [ ] Every `.instructions.md` has an `applyTo` (without it, the rule never applies).
- [ ] The glob is relative to the workspace root, not to the `.github/instructions` folder.

## After the commit

- [ ] `Chat: Open Customizations` lists the skill / agent with no file error.
- [ ] New chat, natural request without naming the skill: it fires and respects the
  "Expected output" section.
