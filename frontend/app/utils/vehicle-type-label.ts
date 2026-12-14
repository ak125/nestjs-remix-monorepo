import { type VehicleType } from "@repo/database-types";

type VehicleTypeLabelFields = Pick<
  VehicleType,
  "type_name" | "type_power_ps" | "type_fuel"
>;

/**
 * Libellé d'une motorisation : « 1.5 dCi · 86 ch ».
 *
 * - Puissance absente, nulle ou non numérique : nom seul (rien n'est converti
 *   depuis les kW).
 * - Nom qui porte déjà cette puissance avec son unité (« Électrique 307ch ») :
 *   nom seul. Un nombre sans unité (« dCi 85 », « 116 d ») est une appellation
 *   commerciale, pas une puissance : la puissance réelle est toujours ajoutée.
 * - `withFuel` ajoute le carburant, seul élément qui sépare certains types de
 *   même nom et de même puissance.
 */
export function formatVehicleTypeLabel(
  type: VehicleTypeLabelFields,
  { withFuel = false }: { withFuel?: boolean } = {},
): string {
  // L'API peut renvoyer les chevaux en texte. Les CV peuvent être fiscaux.
  const rawPower = String(type.type_power_ps ?? "").trim();
  const power = Number(rawPower);
  const hasPower =
    /^\d+$/.test(rawPower) && Number.isSafeInteger(power) && power > 0;
  const nameHasPower =
    hasPower &&
    new RegExp(`(^|[^\\d.,])${power}\\s*ch\\b(?!\\s*fisc)`, "i").test(
      type.type_name,
    );

  const label =
    hasPower && !nameHasPower
      ? `${type.type_name} · ${power} ch`
      : type.type_name;

  return withFuel && type.type_fuel ? `${label} (${type.type_fuel})` : label;
}
