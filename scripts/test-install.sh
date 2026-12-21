#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
task_test_root="$(mktemp -d "${TMPDIR:-/tmp}/omochi-install-test.XXXXXX")"
fake_bin="$task_test_root/fake bin"
calls_log="$task_test_root/calls.log"

cleanup() {
  if [[ -d "$task_test_root" && "$(basename "$task_test_root")" == omochi-install-test.* ]]; then
    rm -rf -- "$task_test_root"
  fi
}
trap cleanup EXIT

fail() {
  printf 'error: %s\n' "$1" >&2
  exit 1
}

mkdir -p "$fake_bin"
for tool in opencode bun rtk; do
  cat >"$fake_bin/$tool" <<EOF
#!/usr/bin/env bash
printf '%s\\n' "\$*" >>"\$OMOCHI_CALLS_LOG"
EOF
  chmod +x "$fake_bin/$tool"
done

# Snapshot the working tree - not just HEAD - so setup.sh is exercised against
# uncommitted changes too. CI checks out the tree, so this matches CI either way.
snapshot="$task_test_root/repo"
mkdir -p "$snapshot"
tar -C "$repo_root" --exclude=./.git -cf - . | tar -C "$snapshot" -xf -
git -C "$snapshot" init -q
git -C "$snapshot" add -A
git -C "$snapshot" -c user.email=test@example.com -c user.name=test commit -qm snapshot
repourl="file://$snapshot"
export OMOCHI_CALLS_LOG="$calls_log"

fresh_home="$task_test_root/fresh home"
mkdir -p "$fresh_home"
HOME="$fresh_home" PATH="$fake_bin:$PATH" AI_SETUP_REPO_URL="$repourl" \
  bash "$repo_root/setup.sh" >/dev/null
[[ -d "$fresh_home/omochi/.git" ]] || fail "installer did not clone the repository"
unexpected_calls="$(grep -vx -- '--version' "$calls_log" || true)"
[[ -z "$unexpected_calls" ]] || fail "installer invoked tools that were already installed: $unexpected_calls"
printf 'ok: already-installed path skips installs and clones\n'

repo_skill_count="$(find "$repo_root/.agents/skills" -name SKILL.md | wc -l | tr -d ' ')"
installed_skill_count="$(find "$fresh_home/.agents/skills" -name SKILL.md 2>/dev/null | wc -l | tr -d ' ')"
[[ "$installed_skill_count" -eq "$repo_skill_count" ]] ||
  fail "installer installed $installed_skill_count skills, repository has $repo_skill_count"
printf 'ok: skills installed into ~/.agents/skills\n'

[[ -f "$fresh_home/.config/opencode/plugins/rtk.ts" ]] ||
  fail "installer did not install the rtk plugin"
cmp -s "$repo_root/plugins/rtk.ts" "$fresh_home/.config/opencode/plugins/rtk.ts" ||
  fail "installed rtk plugin differs from the repository copy"
cmp -s "$repo_root/templates/global-AGENTS.md" "$fresh_home/.config/opencode/AGENTS.md" ||
  fail "installed global AGENTS.md differs from the template"
[[ -f "$fresh_home/.config/opencode/templates/project-docs/SPEC.md" ]] ||
  fail "installer did not install the project-docs templates"
printf 'ok: plugin, global AGENTS.md, and templates installed\n'

[[ ! -e "$fresh_home/.claude" ]] || fail "installer created ~/.claude on a machine without Claude Code"
claude_home="$task_test_root/claude home"
mkdir -p "$claude_home/.claude"
HOME="$claude_home" PATH="$fake_bin:$PATH" AI_SETUP_REPO_URL="$repourl" \
  bash "$repo_root/setup.sh" >/dev/null
[[ "$(find "$claude_home/.claude/skills" -name SKILL.md 2>/dev/null | wc -l | tr -d ' ')" -eq "$repo_skill_count" ]] ||
  fail "installer did not mirror the skills into ~/.claude/skills"
cmp -s "$repo_root/templates/global-AGENTS.md" "$claude_home/.claude/CLAUDE.md" ||
  fail "installed ~/.claude/CLAUDE.md differs from the template"
printf 'ok: Claude Code gets skills and CLAUDE.md only when ~/.claude exists\n'

fresh_home="$task_test_root/idempotent home"
mkdir -p "$fresh_home"
HOME="$fresh_home" PATH="$fake_bin:$PATH" AI_SETUP_REPO_URL="$repourl" \
  bash "$repo_root/setup.sh" >/dev/null
