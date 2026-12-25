import { type EditorialBlocks } from "~/utils/editorial-parser";

import { brandGuideFor, keepPunctuation } from "~/utils/r1-faq-merge";

// Candidat R1. Le sujet pièce/pose est documenté séparément pour chaque gamme.
// 7 : Autres questions Google du 30/03/2026. 82 : HE 069, 07/12/2026, lignes 112–119.
const examples = {
  7: {
    title: "Quel est le prix d’un filtre à huile ?",
    action:
      "Sélectionnez votre véhicule pour comparer les prix des filtres compatibles.",
    quote:
      "Sur un devis de vidange, repérez le prix du filtre. Vérifiez si le total comprend aussi l’huile et la main-d’œuvre.",
    legacy: [
      "Filtre à huile prix : fourchettes selon le type et la marque",
      "Marques de filtre à huile : BOSCH, MANN FILTER, PURFLUX",
    ],
  },
  82: {
    title: "Quel est le prix d’un disque de frein ?",
    action:
      "Sélectionnez votre véhicule pour comparer les prix des disques compatibles.",
    quote:
      "Sur un devis, vérifiez le nombre de disques et l’essieu concerné, avant ou arrière. Regardez si les plaquettes et la main-d’œuvre sont comprises.",
    legacy: [
      "Disque de frein prix : fourchettes selon le type et la marque",
      "Marques de disques de frein : Brembo, ATE, TRW, Bosch",
    ],
  },
};

// Ne remplacer que les anciens blocs relus. Un autre titre ou une nouvelle
// gamme conserve son contenu. Les liens utiles restent repérables hors du bloc.
export function selectPriceAdvice(gammeId: number, blocks: EditorialBlocks) {
  const example = gammeId === 7 || gammeId === 82 ? examples[gammeId] : null;
  if (!example) return { advice: null, blocks };
  if (
    !blocks.priceSection.some((part) =>
      part.startsWith("<h3>" + example.legacy[0] + "</h3>"),
    )
  ) {
    // Sans l'ancien bloc, le conseil reste, sauf si le contenu parle déjà du prix.
    const hasPrice = blocks.priceSection.some((part) =>
      /^<h3[^>]*>[^<]*(?:prix|tarif|co[uû]t|devis)/i.test(part),
    );
    return { advice: hasPrice ? null : example, blocks };
  }
  const retired = blocks.priceSection.filter((part) =>
    example.legacy.some((title) => part.startsWith("<h3>" + title + "</h3>")),
  );
  return {
    advice: example,
    blocks: {
      ...blocks,
      priceSection: blocks.priceSection.filter(
        (part) => !retired.includes(part),
      ),
      unmatched: [...blocks.unmatched, ...retired],
    },
  };
}

// Afficher le conseil uniquement à la place de l'ancien paragraphe
// promotionnel identifié et avec les marques de cette gamme.
export function selectBrandAdvice(
  gammeId: number,
  blocks: EditorialBlocks,
  hasBrands: boolean,
) {
  const guide = brandGuideFor(gammeId);
  if (!guide || !hasBrands) return null;
  const { advice, blocks: selected } = selectPriceAdvice(gammeId, blocks);
  if (
    !advice ||
    !blocks.priceSection.some(
      (part) =>
        part.startsWith("<h3>" + advice.legacy[1] + "</h3>") &&
        !selected.priceSection.includes(part),
    )
  )
    return null;
  if (
    [
      ...selected.priceSection,
      ...selected.chooseSection,
      ...selected.referenceSection,
    ].some((part) =>
      [guide.title, ...guide.sources].some((label) => part.includes(label)),
    )
  )
    return null;
  return {
    title: guide.title,
    answer: guide.answer,
    explainOrigin: guide.explainOrigin === true,
  };
}

// Terminologie des documents de la Commission,
// COM(2021) 264 § 2.1 et SWD(2022) 368 § 2.2.1. Ces mentions ne sont
// ni des niveaux de qualité ni des attributs déduits de la marque.
// Le guide 1 est incomplet au rendu. Ne pas y renvoyer avant contrôle.
export function GammeBrandAdvice({
  advice,
}: {
  advice: NonNullable<ReturnType<typeof selectBrandAdvice>>;
}) {
  return (
    <div
      data-brand-advice
      className="mb-5 max-w-3xl space-y-2 text-base leading-relaxed text-slate-700"
    >
      <h3 className="text-lg font-semibold text-slate-900">
        {keepPunctuation(advice.title)}
      </h3>
      <p>{advice.answer}</p>
      {advice.explainOrigin && (
        <details className="rounded-xl border border-slate-200 bg-white">
          <summary className="min-h-11 cursor-pointer rounded-xl px-4 py-3 font-semibold text-blue-800 focus-visible:ring-2 focus-visible:ring-blue-600 focus-visible:ring-offset-2">
            Comprendre les mentions OEM et OES
          </summary>
          <div className="space-y-3 px-4 pb-4 text-sm leading-relaxed">
            <dl className="space-y-2">
              <div>
                <dt className="inline font-semibold text-slate-900">OEM</dt>{" "}
                <dd className="inline">
                  désigne le fabricant de l’équipement d’origine.
                </dd>
              </div>
              <div>
                <dt className="inline font-semibold text-slate-900">OES</dt>{" "}
                <dd className="inline">
                  désigne un équipementier qui fournit des pièces au
                  constructeur pour l’assemblage des véhicules.
                </dd>
              </div>
              <div>
                <dt className="inline font-semibold text-slate-900">
                  Rechange indépendante
                </dt>
                <dd>
                  Une pièce vendue hors du réseau du constructeur peut aussi
                  provenir d’un équipementier de première monte.
                </dd>
              </div>
            </dl>
            <p>
              Ces mentions ne classent pas la qualité des pièces. Pour connaître
              l’origine d’une pièce, vérifiez sa référence précise.
            </p>
          </div>
        </details>
      )}
    </div>
  );
}

export default function GammePriceAdvice({
  advice,
  onSelect,
}: {
  advice: { title: string; action: string; quote: string };
  onSelect: () => void;
}) {
  return (
    <div className="mb-6 max-w-3xl space-y-3 text-base leading-relaxed text-slate-700">
      <h3 className="text-lg font-semibold text-slate-900">
        {keepPunctuation(advice.title)}
      </h3>
      <p>{advice.action}</p>
      <p>{advice.quote}</p>
      <button
        onClick={onSelect}
        type="button"
        className="min-h-11 rounded-lg px-1 text-sm font-semibold text-blue-800 underline underline-offset-4 focus-visible:ring-2 focus-visible:ring-blue-600"
      >
        Sélectionner mon véhicule
      </button>
    </div>
  );
}
