import { TABLES } from '@repo/database-types';
import { normalizeAlias } from '@repo/seo-url-contract';
import { Injectable, Logger } from '@nestjs/common';
import { SupabaseBaseService } from '@database/services/supabase-base.service';
import { CacheService } from '@cache/cache.service';
import { RpcGateService } from '@security/rpc-gate/rpc-gate.service';
import { ilikeContains } from '@common/utils/postgrest-filter.util';
// ⚠️ IMAGES: Utiliser image-urls.utils.ts - NE PAS définir de constantes locales
import { buildRackImageUrl } from '../../catalog/utils/image-urls.utils';

type SearchFilters = {
  marqueIds?: number[];
  gammeIds?: number[];
};

type Pagination = {
  page?: number;
  limit?: number;
};

type SearchParams = {
  query: string;
  filters?: SearchFilters;
  pagination?: Pagination;
  /** Si false (défaut), exclut les équivalences OEM (prs_kind >= 3) */
  includeEquivalences?: boolean;
};

interface SearchResultData {
  items: Record<string, unknown>[];
  total: number;
  page: number;
  limit: number;
  pages: number;
  executionTime: number;
  facets: Array<{
    field: string;
    label: string;
    values: Array<{ value: string; label: string; count: number }>;
  }>;
  fallbackType?: string;
  matchedGammes?: Array<{ id: number; name: string; alias: string }>;
}

export interface SearchResult {
  success: boolean;
  data: SearchResultData;
  executionTime?: number;
  cached?: boolean;
}

/** Row from pieces_marque */
interface PiecesMarqueRow {
  pm_id: string;
  pm_name: string;
  pm_oes: string | null;
  pm_alias: string | null;
}

/** Row from pieces_gamme (search context) */
interface PiecesGammeRow {
  pg_id: string;
  pg_name: string;
  pg_alias: string | null;
}

/** Displayable gamme, as listed for the search by name */
type GammeIndexRow = Pick<PiecesGammeRow, 'pg_name' | 'pg_alias'> & {
  pg_id: number;
};

/** Row from pieces_media_img (shadow: pmi_piece_id_i) */
interface PiecesMediaImgRow {
  pmi_piece_id_i: number;
  pmi_folder: string;
  pmi_name: string;
}

/** Row from pieces_price (shadow columns: _i=INTEGER, _n=NUMERIC) */
interface PriceRow {
  pri_piece_id_i: number;
  pri_pm_id: string;
  pri_vente_ttc_n: number;
  pri_consigne_ttc_n: number;
  pri_dispo: string;
}

/** Row of get_search_cheapest_pieces: a sellable piece with its price */
interface CheapestPieceRow {
  piece_id: number;
  piece_ref: string;
  piece_pg_id: number;
  piece_pm_id: number;
  piece_qty_sale: number;
  pri_vente_ttc_n: number;
  pri_consigne_ttc_n: number | null;
}

/** Formatted search result item */
interface SearchItem {
  id: string;
  piece_id: number;
  reference: string;
  brand: string;
  brandId: number;
  brandAlias: string | null;
  category: string;
  categoryId: number;
  categoryAlias: string | null;
  price: number;
  prices: {
    vente_ttc: number;
    consigne_ttc: number;
    total_ttc: number;
  };
  image: string;
  hasImage: boolean;
  inStock: boolean;
  qualite: string;
  stars: number;
  oemRef?: string;
  _isOEM: boolean;
  _oemRef: string | null;
  _qualityLevel: number;
  _isExactMatch: boolean;
  _isVariantMatch: boolean;
  _prsKind: number | null;
  _priceVenteTTC: number | null;
  _priceConsigneTTC: number | null;
  [key: string]: unknown;
}

/** Enriched piece row flowing through processResults */
interface SearchPieceRecord {
  piece_id: number;
  piece_pm_id: number;
  piece_pg_id: number;
  piece_ref: string;
  _priceVenteTTC: number | null;
  _priceConsigneTTC: number | null;
  _isOEM: boolean;
  _oemRef: string | null;
  _prsKind: number | null;
  _qualityLevel?: number;
  _isExactMatch?: boolean;
  _isVariantMatch?: boolean;
  [key: string]: unknown;
}

/**
 * Prix de vente croissant, sans déplacer les gammes ni les niveaux de
 * correspondance : une pièce ne change de place qu'avec celles de même gamme et
 * de même `_prsKind`. Dans ce couple, la référence saisie (`isExact`) passe
 * devant ; une pièce sans prix valide va à la fin ; à prix égal, l'ordre reçu
 * est gardé.
 */
export function sortByPriceWithinGroups<
  T extends Pick<SearchItem, 'categoryId' | '_prsKind' | '_priceVenteTTC'>,
