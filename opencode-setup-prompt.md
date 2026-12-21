# OpenCode Setup Prompt - Self-Updating Edition

> Created: 2026-08-01 - Updated: 2026-12-15 (free model refs, auth flow, rtk trap) -
> OpenCode: 2.0+ (verified on 2.5) - OS: CachyOS (Arch, fish) and Windows 11 (PowerShell)
> Note: Every model ID in this prompt is a REFERENCE ONLY, valid at the time of
> writing. When running, the agent MUST discover live models (step 0) and
> substitute any ID that no longer exists.

```markdown
# OpenCode Personal Setup - Self-Updating Edition

## Invariant Rules (never violate)
1. NEVER hardcode model IDs. Every model must be discovered at runtime via:
   opencode models  (lists every provider/model pair; no provider argument).
2. If a model named in this prompt no longer exists in the live list, pick the
   closest replacement using the ROLE CRITERIA table below, and log
   "replaced X -> Y (not on Go anymore)" in the file you wrote.
3. Plugins always use @latest, never pin versions.
4. Every step must be idempotent (safe to re-run, never breaks existing config).
5. Never overwrite config blindly - always backup and review diffs first.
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
- File compare / `diff -r`: re-run `setup.ps1` - it compares content hashes
  and backs up a differing file before replacing it.
- Persistent env var: `setx VAR "value"` then open a new terminal
  (Unix: `set -Ux VAR "value"`).
- Text search / file exists: `Select-String -SimpleMatch PATTERN FILE` /
  `Test-Path FILE`.
- Smoke test: `powershell -ExecutionPolicy Bypass -File $HOME\omochi\scripts\smoke.ps1`.

## Step 0 - Refresh before setup
- If ~/omochi does not exist, bootstrap it instead of pulling:
  `curl -fsSL https://raw.githubusercontent.com/KabosuNeko/omochi/main/setup.sh | bash`
  (Windows: `powershell -ExecutionPolicy Bypass -c "irm https://raw.githubusercontent.com/KabosuNeko/omochi/main/setup.ps1 | iex"`),
  then skip the next bullet.
- Update omochi itself: `git -C ~/omochi pull --ff-only`, then re-run the setup
  script: `bash ~/omochi/setup.sh`. Windows: `git -C $HOME\omochi pull
  --ff-only`, then `powershell -ExecutionPolicy Bypass -File
  $HOME\omochi\setup.ps1` (PowerShell 5.1 does not expand `~` for native
  commands). If the pull changed opencode-setup-prompt.md, read
  the new file and follow it instead of this text. If the pull fails, report it
  and stop; do not reset or discard local changes.
- Upgrade OpenCode: `opencode upgrade` (Windows npm installs:
  `npm install -g @opencode/cli@latest`). Skip it when
  `pacman -Qo "$(command -v opencode)"` succeeds: pacman owns that install, so
  tell the user to run `sudo pacman -Syu` instead.
- opencode models  -> snapshot the current model list; provider pricing
  lives in the OpenCode console, not the CLI. This is the source for step 4.

## Steps
1. Inspect ~/.config/opencode; back up every file you will touch
   (opencode.jsonc, package.json, ~/.agents/skills if present) ->
   .bak-<date>. Never copy auth.json: no step edits it and it holds keys.
2. Install bun if missing (Linux: sudo pacman -S bun; Windows: see
   "Platform notes"; the setup scripts normally did this already)
