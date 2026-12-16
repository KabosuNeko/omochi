# Project tasks

## Current phase: Phase 5 (Windows support)

- [x] Port the setup to Windows: `setup.ps1`, platform-aware prompt, portable rtk plugin probe, PowerShell installer tests, Windows CI job.
  - Acceptance criteria: `test-install.ps1` passes (install, backup, idempotency, dry-run); the prompt documents the Windows paths (npm opencode 2.0, winget rtk, `%APPDATA%\rtk\config.toml`); `validate.sh` parses the PowerShell scripts.
  - Automated validation: `validate.sh`, `test-install.ps1`, CI Windows job.
- [x] Sync Ponytail v5.2.0: vendor the full 6-skill family (+5), rewrite the ladder in `templates/global-AGENTS.md`, rename the code marker to `shortcut:`.
  - Acceptance criteria: skills and ladder match upstream v5.2.0; `validate.sh` green; `docs/SKILLS.md` lists all 23 skills and the refreshed external sources.
  - Automated validation: `validate.sh`, CI.
- [x] Add the `aspnet-mvc-framework` skill (24 skills): .NET Framework MVC 5 conventions, csproj registration traps, ADO.NET data access, MSBuild + IIS Express build/run/verify.
  - Acceptance criteria: the build and IIS Express commands in the skill reproduced against a real MVC 5 project; `validate.sh` and CI green.
  - Automated validation: `validate.sh`, CI.

- [x] Share the setup with Claude Code and omp: the setup scripts mirror skills and global rules into `~/.claude` when it exists; the setup prompt installs the rtk hook for Claude Code and the rtk extension for omp.
  - Acceptance criteria: `test-install.sh` covers both the `~/.claude` and no-`~/.claude` paths; `rtk init -g --show` reports the Claude hook; omp discovers `~/.agents/skills`.
  - Automated validation: `validate.sh`, `test-install.sh`, `test-install.ps1` (CI Windows job).

## Phase 4 (OpenCode 2.0 Native "Super Lean") — completed

- [x] Migrate to OpenCode 2.0 native multi-agent, worktrees, and context compaction.
  - Acceptance criteria: remove OMO, worktree, and dcp plugins from global manifest; rely on native 2.0 capabilities.
  - Automated validation: `validate.sh`.
- [x] Streamline plugins manifest to verified OpenCode 2.0 packages (`@plannotator/opencode`).
  - Acceptance criteria: `opencode-plugins.txt` contains only active V2 plugins; zero load errors in OpenCode 2.0.
  - Automated validation: `validate.sh`.
- [x] Rewrite RTK shell rewrite hook to the OpenCode 2.0 V2 plugin API (`export default { id, setup(ctx) }`, `ctx.tool.hook("execute.before", ...)`).
  - Acceptance criteria: `~/.config/opencode/plugins/rtk.ts` uses domain hooks; token savings preserved.
  - Automated validation: smoke test `rtk rewrite`.
- [x] Integrate Ponytail minimalist rules and anti-slop gates directly into AGENTS and skills.
  - Acceptance criteria: no external npm plugin needed for craftsmanship rules; portable across OpenCode versions.
  - Automated validation: `validate.sh`.
- [x] Expand Ponytail craftsmanship skill suite to 16 specialized skills.
  - Acceptance criteria: add docker-expert, database-architect, api-designer, git-workflow, and security-audit.
  - Automated validation: `validate.sh`.
- [x] Streamline MCP configuration to minimal footprint (context7-remote + fetch).
  - Acceptance criteria: remove dead/bloated MCPs (git-mcp, sequential-thinking, memory, github, filesystem) in favor of native tools.
  - Automated validation: `opencode mcp list`.
- [x] Purge all legacy OMO references, remove dead omo-routing template, and align documentation.
  - Acceptance criteria: zero stale OMO/DCP mentions in active files; validate.sh and test-install.sh pass.
  - Automated validation: `validate.sh` and `test-install.sh`.
- [x] Add typesafe-ai skill (17 skills total) for TypeSafe and Jev System One programming model.
  - Acceptance criteria: official typesafe-ai skill added, documented, and passing validate.sh.
  - Automated validation: `validate.sh`.
- [x] Unify skill provisioning into ~/.agents/skills/ (single canonical directory matching repo layout).
  - Acceptance criteria: eliminate artificial guardrail/personal skill split; all 17 skills provisioned 1:1 to ~/.agents/skills/; docs and setup prompt aligned.
  - Automated validation: `validate.sh` and `test-install.sh`.
- [x] Move skill installation out of the AI prompt into `setup.sh`.
  - Acceptance criteria: `setup.sh` installs the skills into `~/.agents/skills/` idempotently; `--dry-run` changes nothing; the prompt verifies, never re-authors.
  - Automated validation: `test-install.sh`.