>(items: readonly T[], isExact: (item: T) => boolean): T[] {
  const groups = new Map<
    string,
    Array<{ item: T; place: number; price: number; exact: boolean }>
  >();
  items.forEach((item, place) => {
    const key = `${item.categoryId}:${item._prsKind}`;
    const price = Number(item._priceVenteTTC);
    const entry = {
      item,
      place,
      price: price > 0 ? price : Infinity,
      exact: isExact(item),
    };
    const group = groups.get(key);
    if (group) group.push(entry);
    else groups.set(key, [entry]);
  });

  const sorted = [...items];
  for (const group of groups.values()) {
    const places = group.map((entry) => entry.place);
    group.sort((a, b) => {
      if (a.price === Infinity || b.price === Infinity)
        return Number(a.price === Infinity) - Number(b.price === Infinity);
      return Number(b.exact) - Number(a.exact) || a.price - b.price;
    });
    group.forEach((entry, rank) => {
      sorted[places[rank]] = entry.item;
    });
  }
  return sorted;
}

@Injectable()
export class SearchSimpleService extends SupabaseBaseService {
  protected readonly logger = new Logger(SearchSimpleService.name);

  // 🔑 Cache
  private readonly OEM_CACHE_PREFIX = 'search:v4:oem:';
  private readonly OEM_CACHE_TTL = 3600; // 1h
  private readonly GENERAL_CACHE_TTL = 1800; // 30min
  private readonly GAMME_INDEX_CACHE_KEY = 'search:v2:gamme-index';

  constructor(
    private readonly redisCache: CacheService,
    rpcGate: RpcGateService,
  ) {
    super();
    this.rpcGate = rpcGate;
  }

  // Dictionnaire mots-clés catégorie
  private readonly CATEGORY_KEYWORDS: Record<string, string[]> = {
    plaquette: ['plaquette', 'plaquettes', 'frein', 'freins'],
    filtre: ['filtre', 'filtres', 'air', 'huile', 'carburant', 'habitacle'],
    kit: ['kit', 'distribution', 'courroie', 'timing'],
    disque: ['disque', 'disques', 'frein', 'freinage'],
    amortisseur: ['amortisseur', 'amortisseurs', 'suspension'],
    bougie: ['bougie', 'bougies', 'allumage'],
    demarreur: ['demarreur', 'starter'],
    alternateur: ['alternateur', 'alternateurs'],
    radiateur: ['radiateur', 'refroidissement'],
    pompe: ['pompe', 'eau', 'carburant'],
  };

  /**
   * Extrait un éventuel mot-clé de catégorie et renvoie la ref sans ce mot.
   */
  private extractCategoryKeywords(query: string): {
    refPart: string;
    keyword: string | null;
  } {
    const lower = this.stripDiacritics(query.toLowerCase());
    const words = lower.split(/\s+/);

    for (const keywords of Object.values(this.CATEGORY_KEYWORDS)) {
      for (const kw of keywords) {
        if (words.includes(kw)) {
          const refPart = query
            .replace(new RegExp(`\\b${kw}\\b`, 'gi'), '')
            .trim();
          this.logger.log(
            `✂️ Séparation: "${query}" → REF="${refPart}" + CATÉGORIE="${kw}"`,
          );
          return { refPart, keyword: kw };
        }
      }
    }
    return { refPart: query, keyword: null };
  }

  /** Supprime les diacritiques/accents (é→e, è→e, ç→c, etc.) */
  private stripDiacritics(str: string): string {
    return str.normalize('NFD').replace(/[\u0300-\u036f]/g, '');
  }

  /** Nettoie une référence (supprime espaces/tirets/points) */
  private cleanReference(ref: string): string {
    return ref.replace(/[\s\-\.]/g, '');
  }

  /** Niveau de qualité: 1=OES, 2=Aftermarket, 4=Adaptable (3=ES à implémenter via consigne) */
  private getQualityLevel(marqueOes: string | null): number {
    if (marqueOes === 'O' || marqueOes === 'OES') return 1;
    if (marqueOes === 'A') return 2;
    return 4;
  }

  /**
   * Vraie OEM constructeur si majoritairement numérique et commence par chiffre.
   * Exclut les refs équipementiers qui commencent par lettres (K015212, TCKH221…)
   */
  private isRealOemReference(ref: string): boolean {
    const cleaned = this.cleanReference(ref);

    if (/^[a-z]{2,}/i.test(cleaned)) return false; // 2+ lettres au début -> équipementier
    if (/^[a-z]\d/i.test(cleaned)) return false; // lettre puis chiffre -> équipementier

    const digitCount = (cleaned.match(/\d/g) || []).length;
    const letterCount = (cleaned.match(/[a-z]/gi) || []).length;

    return (
      /^\d/.test(cleaned) &&
      (digitCount === 0 || digitCount / Math.max(letterCount, 1) > 3)
    );
  }

