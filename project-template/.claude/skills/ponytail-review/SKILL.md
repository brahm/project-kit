---
name: ponytail-review
description: Use before the last commit of every set of tasks (close-task-set runs it on the whole change), and whenever the owner asks for a review of a change. Reviews it like the senior developer who gets paged when it breaks - correct, safe, holds under load, tested, fast, lean - reading the code the change touches, not only the diff.
---

<!-- Adapted from ponytail by Dietrich Gebert (https://github.com/DietrichGebert/ponytail), MIT licence.
     The kit runs it at a moment of its process instead of on a command. -->

# Review a change

Review the change like the senior developer who will be paged when it
breaks, by [docs/review.md](../../../docs/review.md). It runs by itself
before the last commit of every set of tasks (`close-task-set`), and
whenever the owner asks for a review. Give it in full.

## Understand first

- Review what the owner names: uncommitted or staged changes, a branch, a
  pull request, or files. Nothing named, or run by `close-task-set`: the
  whole change against the main branch (`git diff main...HEAD` plus what
  is uncommitted).
- Read the diff, then the code it touches: the callers of every changed
  function, the functions it calls, the tests, the acceptance criteria it
  cites (`docs/specs`) and the decisions it touches.
- Trace the real flow: where data comes in, what is stored, what goes out.
  A change can break code it does not touch: when a signature, a return
  value or a behaviour changes, grep every caller.
- Find the expected load (README, deploy config, `docs/goals.md`): one
  person running a script, or many users at once. Judge scale against it.

## Then

Look, check and write the findings as [docs/review.md](../../../docs/review.md)
says. The review changes no code. Run by `close-task-set`, fix every Must
fix and Should fix before the last commit, or move one to the backlog
with its reason (`defer-work`); the report to the owner gives the verdict.
