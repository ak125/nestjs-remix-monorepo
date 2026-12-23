import { beforeEach, describe, expect, it, vi } from "vitest";

import { ApiError } from "~/services/common/errors";
import { withOfferedPopularParts } from "~/utils/vehicle-offered-parts.server";

const fetchRmPageV2 = vi.hoisted(() => vi.fn());
vi.mock("~/services/api/rm-api.service", () => ({ fetchRmPageV2 }));

const families = [
  {
    mf_id: 1,
    mf_name: "Moteur",
    mf_description: "",
    mf_pic: "",
    gammes: [{ pg_id: 10, pg_alias: "connue", pg_name: "Connue" }],
  },
];
const part = (id: number) => ({
  cgc_pg_id: id,
  pg_alias: `gamme-${id}`,
  pg_name: `Gamme ${id}`,
  pg_name_meta: "",
  pg_img: "",
  addon_content: "",
});
const page = (count: number, sellable: number, quality = 90) => ({
  count,
  products: Array.from({ length: count }, (_, i) => ({
    price_ttc: i < sellable ? 20 : 0,
    stock_status: i < sellable ? "IN_STOCK" : "OUT_OF_STOCK",
  })),
  validation: { dataQuality: { quality } },
});

describe("pièces populaires hors catalogue de la page véhicule", () => {
  beforeEach(() => fetchRmPageV2.mockReset());

  it("ne lie que les gammes qui ont une offre et sont indexées", async () => {
    const pages: Record<number, unknown> = {
      20: page(3, 2), // offre, indexée
      21: page(3, 0), // indexée, sans offre
      22: page(1, 1, 10), // offre, hors index
    };
    fetchRmPageV2.mockImplementation(async (id: number) => pages[id]);
    const result = await withOfferedPopularParts(
      families,
      [part(10), part(20), part(21), part(22)],
      1,
    );
    expect(result).toHaveLength(2);
    expect(result[1].mf_name).toBe("Autres pièces");
    expect(result[1].gammes.map((g) => g.pg_id)).toEqual([20]);
    // Une gamme déjà au catalogue n'est pas revérifiée.
    expect(fetchRmPageV2.mock.calls.map(([id]) => id)).toEqual([20, 21, 22]);
  });

  it("garde le catalogue tel quel si la vérification échoue", async () => {
    fetchRmPageV2
      .mockRejectedValueOnce(new ApiError("absente", 404))
      .mockRejectedValueOnce(new Error("panne"));
    expect(
      await withOfferedPopularParts(families, [part(30), part(31)], 1),
    ).toBe(families);
  });
});
