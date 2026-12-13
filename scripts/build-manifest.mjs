#!/usr/bin/env node
/**
 * Genera manifest.json y search-index.json a partir de la carpeta bootcamps/.
 * No tiene dependencias externas: solo Node.js >= 20.
 */

import { promises as fs } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const BOOTCAMPS_DIR = path.join(ROOT, 'bootcamps');
const SITE_FILE = path.join(ROOT, 'site.json');
const MANIFEST_FILE = path.join(ROOT, 'manifest.json');
const SEARCH_FILE = path.join(ROOT, 'search-index.json');
const MARKDOWN_EXTENSIONS = new Set(['.md', '.markdown']);
const COLORS = ['#61dafb', '#10b981', '#2496ed', '#8b5cf6', '#f59e0b', '#ef4444', '#ec4899', '#14b8a6'];
const WORDS_PER_MINUTE = 190;

const DEFAULT_SITE = {
  title: 'MyBootcamps',
  tagline: 'Mi biblioteca de aprendizaje',
  description: 'Bootcamps generados con IA, organizados para aprender a mi ritmo.',
  author: '',
  repo: '',
};

const collator = new Intl.Collator('es', { numeric: true, sensitivity: 'base' });

/* --------------------------------------------------------------------------
   Utilidades de texto
   -------------------------------------------------------------------------- */

function parseFrontmatter(raw) {
  const match = String(raw).match(/^---\r?\n([\s\S]*?)\r?\n---(?:\r?\n|$)/);
  if (!match) return { meta: {}, body: String(raw) };

  const meta = {};
  for (const line of match[1].split(/\r?\n/)) {
    if (!line.trim() || line.trimStart().startsWith('#')) continue;
    const separator = line.indexOf(':');
    if (separator < 0) continue;

    const key = line.slice(0, separator).trim();
    let value = line.slice(separator + 1).trim();
    if (!key) continue;

    if (
      (value.startsWith('"') && value.endsWith('"')) ||
      (value.startsWith("'") && value.endsWith("'"))
    ) {
      value = value.slice(1, -1);
    }

    if (value.startsWith('[') && value.endsWith(']')) {
      value = value
        .slice(1, -1)
        .split(',')
        .map((item) => item.trim().replace(/^["']|["']$/g, ''))
        .filter(Boolean);
    } else if (value === 'true') {
      value = true;
    } else if (value === 'false') {
      value = false;
    } else if (/^-?\d+(?:\.\d+)?$/.test(value)) {
      value = Number(value);
    }

    meta[key] = value;
  }

  return { meta, body: raw.slice(match[0].length) };
}

function stripInlineMarkdown(value) {
  return String(value || '')
    .replace(/!\[[^\]]*\]\([^)]*\)/g, '')
    .replace(/\[([^\]]+)\]\([^)]*\)/g, '$1')
    .replace(/<[^>]+>/g, '')
    .replace(/[`*_~]/g, '')
    .replace(/\s+/g, ' ')
    .trim();
}

function extractH1(body) {
  const match = String(body).match(/^\s{0,3}#\s+(.+?)\s*#*\s*$/m);
  return match ? stripInlineMarkdown(match[1]) : '';
}

function extractHeadings(body) {
  const headings = [];
  const regex = /^\s{0,3}(#{2,4})\s+(.+?)\s*#*\s*$/gm;
  let match;
  while ((match = regex.exec(body))) {
    const text = stripInlineMarkdown(match[2]);
    if (text) headings.push(text);
  }
  return headings;
}

function markdownToPlainText(body) {
  return String(body)
    .replace(/^---\r?\n[\s\S]*?\r?\n---(?:\r?\n|$)/, '')
    .replace(/```[\s\S]*?```/g, ' ')
    .replace(/~~~[\s\S]*?~~~/g, ' ')
    .replace(/<!--[\s\S]*?-->/g, ' ')
    .replace(/!\[[^\]]*\]\([^)]*\)/g, ' ')
    .replace(/\[([^\]]+)\]\([^)]*\)/g, '$1')
    .replace(/<[^>]+>/g, ' ')
    .replace(/^\s{0,3}#{1,6}\s+/gm, '')
    .replace(/^\s*>\s?/gm, '')
    .replace(/^\s*[-*+]\s+/gm, '')
    .replace(/^\s*\d+[.)]\s+/gm, '')
    .replace(/^\s*\|.*\|\s*$/gm, (line) => line.replace(/\|/g, ' '))
    .replace(/^\s*[-:| ]+\s*$/gm, ' ')
    .replace(/[`*_~]/g, '')
    .replace(/\s+/g, ' ')
    .trim();
}

