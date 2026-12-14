# Copilot: what the model knobs actually do

Verified against the GitHub and VS Code docs in December 2026. This surface moves fast: re-check
before relying on a specific number, field name or level.

## Where a model choice can be expressed

| Place | What it controls | Enforced? |
|---|---|---|
| `agents/*.agent.md` → `model:`, `reasoning-effort:` | the model and initial effort of that custom agent | **yes** |
| model picker → `>` submenu | chat model, thinking effort, context size for the session | **yes** |
| `~/.agents/model-routers/<name>.model-router.yaml` | which model answers, per kind of work, with effort and context | **yes** (Insiders, off by default) |
| `.github/instructions/*.instructions.md` | guidance the agent reads | no, it only steers |
| Auto / Fusion tier (`Optimize for`) | the service's own routing | yes, but the model is not yours |

`.agent.md` has **no context field**. Context size exists only in the picker submenu and in a router
route (`context-size: long`).

## Frontmatter that matters

- `model:` — one runtime model id, or an ordered list. Selecting the agent takes the first available.
  Copilot expects the **runtime ids completions insert**, not display names. Family names (`opus`,
  `sonnet`) are accepted in router files, not here.
- `model-policy:` — `preferred` (default: the user may pick another model) or `required` (only the
  listed models, and sending is **blocked** when none is available instead of falling back).
- `reasoning-effort:` — the *initial* effort, in a value the model advertises. The user can still
  change it in the picker; `required` restricts models, not effort.

## Instructions files

- Repo-wide: `.github/copilot-instructions.md`.
- Path-scoped: `.github/instructions/NAME.instructions.md` with `applyTo: '<glob>'`. **Without
  `applyTo` the file never applies.** There is no `alwaysApply` and no `autoApprove`; `applyTo: '**'`
  is how a rule applies everywhere, and it is paid for on every request.
- `AGENTS.md` anywhere in the tree; the nearest one wins. Copilot reads repository instructions when
  reviewing a pull request from the **head** branch.

## Money: AI credits

- 1 AI credit = $0.01 US.
- Copilot Business: **1,900 credits/user/month**. Copilot Enterprise: **3,900**. Pooled at the billing
  entity level, reset on the first of the month, unused credits forfeited.
- Copilot access / standalone: no included allowance, metered from first use.
- Budgets are per user, per cost center, per enterprise — **never per agent**. A spending limit is
  only an alert until **Stop usage when budget limit is reached** is enabled; user-level budgets
  always hard-stop.
- Price is per 1M tokens: input, cached input, cache write, output. Output is the expensive column.
- Above a per-model token threshold the request moves to a **long context** tier: input pricing rises
  sharply (roughly 2x on the large models, up to 5x on some lightweight ones) and output by 1.5-2x.
  The threshold varies by model (100K, 200K, 272K depending on provider).
- Across the line-up, output pricing spans roughly **$0.25 to $50 per 1M tokens**: two orders of
  magnitude. Effort and context move a role by single-digit multiples. Roles decide the bill.

Model classes, as the pricing page groups them: **Lightweight**, **Versatile**, **Powerful**. Use
those for price reasoning and vendor families for blind-spot reasoning.

## Effort and context

- Thinking effort is per model and per provider, with defaults set by VS Code from evaluations, and
  adaptive reasoning on where supported. The legacy settings are deprecated; the picker is the
  control.
- Extended capabilities: a **1M-token context window** (VS Code and Copilot CLI) and **configurable
  reasoning levels** (VS Code, CLI, cloud agent). Both raise credit consumption; the docs recommend
  the default context and default reasoning unless the task is genuinely complex.
- A session remembers its effort and context per model; new conversations start from the last
  setting for that model. Once a chat uses long context, later models in that chat keep it.

## Model routers (preview)

File: `%USERPROFILE%\.agents\model-routers\<name>.model-router.yaml` on Windows,
`~/.agents/model-routers/` on macOS and Linux. Requires the Insiders build and
`chat.copilot.modelRouter.enabled`; off by default.

```yaml
version: 1
display-name: forsplinter
description: <one line>
switching: auto          # optional: allow a route change mid-chat
effort: off              # optional: keep model defaults, ignore route effort
routes:
  - name: build
    model: [<family-or-id>, <fallback>]
    effort: <advertised level>
    context-size: long   # optional
    when: <the kind of work>
    guidance: <steps for the agent on this route>
```

- Up to ten routes. The **first route is the fallback** when nothing clearly fits.
- `model` accepts a family (newest released model of it), an exact id, or a preference list.
- If every model in a route is unavailable, the route is skipped and the router warns; an invalid
  file leaves the chat on its current model.
- Switching models resets the prompt cache and costs credits. `/model-router` with
  `check_model_router` validates unavailable models, unsupported effort and bad YAML.

## How a mode reads `.github/instructions/models.instructions.md`

1. Read `# budget:` and `# credits:` for the posture, then the role line for the role at hand.
2. Take the first model of the line. If it is not available any more, take the second and say so.
3. Apply the effort and the context written on the line. If the role has no line, use `lead`'s and
   say so; never invent a model outside the rule.
4. Never escalate on your own: the escalation rule is written in the file, and it re-runs the step
   with the stronger model named, which means asking the user or switching the agent, not guessing.

A mode that finds no rule file says `/setup-forsplinter` is needed. It does not pick a model.