  /**
   * 🔎 Recherche OEM/simple avec tri OES prioritaire, cache Redis, facettes & pagination
   */
  async search(params: SearchParams) {
    const startTime = Date.now();
    const { query, filters, pagination, includeEquivalences = true } = params;
    const page = Math.max(1, pagination?.page ?? 1);
    const limit = Math.min(100, Math.max(1, pagination?.limit ?? 20));
    const offset = (page - 1) * limit;

    const cleanQuery = (query ?? '').trim();
    // Sans lettre ni chiffre, ne pas relire un ancien résultat ni chercher
    // ILIKE '%%' ou '%-%', qui trouvent des pièces sans rapport.
    if (!/[\p{L}\p{N}]/u.test(cleanQuery))
      return this.emptyResult(page, limit, startTime);

    const category = this.extractCategoryKeywords(cleanQuery);
    const refQuery = category.refPart;
    const categoryFilter = category.keyword;

    // Variantes de recherche (comme ClearSearchQuest PHP - UPPERCASE)
    const cleanedForSearch = refQuery.trim().toUpperCase();
    const queryVariants = [
      cleanedForSearch, // Version originale
      cleanedForSearch.replace(/\s+/g, ''), // Sans espaces "KH22"
      cleanedForSearch.replace(/([A-Z])(\d)/g, '$1 $2'), // Avec espace "KH 22"
      cleanedForSearch.replace(/([A-Z])(\d)/g, '$1-$2'), // Avec tiret "KH-22"
    ];
    // prs_search est écrit sans séparateur : "HU 712/11 X" y vaut "HU71211X"
    const hasSlash = cleanedForSearch.includes('/');
    if (hasSlash) {
      const withoutSlash = this.cleanReference(cleanedForSearch).replace(
        /\//g,
        '',
      );
      if (withoutSlash) queryVariants.push(withoutSlash);
    }
    const uniqueVariants = [...new Set(queryVariants)];

    const cacheKey = `${this.OEM_CACHE_PREFIX}${cleanQuery}:p${page}:l${limit}:f${JSON.stringify(
      filters || {},
    )}:eq${includeEquivalences ? '1' : '0'}:v${uniqueVariants.join('|')}`;

    // ⚡ Try cache
    try {
      const cached =
        await this.redisCache.get<Record<string, unknown>>(cacheKey);
      if (cached) {
        this.logger.log(
          `⚡ Cache HIT pour "${cleanQuery}" (${Date.now() - startTime}ms)`,
        );
        return {
          ...cached,
          executionTime: Date.now() - startTime,
          cached: true,
        };
      }
    } catch (e) {
      this.logger.warn(`⚠️ Erreur lecture cache Redis:`, e);
    }

    this.logger.log(
      `🔍 Recherche: "${refQuery}" → variantes: ${uniqueVariants.join(', ')}`,
    );

    // 🆕 SHORT-CIRCUIT: Si refQuery est vide (la requête entière est un mot-clé catégorie),
    // aller directement au fallback gamme-name au lieu de chercher "" dans les refs
    if (cleanedForSearch === '' && categoryFilter) {
      this.logger.log(
        `🎯 Requête catégorielle pure: "${cleanQuery}" → fallback gamme-name direct`,
      );
      const gammeResult = await this.searchByGammeName(categoryFilter);

      const trouvees = gammeResult.pieces.length > 0;

      // Toujours la réponse de ce chemin, même vide ou en erreur : continuer
      // chercherait une référence vide, qui trouve n'importe quelle pièce.
      // Une réponse vide n'est pas mise en cache.
      if (trouvees) {
        this.logger.log(
          `✅ Gamme-name direct: ${gammeResult.matchedGammes.map((g) => g.name).join(', ')} (${gammeResult.pieces.length} pièces)`,
        );
      }
      const result = await this.processResults(
        gammeResult.pieces,
        cleanQuery,
        filters,
        page,
        limit,
        offset,
        startTime,
        null, // pas de categoryFilter ici, les pièces sont déjà filtrées par gamme
        cacheKey,
      );
      if (trouvees && result.data) {
        result.data.fallbackType = 'gamme-name';
        result.data.matchedGammes = gammeResult.matchedGammes;
      }
      return result;
    }

    // 1) refs dans pieces_ref_search
    const searchRefsResult = await this.client
      .from(TABLES.pieces_ref_search)
      .select('prs_piece_id_i, prs_ref, prs_search, prs_kind')
      .in('prs_search', uniqueVariants)
      .limit(1000);

    const searchRefs = searchRefsResult.data || [];
    this.logger.log(
      `📋 ${searchRefs.length} références trouvées dans pieces_ref_search`,
    );

    // Avec une barre oblique, les lignes trouvées sont celles de la forme sans
    // barre : la référence telle que saisie reste cherchée dans pri_ref.
    const priceMatches =
      searchRefs.length === 0 || hasSlash
        ? await this.findPricesByRef(uniqueVariants[0])
        : [];

    // FALLBACK: Si pieces_ref_search est vide, rechercher dans pieces_price.pri_ref (beaucoup plus rapide !)
    let pieceIds: number[] = [];
    const prsKindMap = new Map<string, string>();

    if (searchRefs.length === 0) {
      this.logger.log(
        `⚠️ pieces_ref_search vide, fallback OPTIMISÉ sur pieces_price.pri_ref`,
      );

      this.logger.log(
        `🔄 Fallback: ${priceMatches.length} prix trouvés via pri_ref`,
      );

      if (priceMatches.length === 0) {
        // 🆕 Fallback 3: Recherche par nom de gamme (dernière chance)
        const gammeResult = await this.searchByGammeName(cleanQuery);

        if (gammeResult.pieces.length > 0) {
          this.logger.log(
            `🔍 Fallback gamme-name: "${cleanQuery}" → ${gammeResult.matchedGammes.map((g) => g.name).join(', ')} (${gammeResult.pieces.length} pièces)`,
          );
          const result = await this.processResults(
            gammeResult.pieces,
            refQuery,
            filters,
            page,
            limit,
            offset,
            startTime,
            categoryFilter,
            cacheKey,
          );
          if (result.data) {
            result.data.fallbackType = 'gamme-name';
            result.data.matchedGammes = gammeResult.matchedGammes;
          }
          return result;
        }

        return this.processResults(
          [],
          refQuery,
          filters,
          page,
          limit,
          offset,
          startTime,
          categoryFilter,
          cacheKey,
        );
      }

      // Récupérer les pièces correspondantes
      const matchedPieceIds = [
        ...new Set(priceMatches.map((p) => p.pri_piece_id_i)),
      ];
      const directPiecesResult = await this.client
        .from(TABLES.pieces)
        .select(
          'piece_id, piece_ref, piece_pg_id, piece_pm_id, piece_qty_sale, piece_display',
        )
        .in('piece_id', matchedPieceIds)
        .eq('piece_display', true);

      const directPieces = directPiecesResult.data || [];
      this.logger.log(`🔄 Fallback: ${directPieces.length} pièces trouvées`);

      // Utiliser ces pièces directement (prs_kind = '0' par défaut)
      pieceIds = directPieces.map((p) => p.piece_id);
      directPieces.forEach((p) => prsKindMap.set(String(p.piece_id), '0'));

      // Passer directement au traitement des prix (sauter la seconde requête pieces)
      const pieces = directPieces;

      // 3) Charger les prix disponibles (pri_dispo='1')
      const pricesResult = await this.client
        .from(TABLES.pieces_price)
        .select(
          'pri_piece_id_i, pri_pm_id, pri_vente_ttc_n, pri_consigne_ttc_n, pri_dispo',
        )
        .in(
          'pri_piece_id_i',
          pieces.map((p) => p.piece_id),
        )
        .eq('pri_dispo', '1');

      const prices = pricesResult.data || [];
      this.logger.log(`💰 ${prices.length} prix (pri_dispo='1')`);

      // Map des prix
      const priceMap = new Map<string, PriceRow>();
      for (const pr of prices) {
        priceMap.set(`${pr.pri_piece_id_i}-${pr.pri_pm_id}`, pr);
      }

      // Enrichir avec prs_kind et prix
      const enrichedPieces = pieces.map((p) => {
        const key = `${p.piece_id}-${p.piece_pm_id}`;
        const price = priceMap.get(key);
        const _prsKind = parseInt(
          prsKindMap.get(String(p.piece_id)) ?? '0',
          10,
        );

        return {
          ...p,
          _prsKind,
          _price: price ? Number(price.pri_vente_ttc_n) || 0 : 0,
          _deposit: price ? Number(price.pri_consigne_ttc_n) || 0 : 0,
          _hasPrice: !!price,
          _priceVenteTTC: price ? Number(price.pri_vente_ttc_n) || 0 : 0,
          _priceConsigneTTC: price ? Number(price.pri_consigne_ttc_n) || 0 : 0,
          _isOEM: false,
          _oemRef: null as string | null,
        };
      });

      // Tri par prs_kind puis prix*quantité
      const sortedPieces = enrichedPieces.sort((a, b) => {
        const kindA = a._prsKind || 99;
        const kindB = b._prsKind || 99;
        if (kindA !== kindB) return kindA - kindB;
        const priceA = (a._price || 0) * (a.piece_qty_sale || 1);
        const priceB = (b._price || 0) * (b.piece_qty_sale || 1);
        return priceB - priceA;
      });

      return this.processResults(
        sortedPieces,
        refQuery,
        filters,
        page,
        limit,
        offset,
        startTime,
        categoryFilter,
        cacheKey,
      );
    }

    // 2) Récupérer pièces visibles (piece_display=1) + champs utiles
    // (les pièces trouvées par la référence saisie ont prs_kind = '0', comme au repli)
    for (const p of priceMatches) prsKindMap.set(String(p.pri_piece_id_i), '0');
    pieceIds = [
      ...new Set([
        ...priceMatches.map((p) => p.pri_piece_id_i),
        ...searchRefs.map((r) => r.prs_piece_id_i),
      ]),
    ].filter((v) => Number.isFinite(v));

    if (pieceIds.length === 0) {
      return this.processResults(
        [],
        refQuery,
        filters,
        page,
        limit,
        offset,
        startTime,
        categoryFilter,
        cacheKey,
      );
    }

    const piecesResult = await this.client
      .from(TABLES.pieces)
      .select(
        'piece_id, piece_ref, piece_pg_id, piece_pm_id, piece_qty_sale, piece_display',
      )
      .in('piece_id', pieceIds)
      .eq('piece_display', true)
      .limit(1000);

    const pieces = piecesResult.data || [];
    this.logger.log(`📦 ${pieces.length} pièces (piece_display=1)`);

    if (pieces.length === 0) {
      return this.processResults(
        [],
        refQuery,
        filters,
        page,
        limit,
        offset,
        startTime,
        categoryFilter,
        cacheKey,
      );
    }

    // 3) Charger les prix disponibles (pri_dispo='1') — shadow columns (_i/_n)
    const pricesResult = await this.client
      .from(TABLES.pieces_price)
      .select(
        'pri_piece_id_i, pri_pm_id, pri_vente_ttc_n, pri_consigne_ttc_n, pri_dispo',
      )
      .in(
        'pri_piece_id_i',
        pieces.map((p) => p.piece_id),
      )
      .eq('pri_dispo', '1');

    const prices = pricesResult.data || [];
    this.logger.log(`💰 ${prices.length} prix (pri_dispo='1')`);

    // Maps
    const priceMap = new Map<string, PriceRow>();
    for (const pr of prices) {
      priceMap.set(`${pr.pri_piece_id_i}-${pr.pri_pm_id}`, pr);
    }

    // Remplir prsKindMap pour le flux normal (déjà déclaré plus haut)
    for (const ref of searchRefs) {
      const pid = String(ref.prs_piece_id_i);
      const current = prsKindMap.get(pid);
      const next = ref.prs_kind ?? '999';
      if (!current || next < current) prsKindMap.set(pid, next);
    }

    // 4) Enrichir & filtrer uniquement pièces ayant un prix dispo
    const enrichedPieces = pieces
      .map((piece) => {
        const priceKey = `${piece.piece_id}-${piece.piece_pm_id}`;
        const price = priceMap.get(priceKey);
        if (!price) return null;

        const prsKind = parseInt(
          prsKindMap.get(String(piece.piece_id)) ?? '999',
          10,
        );
        const _priceVenteTTC = Number(price.pri_vente_ttc_n) || 0;
        const _priceConsigneTTC = Number(price.pri_consigne_ttc_n) || 0;

        return {
          ...piece,
          _prsKind: Number.isFinite(prsKind) ? prsKind : 999,
          _priceVenteTTC,
          _priceConsigneTTC,
          _isOEM: true, // car trouvé via pieces_ref_search
          _oemRef: null as string | null, // renseigné plus bas
        };
      })
      .filter((p): p is NonNullable<typeof p> => Boolean(p));

    // attacher une ref OEM pour affichage si dispo
    const oemRefMap = new Map<string, string>();
    for (const r of searchRefs)
      oemRefMap.set(String(r.prs_piece_id_i), r.prs_ref);
    for (const p of enrichedPieces)
      p._oemRef = oemRefMap.get(String(p.piece_id)) ?? null;

    this.logger.log(`✅ ${enrichedPieces.length} pièces enrichies`);

    // 5) Filtrer les équivalences si non demandées (par défaut: matchs exacts + OEM directes)
    let piecesToSort = enrichedPieces;
    if (!includeEquivalences) {
      const beforeCount = piecesToSort.length;
      // prs_kind: 0=direct, 1=OEM équipementier, 2=OEM constructeur → garder tous
      // prs_kind: 3, 4 = équivalences croisées → exclure
      piecesToSort = piecesToSort.filter((p) => p._prsKind <= 2);
      const filteredOut = beforeCount - piecesToSort.length;
      if (filteredOut > 0) {
        this.logger.log(
          `🎯 Filtrage exact: ${filteredOut} équivalences exclues (prs_kind >= 3)`,
        );
      }
    }

    // 6) Tri façon PHP: PRS_KIND puis QTY*PRICE (desc)
    const sortedPieces = piecesToSort.sort((a, b) => {
      if (a._prsKind !== b._prsKind) return a._prsKind - b._prsKind;
      const scoreA = (a.piece_qty_sale || 1) * a._priceVenteTTC;
      const scoreB = (b.piece_qty_sale || 1) * b._priceVenteTTC;
      return scoreB - scoreA;
    });

    this.logger.log(
      `🔄 Tri: ${sortedPieces.filter((p) => p._prsKind === 0).length} direct (kind=0), ` +
        `${sortedPieces.filter((p) => p._prsKind === 1).length} OEM (kind=1)`,
    );

    // DEBUG: Vérifier ordre AVANT processResults
    if (sortedPieces.length > 0) {
      this.logger.log(
        `🔧 AVANT processResults - Premier: ${sortedPieces[0].piece_ref} (kind=${sortedPieces[0]._prsKind}), Dernier: ${sortedPieces[sortedPieces.length - 1].piece_ref} (kind=${sortedPieces[sortedPieces.length - 1]._prsKind})`,
      );
    }

    // 6) Retour formaté + facettes + pagination + cache
    return this.processResults(
      sortedPieces,
      refQuery,
      filters,
      page,
      limit,
      offset,
      startTime,
      categoryFilter,
      cacheKey,
    );
  }

