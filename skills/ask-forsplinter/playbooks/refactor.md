# Refactor

**You own the shape. Behaviour stays put.**

1. **Pin the behaviour.** Existing tests, or characterization tests added before you touch anything.
   Without a green baseline, a refactor is a rewrite with a nicer name.
2. **One structural unit per commit**: extract, inline, rename, move, split. Each unit ends green and
   is reviewable on its own.
3. **Migrate callers, then delete the old path** in the same wave. Leaving both alive is how a
   codebase ends up with two ways to do everything.
4. **No new abstraction without a second real caller.** Deep modules earn their interface from use,
   not from anticipation.
5. **Verify** the full suite plus the real command. The diff should be behaviour-neutral; any
   behaviour change is its own commit, in its own playbook.
6. **Read the diff for intent**: is every line explainable as "same behaviour, better shape"? A line
   you cannot explain that way does not belong in this diff.

**Reply:** what shape changed, the baseline that proves behaviour is unchanged, what was deleted,
what remains.
