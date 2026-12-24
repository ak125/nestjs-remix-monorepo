/**
 * Politique des frais de port — SOURCE UNIQUE du forfait, du seuil de gratuité
 * et du périmètre de cette gratuité.
 *
 * Tout ce qui calcule, affiche ou écrit un montant de port, un seuil de gratuité
 * ou la zone où il vaut lit ce fichier :
 *   - le calcul (`ShippingCalculatorService`, donc panier et commande) ;
 *   - le frontend, qui reçoit `publicShippingPolicy()` par le port applicatif
 *     (`RemixApplicationPort.getShippingPolicy`) — il ne porte aucune valeur ;
 *   - les consignes de rédaction (contenu, posts sociaux, règles de marque), par
 *     `freeShippingWording()`.
 *
 * Décisions : décision 75 (frais de port affichés avant paiement, grille tenue en
 * configuration, gratuité au-dessus d'un montant fixé par Marwane) ; décision de
 * Marwane du 17 novembre 2026 (mandat BJ) : forfait unique de 9,90 € TTC en France
 * métropolitaine quel que soit le poids. Décision 288 de Marwane du 12 décembre
 * 2026 (mandat IR) : port offert dès 150 € TTC ; elle remplace le seuil de 100 €
 * de la décision 282, pas le forfait. Amendement de Marwane du 22 décembre 2026
 * (mandat KP) : la gratuité ne vaut qu'en France métropolitaine hors Corse ; la
 * Corse et les DOM-TOM paient la grille au poids, sans aucun seuil de gratuité.
 * Décisions de Marwane du 24 décembre 2026 (questions 180 et 186, mandat IC-8) :
 * aucune commande n'est livrée outre-mer (`UNSERVED_ZONES`).
 *
 * Emplacement : sous `backend/src/modules/cart/`, donc sous CODEOWNERS (@ak125) —
 * changer un prix de port passe par le circuit élevé. Le schéma ci-dessous est
 * vérifié au chargement du module ET par `shipping-policy.config.test.ts` en CI.
 *
 * Corse et DOM-TOM : la grille au poids (`___xtr_delivery_ape_corse`, `_domtom1`,
 * `_domtom2`) reste l'autorité du montant, quel que soit le montant du panier
 * (amendement du 22 décembre 2026). Repli à 15,90 € si la grille est illisible :
 * décision 284. Leur règle ne porte aucun seuil : le schéma strict le refuse.
 */
import { z } from 'zod';

export type ShippingZone = 'france' | 'corse' | 'domtom1' | 'domtom2';

const amountTTC = z.number().positive().multipleOf(0.01);

/** Forfait : le poids n'entre pas dans le montant. */
const FlatRuleSchema = z
  .object({
    mode: z.literal('flat'),
    /** Port facturé sous le seuil, en euros TTC. */
    flatFeeTTC: amountTTC,
    /** Sous-total TTC à partir duquel le port est offert (borne incluse). */
    freeFromSubtotalTTC: amountTTC,
  })
  .strict();

/**
 * Grille au poids, lue en base. Aucun seuil de gratuité : le port de ces zones
 * est payant quel que soit le montant du panier, et le schéma strict refuse la
 * clé `freeFromSubtotalTTC`.
 */
const WeightGridRuleSchema = z
  .object({
    mode: z.literal('weight_grid'),
    /** Port appliqué quand la grille de la zone ne peut pas être lue. */
    gridUnavailableFeeTTC: amountTTC,
  })
  .strict();

export const ShippingPolicySchema = z
  .object({
    france: FlatRuleSchema,
    corse: WeightGridRuleSchema,
    domtom1: WeightGridRuleSchema,
    domtom2: WeightGridRuleSchema,
  })
  .strict()
  .refine(
    (policy) => policy.france.flatFeeTTC < policy.france.freeFromSubtotalTTC,
    {
      message: 'le forfait doit rester inférieur au seuil de gratuité',
    },
  );

export type ShippingPolicy = z.infer<typeof ShippingPolicySchema>;
export type FlatShippingRule = z.infer<typeof FlatRuleSchema>;
export type WeightGridShippingRule = z.infer<typeof WeightGridRuleSchema>;

/**
 * Sous-total TTC à partir duquel le port est offert. Ne vaut que pour la zone
 * `france` (France métropolitaine hors Corse).
 */
const FREE_SHIPPING_THRESHOLD_TTC = 150;

/**
 * Périmètre de la gratuité, écrit à la suite de toute promesse de port offert.
 * « En France métropolitaine » seul ne suffit pas : la Corse en fait partie et
 * n'a pas le port offert.
 */
const FREE_SHIPPING_SCOPE = 'en France métropolitaine, hors Corse';