function firstParagraph(body) {
  const blocks = String(body).split(/\r?\n\s*\r?\n/);
  for (const block of blocks) {
    const value = block.trim();
    if (!value) continue;
    if (
      value.startsWith('#') ||
      value.startsWith('```') ||
      value.startsWith('~~~') ||
      value.startsWith('|') ||
      value.startsWith('>') ||
      value.startsWith('<') ||
      value.startsWith('![') ||
      /^[-*+]\s/.test(value) ||
      /^\d+[.)]\s/.test(value)
    ) {
      continue;
    }
    const text = stripInlineMarkdown(value);
    if (text) return truncate(text, 190);
  }
  return '';
}

function truncate(value, maxLength) {
  const text = String(value).trim();
  if (text.length <= maxLength) return text;
  const cut = text.slice(0, maxLength);
  const lastSpace = cut.lastIndexOf(' ');
  return `${(lastSpace > maxLength * 0.6 ? cut.slice(0, lastSpace) : cut).trim()}…`;
}

const ACCENTED_SUFFIXES = new Map([
  ['cion', 'ción'],
  ['sion', 'sión'],
]);

const ACRONYMS = new Map([
  ['api', 'API'],
  ['cd', 'CD'],
  ['ci', 'CI'],
  ['cli', 'CLI'],
  ['css', 'CSS'],
  ['devops', 'DevOps'],
  ['html', 'HTML'],
  ['http', 'HTTP'],
  ['js', 'JS'],
  ['json', 'JSON'],
  ['ml', 'ML'],
  ['sql', 'SQL'],
  ['ui', 'UI'],
  ['ux', 'UX'],
]);

function restoreAccents(word) {
  for (const [plain, accented] of ACCENTED_SUFFIXES) {
    if (word.toLowerCase().endsWith(plain)) {
      return `${word.slice(0, -plain.length)}${accented}`;
    }
  }
  return word;
}