  /**
   * Prix disponibles dont la référence contient la saisie. Une référence avec
   * barre oblique est cherchée telle quelle, sans espace et espacée :
   * "HU712/11X" et "HU 712/11 X" trouvent la même pièce.
   */
  private async findPricesByRef(ref: string) {
    const compact = ref.replace(/\s+/g, '');
    const spaced = compact.replace(/[A-Z](?=\d)|\d(?=[A-Z])/g, '$& ');
    const forms = ref.includes('/')
      ? [...new Set([ref, compact, spaced])]
      : [ref];

    const prices = this.client
      .from(TABLES.pieces_price)
      .select('pri_piece_id_i, pri_ref, pri_pm_id, pri_dispo');
    const matching =
      forms.length === 1
        ? prices.ilike('pri_ref', `%${ref}%`)
        : prices.or(
            forms.map((f) => `pri_ref.ilike.${ilikeContains(f)}`).join(','),
          );
    const { data } = await matching.eq('pri_dispo', '1').limit(100); // Limite raisonnable pour la performance
    return data || [];
  }

  private emptyResult(
    page: number,
    limit: number,
    startTime: number,
  ): SearchResult {
    return {
      success: true,
      data: {
        items: [],
        total: 0,
        page,
        limit,
        pages: 0,
        executionTime: Date.now() - startTime,
        facets: [],
      },
    };
  }

