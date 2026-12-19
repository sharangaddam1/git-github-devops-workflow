#!/usr/bin/env bash
# ==============================================================================
# test_workflow.sh - Automated tests for Git hooks, scripts, and repo_audit.sh
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

echo "1/5 Checking Bash syntax across hooks, scripts, and tests..."
for f in "${REPO_ROOT}/.githooks/"* "${REPO_ROOT}/scripts/"*.sh "${REPO_ROOT}/tests/"*.sh; do
    bash -n "${f}"
    echo "    OK: $(basename "${f}")"
done

echo "2/5 Running live repo_audit.sh against this repository..."
set +e
AUDIT_OUT="$(bash "${REPO_ROOT}/scripts/repo_audit.sh" "${REPO_ROOT}")"
AUDIT_EXIT=$?
set -e
echo "${AUDIT_OUT}" | grep -q "GIT REPOSITORY AUDIT"
if [[ "${AUDIT_EXIT}" -eq 2 ]]; then
    echo "    FAIL: critical security finding in repo_audit.sh!" >&2
    exit 1
fi
echo "    OK: repo_audit.sh completed cleanly (exit ${AUDIT_EXIT})"

echo "3/5 Testing commit-msg hook rejects bad commit message..."
echo "updated stuff" > "${TMP_DIR}/bad_msg.txt"
if bash "${REPO_ROOT}/.githooks/commit-msg" "${TMP_DIR}/bad_msg.txt" >/dev/null 2>&1; then
    echo "    FAIL: commit-msg hook should have rejected 'updated stuff'" >&2
    exit 1
fi
echo "    OK: bad commit message rejected"

echo "4/5 Testing commit-msg hook accepts Conventional Commit..."
echo "feat(hooks): add automated secret check" > "${TMP_DIR}/good_msg.txt"
bash "${REPO_ROOT}/.githooks/commit-msg" "${TMP_DIR}/good_msg.txt"
echo "    OK: valid commit message accepted"

echo "5/5 Testing pre-commit hook blocks staged .env file..."
git -C "${TMP_DIR}" init -q
echo "API_KEY=test" > "${TMP_DIR}/.env"
git -C "${TMP_DIR}" add -f .env
if (cd "${TMP_DIR}" && bash "${REPO_ROOT}/.githooks/pre-commit") >/dev/null 2>&1; then
    echo "    FAIL: pre-commit hook should have blocked staged .env file" >&2
    exit 1
fi
echo "    OK: staged .env file blocked by pre-commit hook"

echo ""
echo "ALL WORKFLOW & HOOK TESTS PASSED."
