/**
 * R1 Copy Gate — neutralise le vocabulaire diagnostic/entretien
 * sur les pages R1_ROUTER (compatibilité & routing uniquement).
 *
 * Vocabulaire interdit sur R1 : liste dans R1_FORBIDDEN_PATTERNS ci-dessous
 * (états de la pièce, contrôles, intervalles et gestes de R3 et R5).
 */

import { SITE_CONFIG } from "~/config/site";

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
 * d'expédition est vrai (décision du 12 déc. 2026) : la mention devient le libellé de
 * SITE_CONFIG, qui n'est pas visé ici.
 */
const R1_DELIVERY_DELAY =
  /\b(?:avec\s+)?livraison\s+(?:(?:en|sous|rapide|express)\s+)*24\s*h?\s*(?:[-–/]|à)\s*48\s*h(?:eures)?\b/gi;

/** Remplace un délai de réception par le délai d'expédition, sans toucher au reste. */
export function toShippingDelay(text: string): string {
  return text.replace(R1_DELIVERY_DELAY, (mention) => {
    const label = SITE_CONFIG.shippingDelay;
    // Même casse que la mention remplacée, pour rester juste en milieu de phrase.
    return /^\p{Lu}/u.test(mention)
      ? label
      : label.charAt(0).toLowerCase() + label.slice(1);
  });
}

/** Nettoie un texte pour R1 : retourne null si diagnostic détecté */
export function sanitizeForR1Router(
  text: string | null | undefined,
): string | null {
  if (!text?.trim()) return null;
  return isR3R5Content(text) ? null : toShippingDelay(text);
}