3. Write ~/.config/opencode/opencode.jsonc (fixed structure; models come from
   the step 4 discovery):
   - model: <main> - small_model: <worker>
   - agent: {"plan": {"model": "<planner>", "mode": "primary"}}
   - plugin: [["@plannotator/opencode@latest", {"workflow": "plan-agent", "planningAgents": ["plan"]}], "@dietrichgebert/ponytail@latest"]
     (plannotator runs on the plan agent; ponytail injects the minimal-change
     rules every turn and ships the ponytail skills and /ponytail-* commands.
     The key is the singular `plugin`, even on 2.5. OpenCode 2.0 handles multi-agent,
     worktrees, and context compaction natively; no external OMO, worktree,
     or dcp plugins are required)
   - instructions: remove the remote opencode-shell-strategy URL that earlier
     versions of this prompt added. Its rules now live in the global AGENTS.md;
     never load instructions from an unpinned remote URL.
   - mcp (minimal footprint; rely on native file/git/search/web tools):
     - context7-remote: remote https://mcp.context7.com/mcp (live SDK & library docs, zero local CPU/RAM overhead)
     (Avoid redundant local MCPs like filesystem, git-mcp, memory, fetch, or sequential-thinking - OpenCode 2.0 native tools and model thinking are strictly superior and consume fewer tokens)
   - permission (destructive commands stay denied even under `--auto`):
     {"bash": {
       "git push *--force*": "deny",
       "git push -f*": "deny",
       "git push * -f*": "deny",
       "git push * +*": "deny",
       "git -C * push *--force*": "deny",
       "git -C * push -f*": "deny",
       "git -C * push * -f*": "deny",
       "git -C * push * +*": "deny",
       "git reset *--hard*": "deny",
       "git -C * reset *--hard*": "deny",
       "git clean*": "deny",
       "git -C * clean -*": "deny",
       "gh repo delete*": "deny",
       "rtk *git push *--force*": "deny",
       "rtk *git push -f*": "deny",
       "rtk *git push * -f*": "deny",
       "rtk *git push * +*": "deny",
       "rtk *git -C * push *--force*": "deny",
       "rtk *git -C * push -f*": "deny",
       "rtk *git -C * push * -f*": "deny",
       "rtk *git -C * push * +*": "deny",
       "rtk *git reset *--hard*": "deny",
       "rtk *git -C * reset *--hard*": "deny",
       "rtk *git clean*": "deny",
       "rtk *git -C * clean -*": "deny",
       "rtk *gh repo delete*": "deny"
     }}
     (TRAP: the rtk plugin rewrites the command before the permission check,
     so every rule needs its `rtk *` twin, which also covers `rtk proxy`;
     without it a force-push went through, verified 2026-12-16 on OpenCode 2.5. Merge with existing
     permission rules; the last match wins)
   - NEVER hardcode API keys: use {env:VAR} or auth.json only
4. Assign models by role (pick from the live list; names in brackets are
    current-model references only). PRICING POLICY: prefer cheap opencode-go
    models with long context/output limits (deepseek flash 1M/384K, deepseek
    pro 1M/384K, qwen3.7-plus 1M). AVOID pricey tiers for
    routine work (kimi, full-size glm at ~$1+/$4+, and similar - they
    only earn their cost at specialized niches); cheap flash variants
    with long limits (e.g. glm-5.3-flash) are fair game. <worker>
    MUST be a live free model (e.g. opencode/deepseek-v4.1-flash-free) so one
    configured model keeps working on zero balance. Pick it from the live
    `*-free` lines and confirm it answers (step 12); free IDs rotate often.
    The fallbacks in the table are choices for this step only: write one model
    per role into the config.
    | Role | Selection criteria (priority order) | 2026 reference |
    |---|---|---|
    | Main coding (complex logic, architecture, heavy generation) | Cheapest fast reasoning on Go with long limits (prioritize deepseek-v4.1-flash for lowest cost & latency; fallback: deepseek-v4-pro, qwen3.8-max) | deepseek-v4.1-flash (fallback: deepseek-v4-pro, qwen3.8-max) |
    | Worker (small_model: autocomplete, boilerplate, light tasks) | Cheapest live free model with long limits. Any live `*-free` model that answers a one-line run; free models may be blocked by the workspace privacy setting | opencode/deepseek-v4.1-flash-free (fallback: opencode-go/muse-ember-1.1-free) |
    | Planner/Reviewer (deep reading, planning, code review) | Cheap code-capable on Go, long context (1M), vision is a plus | qwen3.7-plus (fallback: qwen3.8-max, deepseek-v4.1-flash, deepseek-v4-pro) |
   For EACH role: run `opencode models` and confirm the provider/model line
   exists; if missing, pick the closest per criteria and log the substitution.
