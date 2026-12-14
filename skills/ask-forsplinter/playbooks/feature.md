# Feature

**You own the design. Plan, verify, review.** Delegate only what is cleanly scoped.

1. **Name the data shape** before any logic: what is being added or changed, and the structure that
   holds it. A state machine over scattered booleans, a table over branching, a typed model over a
   repeated shape assumption.
2. **Trace the surface** the change touches: entry points, callers, existing tests. Read them before
   writing anything. A change that ignores a caller is not finished, it is early.
3. **Spec or inline.** If the mode has not decided: more than one session of work means
   `docs/specs/<slug>.md` with the unit checklist, otherwise one unit here. Do not open a spec for a
   change you can verify in one run.
4. **Failing test first.** Assert the behaviour from the caller's side, run it, and quote the red
   output. A test that has never failed proves nothing.
5. **Smallest change to green.** No abstraction for a second caller that does not exist yet, no flag
   nobody asked for.
6. **Verify on the real surface.** The real command, page, or payload. Quote the output. "Inconclusive"
   and "wrong surface" are not passes.
7. **Read your own diff.** Dead code, error paths, domain naming, tests that cannot fail. Fix what you
   find before asking anyone else to look.
8. **Review** by a model from another vendor family when the behaviour is user-visible.
9. **Update the spec**, if one exists, with what changed, what was decided and why, and what remains.
   A spec that describes the plan but not the outcome is a liability for the next chat.

**Reply:** what changed, the evidence it works, the decisions you took alone, what remains open.
