/**
 * Profile server service — encapsule /api/users/profile (profil du client connecté) :
 * GET pour pré-remplir le checkout et l'édition du profil, PUT pour l'enregistrer ;
 * /api/users/profile/marketing-consent pour le consentement marketing.
 */

import { z } from "zod";
import { type CheckoutUserProfile } from "~/schemas/checkout.schemas";
import { getInternalApiUrlFromRequest } from "~/utils/internal-api.server";
import { logger } from "~/utils/logger";

/**
 * Recupere le profil utilisateur pour pre-remplir le formulaire checkout.
 * Retourne null en cas d'erreur (silencieux, comme le comportement actuel).
 */
export async function getUserProfile(
  request: Request,
): Promise<CheckoutUserProfile | null> {
  try {
    const res = await fetch(
      getInternalApiUrlFromRequest("/api/users/profile", request),
      {
        headers: { Cookie: request.headers.get("Cookie") || "" },
      },
    );

    if (!res.ok) return null;

    const data = await res.json();
    const profile = data.data || data;

    return {
      firstName: profile.firstName || "",
      lastName: profile.lastName || "",
      address: profile.address || "",
      zipCode: profile.zipCode || "",
      city: profile.city || "",
      country: profile.country || "France",
      phone: profile.phone || "",
      email: profile.email || undefined,
    };
  } catch (err) {
    logger.warn("[Profile] Impossible de charger le profil:", err);
    return null;
  }
}

export type UpdateOwnProfileInput = {
  firstName: string;
  lastName: string;
  phone?: string;
};

export type UpdateOwnProfileResult =
  | { ok: true }
  | { ok: false; status: number };

/**
 * Enregistre le profil du client connecté (PUT /api/users/profile).
 * Le backend n'accepte que prénom, nom et téléphone : toute autre clé est
 * refusée (400). Un échec HTTP est journalisé et renvoyé avec son statut —
 * c'est à l'appelant de décider du message affiché.
 */
export async function updateOwnProfile(
  request: Request,
  input: UpdateOwnProfileInput,
): Promise<UpdateOwnProfileResult> {
  const res = await fetch(
    getInternalApiUrlFromRequest("/api/users/profile", request),
    {
      method: "PUT",
      headers: {
        Accept: "application/json",
        "Content-Type": "application/json",
        Cookie: request.headers.get("Cookie") || "",
      },
      body: JSON.stringify(input),
    },
  );

  if (res.ok) return { ok: true };

  logger.error(`[Profile] PUT /api/users/profile a échoué: ${res.status}`);
  return { ok: false, status: res.status };
}

// Consentement marketing (ADR-036) — /api/users/profile/marketing-consent.
const MarketingConsentSchema = z.object({
  granted: z.boolean(),
  grantedAt: z.string().nullable(),
  source: z.enum(["register", "account_settings"]).nullable(),
});

export type MarketingConsent = z.infer<typeof MarketingConsentSchema>;

export type MarketingConsentResult =
  | { ok: true; consent: MarketingConsent }
  | { ok: false; status: number };

async function readMarketingConsent(
  res: Response,
  method: "GET" | "PUT",
): Promise<MarketingConsentResult> {
  if (!res.ok) {
    logger.error(
      `[Profile] ${method} /api/users/profile/marketing-consent a échoué: ${res.status}`,
    );
    return { ok: false, status: res.status };
  }
  const body = await res.json();
  const parsed = MarketingConsentSchema.safeParse(body?.data);
  if (!parsed.success) {
    // Réponse hors contrat : jamais lue comme « pas de consentement ».
    logger.error(
      `[Profile] ${method} /api/users/profile/marketing-consent : réponse hors contrat`,
    );
    return { ok: false, status: 502 };
  }
  return { ok: true, consent: parsed.data };
}

/**
 * Consentement marketing du client connecté. Un échec est renvoyé avec son
 * statut : l'appelant ne doit pas afficher un état qu'il n'a pas lu.
 */
export async function getMarketingConsent(
  request: Request,
): Promise<MarketingConsentResult> {
  const res = await fetch(
    getInternalApiUrlFromRequest(
      "/api/users/profile/marketing-consent",
      request,
    ),
    {
      headers: {
        Accept: "application/json",
        Cookie: request.headers.get("Cookie") || "",
      },
    },
  );
  return readMarketingConsent(res, "GET");
}

/**
 * Donne ou retire le consentement marketing du client connecté. La source
 * (`account_settings`) est fixée par le backend, pas par le client.
 */
export async function updateMarketingConsent(
  request: Request,
  granted: boolean,
): Promise<MarketingConsentResult> {
  const res = await fetch(
    getInternalApiUrlFromRequest(
      "/api/users/profile/marketing-consent",
      request,
    ),
    {
      method: "PUT",
      headers: {
        Accept: "application/json",
        "Content-Type": "application/json",
        Cookie: request.headers.get("Cookie") || "",
      },
      body: JSON.stringify({ granted }),
    },
  );
  return readMarketingConsent(res, "PUT");
}

// Rappels de panier abandonné — /api/users/profile/cart-reminder.
// Indépendants du consentement marketing ci-dessus.
const CartReminderSchema = z.object({
  enabled: z.boolean(),
  optedOutAt: z.string().nullable(),
});

export type CartReminder = z.infer<typeof CartReminderSchema>;

export type CartReminderResult =
  | { ok: true; cartReminder: CartReminder }
  | { ok: false; status: number };

async function readCartReminder(
  res: Response,
  method: "GET" | "PUT",
): Promise<CartReminderResult> {
  if (!res.ok) {
    logger.error(
      `[Profile] ${method} /api/users/profile/cart-reminder a échoué: ${res.status}`,
    );
    return { ok: false, status: res.status };
  }
  const body = await res.json();
  const parsed = CartReminderSchema.safeParse(body?.data);
  if (!parsed.success) {
    // Réponse hors contrat : jamais lue comme « rappels acceptés ».
    logger.error(
      `[Profile] ${method} /api/users/profile/cart-reminder : réponse hors contrat`,
    );
    return { ok: false, status: 502 };
  }
  return { ok: true, cartReminder: parsed.data };
}

/**
 * Choix du client connecté pour les rappels de panier. Un échec est renvoyé
 * avec son statut : l'appelant ne doit pas afficher un état qu'il n'a pas lu.
 */
export async function getCartReminder(
  request: Request,
): Promise<CartReminderResult> {
  const res = await fetch(
    getInternalApiUrlFromRequest("/api/users/profile/cart-reminder", request),
    {
      headers: {
        Accept: "application/json",
        Cookie: request.headers.get("Cookie") || "",
      },
    },
  );
  return readCartReminder(res, "GET");
}

/**
 * Accepte (enabled = true) ou refuse les rappels de panier du client connecté.
 */
export async function updateCartReminder(
  request: Request,
  enabled: boolean,
): Promise<CartReminderResult> {
  const res = await fetch(
    getInternalApiUrlFromRequest("/api/users/profile/cart-reminder", request),
    {
      method: "PUT",
      headers: {
        Accept: "application/json",
        "Content-Type": "application/json",
        Cookie: request.headers.get("Cookie") || "",
      },
      body: JSON.stringify({ enabled }),
    },
  );
  return readCartReminder(res, "PUT");
}