5. Multi-Agent & Skill Specialization:
   - Primary coding agent uses <main> (cheapest fast reasoning on Go).
   - Background worker & title generator use <worker> (a live free model).
   - Plan agent uses <planner> (code-capable Qwen on Go).
   - Persona roles (bug hunting, frontend design, quickshell, test writing,
     refactoring) come from omochi's 8 skills under ~/.agents/skills/;
     review, audit, and shortcut-debt come from the ponytail plugin.
 6. Free-tier fallback: since OpenCode 2.4 `opencode auth login` has one
    "OpenCode" option that covers the Go and the free models. Free models may
    require enabling "Allow free endpoints that train on request data" in the
    workspace privacy settings; when blocked, try the Go provider's `*-free`
    models from `opencode models`.
 7. Specialized skills: setup.sh installed the repository's skill set into
    ~/.agents/skills/<name>/SKILL.md. Verify; never re-author skill content.
    - Source of truth: ~/omochi/.agents/skills/ (8 skills, listed in
      docs/SKILLS.md). `ls ~/.agents/skills` must show the same names, and each
      directory needs a SKILL.md with name + description front matter.
    - The setup script never prunes: move any ponytail*, code-review,
      docs-reader, typesafe-ai, api-designer, database-architect,
      docker-expert, git-workflow, security-audit, linux-sysadmin, python-ai,
      or bash-scripting directory out of
      ~/.agents/skills and ~/.claude/skills into the sibling
      `skills.bak-<date>` directory, and list what moved. Never delete them:
      one may be the user's own skill. A stale ponytail copy shadows the
      plugin's newer skills (OpenCode keeps the first skill per name, and
      ~/.agents/skills wins).
    - Stop OpenCode loading Claude Code's skills (~/.claude/skills, including
      Claude.ai cloud-synced ones that do nothing here):
      `opencode service set env OPENCODE_DISABLE_CLAUDE_CODE_SKILLS 1` then
      `opencode service restart`. Verify with `opencode api skill.list` (no
      path under ~/.claude) and `opencode api command.list` (ponytail-*).
    - If a skill is missing or stale, run exactly one deterministic command:
      `cp -r ~/omochi/.agents/skills/. ~/.agents/skills/` (Windows: the copy
      equivalent in "Platform notes").
 8. Project & Global Templates: the setup script already installed
    ~/.config/opencode/templates/project-docs/{AGENTS,SPEC,ROADMAP,TASKS}.md and
    ~/.config/opencode/AGENTS.md from ~/omochi/templates/. Verify with
    `diff -r` against the repo (Windows: re-run setup.ps1, which compares
    content hashes); re-run the setup script instead of writing them by
    hand. It keeps a `.bak-<timestamp>` beside a locally edited file or
    tree before replacing it.
9. Optional env var: OPENCODE_API_KEY. Skip it when `opencode auth login`
    already stored the opencode-go credentials (`opencode auth list` shows the
    stored key) - the setup runs without it. Set it only when the key must come
    from the environment: set -gx OPENCODE_API_KEY "sk-..."
    then set -Ux OPENCODE_API_KEY "sk-..." (persistent; never store keys in
    config files). Windows: `setx OPENCODE_API_KEY "sk-..."` then open a
    new terminal.
