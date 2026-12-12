# Project log

The history of {{PROJECT_NAME}} from its first day, written to be read on
its own: what was done, each decision with its reason, and what each
decision led to. It is the source for posts about the project and for the
project page, and the long form of [decisions.md](decisions.md), which
keeps one row per decision.

This is a living document. [The timeline](#timeline) is built from the
pull requests merged into main; [the decisions](#decisions-with-their-reasons-and-consequences)
are written by hand. See [Keeping this log](#keeping-this-log).

Dates are the maker's local dates ({{TIMEZONE}}).

## {{PROJECT_NAME}} in one paragraph

What it is, who makes it and how (for example: one person who decides and
approves, with an AI model that writes the code, the tests and the
documentation), and where it stands.

## Why the project exists

In the maker's words where they exist.

## Timeline

Each change merged into main, newest first, with the description of its
pull request: what was delivered, the decisions it follows or assumed,
and what was left undone. `scripts/records.py` writes it between the
markers.

<!-- records: begin -->
<!-- records: end -->

## Decisions, with their reasons and consequences

### D-001: the target (YYYY-MM-DD)

Decision. ...

Why. In the maker's words where they exist.

What followed. The work it caused, what it ruled out.

Consequences. What it cost or saved, added when they show, even weeks
later.

## What changed direction, and what it cost

Decisions that replaced earlier ones, and the rework each caused.

## Where the project stands, and what comes next

Dated.

## Keeping this log

This log is one of the documents kept throughout the project, with the
inventory, the backlog register, the dashboard and HISTORY.md.

1. The timeline and [HISTORY.md](../HISTORY.md) are written once, as the
   title and the description of each pull request, which become the
   commit message on main when it is merged with squash.
   `python3 scripts/records.py` copies them here; never edit them
   between the markers.
2. When the maker takes a decision, or one is replaced, add it to
   [decisions.md](decisions.md) first, then here with its reason, in the
   maker's words where they exist, and its consequences. Never rewrite an
   old entry to fit a new decision: add the new one and say what it
   replaced.
3. When a consequence only shows later (an estimate missed, a decision
   that cost rework), add it to the decision it belongs to and to "What
   changed direction".
4. Keep the numbers dated.
