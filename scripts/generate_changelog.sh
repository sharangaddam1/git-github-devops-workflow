#!/usr/bin/env bash
# ==============================================================================
# generate_changelog.sh - Auto-generates CHANGELOG.md from Conventional Commits
# Usage:
#   ./scripts/generate_changelog.sh            # Write CHANGELOG.md
#   ./scripts/generate_changelog.sh --stdout   # Preview without overwriting file
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
OUTPUT_FILE="${REPO_ROOT}/CHANGELOG.md"
PREVIEW_ONLY=false

if [[ "${1:-}" == "--stdout" ]]; then
    PREVIEW_ONLY=true
fi

cd "${REPO_ROOT}"

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "Error: Not inside a Git repository." >&2
    exit 1
fi

render_section() {
    local title="$1"
    local regex="$2"
    local entries
    entries="$(git log --pretty=format:'- %s (`%h`)' | grep -E "^- ${regex}" || true)"
    if [[ -n "${entries}" ]]; then
        echo "### ${title}"
        echo ""
        echo "${entries}"
        echo ""
    fi
}

generate_markdown() {
    local latest_tag
    latest_tag="$(git describe --tags --abbrev=0 2>/dev/null || echo "Unreleased")"
    local gen_date
    gen_date="$(date '+%Y-%m-%d')"

    echo "# Changelog"
    echo ""
    echo "Auto-generated from [Conventional Commits](https://www.conventionalcommits.org/) via \`scripts/generate_changelog.sh\`."
    echo ""
    echo "## [${latest_tag}] - ${gen_date}"
    echo ""

    render_section "Features" 'feat(\([^)]+\))?!?: '
    render_section "Bug Fixes" 'fix(\([^)]+\))?!?: '
    render_section "Documentation" 'docs(\([^)]+\))?!?: '
    render_section "CI & Tooling" '(ci|chore|build)(\([^)]+\))?!?: '
    render_section "Tests & Refactoring" '(test|refactor|perf|style)(\([^)]+\))?!?: '
}

if [[ "${PREVIEW_ONLY}" == true ]]; then
    generate_markdown
else
    generate_markdown > "${OUTPUT_FILE}"
    echo "Updated ${OUTPUT_FILE}"
fi