/**
 * Le même périmètre pour le balisage JSON-LD (`addressRegion`) : les douze
 * régions du continent, codes ISO 3166-2:FR sans le préfixe « FR- ». La Corse
 * (`20R`) et les territoires d'outre-mer n'y figurent pas.
 */
const FREE_SHIPPING_REGIONS: readonly string[] = Object.freeze([
  'ARA',
  'BFC',
  'BRE',
  'CVL',
  'GES',
  'HDF',
  'IDF',
  'NAQ',
  'NOR',
  'OCC',
  'PAC',
  'PDL',
]);

/**
 * Zones où aucune commande n'est livrée : l'outre-mer (décisions de Marwane du
 * 24 décembre 2026, questions 180 et 186, mandat IC-8). Leur règle de port et
 * leurs grilles restent en place : l'administration relit des commandes passées.
 */
export const UNSERVED_ZONES: ReadonlySet<ShippingZone> = new Set<ShippingZone>([
  'domtom1',
  'domtom2',
]);

/**
 * Refus d'une adresse non servie (outre-mer, étranger). Texte unique, validé mot
 * pour mot par Marwane (24 décembre 2026, mandat IC-8 ; il remplace celui de la
 * question 73) : ne pas le reformuler. Le frontend l'affiche tel que le serveur
 * le renvoie.
 */
export const DELIVERY_REFUSED_MESSAGE =
  'Nous livrons en France métropolitaine, en Corse et à Monaco. Nous ne livrons pas à cette adresse.';

/**
 * Adresse déclarée en France dont le code n'a pas cinq chiffres : souvent un zéro
 * initial perdu (« 6000 » pour Nice). C'est une saisie à corriger, pas un refus.
 */
export const INVALID_POSTAL_CODE_MESSAGE =
  'Code postal invalide : 5 chiffres attendus.';

/**
 * Règle des zones à la grille au poids (Corse et DOM-TOM) : pas de gratuité,
 * seulement le repli quand la grille est illisible.
 */
const WEIGHT_GRID_RULE: WeightGridShippingRule = {
  mode: 'weight_grid',
  gridUnavailableFeeTTC: 15.9,
};

/** Un schéma invalide arrête le chargement du module : pas de valeur de repli. */
export const SHIPPING_POLICY: Readonly<ShippingPolicy> = Object.freeze(
  ShippingPolicySchema.parse({
    france: {
      mode: 'flat',
      flatFeeTTC: 9.9,
      freeFromSubtotalTTC: FREE_SHIPPING_THRESHOLD_TTC,
    },
    corse: { ...WEIGHT_GRID_RULE },
    domtom1: { ...WEIGHT_GRID_RULE },
    domtom2: { ...WEIGHT_GRID_RULE },
  }),
);

/**
 * Port TTC d'un panier non vide livré en France métropolitaine : le forfait sous
 * le seuil, 0 à partir du seuil. Le poids n'est pas un paramètre.
 */
export function metropolitanShippingFeeTTC(subtotalTTC: number): number {
  const { flatFeeTTC, freeFromSubtotalTTC } = SHIPPING_POLICY.france;
  // Au centime : 77,88 + 58,89 + 13,23 vaut 149,99999999999997 en flottant.
  const subtotalCents = Math.round(subtotalTTC * 100);
  return subtotalCents >= Math.round(freeFromSubtotalTTC * 100)
    ? 0
    : flatFeeTTC;
}

/**
 * Seuil de gratuité de la zone livrée, ou `null` quand la zone n'en a pas
 * (Corse et DOM-TOM : aucune promesse de port offert à afficher).
 */
export function freeShippingThresholdTTC(zone: ShippingZone): number | null {
  const rule = SHIPPING_POLICY[zone];
  return rule.mode === 'flat' ? rule.freeFromSubtotalTTC : null;
}

/**
 * Ce que le frontend reçoit : la règle de la France métropolitaine hors Corse,
 * et le périmètre à écrire à côté de toute promesse de port offert.
 */
export interface PublicShippingPolicy {
  flatFeeTTC: number;
  freeShippingThresholdTTC: number;
  freeShippingScope: string;
  freeShippingRegions: readonly string[];
}

export function publicShippingPolicy(): PublicShippingPolicy {
  return {
    flatFeeTTC: SHIPPING_POLICY.france.flatFeeTTC,
    freeShippingThresholdTTC: SHIPPING_POLICY.france.freeFromSubtotalTTC,
    freeShippingScope: FREE_SHIPPING_SCOPE,
    freeShippingRegions: FREE_SHIPPING_REGIONS,
  };
}

/**
 * Formulation exacte de la promesse de gratuité, imposée aux textes générés :
 * « Livraison gratuite dès 150€ en France métropolitaine, hors Corse ».
 */
export function freeShippingWording(): string {
  return `Livraison gratuite dès ${SHIPPING_POLICY.france.freeFromSubtotalTTC}€ ${FREE_SHIPPING_SCOPE}`;
}
