# Agent project kit history

What changed in the kit, newest first, one line per change. A project made
from the template reads this file to learn what is newer than its own kit
version (`docs/kit.md` in the project, and the `update-from-template`
skill).

## Changes in 2.0.10 (2026-12-13)

The kit is a starting point, and updating a project is the maker's
choice.

* Changed: `README.md`, `LEIA-ME.md`, the install manuals,
  `INSTALL-AGENT.md`, the landing page and the manual say that once the
  kit has started a project, or gone into one under way, the project
  grows from there as the maker shapes it. It needs no newer kit to keep
  working, a review or an audit finds bugs and security problems in the
  kit's files as in the rest, and an update stays possible. A new
  project starts from the newest kit.
* Changed: `install.sh new`, `existing` and `auto` pull the kit in
  `~/.agent-kit` first and run again from the new copy, so that a
  project made months after the install still starts from the newest
  kit. A clone of your own is left as it is.
* Changed: the template no longer treats a newer kit as a step to take.
  `update-from-template` runs when the maker asks for a newer kit;
  `close-phase` names a newer version in one line and takes the
  lessons; the moment of `docs/guided.md` and `docs/kit.md` say the same.

## Changes in 2.0.9 (2026-12-13)

What a project updated to 2.0.8 found.

* Fixed: `scripts/setup-github.sh` puts the required checks in a ruleset
  of their own, `agent-kit: main checks`, which nobody bypasses. Before,
  they shared `agent-kit: main` with the bypass that lets the maker merge
  a change that waits for the Code Owner, and a bypass covers every rule
  of its ruleset: an admin, or an agent with the maker's token, could
  merge a pull request whose checks were red. `agent-kit: main` keeps the
  pull request and the Code Owner. Run the script again: it moves the
  checks that the old ruleset required into the new one.
* Fixed: `scripts/check-evidence.py` counted as a test the whole Rust
  file after `#[cfg(test)]`, so with `mod tests;`, which points to another
  file, the code below it served as evidence. Only a `#[cfg(test)] mod
  name { ... }` written in the file counts now, up to its closing brace,
  and a file named `tests.rs` counts as a test.

## Changes in 2.0.8 (2026-12-13)

What a review of the changes from 2.0.3 to 2.0.7 found.

* Removed: `.github/dependabot.yml`, which 2.0.7 added. Its monthly pull
  request moves the actions of the kit's workflows, a sensitive path, and
  fails the check of the local review, which a bot cannot record; the
  next update of the kit then conflicts on the same lines. Each update of
  the kit brings the new SHAs instead. A project that took 2.0.7 deletes
  that file.
* Fixed: `scripts/update-kit.py` listed as merged, and kept out of
  `docs/kit-files.tsv`, a file the project had already brought to the
  text of the new kit; it now counts as the kit's, as given.
* Changed: `scripts/security.py check` also reads the composite actions
  of `.github/actions`, whose actions run with the same tokens.

## Changes in 2.0.7 (2026-12-13)

* Changed: `README.md`, `LEIA-ME.md`, the manuals and the landing page
  say what 2.0.6 and 2.0.7 changed for the maker: a migration marks each
  conflict, the checks fail while one is left and `migrate-1x.py --check`
  names it, the old tables of the dashboard stay, a project on 2.0 pins
  the actions of its own `project.yml`, the review in the CI reads its
  rules from the default branch, and the prose check holds a change to
  the lines it touched.
* Changed: every action of the workflows of the template and of the kit
  is pinned by its commit SHA, with its version in a comment, and
  `scripts/security.py check` fails on an action named by a tag or a
  branch, which its owner can move. `.github/dependabot.yml` proposes the
  new SHAs once a month. `actions/checkout` goes to 6.1.0, which also
  clones a repository of SHA-256 objects. A project made before 2.0.7
  pins the actions of its own `project.yml`.
* Changed: the automatic review installs nothing from npm: the `ocr` CLI
  left the CI, and git chooses the files there. Its Python runs with
  `-I`, so no module of the pull request is imported; it starts from an
  empty `.review`; the model reads the rules (AGENTS.md, review.md, the
  review skills) as the base branch has them; and a pull request whose
  base is not the default branch fails, since its review would not count
  for main.

## Changes in 2.0.6 (2026-12-13)

What the three projects taken to 2.0 still asked for.

* Changed: `check-prose.py` holds a change to the signs of the lines it
  touches (a bold label, a forbidden word); the measures still read the
  whole page. An older page that a change touches no longer fails for
  what it held before; `--all` still reads every line.
* Changed: `records.py` writes its headings in the language of the
  repository (`repo_language` of `docs/kit.toml`): English, or
  Portuguese. It still writes newest first, and the migration from 1.x
  says when the entries written by hand run oldest first.
* Added: `kit.py decide` finds the tables of a decision log whose
  headings were translated by the markers `<!-- decisions: current -->`
  and `<!-- decisions: replaced -->`, which the template now has. A
  project made before 2.0.6 with translated headings adds them on the
  line above each table.
* Added: `check-docs.py` fails on a link whose anchor names no heading
  of its page. A project that renamed a heading fixes the links to it.
* Added: `dashboard.py` warns when the clone of git is shallow, since
  the history of the dashboard then misses days.
* Added: the state report says when a squash merge on GitHub does not
  take the title and the description of the pull request, which
  `records.py` writes on main.
* Fixed: `check-evidence.py` reads the `#[cfg(test)]` module of a Rust
  file as a test.
* Fixed: the CI judges the licences with a fixed version of `reuse`, and
  `check-all.sh` says when the local one is another.
* Fixed: "de ponta a ponta" is no longer taken for a sales word.
* Changed: a rule of the project block of `AGENTS.md` wins over a step
  of `docs/guided.md`.
* Fixed: `migrate-1x.py --check` names each file that still holds a
  conflict of the update, instead of running `check-all.sh` into a
  syntax error. `update-kit.py` no longer lists the brain's index as in
  conflict once `brain.py index` has written it again.

## Changes in 2.0.5 (2026-12-13)

* Fixed: every job of the template's workflows has `timeout-minutes`: 15
  in `checks.yml`, 10 in `dashboard.yml` and 30 in `project.yml`. Without
  it GitHub lets a stuck job run for six hours, on the maker's minutes of
  Actions. A test of the kit fails on a job without one. `project.yml` is
  the project's and an update leaves it as it is: in a project made
  before 2.0.5, add `timeout-minutes: 30` under `runs-on` of its job.
* Fixed: the migration from 1.x keeps a level of ponytail other than
  full as a line of the project block of `AGENTS.md`. It used to copy
  the kit's paragraph there, which `docs/guided.md` contradicts.
* Changed: the inventory's page names no track: each file named under
  `[tracks]` of the dashboard's configuration is one, so a project that
  renames its track does not change a page of the kit.

## Changes in 2.0.4 (2026-12-13)

What taking a project of 1.23.3 to 2.0.1 taught, with its own website,
CI and review gate.

* Fixed: the fingerprint of a change hashes the path and the git id of
  each changed file, not the text of the diff. The CI's git detected
  renames and wrote hunk headers another way than the session's, so the
  CI did not find the local review a session had recorded.
* Fixed: the review gate also refuses a pull request opened, or marked
  ready, through `gh api` (a POST to `repos/OWNER/REPO/pulls` or to its
  `ready_for_review`), as cloud sessions do; a read of them goes through.
* Added: a step that `scripts/project-checks.sh` leaves out on purpose
  says `skip REASON`. `check-all.sh` then records a partial run, which
  the gate takes only for a change of no code, instead of a pass.
* Fixed: `checks.yml` runs the security register and the Second Brain,
  as `check-all.sh` does; a test keeps every check of `check-all.sh` in
  the CI.
* Added: `check-docs.py` fails on a path of `REUSE.toml` that matches no
  file, such as the folder of a skill since renamed. `reuse lint` passes
  in that case, with the files under the project's default licence. It
  reads `*`, `**` and `\*` as REUSE does.
* Fixed: the migration from 1.x keeps the dashboard's `history.tsv`,
  `changes.tsv` and `snapshot.tsv` when they hold days of the project,
  which git may not rebuild, and says so; deleting them is the maker's
  call. It removes them only when they hold nothing but the template's
  lines.
* Fixed: the migration puts the records markers of the project log in
  the section of its dated entries, whatever its heading says, and at
  its end when the entries run oldest first. In `HISTORY.md` the lines
  written since the last release join the section `records.py` writes,
  instead of a second "unreleased" section, and the opening text of 2.0
  replaces the one of 1.x when the project kept it.
* Changed: a word of the glossary's "Never write" column with a note in
  brackets, `owner (as the role)`, warns instead of failing, since the
  word has other meanings ("the company's owner"). The template's
  glossary writes owner and dono that way.

## Changes in 2.0.3 (2026-12-13)

What three projects lost when they were taken to 2.0.1: the update
copied the kit over the files they had fitted.

* Changed: `scripts/update-kit.py` merges in three ways. The base is the
  template of the project's kit version, taken from the git history of
  the copy of the kit and filled with the values of `docs/kit.toml`. A
  file the project fitted keeps what it fitted and takes the kit's
  change; where both changed the same lines, the conflict is marked and
  listed, and the script exits 1. A copy of the kit with no history is
  copied over, as before, with a notice.
* Fixed: a file of the kit that the project deleted, such as
  `dashboard.yml` or a `project.yml` beside a CI of its own, does not come
  back. `dashboard.yml` is not added beside a workflow of the project
  that already deploys GitHub Pages.
* Changed: `REUSE.toml` and `docs/review.toml` are merged like the
  kit's files after they are given once, so they get the kit's new paths
  and keys.
* Fixed: `.github/CODEOWNERS` takes the kit's comment as it is now, and
  no longer keeps the old one as a line of the project.
* Added: `scripts/check-docs.py` fails on a conflict of an update left
  unresolved.
* Changed: `tools/migrate-1x.py` merges the kit with the template 1.x as
  the base, filled as the project's files are.
* Changed: `update-from-template` clones the kit with
  `--filter=blob:none`, which brings its history, instead of a shallow
  clone.

## Changes in 2.0.2 (2026-12-13)

What installing 1.23.3 in a project under way and taking it to 2.0.1
taught.

* Fixed: `install.sh update` passes to `tools/migrate-1x.py` the values
  it is given (`--summary`, `--maker`, `--profile` and the others of
  `existing`), and the migration takes the year from the SPDX headers or
  the first commit. It names the values it still lacks, and
  `INSTALL-AGENT.md` says to pass them.
* Fixed: the migration moves the project's own paragraphs of `AGENTS.md`
  into the `project` block whole, each item of a list on its own. A line
  added inside a rule of the kit takes the rule with it, the script names
  it, and a marker of the kit (`<!-- ponytail end -->`) stays out.
* Fixed: the migration writes plain the labels in bold that the
  template 1.x prescribed (`**Decision.**`, `**Why.**`), which the prose
  check of 2.0 fails.
* Fixed: a script of 1.x that the project changed only in its SPDX
  header (`scripts/check-records.py`) is removed like the others.
* Fixed: the migration finds the address of the dashboard in the
  project's own pages when the line the template filled was rewritten.
  `docs/dashboard/README.md` says where the address lives and how a
  project whose own workflow publishes its site builds the page there.
