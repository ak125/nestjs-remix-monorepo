/**
 * Politique de retour — SOURCE UNIQUE, tenue à côté de la politique de port.
 *
 * Lecteurs :
 *   - le frontend, qui reçoit `publicReturnPolicy()` par le port applicatif
 *     (`RemixApplicationPort.getReturnPolicy`) — il ne porte aucune valeur :
 *     bandeaux du site, FAQ de repli et données structurées
 *     (`hasMerchantReturnPolicy`) ;
 *   - la FAQ du support (`FaqService`) et l'e-mail de bienvenue (`MailService`),
 *     par `returnFaqAnswer()` et `RETURN_POLICY` ;
 *   - la page légale « Garantie et Retour » (`___legal_pages`, alias `gcrg`)
 *     reprend le même texte par une migration relue par le département 18.
 *
 * Décision de Marwane du 24 décembre 2026 (question 167, mandat ND) : retour
 * possible 14 jours calendaires après réception, au lieu de 30.
 * Décision du 17 novembre 2026 (mandat BJ), inchangée : frais de renvoi à la
 * charge du client, sauf pièce défectueuse ou erreur de notre part ;
 * remboursement par le moyen de paiement d'origine.
 *
 * Ces délais sont ceux que le site AFFICHE. Aucune règle qui traite une demande
 * de retour ne les lit : les commandes passées avant la mise en ligne du délai de
 * 14 jours gardent les 30 jours promis.
 *
 * Emplacement : sous `backend/src/modules/cart/`, donc sous CODEOWNERS (@ak125).
 * Le schéma est vérifié au chargement du module ET par
 * `return-policy.config.test.ts` en CI.
 */
import { z } from 'zod';

export const ReturnPolicySchema = z
  .object({
    /** Pays où la politique s'applique (ISO 3166-1 alpha-2). */
    country: z.literal('FR'),
    /** Jours, comptés à partir de la réception, pour retourner un produit. */
    returnWindowDays: z.number().int().positive(),
    /** Jours pour renvoyer la pièce après nous avoir prévenus. */
    returnShipmentDays: z.number().int().positive(),
    /** Jours pour rembourser après la demande du client. */
    refundDays: z.number().int().positive(),
    /**
     * Comment le produit revient : par envoi postal à l'adresse du service
     * retour (procédure de la page `gcrg`, relevée le 17/11/2026).
     */
    returnMethod: z.literal('by_mail'),
    /** Qui paie le retour dans le cas général. */
    returnFeesPaidBy: z.literal('customer'),
    /** Cas où le retour n'est pas à la charge du client. */
    returnFeesWaivedFor: z
      .array(z.enum(['item_defect', 'seller_error']))
      .nonempty(),
    /** Moyen de remboursement. */
    refundMethod: z.literal('original_payment_method'),
  })
  .strict();

export type ReturnPolicy = z.infer<typeof ReturnPolicySchema>;

/** Un schéma invalide arrête le chargement du module : pas de valeur de repli. */
export const RETURN_POLICY: Readonly<ReturnPolicy> = Object.freeze(
  ReturnPolicySchema.parse({
    country: 'FR',
    returnWindowDays: 14,
    returnShipmentDays: 14,
    refundDays: 14,
    returnMethod: 'by_mail',
    returnFeesPaidBy: 'customer',
    returnFeesWaivedFor: ['item_defect', 'seller_error'],
    refundMethod: 'original_payment_method',
  }),
);

/** Ce que le frontend reçoit. */
export interface PublicReturnPolicy {
  country: 'FR';
  returnWindowDays: number;
  returnShipmentDays: number;
  refundDays: number;
  returnMethod: 'by_mail';
  returnFeesPaidBy: 'customer';
  returnFeesWaivedFor: Array<'item_defect' | 'seller_error'>;
  refundMethod: 'original_payment_method';
}

const WAIVER_WORDING: Record<
  ReturnPolicy['returnFeesWaivedFor'][number],
  string
> = {
  item_defect: 'pièce défectueuse',
  seller_error: 'erreur de notre part',
};

/**
 * Réponse publique à « Comment retourner un produit ? ». Même formulation que
 * la FAQ de repli du frontend (`frontend/app/utils/return-policy-wording.ts`) et
 * que les pages légales (CGV, « Garantie et retours »). Le retour n'est jamais
 * présenté comme gratuit.
 */
export function returnFaqAnswer(): string {
  const waivers = RETURN_POLICY.returnFeesWaivedFor.map(
    (w) => WAIVER_WORDING[w],
  );
  return (
    `Vous disposez de ${RETURN_POLICY.returnWindowDays} jours calendaires après réception pour changer d'avis, sans donner de motif. ` +
    `Vérifiez la pièce avant de la monter : vous pouvez ouvrir la boîte. ` +
    `Si la pièce revient montée, abîmée ou incomplète, nous la contrôlons et nous déduisons du remboursement ` +
    `la valeur qu'elle a perdue, jusqu'au prix entier si elle n'a plus aucune valeur. ` +
    `Cette déduction ne s'applique pas ${waivers.map((w) => `à une ${w}`).join(' ni ')}. ` +
    `Frais de renvoi à votre charge, sauf ${waivers.join(' ou ')}. ` +
    `Renvoyez la pièce dans les ${RETURN_POLICY.returnShipmentDays} jours après nous avoir prévenus. ` +
    `Nous vous remboursons dans les ${RETURN_POLICY.refundDays} jours après votre demande, livraison standard comprise. ` +
    `Nous pouvons attendre d'avoir reçu la pièce ou la preuve de son envoi. ` +
    `Le remboursement est effectué par le moyen de paiement utilisé lors de la commande.`
  );
}

export function publicReturnPolicy(): PublicReturnPolicy {
  return {
    country: RETURN_POLICY.country,
    returnWindowDays: RETURN_POLICY.returnWindowDays,
    returnShipmentDays: RETURN_POLICY.returnShipmentDays,
    refundDays: RETURN_POLICY.refundDays,
    returnMethod: RETURN_POLICY.returnMethod,
    returnFeesPaidBy: RETURN_POLICY.returnFeesPaidBy,
    returnFeesWaivedFor: [...RETURN_POLICY.returnFeesWaivedFor],
    refundMethod: RETURN_POLICY.refundMethod,
  };
}
