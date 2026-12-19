#!/usr/bin/env bash
# ==============================================================================
# setup_hooks.sh - Activates repository Git hooks with one command
# Configures `git config core.hooksPath .githooks` so every contributor uses
# the same version-controlled pre-commit and commit-msg hooks automatically.
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

if ! git -C "${REPO_ROOT}" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "Error: Not inside a Git repository. Run 'git init' first." >&2
    exit 1
fi

chmod +x "${REPO_ROOT}/.githooks/"*
git -C "${REPO_ROOT}" config core.hooksPath .githooks

echo "Git hooks enabled!"
echo "  core.hooksPath = $(git -C "${REPO_ROOT}" config --get core.hooksPath)"
echo ""
echo "Active hooks:"
ls -1 "${REPO_ROOT}/.githooks" | sed 's/^/  - /'
