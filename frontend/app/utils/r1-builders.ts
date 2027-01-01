/**
 * R1 ROUTER — Fonctions pures pour construire les données de la page gamme.
 * Extraits de pieces.$slug.tsx pour testabilité et lisibilité.
 */
import { SITE_CONFIG } from "~/config/site";
import { type GammePagePurchaseGuideData } from "~/types/gamme-page-contract.types";
import { type R1ImagesBySlot, type R1ImageSlot } from "~/types/r1-images.types";
import { dedupeStrings } from "~/utils/dedupe-strings";
import { validateFaqItems } from "~/utils/faq-validator";
import { resolveR1Faq } from "~/utils/r1-faq-merge";
import { buildCanonicalUrl } from "~/utils/seo/canonical";
import { SHIPPING_DELAY } from "~/utils/shipping-delay";

/** Emplacements dont la page R1 affiche la photo ; l'image de partage (OG) n'est pas dans la page. */
const SHOWN_R1_SLOTS: R1ImageSlot[] = ["HERO", "TYPES"];

/** Photo de partage : celle prévue pour (OG), sinon celle du haut. Partagée sans texte à côté,
 * donc jamais une image qui doit porter la mention d'IA. */
export const r1ShareSlot = (images?: R1ImagesBySlot) => {
  const marked = new Set(
    Object.values(images ?? {}).flatMap((slot) =>
      slot.aiMention ? [slot.path] : [],
    ),
  );
  return [images?.OG, images?.HERO].find(
    (slot) => slot?.path && !marked.has(slot.path),
  );
};

/** Photos retirées de la page : un texte est dessiné dans l'image. La ligne en base peut
 * encore les désigner, ou une réponse gardée en cache. Une autre adresse s'affiche. */
const WITHDRAWN_R1_IMAGES = new Set([
  "articles/gammes-produits/r1/filtre-a-huile-2.webp",
]);

export const withoutWithdrawnR1Images = (
  images?: R1ImagesBySlot,
): R1ImagesBySlot | undefined =>
  images &&
  Object.fromEntries(
    Object.entries(images).filter(
      ([, image]) => !WITHDRAWN_R1_IMAGES.has(image.path),
    ),
  );

/** Une photo affichée sur la page R1 a un auteur à citer. */
export const hasShownR1ImageCredits = (images?: R1ImagesBySlot): boolean =>
  SHOWN_R1_SLOTS.some((slot) => images?.[slot]?.credited);

// ─── Types ───────────────────────────────────────────────────────────

interface MotorItem {
  marque_name: string;
  modele_name: string;
  type_name: string;
  link: string;
  engine_code?: string;
}

interface FaqItem {
  question: string;
  answer: string;
}

interface MotorSchemaItem {
  marque_name: string;
  modele_name: string;
  type_name: string;
  link: string;
}

// ─── R1 Purchase Guide: strict subset ────────────────────────────────

/** Only the purchase guide fields allowed on R1 (gamme router page).
 *  Any field NOT listed here is R3/R5 territory. */
export interface R1PurchaseGuideData {
  arguments?: Array<{ title?: string; content?: string; icon?: string }>;
  h1Override?: string | null;
  h2Overrides?: Record<string, string> | null;
  heroSubtitle?: string | null;
  compatErrors?: string[] | null;
  faq?: Array<{ question: string; answer: string }> | null;
  microSeoBlock?: string | null;
  compatibilitiesIntro?: string | null;
  equipementiersLine?: string | null;
  familyCrossSellIntro?: string | null;
  safeTableRows?: Array<{ element: string; howToCheck: string }> | null;
  selectorMicrocopy?: string[] | null;
}

/** Picks only R1-safe fields, renames antiMistakes → compatErrors. */
export function sanitizePurchaseGuideForR1(
  raw?: GammePagePurchaseGuideData | null,
): R1PurchaseGuideData | undefined {
  if (!raw) return undefined;
  return {
    arguments: raw.arguments,
    h1Override: raw.h1Override,
    h2Overrides: raw.h2Overrides ?? null,
    heroSubtitle: raw.heroSubtitle,
    compatErrors: raw.antiMistakes,
    faq: raw.faq,
    microSeoBlock: raw.microSeoBlock,
    compatibilitiesIntro: raw.compatibilitiesIntro,
    equipementiersLine: raw.equipementiersLine,
    familyCrossSellIntro: raw.familyCrossSellIntro,
    safeTableRows: raw.safeTableRows,
    selectorMicrocopy: raw.selectorMicrocopy ?? null,
  };
}

