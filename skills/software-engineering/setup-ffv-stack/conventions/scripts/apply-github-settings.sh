#!/usr/bin/env bash
set -euo pipefail

# Applies the rulesets in .github/rulesets/ and the repo's merge options on
# GitHub. Needs `gh` authenticated with admin rights on the repo. Safe to rerun:
# a ruleset that already exists under the same name is updated, not duplicated.
#
# Usage: scripts/apply-github-settings.sh [owner/repo]   (default: this clone's GitHub repo)

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REPO_SLUG="${1:-$(cd "$ROOT" && gh repo view --json nameWithOwner --jq .nameWithOwner)}"

# Squash merge only, with the PR title (checked in CI) as the commit message.
gh api --method PATCH "repos/$REPO_SLUG" \
  -F allow_squash_merge=true \
  -F allow_merge_commit=false \
  -F allow_rebase_merge=false \
  -f squash_merge_commit_title=PR_TITLE \
  -f squash_merge_commit_message=PR_BODY \
  --silent
echo "merge: squash only, commit title = PR title"

for file in "$ROOT"/.github/rulesets/*.json; do
  # The top-level "name" is the first line indented by two spaces.
  name="$(sed -n 's/^  "name": *"\([^"]*\)".*/\1/p' "$file" | head -n 1)"
  if [ -z "$name" ]; then
    echo "no top-level \"name\" in $file" >&2
    exit 1
  fi
  id="$(gh api "repos/$REPO_SLUG/rulesets" --jq ".[] | select(.name == \"$name\") | .id")"
  if [ -n "$id" ]; then
    gh api --method PUT "repos/$REPO_SLUG/rulesets/$id" --input "$file" --silent
    echo "ruleset updated: $name"
  else
    gh api --method POST "repos/$REPO_SLUG/rulesets" --input "$file" --silent
    echo "ruleset created: $name"
  fi
done
