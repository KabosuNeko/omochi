# OpenCode Setup Prompt — Self-Updating Edition

> Created: 2026-08-01 · Updated: 2026-10-21 (model references and Windows notes) ·
> OpenCode: 2.0+ · OS: CachyOS (Arch, fish) and Windows 11 (PowerShell)
> Note: Every model ID in this prompt is a REFERENCE ONLY, valid at the time of
> writing. When running, the agent MUST discover live models (step 0) and
> substitute any ID that no longer exists.

```markdown
# OpenCode Personal Setup — Self-Updating Edition

## Invariant Rules (never violate)
1. NEVER hardcode model IDs. Every model must be discovered at runtime via:
   opencode models  (lists every provider/model pair; no provider argument).
2. If a model named in this prompt no longer exists in the live list, pick the
   closest replacement using the ROLE CRITERIA table below, and log
   "replaced X -> Y (not on Go anymore)" in the file you wrote.
3. Plugins always use @latest, never pin versions.
4. Every step must be idempotent (safe to re-run, never breaks existing config).
5. Never overwrite config blindly — always backup and review diffs first.
6. Never use temporary configs from /tmp as the final config.

## System
- Detect the platform at runtime (`$env:OS` / PowerShell on Windows).
- Linux (primary): CachyOS (Arch); Fish shell (`set -gx` / `set -Ux`);
  packages via pacman (yay/paru for AUR).
- Windows: PowerShell; winget where a package exists, official installers
  elsewhere; env vars via `setx` (persistent, new terminal needed).
- Global paths keep the same layout on both platforms under `$HOME`:
  `~/.config/opencode`, `~/.agents/skills`, `~/.local/share/opencode`.
  Exception: the rtk config is `~/.config/rtk/config.toml` on Linux but
  `%APPDATA%\rtk\config.toml` on Windows (`rtk config` prints the path).
- Preserve all existing configuration.
- The steps below are platform-neutral; commands are written in Unix form.
  On Windows use the equivalents in "Platform notes".

## Platform notes (Windows equivalents)
- Install bun: `powershell -c "irm bun.sh/install.ps1 | iex"` (setup.ps1 does
  this already; skip when `bun --version` works).
- Install rtk: `winget install rtk-ai.rtk`; fallback is the prebuilt
  rtk-x86_64-pc-windows-msvc.zip from the rtk-ai/rtk releases.
- Copy a tree: `Copy-Item "$Source\*" $Destination -Recurse -Force`
  (Unix: `cp -r SRC/. DST/`).
- File compare / `diff -r`: re-run `setup.ps1` — it compares content hashes
  and backs up a differing file before replacing it.
- Persistent env var: `setx VAR "value"` then open a new terminal
  (Unix: `set -Ux VAR "value"`).
- Text search / file exists: `Select-String -SimpleMatch PATTERN FILE` /
  `Test-Path FILE`.
- Smoke test: `powershell -ExecutionPolicy Bypass -File ~/omochi/scripts/smoke.ps1`.

## Step 0 — Refresh before setup
- opencode upgrade (Unix installs; Windows npm installs:
  `npm install -g @opencode/cli@latest`)
- opencode models  -> snapshot the current model list; provider pricing
  lives in the OpenCode console, not the CLI. This is the source for step 4.

## Steps
1. Inspect ~/.config/opencode; back up every file you will touch
   (opencode.jsonc, package.json, ~/.local/share/opencode/auth.json,
   ~/.agents/skills if present) -> .bak-<date>.
2. Install bun if missing (Linux: sudo pacman -S bun; Windows: see
   "Platform notes"; the setup scripts normally did this already)
3. Write ~/.config/opencode/opencode.jsonc (fixed structure; models come from
   the step 4 discovery):
   - model: <main> · small_model: <worker>
   - agent: {"plan": {"model": "<planner>", "mode": "primary"}}
   - plugin: [["@plannotator/opencode@latest", {"workflow": "plan-agent", "planningAgents": ["plan"]}]]
     (plannotator runs on the plan agent. OpenCode 2.0 handles multi-agent,
     worktrees, and context compaction natively; no external OMO, worktree,
     or dcp plugins are required)
   - instructions (non-plugin shell rules, remote):
     ["https://raw.githubusercontent.com/JRedeker/opencode-shell-strategy/trunk/shell_strategy.md"]
     (teaches non-interactive command forms: -y/-n flags, sudo -n, ssh
     accept-new; no TTY/PTY in opencode so interactive commands hang)
   - mcp (minimal footprint; rely on native file/git/search/web tools):
     - context7-remote: remote https://mcp.context7.com/mcp (live SDK & library docs, zero local CPU/RAM overhead)
     (Avoid redundant local MCPs like filesystem, git-mcp, memory, fetch, or sequential-thinking — OpenCode 2.0 native tools and model thinking are strictly superior and consume fewer tokens)
   - NEVER hardcode API keys: use {env:VAR} or auth.json only
4. Assign models by role (pick from the live list; names in brackets are
    current-model references only). PRICING POLICY: prefer cheap opencode-go
    models with long context/output limits (deepseek flash 1M/384K, deepseek
    pro 1M/384K, qwen3.7-plus 1M). AVOID pricey tiers for
    routine work (kimi, full-size glm at ~$1+/$4+, and similar — they
    only earn their cost at specialized niches); cheap flash variants
    with long limits (e.g. glm-5.3-flash) are fair game. Every
    agent/category fallback chain MUST end with a live free model
    (opencode-go/beam-free or opencode-go/hy4-flash-free) so the setup
    keeps working on zero balance.
    | Role | Selection criteria (priority order) | 2026 reference |
    |---|---|---|
    | Main coding (complex logic, architecture, heavy generation) | Cheapest fast reasoning on Go with long limits (prioritize deepseek-v4.1-flash for lowest cost & latency; fallback: deepseek-v4-pro, qwen3.8-max) | deepseek-v4.1-flash (fallback: deepseek-v4-pro, qwen3.8-max) |
    | Worker (small_model: autocomplete, boilerplate, light tasks) | Cheapest live free model with long limits. Prefer the OpenCode Go provider (opencode-go/beam-free, opencode-go/hy4-flash-free); opencode-provider free models may be blocked by the workspace privacy setting | beam-free (fallback: opencode-go/hy4-flash-free, opencode-go/deepseek-v4.1-flash) |
    | Planner/Reviewer (deep reading, planning, code review) | Cheap code-capable on Go, long context (1M), vision is a plus | qwen3.7-plus (fallback: qwen3.8-max, deepseek-v4.1-flash, deepseek-v4-pro) |
   For EACH role: run `opencode models` and confirm the provider/model line
   exists; if missing, pick the closest per criteria and log the substitution.
5. Native Multi-Agent Architecture (OpenCode 2.0 Native):
   OpenCode 2.0 includes native multi-agent support, native worktrees, and
   native context compaction. We do NOT install oh-my-openagent (OMO),
   opencode-worktree, or opencode-dcp — avoiding 40MB of bloat, brittle
   experimental hooks, and version breakages on OS updates.
6. Multi-Agent & Skill Specialization:
   - Primary coding agent uses <main> (cheapest fast reasoning on Go).
   - Background worker & title generator use <worker> (free beam-free or another live free model).
   - Plan agent uses <planner> (code-capable Qwen on Go).
    - All persona roles (code review, bug hunting, docs reading, frontend design,
     quickshell, test writing, refactoring, containerization, db architecture,
     api design, git workflow, security audit, typesafe AI) are cleanly fulfilled by omochi's
     25 specialized skills under ~/.agents/skills/.
 7. Optional free-tier fallback: run `opencode auth login` and select
    "OpenCode Zen". Free opencode-provider models may require enabling
    "Allow free endpoints that train on request data" in the workspace
    privacy settings; when blocked, use the Go provider's free models
    (opencode-go/beam-free, opencode-go/hy4-flash-free).
 8. Specialized skills: setup.sh installed the repository's skill set into
    ~/.agents/skills/<name>/SKILL.md. Verify; never re-author skill content.
    - Source of truth: ~/omochi/.agents/skills/ (25 skills, listed in
      docs/SKILLS.md). `ls ~/.agents/skills` must show the same names, and each
      directory needs a SKILL.md with name + description front matter.
    - If a skill is missing or stale, run exactly one deterministic command:
      `cp -r ~/omochi/.agents/skills/. ~/.agents/skills/` (Windows: the copy
      equivalent in "Platform notes"). If ~/omochi is absent, run setup.sh
      (Windows: setup.ps1) first.
 9. Project & Global Templates: the setup script already installed
    ~/.config/opencode/templates/project-docs/{AGENTS,SPEC,ROADMAP,TASKS}.md and
    ~/.config/opencode/AGENTS.md from ~/omochi/templates/. Verify with
    `diff -r` against the repo (Windows: re-run setup.ps1, which compares
    content hashes); re-run the setup script instead of writing them by
    hand. It keeps a `.bak-<timestamp>` beside a locally edited file
    before replacing it.
10. Optional env var: OPENCODE_API_KEY. Skip it when `opencode auth login`
    already stored the opencode-go credentials (`opencode auth list` shows the
    stored key) - the setup runs without it. Set it only when the key must come
    from the environment: set -gx OPENCODE_API_KEY "sk-..."
    then set -Ux OPENCODE_API_KEY "sk-..." (persistent; never store keys in
    config files). Windows: `setx OPENCODE_API_KEY "sk-..."` then open a
    new terminal.
11. rtk (token saver): single Rust binary that compresses bash/shell tool
    output before the agent reads it.
    - Binary: installed by the setup script — Linux: ~/.local/bin/rtk (NO
      pacman package; official installer: curl -fsSL
      https://raw.githubusercontent.com/rtk-ai/rtk/refs/heads/master/install.sh | sh);
      Windows: winget install rtk-ai.rtk
    - Plugin: the setup script installs it from ~/omochi/plugins/rtk.ts to
      ~/.config/opencode/plugins/rtk.ts — do not write the code from this
      prompt. OpenCode 2.0 API: `ctx.tool.hook("execute.before", ...)`; only
      bash/shell commands are rewritten, so native Read/Grep/Glob/LSP bypass
      it. The file carries the exit-code and argv-array reasoning inline; see
      Known traps 5.
    - Config: write ~/.config/rtk/config.toml (Windows:
      %APPDATA%\rtk\config.toml — confirm the path with `rtk config`):
        [hooks]
        exclude_commands = ["opencode", "code", "cursor", "zed", "nvim", "vim", "nano", "git-credential", "pinentry"]
      (TRAP: never let rtk compress `opencode models` — model discovery
      needs raw output; excluded commands make `rtk rewrite` return "", and
      the plugin treats empty output as pass-through)
    - Other agents (skip each one that is not installed):
      Claude Code (`~/.claude` exists): `rtk init -g --hook-only --auto-patch`
      patches ~/.claude/settings.json; `rtk init -g --show` then reports the
      hook. omp (`~/.omp/agent` exists): `PI_CODING_AGENT_DIR=~/.omp/agent
      rtk init -g --agent pi` writes ~/.omp/agent/extensions/rtk.ts (omp
      cannot use the opencode plugin; it logs "does not export a valid
      factory function" for it, which is harmless).
    - Degrades safely: plugin disables itself if rtk is missing from PATH;
      rewrite errors pass the command through unchanged. On command failure
      rtk stores the full output and prints a `rtk recall <hash>` hint
      (`rtk recall --list` lists entries; tee files under
      ~/.local/share/rtk/tee/ are the Unix legacy mode).
    - Uninstall: delete ~/.config/opencode/plugins/rtk.ts and the rtk binary
      (Linux: rm -f ~/.local/bin/rtk; Windows: winget uninstall rtk-ai.rtk)
12. Review the diff of EVERY changed file against its backup, highlighting
    the model configuration section.
13. Smoke tests:
    - opencode --version (expected: 2.0+)
    - after the `opencode run` checks below, the server log (`opencode.log`
      in the `log` dir from `opencode debug paths`) contains
      `mcp connected server=context7-remote`; do not use `opencode mcp list`
      or `opencode plugin list`, they print nothing in 2.2.x even when loaded
    - grep -q 'opencode-shell-strategy' ~/.config/opencode/opencode.jsonc
      (instructions URL present)
    - opencode run -m opencode-go/beam-free "Reply with exactly: OK"
      (verifies free fallback works end-to-end)
    - opencode run "List the files in this repo and read one file"
      (verifies repo reading)
    - confirm skills are discovered from ~/.agents/skills
    - rtk --version && rtk rewrite "git status" (expect: "rtk git status")
    - test -f ~/.config/opencode/plugins/rtk.ts && grep -q
      'exclude_commands' ~/.config/rtk/config.toml
    - Plugin actually rewrites: `bash ~/omochi/scripts/smoke.sh` (it runs one
      shell command through opencode and fails unless `rtk gain` shows a new
      processed command; OpenCode 2.3+ no longer logs `spawning process`)
    - Windows: run the same checks with the "Platform notes" equivalents
      (Select-String instead of grep, Test-Path instead of test -f,
      `powershell -ExecutionPolicy Bypass -File ~/omochi/scripts/smoke.ps1`
      instead of smoke.sh, and %APPDATA%\rtk\config.toml for the rtk config)

## Required Output
1. The actual JSONC written (highlight the model section).
2. The env-var commands used, when OPENCODE_API_KEY was set (Fish on Linux,
   setx on Windows).
3. List of changed files + diffs (highlight model config).
4. Smoke test results + MODEL SUBSTITUTION TABLE if any ID changed.

## Maintenance (re-run this prompt anytime you want an "auto update")
- Models change / new models appear: re-run this prompt as-is — step 0
  refreshes, step 4 re-discovers, step 5 is idempotent, and the diff review
  surfaces exactly what changed.
- Do not touch plugin entries; @latest updates itself. If a plugin breaks
  after an update: `opencode plugin remove <plugin>` and then
  `opencode plugin add <plugin>` (installed files live under
  `~/.cache/opencode/packages/<plugin>@<version>/node_modules/`).
- If opencode-go reports "Insufficient balance", top up at the workspace
  billing page; free fallbacks (opencode-go/beam-free) keep working meanwhile.
```

