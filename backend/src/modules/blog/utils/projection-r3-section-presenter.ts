/**
 * Présentation des slots projetés R3 en sections servies (ADR-106 D6 + D8).
 *
 * Entrée : les slots d'une décision `READY_FOR_RENDER` (mapper ADR-106, Markdown verbatim du
 * WIKI). Sortie : des `R3GuideSection` de même forme que le chemin legacy, que la page conseil
 * rend déjà sans branche dédiée.
 *
 * Règles :
 *   - **titres fixes par section servie** (D8) — jamais repris de `sg_content`, du plan de titres
 *     ni d'une génération ; un titre propre à une entité relève du contrat WIKI (ADR-062) ;
 *   - HTML = encadrés (`safety_warnings`, D4) puis composants dans l'ordre de la table, chacun
 *     rendu par `renderProjectionMarkdown` (D6). Aucun normaliseur legacy : pas de liste déduite
 *     d'une prose, pas de dédoublonnage de mots, pas de résolution `#LinkGamme_n#` (syntaxe du
 *     contenu legacy ; le maillage du contenu projeté passe par les liens Markdown `[t](/…)`) ;
 *   - provenance non affichée (`sources: []`) : les `source_ids` sont des références internes
 *     (RAW, DB), pas des citations publiques (D8) ;
 *   - `before_replacement` a sa propre section en tête de page, de type S1 : il garde son titre et
 *     son ancre, sans devenir une étape de procédure ;
 *   - `related` ne porte que des alias de gamme : la section S7 sort avec des liens sans libellé,
 *     que le service de page résout (nom et adresse lus au catalogue) avant de servir ;
 *   - ordre = `CANONICAL_ORDER` de la page ; S1 séparée du corps, comme en legacy.
 *
 * Exhaustivité : le mapper n'émet de slot que pour une entrée `component` de la table, et la table
 * des titres est typée sur ces mêmes entrées — aucun slot émis ne peut manquer de titre.
 *
 * Pure et déterministe.
 */
import type { PlannableSection } from '@config/keyword-plan.constants';
import {
  R3_RENDER_CONTRACT,
  type R3Slot,
  type R3Mounting,
  type R3SlotComponent,
  type R3WikiSection,
} from '@modules/seo-projection/projection-r3.mapper';
import { renderProjectionMarkdown } from '@modules/seo-projection/projection-markdown.renderer';
import type { R3GuideSection } from '../interfaces/r3-guide.interfaces';
import { CANONICAL_ORDER, slugifyTitle } from './html-normalize.utils';

type R3ComponentEntry = Extract<
  (typeof R3_RENDER_CONTRACT)[R3WikiSection],
  { kind: 'component' }
>;

/** Sections servies qu'un composant de la table ADR-106 peut alimenter. */
export type R3ProjectedSection = R3ComponentEntry['slot'];

/**
 * Titres fixes des sections projetées (ADR-106 D8). Typés sur la table du contrat : router un
 * composant vers une nouvelle section sans lui donner de titre ne compile pas.
 */
export const R3_PROJECTED_SECTION_TITLES: Readonly<
  Record<R3ProjectedSection, string>
> = {
  S1: 'Rôle de la pièce',
  S2: 'Quand prévoir le remplacement',
  S2_DIAG: 'Reconnaître les symptômes',
  S3: 'Vérifier la pièce avant le remontage',
  S4_DEPOSE: 'Démontage',
  S4_REPOSE: 'Remontage',
  S6: 'Vérifications après remontage',
  S5: 'Erreurs à éviter',
  S_GARAGE: "Quand confier l'intervention à un professionnel",
  S7: "Pièces de la même famille d'entretien",
  S8: 'Questions fréquentes',
};

/** Composants servis dans leur propre section, sous leur titre, à la suite de celle du slot. */
const STANDALONE_TITLES: Partial<Record<R3WikiSection, string>> = {
  before_replacement: 'Avant de remplacer',
};

const PROJECTED_SECTIONS_IN_PAGE_ORDER = (
  Object.keys(R3_PROJECTED_SECTION_TITLES) as R3ProjectedSection[]
).sort((a, b) => CANONICAL_ORDER[a] - CANONICAL_ORDER[b]);