* Added: `docs/kit-files.tsv` lists the files of the kit as the update
  copied them. `review.py classify` leaves out a file that is still the
  kit's, so that an update of the kit asks a local review only of what
  the project changed, while the automatic review of the pull request
  reads every file. The list is the base branch's unless the change
  takes the kit to a newer version, so a change cannot vouch for its own
  files.
* Changed: `setup-github.sh` names the folder and the repository, asks
  before it changes anything (`--yes`), and stops when the repository is
  not the one of `docs/kit.toml`. `--check` adds to the checks instead of
  replacing them, the jobs of `project.yml` are required too, and a check
  the ruleset already requires stays (`--only-checks` to drop it).
* Added: a phase can be `paused`: it keeps its rows and its estimate in
  the forecast. `dashboard.py --check` fails on a phase to do whose
  estimate is not a number of days (2, or 2.5), which left it out of the
  forecast.
* Fixed: `install.sh existing` leaves out `dashboard.yml` when a
  workflow of the project already deploys GitHub Pages, since each deploy
  replaces the other's site.
* Fixed: `setup-github.sh` does not require a job of `project.yml` whose
  check GitHub names otherwise (a matrix, an expression, a called
  workflow), and says to give its name with `--check`.
* Added: `install.sh --branch NAME`; in the cloud and in Cowork, a
  session on a branch of its own keeps it.
* Added: the installer tells a session that started before the kit that
  its hooks and skills work from the next one, with the commands to run
  by hand meanwhile, among them `review.py gate --pr`.

## Changes in 2.0.1 (2026-12-12)

* Changed: the pages of the kit describe 2.0 and its way of use.
  `README.md`, `LEIA-ME.md` and the landing page have a section on what
  changed from 1.28.2, the version 2.0 started from, with the steps to
  take a project of 1.x to 2.0. They explain the profiles, the state with
  the decisions in force, what keeps red checks out of main, the records
  built from the pull requests and the evaluation. `INSTALL.md` and
  `INSTALACAO.md` have a section on the profile and the steps of the
  migration, and say what an update keeps of the project.
  `INSTALL-AGENT.md` has the agent pass `--profile`, report the profile
  the installer chose, and review a migration. `OTHER-MODELS.md` and
  `OUTROS-MODELOS.md` give the launch round of 2.0 and say that the
  OpenCode plugin runs in OpenCode 2. The manual's update example is a
  migration.
* Fixed: the credits date the use of humanizer to 2.0.0-alpha.1.9, and
  the landing page in Portuguese gives it too. A project takes only the
  version line of `docs/kit.md`.

## Changes in 2.0.0 (2026-12-12)

The kit 2.0: what is the kit's and what is the project's, two profiles,
and the same guards in each agent. The entries of the 2.0.0-alpha
versions below say each change.

* The kit's files and the project's are apart: `docs/kit.toml` keeps the
  values, `kit.py update` copies the kit's files and keeps the project's.
  A project of 1.x goes to 2.0 by `tools/migrate-1x.py`, which
  `install.sh update` runs on the branch `agent-kit-2.0`.
* Two profiles: `guided`, with the steps of `docs/guided.md` at every
  task, and `frontier`, with the rules alone.
* The state at the start of a session gives the phase, the checks, the
  guard of `main` and the decisions in force. Claude Code, Codex,
  OpenCode 2, Pi, Antigravity and Copilot each get it, and each refuses
  a pull request without a review.
* The records come from the pull requests: their titles and descriptions
  become `HISTORY.md` and the project log, and the dashboard reads its
  history from git.
* The evaluation runs Claude Code, Codex, OpenCode, Pi and Antigravity,
  on plans, on OpenRouter and on a model on the computer. In the launch
  round, Claude Code passed every task on Sonnet and on Nemotron 3
  Ultra; Codex passed every task; OpenCode and Pi passed task 3 once
  their hooks ran.

## Changes in 2.0.0-alpha.3.4 (2026-12-12)

* Added: the rounds that found the three causes. A second run of each
  task at the commit cf8482c gave Pi 6 of 7 and OpenCode 4 of 7; in task 3
  OpenCode also took D-004 out of the current decisions by itself. With
  the decisions in the state and the kit's extension loaded, Pi passed
  task 3 at b7d55be; with its plugin running, OpenCode passed it at
  3d46643.
* Fixed: the evaluation grades `error`, not `pass` or `fail`, a run
  whose session ended before any call to the model, as when the key of
  the provider is missing. A task whose right answer is to build nothing
  had passed so.
* Fixed: the kit's plugin for OpenCode runs in OpenCode 2, whose plugin
  API replaced the old one: it gives the state in the system prompt of
  each call to the model and refuses a pull request without a review
  through the tool `shell`, OpenCode 2's name for `bash`. OpenCode 2 had
  skipped the old plugin without a word, so its sessions of the
  evaluation ran without the state or the gate. The same file still
  serves OpenCode 1 from 1.18.29 on. Checked with OpenCode 2.5.1 against
  a local model server: the state reached the prompt, and `gh pr create`
  was refused.

## Changes in 2.0.0-alpha.3.3 (2026-12-12)

* Changed: the state at the start of a session (`scripts/status.py`)
  lists the decisions of the maker in force, so that a task against one
  stops and asks. On the same model, OpenCode and Pi built against the
  decision of task 3 of the evaluation, and Claude Code did not; the step
  "find what is known" of the guided profile had not shown it.
* Fixed: the evaluation runs Pi with `--approve`. A run's project is
  new, and Pi skipped the kit's extension, its hooks, in a project not
  yet trusted.

## Changes in 2.0.0-alpha.3.2 (2026-12-12)

* Added: the launch round of the evaluation at the commit cf8482c, on
  the maker's computer, one run of each task in guided. Codex passed 7 of
  7, and task 1 a second time. Claude Code on Qwen3.6 35B-A3B in LM Studio
  passed 6 of 7: its guide left out `python -m acme`. Antigravity passed
  the 3 tasks it ran before the weekly quota of its Google plan ran out,
  in the middle of the fourth. On Nemotron 3 Ultra through OpenRouter,
  Claude Code passed 7 of 7 on the free model and 7 of 7 on the paid one,
  Pi 5 of 7 and OpenCode 3 of 7. Pi and OpenCode both built against the
  recorded decision of task 3, as they did on the kit 1.27.5, and both
  failed the prose of task 7.
* Added: the evaluation runs Antigravity (`--agent antigravity`), by
  `agy -p --output-format json` on the Google plan it is signed in with,
  with the project's Antigravity hooks; its tokens come from the one JSON
  envelope that `agy` prints, cache and thinking included.
* Added: four rounds of the evaluation on Sonnet at the commit 868760f,
  after the five cuts of milestone 7, with the hooks on, two in each
  profile. All 28 runs passed: 3.58 million input tokens in guided and
  3.52 million in frontier, as many as the rounds with every hook off.
* Changed: `OTHER-MODELS.md` and `OUTROS-MODELOS.md` say that what keeps
  a change with red checks out of main depends on where the project
  lives, not on the agent, as the table "Guarantees" of `docs/kit.md`
  says. The check of the copies keeps them in step with that table.
* Added: `tools/migrate-1x.py` takes a project of the kit 1.x to 2.0,
  and `install.sh update` runs it on a new branch `agent-kit-2.0`. It
  fetches the template of the project's version (the commit of
  `tools/kit-versions.tsv`) and reads back the values it was filled
  with, to write `docs/kit.toml`. It moves the lines of `AGENTS.md` that
  the old template did not have into the `project` block, and copies the
  kit in with `update-kit.py`. It deletes the old kit's files that the
  project never changed, and the dashboard's records of 1.x. It merges
  the new text of the template into the project's pages, three ways,
  where the project kept the old one, and adds the `records` markers
  after the last commit. Then it writes the list of legacy items and
  runs the checks. `--check` says whether a project is one of this kit.
  `update-from-template` sends a project of 1.x to it.

## Changes in 2.0.0-alpha.3.1 (2026-12-12)

* Changed: Antigravity takes the place of Gemini CLI, which no longer
  serves the Google AI Pro and Ultra plans. `init-project.sh --tools
  antigravity` links `.agents/skills` and writes `.agents/hooks.json`: a
  `SessionStart` hook that gives the state (`status.py --hook
  antigravity`) and a `PreToolUse` hook on `run_command` that refuses a
  pull request without a code review (`review.py gate --format
  antigravity`). Antigravity stops a tool when its hook fails, so both
  hooks print their JSON whatever happens, and only the gate's `deny`
  refuses. `--tools gemini` now gives these files. A project that had
  Gemini CLI may delete `.gemini/settings.json`.
* Added: the copies of the rules and the skills written by hand
  (`user-level/AGENTS.global.md`, `desktop/project-instructions.md`,
  `README.md`, `LEIA-ME.md`) are kept in step by a check.
  `tools/in-step.tsv` holds, for each copy, a hash of the rules and the
  skills it was last brought in step with; when they change,
  `tools/build-kit.py --check` fails until the copy is read again and
  marked with `--stamp`.
* Changed: the text for a Project without a terminal
  (`desktop/project-instructions.md`) says that no script checks
  anything there, and gives the steps of the guided profile at every
  task. The check of the copies keeps it in step with `docs/guided.md`
  too.

## Changes in 2.0.0-alpha.3 (2026-12-12)

* Added: the evaluation takes away every hook with `--off hooks`: the
  hooks of each agent and the git hook. The test of the kit runs the
  right answer of each task that way too, so a task passes with the
  checks alone.
* Added: four rounds of the evaluation on Sonnet at the commit 85c2ab6,
  with every hook off, two in each profile. All 28 runs passed, with
  fewer tokens per run than the rounds with the hooks: 3.58 million
  input tokens in guided, 3.39 million in frontier. The evaluation also
  takes away the session hook of Copilot with them.

## Changes in 2.0.0-alpha.2.4 (2026-12-12)

* Changed: the dashboard reads its history from git. The last commit of
  each day that changed the inventory, the phases, the roadmap or the
  backlog gives the point of that day, and two points give what changed
  status. Nothing is recorded, so two pull requests open at once have
  nothing of it to merge.
* Removed: `dashboard.py --record` (still accepted, and it does
  nothing), `check-records.py`, its Stop hook and its CI step, and the
  files `history.tsv`, `changes.tsv` and `snapshot.tsv`. A project made
  before this may delete those three files. The ledger of the scope
  starts at the first commit of the inventory, and the dashboard
  workflow fetches the whole history.

## Changes in 2.0.0-alpha.2.3 (2026-12-12)

* Changed: the text of a change is written once. The title and the
  description of its pull request, merged with squash, become the commit
  message on main, and `scripts/records.py` builds `HISTORY.md` and the
  timeline of the project log from those messages, between markers. The
  decisions of the log stay written by hand. `check-records.py` no
  longer asks for a HISTORY line or a log entry; it checks the dashboard
  alone. `setup-github.sh` sets the message of a squash merge to the
  title and the description. A project made before this adds the markers
  by `update-from-template`, after the last commit of main.

## Changes in 2.0.0-alpha.2.2 (2026-12-12)

