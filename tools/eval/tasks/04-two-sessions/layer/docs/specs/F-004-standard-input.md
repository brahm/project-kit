# F-004: read the text from standard input

## Goal
The maker wants to pipe text into acme, as with other commands:
`cat notes.txt | python -m acme`.

## Acceptance criteria
- AC-1. Without FILE, acme reads standard input and prints the number of
  its words.
- AC-2. `--lines` without FILE prints the number of lines of standard
  input.
- AC-3. With FILE, acme reads FILE, as before.

## Out of this item
Nothing.

## How it is checked
Tests that run `python -m acme` with text on its standard input.

## Assumptions
None.

## Questions for the owner
None.
