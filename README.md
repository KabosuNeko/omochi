# omochi

One setup for OpenCode 2.x and Claude Code on Linux and Windows: the same skills,
the same global rules, and the same rules that block destructive git commands.

A script installs the files. A prompt then lets OpenCode choose the models that
are live today and merge the config, because model IDs change too often to commit.

## Install

Linux:

```bash
curl -fsSL https://raw.githubusercontent.com/KabosuNeko/omochi/main/setup.sh | bash
opencode auth login    # pick "OpenCode": covers Go and the free models
cd ~ && opencode run "Read ~/omochi/opencode-setup-prompt.md and follow it."
```

Windows (PowerShell 5.1 or newer):

```powershell
powershell -ExecutionPolicy Bypass -c "irm https://raw.githubusercontent.com/KabosuNeko/omochi/main/setup.ps1 | iex"
opencode auth login    # pick "OpenCode": covers Go and the free models
cd $HOME; opencode run "Read ~/omochi/opencode-setup-prompt.md and follow it."
```

If `opencode` is not found after the first line, open a new terminal.

The script installs OpenCode and bun if they are missing and clones this repo into
`~/omochi`. To preview it, clone the repo yourself and run `bash setup.sh --dry-run`
or `powershell -ExecutionPolicy Bypass -File setup.ps1 -DryRun`. Another repo URL goes in `--repo <url>` or `-Repo <url>`.

To take the key from the environment instead of the login, set
`OPENCODE_API_KEY` (fish: `set -Ux`, Windows: `setx`, then a new terminal). Never put a key in a config.

## Update

1. Upgrade OpenCode the way it was installed: `sudo pacman -Syu`, `opencode upgrade`,
   or `npm install -g @opencode/cli@latest` if npm installed it (the default on
   Windows).
2. Run the last install command again. The prompt pulls omochi, re-runs the script,
   replaces models that are gone, and shows what changed.

A file that differs is first kept as `<file>.bak-<timestamp>`, and a skill as
`skills.bak-<timestamp>/`. To undo a change, copy it back.

## Remove

1. Delete the omochi skills listed below from `~/.agents/skills` and
   `~/.claude/skills`.
2. Delete `~/.config/opencode/AGENTS.md`, `~/.config/opencode/templates/project-docs`
   and `~/.claude/CLAUDE.md`, or restore their `.bak-*` copies.
3. From `~/.config/opencode/opencode.jsonc`, remove the settings that are also in
   `templates/opencode.jsonc`. From `~/.claude/settings.json`, remove the same deny
   patterns.
4. Run `claude plugin uninstall ponytail@ponytail`,
   `claude plugin marketplace remove ponytail` and
   `opencode service unset env OPENCODE_DISABLE_CLAUDE_CODE_SKILLS`.
5. Delete `~/omochi`. OpenCode and bun stay. On Linux the script may also have
   linked `bun`, `bunx`, `node` and `npx` in `~/.local/bin`.

## What is inside

| Path | Installed as |
| --- | --- |
| `.agents/skills/` | `~/.agents/skills/`, and `~/.claude/skills/` if `~/.claude` exists |
| `templates/global-AGENTS.md` | `~/.config/opencode/AGENTS.md`, and `~/.claude/CLAUDE.md` if `~/.claude` exists |
| `templates/project-docs/` | `~/.config/opencode/templates/project-docs/`: blank AGENTS, SPEC, ROADMAP and TASKS files for a new project |
| `templates/opencode.jsonc` | merged into `~/.config/opencode/opencode.jsonc` by the prompt: models, git deny rules, the [ponytail](https://github.com/DietrichGebert/ponytail) plugin, the context7 docs server. The deny rules also go into `~/.claude/settings.json` if `~/.claude` exists |

### Skills

- `aspnet-mvc-framework`: ASP.NET MVC 5 on .NET Framework 4.x
- `blog-post`: personal blog posts in a playful first-person voice, in English or
  Vietnamese, without invented stories or numbers
- `frontend-design`: design direction before UI code, with a quiet, text-first
  default style
- `i-have-adhd`: replies shaped for a reader with ADHD; call it with
  `/i-have-adhd`. Shortened from
  [ayghri/i-have-adhd](https://github.com/ayghri/i-have-adhd) (MIT)
- `opencode-audit`: audit a whole repo with two OpenCode models, then fix what
  can be reproduced
- `quickshell`: Quickshell QML configs, also on dux-qt-runtime. Adapted from
  [ChrisTitusTech/titstack](https://github.com/ChrisTitusTech/titstack) (MIT)

Maintainer notes are in [AGENTS.md](AGENTS.md).
