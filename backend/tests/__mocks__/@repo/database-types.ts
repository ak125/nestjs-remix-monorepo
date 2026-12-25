/**
 * Jest mock for @repo/database-types
 *
 * The real package emits ESM (export *) which Jest can't parse.
 * This mock provides the TABLES constant used by PaymentDataService
 * and other services so that module resolution succeeds.
 */
export const TABLES = {
  xtr_order: 'xtr_order',
  xtr_order_line: 'xtr_order_line',
  xtr_customer: 'xtr_customer',
  xtr_invoice: 'xtr_invoice',
  xtr_invoice_line: 'xtr_invoice_line',
  xtr_customer_billing_address: 'xtr_customer_billing_address',
  xtr_customer_delivery_address: 'xtr_customer_delivery_address',
  xtr_msg: '___xtr_msg',
  xtr_product: 'xtr_product',
  ic_postback: 'ic_postback',
  pieces: 'pieces',
  pieces_marque: 'pieces_marque',
  auto_marque: 'auto_marque',
  auto_modele: 'auto_modele',
  auto_type: 'auto_type',
} as Record<string, string>;

// Plancher du catalogue véhicules : la vraie valeur, jamais une copie.
export { VEHICLE_CATALOG_MIN_YEAR } from '../../../../packages/database-types/src/constants';

// Contrôle du nom du formulaire de contact : la vraie règle, jamais une copie.
export { contactNameError } from '../../../../packages/database-types/src/leads';

// Re-export empty placeholders for other named exports
export const COLUMNS = {} as Record<string, Record<string, string>>;

// FAMILY_REGISTRY mock — minimal shape matching the real registry
// Used by buying-guide-quality.constants.ts, seo-v4.types.ts, etc.
export const FAMILY_REGISTRY: Record<
  number,
  {
    baseColor: string;
    gradient: string;
    icon: string;
    emoji: string;
    pic: string;
    domain: string;
    keywords: string[];
    seoTerms: string[];
    seoSwitch: string;
  }
> = {
  1: {
    baseColor: 'blue',
    gradient: 'from-blue-500 to-blue-700',
    icon: 'Filter',
    emoji: '🛢️',
    pic: 'Filtres.webp',
    domain: 'moteur',
    keywords: ['filtre'],
    seoTerms: ['filtre'],
    seoSwitch: 'nos pièces de qualité',
  },
  2: {
    baseColor: 'red',
    gradient: 'from-red-600 to-rose-700',
    icon: 'Disc',
    emoji: '🛞',
    pic: 'Freinage.webp',
    domain: 'chassis',
    keywords: ['frein', 'freinage'],
    seoTerms: ['frein', 'freinage'],
    seoSwitch: 'nos pièces de qualité',
  },
};

// Utility functions from the real package
export function findFamilyIdByKeyword(_keyword: string): number | null {
  return null;
}

export const FAMILY_DOMAIN_GROUPS: Record<string, number[]> = {
  moteur: [1],
  chassis: [2],
};

// Mini-CRM V0 — leads (cf. packages/database-types/src/leads.ts).
// Mirror exact des constantes du package pour que LeadsService et ses tests
// partagent la même invariant de transitions.
export const LEAD_STATUSES = [
  'new',
  'contacted',
  'quoted',
  'won',
  'lost',
] as const;

export type LeadStatus = (typeof LEAD_STATUSES)[number];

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
  if (from === to) return true;
  return LEAD_TRANSITIONS[from].includes(to);
}
