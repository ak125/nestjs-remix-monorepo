import { describe, expect, it } from "vitest";

import { type RmPageV2Response } from "~/services/api/rm-api.service";
import { mapRmV2ToLoaderData } from "~/utils/rm-mapper";

/**
 * Prix « dès » de la page pièces par véhicule (R2).
 *
 * Défaut relevé le 2027-01-02 : les plaquettes d'une Bora étaient annoncées
 * « dès 5,82 € », prix d'un jeu d'accessoires, alors que la plaquette la moins
 * chère était à 18,71 €. Le backend marque la famille, la page la respecte.
 */
const page = (
  minPrice: number | null,
  rows: Array<[price: number, accessory: boolean]>,
) =>
  ({
    success: true,
    products: rows.map(([price_ttc, accessory_family], i) => ({
      piece_id: i + 1,
      piece_reference: `R${i + 1}`,
      piece_name: "Article",
      pm_id: 1,
      pm_name: "Marque",
      price_ttc,
      quality: "OE",
      accessory_family,
    })),
    count: rows.length,
    minPrice,
    grouped_pieces: [],
    vehicleInfo: {},
    gamme: { pg_id: 402 },
    seo: {},
    oemRefs: [],
    crossSelling: [],
    filters: {},
    validation: {},
    duration_ms: 1,
  }) as unknown as RmPageV2Response;

describe("mapRmV2ToLoaderData — prix « dès » hors accessoires", () => {
  it("garde le prix du backend et marque les seuls accessoires", () => {
    const data = mapRmV2ToLoaderData(
      page(18.71, [
        [18.71, false],
        [5.82, true],
      ]),
    );
    expect(data.minPrice).toBe(18.71);
    expect(data.pieces.map((p) => p.isAccessory)).toEqual([undefined, true]);
    expect(data.pieces).toHaveLength(2);
  });

  it("page sans vraie pièce : aucun prix annoncé, même par le repli", () => {
    expect(mapRmV2ToLoaderData(page(null, [[5.82, true]])).minPrice).toBe(0);
  });

  it("repli sur les pièces quand le backend ne donne pas de prix", () => {
    expect(
      mapRmV2ToLoaderData(
        page(null, [
          [30, false],
          [5.82, true],
        ]),
      ).minPrice,
    ).toBe(30);
  });
});
