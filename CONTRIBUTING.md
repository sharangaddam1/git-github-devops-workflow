# Contributing Guide

Thanks for contributing! This repository follows a clean, production-ready Git & GitHub workflow.

## 1. First-Time Setup
Enable the shared Git hooks so your commits are automatically validated:
```bash
bash scripts/setup_hooks.sh
```

## 2. Branch Naming Convention
- `feat/<short-name>` — New feature (e.g., `feat/secret-scanner`)
- `fix/<short-name>` — Bug fix (e.g., `fix/hook-whitespace`)
- `docs/<short-name>` — Documentation updates
- `ci/<short-name>` — GitHub Actions workflow changes
- `chore/<short-name>` — Maintenance & cleanup

## 3. Commit Message Format (Conventional Commits)
Format: `<type>(optional-scope): <short description>`

Valid types: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`, `ci`, `perf`, `build`.

Examples:
- `feat: add automated changelog script`
- `fix(hooks): reject .env files before commit`
- `docs: add branch protection checklist`

## 4. Pull Request Process
1. Never push directly to `main`—always open a Pull Request.
2. Fill out the PR template checklist completely.
3. Ensure all GitHub Actions checks (`Lint & Automated Tests`, `Basic Secret Scan`, `Verify Commit Messages`) pass.
4. Keep PRs focused and small (ideally one logical change per PR).
5. Squash-and-merge or rebase cleanly after review.