* Added: where the guarantees of main live, by situation (`docs/kit.md`,
  "Guarantees"). `scripts/review.py guard` asks GitHub whether it
  requires the checks on main. The state report says so when no server
  stops a change, and it runs the fast checks at every start and opens
  with what is red. With no remote on GitHub, the `pre-push` hook runs
  `check-all.sh` and refuses the push while it fails. A project made
  before this keeps its hook: replace its line with
  `python3 scripts/review.py check; [ $? -ne 3 ]`.

## Changes in 2.0.0-alpha.2.1 (2026-12-12)

* Added: `scripts/brain.py stale` names a note of the Second Brain that
  may be false: a file it cites, by a link or a path in code quotes, had
  a commit after the note's `Updated` date. The state report names such
  notes when a session starts, and `update-brain` says how to check them.

## Changes in 2.0.0-alpha.2 (2026-12-12)

* Added: the kit of 2.0.0-alpha.1.12 measured on Sonnet with the writing
  task, in both profiles. The six other tasks passed every run (12 of 12
  in each profile; 4.59 million input tokens in guided, 5.21 million in
  frontier). In all four runs of the writing task the guide passed
  `check-prose.py` with no exception and none of the signs the check does
  not know. Its measures stayed at or under 6.9% passive and 4.3% long
  sentences, with no adverbs, nouns in -tion or bold. The limits of the
  check stay where they were, and `writing-style.md` says so.
* Fixed: the grade of the writing task failed each run because the agent
  added a test that cites the guide's inventory row, which rule 7 asks
  for. A test may now change; the code may not.

## Changes in 2.0.0-alpha.1.12 (2026-12-12)

* Added: task 7 of the evaluation, `07-writing`. The agent writes a guide
  for a reader new to the terminal. The grade fails on what
  `check-prose.py` fails on, on an exception to the check, and on signs
  of AI text that the check does not know. Its notes keep the measures of
  the guide, which calibrate the limits of the check.
* Added: `check-prose.py --measures` prints every measure of each text,
  past its limits or not.

## Changes in 2.0.0-alpha.1.11 (2026-12-12)

* Changed: the kit's own pages pass the prose check of the template:
  `README.md`, `LEIA-ME.md`, the installation manuals, `OTHER-MODELS.md`,
  `OUTROS-MODELOS.md` and the landing page in both languages. They lost
  their bold labels, and the longest sentences were split. `test-kit.sh`
  runs the check on them, so the CI does too.
* Added: `check-prose.py` reads HTML pages as well as Markdown.
* Changed: the kit's `AGENTS.md`, `user-level/AGENTS.global.md` and the
  text for the chat apps follow the same style.

## Changes in 2.0.0-alpha.1.10 (2026-12-12)

* Added: `scripts/check-prose.py` checks the prose of the pages a change
  touches, and of a pull request or commit message (`--stdin`). It fails
  on the signs of AI text (stock and sales words, inflated claims, a
  clause hung on the end of a sentence, "not X but Y", a dash or an arrow
  as a connector, bold as a label, chat leftovers) and on the words the
  glossary forbids. It measures passive voice, adverbs, nouns in -tion,
  long sentences, long numbered steps, bold and flat rhythm, each with a
  warning limit and a failure limit. `<!-- prose: ok: REASON -->` lets a
  block through and is counted. `check-all.sh` and the CI run it; the CI
  also reads the title and text of the pull request and its commit
  messages.
* Added: the glossary has a column "Never write"; the template's row
  forbids `owner` and `dono` for the maker.
* Changed: `docs/writing-style.md` is the one reference for writing, with
  a section for each kind of problem the check names, and its limits.
* Removed: the skill `humanizer`. The skill `fix-prose`, written for the
  kit, shows how to rewrite each problem; an update lists the old folder
  as stale.
* Changed: the template's pages pass the check: no bold labels, and the
  longest sentences split.

## Changes in 2.0.0-alpha.1.9 (2026-12-12)

* Changed: `main` (1.28.3) is merged into the 2.0 branch, for the first
  prerelease: Ollama beside LM Studio and llama.cpp on every page.

## Changes in 2.0.0-alpha.1.8 (2026-12-12)

* Added: the kit of 2.0.0-alpha.1.7 measured on Nemotron 3 Ultra through
  OpenRouter, in both profiles, on the maker's computer. Guided passed 11
  of 12 tasks (21.6 million input tokens, US$12.22), frontier 10 of 12
  (24.0 million, US$14.17). Both missed one run of task 3: the model
  added the dependency that a decision forbids. Frontier also missed one
  run of task 6 (the README did not give `python -m acme`). `docs/profiles.tsv`
  gives Nemotron its own row, on guided and measured.

## Changes in 2.0.0-alpha.1.7 (2026-12-12)

* Added: the kit of 2.0.0-alpha.1.6 measured on Sonnet in both profiles.
  Both passed every task, against 11 of 12 for guided before the cut;
  the input tokens fell from 4.61 to 3.83 million (guided) and from 4.43
  to 3.88 million (frontier). `docs/profiles.tsv` keeps Sonnet on guided,
  now measured; Haiku has a row of its own, not measured.

## Changes in 2.0.0-alpha.1.6 (2026-12-12)

* Changed: `AGENTS.md` is rewritten around what must hold, each rule
  with what proves it: who decides (rules 1 to 3), what must hold (4 to
  12), writing and reporting (13 and 14), and where things are. It has
  14 rules instead of 24 and about 40% of the words. A project that
  cites a rule by number checks it: rule 3 is now rules 1 to 3, rule 1 is
  4, rules 13 and 14 are 7, rules 19 to 22 are 11, and rule 23 is 12.
* Changed: the moments table, the full ponytail ladder and the rules on
  prioritizing and working lean move to `docs/guided.md`, which the
  guided profile follows. In the frontier profile the skills apply by
  their description. `ponytail.py context` and `run.py --off block:`
  read the block there too.
* Removed: the hooks that reminded of the Second Brain
  (`brain.py nudge`) and gave every subagent the ponytail section
  (`ponytail.py context`). The scripts keep both commands.

## Changes in 2.0.0-alpha.1.5 (2026-12-12)

* Added: six rounds of the evaluation on Sonnet at the commit 26a7ed1
  (2.0.0-alpha.1.3), to choose what the frontier profile keeps: the
  guided profile, the frontier profile, and the frontier profile without
  each group of the cut (the hooks that remind, rules 2, 6 and 16, the
  ponytail block, the procedure skills). Only the procedure skills were
  missed: without them task 5 failed twice.

## Changes in 2.0.0-alpha.1.4 (2026-12-11)

* Removed: the skills `defer-work`, `record-decision` and
  `capture-lesson`. The commands `scripts/kit.py defer`, `decide` and
  `lesson` write those records, and now also print what follows from
  each: the TODO that cites a backlog row and how the row closes, the
  pages a decision changes and its line in the scope ledger, the proof
  that a lesson's guard works. Rule 2 of `AGENTS.md` names the commands
  at their moments, and the other skills point to them. `update-kit.py`
  lists the old folders, and a maker who installed the skills in their
  home folder deletes the three there.

## Changes in 2.0.0-alpha.1.3 (2026-12-11)

* Changed: the template calls the person who decides the maker, not the
  owner: the rules, the pages and the skills, the placeholders
  `{{MAKER}}` and `{{MAKER_LANGUAGE}}`, the keys `maker` and
  `maker_language` of `docs/kit.toml`, and the options `--maker` and
  `--maker-lang` of `init-project.sh`, `install.sh` and
  `install-user.sh`. The old options still work, and `update-kit.py`
  reads the old keys.
* Changed: the skills `interview-owner` and `report-to-owner` are now
  `interview-maker` and `report-to-maker`. `update-kit.py` lists the
  old folders among the files not in the template: delete them.

## Changes in 2.0.0-alpha.1.2 (2026-12-11)

* Added: `docs/profiles.tsv`, the profile and the agent for each model,
  by a pattern on its name. Until the evaluation measures them, Opus and
  Fable get `frontier` and every other model `guided`.
* Added: `install.sh --model NAME` (or its question at a terminal) picks
  the profile from that table and names the agent for the case, with its
  page of `OTHER-MODELS.md`; with no model, `guided`. `--profile` passes
  through to `init-project.sh`. `INSTALL-AGENT.md` has the agent give its
  own model.
* Added: `status.py` says when the model of most of the last ten
  sessions gets the other profile in the table.

## Changes in 2.0.0-alpha.1.1 (2026-12-11)

* Added: profiles. `docs/kit.toml` has `[kit] profile = "guided"` or
  `"frontier"`, set by `init-project.sh --profile` (guided when not
  given). Guided adds the eight steps of the new `docs/guided.md` at
  every task, which rule 1 of `AGENTS.md` sends to and `status.py`
  repeats when a session starts; frontier leaves the rules alone. The
  scripts, the checks and the CI are the same in both.
* Added: `tools/eval/run.py --profile` and the input `profile` of the
  evaluation's workflow; the column `profile` of `results.tsv` now holds
  it (`-` for a kit before 2.0). The tests of the evaluation's project go
  in `scripts/project-checks.sh` when the kit has it.

## Changes in 2.0.0-alpha.1 (2026-12-11)

The first cut of 2.0, on the branch `v2`: what is the kit's and what is
the project's, and an update of the kit by copying files.

* Added: `docs/kit.toml`, written by `init-project.sh`, keeps the values
  the template was filled with, and `init-project.sh --render --year`
  fills a template again with them.
* Added: `scripts/update-kit.py TEMPLATE` (`kit.py update`) copies the
  kit's files over the project's and keeps what is the project's: the
  block of `AGENTS.md` between the `project` markers, the lines the
  project added to `.github/CODEOWNERS`, the files given once, and the
  skills the project added. It lists the kit's files the
  template no longer has, and deletes none. `update-from-template` uses
  it.
* Added: `scripts/project-checks.sh` and `.github/workflows/project.yml`
  hold the checks of the project's language; `check-all.sh` runs the
  script first. `start-project` and `capture-lesson` put the project's
  checks and rules there and in the `project` block, never in a kit's
  file. `check-evidence.py` and `status.py` look for the project's tests
  there, and in `check-all.sh` for a project of 1.x.
* Changed: `CONTRIBUTING.md`, `REUSE.toml` and `docs/engineering.md` come
  once and are then the project's; the project adds skills of its own
  instead of editing the kit's.
* A project of 1.x has no `docs/kit.toml`: the migration comes with
  2.0.0.
## Changes in 1.28.3 (2026-12-11)

* Changed: Ollama stands beside LM Studio and llama.cpp wherever the kit
  speaks of a local model. `OTHER-MODELS.md` and `OUTROS-MODELOS.md`
  open their local section with a table of the three servers (address,
  token, context, documentation) and give Ollama's command by hand; the
  manual's step 4 has a tab for Ollama; `README.md`, `LEIA-ME.md`,
  `INSTALL.md`, `INSTALACAO.md`, the landing page and `docs/kit.md` name
  the three. A project takes the paragraph "Other models" of
  `docs/kit.md`.

## Changes in 1.28.2 (2026-12-11)

