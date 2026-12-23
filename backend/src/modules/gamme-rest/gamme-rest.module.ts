import { Module } from '@nestjs/common';
import { GammeRestOptimizedController } from './gamme-rest-optimized.controller';
import { GammeRestRpcV2Controller } from './gamme-rest-rpc-v2.controller';
import { AdminGammeCacheController } from './controllers/admin-gamme-cache.controller'; // 🗄️ ADR-024 Phase 1 __gamme_page_cache
import { AdminR1RelatedBlocksCacheController } from './controllers/admin-r1-related-blocks-cache.controller'; // 🗄️ ADR-024 Phase 2 __seo_r1_related_blocks_cache
import { CatalogModule } from '../catalog/catalog.module';
import { DatabaseModule } from '../../database/database.module';
import { SeoModule } from '../seo/seo.module';
import { SeoProjectionReadModule } from '../seo-projection/seo-projection-read.module';
import {
  GammeDataTransformerService,
  GammeRpcService,
  GammeResponseBuilderService,
  GammePageDataService,
  BuyingGuideDataService,
} from './services';
import { GammeCacheWarmingService } from './services/gamme-cache-warming.service';
import { R1RelatedResourcesService } from './services/r1-related-resources.service';
import { R1ProjectionDecisionService } from './services/r1-projection-decision.service';

/**
 * 🚀 Module Gamme REST - Architecture modulaire
 *
 * - GammeRestRpcV2Controller: Endpoint ultra-optimisé (~75ms)
 * - GammeRestOptimizedController: Fallback classique (~680ms)
 * - AdminGammeCacheController: Admin endpoints pour __gamme_page_cache (ADR-024 Phase 1)
 * - Services réutilisables pour transformation de données
 */
@Module({
  imports: [CatalogModule, DatabaseModule, SeoModule, SeoProjectionReadModule],
  controllers: [
    GammeRestOptimizedController, // Fallback automatique
    GammeRestRpcV2Controller, // RPC V2 ultra-optimisé
    AdminGammeCacheController, // ADR-024 Phase 1 admin /api/admin/gamme-cache/*
    AdminR1RelatedBlocksCacheController, // ADR-024 Phase 2 admin /api/admin/r1-related-blocks-cache/*
  ],
  providers: [
    GammeDataTransformerService,
    GammeRpcService,
    GammeResponseBuilderService,
    GammePageDataService,
    BuyingGuideDataService,
    R1RelatedResourcesService,
    R1ProjectionDecisionService, // Corps R1 depuis la projection WIKI (réglage éteint par défaut)
    GammeCacheWarmingService, // 🔥 Préchauffage des pages gamme au démarrage
  ],
})
export class GammeRestModule {}