export interface PresentedR3Sections {
  s1Sections: R3GuideSection[];
  bodySections: R3GuideSection[];
}

/** Forme écrite par l'export WIKI pour `related_parts` : « … : alias, alias. » */
const RELATED_ALIASES_RE = /^[^:]+:\s*([a-z0-9-]+(?:,\s*[a-z0-9-]+)*)\.?\s*$/;

/** Liste d'alias → un lien de gamme par ligne, sans libellé. Autre forme : Markdown ordinaire. */
function relatedHtml(content_md: string): string {
  const aliases = RELATED_ALIASES_RE.exec(content_md)?.[1].split(/,\s*/);
  if (!aliases) return renderProjectionMarkdown(content_md);
  const items = aliases.map((a) => `<li><a href="/pieces/${a}"></a></li>`);
  return `<ul>${items.join('')}</ul>`;
}

/** Texte simple d'une fiche, sûr dans un élément comme dans un attribut. */
const escapeText = (text: string) =>
  text
    .trim()
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');

/**
 * Étapes séparées par montage : une `<section data-mounting>` par montage, puis l'encart et la
 * liste à cocher. Le HTML reste l'unique porteur du texte : les règles de liens et l'affichage
 * lisent la même chose. Un seul montage sourcé donne une seule section, sous son nom.
 */
function mountingsHtml(
  component: R3SlotComponent,
  mountings: R3Mounting[],
): string {
  const { warning_md, checklist_md } = component;
  return [
    ...mountings.map(({ name, hint, content_md }) => {
      const attribute = hint ? ` data-hint="${escapeText(hint)}"` : '';
      return `<section data-mounting${attribute}><h3>${escapeText(name)}</h3>${renderProjectionMarkdown(content_md)}</section>`;
    }),
    warning_md && `<aside>${renderProjectionMarkdown(warning_md)}</aside>`,
    checklist_md &&
      `<section data-checklist>${renderProjectionMarkdown(checklist_md)}</section>`,
  ]
    .filter(Boolean)
    .join('');
}

function componentHtml(component: R3SlotComponent): string {
  if (component.mountings) return mountingsHtml(component, component.mountings);
  return component.wiki_section === 'related'
    ? relatedHtml(component.content_md)
    : renderProjectionMarkdown(component.content_md);
}

/**
 * Sections d'un slot : les composants ordinaires ensemble, puis chaque composant à titre propre.
 * Les encadrés ouvrent la dernière, la plus proche du geste.
 */
function slotSections(
  section: R3ProjectedSection,
  slot: R3Slot,
): Array<{ title: string; html: string }> {
  const shared = slot.components.filter(
    (c) => !STANDALONE_TITLES[c.wiki_section],
  );
  const groups = [
    { title: R3_PROJECTED_SECTION_TITLES[section], components: shared },
    ...slot.components.flatMap((c) => {
      const title = STANDALONE_TITLES[c.wiki_section];
      return title ? [{ title, components: [c] }] : [];
    }),
  ].filter(({ components }) => components.length > 0);
  const callouts = slot.callouts.map(
    (c) => `<blockquote>${renderProjectionMarkdown(c.content_md)}</blockquote>`,
  );
  return groups.map(({ title, components }, index) => ({
    title,
    html: [
      ...(index === groups.length - 1 ? callouts : []),
      ...components.map(componentHtml),
    ].join(''),
  }));
}

export function presentR3Projection(
  slots: Partial<Record<PlannableSection, R3Slot>>,
): PresentedR3Sections {
  const s1Sections: R3GuideSection[] = [];
  const bodySections: R3GuideSection[] = [];

  for (const section of PROJECTED_SECTIONS_IN_PAGE_ORDER) {
    const slot = slots[section];
    if (!slot) continue;
    const target = section === 'S1' ? s1Sections : bodySections;
    for (const { title, html } of slotSections(section, slot)) {
      target.push({
        sectionType: section,
        title,
        anchor: slugifyTitle(title),
        order: target.length,
        html,
        sources: [],
        qualityScore: null,
      });
    }
  }

  return { s1Sections, bodySections };
}
