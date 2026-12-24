/**
 * H1 R2 (route `pieces.$gamme.$marque.$modele.$type`) : titre servi à Google
 * suivi des années du véhicule, sans fragment ni formule de prix.
 * `resolveR2H1` le compose côté serveur, `PiecesHeader` l'affiche tel quel.
 */

import { render } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";

import { PiecesHeader } from "~/components/pieces/PiecesHeader";
import { type RmPageV2Response } from "~/services/api/rm-api.service";
import { type GammeData, type VehicleData } from "~/types/pieces-route.types";
import { mapRmV2ToLoaderData, resolveR2H1 } from "~/utils/rm-mapper";

// PiecesHeader lit la politique de retour du loader racine ; hors sujet ici.
vi.mock("~/hooks/useRootData", () => ({
  useReturnPolicy: () => null,
  useShippingPolicy: () => null,
}));

function page(
  seo: Record<string, unknown> = {},
  vehicleInfo: Record<string, unknown> = {},
): RmPageV2Response {
  return {
    products: [],
    count: 0,
    gamme: { pg_id: 7, pg_name: "Filtre à huile", pg_alias: "filtre-a-huile" },
    vehicleInfo: {
      typeId: 19052,
      marqueName: "RENAULT",
      modeleName: "CLIO III",
      typeName: "1.5 dCi",
      typePowerPs: "86",
      typeFuel: "Diesel",
      typeYearFrom: "2005",
      typeYearTo: "2012",
      ...vehicleInfo,
    },
    seo: {
      h1: "Filtre à huile RENAULT CLIO III 1.5 dCi 86 ch protéger le moteur",
      title: "Filtre à huile Renault Clio III 1.5 dCi 86 ch",
      description: "",
      content: "",
      preview: "",
      compSwitch2: ["protéger le moteur"],
      ...seo,
    },
  } as unknown as RmPageV2Response;
}

const EXPECTED = "Filtre à huile Renault Clio III 1.5 dCi 86 ch (2005-2012)";

describe("resolveR2H1", () => {
  it("reprend le titre servi et ajoute les années, sans fragment", () => {
    expect(resolveR2H1(page())).toBe(EXPECTED);
    expect(mapRmV2ToLoaderData(page()).seo.h1).toBe(EXPECTED);
  });

  it("gamme sans gabarit de titre : même construction", () => {
    expect(resolveR2H1(page({ title: "" }))).toBe(EXPECTED);
  });

  it("véhicule sans dates : ni parenthèse vide ni « undefined »", () => {
    expect(
      resolveR2H1(page({}, { typeYearFrom: null, typeYearTo: null })),
    ).toBe("Filtre à huile Renault Clio III 1.5 dCi 86 ch");
  });

  it("ne touche ni au titre ni à la description", () => {
    const { seo } = mapRmV2ToLoaderData(page({ description: "Une phrase." }));
    expect(seo.title).toBe("Filtre à huile Renault Clio III 1.5 dCi 86 ch");
    expect(seo.description).toBe("Une phrase.");
  });
});

describe("PiecesHeader", () => {
  it("affiche ce H1 tel quel, une seule fois", () => {
    const vehicle = {
      marque: "RENAULT",
      modele: "CLIO III",
      type: "1.5 dCi",
      typeId: 19052,
      marqueId: 140,
      modeleId: 140004,
    } as VehicleData;
    const gamme: GammeData = {
      id: 7,
      name: "Filtre à huile",
      alias: "filtre-a-huile",
      description: "",
    };
    const { container } = render(
      <PiecesHeader
        h1={EXPECTED}
        vehicle={vehicle}
        gamme={gamme}
        count={24}
        minPrice={4.9}
      />,
    );
    const h1 = container.querySelectorAll("h1");
    expect(h1).toHaveLength(1);
    expect(h1[0].textContent).toBe(EXPECTED);
  });
});
