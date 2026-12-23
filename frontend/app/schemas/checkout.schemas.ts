/**
 * Checkout Zod schemas — validation server-side (action) + types partages
 *
 * Source de verite unique pour le contrat checkout.
 * Pas de duplication front/back : ce fichier est importe par l'action Remix.
 */

import { z } from "zod";

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

const trimmedString = (label: string, min = 1) =>
  z
    .string({
      error: (iss) =>
        iss.input === undefined ? `${label} requis.` : `${label} invalide.`,
    })
    .trim()
    .min(min, `${label} requis.`);

// ---------------------------------------------------------------------------
// Regex V1
// ---------------------------------------------------------------------------

/**
 * Pays proposés dans l'adresse de livraison. Le serveur seul décide si l'adresse
 * est servie : cette liste ne sert qu'à la saisie. Tous ont un code postal à cinq
 * chiffres ; la France métropolitaine est le choix par défaut.
 */
export const DEFAULT_COUNTRY = "France";
export const OTHER_COUNTRY = "Autre pays";
export const DELIVERY_COUNTRIES = [
  DEFAULT_COUNTRY,
  "Corse",
  "Guadeloupe",
  "Guyane",
  "La Réunion",
  "Martinique",
  "Mayotte",
  "Monaco",
  "Nouvelle-Calédonie",
  "Polynésie française",
  "Saint-Barthélemy",
  "Saint-Martin",
  "Saint-Pierre-et-Miquelon",
  "Wallis-et-Futuna",
] as const;

const countryKey = (country: string) =>
  country
    .normalize("NFD")
    .replace(/\p{M}/gu, "")
    .replace(/[\s-]+/g, " ")
    .trim()
    .toLowerCase();

/**
 * Pays enregistré → valeur du choix. Vide, `FR` ou sans lettre (« 1 » sur des
 * fiches anciennes) : France. Un pays inconnu reste tel quel : le serveur juge.
 */
export function toCountryChoice(country?: string | null): string {
  const key = countryKey(country ?? "");
  if (key === "fr" || !/\p{L}/u.test(key)) return DEFAULT_COUNTRY;
  return (
    DELIVERY_COUNTRIES.find((choice) => countryKey(choice) === key) ??
    (country ?? "").trim()
  );
}

export const hasFiveDigitZipCode = (country: string): boolean =>
  (DELIVERY_COUNTRIES as readonly string[]).includes(toCountryChoice(country));

/** Code complet pour ce pays ; « 6000 » en France a perdu son zéro initial. */
export function isUsableZipCode(zipCode: string, country: string): boolean {
  const zip = zipCode.trim();
  return hasFiveDigitZipCode(country) ? /^\d{5}$/.test(zip) : zip !== "";
}

/**
 * Code enregistré à quatre chiffres en France : le zéro initial est perdu
 * (« 6000 » pour Nice). Les départements 01 à 09 seuls commencent par un zéro ;
 * tout autre code ou pays reste tel quel. À n'appliquer qu'à une adresse déjà
 * enregistrée, jamais à une saisie : « 7500 » y précède « 75001 ».
 */
export function restoreLeadingZero(zipCode: string, country: string): string {
  const zip = zipCode.trim();
  return toCountryChoice(country) === DEFAULT_COUNTRY &&
    /^[1-9]\d{3}$/.test(zip)
    ? `0${zip}`
    : zipCode;
}

const zipCodeRule = {
  path: ["zipCode"],
  message: "Code postal invalide : 5 chiffres attendus.",
  // Signalé avec les autres champs en erreur, pas après eux.
  when: ({ value }: { value: unknown }) => {
    const address = value as { zipCode?: unknown; country?: unknown } | null;
    return (
      typeof address?.zipCode === "string" &&
      address.zipCode.trim() !== "" &&
      typeof address.country === "string"
    );
  },
};
const zipCodeMatchesCountry = (address: { zipCode: string; country: string }) =>
  isUsableZipCode(address.zipCode, address.country);
const phoneCharsRegex = /^[0-9+\s().-]+$/;

// ---------------------------------------------------------------------------
// Shipping address schema
// ---------------------------------------------------------------------------

const shippingAddressFields = z.object({
  civility: z.enum(["M.", "Mme", "Societe"], {
    error: (iss) =>
      iss.input === undefined ? "Civilite requise." : "Civilite invalide.",
  }),
  firstName: trimmedString("Prenom", 2).max(100, "Prenom trop long."),
  lastName: trimmedString("Nom", 2).max(100, "Nom trop long."),
  address: trimmedString("Adresse", 5).max(255, "Adresse trop longue."),
  zipCode: z
    .string({ error: "Code postal requis." })
    .trim()
    .min(1, "Code postal requis.")
    .max(10, "Code postal invalide."),
  city: trimmedString("Ville", 2).max(120, "Ville trop longue."),
  country: trimmedString("Pays", 2).max(120, "Pays trop long."),
  phone: trimmedString("Telephone", 6)
    .max(20, "Telephone trop long.")
    .regex(phoneCharsRegex, "Telephone invalide."),
});

export const shippingAddressSchema = shippingAddressFields.refine(
  zipCodeMatchesCountry,
  zipCodeRule,
);

// ---------------------------------------------------------------------------
// Payment method
// ---------------------------------------------------------------------------

