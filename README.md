# ffv-stack

Minhas agent skills, instaláveis globalmente em vários agentes (Claude Code, Codex, Cursor, OpenCode e [outros](https://github.com/vercel-labs/skills/blob/main/docs/agents.md)) com o CLI [`skills`](https://github.com/vercel-labs/skills).

As skills atuais vêm de [mattpocock/skills](https://github.com/mattpocock/skills), sob licença MIT. Veja [THIRD-PARTY-NOTICES.md](./THIRD-PARTY-NOTICES.md).

## Instalação

Requer Node.js 22.20 ou mais recente.

```bash
npx skills@latest add FFV47/ffv-stack -g
```

O instalador pergunta quais skills e quais agentes usar. Para pular as perguntas:

```bash
# Todas as skills, só nos agentes escolhidos
npx skills@latest add FFV47/ffv-stack -g --skill '*' -a claude-code -a codex -y

# Uma skill
npx skills@latest add FFV47/ffv-stack -g --skill <nome>
```

`-g` instala em `~/.agents/skills/` e cria um symlink no diretório de cada agente escolhido. Sem `-g`, a instalação vai para o projeto atual.

## Atualização

```bash
npx skills@latest update -g
```

`update` não instala skills adicionadas ao repo depois do `add`. Para pegá-las também:

```bash
npx skills@latest update -g -y --discover
```

## Skills

### Software Engineering

**Invocadas pelo usuário**

- **[ask-about-skill-stack](./skills/software-engineering/ask-about-skill-stack/SKILL.md)**: Ask which skill or flow fits your situation. A router over the user-invoked skills in this repo.
- **[grill-with-docs](./skills/software-engineering/grill-with-docs/SKILL.md)**: Grilling session that also builds your project's domain model, sharpening terminology and updating `GLOSSARY.md` and ADRs inline.
- **[triage](./skills/software-engineering/triage/SKILL.md)**: Move issues through a state machine of triage roles.
- **[improve-codebase-architecture](./skills/software-engineering/improve-codebase-architecture/SKILL.md)**: Scan a codebase for deepening opportunities, present them as a visual HTML report, then grill through whichever one you pick.
- **[setup-ffv-stack](./skills/software-engineering/setup-ffv-stack/SKILL.md)**: Configure this repo for the engineering skills (issue tracker, triage labels, domain doc layout). Run once per repo.
- **[to-spec](./skills/software-engineering/to-spec/SKILL.md)**: Turn the current conversation into a spec and publish it to the issue tracker.
- **[to-tickets](./skills/software-engineering/to-tickets/SKILL.md)**: Break any plan, spec, or conversation into a set of tracer-bullet tickets, each declaring its blocking edges, whether as text in a local file or as native blocking links on a real tracker.
- **[implement](./skills/software-engineering/implement/SKILL.md)**: Build the work described by a spec or set of tickets, driving `/tdd` at pre-agreed seams and closing out with `/code-review` before committing.
- **[implement-spec](./skills/software-engineering/implement-spec/SKILL.md)**: Implement a whole spec on one integration branch. Works the tickets as a task graph, running implementer subagents across the ready frontier for maximum concurrency, then closes out with `/code-review`.
- **[wayfinder](./skills/software-engineering/wayfinder/SKILL.md)**: Plan a huge chunk of work (more than one agent session can hold) as a shared map of decision tickets on the issue tracker, resolved one at a time until the way to the destination is clear.
- **[retro](./skills/software-engineering/retro/SKILL.md)**: Suggest improvements to the coding agent's environment (navigation, automated checks, coding standards, steering files, tooling) after a session, most severe first.

**Invocadas pelo modelo**

- **[prototype](./skills/software-engineering/prototype/SKILL.md)**: Build a throwaway prototype to answer a design question: a single shareable HTML file for state/logic, or several toggleable UI variations.
- **[diagnosing-bugs](./skills/software-engineering/diagnosing-bugs/SKILL.md)**: Disciplined diagnosis loop for hard bugs and performance regressions: build a feedback loop that goes red on this bug → minimise → hypothesise → instrument → fix → regression-test.
- **[research](./skills/software-engineering/research/SKILL.md)**: Investigate a question against high-trust primary sources and capture the findings as a cited Markdown file in the repo, run as a background agent.
- **[tdd](./skills/software-engineering/tdd/SKILL.md)**: Test-driven development with a red-green-refactor loop. Builds features or fixes bugs one vertical slice at a time.
- **[domain-modeling](./skills/software-engineering/domain-modeling/SKILL.md)**: Actively build and sharpen a project's domain model by challenging terms, stress-testing with scenarios, and updating `GLOSSARY.md` and ADRs inline.
- **[codebase-design](./skills/software-engineering/codebase-design/SKILL.md)**: Shared discipline and vocabulary for designing deep modules: small interfaces, clean seams, testable through the interface.
- **[code-review](./skills/software-engineering/code-review/SKILL.md)**: Two-axis review of the diff since a fixed point: **Standards** (does it follow the repo's coding standards, plus a Fowler smell baseline?) and **Spec** (does it faithfully implement the originating issue/spec?), run as parallel sub-agents.
- **[pr](./skills/software-engineering/pr/SKILL.md)**: The shape a pull request body should take: a summary as the smallest visual that makes the change clear, before/after evidence that it works, and a merge-danger call (one-way or two-way door, plus blast radius).
- **[wizard](./skills/software-engineering/wizard/SKILL.md)**: Generate an interactive bash wizard that walks a human through steps only they can perform: provisioning infrastructure, setting up credentials or CI secrets, walking an unfamiliar third-party dashboard, or running a one-off migration or cutover.

### General

**Invocadas pelo usuário**

- **[grill-me](./skills/general/grill-me/SKILL.md)**: Get relentlessly interviewed about a plan or design until every branch of the design tree is resolved.
- **[handoff](./skills/general/handoff/SKILL.md)**: Compact the current conversation into a handoff document so another agent can continue the work.
- **[teach](./skills/general/teach/SKILL.md)**: Teach the user a new skill or concept over multiple sessions, using the current directory as a stateful teaching workspace.
- **[to-questionnaire](./skills/general/to-questionnaire/SKILL.md)**: Turn a decision you can't answer alone into a Markdown questionnaire for the one person who can (filled in async, or together over a meeting).
- **[wait-what](./skills/general/wait-what/SKILL.md)**: Fire this the moment a message doesn't land. The agent re-pitches it with the context you're missing, in plain English, using your `GLOSSARY.md` vocabulary.

**Invocadas pelo modelo**

- **[grilling](./skills/general/grilling/SKILL.md)**: Interview the user relentlessly about a plan, decision, or idea until every branch of the design tree is resolved.
- **[writing-for-agents](./skills/general/writing-for-agents/SKILL.md)**: Writing documents for agents: skills, AGENTS.md/CLAUDE.md, and any doc an agent reaches by a pointer.

## Desenvolvimento

Veja [AGENTS.md](./AGENTS.md) para o layout e as regras do repo, incluindo branches, commits e pull requests.

`main` só muda por pull request. Branches seguem a [Conventional Branch](https://conventionalbranch.org/) (`feature/add-skill-x`), e commits e títulos de PR seguem [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/) (`feat: add skill x`).

```bash
npm install
npm run hooks   # ativa os hooks de .githooks/ (uma vez por clone)
npm run check   # valida o frontmatter de todo SKILL.md
npm run list    # mostra o que o instalador enxerga neste checkout
```

Para testar uma skill local em todos os agentes antes de publicar:

```bash
npx skills@latest add . -g --skill <nome>
```
