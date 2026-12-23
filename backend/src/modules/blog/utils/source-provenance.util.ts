/**
 * Source-provenance humanizer — SINGLE source of truth for converting internal
 * provenance metadata (sgc_sources entries, sgpg_source_type/ref, sg_draft_source)
 * into user-facing E-E-A-T labels.
 *
 * Extracted from BlogSeoService (R3 conseil path) so R6 (guide d'achat) reuses the
 * SAME vocabulary instead of leaking the raw machine value (e.g. the literal "rag")
 * into the public "Sources et fiabilité" badge. Do not diverge per role.
 *
 * A label is returned only when the descriptor names a real source (governed wiki,
 * manufacturer manual, PDF document). Anything else returns null: the caller shows
 * no source at all.
 *
 * Provenance tiers (canon, ADR-031/046): "rag"/"rag-legacy" = legacy RAG knowledge
 * doc; "web" = supplementary web ref; "wiki" = governed wiki projection (inert until
 * the wiki→projection writer produces wiki content). RAG is a chatbot consumer, never
 * a content source — a legacy RAG document therefore never gets a label, whatever its
 * ref looks like (`.pdf`, `OEM`).
 */
import {
  isLegacyRagTier,
  SOURCE_TIER,
} from '../../../config/source-provenance.constants';

/** Object-shaped source descriptor (sgc_sources JSON array entries, sgpg_source_*). */
export interface ProvenanceDescriptor {
  type?: string | null;
  ref?: string | null;
}

/** Legacy RAG document: declared by its tier, or recognised by its `gammes/` path. */
function isLegacyRagDocument(type: string, ref: string): boolean {
  return isLegacyRagTier(type) || ref.startsWith('gammes/');
}

/** Convert internal source metadata into a user-facing label, or null. */
export function humanizeProvenance(s: ProvenanceDescriptor): string | null {
  const type = (s.type ?? '').trim().toLowerCase();
  const ref = (s.ref ?? '').trim();

  if (isLegacyRagDocument(type, ref)) return null;
  if (type === SOURCE_TIER.WIKI) return 'Base de connaissances AutoMecanik';
  // A web page that mentions OEM is not a manufacturer manual.
  if (type !== SOURCE_TIER.WEB && ref.includes('OEM'))
    return 'Manuel constructeur';
  if (ref.toLowerCase().endsWith('.pdf')) return 'Documentation technique';
  return null;
}

/** Convert a raw string source ref into a user-facing label, or null. */
export function humanizeProvenanceRef(ref: string): string | null {
  return humanizeProvenance({ ref });
}