  private async processResults(
    pieces: SearchPieceRecord[],
    cleanQuery: string,
    filters: SearchFilters | undefined,
    page: number,
    limit: number,
    offset: number,
    startTime: number,
    categoryFilter: string | null = null,
    cacheKey: string,
  ): Promise<SearchResult> {
    if (!pieces || pieces.length === 0) {
      this.logger.log(`❌ 0 résultat pour "${cleanQuery}"`);
      return this.emptyResult(page, limit, startTime);
    }

    // Filtres marque/gamme
    let filtered = pieces;
    if (filters?.marqueIds?.length) {
      filtered = filtered.filter((p) =>
        filters.marqueIds!.includes(p.piece_pm_id),
      );
    }
    if (filters?.gammeIds?.length) {
      filtered = filtered.filter((p) =>
        filters.gammeIds!.includes(p.piece_pg_id),
      );
    }
    this.logger.log(`✅ ${filtered.length} pièces (après filtres)`);

    // Charger métadonnées marques/gammes + IMAGES
    const marqueIds = [
      ...new Set(filtered.map((p) => p.piece_pm_id).filter(Boolean)),
    ];
    const gammeIds = [
      ...new Set(filtered.map((p) => p.piece_pg_id).filter(Boolean)),
    ];
    const pieceIds = filtered.map((p) => p.piece_id);

    const [marquesResult, gammesResult, imagesResult] = await Promise.all([
      marqueIds.length
        ? this.client
            .from(TABLES.pieces_marque)
            .select('pm_id, pm_name, pm_oes, pm_alias')
            .in('pm_id', marqueIds.map(String))
        : Promise.resolve({ data: [] as PiecesMarqueRow[] }),
      gammeIds.length
        ? this.client
            .from(TABLES.pieces_gamme)
            .select('pg_id, pg_name, pg_alias')
            .in('pg_id', gammeIds.map(String))
        : Promise.resolve({ data: [] as PiecesGammeRow[] }),
      // 🖼️ Charger les images principales
      pieceIds.length
        ? this.client
            .from(TABLES.pieces_media_img)
            .select('pmi_piece_id_i, pmi_folder, pmi_name')
            .in('pmi_piece_id_i', pieceIds)
            .eq('pmi_display', 1)
        : Promise.resolve({ data: [] as PiecesMediaImgRow[] }),
    ]);

    const marqueMap = new Map<
      number,
      { name: string; oes: string | null; alias: string | null }
    >(
      (marquesResult.data || []).map((m) => [
        parseInt(m.pm_id, 10),
        { name: m.pm_name, oes: m.pm_oes, alias: m.pm_alias },
      ]),
    );
    const gammeMap = new Map<number, { name: string; alias: string | null }>(
      (gammesResult.data || []).map((g) => [
        parseInt(g.pg_id, 10),
        { name: g.pg_name, alias: g.pg_alias },
      ]),
    );
    // 🖼️ Map des images: pmi_piece_id -> URL complète via fonction centralisée
    const imageMap = new Map<number, string>(
      (imagesResult.data || []).map((img) => [
        img.pmi_piece_id_i,
        buildRackImageUrl({
          pmi_folder: img.pmi_folder,
          pmi_name: img.pmi_name,
        }),
      ]),
    );
    this.logger.log(`🖼️ ${imagesResult.data?.length || 0} images chargées`);

    // Formatter + qualité + OEM + IMAGE
    let items = filtered.map((p) => {
      const m = marqueMap.get(p.piece_pm_id);
      const g = gammeMap.get(p.piece_pg_id);
      const qualityLevel = this.getQualityLevel(m?.oes ?? null);
      const image = imageMap.get(p.piece_id) || '/images/pieces/default.png';

      const item: SearchItem = {
        id: String(p.piece_id),
        piece_id: p.piece_id, // 🔧 ID numérique aussi
        reference: p.piece_ref ?? '',
        brand: m?.name ?? '',
        brandId: p.piece_pm_id,
        brandAlias: m?.alias ?? null, // 🔧 Alias marque pour logo
        category: g?.name ?? '',
        categoryId: p.piece_pg_id,
        categoryAlias: g?.alias ?? null, // 🔧 Alias gamme pour URL
        price: p._priceVenteTTC ?? 0, // ✅ Prix (0 si non dispo)
        prices: {
          vente_ttc: p._priceVenteTTC ?? 0,
          consigne_ttc: p._priceConsigneTTC ?? 0,
          total_ttc: (p._priceVenteTTC ?? 0) + (p._priceConsigneTTC ?? 0),
        },
        image, // 🖼️ URL image principale
        hasImage: image !== '/images/pieces/default.png',
        inStock: (p._priceVenteTTC ?? 0) > 0, // ✅ En stock si prix > 0
        qualite: qualityLevel === 1 ? 'OES' : 'AFTERMARKET',
        stars: qualityLevel === 1 ? 6 : qualityLevel === 2 ? 5 : 3, // 🔧 Note qualité
        _isOEM: !!p._isOEM,
        _oemRef: p._oemRef ?? null,
        _qualityLevel: qualityLevel,
        _isExactMatch: false,
        _isVariantMatch: false,
        // Préserver les champs enrichis du tri précédent
        _prsKind: p._prsKind ?? null,
        _priceVenteTTC: p._priceVenteTTC ?? null,
        _priceConsigneTTC: p._priceConsigneTTC ?? null,
      };

      // exposer oemRef seulement si différente & OEM plausible
      if (item._oemRef) {
        const co = this.cleanReference(item._oemRef);
        const cr = this.cleanReference(item.reference);
        if (co !== cr && this.isRealOemReference(item._oemRef)) {
          item.oemRef = item._oemRef;
        }
      }
      return item;
    });

    // Filtre catégorie via mot-clé éventuel
    if (categoryFilter) {
      const before = items.length;
      const normalizedFilter = this.stripDiacritics(
        categoryFilter.toLowerCase(),
      );
      items = items.filter((it) =>
        this.stripDiacritics(it.category.toLowerCase()).includes(
          normalizedFilter,
        ),
      );
      this.logger.log(
        `🔎 Filtre catégorie "${categoryFilter}": ${items.length}/${before} résultats`,
      );
    }

    // Les pièces arrivent triées par prs_kind puis PIECE_QTY_SALE*PRI_VENTE_TTC décroissant (logique PHP) :
    // cet ordre fixe la suite des gammes. Le prix affiché les range ensuite dans chaque gamme, avant le découpage.
    const isOEMSearch = items.some((it) => it._isOEM);

    // Nettoyage flags internes
    for (const it of items) {
      delete it._isVariantMatch;
      delete it._isExactMatch;
      delete it._qualityLevel;
      delete it._isOEM;
      delete it._oemRef;
    }

    // Facettes
    const facets = this.generateFacets(items);

    // Pagination
    const total = items.length;
    const exactRef = this.cleanReference(cleanQuery).toUpperCase();
    const pageItems = sortByPriceWithinGroups(
      items,
      (it) => this.cleanReference(it.reference).toUpperCase() === exactRef,
    ).slice(offset, offset + limit);

    this.logger.log(
      `✅ Retour: ${pageItems.length}/${total} en ${Date.now() - startTime}ms`,
    );

    const result = {
      success: true,
      data: {
        items: pageItems,
        total,
        page,
        limit,
        pages: Math.ceil(total / limit),
        executionTime: Date.now() - startTime,
        facets,
      },
    };

    // 💾 Cache (calculer OEM à partir de la liste nettoyée: on l’a avant nettoyage via isOEMSearch)
    try {
      const cacheTTL = isOEMSearch
        ? this.OEM_CACHE_TTL
        : this.GENERAL_CACHE_TTL;
      await this.redisCache.set(cacheKey, result, cacheTTL);
      this.logger.log(`💾 Mis en cache (TTL: ${cacheTTL}s)`);
    } catch (e) {
      this.logger.warn(`⚠️ Erreur sauvegarde cache Redis:`, e);
    }

    return result;
  }

