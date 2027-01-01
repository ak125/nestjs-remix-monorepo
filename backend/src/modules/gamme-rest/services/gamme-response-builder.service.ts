import { Injectable, Logger } from '@nestjs/common';
import {
  GammeDataTransformerService,
  ConseilRow,
  InformationRow,
  EquipementierRow,
  CatalogueFamilleRow,
} from './gamme-data-transformer.service';
import { GammeRpcService } from './gamme-rpc.service';
import { BuyingGuideDataService } from './buying-guide-data.service';
import { isR1NoindexFollow } from '../../seo/services/r1-noindex.config';
import { ReferenceService } from '../../seo/services/reference.service';
import { SeoTitleEngineService } from '../../seo/services/seo-title-engine.service';
import { ResolvedPageSeo } from '../../seo/types/resolved-seo-field';
import { SeoChainOrchestratorService } from '../../seo/services/chain/seo-chain-orchestrator.service';
import { SeoFeatureFlagRegistry } from '../../seo/registries/seo-feature-flag.registry';
import { buildPieceVehicleUrlRaw } from '../../../common/utils/url-builder.utils';
import { stripHtmlForMeta } from '../../../utils/html-entities';
import { readWithImageCredit } from '@common/utils/image-credit.util';
// ⚠️ IMAGES: Utiliser image-urls.utils.ts - NE PAS définir de constantes locales
import {
  buildGammeImageUrl,
  buildModelImageUrl,
  buildProxyImageUrl,
  IMAGE_CONFIG,
} from '../../catalog/utils/image-urls.utils';
import {
  normalizeR1Images,
  r1CatalogueImage,
  type NormalizeResult,
  type RawR1ImageRow,
} from '../utils/r1-image-normalizer';
import {
  MAX_BLOCKS,
  MAX_LINKS_PER_BLOCK,
  type R1RelatedBlockKind,
  type R1RelatedBlocksPayload,
  type R1RelatedLink,
} from '../types/r1-related-links.types';
import { R1RelatedResourcesService } from './r1-related-resources.service';
import {
  ANCHOR_RE,
  HREF_ATTR_RE,
  R6GuideLinkPolicyService,
  applyGuideLinkRuleToBlocks,
  applyGuideLinkRuleToHtml,
  resolveGuideLink,
} from '../../seo/services/r6-guide-link-policy.service';
import {
  R4_CONSOLIDATION_OFF,
  type R4ConsolidationSnapshot,
  InternalLinkingService,
  R4ConsolidationPolicyService,
  applyReferenceLinkRuleToHtml,
  referenceLinkPath,
  unlinkGammeAliasLinks,
} from '../../seo';

interface MotorizationRow {
  type_id: number;
  marque_name?: string;
  marque_id?: number;
  marque_alias?: string;
  modele_name?: string;
  modele_id?: number;
  modele_alias?: string;
  modele_pic?: string;
  type_name?: string;
  type_fuel?: string;
  type_year_from?: string;
  type_year_to?: string;
  type_engine_code?: string;
  type_alias?: string;
  type_power_ps?: number;
  cgc_level?: string;
  [key: string]: unknown;
}

interface SeoFragmentRow {
  sis_id: number;
  sis_content: string;
  [key: string]: unknown;
}

/** RPC result shape for page data (aggregated + page + timings) */
interface GammeRpcPageData {
  aggregatedData: { [k: string]: unknown };
  pageData: { [k: string]: string | number | null | undefined };
  timings: {
    rpcTime?: number;
    totalTime: number;
    cacheHit: boolean;
    [k: string]: unknown;
  };
}

/**
 * Service de construction de la réponse finale
 */
@Injectable()
export class GammeResponseBuilderService {
  private readonly logger = new Logger(GammeResponseBuilderService.name);

  constructor(
    private readonly transformer: GammeDataTransformerService,
    private readonly rpcService: GammeRpcService,
    private readonly buyingGuideService: BuyingGuideDataService,
    private readonly referenceService: ReferenceService,
    private readonly seoTitleEngine: SeoTitleEngineService,
    private readonly relatedResources: R1RelatedResourcesService,
    private readonly chainOrchestrator: SeoChainOrchestratorService,
    private readonly chainFlags: SeoFeatureFlagRegistry,
    private readonly guideLinkPolicy: R6GuideLinkPolicyService,
    private readonly internalLinking: InternalLinkingService,
    private readonly r4Consolidation: R4ConsolidationPolicyService,
  ) {}

