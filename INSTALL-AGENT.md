# Installing Project Kit: the procedure for a coding agent

The maker pasted a prompt asking you to install this kit in the folder
you were opened in. The prompt is in [INSTALL.md](INSTALL.md), "From a
prompt", in English and Portuguese; it is the same for a new project, a
project under way and an update. Do it with `install.sh`, and leave
nothing for the maker to do but the steps that need their own terminal.
Talk to the maker in their language, and call them the maker.

Your shell has no terminal: `install.sh` and the scripts it runs ask
nothing and take their defaults, so give every value as an option.

## 1. Where you are running

Any coding agent with a shell on the maker's computer can do this: Claude
Code, Codex, Gemini CLI, Copilot, Cursor or Pi, in a terminal or in a
desktop app (the Code tab of the Claude app, the Codex app, Cursor, VS
Code). Find which case is yours before anything else.

| Your environment | What to do |
| --- | --- |
| A shell on Linux, macOS, or Windows inside WSL | Go on with step 2 |
| Windows, with PowerShell, cmd or Git Bash (`uname` says `MINGW`, `MSYS` or `CYGWIN`) | The kit runs in WSL: see "Windows" below |
| No shell at all, only chat or file tools | Stop: see "No shell" below |
| A shell in a sandbox, not on the maker's computer (the maker's home, `gh` sign-in and `~/.claude` are not there) | Go on, with `--no-github --no-user`, and give the maker the GitHub step for later: see "A sandbox" below |

### Windows

The kit's checks and hooks need bash and Python, so on Windows the project
lives in WSL and the agent runs there. Check with `wsl.exe -e true`.

- **WSL works.** Run every command of this page through
  `wsl.exe bash -lc '...'`. For a new project, offer a folder in the WSL
  home (`~/projects/NAME`), which is faster than one under `C:`; for a
  project under way, use its path seen from WSL (`wsl.exe wslpath -a 'C:\...'`).
  At the end, tell the maker to open their agent inside WSL from then on:
  a CLI in the "Ubuntu" terminal, VS Code or Cursor with "Connect to WSL".
  An app that cannot open WSL folders uses its CLI in Ubuntu instead.
- **No WSL.** Ask the maker to run `wsl --install` in PowerShell as
  administrator, restart, open "Ubuntu" once to create their user, and
  paste the same prompt again. Change nothing.

### No shell

Tell the maker that the kit installs from an agent with a terminal, and
name the ones they can use: the Code tab of the Claude desktop app, the
Codex app, Cursor, VS Code with Copilot, or any of the CLIs. They paste the
same prompt there. Or, in a terminal of their own:
`curl -fsSL https://raw.githubusercontent.com/brahm/project-kit/main/install.sh | sh`.
Do not copy the template by hand: the installer merges what a project
under way already has and writes each agent's settings, and a copy by hand
gets that wrong.

### A sandbox

Install the files with `--no-github --no-user`. At the end, give the
maker the command that does the GitHub part from their own terminal, at
the root of the project: for a project under way,
`curl -fsSL https://raw.githubusercontent.com/brahm/project-kit/main/install.sh | sh -s -- github`;
for a new project, first create an empty private repository on GitHub,
add it as `origin` and push `main`, then the same command.

## 2. Look before you change anything

- **The tools.** `git`, `python3` (3.11 or later), and `gh` for the GitHub
  part. If one is missing, install it when you can without a password
  (Homebrew on macOS); otherwise give the maker the command for their
  system and stop.
- **The kit.** Fetch it with the installer itself, which keeps it in
  `~/.agent-kit` (updating it when it is there) and adds the command
  `agent-kit` for the maker's next projects:

  ```sh
  curl -fsSL https://raw.githubusercontent.com/brahm/project-kit/main/install.sh | sh
  ```

  With no terminal and no arguments it only fetches. From here on, `$KIT`
  is `${AGENT_KIT_HOME:-$HOME/.agent-kit}`.
- **GitHub.** `gh auth status`. If it is not signed in, or its token
  scopes do not include `workflow`, ask the maker to run, in a terminal
  of their own (not through you, since it is interactive):
  `gh auth login -h github.com -s workflow`. Wait for it.
- **The folder.** Which case it is:

  | What is there | Case |
  | --- | --- |
  | `docs/kit.md` | The kit is already installed: go to "Updating" below |
  | Nothing, or only `.git` without commits, `.claude/settings.local.json`, `.DS_Store` | A new project |
  | A git repository with files | A project under way |
  | Files, but no git repository | A project under way, once the maker agrees to `git init` |

- **The maker's defaults.** The section between the lines
  `agent-project-kit: owner defaults` in `~/.claude/CLAUDE.md`, when it
  is there: the maker's name, languages, time zone, licence, GitHub account.

## 3. Ask once

In one message, each question with the answer you will assume:

- New project: what it is (one line, for `--summary`; the rest of what
  they say is the brief of step 5), the repository name (the folder's),
  public or private (private), and the GitHub account or organisation
  (the signed-in one).
- Project under way: whether `main` may be protected, so that from then
  on it changes only through pull requests whose checks pass (yes).
- Both: values missing from the defaults (the maker's name, languages, time zone,
  licence), and whether to also install the kit's rules and skills for
  all their projects (no, unless they ask).

If the maker told you to decide, go on with what you assumed. The kit
sets up every agent it supports, so the maker can change agents later;
pass `--tools` with your own name only if they want just one.

## 4. Run the installer

```sh
"$KIT/install.sh" new . --no-user --summary "..." [--public] [--github-owner ORG] \
    [--owner ... --owner-lang ... --dashboard-lang en|pt-BR --repo-lang ... --timezone ... --license ...]
"$KIT/install.sh" existing . --no-user [--no-rules] [the same value options]
```

Send the output to a file and read its end. It pushes the first commit
(new project), puts the kit on a branch `agent-kit` (project under way),
saves nothing as a secret, because the token needs a terminal, and writes
the rules of `main`. If it stops, fix the cause and run the same command
again; what is done is kept. For the maker's rules and skills, for every
project, if wanted: `"$KIT/user-level/install-user.sh"` with `--owner`,
`--owner-lang`, `--dashboard-lang`, `--repo-lang`, `--timezone`,
`--license` and `--github`.

## 5. Hand over the token, and go on

The automatic review needs the token of the maker's Claude plan. It must
never pass through this conversation: ask the maker to run, in a
terminal of their own, at the root of the project,

```sh
scripts/setup-github.sh
```

which offers to run `claude setup-token` and reads the token without
showing it. If the maker pastes a token in the chat anyway, do not repeat
it or write it anywhere; tell them to make a new one with
`claude setup-token`, since the one they pasted is now in a conversation.

Do not wait for it. Read the project's `AGENTS.md` and follow the
`start-project` skill (`.claude/skills/start-project/SKILL.md`): with the
maker's brief for a new project, or adopting the kit for a project under
way. Your session loaded its settings before the kit was there, so the
kit's hooks and skills start working in the maker's next session; until
then, read the skill files yourself. Then report: what was installed,
what you assumed, and the commands left for the maker, if they have not
run them yet.

## Updating

When the kit is already there, run `"$KIT/install.sh" update .`, and if
the project's kit version is older, follow its
`update-from-template` skill with `$KIT` as the template.
