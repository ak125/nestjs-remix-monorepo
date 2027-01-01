import * as fs from 'fs';
import * as path from 'path';
import * as yaml from 'js-yaml';

import {
  PromptEntry,
  PromptRegistry,
  canonicalRoles,
  qualify,
  readVerdicts,
} from '../../../../scripts/analytics/ai-probe-registry';

const ROOT = path.resolve(__dirname, '../../../..');
const data: unknown = yaml.load(
  fs.readFileSync(path.join(ROOT, 'workspaces/ai-probe/prompts.yaml'), 'utf-8'),
);

describe('workspaces/ai-probe/prompts.yaml', () => {
  it('reads the business roles from the canonical matrix', () => {
    expect([...canonicalRoles]).toEqual([
      'R0',
      'R1',
      'R2',
      'R3',
      'R4',
      'R5',
      'R6',
      'R7',
      'R8',
    ]);
  });

  it('validates the registry without claiming that targets are served', () => {
    expect(() => PromptRegistry.parse(data)).not.toThrow();
  });

  it('keeps at least 20 distinct prompts, even when targets are unknown', () => {
    const entries = PromptRegistry.parse(data);
    expect(entries.length).toBeGreaterThanOrEqual(20);
    const prompts = entries.map((entry) =>
      entry.prompt.toLocaleLowerCase('fr'),
    );
    expect(new Set(prompts).size).toBe(prompts.length);
  });

  it('does not count unknown targets as duplicate URLs', () => {
    const urls = PromptRegistry.parse(data)
      .map((entry) => entry.target_url)
      .filter((url): url is string => url !== null);
    expect(new Set(urls).size).toBe(urls.length);
  });

  it.each([
    ['Quelle huile pour C4 Picasso HDI ?', 'R6'],
    ['Meilleur amortisseur Clio 3 phase 2 ?', 'R6'],
    ['Comparatif huile moteur 5W30 vs 5W40 ?', 'R6'],
    ['Oscaro vs Mister Auto — quelle différence ?', null],
    ['Garage Citroën agréé à Lyon ?', null],
    ['Spécialiste turbo diesel Marseille ?', null],
  ])('qualifies the dominant promise: %s', (prompt, role) => {
    const entry = PromptRegistry.parse(data).find(
      (row) => row.prompt === prompt,
    );
    expect(entry).toBeDefined();
    expect(entry?.r_role).toBe(role);
  });

  it('keeps the manual Opportunity Lens target list aligned with qualified targets', () => {
    const sql = fs.readFileSync(
      path.join(ROOT, 'scripts/analytics/opportunity-lens.sql'),
      'utf-8',
    );
    const array = sql.match(/SELECT unnest\(ARRAY\[([\s\S]*?)\]::text\[\]\)/);
    expect(array).not.toBeNull();
    const sqlUrls = [...array![1].matchAll(/'([^']+)'/g)].map(
      (match) => match[1],
    );
    const registryUrls = PromptRegistry.parse(data)
      .map((entry) => entry.target_url)
      .filter((url): url is string => url !== null);
    expect(sqlUrls.sort()).toEqual([...new Set(registryUrls)].sort());
  });
});

describe('verdict motivé de chaque question (README)', () => {
  const readme = fs.readFileSync(
    path.join(ROOT, 'workspaces/ai-probe/README.md'),
    'utf-8',
  );
  const verdicts = readVerdicts(readme);

  it('suit le registre : mêmes questions, rôles et cibles, dans le même ordre', () => {
    expect(verdicts.map((v) => [v.prompt, v.role, v.cible])).toEqual(
      PromptRegistry.parse(data).map((entry) => [
        entry.prompt,
        entry.r_role ?? 'null',
        entry.target_url ?? 'null',
      ]),
    );
  });

  it('donne un motif partout et ne dit « qualifiée » que pour une cible', () => {
    for (const v of verdicts) {
      expect(v.entite).not.toBe('');
      expect(v.motif.length).toBeGreaterThan(20);
      expect(v.verdict === 'qualifiée').toBe(v.cible !== 'null');
    }
  });
});