function humanizeName(raw) {
  let value = String(raw)
    .replace(/\.(md|markdown)$/i, '')
    .replace(/^(\d+)[\s._-]+/, '')
    .replace(/[-_]+/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
  if (!value) value = String(raw).replace(/\.(md|markdown)$/i, '');
  return value
    .split(' ')
    .map((word, index) => {
      const acronym = ACRONYMS.get(word.toLowerCase());
      if (acronym) return acronym;
      const accented = restoreAccents(word);
      if (index === 0) return accented.charAt(0).toUpperCase() + accented.slice(1);
      return accented;
    })
    .join(' ');
}

function slugify(value) {
  const slug = String(value)
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');
  return slug || 'bootcamp';
}

function leadingNumber(value) {
  const match = String(value).match(/^(\d+)/);
  return match ? Number(match[1]) : Number.POSITIVE_INFINITY;
}

function normalizeOrder(value) {
  const number = Number(value);
  return Number.isFinite(number) ? number : Number.POSITIVE_INFINITY;
}

function normalizeTags(value) {
  if (Array.isArray(value)) {
    return value.map((item) => String(item).trim()).filter(Boolean).slice(0, 8);
  }
  if (typeof value === 'string') {
    return value.split(',').map((item) => item.trim()).filter(Boolean).slice(0, 8);
  }
  return [];
}

function isColor(value) {
  return typeof value === 'string' && /^#(?:[0-9a-f]{3}|[0-9a-f]{6}|[0-9a-f]{8})$/i.test(value);
}

function readingMinutes(words) {
  return Math.max(1, Math.round(words / WORDS_PER_MINUTE));
}

function formatBytes(bytes) {
  if (bytes < 1024) return `${bytes} B`;
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} KB`;
  return `${(bytes / (1024 * 1024)).toFixed(2)} MB`;
}

function sortByName(a, b) {
  return collator.compare(a, b);
}

function sortNodes(a, b) {
  if (a.sortOrder !== b.sortOrder) return a.sortOrder - b.sortOrder;
  return sortByName(a.rawName, b.rawName);
}

async function pathExists(target) {
  try {
    await fs.access(target);
    return true;
  } catch {
    return false;
  }
}

async function readJson(target, fallback = {}) {
  try {
    return JSON.parse(await fs.readFile(target, 'utf8'));
  } catch (error) {
    if (error.code !== 'ENOENT') {
      console.warn(`  ! No se pudo leer ${path.relative(ROOT, target)}: ${error.message}`);
    }
    return fallback;
  }
}

/* --------------------------------------------------------------------------
   Recolección de lecciones
   -------------------------------------------------------------------------- */

async function collectTree(directory, relativeDirectory = '', folderLabels = []) {
  let entries;
  try {
    entries = await fs.readdir(directory, { withFileTypes: true });
  } catch {
    return [];
  }

  const nodes = [];
  const sortedEntries = entries.sort((a, b) => sortByName(a.name, b.name));

  for (const entry of sortedEntries) {
    if (entry.name.startsWith('.') || entry.name.startsWith('_')) continue;

    const absolute = path.join(directory, entry.name);
    const relative = relativeDirectory
      ? `${relativeDirectory}/${entry.name}`
      : entry.name;

    if (entry.isDirectory()) {
      const childNodes = await collectTree(absolute, relative, [
        ...folderLabels,
        humanizeName(entry.name),
      ]);
      if (!childNodes.length) continue;

      const node = {
        type: 'folder',
        rawName: entry.name,
        name: humanizeName(entry.name),
        path: relative.split(path.sep).join('/'),
        sortOrder: leadingNumber(entry.name),
        children: childNodes,
      };
      nodes.push(node);
      continue;
    }

    if (!entry.isFile()) continue;
    if (!MARKDOWN_EXTENSIONS.has(path.extname(entry.name).toLowerCase())) continue;
    if (!relativeDirectory && /^readme\.md$/i.test(entry.name)) continue;

    const raw = await fs.readFile(absolute, 'utf8');
    const { meta, body } = parseFrontmatter(raw);
    if (meta.draft === true || meta.draft === 'true') continue;

    const title =
      (typeof meta.title === 'string' && meta.title.trim()) ||
      extractH1(body) ||
      humanizeName(entry.name);
    const plainText = markdownToPlainText(body);
    const words = plainText ? plainText.split(/\s+/).filter(Boolean).length : 0;

    nodes.push({
      type: 'file',
      rawName: entry.name,
      title,
      path: relative.split(path.sep).join('/'),
      sortOrder: meta.order !== undefined ? normalizeOrder(meta.order) : leadingNumber(entry.name),
      minutes: readingMinutes(words),
      words,
      headings: extractHeadings(body),
      searchText: truncate(plainText, 60000),
      folderLabel: folderLabels.join(' / '),
    });
  }

  return nodes.sort(sortNodes);
}

function decorateTree(nodes) {
  let count = 0;
  let minutes = 0;
  let words = 0;

  for (const node of nodes) {
    if (node.type === 'folder') {
      const stats = decorateTree(node.children);
      node.count = stats.count;
      node.minutes = stats.minutes;
      node.words = stats.words;
      count += stats.count;
      minutes += stats.minutes;
      words += stats.words;
    } else {
      count += 1;
      minutes += node.minutes;
      words += node.words;
    }
  }

  // Los campos internos no viajan al manifest final.
  return { count, minutes, words };
}

function flattenFiles(nodes) {
  const files = [];
  for (const node of nodes) {
    if (node.type === 'folder') {
      files.push(...flattenFiles(node.children));
    } else {
      files.push(node);
    }
  }
  return files;
}

function publicTree(nodes) {
  return nodes.map((node) => {
    if (node.type === 'folder') {
      return {
        type: 'folder',
        name: node.name,
        path: node.path,
        count: node.count,
        minutes: node.minutes,
        children: publicTree(node.children),
      };
    }
    return {
      type: 'file',
      title: node.title,
      path: node.path,
      minutes: node.minutes,
      words: node.words,
    };
  });
}

/* --------------------------------------------------------------------------
   Procesamiento de bootcamps
   -------------------------------------------------------------------------- */

async function processBootcamp(directory, name, index, usedSlugs, siteTitle) {
  const absolute = path.join(directory, name);
  const config = await readJson(path.join(absolute, 'bootcamp.json'), {});

  const entries = await fs.readdir(absolute, { withFileTypes: true });
  const readmeEntry = entries.find(
    (entry) => entry.isFile() && /^readme\.md$/i.test(entry.name),
  );

  let readmeMeta = {};
  let readmeBody = '';
  let readmeName = '';
  if (readmeEntry) {
    readmeName = readmeEntry.name;
    const raw = await fs.readFile(path.join(absolute, readmeName), 'utf8');
    const parsed = parseFrontmatter(raw);
    readmeMeta = parsed.meta;
    readmeBody = parsed.body;
  }

  const merged = { ...readmeMeta, ...config };
  const title =
    (typeof merged.title === 'string' && merged.title.trim()) ||
    extractH1(readmeBody) ||
    humanizeName(name);
  const description =
    (typeof merged.description === 'string' && merged.description.trim()) ||
    firstParagraph(readmeBody) ||
    `Un bootcamp sobre ${title.toLowerCase()}.`;
  const icon =
    typeof merged.icon === 'string' && merged.icon.trim()
      ? merged.icon.trim().slice(0, 16)
      : '📘';
  const color = isColor(merged.color) ? merged.color : COLORS[index % COLORS.length];
  const tags = normalizeTags(merged.tags);
  const order = normalizeOrder(merged.order);

  let baseSlug = slugify(merged.slug || name);
  let slug = baseSlug;
  let suffix = 2;
  while (usedSlugs.has(slug)) {
    slug = `${baseSlug}-${suffix}`;
    suffix += 1;
  }
  usedSlugs.add(slug);

  const tree = await collectTree(absolute);
  const stats = decorateTree(tree);
  const files = flattenFiles(tree);

  const readmeTitle =
    (typeof readmeMeta.title === 'string' && readmeMeta.title.trim()) ||
    extractH1(readmeBody) ||
    'Presentación';

  const searchEntries = [];
  if (readmeName) {
    const plain = markdownToPlainText(readmeBody);
    searchEntries.push({
      b: slug,
      bc: title,
      f: 'Presentación',
      p: readmeName,
      t: readmeTitle,
      h: extractHeadings(readmeBody).slice(0, 40),
      x: truncate(plain, 60000),
      readme: true,
    });
  }

  for (const file of files) {
    searchEntries.push({
      b: slug,
      bc: title,
      f: file.folderLabel || 'General',
      p: file.path,
      t: file.title,
      h: file.headings.slice(0, 40),
      x: file.searchText,
    });
  }

  const bootcamp = {
    slug,
    dir: name,
    title,
    description,
    icon,
    color,
    tags,
    order,
    readme: readmeName || null,
    readmeTitle,
    lessonCount: stats.count,
    minutes: stats.minutes,
    words: stats.words,
    tree: publicTree(tree),
  };

  console.log(
    `  · ${title} — ${stats.count} ${stats.count === 1 ? 'lección' : 'lecciones'} · ${stats.minutes} min`,
  );

  return { bootcamp, searchEntries };
}

/* --------------------------------------------------------------------------
   Build principal
   -------------------------------------------------------------------------- */

export async function buildManifest({ quiet = false } = {}) {
  const startedAt = Date.now();

  await fs.mkdir(BOOTCAMPS_DIR, { recursive: true });

  let siteConfig = {};
  try {
    siteConfig = JSON.parse(await fs.readFile(SITE_FILE, 'utf8'));
  } catch (error) {
    if (error.code !== 'ENOENT') {
      console.warn(`! site.json inválido (${error.message}); se usan valores por defecto.`);
    }
  }

  const site = {
    ...DEFAULT_SITE,
    ...Object.fromEntries(
      Object.entries(siteConfig).filter(([, value]) => typeof value === 'string'),
    ),
  };
  site.title = site.title.trim() || DEFAULT_SITE.title;
  site.repo = /^https?:\/\//i.test(site.repo) ? site.repo.trim() : '';

  const entries = await fs.readdir(BOOTCAMPS_DIR, { withFileTypes: true }).catch(() => []);
  const bootcampDirectories = entries
    .filter(
      (entry) =>
        entry.isDirectory() &&
        !entry.name.startsWith('.') &&
        !entry.name.startsWith('_'),
    )
    .sort((a, b) => sortByName(a.name, b.name));

  if (!quiet) console.log(`\n${site.title} · generando índice de contenido\n`);

  const usedSlugs = new Set();
  const bootcamps = [];
  const searchEntries = [];
  const drafts = [];

  for (const [index, entry] of bootcampDirectories.entries()) {
    const result = await processBootcamp(
      BOOTCAMPS_DIR,
      entry.name,
      index,
      usedSlugs,
      site.title,
    );

    if (!result) {
      drafts.push(entry.name);
      continue;
    }

    bootcamps.push(result.bootcamp);
    searchEntries.push(...result.searchEntries);
  }

  bootcamps.sort((a, b) => {
    if (a.order !== b.order) return a.order - b.order;
    return sortByName(a.title, b.title);
  });

  const generatedAt = new Date().toISOString();
  const manifest = {
    version: 1,
    generatedAt,
    site,
    bootcamps,
  };

  const searchIndex = {
    version: 1,
    generatedAt,
    entries: searchEntries,
  };

  await fs.writeFile(MANIFEST_FILE, `${JSON.stringify(manifest, null, 2)}\n`, 'utf8');
  await fs.writeFile(SEARCH_FILE, `${JSON.stringify(searchIndex)}\n`, 'utf8');

  const manifestSize = (await fs.stat(MANIFEST_FILE)).size;
  const searchSize = (await fs.stat(SEARCH_FILE)).size;
  const lessonCount = bootcamps.reduce((total, item) => total + item.lessonCount, 0);
  const minutes = bootcamps.reduce((total, item) => total + item.minutes, 0);

  if (!quiet) {
    console.log(
      `\n✓ ${bootcamps.length} bootcamp${bootcamps.length === 1 ? '' : 's'} · ${lessonCount} lecciones · ${minutes} min de lectura`,
    );
    console.log(`✓ manifest.json (${formatBytes(manifestSize)})`);
    console.log(`✓ search-index.json (${formatBytes(searchSize)})`);
    console.log(`  listo en ${Date.now() - startedAt} ms\n`);
  }

  return { manifest, bootcamps, lessonCount, minutes };
}

const isDirectRun =
  process.argv[1] &&
  path.resolve(process.argv[1]) === path.resolve(fileURLToPath(import.meta.url));

if (isDirectRun) {
  buildManifest().catch((error) => {
    console.error('\nNo se pudo generar el manifiesto:\n', error);
    process.exitCode = 1;
  });
}