### Known traps (from a real setup, 2026-08-01; updated 2026-10-21)

1. **npm v11 blocks git deps** — `npx github:github/git-mcp` fails with
   EALLOWGIT; `bunx github:...` resolves to a 404 tarball. Use the npm
   package: `npx -y git-mcp`.
2. **opencode-go account state** — deepseek-v4.1-flash may require a manual
   opt-in (China-hosted), and prepaid balance is separate from subscriptions.
   Check the workspace page if a model errors out.
3. **rtk is pre-1.0 and rewrites every bash/shell command** — covers only
   the bash/shell tool (Read/Grep/Glob/LSP bypass it), so opencode savings <
   Claude Code. Always exclude `opencode` in the rtk config (Linux:
   ~/.config/rtk/config.toml; Windows: %APPDATA%\rtk\config.toml) so model
   discovery keeps raw output. When a rewritten command fails, rtk prints a
   `rtk recall <hash>` hint — read the stored output instead of re-running
   (tee logs under ~/.local/share/rtk/tee/ are the Unix legacy mode). Check
   `rtk gain` after a week; if savings are negligible: rtk init -g --uninstall.
4. **Sequential Thinking with Native Reasoning Models** — when using models
   with built-in CoT reasoning (DeepSeek Pro/R1, Qwen Reasoning), having the
   `@modelcontextprotocol/server-sequential-thinking` MCP active can trigger
   double-reasoning loops (model reasons in thought tokens, then calls the
   sequential thinking tool, doubling latency and token consumption).
   Avoid sequential-thinking in OpenCode 2.0; rely on model native thinking.
