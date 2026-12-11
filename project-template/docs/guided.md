# The guided procedure

`docs/kit.toml` sets the profile of this project. With `profile =
"guided"`, follow these steps at every task, in this order, on top of the
rules of [AGENTS.md](../AGENTS.md); `scripts/status.py` repeats their
titles when a session starts. With `profile = "frontier"` they are
available and not required: the rules alone apply. Changing the profile
is changing that line.

Do not skip a step because the task looks small. A step that does not
apply is named in the report as skipped, with the reason.

1. **Find what is known.** Read the state (`python3 scripts/status.py`),
   then `python3 scripts/brain.py find WORDS` with the words of the task.
2. **Plan.** Follow `plan-task-set`: the list of what the task needs, in
   order, before the first change. Each item has its inventory row.
3. **Specify.** When the behaviour of an item is not fully defined,
   follow `specify-work` before building it. A choice the owner did not
   make is recorded with `python3 scripts/kit.py decide ... --assumed`.
4. **Build in small steps.** One item at a time. After each change, run
   the tests of what you changed, and fix a failure before the next item.
5. **Validate.** Before calling an item done, follow
   `validate-against-reference`: the test or the reference that shows it
   works, cited by the item's id.
6. **Review.** Run `python3 scripts/review.py classify`. When it asks for
   a review, follow `open-code-review` and `security-review` and fix what
   they find.
7. **Close.** Follow `close-task-set`: `python3 scripts/kit.py done`, the
   line in `HISTORY.md`, the entry in the project log, the dashboard, and
   `scripts/check-all.sh` until it passes.
8. **Report.** Follow `report-to-owner`: the result first, the decisions
   you assumed, what was left undone and where it went, and what you
   skipped.
