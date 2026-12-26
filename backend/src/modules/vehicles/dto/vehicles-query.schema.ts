import { z } from 'zod';

import { PositiveIntParamSchema } from '../../../common/schemas/numeric-param.schema';

/**
 * Schéma Zod canonique des **query params** du controller `vehicles`.
 *
 * Couvre les 4 endpoints qui appelaient l'ancien `parseQueryParams()` :
 *   - GET /api/vehicles/brands
 *   - GET /api/vehicles/brands/:brandId/models
 *   - GET /api/vehicles/brands/:brandId/years
 *   - GET /api/vehicles/models/:modelId/types
 *
 * Anti-bricolage strict : tout query param non-conforme (NaN, string vide,
 * format invalide, hors borne) → BadRequestException 400. Aucun coalesce
 * silencieux ni keep-original-on-NaN.
 *
 * Incident racine : Sentry 2026-05-23, `GET /api/vehicles/brands/:brandId/models`
 * crashait en `invalid input syntax for type smallint: "NaN"` (PROD) parce que
 * `parseInt(query.year, 10)` propageait `NaN` au SQL (cast `marque_id::SMALLINT`
 * en migration `20260421_vehicle_page_cache_inline_and_drop_legacy.sql`). Le
 * path param `:brandId` était déjà protégé par `PositiveIntParamPipe` ; seul le
 * trou côté query restait à fermer.
 *
 * Conventions :
 *   - `z.strictObject` → rejette tout champ inconnu (anti-bricolage)
 *   - Chaque champ string traite `""` comme absent (préprocesseur)
 *   - `limit` réutilise `PositiveIntParamSchema` (borne int4 canon, ≥ 1 — un
 *     `limit=0` n'a pas de sens sémantique pour une page de résultats)
 *   - `page` utilise un schema dédié non-négatif (0-indexed offset canon,
 *     contrat avec `vehicle-models.service.ts` qui calcule `offset = page * limit`).
 *     Régression 2026-05-23 fermée : `PositiveIntParamSchema` rejetait `'0'`,
 *     ce qui cassait 100% des appels `VehicleSelector` (`page: 0` envoyé par
 *     `frontend/app/services/api/enhanced-vehicle.api.ts` → 400 silencieux).
 *   - `year` borné 1900-2100 (range humain raisonnable, suffisamment large)
 *
 * Sortie typée = `VehiclesQueryDto`, compatible runtime avec l'interface
 * `VehiclePaginationDto` ([./vehicles.dto.ts](./vehicles.dto.ts)).
 */

const optionalString = z.preprocess(
  (v) => (typeof v === 'string' && v.trim() === '' ? undefined : v),
  z.string().min(1).max(200).optional(),
);

const optionalPositiveIntFromString = z.preprocess(
  (v) => (typeof v === 'string' && v.trim() === '' ? undefined : v),
  PositiveIntParamSchema.optional(),
);

// `page` = offset pagination 0-indexed (contrat consommateur
// `vehicle-models.service.ts` : `offset = page * limit`). Doit accepter `'0'`
// (première page canon) en plus des entiers positifs, tout en gardant la même
// rigueur anti-bricolage (rejette `'-1'`, `'00'`, `'NaN'`, `'+0'`, espaces,
// hex, scientifique, leading zeros). Borne max = int4 (alignée sur
// `PositiveIntParamSchema`).
const optionalNonNegativeIntFromString = z.preprocess(
  (v) => (typeof v === 'string' && v.trim() === '' ? undefined : v),
  z
    .string()
    .regex(/^(0|[1-9]\d*)$/, {
      message: 'Must be a non-negative integer without leading zero',
    })
    .transform(Number)
    .pipe(
      z
        .number()
        .finite()
        .int()
        .min(0, { message: 'Out of int4 range (min 0)' })
        .max(2147483647, { message: 'Out of int4 range (max 2147483647)' }),
    )
    .optional(),
);

const yearSchema = z.preprocess(
  (v) => (typeof v === 'string' && v.trim() === '' ? undefined : v),
  z
    .string()
    .regex(/^[1-9]\d{3}$/, {
      message: 'year must be a 4-digit positive integer',
    })
    .transform(Number)
    .pipe(
      z
        .number()
        .int()
        .min(1900, { message: 'year must be >= 1900' })
        .max(2100, { message: 'year must be <= 2100' }),
    )
    .optional(),
);

const booleanFromStringEnum = z.preprocess(
  (v) => (typeof v === 'string' && v.trim() === '' ? undefined : v),
  z
    .enum(['true', 'false'])
    .transform((v) => v === 'true')
    .optional(),
);

/**
 * Année seule, pour les recherches qui acceptent déjà d'autres paramètres
 * (`q`, `typeId`…) : une année illisible est refusée, jamais ignorée.
 */
export const VehicleYearQuerySchema = z.object({ year: yearSchema });

export type VehicleYearQueryDto = z.infer<typeof VehicleYearQuerySchema>;

export const VehiclesQuerySchema = z
  .strictObject({
    search: optionalString,
    brandId: optionalString,
    modelId: optionalString,
    typeId: optionalString,
    year: yearSchema,
    limit: optionalPositiveIntFromString,
    page: optionalNonNegativeIntFromString,
    includeAll: booleanFromStringEnum,
    includeHistorical: booleanFromStringEnum,
  })
  .transform((parsed) => ({
    search: parsed.search,
    brandId: parsed.brandId,
    modelId: parsed.modelId,
    typeId: parsed.typeId,
    year: parsed.year,
    limit: parsed.limit,
    page: parsed.page,
    includeAll: parsed.includeAll ?? false,
    includeHistorical: parsed.includeHistorical ?? false,
  }));

export type VehiclesQueryDto = z.infer<typeof VehiclesQuerySchema>;
