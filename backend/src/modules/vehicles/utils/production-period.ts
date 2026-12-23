import { VEHICLE_CATALOG_MIN_YEAR } from '@repo/database-types';
import type {
  PaginationOptions,
  VehicleResponse,
} from '../types/vehicle.types';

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

export interface ModelPeriod {
  modele_year_from?: string | number | null;
  modele_year_to?: string | number | null;
}

/** Réponse vide qualifiée : aucun choix avant le plancher du catalogue. */
export const BELOW_CATALOG_FLOOR = {
  code: 'YEAR_BELOW_CATALOG_FLOOR',
  message: `Catalogue à partir de l'année ${VEHICLE_CATALOG_MIN_YEAR}`,
} as const;

export function isBelowCatalogFloor(year: number | undefined): boolean {
  return year !== undefined && year < VEHICLE_CATALOG_MIN_YEAR;
}

export function emptyBelowCatalogFloor(page = 0, limit = 50) {
  return {
    success: true,
    data: [],
    total: 0,
    page,
    limit,
    ...BELOW_CATALOG_FLOOR,
  };
}

/** L'intervalle touche-t-il l'année demandée ou, sans année, le catalogue ? */
function reachesCatalog(
  period: ProductionPeriod,
  year: number | undefined,
): boolean | undefined {
  if (isBelowCatalogFloor(year)) return false;
  const from = productionBound(period.type_year_from) || 0;
  return isProducedInYear(
    period,
    year ?? Math.max(VEHICLE_CATALOG_MIN_YEAR, from),
  );
}

/**
 * Règle commerciale unique (décision 324) : une motorisation est proposée si sa
 * période de production touche l'année demandée ou, sans année, le catalogue.
 *
 * Une fin absente ne prouve pas que la production continue : un type commencé
 * avant le plancher et sans fin reste « période à prouver », donc non proposé.
 * `undefined` signale une période illisible, comme `isProducedInYear`.
 */
export function isOfferedInCatalog(
  type: ProductionPeriod,
  year?: number,
): boolean | undefined {
  const reaches = reachesCatalog(type, year);
  if (!reaches) return reaches;
  return (
    productionBound(type.type_year_to) !== undefined ||
    (productionBound(type.type_year_from) ?? 0) >= VEHICLE_CATALOG_MIN_YEAR
  );
}

/**
 * Un modèle sans date de fin n'est pas écarté ici : ses motorisations portent la
 * preuve. Un modèle arrêté avant le plancher l'est, même si une motorisation
 * rattachée est postérieure (conflit de parent, jamais une vie prolongée).
 */
export function isModelInCatalog(
  model: ModelPeriod,
  year?: number,
): boolean | undefined {
  return reachesCatalog(
    {
      type_year_from: model.modele_year_from,
      type_year_to: model.modele_year_to,
    },
    year,
  );
}

/** Identifiant de marque, texte dans auto_type et nombre dans auto_modele. */
export function vehicleBrandId(value: unknown): number | undefined {
  const text = typeof value === 'number' ? String(value) : value;
  if (typeof text !== 'string' || !/^0*[1-9][0-9]*$/.test(text.trim()))
    return undefined;
  return Number(text);
}

/**
 * Motorisation rattachée à un modèle d'une autre marque : jamais proposée. Une
 * marque absente ou illisible ne prouve pas l'erreur, la motorisation reste.
 */
export function isFromOtherBrand(
  typeBrand: unknown,
  modelBrand: unknown,
): boolean {
  const type = vehicleBrandId(typeBrand);
  const model = vehicleBrandId(modelBrand);
  return type !== undefined && model !== undefined && type !== model;
}

/** Motorisation lue avec son modèle : les deux périodes doivent convenir. */
export function isVehicleOffered(
  row: ProductionPeriod & { auto_modele?: unknown },
  year?: number,
): boolean | undefined {
  const type = isOfferedInCatalog(row, year);
  const model = isModelInCatalog((row.auto_modele ?? {}) as ModelPeriod, year);
  if (type === false || model === false) return false;
  return type && model;
}

/** Années proposables d'une motorisation, la plus récente en premier. */
export function catalogYears(
  type: ProductionPeriod,
  model: ModelPeriod = {},
): number[] {
  const years: number[] = [];
  for (
    let year = new Date().getFullYear();
    year >= VEHICLE_CATALOG_MIN_YEAR;
    year--
  ) {
    if (isOfferedInCatalog(type, year) && isModelInCatalog(model, year))
      years.push(year);
  }
  return years;
}

/** PostgREST plafonne une réponse à 1 000 lignes. */
const READ_BATCH = 1000;

/**
 * Lit toutes les lignes, applique la règle, puis seulement compte et découpe.
 * `read` doit poser un ordre total pour que deux lots ne se chevauchent pas.
 */
export async function readCatalogPage<T>(
  read: (
    from: number,
    to: number,
  ) => PromiseLike<{ data: T[] | null; error: unknown }>,
  offered: (row: T) => boolean | undefined,
  { page = 0, limit = 50, year }: PaginationOptions,
): Promise<VehicleResponse<T>> {
  const kept: T[] = [];
  let excluded = false;
  let incomplete = false;
  for (let from = 0; ; from += READ_BATCH) {
    const { data, error } = await read(from, from + READ_BATCH - 1);
    if (error) throw error;
    for (const row of data ?? []) {
      const matches = offered(row);
      if (matches) kept.push(row);
      else if (matches === undefined) incomplete = true;
      else excluded = true;
    }
    if (!data || data.length < READ_BATCH) break;
  }
  return {
    success: true,
    data: kept.slice(page * limit, (page + 1) * limit),
    total: kept.length,
    page,
    limit,
    ...(incomplete ? { incomplete } : {}),
    ...(!kept.length && excluded && year === undefined
      ? BELOW_CATALOG_FLOOR
      : {}),
  };
}
