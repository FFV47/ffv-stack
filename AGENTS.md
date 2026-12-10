# ffv-stack

Repositório de agent skills distribuído só pelo CLI [`skills`](https://github.com/vercel-labs/skills) (`npx skills add FFV47/ffv-stack`). Não há manifests de plugin (`.claude-plugin/`, Codex, Copilot, Gemini): não os adicione.

## Layout

Cada skill fica em `skills/<bucket>/<nome>/SKILL.md`. O instalador percorre `skills/` até três níveis e instala cada skill pelo `name`, sem o bucket. Buckets:

- `software-engineering/`: trabalho diário com código.
- `general/`: fluxo de trabalho diário fora do código.
- `drafts/`: rascunhos públicos. Toda skill aqui tem `metadata.internal: true` no frontmatter, o que a esconde do instalador. Para testar uma: `INSTALL_INTERNAL_SKILLS=1 npx skills@latest add . -g --skill <nome>`.

Arquivos de apoio de uma skill (referências, scripts, templates) ficam dentro da pasta dela, referenciados por caminho relativo no `SKILL.md`. O instalador copia a pasta inteira.

## Regras

- `name` no frontmatter é igual ao nome da pasta, tem até 64 caracteres e usa só `a-z`, `0-9` e hífens simples. `description` tem até 1024 caracteres e diz o que a skill faz e quando usá-la. Fonte: <https://agentskills.io/specification>.
- `name` é único no repo inteiro, não só no bucket. Evite também nomes de skills de terceiros já instaladas globalmente (por exemplo as de `mattpocock/skills`): instalar uma skill de mesmo nome sobrescreve a outra.
- Coloque entre aspas qualquer valor do frontmatter que contenha `: ` ou comece com um caractere indicador de YAML.
- Toda skill em `software-engineering/` ou `general/` aparece no `README.md` da raiz e no `README.md` do bucket, com o nome linkando para o `SKILL.md`. Skills em `drafts/` aparecem só no `README.md` do bucket delas.
- Rode `npm run check` depois de criar, renomear ou mover uma skill. O CI roda o mesmo check.

## Branches, commits e pull requests

`main` só muda por pull request com squash merge. Nunca faça commit nem push direto em `main`.

**Branches** seguem a [Conventional Branch 1.1.0](https://conventionalbranch.org/): `<tipo>/<descrição>`, em minúsculas, com hífens entre as palavras. Tipos: `feature/` (ou `feat/`), `bugfix/` (ou `fix/`), `hotfix/`, `release/`, `chore/`. Exemplos: `feature/add-skill-x`, `fix/broken-link`, `release/v1.2.0`. Quando você cria uma branch por conta própria, e não por indicação de uma pessoa, use o nome do agente como tipo: `claude/`, `codex/`, `copilot/`, `cursor/` ou o neutro `ai/`.

**Commits** seguem [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/), com as regras do `@commitlint/config-conventional`: `<tipo>[(escopo)][!]: <descrição>`. Tipos aceitos: `build`, `chore`, `ci`, `docs`, `feat`, `fix`, `perf`, `refactor`, `revert`, `style`, `test`. A descrição começa com letra minúscula e não termina em ponto. Mudança incompatível: `!` antes dos dois-pontos ou rodapé `BREAKING CHANGE: <descrição>`.

**Título do PR** segue o mesmo formato de commit, porque o squash merge o usa como mensagem do commit em `main`.

Onde cada regra é aplicada:

| Camada | O que checa | Arquivo |
| --- | --- | --- |
| Hooks locais (`npm run hooks`, uma vez por clone) | commit em `main`, nome da branch, mensagem de commit, push para `main` | `.githooks/` |
| CI no PR | nome da branch, mensagens de commit, título do PR | `.github/workflows/conventions.yml` |
| Rulesets do GitHub | PR obrigatório para `main`, só squash, checks verdes | `.github/rulesets/`, aplicados por `npm run github:apply` |

O GitHub não recusa push de branch com nome fora do padrão: a regra de ruleset para isso (`branch_name_pattern`) só existe no GitHub Enterprise Cloud. Uma branch assim pode chegar ao remoto, mas o PR dela não entra em `main`, porque o check "Branch name" é obrigatório.

A expressão de nome de branch vive só em `scripts/check-branch-name.sh`, e as regras de mensagem de commit só em `scripts/check-commit-message.sh`. Os dois usam só `sh` e `awk`, sem dependência de Node.
