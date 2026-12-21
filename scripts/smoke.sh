#!/usr/bin/env bash
set -euo pipefail
# Smoke test: prove the opencode bash tool runs rtk-rewritten commands.
# Needs opencode + rtk installed, a logged-in provider, and network access, so
# it is not part of the CI gate. Override the model with OMOCHI_SMOKE_MODEL.

command_under_test="git status --short ."
model="${OMOCHI_SMOKE_MODEL:-opencode/deepseek-v4.1-flash-free}"  # free model; may need the workspace privacy opt-in

for tool in opencode rtk; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    printf 'error: %s not found in PATH\n' "$tool" >&2
    exit 1
  fi
done

# Count only commands run in a fresh directory: the global count also moves
# when another agent uses rtk at the same time.
work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT
cd "$work_dir"
git init -q

opencode run --auto -m "$model" \
  "Call the shell tool with this command: $command_under_test  Then reply with just: DONE" >/dev/null
count="$(rtk gain -p -f json | sed -n 's/.*"total_commands": \([0-9]*\).*/\1/p')"

if [[ "${count:-0}" -eq 0 ]]; then
  printf 'error: rtk did not process a command\n' >&2
  exit 1
fi

printf 'ok: rtk plugin rewrote a command (rtk count %s)\n' "$count"
