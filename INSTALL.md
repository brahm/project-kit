# Installing and updating the kit

(Português: [INSTALACAO.md](INSTALACAO.md).)

Project Kit is the starting point for projects built with coding agents.
This install manual is for the maker who installs it, and covers the three cases:
a new project, a project already under way, and an update, which is
optional. The simplest way is a prompt to your coding
agent; underneath, everything is done by one script, `install.sh`, on your
own computer. Everything runs on your Claude Pro or Max plan, with no API
key. To run it on another provider's models or on a model on your
computer (Ollama, LM Studio, llama.cpp), see [OTHER-MODELS.md](OTHER-MODELS.md). The
[manual](https://brahm.github.io/project-kit/en/manual/) on the website shows every
case step by step, with the commands to copy and a picture of each
screen where you act.

What gets installed is a harness for the agent, with the hooks, checks and
review that hold it, and the records that ground it in what the project
already knows. The [README](README.md#harness-and-grounding) explains both
terms. The hooks are part of what the installer sets up. In an agent or
app that runs none, the rest depends on the agent following the rules,
and on a repository on GitHub the CI still checks each pull request.

The kit is a starting point. Once a project has started from it, or
taken it in, the project grows from there: change its rules, add
features, or take out what you do not want. It needs no newer kit to keep
working. When you ask for a code review or a security audit, the agent
looks for bugs and security problems in the whole project, the kit's own
files included. Updating stays possible ("Update", below), and it is up
to you. Start each new project from the newest kit: `install.sh new`,
`existing` and `auto` fetch it first.

## What you need

- `bash`, `git` and Python 3.11 or later, on Linux, macOS, or Windows in
  WSL (see "Windows" below).
- The GitHub CLI, [`gh`](https://cli.github.com), for the GitHub part (the
  repository, the secret and the rules of `main`). If it is not signed in,
  the installer runs `gh auth login` for you, and adds the `workflow`
  permission that pushing the kit's workflows needs.
- Claude Code, for `claude setup-token`, if you want the automatic review
  of each pull request to run on your Claude Pro or Max plan. Without it,
  the installer asks you to paste a token made on another computer, or
  skips that step.
- Optional: the `ocr` CLI (`npm install -g @alibaba-group/open-code-review`,
  with Node.js), which chooses the files and the rules of each code
  review exactly; without it the review uses git. It needs no API key.
  It runs on your computer only: the review in the CI installs nothing,
  and git chooses its files.
- Optional: [`reuse`](https://reuse.software) for the licence check
  (`pipx install reuse`).
- Optional: [`uv`](https://docs.astral.sh/uv/), with which the project's
  sessions build a graph of the code (`scripts/code-graph.sh`, with
  Graphify) and ask it how the code fits together instead of reading it
  all. Nothing to install in the project, no hook, no service; without
  `uv` the agent reads the code directly.
- Optional: the CLIs of two providers, `claude` (Claude Code) and `codex`
  (Codex), each signed in with its plan, for the cross review: before
  each pull request the other provider also reviews the change. How to
  prepare them is in [Preparing for the cross review](#preparing-for-the-cross-review);
  the installer asks about it only when it finds both ready.
- Optional, instead of a Claude plan or beside it: another provider's
  models (OpenRouter, DeepSeek, GLM, Kimi, MiniMax) or a model on your
  computer (Ollama, LM Studio, llama.cpp), with Claude Code, Pi or
  OpenCode. What each runs of the kit, and what it leaves out, is in
  [OTHER-MODELS.md](OTHER-MODELS.md).

## From a prompt (the simplest)

Open your coding agent where the project is: an empty folder for a new
project, the project you already have, or a Claude Project. Any of Claude
Code, Codex, Antigravity, Copilot, Cursor, OpenCode or Pi will do, in a
terminal or in a desktop app (the Code tab of the Claude app, the Codex
app, Cursor, VS Code), and so will a thread of a Claude Project. You name
no folder and no repository. Paste:

```text
Install Project Kit (https://github.com/brahm/project-kit) in this folder:
read https://raw.githubusercontent.com/brahm/project-kit/main/INSTALL-AGENT.md
and follow it. What I want to build: ...
```

(For a project under way, leave out the last sentence.) The agent fetches
the kit into `~/.agent-kit` and runs `install.sh detect`, which finds the
agent, whether it runs on your computer or in the cloud, the folder or
repository it was opened in (in a Claude Project with no repository, the
Project's files), git and its remote, and your GitHub sign-in. It asks
you once for what it cannot work out, runs `install.sh auto` with every
value, and then
starts the project from your brief, or adopts the kit in your code, in
the same conversation. To update, which is optional, paste the same
prompt in a project that has the kit: it runs `install.sh update` and the `update-from-template`
skill. A project of Project Kit Co-op, the kit for a team made from this
one, is left as it is: it is kept current with `coop-kit update`.

The agent first checks where it runs:

- **On Windows** the kit lives in WSL. If WSL is there, the agent runs
  the installer through it and tells you to open the agent inside WSL
  from then on; if not, it asks you to run `wsl --install` and paste the
  prompt again (see "Windows" below).
- **In a chat with no terminal** (a Claude or ChatGPT chat, for example)
  nothing can be installed: the agent fills in the kit's Project
  instructions for you to paste (`desktop/project-instructions.md`),
  points you to the zipped skills for Claude, and tells you which agent
  to open for the full kit.
- **In a thread of a Claude Project with no repository**, the kit goes in
  as files in the Project's files, without git, and the agent gives you
  one line to add to the Project instructions, so that every thread
  follows it. Threads in the cloud run no hooks: they run the checks
  themselves.
- **In the cloud with a repository** (a Claude Project thread or a cloud
  session), the kit goes on a branch, and the agent gives you the command
  for the GitHub part, which needs your own terminal.
- **With a remote that is not GitHub** (GitLab, Gitea), everything is
  installed but the automatic review and the rules of `main`, which are
  made for GitHub.

Two steps stay with you, in a terminal of your own, because they are
interactive and the agent cannot type into them:

- `gh auth login -h github.com -s workflow`, only if `gh` is not signed in
  (the agent tells you).
- `scripts/setup-github.sh`, at the root of the project, to save the token
  of your Claude plan for the automatic review. It offers to run `claude
  setup-token` and reads the token without showing it, so the token never
  passes through the conversation. Do not paste it in the chat.

The procedure the agent follows is [INSTALL-AGENT.md](INSTALL-AGENT.md).
The sections below are the same steps by hand.

## Preparing for the cross review

The cross review is optional: before each pull request, the model of the
other provider also reviews the change, as a second opinion that the
agent checks like its own (`docs/kit.md` of the project, "The cross
review"). It needs a plan with each provider, a Claude Pro or Max plan
and a ChatGPT plan with Codex (Plus or Pro), and both command-line tools
signed in on the computer where you work. A thread or session in the
cloud starts each time on a new machine with neither sign-in, so the
cross review runs on your computer only. With one plan, skip this
section: nothing else in the kit needs it.

Do it once, before installing the kit or at any time after, in the
terminal where your agent runs (in WSL on Windows):

1. **Install Claude Code**, if it is not there (`claude --version`):

   ```sh
   curl -fsSL https://claude.ai/install.sh | bash   # or: brew install --cask claude-code
   ```

2. **Install Codex**, if it is not there (`codex --version`):

   ```sh
   npm install -g @openai/codex                     # or: brew install --cask codex
   ```

3. Sign in to each with its plan. Both open your browser.

   ```sh
   claude auth login      # the account of your Claude Pro or Max plan
   codex login            # choose "Sign in with ChatGPT"
   ```

   Sign Codex in with ChatGPT, not with an API key: the cross review
   refuses a Codex signed in with a key, because a key bills each review
   by use. It also ignores `ANTHROPIC_API_KEY`, `OPENAI_API_KEY` and
   `CODEX_API_KEY` in your shell for the same reason.
4. Check. In the project's folder, `agent-kit detect` prints
   `Cross review: ready` once both are signed in. Otherwise it says what
   is missing, such as `codex not signed in with ChatGPT (codex login)`.
5. Turn it on. The installer asks when it finds both ready
   (`agent-kit`, `agent-kit new NAME`, `agent-kit existing`). For a
   project that already has the kit, `agent-kit update --cross-review on`
   in its folder, or `cross_review = true` in its `docs/review.toml`.
   `--cross-review off` turns it off.

Each review takes a few minutes of the reviewer's plan. When a sign-in
expires, the review says so, skips the second opinion and goes on; sign
in again with the command of step 3.

## Getting the installer

One line, in a terminal:

```sh
curl -fsSL https://raw.githubusercontent.com/brahm/project-kit/main/install.sh | sh
```

It checks `git`, `bash` and `python3` (and says how to install what is
missing), keeps the kit in `~/.agent-kit` (or `AGENT_KIT_HOME`), updating
it when it is already there, adds the command `agent-kit` to
`~/.local/bin`, and installs in the current folder (`install.sh auto`):
it says what it found (an empty folder, a project under way, a project
with the kit; git, the remote, the GitHub sign-in) and what it will do,
asks only what it cannot find out, and does it after you agree.
`agent-kit detect` only says it. To choose the command yourself, add it
after `sh -s --`:

```sh
curl -fsSL https://raw.githubusercontent.com/brahm/project-kit/main/install.sh | sh -s -- new my-project
```

Below, `install.sh` stands for the command `agent-kit`, or for
`install.sh` in a clone of the kit (`git clone
https://github.com/brahm/project-kit agent-kit`) if you prefer one.
`agent-kit new`, `agent-kit existing` and `agent-kit` alone first bring
`~/.agent-kit` to the newest kit, so that each project starts from it. A
clone of your own stays as it is: run `git pull` in it before a new
project.

## What the installer finds

With no command, `install.sh` looks before it asks (`install.sh auto` is
the same). `install.sh detect` prints what it found and the command it
would run, and changes nothing. An illustrative output:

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

A line `Note:` says what was left out and why, and a line `To ask:` what
only you can say, such as the name of a project made in the files of a
Claude Project. A line `Models:` appears when Claude Code is pointed to
another provider or to a model on your computer
([OTHER-MODELS.md](OTHER-MODELS.md)).

| It finds | It does |
| --- | --- |
| An empty folder, or a name with no folder yet | A new project (`install.sh new`, below) |
| A folder with files | The kit in a project under way (`install.sh existing`, below) |
| A folder with `docs/kit.md` | An update (`install.sh update`, below) |
| A folder with files and no git, on your computer | Asks whether to make it a repository (`git init`); if you say no, the files only (`--no-git`) |
| A thread of a Claude Project with no repository | The files only, in the Project's files, and the line to add to the Project instructions |
| The cloud, or Cowork | The same, in the repository cloned there, or the files only when there is no git. No GitHub part: run `install.sh github` later, in a terminal of your own |
| A remote on GitLab, Gitea or another host | Everything but the GitHub part |
| `gh` missing or not signed in | The GitHub part is skipped: `gh auth login -h github.com -s workflow`, then `install.sh github`. (`install.sh new` and `existing`, when you name the command at a terminal, sign in for you instead) |

## Windows

The kit runs in WSL, the Linux inside Windows. Once, in PowerShell:

```powershell
wsl --install
```

Restart if asked, open "Ubuntu" from the Start menu, install the tools
(`sudo apt install git python3`, and `gh` as https://cli.github.com
says), and run the line above there. Keep your projects in your WSL home
(`cd ~`): under `/mnt/c` they work, but more slowly. Claude Code, VS Code
and the other agents open WSL folders directly. The installer refuses Git
Bash, MSYS and Cygwin and says this.

## A new project

```sh
install.sh new my-project
```

In order, it:

1. Copies the template to the folder `my-project` and runs
   `init-project.sh` in it. The name, the maker's name, languages, time zone and
   licence come from your defaults (see "Your rules for every project" below) or the options
   you give; whatever is still missing is asked.
2. Makes the first commit, on `main`.
3. Creates the GitHub repository `your-account/my-project`, private, and
   pushes `main` to it.
4. Turns the automatic review on (`scripts/setup-github.sh`, below): it
   offers to run `claude setup-token`, asks you to paste the token
   without showing it, saves it as the secret `CLAUDE_CODE_OAUTH_TOKEN`,
   and protects `main`.
5. Offers to install the kit's rules and skills for all your projects, if
   they are not there yet.

Then open your agent in the folder and say what you want to build:

```sh
cd my-project && claude
```

It sees that the project has not been started and plans it with you (the
`start-project` skill).

Useful options: `--public` for a public repository, `--github-owner ORG`
to create it under an organisation, `--no-github` to stay on your computer,
`--no-git` to keep the files without a git repository, `--cross-review on`
for a second review by the other provider, `--summary "a tool
that ..."`, `--tools claude,codex` for the agents you use (`claude`,
`codex`, `pi`, `opencode`, `antigravity`, `copilot`, `cursor`; all by default),
`--model opus` for the model that will do most of the work, which picks
the profile (`guided` or `frontier`) and names the agent for that case,
`--copy` if links are a problem. `install.sh --help` lists them all.

If something fails halfway (no network, a typo in the token), fix it and
run the same command again: the steps already done are kept.

## The profile

The kit gives the agent as much structure as its model needs, by a
profile kept in one line of the project's `docs/kit.toml`
(`profile = "guided"` under `[kit]`):

- `guided`, the default: on top of the rules, the agent follows the
  eight steps of `docs/guided.md` at every task, with the skill of each
  step. It suits a model that skips steps when it plans alone.
- `frontier`: the rules alone, with the skills there to be used. It
  suits a model that plans well, and it spends fewer tokens.

`--model NAME` picks the profile from the table `docs/profiles.tsv` and
says which agent fits that case, with its page of
[OTHER-MODELS.md](OTHER-MODELS.md). Opus and Fable get `frontier`, and
every other model `guided`; the table says which rows the evaluation
has measured.
`--profile guided` or `--profile frontier` sets it directly, and with
neither the profile is `guided`. The scripts, the checks, the hooks and
the CI are the same in both. To change it later, edit that line; the
state report says when the model of the last sessions gets the other
profile.

## A project under way

In the folder of the project, or naming it:

```sh
install.sh existing            # or: install.sh existing path/to/project
```

It never overwrites a file of yours:

| Your file | What the installer does |
| --- | --- |
| Does not exist | Adds the kit's |
| `AGENTS.md` | Adds the kit's rules at its end, between marker lines |
| `CLAUDE.md` | Adds the import of `AGENTS.md`, if it has none |
| `.claude/settings.json` | Adds the kit's permissions and hooks to yours |
| `.gitignore`, `.gitattributes`, `.github/CODEOWNERS` | Adds the lines it lacks |
| A workflow with the kit's name (`checks.yml`) | Adds the kit's as `kit-checks.yml` |
| A workflow that deploys GitHub Pages | Leaves out the kit's `dashboard.yml`, which would replace your site; the dashboard is built in yours |
| Any other file (`README.md`, `docs/README.md`, ...) | Keeps yours, and lists it |

A folder without git gets the files only with `--no-git`; otherwise
`install.sh auto` offers to make it a repository first.
When your working tree is clean, the kit goes on a new branch,
`agent-kit`, or the one `--branch NAME` names; nothing is committed. In
the cloud or in Cowork, a session that is on a branch of its own other
than `main` keeps it, since it may push only there. If the repository is on GitHub, the
GitHub part runs too; it asks before protecting `main`, because from then
on `main` changes only through pull requests.

Then open your agent in the project and say "adopt the kit in this
project". It reads your code and README as the brief, writes the goals,
decisions, inventory and roadmap from what exists, merges the files the
installer kept with the kit's, makes the checks pass on your code, and
opens a pull request.

## The GitHub part alone

For a project made otherwise, for one installed in the cloud or while
`gh` was not signed in, or to replace the token when it expires (about a
year):

```sh
install.sh github                       # in the project: what is missing
scripts/setup-github.sh --replace-token # in a project of the kit: a new token
```

What it sets on the repository:

- The secret `CLAUDE_CODE_OAUTH_TOKEN`. The token goes from your
  terminal to `gh secret set` through a pipe: never to a file, never on a
  command line. A secret that exists is kept unless you pass
  `--replace-token`.
- Two rulesets on the default branch. `agent-kit: main checks` requires
  the checks `Review`, those of `checks.yml` and those of `project.yml`,
  with each one `--check NAME` adds, such as the job of a CI the project
  had before the kit (`--check rust`); nobody can bypass it, so a red
  check stops the merge even for you or an agent with your token.
  `agent-kit: main` asks for a pull request. A check the rulesets
  already require stays when the script runs again;
  `--only-checks` keeps only `Review` and those given;
  a change to `.github/` or to the review's script waits for the maker,
  as `Code Owner`. No approval count is asked for, because a personal
  account cannot approve its own pull request; when a change waits for
  you as `Code Owner`, you merge it with the bypass of `agent-kit: main`,
  which works only through a pull request, never by a direct push.
- A squash merge takes the title and the description of the pull request
  as its commit message. `HISTORY.md` and the project log are built from
  those messages (`scripts/records.py`).

The script names the folder and the repository, and asks before it
changes anything (`--yes` does not ask). It stops when the repository is
not the one of `docs/kit.toml`, so that a folder of another repository is
never set up by mistake.

GitHub Free has no rulesets for private repositories. The script then
says so and goes on: the review still comments on every pull request, but
cannot stop a merge. Make the repository public, or move to GitHub Pro,
and run it again.

## Your rules for every project

```sh
install.sh user
```

Adds the kit's working rules to `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`
and `~/.pi/agent/AGENTS.md` (between marker lines), copies the skills, and
asks once for your defaults for new projects: your name, languages, time
zone, licence and GitHub account. The rules are short: seven invariants
for a project without the kit (a project of the kit follows its own
`AGENTS.md`), since every session of every project reads them.
`install.sh new` and `existing` use
those defaults, so they ask less. It never overwrites a file of yours;
edit the defaults where it wrote them. `install.sh user --help` lists the
options. OpenCode reads Claude Code's files while it has no
`~/.config/opencode/AGENTS.md` of its own; with one, `install.sh user
--tools opencode` adds the rules there too.

## Update

Updating is optional. A project made from the kit keeps working as it
is, and grows from where it started. Update it when a later version of
the kit brought something it wants.

```sh
install.sh update                       # in a project, or: install.sh update path/to/project
```

`agent-kit` with no command, in a project that has the kit, does the
same.

1. Updates your copy of the kit (`git pull` in `~/.agent-kit`, or in your
   clone).
2. If the kit's rules are installed on your computer, replaces its rules and its
   skills with the new version, keeping your defaults.
3. In a project, compares its kit version (`docs/kit.md`) with the
   newest, and says what to do.
4. A project of the kit 1.x goes to 2.0 by a script
   (`tools/migrate-1x.py`), on a new branch `agent-kit-2.0` (or the one
   of `--branch`; in the cloud or in Cowork, the session's own). It
   writes `docs/kit.toml` with the values the template was filled with,
   moves the project's own paragraphs of `AGENTS.md` into its block,
   merges the new kit into the kit's files in three ways, with the
   template of 1.x as the base, and marks each conflict, brings the new text of the template into the
   project's pages, writes plain the labels in bold that the template
   1.x prescribed, marks where the history written by hand ends, and
   runs the checks. It commits nothing: the agent reviews the change and
   opens the pull request.

For a project of 1.x, in order:

1. Commit what is open: the migration refuses a working tree with
   changes, and a branch `agent-kit-2.0` left from an earlier try.
2. Run `install.sh update` in the project. When it says that a value is
   not in the files of the project (the files the template filled were
   rewritten), give it as to `existing`:
   `install.sh update --summary "..." --maker "..."`. `--profile` sets
   the profile too. It says what it removed, the
   pages that took the new text of the template, the pages it left as
   they were, and the files of the kit that the project had changed.
3. Open your agent there and say "review the update of the kit". It
   resolves the conflicts, reads the change with `git diff`, takes back
   what was the project's into the project's own files, and opens the
   pull request. The checks fail while a conflict is left, and
   `migrate-1x.py --check` names each file that still holds one.

The project starts on the `guided` profile unless `--profile` says
otherwise; change the line of `docs/kit.toml` for `frontier`
([The profile](#the-profile)).
`python3 ~/.agent-kit/tools/migrate-1x.py PATH --check` says whether a
project is already one of 2.0, and runs its checks. If the kit's skills
are installed in your home folder, delete there the folders of the
skills that 2.0 removed or renamed: `defer-work`, `record-decision`,
`capture-lesson`, `humanizer`, `interview-owner` and `report-to-owner`.

From 2.0 on, the project itself is updated by its agent: say "update the
kit". It reads the kit's `HISTORY.md` from the project's version on,
merges the kit's files with `scripts/kit.py update` (`scripts/update-kit.py`),
runs the checks and opens a pull request (the `update-from-template`
skill). The merge has three ways: the template of the project's version,
the project and the new template. What the project fitted in a file of
the kit stays and takes the kit's change; where both changed the same
lines, the agent resolves the conflict it marks; a file of the kit the
project deleted stays deleted. What belongs to the project whole:

- its own rules, in the block of `AGENTS.md` between the `project`
  markers;
- its checks, in `scripts/project-checks.sh` and
  `.github/workflows/project.yml`;
- the skills it added;
- the files the kit gives once (`CONTRIBUTING.md`,
  `docs/engineering.md`), its docs, its records and its code.

The update fills the template with the values of `docs/kit.toml`, so it
asks nothing.

## Starting from GitHub's "Use this template"

If you prefer the button, make a repository of the template folder once:

```sh
cp -R agent-kit/project-template my-template && cd my-template
git init -b main && git add -A && git commit -m "Agent project template"
gh repo create my-template --private --source . --push
```

and mark it "Template repository" in its settings. A project made with the
button is filled by the agent when you first open it; run
`scripts/setup-github.sh` in it to turn the review on. Do not use the
button on the kit's repository itself: that copies the whole kit.
