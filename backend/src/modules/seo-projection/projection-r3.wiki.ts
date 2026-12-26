/**
 * Preuve du writer uniquement. Le montage WIKI approuvé est la racine de
 * confiance, jamais le chemin du job ni les sources déclarées par l'export.
 * Aucun accès au dépôt RAW, au RAG ou au réseau.
 */
import { createHash } from 'node:crypto';
import { readFile, realpath } from 'node:fs/promises';
import { resolve } from 'node:path';
import { isDeepStrictEqual } from 'node:util';
import { JSON_SCHEMA, load } from 'js-yaml';
import type { SeoProjectionExport } from './seo-projection.types';

interface Source {
  slug: string;
  archived_at: string;
  status: string;
  raw_ref?: { repo: string; expected_sha256: string };
}
interface Fiche {
  id: string;
  slug: string;
  entity_type: string;
  review_status: string;
  exportable?: { seo?: boolean };
  source_refs: { kind: string; path: string; cid: string }[];
  entity_data: {
    maintenance?: { educational_advice?: string };
    editorial?: Record<
      string,
      {
        content_md: string;
        source_ids: string[];
        truth_level?: string;
        usefulness_target?: string;
      }
    >;
  };
}

function linked(
  id: string,
  sources: Source[],
  refs: Fiche['source_refs'],
): boolean {
  if (typeof id !== 'string' || !/^(raw|web|specialist|oem):\S+$/.test(id))
    return false;
  const key = id.slice(id.indexOf(':') + 1);
  const matches = sources.filter((s) =>
    id.startsWith('raw:')
      ? s.archived_at === 'automecanik-raw/' + key
      : s.slug === key,
  );
  const source = matches[0];
  if (
    matches.length !== 1 ||
    source.status !== 'active' ||
    source.raw_ref?.repo !== 'automecanik-raw'
  )
    return false;
  const path = source.archived_at.replace(/^automecanik-raw\//, '');
  if (
    source.archived_at !== 'automecanik-raw/' + path ||
    !/^sources\/[\w./-]+$/.test(path) ||
    path.split('/').some((p) => !p || p === '.' || p === '..')
  )
    return false;
  const found = refs.filter((r) => r.kind === 'raw' && r.path === path);
  return (
    found.length === 1 &&
    /^sha256:[0-9a-f]{64}$/.test(found[0].cid) &&
    source.raw_ref.expected_sha256 === found[0].cid
  );
}

async function trustedFile(root: string, name: string): Promise<Buffer> {
  const file = resolve(root, name);
  if ((await realpath(file)) !== file) throw new Error('WIKI path');
  return readFile(file);
}

// Sections éditoriales R3 du contrat gamme ADR-086 §2bis, hors R4/R6.
const SECTIONS = [
  'function',
  'failure_symptoms',
  'maintenance_interval',
  'replacement_guidance',
  'faq',
];

export function requiresR3Proof(
  exp: SeoProjectionExport,
  role?: string,
): boolean {
  return (
    role === 'R3_CONSEILS' ||
    (!role &&
      Array.isArray(exp.blocks) &&
      exp.blocks.some((b) => b?.role === 'R3_CONSEILS'))
  );
}

export async function verifyR3Wiki(
  exp: SeoProjectionExport,
  exportsRoot: string,
): Promise<string[]> {
  const blocks = Array.isArray(exp.blocks)
    ? exp.blocks.filter((b) => b?.role === 'R3_CONSEILS')
    : [];
  if (!blocks.length) return ['WIKI_COVERAGE'];
  const slug = /^gamme:([a-z0-9]+(?:-[a-z0-9]+)*)$/.exec(exp.entity_id)?.[1];
  if (
    !slug ||
    exp.entity_type !== 'gamme' ||
    exp.wiki_path !== 'wiki/gamme/' + slug + '.md' ||
    !/^[a-f0-9]{40}$/.test(exp.source_wiki_commit) ||
    !Array.isArray(exp.consumers_allowed) ||
    !exp.consumers_allowed.includes('seo')
  )
    return ['WIKI_IDENTITY'];
  try {
    const root = await realpath(resolve(exportsRoot, '../..'));
    const bytes = await trustedFile(root, exp.wiki_path);
    if (
      exp.content_hash !==
      'sha256:' + createHash('sha256').update(bytes).digest('hex')
    )
      return ['WIKI_HASH'];
    const header = /^---\r?\n([\s\S]*?)\r?\n---(?:\r?\n|$)/.exec(
      bytes.toString('utf8'),
    );
    if (!header) return ['WIKI_FRONTMATTER'];
    const doc = load(header[1], { schema: JSON_SCHEMA }) as Fiche;
    if (
      doc.id !== exp.entity_id ||
      doc.slug !== slug ||
      doc.entity_type !== 'gamme' ||
      doc.review_status !== 'approved' ||
      doc.exportable?.seo !== true
    )
      return ['WIKI_APPROVAL'];
    const catalog = load(
      (await trustedFile(root, '_meta/source-catalog.yaml')).toString('utf8'),
      { schema: JSON_SCHEMA },
    ) as { sources: Source[] };
    const data = doc.entity_data;
    if (!data) return ['WIKI_COVERAGE'];
    const expected = new Set(
      SECTIONS.filter((s) => data.editorial?.[s]?.content_md),
    );
    if (data.maintenance?.educational_advice) expected.add('maintenance');
    if (blocks.length !== expected.size) return ['WIKI_COVERAGE'];
    for (const block of blocks) {
      const section = block.section;
      if (!section || !expected.delete(section)) return ['WIKI_SECTION'];
      if (
        !Array.isArray(block.source_ids) ||
        !block.source_ids.length ||
        !block.source_ids.every((id) =>
          linked(id, catalog.sources, doc.source_refs),
        )
      )
        return ['WIKI_SOURCE'];
      const entry = data.editorial?.[section];
      const maintenance = section === 'maintenance';
      const first = doc.source_refs.find((r) => r.kind === 'raw');
      if (
        !isDeepStrictEqual(block, {
          role: 'R3_CONSEILS',
          section,
          content_md: maintenance
            ? data.maintenance?.educational_advice
            : entry?.content_md,
          source_ids: maintenance ? ['raw:' + first?.path] : entry?.source_ids,
          truth_level: maintenance
            ? 'editorial'
            : entry?.truth_level || 'editorial',
          usefulness_target: maintenance
            ? 'achat'
            : entry?.usefulness_target || section,
        })
      )
        return ['WIKI_BLOCK'];
    }
    // Le commit est informatif (ADR-059). Seul l'export du montage peut le déclarer.
    const canonical = await trustedFile(
      root,
      'exports/seo/gamme/' + slug + '.json',
    );
    return isDeepStrictEqual(JSON.parse(canonical.toString('utf8')), exp)
      ? []
      : ['WIKI_EXPORT'];
  } catch {
    return ['WIKI_UNAVAILABLE'];
  }
}