- [x] Fix the rtk plugin: `execSync` discarded every rewrite (`rtk rewrite` exits 3 on success).
  - Acceptance criteria: the bash tool's spawned command carries the `rtk ` prefix in the server log, and the command reaches rtk as an argv array instead of an interpolated shell string.
  - Automated validation: `opencode run --auto` plus a server-log grep (manual smoke).
  - Note: supersedes the `rtk rewrite`-only smoke test of the plugin entry above, which passed while the plugin rewrote nothing.
- [x] Ship `plugins/rtk.ts` in the repo, provision every managed file from `setup.sh`, and gate the plugin transpile.
  - Acceptance criteria: `setup.sh` installs skills, templates, global `AGENTS.md`, and the plugin, backing up a differing file before replacing it; `validate.sh` transpiles the plugin when bun is present; CI installs bun.
  - Automated validation: `validate.sh`, `test-install.sh`.
- [x] Add `scripts/smoke.sh` proving the rtk rewrite via the `rtk gain` command count (OpenCode 2.3+ no longer logs spawned shell commands).
  - Acceptance criteria: exits 0 only when the spawned bash command carries the `rtk ` prefix; needs a provider, so it stays out of CI.
  - Automated validation: manual `./scripts/smoke.sh`.
- [x] Sync upstream Ponytail v4.13.0 rules and add the `ponytail-audit` skill (18 skills).
  - Acceptance criteria: `templates/global-AGENTS.md` records the ladder caveat, the `ponytail:` marker convention, the never-lazy-about list, the one-runnable-check rule, and the upstream version; `ponytail-audit` audits the whole tree and stays report-only.
  - Automated validation: `validate.sh` (front matter, docs sync).


## Completed

- Phase 3 (Release readiness):
  - Wire `docs/` reference material (SKILLS, LAYOUT, WORKFLOW) into `AGENTS.md`.
  - Validate `templates/project-docs/` by the gate.
  - Verify README bootstrap instructions from a clean environment.
  - Integrate minimalist code ladder (Ponytail) into global instructions.
  - Integrate Anti-Slop craftsmanship gates into `frontend-design` skill.
  - Enrich `code-review` and `bug-hunt` skills with anti-overengineering and root-cause seam rules.

- Phase 1 (Foundation):
  - Bootstrap `setup.sh` (bun, opencode, rtk, repo clone).
  - `opencode-setup-prompt.md` with role-based model discovery and known traps.
  - 10 opencode-format skills under `.agents/skills/` (initial foundation).
  - `templates/` (global AGENTS, project docs); guardrail and personal skill split.
  - Root `AGENTS.md` maintenance instructions.
- Phase 2 (Maintenance gate):
  - `scripts/validate.sh` full gate (manifest, skills, templates, shellcheck, secrets).
  - `scripts/test-install.sh` isolated installer tests.
  - `.github/workflows/validate.yml` CI gate.
  - `opencode-plugins.txt`, `.rtk/filters.toml`, non-interactive shell rules.

## Maintenance

- [x] Add the `i-have-adhd` output-style skill (25 skills) and update the docs counts.
  - Acceptance criteria: skill installed by `setup.sh`; `validate.sh` and `test-install.sh` green.
- [x] Trim the MCP footprint to `context7-remote`; native webfetch/websearch handle web retrieval.
  - Acceptance criteria: `opencode mcp list` shows no local fetch MCP; `docs-reader` points at native web tools; `validate.sh` green.
- [x] Refresh for OpenCode 2.5 / rtk 0.45: replace the retired `beam-free` / `opencode-go/hy4-flash-free` refs, document the single "OpenCode" auth option (2.4+), add the `rtk init --opencode` overwrite trap, switch `cp -r` to `cp -R` (ShellCheck SC2336), and stop the node/npx bun shims from shadowing a real Node.js.
  - Acceptance criteria: `validate.sh` and `test-install.sh` green; `smoke.sh` passes on 2.5 with `opencode/deepseek-v4.1-flash-free`.
- [x] Phase 6 trim: install ponytail as the OpenCode plugin (`@dietrichgebert/ponytail@latest`, v5.4.0) instead of vendoring it; drop `code-review` (shadowed `ponytail-review`), `docs-reader`, and `typesafe-ai` (16 skills); replace the ladder in `templates/global-AGENTS.md` with a pointer to the plugin; correct the rtk failure hint (`[full output: <path>]`, rtk 0.45 has no `recall`); stop OpenCode loading `~/.claude/skills` via the service env `OPENCODE_DISABLE_CLAUDE_CODE_SKILLS=1`.
  - Acceptance criteria: `opencode api skill.list` shows the 7 ponytail skills from the plugin cache and nothing under `~/.claude`; `opencode api command.list` lists the `/ponytail-*` commands; `validate.sh` and `test-install.sh` green.
- [x] Adopt four ideas from ChrisTitusTech/titstack: deny destructive git/gh commands in the OpenCode and Claude Code configs (with `rtk ` twins), three global rules (requested mode, untrusted content, honest completion), Dependabot for GitHub Actions, and fix the stale quickshell skill path.
  - Acceptance criteria: under `opencode run --auto`, force-push, `git reset --hard`, and `git clean` are denied while `git status` and a normal push still run; `validate.sh` and `test-install.sh` green.
