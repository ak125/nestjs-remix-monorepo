import type { DomainId } from '@repo/registry';

/**
 * VehicleOfferPort — DiagnosticDomain → R2 read model (module `rm`).
 *
 * Answers one question before the diagnostic links a suggested family to its
 * vehicle page (R2) : does that page carry at least one sellable offer for
 * this vehicle ? The answer is read through the path the R2 page itself uses
 * to display its offers ; nothing is written, no price or stock rule is
 * defined here.
 *
 * States :
 * - `available` : the R2 page lists at least one sellable product ;
 * - `none`      : the R2 page was read and lists no sellable product ;
 * - `unknown`   : the R2 page could not be read. This is not an absence of
 *                 offer ; consumers keep the link to the family page.
 *
 * A point-in-time check : the answer describes the catalogue when the
 * analysis ran, not when a saved session is reopened.
 */
export type VehicleOfferState = 'available' | 'none' | 'unknown';

export interface VehicleOfferCheck {
  readonly pg_id: number;
  readonly state: VehicleOfferState;
}

export interface VehicleOfferPort {
  /** One answer per family id, for one identified vehicle (`type_id`). */
  checkSellableOffers(
    vehicleTypeId: number,
    gammeIds: readonly number[],
  ): Promise<readonly VehicleOfferCheck[]>;
}

export const VEHICLE_OFFER_PORT = Symbol.for(
  'DiagnosticDomain.VehicleOfferPort',
);

export const TARGET_DOMAIN: DomainId = 'D2';
