import { Injectable, Logger } from '@nestjs/common';
import { ModuleRef } from '@nestjs/core';
import { RmBuilderService } from '../../rm/services/rm-builder.service';
import { classifyPageV2Result } from '../../rm/utils/page-v2-response';
import type {
  VehicleOfferCheck,
  VehicleOfferPort,
  VehicleOfferState,
} from '../ports/vehicle-offer.port';
import { hasSellableOffer } from './r2-sellable-offer';

/**
 * VehicleOfferPort over the R2 read model : reads the page the site serves
 * for a family and a vehicle (`RmBuilderService.getPageCompleteV2`, the path
 * behind `GET /api/rm/page-v2`), at its canonical limit so the page cache is
 * shared with the R2 page itself. Read only : no price or stock is computed
 * or written here.
 *
 * The R2 read model is looked up in the application container on each check
 * instead of importing `RmModule` here : that module brings `SeoModule` and
 * `WorkerModule` with it, which the diagnostic module must not depend on to
 * boot. Where the read model is not registered, every family is `unknown`
 * and the caller keeps the family page.
 */
@Injectable()
export class RmVehicleOfferAdapter implements VehicleOfferPort {
  private readonly logger = new Logger(RmVehicleOfferAdapter.name);

  constructor(private readonly moduleRef: ModuleRef) {}

  async checkSellableOffers(
    vehicleTypeId: number,
    gammeIds: readonly number[],
  ): Promise<readonly VehicleOfferCheck[]> {
    if (gammeIds.length === 0) return [];
    const rmBuilder = this.resolveReadModel();
    if (!rmBuilder) {
      return gammeIds.map((pg_id) => ({ pg_id, state: 'unknown' as const }));
    }
    return Promise.all(
      gammeIds.map(async (pg_id) => ({
        pg_id,
        state: await this.offerState(rmBuilder, vehicleTypeId, pg_id),
      })),
    );
  }

  private resolveReadModel(): RmBuilderService | null {
    try {
      return this.moduleRef.get(RmBuilderService, { strict: false });
    } catch (error) {
      this.logger.warn(
        'R2 read model not registered in this application',
        error,
      );
      return null;
    }
  }

  private async offerState(
    rmBuilder: RmBuilderService,
    vehicleTypeId: number,
    gammeId: number,
  ): Promise<VehicleOfferState> {
    try {
      const page = await rmBuilder.getPageCompleteV2({
        gamme_id: gammeId,
        vehicle_id: vehicleTypeId,
      });
      const outcome = classifyPageV2Result(page);
      // A page that could not be read proves nothing about its offers.
      if (outcome === 'error') return 'unknown';
      if (outcome !== 'ok') return 'none';
      return hasSellableOffer(page.products) ? 'available' : 'none';
    } catch (error) {
      this.logger.warn(
        'R2 offer check unavailable for gamme ' + gammeId,
        error,
      );
      return 'unknown';
    }
  }
}
