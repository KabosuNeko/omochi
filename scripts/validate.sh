#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
errors=0

fail() {
  printf 'error: %s\n' "$1" >&2
  errors=$((errors + 1))
}

required_files=(
  "AGENTS.md"
  "README.md"
  "SPEC.md"
  "ROADMAP.md"
  "TASKS.md"
  "opencode-setup-prompt.md"
  "setup.sh"
  "setup.ps1"
  ".gitignore"
  "plugins/rtk.ts"
  "scripts/smoke.sh"
  "scripts/smoke.ps1"
  "scripts/test-install.ps1"
  "docs/LAYOUT.md"
  "docs/SKILLS.md"
  "docs/WORKFLOW.md"
  "templates/global-AGENTS.md"
  "templates/project-docs/AGENTS.md"
  "templates/project-docs/ROADMAP.md"
  "templates/project-docs/SPEC.md"
  "templates/project-docs/TASKS.md"
)

for relative in "${required_files[@]}"; do
  [[ -f "$repo_root/$relative" ]] || fail "missing $relative"
done

# ---- git deny rules in the setup prompt -------------------------------------

deny_rules="$(sed -n 's/^ *"\(.*\)": "deny",\{0,1\}$/\1/p' "$repo_root/opencode-setup-prompt.md")"

is_denied() {
  local rule
  while IFS= read -r rule; do
    # shellcheck disable=SC2053
    [[ -n "$rule" && "$1" == $rule ]] && return 0
  done <<<"$deny_rules"
  return 1
}

for prefix in "" "rtk " "rtk proxy " "env " "GIT_PAGER=cat " "bash -lc '"; do
  for cmd in "git push --force" "git push origin main -f" "git push origin +main" \
    "git -C /x push --force" "git -C /x push origin +main" "git reset --hard" \
    "git reset HEAD~1 --hard" "git -C /x reset --hard" "git clean -fd" \
    "git -C /x clean -fd" "gh repo delete x"; do
    is_denied "$prefix$cmd" || fail "opencode-setup-prompt.md does not deny: $prefix$cmd"
  done
  for cmd in "git status" "git push origin my-fix" "git -C /x push origin my-fix" "git reset HEAD~1"; do
    ! is_denied "$prefix$cmd" || fail "opencode-setup-prompt.md denies a safe command: $prefix$cmd"
  done
done

# ---- skills -----------------------------------------------------------------

