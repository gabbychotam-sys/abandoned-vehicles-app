#!/usr/bin/env bash
# Launches Claude Code with full autonomy inside an isolated Docker container.
#
# The agent gets full access ONLY to the directory you run this from
# (mounted at /workspace) — not to the rest of your machine.
#
# Usage:
#   cd /path/to/any/project
#   /path/to/claude-agent/run.sh
#
# Tip: add a permanent alias so you can type `claude-agent` from anywhere:
#   echo "alias claude-agent='$HOME/abandoned-vehicles-app/claude-agent/run.sh'" >> ~/.zshrc
set -euo pipefail

IMAGE="claude-agent"
CONFIG_DIR="$HOME/.claude-docker"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Login/config persists here between runs, so you only sign in once.
mkdir -p "$CONFIG_DIR"

# Build the image on first run (cached afterwards, so startup is fast).
if ! docker image inspect "$IMAGE" >/dev/null 2>&1; then
  echo "Building $IMAGE image (first run only)..."
  docker build -t "$IMAGE" "$SCRIPT_DIR"
fi

exec docker run -it --rm \
  -v "$(pwd)":/workspace \
  -v "$CONFIG_DIR":/root/.claude \
  -w /workspace \
  "$IMAGE"
