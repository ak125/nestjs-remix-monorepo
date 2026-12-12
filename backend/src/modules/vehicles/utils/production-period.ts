/**
 * Période de production d'une motorisation (`type_year_from` / `type_year_to`,
 * colonnes TEXT).
 *
 * Règle unique, partagée par la liste des modèles et celle des motorisations :
 * un modèle proposé pour une année a donc toujours au moins une motorisation
 * pour cette année.
 *
 * - bornes comprises : début ≤ année ≤ fin ;
 * - borne absente ou illisible : période ouverte de ce côté. La base ne distingue
 *   pas « encore produit » de « fin inconnue », et masquer le véhicule d'un client
 *   est pire qu'en proposer un de trop.
 */
export interface ProductionPeriod {
  type_year_from?: string | number | null;
  type_year_to?: string | number | null;
}

export function isProducedInYear(
  period: ProductionPeriod,
  year: number,
): boolean {
  const from = parseInt(String(period.type_year_from), 10) || 0;
  const to = parseInt(String(period.type_year_to), 10) || 9999;
  return from <= year && year <= to;
}
