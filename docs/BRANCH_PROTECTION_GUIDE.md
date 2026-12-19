# GitHub Branch Protection Setup Guide

Follow these steps once you push this repository to GitHub to protect your `main` branch just like a real engineering team.

## Step 1: Open Repository Settings
1. Go to your repository on GitHub.
2. Click **Settings** (top tab) → **Branches** (left menu) → **Add branch ruleset** (or **Add classic branch protection rule**).

## Step 2: Configure Rule for `main`
- **Branch name pattern:** `main`
- Enable **Require a pull request before merging**
  - Required approvals: `1` (or `0` when practicing solo)
  - Enable **Dismiss stale pull request approvals when new commits are pushed**
  - Enable **Require review from Code Owners** (reads `.github/CODEOWNERS`)
- Enable **Require status checks to pass before merging**
  - Select: `Lint & Automated Tests`
  - Select: `Basic Secret Scan`
  - Select: `Verify Commit Messages (PR)`
- Enable **Require conversation resolution before merging**
- Keep **Do not allow bypassing the above settings** checked when working in teams
- Disable **Force pushes** and **Deletions**

## Step 3: Verify It Works
Try creating a branch, pushing a change, and opening a Pull Request:
```bash
git checkout -b feat/test-workflow
echo "# Test note" >> docs/demo.md
git add docs/demo.md
git commit -m "docs: verify PR template and CI checks"
git push -u origin feat/test-workflow
```
Open GitHub → you will see your **PR template**, **Issue templates**, and **automated CI checks** running automatically!
