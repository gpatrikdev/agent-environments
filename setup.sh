#!/usr/bin/env bash
# setup.sh — one-time Docker Sandboxes setup for the environments in this repo.
#
# Run once per computer:   ./setup.sh
#
# It will:
#   1. check that the sbx CLI is installed and recent enough
#   2. sign you in to Docker (needed to pull the skill kits)
#   3. set up model access for Claude Code (API key, or subscription sign-in later)
#   4. optionally let sandboxes use your GitHub CLI login (for git push, gh, PRs)
#
# Safe to run again: every step asks before changing anything.

set -euo pipefail

MIN_SBX_VERSION="0.48.0"   # bundled skills in kits need sbx v0.48.0 or later
INSTALL_DOCS="https://docs.docker.com/sandboxes-cli/install/"
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

info() { printf '\n==> %s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; }
die()  { printf 'error: %s\n' "$*" >&2; exit 1; }

# ask "Question?" default(y|n)  → returns 0 for yes, 1 for no
ask() {
  local prompt="$1" default="${2:-n}" answer hint="[y/N]"
  [[ "$default" == y ]] && hint="[Y/n]"
  read -r -p "$prompt $hint " answer || answer=""
  answer="${answer:-$default}"
  [[ "$answer" =~ ^[Yy] ]]
}

# version_ge A B  → true if version A >= version B (numeric x.y.z)
version_ge() {
  local IFS=.
  local -a a=($1) b=($2)
  for i in 0 1 2; do
    local x="${a[i]:-0}" y="${b[i]:-0}"
    ((10#$x > 10#$y)) && return 0
    ((10#$x < 10#$y)) && return 1
  done
  return 0
}

# ---- 1. sbx CLI ------------------------------------------------------------
info "Checking the sbx CLI"
command -v sbx >/dev/null 2>&1 || die "sbx is not installed. Install it first: $INSTALL_DOCS"

SBX_VERSION="$(sbx version 2>/dev/null | sed -nE 's/.*v?([0-9]+\.[0-9]+\.[0-9]+).*/\1/p' | head -n1 || true)"
if [[ -z "$SBX_VERSION" ]]; then
  warn "couldn't read the sbx version; make sure it is $MIN_SBX_VERSION or later."
elif version_ge "$SBX_VERSION" "$MIN_SBX_VERSION"; then
  echo "sbx $SBX_VERSION"
else
  die "sbx $SBX_VERSION is too old; $MIN_SBX_VERSION or later is needed. Update: $INSTALL_DOCS"
fi

# ---- 2. Docker sign-in -----------------------------------------------------
info "Docker sign-in (pulls the skill kits from Docker Hub)"
if ask "Sign in to Docker now? Skip if you're already signed in." y; then
  sbx login
fi

# ---- 3. Model access for Claude Code ----------------------------------------
info "Model access for Claude Code"
echo "  1) Anthropic API key   (stored in your computer's secret store, never in the sandbox)"
echo "  2) Claude subscription (sign in later with /login inside Claude Code)"
echo "  3) Skip                (already set up)"
read -r -p "Choose 1, 2 or 3 [3]: " choice || choice=""
case "${choice:-3}" in
  1) sbx secret set anthropic ;;
  2) echo "OK. The first time Claude Code starts in a sandbox, type /login." ;;
  3) echo "Skipped." ;;
  *) warn "unknown choice '$choice'; skipped." ;;
esac

# ---- 4. GitHub access --------------------------------------------------------
info "GitHub access inside sandboxes (git push over HTTPS, gh, pull requests)"
if ! command -v gh >/dev/null 2>&1; then
  echo "The GitHub CLI (gh) isn't installed on this computer; skipping."
  echo "Install it and run this script again if you need GitHub access in sandboxes."
elif ! gh auth status >/dev/null 2>&1; then
  echo "gh isn't signed in on this computer; skipping."
  echo "Run 'gh auth login', then run this script again."
elif ask "Let sandboxes use your gh login? The token stays on your computer." y; then
  # Docker runs `gh auth token` on this computer when needed and injects the
  # token into GitHub requests through its proxy.
  sbx secret set github --command 'gh auth token'
fi

# ---- Done --------------------------------------------------------------------
info "Setup complete"
cat <<EOF
Start an environment from your project folder:

  cd ~/code/my-project
  sbx env run "$REPO_DIR/base" "$REPO_DIR/agents/claude" --name base-claude-my-project

EOF
