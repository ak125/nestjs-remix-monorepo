import { Injectable, Logger, NotFoundException } from '@nestjs/common';
import { SupabaseBaseService } from '@database/services/supabase-base.service';
import {
  type ImagePlace,
  type PlacedImageCredit,
  mergeImageCredits,
  withImageCredits,
} from '@common/utils/image-credit.util';
import type { LegalDocument } from './legal.service';

/** Auteurs à citer pour les photos d'une gamme. */
export interface GammePhotoCredits {
  pgId: number;
  gamme: string;
  credits: PlacedImageCredit[];
}

interface CreditedPhotoRow {
  rip_pg_id: number;
  rip_gamme_name: string;
  rip_slot_id: string;
  rip_section_id: string;
  rip_caption: string | null;
  rip_alt_text: string | null;
  rip_credit: unknown;
}

type PlacedPhotoRow = CreditedPhotoRow & Pick<ImagePlace, 'page' | 'section'>;

/** PostgREST ne rend pas plus de 1 000 lignes par lecture. */
const CREDIT_PAGE_SIZE = 1000;

const sectionKey = (row: PlacedPhotoRow) =>
  `${row.rip_pg_id} ${row.page} ${row.section}`;

/** Sections dont les photos n'ont pas toutes les mêmes sources. */
function sectionsWithSeveralSources(rows: PlacedPhotoRow[]): Set<string> {
  const first = new Map<string, string>();
  const mixed = new Set<string>();
  for (const row of rows) {
    const key = sectionKey(row);
    const sources = JSON.stringify(
      Array.isArray(row.rip_credit)
        ? row.rip_credit.map((credit) => credit?.source)
        : null,
    );
    if ((first.get(key) ?? sources) !== sources) mixed.add(key);
    first.set(key, first.get(key) ?? sources);
  }
  return mixed;
}

/**
 * Service de gestion des pages légales (couche de compatibilité legacy).
 * Gère les accès à la table ___legal_pages et le mapping legacy pageKey → documentType.
 * Extrait de LegalService pour isoler la logique des pages légales.
 */
@Injectable()
export class LegalPageService extends SupabaseBaseService {
  protected readonly logger = new Logger(LegalPageService.name);

  /**
   * Mapping des clés de pages légales (compatibilité legacy)
   */
  readonly pageMapping: Record<string, LegalDocument['type']> = {
    cgv: 'terms',
    cpuc: 'privacy',
    cu: 'terms',
    gcrg: 'warranty',
    liv: 'shipping',
    ml: 'privacy',
    ps: 'terms',
    rec: 'returns',
    us: 'custom',
  };

  constructor() {
    super();
  }

  // ==================== ___legal_pages TABLE METHODS ====================

  /**
   * Récupère une page légale depuis ___legal_pages
   * Table dédiée aux contenus légaux (CGV, mentions légales, etc.)
   */
  async getLegalPageFromAriane(alias: string): Promise<{
    alias: string;
    title: string;
    description: string;
    keywords: string;
    h1: string;
    content: string;
    breadcrumb: string;
    indexable: boolean;
  } | null> {
    try {
      this.logger.log(`Fetching legal page: ${alias}`);

      const { data, error } = await this.supabase
        .from('___legal_pages')
        .select(
          'alias, title, description, keywords, h1, content, breadcrumb, indexable',
        )
        .eq('alias', alias)
        .single();

      if (error) {
        this.logger.error(`Error fetching legal page ${alias}:`, error.message);
        return null;
      }

      if (!data) {
        this.logger.warn(`Legal page not found: ${alias}`);
        return null;
      }

      return {
        alias: data.alias,
        title: data.title || '',
        description: data.description || '',
        keywords: data.keywords || '',
        h1: data.h1 || '',
        content: data.content || '',
        breadcrumb: data.breadcrumb || '',
        indexable: data.indexable ?? true,
      };
    } catch (error) {
      this.logger.error(
        `Exception fetching legal page ${alias}:`,
        (error as Error).message,
      );
      return null;
    }
  }

  /**
   * Liste toutes les pages légales disponibles dans ___legal_pages
   */
  async getAllLegalPagesFromAriane(): Promise<
    Array<{
      alias: string;
      title: string;
      breadcrumb: string;
    }>
  > {
    try {
      const { data, error } = await this.supabase
        .from('___legal_pages')
        .select('alias, title, breadcrumb')
        .order('id', { ascending: true });

      if (error) {
        this.logger.error('Error fetching all legal pages:', error.message);
        return [];
      }

      return (data || []).map((row) => ({
        alias: row.alias,
        title: row.title || '',
        breadcrumb: row.breadcrumb || '',
      }));
    } catch (error) {
      this.logger.error(
        'Exception fetching all legal pages:',
        (error as Error).message,
      );
      return [];
    }
  }

