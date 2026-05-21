#!/usr/bin/env bash
# claude-tmuxcre — install script
# Installs the tmux-cre shortcut system into ~/.bashrc

set -e

CC_ROOT="${CC_ROOT:-$HOME/projects}"
CC_REGISTRY="${CC_REGISTRY:-$HOME/.project_shortcuts}"
CC_LAST_FILE="${CC_LAST_FILE:-$HOME/.cc_last}"
BASHRC="${HOME}/.bashrc"

echo "📦 Installing tmux-cre..."
echo "   Project root: $CC_ROOT"
echo "   Registry:     $CC_REGISTRY"

# Detect target RC file
if [ -f "${HOME}/.bash_profile" ]; then
  RC_FILE="${HOME}/.bash_profile"
elif [ -f "${HOME}/.profile" ]; then
  RC_FILE="${HOME}/.profile"
elif [ -f "${HOME}/.bashrc" ]; then
  RC_FILE="${HOME}/.bashrc"
elif [ -f "${HOME}/.zshrc" ]; then
  RC_FILE="${HOME}/.zshrc"
else
  echo "⚠️  No .bashrc/.zshrc found, creating ~/.bashrc"
  RC_FILE="${HOME}/.bashrc"
fi

# The block to append
read -r -d '' BLOCK << 'BLOCKEOF' || true

# ==================== claude-tmuxcre ====================
export CC_ROOT="${CC_ROOT:-$HOME/projects}"
export CC_REGISTRY="$HOME/.project_shortcuts"
export CC_LAST_FILE="$HOME/.cc_last"

# Register a project shortcut
cre() {
  if [ $# -lt 2 ]; then
    echo "Usage: cre <name> <path>"
    echo "  e.g. cre myapp \$HOME/projects/myapp"
    return 1
  fi

  local name="$1"
  local path="$2"
  local dir
  # Expand relative paths
  dir="$(cd "$(dirname "$path")" 2>/dev/null && pwd)/$(basename "$path")" || dir="$path"

  mkdir -p "$dir"

  # Add/replace in registry
  sed -i "\|^${name}=|d" "$CC_REGISTRY" 2>/dev/null
  echo "${name}=${dir}" >> "$CC_REGISTRY"
  sed -i '/^$/d' "$CC_REGISTRY"

  # Create the jump function
  eval "_tmux_go_${name}() { tmux new-session -A -s \"${dir}\" -c \"${dir}\"; }"
  alias "${name}"="_tmux_go_${name}"

  echo "✓ Registered: ${name} -> ${dir}"
  echo "  Type '${name}' to jump in"
}

# Unregister a shortcut
unreg() {
  if [ -z "$1" ]; then
    echo "Usage: unreg <name>"
    return 1
  fi
  local name="$1"
  local path
  path=$(grep "^${name}=" "$CC_REGISTRY" 2>/dev/null | cut -d= -f2-)
  if [ -z "$path" ]; then
    echo "Shortcut '$name' not found"
    return 1
  fi
  # Kill the tmux session
  tmux kill-session -t "$path" 2>/dev/null
  # Remove from registry
  sed -i "\|^${name}=|d" "$CC_REGISTRY"
  sed -i '/^$/d' "$CC_REGISTRY"
  unset -f "_tmux_go_${name}" 2>/dev/null
  unalias "$name" 2>/dev/null
  echo "Unregistered: ${name} -> ${path}"
}

# List all shortcuts
lsreg() {
  if [ ! -s "$CC_REGISTRY" ]; then
    echo "No shortcuts registered."
    echo "  cre <name> <path> to add one"
    return
  fi
  echo "Registered shortcuts:"
  while IFS='=' read -r name path || [ -n "$name" ]; do
    [ -z "$name" ] && continue
    local status=""
    tmux has-session -t "$path" 2>/dev/null && status=" [active]" || status=" [inactive]"
    echo "  ${name} -> ${path}${status}"
  done < "$CC_REGISTRY"
}

# Load shortcuts from registry (called on shell startup)
_load_tmux_cre() {
  [ ! -f "$CC_REGISTRY" ] && return
  while IFS='=' read -r name path || [ -n "$name" ]; do
    [ -z "$name" ] && continue
    [ -z "$path" ] && continue
    eval "_tmux_go_${name}() { tmux new-session -A -s \"${path}\" -c \"${path}\"; }"
    alias "${name}"="_tmux_go_${name}"
  done < "$CC_REGISTRY"
}
_load_tmux_cre

# Override kill: if argument matches a shortcut, kill the tmux session
kill() {
  if [ -f "$CC_REGISTRY" ] && grep -q "^${1}=" "$CC_REGISTRY" 2>/dev/null; then
    local path
    path=$(grep "^${1}=" "$CC_REGISTRY" | cut -d= -f2-)
    if tmux has-session -t "$path" 2>/dev/null; then
      tmux kill-session -t "$path"
      echo "Killed tmux session for '$1'"
    else
      echo "No active tmux session for '$1'"
    fi
  else
    command kill "$@"
  fi
}
# ==================== claude-tmuxcre ====================
BLOCKEOF

# Check if already installed
if grep -q 'claude-tmuxcre' "$RC_FILE" 2>/dev/null; then
  echo "⚠️  tmux-cre already installed in $RC_FILE"
  echo "   Remove the claude-tmuxcre block and re-run to reinstall"
  exit 0
fi

echo "" >> "$RC_FILE"
echo "$BLOCK" >> "$RC_FILE"

echo "✓ Installed to $RC_FILE"
echo ""
echo "Next steps:"
echo "  1. source $RC_FILE"
echo "  2. cre myapp /path/to/project"
echo "  3. myapp    # opens tmux"
echo ""
echo "Done."
