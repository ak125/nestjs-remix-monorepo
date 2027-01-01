/**
 * Mini-CRM V0 — lifecycle des leads (contacts qualifiables).
 *
 * Source de vérité partagée FE/BE pour :
 *   - la liste fermée des statuts (CHECK contrainte en DB)
 *   - les transitions autorisées (invariant service-layer)
 *
 * Aligné avec la migration backend/supabase/migrations/20260528_xtr_msg_crm_v0.sql
 * (colonnes `msg_crm_*` sur ___xtr_msg).
 *
 * IMPORTANT : toute évolution de LEAD_STATUSES doit s'accompagner d'une
 * migration mettant à jour la CHECK contrainte `chk_msg_crm_status`.
 */

export const LEAD_STATUSES = [
  'new',
  'contacted',
  'quoted',
  'won',
  'lost',
] as const;

export type LeadStatus = (typeof LEAD_STATUSES)[number];

/**
 * Transitions autorisées depuis chaque statut.
 *
 * - `new`       → contacté ou perdu
 * - `contacted` → devisé, gagné direct, ou perdu
 * - `quoted`    → gagné, perdu, ou retour à contacté (re-discussion)
 * - `won`       → terminal (succès commercial)
 * - `lost`      → ré-ouverture vers `new` autorisée (lead recyclé)
 *
 * Validé côté service avant l'UPDATE en DB pour produire un BadRequestException
 * lisible (sinon la CHECK contrainte renvoie une erreur Postgres cryptique).
 */
export const LEAD_TRANSITIONS: Readonly<
  Record<LeadStatus, readonly LeadStatus[]>
> = {
  new: ['contacted', 'lost'],
  contacted: ['quoted', 'won', 'lost'],
  quoted: ['won', 'lost', 'contacted'],
  won: [],
  lost: ['new'],
} as const;

export function isValidLeadTransition(
  from: LeadStatus,
  to: LeadStatus,
): boolean {
  if (from === to) return true; // no-op = autorisé
  return LEAD_TRANSITIONS[from].includes(to);
}

/** Longueur maximale du nom saisi dans le formulaire de contact. */
const CONTACT_NAME_MAX_LENGTH = 100;

/**
 * Contrôle du nom saisi dans le formulaire de contact, commun à la page et au
 * backend. Rend le message à afficher, ou `null` si le nom est accepté.
 *
 * Un nom de société qui ressemble à un domaine (« pieces-auto.fr ») est
 * accepté : seuls un protocole ou un « www. » désignent une adresse de site.
 */
export function contactNameError(name: string): string | null {
  if (/:\/\/|www\./i.test(name)) {
    return 'Indiquez votre nom, sans adresse de site.';
  }
  if (/[\r\n]/.test(name)) {
    return 'Le nom doit tenir sur une seule ligne.';
  }
  if (name.trim().length > CONTACT_NAME_MAX_LENGTH) {
    return `Le nom doit contenir au plus ${CONTACT_NAME_MAX_LENGTH} caractères.`;
  }
  return null;
}
