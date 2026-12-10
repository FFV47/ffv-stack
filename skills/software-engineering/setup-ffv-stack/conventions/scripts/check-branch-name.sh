#!/bin/sh
# Checks a branch name against Conventional Branch 1.1.0.
# https://conventionalbranch.org/
#
# Usage: scripts/check-branch-name.sh <branch>
#
# The pattern comes from https://conventionalbranch.org/enforce/ ("A hook with
# no dependencies"): the spec.json pattern, with `(?:` written as `(` so it runs
# under POSIX `grep -E`.

pattern='^(main|master|develop|(feature|feat|bugfix|fix|hotfix|release|chore|ai|copilot|cursor|claude|codex)/[a-z0-9]+(\.[a-z0-9]+)*(-[a-z0-9]+(\.[a-z0-9]+)*)*)$'

if [ $# -ne 1 ]; then
  echo "usage: $0 <branch>" >&2
  exit 2
fi

branch=$1

if ! printf '%s' "$branch" | grep -qE "$pattern"; then
  echo "Branch '$branch' does not follow Conventional Branch." >&2
  echo "Format: <type>/<description>, for example feature/add-login-page." >&2
  echo "Types: feature (feat), bugfix (fix), hotfix, release, chore, ai, claude, codex, copilot, cursor." >&2
  echo "See https://conventionalbranch.org/" >&2
  exit 1
fi
