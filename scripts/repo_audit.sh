#!/usr/bin/env bash
# ==============================================================================
# repo_audit.sh - Real-Time Git Repository Health & Security Audit
#
# Inspects the live Git repository at the given path (default: current repo):
#   - Current branch, HEAD commit, latest tag, total commits
#   - Working tree status (staged, modified, untracked counts)
#   - Git hooks configuration (core.hooksPath active)
#   - Sensitive filenames tracked in Git (.env, .pem, .key, SSH keys)
#   - Large tracked files (> 1 MB)
#   - Non-merged local branches (branch hygiene)
#   - Recent commit compliance with Conventional Commits
#
# Exit Codes:
#   0 = All checks PASS
#   1 = Warnings found
#   2 = Critical security issue (tracked secret file)
# ==============================================================================

set -euo pipefail

TARGET_DIR="${1:-.}"

if [[ ! -d "${TARGET_DIR}" ]]; then
    echo "Error: Directory not found: ${TARGET_DIR}" >&2
    exit 3
fi

cd "${TARGET_DIR}"

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "Error: Not inside a Git repository: ${TARGET_DIR}" >&2
    exit 3
fi

REPO_NAME="$(basename "$(git rev-parse --show-toplevel)")"
BRANCH="$(git branch --show-current 2>/dev/null || echo "detached")"
HEAD_SHORT="$(git rev-parse --short HEAD 2>/dev/null || echo "none")"
LATEST_TAG="$(git describe --tags --abbrev=0 2>/dev/null || echo "none")"
COMMIT_COUNT="$(git rev-list --count HEAD 2>/dev/null || echo "0")"
HOOKS_PATH="$(git config --get core.hooksPath 2>/dev/null || echo "")"
REMOTE_URL="$(git config --get remote.origin.url 2>/dev/null || echo "not configured")"

if [[ -t 1 ]]; then
    GREEN="\033[0;32m"; YELLOW="\033[0;33m"; RED="\033[0;31m"; CYAN="\033[0;36m"; BOLD="\033[1m"; RESET="\033[0m"
else
    GREEN=""; YELLOW=""; RED=""; CYAN=""; BOLD=""; RESET=""
fi

PASS_COUNT=0
WARN_COUNT=0
CRIT_COUNT=0
EXIT_CODE=0

report() {
    local status="$1"
    local label="$2"
    local detail="$3"
    case "${status}" in
        OK)       PASS_COUNT=$((PASS_COUNT + 1)); printf "  ${GREEN}[OK  ]${RESET} %-20s %s\n" "${label}" "${detail}" ;;
        WARN)     WARN_COUNT=$((WARN_COUNT + 1)); [[ ${EXIT_CODE} -lt 1 ]] && EXIT_CODE=1; printf "  ${YELLOW}[WARN]${RESET} %-20s %s\n" "${label}" "${detail}" ;;
        CRITICAL) CRIT_COUNT=$((CRIT_COUNT + 1)); EXIT_CODE=2; printf "  ${RED}[CRIT]${RESET} %-20s %s\n" "${label}" "${detail}" ;;
    esac
}

echo ""
echo -e "${BOLD}${CYAN}====================================================================${RESET}"
echo -e "${BOLD}${CYAN}  GIT REPOSITORY AUDIT  |  ${REPO_NAME}${RESET}"
echo -e "${BOLD}${CYAN}====================================================================${RESET}"
echo "  Branch      : ${BRANCH}"
echo "  HEAD Commit : ${HEAD_SHORT}  (total commits: ${COMMIT_COUNT})"
echo "  Latest Tag  : ${LATEST_TAG}"
echo "  Remote      : ${REMOTE_URL}"
echo "  Timestamp   : $(date '+%Y-%m-%d %H:%M:%S %Z')"
echo -e "${CYAN}--------------------------------------------------------------------${RESET}"

# 1. Working tree cleanliness
DIRTY_COUNT="$(git status --porcelain | wc -l | tr -d ' ')"
if [[ "${DIRTY_COUNT}" -eq 0 ]]; then
    report "OK" "Working Tree" "clean (0 uncommitted changes)"
