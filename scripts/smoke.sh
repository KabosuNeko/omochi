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

rtk_commands() {
  rtk gain -f json | sed -n 's/.*"total_commands": \([0-9]*\).*/\1/p'
}

before="$(rtk_commands)"
opencode run --auto -m "$model" \
  "Call the shell tool with this command: $command_under_test  Then reply with just: DONE" >/dev/null
after="$(rtk_commands)"

if [[ -z "$before" || -z "$after" || "$after" -le "$before" ]]; then
  printf 'error: rtk did not process a command (before=%s after=%s)\n' "$before" "$after" >&2
  exit 1
fi

printf 'ok: rtk plugin rewrote a command (rtk count %s -> %s)\n' "$before" "$after"
