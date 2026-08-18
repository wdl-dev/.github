#!/usr/bin/env bash
# Cloud Agent install for the WDL workspace.
#
# The wdl-dev org is developed as a set of sibling repositories checked out
# next to this one (see repositoryDependencies in environment.json). This
# script prepares every Node package so the platform, CLI, libraries, and the
# first-party Worker apps are all ready to lint, test, and run.
#
# It is safe to run repeatedly and safe when only a subset of the sibling
# repositories is present.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"   # <primary>/.cursor
PRIMARY_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"                 # <primary>
WORKSPACE_ROOT="$(cd "$PRIMARY_ROOT/.." && pwd)"            # dir holding all repos

# --- Node.js 24 -------------------------------------------------------------
# Every active package targets Node >= 24 / ES2025 (aws-sigv4, chat and wdl
# pin engines.node >= 24). Ensure a Node 24 toolchain and make sure it wins
# over any older `node` the runtime may place earlier in PATH.
ensure_node24() {
  local major=""
  if command -v node >/dev/null 2>&1; then
    major="$(node -v | sed -E 's/^v([0-9]+).*/\1/')"
  fi
  if [ -z "$major" ] || [ "$major" -lt 24 ]; then
    echo "==> installing Node.js 24"
    curl -fsSL https://deb.nodesource.com/setup_24.x | sudo -E bash -
    sudo apt-get install -y nodejs
  fi
  # Shim Node 24 into the highest-priority PATH entry so it shadows any older
  # runtime-provided `node`. The directory is writable in the Cloud Agent VM.
  local shim_dir="/usr/local/cargo/bin"
  if [ -d "$shim_dir" ] && [ -w "$shim_dir" ]; then
    local b
    for b in node npm npx corepack; do
      if [ -e "/usr/bin/$b" ]; then
        ln -sf "/usr/bin/$b" "$shim_dir/$b"
      fi
    done
  fi
}
ensure_node24
echo "==> using node $(node -v) / npm $(npm -v)"

# --- Dependencies -----------------------------------------------------------
install_repo() {
  local dir="$WORKSPACE_ROOT/$1"
  if [ ! -f "$dir/package.json" ]; then
    echo "==> skip $1 (not checked out)"
    return 0
  fi
  echo "==> npm ci: $1"
  (cd "$dir" && npm ci --no-audit --no-fund)
}

# wdl first (largest, workspace root for control); order is otherwise arbitrary.
for repo in wdl cli aws-sigv4 chat site docs; do
  install_repo "$repo"
done

# --- Generated artifacts a fresh checkout needs -----------------------------
# docs renders its documentation corpus from the sibling repos; the generated
# src/content.gen.js is gitignored, so build it before tests/dev.
if [ -f "$WORKSPACE_ROOT/docs/package.json" ]; then
  echo "==> docs: build:content"
  (cd "$WORKSPACE_ROOT/docs" && npm run build:content)
fi
# site rasterizes its logo / OG image assets from the brand SVG.
if [ -f "$WORKSPACE_ROOT/site/package.json" ]; then
  echo "==> site: build:logo"
  (cd "$WORKSPACE_ROOT/site" && npm run build:logo)
fi

echo "==> WDL workspace install complete."
