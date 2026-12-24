/**
 * Gammes liées par le catalogue de la page véhicule.
 *
 * Le payload du véhicule porte l'état de l'offre de chaque gamme (champs
 * `sellable_count_max1` et `r2_indexable`). Une gamme connue comme sans pièce
 * vendable ou hors index sort de la liste. Les liens historiques de la page
 * restent : cinq premières gammes de chaque famille et pièces populaires.
 *
 * Payload sans ces champs (migration non passée, ou page mise en cache avant) :
 * l'offre est inconnue et la gamme est gardée, sans `hasOffer`. Une information
 * absente ne retire jamais une pièce au client.
 */
import {
  type CatalogFamily,
  type CatalogGamme,
  type PopularPart,
} from "./r8.types";

export const HISTORICAL_LINKS_PER_FAMILY = 5;

/** Champs d'offre du payload ; absents tant que la migration n'est pas servie. */
export interface GammeOfferFields {
  sellable_count_max1?: number;
  r2_indexable?: boolean;
}

/** `undefined` = offre inconnue, à ne pas confondre avec une absence d'offre. */
export function readOffer(raw: GammeOfferFields): boolean | undefined {
  if (
    typeof raw.sellable_count_max1 !== "number" ||
    typeof raw.r2_indexable !== "boolean"
  ) {
    return undefined;
  }
  return raw.sellable_count_max1 > 0 && raw.r2_indexable;
}

const toLink = (g: CatalogGamme): CatalogGamme => ({
  pg_id: g.pg_id,
  pg_alias: g.pg_alias,
  pg_img: g.pg_img,
  pg_name: g.pg_name,
  hasOffer: g.hasOffer,
});

export function selectLinkedFamilies(
  families: CatalogFamily[],
  popularParts: PopularPart[],
): CatalogFamily[] {
  const popularIds = new Set(popularParts.map((p) => Number(p.cgc_pg_id)));
  const catalogueIds = new Set(
    families.flatMap((f) => f.gammes.map((g) => Number(g.pg_id))),
  );

  const linked = families.map((family) => ({
    ...family,
    gammes: family.gammes
      .filter(
        (g, index) =>
          index < HISTORICAL_LINKS_PER_FAMILY ||
          popularIds.has(Number(g.pg_id)) ||
          g.hasOffer !== false,
      )
      .map(toLink),
  }));

  // Pièces populaires absentes des familles : écartées seulement si l'on sait
  // qu'elles n'ont pas d'offre.
  const others = popularParts
    .filter(
      (p) => !catalogueIds.has(Number(p.cgc_pg_id)) && p.hasOffer !== false,
    )
    .map((p) => ({
      pg_id: p.cgc_pg_id,
      pg_alias: p.pg_alias,
      pg_name: p.pg_name,
      pg_img: p.pg_img || undefined,
    }));
  if (!others.length) return linked;
  return [
    ...linked,
    {
      mf_id: 0,
      mf_name: "Autres pièces",
      mf_description: "",
      mf_pic: "",
      gammes: others,
    },
  ];
}

/** Gammes que la page montre sans clic : cinq par famille et les populaires. */
export function markShown(
  families: CatalogFamily[],
  popularParts: PopularPart[],
): CatalogFamily[] {
  const popularIds = new Set(popularParts.map((p) => Number(p.cgc_pg_id)));
  return families.map((family) => ({
    ...family,
    gammes: family.gammes.map((g, index) => ({
      ...g,
      shown:
        family.mf_id === 0 ||
        index < HISTORICAL_LINKS_PER_FAMILY ||
        popularIds.has(Number(g.pg_id)),
    })),
  }));
}