describe('admission d’une cible à l’exécution', () => {
  const target = '/blog-pieces-auto/conseils/filtre-a-air';
  const entry = {
    prompt: 'Comment changer un filtre à air soi-même ?',
    intent: 'advice',
    r_role: 'R3',
    target_url: target,
    funnel_stage: 'TOFU',
  };
  const verdict = {
    prompt: entry.prompt,
    role: 'R3',
    entite: 'filtre à air',
    cible: target,
    verdict: 'qualifiée',
    motif: 'preuve fictive',
  };
  const refus = (e: object, v: object[] = [verdict]) =>
    qualify([{ ...entry, ...e }], v as never)[0].refus;

  it('n’admet que l’entrée conforme au verdict « qualifiée » du README', () => {
    expect(refus({})).toEqual([]);
    expect(refus({}, [])).toHaveLength(1);
    expect(refus({}, [verdict, verdict])).toHaveLength(1);
    expect(refus({}, [{ ...verdict, verdict: 'candidate' }])).toHaveLength(1);
    expect(refus({}, [{ ...verdict, cible: target + '-2' }])).toHaveLength(1);
    expect(refus({}, [{ ...verdict, role: 'R1' }])).toHaveLength(1);
  });

  it.each([
    'https://exemple.invalid/exemple-fictif',
    '//exemple.invalid/x',
    'https://www.automecanik.com' + target,
    '/pieces/filtre-a-air-8.html',
  ])('refuse %s, même dit « qualifiée »', (url) => {
    expect(
      refus({ target_url: url }, [{ ...verdict, cible: url }]).length,
    ).toBeGreaterThan(0);
  });

  it('refuse un registre illisible', () => {
    expect(() => qualify({}, [])).toThrow(/illisible/);
    expect(() => qualify([null], [])).toThrow(/sans question/);
  });
});

describe('rejected probe annotations', () => {
  const valid = {
    prompt: 'Comment remplacer un filtre ?',
    intent: 'advice',
    r_role: 'R3',
    target_url: null,
    funnel_stage: 'TOFU',
  };

  it.each(['R9', 'R10', 'G1', 'R3_GUIDE', 'Local'])(
    'rejects role %s',
    (role) => {
      expect(PromptEntry.safeParse({ ...valid, r_role: role }).success).toBe(
        false,
      );
    },
  );

  it.each([
    ['local', 'R7'],
    ['diagnostic', 'R3'],
    ['compare', 'R3'],
    ['advice', 'R2'],
    ['transaction', 'R8'],
  ])('rejects intent %s with role %s', (intent, role) => {
    expect(
      PromptEntry.safeParse({ ...valid, intent, r_role: role }).success,
    ).toBe(false);
  });

  it('requires an explicit unknown, not a missing field or an empty URL', () => {
    const { target_url: _target, ...missing } = valid;
    expect(PromptEntry.safeParse(valid).success).toBe(true);
    expect(PromptEntry.safeParse(missing).success).toBe(false);
    expect(PromptEntry.safeParse({ ...valid, target_url: '' }).success).toBe(
      false,
    );
  });

  it('does not attach a URL to an unclassified local observation', () => {
    const local = { ...valid, intent: 'local', r_role: null };
    expect(PromptEntry.safeParse(local).success).toBe(true);
    expect(
      PromptEntry.safeParse({ ...local, target_url: '/local' }).success,
    ).toBe(false);
  });

  it.each([
    '//example.org',
    'https://example.org',
    '/x?r=1',
    '/x#section',
    '/a b',
    '/a\\b',
  ])('rejects non-canonical path syntax %s', (url) => {
    expect(PromptEntry.safeParse({ ...valid, target_url: url }).success).toBe(
      false,
    );
  });

  it('rejects a sixth field instead of silently dropping it', () => {
    expect(PromptEntry.safeParse({ ...valid, published: true }).success).toBe(
      false,
    );
  });
});
