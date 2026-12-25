/**
 * Origine d'une annulation : « demandée par le client » ou « de notre fait ».
 * Jamais déduite du motif. Sans choix, l'annulation passe et aucun mail
 * automatique ne part. `mailActive` : facturation allumée, lue sur le backend ;
 * sinon ce bloc n'annonce aucun mail.
 */
export type CancelOrigin = "" | "customer" | "shop";

export const CANCEL_ORIGINS: Array<[Exclude<CancelOrigin, "">, string]> = [
  ["customer", "Demandée par le client"],
  ["shop", "De notre fait"],
];

/** Ce que le client lira du motif, si un mail automatique part. */
export const REASON_NOTICE: Record<Exclude<CancelOrigin, "">, string> = {
  customer: "Le motif reste interne : le client ne le lira pas.",
  shop: "Dans le mail, le client lira le motif.",
};

export function OrderCancelOriginField({
  value,
  onChange,
  mailActive,
}: {
  value: CancelOrigin;
  onChange: (v: CancelOrigin) => void;
  mailActive: boolean;
}) {
  return (
    <fieldset className="mt-3 text-sm">
      <legend className="font-medium">Annulation</legend>
      <div className="mt-1 flex flex-wrap gap-x-4">
        {CANCEL_ORIGINS.map(([key, label]) => (
          <label key={key} className="flex min-h-11 items-center gap-2">
            <input
              type="radio"
              name="cancelOrigin"
              value={key}
              checked={value === key}
              onChange={() => onChange(key)}
            />
            {label}
          </label>
        ))}
      </div>
      <p className="mt-1 text-muted-foreground">
        {!mailActive
          ? "Aucun mail ne part : prévenez le client depuis la fiche commande (Écrire au client)."
          : value
            ? `Un mail d'annulation partira au client. ${REASON_NOTICE[value]}`
            : "Sans ce choix, aucun mail ne partira au client."}
      </p>
    </fieldset>
  );
}
