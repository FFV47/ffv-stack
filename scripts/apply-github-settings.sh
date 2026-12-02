#!/usr/bin/env bash
set -euo pipefail

# Aplica no GitHub as regras de .github/rulesets/ e as opções de merge do repo.
# Requer `gh` autenticado com permissão de admin no repo. Pode ser rodado de
# novo: atualiza rulesets que já existem com o mesmo nome em vez de duplicar.
#
# Uso: scripts/apply-github-settings.sh [owner/repo]   (padrão: FFV47/ffv-stack)

REPO_SLUG="${1:-FFV47/ffv-stack}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

# Só squash merge, com o título do PR (validado no CI) como mensagem do commit.
gh api --method PATCH "repos/$REPO_SLUG" \
  -F allow_squash_merge=true \
  -F allow_merge_commit=false \
  -F allow_rebase_merge=false \
  -f squash_merge_commit_title=PR_TITLE \
  -f squash_merge_commit_message=PR_BODY \
  --silent
echo "merge: só squash, título = título do PR"

for file in "$ROOT"/.github/rulesets/*.json; do
  name="$(node -e 'console.log(JSON.parse(require("fs").readFileSync(process.argv[1])).name)' "$file")"
  id="$(gh api "repos/$REPO_SLUG/rulesets" --jq ".[] | select(.name == \"$name\") | .id")"
  if [ -n "$id" ]; then
    gh api --method PUT "repos/$REPO_SLUG/rulesets/$id" --input "$file" --silent
    echo "ruleset atualizado: $name"
  else
    gh api --method POST "repos/$REPO_SLUG/rulesets" --input "$file" --silent
    echo "ruleset criado: $name"
  fi
done