10. rtk (token saver): single Rust binary that compresses bash/shell tool
    output before the agent reads it.
    - Binary: installed by the setup script - Linux: ~/.local/bin/rtk (NO
      pacman package; official installer: curl -fsSL
      https://raw.githubusercontent.com/rtk-ai/rtk/refs/heads/master/install.sh | sh);
      Windows: winget install rtk-ai.rtk
    - Plugin: the setup script installs it from ~/omochi/plugins/rtk.ts to
      ~/.config/opencode/plugins/rtk.ts - do not write the code from this
      prompt. OpenCode 2.0 API: `ctx.tool.hook("execute.before", ...)`; only
      bash/shell commands are rewritten, so native Read/Grep/Glob/LSP bypass
      it. The file carries the exit-code and argv-array reasoning inline; see
      Known traps 3.
    - Config: write ~/.config/rtk/config.toml (Windows:
      %APPDATA%\rtk\config.toml - confirm the path with `rtk config`):
        [hooks]
        exclude_commands = ["opencode", "code", "cursor", "zed", "nvim", "vim", "nano", "git-credential", "pinentry"]
      (TRAP: never let rtk compress `opencode models` - model discovery
      needs raw output; excluded commands make `rtk rewrite` return "", and
      the plugin treats empty output as pass-through)
    - Other agents (skip each one that is not installed):
      Claude Code (`~/.claude` exists): `rtk init -g --hook-only --auto-patch`
      patches ~/.claude/settings.json; `rtk init -g --show` then reports the
      hook. Also merge the step 3 `permission` patterns into
      `permissions.deny` there as `Bash(<pattern>)`, `rtk *` twins included
      (Claude Code checks the rewritten command too; verified 2026-12-16).
      If `claude plugin list` shows no ponytail, install it, because the global
      rules rely on it: `claude plugin marketplace add DietrichGebert/ponytail`
      then `claude plugin install ponytail@ponytail`.
      omp (`~/.omp/agent` exists): `PI_CODING_AGENT_DIR=~/.omp/agent
      rtk init -g --agent pi` writes ~/.omp/agent/extensions/rtk.ts (omp
      cannot use the opencode plugin; it logs "does not export a valid
      factory function" for it, which is harmless).
    - Degrades safely: plugin disables itself if rtk is missing from PATH;
      rewrite errors pass the command through unchanged. On command failure
      rtk saves the full output under ~/.local/share/rtk/tee/ and prints a
      `[full output: <path>]` hint; `rtk proxy <cmd>` runs a command
      unfiltered.
    - Uninstall: delete ~/.config/opencode/plugins/rtk.ts and the rtk binary
      (Linux: rm -f ~/.local/bin/rtk; Windows: winget uninstall rtk-ai.rtk)
11. Review the diff of EVERY changed file against its backup, highlighting
    the model configuration section.
12. Smoke tests:
    - opencode --version (expected: 2.0+)
    - `opencode mcp list` shows context7-remote as connected, and
      `opencode plugin list` shows plannotator, ponytail, and rtk
    - ! grep -q 'opencode-shell-strategy' ~/.config/opencode/opencode.jsonc
      (the old remote instructions URL is gone)
    - opencode run -m <worker> "Reply with exactly: OK"
      (verifies free fallback works end-to-end)
    - opencode run "List the files in this repo and read one file"
      (verifies repo reading)
    - `opencode api skill.list`: omochi skills from ~/.agents/skills, ponytail
      skills from the plugin cache, nothing under ~/.claude
    - rtk --version && rtk rewrite "git status" (expect: "rtk git status")
    - test -f ~/.config/opencode/plugins/rtk.ts && grep -q
      'exclude_commands' ~/.config/rtk/config.toml
    - Plugin actually rewrites:
      `OMOCHI_SMOKE_MODEL=<worker> bash ~/omochi/scripts/smoke.sh` (it runs one
      shell command through opencode in a temporary directory and fails unless
      `rtk gain -p` counts it there; OpenCode 2.3+ no longer logs `spawning process`)
    - Windows: run the same checks with the "Platform notes" equivalents
      (Select-String instead of grep, Test-Path instead of test -f,
      `powershell -ExecutionPolicy Bypass -File $HOME\omochi\scripts\smoke.ps1`
      instead of smoke.sh, after `$env:OMOCHI_SMOKE_MODEL = "<worker>"`, and %APPDATA%\rtk\config.toml for the rtk config)

## Required Output
1. The actual JSONC written (highlight the model section).
2. The env-var commands used, when OPENCODE_API_KEY was set (Fish on Linux,
   setx on Windows).
3. List of changed files + diffs (highlight model config).
4. Smoke test results + MODEL SUBSTITUTION TABLE if any ID changed.

## Maintenance (re-run this prompt anytime you want an "auto update")
- Models change / new models appear: re-run this prompt as-is - step 0
  refreshes, step 4 re-discovers, and the diff review
  surfaces exactly what changed.
- Do not touch plugin entries; @latest updates itself. If a plugin breaks
  after an update: `opencode plugin remove <plugin>` and then
  `opencode plugin add <plugin>` (installed files live under
  `~/.cache/opencode/packages/<plugin>@<version>/node_modules/`).
- If opencode-go reports "Insufficient balance", top up at the workspace
  billing page; free fallbacks (the live free <worker>) keep working meanwhile.
- If any model errors with "This API key has expired", create a new key in
  the OpenCode console (signing in again does not renew it) and store it
  with `opencode auth login`.
```

### Known traps (from a real setup, 2026-08-01; updated 2026-10-21)

1. **opencode-go account state** - deepseek-v4.1-flash may require a manual
   opt-in (China-hosted), and prepaid balance is separate from subscriptions.
   Check the workspace page if a model errors out.
2. **rtk is pre-1.0 and rewrites every bash/shell command** - covers only
   the bash/shell tool (Read/Grep/Glob/LSP bypass it), so opencode savings <
   Claude Code. Always exclude `opencode` in the rtk config (Linux:
   ~/.config/rtk/config.toml; Windows: %APPDATA%\rtk\config.toml) so model
   discovery keeps raw output. When a rewritten command fails, rtk prints a
   `[full output: <path>]` hint (files under ~/.local/share/rtk/tee/) - read
   it instead of re-running (rtk 0.45 has no `recall` command). Check
   `rtk gain` after a week; if savings are negligible: rtk init -g --uninstall.
3. **`rtk rewrite` exits non-zero on success (verified 2026-09-28)** - it exits
   3 with the rewritten command on stdout, and 1 with empty stdout when no
   filter matches. A plugin that treats a thrown `execSync` as failure drops
   every rewrite: commands run unrewritten while `rtk rewrite` itself looks
   correct in a smoke test. Gate on stdout, not the exit status, and pass the
   command as an argv array (interpolating it into a shell string re-expands
   `$()` inside the agent's own command). Proof: run one shell command through
   opencode in a fresh directory, then check that `rtk gain -p -f json` shows a
   non-zero `total_commands` there (OpenCode 2.3+ no longer logs `spawning process`).
4. **opencode 2.0 is not on winget (verified 2026-10-14)** - the winget
   package (SST.opencode) stops at 1.18.x, so OpenCode 2.0+ on Windows comes
   from `npm install -g @opencode/cli` or the standalone
   opencode-windows-x64.zip. When an older winget copy stays on PATH, remove
   it (`winget uninstall SST.opencode`) so the 2.0 binary resolves.
5. **rtk on Windows: winget id and config path (verified 2026-10-14)** -
   `winget install rtk-ai.rtk` installs rtk.exe onto PATH; the config lives
   at `%APPDATA%\rtk\config.toml`, not `~/.config/rtk/` (`rtk config` prints
   the effective path).
6. **The plugin probes rtk with `rtk --version`, not `which` (verified
   2026-10-14)** - on Windows execSync runs through cmd.exe, which has no
   `which`, so the old probe disabled the plugin silently. Keep the
   spawnSync-based probe so the plugin works on both platforms.
7. **`rtk init --opencode` overwrites the omochi plugin (verified 2026-12-15,
   rtk 0.45)** - it writes rtk's own V1-API plugin (`tool.execute.before`) to
   the same `~/.config/opencode/plugins/rtk.ts`. Never pass `--opencode`; if it
   ran, re-run the setup script to restore the V2 plugin. `rtk init -g --show`
   reporting "OpenCode: plugin installed" only means the file exists.