// ─── 1. Breadcrumbs ──────────────────────────────────────────────────

export function buildR1Breadcrumbs(pgName: string) {
  return [
    { label: "Accueil", href: "/" },
    { label: "Pièces Auto", href: "/pieces" },
    { label: pgName || "Pièce", current: true as const },
  ];
}

// ─── 2. Proof Data ───────────────────────────────────────────────────

export function buildProofData(params: {
  motorItems: MotorItem[];
  equipNames: string[];
  allYears: number[];
  /** Autoritative count from backend RPC (cgc_level_3) */
  motorisationsCount?: number;
}) {
  const { motorItems, equipNames, allYears, motorisationsCount } = params;

  // A) motorisationsCount : vrai chiffre du backend, sinon items.length
  const count = motorisationsCount ?? motorItems.length;

  // B) modelsCount : couples uniques (marque_name, modele_name)
  const modelsCount = new Set(
    motorItems.map((m) => `${m.marque_name}|${m.modele_name}`),
  ).size;

  // C) periodeRange : garde-fous (au moins 2 années, pas de span suspect)
  const minYear = allYears.length ? Math.min(...allYears) : 0;
  const maxYear = allYears.length ? Math.max(...allYears) : 0;
  const yearSpan = maxYear - minYear;
  const periodeRange =
    allYears.length >= 2 && !(yearSpan > 40 && count < 50)
      ? `${minYear} – ${maxYear}`
      : "";

  return {
    topMarques: dedupeStrings(
      motorItems.map((m) => m.marque_name).filter(Boolean),
    ).slice(0, 3),
    topEquipementiers: dedupeStrings(equipNames).slice(0, 4),
    motorisationsCount: count,
    modelsCount,
    periodeRange,
    topMotorCodes: [
      ...new Set(motorItems.map((m) => m.engine_code).filter(Boolean)),
    ].slice(0, 3) as string[],
  };
}

// ─── 3. JSON-LD @graph ───────────────────────────────────────────────

export function buildGammeJsonLd(params: {
  pgName: string;
  pgPic?: string | null;
  canonicalUrl: string;
  gammeId: number;
  motorisationsSchema?: MotorSchemaItem[];
  faq?: FaqItem[] | null;
  fallbackFaq?: FaqItem[];
  visibleFaq?: FaqItem[];
}) {
  const {
    pgName,
    pgPic,
    canonicalUrl,
    gammeId,
    motorisationsSchema,
    faq,
    fallbackFaq = [],
  } = params;

  // Quand la route a déjà résolu la liste, ne pas ajouter de questions
  // de secours, même si la liste affichée est vide.
  const cappedFaq =
    params.visibleFaq ?? validateFaqItems(resolveR1Faq(faq, fallbackFaq).items);

  return {
    "@context": "https://schema.org",
    "@graph": [
      // 1️⃣ CollectionPage
      {
        "@type": "CollectionPage",
        "@id": canonicalUrl,
        name: pgName,
        url: canonicalUrl,
        ...((motorisationsSchema?.length || 0) > 0 && {
          mainEntity: { "@id": `${canonicalUrl}#list` },
        }),
        about: {
          "@type": "Thing",
          name: pgName,
          identifier: `gamme-${gammeId}`,
        },
        ...(pgPic && { image: pgPic }),
        breadcrumb: {
          "@type": "BreadcrumbList",
          itemListElement: [
            {
              "@type": "ListItem",
              position: 1,
              name: "Accueil",
              item: "https://www.automecanik.com",
            },
            {
              "@type": "ListItem",
              position: 2,
              name: "Pièces Auto",
              item: "https://www.automecanik.com/pieces",
            },
            {
              "@type": "ListItem",
              position: 3,
              name: pgName || "Pièce auto",
              item: canonicalUrl,
            },
          ],
        },
      },
      // 2️⃣ ItemList — seulement si des items valides existent (évite Rich Results FAIL)
      ...((motorisationsSchema?.length ?? 0) > 0 &&
      motorisationsSchema![0]?.marque_name
        ? [
            {
              "@type": "ItemList",
              "@id": `${canonicalUrl}#list`,
              name: `${pgName || "Pièce auto"} - Véhicules compatibles`,
              numberOfItems: motorisationsSchema!.length,
              itemListElement: motorisationsSchema!.map((item, index) => ({
                "@type": "ListItem",
                position: index + 1,
                name: `${pgName || "Pièce"} ${item.marque_name || ""} ${item.modele_name || ""} ${item.type_name || ""}`.trim(),
                url: item.link
                  ? buildCanonicalUrl({
                      baseUrl: item.link,
                      includeHost: true,
                    })
                  : canonicalUrl,
              })),
            },
          ]
        : []),
      // 3️⃣ FAQPage
      ...(cappedFaq.length > 0
        ? [
            {
              "@type": "FAQPage",
              mainEntity: cappedFaq
                .filter((item) => item.question?.trim() && item.answer?.trim())
                .map((item) => ({
                  "@type": "Question",
                  name: item.question.trim(),
                  acceptedAnswer: {
                    "@type": "Answer",
                    text: item.answer.trim(),
                  },
                })),
            },
          ]
        : []),
      // 4️⃣ Organization
      {
        "@type": "Organization",
        "@id": "https://www.automecanik.com/#organization",
        name: "Automecanik",
        url: "https://www.automecanik.com",
        logo: SITE_CONFIG.logo.url,
        contactPoint: {
          "@type": "ContactPoint",
          telephone: SITE_CONFIG.contact.phone.raw,
          email: "contact@automecanik.com",
          contactType: "Service Client",
          areaServed: "FR",
          availableLanguage: ["French"],
        },
        sameAs: [
          "https://www.facebook.com/Automecanik63",
          "https://www.instagram.com/automecanik.co",
          "https://www.youtube.com/@automecanik8508",
        ],
      },
    ],
  };
}

