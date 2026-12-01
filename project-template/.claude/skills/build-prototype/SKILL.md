---
name: build-prototype
description: Use to recommend, and on the owner's yes build, a throwaway prototype - at the end of start-project when the project has a screen or rules of state the owner has not seen yet, in specify-work when the open question is how something should look or behave, and whenever the owner asks to see it before it is built. Answers one question of design with something to click, records the verdict as a decision, and keeps the prototype out of main.
---

<!-- Adapted from the prototype skill of mattpocock/skills by Matt Pocock
     (https://github.com/mattpocock/skills), MIT licence. The kit offers it
     at moments of its process and records the verdict as a decision. -->

# Answer a question of design with a throwaway prototype

A prototype is throwaway code that answers one question. It costs time
and the owner's quota, so it is **offered, not imposed**: say in one line
what question it would answer and what it would take, and build it only
when the owner says yes. Offer it at most once per question.

1. **Name the question** in one sentence, in the owner's words, and pick
   the shape that answers it:
   - "Do these rules feel right?" (states, steps, what is allowed when):
     one HTML file the owner opens with a double click, by
     [LOGIC.md](LOGIC.md).
   - "What should this look like?": three to five variants that differ in
     structure, not colour, switched by a bar at the bottom, by
     [UI.md](UI.md). In a project with no screens yet, all variants live
     in one HTML file with fixed sample data; in a project with screens,
     on the page that will host them.
   If the question is unclear and the owner is away, take the shape that
   matches the code around it and write the assumption at the top.
2. **Keep it throwaway and visible as such.** Its name holds `prototype`,
   it runs with one command or a double click, it keeps its state in
   memory, it has no tests and no polish, and it shows the whole state
   after every action. It never reaches real data, real accounts or a
   paid service.
3. **Work on a branch** `prototype/NAME`, never on `main`. It is not a
   set of tasks: it gets no inventory row, no review and no pull request.
4. **Hand it over** with how to open it and what to look at. The useful
   answers are "that should not be possible" and "the header of B with the
   list of C": change the prototype until the owner can decide.
5. **Record the verdict** with `record-decision`: the question, the answer,
   and the branch that holds the prototype. Fold what was validated into
   the real work (the inventory rows, the specification of the item);
   the logic module of a logic prototype can be lifted into the code, but
   a screen is rewritten properly. Delete nothing on the branch: it is the
   source of the decision.
6. **Report** with `report-to-owner`: the question, the verdict and what
   changed in the plan.
