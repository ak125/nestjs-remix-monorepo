/**
 * Contenu de la page constructeur (R7), maquette V4.2.
 *
 * Les textes propres à une marque et ses photos viennent des blocs R7 en base
 * (`rendered_json.blocks`), jamais du code. Sans eux, la page affiche un texte
 * commun, valable pour toutes les marques. Les anciens textes des blocs guide
 * et entretien ne sont pas repris : champ de carte grise faux, kilométrages
 * sans source.
 */
import { type PopularGamme, type PopularPart } from "~/types/brand.types";

/** Types de blocs du contrat R7 (page-contract-r7.schema.ts) lus par la page. */
export type R7ContentBlock =
  | { type: "paragraph"; text: string }
  | { type: "steps"; items: string[] }
  | { type: "table"; rows: [string, string][] };

export interface R7Photo {
  /** modele_id (bloc véhicules) ou pg_id (bloc pièces). */
  ref_id: number;
  label: string;
  src: string;
  alt: string;
  /** Page du fichier d'origine. */
  source_url: string;
  author: string;
  licence: string;
  /** Absent pour une photo du domaine public. */
  licence_url?: string;
}

/** Modèle retenu par les données, avec son image du catalogue. */
export interface FeaturedModel {
  modele_id: number;
  modele_name: string;
  image_url: string;
}

export interface R7Block {
  id: string;
  title?: string;
  renderedText?: string;
  content_blocks?: R7ContentBlock[];
  faq?: { q: string; a: string }[];
  media?: R7Photo[];
}

export interface BrandPageContent {
  name: string;
  intro: string[];
  steps: { title: string; text: string }[];
  maintenance: { intro: string; rows: [string, string][] };
  faq: { q: string; a: string }[];
  featuredModels: FeaturedModel[];
  vehiclePhotos: R7Photo[];
  partPhotos: R7Photo[];
}

/**
 * Espace insécable avant « ? », « : », « ; », « ! » et dans les guillemets.
 * Affichage seulement : les textes enregistrés gardent leurs espaces ordinaires.
 */
export function frenchSpaces<T>(value: T): T {
  if (typeof value === "string")
    return value
      .replace(/ (?=[?:;!»])/g, "\u{a0}")
      .replace(/« /g, "«\u{a0}") as T;
  if (Array.isArray(value)) return value.map(frenchSpaces) as T;
  if (value && typeof value === "object")
    return Object.fromEntries(
      Object.entries(value).map(([key, v]) => [key, frenchSpaces(v)]),
    ) as T;
  return value;
}

/** « RENAULT » → « Renault ». Les sigles restent en capitales. */
const ACRONYMS = new Set(["BMW", "DS"]);
export function brandDisplayName(raw: string): string {
  return raw
    .split(" ")
    .map((word) =>
      ACRONYMS.has(word)
        ? word
        : word.charAt(0).toUpperCase() + word.slice(1).toLowerCase(),
    )
    .join(" ");
}

/** « **Titre** texte » → titre et texte. */
function parseStep(item: string) {
  const match = item.match(/^\*\*(.+?)\*\*\s*([\s\S]*)$/);
  return match
    ? { title: match[1], text: match[2] }
    : { title: "", text: item };
}

/** Ancien format du bloc FAQ : « **Question ?** » puis la réponse. */
function parseLegacyFaq(text = "") {
  return [...text.matchAll(/\*\*(.+?)\*\*\s*\n([\s\S]*?)(?=\n\s*\*\*|$)/g)].map(
    (m) => ({ q: m[1].trim(), a: m[2].trim() }),
  );
}