skill_count=0
actual_skills=""
for skill_dir in "$repo_root"/.agents/skills/*; do
  [[ -d "$skill_dir" ]] || continue
  skill_count=$((skill_count + 1))
  skill_file="$skill_dir/SKILL.md"
  skill_basename="$(basename "$skill_dir")"

  if [[ ! -f "$skill_file" ]]; then
    fail "missing ${skill_file#"$repo_root"/}"
    continue
  fi

  first_line="$(sed -n '1p' "$skill_file")"
  [[ "$first_line" == "---" ]] || fail "${skill_file#"$repo_root"/} has no YAML front matter"
  grep -q '^name: .\+' "$skill_file" || fail "${skill_file#"$repo_root"/} has no name"
  grep -q '^description: .\+' "$skill_file" || fail "${skill_file#"$repo_root"/} has no description"
  skill_name="$(sed -n 's/^name: //p' "$skill_file" | sed -n '1p')"
  [[ "$skill_name" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] ||
    fail "${skill_file#"$repo_root"/} has an invalid skill name"
  [[ "$skill_name" == "$skill_basename" ]] ||
    fail "${skill_file#"$repo_root"/} name does not match its directory"
  ! grep -q '\[TODO:' "$skill_file" || fail "${skill_file#"$repo_root"/} contains TODO placeholders"
  ! grep -Eiq '(deepseek|qwen|glm-|kimi|gpt-[0-9]|claude|gemini|opencode-go/)' "$skill_file" ||
    fail "${skill_file#"$repo_root"/} hardcodes a model ID"
  ! grep -qi 'codex' "$skill_file" ||
    fail "${skill_file#"$repo_root"/} references a non-opencode tool"
  actual_skills+="$skill_basename"$'\n'
done

[[ $skill_count -gt 0 ]] || fail "no skills found under .agents/skills"

# shellcheck disable=SC2016
documented_skills="$(
  sed -n '/^## Repository skills$/,/^## /p' "$repo_root/docs/SKILLS.md" |
    sed -n 's/^- `\([^`]*\)`$/\1/p' |
    sort
)"
actual_skills="$(printf '%s' "$actual_skills" | sort)"
[[ "$documented_skills" == "$actual_skills" ]] ||
  fail "docs/SKILLS.md does not match .agents/skills"

# ---- templates --------------------------------------------------------------

[[ -s "$repo_root/templates/global-AGENTS.md" ]] || fail "templates/global-AGENTS.md is empty"
for doc in AGENTS.md ROADMAP.md SPEC.md TASKS.md; do
  [[ -s "$repo_root/templates/project-docs/$doc" ]] || fail "templates/project-docs/$doc is empty"
done

# ---- bash scripts -----------------------------------------------------------

shell_scripts=("$repo_root/setup.sh" "$repo_root"/scripts/*.sh "$repo_root/.agents/skills/quickshell/scripts/quickshell-qmllint")
for script in "${shell_scripts[@]}"; do
  bash -n "$script" || fail "Bash syntax validation failed: ${script#"$repo_root"/}"
done

if command -v shellcheck >/dev/null 2>&1 && shellcheck --version >/dev/null 2>&1; then
  shellcheck "${shell_scripts[@]}" ||
    fail "ShellCheck failed"
fi

# ---- PowerShell scripts -----------------------------------------------------

ps_bin=""
if command -v pwsh >/dev/null 2>&1; then
  ps_bin="pwsh"
elif command -v powershell >/dev/null 2>&1; then
  ps_bin="powershell"
elif command -v powershell.exe >/dev/null 2>&1; then
  ps_bin="powershell.exe"
fi

if [[ -n "$ps_bin" ]]; then
  ps_files=()
  for ps in "$repo_root/setup.ps1" "$repo_root"/scripts/*.ps1; do
    [[ -f "$ps" ]] || continue
    if command -v cygpath >/dev/null 2>&1; then
      ps_files+=("$(cygpath -w "$ps")")
    else
      ps_files+=("$ps")
    fi
  done
  if [[ ${#ps_files[@]} -gt 0 ]]; then
    # The PowerShell snippet is intentionally single-quoted: it expands on the
    # PowerShell side, not in bash.
    # shellcheck disable=SC2016
    OMOCHI_PS_FILES="$(printf '%s\n' "${ps_files[@]}")" "$ps_bin" -NoProfile -Command '
      $bad = 0
      foreach ($f in ($env:OMOCHI_PS_FILES -split ([char]10))) {
        if (-not $f) { continue }
        $tokens = $null
        $errors = $null
        [void][System.Management.Automation.Language.Parser]::ParseFile($f, [ref]$tokens, [ref]$errors)
        if ($errors.Count -gt 0) {
          $errors | ForEach-Object { [Console]::Error.WriteLine(("{0}: {1}" -f $f, $_.Message)) }
          $bad = 1
        }
      }
      exit $bad
    ' || fail "PowerShell syntax validation failed"
  fi
fi

# ---- plugin source ----------------------------------------------------------

# OpenCode loads plugins/rtk.ts directly, so a syntax error ships as a broken
# integration. Transpile it when bun is available; CI installs bun for this.
if command -v bun >/dev/null 2>&1; then
  plugin_check="$(mktemp)"
  if ! bun build --no-bundle "$repo_root/plugins/rtk.ts" --outfile="$plugin_check" >/dev/null; then
    fail "plugins/rtk.ts failed to transpile"
  fi
  rm -f "$plugin_check"

  # The fake rtk is a shell script, which Windows cannot spawn directly.
  if ! command -v cygpath >/dev/null 2>&1; then
    "$repo_root/scripts/test-rtk-plugin.sh" || fail "plugins/rtk.ts behavior test failed"
  fi

  # shellcheck disable=SC2016
  bun -e '
    let bad = 0
    for (const file of process.argv.slice(1)) {
      try {
        const meta = Bun.YAML.parse((await Bun.file(file).text()).split(/^---$/m)[1])
        if (typeof meta.name !== "string" || typeof meta.description !== "string") throw new Error("name and description must be strings")
      } catch (error) {
        console.error(`${file}: ${error}`)
        bad = 1
      }
    }
    process.exit(bad)
  ' "$repo_root"/.agents/skills/*/SKILL.md || fail "skill front matter is not valid YAML"
fi

# ---- secrets / runtime files ------------------------------------------------

# Fragment the prefix so validate.sh does not match its own source.
secret_prefix='sk-'
key_pattern="(^|[^A-Za-z0-9])${secret_prefix}((ant|proj|or|svcacct)-[A-Za-z0-9_-]{20,}|[A-Za-z0-9]{40,})"
file_pattern='(^|/)(auth\.json|fish_variables|\.env(\.[^/]*)?|[^/]*\.(key|pem)|opencode\.db|snapshot/.*)$'

filler="$(printf 'a%.0s' {1..40})"
for sample in "ant-$filler" "proj-$filler" "or-v1-$filler" "$filler"; do
  grep -qE "$key_pattern" <<<"$secret_prefix$sample" || fail "key pattern misses $secret_prefix${sample%"$filler"}..."
done
! grep -qE "$key_pattern" <<<"ta${secret_prefix}or-subtask-naming-guidelines" || fail "key pattern matches inside a word"
for sample in auth.json .env a/.env.local a/b.pem snapshot/x; do
  grep -qE "$file_pattern" <<<"$sample" || fail "credential file pattern misses $sample"
done

if command -v git >/dev/null 2>&1 &&
  git -C "$repo_root" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  tracked="$(git -C "$repo_root" ls-files)"
  if grep -qE "$file_pattern" <<<"$tracked"; then
    fail "tracked credential or runtime files detected"
  fi
  if git -C "$repo_root" grep -nIE "$key_pattern" >/dev/null 2>&1; then
    fail "tracked API key pattern detected"
  fi
fi

if [[ $errors -gt 0 ]]; then
  printf 'validation failed with %d error(s)\n' "$errors" >&2
  exit 1
fi

printf 'validation passed: %d skills checked\n' "$skill_count"