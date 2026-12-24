# Maintaining omochi

omochi installs one OpenCode and Claude Code setup on a CachyOS machine (fish)
and a Windows 11 machine (PowerShell). `README.md` says what it installs and how.

## Boundaries

- The setup scripts do everything deterministic: install tools, copy files, keep
  backups. `opencode-setup-prompt.md` holds only what needs judgment: choosing
  models and merging into a config the user also edits. Do not repeat one in the
  other.
- `setup.sh` and `setup.ps1` behave the same. Change both, and both tests.
- Only OpenCode and Claude Code are supported.
- This repo is not a mirror of `~/.config/opencode` or `~/.agents`: those also
  hold credentials, sessions, and caches. Do not point `XDG_CONFIG_HOME` here.
- No package, marketplace entry, agent framework, or speculative option.

## Rules

- State the plan and the check before editing. Read a file and its consumers
  before changing it.
- Touch only what the task needs, and clean up what your change orphans.
- Never fabricate paths, model IDs, output, or test results. Run it or say what
  is unknown.
- ASCII punctuation, unless a file format requires otherwise.
- When the user corrects an approach, tighten the rule here instead of adding a
  vague warning.

## Security

- Never commit credentials, tokens, API keys, `auth.json`, `fish_variables`, or
  `.env` files. Configs use `{env:VAR}`; logins stay in `auth.json`.
- Never load instructions from a remote URL.
- The deny rules live only in `templates/opencode.jsonc`. Both agents get them.

## Skills

- One directory per skill in `.agents/skills/`, with a `SKILL.md` whose front matter
  has `name` (equal to the directory) and `description` (at most 1024 characters).
  `references/` and `scripts/` are optional. List the skill in `README.md`.
- A skill is a workflow reused across repositories, with triggers and boundaries in
  its description. Do not add one for what the model already knows.
- No model IDs, and no requirements of a single project.
- Keep the `LICENSE` beside skills taken from others (`i-have-adhd`,
  `quickshell`) and their source in `README.md`.

## Decisions that look odd

- **No model IDs in configs.** They disappear within weeks. Templates use `<main>`,
  `<worker>` and `<planner>`; IDs in the prompt are examples only.
- **ponytail is pinned for OpenCode**, only in `templates/opencode.jsonc`, so a bad
  release cannot break every session. Claude Code follows the marketplace. It is a plugin, not a copied skill: a copy in
  `~/.agents/skills` would shadow the newer one.
- **Deny patterns start with `*`.** Neither agent looks inside `bash -lc '...'`,
  `env ...` or `VAR=x ...`, so without it those pass.
- **The template uses the older config keys** (`agent`, `plugin`, `permission`).
  OpenCode 2 supports them, and existing configs already use them.
- **`i-have-adhd` stays visible to the model.** OpenCode has no slash entry for
  skills, so `disable-model-invocation` would break `/i-have-adhd` there.
- **Claude Code gets copies.** It reads neither `~/.agents/skills` nor OpenCode's
  `AGENTS.md`. OpenCode in turn is told to ignore `~/.claude/skills`.
- **The scripts never delete skills.** One with a retired name may be the user's own,
  so the prompt moves it aside and says so.
- **Windows installs OpenCode through npm or the zip.** OpenCode does not support
  Windows package managers.
- **Only context7 is configured as an MCP server.** OpenCode has its own file, git,
  search, and web tools.
- **The prompt never changes the OpenCode service.** `opencode service set` stops the
  server at once, and the setup session dies with it.
- **`.gitattributes` forces LF**, because Git Bash cannot run CRLF scripts.

## Checks

```bash
./scripts/validate.sh       # template, deny rules, skills, scripts, secrets
./scripts/test-install.sh   # setup.sh in a throwaway HOME
./scripts/test-install.ps1  # setup.ps1, on Windows
```

Run the first two before reporting done. CI runs all three on Linux and Windows.
Fix the cause of a failure; never weaken a check.

After changing the prompt or the template, also run the prompt once in a
throwaway HOME with its own port (`opencode service set port <port>`).
