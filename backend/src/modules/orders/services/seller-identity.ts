/**
 * Mandat NB — identité du vendeur, à un seul endroit.
 *
 * Lue par le PDF (facture et avoir) et par la page du compte, qui la reçoit de
 * l'API : aucune autre copie. Le SIRET, le code APE et le téléphone de l'ancien
 * pied de facture ne sont pas repris (SIRET au chiffre de contrôle faux).
 *
 * Capital social : absent tant que `ORDER_BILLING_SELLER_CAPITAL` est vide
 * (demande du 24 déc. 2026). Rempli, il sort en petit en bas de page. Vide, il
 * ne bloque pas l'émission. Question ouverte pour le comptable :
 * docs/facturation/mentions-facture-a-valider.md.
 */
export const SELLER_CAPITAL_KEY = 'ORDER_BILLING_SELLER_CAPITAL';

export interface SellerIdentity {
  name: string;
  /** Lignes affichées sous le nom, dans l'ordre. */
  lines: string[];
  /** Mention du capital, ou null si la configuration est vide. */
  capital: string | null;
}

const SELLER_NAME = 'AUTO PIÈCES EQUIPEMENTS';
const SELLER_LINES = [
  'SASU',
  '184 avenue Aristide Briand',
  '93320 Les Pavillons-sous-Bois',
  'RCS Bobigny 820 499 994',
  'TVA FR58820499994',
] as const;

export function sellerIdentity(capital?: string | null): SellerIdentity {
  const value = capital?.trim();
  return {
    name: SELLER_NAME,
    lines: [...SELLER_LINES],
    capital: value ? `Capital social : ${value}` : null,
  };
}
