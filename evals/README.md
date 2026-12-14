# Evals

An untested skill is a hypothesis. Per structural skill, this folder holds a set of tasks that
shows whether a change improves behavior instead of degrading it.

## Procedure (borrowed from pstack)

1. **Pilot**: two or three representative tasks, run before any change.
2. **Paired control**: the same task without the skill. If the control does as well, the skill adds
   nothing.
3. **Negative control**: a task where the skill must not fire.
4. **Deterministic checks first**: tests pass, lint is clean, the expected file exists. Model
   judgment is only for what cannot be checked mechanically.
5. **Blind comparison**: both outputs are anonymized and judged in both orders (verbosity bias).
6. **Record**: what was measured, the result, and what was dropped.

## Case format

```markdown
## <id> — <title>
Task: the exact request, without naming the skill.
Expected: the verifiable criteria.
Control: yes/no, and the variant without the skill.
Result: filled in at run time, never guessed.
```
