---
name: setup-forsplinter
description: Configure which Copilot model each role runs, at what reasoning effort and context size, and how much AI credit it may burn. Detects the entitled models, writes the always-applied model rule and each agent's model line. Use for /setup-forsplinter, "configure forsplinter models", "forsplinter budget", or when the licence, model list or credit pool changes.
argument-hint: [mode | role=model]
---

# Setup forsplinter

Write `.github/instructions/models.instructions.md`, an always-applied rule that records the model,
effort and context size each forsplinter role runs at, then mirror it into `agents/*.agent.md`,
which is the only place Copilot actually enforces a model choice.

## Steps

### 1. Detect available models

Run `Chat: Manage Language Models`. The Language Models editor lists every model this account can
run, with its capabilities, context size, billing detail and visibility, and filters on
`@capability:agent` for the models a custom agent may use. That editor is the dependable source; the
model picker is the shortcut.

For each model you keep, select it in the picker and open the `>` submenu: it shows **that model's**
effort levels and context options. Advertised levels differ by model and provider, so no ladder in
this skill is universal.

If you cannot reach the editor, ask the user to paste the models they have access to. Never write an
id you have not confirmed available. `Auto` is always valid: it is the service's routing, not a slug,
and you cannot set effort or context on it.

Note whether an organization-managed default (the picker shows `Managed by organization` on
`chat.defaultModel`) already pins new chats. Then say it: a per-role map the chat model ignores is
worse than no map.

### 2. Load the current state

The default role-to-model mapping is the rule shape in step 5. If
`.github/instructions/models.instructions.md` exists, read its `# budget:` line and its role values
and treat them as the current choices; otherwise start from those defaults. Read `agents/*.agent.md`
too, and compare: a role whose agent file and rule disagree is drift, and you resolve it in this run.

A line whose role is not in step 5, such as `planner` or `researcher`, is from a retired role. Drop
it. A role naming a model the account no longer has keeps its line but needs a replacement, marked.

Every other value is the user's choice and stays, including `Auto` and any second model in a list.
Tell the user which values you replaced. Overwriting a budget silently is the fastest way to lose
trust in the tool.

Then ask once for the credit situation, as a numbered choice rather than free text:

1. `1,900 credits/user/month — Copilot Business`
2. `3,900 credits/user/month — Copilot Enterprise`
3. `metered — Copilot access or standalone, no included allowance`
4. `unknown`

The pool is shared across the billing entity, resets on the first of the month, and unused credits
are forfeited. A pool burned in week two does not come back, so `unknown` is treated as the tightest
option, not the loosest. One credit is one US cent.

### 3. Budget, table, confirmation

**(a) Ask for a budget.** Prefer a numbered choice over free text, and name the current budget when
the rule records one. With no rule, say that `medium` is the default.

- `large — top advertised effort, long context on architecture only, strongest model per role`
- `medium — one step down, default context everywhere`
- `small — cheapest usable model per role, lowest advertised effort, default context`

A "step" is the next level the model itself advertises: never assume a fixed ladder, because the
level a model exposes are its own. If the level you want is not advertised, take the nearest one
below it, and say so.

**(b) Apply it.** Build the working table from the role defaults in step 5, and on a re-run keep any
role the user changed by model, effort or context. Move every role's effort by the budget: `large`
keeps its target, `medium` goes one step down, `small` goes two. Roles at the bottom stay there.
Models move with the budget too: `large` takes the strongest available in the role's class, `small`
the cheapest usable, `medium` the one in between. Context size does not move by budget — long context
is per-task and only `architecture` may request it.

The model dominates the bill and the effort does not. Output pricing across the current line-up runs
from roughly $0.25 to roughly $50 per million tokens, two orders of magnitude, while one effort step
or one long-context switch moves a role by single-digit multiples. Spend on roles, not on tokens.

Five roles, with the class each one deserves:

| role | decides | volume | model class | effort | context |
|---|---|---|---|---|---|
| `lead` | routes the task, picks the procedure | very high | versatile, mid price | default | default |
| `architecture` | arbitrates design | low | powerful, top of the line-up | one step up | long, on request |
| `implementation` | writes the code | high | code-capable, mid to high | default | default |
| `review` | finds what the author missed | medium | **another vendor family** than implementation | one step up | default |
| `mechanical` | renames, formats, extraction | very high | lightweight, cheapest usable | lowest | default |

**(c) Show the roles and confirm.** Show every role with its model, effort and context, and mark any
model not in the detected set as needing a choice. Ask whether to accept as is or change specific
roles, offering only detected models plus `Auto`. Prefer a numbered choice over free text.

