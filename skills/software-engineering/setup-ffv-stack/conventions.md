# Branches, commits and pull requests

`main` only changes through pull requests merged with squash. Commit and push on a branch, never on `main`.

## Branches

Branch names follow [Conventional Branch 1.1.0](https://conventionalbranch.org/): `<type>/<description>`, lowercase, words joined by hyphens, dots only inside a version (`release/v1.2.0`).

- **Types**: `feature/` (or `feat/`), `bugfix/` (or `fix/`), `hotfix/`, `release/`, `chore/`. Examples: `feature/add-login-page`, `fix/broken-link`.
- **Branches you create on your own**, not at a person's direction, take your agent name as the type: `claude/`, `codex/`, `copilot/`, `cursor/`, or the neutral `ai/`.

The pattern lives only in `scripts/check-branch-name.sh`. Check a name with `scripts/check-branch-name.sh <branch>`.

## Commits

Commit messages follow [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/) with the rules of commitlint's `@commitlint/config-conventional`: `<type>[(scope)][!]: <description>`.

- **Types**: `build`, `chore`, `ci`, `docs`, `feat`, `fix`, `perf`, `refactor`, `revert`, `style`, `test`.
- **Description**: starts with a lowercase letter and ends without a period (`feat: add login page`).
- **Line length**: header, body and footer lines up to 100 characters; body lines with a URL and email trailers are exempt.
- **Breaking change**: `!` before the colon, or a `BREAKING CHANGE: <description>` footer.

The rules live only in `scripts/check-commit-message.sh`. Check a message with `printf '%s\n' "<message>" | scripts/check-commit-message.sh -`.

## Pull requests

The PR title follows the commit format, because squash merge turns it into the commit message on `main`.

## Where each rule is enforced

| Layer | What it checks | Files |
| --- | --- | --- |
| Local hooks (`git config core.hooksPath .githooks`, once per clone) | commit on `main`, branch name, commit message, push to `main` | `.githooks/` |
| CI on the PR | branch name, commit messages, PR title | `.github/workflows/conventions.yml` |
| GitHub rulesets | PR required for `main`, squash only, checks green | `.github/rulesets/`, applied by `scripts/apply-github-settings.sh` |

`git commit --no-verify` skips the hooks; the CI checks and rulesets still apply. GitHub accepts a push of a badly named branch (branch name rules exist only on GitHub Enterprise Cloud), but its PR cannot merge, because the "Branch name" check is required.
