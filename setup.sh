#!/usr/bin/env bash
set -euo pipefail
# omochi bootstrap: install opencode + bun + rtk, fetch this repo, and install
# the repo's skills, templates, global AGENTS.md, and rtk plugin.
# Model discovery, opencode.jsonc, and the rtk config are done by the
# AI-driven setup prompt - run it AFTER the manual steps below.

DEFAULT_REPO_URL="https://github.com/KabosuNeko/omochi"
REPO_URL="${AI_SETUP_REPO_URL:-$DEFAULT_REPO_URL}"
dry_run=false

usage() {
  printf 'usage: %s [--dry-run] [--repo <url>]\n' "$0" >&2
  exit 2
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      dry_run=true
      ;;
    --repo)
      [[ $# -ge 2 ]] || usage
      REPO_URL="$2"
      shift
      ;;
    *)
      usage
      ;;
  esac
  shift
done

run() {
  if "$dry_run"; then
    printf '+'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

# Piped installs: dry-run must not leak the preview into the receiving shell.
pipe_install() {
  local shell_cmd="$1"
  shift
  if "$dry_run"; then
    printf '+'
    printf ' %q' "$@"
    printf ' | %s\n' "$shell_cmd"
  else
    "$@" | "$shell_cmd"
  fi
}

has_cmd() {
  command -v "$1" >/dev/null 2>&1 || [[ -x "/usr/bin/$1" ]]
}

# Copy a directory tree in place. Files that differ are kept in a timestamped
# sibling of the tree, so agents do not discover the backups as skills. Stale
# entries are not pruned; files the repo no longer ships stay on the machine
# until removed by hand.
provision_tree() {
  local src="$1" dst="$2" backup rel backed_up=false
  if [[ ! -d "$src" ]]; then
    if "$dry_run"; then
      run cp -R "$src/." "$dst/"
    else
      printf 'warning: %s is missing; nothing installed into %s\n' "$src" "$dst" >&2
    fi
    return
  fi
  backup="$dst.bak-$(date +%Y%m%d-%H%M%S)"
  while IFS= read -r -d '' rel; do
    rel="${rel#./}"
    # Also skips a destination symlinked to the source, which cp refuses.
    cmp -s "$src/$rel" "$dst/$rel" && continue
    if [[ -f "$dst/$rel" ]]; then
      run mkdir -p "$(dirname "$backup/$rel")"
      run cp "$dst/$rel" "$backup/$rel"
      backed_up=true
    fi
    run mkdir -p "$(dirname "$dst/$rel")"
    run cp "$src/$rel" "$dst/$rel"
  done < <(cd "$src" && find . -type f -print0)
  if "$backed_up"; then
    printf '>> updated %s (kept replaced files in %s)\n' "$dst" "$backup"
  fi
}

# Replace a single config file only when its contents differ, keeping a
# timestamped backup so a local edit is never overwritten silently.
provision_file() {
  local src="$1" dst="$2" backup
  if ! "$dry_run" && [[ ! -e "$src" ]]; then
    printf 'warning: %s is missing; %s was not installed\n' "$src" "$dst" >&2
    return
  fi
  if [[ ! -e "$dst" ]]; then
    run mkdir -p "$(dirname "$dst")"
    run cp "$src" "$dst"
    return
  fi
  if cmp -s "$src" "$dst"; then
    return 0
  fi
  backup="$dst.bak-$(date +%Y%m%d-%H%M%S)"
  run cp "$dst" "$backup"
  run cp "$src" "$dst"
  printf '>> replaced %s (kept %s; review with: diff %s %s)\n' "$dst" "$backup" "$backup" "$dst"
}

if ! "$dry_run" && ! has_cmd git; then
  echo 'error: git is required; install it first' >&2
  exit 1
fi

if ! has_cmd opencode; then
  echo ">> Installing opencode..."
  if has_cmd pacman && has_cmd sudo; then
    if ! run sudo pacman -S --noconfirm opencode; then
      echo ">> pacman failed, trying official installer..."
      pipe_install bash curl -fsSL https://opencode.ai/install
    fi
  else
    pipe_install bash curl -fsSL https://opencode.ai/install
  fi
fi

if ! "$dry_run" && has_cmd opencode; then
  opencode_version="$(opencode --version 2>/dev/null || true)"
  if [[ "$opencode_version" =~ ([0-9]+)\.[0-9]+ ]] && ((BASH_REMATCH[1] < 2)); then
    printf 'warning: %s found, but omochi targets OpenCode 2.0+; upgrade it before running the setup prompt\n' "$opencode_version" >&2
  fi
fi

if ! has_cmd bun; then
  echo ">> Installing bun..."
  if has_cmd pacman && has_cmd sudo; then
    if ! run sudo pacman -S --noconfirm bun; then
      echo ">> pacman failed, trying official installer..."
      pipe_install bash curl -fsSL https://bun.sh/install
    fi
  else
    pipe_install bash curl -fsSL https://bun.sh/install
  fi
fi

if [[ -x "$HOME/.bun/bin/bun" ]]; then
  run mkdir -p "$HOME/.local/bin"
  run ln -sf "$HOME/.bun/bin/bun" "$HOME/.local/bin/bun"
  run ln -sf "$HOME/.bun/bin/bunx" "$HOME/.local/bin/bunx"
fi

# Shim node/npx onto bun only when no real Node.js exists: the shims would shadow it.
node_shim="$HOME/.local/bin/node"
real_node="$(type -ap node | grep -vxF "$node_shim" || true)"
if [[ -e "$node_shim" || -L "$node_shim" ]] && [[ "$(readlink "$node_shim")" != "$HOME/.bun/bin/bun" ]]; then
  real_node="$node_shim"
fi
if [[ -x "$HOME/.bun/bin/bun" && -z "$real_node" ]]; then
  run ln -sf "$HOME/.bun/bin/bun" "$node_shim"
  if [[ ! -e "$HOME/.local/bin/npx" || -L "$HOME/.local/bin/npx" ]] ||
    grep -qF '/.bun/bin/bunx' "$HOME/.local/bin/npx"; then
    run rm -f "$HOME/.local/bin/npx"
    if ! "$dry_run"; then
      cat << 'EOF' > "$HOME/.local/bin/npx"
#!/usr/bin/env bash
exec "$HOME/.bun/bin/bunx" "$@"
EOF
      chmod +x "$HOME/.local/bin/npx"
    else
      printf '+ write %s/npx\n' "$HOME/.local/bin"
    fi
  fi
elif [[ "$(readlink "$node_shim")" == "$HOME/.bun/bin/bun" ]]; then
  echo ">> Removing the node/npx shims: a real Node.js is installed"
  run rm -f "$node_shim"
  if grep -qsF '/.bun/bin/bunx' "$HOME/.local/bin/npx"; then
    run rm -f "$HOME/.local/bin/npx"
  fi
fi

# rtk (token saver): no pacman package - official installer, idempotent.
# rtk config is provisioned by the AI-driven setup prompt; the plugin is
# installed below with the other managed files.
if ! has_cmd rtk && [[ ! -x "$HOME/.local/bin/rtk" ]]; then
  echo ">> Installing rtk (official installer)..."
  pipe_install sh curl -fsSL https://raw.githubusercontent.com/rtk-ai/rtk/refs/heads/master/install.sh
fi

if [[ -d "$HOME/omochi/.git" ]]; then
  echo ">> ~/omochi already installed, skipping clone"
  origin="$(git -C "$HOME/omochi" remote get-url origin 2>/dev/null || true)"
  if [[ "$REPO_URL" != "$DEFAULT_REPO_URL" && "$REPO_URL" != "$origin" ]]; then
    printf 'warning: ignoring repo %s; ~/omochi already tracks %s\n' "$REPO_URL" "$origin" >&2
  fi
elif [[ -d "$HOME/omochi" ]]; then
  backup="$HOME/omochi.bak-$(date +%Y%m%d-%H%M%S)"
  echo ">> Backing up existing ~/omochi -> $backup"
  run mv "$HOME/omochi" "$backup"
  echo ">> Cloning omochi into ~/omochi"
  run git clone --depth 1 "$REPO_URL" "$HOME/omochi"
else
  echo ">> Cloning omochi into ~/omochi"
  run git clone --depth 1 "$REPO_URL" "$HOME/omochi"
fi

repo="$HOME/omochi"
opencode_dir="$HOME/.config/opencode"

provision_tree "$repo/.agents/skills" "$HOME/.agents/skills"
provision_tree "$repo/templates/project-docs" "$opencode_dir/templates/project-docs"
provision_file "$repo/templates/global-AGENTS.md" "$opencode_dir/AGENTS.md"
provision_file "$repo/plugins/rtk.ts" "$opencode_dir/plugins/rtk.ts"

# Claude Code reads neither ~/.agents/skills nor ~/.config/opencode/AGENTS.md;
# mirror both only where Claude Code is already set up.
if [[ -d "$HOME/.claude" ]]; then
  provision_tree "$repo/.agents/skills" "$HOME/.claude/skills"
  provision_file "$repo/templates/global-AGENTS.md" "$HOME/.claude/CLAUDE.md"
fi

cat <<'EOF'

Bootstrap done. Manual steps (interactive / secret, cannot be automated):

  1. fish_add_path ~/.local/bin     # fish; ensure rtk is in PATH if not already
  2. opencode auth login            # pick "OpenCode" (covers Go + free models)
  3. (optional) set -Ux OPENCODE_API_KEY "sk-..."   # env-based auth only; step 2 already stores the key
  4. opencode run "$(cat ~/omochi/opencode-setup-prompt.md)"
                                    # AI-driven setup: discovers models, writes configs,
                                    # configures rtk, runs smoke tests

Installed from this repo: ~/.agents/skills, ~/.config/opencode/AGENTS.md,
~/.config/opencode/templates/project-docs, ~/.config/opencode/plugins/rtk.ts,
and, when ~/.claude exists, ~/.claude/skills and ~/.claude/CLAUDE.md.
To update them:
  git -C ~/omochi pull && bash ~/omochi/setup.sh
EOF