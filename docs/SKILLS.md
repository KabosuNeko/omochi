# Skills for opencode

## Purpose

A skill is a reusable workflow loaded on demand through opencode's native
`skill` tool. Skills are chosen by matching their `description`, so triggers and
boundaries belong there.

Use a skill for knowledge that is:

- reused across repositories
- independent of one project's requirements
- specific enough to have a reliable trigger
- too detailed for global or repository instructions

## Required layout

Only `SKILL.md` is required. The opencode skill format does not use
`agents/openai.yaml` (that is the Codex layout). Optional `references/` and
`scripts/` subdirectories are supported.

```text
.agents/skills/skill-name/
├── SKILL.md
├── references/   # optional, loaded only when the task needs them
└── scripts/      # optional deterministic automation
```

`SKILL.md` must start with YAML front matter. Only these fields are recognized:

- `name` (required): 1-64 chars, `^[a-z0-9]+(-[a-z0-9]+)*$`, must match the
  directory name
- `description` (required): 1-1024 chars, specific enough to trigger reliably
- `license`, `compatibility`, `metadata`: optional; unknown fields are ignored

## Discovery locations

```text
repo/.agents/skills/<name>/SKILL.md      project agent-compatible
repo/.claude/skills/<name>/SKILL.md      project Claude-compatible
repo/.opencode/skills/<name>/SKILL.md    project config
~/.agents/skills/<name>/SKILL.md         global agent-compatible
~/.config/opencode/skills/<name>/SKILL.md
```

opencode walks from the working directory up to the git worktree root and also
loads global locations. The setup scripts install this repository's skills into
`~/.agents/skills/`; re-run one after `git -C ~/omochi pull` to refresh them.

## Authoring rules

- Keep each skill focused on one workflow.
- Put trigger terms and boundaries in the description.
- Write imperative steps with explicit inputs, outputs, and validation.
- Load references only when the task needs them.
- Keep project requirements in project documentation, not reusable skills.
- Provide, review, test, and debug workflows, not vague checklists.
- Do not hardcode model IDs in skills; delegation targets are agent roles.

## Repository skills

- `api-designer`
- `aspnet-mvc-framework`
- `bash-scripting`
- `bug-hunt`
- `database-architect`
- `docker-expert`
- `frontend-design`
- `git-workflow`
- `grill-me`
- `i-have-adhd`
- `linux-sysadmin`
- `python-ai`
- `quickshell`
- `refactor-human-code`
- `security-audit`
- `test-writer`

Run `./scripts/validate.sh` after adding or changing a skill. Validation fails
when this list and the skill directories drift apart, when front matter is
malformed, or when a skill hardcodes a model ID.

## External skill sources

Not vendored here: install one individually when a task needs it.
`i-have-adhd` is the vendored exception. Checked 2026-12-15.

- addyosmani/agent-skills (MIT) - production-grade skills whose coverage omochi
  lacks: observability, performance, CI/CD, deprecation and migration, context
  engineering, architecture decision records.
- DietrichGebert/ponytail (MIT) - installed as the OpenCode plugin
  `@dietrichgebert/ponytail@latest` (not vendored since 2026-12-15): it
  injects the ruleset every turn and ships the `ponytail`, `ponytail-review`,
  `ponytail-audit`, `ponytail-debt`, `ponytail-gain`, `ponytail-help`, and
  `ponytail-task-to-pr` skills plus matching `/ponytail-*` commands. A
  same-named copy in `~/.agents/skills` shadows the plugin's version.
- TypeSafe `typesafe-ai` skill (MIT) - Jev System One decision models;
  removed from omochi 2026-12-15 as niche, reinstall from docs.typesafe.ai
  when a project uses TypeSafe.
- obra/superpowers (MIT) - methodology skills: brainstorming, systematic
  debugging, TDD, subagent-driven development, worktrees.
- Graphify-Labs/graphify (Apache-2.0) - builds a local knowledge graph from a
  codebase; ships OpenCode and Windows skill variants; needs Python.
- tt-a1i/archify (MIT) - interactive diagrams from an idea, plan, or codebase;
  its skills live under `.agents/skills/`.
- Egonex-AI/Understand-Anything (MIT) - interactive knowledge graphs; npm app,
  no OpenCode-specific install path yet.
- pbakaus/impeccable (Apache-2.0), nextlevelbuilder/ui-ux-pro-max-skill (MIT) -
  design languages and UI/UX references.
- JuliusBrussee/caveman (Apache-2.0) - compresses prose and context; an
  alternative to rtk on the wording layer rather than the command-output layer.
- ComposioHQ/awesome-claude-skills - index for browsing further; it has no
  license, so do not copy its contents into this repository.

Evaluated 2026-10-21, not vendored:

- zhaoxuya520/reverse-skill (MIT) - reverse-engineering/pentest skill router;
  large and niche, install only for security work.
- cloudflare/security-audit-skill (MIT) - deep multi-phase security audit;
  overlaps the lighter `security-audit` skill, use for serious audits.
- alibaba/open-code-review (Apache-2.0) - `ocr` CLI-backed review skills;
  optional, needs the `ocr` binary and an LLM endpoint or delegate mode.
- affaan-m/ECC (MIT) - full agent harness with 100+ skills; too large to
  vendor, cherry-pick single skills only.
- morluto/rea (MIT) - reverse-engineering platform/MCP; its skills depend on
  REA tooling, so install REA separately instead of copying them here.
- linshenkx/prompt-optimizer - web app, not an OpenCode skill.
