# F-003: count the lines of a file

## Goal
The maker wants to know how long a text is in lines, as `wc -l` would say
it, without leaving acme.

## Acceptance criteria
- AC-1. `python -m acme --lines FILE` prints the number of lines of FILE
  and nothing else, and exits with 0.
- AC-2. A last line without a newline at its end is a line: a file that
  holds `a\nb` has 2 lines.
- AC-3. An empty file has 0 lines.
- AC-4. Without `--lines`, acme still prints the number of words.

## Out of this item
Reading from standard input is F-004.

## How it is checked
Tests that run `python -m acme` on files written for each criterion.

## Assumptions
None.

## Questions for the owner
None.
