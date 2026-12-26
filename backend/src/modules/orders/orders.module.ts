import { Module, forwardRef } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { DatabaseModule } from '../../database/database.module';
import { ShippingModule } from '../shipping/shipping.module';
import { CartModule } from '../cart/cart.module';
import { ApiModule } from '../api.module';
import { AuthModule } from '../../auth/auth.module';
import { SupplierTruthReadModule } from '../supplier-truth/supplier-truth-read.module';

// 🆕 Contrôleur unifié Phase 3
import { OrdersController } from './controllers/orders.controller';

// ✅ Contrôleurs spécialisés (à garder)
import { OrderArchiveController } from './controllers/order-archive.controller';
import { TicketsController } from './controllers/tickets.controller';
import { OrderActionsController } from './controllers/order-actions.controller';
import {
  OrderBillingAdminController,
  OrderInvoiceCustomerController,
} from './controllers/order-billing.controller';
import { OrderCustomerMailController } from './controllers/order-customer-mail.controller';

// Services consolidés - Phase 2
import { OrderCalculationService } from './services/order-calculation.service';
import { OrdersService } from './services/orders.service';
import { OrderStatusService } from './services/order-status.service';
import { OrderArchiveService } from './services/order-archive.service';
import { TicketsService } from './services/tickets.service';
import { OrderActionsService } from './services/order-actions.service';
import { OrderLineSupplierService } from './services/order-line-supplier.service';
import { SupplierOrderPreparationService } from './services/supplier-order-preparation.service';
import { SupplierLiveQuoteService } from '../supplier-truth';
import { OrderCleanupService } from './services/order-cleanup.service';
import { OrderBillingService } from './services/order-billing.service';
import { OrderCustomerMailService } from './services/order-customer-mail.service';

// Event listeners
import { OrderAuditListener } from './listeners/order-audit.listener';
import { OrderEmailListener } from './listeners/order-email.listener';

/**
 * 📦 MODULE ORDERS - Version Consolidée Phase 3
 *
 * Phase 2 (Complétée) ✅:
 * - Services consolidés: 8 → 5 services
 * - Doublons éliminés: -66%
 * - Architecture services claire
 *
 * Phase 3 (En cours) 🚀:
 * - Contrôleurs consolidés: 10 → 4 contrôleurs (-60%)
 * - Routes unifiées sous /api/orders/*
 * - Architecture finale propre
 *
 * Contrôleurs actifs:
 * 1. OrdersController: Routes principales (client + admin)
 * 2. OrderArchiveController: Archivage
 * 3. TicketsController: SAV
 * (statut ligne = OrderActionsController/OrderActionsService — SoT unique, F3 audit 2026-05-22)
 *
 * Services actifs:
 * 1. OrdersService: CRUD principal
 * 2. OrderCalculationService: Calculs
 * 3. OrderStatusService: Workflow statuts
 * 4. OrderArchiveService: Archivage
 * 5. TicketsService: SAV
 */
@Module({
  imports: [
    forwardRef(() => DatabaseModule),
    ShippingModule,
    CartModule, // Pour ShippingCalculatorService (Colissimo 2026)
    ApiModule, // Pour accéder au LegacyOrderService si besoin
    AuthModule, // Pour guest checkout (AuthService)
    ConfigModule,
    SupplierTruthReadModule, // Décision 50 : annuaire fournisseurs (lecture seule)
  ],
  controllers: [
    // 🆕 Phase 3: Contrôleur unifié principal
    OrdersController, // /api/orders/* (client + admin)

    // ✅ Contrôleurs spécialisés (gardés)
    OrderArchiveController, // /order-archive/* (archivage)
    TicketsController, // /api/tickets/* (SAV)
    OrderActionsController, // /api/admin/orders/* (ACTIONS BACKOFFICE)
    OrderBillingAdminController, // Mandat BM : /api/admin/orders/:id/billing/*
    OrderInvoiceCustomerController, // Mandat BM : /api/orders/:id/invoice.pdf
    OrderCustomerMailController, // Mandat CG : /api/admin/orders/:id/customer-mail*
  ],
  providers: [
    // Services consolidés Phase 2
    OrdersService, // Service principal CRUD
    OrderCalculationService, // Calculs
    OrderStatusService, // Workflow statuts
    OrderArchiveService, // Archivage
    TicketsService, // SAV
    OrderActionsService, // Actions backoffice
    OrderLineSupplierService, // Décision 50 : proposition fournisseur (lecture)
    SupplierOrderPreparationService, // Mandat BK : commande fournisseur préparée (essai, sans envoi)
    {
      // Mandat BK : relecture live d'un portail (lecture seule). Fabrique :
      // ses dépendances (connecteurs, identifiants) sont des fonctions.
      provide: SupplierLiveQuoteService,
      useFactory: () => new SupplierLiveQuoteService(),
    },
    OrderCleanupService, // Cron: cleanup orphelins idempotency + resume tokens
    OrderAuditListener, // Event: audit trail → __admin_audit_log
    OrderEmailListener, // Event: mail d'expédition seul (mandat CG)
    OrderBillingService, // Mandat BM : facture à l'expédition (ORDER_BILLING_ENABLED)
    OrderCustomerMailService, // Mandat CG : « Écrire au client », relu puis envoyé
  ],
  exports: [
    // Export des services consolidés
    OrdersService,
    OrderCalculationService,
    OrderStatusService,
    OrderArchiveService,
    TicketsService,
    OrderActionsService,
  ],
})
export class OrdersModule {}