HOME="$fresh_home" PATH="$fake_bin:$PATH" AI_SETUP_REPO_URL="$repourl" \
  bash "$repo_root/setup.sh" >/dev/null
[[ "$(find "$fresh_home/.agents/skills" -name SKILL.md | wc -l | tr -d ' ')" -eq "$repo_skill_count" ]] ||
  fail "re-running the installer changed the installed skill count"
shopt -s nullglob
agents_backups=("$fresh_home/.config/opencode/AGENTS.md.bak-"*)
shopt -u nullglob
[[ ${#agents_backups[@]} -eq 0 ]] ||
  fail "re-running the installer backed up an unchanged AGENTS.md"
[[ -z "$(find "$fresh_home/.agents" -name '*.bak-*')" ]] ||
  fail "re-running the installer backed up unchanged skills"
printf 'ok: re-running the installer keeps the skill set\n'

dirty_home="$task_test_root/dirty home"
mkdir -p "$dirty_home/omochi" "$dirty_home/.config/opencode" "$dirty_home/.agents/skills/bug-hunt"
printf 'my skill' >"$dirty_home/.agents/skills/bug-hunt/SKILL.md"
printf 'user data' >"$dirty_home/omochi/marker.txt"
printf 'local edit' >"$dirty_home/.config/opencode/AGENTS.md"
HOME="$dirty_home" PATH="$fake_bin:$PATH" AI_SETUP_REPO_URL="$repourl" \
  bash "$repo_root/setup.sh" >/dev/null

shopt -s nullglob
backups=("$dirty_home"/omochi.bak-[0-9]*)
shopt -u nullglob
[[ ${#backups[@]} -eq 1 ]] ||
  fail "expected one backup of existing ~/omochi, found ${#backups[@]}"
[[ "$(cat "${backups[0]}/marker.txt")" == "user data" ]] ||
  fail "backup did not preserve the existing ~/omochi content"
[[ -d "$dirty_home/omochi/.git" ]] || fail "installer did not clone after backup"
printf 'ok: dirty ~/omochi is backed up then replaced\n'

shopt -s nullglob
agents_backups=("$dirty_home/.config/opencode/AGENTS.md.bak-"*)
shopt -u nullglob
[[ ${#agents_backups[@]} -eq 1 ]] || fail "expected one backup of a locally edited AGENTS.md"
[[ "$(cat "${agents_backups[0]}")" == "local edit" ]] ||
  fail "AGENTS.md backup did not preserve the local edit"
cmp -s "$repo_root/templates/global-AGENTS.md" "$dirty_home/.config/opencode/AGENTS.md" ||
  fail "AGENTS.md was not replaced with the template"
printf 'ok: a locally edited AGENTS.md is backed up then replaced\n'

shopt -s nullglob
skill_backups=("$dirty_home/.agents/skills.bak-"*/bug-hunt/SKILL.md)
shopt -u nullglob
[[ ${#skill_backups[@]} -eq 1 ]] || fail "expected one backup of a locally edited skill"
[[ "$(cat "${skill_backups[0]}")" == "my skill" ]] || fail "skill backup did not preserve the local edit"
[[ "$(find "$dirty_home/.agents" -path '*.bak-*' -type f | wc -l | tr -d ' ')" -eq 1 ]] ||
  fail "installer backed up skills that were not edited"
cmp -s "$repo_root/.agents/skills/bug-hunt/SKILL.md" "$dirty_home/.agents/skills/bug-hunt/SKILL.md" ||
  fail "locally edited skill was not replaced"
printf 'ok: a locally edited skill is backed up outside the skill tree then replaced\n'

link_home="$task_test_root/link home"
mkdir -p "$link_home/.agents"
git clone -q "$repourl" "$link_home/omochi"
ln -s "$link_home/omochi/.agents/skills" "$link_home/.agents/skills"
HOME="$link_home" PATH="$fake_bin:$PATH" AI_SETUP_REPO_URL="$repourl" \
  bash "$repo_root/setup.sh" >/dev/null || fail "installer failed on skills symlinked to ~/omochi"
[[ -f "$link_home/.config/opencode/plugins/rtk.ts" && -z "$(git -C "$link_home/omochi" status --porcelain)" ]] ||
  fail "installer did not finish cleanly on skills symlinked to ~/omochi"
printf 'ok: skills symlinked to ~/omochi are left alone\n'

# A minimal PATH without any system Node.js, so the shim branch runs.
node_home="$task_test_root/node home"
node_bin="$task_test_root/node bin"
mkdir -p "$node_home/.local/bin" "$node_home/.bun/bin" "$node_bin"
for tool in bash sh cat cp mkdir mv rm ln date find grep cmp dirname git chmod env readlink; do
  ln -s "$(command -v "$tool")" "$node_bin/$tool"
done
cp "$fake_bin/bun" "$node_home/.bun/bin/bun"
printf 'my node' >"$node_home/.local/bin/node"
printf '#!/bin/sh\necho 1.18.3\n' >"$node_bin/opencode"
chmod +x "$node_bin/opencode"
run_node_setup() {
  HOME="$node_home" PATH="$node_bin:$fake_bin" AI_SETUP_REPO_URL="$1" \
    "$BASH" "$repo_root/setup.sh" 2>&1
}
output="$(run_node_setup "$repourl")"
[[ "$(cat "$node_home/.local/bin/node")" == "my node" ]] || fail "installer replaced the user's own ~/.local/bin/node"
[[ ! -e "$node_home/.local/bin/npx" ]] || fail "installer shimmed npx next to a real node"
grep -q 'warning: 1.18.3 found' <<<"$output" || fail "installer did not warn about OpenCode 1.x"
! grep -q 'warning: ignoring repo' <<<"$output" || fail "installer warned about a repo it used"
printf "ok: the user's own node is kept and OpenCode 1.x is reported\n"

rm "$node_home/.local/bin/node"
output="$(run_node_setup "file:///other")"
[[ "$(readlink "$node_home/.local/bin/node")" == "$node_home/.bun/bin/bun" ]] || fail "installer did not shim a missing node"
[[ -x "$node_home/.local/bin/npx" ]] || fail "installer did not shim npx"
grep -q 'warning: ignoring repo file:///other' <<<"$output" || fail "installer ignored --repo silently"
run_node_setup "$repourl" >/dev/null || fail "re-running the installer over its own shims failed"
printf 'ok: a missing node is shimmed and an ignored repo is reported\n'

printf '#!/bin/sh\n' >"$node_bin/node"
chmod +x "$node_bin/node"
run_node_setup "$repourl" >/dev/null
[[ ! -L "$node_home/.local/bin/node" && ! -e "$node_home/.local/bin/npx" ]] ||
  fail "installer left its shims in front of a real node"
printf 'ok: the shims are removed once a real node is installed\n'

dry_home="$task_test_root/dry home"
mkdir -p "$dry_home"
: >"$calls_log"
HOME="$dry_home" PATH="$fake_bin:$PATH" AI_SETUP_REPO_URL="$repourl" \
  bash "$repo_root/setup.sh" --dry-run >/dev/null
[[ -z "$(find "$dry_home" -mindepth 1)" ]] || fail "dry run wrote to HOME"
[[ ! -s "$calls_log" ]] || fail "dry run executed an installed tool: $(cat "$calls_log")"
preview="$(HOME="$fresh_home" PATH="$fake_bin:$PATH" bash "$repo_root/setup.sh" --dry-run | grep '^+' || true)"
[[ -z "$preview" ]] || fail "dry run on an up-to-date machine previewed changes: $preview"
printf 'ok: dry run changes nothing\n'

missing_home="$task_test_root/missing tools home"
mkdir -p "$missing_home"
set +e
PATH="/usr/bin:/bin" HOME="$missing_home" AI_SETUP_REPO_URL="$repourl" \
  bash "$repo_root/setup.sh" --dry-run \
  >"$task_test_root/missing-tools.dry-std" 2>"$task_test_root/missing-tools.dry-err"
dry_status=$?
set -e
[[ $dry_status -eq 0 ]] || fail "dry run with missing tools exited $dry_status"
[[ ! -e "$missing_home/omochi" && ! -L "$missing_home/omochi" ]] ||
  fail "dry run with missing tools created ~/omochi"
! grep -q 'command not found' "$task_test_root/missing-tools.dry-err" ||
  fail "dry run leaked preview text into a piped shell"
if grep -q 'opencode.ai/install' "$task_test_root/missing-tools.dry-std"; then
  grep -q '| bash$' "$task_test_root/missing-tools.dry-std" ||
    fail "dry run previewed the opencode installer without a terminating pipe target"
fi
if grep -q 'raw.githubusercontent.com/rtk-ai/rtk' "$task_test_root/missing-tools.dry-std"; then
  grep -q '| sh$' "$task_test_root/missing-tools.dry-std" ||
    fail "dry run previewed the rtk installer without a terminating pipe target"
fi
printf 'ok: dry run previews piped installs without leaking into the pipe\n'

printf 'installer integration test passed\n'