// ─── 4. Hero Props ───────────────────────────────────────────────────

export function buildHeroProps(params: {
  purchaseGuideArgs?: Array<{ title?: string }>;
  motorisationsCount?: number;
}) {
  const { purchaseGuideArgs, motorisationsCount } = params;
  const defaultBadges = [
    "300 000+ pièces",
    SHIPPING_DELAY,
    "Paiement sécurisé",
  ];
  return {
    badges:
      purchaseGuideArgs?.length === 4
        ? purchaseGuideArgs.map((a) => a.title || "")
        : defaultBadges,
    subtitle:
      motorisationsCount && motorisationsCount > 0
        ? `${motorisationsCount} motorisations compatibles`
        : undefined,
  };
}

// ─── 5. Bloc « marques » : titre et bouton ───────────────────────────

/**
 * Titre du bloc et libellé de son bouton, d'après ce que le bloc affiche.
 * Sans liste de marques, ils ne nomment ni marques ni prix. null = rien à
 * afficher : ni bloc, ni bouton.
 */
export function buildOfferLabels(params: {
  hasBrands: boolean;
  hasPriceAdvice: boolean;
  priceSection: string[];
}): { title: string; nav: string } | null {
  const { hasBrands, hasPriceAdvice, priceSection } = params;
  if (!hasBrands) {
    return hasPriceAdvice || priceSection.length > 0
      ? { title: "Bien comparer", nav: "Bien comparer" }
      : null;
  }
  const headings = priceSection
    .map((part) => /^\s*<h3[^>]*>([\s\S]*?)<\/h3>/i.exec(part)?.[1] ?? "")
    .join(" ");
  const hasPrice =
    hasPriceAdvice || /\bprix\b|tarif|co[uû]t|budget|devis/i.test(headings);
  const before = [
    /qualit[eé]/i.test(headings) && "qualité",
    hasPrice && "prix",
  ].filter(Boolean);
  const title = before.length ? `${before.join(", ")} et marques` : "marques";
  return {
    title: title.charAt(0).toUpperCase() + title.slice(1),
    nav: hasPrice ? "Prix & Marques" : "Marques",
  };
}

/**
 * Retire les balises d'un libellé rendu comme texte (titre principal R1), sans décodage ni
 * troncature. Répété jusqu'à stabilité : aucune balise ne peut se reconstituer.
 */
export function stripTags(html: string): string {
  let text = html;
  let previous: string;
  do {
    previous = text;
    text = text.replace(/<[^>]*>/g, "");
  } while (text !== previous);
  return text;
}
