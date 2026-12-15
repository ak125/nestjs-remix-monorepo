/** Une borne manquante laisse la période ouverte. Une valeur corrompue
 * doit rester distinguable d'une vraie absence de résultat. */
export interface ProductionPeriod {
  type_year_from?: string | number | null;
  type_year_to?: string | number | null;
}

function productionBound(value: unknown): number | undefined {
  if (value == null || value === 0) return undefined;
  const text = typeof value === 'string' ? value.trim() : value;
  if (typeof text === 'string' && /^0*$/.test(text)) return undefined;
  // Une année seule, ou une date ISO dont on retient l’année comme dans le sélecteur.
  if (typeof text === 'string' || typeof text === 'number') {
    const match = /^([1-9][0-9]{3})(?:-(0[1-9]|1[0-2])(?:-([0-9]{2}))?)?$/.exec(
      String(text),
    );
    if (match) {
      const year = Number(match[1]);
      if (!match[3]) return year;
      const lastDay = new Date(
        Date.UTC(year, Number(match[2]), 0),
      ).getUTCDate();
      if (Number(match[3]) >= 1 && Number(match[3]) <= lastDay) return year;
    }
  }
  return Number.NaN;
}

export function isProducedInYear(
  period: ProductionPeriod,
  year: number,
): boolean | undefined {
  const from = productionBound(period.type_year_from) ?? 0;
  const to = productionBound(period.type_year_to) ?? 9999;
  if (Number.isNaN(from) || Number.isNaN(to) || from > to) return undefined;
  return from <= year && year <= to;
}