Three rules that do not get negotiated:

- **`review` never shares a vendor family with `implementation`.** A model reviewing its own family
  inherits its blind spots; changing family is what surfaces the defect. Two models from one vendor
  count as one family even when their prices differ.
- **`lead` never runs the most expensive class.** It is the highest-volume role and decides nothing a
  top-tier model decides better.
- **Long context is a per-task decision, never a role default.** Past the provider threshold it can
  multiply input pricing two to five times, and once a chat has used it the rest of that chat keeps it.

### 4. Validate

Before writing anything:

- every real model is in the detected set, and the effort is one that model advertises;
- `review` and `implementation` sit in different vendor families;
- `lead` is not on the most expensive class;
- at most two models per role, in preference order;
- `model-policy: required` only where the list holds at least one available model: `required` blocks
  sending when none is, instead of falling back;
- `context-size: long` absent everywhere except a justified `architecture` line.

If a chosen model is not available, stop and ask again. Never write a plausible id.

### 5. Write the rule

Write `.github/instructions/models.instructions.md` in the shape of
[`references/copilot-models.md`](./references/copilot-models.md). `applyTo: '**'` is the always-on
flag in Copilot, there is no `alwaysApply`, and an `.instructions.md` without `applyTo` never applies
at all. Overwrite the whole file so re-runs stay idempotent. Shape:

```markdown
---
description: forsplinter per-role model choices (read on every request, enforced per agent)
applyTo: '**'
---
# forsplinter model configuration. One line per role. Delete a line to fall back to the default.
# A model here is what the agent reads; agents/<role>.agent.md is what Copilot enforces. Keep both equal.
# defaults: 3
# budget: medium (one step down)
# credits: 1900/user/month, shared pool
lead: <id>, <fallback>; effort <level>; context default
architecture: <id>, <fallback>; effort <level>; context default
implementation: <id>, <fallback>; effort <level>; context default
review: <id>, <fallback>; effort <level>; context default
mechanical: <id>, <fallback>; effort <level>; context default
```

`defaults: 3` is the schema version: bump it when the line shape changes, and read a file without it
as an older setup whose values are old defaults, not choices.

Then mirror it into `agents/*.agent.md`: `model: ['<id>', '<fallback>']`, `reasoning-effort: <level>`
when the model advertises it, and keep `model-policy: preferred`. Do not touch the tools or the body:
the budget changes an agent's power, not its role.

A role with no agent file keeps its line here and stays **advisory**: say so out loud. Nothing
enforces it, and a rule that looks enforced but is not is worse than no rule at all.

The mapping from role to file, for the two that exist:

| role | agent file |
|---|---|
| `implementation` | `agents/forsplinter.agent.md` |
| `review` | `agents/reviewer.agent.md` |

A new agent file joins this table in the same commit, or its role silently keeps running on whatever
the session happens to use.

### 6. Verify and report

Tell the user the rule was written, that agents were updated, and that both apply to new sessions.
Re-running this skill updates them in place. Verify `Chat: Manage Language Models` shows the model
lines, and open one new chat per changed agent. Report the allocation table and the values you
replaced.

## What Copilot enforces, and what it only reads

- **Enforced:** `model:` and `reasoning-effort:` in `agents/*.agent.md`; the picker's effort and
  context for the chat model; organization policy.
- **Read, not enforced:** everything in `models.instructions.md`. It steers the agent; it does not
  switch a model.
- **Not expressible at all:** a per-role credit cap (budgets are per user, per cost center, per
  enterprise, never per agent); a context size on an agent (picker or router route only); an
  escalation on failure (the mode re-runs the step naming the stronger model).
- **Auto and Fusion:** when the chat runs Auto or Fusion, the service picks the chat model and the
  tier is the lever (`Optimize for`: Efficiency, Balance, Intelligence), not a model name. Per-role
  models still apply to agents and subagents.

## New mode

`setup-forsplinter <mode>` adds **one row per role** to the rule and switches the active mode line.
It never rewrites existing modes: a budget history is what lets you roll back when a mode turns out
too expensive. A mode is only budgeted if it already exists somewhere, otherwise the row is fiction.

Role labels are the contract with the mode skill: `lead`, `architecture`, `implementation`, `review`,
`mechanical`. Use them verbatim; a renamed role is a role that silently loses its budget.

## Stop

When the rule holds the credit posture, the budget line and one line per role, and every
`agents/*.agent.md` agrees with it. Otherwise: stop, and name what is missing or has drifted.