  /**
   * Auteurs des photos en ligne sur les pages gamme (R1) et conseil (R3), par gamme.
   * Mêmes conditions que ces pages : R1 approuvée, R3 retenue et approuvée ou exportée.
   * Une lecture impossible lève une erreur : une liste vide ferait croire que personne n'est à citer.
   */
  async getPhotoCredits(): Promise<GammePhotoCredits[]> {
    const rows = [
      ...(await this.readPhotos('__seo_r1_image_prompts', ['approved'])),
      ...(await this.readPhotos(
        '__seo_r3_image_prompts',
        ['approved', 'exported'],
        true,
      )),
    ];

    // Photos sans crédit comprises : elles rendent aussi une section ambiguë.
    const mixed = sectionsWithSeveralSources(rows);
    const gammes = new Map<number, GammePhotoCredits>();
    const credited = rows.filter(({ rip_credit }) => rip_credit !== null);
    for (const row of withImageCredits(
      credited,
      'mentions légales',
      this.logger,
    )) {
      if (row.credits.length === 0) continue;
      const place: ImagePlace = { page: row.page, section: row.section };
      const legende = row.rip_caption || row.rip_alt_text;
      if (legende && mixed.has(sectionKey(row))) place.legende = legende;
      const known = gammes.get(row.rip_pg_id);
      gammes.set(row.rip_pg_id, {
        pgId: row.rip_pg_id,
        gamme: known?.gamme ?? row.rip_gamme_name,
        credits: [
          ...(known?.credits ?? []),
          ...row.credits.map((c) => ({ ...c, emplacements: [place] })),
        ],
      });
    }
    return [...gammes.values()]
      .map((gamme) => ({ ...gamme, credits: mergeImageCredits(gamme.credits) }))
      .sort((a, b) => a.gamme.localeCompare(b.gamme, 'fr'));
  }

  /** Photos en ligne, avec leur place : R1 par emplacement, R3 par section, comme les pages. */
  private async readPhotos(
    table: '__seo_r1_image_prompts' | '__seo_r3_image_prompts',
    statuses: string[],
    selectedOnly = false,
  ): Promise<PlacedPhotoRow[]> {
    const isR1 = table === '__seo_r1_image_prompts';
    const rows: PlacedPhotoRow[] = [];
    for (let from = 0; ; from += CREDIT_PAGE_SIZE) {
      let query = this.supabase
        .from(table)
        .select(
          'rip_pg_id, rip_gamme_name, rip_slot_id, rip_section_id, rip_caption, rip_alt_text, rip_credit',
        )
        .in('rip_status', statuses)
        .not('rip_image_url', 'is', null);
      if (selectedOnly) query = query.eq('rip_selected', true);
      const { data, error } = await query
        .order('rip_id', { ascending: true })
        .range(from, from + CREDIT_PAGE_SIZE - 1);
      if (error) {
        throw new Error(`Crédits photos, ${table} : ${error.message}`);
      }
      for (const row of (data ?? []) as CreditedPhotoRow[]) {
        rows.push({
          ...row,
          page: isR1 ? 'gamme' : 'conseils',
          section: isR1 ? row.rip_slot_id : row.rip_section_id,
        });
      }
      if ((data ?? []).length < CREDIT_PAGE_SIZE) return rows;
    }
  }

  // ==================== LEGACY COMPATIBILITY METHODS ====================

  /**
   * Méthode legacy pour récupérer une page légale (compatibilité).
   * Requires a callback to fetch document by type from the main LegalService.
   */
  async getLegalPage(
    pageKey: string,
    getDocumentByType: (
      type: LegalDocument['type'],
    ) => Promise<LegalDocument | null>,
  ) {
    const mappedType = this.pageMapping[pageKey];
    if (!mappedType) {
      throw new NotFoundException(`Type de page non reconnu: ${pageKey}`);
    }

    const document = await getDocumentByType(mappedType);
    if (!document) {
      throw new NotFoundException(`Page légale non trouvée: ${pageKey}`);
    }

    return {
      id: document.id,
      key: pageKey,
      title: document.title,
      content: document.content,
      summary: document.metadata?.summary || '',
      version: document.version,
      effectiveDate: document.effectiveDate,
      metadata: document.metadata,
    };
  }

  /**
   * Méthode legacy pour accepter une page légale (compatibilité).
   * Requires a callback to accept document from the main LegalService.
   */
  async acceptLegalPage(
    userId: string,
    pageKey: string,
    acceptDocument: (
      documentType: LegalDocument['type'],
      userId: string,
      ipAddress?: string,
      userAgent?: string,
    ) => Promise<void>,
    ipAddress?: string,
    userAgent?: string,
  ) {
    const mappedType = this.pageMapping[pageKey];
    if (!mappedType) {
      throw new NotFoundException(`Type de page non reconnu: ${pageKey}`);
    }

    await acceptDocument(mappedType, userId, ipAddress, userAgent);
    return { success: true };
  }

  /**
   * Méthode legacy pour vérifier l'acceptation (compatibilité).
   * Requires a callback to check acceptance from the main LegalService.
   */
  async hasAcceptedLegalPage(
    userId: string,
    pageKey: string,
    hasUserAcceptedDocument: (
      userId: string,
      documentType: LegalDocument['type'],
    ) => Promise<boolean>,
  ): Promise<boolean> {
    const mappedType = this.pageMapping[pageKey];
    if (!mappedType) {
      return false;
    }

    return await hasUserAcceptedDocument(userId, mappedType);
  }

  /**
   * Méthode legacy pour récupérer toutes les pages (compatibilité).
   * Requires a callback to fetch all documents from the main LegalService.
   */
  async getAllLegalPages(
    getAllDocuments: (filters?: {
      published?: boolean;
    }) => Promise<LegalDocument[]>,
  ) {
    const documents = await getAllDocuments({ published: true });
    return documents.map((doc) => ({
      page_key:
        Object.keys(this.pageMapping).find(
          (key) => this.pageMapping[key] === doc.type,
        ) || doc.type,
      title: doc.title,
      summary: doc.metadata?.summary || '',
      effective_date: doc.effectiveDate,
    }));
  }
}