  /**
   * 🆕 Fallback: Recherche par nom de gamme (text search)
   * Quand la recherche par référence retourne 0 résultats,
   * on cherche dans pieces_gamme.pg_name pour trouver des catégories correspondantes.
   * Les pièces sont les moins chères de chaque gamme, places réparties entre
   * elles. Une lecture en erreur est journalisée et rend une liste vide.
   */
  private async searchByGammeName(
    query: string,
    limit: number = 200,
  ): Promise<{
    pieces: SearchPieceRecord[];
    matchedGammes: { id: number; name: string; alias: string }[];
  }> {
    this.logger.log(`🔍 Fallback gamme-name: "${query}"`);

    // 1) Chercher gammes correspondantes - priorité aux catégories principales (pg_level=1)
    //    pg_level='1' = catégories principales (Amortisseur, Plaquette de frein, Filtre à air...)
    //    pg_level='0' = sous-catégories obscures (Kit adaptateur-amortisseur...)
    //    Saisie et noms passent par la même normalisation : `ilike` distingue les
    //    accents et l'apostrophe typographique, la comparaison se fait donc ici.
    const normalizedQuery = normalizeAlias(query);
    const matches = normalizedQuery
      ? (await this.loadGammeIndex())
          .map((g) => ({ ...g, normalizedName: normalizeAlias(g.pg_name) }))
          .filter((g) => g.normalizedName.includes(normalizedQuery))
      : [];
    // La première gamme est celle que /search propose : le nom exact passe devant.
    const isExact = (g: (typeof matches)[number]) =>
      g.normalizedName === normalizedQuery;
    const gammes = [
      ...matches.filter(isExact),
      ...matches.filter((g) => !isExact(g)),
    ].slice(0, 10);

    if (!gammes.length) {
      this.logger.log(`❌ Aucune gamme trouvée pour "${query}"`);
      return { pieces: [], matchedGammes: [] };
    }

    this.logger.log(
      `📋 ${gammes.length} gamme(s): ${gammes.map((g) => g.pg_name).join(', ')}`,
    );

    // 2) Pièces vendables les moins chères, déjà dans l'ordre à servir : rang de
    //    prix dans la gamme, puis ordre des gammes.
    const { data, error } = await this.callRpc<CheapestPieceRow[]>(
      'get_search_cheapest_pieces',
      { p_gamme_ids: gammes.map((g) => g.pg_id), p_limit: limit },
      { source: 'api' },
    );
    if (error) {
      this.logger.error(
        `❌ get_search_cheapest_pieces pour "${query}": ${error.message}`,
      );
      return { pieces: [], matchedGammes: [] };
    }

    const enrichedPieces = (data ?? []).map(
      ({ pri_vente_ttc_n, pri_consigne_ttc_n, ...piece }) => ({
        ...piece,
        _prsKind: 0,
        _priceVenteTTC: Number(pri_vente_ttc_n),
        _priceConsigneTTC: Number(pri_consigne_ttc_n) || 0,
        _isOEM: false,
        _oemRef: null,
      }),
    );

    if (enrichedPieces.length > 0) {
      this.logger.log(
        `✅ Fallback gamme-name: ${enrichedPieces.length} pièces enrichies`,
      );
    }

    return {
      pieces: enrichedPieces,
      matchedGammes: gammes.map((g) => ({
        id: g.pg_id,
        name: g.pg_name,
        alias: g.pg_alias,
      })),
    };
  }

