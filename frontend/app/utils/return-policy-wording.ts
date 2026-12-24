/**
 * Formulations publiques de la politique de retour (mandat BJ, complément du
 * 18/11/2026). Le délai, les frais et le moyen de remboursement viennent de la
 * règle servie par le backend (`useReturnPolicy()`, source unique
 * `backend/src/modules/cart/config/return-policy.config.ts`) : ces fonctions
 * n'en portent aucune valeur, elles l'écrivent.
 *
 * Quand la règle n'a pas pu être lue (`null`), l'appelant n'affiche rien sur
 * les retours : aucune de ces fonctions n'est appelée.
 *
 * Aucune formulation ne présente le retour comme gratuit : il est à la charge
 * du client, sauf pièce défectueuse ou erreur de notre part.
 */
import { type ReturnPolicyResult } from "~/utils/remix-application-port";

const WAIVER_WORDING: Record<
  ReturnPolicyResult["returnFeesWaivedFor"][number],
  string
> = {
  item_defect: "pièce défectueuse",
  seller_error: "erreur de notre part",
};

/** « Retours 14 jours ». */
export function returnWindowLabel(policy: ReturnPolicyResult): string {
  return `Retours ${policy.returnWindowDays} jours`;
}

/** « Frais de renvoi à votre charge, sauf pièce défectueuse ou erreur de notre part ». */
export function returnFeesWording(policy: ReturnPolicyResult): string {
  const waivers = policy.returnFeesWaivedFor.map((w) => WAIVER_WORDING[w]);
  return waivers.length > 0
    ? `Frais de renvoi à votre charge, sauf ${waivers.join(" ou ")}`
    : "Frais de renvoi à votre charge";
}

/**
 * Règle de retour complète, en deux paragraphes comme dans les CGV : le droit de
 * changer d'avis, puis le renvoi et le remboursement.
 */
export function returnRulesParagraphs(
  policy: ReturnPolicyResult,
): [string, string] {
  const exceptions = policy.returnFeesWaivedFor
    .map((w) => `à une ${WAIVER_WORDING[w]}`)
    .join(" ni ");
  return [
    `Vous disposez de ${policy.returnWindowDays} jours calendaires après réception pour changer d'avis, sans donner de motif. ` +
      `Vérifiez la pièce avant de la monter : vous pouvez ouvrir la boîte. ` +
      `Si la pièce revient montée, abîmée ou incomplète, nous la contrôlons et nous déduisons du remboursement ` +
      `la valeur qu'elle a perdue, jusqu'au prix entier si elle n'a plus aucune valeur. ` +
      (exceptions ? `Cette déduction ne s'applique pas ${exceptions}. ` : "") +
      `${returnFeesWording(policy)}.`,
    `Renvoyez la pièce dans les ${policy.returnShipmentDays} jours après nous avoir prévenus. ` +
      `Nous vous remboursons dans les ${policy.refundDays} jours après votre demande, livraison standard comprise. ` +
      `Nous pouvons attendre d'avoir reçu la pièce ou la preuve de son envoi. ` +
      `Le remboursement est effectué par le moyen de paiement utilisé lors de la commande.`,
  ];
}

/** Réponse de la FAQ « Comment retourner une pièce ? ». */
export function returnFaqAnswer(policy: ReturnPolicyResult): string {
  return returnRulesParagraphs(policy).join(" ");
}
