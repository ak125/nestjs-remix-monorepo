import { describe, expect, it } from "vitest";

import { transformRpcToLoaderData } from "~/components/vehicle/r8/r8-transform";

const PARAMS = { brand: "marque-1", model: "modele-2", type: "type-3.html" };
const OFFERED = {
  pieces_count_max2: 2,
  sellable_count_max1: 1,
  r2_indexable: true,
};
const NO_OFFER = { ...OFFERED, sellable_count_max1: 0 };
const NOT_INDEXED = {
  pieces_count_max2: 1,
  sellable_count_max1: 1,
  r2_indexable: false,
};

const gamme = (id: number, offer: object = {}) => ({
  pg_id: id,
  pg_alias: `gamme-${id}`,
  pg_name: `Gamme ${id}`,
  ...offer,
});

function linked(gammes: object[], popular: object[] = []) {
  const { catalogFamilies } = transformRpcToLoaderData(
    {
      vehicle: { type_id: 3, marque_id: 1, modele_id: 2 },
      catalog: { families: [{ mf_id: 1, mf_name: "Moteur", gammes }] },
      popular_parts: popular,
    },
    PARAMS,
  );
  return catalogFamilies.map((f) => [f.mf_name, f.gammes.map((g) => g.pg_id)]);
}

describe("gammes liées par le catalogue de la page véhicule", () => {
  it("avec les champs : au-delà des cinq premières, seulement les gammes proposées et indexées", () => {
    const first = [1, 2, 3, 4, 5].map((id) => gamme(id, OFFERED));
    expect(
      linked([
        ...first,
        gamme(6, OFFERED),
        gamme(7, NO_OFFER),
        gamme(8, NOT_INDEXED),
        gamme(9, OFFERED),
      ]),
    ).toEqual([["Moteur", [1, 2, 3, 4, 5, 6, 9]]]);
  });

  it("garde une gamme déjà liée aujourd'hui, même sans offre", () => {
    expect(
      linked(
        [
          gamme(1, NO_OFFER),
          gamme(2, NOT_INDEXED),
          ...[3, 4, 5].map((id) => gamme(id, OFFERED)),
          gamme(6, NO_OFFER), // pièce populaire : liée par la page servie
          gamme(7, NO_OFFER),
        ],
        [gamme(6, NO_OFFER)],
      ),
    ).toEqual([["Moteur", [1, 2, 3, 4, 5, 6]]]);
  });

  it("sans les champs : aucune gamme de la page servie ne disparaît", () => {
    const eight = [1, 2, 3, 4, 5, 6, 7, 8].map((id) => gamme(id));
    expect(linked(eight, [gamme(7), gamme(20)])).toEqual([
      ["Moteur", [1, 2, 3, 4, 5, 6, 7, 8]],
      ["Autres pièces", [20]],
    ]);
  });

  it("pièce populaire hors familles : liée si proposée, écartée si l'offre manque", () => {
    expect(
      linked(
        [gamme(1, OFFERED)],
        [gamme(20, OFFERED), gamme(21, NO_OFFER), gamme(22, NOT_INDEXED)],
      ),
    ).toEqual([
      ["Moteur", [1]],
      ["Autres pièces", [20]],
    ]);
  });

  it("un champ incomplet vaut offre inconnue : la gamme est gardée", () => {
    const first = [1, 2, 3, 4, 5].map((id) => gamme(id, OFFERED));
    expect(linked([...first, gamme(6, { sellable_count_max1: 1 })])).toEqual([
      ["Moteur", [1, 2, 3, 4, 5, 6]],
    ]);
  });

  it("montre sans clic les gammes de la page servie : cinq par famille et les populaires", () => {
    const { catalogFamilies } = transformRpcToLoaderData(
      {
        vehicle: { type_id: 3, marque_id: 1, modele_id: 2 },
        catalog: {
          families: [
            {
              mf_id: 1,
              mf_name: "Moteur",
              gammes: [1, 2, 3, 4, 5, 6, 7, 8].map((id) => gamme(id)),
            },
          ],
        },
        popular_parts: [gamme(7), gamme(20)],
      },
      PARAMS,
    );
    expect(
      catalogFamilies.map((f) =>
        f.gammes.filter((g) => g.shown).map((g) => g.pg_id),
      ),
    ).toEqual([[1, 2, 3, 4, 5, 7], [20]]);
  });
});