  /**
   * Construit la réponse complète RPC V2
   */
  async buildRpcV2Response(pgId: string) {
    const startTime = performance.now();
    const rpcResult = await this.rpcService.getPageDataRpcV2(pgId);
    const { aggregatedData, pageData, timings } = rpcResult as GammeRpcPageData;

    const pgIdNum = parseInt(pgId, 10);
    const pgNameSite = String(pageData.pg_name || '');
    const pgNameMeta = String(pageData.pg_name_meta || '');
    const pgAlias = String(pageData.pg_alias || '');
    const pgRelfollow = pageData.pg_relfollow;
    const pgLevel = pageData.pg_level;
    const pgPic = pageData.pg_img ? String(pageData.pg_img) : undefined;
    const pgWall = pageData.pg_wall ? String(pageData.pg_wall) : undefined;

    // Extraction données agrégées (cast depuis Record<string, unknown>)
    const seoData = aggregatedData?.seo as
      | { [k: string]: string | null | undefined }
      | undefined;
    const conseilsRaw = (aggregatedData?.conseils || []) as ConseilRow[];
    const informationsRaw = (aggregatedData?.informations ||
      []) as InformationRow[];
    const equipementiersRaw = (aggregatedData?.equipementiers ||
      []) as EquipementierRow[];
    const blogData = aggregatedData?.blog as
      | { [k: string]: string | null | undefined }
      | undefined;
    const catalogueFamilleRaw = (aggregatedData?.catalogue_famille ||
      []) as CatalogueFamilleRow[];
    const familleInfo = aggregatedData?.famille_info as
      | { mf_name?: string; [k: string]: unknown }
      | undefined;
    const motorisationsEnriched = (aggregatedData?.motorisations_enriched ||
      []) as MotorizationRow[];
    const seoFragments1 = (aggregatedData?.seo_fragments_1 ||
      []) as SeoFragmentRow[];
    const seoFragments2 = (aggregatedData?.seo_fragments_2 ||
      []) as SeoFragmentRow[];
    const cgcLevelStats = (aggregatedData?.cgc_level_stats || {
      level_1: 0,
      level_2: 0,
      level_3: 0,
      level_5: 0,
      total: 0,
    }) as {
      level_1: number;
      level_2: number;
      level_3: number;
      level_5: number;
      total: number;
    };
    const motorisationsBlogRaw = (aggregatedData?.motorisations_blog ||
      []) as MotorizationRow[];

    // Traitement SEO — SeoTitleEngine (P1 draft → P2 dynamic → P3 legacy → P4 fallback)
    const gammeStats = (aggregatedData?.gamme_stats || {}) as {
      products_total?: number;
      vehicles_total?: number;
      top_brands?: Array<{
        name: string;
        count: number;
        top: string;
        stars: string;
      }>;
    };
    // Marques : la même lecture des pièces en vente pour toutes les gammes. Les
    // agrégats SEO (top_brands) ne prouvent ni une offre active ni la première
    // monte : ils ne servent pas de repli.
    const offeredBrands = await this.rpcService.getPageBrands(
      pgIdNum,
      aggregatedData?.offered_brands,
    );
    // Titre et description : les marques en vente seulement, celles de top_brands
    // d'abord et dans son ordre (notoriété). Aucune marque en vente = aucun nom.
    const offeredNames = new Set(
      (offeredBrands ?? []).flatMap((b) => b.pm_name || []),
    );
    const brandNames = [
      ...new Set([
        ...(gammeStats.top_brands || [])
          .map((b) => b.name)
          .filter((n) => offeredNames.has(n)),
        ...offeredNames,
      ]),
    ];
    // Liste lue et vide : rien en vente, donc aucun nombre de références ni de
    // véhicules. Lecture en échec (null) : les nombres restent.
    const titleStats = offeredBrands?.length === 0 ? {} : gammeStats;
    const seoResolved = this.seoTitleEngine.resolve({
      pgNameSite,
      pgNameMeta,
      seoData: seoData as Parameters<
        typeof this.seoTitleEngine.resolve
      >[0]['seoData'],
      gammeStats: titleStats,
      brandNames,
    });
    const legacyTitle = this.transformer.contentCleaner(seoResolved.title);
    const legacyDescription = stripHtmlForMeta(seoResolved.description);
    const legacyKeywords = this.transformer.contentCleaner(
      seoResolved.keywords,
    );
    const legacyH1 = this.transformer.contentCleaner(seoResolved.h1);
    const legacyContent = seoResolved.content || '';

    // Phase 11 — SHADOW du resolver gated unifié (observe-only, 0 changement live).
    // Calcule la sortie gated (SeoFieldGate: brandAwareFit + scrub R1 symétrique) et logge
    // uniquement si elle diverge du live. Le live émis reste pageTitle/legacy* (flip = owner).
    try {
      const gated = this.seoTitleEngine.resolveGated({
        pgNameSite,
        pgNameMeta,
        seoData: seoData as Parameters<
          typeof this.seoTitleEngine.resolve
        >[0]['seoData'],
        gammeStats: titleStats,
        brandNames,
      });
      this.logSeoFieldGateDiffGamme(
        pgIdNum,
        { title: legacyTitle, description: legacyDescription, h1: legacyH1 },
        gated,
      );
    } catch (err) {
      this.logger.warn(
        `[SEO_FIELD_GATE] shadow compute failed (pg=${pgIdNum}): ${
          err instanceof Error ? err.message : 'unknown'
        }`,
      );
    }

    // PR-5 (plan seo-v9) — Shadow / on / off pour la chaîne SEO commune.
    // Surface = R1_GAMME_ROUTER (catalogue gamme sans contexte véhicule).
    const chainMode = this.chainFlags.mode('GAMME');
    let chainSeo: {
      title: string;
      description: string;
      keywords: string;
      h1: string;
      content: string;
    } | null = null;
    if (chainMode !== 'off') {
      chainSeo = await this.computeChainSeoForGamme({
        pgIdNum,
        pgAlias,
        pgNameSite,
        pgNameMeta,
        articlesCount: gammeStats.products_total ?? 0,
      }).catch((err) => {
        this.logger.warn(
          `[SEO_CHAIN_GAMME] mode=${chainMode} compute failed (pg=${pgIdNum}): ${
            err instanceof Error ? err.message : 'unknown'
          }`,
        );
        return null;
      });
    }

    const useChain = chainMode === 'on' && chainSeo !== null;
    const pageTitle = useChain ? chainSeo!.title : legacyTitle;
    const pageDescription = useChain
      ? chainSeo!.description
      : legacyDescription;
    const pageKeywords = useChain ? chainSeo!.keywords : legacyKeywords;
    const pageH1 = useChain ? chainSeo!.h1 : legacyH1;
    // sg_content contains intentional HTML — do NOT strip tags
    let pageContent = useChain ? chainSeo!.content : legacyContent;

    if (chainMode === 'shadow' && chainSeo) {
      this.logSeoChainDiffGamme(
        pgIdNum,
        {
          title: legacyTitle,
          description: legacyDescription,
          keywords: legacyKeywords,
          h1: legacyH1,
          content: legacyContent,
        },
        chainSeo,
      );
    }

    // 🖼️ Inject approved R1 editorial images into sg_content
    // If pageContent is empty, load it directly from __seo_gamme
    if (!pageContent || pageContent.length < 500) {
      try {
        const sbClient = this.buyingGuideService.getSupabaseClient();
        const { data: seoRow } = await sbClient
          .from('__seo_gamme')
          .select('sg_content')
          .eq('sg_pg_id', String(pgIdNum))
          .single();
        if (seoRow?.sg_content) {
          pageContent = seoRow.sg_content;
        }
      } catch (e) {
        this.logger.error(
          `[R1-IMG] seo_gamme load failed pg_id=${pgIdNum}: ${e}`,
        );
      }
    }

    // ── R1 Images: sélection déterministe via normalizer ──
    // Shape: see frontend/app/types/r1-images.types.ts (R1ImageItem)
    let r1HeroImageUrl: string | null = null;
    let r1ImageRows: RawR1ImageRow[] = [];
    let r1Images: NormalizeResult['images'] = {};
    try {
      const sbClient = this.buyingGuideService.getSupabaseClient();
      const { data: allApproved, error: imagesError } =
        await readWithImageCredit(
          (creditColumn) =>
            sbClient
              .from('__seo_r1_image_prompts')
              .select<
                string,
                RawR1ImageRow
              >(`rip_slot_id, rip_image_url, rip_alt_text, rip_caption, rip_aspect_ratio, rip_selected, rip_updated_at${creditColumn}`)
              .eq('rip_pg_id', pgIdNum)
              .eq('rip_status', 'approved')
              .not('rip_image_url', 'is', null)
              .order('rip_updated_at', { ascending: false }),
          `R1 pg_id=${pgIdNum}`,
          this.logger,
        );
      if (imagesError) throw new Error(imagesError.message);

      const normalized = normalizeR1Images(allApproved ?? [], {
        pgId: pgIdNum,
        logger: this.logger,
      });
      r1HeroImageUrl = normalized.heroImagePath;
      r1Images = normalized.images;
      r1ImageRows = allApproved ?? [];
    } catch (e) {
      this.logger.warn(`[R1-IMG] query failed pg_id=${pgIdNum}: ${e}`);
    }

    // ── R1 Related Resources: maillage contextuel ──
    const isSpringPage = pgIdNum === 188 && pgAlias === 'ressort-de-suspension';
    let springLinksDegraded = false;
    let relatedResources: R1RelatedBlocksPayload = { blocks: [] };
    try {
      const resources = await this.relatedResources.buildRelatedBlocks(
        pgIdNum,
        pgAlias,
        pgNameSite,
        { throwOnReadError: isSpringPage },
      );
      if (isSpringPage && !this.hasUsableRelatedBlocks(resources)) {
        throw new Error('Invalid R1 related links');
      }
      relatedResources = resources;
    } catch (e) {
      springLinksDegraded = isSpringPage;
      this.logger.warn(
        `[R1-LINKS] related blocks failed pg_id=${pgIdNum}: ${e}`,
      );
    }

    // Guide d'achat
    const guideAchat = this.buildGuideAchat(blogData, pgAlias);

    // ── Liens vers les guides d'achat (ADR-103 D5) ──
    // Ordre de rendu : « Liens utiles » (conseils si servi, puis guide) →
    // contenu éditorial → blocs de maillage. Les liens servis s'accumulent.
    // Le lien conseils n'est servi que via guideAchat.link (conseilsHref côté
    // front) : sans lui, le guide reste le seul accès à la page conseils.
    const guideLinkSnapshot = await this.guideLinkPolicy.getSnapshot();
    const guideLinkCtx = {
      currentPath: `/pieces/${pgAlias}-${pgIdNum}.html`,
      linkedPaths: new Set<string>(guideAchat?.link ? [guideAchat.link] : []),
    };
    const buyingGuideHref = pgAlias
      ? resolveGuideLink(pgAlias, guideLinkSnapshot, guideLinkCtx)
      : null;
    if (buyingGuideHref) guideLinkCtx.linkedPaths.add(buyingGuideHref);
    let relatedR4: R4ConsolidationSnapshot | undefined;
    let guideLinksChanged = 0;
    let gammeLinksDegraded = false;
    if (pageContent) {
      // Liens vers une page gamme : adresse canonique d'une R1 indexable,
      // sinon libellé sans lien (une cible sans identifiant répond 410).
      const gammeLinks = await this.resolveR1GammeLinks(pageContent, pgIdNum);
      pageContent = gammeLinks.html;
      gammeLinksDegraded = gammeLinks.degraded;
      // Liens vers une page conseil : adresse servie, sinon libellé sans lien.
      // Avant la règle des guides, qui compte les liens conseils déjà présents.
      pageContent = await this.internalLinking.resolveConseilsLinks(
        pageContent,
        guideLinkSnapshot.conseilsAliases,
      );
      const out = applyGuideLinkRuleToHtml(
        pageContent,
        guideLinkSnapshot,
        guideLinkCtx,
      );
      pageContent = out.html;
      guideLinksChanged += out.changed;
      // Liens vers les pages R4 redirigées (mandat ER) : vers leur page conseils.
      // Garde en panne : même marqueur que les liens de gamme, réponse non cachée.
      const r4Snapshot = await this.r4Consolidation.getSnapshot();
      if (isSpringPage) relatedR4 = r4Snapshot;
      if (r4Snapshot.degraded) gammeLinksDegraded = true;
      const r4Links = applyReferenceLinkRuleToHtml(
        pageContent,
        r4Snapshot,
        guideLinkCtx.currentPath,
      );
      if (r4Links.changed > 0) {
        pageContent = r4Links.html;
        this.logger.log(
          `[R4-LINKS] pg_id=${pgIdNum} contenu=${r4Links.changed} lien(s) modifié(s)`,
        );
      }
    }
    const countItems = (p: typeof relatedResources) =>
      p.blocks.reduce((n, b) => n + b.items.length, 0);
    const itemsBefore = countItems(relatedResources);
    relatedResources = applyGuideLinkRuleToBlocks(
      relatedResources,
      guideLinkSnapshot,
      guideLinkCtx,
    );
    const itemsRemoved = itemsBefore - countItems(relatedResources);
    if (guideLinksChanged > 0 || itemsRemoved > 0) {
      this.logger.log(
        `[R6-LINKS] pg_id=${pgIdNum} consolidation=${guideLinkSnapshot.consolidationEnabled} contenu=${guideLinksChanged} lien(s) modifié(s), maillage=${itemsRemoved} lien(s) retiré(s)`,
      );
    }

    const seoValidation = (aggregatedData?.seo_validation || {
      family_count: 0,
      gamme_count: 0,
    }) as { family_count: number; gamme_count: number };
    const noindexFollow = isR1NoindexFollow(pgIdNum);
    const isIndexable = !noindexFollow && String(pgLevel) === '1';
    const pageRobots = noindexFollow
      ? 'noindex, follow'
      : isIndexable
        ? 'index, follow'
        : 'noindex, nofollow';
    const canonicalLink = `pieces/${pgAlias}-${pgIdNum}.html`;

    // Traitement données
    const conseils = this.transformer.processConseils(conseilsRaw);
    const informations = this.transformer.processInformations(informationsRaw);
    const thumbnails = await this.rpcService.getGammeThumbnails(
      catalogueFamilleRaw.map((p) => p.pg_id),
    );
    const catalogueFiltres = this.transformer.processCatalogueFamille(
      catalogueFamilleRaw.map((p) => ({
        ...p,
        pg_img: thumbnails.get(p.pg_id) ?? null,
      })),
    );
    // Textes par marque : gardés là où la page les servait déjà, c'est-à-dire
    // quand cette liste n'était pas remplacée par les agrégats.
    const brandTexts = new Map(
      (gammeStats.top_brands?.length ?? 0) > equipementiersRaw.length
        ? []
        : equipementiersRaw.map((row) => [
            String(row.seg_pm_id || row.pm_id),
            row.seg_content || row.content,
          ]),
    );
    const equipementiers = this.transformer.processEquipementiers(
      (offeredBrands ?? []).map((brand) => ({
        ...brand,
        seg_content: brandTexts.get(String(brand.pm_id)),
      })),
    );

    // ✅ Utilise fonctions centralisées depuis image-urls.utils.ts

    // Traitement motorisations
    const motorisations = motorisationsEnriched.map(
      (item: MotorizationRow, index: number) => {
        const { fragment1, fragment2 } =
          this.rpcService.getSeoFragmentsByTypeId(
            item.type_id,
            seoFragments1,
            seoFragments2,
          );

        // Sélectionner une explication technique de manière rotative depuis informations
        const getExplication = (): string => {
          if (informations.length === 0) return '';

          // Utiliser type_id + index pour rotation équilibrée
          const rotationIndex = (item.type_id + index) % informations.length;
          const explication = informations[rotationIndex];

          // Reformuler pour intégrer naturellement
          if (!explication) return '';

          // Extraire la partie "pour..." si elle existe, sinon prendre tout
          const pourMatch = explication.match(/pour\s+(.+)/i);
          if (pourMatch) {
            return `, ${pourMatch[0]}`;
          }

          // Si commence par "La courroie...", extraire l'action principale
          if (
            explication.toLowerCase().includes('entraîne') ||
            explication.toLowerCase().includes('permet')
          ) {
            return ', pour assurer le bon fonctionnement des équipements';
          }

          return '';
        };

        // Note: getExplication() est appelé pour effet de bord potentiel mais le résultat n'est pas utilisé
        getExplication();

        // ✅ Construire l'URL de l'image via fonction centralisée
        const marqueAlias =
          item.marque_alias ||
          item.marque_name.toLowerCase().replace(/[^a-z0-9]+/g, '-');
        const carImage = buildModelImageUrl(marqueAlias, item.modele_pic);

        // Slugify pour les URLs
        // ✅ Utilise buildPieceVehicleUrlRaw centralisé

        // Construire la période
        const yearFrom = (item.type_year_from || '').trim();
        const yearTo = (item.type_year_to || '').trim();
        const periode =
          yearFrom && yearTo
            ? `${yearFrom} – ${yearTo}`
            : yearFrom
              ? `Depuis ${yearFrom}`
              : yearTo
                ? `Jusqu'à ${yearTo}`
                : '';

        // Construire le lien vers la page gamme avec véhicule
        // Format: /pieces/gamme-alias-ID/marque-alias-ID/modele-alias-ID/type-alias-ID.html
        // ✅ Utilise les alias de la DB (marque_alias, modele_alias, type_alias) au lieu de slugifier
        const link = buildPieceVehicleUrlRaw(
          { alias: pgAlias, id: pgIdNum },
          { alias: item.marque_alias || item.marque_name, id: item.marque_id },
          { alias: item.modele_alias || item.modele_name, id: item.modele_id },
          { alias: item.type_alias || item.type_name, id: item.type_id },
        );

        // Valider et nettoyer les fragments SEO
        const validateFragment = (frag: string, marqueName: string): string => {
          const cleaned = this.transformer.cleanSeoText(frag || '', marqueName);
          // Éviter fragments trop courts ou invalides
          if (
            cleaned.length < 10 ||
            cleaned.includes('undefined') ||
            cleaned.includes('null')
          ) {
            return '';
          }
          // Éviter duplications de mots consécutifs (ex: "contrôler contrôler")
          const words = cleaned.split(' ');
          const deduped = words.filter(
            (word, idx) => idx === 0 || word !== words[idx - 1],
          );
          return deduped.join(' ');
        };

        const cleanedFragment1 = validateFragment(
          fragment1 || '',
          item.marque_name,
        );
        const cleanedFragment2 = validateFragment(
          fragment2 || '',
          item.marque_name,
        );

        // Construire le titre complet : "[Gamme] [marque] [modèle] [type], [fragment1]"
        const buildTitle = () => {
          const hasFragment1 =
            cleanedFragment1 && cleanedFragment1.trim().length > 3;
          if (hasFragment1) {
            return `${pgNameSite} ${item.marque_name} ${item.modele_name} ${item.type_name}, ${cleanedFragment1}`;
          }
          return `${pgNameSite} ${item.marque_name} ${item.modele_name} ${item.type_name}`;
        };

        // Construire la description avec templates variés et cohérents grammaticalement
        const buildDescription = () => {
          const hasFragment1 =
            cleanedFragment1 && cleanedFragment1.trim().length > 3;
          const hasFragment2 =
            cleanedFragment2 && cleanedFragment2.trim().length > 3;

          // Vérifier si les fragments sont identiques ou très similaires
          const fragmentsAreSimilar =
            hasFragment1 &&
            hasFragment2 &&
            (cleanedFragment1 === cleanedFragment2 ||
              cleanedFragment1
                .toLowerCase()
                .startsWith(cleanedFragment2.toLowerCase().slice(0, 10)));

          // Utiliser les informations de la DB (__seo_gamme_info) comme finitions dynamiques
          // Ces informations sont déjà chargées dans 'informations' depuis la RPC
          const getFinitionFromDb = (): string => {
            if (informations.length === 0) {
              // Fallback si pas d'informations en DB
              return 'pour votre sécurité et le bon fonctionnement de votre véhicule.';
            }

            // Sélection rotative basée sur type_id + index
            const infoIndex = (item.type_id + index) % informations.length;
            const info = informations[infoIndex];

            if (!info || info.length < 10) {
              return 'pour votre sécurité et le bon fonctionnement de votre véhicule.';
            }

            // Extraire une partie pertinente de l'information
            let finition = info;

            // Chercher "pour" dans le texte et extraire à partir de là
            const pourIndex = info.toLowerCase().indexOf(' pour ');
            if (pourIndex > 0 && pourIndex < info.length - 20) {
              finition = info.substring(pourIndex + 1).trim();
              // S'assurer que ça commence par une minuscule
              finition = finition.charAt(0).toLowerCase() + finition.slice(1);
            } else {
              // Si la phrase commence par "Les plaquettes...", "L'usure...", etc.
              // On la garde mais on la reformule pour qu'elle s'intègre mieux
              if (info.match(/^(Les |L'|Il |En |Quand |Attention)/i)) {
                // Mettre la première lettre en minuscule pour l'intégrer après une virgule
                finition = info.charAt(0).toLowerCase() + info.slice(1);
              } else {
                // Chercher le verbe principal pour extraire la partie utile
                const verbMatch = info.match(
                  /(servent à|jouent|permettent|assurent|doivent être|sont)/i,
                );
                if (verbMatch && verbMatch.index) {
                  // Ajouter "les plaquettes de frein" devant pour donner un sujet
                  const afterVerb = info.substring(verbMatch.index).trim();
                  if (afterVerb.length > 15) {
                    finition = 'les plaquettes de frein ' + afterVerb;
                  }
                }
              }
            }

            // Ajouter un point final si nécessaire
            if (!finition.endsWith('.')) {
              finition = finition + '.';
            }

            return finition;
          };

          const finition = getFinitionFromDb();

          // Formater la finition pour la ponctuation correcte
          // Si la finition est une phrase longue, utiliser un point avant
          const isLongFinition = finition.length > 50;
          const separator = isLongFinition ? '. ' : ', ';
          const formattedFinition = isLongFinition
            ? finition.charAt(0).toUpperCase() + finition.slice(1)
            : finition;

          // Si fragments identiques, utiliser un seul fragment avec template amélioré
          if (fragmentsAreSimilar || (hasFragment1 && !hasFragment2)) {
            const fragment = cleanedFragment1;
            const capitalizedFragment =
              fragment.charAt(0).toUpperCase() + fragment.slice(1);
            const templateIndex = item.type_id % 5;

            switch (templateIndex) {
              case 0:
                return `${capitalizedFragment} les ${pgNameSite.toLowerCase()} ${item.marque_name} ${item.modele_name} ${item.type_name} ${item.type_power_ps} ch${separator}${formattedFinition}`;
              case 1:
                return `Pensez à ${fragment.toLowerCase()} avant installation${separator}${formattedFinition}`;
              case 2:
                return `${pgNameSite} ${item.marque_name} ${item.modele_name} ${item.type_name} ${item.type_power_ps} ch : ${fragment.toLowerCase()}. Pensez à vérifier avant montage${separator}${formattedFinition}`;
              case 3:
                return `Pour votre ${item.marque_name} ${item.modele_name} ${item.type_name} ${item.type_power_ps} ch, ${fragment.toLowerCase()}${separator}${formattedFinition}`;
              case 4:
                return `${capitalizedFragment} pour ${item.marque_name} ${item.modele_name} ${item.type_name} ${item.type_power_ps} ch${separator}${formattedFinition}`;
            }
          }

          // Templates variés basés sur type_id avec deux fragments distincts
          if (hasFragment1 && hasFragment2) {
            const templateIndex = item.type_id % 4;
            const cap1 =
              cleanedFragment1.charAt(0).toUpperCase() +
              cleanedFragment1.slice(1);
            const cap2 =
              cleanedFragment2.charAt(0).toUpperCase() +
              cleanedFragment2.slice(1);

            switch (templateIndex) {
              case 0:
                return `${cap2} les ${pgNameSite.toLowerCase()} ${item.marque_name} ${item.modele_name} ${item.type_name} ${item.type_power_ps} ch${separator}${formattedFinition}`;
              case 1:
                return `${cap1} pour ${item.marque_name} ${item.modele_name} ${item.type_name} ${item.type_power_ps} ch. ${cap2} avant installation${separator}${formattedFinition}`;
              case 2:
                return `${pgNameSite} ${item.marque_name} ${item.modele_name} ${item.type_name} ${item.type_power_ps} ch : ${cleanedFragment1.toLowerCase()}. Pensez à ${cleanedFragment2.toLowerCase()} avant montage${separator}${formattedFinition}`;
              case 3:
                return `Pour votre ${item.marque_name} ${item.modele_name} ${item.type_name} ${item.type_power_ps} ch, ${cleanedFragment1.toLowerCase()}${separator}${formattedFinition}`;
            }
          }

          // Sinon, description par défaut améliorée
          return `Achetez ${pgNameSite.toLowerCase()} ${item.marque_name} ${item.modele_name} ${item.type_name} ${item.type_power_ps} ch ${periode}, ${finition}`;
        };

        return {
          cgc_level: item.cgc_level || '1', // Niveau CGC (1=page gamme, 2=page marque, 3=page type)
          cgc_type_id: item.type_id,
          type_name: item.type_name,
          type_power_ps: item.type_power_ps,
          puissance: `${item.type_power_ps} ch`,
          type_year_from: item.type_year_from,
          type_year_to: item.type_year_to,
          periode: periode,
          modele_id: item.modele_id,
          modele_name: item.modele_name,
          marque_id: item.marque_id,
          marque_name: item.marque_name,
          engine_code: item.type_engine_code || null,
          image: carImage,
          link: link,
          title: buildTitle(),
          content: buildDescription(),
          description: buildDescription(),
          advice: cleanedFragment2 || buildTitle(),
        };
      },
    );

    // Traitement motorisations blog (niveau 5)
    const motorisationsBlog = motorisationsBlogRaw.map(
      (item: MotorizationRow) => {
        // ✅ Utilise fonction centralisée
        const marqueAlias =
          item.marque_alias ||
          item.marque_name.toLowerCase().replace(/[^a-z0-9]+/g, '-');
        const carImage = buildModelImageUrl(marqueAlias, item.modele_pic);

        const yearFrom = (item.type_year_from || '').trim();
        const yearTo = (item.type_year_to || '').trim();
        const periode =
          yearFrom && yearTo
            ? `${yearFrom} – ${yearTo}`
            : yearFrom
              ? `Depuis ${yearFrom}`
              : yearTo
                ? `Jusqu'à ${yearTo}`
                : '';

        const link = buildPieceVehicleUrlRaw(
          { alias: pgAlias, id: pgIdNum },
          { alias: item.marque_alias || item.marque_name, id: item.marque_id },
          { alias: item.modele_alias || item.modele_name, id: item.modele_id },
          { alias: item.type_alias || item.type_name, id: item.type_id },
        );

        return {
          cgc_level: item.cgc_level,
          type_id: item.type_id,
          type_name: item.type_name,
          puissance: `${item.type_power_ps} ch`,
          periode,
          modele_id: item.modele_id,
          modele_name: item.modele_name,
          marque_id: item.marque_id,
          marque_name: item.marque_name,
          image: carImage,
          link,
          title: `${item.marque_name} ${item.modele_name} ${item.type_name}`,
        };
      },
    );

    // 🚀 LCP V9: Start reference lookup early (runs in parallel with buying guide)
    const referencePromise = this.referenceService
      .getByPgId(pgIdNum, { throwOnReadError: isSpringPage })
      .catch(() => {
        if (isSpringPage) {
          springLinksDegraded = true;
          this.logger.warn(
            `[R1-LINKS] reference lookup failed pg_id=${pgIdNum}`,
          );
        }
        return null;
      });

    // 🔧 Fetch CNIT/Type Mine codes for all motorisations (parallel with buying guide)
    const uniqueTypeIds = [
      ...new Set(motorisationsEnriched.map((m: MotorizationRow) => m.type_id)),
    ];
    const technicalCodesPromise = this.rpcService
      .getTechnicalCodesByTypeIds(uniqueTypeIds)
      .catch(() => []);

    // Récupérer le contrat éditorial puis construire le guide orienté achat.
    const buyingGuideContract =
      await this.buyingGuideService.getBuyingGuideContractV1(pgId);
    const mappedBuyingGuide = buyingGuideContract
      ? this.buyingGuideService.toBuyingGuideV1(buyingGuideContract)
      : null;
    const antiWikiGate =
      this.buyingGuideService.passesBuyingGuideAntiWikiGate(mappedBuyingGuide);
    const useFallbackBuyingGuide = !antiWikiGate.ok;
    const gammeBuyingGuide = useFallbackBuyingGuide
      ? this.buyingGuideService.buildAutoBuyingGuideV1({
          pgId,
          pgName: pgNameSite,
          familyName: familleInfo?.mf_name || null,
        })
      : mappedBuyingGuide;

    // Map contract data to purchaseGuideData for QuickGuideSection (intro/timing/budget cards)
    const purchaseGuideData = buyingGuideContract
      ? {
          id: pgIdNum,
          pgId: pgId,
          intro: buyingGuideContract.intro,
          risk: buyingGuideContract.risk,
          timing: buyingGuideContract.timing,
          arguments: buyingGuideContract.arguments,
          howToChoose: buyingGuideContract.howToChoose,
          symptoms: buyingGuideContract.symptoms,
          // Une FAQ entièrement issue du gabarit de repli n'est pas publiée :
          // sans elle, la page R1 affiche et balise la FAQ du sélecteur.
          faq:
            buyingGuideContract.sectionSources.faq === 'fallback'
              ? []
              : buyingGuideContract.faq,
          h1Override: buyingGuideContract.h1Override || null,
          h2Overrides: buyingGuideContract.h2Overrides || null,
          heroSubtitle: buyingGuideContract.heroSubtitle || null,
          selectorMicrocopy: buyingGuideContract.selectorMicrocopy || null,
          microSeoBlock: buyingGuideContract.microSeoBlock || null,
          compatibilitiesIntro:
            buyingGuideContract.compatibilitiesIntro || null,
          equipementiersLine: buyingGuideContract.equipementiersLine || null,
          familyCrossSellIntro:
            buyingGuideContract.familyCrossSellIntro || null,
          interestNuggets: buyingGuideContract.interestNuggets || null,
          safeTableRows: buyingGuideContract.safeTableRows || null,
          visualPlan: buyingGuideContract.visualPlan || null,
          contentContract: buyingGuideContract.contentContract || null,
          hardRules: buyingGuideContract.hardRules || null,
        }
      : gammeBuyingGuide
        ? {
            id: pgIdNum,
            pgId: pgId,
            intro: {
              title: `À quoi sert ${pgNameSite} ?`,
              role: gammeBuyingGuide.compatibilityRules?.[0] || '',
              syncParts: gammeBuyingGuide.pairing?.recommended || [],
            },
            risk: {
              title: `Pourquoi remplacer ${pgNameSite} à temps ?`,
              explanation: '',
              consequences: [],
              costRange: '',
              conclusion: '',
            },
            timing: {
              title: 'Quand intervenir ?',
              years: 'Contrôle annuel recommandé',
              km: 'Contrôle à chaque révision',
              note: '',
            },
            arguments:
              gammeBuyingGuide.trustArguments?.slice(0, 4)?.map((a) => ({
                title: a.title,
                content: a.content,
                icon: a.icon,
              })) || [],
            howToChoose: null as string | null,
            symptoms: gammeBuyingGuide.symptoms || [],
            faq:
              gammeBuyingGuide.sectionSources?.faq === 'fallback'
                ? []
                : gammeBuyingGuide.faq || [],
            h1Override: null as string | null,
            h2Overrides: null as Record<string, string> | null,
            heroSubtitle: null as string | null,
            selectorMicrocopy: null as string[] | null,
            microSeoBlock: null as string | null,
            compatibilitiesIntro: null as string | null,
            equipementiersLine: null as string | null,
            familyCrossSellIntro: null as string | null,
            interestNuggets: null as Record<string, unknown> | null,
            safeTableRows: null as Array<{
              element: string;
              howToCheck: string;
            }> | null,
            visualPlan: null as Record<string, unknown> | null,
            contentContract: null as Record<string, unknown> | null,
            hardRules: null as Record<string, unknown> | null,
          }
        : null;

    // 🚀 LCP V9: Await reference (started in parallel with buying guide above)
    let referenceData: {
      slug: string;
      title: string;
      definition: string;
      roleMecanique: string | null;
      canonicalUrl: string | null;
    } | null = null;
    const ref = await referencePromise;
    if (ref && ref.definition) {
      // Page R4 redirigée (mandat ER) : lien vers sa page conseils.
      const r4Snapshot =
        relatedR4 ?? (await this.r4Consolidation.getSnapshot());
      if (isSpringPage) relatedR4 = r4Snapshot;
      if (r4Snapshot.degraded) gammeLinksDegraded = true;
      referenceData = {
        slug: ref.slug,
        title: ref.title,
        definition: ref.definition,
        roleMecanique: ref.roleMecanique,
        canonicalUrl: r4Snapshot.enabled
          ? referenceLinkPath(
              ref.slug,
              r4Snapshot,
              `/pieces/${pgAlias}-${pgIdNum}.html`,
            )
          : ref.canonicalUrl,
      };
    }

    // Le conseil 854 compare les deux pièces, sans devenir le guide de la 188.
    if (
      isSpringPage &&
      !springLinksDegraded &&
      guideLinkSnapshot.conseilsAliases.has('amortisseur')
    ) {
      // Sans texte ni encart, un bloc peut être le seul lien vers une R4.
      if (
        !relatedR4 &&
        relatedResources.blocks.some((block) =>
          block.items.some((item) => item.href.startsWith('/reference-auto/')),
        )
      ) {
        relatedR4 = await this.r4Consolidation.getSnapshot();
        if (relatedR4.degraded) gammeLinksDegraded = true;
      }
      if (!relatedR4?.degraded) {
        this.addAmortisseurLink(
          relatedResources,
          guideLinkCtx.linkedPaths,
          pageContent,
          relatedR4,
          referenceData?.canonicalUrl,
        );
      }
    }

    // 🔧 Await CNIT/Type Mine codes and build technicalCodes
    const technicalCodesRaw = await technicalCodesPromise;
    let technicalCodes: {
      items: Array<{
        vehicleLabel: string;
        typeId: number;
        mines: string[];
        cnits: string[];
      }>;
      totalMines: number;
      totalCnits: number;
    } | null = null;

    if (technicalCodesRaw.length > 0) {
      // Group codes by type_id
      const codesByType = new Map<
        string,
        { mines: Set<string>; cnits: Set<string> }
      >();
      for (const row of technicalCodesRaw) {
        const tid = row.tnc_type_id;
        if (!codesByType.has(tid)) {
          codesByType.set(tid, { mines: new Set(), cnits: new Set() });
        }
        const entry = codesByType.get(tid)!;
        if (row.tnc_code?.trim()) entry.mines.add(row.tnc_code.trim());
        if (row.tnc_cnit?.trim()) entry.cnits.add(row.tnc_cnit.trim());
      }

      // Map to motorisation items for vehicle labels
      const items: Array<{
        vehicleLabel: string;
        typeId: number;
        mines: string[];
        cnits: string[];
      }> = [];
      let totalMines = 0;
      let totalCnits = 0;

      for (const motor of motorisationsEnriched) {
        const codes = codesByType.get(String(motor.type_id));
        if (!codes) continue;
        const mines = [...codes.mines];
        const cnits = [...codes.cnits];
        if (mines.length === 0 && cnits.length === 0) continue;

        totalMines += mines.length;
        totalCnits += cnits.length;
        items.push({
          vehicleLabel: `${motor.marque_name} ${motor.modele_name} ${motor.type_name}`,
          typeId: motor.type_id,
          mines,
          cnits,
        });
      }

      if (items.length > 0) {
        technicalCodes = { items, totalMines, totalCnits };
      }
    }

    const totalTime = performance.now() - startTime;

    // ✅ URLs via fonctions centralisées
    const imageUrl = pgPic
      ? buildGammeImageUrl(pgPic)
      : IMAGE_CONFIG.DEFAULT_IMAGE;
    const wallUrl = pgWall
      ? buildProxyImageUrl(
          IMAGE_CONFIG.BUCKETS.UPLOADS,
          `articles/gammes-produits/wall/${pgWall}`,
        )
      : null;

    return {
      status: 200,
      meta: {
        title: pageTitle,
        description: pageDescription,
        keywords: pageKeywords,
        robots: pageRobots,
        canonical: canonicalLink,
      },
      hero: {
        h1: pageH1,
        content: pageContent,
        pg_name: pgNameSite,
        pg_alias: pgAlias,
        buyingGuideHref,
        image: r1HeroImageUrl
          ? buildProxyImageUrl(IMAGE_CONFIG.BUCKETS.UPLOADS, r1HeroImageUrl)
          : r1CatalogueImage(imageUrl, r1ImageRows),
        wall: wallUrl,
        famille_info: familleInfo || null,
      },
      r1Images: Object.keys(r1Images).length > 0 ? r1Images : undefined,
      relatedResources:
        relatedResources.blocks.length > 0 ? relatedResources : undefined,
      motorisations:
        motorisations.length > 0
          ? {
              title: `Motorisations compatibles`,
              items: motorisations,
            }
          : null,
      catalogueFiltres:
        catalogueFiltres.length > 0
          ? {
              title: familleInfo
                ? `Autres pièces de la famille ${familleInfo.mf_name}`
                : 'Pièces similaires',
              items: catalogueFiltres,
            }
          : null,
      // Alias pour compatibilité frontend
      catalogueMameFamille:
        catalogueFiltres.length > 0
          ? {
              title: familleInfo
                ? `Autres pièces de la famille ${familleInfo.mf_name}`
                : 'Pièces similaires',
              items: catalogueFiltres,
            }
          : null,
      equipementiers:
        equipementiers.length > 0
          ? {
              title: 'Nos équipementiers',
              items: equipementiers,
            }
          : null,
      conseils:
        conseils.length > 0
          ? {
              title: `Conseils d'entretien`,
              items: conseils,
            }
          : null,
      informations:
        informations.length > 0
          ? {
              title: `Informations sur ${pgNameSite || 'ce produit'}`,
              items: informations,
            }
          : null,
      guideAchat,
      // ✅ Nouveau contrat orienté décision d'achat (sans H1)
      gammeBuyingGuide: gammeBuyingGuide || null,
      // ✅ Données narratives pour QuickGuideSection (intro/timing/budget)
      purchaseGuideData,
      // ✅ Référence technique R4 (encart "En savoir plus")
      reference: referenceData,
      // 🔧 Codes CNIT / Type Mine pour fiche technique collapsible
      technicalCodes,
      motorisationsBlog:
        motorisationsBlog.length > 0
          ? {
              title: 'Véhicules cités dans nos guides',
              items: motorisationsBlog,
            }
          : null,
      seoValidation: {
        familyCount: seoValidation.family_count,
        gammeCount: seoValidation.gamme_count,
        relfollow: String(pgRelfollow) === '1' ? 1 : 0,
        isIndexable,
        robots: pageRobots,
        pgLevel: pageData.pg_level,
        pgRelfollow: pageData.pg_relfollow,
      },
      cgcLevelStats: {
        level1: cgcLevelStats.level_1,
        level2: cgcLevelStats.level_2,
        level3: cgcLevelStats.level_3,
        level5: cgcLevelStats.level_5,
        total: cgcLevelStats.total,
        description:
          'CGC_LEVEL: 1=motorisations grille, 2=page marque, 3=page type, 5=section blog',
      },
      // 🔗 SEO Switches pour maillage interne (ancres variées)
      seoSwitches: {
        verbs: seoFragments1.slice(0, 20).map((s: SeoFragmentRow) => ({
          id: s.sis_id,
          content: s.sis_content,
        })),
        nouns: seoFragments2.slice(0, 20).map((s: SeoFragmentRow) => ({
          id: s.sis_id,
          content: s.sis_content,
        })),
        verbCount: seoFragments1.length,
        nounCount: seoFragments2.length,
      },
      performance: {
        total_time_ms: totalTime,
        rpc_time_ms: timings.rpcTime,
        motorisations_count: cgcLevelStats.level_3 || motorisations.length,
        motorisations_blog_count: motorisationsBlog.length,
        catalogue_famille_count: catalogueFiltres.length,
        equipementiers_count: equipementiers.length,
        equipementiers_degraded: offeredBrands === null ? 1 : 0,
        conseils_count: conseils.length,
        informations_count: informations.length,
        guide_available: guideAchat ? 1 : 0,
        buying_guide_available: gammeBuyingGuide ? 1 : 0,
        buying_guide_source_verified:
          gammeBuyingGuide?.quality?.verified === true ? 1 : 0,
        buying_guide_quality_score: gammeBuyingGuide?.quality?.score ?? 0,
        buying_guide_fallback_used: useFallbackBuyingGuide ? 1 : 0,
        buying_guide_gate_ok: antiWikiGate.ok ? 1 : 0,
        buying_guide_gate_reasons: antiWikiGate.ok
          ? null
          : antiWikiGate.reasons.join(','),
        // Une réponse dont le maillage reste à vérifier ne doit pas être cachée.
        gamme_links_degraded: gammeLinksDegraded || springLinksDegraded ? 1 : 0,
      },
    };
  }

  // Le cache RPC peut contenir un JSON incomplet malgré son type déclaré.
  // Vérifier avant le décompte et la résolution de chaque adresse.
  private hasUsableRelatedBlocks(payload: R1RelatedBlocksPayload): boolean {
    const kinds = new Set<R1RelatedBlockKind>([
      'avoid-confusion',
      'buying-guide',
      'understand-maintain',
      'compatible-parts',
    ]);
    const text = (value: unknown) =>
      typeof value === 'string' && value.trim().length > 0;
    return (
      Array.isArray(payload?.blocks) &&
      payload.blocks.length <= MAX_BLOCKS &&
      payload.blocks.every(
        (block) =>
          kinds.has(block?.kind) &&
          text(block.heading) &&
          Array.isArray(block.items) &&
          block.items.length <= MAX_LINKS_PER_BLOCK &&
          block.items.every(
            (item) =>
              kinds.has(item?.kind) &&
              typeof item.href === 'string' &&
              item.href.startsWith('/') &&
              !item.href.startsWith('//') &&
              !/[\\\s]/.test(item.href) &&
              text(item.title) &&
              typeof item.reason === 'string' &&
              Number.isFinite(item.score),
          ),
      )
    );
  }

  private addAmortisseurLink(
    { blocks }: R1RelatedBlocksPayload,
    linkedPaths: ReadonlySet<string>,
    html: string | null | undefined,
    snapshot: R4ConsolidationSnapshot | undefined,
    referenceHref?: string | null,
  ): void {
    const href = '/blog-pieces-auto/conseils/amortisseur';
    const targets = new Set([href]);
    if (snapshot?.enabled) {
      for (const [slug, target] of snapshot.redirects) {
        if (target !== href) continue;
        // L'adresse R4 avant redirection se construit via l'API publique SEO.
        const source = referenceLinkPath(slug, R4_CONSOLIDATION_OFF, href);
        if (source) targets.add(source);
      }
    }
    const isGuide = (value?: string | null) => {
      if (!value) return false;
      const origin = 'https://www.automecanik.com';
      const url = URL.parse(value, origin);
      if (url?.origin !== origin) return false;
      const path = url.pathname.replace(/\/$/, '');
      return targets.has(path);
    };
    if (
      linkedPaths.has(href) ||
      isGuide(referenceHref) ||
      blocks.some((block) => block.items.some((item) => isGuide(item.href)))
    ) {
      return;
    }
    // La règle R4 peut ajouter un lien conseils après le premier relevé R6.
    for (const anchor of (html ?? '').matchAll(ANCHOR_RE)) {
      if (isGuide(HREF_ATTR_RE.exec(anchor[1])?.[3])) return;
    }

    const link: R1RelatedLink = {
      kind: 'avoid-confusion',
      title: 'Consulter le guide de l’amortisseur',
      href,
      reason:
        'Comparez le rôle de chaque pièce et les points à contrôler avant de choisir.',
      score: 0,
    };
    const existing = blocks.find((block) => block.kind === link.kind);
    if (existing) {
      if (existing.items.length < MAX_LINKS_PER_BLOCK) {
        existing.items.push(link);
      }
    } else if (blocks.length < MAX_BLOCKS) {
      blocks.push({
        kind: link.kind,
        heading: 'Ressort de suspension ou amortisseur ?',
        items: [link],
      });
    }
  }

  /**
   * Liens du texte R1 vers une page gamme (`resolveGammeAliasLinks`, cibles
   * `indexable`). Si la lecture des gammes échoue, la page reste servie : les
   * liens sans identifiant (qui répondent 410) perdent leur lien, le libellé
   * reste, et `degraded` signale une réponse à ne pas mettre en cache.
   */
  private async resolveR1GammeLinks(
    html: string,
    pgId: number,
  ): Promise<{ html: string; degraded: boolean }> {
    try {
      return {
        html: await this.internalLinking.resolveGammeAliasLinks(
          html,
          'indexable',
        ),
        degraded: false,
      };
    } catch (e) {
      this.logger.error(
        `[R1-GAMME-LINKS] pg_id=${pgId} résolution en échec, liens sans identifiant servis sans lien, réponse non cachée : ${e}`,
      );
      return { html: unlinkGammeAliasLinks(html), degraded: true };
    }
  }

  /**
   * Inject approved R1 editorial images into sg_content HTML.
   * Matches slot to H2 by keyword, inserts <figure> after the H2.
   */
  // injectR1Images removed — images are now structured data in r1Images map

  /**
   * Bloc « guide d'achat » : le conseil de la gamme (`aggregatedData.blog`).
   * Son lien vise la route /conseils/, indexée sur pg_alias — jamais sur
   * ba_alias, qui est le slug de l'article.
   */
  private buildGuideAchat(
    blogData: { [k: string]: string | null | undefined } | undefined,
    pgAlias: string,
  ) {
    if (!blogData) return null;
    return {
      id: blogData.ba_id,
      title: this.transformer.contentCleaner(blogData.ba_h1 || ''),
      alias: blogData.ba_alias,
      preview: this.transformer.contentCleaner(blogData.ba_preview || ''),
      // ✅ Utilise fonction centralisée
      image: blogData.ba_wall
        ? buildProxyImageUrl(
            IMAGE_CONFIG.BUCKETS.UPLOADS,
            `blog/${blogData.ba_wall}`,
          )
        : null,
      wall: blogData.ba_wall || '',
      link: `/blog-pieces-auto/conseils/${pgAlias}`,
      updated: blogData.ba_update,
    };
  }

  // ────────────────────────────────────────────────────────────────────
  // PR-5 (plan seo-v9) — branchement chaîne SEO commune en shadow/on
  // ────────────────────────────────────────────────────────────────────

  /**
   * Construit un `SeoChainInput` pour la surface R1_GAMME_ROUTER (catalogue
   * gamme SANS contexte véhicule) + appelle `SeoChainOrchestratorService.run()`.
   *
   * @returns le payload `seo` formaté pour fusion avec la sortie legacy, ou
   * `null` si chain renvoie title vide (fallback legacy).
   */
  private async computeChainSeoForGamme(input: {
    pgIdNum: number;
    pgAlias: string;
    pgNameSite: string;
    pgNameMeta: string;
    articlesCount: number;
  }): Promise<{
    title: string;
    description: string;
    keywords: string;
    h1: string;
    content: string;
  } | null> {
    const baseUrl = process.env.SITE_URL ?? 'https://www.automecanik.com';

    const out = await this.chainOrchestrator.run({
      surfaceKey: 'R1_GAMME_ROUTER',
      pgId: input.pgIdNum,
      typeId: 0, // pas de véhicule pour R1_GAMME_ROUTER
      vehicleId: null,
      variables: {
        gamme: input.pgNameSite,
        gammeMeta: input.pgNameMeta || input.pgNameSite,
        // Variables véhicule vides (R1_GAMME_ROUTER n'a pas de véhicule).
        marque: '',
        marqueMeta: '',
        marqueMetaTitle: '',
        modele: '',
        modeleMeta: '',
        type: '',
        typeMeta: '',
        annee: '',
        nbCh: 0,
        carosserie: '',
        fuel: '',
        codeMoteur: '',
        articlesCount: input.articlesCount,
        gammeLevel: 1,
        isTopGamme: false,
      },
      ids: { pgAlias: input.pgAlias },
      baseUrl,
      breadcrumbs: [],
    });

    if (!out.template.title) return null;

    return {
      title: out.template.title,
      description: out.template.description,
      keywords: out.template.keywords,
      h1: out.template.h1,
      content: out.template.content,
    };
  }

  /**
   * Log structuré de la divergence legacy vs chain pour mode shadow.
   * Format : 1 ligne JSON, indexable Sentry/grep/jq.
   */
  private logSeoChainDiffGamme(
    pgId: number,
    legacy: {
      title: string;
      description: string;
      keywords: string;
      h1: string;
      content: string;
    },
    chain: {
      title: string;
      description: string;
      keywords: string;
      h1: string;
      content: string;
    },
  ): void {
    const diff = {
      flag: 'SEO_CHAIN_GAMME',
      mode: 'shadow',
      pg_id: pgId,
      title_eq: legacy.title === chain.title,
      description_eq: legacy.description === chain.description,
      keywords_eq: legacy.keywords === chain.keywords,
      h1_eq: legacy.h1 === chain.h1,
      content_eq: legacy.content === chain.content,
      legacy_title_len: legacy.title.length,
      chain_title_len: chain.title.length,
    };
    this.logger.log(`[SEO_CHAIN_GAMME_SHADOW] ${JSON.stringify(diff)}`);
  }

  /**
   * Phase 11 — Log structuré du diff resolver gated vs sortie live, en SHADOW.
   * N'émet QUE si au moins un champ diverge (haut signal, pas de bruit en prod).
   * Observe-only : ne change jamais la valeur émise. 1 ligne JSON indexable.
   */
  private logSeoFieldGateDiffGamme(
    pgId: number,
    live: { title: string; description: string; h1: string },
    gated: ResolvedPageSeo,
  ): void {
    const titleEq = live.title === gated.title.value;
    const descEq = live.description === gated.description.value;
    const h1Eq = live.h1 === gated.h1.value;
    if (titleEq && descEq && h1Eq) return; // aucun changement → aucun log

    const diff = {
      flag: 'SEO_FIELD_GATE',
      mode: 'shadow',
      pg_id: pgId,
      title_eq: titleEq,
      description_eq: descEq,
      h1_eq: h1Eq,
      live_title_len: live.title.length,
      gated_title_len: gated.title.value.length,
      title_stage: gated.title.sourceStage,
      desc_stage: gated.description.sourceStage,
      title_degraded: gated.title.degraded,
      desc_degraded: gated.description.degraded,
      desc_degrade_reason: gated.description.degradeReason,
      resolver_version: gated.title.resolverVersion,
    };
    this.logger.log(`[SEO_FIELD_GATE_SHADOW] ${JSON.stringify(diff)}`);
  }
}