5. **`rtk rewrite` exits non-zero on success (verified 2026-09-28)** — it exits
   3 with the rewritten command on stdout, and 1 with empty stdout when no
   filter matches. A plugin that treats a thrown `execSync` as failure drops
   every rewrite: commands run unrewritten while `rtk rewrite` itself looks
   correct in a smoke test. Gate on stdout, not the exit status, and pass the
   command as an argv array (interpolating it into a shell string re-expands
   `$()` inside the agent's own command). Proof: run one shell command through
   opencode, then check that `rtk gain -f json` shows a higher `total_commands`
   (OpenCode 2.3+ no longer logs `spawning process`).
6. **opencode 2.0 is not on winget (verified 2026-10-14)** — the winget
   package (SST.opencode) stops at 1.18.x, so OpenCode 2.0+ on Windows comes
   from `npm install -g @opencode/cli` or the standalone
   opencode-windows-x64.zip. When an older winget copy stays on PATH, remove
   it (`winget uninstall SST.opencode`) so the 2.0 binary resolves.
7. **rtk on Windows: winget id and config path (verified 2026-10-14)** —
   `winget install rtk-ai.rtk` installs rtk.exe onto PATH; the config lives
   at `%APPDATA%\rtk\config.toml`, not `~/.config/rtk/` (`rtk config` prints
   the effective path).
8. **The plugin probes rtk with `rtk --version`, not `which` (verified
   2026-10-14)** — on Windows execSync runs through cmd.exe, which has no
   `which`, so the old probe disabled the plugin silently. Keep the
   spawnSync-based probe so the plugin works on both platforms.
