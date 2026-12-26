/**
 * H1 des pages R2 (pièces d'une gamme pour un véhicule).
 *
 * Le H1 est le titre servi à Google, suivi des années du véhicule :
 *   « Filtre à huile Renault Clio III 1.5 dCi 86 ch (2005-2012) »
 *
 * Le titre arrive déjà composé et départagé (gabarit `sgc_title`,
 * `SeoTemplateService`, `R2TitleCollisionService`) : il est repris tel quel.
 * Sans gabarit, la page n'a pas de titre composé : `buildR2VehicleLabel`
 * assemble alors les mêmes éléments avec les mêmes fonctions que ce gabarit.
 *
 * ⚠️ NE PAS confondre avec `buildR2H1` (backend `r2-page-plan.service.ts`,
 * format « {gamme} pour {label} ») : contrat de planning, jamais affiché.
 */
import {
  buildR2TitleTypeLabel,
  normalizeVehicleNameCase,
} from "./vehicle-aware-label.js";

export interface R2VehicleLabelInput {
  gammeName: string;
  marque: string;
  modele: string;
  typeName: string;
  powerPs?: string | number | null;
  fuel?: string | null;
}

export interface R2H1Input {
  /** Titre servi, sans suffixe de site. */
  title: string;
  yearFrom?: string | number | null;
  yearTo?: string | number | null;
}

/** « <gamme> <marque> <modèle> <type> [carburant] <puissance> ch ». */
export function buildR2VehicleLabel(input: R2VehicleLabelInput): string {
  return [
    input.gammeName.trim(),
    normalizeVehicleNameCase(input.marque),
    normalizeVehicleNameCase(input.modele),
    buildR2TitleTypeLabel({
      typeName: input.typeName,
      powerPs: String(input.powerPs ?? ""),
      fuel: input.fuel ?? "",
    }),
  ]
    .filter(Boolean)
    .join(" ");
}

function toYear(value: string | number | null | undefined): string {
  const year = String(value ?? "").trim();
  return /^(19|20)\d{2}$/.test(year) ? year : "";
}

/**
 * Années de production : « (2005-2012) », « (2012) » pour une seule année,
 * « à partir de 2012 » sans fin connue (la base ne dit pas si le modèle est
 * encore fabriqué), chaîne vide sans début connu.
 */
function formatYears(input: Omit<R2H1Input, "title">): string {
  const from = toYear(input.yearFrom);
  if (!from) return "";
  const to = toYear(input.yearTo);
  if (!to) return `à partir de ${from}`;
  return from === to ? `(${from})` : `(${from}-${to})`;
}

/** H1 R2 affiché : titre servi + années du véhicule. */
export function buildR2H1Emitted(input: R2H1Input): string {
  return [input.title.trim(), formatYears(input)].filter(Boolean).join(" ");
}