  /**
   * Gammes affichables (id, nom, alias), niveau le plus haut d'abord.
   * Lue par pages : PostgREST plafonne une lecture à 1000 lignes.
   * Une lecture en erreur est journalisée et n'est pas mise en cache.
   */
  private async loadGammeIndex(): Promise<GammeIndexRow[]> {
    const cached = await this.redisCache.get<GammeIndexRow[]>(
      this.GAMME_INDEX_CACHE_KEY,
    );
    if (cached) return cached;

    const pageSize = 1000;
    const gammes: GammeIndexRow[] = [];
    for (;;) {
      const { data, error } = await this.client
        .from(TABLES.pieces_gamme)
        .select('pg_id, pg_name, pg_alias')
        .eq('pg_display', '1')
        .order('pg_level', { ascending: false }) // Level 1 (main) avant level 0 (obscur)
        .order('pg_id') // ordre total : les pages ne se recouvrent pas
        .range(gammes.length, gammes.length + pageSize - 1);

      if (error) {
        this.logger.error(`❌ Erreur Supabase gamme: ${JSON.stringify(error)}`);
        return [];
      }
      gammes.push(...(data ?? []));
      if (!data || data.length < pageSize) break;
    }

    await this.redisCache.set(
      this.GAMME_INDEX_CACHE_KEY,
      gammes,
      this.GENERAL_CACHE_TTL,
    );
    return gammes;
  }

  private generateFacets(
    items: Array<{
      brandId?: number;
      brand?: string;
      categoryId?: number;
      category?: string;
    }>,
  ) {
    // MARQUE
    const m = new Map<number, { label: string; count: number }>();
    for (const it of items) {
      if (it.brandId && it.brand) {
        const ex = m.get(it.brandId);
        if (ex) ex.count++;
        else m.set(it.brandId, { label: it.brand, count: 1 });
      }
    }
    const marqueValues = Array.from(m.entries())
      .map(([id, v]) => ({ value: String(id), label: v.label, count: v.count }))
      .sort((a, b) => b.count - a.count);

    // GAMME
    const g = new Map<number, { label: string; count: number }>();
    for (const it of items) {
      if (it.categoryId && it.category) {
        const ex = g.get(it.categoryId);
        if (ex) ex.count++;
        else g.set(it.categoryId, { label: it.category, count: 1 });
      }
    }
    const gammeValues = Array.from(g.entries())
      .map(([id, v]) => ({ value: String(id), label: v.label, count: v.count }))
      .sort((a, b) => b.count - a.count);

    return [
      { field: 'marque', label: 'Marque', values: marqueValues },
      { field: 'gamme', label: 'Gamme', values: gammeValues },
    ];
  }
}
