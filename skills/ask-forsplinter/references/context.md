# Phase boundaries

A **phase** is a chunk of work inside one chat: the interview, the spec, one implementation unit, the
review. The definition is deliberately fuzzy. A phase ends when you think "we're done with that".

The **boundary** between two phases is the only place the context decision belongs. Mid-phase there
is no decision: continue, or offload the rest to a subagent. Clearing or compacting mid-phase is how
an agent loses the thread it was holding.

## The four moves, in order

Work top to bottom. The first yes wins.

**1. Can you continue here?** Two things make the answer yes: the next phase needs this phase as a
primary source, or the window is still light enough for the next phase to fit. Interview → spec →
first unit is the standard yes, because the unit wants the reasoning verbatim, not a summary of it.
Continue costs nothing and loses nothing, so rule it out first.

**2. Is this context irrelevant to what comes next?** Exploration, dead ends, a finished unit: if all
of it is disposable, start a **new chat**. It is the cheapest move on the board and returns the whole
window. The old chat stays resumable, so the move is not one-way, but the loss is: clear a context
that mattered and the *why* behind the code is gone, and reading the diff back will not return it.

**3. Does the work travel?** A **handoff file** is for portability only: another machine, another
repo, another person, or a side task you found mid-phase and want to fork without derailing. Nothing
travelling means no handoff. Write the goal, the decisions and their reasons, what was tried and
rejected, the current state, and the next step. Point at files instead of pasting them.

**4. Can it run without you?** Scoped tightly enough that no steering is needed, and only a report
matters: send it to a **subagent** and leave this chat untouched. Review is the standard case.

If none of the four fits — relevant context, same place, you must stay in the loop — the honest move
in Copilot is still a **handoff file plus a new chat**. There is no compact command a skill can rely
on, so do not build a procedure that needs one.

## Primary and secondary sources

Every move except Continue turns the session as it happened into a summary of it:

| Move | Information | Noise | Room to move |
|---|---|---|---|
| Continue | full | lots | little |
| New chat | none carried | none | the whole window |
| Handoff | lossy, on purpose | little | plenty |
| Subagent | a report | none here | none needed |

You pay the lossiness only when staying costs more than it saves. That is why question 1 comes first.

## In this pack

- One unit per chat. Implementation starts from the spec plus that unit, nothing else.
- The spec at `docs/specs/<slug>.md` is the handoff artefact: it is what makes a fresh chat viable.
- Long context is a per-task purchase for `architecture`, priced at 2–5x input past the provider
  threshold. It is never how you survive a long conversation. A boundary is free; context is not.
- When a chat starts re-reading files it already read, and repeating conclusions it already reached,
  the window is heavy. That is the signal, not a token counter you cannot see.

These are judgement calls, not measurements. The value is in asking them in order, at the boundary
rather than in the middle of the work.
