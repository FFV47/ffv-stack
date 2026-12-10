# Installing the branch and commit conventions

Steps for Section D of `setup-ffv-stack`, run after the user said yes. The templates live in [conventions/](./conventions/). Layers depend on the remote: a GitHub remote gets all three (hooks, CI, rulesets); any other remote, or none, gets the hooks only.

## 1. Copy the templates

| Template | Target | Layer |
| --- | --- | --- |
| `conventions/githooks/pre-commit`, `commit-msg`, `pre-push` | `.githooks/` | hooks |
| `conventions/scripts/check-branch-name.sh` | `scripts/check-branch-name.sh` | hooks, CI |
| `conventions/scripts/check-commit-message.sh` | `scripts/check-commit-message.sh` | hooks, CI |
| `conventions/github/workflows/conventions.yml` | `.github/workflows/conventions.yml` | CI |
| `conventions/github/rulesets/protect-default-branch.json` | `.github/rulesets/protect-default-branch.json` | rulesets |
| `conventions/scripts/apply-github-settings.sh` | `scripts/apply-github-settings.sh` | rulesets |

Then:

- Set `default_branch=` in `.githooks/pre-commit` and `.githooks/pre-push` to the repo's default branch.
- `chmod +x` the three hooks and the scripts: the skill installer may not keep file modes.
- When a target already exists, show the user the diff and ask before replacing it.
- When the repo already checks commit messages with its own tool (commitlint, commitizen, gitlint), keep that tool: leave out `check-commit-message.sh`, and point the `commit-msg` hook and the CI "Commit messages" and "PR title" jobs at the existing tool.

The scripts need only `sh`, `git` and `awk`, so they run in any repo, whatever its language. `check-commit-message.sh` applies the error rules of commitlint's `@commitlint/config-conventional`; its header comment lists them.

## 2. Activate the hooks

Run `git config core.hooksPath .githooks`.

When exploration found a hooks manager (husky, lefthook, `pre-commit`, or another `core.hooksPath`), keep it: wire the three checks into it instead (branch name through `scripts/check-branch-name.sh`, the default-branch guards from the hook templates, commit message through `scripts/check-commit-message.sh "$1"`), and tell the user.

Done when all of these hold:

- `scripts/check-branch-name.sh feature/add-login` exits 0 and `scripts/check-branch-name.sh Feature/Bad` exits 1.
- `printf 'feat: add login\n' | scripts/check-commit-message.sh -` exits 0 and `printf 'Tweak readme\n' | scripts/check-commit-message.sh -` exits 1.
- `git config core.hooksPath` prints `.githooks`, or the hooks manager runs the checks.

## 3. Write the doc

Write `docs/agents/conventions.md` from [conventions.md](./conventions.md): replace `main` with the repo's default branch, and keep only the rows of the enforcement table for the layers you installed.

## 4. Hand off the commit

With the hooks active, the default branch rejects new commits. Tell the user the setup changes belong on a branch such as `chore/setup-ffv-stack`, merged through a PR. Commit and push only when they ask.

## 5. Apply the GitHub settings (GitHub only)

`scripts/apply-github-settings.sh` changes the repo on GitHub: squash merge only, with the PR title as the commit title, and a ruleset that blocks deleting and force-pushing the default branch and requires a PR with the "Branch name", "Commit messages" and "PR title" checks green. It has no bypass actors, so admins follow it too, and requires 0 approvals, so a solo maintainer can still merge.

Run it only after:

- the PR carrying `.github/workflows/conventions.yml` is merged into the default branch, so every new PR runs the required checks; and
- the user explicitly approves this run.

Until then, tell the user the command and stop. Before running it, ask whether any existing CI check should also be required, and add its name to `required_status_checks`.

Leave out a `branch_name_pattern` rule: GitHub offers it only on Enterprise Cloud and answers `422 Invalid rule` elsewhere. The required "Branch name" check covers it.

When GitHub refuses the ruleset (rulesets on private repos need a paid plan), report the error as is: the CI checks still run but nothing blocks a merge. Done when `gh api repos/<owner>/<repo>/rules/branches/<default-branch>` lists the `pull_request` and `required_status_checks` rules.