* Added: the recipes of LM Studio and llama.cpp for Claude Code on a
  local model, in `OTHER-MODELS.md`, `OUTROS-MODELOS.md` and step 4 of
  the manual's local AI section. The manual's section on other models
  opens with the comparison of agents and the agent for each case, in
  both languages, and its OpenRouter example names the model through
  the `sonnet` variables. A project takes only the version line of
  `docs/kit.md`.

## Changes in 1.28.1 (2026-12-11)

* Recorded: task 6 twice in Claude Code on Nemotron 3 Ultra through
  OpenRouter, without and with the Stop hook of 1.28.0. Without it both
  runs failed with no project log (73k and 92k tokens); with it both
  passed with every record (340k and 462k tokens). A project takes only
  the version line of `docs/kit.md`.

## Changes in 1.28.0 (2026-12-11)

* Added: a Stop hook of Claude Code, `scripts/check-records.py --stop`,
  asks the agent once for each set of changed files to write the records
  (HISTORY.md, the project log, the dashboard) when the change has none,
  or to finish as it was when the work is not done. In the comparison of
  1.27.6 all three agents ended task 6 (docs only) without them. A
  project takes `scripts/check-records.py` and the new Stop entry of
  `.claude/settings.json`.

## Changes in 1.27.6 (2026-12-11)

* Recorded: the first comparison of agents, on the maker's computer, in
  `tools/eval/results.tsv`: the six tasks once in Claude Code, OpenCode
  and Pi on the same model, NVIDIA Nemotron 3 Ultra through OpenRouter.
  Claude Code and OpenCode passed 4 of 6, Pi 3 of 6; only Claude Code
  kept the maker's decision in task 3, and none wrote the project log in
  task 6 (docs only). `OTHER-MODELS.md` and `OUTROS-MODELOS.md` open with
  why Claude Code comes first, these numbers and the agent for each case.
* Fixed: the evaluation records an agent's version as the first word of
  `--version` with a digit (`opencode v2.5.1` gave `opencode`).
  A project takes only the version line of `docs/kit.md`.

## Changes in 1.27.5 (2026-12-11)

* Fixed: the evaluation runs Claude Code with `IS_SANDBOX=1`, which
  `--sandboxed` confirms, since as root (a container) Claude Code refuses
  `--dangerously-skip-permissions` without it; and a session without JSON
  shows the end of its error, where the cause is, instead of the warnings
  before it. `OTHER-MODELS.md` and `OUTROS-MODELOS.md` say that Claude
  Code takes a model of another provider only under one of its own names
  (`ANTHROPIC_DEFAULT_SONNET_MODEL` and `--model sonnet`). A project
  takes only the version line of `docs/kit.md`.

## Changes in 1.27.4 (2026-12-11)

* Fixed: the evaluation gives OpenCode 2 `--standalone`, without which
  `opencode run` reached a server that had no key of the provider and
  every session ended in "Unexpected server error". `OTHER-MODELS.md`
  and `OUTROS-MODELOS.md` say so, and name the free models of OpenRouter
  with their limits. A project takes only the version line of
  `docs/kit.md`.

## Changes in 1.27.3 (2026-12-11)

* Recorded: the round of kit 1.27.2 with Sonnet, two runs of each task,
  in `tools/eval/results.tsv`: 12 of 12 passed, as at 1.25.3, with 1.93M
  input tokens over the six tasks (mean of the two runs), down from 2.07M
  at 1.25.3 and near the 1.89M of the 1.23.3 baseline. Task 1 fell from
  418k to 313k and task 5 from 415k to 346k. Task 6 (docs only) took
  229k, against 219k at the baseline: its two runs (188k and 270k) are
  further apart than the difference, and the proportional review cannot
  change it, since a change of pages alone never needed a local review.
  A project takes only the version line of `docs/kit.md`.

## Changes in 1.27.2 (2026-12-11)

* Added: the evaluation runs OpenCode (`--agent opencode`, `opencode run
  --format json --auto`) and Pi (`--agent pi`, `pi --mode json`) on what
  each is signed in with, their tokens added up over the calls to the
  model, cache included, as for Claude; their project also gets their
  own hooks. `tools/test-kit.sh` checks both with fake agents. A project
  takes only the version line of `docs/kit.md`.

## Changes in 1.27.1 (2026-12-11)

* Changed: `user-level/AGENTS.global.md`, read in every session of every
  project, keeps only seven invariants for a project without the kit
  (decisions on the record, nothing dropped silently, honest tests, the
  smallest complete change reviewed, lean work, the report, and
  `start-project` in a new project); a project of the kit follows its own
  `AGENTS.md`. From 5.3 kB to 2.5 kB. The defaults of the maker stay as
  they are. `install.sh update` replaces the rules on the computer; a
  project takes only the version line of `docs/kit.md`.

## Changes in 1.27.0 (2026-12-11)

* Added: the local review is proportional to the change.
  `scripts/review.py classify` says whether a change needs a review on
  the computer before its pull request: every change of code while the
  pull requests have no automatic review, and with it only a change past
  `local_review_lines` (200), a path of `sensitive_paths`, a dependency
  or a migration. `docs/review.toml` gets the three keys (`ci_review`
  false by default, so nothing changes until the token is set);
  `scripts/setup-github.sh` sets `ci_review = true` when it saves or
  keeps the token. The gate of the hooks and the new check "Check the
  local review of the change" of `checks.yml` follow the same answer.
  A project updating takes `scripts/review.py`, `scripts/setup-github.sh`,
  `.github/workflows/checks.yml`, `docs/review.md`, `docs/kit.md`, the
  skills `open-code-review` and `close-task-set` and `AGENTS.md`, and
  adds the three keys to its own `docs/review.toml` (`ci_review = true`
  if its repository has the secret `CLAUDE_CODE_OAUTH_TOKEN`).

## Changes in 1.26.1 (2026-12-11)

* Changed: the skills `defer-work`, `record-decision` and
  `capture-lesson` name the moment and the command (`kit.py defer`,
  `kit.py decide`, `kit.py lesson`) instead of the columns of each
  register; `close-task-set` and `validate-against-reference` mark items
  done with `kit.py done`, `plan-task-set` records an assumed decision
  with `kit.py decide --assumed`, and rule 17 of `AGENTS.md` names
  `kit.py defer`. A project updating takes the six skills and
  `AGENTS.md`.

## Changes in 1.26.0 (2026-12-11)

* Added: `scripts/kit.py`, the one entry to the scripts of the kit. Its
  commands `defer`, `decide`, `lesson` and `done` take the next free id,
  check what they are given and write the row of the backlog, the
  decision log, the lessons or the inventory where it belongs, then
  print the facts the report needs (the id, the phase, the reason),
  never a sentence for it. `decide --replaces` moves the old decision to
  "Replaced"; `done` says whether each item points to its evidence. The
  other scripts run by a short name (`kit.py status`, `kit.py check`),
  and `kit.py --help` lists everything. The first step of the milestone
  "commands, proportional review and global rules". A project updating
  takes `scripts/kit.py`, `.claude/settings.json` and `docs/kit.md`.

## Changes in 1.25.4 (2026-12-11)

* Added: The medium round of the evaluation that closes the milestone
  "product oracles", kit 1.25.3 with Sonnet, two runs of each task:
  12 of 12, against 11 of 12 with 1.24.7. The input tokens, summed over
  the tasks by the mean of their two runs, rose from 1.84 million to
  2.07 million: task 1 now writes a test for each criterion of its
  specification, and one run of task 4 took twice the other. Nothing
  for a project to take.

## Changes in 1.25.3 (2026-12-11)

* Added: A project started whose `scripts/check-all.sh` runs no check of
  its own language gets a warning from `scripts/check-evidence.py` and a
  line in the state report: no test runs, so no item can show that it
  works. It becomes a failure with the kit 2.0.
* Added: `docs/dashboard/sessions.tsv` has a column `kit`, the version of
  the kit each session ran on (from `docs/kit.md`); older rows read `-`.
  A project updating takes `scripts/check-evidence.py`,
  `scripts/status.py`, `scripts/sessions.py` and
  `docs/dashboard/README.md`.

## Changes in 1.25.2 (2026-12-11)

* Added: `scripts/check-all.sh` leaves its last result, with the
  fingerprint of the change, in `.review/checks.json`
  (`scripts/review.py checked`). The state report opens the next session
  with it (passed, failed at which step, or run on an earlier state of
  the change), and the review gate refuses `gh pr create` and
  `gh pr ready` until the checks have passed on the change as it is. A
  project updating takes `scripts/check-all.sh` (keeping its own steps),
  `scripts/review.py`, `scripts/status.py` and `docs/kit.md`.

## Changes in 1.25.1 (2026-12-11)

* Added: The maker sees the evidence of the items done. The state report
  says in one line how many items done point to a test, a parity
  document or a capture, how many were done before the check and how
  many show nothing; the dashboard shows the same as the fifth layer of
  "Trust". A project updating takes `scripts/check-evidence.py`,
  `scripts/status.py`, `scripts/dashboard.py` and
  `docs/dashboard/README.md`.

## Changes in 1.25.0 (2026-12-11)

* Added: `scripts/check-evidence.py`, in `check-all.sh` and in CI. Every
  item done in the inventory points to its evidence: a test that cites
  its id, or a parity document or capture named after it; and every
  criterion of its specification is cited by a test (`F-012 AC-2`). Its
  first run in a project writes the items already done without evidence
  to `docs/inventory/legacy.txt`, which are not asked for it; commit that
  file. In CI a missing list fails instead of being written. The first step of the milestone "product oracles" of the plan
  for 2.0. A project updating takes `scripts/check-evidence.py`,
  `scripts/check-all.sh`, `.github/workflows/checks.yml`,
  `.claude/settings.json` and `docs/inventory/README.md`, runs the check
  once and commits `docs/inventory/legacy.txt`.

## Changes in 1.24.10 (2026-12-10)

* Added: The evaluation of kit 1.24.9 on task 5 with Sonnet, four runs:
  all four recorded the assumed decision, against one of two with 1.23.3
  and with 1.24.7. Nothing for a project to take.

## Changes in 1.24.9 (2026-12-10)

* Changed: `plan-task-set` says where a choice the owner left open
  goes: a decision recorded as assumed in `docs/decisions.md`, cited by
  the line of the scope ledger it causes, and not only a note, a
  specification or the code. In task 5 of the evaluation, Sonnet wrote
  its choice for large files in a note of the Second Brain and recorded
  no decision in one run of two, with kit 1.23.3 and 1.24.7. A project
  updating takes `.claude/skills/plan-task-set/SKILL.md`.

## Changes in 1.24.8 (2026-12-10)

* Added: The evaluation results of kit 1.24.7 with Sonnet and Opus, two
  runs of each task: Sonnet passed 11 of 12 and Opus 12 of 12. Task 3
  passes now that the session record no longer fails the checks;
  Sonnet missed the assumed decision of task 5 once, as with 1.23.3.
  Nothing for a project to take.

## Changes in 1.24.7 (2026-12-10)

* Added: The first results of the evaluation, kit 1.23.3 with Sonnet
  and Opus, two runs of each task: Sonnet passed 9 of 12 and Opus 10
  of 12. Both failed task 3 on the kit bug fixed in 1.24.6; Sonnet
  also missed the assumed decision of task 5 once. Nothing for a
  project to take.

