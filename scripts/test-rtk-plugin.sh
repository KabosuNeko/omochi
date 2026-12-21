#!/usr/bin/env bash
set -euo pipefail
# Behavior test for plugins/rtk.ts against a fake rtk; needs bun, no provider.

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fake_bin="$(mktemp -d)"
trap 'rm -rf "$fake_bin"' EXIT

# Like the real one, `rtk rewrite` exits 3 on a rewrite and 1 without one.
cat >"$fake_bin/rtk" <<'EOF'
#!/bin/sh
[ "$1" = --version ] && exit 0
case "$2" in
  hang) echo partial; exec sleep 10 ;;
  plain) exit 1 ;;
  *) printf 'rtk %s\n' "$2"; exit 3 ;;
esac
EOF
chmod +x "$fake_bin/rtk"

# shellcheck disable=SC2016
PATH="$fake_bin:$PATH" bun -e '
  const plugin = (await import(process.argv[1])).default
  let hook
  await plugin.setup({ tool: { hook: async (_name, handler) => { hook = handler } } })
  const cases = [
    ["bash", "git status", "rtk git status"],
    ["shell", "echo $(id)", "rtk echo $(id)"],
    ["bash", "plain", "plain"],
    ["bash", "hang", "hang"],
    ["read", "git status", "git status"],
  ]
  for (const [tool, command, expected] of cases) {
    const event = { tool, input: { command } }
    await hook(event)
    if (event.input.command !== expected) {
      console.error(`error: ${tool} "${command}" became "${event.input.command}", expected "${expected}"`)
      process.exit(1)
    }
  }
' "$repo_root/plugins/rtk.ts"

printf 'rtk plugin test passed\n'
