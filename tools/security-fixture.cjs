// Writes a small output directory of a full audit of the skill security-audit
// that its two validators accept, for tools/test-kit.sh.
// Usage: node tools/security-fixture.cjs SKILL_DIR OUTPUT_DIR
const fs = require("fs"), path = require("path");
const [skill, out] = process.argv.slice(2);
const { canonicalCoverageId } = require(path.join(skill, "validate-coverage-ledger.cjs"));
function unit(cls, status, extra) {
  const refs = { surface: "src/router.ts#POST /orders/:id", boundary: "src/authz.ts#requireOwner",
    subsystem: "src/api", attack_class: "ATTACK-CLASSES.md#" + cls };
  return Object.assign({ coverage_id: canonicalCoverageId(refs), canonical_refs: refs,
    surface: "Update-order route", boundary: "Order ownership", subsystem: "API", attack_class: cls,
    starting_paths: ["src/router.ts"], ordinary_attack_class_block: "ATTACK-CLASSES.md#" + cls,
    selected_companion_blocks: [], excluded_blocks: [], prior_status: "none", attempts: [], wave: 1,
    status, agent_id: null, reviewed_paths: [], local_checks: [], result_fingerprints: [], unresolved: [] }, extra);
}
const check = { agent_id: "hunter-1", reviewed_paths: ["src/router.ts"], invariant: "The route checks ownership.",
  method: "source", result: "The update runs without an owner check.", artifact: null };
const ledger = [
  unit("Access control", "candidate", { agent_id: "hunter-1", reviewed_paths: ["src/router.ts"], local_checks: [check],
    result_fingerprints: ["src-orders-missing-owner-check"] }),
  unit("Injection", "covered", { agent_id: "hunter-2", reviewed_paths: ["src/router.ts"],
    local_checks: [Object.assign({}, check, { agent_id: "hunter-2", result: "Queries are parameterised." })] }),
].sort((a, b) => (a.coverage_id < b.coverage_id ? -1 : 1));
const step = (kind, file, line) => ({ kind, file, line, scope: "update", description: "The order id reaches the update." });
const findings = [{
  verdict: "confirmed", fingerprint: "src-orders-missing-owner-check", title: "Missing ownership check",
  description: "A user can change another user's order.", root_cause: "update omits the owner check.",
  intended_behavior: "Only the owner changes an order.",
  trace: [step("entrypoint", "src/api/router.ts", 10), step("sink", "src/api/store.ts", 30)],
  evidence: [{ file: "src/api/router.ts", line: 10, description: "No owner check before the update." }],
  conditions: [], execution: { attacker_perspective: "A signed-in user.", payloads: ["Another user's order id."],
    instructions: ["Send the id to the route."], observed_result: "The other order changes." },
  remediation: { strategy: "Check the owner before the update." },
  severity: { likelihood: { score: "high", reason: "Reachable by any user." },
    impact: { score: "high", reason: "Cross-user write." }, overall_severity: "high" },
  confidence: { score: "high", reason: "Reproduced with a fixture." } }];
const meta = { run_id: "run-1", repo: "demo", target: "/tmp/demo", source_ref: "0123456789abcdef clean",
  profile: "quick", scope_paths: [], budget: null, execution_policy: "sandboxed-source-and-local-only", run_status: "complete" };
fs.mkdirSync(out, { recursive: true });
fs.writeFileSync(path.join(out, "coverage-ledger.json"), JSON.stringify(ledger, null, 1));
fs.writeFileSync(path.join(out, "findings.json"), JSON.stringify(findings, null, 1));
fs.writeFileSync(path.join(out, "run-metadata.json"), JSON.stringify(meta, null, 1));
fs.writeFileSync(path.join(out, "REPORT.md"), "# Report\n\n| Id | Severity |\n| --- | --- |\n| A | **high** |\n\n- One <script>alert(1)</script> item\n\n```\ncurl -X POST <x>\n```\n");