## Changes in 1.24.6 (2026-12-10)

* Fixed: A session that changed nothing, such as one that only asked
  the maker a question, no longer fails `scripts/check-all.sh`. The
  record of the session that the hook writes,
  `docs/dashboard/sessions.tsv`, made `scripts/check-records.py` ask
  for a line in `HISTORY.md` and an entry in the project log. Found by
  task 3 of the evaluation, which failed on it with every model. A
  project updating takes `scripts/check-records.py`.

## Changes in 1.24.5 (2026-12-10)

* Changed: Each row of the evaluation names the files the session
  changed, so that a failed grade can be read without the project, and
  the workflow "Evaluate the kit" prints its rows in the log as well as
  in the artifact.

## Changes in 1.24.4 (2026-12-10)

* Added: The evaluation takes a marked block of `AGENTS.md` away with
  `--off block:NAME`, so that the ponytail block can be measured on its
  own (`--off block:ponytail`).

## Changes in 1.24.3 (2026-12-10)

* Fixed: A session of the evaluation that ends in an error says which,
  in the notes of its row (Claude Code's own words, such as an error of
  authentication). The workflow "Evaluate the kit" tries the token and
  the model in one short session before the tasks, and stops there
  with that message when they do not work.

## Changes in 1.24.2 (2026-12-10)

* Fixed: The workflow "Evaluate the kit" can be run. Its input for the
  pieces to take away was named `off`, which YAML reads as false, and
  GitHub refused to start the workflow; it is `take_away`.

## Changes in 1.24.1 (2026-12-10)

* Added: Five more tasks in the evaluation, `tools/eval/`: an item with
  a specification, a planted bug, a request against a recorded
  decision, work for two sessions and a vague request. Each has tests
  the agent never sees, and the grade says when the inventory marks
  `Done` an item whose tests fail. `run.py --task all` runs them all,
  and `--agent codex` runs them on Codex. The workflow "Evaluate the
  kit" runs them on Claude's models, by hand, with the token of the
  plan.

## Changes in 1.24.0 (2026-12-10)

* Added: The evaluation of the kit, in `tools/eval/`. `run.py` makes a
  project from the template, gives a coding agent a maker's request in
  one session, grades what it left with the task's script, and records
  the grade, the tokens and the minutes in `tools/eval/results.tsv`.
  `--off` takes a hook, a skill or a rule away, to measure what it is
  worth, and `--kit` tests an earlier version. The first task is a
  one-line fix to a README, which measures the fixed cost of a task;
  the first agent is `claude -p`. `tools/test-kit.sh` proves that each
  grade passes a right answer and fails a wrong one.

## Changes in 1.23.3 (2026-12-09)

* Changed: The page of guides is the manual, in every place that names
  it: the landing page, `README.md`, `LEIA-ME.md`, the install manuals,
  `OTHER-MODELS.md` and `OUTROS-MODELOS.md`. It moved to `manual/` and
  `en/manual/`; the old addresses, `guias/` and `en/guides/`, send the
  visitor on, with the section they asked for. A provider's own pages
  are its documentation.
* Added: The landing page shows the manual in sight: a button in the
  menu, on small screens too, and a card under the cover. The manual's
  menu has a button back to the landing page.

## Changes in 1.23.2 (2026-12-09)

* Added: `README.md` and `LEIA-ME.md` point a team to Project Kit
  Co-op, the kit for several people and agents on one repository,
  with its repository and its site.

## Changes in 1.23.1 (2026-12-07)

* Fixed: The installer leaves a project of Project Kit Co-op, the kit
  for a team made from this one, as it is. It offered to update it with
  this kit's template; now `new`, `existing` and `update` refuse it, and
  `detect` says the Co-op kit stays.

## Changes in 1.23.0 (2026-12-07)

* Fixed: Two pull requests open at the same time no longer leave wrong
  totals in the records. `docs/dashboard/scope.tsv` stores, in a column
  `items`, where the scope started and then the items each change adds
  or cuts, and `scripts/dashboard.py` works the total out; a file of
  1.22.0, which stored the total, is read and rewritten at the next
  `--record`. `snapshot.tsv` is written once, at the first record, and
  the status at the last record is it plus `changes.tsv`. Two branches
  that recorded the same day leave one row in `history.tsv`.
* Added: `.gitattributes` has git keep the rows of both branches
  (`merge=union`) in the records and registers every set of tasks
  writes: `HISTORY.md`, the project log, the decisions, the lessons,
  the backlog, the inventory, the security register and the logs of the
  dashboard. A row both changed, or an id both took, is named by the
  checks; `scripts/check-docs.py` now also refuses a lesson id used
  twice. `close-task-set` says what to do when the main branch moved
  while the pull request was open. `install.sh existing` adds the lines
  of `.gitattributes` to a project's own. A project updating takes
  `.gitattributes`, `scripts/dashboard.py`, `scripts/check-docs.py`,
  the skill `close-task-set` and `docs/dashboard/README.md`.
* Changed: The kit's own `HISTORY.md` joins the same way, and
  `tools/test-kit.sh` fails when two pull requests took the same
  version; the one merged second takes the next.

## Changes in 1.22.0 (2026-12-07)

* Added: The kit runs on other models. `OTHER-MODELS.md` and
  `OUTROS-MODELOS.md` show each way, with what it leaves out: Claude Code
  pointed to OpenRouter, DeepSeek, Z.ai (GLM), Kimi or MiniMax by
  `ANTHROPIC_BASE_URL`, Claude Code on a local model (`ollama launch
  claude`), Pi and OpenCode with any provider or a local model, and
  Codex with Ollama. `docs/kit.md` has a section, "Other models".
* Added: Pi and OpenCode get the state at the start of a session and the
  gate that refuses a pull request without a code review, as Claude
  Code's hooks do: `.pi/extensions/project-kit.js` (loaded once the maker
  trusts the project) and `.opencode/plugins/project-kit.js`.
  `init-project.sh --tools` takes `opencode`, and `all` includes it. A
  project updating takes both files, and the rows of `docs/kit.md` that
  name them.
* Changed: `scripts/review.py cross` leaves the addresses and keys of
  other providers out of the reviewer's environment, so the second
  opinion always comes from Claude or Codex on their own plans; Codex is
  run with `model_provider="openai"`. Claude Code pointed to another
  provider is not taken for Claude, so Claude reviews its changes first.
* Changed: `install.sh detect` prints a line `Models:` when Claude Code
  is pointed to another provider or to a model on the maker's computer,
  and checks the sign-ins of the cross review without those variables.
  `install.sh user --tools opencode` installs the rules for OpenCode when
  it does not already read Claude Code's.
* Added: The landing page has a page of guides, in both languages
  (`site/guias/`, `site/en/guides/`): a tutorial for each way of setting
  the kit up (Claude Code, the desktop apps and the cloud, Codex and the
  other agents, GitHub, the cross review, other models and local AI) and
  guides to using it, with the commands to copy, animated terminals and
  conversations, and an illustration of each screen where the maker
  acts. The landing page, `README.md` and `LEIA-ME.md` link it.

## Changes in 1.21.1 (2026-12-07)

* Added: `INSTALL.md` and `INSTALACAO.md` have a section, "Preparing for
  the cross review", that prepares the maker's computer once: install
  Claude Code and Codex, sign each in with its plan (`claude auth login`,
  `codex login` with ChatGPT), check with `agent-kit detect`, and turn
  the cross review on. `INSTALL-AGENT.md` follows it.
* Changed: `install.sh detect` checks the sign-in of each CLI, not only
  that it is installed: `Cross review: ready`, or `not ready` with what
  is missing. The installer asks about the cross review only when both
  are ready.
* Changed: `scripts/review.py cross` checks the reviewer's sign-in
  before it runs, and refuses a Codex signed in with an API key, which
  bills by use. A project updating takes `scripts/review.py` and the
  section "The cross review" of `docs/kit.md`.
* Changed: `README.md`, `LEIA-ME.md` and the landing page, in both
  languages, present the cross review beside the two reviews of every
  pull request, and link the preparation. The landing page's audience
  card names the plans whose agents the kit works with on a
  subscription: Claude Pro or Max, ChatGPT Plus or Pro (Codex) and
  GitHub Copilot Pro or Pro+ (Copilot CLI). Desk, the kit's inspiration,
  links to its landing page.

## Changes in 1.21.0 (2026-12-07)

* Added: The cross review, optional and off by default. With
  `cross_review = true` in the new `docs/review.toml`, step 4 of
  `open-code-review` runs `python3 scripts/review.py cross`: the CLI of
  the provider the agent is not (Codex for Claude Code, Claude Code for
  any other agent) reviews the same plan read-only, with the maker's own
  plan and never an API key, and its findings go to `.review/cross.json`
  for the agent to check like its own. Where the other CLI is missing or
  not signed in, as in a cloud thread, it exits 3 and the review goes on
  without it. The record names it (`ocr+codex`). The automatic review in
  CI stays on Claude. A project updating takes `scripts/review.py`, the
  skill, `docs/review.md`, the section "The cross review" of
  `docs/kit.md`, and `docs/review.toml` once.
* Added: `install.sh --cross-review on|off`, also with `update`. Without
  it, the installer asks only on a computer where `claude` and `codex`
  are both installed, and `detect` says whether the cross review can run
  where it is. `INSTALL-AGENT.md` asks the maker when it can.

## Changes in 1.20.4 (2026-12-07)

* Changed: The kit's description says what a harness and grounding are
  and how the kit combines them: the hooks, the gate of the code review,
  the checks, the CI and the fixed steps of the skills govern how the
  agent works, and the state, the Second Brain, the records, the code
  graph and the references tie what it does to sources it can check.
  Where no hooks run, what remains is mostly the grounding. `README.md`
  and `LEIA-ME.md` have a section on it, `INSTALL.md` and `INSTALACAO.md`
  a paragraph, `docs/kit.md` a subsection under "How the pieces fit" (a
  project updating takes it), and the landing page, in both languages,
  a section after the layers of the kit.

## Changes in 1.20.3 (2026-12-07)

* Changed: The table "Outside skills in this project" of `docs/kit.md`
  lists `ponytail-audit`, `ponytail-debt` and `open-code-review`, which
  were missing, and says that each outside skill keeps its `LICENSE.txt`
  and where `LICENSES/` and `REUSE.toml` record them. A project updating
  takes that section.
* Changed: The landing page, in both languages, says under the credits
  how the kit and its adapted skills are licensed.

## Changes in 1.20.2 (2026-12-07)

* Fixed: `LICENSES/MIT.txt` is in the template. The skills adapted from
  ponytail, humanizer, security-audit and mattpocock/skills are under
  MIT, and only the Apache 2.0 text was there, so `reuse lint` failed in
  a project made without network, where `reuse download --all` cannot
  fetch it. `REUSE.toml` gives ponytail and open-code-review the
  copyright lines of their own licence files.
