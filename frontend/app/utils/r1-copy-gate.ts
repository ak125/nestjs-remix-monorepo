/**
 * R1 Copy Gate — neutralise le vocabulaire diagnostic/entretien
 * sur les pages R1_ROUTER (compatibilité & routing uniquement).
 *
 * Vocabulaire interdit sur R1 : liste dans R1_FORBIDDEN_PATTERNS ci-dessous
 * (états de la pièce, contrôles, intervalles et gestes de R3 et R5).
 */

import { type EditorialBlocks } from "~/utils/editorial-parser";
import { SHIPPING_DELAY } from "~/utils/shipping-delay";

const R1_FORBIDDEN_PATTERNS = [
  /\b(vérifier|contrôler|remplacer)\s+(si|s[''']|en cas|l[''']état|leurs?|régulièrement)/i,
  /\b(bruit|vibration|crissement|grincement|frotte|fuit|fuite|claque|grince|lâche)/i,
  /\b(usure|usé|usée|usées|fissuré|voilé|coincé|bloqué|tordu|cassé|mort|défaillant|défectueux|hs)\b/i,
  /\b(témoin|voyant)\s+(allumé|d[''']usure)/i,
  /\b(épaisseur|limite)\s+d[''']usure/i,
  /\btous\s+les\s+\d+\s*0{3}\s*km/i,
  /\bdurée\s+de\s+vie\b/i,
  /\bchanger\s+soi-même\b/i,
];

/** Retourne true si le texte contient du vocabulaire R3/R5 interdit sur R1 */
export function isR3R5Content(text: string): boolean {
  return R1_FORBIDDEN_PATTERNS.some((re) => re.test(text));
}

/**
 * Délai de réception annoncé (24-48h, 24/48h, 24 à 48h…), interdit sur R1. Seul le délai
 * d'expédition est vrai (décision du 12 déc. 2026) : la mention devient le libellé
 * SHIPPING_DELAY, qui n'est pas visé ici.
 */
const R1_DELIVERY_DELAY =
  /\b(?:avec\s+)?livraison\s+(?:(?:en|sous|rapide|express)\s+)*24\s*h?\s*(?:[-–/]|à)\s*48\s*h(?:eures)?\b/gi;

/** Remplace un délai de réception par le délai d'expédition, sans toucher au reste. */
export function toShippingDelay(text: string): string {
  return text.replace(R1_DELIVERY_DELAY, (mention) => {
    // Même casse que la mention remplacée, pour rester juste en milieu de phrase.
    return /^\p{Lu}/u.test(mention)
      ? SHIPPING_DELAY
      : SHIPPING_DELAY.charAt(0).toLowerCase() + SHIPPING_DELAY.slice(1);
  });
}

/** R1 oriente vers les résultats. Écarter les promesses historiques du sélecteur. */
export function hasR1SelectionClaim(text: string): boolean {
  return /100\s*%\s*compatibles?\b|compatibilité\s+(?:constructeur\s+)?(?:vérifiée|garantie)|vérifié(?:e?s?)\s+compatibles?\b|sélecteur\s+affiche\s+instantanément|code moteur[^.!?]{0,100}\bD\.2\b/i.test(
    text,
  );
}

/** Prix, délai de livraison ou stock écrits en dur : la page affiche les vrais. */
export function hasPastOffer(text: string): boolean {
  return /(?:\d\s*(?:€|euros?\b)|\b15\s*h\b|\b(?:livr(?:aison|ée?s?)|expédition)\b[^.!?]{0,60}\d+\s*(?:h|jours?)\b|\d[\d\s]*références?\s+en stock|jour même)/i.test(
    text,
  );
}

/**
 * Motorisation précise citée en exemple (« 1.5 dCi », « 90 ch vs 110 ch »). R1 reste
 * générique : la précision relève d'une page où le véhicule est choisi.
 */
export function hasEngineExample(text: string): boolean {
  return /\b\d[.,]\d\s?(?:e-?|Blue)?(?:dCi|HDi|TDI|TDCi|CDTi|CRDi|JTDm?|TCe|TSI|TFSI|THP|VTi|PureTech|EcoBoost|MultiJet)\b|\b\d{2,3}\s?ch\s+(?:vs|ou|et)\s+\d{2,3}\s?ch\b/i.test(
    text,
  );
}

/** Nettoie un texte pour R1 : retourne null si diagnostic détecté */
export function sanitizeForR1Router(
  text: string | null | undefined,
): string | null {
  if (!text?.trim()) return null;
  return isR3R5Content(text) || hasR1SelectionClaim(text)
    ? null
    : toShippingDelay(text);
}

/** Ne pas proposer une procédure d'atelier comme critère d'achat. */
export function hasWorkshopSteps(text: string): boolean {
  return /\b(?:dévisser|graisser|serrer|desserrer|déposer|démonter|remonter|débrancher|purger)\b|couple de serrage|ouverture du couvercle|remplacement étape par étape/i.test(
    text,
  );
}

/** Critères propres à la gamme, triés pour R1 ; à défaut, ceux de sa famille, tels quels. */
export function getR1ChoiceRows(
  section?: {
    source: string;
    data: Array<{ element: string; howToCheck: string }>;
  },
  gammeId?: number,
) {
  if (!section) return [];
  if (section.source === "fallback") return section.data;
  const seen = new Set<string>();
  return section.data.filter(({ element, howToCheck }) => {
    const key = element.trim().toLowerCase();
    const text = [element, howToCheck].join(" ");
    if (
      !key ||
      !howToCheck.trim() ||
      seen.has(key) ||
      hasWorkshopSteps(text) ||
      hasR1SelectionClaim(text) ||
      isR3R5Content(text) ||
      // Normes d'huile longue durée : aucune source retenue pour ce critère.
      (gammeId === 7 && /^compatibilité huile longlife$/i.test(key))
    )
      return false;
    seen.add(key);
    return true;
  });
}

/** Conserver une cible R4 déjà fournie par l’éditorial et la référence.
 * Ne pas créer de nouvelle cible à partir du nom de gamme. */
export function retainedReferenceLink(blocks: EditorialBlocks, slug?: string) {
  if (!slug || !/^[a-z0-9-]+$/.test(slug)) return null;
  const href = "/reference-auto/" + slug;
  const linked = (html: string) => html.includes(' href="' + href + '"');
  if (![...blocks.locationSection, ...blocks.unmatched].some(linked))
    return null;
  return [
    ...blocks.priceSection,
    ...blocks.chooseSection,
    ...blocks.errorsSection,
    ...blocks.referenceSection,
  ].some(linked)
    ? null
    : href;
}