export const paymentMethodSchema = z.enum(
  ["cyberplus", "credit_card", "debit_card"],
  {
    error: (iss) =>
      iss.input === undefined
        ? "Methode de paiement requise."
        : "Methode de paiement invalide.",
  },
);

// ---------------------------------------------------------------------------
// Main checkout submit schema (used in action)
// ---------------------------------------------------------------------------

export const checkoutSubmitSchema = shippingAddressFields
  .extend({
    guestEmail: z
      .string({ error: "Email invalide." })
      .trim()
      .email("Email invalide.")
      .optional()
      .or(z.literal("")),
    paymentMethod: paymentMethodSchema,
    acceptTerms: z.literal("on", {
      error: "Vous devez accepter les conditions generales de vente.",
    }),
  })
  .refine(zipCodeMatchesCountry, zipCodeRule);

// ---------------------------------------------------------------------------
// Error codes metier
// ---------------------------------------------------------------------------

export const checkoutErrorCodeSchema = z.enum([
  "VALIDATION_ERROR",
  "EMPTY_CART",
  "EMAIL_CONFLICT",
  "UNAUTHORIZED",
  "PAYMENT_UNAVAILABLE",
  "ORDER_CREATION_FAILED",
  "UNKNOWN_ERROR",
]);

// ---------------------------------------------------------------------------
// Action response schemas
// ---------------------------------------------------------------------------

export const checkoutActionSuccessSchema = z.object({
  ok: z.literal(true),
  redirectUrl: z.string().min(1),
  orderId: z.string().optional(),
});

export const checkoutFieldErrorsSchema = z
  .object({
    guestEmail: z.array(z.string()).optional(),
    civility: z.array(z.string()).optional(),
    firstName: z.array(z.string()).optional(),
    lastName: z.array(z.string()).optional(),
    address: z.array(z.string()).optional(),
    zipCode: z.array(z.string()).optional(),
    city: z.array(z.string()).optional(),
    country: z.array(z.string()).optional(),
    phone: z.array(z.string()).optional(),
    paymentMethod: z.array(z.string()).optional(),
    acceptTerms: z.array(z.string()).optional(),
  })
  .partial();

export const checkoutActionErrorSchema = z.object({
  ok: z.literal(false),
  error: z.string(),
  code: checkoutErrorCodeSchema.optional(),
  fieldErrors: checkoutFieldErrorsSchema.optional(),
  conflictEmail: z.string().email().optional(),
  emailConflict: z.boolean().optional(),
});

export const checkoutActionResponseSchema = z.union([
  checkoutActionSuccessSchema,
  checkoutActionErrorSchema,
]);

// ---------------------------------------------------------------------------
// Inferred types
// ---------------------------------------------------------------------------

export type CheckoutSubmitData = z.infer<typeof checkoutSubmitSchema>;
export type ShippingAddressData = z.infer<typeof shippingAddressSchema>;
export type PaymentMethodInput = z.infer<typeof paymentMethodSchema>;
export type CheckoutErrorCode = z.infer<typeof checkoutErrorCodeSchema>;
export type CheckoutActionSuccess = z.infer<typeof checkoutActionSuccessSchema>;
export type CheckoutActionError = z.infer<typeof checkoutActionErrorSchema>;
export type CheckoutActionResponse = z.infer<
  typeof checkoutActionResponseSchema
>;
export type CheckoutFieldErrors = z.infer<typeof checkoutFieldErrorsSchema>;

// -- User profile type (replaces Record<string, any>) --

export interface CheckoutUserProfile {
  firstName: string;
  lastName: string;
  address: string;
  zipCode: string;
  city: string;
  country: string;
  phone: string;
  email?: string;
}

// ---------------------------------------------------------------------------
// Client-side validation helpers (reuse same Zod schemas)
// ---------------------------------------------------------------------------

export function validateShippingAddress(
  data: Record<string, unknown>,
): CheckoutFieldErrors | null {
  const result = shippingAddressSchema.safeParse(data);
  if (result.success) return null;
  return result.error.flatten().fieldErrors as CheckoutFieldErrors;
}

export function validateCheckoutClient(
  data: Record<string, unknown>,
): CheckoutFieldErrors | null {
  const result = checkoutSubmitSchema.safeParse(data);
  if (result.success) return null;
  return result.error.flatten().fieldErrors as CheckoutFieldErrors;
}

// ---------------------------------------------------------------------------
// FormData parser helper
// ---------------------------------------------------------------------------

export function parseCheckoutFormData(formData: FormData) {
  const raw = {
    guestEmail: String(formData.get("guestEmail") ?? ""),
    civility: String(formData.get("civility") ?? "M."),
    firstName: String(formData.get("firstName") ?? ""),
    lastName: String(formData.get("lastName") ?? ""),
    address: String(formData.get("address") ?? ""),
    zipCode: String(formData.get("zipCode") ?? ""),
    city: String(formData.get("city") ?? ""),
    country: String(formData.get("country") ?? "France"),
    phone: String(formData.get("phone") ?? ""),
    paymentMethod: String(formData.get("paymentMethod") ?? "cyberplus"),
    acceptTerms: formData.get("acceptTerms"),
  };

  const parsed = checkoutSubmitSchema.safeParse(raw);

  if (!parsed.success) {
    return {
      success: false as const,
      error: parsed.error,
      fieldErrors: parsed.error.flatten().fieldErrors as CheckoutFieldErrors,
    };
  }

  return {
    success: true as const,
    data: parsed.data,
  };
}
