# Git & GitHub DevOps Workflow Template

A working Git and GitHub workflow repository with real commit hooks, a live repository health/security audit script, pull request and issue templates, `CODEOWNERS`, branch protection setup steps, automated changelog generation, and GitHub Actions checks on pull requests.

---

## Workflow

```mermaid
flowchart LR
    A["Create Branch (feat/...)"] --> B["git commit"]
    B --> C{"Local Git Hooks"}
    C -- "Secret / Syntax Error / Bad Message" --> D["Blocked Locally"]
    C -- "Clean & Conventional Commit" --> E["git push & Open PR"]
    E --> F["PR Template + Issue Link + CODEOWNERS"]
    F --> G{"GitHub Actions PR Gate"}
    G -- "Lint + Tests + Secret Scan + Commit Check" --> H["Code Review & Merge to main"]
    H --> I["Git Tag & Auto CHANGELOG.md"]
```

---

## What's Included

| Component | File(s) | Purpose |
| :--- | :--- | :--- |
| **Pre-Commit Hook** | `.githooks/pre-commit` | Blocks `.env`/private keys, checks for hardcoded secrets, runs `bash -n`, warns on trailing whitespace |
| **Commit-Msg Hook** | `.githooks/commit-msg` | Enforces [Conventional Commits](https://www.conventionalcommits.org/) (`feat:`, `fix:`, `docs:`, `ci:`, etc.) |
| **Hook Setup Script** | `scripts/setup_hooks.sh` | Sets `git config core.hooksPath .githooks` |
| **Live Repo Audit** | `scripts/repo_audit.sh` | Checks any Git repo live for working tree state, hooks, tracked secrets, large files, commit format, and unmerged branches |
| **PR Template** | `.github/pull_request_template.md` | Checklist for summary, change type, issue link, and testing |
| **Issue Forms** | `.github/ISSUE_TEMPLATE/*.yml` | Bug Report and Feature Request forms |
| **Code Owners** | `.github/CODEOWNERS` | Assigns reviewers for workflows, hooks, scripts, and docs |
| **CI Checks** | `.github/workflows/pr-checks.yml` | Runs `bash -n`, `shellcheck`, tests, secret filename scan, and PR commit checks |
| **Changelog Script** | `scripts/generate_changelog.sh` | Builds `CHANGELOG.md` from Git commit history and tags |
| **Workflow Tests** | `tests/test_workflow.sh` | Tests syntax, `repo_audit.sh`, `commit-msg`, and `pre-commit` secret blocking |
| **Docs** | `CONTRIBUTING.md`, `docs/*.md` | Branch protection steps and Git command reference |

---

## Project Structure

```text
git-github-devops-workflow/
├── .githooks/
│   ├── pre-commit                    # Local security & syntax check
│   └── commit-msg                    # Conventional Commits check
├── .github/
│   ├── ISSUE_TEMPLATE/
│   │   ├── bug_report.yml
│   │   └── feature_request.yml
│   ├── workflows/pr-checks.yml       # Automated PR checks (CI)
│   ├── CODEOWNERS
│   └── pull_request_template.md
├── docs/
│   ├── BRANCH_PROTECTION_GUIDE.md
│   └── GIT_WORKFLOW_CHEATSHEET.md
├── scripts/
│   ├── setup_hooks.sh                # Enables .githooks/
│   ├── repo_audit.sh                 # Live Git repository audit script
│   └── generate_changelog.sh         # Generates CHANGELOG.md from Git log
├── tests/test_workflow.sh            # Live tests for scripts & hooks
├── CHANGELOG.md
├── CONTRIBUTING.md
├── Makefile
└── README.md
```

---

## Quick Start

### On Linux / WSL / Git Bash
```bash
bash scripts/setup_hooks.sh
bash scripts/repo_audit.sh
bash tests/test_workflow.sh
bash scripts/generate_changelog.sh
```

### On Windows Command Prompt (`cmd`)
```cmd
"C:\Program Files\Git\bin\bash.exe" scripts/setup_hooks.sh
"C:\Program Files\Git\bin\bash.exe" scripts/repo_audit.sh
"C:\Program Files\Git\bin\bash.exe" tests/test_workflow.sh
```

Audit **any other** local Git repository too:
```bash
bash scripts/repo_audit.sh /path/to/another-repo
```

---

## License

MIT License. See [`LICENSE`](LICENSE).
