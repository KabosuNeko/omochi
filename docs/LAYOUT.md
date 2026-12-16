# omochi layout and discovery

## What opencode loads automatically

| Purpose | Global scope | Project scope |
| --- | --- | --- |
| Instructions | `~/.config/opencode/AGENTS.md` | `AGENTS.md` from the repository root to the working directory |
| Configuration | `~/.config/opencode/opencode.json(c)` | `opencode.json(c)` at or above the working directory |
| Skills | `~/.agents/skills/`, `~/.config/opencode/skills/` | `.agents/skills/`, `.claude/skills/`, `.opencode/skills/` |
| Plugins | `~/.config/opencode/plugins/` | `.opencode/plugins/` |
| Templates | `~/.config/opencode/templates/` | `.opencode/templates/` |

A loaded `AGENTS.md`, a selected skill, or the setup prompt must point opencode
to any documents it needs. Files under `docs/` are references, not automatic
instructions.

## Other agents

| Agent | Skills | Global rules | rtk rewrite |
| --- | --- | --- | --- |
| Claude Code | `~/.claude/skills/` (copied by the setup scripts when `~/.claude` exists) | `~/.claude/CLAUDE.md` (copy of `templates/global-AGENTS.md`) | hook in `~/.claude/settings.json` (`rtk init -g --hook-only --auto-patch`) |
| omp | reads `~/.agents/skills/` directly | only its own `~/.omp/agent/AGENTS.md`; omochi's rules are not installed there | `~/.omp/agent/extensions/rtk.ts` (`PI_CODING_AGENT_DIR=~/.omp/agent rtk init -g --agent pi`) |

omp also scans `~/.config/opencode/plugins/` and rejects `rtk.ts` there (wrong
plugin API); that error is harmless. omp model roles live in
`~/.omp/agent/config.yml` and are not managed by this repo.

## Why this repository is not a home-directory mirror

The active `~/.config/opencode` and `~/.agents` directories mix portable
configuration with private and ephemeral runtime state:

- `auth.json`
- session transcripts and history
- `opencode.db` and its snapshots
- opencode/themes under `~/.local/share/opencode/`
- `~/.cache/opencode/node_modules/` (npm plugin cache)
- the rtk config (`~/.config/rtk/config.toml`; Windows: `%APPDATA%\rtk\config.toml`; machine-specific exclusions)

Tracking or replacing those files would expose credentials and make the setup
less portable. This repository manages only:

- the setup workflow (`opencode-setup-prompt.md`, `setup.sh`, `plugins/`)
- reusable skills (`.agents/skills/`)
- portable templates (`templates/`)
- reference docs (`docs/`)
- an opt-in plugin manifest (`opencode-plugins.txt`)

The setup prompt writes live config (model IDs, plugin array, routing) so
what is committed stays role-based and machine-neutral.

## Setup flow

1. `setup.sh` (Linux) / `setup.ps1` (Windows) bootstraps: installs opencode,
   bun, and rtk; clones this repo into `~/omochi`; installs `.agents/skills/`,
   `templates/`, and `plugins/rtk.ts` into their opencode paths
   (`~/.agents/skills/`, `~/.config/opencode/templates/`,
   `~/.config/opencode/AGENTS.md`, `~/.config/opencode/plugins/`). Use
   `--dry-run`/`-DryRun` to preview, `--repo`/`-Repo <url>` to override the
   source. Existing `~/omochi` dirs and replaced config files are backed up
   (`~/omochi.bak-*`, `<file>.bak-*`).
2. Manual, cannot be automated: `opencode auth login` (and, optionally, the
   `OPENCODE_API_KEY` env var).
3. `opencode run "$(cat ~/omochi/opencode-setup-prompt.md)"` (Windows:
   `opencode run "$(Get-Content $HOME\omochi\opencode-setup-prompt.md -Raw)"`)
   discovers live models, writes configs, configures rtk, verifies the
   installed files, and runs smoke tests. Re-running this prompt is the
   auto-update path.

## Plugins and MCP servers

opencode loads plugins from the `plugin` array in `opencode.json` (npm
packages, installed by Bun on startup) and from local plugin directories.
`opencode-plugins.txt` lists the maintained npm selection; validate it with
`./scripts/validate.sh`.

The setup prompt configures one MCP server, context7-remote, for live library
docs. Web retrieval uses OpenCode's native webfetch/websearch tools. Heavy or
redundant local MCPs (filesystem, git-mcp, memory, fetch, sequential-thinking)
are avoided in favor of native file, git, search, and web tools.

## Skills

Skills live under `.agents/skills/`, the source of truth. `setup.sh`
installs them into `~/.agents/skills/`. See `docs/SKILLS.md`.

## Direct config use

Do not point `XDG_CONFIG_HOME` or plugin directories at this repository. Use
the setup scripts for bootstrap and the setup prompt for live configuration;
this repository intentionally separates managed files from runtime data.

## Verification

After a setup, restart opencode and ask:

```text
List the instruction sources and relevant skills active for this repository.
```

The expected instruction order is:

1. `~/.config/opencode/AGENTS.md`
2. the repository root `AGENTS.md`
3. any closer nested `AGENTS.md`

Repository hygiene is checked by `./scripts/validate.sh`; installer behavior by
`./scripts/test-install.sh` (Windows: `./scripts/test-install.ps1`); both run in
CI.