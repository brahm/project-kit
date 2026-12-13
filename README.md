<p align="center">
  <img src="assets/project-kit-logo.svg" width="420" alt="Project Kit logo: a blue building brick that reads Project, resting on a green brick that reads Kit">
</p>

<p align="center">
  <strong>The starting point for projects built with coding agents, even the fully vibe-coded ones.</strong><br>
  Rigor and automation for makers, without imposing a method.
</p>

<p align="center">
  <a href="https://brahm.github.io/project-kit/">Website</a> ·
  <a href="LEIA-ME.md">Português</a> ·
  <a href="https://brahm.github.io/project-kit/en/manual/">Manual</a> ·
  <a href="INSTALL.md">Install manual</a> ·
  <a href="#what-changed-from-1x-to-20">New in 2.0</a> ·
  <a href="HISTORY.md">History</a>
</p>

# Project Kit

Project Kit is a project template and a set of rules for building
software with a coding agent. It brings the process of a team to one
maker working with an agent: plans, decisions on the record, two code
reviews of every pull request, security audits, a progress dashboard and
a memory of what the project learned, all of which runs by itself.

The kit leaves the how of coding to the agent and names only what must
not be forgotten, with a check or a skill that makes sure it is not. The
maker decides and approves; the agent plans, writes, tests and documents.
In the terms used for agents, the kit is a harness, and much of it
grounds the agent in the project's own records
([Harness and grounding](#harness-and-grounding)). It fits the model too:
a project follows the `guided` profile, with fixed steps at every task,
or the `frontier` profile, with the rules alone
([Two profiles](#two-profiles-by-the-model)).

It works with Claude Code, Codex CLI, Antigravity, GitHub Copilot, Cursor,
Pi, OpenCode and any other agent that reads `AGENTS.md`, on your computer
or in the cloud, and with Claude Projects and the Claude and ChatGPT
desktop apps. It also runs on other models: OpenRouter, DeepSeek, GLM,
Kimi, MiniMax, or a model on your own computer
([Other models](#other-models-and-local-ai)). The step-by-step
[manual](https://brahm.github.io/project-kit/en/manual/), with the commands to copy and a
picture of every screen, is on the website.

> Working as a team? [Project Kit Co-op](https://github.com/brahm/project-kit-co-op)
> is this kit for several people, machines and coding agents sharing
> one repository. It keeps everything the kit does for one maker and
> adds what a team needs to split the work. Its site is
> [brahm.github.io/project-kit-co-op](https://brahm.github.io/project-kit-co-op/en/).

## Who it is for

| Maker | What the kit gives |
| --- | --- |
| **Hobbyists who do not code** | You describe what you want in your own words. The kit asks what it needs, settles what you left open, and tells you what it assumed. |
| **Solo developers** | The process of a team, with nothing to set up: reviews, audits, records and a dashboard. |
| **Claude Pro and Max plans** | Everything runs on your subscription, with `claude setup-token`. No API key. |
| **Other plans and models** | ChatGPT (Codex) and Copilot plans, other providers' coding plans, or a model on your computer (Ollama, LM Studio, llama.cpp), with what each leaves out said up front ([Other models](#other-models-and-local-ai)). |

## Why

Alone with an agent, a lot gets lost:

1. Decisions vanish. The agent picks what you did not say, and nobody
   writes it down.
2. Loose ends are forgotten. What was left for later disappears
   between one conversation and the next.
3. Code only grows. Without review, every request brings more code
   and more risk.
4. Security gaps slip through. An exposed key or an open route passes
   without anyone seeing it.

Every session also starts from zero and rereads everything to find where
the last one stopped.

## How it is built

Each piece goes in only when the one below it cannot do the job:

1. **Automatic checks**, the base. `scripts/check-all.sh`, hooks and the
   CI fail by themselves when something is forgotten.
2. A short skill at the right moment. 19 skills, each with its moment.
   You never invoke one.
3. **A rule**, in `AGENTS.md`, only when nothing else will do.

## Harness and grounding

Two terms from the work on agents describe what the kit does.

A **harness** is the structure around a model that governs how it works:
what runs before and after each step, what it may not do, and what checks
the result. **Grounding** ties what the model says and does to real
sources that are current and can be checked, such as files, records and
the code itself, so that it does not answer from what it remembers of
its training.

Project Kit is a harness, and a good part of it is there to ground the
agent. It is a light harness: it does not tell the agent how to plan or
write code, and holds only the points where a maker alone with an agent
loses track.

| | What it does in the kit |
| --- | --- |
| **Harness** | Hooks print the state when a session opens, with the last result of the checks, and refuse a pull request with no code review or whose checks have not passed on the change as it is. `scripts/check-all.sh` and the CI fail when an item done shows no evidence or a page cites an id that does not exist. The review of every pull request fails on a critical or high finding. Each skill has fixed steps for its moment |
| **Grounding** | `scripts/status.py` gives the state before the first step. `scripts/brain.py find` returns what the project already knows, before a task and before any question to the maker. The goals, decisions and scope in `docs/` come before a choice. The code graph answers who calls what from the code as it is today. A bug is reproduced by a test before any theory, a security finding counts only with a concrete result, and behaviour is compared with its reference before it is called done |

Each needs the other. The harness makes the grounding happen: a hook shows
the state, and a check fails when an item is called done with nothing to
show it works. The records that can be derived are derived: the history
and the dashboard are read from git. The grounding gives the harness
something real to check against: the review compares a change with the
rules written for each file, and the checks compare the records with
each other.

Where no hooks run, as in the Claude and ChatGPT desktop apps or a thread
of a Claude Project, the harness thins out. The rules still ask the agent
to read the state and the records, but nothing refuses a step it skips,
so what remains is mostly the grounding. With a repository on GitHub, the
review and the checks of the CI still hold at each pull request.

## What is in the package

| Folder | What it is | Where it goes |
| --- | --- | --- |
| `project-template/` | The repository model: `AGENTS.md`, `docs/`, 19 skills, hooks, scripts, and CI with an automatic review | Each project |
| `user-level/` | Your rules and defaults for every project, such as "ask me before a prototype" | Your computer |
| `install.sh` | One command that finds where it runs and installs accordingly: a new project, a project under way, or an update | Each project |
| `desktop/` | Instructions and zipped skills for the Claude and ChatGPT desktop apps | No repository |
| `tools/` | The build and the tests of the kit itself, which try every guard | Whoever changes the kit |
| `site/` | The kit's landing page, [brahm.github.io/project-kit](https://brahm.github.io/project-kit/), in Brazilian Portuguese and English, with a light and a dark theme | The kit's GitHub Pages |

## A starting point

The kit is where a project starts. Once it has started a new project,
or gone into one under way, the project is yours and grows from there.
Change its rules, add features and skills, or take out the parts you do
not want. The project keeps working with what is left, and it does not
need a newer kit to stay sound: ask the agent for a code review, a
security audit (`security-audit`) or the cause of a bug
(`diagnose-bug`), and it looks for bugs and security problems in the
whole project, the kit's own files included.

You can still update a project that wants what a later version brought
([Install](#install)), but nothing asks you to. A new project is
different: start it from the newest kit. `agent-kit new`,
`agent-kit existing` and `agent-kit` fetch it into `~/.agent-kit` before
they install.

## What changed from 1.x to 2.0

Version 2.0.0 came out on 2026-12-12. Its work started from 1.28.2,
the last version before the branch of 2.0. Version 1.28.3, made in the
meantime, only put Ollama beside LM Studio and llama.cpp on the pages,
and 2.0 has it. [HISTORY.md](HISTORY.md) gives each change of the
2.0.0-alpha versions.

| | 1.28 | 2.0 |
| --- | --- | --- |
| The kit's files and the project's | An update merged the template into the project page by page, and the project's own rules sat anywhere in `AGENTS.md` | `docs/kit.toml` keeps the values the template was filled with. `scripts/kit.py update` merges the kit's files in three ways, so that what the project fitted in them stays, and keeps the project's own: the `project` block of `AGENTS.md`, `scripts/project-checks.sh` and `.github/workflows/project.yml`, the docs, the records and the skills it added |
| Structure around the model | One way for every model | Two profiles: `guided` follows the steps of `docs/guided.md` at every task, `frontier` has the rules alone. The installer picks one by the model, from `docs/profiles.tsv` |
| The rules | 24 rules in `AGENTS.md` | 14 rules, each with what proves it, in about 40% of the words. The moments table, the full ladder of how code is written and working lean moved to `docs/guided.md` |
| The state at the start of a session | The phase, what comes next, the backlog and what waits for the maker | Also the maker's decisions in force, where the guarantees of `main` live, the fast checks that are red, and the notes of the Second Brain that a later change may have made false |
| The agents | Gemini CLI; a plugin for OpenCode 1 | Antigravity in the place of Gemini CLI, and a plugin that runs in OpenCode 2. Claude Code, Codex, OpenCode, Pi, Antigravity, Copilot and Cursor each get the state and refuse a pull request without a review |
| HISTORY and the project log | The agent wrote a HISTORY line and a log entry for each change, and a Stop hook asked for them | The title and the description of the pull request become `HISTORY.md` and the timeline of the log (`scripts/records.py`). The dashboard reads its history from git |
| Decisions, backlog and lessons | Three skills: `record-decision`, `defer-work`, `capture-lesson` | Commands: `scripts/kit.py decide`, `defer`, `lesson` and `done` take the next id, check the row and print what follows from it |
| Writing | The `humanizer` skill | `scripts/check-prose.py` fails on the signs of AI text in the pages, the pull requests and the commits, and the skill `fix-prose` shows the fixes |
| The person who decides | Named by an older word in the skills and options (`interview-owner`, `report-to-owner`, `--owner`) | Called the maker everywhere (`interview-maker`, `report-to-maker`, `--maker`); the old options still work |
| What keeps red checks out of `main` | The gate of the agent and the CI | The same, and `scripts/review.py guard` names the situation. With no remote on GitHub, the `pre-push` hook runs the checks and refuses the push while they fail |
| Skills | 22 | 19 |
| The evaluation | Six tasks, in Claude Code, Codex, OpenCode and Pi | Seven tasks, with a writing task, in both profiles, with every hook off on request, and in Antigravity too |

### Taking a project from 1.x to 2.0

Like any update, this one is optional: a project of 1.x keeps working as
it is ([A starting point](#a-starting-point)). To take it:

1. Commit what the project has open: the migration refuses a working
   tree with changes.
2. In the project's folder, run `agent-kit update`. It updates the kit
   and runs `tools/migrate-1x.py` on a new branch, `agent-kit-2.0`. The
   script writes `docs/kit.toml` and moves the project's own lines of
   `AGENTS.md` into its block. It merges the new kit into the kit's files
   in three ways, with the template of 1.x as the base, so that what the
   project fitted in them stays, and marks each conflict. It removes the
   old kit's files that the project never changed, and brings the new
   text into the pages that kept the old. Then it marks where the history
   written by hand ends and runs the checks. It commits nothing.
3. Open the agent there and say "review the update of the kit". It
   resolves the conflicts, reads the change with `git diff`, and opens the pull request (`update-from-template`).
   The checks fail while a conflict is left, and
   `python3 tools/migrate-1x.py --check` names each file that still
   holds one.

The old `history.tsv`, `changes.tsv` and `snapshot.tsv` of the dashboard
stay when they hold days of the project; delete them once you no longer
want them.

A project taken to 2.0 starts on the `guided` profile. With a model
that plans well, such as Opus, change the line `profile` of
`docs/kit.toml` to `frontier`. If you installed the kit's skills in
your home folder, `agent-kit update` replaces them; delete the folders
of the old skills there yourself (`defer-work`, `record-decision`,
`capture-lesson`, `humanizer`, `interview-owner`, `report-to-owner`).
From 2.0 on, say "update the kit", and the agent runs
`scripts/kit.py update` with the new template, which merges it into the
project in three ways and keeps what the project fitted.

A project already on 2.0 that updates to 2.0.7 or later pins the actions
of its own `.github/workflows/project.yml` by their commit SHA:
`scripts/security.py check` names each one. If the project translated
the headings of `docs/decisions.md`, it puts the markers
`<!-- decisions: current -->` and `<!-- decisions: replaced -->` on the
line above each table.

## Install

One line, in the folder where you keep your projects (Linux, macOS, or
Windows in WSL):

```sh
curl -fsSL https://raw.githubusercontent.com/brahm/project-kit/main/install.sh | sh
```

It keeps the kit in `~/.agent-kit`, adds the command `agent-kit`, and
installs where you ran it: it finds whether the folder is empty, a
project under way or one with the kit, whether it has git and on which
host, and whether `gh` is signed in; says what it will do; and asks only
what it cannot find out. After that, these commands cover everything:

| Command | What it does |
| --- | --- |
| `agent-kit` | Finds the case here, says the plan, and does it once you agree (`agent-kit detect` only says it) |
| `agent-kit new my-app` | A new project from the newest kit: a private GitHub repository, `main` protected, the automatic review turned on |
| `agent-kit existing` | The kit in a project under way, on a branch `agent-kit`, without overwriting any file |
| `agent-kit update` | The newest kit, and the project's kit version compared with it; then, if you want the changes, tell the agent "update the kit". A project of 1.x goes to 2.0 on a branch `agent-kit-2.0` ([below](#taking-a-project-from-1x-to-20)) |
| `--model NAME` | With `new` or `existing`: the model that will do most of the work (`opus`, `sonnet`, a model of OpenRouter, a local one). It picks the profile and names the agent for that case; `--profile guided` or `frontier` sets the profile directly |
| `--no-git` | With `new` or `existing`: the files only, for a folder kept without git or a Claude Project with no repository |
| `--cross-review on` | With `new`, `existing` or `update`: before each pull request, the other provider's CLI (Codex or Claude Code) also reviews the change; asked on a computer that has both |

`agent-kit detect` shows what the installer found and the command it
would run (an illustrative output):

```console
$ agent-kit detect
Agent:        you, at a terminal
Where:        on this computer
Folder:       /home/ana/projects/my-site (has files)
Git:          repository, remote on github (ana/my-site)
GitHub CLI:   signed in
Cross review: not offered: it needs both claude and codex installed here
Plan:         install.sh existing /home/ana/projects/my-site
```

A remote on GitLab, Gitea or another host gets everything but the GitHub
part (the automatic review and the rules of `main`). With `gh` not signed
in, that part is skipped too: sign in (`gh auth login`) and run
`agent-kit github`.

Then open your agent in the project and say what you want to build:

```sh
cd my-app && claude                       # or codex, agy, pi...
```

Or install from a prompt. Open your coding agent where the project is
(Claude Code, Codex, Antigravity, Copilot, Cursor, OpenCode or Pi, in a
terminal or a desktop app, or a thread of a Claude Project) and paste:

```text
Install Project Kit (https://github.com/brahm/project-kit) in this folder:
read https://raw.githubusercontent.com/brahm/project-kit/main/INSTALL-AGENT.md
and follow it. What I want to build: ...
```

In an empty folder it starts a new project; in a project under way, leave
out the last sentence and it adopts the kit without overwriting your
files. You name no folder and no repository: the agent finds which agent
it is, whether it runs on your computer or in the cloud, the folder or
repository it was opened in (or the files of a Claude Project with none),
and whether it is on Windows; it asks only what it cannot find out, runs
the installer and starts the project in the same conversation. In a chat
with no terminal it gives you the kit's Project instructions to paste.
One step stays with you: `scripts/setup-github.sh`, in a terminal of your
own, so that the token never passes through the chat.

You need `bash`, `git`, Python 3.11 or later, `gh`, and Claude Code on a
Pro or Max plan; optionally `uv`, for the code graph.
[INSTALL.md](INSTALL.md) is the install manual: every case, the
options, Windows, the GitHub part and updating. The
[manual](https://brahm.github.io/project-kit/en/manual/) walks
through each case with the commands to copy and a picture of each
screen, and [OTHER-MODELS.md](OTHER-MODELS.md) covers other models and
local AI.

## Examples

These examples are illustrative.

### A vague idea becomes a plan

```sh
agent-kit new finances      # repository, first commit, token saved, main protected
cd finances && claude
```

> You: I want an app for the household finances.
>
> Agent: Three questions before I plan:
> 1. Who uses it? I recommend: only the family.
> 2. Where do the expenses come from? I recommend: the bank statement, as CSV.
> 3. Where does it run? I recommend: on your computer.
>
> You: Yes to all three.

The agent sees that the project has not been started and opens
`start-project`. `interview-maker` asks in rounds, each question with the
answer it recommends, so "yes" is enough. Then you read the plan: the
goals, the roadmap, and the decisions it assumed.

### The prototype is the one skill that asks

> Agent: Before building the summary screen, I propose a throwaway
> prototype for you to click through.
>
> | | Prototype | Build it for real |
> | --- | --- | --- |
> | Agent time | 20 to 40 min | 1 to 2 h |
> | Tokens | 100 to 200 thousand | 400 to 700 thousand |
>
> I recommend the prototype: the screen will change a lot with what you
> see. Shall I?

The estimate comes from sessions of a similar size in
`docs/dashboard/sessions.tsv`. The prototype lives on its own branch,
`prototype/NAME`, and is thrown away afterwards; its verdict is recorded.
A "no" is recorded too, as a decision, and the full development goes on.
You choose the default in `user-level/owner-defaults.md`: "ask me first",
"build them without asking" or "none".

### A project that already exists

```sh
cd ~/projects/my-site
agent-kit existing          # branch agent-kit; AGENTS.md and CLAUDE.md get the kit's part; nothing overwritten
claude                      # the agent adopts the kit: inventory, rules, audits
```

The agent reads the code and writes the inventory, fits the rules, skills
and checks to the technology you already use, and audits the whole
repository: `ponytail-audit` and a standard `security-audit` become
backlog items, ranked by importance. One step stays with you:
`scripts/setup-github.sh`, in a terminal of your own.

### Day to day: what you say, what the agent does

| You say | The agent does |
| --- | --- |
| "Add export to a spreadsheet" | Plans, specifies, writes the smallest complete change, reviews it and opens the pull request |
| "The total ignores refunds" | `diagnose-bug` reproduces the bug in a test before any theory, then fixes it |
| "I need to connect to my bank" | `write-setup-wizard` writes a script that walks you through it in your terminal; no key in the chat |
| "D-004 is fine", or "use Postgres" | Records it, and changes the plan, the specification and the code that depended on it |
| "Phase 1 is done" | Works the backlog to zero, audits the code and its security, corrects the forecast |
| Corrects the agent | Fixes the mistake, records the lesson in `docs/lessons.md`, and adds the check that prevents it |

## The cycle of every task, without asking

| 1. State | 2. What is known | 3. Plan | 4. Build | 5. Review | 6. Close and report |
| --- | --- | --- | --- | --- | --- |
| `status.py` | `brain.py find` | `plan-task-set` | the smallest change | code and security | `close-task-set` |

- The state arrives by itself. Claude Code, Codex, Antigravity, Copilot,
  Cursor, Pi and OpenCode run `scripts/status.py` when a session opens.
  In about twenty lines it gives the phase, what comes next, the backlog,
  what waits for the maker, and the skill the moment calls for. It also
  lists the maker's decisions in force, so that a task against one stops
  and asks, and it opens with the checks that are red when no server
  guards `main`.
- No pull request leaves without a review. A hook refuses
  `gh pr create` while the change has no recorded review, or has an open
  critical or high finding.

## Two profiles, by the model

The kit gives the agent as much structure as its model needs. The
profile is one line of `docs/kit.toml`:

```toml
[kit]
profile = "guided"
```

- `guided`, the default: on top of the rules, the agent follows the
  eight steps of `docs/guided.md` at every task, with the skill of each
  step, and the state report repeats them when a session starts. It
  suits a model that skips steps when it plans alone.
- `frontier`: the rules alone, with the skills there to be used. It
  suits a model that plans well, and it spends fewer tokens.

The scripts, the checks, the hooks and the CI are the same in both.
`agent-kit new my-app --model opus` picks the profile from
`docs/profiles.tsv` and names the agent for that case, and `--profile`
sets it directly. Later, changing the profile is changing that line, and
the state report says when the model of the last sessions gets the other
profile. Opus and Fable get `frontier`, and every other model `guided`.
On Sonnet, both profiles passed every task of the evaluation, and Sonnet
stays on `guided`, as does Nemotron 3 Ultra.

## The 19 skills, and when they run

You never invoke a skill. Each reaches the agent three ways: the table of
`docs/guided.md`, which the guided profile follows; the description of each
skill, by which Claude Code, Codex, Antigravity, Copilot, Cursor and Pi
pick it; and the state report at the start of a session. One skill runs
the next: `plan-task-set` names the skills a task calls for,
`close-task-set` the reviews and the records, `close-phase` the audits.

The one exception is `build-prototype`, which asks first, with its
estimate of time and tokens.

| Plan | Build | Review and audit | Record | Close and evolve |
| --- | --- | --- | --- | --- |
| `start-project` | `validate-against-reference` | `open-code-review` | `update-brain` | `close-task-set` |
| `plan-task-set` | `diagnose-bug` | `security-review` | `report-to-maker` | `close-phase` |
| `specify-work` | `write-setup-wizard` | `ponytail-audit` | `fix-prose` | `update-from-template` |
| `interview-maker` | `ponytail-debt` | `security-audit` | | |
| `build-prototype` (asks) | | | | |

A decision, a piece of work left for later and a lesson are written by a
command, not a skill: `scripts/kit.py decide`, `defer` and `lesson` take
the next id, check the row and print what follows from it.

<details>
<summary>When each skill runs</summary>

| Skill | When |
| --- | --- |
| `start-project` | A repository just made from the template, or a brief for a new project: placeholders, goals, decisions, inventory, roadmap, verification, and the rules, skills and checks fitted to the technology |
| `plan-task-set` | Before any work: find it in the plan, check decisions, find what was not said, prioritize |
| `specify-work` | An item whose behaviour no reference defines: acceptance criteria, gaps, assumptions |
| `interview-maker` | A vague brief or goal (from `start-project` and `specify-work`), or when the maker asks to be questioned: rounds of numbered product questions, each with the recommended answer |
| `build-prototype` | Proposed, with its estimate of time and tokens, at the end of `start-project` or in `specify-work` when there are screens or rules the maker has not seen: a throwaway prototype on its own branch, its verdict recorded as a decision |
| `validate-against-reference` | Before calling behaviour done |
| `diagnose-bug` | Something broke, a test fails for no clear reason, or a fix did not hold: a loop that reproduces the bug, ranked hypotheses, the fix with a test that failed first, the cause recorded |
| `write-setup-wizard` | A step only the maker can take (an account, a key, a secret, a dashboard): a script that walks them through it and writes each value where it belongs |
| `ponytail-debt` | A deliberate shortcut in code: the `shortcut:` comment with its trigger, and the ledger of them |
| `open-code-review` | Before a pull request whose change needs it (a hook waits for it), or when a review is asked: every file of the change by its rules, findings rated critical to low, the behaviour changes, fixed and recorded for the dashboard |
| `security-review` | Before the last commit of every set of tasks, or when a change touches a trust boundary: the security of the change, each finding checked by an agent that did not find it; prevails over the other reviews on security |
| `ponytail-audit` | When a phase closes, when the kit is adopted in a project under way, or when an audit is asked: the whole repository, ranked, into backlog rows |
| `security-audit` | When a phase closes (quick, on what changed), in a phase named `Security audit` that the plan puts before each critical milestone, when the kit is adopted (standard, the whole repository), or when a security audit is asked; findings registered in `docs/security/` |
| `update-brain` | The agent learned something the next session will need: the note of its subject in the Second Brain |
| `report-to-maker` | Any report or pull request description |
| `fix-prose` | Before any prose the agent wrote is committed or sent, and when `check-prose.py` fails or warns: examples of how to rewrite each problem, without changing what the text says |
| `close-task-set` | End of a pull request, phase or thread: review, records, checks and report |
| `close-phase` | End of a phase: backlog to zero, checks, forecast, assumed decisions, lessons |
| `update-from-template` | The maker asks for a newer kit, or a lesson is worth taking to the template |

</details>

Outside skills are not bundled. `docs/kit.md` in the template says when
one is worth adding (for example `webapp-testing` from
[anthropics/skills](https://github.com/anthropics/skills) for a project
with a web interface), how its licence is checked and recorded, and that
it is read whole first, as code from a stranger. `start-project` adds
only what the project's technology needs.

## What keeps the quality

### Who decides what

| The maker | The agent, on the record | The agent |
| --- | --- | --- |
| The goal, the scope, and what cannot be undone. *"Audience: home use."* | What was left open becomes an assumed decision, with an id, in the report and on the dashboard. *D-005 · CSV in phase 1 (assumed)* | The how: design, code and tests, following `docs/engineering.md`. *Logic apart from input and output* |

When a task conflicts with a decision of the maker, the agent stops and
asks instead of picking a side in silence.

### Less code, with the safeguards kept

Before writing, the agent stops at the first rung that holds:

1. It does not need to exist.
2. It already exists in the code.
3. The standard library.
4. An installed dependency.
5. One line.
6. The minimum new code.

It never cuts validation, error handling, security or accessibility. A
deliberate shortcut has a deadline, `# shortcut: CSV only, revisit when
there is a second bank`, and `scripts/check-backlog.py` fails on a
shortcut without its trigger. This is the way of
[ponytail](https://github.com/DietrichGebert/ponytail), made to run by
itself inside the kit's process.

### Every pull request is reviewed twice

1. The agent reviews first, when the change needs it. `open-code-review` lists every file of the
   change and the rules that match it, and the agent reviews them one by
   one. A hook lets the pull request out only after that. With the
   review in the CI on, a small change that touches no sensitive path,
   dependency or migration goes straight to it (`scripts/review.py
   classify`, `docs/review.toml`); without it, every change of code is
   reviewed first.
2. Another model reviews in the CI. A model that did not write the
   change reviews it again and comments on the pull request, updating the
   comment on every push. It reads its rules as the default branch has
   them, so a pull request cannot rewrite the rules of its own review,
   and it installs nothing.

Findings are rated critical, high, medium or low. Critical and high
block the merge; medium and low are fixed when worth it.

3. Optionally, the other provider too. With a Claude plan and a
   ChatGPT plan, the cross review has Codex review the agent's change
   (or Claude Code, when the agent is Codex or another) before the pull
   request, as a second opinion the agent checks like its own. It runs
   on the maker's computer, once both are prepared as
   [INSTALL.md](INSTALL.md#preparing-for-the-cross-review) says.

The two reviews of every pull request run on your Pro or Max plan: `scripts/setup-github.sh` saves the
`CLAUDE_CODE_OAUTH_TOKEN`, with no API key, and makes the `Review` check
required on `main`, with `Require review from Code Owners`, so that a
pull request cannot switch the review off for itself.

### Security has its own method, which prevails

| When | What runs |
| --- | --- |
| Every change | `security-review`, before the last commit |
| A phase closes | A quick audit, on what changed |
| The kit is adopted | A standard audit of the whole repository |
| Before a critical milestone | A `Security audit` phase: real users, money, or personal data |

What counts as a finding:

- A trust boundary crossed, with a concrete result.
- Checked by an agent that did not find it.
- A suspicion without proof is "needs validation", and does not block.
- Critical and high are fixed before the merge.
- The register in `docs/security/` keeps the id, class and severity,
  never how to exploit it.

A full report goes to a private HTML file outside the repository, linked
from the dashboard.

Every action of the workflows is pinned by its commit SHA, since a tag
can be moved by whoever publishes it, and `scripts/security.py check` fails on one
that is not. An update of the kit, when you take one, brings the new SHAs of its workflows.

### What keeps a change with red checks out of main

It depends on where the project lives, not on the agent.
`python3 scripts/review.py guard` names the situation, and the state
report says it when no server stops the change.

| Where the project lives | What stops the error |
| --- | --- |
| GitHub with required checks (a public repository, or GitHub Pro) | The rulesets of `setup-github.sh`: the review, the checks, the evidence and the prose must pass, and nobody bypasses them, the maker's own token included |
| A private repository on GitHub Free | Nothing on the server: the gate of the agent refuses the pull request, the `pre-push` hook warns, and the state report opens with the fast checks that are red |
| Git with no remote on GitHub | The `pre-push` hook runs `check-all.sh` and refuses the push while it fails |
| No git | Nothing: the state report shows the checks the agent runs |

### The writing is checked

Every piece of prose the agent writes passes `scripts/check-prose.py`
before it is committed or sent: the pages, `README.md`, the description
of a pull request, a commit message, a report. The script fails on the
signs of AI text, such as stock words, inflated claims, "not X but Y" and
a dash as a connector, and on the words the glossary forbids. It
measures passive voice, adverbs, long sentences and flat rhythm, each
with a warning limit and a failure limit. On a change, it holds the
agent to the lines it touched, so an older page does not fail for what it
held before (`--all` reads every line). The skill `fix-prose` shows
how to rewrite each problem, and the CI runs the same check.

### The dashboard, in three views

```sh
python3 scripts/dashboard.py --out dashboard.html
```

- Today: how the project is in one sentence, the deadline, the scope,
  the cost and the trust at a glance, what the agent is doing now, what
  waits for the maker with the sentence that answers it, and the work
  done and to come.
- Scope and decisions: what was agreed, every item under its phase,
  each change of the scope with its price in items, days and tokens, and
  the backlog.
- Cost and trust: the tokens, what they would cost at API prices and
  where they went, what is left to spend, the tests, the code review,
  security, the evidence of the items done, the risks and the
  deliberate shortcuts.

It is written for a maker who does not read code: plain words, a
glossary, and next to each number what to do about it. A change of scope
is recorded with its reason (`scripts/dashboard.py --scope`), and the
checks fail while one is missing. The page speaks English or Brazilian
Portuguese (`docs/dashboard/config.toml`), opens light, and a link
remembers the light, dark or automatic theme. `web_fonts = false` in the
same file uses the fonts of the system instead of Google Fonts.
`.github/workflows/dashboard.yml` publishes it with GitHub Pages;
`--artifact` writes a fragment for a hosted page such as a claude.ai
Artifact.

### What the project learns, and what it leaves for later

```console
$ python3 scripts/brain.py find statement
docs/brain/bank-import.md
docs/decisions.md D-005
docs/lessons.md L-002
docs/backlog/deferred.tsv B-012
```

- The Second Brain: one Markdown note per subject in `docs/brain/`,
  written while the agent learns. It opens as a vault in Obsidian.
- The code graph: with `uv` on the machine, `scripts/code-graph.sh
  explain NAME` (or `path A B`, `query WORDS`) asks a graph of the code,
  built by [Graphify](https://github.com/Graphify-Labs/graphify) on demand,
  who calls what, instead of reading every file. It is rebuilt by each
  session and never committed; the Second Brain stays the memory.
- **The cross review**, optional: when the maker has both a Claude and
  a ChatGPT plan, `scripts/review.py cross` has the other provider's CLI
  review each change before its pull request, read-only, as a second
  opinion the agent checks like its own. It runs where both CLIs are
  signed in, so on the maker's computer, not in a cloud thread. How to
  prepare the computer: [INSTALL.md](INSTALL.md#preparing-for-the-cross-review).
- The history writes itself. The title and the description of each
  pull request, merged with squash, become the line of `HISTORY.md` and
  the entry of the project log's timeline (`scripts/records.py`). The
  decisions of the log stay written by hand, and the dashboard reads its
  history from git, so two pull requests open at once have no record to
  merge.
- A note that may be false is named. `scripts/brain.py stale` lists the
  notes of the Second Brain whose cited files changed after the note,
  and the state report repeats them when a session starts.
- **Zero open loose ends** is the condition for a phase to close
  (`scripts/check-backlog.py --phase`).
- Done means shown to work: every item done in the inventory points
  to a test that cites its id, or to a parity document or capture, and
  every criterion of its specification is cited by a test
  (`scripts/check-evidence.py`). Items done before the check are listed
  once as legacy.
- **Every `TODO` cites a backlog item**, `# TODO(B-012): support XLSX`,
  and goes away when the item closes.
- **A correction becomes a lesson, and a lesson becomes a check**
  (`scripts/kit.py lesson`, `L-002`).

## What it costs on your plan

| Weight | What | How much |
| --- | --- | --- |
| Light | Most skills | A few hundred lines of reading |
| Medium | The two reviews of each pull request | Every file of the change, by its rules |
| Heavy | Phase audits and prototypes | On Pro, a visible share of the five-hour limit |

That is why the prototype waits for your yes, and why the dashboard
shows the tokens of each week and of each item, where they went, and what
is left to spend.

## Works with the agent you already use

There is one source of rules, `AGENTS.md`. `init-project.sh`, which the
installer runs, sets up each agent (`--tools all` by default, or a list
such as `--tools claude,codex`). Almost all of them get the state when a
session opens and refuse a pull request without a review.

| Agent | What it reads | What the script does |
| --- | --- | --- |
| Claude Code | `CLAUDE.md` (imports `AGENTS.md`), `.claude/skills/`, `.claude/settings.json` (the hooks that print the state when a session starts and record the session for the dashboard when the agent stops, refuse a pull request without a code review, and the allowed check scripts) | Keeps them |
| Codex CLI (and Codex in ChatGPT) | `AGENTS.md`; skills in `.agents/skills/`; hooks in `.codex/hooks.json` | Links `.agents/skills` to `.claude/skills`; writes the hooks that print the state when a session starts, record each session for the dashboard and refuse a pull request without a code review (trust them once in `/hooks`) |
| Antigravity (app and `agy` CLI; Gemini CLI no longer serves the Google AI plans) | `AGENTS.md`; skills in `.agents/skills/`; hooks in `.agents/hooks.json` | Links `.agents/skills`; writes the hooks that print the state when a session starts and refuse a pull request without a code review. `--tools gemini` gives these files |
| GitHub Copilot | `.github/copilot-instructions.md`, `AGENTS.md`, skills in `.claude/skills/`, `.github/hooks/` | Writes a pointer, and the hooks that print the state when a session starts and refuse a pull request without a code review |
| Cursor | `AGENTS.md`, `.cursor/rules/`, skills in `.agents/skills/`, `.cursor/hooks.json` | Links `.agents/skills`; writes a rule pointing to `AGENTS.md`, and the hooks that print the state when a session starts and refuse a pull request without a code review |
| Pi | `AGENTS.md`; skills in `.pi/skills/`; extensions in `.pi/extensions/` | Links `.pi/skills` to `.claude/skills`; writes the extension that prints the state when a session starts and refuses a pull request without a code review (Pi loads the skills and the extension once you trust the project) |
| OpenCode (OpenCode 2, and OpenCode 1 from 1.18.29) | `AGENTS.md`, skills in `.claude/skills/`, plugins in `.opencode/plugins/` | Writes the plugin that gives the state in the system prompt of each call to the model and refuses a pull request without a code review |
| Others (Aider, Zed, Amp, Jules...) | Usually `AGENTS.md`; otherwise point them to it (Aider: `--read AGENTS.md`) | Nothing needed; the git `pre-push` hook warns of a change without a code review, and with no remote on GitHub it runs the checks and refuses a push while they fail |

On Windows, run it in WSL ([INSTALL.md](INSTALL.md#windows)). Claude Code
asks once whether you trust the folder; accept it, or the project's
allowed scripts keep asking for permission. An agent with no hook for
the start of a session runs `python3 scripts/status.py` first, as rule 4
of `AGENTS.md` says.

In the cloud (a cloud session of Claude Code, or a thread of a Claude
Project) the installer puts the kit on a branch of the repository cloned
there and leaves the GitHub part for a terminal of your own. A Claude
Project with no repository gets the kit as files, without git, and one
line to add to its Project instructions, so that every thread follows the
kit. A Project thread runs no hooks: it runs `python3 scripts/status.py`
and `scripts/check-all.sh` itself.

### Other models and local AI

The kit also runs on other providers' models and on a model served on
your own computer by Ollama, LM Studio or llama.cpp. How much of it runs depends on the agent:

| The way | What of the kit runs | What it leaves out |
| --- | --- | --- |
| Claude Code pointed to OpenRouter, DeepSeek, Z.ai (GLM), Kimi or MiniMax (`ANTHROPIC_BASE_URL`) | All of it, every hook included | Claude Code is made for Claude's models; the provider bills its plan or its tokens |
| Claude Code on a local model, with Ollama (`ollama launch claude`), LM Studio or llama.cpp | All of it | A model that calls tools, with at least 64,000 tokens of context; the pace of your hardware |
| Pi or OpenCode, with any provider or a local model (`ollama launch pi`, `ollama launch opencode`) | The rules, the skills, the state and the gate, by the kit's extension or plugin | The record of each session in the dashboard |

In every case the automatic review in CI runs on Claude, with the token of
a Claude plan (without it, it is skipped with a notice), and the cross
review asks Claude or Codex on their own plans, never the provider the
agent points to. [OTHER-MODELS.md](OTHER-MODELS.md) has the details: each
provider's address and key, the local models, and a table of what each
case leaves out.

### Claude desktop and ChatGPT desktop (no repository)

1. Claude: Settings > Capabilities > Skills, and upload each zip of
   `desktop/claude-skills/`. ChatGPT has no skill upload in Projects: ask
   it to follow a skill by name and attach that `SKILL.md`.
2. In a Project, paste `desktop/project-instructions.md` (below its line)
   into the instructions, and add as files the `docs` pages you use.
3. The Claude Code tab of Claude desktop, and Codex, work on a
   repository: use the template as above.

The install prompt does step 2 for you in a chat with no terminal: it
asks what the project is and fills in the instructions for you to paste.

## The rules, in short

- **Start from the state** (`scripts/status.py`) **and from what is
  known** (`scripts/brain.py find`); **the skills apply by themselves**.
- **Write down what was learned** in the note of its subject in the
  Second Brain, citing the records rather than copying them.
- Who decides: the maker, the goal and the scope; the agent, on the
  record, what was left open; the agent, the how.
- **Prioritize before executing**, and say the order (guided profile).
- **Consult before conflicting** with a decision of the maker; never pick
  a side silently.
- **Specify before building**, as much as the work needs: acceptance
  criteria a test can check, and what a maker usually leaves out.
- The smallest complete change: stop at the first rung that holds,
  and never cut validation, error handling, security or accessibility.
  Every report ends with what was skipped and any risk.
- **Engineering standards** (`docs/engineering.md`): logic apart from
  input and output, failures handled, no secret in the repository, a
  reason for every dependency.
- **Validate against a reference**, and record the result.
- Nothing dropped silently: what is left undone or moved goes to the
  backlog register (`docs/backlog/deferred.tsv`), and the report names the
  item and the phase it moved to.
- **A phase closes with its backlog at zero**
  (`scripts/check-backlog.py --phase`) and its security audit recorded
  (`scripts/security.py check --phase`).
- On security, `docs/security` prevails: a finding needs a crossed
  trust boundary and a concrete result; critical and high are fixed
  before the merge.
- **At the end of each set of tasks**, update the inventory and the
  decisions. The title and the description of the pull request become
  `HISTORY.md` (one line per change, in the style of Textpattern's
  HISTORY file) and the timeline of the project log
  (`scripts/records.py`). The dashboard reads its history from git.
- **Decisions belong to the maker**, logged with an id, never erased.
- Tests: those of the change while working, all once before
  finishing; one good test for risky logic, not coverage; a bug is fixed
  with a test that fails first; never loosened to pass.
- **Work lean, on the task** (guided profile): read only what the task touches; tokens and
  the maker's attention are part of the cost. A `TODO` met on the way is
  information, not a task.
- No stale notes: every `TODO`, `FIXME`, `XXX` or `HACK` cites an open
  backlog row, `TODO(B-012)`, and goes away when the row closes; a
  deliberate shortcut says `shortcut: <limit>, <when to upgrade>`
  (`scripts/check-backlog.py` checks both).
- A lesson becomes a guard: a check before a rule, a sharper rule
  before a new one.
- Comments and writing: code a person and an agent understand from
  one file: a short header per file, a short contract per public item,
  inside a body only the why the code cannot show; plain words, outcome
  first; every piece of prose the agent writes passes
  `scripts/check-prose.py` before it is committed or sent.

The full text is `project-template/AGENTS.md`, and for the guided
profile `project-template/docs/guided.md`.

## Getting started

1. Install: `curl -fsSL https://raw.githubusercontent.com/brahm/project-kit/main/install.sh | sh`
2. Create the project: `agent-kit new my-project`
3. Talk: `cd my-project && claude`

Tell the agent, in your own words, what you want to build. It asks what
it needs, does the rest, and reports what it assumed. In a folder you
already have, run `agent-kit` alone: it finds the case and says the plan
before it changes anything. From then on the project is yours to shape,
and updating the kit is up to you ([A starting point](#a-starting-point)).

## Changing the kit

`AGENTS.md` at the root has the rules for working on the kit, and
`HISTORY.md` its versions. After a change, `tools/build-kit.py` rebuilds
the skill zips and the kit's own copy of the automatic review (its pull
requests are reviewed like a project's, once the secret
`CLAUDE_CODE_OAUTH_TOKEN` is set on the kit's repository), and
`tools/test-kit.sh` makes a project from the template in a temporary
folder, runs its checks, and tries each guard on the mistake it exists
for. The CI runs the same test.

The evaluation in `tools/eval/` judges a change to the kit by what
agents do with it. Seven tasks run in a small project made from the
template, each graded by a script: an item with a specification, a
planted bug, a request against a recorded decision, two sessions, a
vague request, a change of docs only, and a guide to write. It runs
Claude Code, Codex, OpenCode, Pi and Antigravity, on plans, on
OpenRouter or on a model on the computer, in either profile and with any
piece of the kit taken away (`--off`). In the launch round of 2.0,
Claude Code passed every task on Sonnet and on Nemotron 3 Ultra, Codex
passed every task, and OpenCode and Pi passed the task of the decision
once their hooks ran ([its README](tools/eval/README.md),
[results.tsv](tools/eval/results.tsv)).

The landing page in `site/` is built by `tools/build-site.py` and
published with GitHub Pages on every push to `main`
(`.github/workflows/site.yml`). The build reads the version from
`HISTORY.md`, the skills from the template and their groups from the
table of this README, and the credits from the section below, so a change
to any of them reaches the page without editing it.

Agents change their file locations often. The kit was checked on
2026-11-16, and the evaluation ran Claude Code, Codex, OpenCode 2, Pi
and Antigravity on it on 2026-12-12. If an agent does not pick up its
file, look up where it reads project instructions and skills now and
move the link.

## Where it came from

The rules, the documents, the backlog register, the dashboard and its
script come from [Desk](https://brahm.github.io/desk/), an office suite, made generic. What belonged to
that project only was left out: its goals and decisions, its inventories
and parity matrices, its architecture and layer rules, its file format
catalogue, its UI test harness, fuzzing, Flatpak and website workflows,
and its interface mockups. They appear here only as the general rule they
followed ("standards first, document every extension"; "keep the
architecture's boundaries"). Desk had no separate tone of voice guide:
`docs/writing-style.md` was written from the style its documents follow.
It had no pull request or issue templates either: the ones here follow
its CONTRIBUTING.md.

## Credits

Project Kit was conceived by [Wagner Brahm](https://github.com/brahm),
who also wrote its core set of rules, drawn from the practices of a
career in software development. The sources below gave the kit its
skills and methods.

| Source | Licence | What the kit takes from it |
| --- | --- | --- |
| [ponytail](https://github.com/DietrichGebert/ponytail) by Dietrich Gebert | MIT | The way of writing code, `ponytail-audit`, `ponytail-debt`, the review checklist, and the session metrics of the dashboard |
| [open-code-review](https://github.com/alibaba/open-code-review) by Alibaba | Apache-2.0 | `open-code-review`: rules by file, metrics, and its `ocr` CLI when it is installed |
| [security-audit](https://github.com/cloudflare/security-audit-skill) by Cloudflare, Inc. | MIT | `security-audit` and `security-review`: the method of every security review and audit. Its text is kept as written, with its licence, in the skill's folder |
| [mattpocock/skills](https://github.com/mattpocock/skills) by Matt Pocock | MIT | `grilling`, `prototype`, `diagnosing-bugs` and `wizard` became `interview-maker`, `build-prototype`, `diagnose-bug` and `write-setup-wizard` |
| [Signs of AI writing](https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing), Wikipedia | Guide | The signs of AI text that `scripts/check-prose.py` fails on, with *The Elements of Style* by William Strunk (1918, public domain) and the principles of ASD-STE100 for plain language. From 1.13.0 to 2.0.0-alpha.1.9 the kit used [humanizer](https://github.com/blader/humanizer) by Siqi Chen (MIT) for this |
| ["Agent distraction"](https://developers.googleblog.com/agent-distraction/), Google | Article | The rule against stale `TODO`s, and working lean on the task in the guided profile |
| [claude-code-action](https://github.com/anthropics/claude-code-action) by Anthropic | MIT | The automatic review of each pull request in the CI |
| [Graphify](https://github.com/Graphify-Labs/graphify) by Graphify Labs | Apache-2.0 | The optional code graph: `scripts/code-graph.sh` runs a pinned version of it through `uvx`, from the code alone, with no model. Nothing of it is copied into the kit |

Inspiration: [Desk](https://brahm.github.io/desk/), where the rules, the dashboard and the records came
from; the HISTORY file of [Textpattern](https://github.com/textpattern/textpattern);
and [anthropics/skills](https://github.com/anthropics/skills) and
[obra/superpowers](https://github.com/obra/superpowers) as recommended
sources of skills.

The dashboard names ponytail, open-code-review, security-audit,
mattpocock/skills and the kit's creator in its footer.

## License

The kit is under the [MIT License](LICENSE). A project made from the
template is not bound by it: `init-project.sh` asks for the project's own
licence and records it in the project's `REUSE.toml` and `LICENSES/`.
The skills adapted from the sources above keep their own licence in
their folders, and the template's `LICENSES/` holds the MIT and Apache
2.0 texts they are under.
