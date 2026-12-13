/**
 * DiagnosticEngine Module — Moteur de raisonnement mecanique
 *
 * Slice 2 : 5 engines deterministes.
 * Tables : __diag_system, __diag_symptom, __diag_cause,
 *          __diag_symptom_cause_link, __diag_safety_rule,
 *          __diag_maintenance_operation, __diag_maintenance_symptom_link,
 *          __diag_session
 */
import { Module, Logger } from '@nestjs/common';
import { DatabaseModule } from '../../database/database.module';
// PR-B.4 — depends on VehicleContextPort to persist the cookie on diagnostic
// completion. Imported as a Module (not raw service) to keep the cross-domain
// boundary explicit and symbol-token-mediated (canon ddd-bounded-contexts).
import { VehicleContextModule } from '../vehicle-context/vehicle-context.module';
import { DiagnosticEngineController } from './diagnostic-engine.controller';
import { DiagnosticEngineOrchestrator } from './diagnostic-engine.orchestrator';
import { DiagnosticEngineDataService } from './diagnostic-engine.data-service';
import { SignalInterpretationEngine } from './engines/signal-interpretation.engine';
import { HypothesisScoringEngine } from './engines/hypothesis-scoring.engine';
import { RiskSafetyEngine } from './engines/risk-safety.engine';
import { CatalogOrientationEngine } from './engines/catalog-orientation.engine';
import { MaintenanceIntelligenceEngine } from './engines/maintenance-intelligence.engine';
import { MaintenanceCalculatorService } from './services/maintenance-calculator.service';
import { DiagnosticContentService } from './services/diagnostic-content.service';
import { KgShadowService } from './services/kg-shadow.service';
import { DiagnosticProvenanceService } from './services/diagnostic-provenance.service';
// V1A.0 — Intent Resolution layer (composition pure)
import { IntentClassifierService } from './services/intent-classifier.service';
import { ActionRecommenderService } from './services/action-recommender.service';
import { HumanEscalationBuilderService } from './services/human-escalation-builder.service';
import { InvariantAsserterService } from './services/invariant-asserter.service';
import { OutcomeEmitterService } from './services/outcome-emitter.service';
import { DiagnosticResolutionPipelineService } from './services/diagnostic-resolution-pipeline.service';
import { RmVehicleOfferAdapter } from './services/rm-vehicle-offer.adapter';
import { VEHICLE_OFFER_PORT } from './ports/vehicle-offer.port';

@Module({
  imports: [
    DatabaseModule,
    VehicleContextModule, // PR-B.4 — VEHICLE_CONTEXT_PORT for cookie persist on analyze
  ],
  controllers: [DiagnosticEngineController],
  providers: [
    DiagnosticEngineOrchestrator,
    DiagnosticEngineDataService,
    SignalInterpretationEngine,
    HypothesisScoringEngine,
    RiskSafetyEngine,
    CatalogOrientationEngine,
    MaintenanceIntelligenceEngine,
    MaintenanceCalculatorService,
    DiagnosticContentService,
    KgShadowService, // PR-E — shadow KG comparison (fire-and-forget)
    DiagnosticProvenanceService, // WIKI provenance of the ranking (flags EXPOSE / PRIMARY)
    // V1A.0 — Intent Resolution layer
    IntentClassifierService,
    ActionRecommenderService,
    HumanEscalationBuilderService,
    InvariantAsserterService,
    OutcomeEmitterService,
    DiagnosticResolutionPipelineService,
    // Offer check before a vehicle link (R2), read only. The adapter looks the
    // R2 read model up in the application container : RmModule is not imported
    // here (it brings SeoModule and WorkerModule).
    RmVehicleOfferAdapter,
    { provide: VEHICLE_OFFER_PORT, useExisting: RmVehicleOfferAdapter },
  ],
  exports: [
    DiagnosticEngineOrchestrator,
    DiagnosticEngineDataService,
    MaintenanceCalculatorService,
    DiagnosticContentService,
    // V1A.0 — pipeline + emitter exposés pour Controller + future modules
    DiagnosticResolutionPipelineService,
    OutcomeEmitterService,
  ],
})
export class DiagnosticEngineModule {
  private readonly logger = new Logger(DiagnosticEngineModule.name);

  constructor() {
    this.logger.log(
      'DiagnosticEngine Module actif (Slice 2+8 — 5 engines + V1A.0 Intent Resolution pipeline)',
    );
  }
}