else
    report "WARN" "Working Tree" "${DIRTY_COUNT} uncommitted/untracked item(s)"
fi

# 2. Hooks configuration
if [[ -n "${HOOKS_PATH}" && -d "${HOOKS_PATH}" ]]; then
    HOOK_COUNT="$(find "${HOOKS_PATH}" -maxdepth 1 -type f | wc -l | tr -d ' ')"
    report "OK" "Git Hooks" "active (${HOOKS_PATH}, ${HOOK_COUNT} hook(s))"
else
    report "WARN" "Git Hooks" "not configured (run bash scripts/setup_hooks.sh)"
fi

# 3. Sensitive filenames tracked in Git
SENSITIVE_FILES="$(git ls-files | grep -E '(^\.env$|\.env$|\.pem$|\.key$|id_rsa|id_ed25519)' || true)"
if [[ -z "${SENSITIVE_FILES}" ]]; then
    report "OK" "Sensitive Files" "none tracked in Git"
else
    COUNT="$(echo "${SENSITIVE_FILES}" | wc -l | tr -d ' ')"
    report "CRITICAL" "Sensitive Files" "${COUNT} sensitive file(s) tracked: $(echo "${SENSITIVE_FILES}" | tr '\n' ' ')"
fi

# 4. Large files tracked (> 1 MB)
LARGE_COUNT=0
while IFS= read -r file; do
    if [[ -f "${file}" ]]; then
        size_bytes="$(wc -c < "${file}" | tr -d ' ')"
        if [[ "${size_bytes}" -gt 1048576 ]]; then
            LARGE_COUNT=$((LARGE_COUNT + 1))
        fi
    fi
done < <(git ls-files)
if [[ "${LARGE_COUNT}" -eq 0 ]]; then
    report "OK" "Large Files" "none over 1 MB"
else
    report "WARN" "Large Files" "${LARGE_COUNT} tracked file(s) over 1 MB"
fi

# 5. Recent commit format compliance (last 10 commits)
PATTERN='^(feat|fix|docs|style|refactor|test|chore|ci|perf|build)(\([a-zA-Z0-9._-]+\))?!?: .{3,}'
BAD_COMMITS=0
while IFS= read -r msg; do
    if echo "${msg}" | grep -Eq '^(Merge |Revert ")'; then
        continue
    fi
    if ! echo "${msg}" | grep -Eq "${PATTERN}"; then
        BAD_COMMITS=$((BAD_COMMITS + 1))
    fi
done < <(git log -n 10 --format=%s)
if [[ "${BAD_COMMITS}" -eq 0 ]]; then
    report "OK" "Commit Messages" "recent commits follow Conventional Commits"
else
    report "WARN" "Commit Messages" "${BAD_COMMITS} of last 10 commits do not match Conventional Commits"
fi

# 6. Branch hygiene
BRANCH_COUNT="$(git branch --format='%(refname:short)' | wc -l | tr -d ' ')"
UNMERGED_COUNT=0
if git show-ref --verify --quiet refs/heads/main; then
    UNMERGED_COUNT="$(git branch --no-merged main --format='%(refname:short)' | wc -l | tr -d ' ')"
fi
if [[ "${UNMERGED_COUNT}" -eq 0 ]]; then
    report "OK" "Branches" "${BRANCH_COUNT} local branch(es), 0 unmerged vs main"
else
    report "WARN" "Branches" "${UNMERGED_COUNT} local branch(es) not merged into main"
fi

echo -e "${CYAN}--------------------------------------------------------------------${RESET}"
echo -e "  ${BOLD}SUMMARY${RESET} : ${GREEN}${PASS_COUNT} OK${RESET} | ${YELLOW}${WARN_COUNT} WARN${RESET} | ${RED}${CRIT_COUNT} CRIT${RESET}  (Exit Code: ${EXIT_CODE})"
echo -e "${BOLD}${CYAN}====================================================================${RESET}"
echo ""

exit "${EXIT_CODE}"
