// Valida todo SKILL.md em skills/ com o parser `yaml`, o mesmo que o
// instalador `skills` (vercel-labs/skills) usa. Uma skill que o instalador
// ignoraria, ou que colidiria com outra ao ser instalada, falha aqui primeiro.
//
// Regras de `name` e `description`: https://agentskills.io/specification
import { readFileSync, readdirSync, existsSync } from "node:fs";
import { basename, dirname, join, relative, sep } from "node:path";
import { parseDocument } from "yaml";

const root = new URL("..", import.meta.url).pathname;
const skillsDir = join(root, "skills");

// Pastas de primeiro nível aceitas em skills/. `drafts` fica oculta do
// instalador via `metadata.internal: true`.
const BUCKETS = ["software-engineering", "general", "drafts"];
const INTERNAL_BUCKET = "drafts";
const NAME_PATTERN = /^[a-z0-9]+(-[a-z0-9]+)*$/;

function* skillFiles(dir) {
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    const path = join(dir, entry.name);
    if (entry.isDirectory()) yield* skillFiles(path);
    else if (entry.name === "SKILL.md") yield path;
  }
}

function isInternal(metadata) {
  const value = metadata?.internal;
  return value === true || value === "true" || value === "1";
}

const failures = [];
const seen = new Map();
let count = 0;

for (const file of existsSync(skillsDir) ? skillFiles(skillsDir) : []) {
  count++;
  const where = relative(root, file);
  const parts = relative(skillsDir, file).split(sep);

  // Layout esperado: skills/<bucket>/<nome>/SKILL.md
  if (parts.length !== 3 || !BUCKETS.includes(parts[0])) {
    failures.push(
      `${where}: fora do layout skills/<bucket>/<nome>/SKILL.md (buckets: ${BUCKETS.join(", ")})`,
    );
    continue;
  }
  const bucket = parts[0];
  const dirName = basename(dirname(file));

  const match = readFileSync(file, "utf8").match(/^﻿?---\r?\n([\s\S]*?)\r?\n---/);
  if (!match) {
    failures.push(`${where}: sem bloco de frontmatter`);
    continue;
  }
  const doc = parseDocument(match[1], { strict: true, uniqueKeys: true });
  if (doc.errors.length > 0) {
    failures.push(`${where}: ${doc.errors[0].message.split("\n")[0]}`);
    continue;
  }
  const data = doc.toJS() ?? {};

  const { name, description } = data;
  if (typeof name !== "string" || name.trim() === "") {
    failures.push(`${where}: \`name\` ausente`);
  } else {
    if (name.length > 64 || !NAME_PATTERN.test(name)) {
      failures.push(
        `${where}: \`name\` "${name}" deve ter até 64 caracteres, só a-z, 0-9 e hífens simples, sem hífen no início ou no fim`,
      );
    }
    if (name !== dirName) {
      failures.push(`${where}: \`name\` "${name}" difere da pasta "${dirName}"`);
    }
    if (seen.has(name)) {
      failures.push(`${where}: \`name\` "${name}" repetido (também em ${seen.get(name)})`);
    } else {
      seen.set(name, where);
    }
  }

  if (typeof description !== "string" || description.trim() === "") {
    failures.push(`${where}: \`description\` ausente`);
  } else if (description.length > 1024) {
    failures.push(`${where}: \`description\` passa de 1024 caracteres (${description.length})`);
  }

  const internal = isInternal(data.metadata);
  if (bucket === INTERNAL_BUCKET && !internal) {
    failures.push(`${where}: skills em ${INTERNAL_BUCKET}/ precisam de \`metadata.internal: true\``);
  }
  if (bucket !== INTERNAL_BUCKET && internal) {
    failures.push(`${where}: \`metadata.internal\` só é permitido em ${INTERNAL_BUCKET}/`);
  }
}

if (failures.length > 0) {
  console.error(failures.join("\n"));
  console.error(
    `\n${failures.length} erro(s) em SKILL.md. Coloque entre aspas qualquer valor que contenha ": " ou comece com um caractere indicador de YAML.`,
  );
  process.exit(1);
}
console.log(`${count} SKILL.md válido(s).`);