export function buildBrandPageContent(
  rawName: string,
  blocks: R7Block[] = [],
  featuredModels: FeaturedModel[] = [],
): BrandPageContent {
  const name = brandDisplayName(rawName);
  const block = (id: string) => blocks.find((b) => b.id === id);
  const paragraphs = (id: string) =>
    (block(id)?.content_blocks ?? []).flatMap((b) =>
      b.type === "paragraph" ? [b.text] : [],
    );
  const ownIntro = paragraphs("R7_S2_MICRO_SEO");
  const ownSteps = (block("R7_S7_COMPATIBILITY")?.content_blocks ?? []).flatMap(
    (b) => (b.type === "steps" ? b.items : []),
  );
  const ownRows = (block("R7_S8_SAFE_TABLE")?.content_blocks ?? []).flatMap(
    (b) => (b.type === "table" ? b.rows : []),
  );
  const faqBlock = block("R7_S9_FAQ");

  const texts: Pick<
    BrandPageContent,
    "intro" | "steps" | "maintenance" | "faq"
  > = {
    intro: ownIntro.length
      ? ownIntro
      : [
          `Vous cherchez une pièce pour votre ${name} ? Choisissez la famille de pièces qui vous intéresse. Vous pourrez préciser votre véhicule avant de consulter le catalogue. Si vous avez déjà la référence de la pièce, saisissez-la dans la recherche avec les lettres et les chiffres qui figurent sur la boîte ou sur votre facture.`,
          `Vous pouvez aussi commencer par votre véhicule. Sélectionnez le modèle, puis comparez les versions proposées avec les informations de vos documents. Deux ${name} de la même année peuvent avoir une puissance ou une carrosserie différente. Le nom du modèle seul ne permet donc pas de choisir une référence.`,
        ],
    steps: (ownSteps.length
      ? ownSteps
      : [
          "**Repérez la génération** Relevez le nom du modèle et sa génération, puis vérifiez la carrosserie, par exemple berline ou break.",
          "**Précisez le moteur** Sur la carte grise, le champ P.1 donne la cylindrée, P.2 la puissance en kilowatts et P.3 le carburant.",
          "**Vérifiez la référence** Dans la liste des pièces, lisez les restrictions propres à votre véhicule. En cas de doute sur les dimensions ou les équipements, faites confirmer la référence avant de commander.",
        ]
    ).map(parseStep),
    maintenance: {
      intro:
        paragraphs("R7_S8_SAFE_TABLE")[0] ??
        "Consultez le programme d'entretien de votre version.",
      rows: ownRows.length
        ? ownRows
        : [
            [
              "Filtre à huile",
              "L'échéance prévue dans le programme d'entretien de votre moteur.",
            ],
            ["Filtre à air", "La fréquence indiquée pour votre moteur."],
            [
              "Filtre à carburant",
              `La préconisation propre à la motorisation et au carburant de votre ${name}.`,
            ],
          ],
    },
    faq: faqBlock?.faq?.length
      ? faqBlock.faq
      : [
          {
            q: `Comment trouver une pièce pour ma ${name} avec sa référence ?`,
            a: "Saisissez la référence complète dans la recherche, en conservant les zéros du début. Par exemple, W 75/3 permet de retrouver la famille des filtres à huile. Vérifiez ensuite les indications du catalogue pour votre véhicule.",
          },
          {
            q: `Où lire la puissance de ma ${name} ?`,
            a: "Au champ P.2 de la carte grise, en kilowatts. Le catalogue l'affiche en chevaux. Si votre carte grise est ancienne et n'a pas ces lettres, contactez notre service client avec le document en main.",
          },
          {
            q: "Que faire si ma motorisation manque dans la liste ?",
            a: `Ouvrez le catalogue complet de la gamme recherchée et reprenez la sélection de votre ${name}. Si plusieurs versions restent possibles, faites confirmer la référence par un professionnel avant de commander.`,
          },
          ...parseLegacyFaq(faqBlock?.renderedText),
        ],
  };

  return {
    name,
    ...frenchSpaces(texts),
    featuredModels,
    vehiclePhotos: block("R7_S6_VEHICLES")?.media ?? [],
    partPhotos: block("R7_S5_PARTS")?.media ?? [],
  };
}

export const PART_FAMILIES = [
  "Filtres",
  "Freinage",
  "Moteur et électricité",
  "Transmission",
  "Direction et suspension",
  "Climatisation",
] as const;
export type PartFamily = (typeof PART_FAMILIES)[number];

/** Famille d'affichage, déduite de l'alias de la gamme. */
export function partFamily(alias: string): PartFamily {
  if (alias.startsWith("filtre-")) return "Filtres";
  if (/frein|abs/.test(alias)) return "Freinage";
  if (/embrayage|cardan|volant-moteur/.test(alias)) return "Transmission";
  if (/direction|suspension|amortisseur/.test(alias))
    return "Direction et suspension";
  if (/climatisation/.test(alias)) return "Climatisation";
  return "Moteur et électricité";
}

export interface BrandGamme {
  id: number;
  name: string;
  alias: string;
  img: string | null;
  family: PartFamily;
  href: string;
}

/** Ordre éditorial des six raccourcis de la maquette, sans classement de ventes. */
const SHORTCUT_IDS = [82, 2, 8, 9, 7, 13];

/** Gammes ajoutées par la maquette à celles déjà servies pour la marque. */
const COMPLEMENTS = [
  { pg_id: 402, pg_name: "Plaquette de frein", pg_alias: "plaquette-de-frein" },
  { pg_id: 854, pg_name: "Amortisseur", pg_alias: "amortisseur" },
  { pg_id: 479, pg_name: "Kit d'embrayage", pg_alias: "kit-d-embrayage" },
  {
    pg_id: 188,
    pg_name: "Ressort de suspension",
    pg_alias: "ressort-de-suspension",
  },
].map((g) => ({ ...g, pg_img: `${g.pg_alias}.webp` }));

type GammeSource = Pick<PopularGamme, "pg_name" | "pg_alias"> & {
  pg_id?: number | string;
  pg_img?: string | null;
};

export function buildBrandGammes(
  gammes: PopularGamme[],
  parts: PopularPart[],
): BrandGamme[] {
  const byId = new Map<number, BrandGamme>();
  const sources = [
    ...gammes,
    ...parts,
    ...COMPLEMENTS,
  ] as unknown as GammeSource[];
  for (const g of sources) {
    const id = Number(g.pg_id);
    if (!id || byId.has(id)) continue;
    byId.set(id, {
      id,
      name: g.pg_name,
      alias: g.pg_alias,
      img: g.pg_img && g.pg_img !== "no.webp" ? g.pg_img : null,
      family: partFamily(g.pg_alias),
      href: `/pieces/${g.pg_alias}-${id}.html`,
    });
  }
  const rank = (g: BrandGamme) => {
    const i = SHORTCUT_IDS.indexOf(g.id);
    return i === -1 ? SHORTCUT_IDS.length : i;
  };
  return [...byId.values()].sort((a, b) => rank(a) - rank(b));
}
