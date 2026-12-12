# Using this template

This repository is a starting point for a project developed by a maker
who decides and approves, with coding agents that plan, write and document.
It carries:

- the rules (`AGENTS.md`) and the documents they rely on (`docs/`);
- nineteen skills (`.claude/skills/`);
- a Second Brain of notes (`docs/brain/`) and a backlog register;
- a progress dashboard generated from the repository;
- checks that fail when a record falls behind.

1. Create the new repository from this one (GitHub: "Use this template"),
   or copy the folder.
2. Open your coding agent in it and say what you want to build.

The agent sees that the project has not been started: `AGENTS.md` says
so, and `scripts/status.py` prints it when a Claude Code session starts.
It then follows the `start-project` skill by itself. It runs
`./init-project.sh` to fill the placeholders and asks only what blocks
the plan. It writes the goals, the decisions, the inventory and the
roadmap, and fits the rules, the skills and the checks to your
technology. Last, it reports what it assumed. You never have to name a
skill.

To do the first step by hand instead, run `./init-project.sh` at the root.
It asks for the name, the maker, the languages, the time zone and the
licence, and fills the placeholders. It gives each agent its pointer to
`AGENTS.md` and its skills, then deletes itself and this file.

Every placeholder looks like `{{NAME}}`; `grep -rnE '\{\{[A-Z_]+\}\}' .` lists
any left (the `${{ ... }}` of the GitHub workflows are not placeholders),
and `scripts/check-docs.py` fails while one remains.
