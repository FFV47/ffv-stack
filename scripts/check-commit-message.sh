#!/bin/sh
# Valida uma mensagem de commit contra Conventional Commits 1.0.0, com as
# regras do @commitlint/config-conventional, usando só sh e awk.
# https://www.conventionalcommits.org/en/v1.0.0/
#
# Uso: scripts/check-commit-message.sh <arquivo-da-mensagem>
#      printf '%s\n' "feat: add login" | scripts/check-commit-message.sh -
#
# Regras (as de erro do config-conventional):
# - cabeçalho `<tipo>[(escopo)][!]: <descrição>`, com tipo da lista abaixo;
# - cabeçalho com até 100 caracteres, sem espaço no início ou no fim;
# - descrição não começa com letra maiúscula nem termina em ponto;
# - linhas do corpo e do rodapé com até 100 caracteres, exceto linhas com URL
#   e trailers com e-mail (`Signed-off-by: Nome <a@b.c>`).
# Mensagens que o próprio git gera (merge, revert, fixup!, squash!, amend!)
# passam. Linhas que começam com `#` e tudo abaixo da linha de tesoura `>8`
# são ignorados, como o git faz.

types='build chore ci docs feat fix perf refactor revert style test'
max=100

if [ $# -ne 1 ]; then
  echo "uso: $0 <arquivo-da-mensagem|->" >&2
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
      err("o cabeçalho não pode começar nem terminar com espaço")
    }
    if (header !~ ("^(" alternatives ")(\\(.*\\))?!?: .*[^ \t]")) {
      err("o cabeçalho deve ser <tipo>[(escopo)][!]: <descrição>, com tipo entre: " types)
    } else {
      subject = header
      sub("^(" alternatives ")(\\(.*\\))?!?: *", "", subject)
      if (substr(subject, 1, 1) ~ /[[:upper:]]/) {
        err("a descrição não pode começar com letra maiúscula")
      }
      if (subject ~ /\.$/ && subject !~ /\.\.\.$/) {
        err("a descrição não pode terminar em ponto")
      }
    }
    if (length(header) > max) {
      err("o cabeçalho deve ter até " max " caracteres, tem " length(header))
    }
    for (i = 2; i <= n; i++) {
      line = lines[i]
      if (length(line) <= max) continue
      if (line ~ /https?:\/\/[^ \t]/) continue
      if (line ~ /^[A-Za-z0-9_-]+:[ \t].*<[^<> \t@]+@[^<> \t@]+>[ \t]*$/) continue
      err("a linha " i " deve ter até " max " caracteres, tem " length(line))
    }

    if (errors > 0) {
      printf "Mensagem de commit fora da Conventional Commits:\n  %s\n", header > "/dev/stderr"
      printf "%s", messages > "/dev/stderr"
      print "Veja https://www.conventionalcommits.org/en/v1.0.0/" > "/dev/stderr"
      exit 1
    }
  }
  function err(text) {
    errors++
    messages = messages "- " text "\n"
  }
'
