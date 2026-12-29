/**
 * Décision éditoriale du 25/12/2026, limitée à la page gamme R1.
 * Le niveau catalogue et les liens vers la pièce restent inchangés.
 */
export function isR1NoindexFollow(pgId: number | string): boolean {
  return String(pgId) === '1182'; // Butée élastique d’amortisseur
}
