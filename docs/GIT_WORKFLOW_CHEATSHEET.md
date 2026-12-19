# Git & GitHub Daily Workflow Cheat Sheet

## 1. Standard Feature Branch Flow
```bash
# Always start from the latest main
git checkout main
git pull origin main

# Create a descriptive branch
git checkout -b feat/add-disk-check

# Stage & commit (Conventional Commits enforced by hook)
git status
git add scripts/app.sh
git commit -m "feat: add disk check subcommand"

# Push branch and open a Pull Request on GitHub
git push -u origin feat/add-disk-check
```

## 2. Everyday Rescue Commands
| Situation | Command |
| :--- | :--- |
| Save unfinished work temporarily | `git stash push -m "wip"` |
| Restore stashed work | `git stash pop` |
| Unstage a file (keep edits) | `git restore --staged <file>` |
| View clean commit graph | `git log --oneline --graph --decorate --all` |
| Fix last commit message | `git commit --amend -m "fix: correct message"` |
| Update branch cleanly with main | `git fetch origin && git rebase origin/main` |
| Undo a pushed commit safely | `git revert <commit-hash>` |

## 3. Releases & Tags (Semantic Versioning)
```bash
git checkout main
git pull origin main
git tag -a v1.1.0 -m "Release v1.1.0: add secret scanner hook"
git push origin v1.1.0
bash scripts/generate_changelog.sh
```
