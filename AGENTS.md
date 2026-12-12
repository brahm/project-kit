# Working on the kit

This repository is the agent project kit. It holds:

| Path | What it is |
| --- | --- |
| `project-template/` | The project template |
| `user-level/` | The rules and the installer for a maker's own setup |
| `desktop/` | The text and the skill zips for the chat apps |
| `install.sh` | The installer, for a new project or one under way |
| `site/` | The landing page, built by `tools/build-site.py` and published with GitHub Pages by `.github/workflows/site.yml` on every push to `main` |
| `README.md`, `LEIA-ME.md` | The kit described in English and in Brazilian Portuguese |
| `INSTALL.md`, `INSTALACAO.md`, `INSTALL-AGENT.md` | The manual of the installer in both languages, and the procedure an agent follows to run it from a prompt |
| `tools/eval/` | The evaluation: tasks that an agent does in a project made from the template, graded by script ([its README](tools/eval/README.md)) |

A change to `install.sh` changes the three manuals.

`CLAUDE.md` only points here.

## What is the product, and what are the rules

Everything under `project-template/` is the product. Its `AGENTS.md`, its
`CLAUDE.md`, its skills and its session hook apply in a project made from
it, not here. In this repository, never run `init-project.sh`, never follow
`start-project`, and read "this project has not been started" as text you
are editing.

## Changing the kit

1. Keep the kit light. It exists so that an agent keeps its own
   judgement: a rule names what must not be forgotten and leaves the how
   to the agent. Before adding a rule, try a check
   (`project-template/scripts/`), then a line in the skill of that
   moment, then a sharper wording of a rule that exists. The template's
   `AGENTS.md` is read at the start of every session of every project, so
   every line there is paid for each time.
2. One source, several copies. The rules live in
   `project-template/AGENTS.md`. `desktop/project-instructions.md`
   restates them for places without a repository,
   `user-level/AGENTS.global.md` keeps the few that hold in a project
   without the kit (it is read in every session of every project, so it
   stays short), and the tables of `README.md` and `LEIA-ME.md` list them
   and the skills. `OTHER-MODELS.md` and `OUTROS-MODELOS.md` restate the
   guarantees of `docs/kit.md`. A change to any of these sources changes
   its copies in the same pull request: read each again, bring it in
   step, and mark it with `tools/build-kit.py --stamp COPY`. Until then
   the check fails.
3. **Run `tools/build-kit.py`** after changing a skill or the template's
   `review.yml`: it rebuilds the zips of `desktop/claude-skills/` and the
   kit's own `.github/workflows/review.yml`.
4. The landing page reads the repository. The version, the skills
   and the credits of `site/` come from `HISTORY.md`, the skill folders
   and `README.md` at build time; edit those, not the page. A new skill
   group or credit gets its Portuguese line in `tools/build-site.py`.
5. **Run `tools/test-kit.sh`** before pushing. It makes a project from the
   template in a temporary folder, runs its checks, its state report and
   its dashboard, tries each guard on the mistake it exists for, and
   installs the user-level files in a temporary home. The CI runs the
   same script.
6. Record the change: a line in `HISTORY.md`, and a new kit version
   there and in `project-template/docs/kit.md` when the template changed.
   Projects read that file to learn what to take
   (`update-from-template`).
7. Change `main` through a pull request. When another one was merged
   while yours was open, merge `main` into yours with git: `HISTORY.md`
   joins by itself (`.gitattributes`); take the next version if the other
   took yours, and run `tools/build-kit.py` and `tools/test-kit.sh` again.
8. Everything is written in English by `project-template/docs/writing-style.md`,
   except `LEIA-ME.md`, `INSTALACAO.md` and the Portuguese landing page
   (`site/index.html`), which are in Brazilian Portuguese. The two
   languages of the landing page (`site/index.html`, `site/en/index.html`)
   change together, and both call the person who uses the kit the maker.

## Starting a new project from the template

When the maker asks for a new project, copy `project-template/` into the
new repository, or create it on GitHub from a template repository made of
that folder. Open it, and follow its `AGENTS.md`. It says the project has
not been started and sends you to `start-project`, which does the rest
with the maker's brief. The maker does not have to name a skill.

If a new repository was made as a copy of this whole repository, the
project is the content of `project-template/`. Confirm with the maker
that the repository is a new project and not the kit. Then, in its first
commit, move that content to the root and remove the kit's other files.
