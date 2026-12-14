# Spec template

`docs/specs/<slug>.md` is what makes a fresh chat viable: it carries the decisions, so the next chat
does not have to re-derive them, and it carries the units, so it knows where it is.

```markdown
# <slug>

issue: <free text: tracker key or link, optional>
status: draft | active | done
updated: <YYYY-MM-DD>

## Goal

One paragraph. What is true after this that is not true now.

## Out of scope

- <the thing a reader will assume is included and is not>

## Decisions

| decision | why | when |
|---|---|---|
| <the choice made> | <the reason that still holds next month> | <date> |

## Units

- [ ] <unit> — check: <command or observation that ends it>
- [ ] <unit> — check: <...>

## Tried and rejected

<what was attempted, what it cost, why it lost. The next chat reads this before it reads the code.>
```

Rules: one unit per line, every unit ends in something checkable, and a decision whose reason you
cannot state in one line did not get decided. Keep the file under a page; a spec that grows past it is
two specs.
