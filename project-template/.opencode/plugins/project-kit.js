// The kit's hooks for OpenCode: the state of the project at the start of
// each session (scripts/status.py, in the system prompt), and the refusal
// of a pull request whose change has no code review recorded
// (scripts/review.py gate), as Claude Code's hooks do. OpenCode reads
// AGENTS.md and the skills in .claude/skills by itself. Plain JavaScript,
// with no package to install; each part lets everything through when its
// script is missing (an old branch) or fails.
import { spawnSync } from "node:child_process";
import { existsSync } from "node:fs";
import { join } from "node:path";
import { Plugin } from "@opencode/plugin";

function python(dir, args, input) {
  return spawnSync("python3", args, { cwd: dir, input, encoding: "utf8", timeout: 30000 });
}

export default Plugin.define({
  id: "project-kit",
  async setup(ctx) {
    const dir = ctx.location?.directory || ctx.worktree || ctx.directory || process.cwd();
    let state;

    const getState = () => {
      if (state !== undefined) return state;
      const script = join(dir, "scripts/status.py");
      if (!existsSync(script)) {
        state = "";
        return state;
      }
      const run = python(dir, ["scripts/status.py"]);
      state = `${run.stdout || ""}${run.stderr || ""}`.trim();
      return state;
    };

    await ctx.session.hook("context", (event) => {
      const text = getState();
      if (text) event.system.push({ type: "text", text });
    });

    await ctx.tool.hook("execute.before", (event) => {
      if (event.tool !== "bash") return;
      const script = join(dir, "scripts/review.py");
      if (!existsSync(script)) return;
      const command = event.input?.command || "";
      const run = python(dir, ["scripts/review.py", "gate"], JSON.stringify({ command }));
      if (run.status === 2) {
        throw new Error((run.stderr || "Pull request refused: no code review recorded").trim());
      }
    });
  },
});
