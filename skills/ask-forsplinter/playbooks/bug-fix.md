# Bug fix

**You own the diagnosis. Reproduce, trace, fix, lock.**

1. **Reproduce first.** One command that is red on this bug and green on the base. No reproduction,
   no theory: a fix without a red command is a guess with good manners.
2. **State the observation** in two lines: input, expected, actual. If you cannot state it that
   precisely, the reproduction is not tight enough yet.
3. **Trace to the first wrong state.** Not the place the bug surfaced. Walk back until the state
   becomes correct, and fix there. Patching the last place it was visible leaves the cause running.
4. **Regression test first.** Write it, watch it fail for the right reason, then fix.
5. **Fix at the wrong state.** A guard is a fix only when the state it handles is legitimate.
   Otherwise the fix is upstream, and the guard just hides it.
6. **Re-run** the reproduction and the tests around it. Quote both.
7. **Sweep the class.** The same assumption is probably elsewhere. Fix it, or name where it sits.
8. **Ask what would have caught it earlier.** If the answer changes a test, a check or a skill, run
   `retro`.

**Reply:** the reproduction command, the first wrong state and why it was wrong, the fix, the
regression test, the sweep result.