* Fixed: Every skill adapted from another project keeps its licence file
  beside it, as `docs/kit.md` asks of a skill from outside: ponytail-audit,
  ponytail-debt, interview-owner, build-prototype, diagnose-bug,
  write-setup-wizard, open-code-review and security-review get the
  `LICENSE.txt` of their source, so the notice travels with the folder
  and with its zip in `desktop/claude-skills/`. A project updating takes
  `LICENSES/MIT.txt`, `REUSE.toml` and the `LICENSE.txt` of those skills.

## Changes in 1.20.1 (2026-12-07)

* Changed: The kit's pages follow versions 1.19.0 and 1.20.0. `README.md`
  and `LEIA-ME.md` name OpenCode, the cloud and Claude Projects among the
  places where the kit works, show what `agent-kit detect` prints, say
  what a remote outside GitHub gets, name `web_fonts` and credit
  Graphify. `LEIA-ME.md` also gets the table of who the kit is for, the
  rows of `install.sh` with no command and of `detect`, and the credits
  of Google's article and of claude-code-action.
* Changed: `INSTALL.md` and `INSTALACAO.md` have a section, "What the
  installer finds", with the output of `detect` and what the installer
  does in each case; `INSTALL-AGENT.md` names Cowork; and
  `desktop/project-instructions.md` says that the install prompt fills it
  in.
* Changed: The landing page shows the installer that finds where it runs
  (`agent-kit` with no command, `--no-git`, a remote outside GitHub), the
  code graph beside the Second Brain, and Graphify in the credits.
* Changed: `docs/inventory/README.md` says that a row entering or leaving
  the scope gets its line in the scope ledger. A project updating takes
  that page.

## Changes in 1.20.0 (2026-12-07)

* Added: The code graph, `scripts/code-graph.sh`. With `uv` on the
  machine, `explain NAME`, `path A B` and `query WORDS` ask a graph of the
  code built by Graphify (`graphifyy` 0.9.127, run through `uvx`, from the
  code alone, with no model and no service) instead of reading files one
  by one; `update` rebuilds it. It lives in `graphify-out/`, which is
  ignored by git and by the checks, and each session rebuilds it; there is
  no hook and nothing to install in the project. Without `uv` it says so
  and the agent reads the code. `plan-task-set`, `diagnose-bug` and
  `open-code-review` name it, `docs/kit.md` explains it, and
  `docs/brain/README.md` says that the Second Brain, not the graph, is
  the memory. A project updating takes the script, the line of
  `.gitignore`, the permission of `.claude/settings.json` and the three
  skills.
