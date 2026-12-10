#!/bin/sh
# Checks a commit message against Conventional Commits 1.0.0, with the rules
# of commitlint's @commitlint/config-conventional, using only sh and awk.
# https://www.conventionalcommits.org/en/v1.0.0/
#
# Usage: scripts/check-commit-message.sh <message-file>
#        printf '%s\n' "feat: add login" | scripts/check-commit-message.sh -
#
# Rules (same as config-conventional, errors only):
# - header `<type>[(scope)][!]: <subject>`, type in the list below;
# - header up to 100 characters, no leading or trailing whitespace;
# - subject does not start with an uppercase letter or end with a period;
# - body and footer lines up to 100 characters, except lines with a URL and
#   trailers with an email (`Signed-off-by: Name <a@b.c>`).
# Messages git writes itself (merge, revert, fixup!, squash!, amend!) pass.
# Lines starting with `#` and everything below the `>8` scissors line are
# ignored, as git strips them.

types='build chore ci docs feat fix perf refactor revert style test'
max=100

if [ $# -ne 1 ]; then
  echo "usage: $0 <message-file|->" >&2
  exit 2
fi

if [ "$1" = "-" ]; then
  input=$(cat)
else
  input=$(cat "$1") || exit 2
fi

printf '%s\n' "$input" | awk -v types="$types" -v max="$max" '
  { sub(/\r$/, "") }
  /^# -+ >8 -+$/ { exit }
  /^#/ { next }
  { lines[++n] = $0 }
  END {
    header = lines[1]
    if (header ~ /^(Merge |Merged |Auto-merged |Automatic merge)/ ||
        header ~ /^([Rr]evert|[Rr]eapply) / ||
        header ~ /^(amend|fixup|squash)!/) {
      exit 0
    }

    errors = 0
    split(types, list, " ")
    alternatives = ""
    for (i in list) alternatives = alternatives (alternatives == "" ? "" : "|") list[i]

    if (header ~ /^[ \t]+/ || header ~ /[ \t]+$/) {
      err("header must not start or end with whitespace")
    }
    if (header !~ ("^(" alternatives ")(\\(.*\\))?!?: .*[^ \t]")) {
      err("header must be <type>[(scope)][!]: <subject>, with type one of: " types)
    } else {
      subject = header
      sub("^(" alternatives ")(\\(.*\\))?!?: *", "", subject)
      if (substr(subject, 1, 1) ~ /[[:upper:]]/) {
        err("subject must not start with an uppercase letter")
      }
      if (subject ~ /\.$/ && subject !~ /\.\.\.$/) {
        err("subject must not end with a period")
      }
    }
    if (length(header) > max) {
      err("header must be at most " max " characters, found " length(header))
    }
    for (i = 2; i <= n; i++) {
      line = lines[i]
      if (length(line) <= max) continue
      if (line ~ /https?:\/\/[^ \t]/) continue
      if (line ~ /^[A-Za-z0-9_-]+:[ \t].*<[^<> \t@]+@[^<> \t@]+>[ \t]*$/) continue
      err("line " i " must be at most " max " characters, found " length(line))
    }

    if (errors > 0) {
      printf "Commit message does not follow Conventional Commits:\n  %s\n", header > "/dev/stderr"
      printf "%s", messages > "/dev/stderr"
      print "See https://www.conventionalcommits.org/en/v1.0.0/" > "/dev/stderr"
      exit 1
    }
  }
  function err(text) {
    errors++
    messages = messages "- " text "\n"
  }
'
