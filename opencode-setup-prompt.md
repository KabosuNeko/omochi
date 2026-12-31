# omochi setup prompt

Set up or update OpenCode 2.x on this machine from `~/omochi`. Commands are in Unix form; see
"Windows" for the differences. Every step is safe to repeat.

- Do not ask questions or search the web midway: `opencode run` cannot answer a request for input
  and ends. Put open questions in the report.
- Take model IDs only from `opencode models`. The IDs below are examples.
- Never read, print, or copy `auth.json` or a key. Configs refer to keys only as `{env:VAR}`.
- Change only the settings named here and keep everything else the user has. Before the first edit
  of a file, copy it to `<file>.bak-<timestamp>`. If it already matches, neither edit it nor back it
  up.

## 1. Update

Run `git -C ~/omochi pull --ff-only`, then `bash ~/omochi/setup.sh`. If either fails, report it and
stop; never reset or discard local changes. If the pull changed this file, read it again and follow
the new version.

## 2. Choose the models

| Role | Criteria, in order | Examples |
| --- | --- | --- |
| `<main>`: coding | Cheapest fast reasoning model on Go with long limits | deepseek-v4.1-flash, deepseek-v4-pro, qwen3.8-max |
| `<worker>`: titles, light tasks | Free, long limits | opencode/deepseek-v4.1-flash-free, any other `*-free` |
| `<planner>`: planning, review | Cheap on Go, good at code, 1M context; vision is a plus | qwen3.7-plus, qwen3.8-max, deepseek-v4-pro |

- Keep a role's current model while it is live and still fits.
- Prices, limits, and image input are in `opencode api model.list`; judge by those, not by the name.
- Avoid tiers around $1 in / $4 out per million tokens and above.
- `<worker>` must be free, so one model keeps working at zero balance. If no Go model is listed, use
  free models for all roles and tell the user.
- Test each choice: `opencode run -m <model> "Reply with exactly: OK"`.

## 3. Merge the config

Merge `~/omochi/templates/opencode.jsonc` into `~/.config/opencode/opencode.jsonc` (or the
`opencode.json` already there), with the chosen models.

- Put the deny rules after the user's own `bash` rules: the last match wins.
- Replace any other ponytail entry with the template's pinned one.
- If the file uses the native keys (`agents`, `plugins`, `permissions`), write the same settings in
  that form instead of adding the old keys beside them.

If `~/.claude` exists, add the same deny patterns to `permissions.deny` in `~/.claude/settings.json`
as `Bash(<pattern>)`. If `claude plugin list` shows no ponytail, run `claude plugin marketplace add
DietrichGebert/ponytail` and `claude plugin install ponytail@ponytail`.

## 4. Remove what older omochi versions left

- In the configs: deny patterns that start with `git`, `gh`, or `rtk`, the `@plannotator/opencode`
  plugin, the `opencode-shell-strategy` URL in `instructions`, and the `rtk hook claude` hook in
  `~/.claude/settings.json`.
- `~/.config/opencode/plugins/rtk.ts`: move it to `~/.config/opencode/rtk.ts.bak-<timestamp>`. Leave
  the rtk binary.
- Retired skills in `~/.agents/skills` and `~/.claude/skills`: move them to a sibling
  `skills.bak-<timestamp>` and list them, because one may be the user's own. They are `ponytail*`,
  api-designer, aspnet-mvc-framework, bash-scripting, bug-hunt, code-review, database-architect,
  docker-expert, docs-reader, git-workflow, grill-me, linux-sysadmin, python-ai,
  refactor-human-code, security-audit, test-writer, typesafe-ai.

## 5. Check and report

Show the real output. A new plugin or MCP server can take a minute to appear, so repeat a check
before calling it a failure.

- `opencode api plugin.list`: ponytail is `active` at the pinned version, and plannotator is gone.
- `opencode api mcp.list`: context7-remote is `connected`.
- `opencode api skill.list`: every skill in `~/omochi/.agents/skills` is there.
- `opencode run --agent plan "Reply with exactly: OK"` answers with `<planner>`.

Report the diff of each changed file against its backup, the model of each role and why any changed,
the skills moved, and every check that failed.

If `opencode service get env` lacks `OPENCODE_DISABLE_CLAUDE_CODE_SKILLS`, end by asking the user to
run `opencode service set env OPENCODE_DISABLE_CLAUDE_CODE_SKILLS 1`, so skills load once. Never run
`opencode service set`, `restart`, or `opencode upgrade` yourself: they can stop the server and this
session with it.

## Windows

Use `$HOME`, not `~`, in native commands: PowerShell 5.1 does not expand `~`. Run `powershell
-ExecutionPolicy Bypass -File $HOME\omochi\setup.ps1` instead of setup.sh.

## Known traps

- A listed Go model that fails may be blocked by the workspace: DeepSeek V4.1 Flash needs an owner
  to select Global under Settings > Privacy > Regions.
- A free model that fails may need "Allow free endpoints that train on request data" in the same
  Privacy settings; otherwise try the Go provider's `*-free` models.
- "Insufficient balance" affects only paid models. "This API key has expired" needs a new key from
  the console, stored with `opencode auth login`; signing in again does not renew it.