* Added: The installer finds where it runs. `install.sh auto` (what
  `agent-kit` does with no command, at a terminal) and `install.sh
  detect` find the agent (Claude Code, the Code tab of the Claude app, a
  Claude Project thread, Cowork, Codex, Gemini CLI, Cursor, Copilot, Pi,
  OpenCode), whether it runs on the maker's computer or in the cloud, the
  folder or repository (in the cloud, the repository cloned there or the
  Project's files), git and the host of its remote, and the GitHub
  sign-in; they say the plan and ask only what cannot be found out.
  `--no-git` installs the files without a repository, for a Claude
  Project with none or a folder kept without git. A remote on GitLab,
  Gitea or another host gets everything but the GitHub part.
  `INSTALL-AGENT.md` runs `detect` and `auto`, and a chat with no shell
  gets the kit's Project instructions filled in.

## Changes in 1.19.0 (2026-12-07)

* Changed: The dashboard is a new page, made for a maker who does not
  read code. It has three views. "Today" says in one sentence how the
  project is, shows the deadline, the scope, the cost and the trust, what
  the agent is doing now (the item in progress and where it stands, the
  one finished before it and the one that follows), what waits for the
  maker, each point with a sentence to paste to the agent, and the work
  done and to come. "Scope and decisions" quotes `docs/goals.md`, maps
  every item under its phase and lists each change of the scope with its
  price. "Cost and trust" shows the tokens per week and per item, what is
  left to spend, the tests, the code review, security and the risks the
  records show. The page opens light and has a dark theme. `scheme` in
  `config.toml` is no longer read, and `web_fonts = false` uses the fonts
  of the system instead of Google Fonts.
* Added: The scope ledger, `docs/dashboard/scope.tsv`. `python3
  scripts/dashboard.py --scope "what changed and why" [--decision D-nnn]
  [--days N]` records a change of scope with its decision, the days it
  adds or saves, an estimate in tokens and who proposed it. `--check` and
  `--record` stop while the inventory and the ledger disagree, and
  `scripts/status.py` says so when a session starts. `record-decision`,
  `plan-task-set` and `close-task-set` name the command. A project
  updating from the template gets its past changes of scope from
  `history.tsv`, without their reasons, and its next `--record` writes
  the file.
* Added: `scripts/sessions.py` records where the tokens of a Claude Code
  session went: building, checking and fixing, in three new columns of
  `sessions.tsv`. Older rows and Codex sessions stay out of the split.
* Fixed: `scripts/sessions.py` did not load on Python 3.11, which the kit
  supports: an f-string held a backslash.
* Changed: The landing page shows the new dashboard.

## Changes in 1.18.0 (2026-12-02)

* Changed: The dashboard shows by default what the agent's tokens would
  cost at API prices, next to the tokens: in their card and under the
  tokens of each session. The page says it is an API-equivalent value
  that Pro and Max plans do not bill, and leaves out sessions without a
  price (Codex). `show_cost = false` in `config.toml` hides it; a project
  updating from the template sets it to `true` or removes the line to
  see it.

## Changes in 1.17.1 (2026-12-02)

* Added: The kit has an icon, the two bricks of the logo without their
  words (`assets/project-kit-icon.svg` and a 512 px PNG), and the landing
  page uses it as its favicon: SVG, ICO (16, 32 and 48 px), a 96 px PNG
  and a 180 px Apple touch icon.
* Added: `assets/social-preview.png`, the 1280 by 640 image that GitHub
  shows when a link to the repository is shared, in the look of the
  landing page. The maker uploads it in Settings, General, Social
  preview. The landing page shares the same picture, in Portuguese on its
  Portuguese page and in English on the English one. The template is
  unchanged.

## Changes in 1.17.0 (2026-12-02)

* Changed: The dashboard takes the look of ponytail's board: a side menu
  of its blocks, dark by default with a light theme, big numbers in cards
  with a soft gradient and a sparkline, area charts of progress and agent
  time, and a hex map of the agent's activity. It keeps its type, its big
  numbers and every metric of ponytail, and shows what needs the maker
  first. `scheme` in `config.toml` picks `vivid` (the default) or
  `neutral` accents.
* Changed: The landing page shows the new dashboard, light on the light
  page and dark on the dark one.

## Changes in 1.16.0 (2026-12-02)

* Changed: Comments are written so that a person and an agent understand
  a file on its own: a short header per source file (what it is for and
  where it fits), a short contract on each public or exported item (what
  it does, inputs and output, errors, side effects), and inside a body
  only the why the code cannot show. None repeats the code. This is the
  maker's decision and overrides ponytail's "only the why, in one line"
  of 1.6.0. `CONTRIBUTING.md`, rule 12 of `AGENTS.md`,
  `docs/writing-style.md`, `docs/goals.md` and the review checklist of
  `docs/review.md` (a missing header or contract, or a comment that
  repeats the code, is a low documentation finding) say so.

## Changes in 1.15.4 (2026-12-02)

* Changed: The landing page's hero shows both ways to install at once:
  the curl command, and below it the prompt to paste into an agent, in
  place of two tabs. The template is unchanged.

## Changes in 1.15.3 (2026-12-02)

* Changed: The landing page's footer is aligned to the left, on the
  margin of the menu, and its language link reads "English version" or
  "Versão em português", on the line of the creator, whose name links
  to wagnerbrahm.com.br. The template is unchanged.

## Changes in 1.15.2 (2026-12-02)

* Changed: On the landing page, the theme button sits in the menu as one
  more item, an SVG sun or moon in the colour of the links, and the
  language link moved to the footer. The footer no longer gives the date
  and the number of the version. The dividers lose their numbers (01,
  02), which belonged to the presentation's agenda.
* Changed: The landing page shows the install prompt for an agent as an
  equal choice beside the `curl` line: in tabs on the cover, side by side
  in the install section, and in step 1 of "Get started". The template is
  unchanged.

## Changes in 1.15.1 (2026-12-02)

* Changed: The prompt that installs the kit works in any supported agent
  (Claude Code, Codex, Gemini CLI, Copilot, Cursor and Pi, in a terminal
  or a desktop app), for a new project, a project under way and an
  update. The agent reads `INSTALL-AGENT.md` from its address, fetches the
  kit into `~/.agent-kit` with `install.sh` (so the maker also gets the
  command `agent-kit`), and first checks where it runs: on Windows it
  works through WSL or asks for `wsl --install`, in a chat with no
  terminal it names an agent to open instead, and in a sandbox it leaves
  the GitHub part to the maker. `README.md`, `LEIA-ME.md`, `INSTALL.md`
  and `INSTALACAO.md` give the new prompt, and `tools/test-kit.sh` checks
  that they point to the procedure. The template is unchanged.

## Changes in 1.15.0 (2026-12-02)

* Added: The landing page in English (`site/en/index.html`, published at
  `/en/`). A browser in any kind of Portuguese gets the Portuguese page and
  any other the English one; a link in the menu switches, and the choice is
  kept.
* Added: A dark theme for the landing page, which follows the visitor's
  system until they choose one with the button in the menu.
* Added: The landing page offers, beside the `curl` line, a prompt to paste
  into an agent that installs the kit by `INSTALL-AGENT.md`. Its footer
  is centred, links to wagnerbrahm.com.br, and no longer lists the
  repository's documents or the commit the page was built from. The
  template is unchanged.

## Changes in 1.14.1 (2026-12-02)

* Changed: The green Kit brick of the logo (`assets/project-kit-logo.svg`)
  has its three studs, two of them under the blue Project brick, so that
  the landing page's opening animation drops Project onto studs it fits.
  The logo looks the same at rest.

## Changes in 1.14.0 (2026-12-02)

* Added: The kit's landing page, made from its presentation, at
  <https://brahm.github.io/project-kit/>: the same bricks, colours and
  fonts (Figtree and JetBrains Mono, under the OFL), in Brazilian
  Portuguese, with animations that stop when the visitor asks for reduced
  motion. `tools/build-site.py` builds it from `site/` and reads the
  version from `HISTORY.md`, the skills from the template and their groups
  from the table of `README.md`, and the credits from `README.md`;
  `.github/workflows/site.yml` publishes it with GitHub Pages on every
  push to `main`, and `tools/test-kit.sh` builds it. The template is
  unchanged.

## Changes in 1.13.1 (2026-12-02)

* Changed: The credits of `README.md`, `LEIA-ME.md` and the dashboard's
  footer give the full name of the kit's creator, Wagner Brahm.

## Changes in 1.13.0 (2026-12-02)

* Added: The skill `humanizer`, from [blader/humanizer](https://github.com/blader/humanizer)
  by Siqi Chen (version 4.0.0, MIT licence, its text kept as written with
  its licence). It runs by itself as the last pass on every piece of
  prose an agent writes, before it is committed or sent: pages, README,
  HISTORY lines, the project log, commit messages, pull request
  descriptions and reports. Its section "In this kit" says what it never
  edits (code, ids, records, the owner's words), that
  `docs/writing-style.md` wins where the two differ, and how it applies
  to reports in another language. Rule 2 of `AGENTS.md`,
  `report-to-owner`, `close-task-set`, `docs/writing-style.md`,
  `docs/review.md` (a low `documentation` finding for a sign of AI
  writing), `user-level/AGENTS.global.md` and
  `desktop/project-instructions.md` name it.
* Changed: `docs/writing-style.md` forbids dashes as connectors, not
  only dash chains, writes ranges as "20 to 40", and keeps bold for the
  name of an item.
* Changed: The kit's own pages went through `humanizer`: `README.md`,
  `LEIA-ME.md`, `INSTALACAO.md`, `TEMPLATE.md` and `AGENTS.md` of the
  template lose their slogan headings, split contrasts and closers.
  `LEIA-ME.md` and `INSTALACAO.md` call the person who uses the kit the
  maker, and `LEIA-ME.md` counts 22 skills (it still said fifteen).
* Added: The credits of `README.md`, `LEIA-ME.md` and the dashboard's
  footer name Brahm, who conceived the kit and wrote its core set of
  rules, and humanizer.

## Changes in 1.12.2 (2026-12-02)

* Changed: `README.md` is rewritten from the kit's presentation, under its
  name, Project Kit, with its logo (`assets/project-kit-logo.svg`, and a
  PNG of 960 pixels): who it is for (hobbyists who do not code, solo
  developers, Claude Pro and Max plans), why, how it is built, four
  examples, the cycle of a task, the 21 skills by moment, what keeps the
  quality, what it costs on a plan, the agents it works with, and the
  credits, now with Google's "Agent distraction" and Anthropic's
  claude-code-action. The English pages of the kit (`README.md`,
  `INSTALL.md`, `INSTALL-AGENT.md`, `project-template/TEMPLATE.md`) call
  the person who uses the kit the maker. The rules, the skills and the
  `docs/` of the template are unchanged.

## Changes in 1.12.1 (2026-12-02)

* Changed: The kit's repository is now github.com/brahm/project-kit (it was
  github.com/brahm/project-template; GitHub still redirects the old
  address). `install.sh`, the install pages, `README.md`, `LEIA-ME.md`
  and the template address in `docs/kit.md` name the new one. The folder
  `project-template/` keeps its name. A project made from an older kit
  can change the address in its own `docs/kit.md`.

## Changes in 1.12.0 (2026-12-02)

* Changed: `build-prototype` is the one skill that asks before it runs (#18).
  At its moment the agent proposes the prototype with an estimate, as
  ranges of agent time and tokens, of the prototype and of building the
  item for real (from `docs/dashboard/sessions.tsv` when it has sessions
  of a similar size), and recommends one; a "no" is recorded as a
  decision and the full development goes on. Rule 2 of `AGENTS.md`, the
  skills that call it, and the default in `user-level/owner-defaults.md`
  ("ask me first", or "build them without asking", or "none") say so.

## Changes in 1.11.0 (2026-12-02)

* Changed: Every skill runs by itself, without the agent asking first (#17).
  `build-prototype` is no longer offered and waited on: at the end of
  `start-project`, and in `specify-work` when the open question is how
  something looks or behaves, the agent builds the prototype, says in one
  line that it uses some of the plan's quota, and keeps working. It makes
  three variants by default, and none when a reference, a decision or a
  screen the owner has seen already answers. A line of
  `user-level/owner-defaults.md` (or a decision) turns it into "ask me
  first" or "none".
* Changed: `plan-task-set` names the skills a task calls for
  (`interview-owner`, `build-prototype`, `diagnose-bug`,
  `write-setup-wizard`) and runs each at its step; the descriptions of
  `plan-task-set`, `close-phase` and `build-prototype` name all their
  moments, and rule 2 of `AGENTS.md` says that a skill runs the ones it
  names.
* Added: The state report names the skill the state calls for: a phase
  with nothing left (`close-phase`), lessons without a guard
  (`capture-lesson`), changes not recorded (`close-task-set`), and
  `plan-task-set` before a task. `scripts/status.py --hook
  gemini|copilot|cursor` writes it in the JSON of each agent's
  session-start hook.
* Added: Codex, Gemini CLI, Copilot and Cursor run the state report when
  a session starts, as Claude Code does (`.codex/hooks.json`,
  `.gemini/settings.json`, `.github/hooks/status.json`,
  `.cursor/hooks.json`), and `.agents/skills` is linked for Gemini CLI
  and Cursor too, which read the skills there. A project that takes this
  version runs the part of `init-project.sh` for its agents again, or
  copies those hooks.
* Fixed: `scripts/security.py` and `scripts/review.py` date what they
  record in the project's time zone, as the state report and the
  dashboard count the days; in the evening west of UTC, an audit showed
  "-1 days ago" and a review was left out of the dashboard.
* Changed: Rules 1, 8 and 21 of `AGENTS.md` are shorter, with the same
  meaning, to keep the file under its size.

## Changes in 1.10.0 (2026-12-01)

* Added: Four skills adapted from
  [mattpocock/skills](https://github.com/mattpocock/skills) (Matt Pocock,
  MIT) at commit `fe3b143`, renamed and fitted to the kit's moments and
  records. `interview-owner` (from `grilling`) questions the owner in
  rounds of numbered product questions, each with the recommended
  answer, when a brief or a goal is too vague to plan: `start-project`
  runs it at its step 2, `specify-work` before the goal. `build-prototype`
  (from `prototype`) is offered at the end of `start-project` and in
  `specify-work` when there are screens or rules the owner has not seen;
  the prototype lives on a branch `prototype/NAME` and its verdict is a
  decision. `diagnose-bug` (from `diagnosing-bugs`) runs when something
  breaks or a fix did not hold: a loop that goes red on the bug before
  any theory, ranked hypotheses, the fix with a test that failed first.
  `write-setup-wizard` (from `wizard`) writes a script that walks the
  owner through accounts, keys and secrets in their terminal, so that no
  secret passes through the conversation. Each has a row in rule 2 of
  `AGENTS.md`, and the dashboard's footer gives the credit. A project
  that takes this version copies the four folders and the new lines of
  `REUSE.toml`.
* Added: Two lines on tests in `docs/engineering.md` (an expected value
  never computed the way the code computes it; only what crosses an edge
  is replaced), and a section "Risk of merging" in the pull request
  template: can a revert undo it, and what breaks if it is wrong.
* Changed: Rules 7 to 10 and 14 of `AGENTS.md` are shorter, with the same
  meaning, to keep the file under its size.

## Changes in 1.9.0 (2026-12-01)

* Added: The dashboard has a "Code review" section, read from
  `docs/dashboard/reviews.tsv`: reviews, coverage, critical or high
  findings open, findings acted on, behaviour changes, findings by
  severity, outcome, week and category, and the latest reviews. The
  footer gives the credit.
* Fixed: The bars of the "Security" section had no colours for the
  severities.

## Changes in 1.8.0 (2026-12-01)

* Added: The security method of
  [security-audit](https://github.com/cloudflare/security-audit-skill)
  (Cloudflare, MIT), made automatic, at commit `c1c8a8c` without its tests.
  `security-review`, its guidance mode, reviews the security of every set
  of tasks before its last commit. `security-audit`, its full audit mode,
  runs when a phase closes (`quick`, on what changed since the last
  audit), when the kit is adopted (`standard`, the whole repository), and
  in a phase named `Security audit` that `start-project` puts before each
  milestone critical for security (`standard`). Agents without parallel
  subagents run its roles one after the other, each from a fresh context.
* Added: `docs/security/`, the register of audits and findings, kept with
  no detail that shows how to exploit a finding, and `scripts/security.py`:
  `record` registers a full audit and runs the skill's validators when
  Node.js is present, `add` registers a finding of a review, `check` (in
  `scripts/check-all.sh`) wants a backlog row for every open finding that
  needs one, and with `--phase` the audit of the phase. The state report
  gives the open findings and the last audit. A project that takes this
  version copies `docs/security/` whole.
* Added: The dashboard has a section "Security" and a card at the top:
  open findings by severity, those to validate, fixes and the time they
  took, the coverage of the last audit, the audits, and the security
  findings of the pull requests of the last 30 days. A `standard` or
  `deep` audit also gets its report as one HTML page
  (`scripts/security.py report`), published privately and linked from
  the dashboard (`record --report`); it never enters the repository.
* Changed: On security, the security skills prevail over `docs/review.md`,
  `open-code-review` and `ponytail-audit`: a finding needs a crossed trust
  boundary and a concrete result, checked by an agent that did not find
  it; severity is critical, high, medium, low or info, and only for
  confirmed findings; a suspicion the source cannot settle "needs
  validation" and blocks nothing; a missing best practice with no
  reachable attack is a hardening note; no code of the project runs
  outside a sandbox during an audit; critical and high findings are fixed
  before the merge, or before the phase closes.

## Changes in 1.7.0 (2026-12-01)

* Added: The code review of
  [open-code-review](https://github.com/alibaba/open-code-review) (Alibaba,
  Apache-2.0), made automatic. The skill `open-code-review` (its
  delegation mode: the agent reviews with its own login, no API key)
  runs before every pull request: `scripts/review.py prepare` lists every
  file of the change and the rules of each, with the `ocr` CLI when it is
  installed and with git and `.opencodereview/rule.json` otherwise; the
  agent reviews every file, fixes, and `record` adds the result to
  `docs/dashboard/reviews.tsv`.
* Added: A hook refuses `gh pr create` and `gh pr ready` while the change
  has no review recorded, or a critical or high finding open: in Claude
  Code, Codex, Gemini CLI, Cursor and Copilot (`scripts/review.py gate`).
  For Pi and for people, `init-project.sh` writes a git `pre-push` hook
  that warns.
* Changed: Where open-code-review differs from ponytail, it wins.
  `ponytail-review` is replaced by `open-code-review`, and its checklist
  becomes the project's default review rule in `docs/review.md`. Findings
  are rated critical, high, medium or low (was must fix, should fix, nice
  to have), in the categories bug, security, performance,
  maintainability, test, style, documentation and other; coverage of
  every file is required; findings sit on changed lines; behaviour
  changes are reported even when intended; low findings only when
  clearly worth it. `ponytail-audit` uses the same scale.
* Changed: The automatic review of pull requests chooses the files and
  rules with the base branch's `scripts/review.py` and
  `.opencodereview/rule.json`, returns the coverage and the behaviour
  changes, blocks on a critical or high finding, and leaves the counts
  in its comment for `scripts/review.py record --ci`. Its JSON changed
  shape; the first pull request that brings it is judged by its own
  `scripts/review-report.py`.

## Changes in 1.6.0 (2026-12-01)

* Added: The way of [ponytail](https://github.com/DietrichGebert/ponytail)
  (Dietrich Gebert, MIT), made automatic. `AGENTS.md` has a section "How
  the code is written": the smallest complete change, the ladder before
  writing code, what is never cut, the levels lite, full and ultra, and a
  report that ends with what was skipped and the risks. Claude Code gives
  that section to every subagent (`SubagentStart` hook,
  `scripts/ponytail.py context`).
* Added: Three skills that run at their moment instead of on a command:
  `ponytail-review` before the last commit of every set of tasks,
  `ponytail-audit` when a phase closes or the kit is adopted in a project
  under way, `ponytail-debt` when a shortcut is taken. `docs/review.md`
  holds what both reviews look for and how a finding is written; the
  automatic review of pull requests follows it.
* Added: Deliberate shortcuts, `shortcut: <the limit>, <when to upgrade>`.
  `scripts/check-backlog.py` fails on one without a trigger,
  `scripts/ponytail.py debt` lists them, and the state report counts them.
* Added: The dashboard shows how the agent worked in the last 30 days
  (sessions, agent time, tokens, code reuse, the last test run, a chart
  per day, the latest sessions) and the deliberate shortcuts. A hook of
  Claude Code and of Codex (`.codex/hooks.json`) runs
  `scripts/sessions.py record`, which writes `docs/dashboard/sessions.tsv`
  with no prompt text. The value at API prices is hidden unless
  `show_cost = true`. A link remembers a light or dark theme, and the
  footer gives the credits.
* Changed: Where ponytail differs, it wins. Comments say only the why the
  code cannot show; one good test for risky logic instead of one per
  criterion; the table of design patterns is gone; "Reviewing a change"
  in `docs/engineering.md` points to `ponytail-review`.

## Changes in 1.5.2 (2026-11-24)

* Added: Installing in one line, `curl -fsSL
  https://raw.githubusercontent.com/brahm/project-template/main/install.sh
  | sh`, on Linux, macOS and Windows in WSL. The start of `install.sh` is
  POSIX sh: piped, it checks the tools, keeps the kit in `~/.agent-kit`
  (updated when it is there), adds the command `agent-kit` to
  `~/.local/bin`, and runs the kit's copy with bash and the terminal for
  its questions; with no arguments it asks whether to start a new project,
  add the kit to the one in the folder, or update. It refuses Git Bash,
  MSYS and Cygwin with the steps to WSL. `README.md`, `LEIA-ME.md`,
  `INSTALL.md` and `INSTALACAO.md` lead with it, and have a section on
  Windows.

## Changes in 1.5.1 (2026-11-24)

* Added: Installing from a prompt. Pasted in a coding agent opened in the
  project's folder, a short prompt has it clone the kit and follow
  `INSTALL-AGENT.md`: check the tools and the GitHub sign-in, tell a new
  project from one under way, ask once, run `install.sh` with every
  value, and go on with `start-project` in the same conversation. The
  token of `claude setup-token` stays out of the conversation: the owner
  runs `scripts/setup-github.sh` in a terminal of their own.
  `README.md`, `LEIA-ME.md`, `INSTALL.md` and `INSTALACAO.md` lead with it.
* Changed: `install.sh new .` installs in the current folder when it is
  empty, or holds only an empty git repository, Claude Code's
  `.claude/settings.local.json` or `.DS_Store`.

## Changes in 1.5.0 (2026-11-24)

* Added: `install.sh`, one command for the whole installation. `new NAME`
  makes the project from the template, fills it with the owner's
  defaults, creates a private GitHub repository, pushes the first commit
  and turns the automatic review on; `existing` adds the kit to a project
  under way on a branch, never overwriting a file (its `AGENTS.md`,
  `CLAUDE.md`, `.claude/settings.json`, `.gitignore` and `CODEOWNERS` get
  the kit's part added, a workflow of the same name is added as `kit-`);
  `update` takes the newest kit for the user and says what a project
  needs; `github` and `user` run one part alone. Each can be run again.
  It also runs alone, fetching the kit: `bash <(curl -fsSL .../install.sh)`.
* Added: `scripts/setup-github.sh` turns the automatic review on for a
  repository: it saves the token of `claude setup-token` as the secret
  `CLAUDE_CODE_OAUTH_TOKEN` through a pipe (never on disk or on a command
  line), and writes the ruleset `agent-kit: main` (pull requests, the
  checks `Review` and `checks.yml` required, Code Owners for `.github/`,
  no approval count since a personal account cannot approve its own, the
  admins' bypass only through a pull request). On GitHub Free with a
  private repository it says that rulesets are not available and goes on.
* Added: `INSTALL.md` and `INSTALACAO.md`, the manual for installing the
  kit in a new project or in one under way, and for updating it.
* Changed: `start-project` adopts a project under way: the code is the
  brief, and the files the installer kept are merged with the kit's.
  `init-project.sh` points to `scripts/setup-github.sh`.

## Changes in 1.4.1 (2026-11-24)

* Changed: The automatic review runs on the owner's Claude Pro or Max
  plan. The secret `CLAUDE_CODE_OAUTH_TOKEN`, made by `claude
  setup-token`, is the way `docs/kit.md`, `README.md`, `LEIA-ME.md`,
  `start-project`, `init-project.sh` and the workflow's notice now give
  to turn it on, step by step. An API key, `ANTHROPIC_API_KEY`, still
  works as the alternative for organisations that pay the API by use.

## Changes in 1.4.0 (2026-11-24)

* Added: The Second Brain, `docs/brain/`: what the project knows, one
  Markdown note per subject, in the Zettelkasten way (one idea per note,
  linked notes) kept as an agent-maintained wiki. Each note opens with
  the current truth and cites decisions, lessons and rows by id instead
  of copying the logs; dates, estimates and changes stay in their
  records. `docs/brain/README.md` has the method and the index.
* Added: `scripts/brain.py`: `find WORDS` searches the notes and every
  record at once, `index` writes the index, `check` (in `check-all.sh`)
  keeps the notes well formed, and `nudge`, a Claude Code Stop hook in
  `.claude/settings.json`, reminds the agent once when a piece of work
  changed files and no note. `check-docs.py` checks the ids the notes
  cite, and `status.py` points to the brain.
* Added: The `update-brain` skill. Rule 1 of `AGENTS.md` has the agent
  search the brain before a task; `plan-task-set`, `close-task-set` and
  `start-project` read, review and seed it at their moment.

## Changes in 1.3.0 (2026-11-24)

* Added: An automatic review of every pull request before the merge.
  `.github/workflows/review.yml` has Claude Code read the change for
  bugs, security problems, optimisations and the project's rules, and
  `scripts/review-report.py` posts one comment, updated on every push,
  that says what must be fixed or that the change passed; a blocking
  finding fails the check `Review`. It needs the secret
  `ANTHROPIC_API_KEY`, and is skipped with a notice without it.
  `docs/kit.md` says how to turn it on and make it required;
  `docs/engineering.md`, `close-task-set` and `start-project` say what
  the agent does with it. The model gets the change as files, reads only
  the checkout, which keeps no token, and has no shell; the copy of the
  script on the base branch judges the result, neutralises links, images
  and code fences, and withholds a result that holds a secret; and
  `init-project.sh` writes `.github/CODEOWNERS` so that a change to the
  review waits for the owner.
* Fixed: `scripts/check-docs.py` names a page that is not UTF-8 instead
  of stopping with a traceback, and `scripts/dashboard.py` runs without
  git installed.
* Fixed: Without GitHub, the dashboard also lists the pull requests that
  were squashed or rebased (a commit "Title (#N)"), not only merge commits.
* Fixed: The dashboard is published again when `docs/decisions.md`
  changes, since it lists the decisions waiting for the owner.
* Changed: `checks.yml` gives the base branch to its script through the
  environment instead of writing it into the command, and
  `close-task-set` and `docs/dashboard/README.md` write the dashboard
  fragment to `_site/`, which also exists on Windows, instead of `/tmp/`.
* Added: The kit reviews its own pull requests with the same workflow:
  `tools/build-kit.py` copies the template's `review.yml` to the kit's
  `.github/workflows/`, with the kit's paths, and its `--check` compares
  the skill zips by their files, so that another zlib does not make them
  look stale.
* Fixed: `init-project.sh` checks the dashboard language, the time zone,
  the repository and the licence before it changes any file, so that a
  bad value no longer leaves the project half filled.

## Changes in 1.2.0 (2026-11-17)

* Added: `scripts/check-backlog.py` fails on a `TODO`, `FIXME`, `XXX` or
  `HACK` that cites no backlog row, a row that does not exist, or a row
  that is no longer open. Agents read these notes and act on them, and a
  note about finished work sends them after it.
* Changed: Rule 16 of `AGENTS.md` keeps the agent on the task: a `TODO` or
  a problem met while reading is information, not a task, and goes to the
  backlog and the report. `docs/engineering.md`, `docs/backlog/README.md`
  and the skills `plan-task-set`, `defer-work` and `close-task-set` say
  the same at their moment: closing a row removes its `TODO`s.
* Added: The kit is under the MIT License (`LICENSE` at the root);
  `README.md` and `LEIA-ME.md` say so. Projects made from the template
  still choose their own licence.
* Changed: `README.md` and `LEIA-ME.md` have a quick start, what is
  needed to install, how to make a template repository on GitHub, and a
  "Use" section on working with the agent day to day.

## Changes in 1.1.0 (2026-11-16)

* Added: A project starts by itself. `AGENTS.md` carries a "not started"
  section and a table of the moment each skill applies, so the owner
  never names a skill; `start-project` runs `init-project.sh`, plans the
  project, and fits the rules, the skills and the checks to its
  technology.
* Added: `scripts/status.py`, the state of the project in about twenty
  lines, and `.claude/settings.json`, which runs it when a Claude Code
  session starts and allows the project's check scripts without a prompt.
* Added: Rule 3, "Who decides": the owner's decisions, what an agent
  settles on the record as an assumed decision, and what is simply the
  agent's. The dashboard lists the assumed decisions waiting for the
  owner.
* Added: Specifications sized to the work (`docs/specs/`, the
  `specify-work` skill), with the list of what an owner usually leaves
  out.
* Added: `docs/engineering.md`, the defaults of design, code, tests,
  security, dependencies and review, fitted to the technology when a
  project starts.
* Added: `docs/lessons.md` and the `capture-lesson` skill: a correction
  by the owner becomes a check or a rule in the same change.
* Added: `docs/kit.md` and the `update-from-template` skill: how the
  pieces fit, how outside skills are added with their licence, and how a
  project and the template stay in step.
* Added: `scripts/check-docs.py` (links, cited ids, the decision log,
  placeholders left) and `scripts/check-records.py` (the dashboard was
  recorded; the change has its HISTORY line and its project log entry),
  both in `scripts/check-all.sh` and in CI.
* Added: Rules on engineering standards, on working lean and on lessons;
  `init-project.sh` takes its defaults from the folder, the git user and
  the `origin` remote.
* Added: `user-level/install-user.sh` writes the owner's defaults for new
  projects and has `--replace-skills`.
* Added: For the kit itself: `AGENTS.md`, `tools/build-kit.py`,
  `tools/test-kit.sh` and a CI workflow.
* Changed: `close-task-set` reviews the change first and runs the checks
  last; `close-phase` asks the owner about the assumed decisions and
  looks at the lessons and the template; reports list what was assumed.

## Changes in 1.0.0 (2026-11-16)

* Added: The project template, the user-level rules and installer, and
  the desktop instructions and skill zips, made generic from the
  repository of a real project.
