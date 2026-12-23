import {
  humanizeProvenance,
  humanizeProvenanceRef,
} from './source-provenance.util';

describe('humanizeProvenance', () => {
  it.each([
    [
      { type: 'wiki', ref: 'gamme/filtre-a-huile' },
      'Base de connaissances AutoMecanik',
    ],
    [{ type: 'manual', ref: 'OEM_manual' }, 'Manuel constructeur'],
    [{ ref: 'docs/couples-serrage.pdf' }, 'Documentation technique'],
    [
      { type: 'web', ref: 'web/fiche-fabricant.pdf' },
      'Documentation technique',
    ],
  ])('source réelle %o → %s', (source, label) => {
    expect(humanizeProvenance(source)).toBe(label);
  });

  it.each([
    { type: 'rag', ref: 'gammes/filtre-a-huile.md' },
    { type: 'rag', ref: 'kp/318' },
    { type: 'rag', ref: 'gammes/filtre-a-huile.pdf' },
    { type: 'rag', ref: 'gammes/OEM_manual.md' },
    { type: ' RAG ', ref: 'notice.pdf' },
    { type: 'rag-legacy', ref: 'manuel-OEM.pdf' },
    { type: null, ref: 'gammes/filtre-a-huile.pdf' },
    { type: 'web', ref: 'web/article.md' },
    { type: 'web', ref: 'web/pieces-OEM.md' },
    { type: 'knowledge', ref: 'knowledge:auto' },
    { type: 'observable', ref: '__seo_observable' },
    { type: null, ref: null },
    {},
  ])('sans source réelle %o → rien', (source) => {
    expect(humanizeProvenance(source)).toBeNull();
  });
});

describe('humanizeProvenanceRef', () => {
  it.each([
    ['OEM_manual', 'Manuel constructeur'],
    ['couples-serrage.pdf', 'Documentation technique'],
  ])('%s → %s', (ref, label) => {
    expect(humanizeProvenanceRef(ref)).toBe(label);
  });

  it.each(['gammes/filtre-a-huile.md', 'gammes/notice.pdf', 'texte libre', ''])(
    '« %s » → rien, jamais le texte brut',
    (ref) => {
      expect(humanizeProvenanceRef(ref)).toBeNull();
    },
  );
});
