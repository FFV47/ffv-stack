#!/bin/sh
# Valida um nome de branch contra a Conventional Branch 1.1.0.
# https://conventionalbranch.org/
#
# Uso: scripts/check-branch-name.sh <branch>
#
# A expressão é a de https://conventionalbranch.org/enforce/ ("A hook with no
# dependencies"): a mesma do spec.json, com `(?:` escrito como `(` para rodar
# em `grep -E` POSIX.

pattern='^(main|master|develop|(feature|feat|bugfix|fix|hotfix|release|chore|ai|copilot|cursor|claude|codex)/[a-z0-9]+(\.[a-z0-9]+)*(-[a-z0-9]+(\.[a-z0-9]+)*)*)$'

if [ $# -ne 1 ]; then
  echo "uso: $0 <branch>" >&2
  exit 2
fi

branch=$1

if ! printf '%s' "$branch" | grep -qE "$pattern"; then
  echo "Branch '$branch' não segue a Conventional Branch." >&2
  echo "Formato: <tipo>/<descrição>, por exemplo feature/add-login-page." >&2
  echo "Tipos: feature (feat), bugfix (fix), hotfix, release, chore, ai, claude, codex, copilot, cursor." >&2
  echo "Veja https://conventionalbranch.org/" >&2
  exit 1
fi
