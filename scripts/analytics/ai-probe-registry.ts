/**
 * ai-probe-registry.ts — règles du registre de la sonde IA, lues par la commande et par les tests.
 *
 * Une cible n'est admise que si son entrée respecte ces règles ET si le tableau « Verdicts des
 * 20 questions » du README la dit « qualifiée », avec le même rôle et la même adresse. Une syntaxe
 * juste ne prouve rien.
 */
import * as fs from 'node:fs';
import * as path from 'node:path';
import * as yaml from 'js-yaml';
import { z } from 'zod';

import { REPO, Refusal, localPath } from './local-files';
import { pageEntity } from './opportunity-lens.logic';

// Codes courts d'annotation de la probe, pas des RoleId de sortie runtime.
// Lire la table canonique : R9/G* ne sont pas des rôles métier actuellement définis.
const matrix = fs.readFileSync(
  path.join(REPO, '.spec/00-canon/role-matrix.md'),
  'utf8',
);
export const canonicalRoles = new Set(
  [...matrix.matchAll(/^\| (R\d+) \|/gm)].map((match) => match[1]),
);

/** Cinq champs conservés. null = non qualifié, jamais une URL ou un rôle inventé. */
export const PromptEntry = z
  .object({
    prompt: z.string().trim().min(5),
    intent: z.enum([
      'diagnostic',
      'compatibility',
      'advice',
      'compare',
      'local',
      'transaction',
    ]),
    r_role: z
      .string()
      .refine(
        (role) => canonicalRoles.has(role),
        'Rôle absent de la table canonique',
      )
      .nullable(),
    // Syntaxe uniquement : ceci ne prouve ni page servie, ni canonical, ni contenu.
    target_url: z
      .string()
      .regex(
        /^\/(?!\/)[^\s?#\\]+$/,
        'Chemin du site attendu, sans hôte ni paramètre',
      )
      .nullable(),
    funnel_stage: z.enum(['TOFU', 'MOFU', 'BOFU']),
  })
  .strict()
  .superRefine((entry, ctx) => {
    // Application des promesses de role-matrix.md aux intentions de cette probe.
    const rolesByIntent: Record<typeof entry.intent, (string | null)[]> = {
      diagnostic: ['R5'],
      compatibility: ['R1', 'R2', 'R6'],
      advice: ['R3', 'R6'],
      compare: ['R2', 'R6', null],
      local: [null],
      transaction: ['R2'],
    };
    if (!rolesByIntent[entry.intent].includes(entry.r_role)) {
      ctx.addIssue({
        code: 'custom',
        path: ['r_role'],
        message: 'Promesse du rôle incompatible avec cette intention de probe',
      });
    }
    if (entry.r_role === null && entry.target_url !== null) {
      ctx.addIssue({
        code: 'custom',
        path: ['target_url'],
        message: 'Qualifier le rôle avant de désigner une cible',
      });
    }
  });
export const PromptRegistry = z.array(PromptEntry).min(20);

export interface Verdict {
  prompt: string;
  role: string;
  entite: string;
  cible: string;
  verdict: string;
  motif: string;
}
export function readVerdicts(readme: string): Verdict[] {
  const section = readme
    .split('### Verdicts des 20 questions')[1]
    ?.split('\n### ')[0];
  if (!section) throw new Refusal('tableau des verdicts absent du README');
  return [...section.matchAll(/^\| (\d+) \|(.*)\|$/gm)].map((m) => {
    const [prompt, role, entite, cible, verdict, motif] = m[2]
      .split('|')
      .map((cell) => cell.trim());
    return { prompt, role, entite, cible, verdict, motif };
  });
}

/** Question du registre ; `refus` vide seulement si la cible est qualifiée. */
export interface ProbePrompt {
  prompt: string;
  r_role: string | null;
  target_url: string | null;
  refus: string[];
}

export function qualify(entries: unknown, verdicts: Verdict[]): ProbePrompt[] {
  if (!Array.isArray(entries) || !entries.length)
    throw new Refusal('registre de questions illisible ou vide');
  return entries.map((raw: unknown, index): ProbePrompt => {
    const row = (raw ?? {}) as Record<string, unknown>;
    if (typeof row.prompt !== 'string' || !row.prompt.trim())
      throw new Refusal('registre, entrée ' + (index + 1) + ' sans question');
    const text = (v: unknown) => (v == null ? null : String(v));
    const [role, target] = [text(row.r_role), text(row.target_url)];
    const refus: string[] = [];
    const parsed = PromptEntry.safeParse(raw);
    if (!parsed.success)
      refus.push(
        ...parsed.error.issues.map(
          (i) => (i.path.join('.') || 'entrée') + ' : ' + i.message,
        ),
      );
    if (target !== null) {
      const same = verdicts.filter((v) => v.prompt === row.prompt);
      if (
        same.length !== 1 ||
        same[0].verdict !== 'qualifiée' ||
        same[0].cible !== target ||
        same[0].role !== role
      )
        refus.push('cible sans verdict « qualifiée » concordant');
      if (parsed.success && pageEntity(target).role !== role)
        refus.push('la page visée n’a pas le rôle ' + role);
    }
    return { prompt: row.prompt, r_role: role, target_url: target, refus };
  });
}

const PROBE = path.join(REPO, 'workspaces/ai-probe');
export const readProbeFile = (name: string): string =>
  fs.readFileSync(localPath(path.join(PROBE, name)), 'utf8');

/** --registre ne change que les questions : les verdicts restent ceux du README du dépôt. */
export const loadRegistry = (file?: string): ProbePrompt[] =>
  qualify(
    yaml.load(
      file
        ? fs.readFileSync(localPath(file), 'utf8')
        : readProbeFile('prompts.yaml'),
    ),
    readVerdicts(readProbeFile('README.md')),
  );
