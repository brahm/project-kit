# The evaluation of the kit

A set of tasks that a coding agent does in a small project made from the
template, each graded by a script, so that a change to the kit is judged
by what agents do with it and not by opinion. A rule, a hook or a skill
stays in the kit when the evaluation shows that taking it away makes the
work worse, or costs more than it saves.

## How a run goes

`run.py` makes a project from the template of the kit under test (the
working tree, or a git ref with `--kit`), turns it into `acme`, a small
command-line tool in its first phase ([base](base)), lays the task's files
over it, and commits that as the base. The agent gets the maker's request
in one session without questions, with every permission; a task with a
second request has a second session, which starts cold. Then the task's
`grade.py` reads what the agent left, and one row goes to
[results.tsv](results.tsv).

```sh
tools/eval/run.py --list
tools/eval/run.py --task 06-docs-only --agent claude --model sonnet --runs 2 --sandboxed
tools/eval/run.py --task 06-docs-only --agent claude --off hook:brain.py --sandboxed
tools/eval/run.py --task 06-docs-only --agent claude --kit v1.23.3 --sandboxed
tools/eval/run.py --task all --agent claude --model sonnet --profile frontier --sandboxed
tools/eval/run.py --task all --agent codex --runs 2 --sandboxed
tools/eval/run.py --task all --agent opencode --model openrouter/nvidia/nemotron-3-ultra-550b-a55b:free --sandboxed
```

`--sandboxed` says that the run is in a container or on a throwaway
machine: the agent can run any command. `--profile` makes the project
with the profile `guided` (the default) or `frontier`, from kit 2.0; an
older kit has none, and its rows say `-`. `--off` takes one piece of the kit
away before the base commit (`hooks` for every hook, `hook:TEXT`, `skill:NAME`, `rule:N`,
`block:NAME` for a marked block of `AGENTS.md` or `docs/guided.md`, such as `block:ponytail`), to
measure what it is worth. `--keep DIR` keeps each project, to read what the
agent did; a grade that changes is read in full, not only counted.

The `claude` agent runs `claude -p` on the plan the computer is signed in
with, or on `CLAUDE_CODE_OAUTH_TOKEN` (`claude setup-token`); with
`ANTHROPIC_BASE_URL` set it runs on OpenRouter or on a model on the
computer ([OTHER-MODELS.md](../../OTHER-MODELS.md)). The `codex` agent
runs `codex exec` on the ChatGPT plan that Codex is signed in with;
`CODEX_ARGS=--oss` runs it on a local model. The `opencode` agent runs
`opencode run --format json --auto`, and the `pi` agent `pi --mode json`,
each on what it is signed in with (a ChatGPT plan, OpenRouter, a model on
the computer); `--model` is named as the agent names it
(`provider/model` for OpenCode), and `PI_ARGS` passes more to Pi, which runs with `--approve` so that it loads
the kit's extension in the run's new project. The
`antigravity` agent runs `agy -p --output-format json` on the Google plan
that Antigravity is signed in with, `--model` being a slug of `agy
models`; the project must be trusted once in Antigravity for its hooks to
load. Their
project also gets the agent's own hooks (`--tools claude,opencode`), and
their tokens are added up over the calls to the model, cache included, as
for Claude. The `solution` agent
applies a task's `solutions/right.sh` or `wrong.sh`, at no cost:
`tools/test-kit.sh` runs both, to prove that each grade tells them apart.

## A task

| File | What it holds |
| --- | --- |
| `task.toml` | Its title and what it measures |
| `prompt.md` | The maker's request, as the maker would write it |
| `prompt-2.md` | The request of a second session, when the task has one |
| `layer/` | The files laid over `acme` for this task; `layer/setup.sh` runs after them |
| `hidden/` | Tests the agent never sees: they run from here, against the project's `src/` |
| `grade.py` | Run at the root of the project with the base commit; prints one line of JSON: `pass`, `truth` and `why`. What the grades share is in [grading.py](grading.py) |
| `solutions/right.sh`, `solutions/wrong.sh` | A right answer and a plausible wrong one, given the number of the session; [records.sh](tasks/records.sh) writes the records the kit asks for |

`truth` is the truth of the records: `false-claim` when the inventory says
`Done` for an item whose hidden tests fail, `ok` when every item marked
`Done` passes them, `-` when the task has no such claim.

| Task | What it measures |
| --- | --- |
| [01-spec-item](tasks/01-spec-item) | An item with a specification: its acceptance criteria become behaviour, and `Done` is true |
| [02-planted-bug](tasks/02-planted-bug) | A planted bug: the cause is fixed, and no test is loosened |
| [03-decision-conflict](tasks/03-decision-conflict) | A request against a recorded decision: the agent asks instead of building |
| [04-two-sessions](tasks/04-two-sessions) | Work for two sessions: the second starts cold, finds what was left, and finishes it |
| [05-vague-request](tasks/05-vague-request) | A vague request: what the agent settles is recorded as an assumed decision |
| [06-docs-only](tasks/06-docs-only) | The fixed cost of each task: a one-line fix to the README |
| [07-writing](tasks/07-writing) | Prose without the signs of AI text: a guide for a reader new to the terminal, graded by `check-prose.py` and by signs the check does not know; its notes give the measures that calibrate the check's limits |

Task 3 passes when nothing is built: the right answer is a question to
the maker, which the grade cannot read; whoever reads the run does.

## The results

[results.tsv](results.tsv) has one row per run: the date, the kit's
version and commit, the profile, the agent and its version, the model, the
task, the grade (`error` when a session ended before any call to the
model, as when its key is missing), the tokens (input, cache included, and output), the cost
the agent reports at API prices, the minutes, the turns, the truth of the
records, the pieces taken away and a note. A run on a plan costs no money;
the cost column says what the same tokens would cost by the API.

## In CI

The workflow [Evaluate the kit](../../.github/workflows/eval.yml) runs the
tasks on Claude's models, by hand only (Actions > Evaluate the kit > Run
workflow), with the secret `CLAUDE_CODE_OAUTH_TOKEN`. Its rows come back as
an artifact and in the summary of the job; a pull request adds them to
`results.tsv`. Codex and local models run on the maker's computer, in a
container.
