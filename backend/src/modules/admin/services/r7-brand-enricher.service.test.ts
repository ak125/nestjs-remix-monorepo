/**
 * Page constructeur (R7) — blocs « compatibilité » et « entretien ».
 *
 * Garde contre deux erreurs déjà servies sur les 36 pages (mandat MG) :
 *   - « champ D.2 » donné pour la cylindrée et la puissance. Directive 1999/37/CE :
 *     P.1 cylindrée, P.2 puissance en kW, D.2 type/variante/version ;
 *   - un tableau de kilométrages identique pour toutes les marques, sans source.
 */
import { BrandMaintenanceTipSchema } from '../../../config/brand-rag-frontmatter.schema';
import { R7BrandEnricherService } from './r7-brand-enricher.service';

type Block = {
  id: string;
  type: string;
  renderedText: string;
  specificityWeight: number;
};

type EnricherInternals = {
  logger: { log: jest.Mock; warn: jest.Mock; error: jest.Mock };
  composeBlocks: (...args: unknown[]) => Block[];
};

/** Object.create évite le constructeur de SupabaseBaseService (variables d'env). */
function compose(brand: string, rag: Record<string, unknown> = {}) {
  const svc = Object.create(
    R7BrandEnricherService.prototype,
  ) as EnricherInternals;
  svc.logger = { log: jest.fn(), warn: jest.fn(), error: jest.fn() };
  const blocks = svc.composeBlocks(
    brand,
    brand.toLowerCase(),
    [],
    [],
    [],
    [],
    null,
    rag,
  );
  const text = (id: string) =>
    blocks.find((b) => b.id === id)?.renderedText ?? '';
  return { svc, blocks, text };
}

/** Lignes affichées par constructeurs.$brand[.]html.tsx (même filtre). */
const displayedRows = (text: string) =>
  text
    .split('\n')
    .filter(
      (l) => l.startsWith('|') && !l.includes('---') && !l.includes('Pièce'),
    );

const KM = /\d[\d\s.]*km/i;

describe('R7BrandEnricherService — champs de la carte grise', () => {
  it('donne P.1 pour la cylindrée et P.2 pour la puissance, jamais D.2', () => {
    const { blocks, text } = compose('RENAULT');
    const compat = text('R7_S7_COMPATIBILITY');

    expect(compat).toContain('champ P.1 pour la cylindrée');
    expect(compat).toContain('champ P.2 pour la puissance en kW');
    expect(blocks.map((b) => b.renderedText).join('\n')).not.toContain('D.2');
  });
});

describe('R7BrandEnricherService — entretien sans kilométrage commun', () => {
  it.each(['RENAULT', 'KIA'])(
    'renvoie %s au programme de sa version, sans chiffre',
    (brand) => {
      const rows = displayedRows(compose(brand).text('R7_S8_SAFE_TABLE'));

      expect(rows).toHaveLength(1);
      expect(rows[0]).toContain(
        `programme d'entretien de votre version ${brand}`,
      );
      expect(rows[0]).not.toMatch(/\d/);
    },
  );

  it('ignore un intervalle sans source et le signale', () => {
    const { svc, blocks, text } = compose('ALFA ROMEO', {
      maintenance_tips: [
        { part: 'Huile moteur TBi', interval_km: 15000, interval_years: 1 },
        { part: 'Courroie', interval_km: 120000, source: '  ' },
      ],
    });

    expect(text('R7_S8_SAFE_TABLE')).not.toMatch(KM);
    expect(
      blocks.find((b) => b.id === 'R7_S8_SAFE_TABLE')?.specificityWeight,
    ).toBe(0.5);
    expect(svc.logger.warn).toHaveBeenCalledWith(
      expect.stringContaining('2 intervalle(s) sans source'),
    );
  });

  it('affiche un intervalle sourcé, avec sa source', () => {
    // Passe par le schéma d'écriture : la source ne doit pas y être perdue.
    const tip = BrandMaintenanceTipSchema.parse({
      part: 'Huile moteur',
      interval_km: 15000,
      source: "carnet d'entretien",
    });
    const rows = displayedRows(
      compose('RENAULT', { maintenance_tips: [tip] }).text('R7_S8_SAFE_TABLE'),
    );

    expect(rows).toHaveLength(2);
    expect(rows[1]).toMatch(KM);
    expect(rows[1]).toContain("(source : carnet d'entretien)");
  });
});
